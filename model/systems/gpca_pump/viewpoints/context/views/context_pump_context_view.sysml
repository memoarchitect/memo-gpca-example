package memo_examples_gpca_pump_viewpoints_context_views_context_pump_context_view {
    private import memo::*;
    private import ScalarValues::*;

    private import memo_examples_gpca_pump_gpca_context::*;
    private import memo_examples_gpca_pump_gpca_operational::*;

    view gpcaPumpContextView : MemoContextView {
        expose entityGpcaPump;
        expose actorPatient;
        expose actorNurse;
        expose actorPrescriber;
        expose actorPharmacist;
        expose actorTechnician;
        expose entityPharmacyDb;
        expose entityDrugReservoir;
        expose entityNeedle;
        expose entityPowerInfrastructure;
        expose hospitalWardContext;
        attribute depth = 1;
        @MemoIdentity { :>> providedId = "VIEW-CTX-102"; :>> label = "GPCA_PumpContextView"; :>> shortDescription = "The pump and everything that meets it directly: people, external systems and supplies, and the ward it is used in."; }
        doc /* The boundary of the pump. The wider figure, GPCA_SystemContextView, also shows links that do not touch the pump, such as the prescription read by the nurse. */
        attribute :>> outputKind = (ViewOutputKind::diagram);
        attribute :>> autoPopulate = false;
        ref :>> subjectElement = entityGpcaPump;
        part :>> selectionQuery {
            @MemoIdentity { :>> providedId = "QRY-CTX-102"; :>> label = "GPCA_PumpContextQuery"; }
            attribute :>> includeRelationshipKinds = ("InteractsInContext");
        }
        ref :>> viewpointDefinition = contextViewpoint;
    }
}
