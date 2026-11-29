# ADR-0017: GitOps promotion identity and DEV ingress

- Status: Accepted
- Date: 2026-11-29
- Ticket: kaveri-platform#94 (promotion identity provisioned under #93)
- Related: ADR-0003, ADR-0011, ADR-0015, ADR-0016

## Context
Phase 2 needs an external entry point for the DEV Online Boutique and an automated, auditable way to move image digests built by kaveri-boutique CI into kaveri-gitops, which Argo CD reconciles. KAVERI forbids long-lived keys (WIF only) and requires every change to flow through a pull request with automated gates.

## Decision 1 - Promotion identity: GitHub App kaveri-promoter-utkarsh
- App ID 5980523, installed on kaveri-gitops only. Permissions: Contents RW, Pull requests RW, Metadata RO. No webhook, no events, no OAuth.
- The private key exists only as environment secret GITOPS_APP_PRIVATE_KEY in kaveri-boutique environment gitops-promotion, deployable from main only. App ID, Client ID and target repo are repository variables.
- Each run mints a 1-hour installation token restricted to kaveri-gitops.
- Accepted exception to "no keys": GitHub-to-GitHub writes cannot use Workload Identity Federation; GITHUB_TOKEN cannot cross repositories; a PAT is long-lived and acts as a person across all repositories. The App is the least-privileged working option.
- Compensating controls, proven by drills: 2.19a F1 (no token for kaveri-platform), F2 (no write to kaveri-boutique), F3 (no permission escalation); Runner D F-D1 (feature branches cannot reach the secret). Rotation: generate a new key, re-provision, delete the old key. Revocation: suspend the installation.

## Decision 2 - Promotion flow and DEV merge policy
- Job promote-dev runs after release-digests and ci-gate on main. It updates only digests of services present in the DEV overlay, commits through the GitHub contents API (signed and attributed to the bot), opens PR promote/dev-<sha12> and enables auto-merge.
- DEV: no human approval (ruleset requires 0 approvals); the validate check (render, schema, digest-only images) is the gate; squash auto-merge. UAT/PROD promotions will require approval (Phase 5).
- Bot-authored promotion PRs remove the author = approver limitation for deployments.
- Rollback is git revert of the promotion squash commit through a PR; Argo CD reconciles. Roll-forward is the default; rollback is the drill-tested emergency path.

## Decision 3 - DEV ingress: Gateway API on gke-l7-global-external-managed
- Reserved global IPv4 kaveri-dev-gw-ip is created by Terraform so it survives Gateway re-creation and DEV pause/resume.
- The Gateway lives in platform/dev (platform-owned); HTTPRoute and HealthCheckPolicy (/_healthz) live in the boutique DEV overlay (application-owned).
- Chosen over the regional external class (requires a proxy-only subnet, a VPC change under policy P5) and the classic gke-l7-gxlb class (legacy).
- HTTP only in DEV; TLS with a managed certificate and a domain arrives in Phase 4.

## Consequences
- The forwarding rule (about USD 18/month while the Gateway exists) is created by the GKE controller, not Terraform, so Infracost does not report it; the budget alert covers it. A reserved IP that is unused while DEV is paused costs about USD 7/month.
- DEV changes without a human in the loop, so the quality of the validate gate is critical.
- If the App key is missing or invalid, promote-dev fails visibly and DEV stays on the last good digests.

## Revisit
- Phase 4: TLS, Cloud Armor, Argo CD SSO, automated key rotation.
- Phase 5: approvals for UAT/PROD promotions; separate installation per environment repository if split.
