package memo_examples_gpca_pump_gpca_physical {
    private import memo::*;
    private import ScalarValues::*;


    part mainController : ProcessingNode {
        @MemoIdentity { :>> providedId = "PN-001"; :>> label = "Main controller MCU"; }
        attribute :>> nodeKind = ProcessingNodeKind::microcontroller;
        attribute :>> processorArchitecture = "ARM Cortex-M4, lockstep-capable";
        attribute :>> safetyPartition = true;
        attribute :>> redundancyKind = "hardware watchdog plus independent flow cross-check";
        part mainControllerFlash : MemoryDevice {
            @MemoIdentity { :>> providedId = "MD-001"; :>> label = "Main controller flash"; }
            attribute :>> memoryKind = "NOR flash (256 KB ECC SRAM alongside)";
            attribute :>> capacityMB = 1 [mega*B];
            attribute :>> nonVolatile = true;
        }
    }
    part mainCyclicExecutive : RuntimeEnvironment {
        @MemoIdentity { :>> providedId = "RTE-001"; :>> label = "Bare-metal cyclic executive"; }
        attribute :>> environmentKind = "cyclic executive";
        attribute :>> osOrRtos = "bare-metal cyclic executive, 20 ms base step";
    }
    allocation mainCyclicExecutiveDeployment : DeployedOn allocate mainCyclicExecutive to mainController;
}
