# ADR-0018: DEV operations automation

- Status: Accepted
- Date: 2026-12-01
- Ticket: kaveri-platform#96
- Related: ADR-0006, ADR-0007, ADR-0013, ADR-0016, ADR-0017

## Context
DEV applies were dispatch-only, nothing detected changes made outside Terraform, Artifact Registry cleanup ran in dry run (about 2 GB after one week of 12-service builds), and Argo CD noticed Git changes only after its ~3-minute reconciliation window, so promotions and rollbacks lagged (P2-35).

## Decision 1 - Auto-apply on merge, approval kept
terraform-apply-dev runs on every push to main that touches DEV Terraform (environments/dev, modules) and on dispatch. The plan job uses the read-only identity; the apply job applies the exact uploaded plan and always waits for the dev environment approval. Dispatch without apply=true stays plan-only.

## Decision 2 - Daily drift detection
terraform-drift-dev runs a read-only plan daily (03:30 UTC) and on demand. Drift opens or updates one issue labelled "drift"; a clean run closes it. Node-pool-only differences are reported as "paused" (expected while DEV compute is paused, ADR-0006) until the declared power state lands (Runner E2).

## Decision 3 - Registry retention enforced
Cleanup policies leave dry run: KEEP the newest 10 versions of every image (KEEP wins over DELETE, so the deployed digest and its rollback target are kept), DELETE untagged after 7 days, DELETE tagged after 14 days (was 90). Enforcement was gated on a check that every digest DEV runs is within its newest 10.

## Decision 4 - Argo CD reconciliation 60 s, no public webhook
timeout.reconciliation is 60s (default 180s), applied through platform-addons-dev. Argo CD has no ingress by design (ADR-0016); a GitHub webhook follows in Phase 4 behind SSO/IAP.

## Consequences
- A merge touching DEV Terraform while DEV is paused shows the node-pool restore in its plan; the approver can reject it to keep DEV paused (removed by the declared power state, Runner E2).
- Images older than 14 days and outside the newest 10 per service are deleted permanently; rebuilding from the source commit is the recovery path.
- Argo CD polls Git about every 60 s (slightly more Git traffic; public repository).

## Verification
Merge-triggered apply (push event) with one approval; F-E1 drill: an out-of-band repository change was detected (issue opened) and the issue closed after the change was reverted; Argo CD configuration and controller restart verified.
