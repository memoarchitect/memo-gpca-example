package memo_examples_gpca_pump_viewpoints_risk_views_risk_risk_chain_view {
    private import memo_viewpoints_definitions_layout::*;
    private import memo::*;
    private import ScalarValues::*;


    view gpcaRiskChainView : MemoDiagramView {
        expose memo_examples_gpca_pump_viewpoints_risk_views_risk_risk_chain_view::*;
        @MemoIdentity { :>> providedId = "VIEW-RISK-101"; :>> label = "GPCA_RiskChainView"; :>> shortDescription = "The opioid over-infusion chain, ISO 14971 left to right: causes, hazard, sequence, situation, harm and risk, with the controls below."; }
        doc /* Opioid over-infusion, under-infusion, air embolism, misprogramming, free-flow, reverse-delivery, and VTBI over-infusion causal trees (GIIP cause-source structure): categorized causes converging on each hazard, sequences of events, hazardous situations, harms, risk estimates, controls, and residual evaluations. */
        attribute :>> outputKind = (ViewOutputKind::diagram);
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> diagramType = "risk";
        attribute :>> dataSourceDescription = "GPCA risk layer and TracesRisk/MitigatesHazard links";
        attribute :>> autoPopulate = false;
        attribute :>> queryDescription = "The over-infusion hazard with its causes, sequence, situation, harm, initial risk and controls; the other six chains are in the risk tables.";
        part :>> selectionQuery {
            @MemoIdentity { :>> providedId = "QRY-RISK-101"; :>> label = "GPCA_RiskChainQuery"; }
            attribute :>> includeElementIds = ("memo_examples_gpca_pump_gpca_context::ueBolusByProxy", "memo_examples_gpca_pump_gpca_risk::causeFrequentBolus", "memo_examples_gpca_pump_gpca_risk::causeFlowRateTooHigh", "memo_examples_gpca_pump_gpca_risk::causeBolusVolumeTooHigh", "memo_examples_gpca_pump_gpca_risk::causePumpCalibration", "memo_examples_gpca_pump_gpca_risk::overdoseHazard", "memo_examples_gpca_pump_gpca_risk::seqFrequentBolus", "memo_examples_gpca_pump_gpca_context::bolusByProxyMisuse", "memo_examples_gpca_pump_gpca_risk::hsExcessInfusion", "memo_examples_gpca_pump_gpca_risk::harmRespiratoryDepression", "memo_examples_gpca_pump_gpca_risk::riskBefore", "memo_examples_gpca_pump_gpca_risk::lockoutControl", "memo_examples_gpca_pump_gpca_risk::drugLibraryControl", "memo_examples_gpca_pump_gpca_risk::flowCrossCheckControl", "memo_examples_gpca_pump_gpca_risk::watchdogControl");
            attribute :>> includeRelationshipKinds = ("TracesRisk", "Mitigates", "Causes", "EstimatedFor", "ReducedBy", "EvaluatedIn");
            attribute :>> includeConcerns = (ConcernKind::safety);
            attribute :>> selectionExpression = "product == 'GPCA'";
            attribute :>> rationaleText = "One chain drawn whole reads; seven drawn together do not.";
        }
        ref :>> viewpointDefinition = riskViewpoint;
        @MemoLayout { :>> autoLayout = false; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_context::ueBolusByProxy"; :>> parentElement = ""; :>> x = 20; :>> y = 20; :>> width = 220; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_risk::causeFrequentBolus"; :>> parentElement = ""; :>> x = 300; :>> y = 20; :>> width = 220; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_risk::causeFlowRateTooHigh"; :>> parentElement = ""; :>> x = 300; :>> y = 180; :>> width = 220; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_risk::causeBolusVolumeTooHigh"; :>> parentElement = ""; :>> x = 300; :>> y = 340; :>> width = 220; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_risk::causePumpCalibration"; :>> parentElement = ""; :>> x = 300; :>> y = 500; :>> width = 220; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_risk::overdoseHazard"; :>> parentElement = ""; :>> x = 580; :>> y = 260; :>> width = 220; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_risk::seqFrequentBolus"; :>> parentElement = ""; :>> x = 860; :>> y = 260; :>> width = 220; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_context::bolusByProxyMisuse"; :>> parentElement = ""; :>> x = 860; :>> y = 20; :>> width = 220; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_risk::hsExcessInfusion"; :>> parentElement = ""; :>> x = 1140; :>> y = 260; :>> width = 220; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_risk::harmRespiratoryDepression"; :>> parentElement = ""; :>> x = 1420; :>> y = 260; :>> width = 220; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_risk::riskBefore"; :>> parentElement = ""; :>> x = 1420; :>> y = 460; :>> width = 220; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_risk::lockoutControl"; :>> parentElement = ""; :>> x = 440; :>> y = 700; :>> width = 220; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_risk::drugLibraryControl"; :>> parentElement = ""; :>> x = 720; :>> y = 700; :>> width = 220; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_risk::flowCrossCheckControl"; :>> parentElement = ""; :>> x = 1000; :>> y = 700; :>> width = 220; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_risk::watchdogControl"; :>> parentElement = ""; :>> x = 1280; :>> y = 700; :>> width = 220; :>> height = 52; }
    }
}
