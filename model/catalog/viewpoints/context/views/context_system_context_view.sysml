package memo_examples_gpca_pump_viewpoints_context_views_context_system_context_view {
    private import memo_viewpoints_definitions_layout::*;
    private import memo::*;
    private import ScalarValues::*;


    view gpcaSystemContextView : MemoDiagramView {
        expose memo_examples_gpca_pump_viewpoints_context_views_context_system_context_view::*;
        @MemoIdentity { :>> providedId = "VIEW-CTX-101"; :>> label = "GPCA_SystemContextView"; :>> shortDescription = "The participants around the pump, as UMN Fig 2.1 draws them: clinician and patient either side, the pharmacy database, the prescription, and the drug path from reservoir to needle."; }
        doc /* Shows the CriSys Fig 2.1 boundary: patient, clinician, prescription, drug reservoir, needle, hospital pharmacy database, and hospital environment around the pump, with directional data flows, physical drug-path connections, and the intended use anchoring the boundary. */
        attribute :>> outputKind = (ViewOutputKind::diagram);
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> diagramType = "bdd";
        attribute :>> dataSourceDescription = "GPCA context layer: actors, use contexts, intended use, operational entities";
        attribute :>> autoPopulate = false;
        attribute :>> queryDescription = "The participants of the GPCA infusion system figure (UMN Fig 2.1): the pump, clinician, patient, prescriber, pharmacist, prescription, drug reservoir, needle and hospital pharmacy database.";
        part :>> selectionQuery {
            @MemoIdentity { :>> providedId = "QRY-CTX-101"; :>> label = "GPCA_SystemContextQuery"; }
            attribute :>> includeElementKinds = ("OperationalParticipant", "UseContext", "IntendedUse", "ReasonablyForeseeableMisuse", "OperationalEntity");
            attribute :>> includeElementIds = ("entityGpcaPump", "actorNurse", "actorPatient", "actorPrescriber", "actorPharmacist", "entityPrescription", "entityDrugReservoir", "entityNeedle", "entityPharmacyDb");
            attribute :>> includeRelationshipKinds = ("connect", "flow", "Governs", "AppliesInContext");
            attribute :>> includeLayers = ("context", "operational");
            attribute :>> selectionExpression = "product == 'GPCA'";
            attribute :>> rationaleText = "Auto-populate the GPCA context view from the context layer.";
        }
        ref :>> viewpointDefinition = contextViewpoint;
        @MemoLayout { :>> autoLayout = false; :>> coordinateSpace = "context-child-v1"; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_operational::entityPharmacyDb"; :>> parentElement = ""; :>> x = 20; :>> y = 220; :>> width = 200; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_context::actorPharmacist"; :>> parentElement = ""; :>> x = 20; :>> y = 40; :>> width = 200; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_context::actorPrescriber"; :>> parentElement = ""; :>> x = 300; :>> y = 40; :>> width = 180; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_operational::entityPrescription"; :>> parentElement = ""; :>> x = 560; :>> y = 40; :>> width = 180; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_context::actorNurse"; :>> parentElement = ""; :>> x = 300; :>> y = 220; :>> width = 180; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_operational::entityGpcaPump"; :>> parentElement = ""; :>> x = 560; :>> y = 220; :>> width = 180; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_context::actorPatient"; :>> parentElement = ""; :>> x = 840; :>> y = 220; :>> width = 180; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_operational::entityDrugReservoir"; :>> parentElement = ""; :>> x = 560; :>> y = 400; :>> width = 180; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_operational::entityNeedle"; :>> parentElement = ""; :>> x = 840; :>> y = 400; :>> width = 180; :>> height = 52; }
    }
}
