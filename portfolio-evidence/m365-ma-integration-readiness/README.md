# Microsoft 365 M&A integration readiness | portfolio case

> **Synthetic planning lab:** This is a fictional acquisition, not an actual client engagement, Microsoft tenant assessment, live migration, employer endorsement, or proof of prior architecture experience. All application names, roles, decisions, controls, and measures below are simulated. No real customer data, credentials, or cloud resources were used. The Python validator checks the decision register; it does not validate Microsoft 365 configuration.

## Executive decision

A fictional acquiring company ("Northstar") buys a regional logistics operator ("Harbor"). Dispatch and customer notifications must continue; finance cannot lose shipment proof and invoice data. Day-1 business continuity takes precedence over a single consolidated tenant. Proposed disposition: 3 migrations, 1 recreation, 1 re-platform, 1 refactor, 1 retention, 1 replacement, 1 retirement. Nine work items, twelve dependency edges, five critical items and six unresolved gates produce **HOLD**. This is a recommendation to complete discovery and rehearsals, not authorization to migrate.

## 1 | Discovery inventory

Numbers are scenario inputs only. Ask each owner to validate actual licensing, counts, criticality, data class, source/target tenant, dependencies and availability. All named owners are functional roles, not real personnel.

| ID | Application / workflow | Business owner | Data / integration | Decision | Wave |
|---|---|---|---|---|---|
| A01 | Microsoft Entra ID identities and groups | Identity lead | Fictional users, group membership and app assignments | Migrate identity mapping and re-establish approved access | 1 |
| A02 | Exchange Online mail | Messaging lead | Customer mail and aliases; Entra and mail routing | Migrate with approved coexistence and routing | 2 |
| A03 | SharePoint Online shipment library | Dispatch lead | Fictional POD documents, metadata, versioning, access | Migrate with permission reconciliation | 2 |
| A04 | Power Automate POD approval | Finance lead | SharePoint file created, review, notify approved recipients | Recreate target connections and approval history approach | 3 |
| A05 | Legacy shipment Access database | Operations lead | Fictional shipment ID, status, invoice-ready flag | Re-platform proposed to Dataverse, pending schema validation | 3 |
| A06 | Power Apps customer intake | Customer service lead | Request form; document and data references | Refactor against target SharePoint/Dataverse | 4 |
| A07 | Carrier ERP | ERP lead | Source remains system of record for carrier orders | Retain temporarily, with documented interface boundary | 0 |
| A08 | Unmanaged mailbox tracker | Dispatch lead | Duplicate tracker and manual reconciliation | Replace with approved intake and POD process | 5 |
| A09 | Duplicate weekly export | Finance lead | Duplicate reporting dataset | Retire only after owner/reconciliation/retention approval | 6 |

### Decision rationale
The source identity directory is not assumed to transfer unchanged. Map identity records and application assignments, review access, test with approved pilot identities, and have owners review exceptions. Target group creation and user mapping are implementation work, not performed in this case. A01 precedes mail and documents; both are critical. Keep A07 functioning while target workflows are rehearsed. Power Platform flows and apps require connector, environment, owner, DLP, license and connection-reference checks rather than assuming a simple copy. A09 remains until records disposition is authorized.

### Dependency graph (arrow means prerequisite -> consumer)

```mermaid
flowchart LR
 A01["A01 Identity"] --> A02["A02 Mail"]
 A01 --> A03["A03 Documents"]
 A01 --> A05["A05 Data"]
 A02 --> A04["A04 POD approval"]
 A03 --> A04
 A03 --> A06["A06 Intake"]
 A05 --> A06
 A04 --> A08["A08 Replacement"]
 A06 --> A08
 A07["A07 Carrier ERP retained"] --> A08
 A04 --> A09["A09 Export retirement"]
 A08 --> A09
```

## 2 | Stakeholder discovery and control boundaries

