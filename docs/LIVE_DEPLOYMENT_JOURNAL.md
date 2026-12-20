# Live Azure lab deployment journal

**Date:** 2026-12-20  
**Scope:** Authorized personal portfolio lab; not a customer or production workload.  
**Evidence status:** In progress. Configuration validation and mocked tests are not evidence of a successful live provisioning operation.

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
| Live infrastructure apply | STARTED; result pending verification |
| Runtime validation | NOT RUN |

### Incident 01 — Microsoft Graph authentication timeout

The Azure CLI could read the subscription and register resource providers, but the authenticated Terraform plan failed while the AzureRM provider attempted to acquire a Microsoft Graph token to parse account claims. Redacted error excerpt:

```
Error: building account: could not acquire access token to parse claims
ERROR: Timeout waiting for token from portal. Audience: https://graph.microsoft.com/
```

**Diagnosis:** ARM access alone did not prove Graph authorization. Terraform validated offline because provider initialization and mock planning do not require a live Graph token.

**Corrective action:** The first session remained at device sign-in. Reopened the Azure portal and established a fresh Cloud Shell session. The Graph token-acquisition check succeeded (only the expiration timestamp was displayed). Confirmed the intended enabled subscription and all eight provider registrations. Retried the Terraform plan: exit code 0; 22 resources to add, zero to change, zero to destroy. Inspected resource actions and confirmed a new East US lab resource group, Standard_B1s VM, and 0.1 GB/day Log Analytics cap. Initiated `terraform apply` using the saved, reviewed plan. Completion and runtime tests remain pending.

**Separate provider maintenance finding:** Validation emitted a deprecation warning for the Key Vault RBAC property; the pinned provider still accepted the configuration. Review the replacement property before a future provider major-version upgrade.

## Interview discussion

Explain why Terraform follows plan → review → apply, how isolated VNets, private endpoints, NSGs, RBAC, Key Vault and managed identity contribute to least privilege, and how you diagnosed a difference between an Azure Resource Manager response and a Graph token-acquisition failure. Be precise: the authentication correction and successful plan retry are verified, but provisioning and runtime behavior have not yet been verified.

## Next evidence to collect

- Plan resource action inventory and successful apply summary (sanitized).
- VM power state and private networking assertions; private DNS / Private Link resolution; managed identity and data-access checks; diagnostic settings and log evidence.
- Budget and post-test action: deallocate or remove billable lab resources as appropriate.
