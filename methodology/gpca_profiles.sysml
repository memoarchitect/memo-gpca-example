// GPCA prototype methodology.
//
// The selection is explicit: what this package publicly imports is what the
// methodology selects. Cybersecurity is the one discipline not imported. A
// per-instance exclusion such as "no SOUP module" has no positive form over
// kinds; the GPCA model declares no SOUP module, and the intent is recorded in
// the methodology's description. A resolved methodology is derived from the
// binding and the methodology chain, never authored.
package memo_examples_gpca_pump_methodology_gpca_profiles {
    private import memo::*;
    private import memo_methodology_core::*;
    private import memo_methodology_profiles::*;
    private import ScalarValues::*;


    // ── The selection ────────────────────────────────────────────────────
    //
    // What this methodology selects is what this package publicly imports.
    // The five architecture layers, each through the package that publicly
    // imports the whole layer:
    public import memo_architecture_operational::*;
    public import memo_architecture_functional::*;
    public import memo_architecture_logical::*;
    public import memo_architecture_implementation::*;
    public import memo_architecture_realization::*;

    // The assurance disciplines and the rule packages: rules live in their
    // own packages, so a methodology that names only disciplines selects none.
    public import memo_core_common::*;
    public import memo_core_enumerations::*;
    public import memo_core_relationships::*;
    public import memo_core_annotations::*;
    public import memo_core_consistency_rules::*;
    public import memo_assurance_requirements::*;
    public import memo_assurance_requirements_needs::*;
    public import memo_assurance_safety_risk::*;
    public import memo_assurance_human_factors::*;
    public import memo_assurance_verification_validation::*;
    public import memo_rules_closure::*;
    public import memo_rules_crosslayer::*;
    public import memo_rules_quantitative::*;
    public import memo_rules_ontology::*;


    part gpcaMethodDefinition : MethodologyDefinition {
        @MemoIdentity { :>> providedId = "METH-GPCA-001"; :>> label = "GPCAPrototypeMethodology"; }
        attribute :>> version = "0.6.5";
        attribute :>> domain = "medical device modeling";
        doc /* GPCA infusion pump methodology for the non-networked prototype variant. Explicitly selects the five architecture layers and four of the five assurance disciplines; cybersecurity is out of scope because the prototype has no network interface. The prototype uses no SOUP. */
        ref :>> baseMethodology = mdDefaultDefinition;
        attribute :>> scopeMode = ScopeModeKind::explicit;

        ref :>> includedStandard = (
            iso14971,
            iec62304,
            iec62366_1,
            iec60601_1,
            iec60601_1_2,
            iec60812,
            cfr21Part820,
            iso13485
        );

        ref :>> includedViewpoint = (
            contextViewpoint,
            logicalArchitectureViewpoint,
            riskViewpoint
        );

        // CR-MED-040 (every threat carries a mitigation) and CR-MED-041 (every cybersecurity asset traces to a
        // threat) are not in this method's rule set: the prototype has no network or removable-media interface,
        // and cybersecurity is not a selected discipline (GPCA-DHF-CR-0007, GPCA Systems Engineering Lead).
        // A policy cannot disable a rule the method never selected, so no policy is written for them.
    }
}
