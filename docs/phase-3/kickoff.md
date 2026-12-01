# Phase 3 - Supply chain & runtime security (kickoff)

- Epic #115 - kickoff ticket #114 - milestone "Phase 3 - Supply chain & runtime security"
- Started 2026-12-01 from tag `phase-2-complete` @ 56f1c13. Estimate 29-35 h.
- Goal: only images our pipeline built, scanned and signed can run; least-privilege identities;
  no secret values in Git or Terraform state; encrypted, authorised service-to-service traffic.

## Baseline (H0 discovery, 2026-12-01 08:04 UTC)
| Item | State |
|---|---|
| DEV | paused: 0 node VMs, site 503 (expected) |
| Operator PAT | fine-grained, expires 2026-12-23 02:59 UTC (rotate by 2026-12-15) |
| SONAR_TOKEN | repo secret in kaveri-boutique only |
| Service-account keys | 0 user-managed keys on 7 service accounts |
| Custom IAM roles | none yet |
| Rulesets | protect-main on all 3 repos, 0 bypass actors |
| Security alerts | code/secret scanning not readable with current PAT; Dependabot alerts disabled on 3 repos |
| Ghost workflows | kaveri-platform broken-test.yml, kaveri-boutique f-d1-env-guard (disabled in 3.0) |

## Carry-over relabel (7-phase model)
| Tickets | Label | Scope |
|---|---|---|
| #107 #111 | phase-3 | 3.1 token rotation, App redirect URI |
| #109 | phase-3 | 3.2 Spot taint/tolerations |
| #103 #105 | phase-3 | 3.3 auto-pause, declared power state |
| #38 #75 #92 | phase-3 | 3.4 least-privilege IAM |
| #77 #108 | phase-3 | 3.6 vulnerability management |
| #106 | phase-3 | 3.7 path-aware CI |
| #79 | phase-3 | 3.8 remote repos (incl. Maven Central, the real 429 source) |
| #20 | phase-3 | 3.12 Binary Authorization |
| #104 | phase-4 | operability (dashboard) |
| #56 | phase-6 | cost |
| #110 #113 | phase-6 | edge (webhook behind IAP, TLS) |
| #112 | phase-6 | resilience (teardown drill) |

## Exit gate
| Gate | Proof |
|---|---|
| S1 | an unsigned image and an unsafe pod are both rejected at admission |
| S2 | every running digest has a verifiable SBOM and provenance attestation |
| S3 | a secret rotates without a redeploy; no secret values in Git or state |
| S4 | STRICT mTLS proven; AuthorizationPolicy denies work |
| S5 | default-deny NetworkPolicy proven |
| S6 | IAM matrix: no basic roles, no container.admin, 0 SA keys, Recommender clean |
| S7 | 0 untriaged alerts, SLA (Critical 7 d, High 30 d), Dependabot + Scorecard on 3 repos |
| S8 | credentials valid > 30 days with monitor green, auto-pause ran, 36 incidents with merged RCAs |

## Known risks (decided in the named task)
- 3.15: enabling network-policy enforcement on an existing GKE Standard cluster recreates nodes (P5 allowlist).
- 3.13 -> 3.18: Istio sidecar init needs NET_ADMIN, which PSA restricted rejects -> Istio CNI.
- 3.17: Vault HA needs 3 replicas; DEV runs 1 with KMS auto-unseal (documented deviation).
- 3.2: mesh + observability need a capacity re-baseline (ADR-0019) before install.
- 3.4: review the roles held by the default compute service account.

## Plan deviations (recorded, not hidden)
- D-P3-01: the 9 master drills run inside their tasks; 3.21 becomes a blind game day + RCA review.
- D-P3-02: 36 production issues (27 P3-INC + 9 drills); S8 updated; estimate 20-26 h -> 29-35 h.
- D-P3-03: 3.8 also adds a Maven Central remote repo, because #79 is a Maven 429, not Docker Hub.
- D-P3-04: runner H1 split into H1a (3.0 kickoff) and H1b (3.1 rotation + issues 1-3).

## Unplanned events
- OPS-01 (closed): H0 preflight stopped on an empty gcloud core/account. Record: docs/incidents/OPS-01.md.
- OPS-02 (watch): no scheduled terraform-drift-dev run was visible at 08:04 UTC on 2026-12-01.

## Lessons
- P3-L1: verify runner files by checksum, not only by line count.
- P3-L2: an ACTIVE account in `gcloud auth list` does not mean core/account is set.
