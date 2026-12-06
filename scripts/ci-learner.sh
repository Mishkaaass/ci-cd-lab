#!/usr/bin/env bash
# Destructive cleanup is permitted only for this fresh hosted CI runner.
# Uses the public learner entry points, not replacement mock implementations.
set -Eeuo pipefail
[[ "${GITHUB_ACTIONS:-}" == true && "${RUNNER_ENVIRONMENT:-}" == github-hosted ]]
[[ "${GITHUB_RUN_ID:-}" =~ ^[0-9]+$ && "${GITHUB_RUN_ATTEMPT:-}" =~ ^[0-9]+$ ]]
[[ "${OPSBOARD_CI_GIT_REVISION:-}" =~ ^[a-f0-9]{40}$ ]]
[[ "$(git rev-parse --show-toplevel)" == "$PWD" && "$(uname -m)" == x86_64 ]]
[[ -z "$(sudo -n docker compose ps -aq)" ]]
[[ ! -e .venv && ! -L .venv ]]
export XDG_CONFIG_HOME="$RUNNER_TEMP/opsboard-config-$GITHUB_RUN_ID-$GITHUB_RUN_ATTEMPT"
export XDG_STATE_HOME="$RUNNER_TEMP/opsboard-state-$GITHUB_RUN_ID-$GITHUB_RUN_ATTEMPT"
[[ ! -e "$XDG_CONFIG_HOME" && ! -e "$XDG_STATE_HOME" ]]
mkdir -m 700 "$XDG_CONFIG_HOME" "$XDG_STATE_HOME"
unset COMPOSE_PROJECT_NAME COMPOSE_FILE COMPOSE_PROFILES
dashboard_pid=""
forward_pid=""
cleanup() {
  rc=$?
  trap - EXIT
  if [[ -n "$forward_pid" ]]; then kill "$forward_pid" 2>/dev/null || true; fi
  if [[ -n "$dashboard_pid" ]]; then kill "$dashboard_pid" 2>/dev/null || true; fi
  if (( rc != 0 )); then
    echo "Learner acceptance failed; inspect the step output and local status"
    sudo -n docker compose ps -a || true
    if [[ -f "$XDG_STATE_HOME/opsboard-gitops-review/control-plane-id" ]]; then
      bash scripts/gitops-demo.sh status || true
    fi
  fi
  if [[ -f "$XDG_STATE_HOME/opsboard-gitops-review/control-plane-id" ]]; then
    bash scripts/gitops-demo.sh down --delete-my-lab || rc=1
  fi
  sudo -n docker compose down -v --remove-orphans || rc=1
  exit "$rc"
}
trap cleanup EXIT

# Test the same dashboard and CLI commands a learner uses.
bash scripts/reviewer.sh dashboard > "$RUNNER_TEMP/opsboard-dashboard.log" 2>&1 &
dashboard_pid=$!
for _ in $(seq 1 120); do
  if curl -fsS --max-time 2 http://127.0.0.1:18001/ready >/dev/null 2>&1; then break; fi
  kill -0 "$dashboard_pid"
  sleep 2
done
curl -fsS --max-time 5 http://127.0.0.1:18001/ready
bash scripts/reviewer.sh up
bash scripts/reviewer.sh drill
echo '[PASS] Learner: broken rollout rejected, healthy rollout switched, exact rollback'
kill "$dashboard_pid"
dashboard_pid=""
sudo -n docker compose down -v --remove-orphans

# Verify the same immutable GitOps images that a fresh learner will pull.
# Validate identity before scanning or starting the isolated kind cluster.
while IFS= read -r image; do
  [[ "$image" =~ ^ghcr\.io/mishkaaass/ci-cd-lab@sha256:[a-f0-9]{64}$ ]]
  docker pull "$image"
  sh scripts/scan-image.sh "$image"
done < <(awk '$1 == "image:" { print $2 }' k8s/opsboard/{app,postgres}.yaml)
test "$(awk '$1 == "image:" { n++ } END { print n }' k8s/opsboard/{app,postgres}.yaml)" = 2

# Official kind v0.33.0 binary digest and upstream kubectl checksum.
tools="$RUNNER_TEMP/opsboard-kube-tools"
mkdir -m 700 "$tools"
curl -fsSL --retry 3 --max-time 120 https://github.com/kubernetes-sigs/kind/releases/download/v0.33.0/kind-linux-amd64 -o "$tools/kind"
printf '%s  %s\n' aee6151561422756b764a4ae28e7f44cda5af5a9eead3cc9985112b1de8d8e0d "$tools/kind" | sha256sum -c -
version=v1.36.4
curl -fsSL --retry 3 --max-time 120 "https://dl.k8s.io/release/$version/bin/linux/amd64/kubectl" -o "$tools/kubectl"
checksum="$(curl -fsSL --retry 3 --max-time 60 "https://dl.k8s.io/release/$version/bin/linux/amd64/kubectl.sha256")"
[[ "$checksum" =~ ^[a-f0-9]{64}$ ]]
printf '%s  %s\n' "$checksum" "$tools/kubectl" | sha256sum -c -
chmod 0755 "$tools/kind" "$tools/kubectl"
export PATH="$tools:$PATH"
test -z "$(kind get clusters)"
bash scripts/gitops-demo.sh doctor
bash scripts/gitops-demo.sh up
bash scripts/gitops-demo.sh status

state="$XDG_STATE_HOME/opsboard-gitops-review"
k=(kubectl --kubeconfig "$state/kubeconfig" --context kind-opsboard-review)
test "$("${k[@]}" -n argocd get application opsboard -o jsonpath='{.status.sync.revision}')" = "$OPSBOARD_CI_GIT_REVISION"
test "$("${k[@]}" -n opsboard get pvc data-postgres-0 -o jsonpath='{.status.phase}')" = Bound
pvc_before="$("${k[@]}" -n opsboard get pvc data-postgres-0 -o jsonpath='{.metadata.uid}')"
bash scripts/gitops-demo.sh app > "$RUNNER_TEMP/opsboard-port-forward.log" 2>&1 &
forward_pid=$!
for _ in $(seq 1 30); do
  if curl -fsS --max-time 2 http://127.0.0.1:18081/ready >/dev/null 2>&1; then break; fi
  kill -0 "$forward_pid"
  sleep 1
done
python3 - "$state/auth/viewer.token" <<'PY'
import json
import re
import sys
from pathlib import Path
from urllib.request import Request, urlopen

base = "http://127.0.0.1:18081"
manifest = Path("k8s/opsboard/app.yaml").read_text()
expected = re.search(r"(?m)^ +value: ([a-f0-9]{40})$", manifest).group(1)
token = Path(sys.argv[1]).read_text().strip()
with urlopen(base + "/ready", timeout=5) as response:
    assert json.load(response)["database"] == "ok"
with urlopen(base + "/version", timeout=5) as response:
    assert json.load(response)["git_sha"] == expected
request = Request(base + "/api/auth/me", headers={"Authorization": "Bearer " + token})
with urlopen(request, timeout=5) as response:
    assert json.load(response)["role"] == "viewer"
print("[PASS] Learner: GitOps release identity, database readiness and viewer authentication")
PY
bash scripts/gitops-demo.sh drift-test
test "$("${k[@]}" -n opsboard get deployment opsboard -o jsonpath='{.spec.replicas}')" = 1
test "$("${k[@]}" -n opsboard get pvc data-postgres-0 -o jsonpath='{.metadata.uid}')" = "$pvc_before"
echo '[PASS] Learner: real Argo CD self-healing and same bound PVC'
