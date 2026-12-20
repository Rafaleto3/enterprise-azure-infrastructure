# Lab evidence — 2026-12-20
This independently implemented personal portfolio lab is not commercial production experience. The detailed evidence is in [LIVE_DEPLOYMENT_JOURNAL.md](LIVE_DEPLOYMENT_JOURNAL.md). Raw logs/state are private.

| Test | Expected behavior | Actual result |
|---|---|---|
| Terraform validate | Pass | PASS in Cloud Shell |
| Terraform mock tests | Pass | PASS — 1 passed, 0 failed |
| Authenticated Terraform plan | Reviewed lab-only resources | PASS on retry — 22 add, 0 change, 0 destroy |
| Initial apply | Successful | PARTIAL: 18 resources saved in state; VM rejected with Azure HTTP 409 SkuNotAvailable |
| First corrective action | Resolve Graph token timeout | PASS following fresh Cloud Shell session |
| VM capacity recovery | Select compatible SKU and review remaining changes | PASS — F1als_v7; recovery apply exit 0, 4 added, 1 changed, 0 destroyed; 22 entries in state |
| Key Vault controls | RBAC, public access blocked, approved private endpoint, soft delete/purge protection | PASS — observed in Azure Portal |
| Storage controls | Public and anonymous access blocked, shared key disabled, HTTPS/TLS 1.2, approved private endpoint | PASS — observed in Azure Portal |
| NSG inbound security | Explicit deny, attached to lab subnet | PASS — observed in Azure Portal, priority 4096 |
| Blob diagnostic setting | Azure operation succeeds | PASS — Azure Activity Log and Terraform result |
| VM provisioning and status | Provisioning succeeded, VM running, agent Ready | PASS — Azure CLI instance view |
| Live verification script | Assertions pass | PASS — VerifyExit=0 |
| VM private connectivity and managed identity data-plane access | Confirm from running VM | PASS — Key Vault 10.40.2.4 and Blob Storage 10.40.2.5; both private DNS, managed-identity tokens acquired and list requests HTTP 200; GuestCommandExit=0 |
| CPU alert configuration | Enabled | PASS — Azure CLI |
| VM public IP | No public address | PASS — null; private IP 10.40.1.4 |
| VM metrics | Non-null CPU readings | PASS — 10.7%, 1.725%, 0.36% over three minutes |
| Key Vault/Blob audit-log delivery | Confirm events in Log Analytics | BLOCKED/UNVERIFIED — CLI extension prompts and direct Logs API timeouts, exit 124 |
| CPU alert firing and notifications | Demonstrate threshold and delivery | NOT TESTED — no action group |
| Cost control | Deallocate VM after testing and retain lab resources | PASS — CLI VM deallocated, independently confirmed in Portal; other resources still billable |

In addition to configuration checks, actual in-VM private reachability and managed-identity read/list authorization passed. Alert triggering/notification and log ingestion are separate tests. Never commit credentials, IDs, public state files or sensitive/raw screenshots.
