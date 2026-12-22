# OpsBoard — End-to-End DevSecOps & CI/CD Platform

**A complete, hands-on DevSecOps platform demonstrating secure software delivery, automated deployment validation, failure recovery, and infrastructure self-healing.**

OpsBoard integrates **GitHub Actions, Docker Blue/Green deployments, automated rollback, Kubernetes, Argo CD, and a unified monitoring dashboard** into a practical, locally reproducible environment.

The platform demonstrates real-world CI/CD workflows — from automated testing and security gates to verified deployments, traffic switching, GitOps reconciliation, and recovery from failed releases.

Through an interactive dashboard with **live deployment events, real CI results, and a read-only terminal**, reviewers can execute guided demonstrations and observe exactly what happens behind the scenes.

*Developed by Moshe Bogo*

[![CI](https://github.com/Mishkaaass/ci-cd-lab/actions/workflows/ci.yml/badge.svg)](https://github.com/Mishkaaass/ci-cd-lab/actions/workflows/ci.yml) [![CD](https://github.com/Mishkaaass/ci-cd-lab/actions/workflows/cd.yml/badge.svg)](https://github.com/Mishkaaass/ci-cd-lab/actions/workflows/cd.yml) [![Release](https://img.shields.io/github/v/release/Mishkaaass/ci-cd-lab)](https://github.com/Mishkaaass/ci-cd-lab/releases/latest) [![License: MIT](https://img.shields.io/github/license/Mishkaaass/ci-cd-lab)](LICENSE)

<sub><strong>Technology stack</strong></sub>

[![Python](https://img.shields.io/badge/Python-3776AB?style=flat&logo=python&logoColor=white)](app.py)
[![FastAPI](https://img.shields.io/badge/FastAPI-009688?style=flat&logo=fastapi&logoColor=white)](app.py)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=flat&logo=postgresql&logoColor=white)](k8s/opsboard/postgres.yaml)
[![Nginx](https://img.shields.io/badge/Nginx-009639?style=flat&logo=nginx&logoColor=white)](Dockerfile.nginx)
[![Docker](https://img.shields.io/badge/Docker-2496ED?style=flat&logo=docker&logoColor=white)](compose.yml)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?style=flat&logo=kubernetes&logoColor=white)](k8s/opsboard/)
[![Argo CD](https://img.shields.io/badge/Argo%20CD-EF7B4D?style=flat&logo=argo&logoColor=white)](k8s/argocd/)
[![Kustomize](https://img.shields.io/badge/Kustomize-326CE5?style=flat)](k8s/opsboard/kustomization.yaml)
[![GitHub Actions](https://img.shields.io/badge/GitHub%20Actions-2088FF?style=flat&logo=githubactions&logoColor=white)](.github/workflows/)
[![Trivy](https://img.shields.io/badge/Trivy-1904DA?style=flat)](scripts/scan-image.sh)
[![Gitleaks](https://img.shields.io/badge/Gitleaks-D64B4B?style=flat)](.github/workflows/ci.yml)

![OpsBoard Guided Journey homepage](docs/assets/opsboard-guided-home.png)

*Preview data is illustrative. Live results are read from the actual local labs and GitHub Actions.*

## What does it do?

OpsBoard answers three practical questions:

| Question | What the lab demonstrates |
|---|---|
| **Can a bad release reach users?** | Docker Blue/Green checks the candidate's readiness, version and Git SHA. A broken candidate is **rejected** without switching traffic. |
| **Can we deploy and recover safely?** | A healthy candidate is promoted through Nginx, then a verified **rollback** restores the exact original version and SHA. |
| **Can infrastructure correct unexpected changes?** | Kubernetes + Argo CD detects replica **drift** (1 → 2) and restores the desired state from Git (→ 1). |

The **Unified Console** displays live status, a persistent evidence timeline, **Live terminal** output and real GitHub Actions results. Docker and Kubernetes follow **separate paths**: they are independent demonstrations, not two copies of the same application deployment.

> **Scope:** Local Linux lab, with a Windows Ubuntu WSL 2 route and a macOS native viewer / Ubuntu route; not an AWS/EKS or internet-facing production environment. CI publishing a scanned container to GHCR **does not automatically deploy it to Kubernetes**. Kubernetes uses an independently reviewed, digest-pinned GitOps manifest.

## Guided Experience — understand the full delivery lifecycle

After launching OpsBoard, the first page is **Guided journey**: six stages
connecting a real pull request, **7 CI gates**, a matching **CD** run, artifact
inspection, **Blue/Green deployment + exact rollback**, and **Argo CD self-healing**.
CI/CD evidence is read-only: the browser **does not** trigger GitHub pipelines.
The two local labs run only their existing, fixed supervisor actions. Each step
explains *what happens*, *why it matters*, and *what proves the result*.

See the [step-by-step guided reviewer walkthrough](docs/guided-experience.md).

## Engineering Learning Lab — understand the infrastructure

Alongside the six-stage **Guided journey**, the sidebar now offers **Engineering lab**: six interactive learning modules with **18 real-world prediction scenarios** across Docker/Nginx, Kubernetes/Argo CD, FastAPI, PostgreSQL, CI/CD artifacts, and security. Each scenario includes multiple-choice decisions, a technical explanation, a relevant source link, and a live **read-only** snapshot when evidence is available.

The learning exercises **do not perform deployments, change traffic or Kubernetes, or execute shell commands**. To observe actual behavior, use the existing guarded **Live demo** actions separately. Quiz progress is local to the current browser tab and must never be mistaken for operational verification.

[Explore all 18 engineering exercises and their evidence boundaries](docs/engineering-learning-lab.md).

## Run requirements — choose your path

OpsBoard has a **read-only browser console** and **two independent hands-on labs**. You do not need to install everything to start learning. The recommended local Python path is always an isolated **`.venv`**, never global `pip`.

| What you want to do | What you need | Start with |
| --- | --- | --- |
| **Explore the architecture and console** | Linux, Python **3.14 + venv**, Bash/Make, browser | `make requirements` → `make setup` → `make viewer` |
| **Run Docker Blue/Green** | Above + Docker Engine/Compose v2, Git, curl and authorized Docker access | [Docker walkthrough](docs/demo-docker-blue-green.md) |
| **Run the full showcase (Docker + GitOps)** | Above + `kind`, `kubectl`, internet and sufficient RAM/disk | `make showcase` |
| **Use Windows** | Ubuntu WSL 2; Docker Desktop WSL integration for live drills | [Windows walkthrough](docs/windows.md) |
| **Use macOS** | Python 3.14 for native viewer; Ubuntu for the full Linux lab | [macOS walkthrough](docs/macos.md) |
| **Develop or run Python tests** | Python 3.14 + venv and PyPI access | `make setup-dev`; `.venv/bin/python -m pytest` |

**Exact prerequisites, ports, Python requirements files, security boundaries and troubleshooting:** [RUN REQUIREMENTS](docs/REQUIREMENTS.md).

`make setup` creates or reuses `.venv` **without downloading Python packages**. The Unified Console and its supervisor use only the Python standard library. The **legacy FastAPI history API** can install the pinned `requirements-dev.txt` *inside that same venv* when started; Docker images install their own dependencies **inside containers**. A Python venv does **not** install Docker, PostgreSQL, `kind` or `kubectl`. Never use `sudo pip` or change system Python.

## 5-minute recruiter demo — start here

Choose the operating system you are using. The browser console and the full live lab have different requirements.

| Your OS | Browser viewer | Full live Docker / GitOps demo |
| --- | --- | --- |
| **Linux** | Native | Native Ubuntu/Linux (reference CI platform) |
| **Windows** | Ubuntu WSL 2 | Ubuntu WSL 2 + Docker Desktop |
| **macOS** | Native Python (Intel / Apple silicon) | Ubuntu VM or dedicated Linux host |

Windows and macOS routes are documented separately; the full cross-platform runtime has not been independently verified on every OS/CPU combination. CI validates the Linux reference environment.

Choose your operating system and expand its instructions.

| Linux | macOS | Windows |
| :---: | :---: | :---: |
| [🐧 **Linux →**](#linux) | [🍎 **macOS →**](#macos) | [🪟 **Windows →**](#windows) |

<a id="linux--native-ubuntu--debian"></a>

### Linux

<details>
<summary><strong>🐧 Ubuntu / Debian — full Docker and GitOps showcase (recommended)</strong></summary>

For an installation checklist and official tool links, see [Linux prerequisites](docs/linux.md).

**Before you begin:** This section runs **both real local demonstrations**. On Linux you need Git, Python **3.14** with `venv`, Docker Engine + Compose v2, `kind` and `kubectl`; `gh` is optional for detailed GitHub results. Check `make requirements` before starting. Docker access may require your Linux `sudo` password. First-time setup can take longer than five minutes.

**1. Start the full showcase in one terminal.** Setup uses a project-local venv; the commands do not install packages into system Python.

```bash
git clone https://github.com/Mishkaaass/ci-cd-lab.git
cd ci-cd-lab
make requirements        # read-only; shows required vs optional tools
make setup               # creates/reuses .venv with Python 3.14
make showcase            # starts real local Docker/GitOps demo supervisor
```

**Equivalent legacy command:** `bash scripts/showcase.sh` now also validates and creates the local `.venv` automatically. If you only want to inspect the browser first, use `make viewer` **instead** of `make showcase` (no Docker/cluster setup). Stop the viewer before the showcase: both listen on port `18002`.

Leave the terminal open. The launcher checks **all four Docker services** (`db`, `demo-blue`, `demo-green`, `nginx`) and the live proxy, not just whether port `8080` is open. If any service is missing or unhealthy, it prepares the lab automatically, verifies readiness, and preserves volumes. **No additional Docker commands or internal checkout paths are required.** If tools for GitOps are installed, it uses or prepares only the dedicated `kind-opsboard-review` cluster.

**2. Open [http://127.0.0.1:18002/](http://127.0.0.1:18002/)** on the same computer. Get your private Viewer token from a *second terminal*:

```bash
cat ~/.config/ci-cd-lab/unified-console/viewer.token
```

Paste the token into **Unlock**. Do not post it in screenshots, issues or chat. If **Action required: sudo** appears, enter your **Linux password in the original launcher terminal**, not in the browser. Nothing appears while you type; press Enter. The browser never receives the password.

**3. Click `Live Demo` → `Run full showcase`.** Enter the separate private operator token (`cat ~/.config/ci-cd-lab/unified-console/operator.token`) in the password dialog. Then type `RUN all` in the original launcher terminal to approve the request (`RUN docker` or `RUN gitops` for an individual drill). Without explicit terminal consent no drill runs. The local supervisor runs two predefined, real drills. Watch the **Live Terminal** and timeline, then inspect the Docker, Kubernetes and Security panels. The terminal pane shows selected, sanitized command output; it is **not** a shell prompt and cannot run arbitrary commands.

| During the demo | What you should see |
|---|---|
| **Docker — broken candidate** | Readiness fails; Blue remains live. |
| **Docker — healthy candidate** | Version/SHA and Nginx validation pass; production switches **Blue → Green**. |
| **Docker — rollback** | Production returns **Green → Blue**, matching the original version and SHA. **Blue after completion is expected.** |
| **Kubernetes — GitOps drift** | Argo CD restores replicas **1 → 2 → 1**, ending `Synced / Healthy`; PostgreSQL PVC remains `Bound`. |
| **Security / CI** | Seven real job results when GitHub access is available; missing API data appears as **Unavailable**, never fabricated success. |

Want to run only one test? Choose the separate **Docker** or **GitOps** action in Live Demo. To stop the local launcher, press `Ctrl+C` in its terminal; Docker volumes, kind cluster and PVC are preserved.

**Viewer-only mode:** `make viewer` (or `bash scripts/unified-console.sh serve`) opens the interface under `.venv/bin/python` without enabling local deployments or installing application packages. For a manual advanced drill, see `bash scripts/reviewer.sh drill` and `bash scripts/gitops-demo.sh drift-test` below.

</details>

<a id="macos--native-viewer-or-full-linux-lab"></a>

### macOS

<details>
<summary><strong>🍎 Intel / Apple Silicon — native viewer or full Linux VM</strong></summary>

**Viewer-only (Intel and Apple silicon):** Install [Python 3.14](https://www.python.org/downloads/) and Git / Make (Apple Command Line Tools). If Homebrew is already installed, `brew install python@3.14` is an alternative. No Docker or Kubernetes is needed to explore the interface.

In macOS Terminal:

```bash
git clone https://github.com/Mishkaaass/ci-cd-lab.git
cd ci-cd-lab
unset OPSBOARD_SHOWCASE_DIR
make requirements
make setup
make viewer
```

Open **http://127.0.0.1:18002/**. In another terminal, read the private Viewer token:

```bash
cat "${XDG_CONFIG_HOME:-$HOME/.config}/ci-cd-lab/unified-console/viewer.token"
```

Stop with `Ctrl+C`. Missing Linux tools in the inventory are expected for viewer-only use.

**Full live demo:** Use a dedicated Ubuntu VM or trusted Linux host, and follow the Linux section above inside that environment. The full supervisor relies on Linux Docker permissions and GNU utilities, so native macOS Docker Desktop alone is not the documented full-demo route. Use an x86-64 Linux environment for the reference GitOps image; an ARM guest may require a separately reviewed compatible application image.

[macOS setup, VM access and architecture caveats](docs/macos.md).

</details>

<a id="windows--wsl-2--docker-desktop"></a>

### Windows

<details>
<summary><strong>🪟 Windows 10 / 11 — WSL 2 + Docker Desktop</strong></summary>

On Windows 10/11, run the **same Linux-based live demo** through Ubuntu WSL 2. First install [WSL 2 + Ubuntu](https://learn.microsoft.com/en-us/windows/wsl/install) and [Docker Desktop](https://docs.docker.com/desktop/features/wsl/) with WSL Integration enabled for Ubuntu. Clone in PowerShell (skip cloning if you already have the repository), then open PowerShell **inside this repository**:

```powershell
git clone https://github.com/Mishkaaass/ci-cd-lab.git
cd ci-cd-lab
```

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\windows-showcase.ps1
```

The launcher verifies Docker Desktop, sets up Python 3.14 and the Kubernetes tools **inside Ubuntu**, then starts the local console. Open `http://127.0.0.1:18002/` in Windows. In a second PowerShell window, retrieve the private tokens from the same WSL distribution:

```powershell
wsl.exe --exec sh -lc 'cat ~/.config/ci-cd-lab/unified-console/viewer.token'
wsl.exe --exec sh -lc 'cat ~/.config/ci-cd-lab/unified-console/operator.token'
```

Unlock with the Viewer token. Click **Live Demo → Run full showcase**, enter the separate Operator token, and type `RUN all` in the original launcher terminal. Follow the terminal prompts for any first-time Ubuntu package installation or `sudo`; **never enter passwords in the browser**. Windows setup may take longer than five minutes; no native Windows container support is claimed.

[Step-by-step Windows setup, Viewer token and troubleshooting](docs/windows.md).

</details>

## Architecture in three small diagrams

**1. Software delivery and the two independent labs**

```mermaid
flowchart LR
  PR[Pull request] --> CI[7 CI gates] --> Main[Reviewed main]
  Main --> CD[CD: scan + SBOM + provenance] --> GHCR[Verified GHCR digest]
  GHCR -.->|reviewed manifest PR| Argo[Argo CD] --> K8s[Dedicated kind cluster]
  Main -.->|separate local demo| Docker[Docker Blue/Green]
  Docker --> UI[Unified Console]
  K8s --> UI
```

**2. Docker Blue/Green with safety gates**

```mermaid
flowchart LR
  Candidate[Inactive candidate] --> Gate{Ready + version + SHA?}
  Gate -->|Fail| Blue[Keep existing Blue]
  Gate -->|Pass| Nginx[Validate Nginx + switch to Green]
  Nginx --> Rollback[Verify original Blue + rollback]
  Rollback --> Evidence[Live event timeline]
```

**3. Kubernetes desired-state recovery**

```mermaid
flowchart LR
  Git[Git: replicas = 1] --> Argo[Argo CD]
  Drift[Demo sets replicas = 2] --> K8s[OpsBoard deployment]
  Argo -->|self-heal to 1| K8s
  K8s --> DB[(PostgreSQL PVC)]
```

**Important distinction:** A successful CI run publishes a verified artifact; it does **not** imply that artifact is currently running in Kubernetes. The Argo CD Git revision and the application image digest are different identities.

## Security, by design

- **Before merge:** Seven CI gates cover Python tests, code quality, dependencies, secrets, containers, browser/API security and an isolated API attack scan. Required status checks and branch protection must be configured in GitHub Settings; CI results alone do not prove that branch protection is enabled.
- **Supply chain:** Gitleaks, dependency auditing, Trivy image policy, SBOM, provenance and immutable image digest verification. The `latest` tag is not the deployment identity.
- **Release safety:** Readiness and exact release identity checks; Nginx configuration is validated before switching; rollback verifies the original deployment.
- **Access:** Local `127.0.0.1` only; private Viewer token, content security policy (CSP), host/origin checks and no exposed Docker socket. The normal dashboard is read-only.
- **Guided actions:** Explicit opt-in by running `scripts/showcase.sh`. While that trusted foreground supervisor runs, a valid local Viewer token **plus a separate private Operator token** may request only three fixed local lab actions (`all`, `docker`, `gitops`). The browser cannot supply shell commands or choose arbitrary Kubernetes targets. Each request also requires exact foreground-terminal approval. Use only on a trusted, preferably disposable lab workstation.
- **Boundaries:** `sudo` stays in the terminal. PostgreSQL PVC persistence is **not** a backup. This lab does not claim SSO, public TLS, high availability, production rollout or disaster-recovery certification.

## If something doesn't work

| Symptom | What to do |
|---|---|
| **`18002` does not open** | Keep `bash scripts/showcase.sh` running. Stop an older console occupying the port with `Ctrl+C` in **its own** terminal; then retry. |
| **Waiting for a password** | Return to the launcher terminal and approve `sudo` there. Do not type a sudo password into the web UI. |
| **Docker not ready** | The launcher checks all four Compose services and automatically repairs missing services. If it still fails, read the clear error in the **launcher terminal**; advanced diagnostics: `bash scripts/reviewer.sh doctor` |
| **CI jobs unavailable** | Authenticate locally: `gh auth login` then `gh auth status`. Advanced API check: `gh api repos/Mishkaaass/ci-cd-lab/actions/workflows/ci.yml/runs?branch=main\&per_page=1`. API failure is unknown, not green. |
| **Kubernetes unavailable** | Install `kind`/`kubectl` and check `bash scripts/gitops-demo.sh doctor`, `bash scripts/gitops-demo.sh status`; optional lab setup: `bash scripts/gitops-demo.sh up`. |
| **Dashboard shows Blue after the test** | Correct: the demo deliberately **rolls back to Blue**. Read the event timeline to see Green's verified promotion. |
| **History / port `18001` missing** | The launcher manages the Docker history API. For advanced troubleshooting: `bash scripts/reviewer.sh dashboard`; its output includes `Viewer token file:`. |

**Optional manual commands:** `bash scripts/reviewer.sh status`, `bash scripts/reviewer.sh tokens`, `bash scripts/reviewer.sh up`, `bash scripts/reviewer.sh drill`, `bash scripts/gitops-demo.sh drift-test`, `bash scripts/gitops-demo.sh ui` (Argo CD at `https://127.0.0.1:18080`) and `bash scripts/gitops-demo.sh app` (legacy OpsBoard at `http://127.0.0.1:18081/dashboard`). Argo CD uses a separate `admin` account and its `argocd-initial-admin-secret`; never treat it as the OpsBoard Viewer token.

**Safe shutdown:** `Ctrl+C` stops the launcher; it **does not delete** Docker volumes, the Kubernetes cluster or PostgreSQL PVC. Do not run `docker compose down -v` or `bash scripts/gitops-demo.sh down --delete-my-lab` unless data loss is intentional.

**Setup guide:** [Run requirements](docs/REQUIREMENTS.md) · [Python dependencies](requirements-dev.txt) · [Makefile](Makefile)

**Details for engineers:** [Unified runbook](docs/unified-console.md) · [Docker walkthrough](docs/demo-docker-blue-green.md) · [GitOps walkthrough](docs/demo-kubernetes-argocd.md) · [GitOps runbook](docs/kubernetes-gitops.md) · [Security model](docs/security-lab.md) · [CI](.github/workflows/ci.yml) · [CD](.github/workflows/cd.yml) · [Releases](https://github.com/Mishkaaass/ci-cd-lab/releases)

**Release policy:** Start a new learner checkout from current `main`; older release archives are historical. The GitOps image is promoted separately through a reviewed manifest PR using a verified CD digest. The Container security job exercises the actual Blue/Green and GitOps learner entry points on disposable hosted Linux. See [release checklist](docs/release-checklist.md).

**License:** [MIT](LICENSE) · Copyright © 2026 Moshe Bogo. Demo environment only; users remain responsible for protecting their own Docker/Kubernetes credentials and data.

## Security and delivery boundary

See [SECURITY.md](SECURITY.md) and the [container release policy](docs/container-security-policy.md).
A registry candidate is not a verified release. Only the exact candidate digest
that passed the required checks is eligible for the SHA and latest tags.
