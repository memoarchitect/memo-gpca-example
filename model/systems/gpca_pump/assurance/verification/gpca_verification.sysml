package memo_examples_gpca_pump_gpca_verification {
    private import memo::*;
    private import memo_examples_gpca_pump_gpca_requirements::*;
    private import memo_examples_gpca_pump_gpca_formal_behavior::*;
    private import memo_examples_gpca_pump_gpca_architecture::*;
    private import memo_examples_gpca_pump_gpca_behavior_subsystems::*;
    private import memo_examples_gpca_pump_gpca_risk::*;
    private import memo_examples_gpca_pump_gpca_behavior_modes::*;
    private import memo_examples_gpca_pump_gpca_system::*;
    private import memo_examples_gpca_pump_gpca_behavior_actions::*;
    private import ScalarValues::*;
    private import memo_core_dimensions::*;   // ElementStatusKind


    // ── Verification cases ──────────────────────────────────────
    // A safety-critical function is verified when a case traces to it
    // (CR-ONT-040), which is not the same as the requirement it satisfies being
    // verified or the module it is allocated to being tested. Each function is
    // named as a subject of the case whose acceptance criteria exercise the
    // output its `outputDescription` describes.
    verification vcSensorPassThrough : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-025"; :>> label = "Verify sensor input contract"; }
        doc /* Compositional proof of the GPCA_HW_Sensors AGREE contract: operator commands, patient bolus requests and prescription fields reach the software unchanged, and every device constant and drug-database limit it forwards is non-negative. GPCA_SW's own assumptions (VTBI_High > 0, Empty_Reservoir > 0) are discharged against these guarantees. */
        attribute :>> methodKind = MemoVerificationMethodKind::formalProof;
        attribute :>> acceptanceCriteria = "AGREE proves every GPCA_HW_Sensors guarantee and the GPCA_Device composition with no counterexample";
        attribute :>> status = ElementStatusKind::approved;
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, packages/GPCA_HW_Sensors.aadl (AGREE guarantees) and GPCA_SW.aadl (assumptions)"; }
        subject verified : Base::Anything[*] = (fnAcquireSensors, fnAcquireSensors.cfnAggregateSensorStatus, gpcaDevice.gpcaDeviceSensors);
    }
    verification vcModeRange : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-001"; :>> label = "Verify mode range"; }
        attribute :>> methodKind = MemoVerificationMethodKind::formalProof;
        attribute :>> acceptanceCriteria = "Current_System_mode only takes valid exclusive values";
        attribute :>> status = ElementStatusKind::approved;

        objective { verify reqCs01; verify guaranteeExclusiveMode; }
        subject verified : Base::Anything[*] = (gpcaSoftware.tlm, gpcaSoftware.outputBus, fnManageInfusion);
    }
    verification vcLockout : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-002"; :>> label = "Verify bolus lockout"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "No patient bolus initiated when lockout or max bolus constraints active";
        attribute :>> status = ElementStatusKind::approved;

        objective { verify reqCs25; verify guaranteeLockoutPreventsBolus; verify tcBolusResponse; }
        subject verified : Base::Anything[*] = (lockoutControl, gpcaSoftware.infusionMgr, fnEnforceLimits, fcPatientBolus.fcsBolusSense, fcPatientBolus.fcsBolusValidate, fcPatientBolus.fcsBolusCommand, fcPatientBolus.fcsBolusActuate);
    }
    verification vcSameStepAlarm : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-003"; :>> label = "Verify same step alarm stop"; }
        attribute :>> methodKind = MemoVerificationMethodKind::modelChecking;
        attribute :>> acceptanceCriteria = "Alarm output affects infusion in same execution step";
        attribute :>> status = ElementStatusKind::approved;

        objective { verify reqCs19; verify propAlarmStopsSameStep; verify guaranteeAlarmStopsSameStep; verify tcAlarmLatency; }
        subject verified : Base::Anything[*] = (gpcaSoftware.alarm, fnMonitorAlarm, fcAlarmStop.fcsAlarmSense, fcAlarmStop.fcsAlarmEvaluate, fcAlarmStop.fcsAlarmStopInfusion, infusionDeliveryFlow.evaluateAlarms);
    }
    verification vcTemporalModeSafety : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-004"; :>> label = "Verify temporal mode safety"; }
        attribute :>> methodKind = MemoVerificationMethodKind::modelChecking;
        attribute :>> acceptanceCriteria = "No invalid transitions and pause on critical alarms";
        attribute :>> status = ElementStatusKind::approved;

        objective { verify reqCs75; verify reqDoorOpen; verify propLockoutTimerMonotonic; verify temporalNoInvalidTransition; }
    }
    verification vcAirInLine : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-005"; :>> label = "Verify air in line stop"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "Injected air above threshold pauses infusion and annunciates per the REQ 59 High-priority actions (REQ-CS-21)";
        attribute :>> status = ElementStatusKind::approved;

        objective { verify reqCs21; }
        subject verified : Base::Anything[*] = (airDetectionControl, fnAcquireSensors.cfnDetectAirInLine);
    }
    verification vcOcclusion : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-006"; :>> label = "Verify occlusion detection"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "Clamped line above pressure threshold pauses infusion and annunciates (REQ-X-04)";
        attribute :>> status = ElementStatusKind::approved;

        objective { verify reqOcclusion; }
        subject verified : Base::Anything[*] = (occlusionAlarmControl);
    }
    verification vcEmptyReservoir : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-007"; :>> label = "Verify empty reservoir stop"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "Reservoir-empty assertion transitions to PAUSED (KVO flow) and annunciates per the REQ 59 High-priority actions (REQ-CS-23)";
        attribute :>> status = ElementStatusKind::approved;

        objective { verify reqCs23; }
        subject verified : Base::Anything[*] = (reservoirMonitorControl, gpcaSoftware.systemStatus);
    }
    verification vcPost : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-008"; :>> label = "Verify power on self test"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "Each injected POST fault (CPU, RAM, ROM, watchdog, sensors) blocks therapy and alarms (REQ-X-02)";
        attribute :>> status = ElementStatusKind::approved;

        objective { verify reqPost; }
        subject verified : Base::Anything[*] = (gpcaSoftware.systemMonitor, fnSelfTest);
    }
    verification vcPowerLoss : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-009"; :>> label = "Verify power loss retention and resume"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "Prescription and log intact after power cycle; therapy resumes only after confirmation (REQ-X-03)";
        attribute :>> status = ElementStatusKind::approved;

        objective { verify reqPowerLossRetention; verify reqBatteryBackup; }
        subject verified : Base::Anything[*] = (fnManagePower);
    }
    verification vcWatchdog : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-010"; :>> label = "Verify watchdog safe state"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "Induced CPU hang forces zero flow and continuous alarm within 60 ms (REQ-X-08, TC-003)";
        attribute :>> status = ElementStatusKind::approved;

        objective { verify reqWatchdogSafeState; verify tcWatchdogTimeout; }
        subject verified : Base::Anything[*] = watchdogControl;
    }
    verification vcHourlyMax : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-011"; :>> label = "Verify hourly dose ceiling"; }
        attribute :>> methodKind = MemoVerificationMethodKind::simulation;
        attribute :>> acceptanceCriteria = "Randomized bolus/basal schedules never exceed hourly maximum in sliding window (REQ-X-06)";
        attribute :>> status = ElementStatusKind::approved;

        objective { verify reqMaxHourlyDose; }
        subject verified : Base::Anything[*] = (infusionDeliveryFlow.enforceLimits);
    }
    verification vcPumpAccuracy : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-012"; :>> label = "Verify delivery accuracy"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "Gravimetric bench measurement within ±5% (Tolerance_Min_const) across rate range (REQ-X-11)";
        attribute :>> status = ElementStatusKind::approved;

        objective { verify reqPumpAccuracy; }
        subject verified : Base::Anything[*] = (fnCommandPump, infusionDeliveryFlow.acquireSensors, infusionDeliveryFlow.computeFlow, infusionDeliveryFlow.actuateMotor);
    }
    verification vcAlarmLoudness : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-013"; :>> label = "Verify alarm sound pressure"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "Each priority tone meets Audio_level_const, 50 db for 2 s per I 8 (REQ-X-12)";
        attribute :>> status = ElementStatusKind::approved;

        objective { verify reqCs72; verify reqAlarmLoudness; }
        subject verified : Base::Anything[*] = (fnAnnunciate, fcAlarmStop.fcsAlarmAnnunciate);
    }
    verification vcFreeFlow : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-014"; :>> label = "Verify anti free flow valve"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "No gravity flow with set disengaged under worst-case head height (REQ-X-14)";
        attribute :>> status = ElementStatusKind::approved;

        objective { verify reqFreeFlowPrevention; }
        subject verified : Base::Anything[*] = (freeFlowValveControl);
    }
    verification vcStuckButton : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-015"; :>> label = "Verify stuck button detection"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "Shorted pendant input yields no bolus and Medium-priority notification after 60 s (REQ-X-09)";
        attribute :>> status = ElementStatusKind::approved;

        objective { verify reqStuckButton; }
    }
    verification vcFlowCrossCheck : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-016"; :>> label = "Verify flow cross check"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "Injected deviation beyond Tolerance_Min_const sustained past Max_Duration_OverInfusion_const pauses therapy and annunciates (REQ-X-10)";
        attribute :>> status = ElementStatusKind::approved;

        objective { verify reqFlowCrossCheck; }
        subject verified : Base::Anything[*] = (flowCrossCheckControl, fnAcquireSensors.cfnMeasureFlowRate);
    }

    verification vcDrugLibrary : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-017"; :>> label = "Verify drug library enforcement"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "Hard-limit entries rejected, soft-limit entries require confirmation, both logged (REQ-X-01)";
        attribute :>> status = ElementStatusKind::approved;

        objective { verify reqDrugLibraryLimits; }
        subject verified : Base::Anything[*] = (drugLibraryControl, gpcaSoftware.config, fnValidatePrescription, fcProgramPrescription.fcsProgramValidate);
    }
    verification vcPrescriptionConfirm : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-018"; :>> label = "Verify prescription confirmation"; }
        attribute :>> methodKind = MemoVerificationMethodKind::demonstration;
        attribute :>> acceptanceCriteria = "Therapy cannot start without distinct confirmation; displayed values equal stored values (REQ-CS-09)";
        attribute :>> status = ElementStatusKind::approved;

        objective { verify reqCs09; }
        subject verified : Base::Anything[*] = (fnPresentStatus, fcProgramPrescription.fcsProgramConfirm);
    }
    verification vcEventLog : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-019"; :>> label = "Verify event log integrity"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "Operational/error log entries per REQ-CS-78..81; tampering detectable (REQ-X-07)";
        attribute :>> status = ElementStatusKind::approved;

        objective { verify reqCs78; verify reqEventLogging; }
        subject verified : Base::Anything[*] = (gpcaSoftware.logging);
    }
    verification vcReverseDeliveryPause : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-020"; :>> label = "Verify reverse delivery pause"; }
        attribute :>> methodKind = MemoVerificationMethodKind::modelChecking;
        attribute :>> acceptanceCriteria = "Continuous or cumulative reverse delivery beyond the REQ-CS-22 duration limits transitions to PAUSED and raises the Reverse Delivery notification (NOTIF-04)";
        attribute :>> status = ElementStatusKind::approved;

        subject verified : Base::Anything[*] = (reverseDeliveryPauseControl);
    }
    verification vcAntiRefluxMechanism : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-021"; :>> label = "Verify continuous reverse delivery prevention"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "The pump never delivers backwards continuously, in normal use or with a single fault (basis IEC 601-2-24, via the GPCA safety requirements)";
        attribute :>> status = ElementStatusKind::approved;

        subject verified : Base::Anything[*] = (antiRefluxDesignControl);
    }
    verification vcVtbiCeiling : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-022"; :>> label = "Verify VTBI ceiling pause"; }
        attribute :>> methodKind = MemoVerificationMethodKind::modelChecking;
        attribute :>> acceptanceCriteria = "Actual volume infused above the drug-database maximum VTBI transitions to PAUSED with flow at most KVO (REQ-CS-20, AGREE GP-008) and raises NOTIF-06";
        attribute :>> status = ElementStatusKind::approved;

        subject verified : Base::Anything[*] = (vtbiLimitPauseControl);
    }
    verification vcInfusionComplete : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-023"; :>> label = "Verify infusion complete stop"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "Reaching prescribed total duration or maximum VTBI transitions ACTIVE to IDLE with Infusion Complete actions (REQ-CS-28)";
        attribute :>> status = ElementStatusKind::approved;

        subject verified : Base::Anything[*] = (infusionCompleteControl);
    }
    verification vcDoorInterlock : VerificationCase {
        @MemoIdentity { :>> providedId = "VER-024"; :>> label = "Verify door open delivery inhibit"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "Door open during THERAPY limits flow to at most KVO and raises a notification (AGREE GP-011; REQ-X-05)";
        attribute :>> status = ElementStatusKind::approved;

        subject verified : Base::Anything[*] = (doorInterlockControl);
    }

    // ── Validation cases (design validation / IEC 62366) ────────
    verification valSimulatedWard : ValidationCase {
        @MemoIdentity { :>> providedId = "VAL-001"; :>> label = "Simulated ward therapy validation"; }
        attribute :>> validationMethod = ValidationMethodKind::simulatedUse;
        attribute :>> userParticipation = "nurses and physicians on a simulated ward";
        attribute :>> acceptanceCriteria = "Complete therapy scenarios OS-001..OS-006 executed without unresolved use difficulty";
        attribute :>> clinicalContext = "post-operative PCA therapy in acute care";
    }
    verification valSummativeUsability : ValidationCase {
        @MemoIdentity { :>> providedId = "VAL-002"; :>> label = "Summative usability test"; }
        attribute :>> validationMethod = ValidationMethodKind::summativeUsabilityTest;
        attribute :>> userParticipation = "15 representative clinical users per user group";
        attribute :>> acceptanceCriteria = "No critical use errors (UE-001..UE-004) observed on safety-related tasks; residual difficulty acceptable per IEC 62366-1";
        attribute :>> clinicalContext = "prescription programming, reservoir change, alarm response";
    }

    // ── Test artifacts and evidence ─────────────────────────────
    part testReportLockout : MemoEvidence {
        attribute :>> evidenceKind = EvidenceKind::testArtifact;
        @MemoIdentity { :>> providedId = "TEST-001"; :>> label = "Bolus lockout test report"; }
        attribute :>> version = "0.1.0";
        attribute :>> lifecycleState = LifecycleStateKind::development;
        attribute :>> artifactKind = ArtifactKind::testReport;
        attribute :>> resultSummary = "planned";
    }
    part testProtocolSafetySuite : MemoEvidence {
        attribute :>> evidenceKind = EvidenceKind::testArtifact;
        @MemoIdentity { :>> providedId = "TEST-002"; :>> label = "Safety alarm test protocol"; }
        attribute :>> version = "0.1.0";
        attribute :>> lifecycleState = LifecycleStateKind::development;
        attribute :>> artifactKind = ArtifactKind::testProtocol;
        attribute :>> resultSummary = "covers VER-005..VER-010, VER-015, VER-016, VER-020, VER-022..VER-024";
    }
    part evidenceLockout : MemoEvidence {
        attribute :>> evidenceKind = EvidenceKind::evidence;
        @MemoIdentity { :>> providedId = "EVD-001"; :>> label = "Bolus lockout evidence"; }
        attribute :>> version = "0.1.0";
        attribute :>> lifecycleState = LifecycleStateKind::development;
        attribute :>> evidenceType = "verification evidence";
        attribute :>> integrityStatus = "draft";
    }
    part evidenceSensorPassThrough : MemoEvidence {
        attribute :>> evidenceKind = EvidenceKind::evidence;
        @MemoIdentity { :>> providedId = "EVD-010"; :>> label = "Sensor input contract proof"; }
        attribute :>> lifecycleState = LifecycleStateKind::development;
        attribute :>> evidenceType = "formal proof evidence";
        attribute :>> integrityStatus = "draft";
        @MemoIdentity { :>> sourceReference = "CITE-003: CriSys GPCA verification package (AGREE analysis of the AADL model)"; }
    }
    part evidenceModeRange : MemoEvidence {
        attribute :>> evidenceKind = EvidenceKind::evidence;
        @MemoIdentity { :>> providedId = "EVD-002"; :>> label = "Mode range evidence"; }
        attribute :>> version = "0.1.0";
        attribute :>> lifecycleState = LifecycleStateKind::development;
        attribute :>> evidenceType = "formal proof evidence";
        attribute :>> integrityStatus = "draft";
    }
    part evidenceSameStepAlarm : MemoEvidence {
        attribute :>> evidenceKind = EvidenceKind::evidence;
        @MemoIdentity { :>> providedId = "EVD-003"; :>> label = "Same step alarm evidence"; }
        attribute :>> version = "0.1.0";
        attribute :>> lifecycleState = LifecycleStateKind::development;
        attribute :>> evidenceType = "model checking evidence";
        attribute :>> integrityStatus = "draft";
    }
    part evidenceTemporalModeSafety : MemoEvidence {
        attribute :>> evidenceKind = EvidenceKind::evidence;
        @MemoIdentity { :>> providedId = "EVD-004"; :>> label = "Temporal mode safety evidence"; }
        attribute :>> version = "0.1.0";
        attribute :>> lifecycleState = LifecycleStateKind::development;
        attribute :>> evidenceType = "model checking evidence";
        attribute :>> integrityStatus = "draft";
    }
    part evidenceSafetyAlarmSuite : MemoEvidence {
        attribute :>> evidenceKind = EvidenceKind::evidence;
        @MemoIdentity { :>> providedId = "EVD-005"; :>> label = "Safety alarm suite evidence"; }
        attribute :>> version = "0.1.0";
        attribute :>> lifecycleState = LifecycleStateKind::development;
        attribute :>> evidenceType = "bench test evidence for alarm-driven safe states";
        attribute :>> integrityStatus = "draft";
    }
    part evidenceUsability : MemoEvidence {
        attribute :>> evidenceKind = EvidenceKind::evidence;
        @MemoIdentity { :>> providedId = "EVD-006"; :>> label = "Summative usability evidence"; }
        attribute :>> version = "0.1.0";
        attribute :>> lifecycleState = LifecycleStateKind::development;
        attribute :>> evidenceType = "summative usability report per IEC 62366-1";
        attribute :>> integrityStatus = "draft";
    }
    part evidenceHardwareBench : MemoEvidence {
        attribute :>> evidenceKind = EvidenceKind::evidence;
        @MemoIdentity { :>> providedId = "EVD-008"; :>> label = "Hardware bench evidence"; }
        attribute :>> version = "0.1.0";
        attribute :>> lifecycleState = LifecycleStateKind::development;
        attribute :>> evidenceType = "bench evidence for alarm loudness and anti-free-flow valve";
        attribute :>> integrityStatus = "draft";
    }
    part evidenceDoseProgramming : MemoEvidence {
        attribute :>> evidenceKind = EvidenceKind::evidence;
        @MemoIdentity { :>> providedId = "EVD-009"; :>> label = "Dose programming evidence"; }
        attribute :>> version = "0.1.0";
        attribute :>> lifecycleState = LifecycleStateKind::development;
        attribute :>> evidenceType = "test evidence for prescription limits, confirmation, dose ceiling, and event log";
        attribute :>> integrityStatus = "draft";
    }
    part evidenceDeliveryAccuracy : MemoEvidence {
        attribute :>> evidenceKind = EvidenceKind::evidence;
        @MemoIdentity { :>> providedId = "EVD-007"; :>> label = "Delivery accuracy evidence"; }
        attribute :>> version = "0.1.0";
        attribute :>> lifecycleState = LifecycleStateKind::development;
        attribute :>> evidenceType = "gravimetric bench test evidence";
        attribute :>> integrityStatus = "draft";
    }

    // ── Automated test workflows, scenarios, and telemetry-backed runs ──
    // Tests exercise functional flows and functions (`perform` / `ExercisesFunction`),
    // which satisfy requirements (`satisfy`), giving transitive Test -> Function -> Requirement trace.
    part gpcaAutomatedTestSuite : TestWorkflow {
        @MemoIdentity { :>> providedId = "TWF-GPCA-001"; :>> label = "GPCA automated bench verification suite"; }
        attribute :>> automated = true;
        attribute :>> testLevel = TestLevelKind::system;
        attribute :>> testEnvironment = TestEnvironmentKind::bench;
        attribute :>> trigger = "CI nightly build or release candidate tag.";
        attribute :>> preCondition = "GPCA HIL rig powered with simulated fluid reservoir and pressure transducer.";
        attribute :>> expectedResult = "Nominal infusion, bolus lockout, and same-step alarm stop pass with zero telemetry anomalies.";
        attribute :>> postCondition = "Pump returned to standby and MCAP telemetry archived.";

        action nominalInfusionScenario : TestScenario {
            @MemoIdentity { :>> providedId = "TSC-GPCA-001"; :>> label = "Nominal basal and bolus infusion scenario"; }
            attribute :>> scenarioKind = ScenarioKind::nominal;
            attribute :>> automated = true;
            attribute :>> verificationEnvironment = "GPCA HIL bench";
            attribute :>> stimulusSummary = "Program basal rate, request patient bolus within limits, verify steady flow.";
            perform infusionDeliveryFlow;
        }

        action bolusLockoutFaultScenario : TestScenario {
            @MemoIdentity { :>> providedId = "TSC-GPCA-002"; :>> label = "Bolus lockout enforcement scenario"; }
            attribute :>> scenarioKind = ScenarioKind::alternate;
            attribute :>> automated = true;
            attribute :>> trigger = "Second bolus requested before lockout interval elapses.";
            attribute :>> expectedResult = "Second bolus request is blocked and logged without actuating the motor.";
            attribute :>> verificationEnvironment = "GPCA HIL bench";
            perform fnEnforceLimits;
        }
    }

    connection : ExercisesFunction connect gpcaAutomatedTestSuite.bolusLockoutFaultScenario to fnEnforceLimits;
    connection : ExercisesFunction connect gpcaAutomatedTestSuite.nominalInfusionScenario to fnMonitorAlarm;

    part runBolusLockoutBench01 : TestRun {
        @MemoIdentity { :>> providedId = "TR-GPCA-001"; :>> label = "HIL bench run 01 — bolus lockout"; }
        attribute :>> verdict = VerificationCases::VerdictKind::pass;
        attribute :>> softwareVersion = "0.1.0";
        attribute :>> telemetryUri = "analysis/telemetry/gpca_bolus_lockout_run01.mcap";
        attribute :>> telemetryFormat = TelemetryFormatKind::mcap;
        attribute :>> plotLayoutRef = "analysis/layouts/gpca_bolus_lockout.xml";
        attribute :>> anomalySummary = "0 NaN/Inf samples; max flow deviation 1.2%.";
    }
    connection : ProducesEvidence connect vcLockout to runBolusLockoutBench01;
}
