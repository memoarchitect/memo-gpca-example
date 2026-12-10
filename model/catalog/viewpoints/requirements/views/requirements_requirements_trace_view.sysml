package memo_examples_gpca_pump_viewpoints_requirements_views_requirements_requirements_trace_view {
    private import memo::*;
    private import ScalarValues::*;


    view gpcaRequirementsTraceView : MemoDiagramView {
        expose memo_examples_gpca_pump_viewpoints_requirements_views_requirements_requirements_trace_view::*;
        @MemoIdentity { :>> providedId = "VIEW-REQ-101"; :>> label = "GPCA_RequirementsTraceabilityView"; :>> shortDescription = "Needs to system/software/hardware requirements to satisfying components and verification."; }
        attribute :>> outputKind = (ViewOutputKind::matrix);
        attribute :>> presentationKind = (PresentationKind::traceMatrix);
        attribute :>> viewKind = DiagramViewKind::grid;
        attribute :>> diagramType = "req";
        attribute :>> dataSourceDescription = "GPCA requirements with DerivesFrom, SatisfiedBy, and VerifiedBy links";
        attribute :>> autoPopulate = false;
        attribute :>> queryDescription = "The stakeholder needs, the risk-driven extension requirements derived from them, and the cases that verify each.";
        part :>> selectionQuery {
            @MemoIdentity { :>> providedId = "QRY-REQ-101"; :>> label = "GPCA_RequirementsTraceQuery"; }
            attribute :>> includeElementKinds = ("Need", "Requirement", "VerificationCase");
            attribute :>> includeElementIds = ("needSafeTherapy", "needEffectiveAnalgesia", "needTimelyAlarms", "needAuditableRecord", "reqDrugLibraryLimits", "reqPost", "reqPowerLossRetention", "reqOcclusion", "reqDoorOpen", "reqMaxHourlyDose", "reqEventLogging", "reqWatchdogSafeState", "reqStuckButton", "reqFlowCrossCheck", "reqPumpAccuracy", "reqAlarmLoudness", "reqBatteryBackup", "reqFreeFlowPrevention", "vcTemporalModeSafety", "vcOcclusion", "vcPost", "vcPowerLoss", "vcWatchdog", "vcHourlyMax", "vcPumpAccuracy", "vcAlarmLoudness", "vcFreeFlow", "vcStuckButton", "vcFlowCrossCheck", "vcDrugLibrary", "vcEventLog");
            attribute :>> includeRelationshipKinds = ("DerivesFrom", "SatisfiedBy", "VerifiedBy");
            attribute :>> includeLayers = ("requirements", "assurance");
            attribute :>> selectionExpression = "product == 'GPCA'";
            attribute :>> rationaleText = "Full derivation-to-verification traceability for design reviews.";
        }
        ref :>> viewpointDefinition = requirementsViewpoint;
    }
}
