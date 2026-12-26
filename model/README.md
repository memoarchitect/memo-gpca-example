# Model layout

- **`model/` holds only SysML and Architect artifacts.** Images, `.drawio` diagrams, and spreadsheets stay in `assets/`.
- **`model/sos/`** holds operational/clinical context spanning the care setting.
- **`model/systems/gpca_pump/`** holds the GPCA infusion pump model organized by functional team (`arch/{functional,logical,hardware,software,realization}`, `assurance/{requirements,risk,cybersecurity,human_factors,verification,traceability}`, `dhf/`, `viewpoints/`).
- See root `CODEOWNERS` for functional team ownership.
