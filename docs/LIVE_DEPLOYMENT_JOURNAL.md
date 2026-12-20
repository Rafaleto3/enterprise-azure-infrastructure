# Live Azure lab deployment journal

**Date:** 2026-12-20  
**Scope:** Authorized personal portfolio lab; not a customer or production workload.  
**Evidence status:** Live provisioning completed successfully; control-plane verification passed. Runtime data-plane verification passed for both services, actual VM CPU metrics were retrieved, and VM deallocation was verified. Audit-log ingestion and alert firing remain unverified.

## Shared preparation

- The Azure subscription was verified as enabled. A dedicated Standard LRS Azure Files share was provisioned and verified mounted in Cloud Shell to preserve Terraform state between sessions.
- Cloned all three public project repositories into Cloud Shell; executed `terraform init`, `terraform validate`, and `terraform test` for each. Raw logs and Terraform plan/state files remain private; this journal contains only sanitized results.
- Required resource provider registrations initially were missing. With authorization, submitted registration for Compute, Network, Key Vault, Operational Insights, Insights, Managed Identity, App and Container Registry. Initial verification showed Insights and Managed Identity registered; the other six were registering. After reconnecting Cloud Shell, all eight registrations were verified as `Registered`.
- Budget target: USD 40/month for the labs; use small resources, deallocate test compute and scale the demo to zero when idle. A budget target is not an enforced spending cap.

## Execution results

| Step | Observed result |
|---|---|
| Terraform provider initialization / validation | PASS |
| Mock security plan | PASS — 1 passed, 0 failed |
| Authenticated Terraform plan | INITIAL FAIL; RETRY PASS — 22 add, 0 change, 0 destroy |
| Live infrastructure apply | PARTIAL FAILURE — 18 resources in state, exit code 1, VM SKU unavailable |
| Recovery plan with compatible SKU | PASS — 4 add, 1 change, 0 destroy, exit 0 |
| Recovery apply | PASS — 4 added, 1 changed, 0 destroyed; exit 0; 22 resources in state |
| Live Azure Portal security configuration checks | PASS — portal and Azure CLI |
| Live verification script | PASS — exit 0; VM agent Ready, VM running; two endpoints Succeeded; CPU alert enabled |
| Private DNS and managed-identity data-plane test | PASS — both services resolved to private IPs and returned HTTP 200; Run Command exit 0 |
| VM public IP | PASS — null; private IP 10.40.1.4 |
| CPU telemetry | PASS — three non-null one-minute Azure Monitor CPU readings |
| Audit-log delivery | BLOCKED/UNVERIFIED — both extension-based queries and direct API timed out (exit 124) |
| VM deallocation | PASS — CLI 'VM deallocated', Portal 'Stopped (deallocated)' |

### Incident 01 — Microsoft Graph authentication timeout

The Azure CLI could read the subscription and register resource providers, but the authenticated Terraform plan failed while the AzureRM provider attempted to acquire a Microsoft Graph token to parse account claims. Redacted error excerpt:

```
Error: building account: could not acquire access token to parse claims
ERROR: Timeout waiting for token from portal. Audience: https://graph.microsoft.com/
```

**Diagnosis:** ARM access alone did not prove Graph authorization. Terraform validated offline because provider initialization and mock planning do not require a live Graph token.

**Corrective action:** The first session remained at device sign-in. Reopened the Azure portal and established a fresh Cloud Shell session. The Graph token-acquisition check succeeded (only the expiration timestamp was displayed). Confirmed the intended enabled subscription and all eight provider registrations. Retried the Terraform plan: exit code 0; 22 resources to add, zero to change, zero to destroy. Inspected resource actions and confirmed a new East US lab resource group, Standard_B1s VM, and 0.1 GB/day Log Analytics cap. Initiated `terraform apply` using the saved, reviewed plan. The first apply partially succeeded; see Incident 02.

**Separate provider maintenance finding:** Validation emitted a deprecation warning for the Key Vault RBAC property; the pinned provider still accepted the configuration. Review the replacement property before a future provider major-version upgrade.

### Incident 02 — Subscription/region VM SKU availability

The first live Terraform apply returned exit code 1. The Azure API rejected the selected Linux VM size with HTTP 409 `SkuNotAvailable` (Standard_B1s in East US). Azure nevertheless provisioned 18 of the 22 planned Terraform resources, confirmed by `terraform state list`. The resource group, NSG, VNet, subnets, NIC, storage account, Log Analytics workspace, Key Vault, private endpoints, private DNS zones/links and service diagnostic settings were created. The portal independently showed the resource group and an Activity Log success for a diagnostic setting. Key Vault took 5 minutes 32 seconds to finish; the delay was not itself a final failure.

**Diagnosis and recovery:** `az vm list-skus --location eastus --resource-type virtualMachines --size Standard_B --all` showed B1s, B1ms and B2s marked NotAvailableForSubscription. The listed B-series v2 alternatives had zero vCPU family quota. Compared SKU restrictions and regional/family quota using `az vm list-skus` and `az vm list-usage`. Selected Standard_F1als_v7 (1 vCPU/2 GiB; x64 Gen2-compatible, no listed restriction and 10 unused family vCPUs) for short testing, with VM deallocation afterward to control costs. Changed only the VM-size input and initiated a fresh plan against the existing Terraform state; no existing lab resources were manually deleted or recreated. The recovery plan succeeded (exit 0): four creations (VM, CPU alert, two resource-scoped reader role assignments), one in-place change to the existing blob diagnostic setting, and zero deletions. The plan inspection confirmed the in-place change merely sets `log_analytics_destination_type` to `Dedicated` while retaining the same workspace. Applied the saved reviewed recovery plan. The replacement VM completed creation in 49 seconds, and both scoped role assignments completed creation in 23–24 seconds. The monitoring alert completed after 2 minutes. Terraform reported `Apply complete! Resources: 4 added, 1 changed, 0 destroyed.` Exit code 0; Terraform state contained 22 entries. The original 18 provisioned resource entries were preserved.

