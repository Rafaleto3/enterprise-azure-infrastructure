# Enterprise Azure Infrastructure
A Terraform-based secure Azure infrastructure portfolio lab for Azure Administrator, Infrastructure Engineer and Cloud Engineer roles.

**Status:** Live Azure provisioning succeeded on recovery (22 Terraform resource entries, 0 destroyed). An initial VM SKU restriction was diagnosed and corrected. Actual Key Vault, private endpoint, storage, NSG, VM provision/agent, and CPU alert configuration checks passed. In-VM private DNS and managed-identity read/list tests passed for Key Vault and Blob Storage (HTTP 200 each). Actual CPU monitoring data was retrieved. The VM is stopped/deallocated after testing. Audit-log ingestion could not be verified because the CLI extension and direct Logs API queries timed out; alert firing/notification was not tested.

[Live deployment journal and troubleshooting evidence](docs/LIVE_DEPLOYMENT_JOURNAL.md) — real Azure results, failures, corrective actions and outstanding validation. This is a single-subscription lab, not a full enterprise landing zone.

**Recruiter demo:** [48-second evidence walkthrough and source links](docs/DEMONSTRATION.md).

## Architecture
[Architecture and design trade-offs](docs/ARCHITECTURE.md) | [Deployment and cleanup](docs/DEPLOYMENT.md) | [Evidence log](docs/EVIDENCE.md)

The lab provisions an isolated resource group, VNet with separate compute/private endpoint subnets, NSG, Ubuntu VM, managed identity, private Blob Storage and Key Vault, private DNS, audit diagnostics, Log Analytics and a CPU metric alert. No passwords or shared storage keys. No public inbound. No manually supplied secrets; protect Terraform state because provider-managed sensitive attributes can still be present.

## Quick start
1. Install Terraform, Azure CLI and OpenSSH. Use an authorized test subscription. You need rights to create resources and assign the two scoped RBAC roles (e.g., Contributor plus appropriate RBAC administration at the lab scope; ask your admin).
2. Generate your own SSH key, e.g. `ssh-keygen -t rsa -b 3072 -f ~/.ssh/azure-lab`. Copy only the .pub content into terraform.tfvars.
3. Before planning, check VM size availability and family quota in your region using `az vm list-skus` and `az vm list-usage`. See the [live deployment incident](docs/LIVE_DEPLOYMENT_JOURNAL.md#incident-02--subscriptionregion-vm-sku-availability). Follow [DEPLOYMENT](docs/DEPLOYMENT.md). Set private endpoints true for the networking demo; they are billable. Default no outbound access is intentionally isolated. The live lab's VM Run Command succeeded without a public IP; confirm the VM agent's availability in your own deployment before deciding whether controlled egress is required. Never open port 22 to the internet.
4. Run `bash scripts/verify.sh` from the repository. Inspect private endpoints/DNS and the VM metrics in Portal. This script verifies control-plane configuration, not end-to-end private reachability.
5. If Run Command is available, use Azure Portal > VM > Run command > RunShellScript to run `getent hosts <storage>.blob.core.windows.net` and `getent hosts <vault>.vault.azure.net`. Both should resolve to 10.40.2.x. No credentials are printed. Use your own lab names.
6. Verify logs in the workspace after approved test operations (no data is populated by Terraform); inspect [KQL](docs/monitoring.kql). The CPU rule creates an alert but does not send notifications; configure an action group if needed.
7. Record screenshots and expected/actual behaviors in [EVIDENCE](docs/EVIDENCE.md). Destroy when done; Key Vault purge protection intentionally retains the deleted vault name during retention, so use a new suffix for re-creation.

## Cost controls
VM, disk, optional IP, private endpoints, DNS, alert, storage and log ingestion can cost money. Deallocating a VM does not delete disks or endpoints. Review calculator prices for your region and use short-lived deployments; daily log quota is not a billing guarantee. No production services or public application are deployed.
## Interview points
Explain state locking, private DNS resolution, NSG rule precedence, control vs data plane, managed identity least privilege, diagnostic settings and recovery trade-offs.
## References
- https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/default-outbound-access
- https://registry.terraform.io/providers/hashicorp/azurerm/4.61.0/docs
- https://learn.microsoft.com/en-us/azure/private-link/private-endpoint-overview

Local verification results: [LOCAL_VALIDATION.md](docs/LOCAL_VALIDATION.md).
