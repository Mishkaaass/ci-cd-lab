# Security policy — OpsBoard learning lab

This is a loopback-only portfolio and deployment learning environment, not
a production-certified service. Never point its drills at a shared cluster
or production database. Use the documented dedicated kind context and
local reviewer entry points.

- Read-only viewer and operator credentials are separate; never commit tokens,
  database URLs, kubeconfigs or Kubernetes Secrets.
- The Kubernetes application and PostgreSQL run non-root with dropped
  capabilities, read-only roots and no service-account token auto-mount.
  The local demo uses explicitly documented synthetic credentials.
- CI uses read-only repository access. CD permits package writes only after
  verified same-repository main-push CI, and checks the exact required jobs.
  GitOps promotion requires a separate reviewed manifest change.
- Trivy reports all HIGH/CRITICAL findings; CRITICAL and fixable HIGH findings
  block. Unfixed HIGH findings are residual lab risk, not a clean-image claim.
- API tests and isolated ZAP scans cover the documented surface, not a complete
  penetration test. Consult [the security lab](docs/security-lab.md),
  [release checklist](docs/release-checklist.md) and
  [container policy](docs/container-security-policy.md).

Report security concerns privately to the repository maintainer (use GitHub
private vulnerability reporting if available). Do not include secrets or
working exploit data in a public issue.

The previous PostgreSQL and Nginx runtime pins failed the expanded audit.
The patched Compose images are tested separately; do not start the old
GitOps database pin until a verified replacement digest has been published
and promoted in a reviewed manifest PR. Preserve existing PVCs and backups.
