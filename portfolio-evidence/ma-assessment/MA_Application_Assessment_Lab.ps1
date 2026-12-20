# Synthetic M&A application rationalization and migration planning.
param([string]$OutputDirectory = "$PSScriptRoot/evidence-ma")
$ErrorActionPreference='Stop'
New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
$inventory=@(
 [pscustomobject]@{App='Policy SharePoint';Platform='SharePoint';Owner='Compliance';Active=$true;Criticality='High';Dependency='Entra groups';Disposition='Migrate';Gate='Owner signoff, permission diff'},
 [pscustomobject]@{App='Purchase approvals';Platform='Power Automate';Owner='Finance';Active=$true;Criticality='High';Dependency='Approval owners and connectors';Disposition='Recreate';Gate='Test routing, UAT, rollback'},
 [pscustomobject]@{App='Legacy scheduling';Platform='Custom';Owner='Operations';Active=$true;Criticality='High';Dependency='ERP connector';Disposition='Retain temporarily';Gate='Dependency mapping and expiry date'},
 [pscustomobject]@{App='Old survey';Platform='Microsoft Forms';Owner='HR';Active=$false;Criticality='Low';Dependency='Archive';Disposition='Retire';Gate='Retention and approval'}
)
$inventory | Export-Csv "$OutputDirectory/application-inventory.csv" -NoTypeInformation
$inventory | Group-Object Disposition | ForEach-Object {[pscustomobject]@{Disposition=$_.Name;Count=$_.Count}} | Export-Csv "$OutputDirectory/disposition-summary.csv" -NoTypeInformation
if($inventory.Count -ne 4 -or @($inventory | Where-Object Disposition -eq 'Retain temporarily').Count -ne 1){throw 'Inventory assertion failed.'}
'PASS: four synthetic applications; four disposition decisions; one temporary-retention risk gate.'