package memo_examples_gpca_pump_gpca_architecture {
    private import memo::*;
    private import memo_examples_gpca_pump_gpca_requirements::*;
    private import ScalarValues::*;


    part def GpcaPumpSystem specializes memo_architecture_logical_structure::System {
        @MemoIdentity { :>> label = "GPCA Infusion Pump"; }
        attribute :>> systemBoundaryDescription = "The general-purpose infusion pump: its logical decomposition; the device hardware and software realize it.";
        // ── Logical components ──────────────────────────────────────
        part lcTherapyControl : LogicalComponent {
            @MemoIdentity { :>> providedId = "LC-001"; :>> label = "Therapy control subsystem"; }
            attribute :>> responsibility = "Owns therapy state, prescription execution, and dose limiting.";
            attribute :>> decompositionLevel = "subsystem";
            attribute :>> safetyPartition = "safety-critical partition";
        }
        part lcSafetyMonitoring : LogicalComponent {
            @MemoIdentity { :>> providedId = "LC-002"; :>> label = "Safety monitoring subsystem"; }
            attribute :>> responsibility = "Detects exceptional conditions and drives the pump to a safe state.";
            attribute :>> decompositionLevel = "subsystem";
            attribute :>> safetyPartition = "safety-critical partition";
        }
        part lcOperatorInterface : LogicalComponent {
            @MemoIdentity { :>> providedId = "LC-003"; :>> label = "Operator interface subsystem"; }
            attribute :>> responsibility = "Prescription entry, status display, and alarm annunciation to users.";
            attribute :>> decompositionLevel = "subsystem";
            attribute :>> safetyPartition = "interference-free from therapy control";
        }
        part lcDrugDelivery : LogicalComponent {
            @MemoIdentity { :>> providedId = "LC-004"; :>> label = "Drug delivery subsystem"; }
            attribute :>> responsibility = "Fluid path: reservoir, tubing, pump mechanism, and delivery sensors.";
            attribute :>> decompositionLevel = "subsystem";
            attribute :>> safetyPartition = "safety-critical partition";
        }
        part lcPowerSubsystem : LogicalComponent {
            @MemoIdentity { :>> providedId = "LC-005"; :>> label = "Power subsystem"; }
            attribute :>> responsibility = "Mains and battery power management with depletion warning.";
            attribute :>> decompositionLevel = "subsystem";
            attribute :>> safetyPartition = "supporting partition";
        }

        // Native SysML message: the safety monitor's alarm notification is a flow
        // between the two logical components, not an opaque InteractionMessage.
        message alarmNotification of LogicalExchangeItem from lcSafetyMonitoring to lcOperatorInterface;
        // How the subsystems are connected to each other (internal block diagram).
        connection : LogicalConnector connect lcTherapyControl to lcDrugDelivery {
            attribute :>> contentKind = FlowContentKind::command;
            attribute :>> direction = DirectionKind::output;
        }
        connection : LogicalConnector connect lcPowerSubsystem to lcTherapyControl {
            attribute :>> contentKind = FlowContentKind::energy;
            attribute :>> direction = DirectionKind::output;
        }
        connection : LogicalConnector connect lcPowerSubsystem to lcDrugDelivery {
            attribute :>> contentKind = FlowContentKind::energy;
            attribute :>> direction = DirectionKind::output;
        }
    }

    part gpcaPump : GpcaPumpSystem {
        @MemoIdentity { :>> providedId = "SYS-001"; :>> label = "GPCA Infusion Pump"; }
    }

    // The logical architecture is realized by the product architecture, as a whole: the pump is
    // realized by the device boundary (the AADL GPCA_Device) and by the software deployed onto it
    // (GPCA_SW). Logical and product structures stay separate; this allocation joins them.
    allocation deviceRealizesPump : RealizedBy allocate gpcaPump to gpcaDevice;
    allocation softwareRealizesPump : RealizedBy allocate gpcaPump to gpcaSoftware;

    // Which logical component each built item carries, read from the logical
    // component's responsibility. The controller board hosts both the therapy
    // and the monitoring software, so it realizes both.
    allocation : RealizedBy allocate gpcaPump.lcTherapyControl to gpcaSoftware.tlm;
    allocation : RealizedBy allocate gpcaPump.lcTherapyControl to gpcaSoftware.infusionMgr;
    allocation : RealizedBy allocate gpcaPump.lcTherapyControl to gpcaSoftware.config;
    allocation : RealizedBy allocate gpcaPump.lcTherapyControl to gpcaSoftware.systemStatus;
    allocation : RealizedBy allocate gpcaPump.lcTherapyControl to gpcaDevice.controllerBoard;
    allocation : RealizedBy allocate gpcaPump.lcTherapyControl to memo_examples_gpca_pump_gpca_physical::mainController.mainControllerFlash;
    allocation : RealizedBy allocate gpcaPump.lcSafetyMonitoring to gpcaSoftware.alarm;
    allocation : RealizedBy allocate gpcaPump.lcSafetyMonitoring to gpcaSoftware.systemMonitor;
    allocation : RealizedBy allocate gpcaPump.lcSafetyMonitoring to gpcaSoftware.logging;
    allocation : RealizedBy allocate gpcaPump.lcSafetyMonitoring to gpcaDevice.gpcaDeviceSensors;
    allocation : RealizedBy allocate gpcaPump.lcSafetyMonitoring to gpcaDevice.controllerBoard;
    allocation : RealizedBy allocate gpcaPump.lcOperatorInterface to gpcaSoftware.outputBus;
    allocation : RealizedBy allocate gpcaPump.lcOperatorInterface to gpcaDevice.gpcaActuators;
    allocation : RealizedBy allocate gpcaPump.lcOperatorInterface to gpcaDevice.operatorKeypad;
    allocation : RealizedBy allocate gpcaPump.lcOperatorInterface to gpcaDevice.bolusButton;
    allocation : RealizedBy allocate gpcaPump.lcOperatorInterface to gpcaDevice.operatorDisplay;
    allocation : RealizedBy allocate gpcaPump.lcOperatorInterface to gpcaDevice.audibleAlarm;
    allocation : RealizedBy allocate gpcaPump.lcDrugDelivery to gpcaDevice.pumpMotorAssembly;
    allocation : RealizedBy allocate gpcaPump.lcDrugDelivery to gpcaDevice.antiFreeFlowValve;
    allocation : RealizedBy allocate gpcaPump.lcDrugDelivery to gpcaDevice.airInLineSensor;
    allocation : RealizedBy allocate gpcaPump.lcDrugDelivery to gpcaDevice.occlusionSensor;
    allocation : RealizedBy allocate gpcaPump.lcDrugDelivery to gpcaDevice.reservoirSensor;
    allocation : RealizedBy allocate gpcaPump.lcDrugDelivery to gpcaDevice.doorSensor;
    allocation : RealizedBy allocate gpcaPump.lcDrugDelivery to gpcaDevice.flowSensor;
    allocation : RealizedBy allocate gpcaPump.lcDrugDelivery to gpcaDevice.enclosure;
    allocation : RealizedBy allocate gpcaPump.lcPowerSubsystem to gpcaDevice.batteryPack;
    allocation : RealizedBy allocate gpcaPump.lcPowerSubsystem to gpcaDevice.powerSupply;

    // ── Device (UMN AADL architectural model) ───────────────────
    // The AADL top-level `GPCA_Device` system. GPCA_Device.Impl declares only
    // GPCA_HW_Sensors, GPCA_SW, and GPCA_HW_Actuators as subcomponents; the two
    // hardware wrappers are nested here and GPCA_SW is deployed onto it (see
    // gpcaSoftware below).
    part gpcaDevice : PhysicalAssembly {
        @MemoIdentity { :>> providedId = "HW-000"; }
        attribute :>> responsibility = "AADL device boundary containing the sensor and actuator wrappers; the GPCA software is deployed onto it.";
        attribute :>> safetyRole = "device boundary carrying the intended use and the risk-control architecture";

        in port devOpCmdIn : PhysicalPort { @MemoIdentity { :>> providedId = "PORT-DEV-01"; :>> label = "OP_CMD_IN"; } @MemoIdentity { :>> sourceReference = "CITE-002: GPCA_Device.aadl"; } }
        in port devDbIn : PhysicalPort { @MemoIdentity { :>> providedId = "PORT-DEV-02"; :>> label = "DB_IN"; } @MemoIdentity { :>> sourceReference = "CITE-002: GPCA_Device.aadl"; } }
        in port devPresIn : PhysicalPort { @MemoIdentity { :>> providedId = "PORT-DEV-03"; :>> label = "PRES_IN"; } @MemoIdentity { :>> sourceReference = "CITE-002: GPCA_Device.aadl"; } }
        in port devPatientIn : PhysicalPort { @MemoIdentity { :>> providedId = "PORT-DEV-04"; :>> label = "PATIENT_IN"; } @MemoIdentity { :>> sourceReference = "CITE-002: GPCA_Device.aadl"; } }
        out port devGpcaOut : PhysicalPort { @MemoIdentity { :>> providedId = "PORT-DEV-05"; :>> label = "GPCA_OUT"; } @MemoIdentity { :>> sourceReference = "CITE-002: GPCA_Device.aadl"; } }

        part gpcaDeviceSensors : HardwareAssembly {
            @MemoIdentity { :>> providedId = "HW-001"; :>> label = "GPCA_HW_Sensors"; }
            attribute :>> responsibility = "Map inputs to software-visible signals.";
            attribute :>> safetyRole = "input acquisition";

            in port snsOpCmdIn : PhysicalPort { @MemoIdentity { :>> providedId = "PORT-SNS-01"; :>> label = "OP_CMD_IN"; } @MemoIdentity { :>> sourceReference = "CITE-002: GPCA_HW_Sensors.aadl"; } }
            in port snsDbIn : PhysicalPort { @MemoIdentity { :>> providedId = "PORT-SNS-02"; :>> label = "DB_IN"; } @MemoIdentity { :>> sourceReference = "CITE-002: GPCA_HW_Sensors.aadl"; } }
            in port snsPresIn : PhysicalPort { @MemoIdentity { :>> providedId = "PORT-SNS-03"; :>> label = "PRES_IN"; } @MemoIdentity { :>> sourceReference = "CITE-002: GPCA_HW_Sensors.aadl"; } }
            in port snsPatientIn : PhysicalPort { @MemoIdentity { :>> providedId = "PORT-SNS-04"; :>> label = "PATIENT_IN"; } @MemoIdentity { :>> sourceReference = "CITE-002: GPCA_HW_Sensors.aadl"; } }
            out port snsOpCmdOut : PhysicalPort { @MemoIdentity { :>> providedId = "PORT-SNS-05"; :>> label = "OP_CMD_OUT"; } @MemoIdentity { :>> sourceReference = "CITE-002: GPCA_HW_Sensors.aadl"; } }
            out port snsPresOut : PhysicalPort { @MemoIdentity { :>> providedId = "PORT-SNS-06"; :>> label = "PRES_OUT"; } @MemoIdentity { :>> sourceReference = "CITE-002: GPCA_HW_Sensors.aadl"; } }
            out port snsPatientOut : PhysicalPort { @MemoIdentity { :>> providedId = "PORT-SNS-07"; :>> label = "PATIENT_OUT"; } @MemoIdentity { :>> sourceReference = "CITE-002: GPCA_HW_Sensors.aadl"; } }
            out port snsSensorOut : PhysicalPort { @MemoIdentity { :>> providedId = "PORT-SNS-08"; :>> label = "SENSOR_OUT"; } @MemoIdentity { :>> sourceReference = "CITE-002: GPCA_HW_Sensors.aadl"; } }
            out port snsConstOut : PhysicalPort { @MemoIdentity { :>> providedId = "PORT-SNS-09"; :>> label = "CONST_OUT"; } @MemoIdentity { :>> sourceReference = "CITE-002: GPCA_HW_Sensors.aadl"; } }
            out port snsDbOut : PhysicalPort { @MemoIdentity { :>> providedId = "PORT-SNS-10"; :>> label = "DB_OUT"; } @MemoIdentity { :>> sourceReference = "CITE-002: GPCA_HW_Sensors.aadl"; } }
        }

        part gpcaActuators : HardwareAssembly {
            @MemoIdentity { :>> providedId = "HW-002"; :>> label = "GPCA_HW_Actuators"; }
            attribute :>> responsibility = "Expose software outputs to physical outputs.";
            attribute :>> safetyRole = "actuation and operator output";

            in port actGpcaSwIn : PhysicalPort { @MemoIdentity { :>> providedId = "PORT-ACT-01"; :>> label = "GPCA_SW_IN"; } @MemoIdentity { :>> sourceReference = "CITE-002: GPCA_HW_Actuators.aadl"; } }
            out port actGpcaOut : PhysicalPort { @MemoIdentity { :>> providedId = "PORT-ACT-02"; :>> label = "GPCA_OUT"; } @MemoIdentity { :>> sourceReference = "CITE-002: GPCA_HW_Actuators.aadl"; } }
        }

        // ── MEMO design extension: the device's physical parts ──
        // Not in the published AADL, whose GPCA_HW_Sensors and GPCA_HW_Actuators
        // are interface wrappers. These parts sit beside the wrappers so the
        // wrappers stay source-exact.
        // ── Hardware: sensor suite ──────────────────────────────────
        part airInLineSensor : HardwareAssembly {
            @MemoIdentity { :>> providedId = "HW-006"; }
            attribute :>> responsibility = "Ultrasonic detection of air bubbles in the delivery tubing.";
            attribute :>> safetyRole = "detects air embolism precursor; feeds High-priority Air embolism notification";
        }
        part occlusionSensor : HardwareAssembly {
            @MemoIdentity { :>> providedId = "HW-007"; :>> label = "Occlusion pressure sensor"; }
            out port portOcclusionOut : PhysicalPort { @MemoIdentity { :>> providedId = "PORT-OCC-01"; :>> label = "OCCLUSION_PRESSURE_OUT"; } }
            attribute :>> responsibility = "Measures downstream line pressure to detect occlusion.";
            attribute :>> safetyRole = "detects blocked line (under-infusion, post-occlusion bolus)";
        }
        part reservoirSensor : HardwareAssembly {
            @MemoIdentity { :>> providedId = "HW-008"; :>> label = "Reservoir volume sensor"; }
            attribute :>> responsibility = "Reports remaining reservoir volume and empty condition.";
            attribute :>> safetyRole = "prevents dry pumping and undetected therapy interruption";
        }
        part doorSensor : HardwareAssembly {
            @MemoIdentity { :>> providedId = "HW-009"; :>> label = "Door latch sensor"; }
            attribute :>> responsibility = "Detects open reservoir door / unlatched pumping chamber.";
            attribute :>> safetyRole = "prevents free flow and tampering with the fluid path";
        }
        part flowSensor : HardwareAssembly {
            @MemoIdentity { :>> providedId = "HW-010"; :>> label = "Delivery flow sensor"; }
            attribute :>> responsibility = "Independent measurement of delivered flow for cross-check against commanded flow.";
            attribute :>> safetyRole = "detects over/under-infusion independent of motor control";
        }
        part bolusButton : HardwareAssembly {
            @MemoIdentity { :>> providedId = "HW-011"; :>> label = "Patient bolus button"; }
            out port portPendantOut : PhysicalPort { @MemoIdentity { :>> providedId = "PORT-BOL-01"; :>> label = "PENDANT_OUT"; } }
            attribute :>> responsibility = "Debounced patient pendant switch for bolus requests.";
            attribute :>> safetyRole = "sole patient input; stuck-button detection required";
        }
        part operatorKeypad : HardwareAssembly {
            @MemoIdentity { :>> providedId = "HW-012"; }
            attribute :>> responsibility = "Clinician input for prescription programming and alarm handling.";
            attribute :>> safetyRole = "prescription entry path; key-lock guarded";
        }

        // ── Hardware: actuator and output suite ─────────────────────
        part pumpMotorAssembly : HardwareAssembly {
            @MemoIdentity { :>> providedId = "HW-003"; }
            in port portFlowCommandIn : PhysicalPort { @MemoIdentity { :>> providedId = "PORT-PMP-01"; :>> label = "FLOW_CMD_IN"; } @MemoIdentity { :>> sourceReference = "MEMO design extension; not a GPCA_Device.aadl feature: the boundary CE-002 (FlowCommandExchange) reaches the pump motor by"; } }
            attribute :>> responsibility = "Peristaltic pump mechanism and stepper motor driving drug delivery.";
            attribute :>> safetyRole = "single point of drug delivery; rotation monitored by flow sensor";
        }
        part antiFreeFlowValve : HardwareAssembly {
            @MemoIdentity { :>> providedId = "HW-013"; }
            attribute :>> responsibility = "Mechanical valve that blocks gravity free flow whenever the pumping chamber is disengaged.";
            attribute :>> safetyRole = "inherent safe design against free-flow overdose";
        }
        part audibleAlarm : HardwareAssembly {
            @MemoIdentity { :>> providedId = "HW-004"; :>> label = "Audible alarm annunciator"; }
            attribute :>> responsibility = "Buzzer producing multi-priority alarm tones at or above 45 dB(A) at 1 m.";
            attribute :>> safetyRole = "primary alarm annunciation path";
        }
        part operatorDisplay : HardwareAssembly {
            @MemoIdentity { :>> providedId = "HW-005"; }
            attribute :>> responsibility = "Displays mode, prescription, delivered dose, and alarm messages.";
            attribute :>> safetyRole = "visual alarm annunciation and prescription confirmation readback";
        }

        // ── Hardware: platform ──────────────────────────────────────
        part controllerBoard : HardwareAssembly {
            @MemoIdentity { :>> providedId = "HW-014"; :>> label = "Main controller board"; }
            attribute :>> responsibility = "Hosts the microcontroller, memory, and hardware watchdog executing the GPCA software.";
            attribute :>> safetyRole = "computing platform; watchdog forces safe state on CPU hang";
            // The controller-side connectors of the wired physical interfaces.
            in port portSensorHarness : PhysicalPort { @MemoIdentity { :>> providedId = "PP-001"; :>> label = "Sensor harness connector"; } attribute :>> portKind = InterfaceKind::digitalSignal; }
            out port portMotorDrive : PhysicalPort { @MemoIdentity { :>> providedId = "PP-002"; :>> label = "Motor drive connector"; } attribute :>> portKind = InterfaceKind::digitalSignal; }
            in port portPatientPendant : PhysicalPort { @MemoIdentity { :>> providedId = "PP-003"; :>> label = "Patient pendant jack"; } attribute :>> portKind = InterfaceKind::digitalSignal; }
            inout port portServiceAccess : PhysicalPort { @MemoIdentity { :>> providedId = "PP-004"; :>> label = "Service maintenance port"; } attribute :>> portKind = InterfaceKind::api; }
            in port portMainsInlet : PhysicalPort { @MemoIdentity { :>> providedId = "PP-005"; :>> label = "Mains power inlet"; } attribute :>> portKind = InterfaceKind::power; }
        }
        part batteryPack : HardwareAssembly {
            @MemoIdentity { :>> providedId = "HW-015"; }
            attribute :>> responsibility = "Rechargeable backup battery sustaining at least 4 hours of therapy.";
            attribute :>> safetyRole = "keeps therapy and alarms alive during mains loss";
        }
        part powerSupply : HardwareAssembly {
            @MemoIdentity { :>> providedId = "HW-016"; :>> label = "Mains power supply"; }
            attribute :>> responsibility = "Medical-grade AC/DC supply with charger and mains-loss signal.";
            attribute :>> safetyRole = "isolation per IEC 60601-1; signals switchover to battery";
            attribute :>> protectionClass = "Class II";
            attribute :>> ipRating = "IPX2";
        }
        part enclosure : HardwareAssembly {
            @MemoIdentity { :>> providedId = "HW-017"; :>> label = "Device enclosure"; }
            attribute :>> responsibility = "Impact-resistant, liquid-ingress-protected housing for the pump.";
            attribute :>> safetyRole = "carries the drop and liquid-ingress requirements REQ-CS-83/84";
        }
    }

    // ── Software (UMN AADL architectural model) ─────────────────
    // AADL's GPCA_Device.Impl lists GPCA_SW as a subcomponent beside the
    // sensor and actuator wrappers. MEMO does not nest it there: gpcaDevice is
    // a PhysicalAssembly, and software on hardware is DEPLOYMENT, which
    // gpcaSoftwareDeployment (gpca_trace) records: the firmware image deploys
    // to mainController, which controllerBoard contains. A
    // physical assembly containing the software system says the same thing a
    // second time as containment, which CR-ONT-079 rejects. The sensor-to-software
    // and software-to-actuator flows are written at package level.
    part gpcaSoftware : SoftwareSystem {
        @MemoIdentity { :>> providedId = "SWS-001"; }
        doc /* Synchronous data-flow execution with AADL immediate port semantics (source specifies no timing). */
        attribute :>> lifecycleState = LifecycleStateKind::development;
        attribute :>> safetyClass = SafetyClassKind::C;
        attribute :>> complexity = ComplexityKind::high;

        in port portOpCmdIn : SoftwareDataPort {
            @MemoIdentity { :>> providedId = "PORT-01"; :>> label = "OP_CMD_IN"; }
            doc /* Operator commands (System_Start/Stop, Infusion_Initiate/Inhibit, Notification_Cancel, Disable/Enable_Audio, DataConfig) from the data entry interface (I 2). */
            attribute :>> portKind = InterfaceKind::control;
            attribute :>> dataTypeName = "DATATYPES::Operator_Commands.Impl";
            @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
        }
        in port portPresIn : SoftwareDataPort {
            @MemoIdentity { :>> providedId = "PORT-02"; :>> label = "PRES_IN"; }
            doc /* Prescription data entry fields (I 1, 13 fields PatientID_prog..NumberMax_pbolus_prog). */
            attribute :>> portKind = InterfaceKind::data;
            attribute :>> dataTypeName = "DATATYPES::Prescription_Inputs.Impl";
            @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
        }
        in port portPatientIn : SoftwareDataPort {
            @MemoIdentity { :>> providedId = "PORT-03"; :>> label = "PATIENT_IN"; }
            doc /* Patient bolus request (I 4, BolusRequest_prog). */
            attribute :>> portKind = InterfaceKind::userInteraction;
            attribute :>> dataTypeName = "DATATYPES::Patient_Inputs.Impl";
            @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
        }
        in port portSensorIn : SoftwareDataPort {
            @MemoIdentity { :>> providedId = "PORT-04"; :>> label = "SENSOR_IN"; }
            doc /* Device sensor inputs (air-in-line, occlusion, door, reservoir, flow). */
            attribute :>> portKind = InterfaceKind::digitalSignal;
            attribute :>> dataTypeName = "DATATYPES::Device_Sensor_Inputs.Impl";
            @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
        }
        in port portConstIn : SoftwareDataPort {
            @MemoIdentity { :>> providedId = "PORT-05"; :>> label = "CONST_IN"; }
            doc /* Device configuration constants (App. A.4 values such as Empty_Reservoir, tolerances). */
            attribute :>> portKind = InterfaceKind::data;
            attribute :>> dataTypeName = "DATATYPES::Device_Configuration_Inputs.Impl";
            @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
        }
        in port portDbIn : SoftwareDataPort {
            @MemoIdentity { :>> providedId = "PORT-06"; :>> label = "DB_IN"; }
            doc /* Hospital pharmacy database safe values (I 9-I 11); realizes SI-005 HospitalPharmacyDatabaseInterface. */
            attribute :>> portKind = InterfaceKind::data;
            attribute :>> dataTypeName = "DATATYPES::Drug_Database_Inputs.Impl";
            @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
        }
        out port portGpcaSwOut : SoftwareDataPort {
            @MemoIdentity { :>> providedId = "PORT-07"; :>> label = "GPCA_SW_OUT"; }
            doc /* Aggregated software output vector (Current_System_Mode, Commanded_Flow_Rate, notifications, prescription echo, status). */
            attribute :>> portKind = InterfaceKind::data;
            attribute :>> dataTypeName = "DATATYPES::GPCA_SW_Outputs.Impl";
            @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (GPCA_SW.Impl)"; }
        }

        part tlm : SoftwareModule {
            @MemoIdentity { :>> providedId = "SW-001"; :>> label = "Top_Level_Mode"; }
            attribute :>> responsibility = "Ensure system ON/OFF behavior and startup/shutdown checks.";
            attribute :>> safetyClass = SafetyClassKind::C;
            attribute :>> complexity = ComplexityKind::medium;

            in port portTlmConstIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-TLM-01"; :>> label = "CONST_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (TLM)"; } }
            in port portTlmOpCmdIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-TLM-02"; :>> label = "OP_CMD_IN"; } attribute :>> portKind = InterfaceKind::control; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (TLM)"; } }
            out port portTlmTlmModeOut : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-TLM-03"; :>> label = "TLM_MODE_OUT"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (TLM)"; } }
        }

        part config : SoftwareModule {
            @MemoIdentity { :>> providedId = "SW-002"; }
            attribute :>> responsibility = "Prescription entry, drug-library limit checking, confirmation, and persistent storage.";
            attribute :>> safetyClass = SafetyClassKind::C;
            attribute :>> complexity = ComplexityKind::high;

            out port portConfigConfigOut : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-CFG-01"; :>> label = "CONFIG_OUT"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (CONFIG)"; } }
            in port portConfigConstIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-CFG-02"; :>> label = "CONST_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (CONFIG)"; } }
            in port portConfigDbIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-CFG-03"; :>> label = "DB_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (CONFIG)"; } }
            in port portConfigOpCmdIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-CFG-04"; :>> label = "OP_CMD_IN"; } attribute :>> portKind = InterfaceKind::control; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (CONFIG)"; } }
            in port portConfigPresIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-CFG-05"; :>> label = "PRES_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (CONFIG)"; } }
            in port portConfigSysStatIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-CFG-06"; :>> label = "SYS_STAT_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (CONFIG)"; } }
            in port portConfigTlmModeIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-CFG-07"; :>> label = "TLM_MODE_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (CONFIG)"; } }
        }

        part alarm : SoftwareModule {
            @MemoIdentity { :>> providedId = "SW-003"; }
            attribute :>> responsibility = "Monitor and notify exceptional conditions.";
            attribute :>> safetyClass = SafetyClassKind::C;
            attribute :>> complexity = ComplexityKind::high;

            out port portAlarmAlarmOut : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-ALM-01"; :>> label = "ALARM_OUT"; } attribute :>> portKind = InterfaceKind::notification; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (ALARM)"; } }
            in port portAlarmConfigIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-ALM-02"; :>> label = "CONFIG_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (ALARM)"; } }
            in port portAlarmConstIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-ALM-03"; :>> label = "CONST_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (ALARM)"; } }
            in port portAlarmDbIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-ALM-04"; :>> label = "DB_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (ALARM)"; } }
            in port portAlarmImIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-ALM-05"; :>> label = "IM_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (ALARM)"; } }
            in port portAlarmOpCmdIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-ALM-06"; :>> label = "OP_CMD_IN"; } attribute :>> portKind = InterfaceKind::control; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (ALARM)"; } }
            in port portAlarmSensorIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-ALM-07"; :>> label = "SENSOR_IN"; } attribute :>> portKind = InterfaceKind::digitalSignal; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (ALARM)"; } }
            in port portAlarmSysMonIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-ALM-08"; :>> label = "SYS_MON_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (ALARM)"; } }
            in port portAlarmSysStatIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-ALM-09"; :>> label = "SYS_STAT_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (ALARM)"; } }
            in port portAlarmTlmModeIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-ALM-10"; :>> label = "TLM_MODE_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (ALARM)"; } }
        }

        part logging : SoftwareModule {
            @MemoIdentity { :>> providedId = "SW-004"; }
            attribute :>> responsibility = "Append-only event log of doses, mode changes, alarms, and configuration changes.";
            attribute :>> safetyClass = SafetyClassKind::B;
            attribute :>> complexity = ComplexityKind::medium;

            in port portLogAlarmIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-LOG-01"; :>> label = "ALARM_IN"; } attribute :>> portKind = InterfaceKind::notification; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (LOG)"; } }
            in port portLogConfigIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-LOG-02"; :>> label = "CONFIG_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (LOG)"; } }
            in port portLogImIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-LOG-03"; :>> label = "IM_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (LOG)"; } }
            out port portLogLogOut : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-LOG-04"; :>> label = "LOG_OUT"; } attribute :>> portKind = InterfaceKind::logging; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (LOG)"; } }
            in port portLogSysStatIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-LOG-05"; :>> label = "SYS_STAT_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (LOG)"; } }
            in port portLogTlmModeIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-LOG-06"; :>> label = "TLM_MODE_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (LOG)"; } }
        }

        part infusionMgr : SoftwareModule {
            @MemoIdentity { :>> providedId = "SW-005"; :>> label = "Infusion_Manager"; }
            attribute :>> responsibility = "Handle drug infusion commands and therapy parameters.";
            attribute :>> safetyClass = SafetyClassKind::C;
            attribute :>> complexity = ComplexityKind::high;

            in port portImAlarmIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-IM-01"; :>> label = "ALARM_IN"; } attribute :>> portKind = InterfaceKind::notification; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (IM)"; } }
            in port portImConfigIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-IM-02"; :>> label = "CONFIG_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (IM)"; } }
            out port portImImOut : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-IM-03"; :>> label = "IM_OUT"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (IM)"; } }
            in port portImOpCmdIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-IM-04"; :>> label = "OP_CMD_IN"; } attribute :>> portKind = InterfaceKind::control; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (IM)"; } }
            in port portImPatientIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-IM-05"; :>> label = "PATIENT_IN"; } attribute :>> portKind = InterfaceKind::userInteraction; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (IM)"; } }
            in port portImSysStatIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-IM-06"; :>> label = "SYS_STAT_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (IM)"; } }
            in port portImTlmModeIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-IM-07"; :>> label = "TLM_MODE_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (IM)"; } }
        }

        part systemMonitor : SoftwareModule {
            @MemoIdentity { :>> providedId = "SW-006"; }
            attribute :>> responsibility = "POST, periodic CPU/RAM/ROM checks, watchdog kicking, and battery supervision.";
            attribute :>> safetyClass = SafetyClassKind::C;
            attribute :>> complexity = ComplexityKind::medium;

            out port portSysMonSysMonOut : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-MON-01"; :>> label = "SYS_MON_OUT"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (SYS_MON)"; } }
            in port portSysMonTlmModeIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-MON-02"; :>> label = "TLM_MODE_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (SYS_MON)"; } }
        }

        part systemStatus : SoftwareModule {
            @MemoIdentity { :>> providedId = "SW-007"; }
            attribute :>> responsibility = "Maintain the shared system status vector (Reservoir_Volume, Volume_Infused, Reservoir_Empty, In_Therapy) consumed by Alarm, Config, and Infusion_Manager.";
            attribute :>> safetyClass = SafetyClassKind::C;
            attribute :>> complexity = ComplexityKind::medium;
            @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/System_Status.aadl"; }

            in port portSysStatConfigIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-STAT-01"; :>> label = "CONFIG_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (SYS_STAT)"; } }
            in port portSysStatConstIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-STAT-02"; :>> label = "CONST_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (SYS_STAT)"; } }
            in port portSysStatImIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-STAT-03"; :>> label = "IM_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (SYS_STAT)"; } }
            in port portSysStatSensorIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-STAT-04"; :>> label = "SENSOR_IN"; } attribute :>> portKind = InterfaceKind::digitalSignal; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (SYS_STAT)"; } }
            out port portSysStatSysStatOut : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-STAT-05"; :>> label = "SYS_STAT_OUT"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (SYS_STAT)"; } }
            in port portSysStatTlmModeIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-STAT-06"; :>> label = "TLM_MODE_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (SYS_STAT)"; } }
        }

        part outputBus : SoftwareModule {
            @MemoIdentity { :>> providedId = "SW-008"; }
            attribute :>> responsibility = "Aggregate all subsystem outputs into the single GPCA_SW_OUT output vector (mode, commanded flow rate, notifications, prescription echo, status).";
            attribute :>> safetyClass = SafetyClassKind::C;
            attribute :>> complexity = ComplexityKind::low;
            @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/OutputBus.aadl"; }

            in port portOutputAlarmIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-OUT-01"; :>> label = "ALARM_IN"; } attribute :>> portKind = InterfaceKind::notification; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (OUTPUT)"; } }
            in port portOutputConfigIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-OUT-02"; :>> label = "CONFIG_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (OUTPUT)"; } }
            out port portOutputGpcaSwOut : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-OUT-03"; :>> label = "GPCA_SW_OUT"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (OUTPUT)"; } }
            in port portOutputImIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-OUT-04"; :>> label = "IM_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (OUTPUT)"; } }
            in port portOutputLogIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-OUT-05"; :>> label = "LOG_IN"; } attribute :>> portKind = InterfaceKind::logging; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (OUTPUT)"; } }
            in port portOutputSysMonIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-OUT-06"; :>> label = "SYS_MON_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (OUTPUT)"; } }
            in port portOutputSysStatIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-OUT-07"; :>> label = "SYS_STAT_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (OUTPUT)"; } }
            in port portOutputTlmModeIn : SoftwareDataPort { @MemoIdentity { :>> providedId = "PORT-OUT-08"; :>> label = "TLM_MODE_IN"; } attribute :>> portKind = InterfaceKind::data; @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_SW.aadl (OUTPUT)"; } }
        }
    }

    // ── Structural composition ──────────────────────────────────
    // Device level (GPCA_Device.aadl): the two assemblies are nested directly
    // in gpcaDevice's body above; the software system is a package-level part
    // deployed onto the controller board. The software modules (MEMO design
    // extensions derived from system requirements and hazard analysis, not
    // subcomponents in the published AADL packages) are nested the same way,
    // inside gpcaSoftware's own body.
    // --8<-- [start:satisfy]
    satisfy reqCs01 by gpcaSoftware.tlm;
    satisfy reqCs01 by gpcaSoftware.outputBus;
    satisfy reqCs18 by gpcaSoftware.systemStatus;
    satisfy reqCs23 by gpcaSoftware.systemStatus;
    // --8<-- [end:satisfy]
    satisfy reqCs25 by gpcaSoftware.infusionMgr;
    satisfy reqCs19 by gpcaSoftware.alarm;
    satisfy reqDrugLibraryLimits by gpcaSoftware.config;
    satisfy reqCs09 by gpcaSoftware.config;
    satisfy reqPowerLossRetention by gpcaSoftware.config;
    satisfy reqPost by gpcaSoftware.systemMonitor;
    satisfy reqWatchdogSafeState by gpcaSoftware.systemMonitor;
    satisfy reqWatchdogSafeState by gpcaDevice.controllerBoard;
    satisfy reqCs59 by gpcaSoftware.alarm;
    satisfy reqCs72 by gpcaDevice.audibleAlarm;
    satisfy reqCs73 by gpcaSoftware.alarm;
    satisfy reqCs75 by gpcaSoftware.alarm;
    satisfy reqCs21 by gpcaDevice.airInLineSensor;
    satisfy reqCs21 by gpcaSoftware.alarm;
    satisfy reqOcclusion by gpcaDevice.occlusionSensor;
    satisfy reqOcclusion by gpcaSoftware.alarm;
    satisfy reqCs23 by gpcaDevice.reservoirSensor;
    satisfy reqCs23 by gpcaSoftware.infusionMgr;
    satisfy reqDoorOpen by gpcaDevice.doorSensor;
    satisfy reqDoorOpen by gpcaSoftware.infusionMgr;
    satisfy reqMaxHourlyDose by gpcaSoftware.infusionMgr;
    satisfy reqStuckButton by gpcaSoftware.infusionMgr;
    satisfy reqFlowCrossCheck by gpcaDevice.flowSensor;
    satisfy reqFlowCrossCheck by gpcaSoftware.alarm;
    satisfy reqCs77 by gpcaSoftware.logging;
    satisfy reqCs78 by gpcaSoftware.logging;
    satisfy reqEventLogging by gpcaSoftware.logging;
    satisfy reqCs02 by gpcaSoftware.tlm;
    satisfy reqCs03 by gpcaSoftware.infusionMgr;
    satisfy reqCs04 by gpcaSoftware.tlm;
    satisfy reqCs05 by gpcaSoftware.tlm;
    satisfy reqCs06 by gpcaSoftware.infusionMgr;
    satisfy reqCs07 by gpcaSoftware.tlm;
    satisfy reqCs08 by gpcaSoftware.config;
    satisfy reqCs10 by gpcaSoftware.alarm;
    satisfy reqCs11 by gpcaSoftware.logging;
    satisfy reqCs12 by gpcaSoftware.tlm;
    satisfy reqCs13 by gpcaSoftware.tlm;
    satisfy reqCs14 by gpcaSoftware.infusionMgr;
    satisfy reqCs15 by gpcaSoftware.alarm;
    satisfy reqCs16 by gpcaSoftware.infusionMgr;
    satisfy reqCs17 by gpcaSoftware.alarm;
    satisfy reqCs18 by gpcaSoftware.alarm;
    satisfy reqCs20 by gpcaSoftware.alarm;
    satisfy reqCs22 by gpcaSoftware.alarm;
    satisfy reqCs24 by gpcaSoftware.infusionMgr;
    satisfy reqCs26 by gpcaSoftware.alarm;
    satisfy reqCs27 by gpcaSoftware.alarm;
    satisfy reqCs28 by gpcaSoftware.tlm;
    satisfy reqCs29 by gpcaSoftware.tlm;
    satisfy reqCs30 by gpcaSoftware.tlm;
    satisfy reqCs31 by gpcaSoftware.tlm;
    satisfy reqCs32 by gpcaSoftware.tlm;
    satisfy reqCs33 by gpcaSoftware.tlm;
    satisfy reqCs34 by gpcaSoftware.tlm;
    satisfy reqCs35 by gpcaSoftware.tlm;
    satisfy reqCs36 by gpcaSoftware.tlm;
    satisfy reqCs37 by gpcaSoftware.tlm;
    satisfy reqCs38 by gpcaSoftware.tlm;
    satisfy reqCs39 by gpcaSoftware.tlm;
    satisfy reqCs40 by gpcaSoftware.infusionMgr;
    satisfy reqCs41 by gpcaSoftware.infusionMgr;
    satisfy reqCs42 by gpcaSoftware.infusionMgr;
    satisfy reqCs43 by gpcaSoftware.infusionMgr;
    satisfy reqCs44 by gpcaSoftware.alarm;
    satisfy reqCs45 by gpcaSoftware.tlm;
    satisfy reqCs46 by gpcaSoftware.tlm;
    satisfy reqCs47 by gpcaSoftware.tlm;
    satisfy reqCs48 by gpcaSoftware.config;
    satisfy reqCs49 by gpcaSoftware.config;
    satisfy reqCs50 by gpcaSoftware.config;
    satisfy reqCs51 by gpcaSoftware.config;
    satisfy reqCs52 by gpcaSoftware.config;
    satisfy reqCs53 by gpcaSoftware.config;
    satisfy reqCs54 by gpcaSoftware.config;
    satisfy reqCs55 by gpcaSoftware.config;
    satisfy reqCs56 by gpcaSoftware.config;
    satisfy reqCs57 by gpcaSoftware.config;
    satisfy reqCs58 by gpcaSoftware.config;
    satisfy reqCs60 by gpcaSoftware.alarm;
    satisfy reqCs61 by gpcaSoftware.alarm;
    satisfy reqCs62 by gpcaSoftware.alarm;
    satisfy reqCs63 by gpcaSoftware.alarm;
    satisfy reqCs64 by gpcaSoftware.alarm;
    satisfy reqCs65 by gpcaSoftware.alarm;
    satisfy reqCs66 by gpcaSoftware.alarm;
    satisfy reqCs67 by gpcaSoftware.alarm;
    satisfy reqCs68 by gpcaSoftware.alarm;
    satisfy reqCs69 by gpcaSoftware.alarm;
    satisfy reqCs70 by gpcaSoftware.alarm;
    satisfy reqCs71 by gpcaSoftware.alarm;
    satisfy reqCs74 by gpcaSoftware.alarm;
    satisfy reqCs76 by gpcaSoftware.alarm;
    satisfy reqCs79 by gpcaSoftware.logging;
    satisfy reqCs80 by gpcaSoftware.logging;
    satisfy reqCs81 by gpcaSoftware.logging;
    satisfy reqCs82 by gpcaSoftware.config;
    satisfy reqCs83 by gpcaDevice.enclosure;
    satisfy reqCs84 by gpcaDevice.enclosure;
    satisfy reqCs85 by gpcaSoftware.logging;
    satisfy reqCs86 by gpcaSoftware.config;
    satisfy reqPumpAccuracy by gpcaDevice.pumpMotorAssembly;
    satisfy reqAlarmLoudness by gpcaDevice.audibleAlarm;
    satisfy reqBatteryBackup by gpcaDevice.batteryPack;
    satisfy reqFreeFlowPrevention by gpcaDevice.antiFreeFlowValve;
}
