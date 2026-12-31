# MEMO GPCA infusion pump example

This repository holds a complete [MEMO](https://github.com/memoarchitect/memo)
reference model of a generic patient-controlled analgesia (GPCA) infusion
pump. The model fills every layer: intended use, clinical workflows, the
ISO 14971 risk chain, architecture, requirements, verification and evidence.

The memo repository keeps the
[focused examples](https://github.com/memoarchitect/memo/tree/main/examples).
Each of them explains one MEMO concept. This repository holds the full model.

## See it live

GitHub Pages publishes the model after each change to `main`:

| URL | What it shows |
|---|---|
| [memoarchitect.com/memo-gpca-example](https://memoarchitect.com/memo-gpca-example/) | The dashboard of the model |
| [memoarchitect.com/memo-gpca-example/architect](https://memoarchitect.com/memo-gpca-example/architect/) | A read-only MEMO Architect with the model |
| [memoarchitect.com/memo-gpca-example/viewer](https://memoarchitect.com/memo-gpca-example/viewer/) | The book viewer |
| [memoarchitect.com/memo-gpca-example/repl](https://memoarchitect.com/memo-gpca-example/repl/) | A SysML query console that runs in the browser |

The site uses the latest MEMO Architect release on npm.

## MEMO on the web

| URL | What it shows |
|---|---|
| [memoarchitect.com](https://memoarchitect.com/) | The MEMO website: the products, the install commands and the release notes |
| [memoarchitect.com/memo](https://memoarchitect.com/memo/) | The ontology and tools documentation |
| [memoarchitect.com/memo-architect](https://memoarchitect.com/memo-architect/) | The MEMO Architect documentation |
| [memoarchitect.com/memo-gpca-example](https://memoarchitect.com/memo-gpca-example/) | The live GPCA infusion pump model in a read-only Architect |
| [memoarchitect.com/memo-surgical-robotics-example](https://memoarchitect.com/memo-surgical-robotics-example/) | The live surgical robot and robot cell models in a read-only Architect |

## Explore the pump

Choose **Explore → Behavior → Context diagram** to see the nine interactions
across the pump boundary. Select **Functional flows** to follow the infusion
delivery steps. The same flow appears in the functional chapter of **GPCA
Pump Architecture**, alongside the function browser and allocation table.

## Read the pump books

1. Open this folder in MEMO Architect 2.0.0 or later.
2. In **Books**, choose **GPCA Pump Architecture**. This book shows the
   system boundary, the clinical workflow, the functions and the
   implementation.
3. Follow the bolus request into the logical design.
4. Go back to **All books** and open **GPCA Safety and Verification**. This
   book shows the related requirement, the risk controls and the
   verification.

Choose **Tiles** to compare viewpoints. Choose **Book** to read the text with
the diagram. The two `dashboards/viewpoint-book-*.md` files record the
selected IDs. Edit a diagram in the source model, so that each use of it
stays current.

## Start here

Start with `ucDeliverPcaTherapy` in
`model/sos/arch/operational/gpca_operational.sysml`:

1. The use case states the clinical goal.
2. The workflows `wfPrepareAndStartTherapy`, `wfManageActiveTherapy` and
   `wfRespondToTherapyAlarm` support the use case.
3. The operational scenarios select normal, alternate, exception and recovery
   paths through those workflows.
4. The selected path connects to the ISO 14971 chain
   (`HazardCause` → `Hazard` → `SequenceOfEvents` →
   `HazardousSituation` → `Harm`). The chain continues to initial and
   residual risk, `RiskControlMeasure`, architecture, verification and
   evidence.

The MEMO documentation has a walkthrough and a case study:

- [GPCA walkthrough](https://memoarchitect.com/memo/examples/gpca-walkthrough/)
- [GPCA case study](https://memoarchitect.com/memo/case-studies/gpca/)

## Layout

| Path | What it is |
|---|---|
| `model/sos/` | The care setting: the users, the use cases and the clinical workflows |
| `model/systems/gpca_pump/arch/` | The functions and the logical and hardware architecture |
| `model/systems/gpca_pump/assurance/` | Requirements, risk, cybersecurity, verification, and the traces between them |
| `model/systems/gpca_pump/dhf/` | The device records |
| `model/systems/gpca_pump/viewpoints/` | Diagram and document views. Each view answers one review question |
| `model/methodology/project.sysml` | The project entry point and the method binding |
| `methodology/` | The GPCA methodology. It tailors the MEMO default methodology for the prototype, which has no network: no cybersecurity and no SOUP |
| `dhf/` | Templates for the design history file |
| `analysis/` | Python analysis samples that read the model |
| `memo.identity.yaml` | The element identity registry. Commit it. Do not generate it again |

## Check the model

1. Install [Node.js](https://nodejs.org/) 26 or later.
2. In this folder, run `npm install`. It installs the MEMO packages that the
   model imports, the ontology and the default methodology, and the `memo`
   command.
3. Run this command:

   ```bash
   npx memo validate .
   ```

4. To open the model in
   [MEMO Architect](https://github.com/memoarchitect/memo-architect), run
   `npx memo dev` in this folder.

The model needs MEMO 2.0.0 or later. The default methodology is a package of its
own, which `package.json` lists beside the ontology. A project of
yours lists its MEMO packages the same way.

## Run the repository tests

The repository pins the MEMO packages, MEMO Tools and MEMO Architect to 2.0.0.

1. In the repository root, run `npm install`.
2. Run `npm test`.

The tests use the compiler in `MEMO_TEST_COMPILER`. If that variable is
empty, they use `MEMO_TOOLCHAIN_COMPILER`, then the recommended compiler. To
get the same result as CI:

1. Extract the SysML Toolkit 0.14.0 WASM package.
2. Set `MEMO_SYSML_TOOLKIT_WASM` to the extracted package.
3. Run this command:

   ```bash
   MEMO_TEST_COMPILER=sysml-toolkit MEMO_TOOLCHAIN_COMPILER=sysml-toolkit npm test
   ```

## Sources and license

The model is based on publicly available documents, above all the
[GPCA project of the University of Minnesota](https://crisys.cs.umn.edu/gpca.shtml):

- [*System Requirements: Generic Patient Controlled Analgesic Infusion (GPCA) System*](https://crisys.cs.umn.edu/downloads/gpca/SystemRequirements.pdf),
  Anitha Murugesan, Sanjai Rayadurgam and Mats Heimdahl, draft, 2013.
  `REQ-CS-01` to `REQ-CS-86` cover its requirements number by number.
- [*GPCA System Architectural Model*, version 2.0](https://crisys.cs.umn.edu/downloads/gpca/AADL.zip):
  the software structure, data types and contracts.
- [*Generic Infusion Pump Hazard Analysis and Safety Requirements*](https://repository.upenn.edu/cis_reports/893/),
  Arney, Jetley, Jones, Lee, Ray, Sokolsky and Zhang, University of
  Pennsylvania and FDA, 2009: hazards, causes and mitigations.

[`NOTICE.md`](https://github.com/memoarchitect/memo-gpca-example/blob/main/NOTICE.md)
lists every source. In the model, the `CITE` elements hold the same citations,
and each element that uses a source names it.

The texts are in MEMO's own words, and no source document or figure is
included. The authors have not reviewed or endorsed this model. The MIT
license in `LICENSE` covers the model, not the source documents.
