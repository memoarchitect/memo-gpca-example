# Sources and attribution

The MEMO GPCA infusion pump example is a SysML v2 model based on publicly
available documents about a generic patient-controlled analgesia pump. This
file names those documents, links to them and says what the model takes from
each one. The authors have not reviewed or endorsed this model.

The repository holds no copy of the documents or their figures. The
requirements, constants and data definitions are written in MEMO's own words.
Names, numbering, values and formulas follow the sources, so that each element
can be traced. The MIT license in `LICENSE` covers this model. It gives no
rights in the source documents, which stay with their authors. The University
of Minnesota's [project page](https://crisys.cs.umn.edu/gpca.shtml) says "All
rights reserved".

## University of Minnesota, Critical Systems Research Group (CriSys)

These are the main sources of the model. All of them are linked from the
[GPCA project page](https://crisys.cs.umn.edu/gpca.shtml).

| Source | What the model adapts |
|---|---|
| Anitha Murugesan, Sanjai Rayadurgam and Mats Heimdahl, [*System Requirements: Generic Patient Controlled Analgesic Infusion (GPCA) System*](https://crisys.cs.umn.edu/downloads/gpca/SystemRequirements.pdf), draft, October 16, 2013 (`CITE-001`) | Requirements `REQ-CS-01` to `REQ-CS-86`, which cover its requirements 1 to 86 number by number; the system constants; the notification table; the operating modes |
| [*GPCA System Architectural Model*, version 2.0](https://crisys.cs.umn.edu/downloads/gpca/AADL.zip), AADL packages and AGREE contracts (`CITE-002`) | The device and software structure, ports, data types, connections and formal contracts |
| [GPCA verification package](https://crisys.cs.umn.edu/downloads/gpca/Verification.zip) (`CITE-003`) | The basis of the formal verification cases |
| [*PCA Pump Software Model*](https://crisys.cs.umn.edu/downloads/gpca/PCA_Pump_SoftwareModel.mdl), Simulink/Stateflow (`CITE-009`) | Details of the software states and behavior |

## Hazard and risk sources

| Source | What the model uses |
|---|---|
| David Arney, Raoul Jetley, Paul Jones, Insup Lee, Arnab Ray, Oleg Sokolsky and Yi Zhang, [*Generic Infusion Pump Hazard Analysis and Safety Requirements, Version 1.0*](https://repository.upenn.edu/cis_reports/893/), University of Pennsylvania, MS-CIS-08-31, 2009 (`CITE-004`) | Hazards, causes and mitigations |
| Thiagarajan, Larson, Hatcliff and Zhang, [*Model-based Risk Analysis for an Open-Source PCA Pump using the AADL Error Modeling Annex*](https://awas.sireum.org/_static/awas-ISO14971-risk-analysis.pdf), Kansas State University (`CITE-005`) | The two primary hazards and their causes and harms |
| Zhang, Jones et al., [*A Hazard Analysis for a Generic Insulin Infusion Pump*](https://pmc.ncbi.nlm.nih.gov/articles/PMC2864162/), Journal of Diabetes Science and Technology, 2010 (`CITE-006`) | The structure of the hazard analysis only |
| [*The Generic Patient Controlled Analgesia Pump Hazard Analysis*, GPCA Model ver. 0.9](https://web.archive.org/web/20111121142920/http://rtg.cis.upenn.edu/gip-docs/Hazard_Analysis_GPCA.doc), FDA working document, 2009 (`CITE-007`) | Hazards specific to the GPCA pump |
| [*Safety Requirements for the Generic Patient Controlled Analgesia Pump*, GPCA Model ver. 0.9](https://web.archive.org/web/20120124081510/http://rtg.cis.upenn.edu/gip-docs/Safety_Requirements_GPCA.doc), FDA working document, 2009 (`CITE-008`) | Safety requirements behind the risk controls |
| Masci, Zhang, Jones, Thimbleby and Curzon, [*A Generic User Interface Architecture for Analyzing Use Hazards in Infusion Pump Software*](https://doi.org/10.4230/OASIcs.MCPS.2014.1), MCPS 2014 (`CITE-010`) | Use errors of number entry |

Each adapted element names its source in `sourceReference`. The `CITE` elements
in `model/systems/gpca_pump/assurance/risk/gpca_risk.sysml` hold the
citations.
