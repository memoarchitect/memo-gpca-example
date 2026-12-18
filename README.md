# MEMO GPCA infusion pump example

The complete, end-to-end [MEMO](https://github.com/memoarchitect/memo)
reference model of a generic patient-controlled analgesia (GPCA) infusion
pump: every layer populated, from intended use and clinical workflows through
the ISO 14971 risk chain, architecture, requirements, verification and
evidence.

The focused examples that each explain one MEMO concept stay in the
[memo repository](https://github.com/memoarchitect/memo/tree/main/examples).
This repository holds the full model.

## Read the pump books

Open this folder in a Books-enabled build of MEMO Architect. In **Books**, choose **GPCA Pump Architecture** for the system boundary, clinical workflow, functions and implementation. Follow the bolus request into the logical design. Return to **All books** and open **GPCA Safety and Verification** to check the related requirement, risk controls and verification.

Choose **Tiles** to compare viewpoints or **Book** for the write-up and diagram. The two shared `dashboards/viewpoint-book-*.md` files record the selected IDs. Edit diagrams in the source model so every use stays current.

## Start here

Start with `ucDeliverPcaTherapy` in `model/catalog/gpca_operational.sysml`:

1. The use case states the clinical goal.
2. `wfPrepareAndStartTherapy`, `wfManageActiveTherapy`, and
   `wfRespondToTherapyAlarm` are the workflows that support it.
3. The operational scenarios select normal, alternate, exception, and recovery
   paths through those workflows.
4. The selected path connects to the explicit ISO 14971 chain
   (`HazardCause` → `Hazard` → `SequenceOfEvents` →
   `HazardousSituation` → `Harm`), initial and residual risk,
   `RiskControlMeasure`, architecture, verification, and evidence.

The walkthrough and case study are in the MEMO documentation:

- [GPCA walkthrough](https://memoarchitect.com/memo/examples/gpca-walkthrough/)
- [GPCA case study](https://memoarchitect.com/memo/case-studies/gpca/)

## Layout

| Path | What it is |
|---|---|
| `model/catalog/` | Canonical model elements, grouped by concern |
| `model/catalog/viewpoints/` | Diagram and document views; each answers a review question |
| `model/methodology/project.sysml` | Project entrypoint and method binding |
| `methodology/` | The GPCA methodology: a tailoring of the MEMO default methodology for the non-networked prototype (no cybersecurity, no SOUP) |
| `dhf/` | Design history file document templates |
| `analysis/` | Python analysis samples over the model |
| `memo.identity.yaml` | Element identity registry; commit it, never regenerate it |

The GPCA methodology used to be published from the memo repository as
`@memoarchitect/methodology-gpca`. It now lives here, beside the model that
uses it.

## Check the model

With the `memo` CLI from
[`@memoarchitect/tools`](https://www.npmjs.com/package/@memoarchitect/tools):

```bash
memo validate .
```

Open it in [MEMO Architect](https://github.com/memoarchitect/memo-architect)
with `memo-architect dev` from this folder.

Use a MEMO release later than 0.26.2. Release 0.26.2 and earlier still ship
this example and its methodology inside `@memoarchitect/ontology`, and the two
copies collide.

## Run the repository tests

From the repository root, run `npm install` and then `npm test`. The examples pin
MEMO Tools and Architect to 0.27.0. For Books, use a build that includes the
Books reader and keep each model's `dashboards/` folder beside `model/`.

Local tests use `MEMO_TEST_COMPILER`, then `MEMO_TOOLCHAIN_COMPILER`, then the
recommended compiler. To match CI, point `MEMO_SYSML_TOOLKIT_WASM` at the
extracted SysML Toolkit 0.13.1 WASM package and run

```bash
MEMO_TEST_COMPILER=sysml-toolkit MEMO_TOOLCHAIN_COMPILER=sysml-toolkit npm test
```

## Licence

MIT, see `LICENSE`.
