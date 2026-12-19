package memo_examples_gpca_pump_viewpoints_context_views_context_system_context_view {
    private import memo::*;

    view gpcaSystemContextView : MemoContextView {
        expose memo_examples_gpca_pump_gpca_architecture::gpcaPump;
        expose memo_examples_gpca_pump_gpca_context::actorNurse;
        expose memo_examples_gpca_pump_gpca_context::actorPatient;
        expose memo_examples_gpca_pump_gpca_context::actorPrescriber;
        expose memo_examples_gpca_pump_gpca_context::actorPharmacist;
        expose memo_examples_gpca_pump_gpca_operational::entityDrugReservoir;
        expose memo_examples_gpca_pump_gpca_operational::entityPharmacyDb;
        expose memo_examples_gpca_pump_gpca_operational::entityNeedle;
        expose memo_examples_gpca_pump_gpca_operational::entityPrescription;
        expose memo_examples_gpca_pump_gpca_operational::entityHospital;
        @MemoIdentity { :>> providedId = "VIEW-CTX-101"; :>> label = "GPCA system context"; :>> shortDescription = "People, supplies, information and conditions at the infusion pump boundary."; }
        doc /* The system boundary follows CriSys GPCA §2.1 and §2.4. The clinician enters the prescription and the patient requests boluses. */
        attribute :>> outputKind = (ViewOutputKind::diagram);
        attribute :>> autoPopulate = false;
        ref :>> subjectElement = memo_examples_gpca_pump_gpca_architecture::gpcaPump;
        ref :>> viewpointDefinition = contextViewpoint;
        part :>> selectionQuery {
            @MemoIdentity { :>> providedId = "QRY-CTX-101"; :>> label = "GPCA system context query"; }
            attribute :>> includeRelationshipKinds = ("InteractsInContext");
        }
    }
}