| Prompt | Evidence to request (read-only/owner-provided) | Decision owner |
|---|---|---|
| What breaks dispatch at Day 1? | Shift calendar, escalation path, documented critical workflows | Operations |
| Who can access shipment proofs and why? | Group-to-library permissions and restricted records, approved data classification | Dispatch + security |
| Who owns the approval connector? | Solution inventory, connection references, service account ownership, DLP/consent and licenses | Power Platform admin |
| What if the target form cannot read historical records? | Source schema, field mappings, referential integrity and reconciliation baseline | Data lead |
| Who approves retention/destruction? | Record schedule, legal hold, regional data residency, access constraints | Legal / finance |

**Facts within simulation:** dependency graph; functional owners; proposed gates; sample disposition choices. **Assumptions to verify in a real engagement:** tenant-to-tenant migration methods and license coverage, target identities, guest/external collaboration, mail namespace and domain requirements, document volumes/versioning, legal retention, Power Platform connectors, ERP API, data residency, vendor contractual constraints and backout windows. No tenant logins, screenshots, production metrics, customer authorization or compliance assertions are represented.

## 3 | Wave plan, user acceptance and fallback

| Wave | Proposed activity / exit criterion | Rollback / continuity |
|---|---|---|
| 0 | Confirm A07 source ERP remains operational; document source owner and read/export limits | Freeze unsupported integration changes; retain source orders |
| 1 | A01: owner approves mapping; agreed pilot users authenticate and approved app memberships reconcile; no excess access | Stop before expanding pilot; restore approved source routing and access under identity lead |
| 2 | A02 + A03: mail routing/UAT and restricted library access reviewed; document count, metadata, sample permissions and versioning reconcile to agreed tolerances | Hold cutover; keep source mail/doc access and approved coexistence; reconcile pilot writes before retry |
| 3 | A04 + A05: POD approval sends one correct notification; duplicate event handling and failure path reviewed; sample schema and invoice-ready counts match | Disable target automation under change control; revert to source approval queue; reconcile any writes; do not overwrite source |
| 4 | A06: approved test users complete intake; role visibility, validation and error-handling acceptance reviewed | Pause target form; redirect to agreed existing intake |
| 5 | A08: finance and dispatch UAT replacement tracker; no duplicate approvals/notifications; source remains readable during stabilization | Return to agreed source tracker and reconcile transactions |
| 6 | A09: legal/finance confirms record retention and replacement reporting reconciles before removal | Do not retire before signoff; retain approved export or archive |

Prerequisites: change approval, restore/reconciliation rehearsal, accountable business owners and named response path. No actual rollback or cutover has occurred. Acceptance thresholds above are conceptual; actual numerical tolerances/RTO/RPO must be set by business and technical owners.

## 4 | Decision log and risk register

| Decision | Proposed / open | Owner | Next evidence |
|---|---|---|---|
| D01 identity first | Open | Identity lead | approved source-target mapping |
| D02 continuity before consolidation | Open | Operations sponsor | outage budget and Day-1 checklist |
| D03 recreate flows | Open | Finance and Platform admin | connector ownership and UAT |
| D04 Dataverse re-platform | Open | Data lead | sample schema fit and license economics |
| D05 retain ERP pending assessment | Open | ERP lead | vendor interface/contract requirements |
| D06 retire export last | Open | Legal and finance | retention/hold disposition |

| Risk | Impact / likelihood (scenario) | Proposed mitigation and owner |
|---|---|---|
| R01 identity mismatch or excess access | High / medium | Reconcile mapping and access, hold before wave 1; identity lead |
| R02 missed customer mail | High / medium | Mail continuity rehearsal with owner, explicit routing and fallback; messaging lead |
| R03 restricted POD documents lose permissions | High / medium | Reconcile source and target access, metadata/versioning; dispatch + security |
| R04 flow runs twice or fails after switching connectors | High / medium | Test duplicate/failure handling and approve owner, maintain source fallback; platform admin |
| R05 invoice-ready count mismatch | High / medium | Validate schema and sample record counts, reconcile writes; data lead |
| R06 export retirement violates retention | High / low | Obtain legal/finance signoff first; archive if required |
| R07 cross-border or tenant authorization restriction | High / unknown | Confirm approved delivery/data access locations, license and processing obligations before work; sponsor/legal |

## 5 | Handoff package

