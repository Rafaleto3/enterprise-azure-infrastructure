# Azure/Microsoft 365 document-platform integration — offline readiness lab

A fictional SaaS document platform integration emulates the release readiness needs of a cloud engineer contract. It does not represent a NetDocuments deployment or direct customer engagement.

Run:
```powershell
pwsh -File ./Azure_M365_Migration_Lab.ps1
```

Evidence: six simulated readiness checks; a CSV lists owners and results; a JSON gate identifies two blockers (Graph permission approval and endpoint pilot validation), so release is held. The script asserts the expected disposition.

Proposed authorized test plan:
- Entra enterprise application: SAML/OIDC metadata, MFA and CA test account, sign-in logs, and rollback configuration.
- Graph application registration: identify minimal permissions, admin consent owner, and secret/certificate rotation.
- M365 and endpoint: test an approved Outlook add-in and Intune deployment with a pilot group; validate uninstall.
- Migration and acceptance: map dependencies, test access, obtain UAT sign-off, verify mail integration, record incidents and rollback.
- Production change requires owner approval, least privilege, and successful end-to-end UAT.

No Graph API, Intune, Outlook, NetDocuments, live tenant, or customer deployment was executed in this offline sample. It demonstrates the engineering decision process, not product administration or years of experience.