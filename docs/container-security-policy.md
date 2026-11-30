# Container security policy

CI and CD run the same `scripts/scan-image.sh` with Trivy v0.76.2.
Both OS and language packages are scanned.

| Finding | Release decision |
|---|---|
| CRITICAL, with or without a fix | Block |
| HIGH with an available fix | Block |
| HIGH without an available fix | Report and allow in this lab |
| Scanner or database error | Block |

The first scan reports all HIGH and CRITICAL findings in the workflow log.
An allowed release may still contain unfixed HIGH findings. This is an
explicit lab risk acceptance, not a clean-image claim or a production
approval. Review the reported findings and rebuild as vendor fixes appear.

pip is used to install and check dependencies during the image build, then
uninstalled from the runtime filesystem together with its vendored copies.
Application dependencies remain installed. This does not protect the build
itself from vulnerabilities in the installer; those require separate
upstream review. Buildx SBOM and provenance attestations remain enabled.

The application and Blue/Green demo base are pinned to the exact Python image
digest observed in successful CI. The local PostgreSQL and Nginx runtimes use reviewed official digest-pinned
bases with Alpine package upgrades. PostgreSQL replaces the vulnerable upstream
Go-built gosu with Alpine's packaged su-exec privilege-drop helper. The
Kubernetes manifest remains separately promoted only after CD publishes the
verified database image; the legacy database pin is not a current security
approval. Argo CD's
installation URL pins the official release commit and checks the downloaded
manifest against that release's Git blob ID before applying it. A manifest
integrity check is not a signature or a vulnerability scan of every image.

## Final delivery boundary

The downstream CD job confirms all seven jobs on the triggering CI attempt,
checks the protected current main SHA before checkout and again before promotion,
and does not persist checkout credentials. The registry candidate receives only
a candidate tag until its exact digest passes Trivy and the authenticated API
scan. The revision label is checked, then the SHA and latest tags are promoted
and their digests verified. GitOps remains a separate manual reviewed action.
CI builds and scans the patched PostgreSQL and Nginx runtime images and tests
actual startup through the local Compose proxy. No new exception to the vulnerability policy is added.

The November 30 runtime scan blocked official PostgreSQL 18.6 on two
CRITICAL findings (Brotli and gosu) and official 18.7 candidates on gosu;
the current Nginx candidate had fixable HIGH libxml2 findings. The derived
images preserve the PostgreSQL 18 storage layout and UID/GID 70, and keep
upstream entrypoints. Actual tests and scans are mandatory. Do not upgrade an
existing database or PVC without reviewing the plan and backing up its data.
CD publishes unpromoted application, PostgreSQL and Nginx candidates in the
same GHCR package, then scans each exact digest and tests the app against the
exact database candidate. Verified runtime digest records precede a separate
reviewed GitOps database promotion. No security exception was added.