- Sponsor: confirm scope, criticality, change budget, and sign final go/no-go with owners.
- Implementation teams (identity, messaging, SharePoint, Power Platform, data): take approved disposition + dependency IDs, document actual configuration and test evidence, and obtain approval at each wave.
- Operations and finance: test fictional shipment receipt -> document upload -> approval -> invoice-ready; use test accounts and records approved for the environment.
- Service desk: maintain source/target contact map, issue register and escalation owners; stop on a critical incident or data reconciliation failure.
- Legal/security: confirm allowed data location, retention and processing scope; approve real data access before technical delivery. No real system changes on the basis of this lab.

## 6 | Reproduce the offline check

Save the Python code below as `validate.py`. Requires Python 3.10+; standard library only. Run in an isolated local folder:

```bash
python validate.py --test
python validate.py
```

Technical check performed with the exact source through Python stdin, equivalent script entrypoint; no filesystem/cloud writes required. First execution caught a same-wave dependency (A08 depended on A06); A08 moved to wave 5 and A09 to wave 6. Re-executed both test and assessment modes. Result: 8/8 tests passed. Inventory count 9; 12 edges; five critical; six unresolved gates A01/A02/A03/A04/A05/A09. **HOLD**. The model requires every dependency in an earlier wave, eliminating cycles by construction. It validates structural consistency and blockers, not the correctness of proposed architectures, actual tenant settings, or acceptance signoff.

```python
"""Offline, synthetic M&A portfolio decision register validator."""
import argparse
import json
import unittest
from collections import Counter
from dataclasses import dataclass, replace

DISPOSITIONS = {"migrate", "recreate", "re-platform", "refactor", "retain", "replace", "retire"}

@dataclass(frozen=True)
class App:
    id: str
    name: str
    owner: str
    decision: str
    wave: int
    depends: tuple[str, ...]
    blocked_by: tuple[str, ...]
    critical: bool

INVENTORY = (
    App("A01", "Entra identities / groups", "Identity lead", "migrate", 1, (), ("identity inventory approval",), True),
    App("A02", "Exchange Online mail", "Messaging lead", "migrate", 2, ("A01",), ("mail continuity rehearsal",), True),
    App("A03", "SharePoint shipment library", "Dispatch lead", "migrate", 2, ("A01",), ("permissions reconciliation",), True),
    App("A04", "Power Automate POD approval", "Finance lead", "recreate", 3, ("A02", "A03"), ("connector owner approval",), True),
    App("A05", "Legacy shipment Access database", "Operations lead", "re-platform", 3, ("A01",), ("data schema validation",), False),
    App("A06", "Power Apps intake form", "Customer service lead", "refactor", 4, ("A03", "A05"), (), False),
    App("A07", "Carrier ERP", "ERP lead", "retain", 0, (), (), True),
    App("A08", "Unmanaged shared mailbox tracker", "Dispatch lead", "replace", 5, ("A04", "A06", "A07"), (), False),
    App("A09", "Duplicate weekly export", "Finance lead", "retire", 6, ("A04", "A08"), ("retention signoff",), False),
)

def evaluate(apps):
    ids = [a.id for a in apps]
    if len(ids) != len(set(ids)):
        raise ValueError("duplicate ID")
    indexed = {a.id: a for a in apps}
    for a in apps:
        if not a.owner.strip() or not a.name.strip():
            raise ValueError(f"{a.id}: missing owner/name")
        if a.decision not in DISPOSITIONS:
            raise ValueError(f"{a.id}: invalid disposition")
        if (a.decision == "retain" and a.wave != 0) or (a.decision != "retain" and a.wave < 1):
            raise ValueError(f"{a.id}: invalid wave")
        for dep in a.depends:
            if dep not in indexed:
                raise ValueError(f"{a.id}: unknown dependency {dep}")
            if indexed[dep].wave >= a.wave:
                raise ValueError(f"{a.id}: dependency must be in an earlier wave")
    blockers = {a.id: list(a.blocked_by) for a in apps if a.blocked_by}
    pending = bool(blockers)
    counts = Counter(a.decision for a in apps)
    return {
        "inventory_count": len(apps),
        "dispositions": dict(sorted(counts.items())),
        "dependency_count": sum(len(a.depends) for a in apps),
        "critical_count": sum(a.critical for a in apps),
        "blocked_items": blockers,
        "readiness": "HOLD" if pending else "PLANNING CHECKS CLEAR; requires actual owner approval",
    }

class Tests(unittest.TestCase):
    def test_baseline(self):
        out = evaluate(INVENTORY)
        self.assertEqual(out["inventory_count"], 9)
        self.assertEqual(out["dependency_count"], 12)
        self.assertEqual(out["critical_count"], 5)
        self.assertEqual(len(out["dispositions"]), 7)
        self.assertEqual(len(out["blocked_items"]), 6)
        self.assertEqual(out["readiness"], "HOLD")
    def test_duplicate(self):
        with self.assertRaisesRegex(ValueError, "duplicate"):
            evaluate(INVENTORY + (INVENTORY[0],))
    def test_owner(self):
        with self.assertRaisesRegex(ValueError, "missing owner"):
            evaluate((replace(INVENTORY[0], owner=""),) + INVENTORY[1:])
    def test_unknown_dependency(self):
        with self.assertRaisesRegex(ValueError, "unknown dependency"):
            evaluate((replace(INVENTORY[0], depends=("X99",)),) + INVENTORY[1:])
    def test_sequence(self):
        with self.assertRaisesRegex(ValueError, "earlier wave"):
            evaluate((replace(INVENTORY[0], wave=3),) + INVENTORY[1:])
    def test_pending_gate(self):
        self.assertTrue(evaluate(tuple(replace(a, blocked_by=()) for a in INVENTORY))["readiness"].startswith("PLANNING"))
    def test_invalid_disposition(self):
        with self.assertRaisesRegex(ValueError, "invalid disposition"):
            evaluate((replace(INVENTORY[0], decision="other"),) + INVENTORY[1:])
    def test_invalid_wave(self):
        with self.assertRaisesRegex(ValueError, "invalid wave"):
            evaluate((replace(INVENTORY[0], wave=0),) + INVENTORY[1:])

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--test", action="store_true")
    if parser.parse_args().test:
        unittest.main(argv=["validate.py"])
    else:
        print(json.dumps(evaluate(INVENTORY), indent=2))
```

