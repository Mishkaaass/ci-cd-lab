"""Guard the registry promotion boundary without calling a real registry."""

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def test_verified_tags_follow_exact_digest_scans():
    flow = (ROOT / ".github/workflows/cd.yml").read_text()
    for marker in (
        "workflow_run.event == 'push'",
        "workflow_run.head_repository.full_name == github.repository",
        "workflow_run.run_attempt",
        "attempts/$CI_ATTEMPT/jobs",
        "persist-credentials: false",
        "All seven gates passed on the exact CI attempt",
        "candidate-",
        "sbom: true",
        "provenance: mode=max",
        "org.opencontainers.image.revision",
    ):
        assert marker in flow
    assert flow.index("Check container security policy") < flow.index(
        "Promote verified current main digest"
    )
    assert flow.index("Verify authenticated published image") < flow.index(
        "Promote verified current main digest"
    )
    candidate = flow.split("Build and publish candidate image", 1)[1].split(
        "Set up Trivy", 1
    )[0]
    assert ":sha-" not in candidate
    assert ":latest" not in candidate
    assert "imagetools inspect" in flow
    assert "id-token: write" not in flow


def test_ci_checkout_and_runtime_scan_contract():
    flow = (ROOT / ".github/workflows/ci.yml").read_text()
    assert flow.count("uses: actions/checkout@") == flow.count(
        "persist-credentials: false"
    )
    assert "sh scripts/scan-image.sh opsboard-postgres:lab" in flow
    assert "sh scripts/scan-image.sh opsboard-nginx:lab" in flow
