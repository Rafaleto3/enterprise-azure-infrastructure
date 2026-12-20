# Local validation record
- Terraform CLI 1.12.2: downloaded and SHA-256 checked.
- Terraform source formatting and parse: passed (terraform fmt).
- Provider-backed terraform validate and mock plan tests: not completed here. The sandbox forbids local provider communication sockets. Run the included Terraform static validation workflow in GitHub or validate on your workstation before attempting a real plan.
- Bash scripts: syntax checked using bash -n.
- Workflow YAML parsed.
- Azure deployment, access checks, live diagnostics and resource cleanup: not executed. No Azure credentials used or billable resources provisioned.