## 7 | Recruiter walkthrough and self-training

**60–90 second walkthrough:** Open the inventory, then the graph. Explain why the critical identity and mail/document dependencies are sequenced before rebuilding POD approval. Show the risk register and why the preliminary recommendation remains HOLD. Run the validator; show the 8 passing tests and outstanding blockers. Close by demonstrating the change from the first failing same-wave check to the corrected plan. Clearly identify this as a synthetic portfolio case; no claim of performed tenant migration.

**Hands-on practice (30–45 min)**

1. Explain each disposition in your own words: migrate moves an existing capability; recreate rebuilds equivalent behavior; re-platform changes the underlying platform; refactor adapts existing logic; retain continues the source; replace substitutes another solution; retire removes only with approved disposition.
2. Draw the dependency graph without copying. Ask why A09 cannot retire before A08 and A04. Explain the temporary A07 exception.
3. Copy the code, run both commands, then modify a copy: set A08 to wave 4. Re-run the validator and explain its failure. Restore wave 5, rerun. Change one gate to cleared; observe that remaining blockers still produce HOLD. Never remove real gates simply to achieve a pass.
4. Role-play discovery with dispatch and finance: ask which workflow earns money, who owns it, what is in scope, what must not go down, how duplicates are handled, and how they accept completion.
5. Describe the limits honestly: offline assessment and handoff planning; live licensing, tenant discovery, production migrations, actual risk and owner approvals need real evidence. Before any interview, practice Microsoft Learn documentation on Entra, SharePoint and Power Platform solutions/ALM.

**Portfolio relevance:** application portfolio assessment; structured Microsoft 365/SharePoint/Power Platform dependency discovery; continuity-first sequencing; stakeholder decisions, risks, assumptions and implementation handoffs. This project is designed to demonstrate practice with those concepts, not establish senior professional experience or guarantee eligibility.
