# Phase 2 (Walking skeleton) - Completion Review
Goal (epic #57): Online Boutique running in DEV, deployed by GitOps, through governed pipelines - met.

## Exit criteria (verified live by scripts/phase-gates/verify-phase-2.sh in the close-out ticket)
| # | Criterion | Evidence |
|---|---|---|
| X1 | Governed DEV infra: zonal private GKE with DNS endpoint, applied only via approval-gated pipeline | #58, 2.2-2.6, ADR-0010 |
| X2 | Cost control: scale-to-zero pause/resume proven (kaveri-dev down/up), registry retention enforced | #61, runs 46297809945 / 46355789067, #96 |
| X3 | Recovery: state-recovery drill and runbook | 2.10, docs/runbooks/state-recovery.md |
| X4 | App CI supply chain: tests, Sonar, Gitleaks, Trivy, SBOM, push by digest (main only, WIF), automated promotion | #76, ADR-0015, ADR-0017 |
| X5 | GitOps: Argo CD app-of-apps, self-heal drill, digest-only rule enforced | #84, #85, ADR-0016 |
| X6 | Least privilege: deployer bound to env dev only, separate add-ons identity, WI allowed/denied, promotion App scoped (F1-F3, F-D1) | #86, #90, #93, #94 |
| X7 | End-to-end delivery: static IP + Gateway API, first deploy, bot promotion, rollback drill | #94, ADR-0017 |
| X8 | Operations automation: auto-apply on merge, daily drift detection (F-E1), Argo 60 s, Kind spike | #96, #98, #100, ADR-0018 |

## 2.22 Phase 1 follow-ups - decisions
- #38 IAM conditions: deferred to Phase 4 (security hardening); ADR-0008 risk acceptance remains in force.
- #56 Infracost findings: triaged; tagging-policy finding (PR #95) and remaining findings move to Phase 4.
- RAID: reviewed and updated (docs/governance/raid.md, Phase 2 close-out section).

## Deviations and corrections (recorded, not hidden)
- D3 first dispatch ran plan-only (apply=true missing) - caught by the IP check; runner fixed to gate on the apply job (P2-31).
- 2.19a F2 test invalid against a public repo - replaced by a self-cleaning write probe (P2-27).
- Release-marker drill needed two fixes: marker outside the template, then HTML comments stripped by html/template (P2-33, P2-34).
- "boutique does not require ci-gate" reported in error - caused by a runner bug, retracted (P2-37).
- DEV left running overnight once; pause/resume now one command, nightly auto-pause carried to Phase 3.

## Lessons
Gate on the action job, not the run (P2-31/32); markers must survive rendering (P2-34); never fall back silently on
missing checks (P2-37); check tool access first (P2-38); never paste runner bodies into a shell (P2-39); keep pastes small
and trust line checks (P2-40); runners must resume from markers after session loss (P2-41).

## Carry-over (tickets labelled phase-3 / phase-4 / phase-6)
Phase 3: nightly auto-pause + pauser identity, DEV dashboard, declared dev_power_state, path-aware CI discover,
token rotation by 2026-12-15. Phase 4: #38, #56, #75, #77, #79, #92, code-scanning triage, Spot taint/tolerations,
Argo webhook behind SSO/IAP, App redirect URI cleanup. Phase 6: real teardown + rebuild drill.

## Verification run (live, read-only, 2026-12-01 03:37 UTC)
```
PASS X1 Governed DEV infra: zonal private GKE (asia-south1-a), RUNNING
PASS X2 Cost control: pause + resume proven, registry retention enforced
PASS X3 Recovery: state-recovery runbook on main (drill 2.10)
PASS X4 App CI supply chain: latest main CI incl. release-digests + promote-dev
PASS X5 GitOps: root/platform/boutique Synced/Healthy
PASS X6 Least privilege: deployer only from env dev, WI check, scoped promotion App
PASS X7 End-to-end delivery: http://136.82.88.109/ = 200, promotion + rollback drill (#94)
PASS X8 Operations automation: auto-apply on merge, drift detection, Argo 60 s, Kind spike
RESULT: 8 passed, 0 failed
```
