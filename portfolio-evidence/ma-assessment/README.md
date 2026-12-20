# Microsoft 365 / Power Platform acquisition assessment — offline sample

This synthetic assessment aligns with Liberty State's M&A Integration Solution Architect opportunity (LSC-1214-01). It applies a structured discovery and rationalization approach; it does not claim actual M&A architecture, Dynamics production development, or prior client work.

Run:
```powershell
pwsh -File ./MA_Application_Assessment_Lab.ps1
```

Outputs: application inventory, owner, dependencies, criticality, recommended disposition and acceptance gate; disposition summary. The script validates its synthetic fixture.

Delivery sequence: discover owners and dependencies, classify business criticality, capture identity/security and retention needs, map target tenant, decide disposition, plan migration wave, agree UAT/rollback, validate closure.

Additional work before Dynamics architect/developer applications: implement a real authorized developer-environment Dataverse solution, demonstrate solution packaging and ALM, a model-driven app, Power Automate workflow, C# plugin, and a Copilot Studio agent with sanitized tests. None is represented as completed here.