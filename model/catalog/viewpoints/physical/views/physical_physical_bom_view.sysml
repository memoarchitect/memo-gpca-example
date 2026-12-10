package memo_examples_gpca_pump_viewpoints_physical_views_physical_physical_bom_view {
    private import memo::*;
    private import ScalarValues::*;


    view gpcaPhysicalBomView : MemoDiagramView {
        expose memo_examples_gpca_pump_viewpoints_physical_views_physical_physical_bom_view::*;
        @MemoIdentity { :>> providedId = "VIEW-PHY-101"; :>> label = "GPCA_PhysicalBomView"; :>> shortDescription = "Hardware assemblies, processing node, physical ports, and part numbers."; }
        attribute :>> outputKind = (ViewOutputKind::table);
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        attribute :>> viewKind = DiagramViewKind::grid;
        attribute :>> diagramType = "bdd";
        attribute :>> dataSourceDescription = "GPCA hardware assemblies, processing node, and physical ports";
        attribute :>> autoPopulate = true;
        attribute :>> queryDescription = "The device assembly and its physical parts, the controller and its memory (UMN Fig 2.2).";
        part :>> selectionQuery {
            @MemoIdentity { :>> providedId = "QRY-PHY-101"; :>> label = "GPCA_PhysicalBomQuery"; }
            attribute :>> includeElementKinds = ("PhysicalAssembly", "HardwareAssembly", "ProcessingNode", "MemoryDevice");
            attribute :>> includeLayers = ("hardware_structure", "physical", "interfaces");
            attribute :>> selectionExpression = "product == 'GPCA'";
            attribute :>> rationaleText = "Auto-populate the physical BOM from the hardware and physical layers.";
        }
        ref :>> viewpointDefinition = physicalViewpoint;
    }
}
