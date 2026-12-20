# Lab evidence — 2026-12-20
This independently implemented personal portfolio lab is not commercial production experience. The detailed evidence is in [LIVE_DEPLOYMENT_JOURNAL.md](LIVE_DEPLOYMENT_JOURNAL.md). Raw logs/state are private.

| Test | Expected behavior | Actual result |
|---|---|---|
| Terraform validate | Pass | PASS in Cloud Shell |
| Terraform mock tests | Pass | PASS — 1 passed, 0 failed |
| Authenticated Terraform plan | Reviewed lab-only resources | PASS on retry — 22 add, 0 change, 0 destroy |
| Initial apply | Successful | PARTIAL: 18 resources saved in state; VM rejected with Azure HTTP 409 SkuNotAvailable |
| First corrective action | Resolve Graph token timeout | PASS following fresh Cloud Shell session |
| VM capacity recovery | Select compatible SKU and review remaining changes | IN PROGRESS — selected F1als_v7 based on SKU and quota checks |
| Key Vault controls | RBAC, public access blocked, approved private endpoint, soft delete/purge protection | PASS — observed in Azure Portal |
| Storage controls | Public and anonymous access blocked, shared key disabled, HTTPS/TLS 1.2, approved private endpoint | PASS — observed in Azure Portal |
| NSG inbound security | Explicit deny, attached to lab subnet | PASS — observed in Azure Portal, priority 4096 |
| Blob diagnostic setting | Azure operation succeeds | PASS — Azure Activity Log and Terraform result |
| VM private connectivity and managed identity data-plane access | Confirm from running VM | PENDING |
| CPU alert configuration, metrics and log delivery | Confirm results | PENDING |
| Cost control | Deallocate VM after testing and retain only approved demo resources | PENDING |

These checks validate observed configuration only, not successful private reachability or alert delivery. Never commit credentials, IDs, public state files or sensitive/raw screenshots.
