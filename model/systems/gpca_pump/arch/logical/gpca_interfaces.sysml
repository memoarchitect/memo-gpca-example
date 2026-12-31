package memo_examples_gpca_pump_gpca_interfaces {
    private import memo::*;
    private import ScalarValues::*;

    private import memo_examples_gpca_pump_gpca_architecture::*;
    private import memo_examples_gpca_pump_gpca_physical::*;
    private import memo_examples_gpca_pump_gpca_behavior_subsystems::*;
    abstract interface def SensorDataInterface :> DataInterface {
        attribute :>> interfaceKind = InterfaceKind::data;
        attribute :>> protocolSemantics = "flow, air, occlusion, door, battery, cpu, memory, pump state";
    }
    port def SensorInputPort :> DataPort {
        in item sensorData : MemoItem;
        attribute :>> interfaceType = "SensorDataInterface";
    }
    abstract interface sensorInputInterface : LogicalInterface {
        @MemoIdentity { :>> providedId = "LI-005"; }
        attribute :>> interfaceKind = InterfaceKind::data;
        attribute :>> direction = DirectionKind::input;
        attribute :>> interactionPattern = "sensor feed";
        attribute :>> protocolSemantics = "flow, air, occlusion, door, battery, cpu, memory, pump state";
    }
    abstract interface actuatorCommandInterface : LogicalInterface {
        @MemoIdentity { :>> providedId = "LI-006"; }
        attribute :>> interfaceKind = InterfaceKind::control;
        attribute :>> direction = DirectionKind::output;
        attribute :>> interactionPattern = "commanded flow and annunciation outputs";
        attribute :>> protocolSemantics = "pump flow command, buzzer tone select, display content";
    }
    abstract interface operatorEntryInterface : LogicalInterface {
        @MemoIdentity { :>> providedId = "LI-007"; }
        attribute :>> interfaceKind = InterfaceKind::userInteraction;
        attribute :>> direction = DirectionKind::input;
        attribute :>> interactionPattern = "keypad entry with confirmation readback";
        attribute :>> protocolSemantics = "prescription fields, alarm silence, start/stop commands";
    }
    abstract interface eventLogInterface : LogicalInterface {
        @MemoIdentity { :>> providedId = "LI-008"; }
        attribute :>> interfaceKind = InterfaceKind::logging;
        attribute :>> direction = DirectionKind::output;
        attribute :>> interactionPattern = "append-only audit records";
        attribute :>> protocolSemantics = "timestamped therapy, alarm, and configuration events";
    }
    abstract interface hwSoftwareBus : PhysicalInterface {
        @MemoIdentity { :>> providedId = "PI-001"; :>> label = "HW_SW_DataBus"; }
        attribute :>> interfaceKind = InterfaceKind::digitalSignal;
        attribute :>> signalingKind = SignalingKind::digital;
        attribute :>> mediumKind = PhysicalMediumKind::electrical;
        attribute :>> protocol = "immediate data port mapping";
        attribute :>> direction = DirectionKind::inputOutput;
        attribute :>> bandwidth = "implementation-defined";
        attribute :>> timingConstraint = "same execution step where required";
        attribute :>> electricalStandard = "logical/AADL";
        attribute :>> nominalVoltageV = 3.3 [V];
        attribute :>> nominalCurrentA = 0.02 [A];
    }
    // Wired: the three physical interfaces whose controller-side connector is
    // modelled (gpca_physical). The rest are abstract until their ends are.
    interface pumpMotorDrive : PhysicalInterface connect gpcaDevice.controllerBoard.portMotorDrive to gpcaDevice.pumpMotorAssembly.portFlowCommandIn {
        @MemoIdentity { :>> providedId = "PI-002"; :>> label = "Pump motor step drive"; }
        attribute :>> interfaceKind = InterfaceKind::digitalSignal;
        attribute :>> signalingKind = SignalingKind::pulse;
        attribute :>> mediumKind = PhysicalMediumKind::electrical;
        attribute :>> protocol = "step/direction pulse train";
        attribute :>> direction = DirectionKind::output;
        attribute :>> timingConstraint = "step rate proportional to commanded flow";
        attribute :>> electricalStandard = "3.3V CMOS";
        attribute :>> nominalVoltageV = 3.3 [V];
        attribute :>> nominalCurrentA = 0.5 [A];
        attribute :>> protocolSemantics = "step/dir with enable interlock";
    }
    interface bolusButtonLine : PhysicalInterface connect gpcaDevice.bolusButton.portPendantOut to gpcaDevice.controllerBoard.portPatientPendant {
        @MemoIdentity { :>> providedId = "PI-003"; :>> label = "Bolus button input line"; }
        attribute :>> interfaceKind = InterfaceKind::digitalSignal;
        attribute :>> signalingKind = SignalingKind::discrete;
        attribute :>> mediumKind = PhysicalMediumKind::electrical;
        attribute :>> protocol = "debounced discrete input";
        attribute :>> direction = DirectionKind::input;
        attribute :>> timingConstraint = "debounce 50 ms; stuck-high detection after 60 s";
        attribute :>> electricalStandard = "3.3V CMOS, normally open";
        attribute :>> nominalVoltageV = 3.3 [V];
        attribute :>> nominalCurrentA = 0.001 [A];
    }
    attribute def OcclusionLinePressure :> PressureValue {
        assert constraint { self >= 0 [Pa] and self <= 206843 [Pa] }
    }
    attribute def MonitoredBatteryVoltage :> ElectricPotentialDifferenceValue {
        assert constraint { self >= 9.0 [V] and self <= 12.6 [V] }
    }
    // The ranges the data dictionary gives programmed values, each on the quantity it limits.
    attribute def DrugConcentrationSetting :> MassConcentrationValue {
        // kg/m^3 is numerically the mg/ml a prescription states.
        assert constraint { self >= 0 [kg/m^3] and self <= 999 [kg/m^3] }
    }
    attribute def InfusionRateSetting :> VolumeFlowRateValue {
        assert constraint { self >= 0 [mL/h] and self <= 999 [mL/h] }
    }
    attribute def KvoRateSetting :> VolumeFlowRateValue {
        assert constraint { self >= 0 [mL/h] and self <= 5 [mL/h] }
    }
    attribute def InfusionVolumeSetting :> VolumeValue {
        assert constraint { self >= 0 [mL] and self <= 999 [mL] }
    }
    attribute def InfusionDurationSetting :> DurationValue {
        assert constraint { self >= 0 [min] and self <= 999 [min] }
    }
    attribute def BolusFrequencySetting :> FrequencyValue {
        assert constraint { self >= 0 [1/h] and self <= 999 [1/h] }
    }

    interface occlusionAnalogLine : PhysicalInterface connect gpcaDevice.occlusionSensor.portOcclusionOut to gpcaDevice.controllerBoard.portSensorHarness {
        @MemoIdentity { :>> providedId = "PI-004"; :>> label = "Occlusion pressure analog line"; }
        attribute :>> interfaceKind = InterfaceKind::analogSignal;
        attribute :>> signalingKind = SignalingKind::analog;
        attribute :>> mediumKind = PhysicalMediumKind::electrical;
        attribute :>> direction = DirectionKind::input;
        attribute :>> electricalStandard = "ratiometric 0.5-4.5V";
        attribute :>> nominalVoltageV = 5 [V];
        attribute :>> nominalCurrentA = 0.01 [A];
        // 0 to 30 psi line pressure.
        attribute linePressure : OcclusionLinePressure;
    }
    abstract interface batteryMonitorLine : PhysicalInterface {
        @MemoIdentity { :>> providedId = "PI-005"; :>> label = "Battery voltage monitor line"; }
        attribute :>> interfaceKind = InterfaceKind::power;
        attribute :>> signalingKind = SignalingKind::analog;
        attribute :>> mediumKind = PhysicalMediumKind::electrical;
        attribute :>> direction = DirectionKind::input;
        attribute :>> electricalStandard = "divided battery rail to ADC";
        attribute :>> nominalVoltageV = 12 [V];
        attribute :>> nominalCurrentA = 0.001 [A];
        // Depleted at the low end, full at the high end.
        attribute batteryVoltage : MonitoredBatteryVoltage;
    }

    // ── System-level interfaces (CriSys Ch.3, I 1-I 11) ─────────
    abstract interface siDataEntry : LogicalInterface {
        @MemoIdentity { :>> providedId = "SI-001"; :>> label = "Data entry interface"; }
        attribute :>> interfaceKind = InterfaceKind::userInteraction;
        attribute :>> direction = DirectionKind::input;
        attribute :>> protocol = "CriSys I 1, I 2, I 3";
        attribute :>> protocolSemantics = "Prescription data entry (13 fields, PatientID_prog..NumberMax_pbolus_prog), control commands (9 mode-gated Boolean events), and drug reservoir data (ReservoirInitialVolume_prog)";
        attribute :>> interactionPattern = "clinician enter/edit/save with mode-gated commands";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1 Data Entry Interface"; }
    }
    abstract interface siBolusRequest : LogicalInterface {
        @MemoIdentity { :>> providedId = "SI-002"; :>> label = "Bolus request interface"; }
        attribute :>> interfaceKind = InterfaceKind::userInteraction;
        attribute :>> direction = DirectionKind::input;
        attribute :>> protocol = "CriSys I 4";
        attribute :>> protocolSemantics = "BolusRequest_prog: patient request for a patient bolus; accepted only in ACTIVE mode";
        attribute :>> interactionPattern = "patient pendant button press";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.2 Bolus Request Interface"; }
    }
    abstract interface siDrugFlow : LogicalInterface {
        @MemoIdentity { :>> providedId = "SI-003"; :>> label = "Drug flow interface"; }
        attribute :>> interfaceKind = InterfaceKind::fluidic;
        attribute :>> direction = DirectionKind::output;
        attribute :>> protocol = "CriSys I 5, I 6";
        attribute :>> protocolSemantics = "Physical drug delivery to the patient through the needle connected at the standard CCC connection point; represented by FlowRate_output (ml/hr)";
        attribute :>> interactionPattern = "continuous fluid path while infusing";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.3 Drug Flow Interface"; }
    }
    abstract interface siNotification : LogicalInterface {
        @MemoIdentity { :>> providedId = "SI-004"; :>> label = "Notification interface"; }
        attribute :>> interfaceKind = InterfaceKind::notification;
        attribute :>> direction = DirectionKind::output;
        attribute :>> protocol = "CriSys I 7, I 8";
        attribute :>> protocolSemantics = "Visual display of all active notification messages plus audio output (50 dB for 2 seconds per notification), ON mode only";
        attribute :>> interactionPattern = "visual list with per-notification audio annunciation";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.4 Notification Interface"; }
    }
    abstract interface siPharmacyDb : LogicalInterface {
        @MemoIdentity { :>> providedId = "SI-005"; :>> label = "Hospital pharmacy database interface"; }
        attribute :>> interfaceKind = InterfaceKind::data;
        attribute :>> direction = DirectionKind::inputOutput;
        attribute :>> protocol = "CriSys I 9, I 10, I 11";
        attribute :>> protocolSemantics = "Retrieves the safe-value set (concentration, VTBI, flow rate, bolus interval/count, KVO rate) where DrugName_hd = DrugName_prog; resets to defaults when no record matches";
        attribute :>> interactionPattern = "query/response safe-value lookup";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.5 Hospital Pharmacy Database Interface"; }
    }

    // ── CriSys Ch.3 data dictionary (prog / hd / output families) ─
    item ddPatientIDProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-005"; :>> label = "PatientID_prog"; }
        doc /* Hospital ID of the patient. It is part of the prescription, and the clinician enters it. */
        attribute :>> semantics = "Cannot be empty; alphanumeric without space.";
        attribute :>> unit = "NA";
        attribute :>> encoding = "String";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.1 Prescription Data"; }
    }
    item ddDrugNameProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-006"; :>> label = "DrugName_prog"; }
        doc /* Drug that the prescription orders. */
        attribute :>> semantics = "Cannot be empty; entered value must match DrugName_hd in the hospital pharmacy database.";
        attribute :>> unit = "NA";
        attribute :>> encoding = "String";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.1 Prescription Data"; }
    }
    item ddDrugConcentrationProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-007"; :>> label = "DrugConcentration_prog"; }
        doc /* Strength of the prescribed drug solution. */
        attribute :>> semantics = "Must be between DrugConcentration_lo_hd and DrugConcentration_hi_hd for DrugName_prog in the hospital database.";
        attribute :>> unit = "mg/ml";
        attribute quantity : DrugConcentrationSetting;
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.1 Prescription Data"; }
    }
    item ddVTBITotalProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-008"; :>> label = "VTBI_total_prog"; }
        doc /* Upper limit for the total solution volume infused under the prescription. */
        attribute :>> semantics = "Must be between VTBI_lo_hd and VTBI_hi_hd for DrugName_prog in the hospital database.";
        attribute :>> unit = "ml/hr";
        attribute quantity : InfusionRateSetting;
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.1 Prescription Data"; }
    }
    item ddDurationTotalProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-009"; :>> label = "Duration_total_prog"; }
        doc /* Length of the whole infusion under the prescription, counting BASAL, SQUARE BOLUS and PATIENT BOLUS delivery. */
        attribute :>> semantics = "Cannot be empty; should be >= 0.";
        attribute :>> unit = "minutes";
        attribute quantity : InfusionDurationSetting;
        attribute :>> encoding = "Time";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.1 Prescription Data"; }
    }
    item ddFlowRateBasalProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-010"; :>> label = "FlowRate_basal_prog"; }
        doc /* Programmed flow in BASAL mode. The default is FlowRate_lo_hd. */
        attribute :>> semantics = "Between FlowRate_lo_hd and FlowRate_hi_hd for DrugName_prog; should be < VTBI_total_prog / Duration_total_prog.";
        attribute :>> unit = "ml/hr";
        attribute quantity : InfusionRateSetting;
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.1 Prescription Data"; }
    }
    item ddFlowRateSbolusProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-011"; :>> label = "FlowRate_sbolus_prog"; }
        doc /* Programmed flow in SQUARE BOLUS mode. */
        attribute :>> semantics = ">= 0; if Duration_sbolus_prog or Interval_sbolus_prog > 0, must be between FlowRate_lo_hd and FlowRate_hi_hd.";
        attribute :>> unit = "ml/hr";
        attribute quantity : InfusionRateSetting;
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.1 Prescription Data"; }
    }
    item ddDurationSbolusProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-012"; :>> label = "Duration_sbolus_prog"; }
        doc /* Longest time one square bolus may run without a break. */
        attribute :>> semantics = ">= 0; if FlowRate_sbolus_prog or Interval_sbolus_prog > 0, must be < Interval_sbolus_prog and Duration_total_prog.";
        attribute :>> unit = "minutes";
        attribute quantity : InfusionDurationSetting;
        attribute :>> encoding = "Time";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.1 Prescription Data"; }
    }
    item ddIntervalSbolusProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-013"; :>> label = "Interval_sbolus_prog"; }
        doc /* Shortest time from the start of one square bolus to the start of the next. The first one starts Interval_sbolus_prog minutes after the infusion does. */
        attribute :>> semantics = ">= 0; if FlowRate_sbolus_prog or Duration_sbolus_prog > 0, must be > Duration_sbolus_prog.";
        attribute :>> unit = "minutes";
        attribute quantity : InfusionDurationSetting;
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.1 Prescription Data"; }
    }
    item ddFlowRatePbolusProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-014"; :>> label = "FlowRate_pbolus_prog"; }
        doc /* Programmed flow in PATIENT BOLUS mode. */
        attribute :>> semantics = ">= 0; if Duration_pbolus_prog or LockOutPeriod_pbolus_prog > 0, must be between FlowRate_lo_hd and FlowRate_hi_hd.";
        attribute :>> unit = "ml/hr";
        attribute quantity : InfusionRateSetting;
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.1 Prescription Data"; }
    }
    item ddDurationPbolusProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-015"; :>> label = "Duration_pbolus_prog"; }
        doc /* Longest time one patient bolus may run without a break. */
        attribute :>> semantics = ">= 0; if FlowRate_pbolus_prog or LockOutPeriod_pbolus_prog > 0, must be < LockOutPeriod_pbolus_prog and Duration_total_prog.";
        attribute :>> unit = "minutes";
        attribute quantity : InfusionDurationSetting;
        attribute :>> encoding = "Time";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.1 Prescription Data"; }
    }
    item ddLockOutPeriodPbolusProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-016"; :>> label = "LockOutPeriod_pbolus_prog"; }
        doc /* Lockout period: shortest time from the start of one patient bolus to the start of the next, whether the first one was completed or interrupted. */
        attribute :>> semantics = ">= 0; if FlowRate_pbolus_prog or Duration_pbolus_prog > 0, must be > Duration_pbolus_prog.";
        attribute :>> unit = "minutes";
        attribute quantity : InfusionDurationSetting;
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.1 Prescription Data"; }
    }
    item ddNumberMaxPbolusProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-017"; :>> label = "NumberMax_pbolus_prog"; }
        doc /* Upper limit for the number of patient boluses started within Duration_total_prog. */
        attribute :>> semantics = ">= 0; must be <= NumberMax_pbolus_hd for DrugName_prog in the hospital database.";
        attribute :>> unit = "per hour";
        attribute quantity : BolusFrequencySetting;
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.1 Prescription Data"; }
    }
    item ddSystemStartProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-018"; :>> label = "System_start_prog"; }
        doc /* Switches the system on. */
        attribute :>> semantics = "Can be commanded only if the system is in OFF mode.";
        attribute :>> unit = "NA";
        attribute :>> encoding = "Boolean event";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.2 Commands"; }
    }
    item ddSystemStopProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-019"; :>> label = "System_stop_prog"; }
        doc /* Switches the system off. */
        attribute :>> semantics = "Can be commanded only if the system is in ON mode.";
        attribute :>> unit = "NA";
        attribute :>> encoding = "Boolean event";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.2 Commands"; }
    }
    item ddInfusionInitiateProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-020"; :>> label = "Infusion_initiate_prog"; }
        doc /* Starts the drug infusion. */
        attribute :>> semantics = "Can be commanded only if the system is in ON mode.";
        attribute :>> unit = "NA";
        attribute :>> encoding = "Boolean event";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.2 Commands"; }
    }
    item ddInfusionInhibitProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-021"; :>> label = "Infusion_inhibit_prog"; }
        doc /* Holds the drug infusion. */
        attribute :>> semantics = "Can be commanded only if the system is in ON mode.";
        attribute :>> unit = "NA";
        attribute :>> encoding = "Boolean event";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.2 Commands"; }
    }
    item ddSystemSaveProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-022"; :>> label = "System_save_prog"; }
        doc /* Stores the prescription and the starting reservoir volume. */
        attribute :>> semantics = "Can be commanded only if the system is in ON mode.";
        attribute :>> unit = "NA";
        attribute :>> encoding = "Boolean event";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.2 Commands"; }
    }
    item ddNotificationCancelProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-023"; :>> label = "Notification_cancel_prog"; }
        doc /* Cancels the notification that is selected. */
        attribute :>> semantics = "Can be commanded only in ON mode and if a notification is selected.";
        attribute :>> unit = "NA";
        attribute :>> encoding = "Boolean event";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.2 Commands"; }
    }
    item ddDisableAudioProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-024"; :>> label = "Disable_audio_prog"; }
        doc /* Turns audible notifications off, for a time or for good. */
        attribute :>> semantics = "Default FALSE.";
        attribute :>> unit = "NA";
        attribute :>> encoding = "PERM | TEMP | FALSE";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.2 Commands"; }
    }
    item ddEnableAudioProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-025"; :>> label = "Enable_audio_prog"; }
        doc /* Turns audible notifications on again. */
        attribute :>> semantics = "Can be commanded only if audio is disabled.";
        attribute :>> unit = "NA";
        attribute :>> encoding = "Boolean event";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.2 Commands"; }
    }
    item ddDataConfigProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-026"; :>> label = "DataConfig_prog"; }
        doc /* Opens the configuration of the prescription data. The source spells it 'DataCofig_prog' in one place. */
        attribute :>> semantics = "Can be commanded only if the system is in ON mode.";
        attribute :>> unit = "NA";
        attribute :>> encoding = "Boolean event";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.2 Commands"; }
    }
    item ddReservoirInitialVolumeProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-027"; :>> label = "ReservoirInitialVolume_prog"; }
        doc /* Drug volume in the reservoir when the prescription is entered, as given on the reservoir label. */
        attribute :>> semantics = "Mandatory; shall be >= X ml (threshold left unspecified in the source draft).";
        attribute :>> unit = "ml";
        attribute quantity : InfusionVolumeSetting;
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.1.3 Drug Reservoir Data"; }
    }
    item ddBolusRequestProg : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-028"; :>> label = "BolusRequest_prog"; }
        doc /* The patient's request for a bolus. */
        attribute :>> semantics = "Can be commanded only if the system is in ACTIVE mode.";
        attribute :>> unit = "NA";
        attribute :>> encoding = "Boolean event";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.2 Bolus Request Interface"; }
    }
    item ddFlowRateOutput : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-029"; :>> label = "FlowRate_output"; }
        doc /* Drug flow in the delivery hose, sampled every X seconds in ON mode. */
        attribute :>> semantics = "None stated.";
        attribute :>> unit = "ml/hr";
        attribute quantity : InfusionRateSetting;
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.3 Drug Flow Interface"; }
    }
    item ddNotificationVisualOutput : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-030"; :>> label = "Notification_Visual_output"; }
        doc /* On-screen messages of all notifications that are active. */
        attribute :>> semantics = "Messages displayed only when the system is in ON mode.";
        attribute :>> unit = "NA";
        attribute :>> encoding = "List of String";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.4 Notification Interface"; }
    }
    item ddNotificationAudioOutput : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-031"; :>> label = "Notification_Audio_output"; }
        doc /* Sounds of the active notifications, in the sequence of Notification_Visual_output. */
        attribute :>> semantics = "Audio output possible only when the system is in ON mode.";
        attribute :>> unit = "NA";
        attribute :>> encoding = "List of Boolean";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.4 Notification Interface"; }
    }
    item ddDrugNameHd : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-032"; :>> label = "DrugName_hd"; }
        doc /* Drug in the hospital's list that corresponds to DrugName_prog. */
        attribute :>> semantics = "None stated.";
        attribute :>> unit = "NA";
        attribute :>> encoding = "String";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.5 Hospital Pharmacy Database Interface"; }
    }
    item ddDrugConcentrationHiHd : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-033"; :>> label = "DrugConcentration_hi_hd"; }
        doc /* Highest safe strength of a solution of DrugName_hd. */
        attribute :>> semantics = "None stated.";
        attribute :>> unit = "mg/ml";
        attribute quantity : DrugConcentrationSetting;
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.5 Hospital Pharmacy Database Interface"; }
    }
    item ddDrugConcentrationLoHd : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-034"; :>> label = "DrugConcentration_lo_hd"; }
        doc /* Lowest safe strength of a solution of DrugName_hd. */
        attribute :>> semantics = "None stated.";
        attribute :>> unit = "mg/ml";
        attribute quantity : DrugConcentrationSetting;
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.5 Hospital Pharmacy Database Interface"; }
    }
    item ddVTBIHiHd : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-035"; :>> label = "VTBI_hi_hd"; }
        doc /* Largest safe infusion volume of DrugName_hd. */
        attribute :>> semantics = "None stated.";
        attribute :>> unit = "ml/hr";
        attribute quantity : InfusionRateSetting;
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.5 Hospital Pharmacy Database Interface"; }
    }
    item ddVTBILoHd : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-036"; :>> label = "VTBI_lo_hd"; }
        doc /* Smallest safe infusion volume of DrugName_hd. */
        attribute :>> semantics = "Mandatory.";
        attribute :>> unit = "ml/hr";
        attribute quantity : InfusionRateSetting;
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.5 Hospital Pharmacy Database Interface"; }
    }
    item ddFlowRateHiHd : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-037"; :>> label = "FlowRate_hi_hd"; }
        doc /* Highest safe flow of DrugName_hd. */
        attribute :>> semantics = "Mandatory.";
        attribute :>> unit = "ml/hr";
        attribute quantity : InfusionRateSetting;
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.5 Hospital Pharmacy Database Interface"; }
    }
    item ddFlowRateLoHd : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-038"; :>> label = "FlowRate_lo_hd"; }
        doc /* Lowest safe flow of DrugName_hd. */
        attribute :>> semantics = "Mandatory.";
        attribute :>> unit = "ml/hr";
        attribute quantity : InfusionRateSetting;
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.5 Hospital Pharmacy Database Interface"; }
    }
    item ddIntervalPbolusHd : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-039"; :>> label = "Interval_pbolus_hd"; }
        doc /* Shortest safe time from the start of one patient bolus of DrugName_hd to the start of the next. */
        attribute :>> semantics = "Mandatory.";
        attribute :>> unit = "minutes";
        attribute quantity : InfusionDurationSetting;
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.5 Hospital Pharmacy Database Interface"; }
    }
    item ddNumberMaxPbolusHd : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-040"; :>> label = "NumberMax_pbolus_hd"; }
        doc /* Largest safe number of self-administered boluses of DrugName_hd. */
        attribute :>> semantics = "Mandatory.";
        attribute :>> unit = "per hr";
        attribute quantity : BolusFrequencySetting;
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.5 Hospital Pharmacy Database Interface"; }
    }
    item ddFlowRateKvoHd : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-041"; :>> label = "FlowRate_kvo_hd"; }
        doc /* Lowest flow of DrugName_hd that still keeps the vein open (KVO). The default is 0.1. */
        attribute :>> semantics = "Mandatory.";
        attribute :>> unit = "ml/hr";
        attribute quantity : KvoRateSetting;
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.5 Hospital Pharmacy Database Interface"; }
    }

    // ── MEMO functional-to-physical allocation abstractions ────
    // These three exchanges are the GPCA_Device.aadl port connections that
    // carry a logical flow; the remaining device connections are flows in
    // gpca_trace.
    //
    // Which functional exchange each one realizes is NOT written here. It is
    // the `allocate lf... to ex...` line in gpca_trace, which is the one
    // authority for the mapping.
    //
    interface exSensorVector : ComponentExchange
        connect gpcaDevice.gpcaDeviceSensors.snsSensorOut to gpcaSoftware.portSensorIn {
        @MemoIdentity { :>> providedId = "CE-001"; :>> label = "Sensor status vector exchange"; }
        attribute :>> exchangeKind = FlowKind::measurement;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "MEMO design extension allocated from LF-001; not a GPCA_Device.aadl connection"; }
    }
    interface exSoftwareOutput : ComponentExchange
        connect gpcaSoftware.portGpcaSwOut to gpcaDevice.gpcaActuators.actGpcaSwIn {
        @MemoIdentity { :>> providedId = "CE-002"; :>> label = "Software output exchange"; }
        doc /* GPCA_SW_OUT carries the whole output vector: the commanded flow rate the pump motor follows and the notification commands the annunciators sound and show. */
        attribute :>> exchangeKind = FlowKind::command;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: GPCA_Device.aadl, connection GPCA_SW.GPCA_SW_OUT -> GPCA_HW_Actuators.GPCA_SW_IN"; }
    }
    interface exPrescriptionEntry : ComponentExchange
        connect gpcaDevice.gpcaDeviceSensors.snsPresOut to gpcaSoftware.portPresIn {
        @MemoIdentity { :>> providedId = "CE-004"; :>> label = "Prescription entry exchange"; }
        attribute :>> exchangeKind = FlowKind::configuration;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: GPCA_Device.aadl, connection GPCA_HW_Sensors.PRES_OUT -> GPCA_SW.PRES_IN"; }
    }

    // ── GPCA_Device and hardware-subsystem ports (AADL, 1:1) ───
    // The published AADL hardware packages are interface wrappers: they do
    // not decompose into the individual physical parts modelled elsewhere in
    // this MEMO example. These features and their connections are therefore
    // kept exact and separate from that extended physical design content.
    // ── GPCA_SW top-level ports (AADL GPCA_SW.aadl features) ────
    // ── Software-module ports (AADL GPCA_SW.Impl subcomponent features) ──
    // The AADL packages declare these as features of each subcomponent, so
    // they are real ports here and the exchanges below reference them
    // directly. `portKind` follows the seven top-level GPCA_SW ports wherever
    // the feature name matches one of them, and otherwise the single FlowKind
    // every exchange across that feature carries — no path carried two.
    // TLM
    // CONFIG
    // ALARM
    // LOG
    // IM
    // OUTPUT
    // SYS_MON
    // SYS_STAT
    // ── GPCA_SW.Impl connections (AADL, 1:1) ────────────────────
    // A connection between two subcomponents is an interface. One from a
    // GPCA_SW boundary port into a subcomponent is a `binding`: immediate,
    // with nothing between the two ports, so they are one feature seen from
    // both sides (see memo_interfaces.sysml). ALARM_to_IM immediate is the
    // same-step alarm-response mechanism the formal properties rely on.
    binding ceOpCmdToTlm bind gpcaSoftware.portOpCmdIn = gpcaSoftware.tlm.portTlmOpCmdIn {
        @MemoIdentity { :>> providedId = "CE-101"; :>> label = "OP_CMDtoTLM"; }
        attribute exchangeKind : FlowKind = FlowKind::command;
        attribute timingSemantics : String = "immediate (same-step delivery, Communication_Properties::Timing => immediate)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    binding ceConstToTlm bind gpcaSoftware.portConstIn = gpcaSoftware.tlm.portTlmConstIn {
        @MemoIdentity { :>> providedId = "CE-102"; :>> label = "CONSTtoTLM"; }
        attribute exchangeKind : FlowKind = FlowKind::configuration;
        attribute timingSemantics : String = "immediate (same-step delivery, Communication_Properties::Timing => immediate)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceTlmOutToOutput : ComponentExchange
        connect gpcaSoftware.tlm.portTlmTlmModeOut to gpcaSoftware.outputBus.portOutputTlmModeIn {
        @MemoIdentity { :>> providedId = "CE-103"; :>> label = "TLM_OUT_toOUTPUT"; }
        attribute :>> exchangeKind = FlowKind::status;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceImToSysStat : ComponentExchange
        connect gpcaSoftware.infusionMgr.portImImOut to gpcaSoftware.systemStatus.portSysStatImIn {
        @MemoIdentity { :>> providedId = "CE-104"; :>> label = "IM_to_SYS_STAT"; }
        attribute :>> exchangeKind = FlowKind::status;
        // The source sets no Timing here: the AADL default, sampled, breaks the feedback cycle.
        attribute :>> timingSemantics = "sampled";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceTlmToSysStat : ComponentExchange
        connect gpcaSoftware.tlm.portTlmTlmModeOut to gpcaSoftware.systemStatus.portSysStatTlmModeIn {
        @MemoIdentity { :>> providedId = "CE-105"; :>> label = "TLM_to_SYS_STAT"; }
        attribute :>> exchangeKind = FlowKind::status;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    binding ceSensorToSysStat bind gpcaSoftware.portSensorIn = gpcaSoftware.systemStatus.portSysStatSensorIn {
        @MemoIdentity { :>> providedId = "CE-106"; :>> label = "SENSOR_to_SYS_STAT"; }
        attribute exchangeKind : FlowKind = FlowKind::measurement;
        attribute timingSemantics : String = "immediate (same-step delivery, Communication_Properties::Timing => immediate)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    binding ceConstToSysStat bind gpcaSoftware.portConstIn = gpcaSoftware.systemStatus.portSysStatConstIn {
        @MemoIdentity { :>> providedId = "CE-107"; :>> label = "CONST_to_SYS_STAT"; }
        attribute exchangeKind : FlowKind = FlowKind::configuration;
        attribute timingSemantics : String = "immediate (same-step delivery, Communication_Properties::Timing => immediate)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceConfigToSysStat : ComponentExchange
        connect gpcaSoftware.config.portConfigConfigOut to gpcaSoftware.systemStatus.portSysStatConfigIn {
        @MemoIdentity { :>> providedId = "CE-108"; :>> label = "CONFIG_to_SYS_STAT"; }
        attribute :>> exchangeKind = FlowKind::configuration;
        // The source sets no Timing here: the AADL default, sampled, breaks the feedback cycle.
        attribute :>> timingSemantics = "sampled";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceSysStatOutToOutput : ComponentExchange
        connect gpcaSoftware.systemStatus.portSysStatSysStatOut to gpcaSoftware.outputBus.portOutputSysStatIn {
        @MemoIdentity { :>> providedId = "CE-109"; :>> label = "SYS_STAT_OUT_toOUTPUT"; }
        attribute :>> exchangeKind = FlowKind::status;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceImToAlarm : ComponentExchange
        connect gpcaSoftware.infusionMgr.portImImOut to gpcaSoftware.alarm.portAlarmImIn {
        @MemoIdentity { :>> providedId = "CE-110"; :>> label = "IM_to_ALARM"; }
        attribute :>> exchangeKind = FlowKind::status;
        // The source sets no Timing here: the AADL default, sampled, breaks the feedback cycle.
        attribute :>> timingSemantics = "sampled";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceTlmToAlarm : ComponentExchange
        connect gpcaSoftware.tlm.portTlmTlmModeOut to gpcaSoftware.alarm.portAlarmTlmModeIn {
        @MemoIdentity { :>> providedId = "CE-111"; :>> label = "TLM_to_ALARM"; }
        attribute :>> exchangeKind = FlowKind::status;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceSysMonToAlarm : ComponentExchange
        connect gpcaSoftware.systemMonitor.portSysMonSysMonOut to gpcaSoftware.alarm.portAlarmSysMonIn {
        @MemoIdentity { :>> providedId = "CE-112"; :>> label = "SYS_MON_to_ALARM"; }
        attribute :>> exchangeKind = FlowKind::status;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    binding ceOpCmdToAlarm bind gpcaSoftware.portOpCmdIn = gpcaSoftware.alarm.portAlarmOpCmdIn {
        @MemoIdentity { :>> providedId = "CE-113"; :>> label = "OP_CMD_to_ALARM"; }
        attribute exchangeKind : FlowKind = FlowKind::command;
        attribute timingSemantics : String = "immediate (same-step delivery, Communication_Properties::Timing => immediate)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    binding ceDbToAlarm bind gpcaSoftware.portDbIn = gpcaSoftware.alarm.portAlarmDbIn {
        @MemoIdentity { :>> providedId = "CE-114"; :>> label = "DB_to_ALARM"; }
        attribute exchangeKind : FlowKind = FlowKind::configuration;
        attribute timingSemantics : String = "immediate (same-step delivery, Communication_Properties::Timing => immediate)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    binding ceSensorToAlarm bind gpcaSoftware.portSensorIn = gpcaSoftware.alarm.portAlarmSensorIn {
        @MemoIdentity { :>> providedId = "CE-115"; :>> label = "SENSOR_to_ALARM"; }
        attribute exchangeKind : FlowKind = FlowKind::measurement;
        attribute timingSemantics : String = "immediate (same-step delivery, Communication_Properties::Timing => immediate)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    binding ceConstToAlarm bind gpcaSoftware.portConstIn = gpcaSoftware.alarm.portAlarmConstIn {
        @MemoIdentity { :>> providedId = "CE-116"; :>> label = "CONST_to_ALARM"; }
        attribute exchangeKind : FlowKind = FlowKind::configuration;
        attribute timingSemantics : String = "immediate (same-step delivery, Communication_Properties::Timing => immediate)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceSysStatToAlarm : ComponentExchange
        connect gpcaSoftware.systemStatus.portSysStatSysStatOut to gpcaSoftware.alarm.portAlarmSysStatIn {
        @MemoIdentity { :>> providedId = "CE-117"; :>> label = "SYS_STAT_to_ALARM"; }
        attribute :>> exchangeKind = FlowKind::status;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceConfigToAlarm : ComponentExchange
        connect gpcaSoftware.config.portConfigConfigOut to gpcaSoftware.alarm.portAlarmConfigIn {
        @MemoIdentity { :>> providedId = "CE-118"; :>> label = "CONFIG_to_ALARM"; }
        attribute :>> exchangeKind = FlowKind::configuration;
        // The source sets no Timing here: the AADL default, sampled, breaks the feedback cycle.
        attribute :>> timingSemantics = "sampled";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceAlarmOutToOutput : ComponentExchange
        connect gpcaSoftware.alarm.portAlarmAlarmOut to gpcaSoftware.outputBus.portOutputAlarmIn {
        @MemoIdentity { :>> providedId = "CE-119"; :>> label = "ALARM_OUT_toOUTPUT"; }
        attribute :>> exchangeKind = FlowKind::alarm;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceTlmToConfig : ComponentExchange
        connect gpcaSoftware.tlm.portTlmTlmModeOut to gpcaSoftware.config.portConfigTlmModeIn {
        @MemoIdentity { :>> providedId = "CE-120"; :>> label = "TLM_to_CONFIG"; }
        attribute :>> exchangeKind = FlowKind::status;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    binding cePresToConfig bind gpcaSoftware.portPresIn = gpcaSoftware.config.portConfigPresIn {
        @MemoIdentity { :>> providedId = "CE-121"; :>> label = "PRES_to_CONFIG"; }
        attribute exchangeKind : FlowKind = FlowKind::configuration;
        attribute timingSemantics : String = "immediate (same-step delivery, Communication_Properties::Timing => immediate)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    binding ceOpCmdToConfig bind gpcaSoftware.portOpCmdIn = gpcaSoftware.config.portConfigOpCmdIn {
        @MemoIdentity { :>> providedId = "CE-122"; :>> label = "OP_CMD_to_CONFIG"; }
        attribute exchangeKind : FlowKind = FlowKind::command;
        attribute timingSemantics : String = "immediate (same-step delivery, Communication_Properties::Timing => immediate)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    binding ceDbToConfig bind gpcaSoftware.portDbIn = gpcaSoftware.config.portConfigDbIn {
        @MemoIdentity { :>> providedId = "CE-123"; :>> label = "DB_to_CONFIG"; }
        attribute exchangeKind : FlowKind = FlowKind::configuration;
        attribute timingSemantics : String = "immediate (same-step delivery, Communication_Properties::Timing => immediate)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    binding ceConsToConfig bind gpcaSoftware.portConstIn = gpcaSoftware.config.portConfigConstIn {
        @MemoIdentity { :>> providedId = "CE-124"; :>> label = "CONS_to_CONFIG"; }
        attribute exchangeKind : FlowKind = FlowKind::configuration;
        attribute timingSemantics : String = "immediate (same-step delivery, Communication_Properties::Timing => immediate)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceSysStatToConfig : ComponentExchange
        connect gpcaSoftware.systemStatus.portSysStatSysStatOut to gpcaSoftware.config.portConfigSysStatIn {
        @MemoIdentity { :>> providedId = "CE-125"; :>> label = "SYS_STAT_to_CONFIG"; }
        attribute :>> exchangeKind = FlowKind::status;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceConfigToOutput : ComponentExchange
        connect gpcaSoftware.config.portConfigConfigOut to gpcaSoftware.outputBus.portOutputConfigIn {
        @MemoIdentity { :>> providedId = "CE-126"; :>> label = "CONFIG_toOUTPUT"; }
        attribute :>> exchangeKind = FlowKind::configuration;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceTlmToIm : ComponentExchange
        connect gpcaSoftware.tlm.portTlmTlmModeOut to gpcaSoftware.infusionMgr.portImTlmModeIn {
        @MemoIdentity { :>> providedId = "CE-127"; :>> label = "TLM_to_IM"; }
        attribute :>> exchangeKind = FlowKind::status;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    binding ceOpCmdToIm bind gpcaSoftware.portOpCmdIn = gpcaSoftware.infusionMgr.portImOpCmdIn {
        @MemoIdentity { :>> providedId = "CE-128"; :>> label = "OP_CMD_to_IM"; }
        attribute exchangeKind : FlowKind = FlowKind::command;
        attribute timingSemantics : String = "immediate (same-step delivery, Communication_Properties::Timing => immediate)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    binding cePatientToIm bind gpcaSoftware.portPatientIn = gpcaSoftware.infusionMgr.portImPatientIn {
        @MemoIdentity { :>> providedId = "CE-129"; :>> label = "PATIENT_to_IM"; }
        attribute exchangeKind : FlowKind = FlowKind::command;
        attribute timingSemantics : String = "immediate (same-step delivery, Communication_Properties::Timing => immediate)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceConfigToIm : ComponentExchange
        connect gpcaSoftware.config.portConfigConfigOut to gpcaSoftware.infusionMgr.portImConfigIn {
        @MemoIdentity { :>> providedId = "CE-130"; :>> label = "CONFIG_to_IM"; }
        attribute :>> exchangeKind = FlowKind::configuration;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceAlarmToIm : ComponentExchange
        connect gpcaSoftware.alarm.portAlarmAlarmOut to gpcaSoftware.infusionMgr.portImAlarmIn {
        @MemoIdentity { :>> providedId = "CE-131"; :>> label = "ALARM_to_IM"; }
        attribute :>> exchangeKind = FlowKind::alarm;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceSysStatToIm : ComponentExchange
        connect gpcaSoftware.systemStatus.portSysStatSysStatOut to gpcaSoftware.infusionMgr.portImSysStatIn {
        @MemoIdentity { :>> providedId = "CE-132"; :>> label = "SYS_STAT_to_IM"; }
        attribute :>> exchangeKind = FlowKind::status;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceImToOutput : ComponentExchange
        connect gpcaSoftware.infusionMgr.portImImOut to gpcaSoftware.outputBus.portOutputImIn {
        @MemoIdentity { :>> providedId = "CE-133"; :>> label = "IM_toOUTPUT"; }
        attribute :>> exchangeKind = FlowKind::status;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceTlmToSysMon : ComponentExchange
        connect gpcaSoftware.tlm.portTlmTlmModeOut to gpcaSoftware.systemMonitor.portSysMonTlmModeIn {
        @MemoIdentity { :>> providedId = "CE-134"; :>> label = "TLM_to_SYS_MON"; }
        attribute :>> exchangeKind = FlowKind::status;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceSysMonToOutput : ComponentExchange
        connect gpcaSoftware.systemMonitor.portSysMonSysMonOut to gpcaSoftware.outputBus.portOutputSysMonIn {
        @MemoIdentity { :>> providedId = "CE-135"; :>> label = "SYS_MON_toOUTPUT"; }
        attribute :>> exchangeKind = FlowKind::status;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceTlmToLog : ComponentExchange
        connect gpcaSoftware.tlm.portTlmTlmModeOut to gpcaSoftware.logging.portLogTlmModeIn {
        @MemoIdentity { :>> providedId = "CE-136"; :>> label = "TLM_to_LOG"; }
        attribute :>> exchangeKind = FlowKind::status;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceConfigToLog : ComponentExchange
        connect gpcaSoftware.config.portConfigConfigOut to gpcaSoftware.logging.portLogConfigIn {
        @MemoIdentity { :>> providedId = "CE-137"; :>> label = "CONFIG_to_LOG"; }
        attribute :>> exchangeKind = FlowKind::configuration;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceAlarmToLog : ComponentExchange
        connect gpcaSoftware.alarm.portAlarmAlarmOut to gpcaSoftware.logging.portLogAlarmIn {
        @MemoIdentity { :>> providedId = "CE-138"; :>> label = "ALARM_to_LOG"; }
        attribute :>> exchangeKind = FlowKind::alarm;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceSysStatToLog : ComponentExchange
        connect gpcaSoftware.systemStatus.portSysStatSysStatOut to gpcaSoftware.logging.portLogSysStatIn {
        @MemoIdentity { :>> providedId = "CE-139"; :>> label = "SYS_STAT_to_LOG"; }
        attribute :>> exchangeKind = FlowKind::status;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceImToLog : ComponentExchange
        connect gpcaSoftware.infusionMgr.portImImOut to gpcaSoftware.logging.portLogImIn {
        @MemoIdentity { :>> providedId = "CE-140"; :>> label = "IM_to_LOG"; }
        attribute :>> exchangeKind = FlowKind::status;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    interface ceLogToOutput : ComponentExchange
        connect gpcaSoftware.logging.portLogLogOut to gpcaSoftware.outputBus.portOutputLogIn {
        @MemoIdentity { :>> providedId = "CE-141"; :>> label = "LOG_toOUTPUT"; }
        attribute :>> exchangeKind = FlowKind::audit;
        attribute :>> timingSemantics = "immediate";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    binding ceOutputToGpcaOut bind gpcaSoftware.outputBus.portOutputGpcaSwOut = gpcaSoftware.portGpcaSwOut {
        @MemoIdentity { :>> providedId = "CE-142"; :>> label = "OUTPUT_to_GPCA_OUT"; }
        attribute exchangeKind : FlowKind = FlowKind::status;
        attribute timingSemantics : String = "immediate (same-step delivery, Communication_Properties::Timing => immediate)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
    }
    // ── Text macros (App. A.3 internal state variables) ─────────
    item ddActualInfusionDurationMacro : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-042"; :>> label = "Actual_Infusion_Duration_macro"; }
        doc /* Time spent in ACTIVE mode under the current prescription, counted from the start of the infusion. */
        attribute :>> semantics = "Internal variable; reset to 0 every time infusion is initiated with a new prescription (REQ 12/13).";
        attribute :>> unit = "minutes";
        attribute :>> encoding = "Time";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.3 Text Macros"; }
    }
    item ddActualVolumeInfusedMacro : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-043"; :>> label = "Actual_Volume_Infused_macro"; }
        doc /* Drug volume delivered within Actual_Infusion_Duration_macro. It decides when the infusion is complete (REQ-CS-28) and when the VTBI is exceeded (REQ-CS-20). */
        attribute :>> semantics = "Internal variable; default 0; reset to 0 on infusion initiation.";
        attribute :>> unit = "ml/hr";
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.3 Text Macros"; }
    }
    item ddFlowRateModeMacro : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-044"; :>> label = "FlowRate_Mode_macro"; }
        doc /* Rate programmed for the mode in effect: FlowRate_kvo_hd for PAUSED, FlowRate_basal_prog for BASAL, FlowRate_sbolus_prog for SQUARE BOLUS and FlowRate_pbolus_prog for PATIENT BOLUS. */
        attribute :>> semantics = "Internal variable; set by the system when entering the respective mode.";
        attribute :>> unit = "ml/hr";
        attribute :>> encoding = "Positive Integer";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.3 Text Macros"; }
    }
    item ddInhibitedInfusionMacro : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-045"; :>> label = "Inhibited_Infusion_macro"; }
        doc /* TRUE while the notification in effect holds all infusion (Inhibit Infusion in the table of REQ-CS-59). It becomes FALSE when that notification is cancelled or the pump goes to OFF. */
        attribute :>> semantics = "Internal variable set per the REQ 59 action table; drives REQ 30/37 transitions.";
        attribute :>> unit = "-";
        attribute :>> encoding = "Boolean";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.3 Text Macros"; }
    }
    item ddInhibitedBolusMacro : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-046"; :>> label = "Inhibited_Bolus_macro"; }
        doc /* TRUE while the notification in effect holds square boluses (Inhibit Square Bolus in the table of REQ-CS-59). It becomes FALSE on cancellation or in OFF. */
        attribute :>> semantics = "Internal variable set per the REQ 59 action table; drives REQ 31/34/39 guards.";
        attribute :>> unit = "-";
        attribute :>> encoding = "Boolean";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.3 Text Macros"; }
    }
    item ddInhibitedPatientBolusMacro : InterfaceItem {
        attribute :>> itemKind = InterfaceItemKind::data;
        @MemoIdentity { :>> providedId = "DD-047"; :>> label = "Inhibited_PatientBolus_macro"; }
        doc /* TRUE while the notification in effect holds patient boluses (Inhibit Patient Bolus in the table of REQ-CS-59). It becomes FALSE on cancellation or in OFF. */
        attribute :>> semantics = "Internal variable set per the REQ 59 action table; drives REQ 25/35/36/38 guards.";
        attribute :>> unit = "-";
        attribute :>> encoding = "Boolean";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.3 Text Macros"; }
    }

    // ── AADL data types (DATATYPES.aadl) ─────────────────────────
    // Each record an AADL data port carries, with its fields. The flow over
    // each exchange is typed by the record its source port sends.
    item def AlarmOutputs :> InterfaceItem {
        @MemoIdentity { :>> label = "Alarm_Outputs"; :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/DATATYPES.aadl (Alarm_Outputs.Impl)"; }
        attribute :>> itemKind = InterfaceItemKind::data;
        attribute isAudioDisabled : Integer;
        attribute notificationMessage : Integer;
        attribute audioNotificationCommand : Integer;
        attribute highestLevelAlarm : Integer;
        attribute logMessageId : Integer;
    }
    item def ConfigOutputs :> InterfaceItem {
        @MemoIdentity { :>> label = "Config_Outputs"; :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/DATATYPES.aadl (Config_Outputs.Impl)"; }
        attribute :>> itemKind = InterfaceItemKind::data;
        attribute patientId : Integer;
        attribute drugName : Integer;
        attribute drugConcentration : Integer;
        attribute infusionTotalDuration : Integer;
        attribute vtbiTotal : Integer;
        attribute flowRateBasal : Integer;
        attribute flowRateIntermittentBolus : Integer;
        attribute durationIntermittentBolus : Integer;
        attribute intervalIntermittentBolus : Integer;
        attribute flowRatePatientBolus : Integer;
        attribute durationPatientBolus : Integer;
        attribute lockoutPeriodPatientBolus : Integer;
        attribute maxNumberOfPatientBolus : Integer;
        attribute flowRateKvo : Integer;
        attribute enteredReservoirVolume : Integer;
        attribute reservoirVolume : Integer;
        attribute configured : Integer;
        attribute errorMessageId : Integer;
        attribute requestConfigType : Boolean;
        attribute requestConfirmInfusionInitiate : Boolean;
        attribute requestPatientDrugInfo : Boolean;
        attribute requestInfusionInfo : Boolean;
        attribute logMessageId : Integer;
        attribute configTimer : Integer;
        attribute configMode : Integer;
    }
    item def DeviceConfigurationInputs :> InterfaceItem {
        @MemoIdentity { :>> label = "Device_Configuration_Inputs"; :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/DATATYPES.aadl (Device_Configuration_Inputs.Impl)"; }
        attribute :>> itemKind = InterfaceItemKind::data;
        attribute audioEnableDuration : Integer;
        attribute audioLevel : Integer;
        attribute configWarningDuration : Integer;
        attribute emptyReservoir : Integer;
        attribute lowReservoir : Integer;
        attribute maxConfigDuration : Integer;
        attribute maxDurationOverInfusion : Integer;
        attribute maxDurationUnderInfusion : Integer;
        attribute maxPausedDuration : Integer;
        attribute maxIdleDuration : Integer;
        attribute toleranceMax : Integer;
        attribute toleranceMin : Integer;
        attribute logInterval : Integer;
        attribute systemTestInteval : Integer;
        attribute maxDisplayDuration : Integer;
        attribute maxConfirmStopDuration : Integer;
    }
    item def DeviceSensorInputs :> InterfaceItem {
        @MemoIdentity { :>> label = "Device_Sensor_Inputs"; :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/DATATYPES.aadl (Device_Sensor_Inputs.Impl)"; }
        attribute :>> itemKind = InterfaceItemKind::data;
        attribute flowRate : Integer;
        attribute flowRateNotStable : Boolean;
        attribute airInLine : Boolean;
        attribute occlusion : Boolean;
        attribute doorOpen : Boolean;
        attribute temp : Boolean;
        attribute airPressure : Boolean;
        attribute humidity : Boolean;
        attribute batteryDepleted : Boolean;
        attribute batteryLow : Boolean;
        attribute batteryUnableToCharge : Boolean;
        attribute supplyVoltage : Boolean;
        attribute cpuInError : Boolean;
        attribute rtcInError : Boolean;
        attribute watchdogInterrupted : Boolean;
        attribute memoryCorrupted : Boolean;
        attribute log : Boolean;
        attribute pumpTooHot : Boolean;
        attribute pumpOverheated : Boolean;
        attribute pumpPrimed : Boolean;
        attribute postSuccessful : Boolean;
    }
    item def DrugDatabaseInputs :> InterfaceItem {
        @MemoIdentity { :>> label = "Drug_Database_Inputs"; :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/DATATYPES.aadl (Drug_Database_Inputs.Impl)"; }
        attribute :>> itemKind = InterfaceItemKind::data;
        attribute knownPrescription : Boolean;
        attribute drugName : Integer;
        attribute drugConcentrationHigh : Integer;
        attribute drugConcentrationLow : Integer;
        attribute vtbiHigh : Integer;
        attribute vtbiLow : Integer;
        attribute intevalPatientBolus : Integer;
        attribute numberMaxPatientBolus : Integer;
        attribute flowRateKvo : Integer;
        attribute flowRateHigh : Integer;
        attribute flowRateLow : Integer;
    }
    item def GpcaSwOutputs :> InterfaceItem {
        @MemoIdentity { :>> label = "GPCA_SW_Outputs"; :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/DATATYPES.aadl (GPCA_SW_Outputs.Impl)"; }
        attribute :>> itemKind = InterfaceItemKind::data;
        attribute requestConfirmStop : Boolean;
        attribute currentSystemMode : Integer;
        attribute volumeInfused : Integer;
        attribute reservoirVolume : Integer;
        attribute isAudioDisabled : Integer;
        attribute notificationMessage : Integer;
        attribute audioNotificationCommand : Integer;
        attribute patientId : Integer;
        attribute drugName : Integer;
        attribute drugConcentration : Integer;
        attribute infusionTotalDuration : Integer;
        attribute vtbiTotal : Integer;
        attribute flowRateBasal : Integer;
        attribute flowRateIntermittentBolus : Integer;
        attribute durationIntermittentBolus : Integer;
        attribute intervalIntermittentBolus : Integer;
        attribute flowRatePatientBolus : Integer;
        attribute durationPatientBolus : Integer;
        attribute lockoutPeriodPatientBolus : Integer;
        attribute maxNumberOfPatientBolus : Integer;
        attribute flowRateKvo : Integer;
        attribute enteredReservoirVolume : Integer;
        attribute configured : Integer;
        attribute errorMessageId : Integer;
        attribute requestConfigType : Boolean;
        attribute requestConfirmInfusionInitiate : Boolean;
        attribute requestPatientDrugInfo : Boolean;
        attribute requestInfusionInfo : Boolean;
    }
    item def InfusionManagerOutputs :> InterfaceItem {
        @MemoIdentity { :>> label = "Infusion_Manager_Outputs"; :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/DATATYPES.aadl (Infusion_Manager_Outputs.Impl)"; }
        attribute :>> itemKind = InterfaceItemKind::data;
        attribute commandedFlowRate : Integer;
        attribute currentSystemMode : Integer;
        attribute newInfusion : Boolean;
        attribute logMessageId : Integer;
        attribute actualInfusionDuration : Integer;
    }
    item def LogOutput :> InterfaceItem {
        @MemoIdentity { :>> label = "Log_Output"; :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/DATATYPES.aadl (Log_Output.Impl)"; }
        attribute :>> itemKind = InterfaceItemKind::data;
        attribute log : Integer;
        attribute loggingFailed : Boolean;
    }
    item def OperatorCommands :> InterfaceItem {
        @MemoIdentity { :>> label = "Operator_Commands"; :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/DATATYPES.aadl (Operator_Commands.Impl)"; }
        attribute :>> itemKind = InterfaceItemKind::data;
        attribute systemStart : Boolean;
        attribute systemStop : Boolean;
        attribute infusionInitiate : Boolean;
        attribute infusionInhibit : Boolean;
        attribute infusionCancel : Boolean;
        attribute dataConfig : Boolean;
        attribute next : Boolean;
        attribute back : Boolean;
        attribute cancel : Boolean;
        attribute keyboard : Boolean;
        attribute disableAudio : Integer;
        attribute notificationCancel : Boolean;
        attribute configurationType : Integer;
        attribute confirmStop : Boolean;
    }
    item def PatientInputs :> InterfaceItem {
        @MemoIdentity { :>> label = "Patient_Inputs"; :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/DATATYPES.aadl (Patient_Inputs.Impl)"; }
        attribute :>> itemKind = InterfaceItemKind::data;
        attribute patientBolusRequest : Boolean;
    }
    item def PrescriptionInputs :> InterfaceItem {
        @MemoIdentity { :>> label = "Prescription_Inputs"; :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/DATATYPES.aadl (Prescription_Inputs.Impl)"; }
        attribute :>> itemKind = InterfaceItemKind::data;
        attribute patientId : Integer;
        attribute drugName : Integer;
        attribute drugConcentration : Integer;
        attribute vtbiTotal : Integer;
        attribute totalDuration : Integer;
        attribute flowRateBasal : Integer;
        attribute flowRateIntermittentBolus : Integer;
        attribute durationIntermittentBolus : Integer;
        attribute intervalIntermittentBolus : Integer;
        attribute flowRatePatientBolus : Integer;
        attribute durationPatientBolus : Integer;
        attribute lockoutPeriodPatientBolus : Integer;
        attribute maxNumberOfPatientBolus : Integer;
        attribute enteredReservoirVolume : Integer;
    }
    item def SystemMonitorOutput :> InterfaceItem {
        @MemoIdentity { :>> label = "System_Monitor_Output"; :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/DATATYPES.aadl (System_Monitor_Output.Impl)"; }
        attribute :>> itemKind = InterfaceItemKind::data;
        attribute systemMonitorFailed : Boolean;
    }
    item def SystemStatusOutputs :> InterfaceItem {
        @MemoIdentity { :>> label = "System_Status_Outputs"; :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/DATATYPES.aadl (System_Status_Outputs.Impl)"; }
        attribute :>> itemKind = InterfaceItemKind::data;
        attribute reservoirEmpty : Boolean;
        attribute reservoirVolume : Integer;
        attribute volumeInfused : Integer;
        attribute logMessageId : Integer;
        attribute inTherapy : Boolean;
    }
    item def TopLevelModeOutputs :> InterfaceItem {
        @MemoIdentity { :>> label = "Top_Level_Mode_Outputs"; :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/DATATYPES.aadl (Top_Level_Mode_Outputs.Impl)"; }
        attribute :>> itemKind = InterfaceItemKind::data;
        attribute systemOn : Boolean;
        attribute requestConfirmStop : Boolean;
        attribute logMessageId : Integer;
    }

    // ── What moves over each exchange ────────────────────────────────
    // Each interface above is the connection between two ports; the flow
    // here is what crosses it, between the same two ports, named for its
    // exchange with a `Flow` suffix (`ceTlmOutToOutput` the interface,
    // `ceTlmOutToOutputFlow` the transfer). CR-ONT-076 asks that every
    // exchange carries one, and compares the ends, not the names.
    //
    // The ends are the PORTS, not the components — the port-level topology
    // AADL declares. gpca_trace.sysml keeps the component-level dependencies;
    // AADL distinguishes the two granularities and so does this.
    //
    // The 15 GPCA_SW.Impl connections from a GPCA_SW boundary port into a
    // subcomponent's port are not here. They are `binding`s, declared with
    // the exchanges above: each is `immediate (same-step delivery)` with no
    // delay, queue or budget of its own, so the boundary port IS the inner
    // port seen from outside and nothing travels between them.
    flow exSensorVectorFlow of DeviceSensorInputs from gpcaDevice.gpcaDeviceSensors.snsSensorOut to gpcaSoftware.portSensorIn;
    flow exSoftwareOutputFlow of GpcaSwOutputs from gpcaSoftware.portGpcaSwOut to gpcaDevice.gpcaActuators.actGpcaSwIn;
    flow exPrescriptionEntryFlow of PrescriptionInputs from gpcaDevice.gpcaDeviceSensors.snsPresOut to gpcaSoftware.portPresIn;
    flow ceTlmOutToOutputFlow of TopLevelModeOutputs from gpcaSoftware.tlm.portTlmTlmModeOut to gpcaSoftware.outputBus.portOutputTlmModeIn;
    flow ceImToSysStatFlow of InfusionManagerOutputs from gpcaSoftware.infusionMgr.portImImOut to gpcaSoftware.systemStatus.portSysStatImIn;
    flow ceTlmToSysStatFlow of TopLevelModeOutputs from gpcaSoftware.tlm.portTlmTlmModeOut to gpcaSoftware.systemStatus.portSysStatTlmModeIn;
    flow ceConfigToSysStatFlow of ConfigOutputs from gpcaSoftware.config.portConfigConfigOut to gpcaSoftware.systemStatus.portSysStatConfigIn;
    flow ceSysStatOutToOutputFlow of SystemStatusOutputs from gpcaSoftware.systemStatus.portSysStatSysStatOut to gpcaSoftware.outputBus.portOutputSysStatIn;
    flow ceImToAlarmFlow of InfusionManagerOutputs from gpcaSoftware.infusionMgr.portImImOut to gpcaSoftware.alarm.portAlarmImIn;
    flow ceTlmToAlarmFlow of TopLevelModeOutputs from gpcaSoftware.tlm.portTlmTlmModeOut to gpcaSoftware.alarm.portAlarmTlmModeIn;
    flow ceSysMonToAlarmFlow of SystemMonitorOutput from gpcaSoftware.systemMonitor.portSysMonSysMonOut to gpcaSoftware.alarm.portAlarmSysMonIn;
    flow ceSysStatToAlarmFlow of SystemStatusOutputs from gpcaSoftware.systemStatus.portSysStatSysStatOut to gpcaSoftware.alarm.portAlarmSysStatIn;
    flow ceConfigToAlarmFlow of ConfigOutputs from gpcaSoftware.config.portConfigConfigOut to gpcaSoftware.alarm.portAlarmConfigIn;
    flow ceAlarmOutToOutputFlow of AlarmOutputs from gpcaSoftware.alarm.portAlarmAlarmOut to gpcaSoftware.outputBus.portOutputAlarmIn;
    flow ceTlmToConfigFlow of TopLevelModeOutputs from gpcaSoftware.tlm.portTlmTlmModeOut to gpcaSoftware.config.portConfigTlmModeIn;
    flow ceSysStatToConfigFlow of SystemStatusOutputs from gpcaSoftware.systemStatus.portSysStatSysStatOut to gpcaSoftware.config.portConfigSysStatIn;
    flow ceConfigToOutputFlow of ConfigOutputs from gpcaSoftware.config.portConfigConfigOut to gpcaSoftware.outputBus.portOutputConfigIn;
    flow ceTlmToImFlow of TopLevelModeOutputs from gpcaSoftware.tlm.portTlmTlmModeOut to gpcaSoftware.infusionMgr.portImTlmModeIn;
    flow ceConfigToImFlow of ConfigOutputs from gpcaSoftware.config.portConfigConfigOut to gpcaSoftware.infusionMgr.portImConfigIn;
    flow ceAlarmToImFlow of AlarmOutputs from gpcaSoftware.alarm.portAlarmAlarmOut to gpcaSoftware.infusionMgr.portImAlarmIn;
    flow ceSysStatToImFlow of SystemStatusOutputs from gpcaSoftware.systemStatus.portSysStatSysStatOut to gpcaSoftware.infusionMgr.portImSysStatIn;
    flow ceImToOutputFlow of InfusionManagerOutputs from gpcaSoftware.infusionMgr.portImImOut to gpcaSoftware.outputBus.portOutputImIn;
    flow ceTlmToSysMonFlow of TopLevelModeOutputs from gpcaSoftware.tlm.portTlmTlmModeOut to gpcaSoftware.systemMonitor.portSysMonTlmModeIn;
    flow ceSysMonToOutputFlow of SystemMonitorOutput from gpcaSoftware.systemMonitor.portSysMonSysMonOut to gpcaSoftware.outputBus.portOutputSysMonIn;
    flow ceTlmToLogFlow of TopLevelModeOutputs from gpcaSoftware.tlm.portTlmTlmModeOut to gpcaSoftware.logging.portLogTlmModeIn;
    flow ceConfigToLogFlow of ConfigOutputs from gpcaSoftware.config.portConfigConfigOut to gpcaSoftware.logging.portLogConfigIn;
    flow ceAlarmToLogFlow of AlarmOutputs from gpcaSoftware.alarm.portAlarmAlarmOut to gpcaSoftware.logging.portLogAlarmIn;
    flow ceSysStatToLogFlow of SystemStatusOutputs from gpcaSoftware.systemStatus.portSysStatSysStatOut to gpcaSoftware.logging.portLogSysStatIn;
    flow ceImToLogFlow of InfusionManagerOutputs from gpcaSoftware.infusionMgr.portImImOut to gpcaSoftware.logging.portLogImIn;
    flow ceLogToOutputFlow of LogOutput from gpcaSoftware.logging.portLogLogOut to gpcaSoftware.outputBus.portOutputLogIn;
}
