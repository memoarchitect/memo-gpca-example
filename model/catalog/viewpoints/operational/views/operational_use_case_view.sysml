package memo_examples_gpca_pump_viewpoints_operational_views_operational_use_case_view {
    private import memo_viewpoints_definitions_layout::*;
    private import memo::*;
    private import ScalarValues::*;


    view gpcaUseCaseView : MemoDiagramView {
        expose memo_examples_gpca_pump_viewpoints_operational_views_operational_use_case_view::*;
        attribute depth = 2;
        @MemoIdentity { :>> providedId = "VIEW-OPS-101"; :>> label = "GPCA_UseCaseView"; :>> shortDescription = "Actors connected to the patient-controlled analgesia use case."; }
        doc /* Connects the nurse, patient, prescriber, and pharmacist to the patient-controlled analgesia use case. */
        attribute :>> outputKind = (ViewOutputKind::diagram);
        attribute :>> presentationKind = (PresentationKind::custom);
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> diagramType = "ucd";
        attribute :>> dataSourceDescription = "GPCA use case and participating context actors";
        attribute :>> autoPopulate = true;
        attribute :>> queryDescription = "Include actors, use cases, and their participation relationships.";
        part :>> selectionQuery {
            @MemoIdentity { :>> providedId = "QRY-OPS-101"; :>> label = "GPCA_UseCaseQuery"; }
            attribute :>> includeElementKinds = ("OperationalParticipant", "UseCase");
            attribute :>> includeRelationshipKinds = ("ParticipatesIn");
            attribute :>> includeLayers = ("context", "operational");
            attribute :>> selectionExpression = "product == 'GPCA'";
            attribute :>> rationaleText = "Auto-populate the GPCA use case view from the operational layer.";
        }
        ref :>> viewpointDefinition = operationalViewpoint;
        @MemoLayout { :>> autoLayout = true; :>> coordinateSpace = "context-child-v1"; }
        @MemoLayoutNode { :>> element = "__use_case_boundary__"; :>> parentElement = ""; :>> x = 200; :>> y = 20; :>> width = 520; :>> height = 300; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_context::actorNurse"; :>> parentElement = ""; :>> x = 20; :>> y = 251; :>> width = 104; :>> height = 88; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_context::actorPatient"; :>> parentElement = ""; :>> x = 20; :>> y = 135; :>> width = 104; :>> height = 88; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_context::actorPharmacist"; :>> parentElement = ""; :>> x = 20; :>> y = 483; :>> width = 104; :>> height = 88; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_context::actorPrescriber"; :>> parentElement = ""; :>> x = 20; :>> y = 367; :>> width = 104; :>> height = 88; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_operational::ucDeliverPcaTherapy"; :>> parentElement = ""; :>> x = 248; :>> y = 135; :>> width = 176; :>> height = 88; }
        @MemoLayoutEdge { :>> edge = "rel-11fe17bc3a8e"; :>> route = (124, 295, 248, 179); :>> attachment = "1a4f2604"; :>> sourceSide = MemoLayoutSide::right; :>> targetSide = MemoLayoutSide::left; :>> manualRoute = false; :>> routingType = "manhattan"; :>> sourceOffsetX = 104; :>> sourceOffsetY = 44; :>> sourceOffsetSide = MemoLayoutSide::right; :>> targetOffsetX = 0; :>> targetOffsetY = 44; :>> targetOffsetSide = MemoLayoutSide::left; }
        @MemoLayoutEdge { :>> edge = "rel-4fd153fd0ceb"; :>> route = (124, 527, 248, 179); :>> attachment = "5c4f5fb1"; :>> sourceSide = MemoLayoutSide::right; :>> targetSide = MemoLayoutSide::left; :>> manualRoute = false; :>> routingType = "manhattan"; :>> sourceOffsetX = 104; :>> sourceOffsetY = 44; :>> sourceOffsetSide = MemoLayoutSide::right; :>> targetOffsetX = 0; :>> targetOffsetY = 44; :>> targetOffsetSide = MemoLayoutSide::left; }
        @MemoLayoutEdge { :>> edge = "rel-9d18154e23f5"; :>> route = (124, 179, 248, 179); :>> attachment = "2ed42c40"; :>> sourceSide = MemoLayoutSide::right; :>> targetSide = MemoLayoutSide::left; :>> manualRoute = false; :>> routingType = "manhattan"; :>> sourceOffsetX = 104; :>> sourceOffsetY = 44; :>> sourceOffsetSide = MemoLayoutSide::right; :>> targetOffsetX = 0; :>> targetOffsetY = 44; :>> targetOffsetSide = MemoLayoutSide::left; }
        @MemoLayoutEdge { :>> edge = "rel-ca5383809b40"; :>> route = (124, 411, 248, 179); :>> attachment = "5a0467dc"; :>> sourceSide = MemoLayoutSide::right; :>> targetSide = MemoLayoutSide::left; :>> manualRoute = false; :>> routingType = "manhattan"; :>> sourceOffsetX = 104; :>> sourceOffsetY = 44; :>> sourceOffsetSide = MemoLayoutSide::right; :>> targetOffsetX = 0; :>> targetOffsetY = 44; :>> targetOffsetSide = MemoLayoutSide::left; }
    }
}
