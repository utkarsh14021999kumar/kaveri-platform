# Phase 3 production-issue catalog (36)

Every issue: `[INCIDENT n/36]` ticket -> rollback draft PR prepared -> inject by PR (DEV only)
-> detect -> diagnose (hypothesis first) -> fix by PR -> verify -> RCA merged (docs/incidents/<ID>.md).
Sev-1 whole app/pipelines down | Sev-2 one service down or control bypassed | Sev-3 degraded | Sev-4 hygiene.

| # | ID | Issue | Task | Sev | Runner |
|---|---|---|---|---|---|
| 1 | P3-INC-01 | Automation 401 after rotation (credential override) | 3.1 | 3 | H1b |
| 2 | P3-INC-02 | New PAT missing a permission (403) | 3.1 | 3 | H1b |
| 3 | #30 | Credential rotation failure (Sonar unauthorized) | 3.1 | 2 | H1b |
| 4 | P3-INC-03 | Pods Pending after Spot taint | 3.2 | 2 | H2 |
| 5 | P3-INC-04 | Scale-up blocked: max node group size | 3.2 | 3 | H2 |
| 6 | P3-INC-05 | Auto-pause schedule silently stopped | 3.3 | 2 | H2 |
| 7 | P3-INC-06 | Pauser identity permission denied | 3.3 | 3 | H2 |
| 8 | P3-INC-07 | Image push denied after least-privilege role | 3.4 | 2 | H3 |
| 9 | P3-INC-08 | Add-ons apply blocked by RBAC escalation check | 3.4 | 3 | H3 |
| 10 | P3-INC-09 | Workload Identity getAccessToken denied | 3.5 | 2 | H3 |
| 11 | #34 | Sonar quality gate failure | 3.6 | 3 | H4 |
| 12 | P3-INC-10 | Required check never reported (paths filter) | 3.7 | 2 | H4 |
| 13 | P3-INC-11 | Shared proto change shipped stale services | 3.7 | 2 | H4 |
| 14 | P3-INC-12 | Dependabot runs get no Actions secrets | 3.20 | 4 | H4 |
| 15 | P3-INC-27 | Workflow injection from untrusted PR text | 3.20 | 2 | H4 |
| 16 | #36 | Registry permission denied (ImagePullBackOff 403) | 3.8 | 2 | H5 |
| 17 | #35 | Trivy critical vulnerability blocks CI | 3.9 | 2 | H5 |
| 18 | P3-INC-13 | CrashLoop after distroless / non-root | 3.9 | 2 | H5 |
| 19 | P3-INC-14 | Attestation step gets no OIDC token | 3.10 | 3 | H5 |
| 20 | P3-INC-15 | cosign identity mismatch | 3.11 | 2 | H5 |
| 21 | P3-INC-16 | Binary Authorization blocks system images | 3.12 | 1 | H6 |
| 22 | P3-INC-17 | Kyverno webhook outage blocks deploys | 3.13 | 1 | H7 |
| 23 | P3-INC-18 | Pod Security restricted rejects workloads | 3.13 | 2 | H7 |
| 24 | P3-INC-19 | kubeconform has no CRD schemas | 3.14 | 4 | H7 |
| 25 | P3-INC-20 | Default-deny breaks DNS | 3.15 | 1 | H7 |
| 26 | P3-INC-21 | LB 502: health-check ranges blocked | 3.15 | 1 | H7 |
| 27 | #42 | Secret Manager access denied (ESO) | 3.16 | 2 | H8 |
| 28 | P3-INC-22 | Rotated secret not picked up by the app | 3.16 | 2 | H8 |
| 29 | #41 | Secret exposed in GitHub | 3.16 | 1 | H8 |
| 30 | #43 | Vault auth failure | 3.17 | 2 | H8 |
| 31 | P3-INC-23 | Vault sealed: KMS decrypt denied | 3.17 | 1 | H8 |
| 32 | #44 | Istio mTLS failure | 3.18 | 1 | H9 |
| 33 | P3-INC-24 | RBAC: access denied (AuthorizationPolicy) | 3.18 | 2 | H9 |
| 34 | P3-INC-25 | Sidecar init blocked by Pod Security | 3.18 | 2 | H9 |
| 35 | #45 | Public bucket | 3.19 | 1 | H10 |
| 36 | P3-INC-26 | Data Access audit logs missing in an investigation | 3.19 | 2 | H10 |
