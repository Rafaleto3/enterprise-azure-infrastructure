# Offline cloud/M365 integration readiness lab; no cloud calls or client data.
param([string]$OutputDirectory = "$PSScriptRoot/evidence-cloud")
$ErrorActionPreference='Stop'
New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
$checks=@(
 [pscustomobject]@{Domain='Identity';Check='SSO metadata documented';Passed=$true;Owner='Identity'},
 [pscustomobject]@{Domain='Identity';Check='MFA and CA test';Passed=$true;Owner='Identity'},
 [pscustomobject]@{Domain='Graph';Check='Least-privilege permission approval';Passed=$false;Owner='Security'},
 [pscustomobject]@{Domain='Endpoint';Check='Intune pilot package validation';Passed=$false;Owner='Endpoint'},
 [pscustomobject]@{Domain='Mail';Check='Outlook add-in UAT';Passed=$true;Owner='Messaging'},
 [pscustomobject]@{Domain='Release';Check='Rollback owner and recovery steps';Passed=$true;Owner='Operations'}
)
$checks | Export-Csv "$OutputDirectory/readiness-checks.csv" -NoTypeInformation
$open=@($checks | Where-Object {-not $_.Passed})
$decision=if($open.Count -gt 0){'HOLD'}else{'PROCEED'}
[pscustomobject]@{Scope='Synthetic offline fixture';Decision=$decision;Total=$checks.Count;Passed=($checks.Count-$open.Count);Open=$open.Count;OpenChecks=($open.Check -join '; ');LiveTenant=$false} | ConvertTo-Json | Set-Content "$OutputDirectory/release-gate.json" -Encoding utf8
if($decision -ne 'HOLD' -or $open.Count -ne 2){throw 'Incorrect gate decision.'}
'PASS: 6 simulated checks; 4 pass; 2 open; release held.'