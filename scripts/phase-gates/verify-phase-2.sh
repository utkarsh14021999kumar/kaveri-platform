#!/usr/bin/env bash
# KAVERI Phase 2 exit gate X1-X8 - live, read-only verification. Exits non-zero if any criterion fails.
set -uo pipefail
O=utkarsh14021999kumar; P=vibrant-chain-514216-p4; Z=asia-south1-a; C=kaveri-dev-gke; R="$O/kaveri-platform"
ok=0; bad=0
chk(){ local id=$1 d=$2; shift 2; if "$@" >/dev/null 2>&1; then echo "PASS $id $d"; ok=$((ok+1)); else echo "FAIL $id $d"; bad=$((bad+1)); fi; }
closed(){ [ "$(gh issue view "$1" -R "$R" --json state -q .state)" = CLOSED ]; }
job(){ gh run view "$2" -R "$1" --json jobs -q ".jobs[] | select(.name | startswith(\"$3\")) | .conclusion"; }
x1(){ [ "$(gcloud container clusters describe $C --zone $Z --project $P --format='csv[no-heading](location,privateClusterConfig.enablePrivateNodes,status)')" = "$Z,True,RUNNING" ]; }
x2(){ [ "$(job "$R" 46297809945 'Pause DEV')" = success ] && [ "$(job "$R" 46355789067 'Apply DEV')" = success ] && \
      [ "$(gcloud artifacts repositories describe kaveri-dev-docker --location asia-south1 --project $P --format=json | jq -r '.cleanupPolicyDryRun // false')" = false ]; }
x3(){ git -C "$HOME/kaveri-platform" cat-file -e origin/main:docs/runbooks/state-recovery.md; }
x4(){ local id; id=$(gh run list -R "$O/kaveri-boutique" -w ci.yml -b main -s success -L 1 --json databaseId -q '.[0].databaseId'); \
      [ "$(job "$O/kaveri-boutique" "$id" release-digests)" = success ] && [ "$(job "$O/kaveri-boutique" "$id" promote-dev)" = success ]; }
x5(){ local a; for a in kaveri-dev-root kaveri-dev-platform kaveri-dev-boutique; do \
      [ "$(kubectl -n argocd get app $a -o jsonpath='{.status.sync.status}/{.status.health.status}')" = Synced/Healthy ] || return 1; done; }
x6(){ gcloud iam service-accounts get-iam-policy kaveri-terraform-deployer@$P.iam.gserviceaccount.com --format=json | \
      jq -e '[.bindings[].members[]] | length == 1 and (.[0] | endswith(":environment:dev"))' && \
      [ "$(gh run view 46559478654 -R "$R" --json conclusion -q .conclusion)" = success ] && closed 86 && closed 93; }
x7(){ [ "$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 http://136.82.88.109/)" = 200 ] && closed 94; }
x8(){ git -C "$HOME/kaveri-platform" show origin/main:.github/workflows/terraform-apply-dev.yml | grep -q "event_name == 'push'" && \
      [ "$(gh run list -R "$R" -w terraform-drift-dev.yml -L 1 --json conclusion -q '.[0].conclusion')" = success ] && \
      [ "$(kubectl -n argocd get cm argocd-cm -o jsonpath='{.data.timeout\.reconciliation}')" = 60s ] && closed 96 && closed 100; }
chk X1 "Governed DEV infra: zonal private GKE (asia-south1-a), RUNNING" x1
chk X2 "Cost control: pause + resume proven, registry retention enforced" x2
chk X3 "Recovery: state-recovery runbook on main (drill 2.10)" x3
chk X4 "App CI supply chain: latest main CI incl. release-digests + promote-dev" x4
chk X5 "GitOps: root/platform/boutique Synced/Healthy" x5
chk X6 "Least privilege: deployer only from env dev, WI check, scoped promotion App" x6
chk X7 "End-to-end delivery: http://136.82.88.109/ = 200, promotion + rollback drill (#94)" x7
chk X8 "Operations automation: auto-apply on merge, drift detection, Argo 60 s, Kind spike" x8
echo "RESULT: $ok passed, $bad failed"
[ "$bad" -eq 0 ]
