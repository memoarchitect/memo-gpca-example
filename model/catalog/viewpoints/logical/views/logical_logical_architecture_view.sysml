package memo_examples_gpca_pump_viewpoints_logical_views_logical_logical_architecture_view {
    private import memo_viewpoints_definitions_layout::*;
    private import memo::*;
    private import ScalarValues::*;


    view gpcaLogicalArchitectureView : MemoDiagramView {
        expose memo_examples_gpca_pump_viewpoints_logical_views_logical_logical_architecture_view::*;
        attribute depth = 1;
        @MemoIdentity { :>> providedId = "VIEW-LOG-001"; :>> label = "GPCA_LogicalArchitectureView"; :>> shortDescription = "Logical decomposition of the GPCA system."; }
        doc /* Product-specific logical architecture view that references the default logical architecture viewpoint and is intended for design description and architecture communication. */
        attribute :>> outputKind = (ViewOutputKind::diagram);
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> diagramType = "bdd";
        attribute :>> dataSourceDescription = "GPCA architecture and interface model elements";
        attribute :>> autoPopulate = false;
        attribute :>> queryDescription = "The pump's five logical components and the logical connectors between them.";
        part :>> selectionQuery {
            @MemoIdentity { :>> providedId = "QRY-LOG-001"; :>> label = "GPCA_LogicalArchitectureQuery"; }
            attribute :>> includeElementKinds = ("LogicalComponent", "Interface", "MemoFunction");
            attribute :>> includeElementIds = ("gpcaPump");
            attribute :>> includeLayers = ("functions", "logical_structure", "interfaces");
            attribute :>> selectionExpression = "product == 'GPCA' and concern contains therapy control";
            attribute :>> rationaleText = "Auto-populate the GPCA logical architecture view from the core product model.";
        }
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        @MemoLayout { :>> autoLayout = false; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_architecture::gpcaPump"; :>> parentElement = ""; :>> x = 520; :>> y = 20; :>> width = 200; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_architecture::GpcaPumpSystem::lcOperatorInterface"; :>> parentElement = ""; :>> x = 20; :>> y = 240; :>> width = 220; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_architecture::GpcaPumpSystem::lcTherapyControl"; :>> parentElement = ""; :>> x = 270; :>> y = 240; :>> width = 220; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_architecture::GpcaPumpSystem::lcSafetyMonitoring"; :>> parentElement = ""; :>> x = 520; :>> y = 240; :>> width = 220; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_architecture::GpcaPumpSystem::lcDrugDelivery"; :>> parentElement = ""; :>> x = 770; :>> y = 240; :>> width = 220; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_examples_gpca_pump_gpca_architecture::GpcaPumpSystem::lcPowerSubsystem"; :>> parentElement = ""; :>> x = 1020; :>> y = 240; :>> width = 220; :>> height = 52; }
    }
}
