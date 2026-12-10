// The approvals this pump is cleared under: one RegulatedDevice per jurisdiction. `memo standards check`
// reads their jurisdictions to decide which standards are required, so an EU and US launch pulls in the
// harmonised IEC/ISO packs and 21 CFR Part 820.
package memo_examples_gpca_pump_gpca_devices {
    private import memo::*;

    part deviceMdr : RegulatedDevice {
        @MemoIdentity { :>> providedId = "DEV-MDR"; :>> label = "GPCA pump MDR"; }
        attribute :>> jurisdiction = RegulatoryRegimeKind::MDR;
    }
    part deviceFda : RegulatedDevice {
        @MemoIdentity { :>> providedId = "DEV-FDA"; :>> label = "GPCA pump FDA 510(k)"; }
        attribute :>> jurisdiction = RegulatoryRegimeKind::FDA_510k;
    }
}
