package memo_examples_gpca_pump_viewpoints_operational_views_operational_scenario_sequence_view {
    private import memo_viewpoints_definitions_layout::*;
    private import memo::*;
    private import ScalarValues::*;


    view gpcaScenarioSequenceView : MemoDiagramView {
        expose memo_examples_gpca_pump_viewpoints_operational_views_operational_scenario_sequence_view::*;
        attribute depth = 2;
        @MemoIdentity { :>> providedId = "VIEW-BHV-002"; :>> label = "GPCA_ScenarioSequenceView"; :>> shortDescription = "Key therapy and alarm scenarios rendered as sequences over the functional chains."; }
        attribute :>> outputKind = (ViewOutputKind::diagram);
        attribute :>> presentationKind = (PresentationKind::activityDiagram);
        attribute :>> viewKind = DiagramViewKind::sequence;
        attribute :>> diagramType = "seq";
        attribute :>> dataSourceDescription = "GPCA system scenarios, functional chains, and chain steps";
        attribute :>> autoPopulate = true;
        attribute :>> queryDescription = "Include system scenarios with the functional chains and steps that realize them.";
        part :>> selectionQuery {
            @MemoIdentity { :>> providedId = "QRY-BHV-102"; :>> label = "GPCA_ScenarioSequenceQuery"; }
            attribute :>> includeElementKinds = ("OperativeScenario", "FunctionalFlow");
            attribute :>> includeLayers = ("operational", "system");
            attribute :>> selectionExpression = "product == 'GPCA'";
            attribute :>> rationaleText = "Auto-populate scenario sequences from the system layer.";
        }
        ref :>> viewpointDefinition = operationalViewpoint;
        @MemoLayout { :>> autoLayout = true; :>> coordinateSpace = "context-child-v1"; }
        @MemoLayoutNode { :>> element = "__lifeline_fnAcquireSensors"; :>> parentElement = ""; :>> x = 2160; :>> y = 0; :>> width = 240; :>> height = 1896; }
        @MemoLayoutNode { :>> element = "__lifeline_fnAnnunciate"; :>> parentElement = ""; :>> x = 3600; :>> y = 0; :>> width = 240; :>> height = 1896; }
        @MemoLayoutNode { :>> element = "__lifeline_fnCommandPump"; :>> parentElement = ""; :>> x = 2880; :>> y = 0; :>> width = 240; :>> height = 1896; }
        @MemoLayoutNode { :>> element = "__lifeline_fnEnforceLimits"; :>> parentElement = ""; :>> x = 2400; :>> y = 0; :>> width = 240; :>> height = 1896; }
        @MemoLayoutNode { :>> element = "__lifeline_fnLogEvents"; :>> parentElement = ""; :>> x = 3120; :>> y = 0; :>> width = 240; :>> height = 1896; }
        @MemoLayoutNode { :>> element = "__lifeline_fnManageInfusion"; :>> parentElement = ""; :>> x = 2640; :>> y = 0; :>> width = 240; :>> height = 1896; }
        @MemoLayoutNode { :>> element = "__lifeline_fnMonitorAlarm"; :>> parentElement = ""; :>> x = 3360; :>> y = 0; :>> width = 240; :>> height = 1896; }
        @MemoLayoutNode { :>> element = "__lifeline_fnPresentStatus"; :>> parentElement = ""; :>> x = 4080; :>> y = 0; :>> width = 240; :>> height = 1896; }
        @MemoLayoutNode { :>> element = "__lifeline_fnValidatePrescription"; :>> parentElement = ""; :>> x = 3840; :>> y = 0; :>> width = 240; :>> height = 1896; }
        @MemoLayoutNode { :>> element = "__lifeline_memo_examples_gpca_pump_gpca_architecture::gpcaDevice::gpcaDeviceSensors"; :>> parentElement = ""; :>> x = 0; :>> y = 0; :>> width = 240; :>> height = 1896; }
        @MemoLayoutNode { :>> element = "__lifeline_memo_examples_gpca_pump_gpca_architecture::gpcaDevice::pumpMotorAssembly"; :>> parentElement = ""; :>> x = 720; :>> y = 0; :>> width = 240; :>> height = 1896; }
        @MemoLayoutNode { :>> element = "__lifeline_memo_examples_gpca_pump_gpca_architecture::gpcaSoftware::alarm"; :>> parentElement = ""; :>> x = 240; :>> y = 0; :>> width = 240; :>> height = 1896; }
        @MemoLayoutNode { :>> element = "__lifeline_memo_examples_gpca_pump_gpca_architecture::gpcaSoftware::infusionMgr"; :>> parentElement = ""; :>> x = 480; :>> y = 0; :>> width = 240; :>> height = 1896; }
        @MemoLayoutNode { :>> element = "__lifeline_memo_examples_gpca_pump_gpca_architecture::gpcaSoftware::logging"; :>> parentElement = ""; :>> x = 960; :>> y = 0; :>> width = 240; :>> height = 1896; }
        @MemoLayoutNode { :>> element = "__lifeline_memo_examples_gpca_pump_gpca_operational::wfPrepareAndStartTherapy::osStartTherapy::loadReservoir"; :>> parentElement = ""; :>> x = 1440; :>> y = 0; :>> width = 240; :>> height = 1896; }
        @MemoLayoutNode { :>> element = "__lifeline_memo_examples_gpca_pump_gpca_operational::wfPrepareAndStartTherapy::osStartTherapy::prescribe"; :>> parentElement = ""; :>> x = 1200; :>> y = 0; :>> width = 240; :>> height = 1896; }
        @MemoLayoutNode { :>> element = "__lifeline_memo_examples_gpca_pump_gpca_operational::wfPrepareAndStartTherapy::osStartTherapy::programPrescription"; :>> parentElement = ""; :>> x = 1680; :>> y = 0; :>> width = 240; :>> height = 1896; }
        @MemoLayoutNode { :>> element = "__lifeline_memo_examples_gpca_pump_gpca_operational::wfPrepareAndStartTherapy::osStartTherapy::startInfusion"; :>> parentElement = ""; :>> x = 1920; :>> y = 0; :>> width = 240; :>> height = 1896; }
        @MemoLayoutNode { :>> element = "__section_0"; :>> parentElement = ""; :>> x = -24; :>> y = 80; :>> width = 4368; :>> height = 448; }
        @MemoLayoutNode { :>> element = "__section_1"; :>> parentElement = ""; :>> x = -24; :>> y = 552; :>> width = 4368; :>> height = 312; }
        @MemoLayoutNode { :>> element = "__section_2"; :>> parentElement = ""; :>> x = -24; :>> y = 888; :>> width = 4368; :>> height = 380; }
        @MemoLayoutNode { :>> element = "__section_3"; :>> parentElement = ""; :>> x = -24; :>> y = 1292; :>> width = 4368; :>> height = 312; }
        @MemoLayoutNode { :>> element = "__section_4"; :>> parentElement = ""; :>> x = -24; :>> y = 1628; :>> width = 4368; :>> height = 244; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_behavior_actions::infusionDeliveryFlow::acquireSensors"; :>> parentElement = ""; :>> x = 113; :>> y = 113; :>> width = 153; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_behavior_actions::infusionDeliveryFlow::actuateMotor"; :>> parentElement = ""; :>> x = 833; :>> y = 385; :>> width = 138; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_behavior_actions::infusionDeliveryFlow::computeFlow"; :>> parentElement = ""; :>> x = 593; :>> y = 317; :>> width = 130.5; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_behavior_actions::infusionDeliveryFlow::enforceLimits"; :>> parentElement = ""; :>> x = 593; :>> y = 249; :>> width = 145.5; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_behavior_actions::infusionDeliveryFlow::evaluateAlarms"; :>> parentElement = ""; :>> x = 353; :>> y = 181; :>> width = 153; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_behavior_actions::infusionDeliveryFlow::logEvent"; :>> parentElement = ""; :>> x = 1073; :>> y = 453; :>> width = 130; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_operational::wfPrepareAndStartTherapy::osStartTherapy::loadReservoir"; :>> parentElement = ""; :>> x = 1553; :>> y = 653; :>> width = 145.5; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_operational::wfPrepareAndStartTherapy::osStartTherapy::prescribe"; :>> parentElement = ""; :>> x = 1313; :>> y = 585; :>> width = 130; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_operational::wfPrepareAndStartTherapy::osStartTherapy::programPrescription"; :>> parentElement = ""; :>> x = 1793; :>> y = 721; :>> width = 190.5; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_operational::wfPrepareAndStartTherapy::osStartTherapy::startInfusion"; :>> parentElement = ""; :>> x = 2033; :>> y = 789; :>> width = 145.5; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_system::fcAlarmStop::fcsAlarmAnnunciate"; :>> parentElement = ""; :>> x = 3713; :>> y = 1529; :>> width = 235.5; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_system::fcAlarmStop::fcsAlarmEvaluate"; :>> parentElement = ""; :>> x = 3473; :>> y = 1393; :>> width = 228; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_system::fcAlarmStop::fcsAlarmSense"; :>> parentElement = ""; :>> x = 2273; :>> y = 1325; :>> width = 205.5; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_system::fcAlarmStop::fcsAlarmStopInfusion"; :>> parentElement = ""; :>> x = 2753; :>> y = 1461; :>> width = 250.5; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_system::fcPatientBolus::fcsBolusActuate"; :>> parentElement = ""; :>> x = 2993; :>> y = 1125; :>> width = 183; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_system::fcPatientBolus::fcsBolusCommand"; :>> parentElement = ""; :>> x = 2753; :>> y = 1057; :>> width = 183; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_system::fcPatientBolus::fcsBolusLog"; :>> parentElement = ""; :>> x = 3233; :>> y = 1193; :>> width = 175.5; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_system::fcPatientBolus::fcsBolusSense"; :>> parentElement = ""; :>> x = 2273; :>> y = 921; :>> width = 190.5; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_system::fcPatientBolus::fcsBolusValidate"; :>> parentElement = ""; :>> x = 2513; :>> y = 989; :>> width = 243; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_system::fcProgramPrescription::fcsProgramConfirm"; :>> parentElement = ""; :>> x = 4193; :>> y = 1729; :>> width = 243; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_system::fcProgramPrescription::fcsProgramLog"; :>> parentElement = ""; :>> x = 3233; :>> y = 1797; :>> width = 175.5; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_system::fcProgramPrescription::fcsProgramValidate"; :>> parentElement = ""; :>> x = 3953; :>> y = 1661; :>> width = 243; :>> height = 52; }
    }
}