Reference: [Microsoft's SKU availability troubleshooting guide](https://learn.microsoft.com/en-us/azure/azure-resource-manager/troubleshooting/error-sku-not-available).

## Live Azure Portal security evidence — 2026-12-20

The following were directly inspected in the actual deployed lab (not inferred from Terraform code):

| Check | Observed configuration | Result |
|---|---|---|
| Key Vault public network access | Disabled | PASS |
| Key Vault permission model | Azure RBAC | PASS |
| Key Vault soft delete and purge protection | Both enabled | PASS |
| Key Vault private endpoint connection | Approved | PASS |
| Storage account provisioning state | Succeeded | PASS |
| Storage public network and blob anonymous access | Both disabled | PASS |
| Storage shared key authentication | Disabled | PASS |
| Storage REST secure transfer and minimum TLS | Enabled / TLS 1.2 | PASS |
| Storage blob private endpoint connection | Approved | PASS |
| Azure resource-group Activity Log | Successful diagnostic-setting operation | PASS |
| Network security group | One subnet association; custom DenyUnsolicitedInbound rule at priority 4096, all ports/protocols/source/destination, action Deny | PASS |

These are control-plane/configuration observations, not a substitute for connecting from the private VM, resolving private DNS or successfully performing a managed identity data-plane request. A trusted Microsoft service firewall bypass is shown as enabled on the vault; service authorization is still required. Blob versioning and blob soft deletion are not enabled in this minimal lab. These are useful future hardening improvements.

## Live CLI verification — 12:22:53 UTC

Executed `bash scripts/verify.sh` against the actual lab, then queried VM instance view. The recorded output (resource identifiers removed):

```text
22
PASS: storage, vault, passwordless VM and deny-inbound checks
Private endpoints: Succeeded (2)
CPU metric alert enabled: True
VerifyExit=0
VM agent: Ready
VM provisioning: Succeeded
VM power state: Running
```

An internal VM Run Command test was submitted to query private DNS and make read-only Key Vault and Blob Storage requests using system-assigned managed identity. It prints only DNS results, token acquisition success and HTTP status; no token or secret value is logged. The Run Command extension reported `Enable succeeded`. Actual captured output (no credentials or secret values):

```text
Key Vault DNS ['10.40.2.4'] private True
Key Vault managed identity token received
Key Vault data-plane HTTP 200
Blob Storage DNS ['10.40.2.5'] private True
Blob Storage managed identity token received
Blob Storage data-plane HTTP 200
GuestCommandExit=0
```

**Method and interpretation:** Python resolved each service's normal public hostname from the VM. Azure Private DNS returned the private endpoint IPs on the lab endpoint subnet. The VM requested separate short-lived access tokens from Azure Instance Metadata Service for the vault and storage audiences; tokens were not printed. It used HTTPS GET against the vault's secrets listing endpoint and the storage account's container listing endpoint, printing only status codes. Both returned 200, demonstrating private DNS resolution, network reachability and authorized read/list access. This does not prove write access (intentionally not exercised), the existence of secrets or blobs, or full production readiness. No public ingress, new credentials, or access to other resources were required.

## Monitoring and post-test cost controls

- NIC reported private IP `10.40.1.4` and public IP `null`. Both private endpoint connections returned `Succeeded` and `Approved`.
- The Azure Monitor metric alert was enabled. `az monitor metrics list` returned actual Percentage CPU one-minute average observations: 10.7% at 12:20 UTC, 1.725% at 12:21 UTC, 0.36% at 12:22 UTC. Alert firing and notification delivery were **not** tested.
- `az vm deallocate --no-wait` returned exit 0; follow-up CLI instance view returned `VM deallocated`, independently confirmed by the Azure Portal showing `Stopped (deallocated)`. Compute was deallocated after testing to limit costs; no lab resources were destroyed. Disks, private endpoints, storage and other retained services may still accrue charges. Actual monthly spend has not been verified.

### Incident 03 — Log Analytics query tooling and timeout

The Cloud Shell `az monitor log-analytics query` command required an additional CLI extension. Both queries expired after 40 seconds (exit 124) at the extension-install prompt. Retried via the direct Azure Logs API using `az rest`, submitting a read-only aggregated audit count for the lab workspace. That request also expired after 35 seconds (exit 124) with no result. This is **not** evidence that log delivery failed or succeeded. Diagnostic-setting creation and Azure Monitor metric retrieval were verified independently. Follow-up: use the portal workspace Logs or refresh the Logs API authentication, check ingestion latency and rerun the scoped KQL queries in `monitoring.kql`. No access restrictions were weakened to force a pass.

## Interview discussion

Explain why Terraform follows plan → review → apply, how isolated VNets, private endpoints, NSGs, RBAC, Key Vault and managed identity contribute to least privilege, and how you diagnosed a difference between an Azure Resource Manager response and a Graph token-acquisition failure. Be precise: the authentication correction, successful plan retry, VM SKU recovery and completed live provisioning are verified; the two private service data-plane read/list tests also passed. Discuss checking regional capacity and subscription family quota before deployment, and why rerunning a reviewed plan against preserved Terraform state is safer than starting over.

## Next evidence to collect

- Recheck audit-log ingestion through the workspace Logs blade after refreshing authorization and allowing for telemetry latency.
- Alert firing and notification delivery were not tested; an action group is not configured.
- Review retained-resource costs against the $40/month portfolio target before enabling the next lab. Start the VM only for demonstrations.
