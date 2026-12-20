# Live Azure lab deployment journal

**Date:** 2026-12-20  
**Scope:** Authorized personal portfolio lab; not a customer or production workload.  
**Evidence status:** In progress. Configuration validation and mocked tests are not evidence of a successful live provisioning operation.

## Shared preparation

- The Azure subscription was verified as enabled. A dedicated Standard LRS Azure Files share was provisioned and verified mounted in Cloud Shell to preserve Terraform state between sessions.
- Cloned all three public project repositories into Cloud Shell; executed `terraform init`, `terraform validate`, and `terraform test` for each. Raw logs and Terraform plan/state files remain private; this journal contains only sanitized results.
- Required resource provider registrations initially were missing. With authorization, submitted registration for Compute, Network, Key Vault, Operational Insights, Insights, Managed Identity, App and Container Registry. Initial verification showed Insights and Managed Identity registered; the other six were registering. Final registration verification is pending.
- Budget target: USD 40/month for the labs; use small resources, deallocate test compute and scale the demo to zero when idle. A budget target is not an enforced spending cap.

## Execution results

| Step | Observed result |
|---|---|
| Terraform provider initialization / validation | PASS |
| Mock security plan | PASS — 1 passed, 0 failed |
| Authenticated Terraform plan | FAILED before Azure resource provisioning |
| Live infrastructure apply and runtime validation | NOT RUN |

### Incident 01 — Microsoft Graph authentication timeout

The Azure CLI could read the subscription and register resource providers, but the authenticated Terraform plan failed while the AzureRM provider attempted to acquire a Microsoft Graph token to parse account claims. Redacted error excerpt:

```
Error: building account: could not acquire access token to parse claims
ERROR: Timeout waiting for token from portal. Audience: https://graph.microsoft.com/
```

**Diagnosis:** ARM access alone did not prove Graph authorization. Terraform validated offline because provider initialization and mock planning do not require a live Graph token.

**Corrective action:** Initiated an interactive Azure CLI login scoped to Microsoft Graph through the official device sign-in flow. User approval is required; success is not yet verified. Next, confirm the Azure account and tenant, recheck provider registrations, retry the plan, inspect the planned resources and cost implications, and apply only the approved lab plan.

**Separate provider maintenance finding:** Validation emitted a deprecation warning for the Key Vault RBAC property; the pinned provider still accepted the configuration. Review the replacement property before a future provider major-version upgrade.

## Interview discussion

Explain why Terraform follows plan → review → apply, how isolated VNets, private endpoints, NSGs, RBAC, Key Vault and managed identity contribute to least privilege, and how you diagnosed a difference between an Azure Resource Manager response and a Graph token-acquisition failure. Be precise: the authentication correction is pending verification; do not claim a VM, private endpoint or monitoring alert worked until the live tests are recorded.

## Next evidence to collect

- Plan resource action inventory and successful apply summary (sanitized).
- VM power state and private networking assertions; private DNS / Private Link resolution; managed identity and data-access checks; diagnostic settings and log evidence.
- Budget and post-test action: deallocate or remove billable lab resources as appropriate.
