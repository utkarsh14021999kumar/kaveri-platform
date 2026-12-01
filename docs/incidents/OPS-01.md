# RCA OPS-01 - H0 preflight stopped: gcloud core/account empty

| Field | Value |
|---|---|
| Type | real event (unplanned) - not counted in the 36 |
| Severity | sev-4 (no change made; delay only) |
| Ticket | #114 |
| Date | 2026-12-01 |

## Summary
Runner H0 stopped at preflight: `gcloud config get-value account` was empty, although
`gcloud auth list` showed the operator account ACTIVE and an access token could be printed.
## Root cause
Cloud Shell supplies credentials itself, so `gcloud auth list` shows an active account even when
the `core/account` property of the active configuration is unset (fresh Cloud Shell VM).
Runners read the property, not the implicit credential.
## Detection
Runner preflight (lesson P2-38), before any change.
## Resolution
`gcloud config set account utkarsh.gcplearning@gmail.com`; H0 re-run: all checks PASS.
## Prevention
- P3-L2 is printed by every runner preflight failure message.
- P3-L1: runner files are verified by checksum (the H0 paste looked scrambled; checksums proved it intact).
