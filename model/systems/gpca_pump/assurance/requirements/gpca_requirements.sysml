package memo_examples_gpca_pump_gpca_requirements {
    private import memo::*;
    private import ScalarValues::*;
    private import memo_core_dimensions::*;   // ElementStatusKind


    // ═════════════════════════════════════════════════════════════
    // GPCA requirements layer.
    //
    // REQ-CS-01..86 cover the CriSys GPCA System Requirements
    // (Murugesan/Rayadurgam/Heimdahl 2013, CITE-001) number by number,
    // in MEMO's own words, organized by the source mode hierarchy. Formal macro/constant
    // expressions from the source are carried in acceptanceCriteria.
    //
    // REQ-X-01..14 are MEMO methodology extensions (sourceKind =
    // extension) that are NOT in the CriSys source; they showcase
    // POST, watchdog, cross-check, and hardware requirements.
    //
    // CONST-01..22 model the App. A.4 constants (plus I 8 audio and
    // Ch.5 retention durations) as first-class elements.
    // NOTIF-01..20 model the REQ 59 notification action table.
    // ═════════════════════════════════════════════════════════════

    // ── Stakeholder needs ───────────────────────────────────────
    requirement needSafeTherapy : Need {
        attribute :>> needKind = NeedKind::'stakeholder';
        @MemoIdentity { :>> providedId = "NEED-001"; :>> label = "Safe patient controlled therapy"; }
        doc /* The device shall support safe patient controlled analgesic infusion therapy. */
        attribute :>> priority = "high";
    }
    requirement needEffectiveAnalgesia : Need {
        attribute :>> needKind = NeedKind::'stakeholder';
        @MemoIdentity { :>> providedId = "NEED-002"; :>> label = "Effective pain management"; }
        doc /* The device shall deliver the prescribed basal and bolus doses accurately so the patient receives effective analgesia. */
        attribute :>> priority = "high";
    }
    // --8<-- [start:need]
    requirement needTimelyAlarms : Need {
        attribute :>> needKind = NeedKind::'stakeholder';
        @MemoIdentity { :>> providedId = "NEED-003"; :>> label = "Timely alarm notification"; }
        doc /* Clinicians shall be notified promptly and unambiguously of any condition that interrupts or endangers therapy. */
        attribute :>> priority = "high";
        // --8<-- [end:need]
    }
    requirement needAuditableRecord : Need {
        attribute :>> needKind = NeedKind::'stakeholder';
        @MemoIdentity { :>> providedId = "NEED-004"; :>> label = "Auditable therapy record"; }
        doc /* All delivered doses, alarms, and prescription changes shall be reviewable after the fact. */
        attribute :>> priority = "medium";
    }

    // ── System constants (CriSys App. A.4; I 8; Ch.5) ───────────
    part constMaxRateofFlowChange : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-01"; :>> label = "Max_Rateof_Flow_Change"; }
        attribute :>> symbol = "Max_Rateof_Flow_Change_const";
        doc /* Steepest change of drug flow that is allowed in the hose. */
        attribute :>> unit = "ml/sec2"; attribute :>> valueType = "Numeric";
        attribute :>> constantValue = ""; attribute :>> valueCondition = "value left open by the source";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.4"; }
    }
    part constMaxModeChangeDuration : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-02"; :>> label = "Max_Mode_Change_Duration"; }
        attribute :>> symbol = "Max_Mode_Change_Duration_const";
        doc /* Longest time a change of mode may take. */
        attribute :>> unit = "sec"; attribute :>> valueType = "Time";
        attribute :>> constantValue = ""; attribute :>> valueCondition = "value left open by the source";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.4"; }
    }
    part constConfigWarningDuration : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-03"; :>> label = "Config_Warning_Duration"; }
        attribute :>> symbol = "Config_Warning_Duration_const";
        doc /* Time after which the pump warns that prescription entry is taking long. */
        attribute :>> unit = "sec"; attribute :>> valueType = "Time";
        attribute :>> constantValue = ""; attribute :>> valueCondition = "value left open by the source";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.4"; }
    }
    part constMaxConfigDuration : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-04"; :>> label = "Max_Config_Duration"; }
        attribute :>> symbol = "Max_Config_Duration_const";
        doc /* Time limit for entering the configuration. */
        attribute :>> unit = "sec"; attribute :>> valueType = "Time";
        attribute :>> constantValue = ""; attribute :>> valueCondition = "value left open by the source";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.4"; }
    }
    part constMaxIdleDuration : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-05"; :>> label = "Max_IDLE_Duration"; }
        attribute :>> symbol = "Max_IDLE_Duration_const";
        doc /* Longest unbroken stay in IDLE mode. */
        attribute :>> unit = "sec"; attribute :>> valueType = "Time";
        attribute :>> constantValue = ""; attribute :>> valueCondition = "value left open by the source";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.4"; }
    }
    part constMaxDurationUnderInfusion : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-06"; :>> label = "Max_Duration_UnderInfusion"; }
        attribute :>> symbol = "Max_Duration_UnderInfusion_const";
        doc /* Longest total time, within a time interval delta, that the flow may stay below the rate of the current mode less Tolerance_Min_const. */
        attribute :>> unit = "sec"; attribute :>> valueType = "Time";
        attribute :>> constantValue = ""; attribute :>> valueCondition = "value left open by the source";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.4"; }
    }
    part constMaxDurationOverInfusion : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-07"; :>> label = "Max_Duration_OverInfusion"; }
        attribute :>> symbol = "Max_Duration_OverInfusion_const";
        doc /* Longest total time, within a time interval delta, that the flow may stay above the rate of the current mode plus Tolerance_Min_const. */
        attribute :>> unit = "sec"; attribute :>> valueType = "Time";
        attribute :>> constantValue = ""; attribute :>> valueCondition = "value left open by the source";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.4"; }
    }
    part constLowReservoir : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-08"; :>> label = "Low_Reservoir"; }
        attribute :>> symbol = "Low_Reservoir_const";
        doc /* Reservoir volume below which the Low Reservoir notification is due. */
        attribute :>> unit = "ml"; attribute :>> valueType = "Numeric";
        attribute :>> constantValue = ""; attribute :>> valueCondition = "should be greater than Empty_Reservoir_const";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.4"; }
    }
    part constEmptyReservoir : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-09"; :>> label = "Empty_Reservoir"; }
        attribute :>> symbol = "Empty_Reservoir_const";
        doc /* Reservoir volume below which the Empty Reservoir notification is due. */
        attribute :>> unit = "ml"; attribute :>> valueType = "Numeric";
        attribute :>> constantValue = ""; attribute :>> valueCondition = "should be greater than FlowRate_kvo_hd (as written in the source)";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.4"; }
    }
    part constSingleAirBubbleVolume : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-10"; :>> label = "Single_AirBubble_Volume"; }
        attribute :>> symbol = "Single_AirBubble_Volume_const";
        doc /* Largest single air bubble that can be infused safely. */
        attribute :>> unit = "ml"; attribute :>> valueType = "Numeric";
        attribute :>> constantValue = ""; attribute :>> valueCondition = "value left open by the source";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.4"; }
    }
    part constCumulativeAirBubbleVolume : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-11"; :>> label = "Cumulative_AirBubble_Volume"; }
        attribute :>> symbol = "Cumulative_AirBubble_Volume_const";
        doc /* Largest total air volume that can be infused safely within a time interval delta. */
        attribute :>> unit = "ml"; attribute :>> valueType = "Numeric";
        attribute :>> constantValue = ""; attribute :>> valueCondition = "value left open by the source";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.4"; }
    }
    part constRevDeliveryContinuousDuration : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-12"; :>> label = "Rev_Delivery_Continuous_Duration"; }
        attribute :>> symbol = "Rev_Delivery_Continuous_Duration_const";
        doc /* Longest single episode of backward flow that can be accepted. */
        attribute :>> unit = "minutes"; attribute :>> valueType = "Time";
        attribute :>> constantValue = ""; attribute :>> valueCondition = "value left open by the source";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.4"; }
    }
    part constRevDeliveryCumulativeDuration : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-13"; :>> label = "Rev_Delivery_Cumulative_Duration"; }
        attribute :>> symbol = "Rev_Delivery_Cumulative_Duration_const";
        doc /* Longest total backward flow that can be accepted within a time interval delta. */
        attribute :>> unit = "minutes"; attribute :>> valueType = "Time";
        attribute :>> constantValue = ""; attribute :>> valueCondition = "value left open by the source";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.4"; }
    }
    part constMaxPausedDuration : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-14"; :>> label = "Max_PAUSED_Duration"; }
        attribute :>> symbol = "Max_PAUSED_Duration_const";
        doc /* Longest unbroken stay in PAUSED mode. */
        attribute :>> unit = "sec"; attribute :>> valueType = "Time";
        attribute :>> constantValue = ""; attribute :>> valueCondition = "value left open by the source";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.4"; }
    }
    part constToleranceMax : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-15"; :>> label = "Tolerance_Max"; }
        attribute :>> symbol = "Tolerance_Max_const";
        doc /* Widest accepted deviation from the flow rate of any mode, as a percentage of that rate. */
        attribute :>> unit = "%"; attribute :>> valueType = "Positive Integer";
        attribute :>> constantValue = "20 %"; attribute :>> valueCondition = "";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.4"; }
    }
    part constToleranceMin : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-16"; :>> label = "Tolerance_Min"; }
        attribute :>> symbol = "Tolerance_Min_const";
        doc /* Smaller flow deviation, accepted only for a limited time (Max_Duration_OverInfusion_const, Max_Duration_UnderInfusion_const). It is a percentage of the mode's rate, like Tolerance_Max_const. */
        attribute :>> unit = "%"; attribute :>> valueType = "Positive Integer";
        attribute :>> constantValue = "5 %"; attribute :>> valueCondition = "";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.4"; }
    }
    part constAudioLevel : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-17"; :>> label = "Audio_level"; }
        attribute :>> symbol = "Audio_level_const";
        doc /* Loudness of an audible notification. The source is inconsistent here: its interface I 8 gives 50 db for 2 seconds per notification, and its table in App. A.4 lists '5 %'. */
        attribute :>> unit = "decibels"; attribute :>> valueType = "Positive Integer";
        attribute :>> constantValue = "50 db for 2 seconds per notification"; attribute :>> valueCondition = "";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §3.4 (I 8) and App. A.4"; }
    }
    part constAudioEnableDuration : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-18"; :>> label = "Audio_Enable_Duration"; }
        attribute :>> symbol = "Audio_Enable_Duration_const";
        doc /* Length of a temporary audio silence. */
        attribute :>> unit = "minutes"; attribute :>> valueType = "Positive Integer";
        attribute :>> constantValue = "30"; attribute :>> valueCondition = "";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.4"; }
    }
    part constLogInterval : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-19"; :>> label = "Log_Interval"; }
        attribute :>> symbol = "Log_Interval_const";
        doc /* Time between two regular entries in the operational log. */
        attribute :>> unit = "minutes"; attribute :>> valueType = "Positive Integer";
        attribute :>> constantValue = "5"; attribute :>> valueCondition = "";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), App. A.4"; }
    }
    part constErrorLogRetention : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-20"; :>> label = "Error_Log_Retention"; }
        attribute :>> symbol = "Error_Log_Retention";
        doc /* Time for which the latest error log entries are kept (REQ-CS-85). */
        attribute :>> unit = "days"; attribute :>> valueType = "Time";
        attribute :>> constantValue = "30"; attribute :>> valueCondition = "";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §5.1 (REQ 85)"; }
    }
    part constOperationalLogRetention : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-21"; :>> label = "Operational_Log_Retention"; }
        attribute :>> symbol = "Operational_Log_Retention";
        doc /* Time for which the latest operational log entries are kept (REQ-CS-85). */
        attribute :>> unit = "days"; attribute :>> valueType = "Time";
        attribute :>> constantValue = "15"; attribute :>> valueCondition = "";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §5.1 (REQ 85)"; }
    }
    part constPrescriptionPersistDuration : SystemConstant {
        @MemoIdentity { :>> providedId = "CONST-22"; :>> label = "Prescription_Persist_Duration"; }
        attribute :>> symbol = "Prescription_Persist_Duration";
        doc /* Time for which the prescription saved last is kept (REQ-CS-86). */
        attribute :>> unit = "days"; attribute :>> valueType = "Time";
        attribute :>> constantValue = "15"; attribute :>> valueCondition = "";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §5.1 (REQ 86)"; }
    }

    // ── REQ 59 notification action table (20 notifications) ─────
    // Priority High/Med/Low with actions Visual / Audio / Inhibit
    // Infusion / Inhibit Square Bolus / Inhibit Patient Bolus /
    // Stop Bolus, exactly as tabulated in the source. Order of
    // restriction: Inhibit All Infusion > Inhibit Square Bolus >
    // Inhibit Patient Bolus.
    part notifLowReservoir : NotificationSpec {
        @MemoIdentity { :>> providedId = "NOTIF-01"; :>> label = "Low_Reservoir"; }
        attribute :>> priority = NotificationPriorityKind::high;
        attribute :>> visualNotification = true; attribute :>> audioNotification = false;
        attribute :>> inhibitInfusion = false; attribute :>> inhibitSquareBolus = true;
        attribute :>> inhibitPatientBolus = true; attribute :>> stopBolus = true;
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 REQ 59 table"; }
    }
    part notifEmptyReservoir : NotificationSpec {
        @MemoIdentity { :>> providedId = "NOTIF-02"; :>> label = "Empty_Reservoir"; }
        attribute :>> priority = NotificationPriorityKind::high;
        attribute :>> visualNotification = true; attribute :>> audioNotification = true;
        attribute :>> inhibitInfusion = true; attribute :>> inhibitSquareBolus = true;
        attribute :>> inhibitPatientBolus = true; attribute :>> stopBolus = true;
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 REQ 59 table"; }
    }
    part notifAirEmbolism : NotificationSpec {
        @MemoIdentity { :>> providedId = "NOTIF-03"; :>> label = "Air_embolism"; }
        attribute :>> priority = NotificationPriorityKind::high;
        attribute :>> visualNotification = true; attribute :>> audioNotification = true;
        attribute :>> inhibitInfusion = true; attribute :>> inhibitSquareBolus = true;
        attribute :>> inhibitPatientBolus = true; attribute :>> stopBolus = true;
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 REQ 59 table"; }
    }
    part notifReverseDelivery : NotificationSpec {
        @MemoIdentity { :>> providedId = "NOTIF-04"; :>> label = "Reverse_Delivery"; }
        attribute :>> priority = NotificationPriorityKind::high;
        attribute :>> visualNotification = true; attribute :>> audioNotification = true;
        attribute :>> inhibitInfusion = true; attribute :>> inhibitSquareBolus = true;
        attribute :>> inhibitPatientBolus = true; attribute :>> stopBolus = true;
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 REQ 59 table"; }
    }
    part notifOverInfusionFlowRate : NotificationSpec {
        @MemoIdentity { :>> providedId = "NOTIF-05"; :>> label = "Over_Infusion_FlowRate"; }
        attribute :>> priority = NotificationPriorityKind::high;
        attribute :>> visualNotification = true; attribute :>> audioNotification = true;
        attribute :>> inhibitInfusion = true; attribute :>> inhibitSquareBolus = true;
        attribute :>> inhibitPatientBolus = true; attribute :>> stopBolus = true;
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 REQ 59 table"; }
    }
    part notifOverInfusionVtbi : NotificationSpec {
        @MemoIdentity { :>> providedId = "NOTIF-06"; :>> label = "Over_Infusion_VTBI"; }
        attribute :>> priority = NotificationPriorityKind::high;
        attribute :>> visualNotification = true; attribute :>> audioNotification = true;
        attribute :>> inhibitInfusion = true; attribute :>> inhibitSquareBolus = true;
        attribute :>> inhibitPatientBolus = true; attribute :>> stopBolus = true;
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 REQ 59 table"; }
    }
    part notifBolusExceeded : NotificationSpec {
        @MemoIdentity { :>> providedId = "NOTIF-07"; :>> label = "Bolus_Exceeded"; }
        attribute :>> priority = NotificationPriorityKind::medium;
        attribute :>> visualNotification = true; attribute :>> audioNotification = true;
        attribute :>> inhibitInfusion = false; attribute :>> inhibitSquareBolus = false;
        attribute :>> inhibitPatientBolus = true; attribute :>> stopBolus = false;
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 REQ 59 table"; }
    }
    part notifInfusionInhibited : NotificationSpec {
        @MemoIdentity { :>> providedId = "NOTIF-08"; :>> label = "Infusion_Inhibited"; }
        attribute :>> priority = NotificationPriorityKind::medium;
        attribute :>> visualNotification = true; attribute :>> audioNotification = true;
        attribute :>> inhibitInfusion = true; attribute :>> inhibitSquareBolus = false;
        attribute :>> inhibitPatientBolus = false; attribute :>> stopBolus = true;
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 REQ 59 table"; }
    }
    part notifInfusionManuallyInhibited : NotificationSpec {
        @MemoIdentity { :>> providedId = "NOTIF-09"; :>> label = "Infusion_Manually_Inhibited"; }
        attribute :>> priority = NotificationPriorityKind::medium;
        attribute :>> visualNotification = true; attribute :>> audioNotification = true;
        attribute :>> inhibitInfusion = true; attribute :>> inhibitSquareBolus = false;
        attribute :>> inhibitPatientBolus = false; attribute :>> stopBolus = true;
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 REQ 59 table"; }
    }
    part notifInfusionStoppedManually : NotificationSpec {
        @MemoIdentity { :>> providedId = "NOTIF-10"; :>> label = "Infusion_Stopped_Manually"; }
        attribute :>> priority = NotificationPriorityKind::medium;
        attribute :>> visualNotification = true; attribute :>> audioNotification = true;
        attribute :>> inhibitInfusion = true; attribute :>> inhibitSquareBolus = false;
        attribute :>> inhibitPatientBolus = false; attribute :>> stopBolus = true;
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 REQ 59 table"; }
    }
    part notifUnderInfusionFlowRate : NotificationSpec {
        @MemoIdentity { :>> providedId = "NOTIF-11"; :>> label = "Under_Infusion_FlowRate"; }
        attribute :>> priority = NotificationPriorityKind::medium;
        attribute :>> visualNotification = true; attribute :>> audioNotification = false;
        attribute :>> inhibitInfusion = false; attribute :>> inhibitSquareBolus = false;
        attribute :>> inhibitPatientBolus = false; attribute :>> stopBolus = false;
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 REQ 59 table"; }
    }
    part notifUnderInfusionVtbi : NotificationSpec {
        @MemoIdentity { :>> providedId = "NOTIF-12"; :>> label = "Under_Infusion_VTBI"; }
        attribute :>> priority = NotificationPriorityKind::medium;
        attribute :>> visualNotification = true; attribute :>> audioNotification = false;
        attribute :>> inhibitInfusion = false; attribute :>> inhibitSquareBolus = false;
        attribute :>> inhibitPatientBolus = false; attribute :>> stopBolus = false;
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 REQ 59 table"; }
    }
    part notifInfusionComplete : NotificationSpec {
        @MemoIdentity { :>> providedId = "NOTIF-13"; :>> label = "Infusion_Complete"; }
        attribute :>> priority = NotificationPriorityKind::low;
        attribute :>> visualNotification = true; attribute :>> audioNotification = true;
        attribute :>> inhibitInfusion = false; attribute :>> inhibitSquareBolus = false;
        attribute :>> inhibitPatientBolus = false; attribute :>> stopBolus = false;
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 REQ 59 table"; }
    }
    part notifFrequentBolusRequests : NotificationSpec {
        @MemoIdentity { :>> providedId = "NOTIF-14"; :>> label = "Frequent_Bolus_Requests"; }
        attribute :>> priority = NotificationPriorityKind::low;
        attribute :>> visualNotification = true; attribute :>> audioNotification = false;
        attribute :>> inhibitInfusion = false; attribute :>> inhibitSquareBolus = false;
        attribute :>> inhibitPatientBolus = false; attribute :>> stopBolus = false;
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 REQ 59 table"; }
    }
    part notifIdleTime : NotificationSpec {
        @MemoIdentity { :>> providedId = "NOTIF-15"; :>> label = "IDLE_Time"; }
        attribute :>> priority = NotificationPriorityKind::low;
        attribute :>> visualNotification = true; attribute :>> audioNotification = true;
        attribute :>> inhibitInfusion = false; attribute :>> inhibitSquareBolus = false;
        attribute :>> inhibitPatientBolus = false; attribute :>> stopBolus = false;
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 REQ 59 table"; }
    }
    part notifPausedTime : NotificationSpec {
        @MemoIdentity { :>> providedId = "NOTIF-16"; :>> label = "PAUSED_Time"; }
        attribute :>> priority = NotificationPriorityKind::low;
        attribute :>> visualNotification = true; attribute :>> audioNotification = true;
        attribute :>> inhibitInfusion = false; attribute :>> inhibitSquareBolus = false;
        attribute :>> inhibitPatientBolus = false; attribute :>> stopBolus = false;
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 REQ 59 table"; }
    }
    part notifConfigTime : NotificationSpec {
        @MemoIdentity { :>> providedId = "NOTIF-17"; :>> label = "Config_Time"; }
        attribute :>> priority = NotificationPriorityKind::low;
        attribute :>> visualNotification = true; attribute :>> audioNotification = true;
        attribute :>> inhibitInfusion = false; attribute :>> inhibitSquareBolus = false;
        attribute :>> inhibitPatientBolus = false; attribute :>> stopBolus = false;
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 REQ 59 table"; }
    }
    part notifValidationFailed : NotificationSpec {
        @MemoIdentity { :>> providedId = "NOTIF-18"; :>> label = "Validation_Failed"; }
        attribute :>> priority = NotificationPriorityKind::low;
        attribute :>> visualNotification = true; attribute :>> audioNotification = true;
        attribute :>> inhibitInfusion = false; attribute :>> inhibitSquareBolus = false;
        attribute :>> inhibitPatientBolus = false; attribute :>> stopBolus = false;
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 REQ 59 table"; }
    }
    part notifDrugSafeValueNotPresent : NotificationSpec {
        @MemoIdentity { :>> providedId = "NOTIF-19"; :>> label = "Drug_safe_value_not_present"; }
        doc /* Raised with the missing field names appended. */
        attribute :>> priority = NotificationPriorityKind::low;
        attribute :>> visualNotification = true; attribute :>> audioNotification = false;
        attribute :>> inhibitInfusion = false; attribute :>> inhibitSquareBolus = false;
        attribute :>> inhibitPatientBolus = false; attribute :>> stopBolus = false;
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 REQ 59 table"; }
    }
    part notifDrugDatabaseNotReachable : NotificationSpec {
        @MemoIdentity { :>> providedId = "NOTIF-20"; :>> label = "Drug_database_not_reachable"; }
        attribute :>> priority = NotificationPriorityKind::low;
        attribute :>> visualNotification = true; attribute :>> audioNotification = true;
        attribute :>> inhibitInfusion = false; attribute :>> inhibitSquareBolus = false;
        attribute :>> inhibitPatientBolus = false; attribute :>> stopBolus = false;
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 REQ 59 table"; }
    }

    // ═════ CriSys system requirements — §4.1.1 GPCA System ══════
    requirement reqCs01 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-01"; :>> label = "Single active mode"; }
        doc /* Exactly one operating mode shall be in effect at any moment. The modes are OFF, IDLE, PAUSED, BASAL, SQUARE BOLUS and PATIENT BOLUS, and OFF is the default. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Mode output is always exactly one valid exclusive value.";
        attribute :>> subjectDescription = "GPCA system";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.1.1 (REQ 1)"; }
    }
    requirement reqCs02 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-02"; :>> label = "Mode change duration without flow change"; }
        doc /* A change between two modes that share the same flow rate shall be finished within Max_Mode_Change_Duration_const. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::performance;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "transition time <= Max_Mode_Change_Duration_const";
        attribute :>> subjectDescription = "GPCA system";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.1.1 (REQ 2)"; }
    }
    requirement reqCs03 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-03"; :>> label = "Mode change flow ramp"; }
        doc /* When the new mode has a different flow rate, the pump shall move to it either by a ramp no steeper than Max_Rateof_Flow_Change_const or within Max_Mode_Change_Duration_const. Of the two, it shall use the one that arrives at the new rate first. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::performance;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "flow ramp rate <= Max_Rateof_Flow_Change_const OR transition time <= Max_Mode_Change_Duration_const (quickest wins)";
        attribute :>> subjectDescription = "GPCA system";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.1.1 (REQ 3)"; }
    }
    requirement reqCs04 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-04"; :>> label = "Off to idle on system start"; }
        doc /* System_start_prog shall take the pump from OFF to IDLE inside ON, and shall reset every variable of App. A.4 to its default. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "System_start_prog in OFF => mode = ON > IDLE and A.4 variables at defaults";
        attribute :>> subjectDescription = "GPCA system (OFF -> ON transition)";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.1.2 (REQ 4)"; }
    }
    requirement reqCs05 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-05"; :>> label = "On to off on system stop"; }
        doc /* On System_stop_prog in ON mode, the pump shall end the infusion, clear every notification and go to OFF. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "System_stop_prog in ON => infusion stopped, active notifications cancelled, mode = OFF";
        attribute :>> subjectDescription = "GPCA system (ON -> OFF transition)";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.1.2 (REQ 5)"; }
    }

    // ── §4.1.2 OFF mode ─────────────────────────────────────────
    requirement reqCs06 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-06"; :>> label = "Off mode no delivery"; }
        doc /* No drug shall leave the pump in OFF mode. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "FlowRate_output = 0";
        attribute :>> subjectDescription = "OFF mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.2.1 (REQ 6)"; }
    }

    // ── §4.1.3 ON mode ──────────────────────────────────────────
    requirement reqCs07 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-07"; :>> label = "Infusion requires saved prescription"; }
        doc /* In ON mode, an infusion can be started only if a prescription has been saved. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Infusion initiation is rejected when no saved prescription exists.";
        attribute :>> subjectDescription = "ON mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.3.1 (REQ 7)"; }
    }
    requirement reqCs08 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-08"; :>> label = "Allow data configuration in on"; }
        doc /* ON mode shall give access to data configuration through DataConfig_prog: a new or a saved prescription, and the starting volume of the reservoir. Section 4.2 of the source describes the steps. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::usability;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "DataConfig_prog is accepted in ON mode and enters the §4.2 configuration flow.";
        attribute :>> subjectDescription = "ON mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.3.1 (REQ 8)"; }
    }
    requirement reqCs09 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-09"; :>> label = "Prescription display and confirm"; }
        doc /* Starting an infusion from ON mode shall take two commands. The first Infusion_initiate_prog shows the saved prescription, and the second one confirms it. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::usability;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "First Infusion_initiate_prog displays saved values; therapy starts only after a second Infusion_initiate_prog.";
        attribute :>> subjectDescription = "ON mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.3.1 (REQ 9)"; }
    }
    requirement reqCs10 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-10"; :>> label = "Allow notifications in on"; }
        doc /* Visual and audible notifications shall be available throughout ON mode, following section 4.3 of the source. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Notification behaviors of §4.3 are available whenever the system is in ON mode.";
        attribute :>> subjectDescription = "ON mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.3.1 (REQ 10)"; }
    }
    requirement reqCs11 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-11"; :>> label = "Allow logging in on"; }
        doc /* Logging shall be available throughout ON mode, following section 4.4 of the source. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::regulatory;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Log behaviors of §4.4 are available whenever the system is in ON mode.";
        attribute :>> subjectDescription = "ON mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.3.1 (REQ 11)"; }
    }
    requirement reqCs12 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-12"; :>> label = "Confirmed initiate starts basal"; }
        doc /* In ON mode, if Inhibited_Infusion_macro is FALSE when the second Infusion_initiate_prog confirms the start (REQ-CS-09), the pump shall set Actual_Infusion_Duration_macro and Actual_Volume_Infused_macro to 0 and enter BASAL mode (ON > THERAPY > ACTIVE > BASAL). */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Actual_Infusion_Duration_macro = 0 AND Actual_Volume_Infused_macro = 0 AND mode = ON > THERAPY > ACTIVE > BASAL";
        attribute :>> subjectDescription = "ON mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.3.2 (REQ 12)"; }
    }
    requirement reqCs13 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-13"; :>> label = "Confirmed initiate while inhibited pauses"; }
        doc /* In ON mode, if Inhibited_Infusion_macro is TRUE when the second Infusion_initiate_prog confirms the start (REQ-CS-09), the pump shall set Actual_Infusion_Duration_macro and Actual_Volume_Infused_macro to 0, enter PAUSED mode (ON > THERAPY > PAUSED) and carry out the 'Infusion Inhibited' actions of REQ-CS-59. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Inhibited_Infusion_macro = TRUE => mode = ON > THERAPY > PAUSED and 'Infusion Inhibited' actions taken";
        attribute :>> subjectDescription = "ON mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.3.2 (REQ 13)"; }
    }

    // ── §4.1.4 ON > IDLE mode ───────────────────────────────────
    requirement reqCs14 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-14"; :>> label = "Idle mode no delivery"; }
        doc /* No drug shall leave the pump in IDLE mode. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "FlowRate_output = 0";
        attribute :>> subjectDescription = "ON > IDLE mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.4.1 (REQ 14)"; }
    }
    requirement reqCs15 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-15"; :>> label = "Idle time notification"; }
        doc /* Once the pump has been in IDLE mode for longer than Max_IDLE_Duration_const, it shall carry out the 'IDLE Time' actions of REQ-CS-59. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "time in IDLE > Max_IDLE_Duration_const => 'IDLE Time' actions taken";
        attribute :>> subjectDescription = "ON > IDLE mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.4.1 (REQ 15)"; }
    }

    // ── §4.1.5 ON > THERAPY mode ────────────────────────────────
    requirement reqCs16 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-16"; :>> label = "Therapy delivery within tolerance"; }
        doc /* In THERAPY mode, the delivered flow shall match FlowRate_Mode_macro, the programmed rate of the current sub-mode, to within Tolerance_Max_const. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "FlowRate_output < FlowRate_Mode_macro + Tolerance_Max_const";
        attribute :>> subjectDescription = "ON > THERAPY mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.5.1 (REQ 16)"; }
    }
    requirement reqCs17 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-17"; :>> label = "Under infusion flow rate notification"; }
        doc /* A flow that drops below the rate of the current mode by more than the tolerance windows allow shall trigger the 'Under Infusion FlowRate' actions of REQ-CS-59 in THERAPY mode. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "FlowRate_output < FlowRate_Mode_macro - Tolerance_Min_const for more than Max_Duration_UnderInfusion_const OR FlowRate_output < FlowRate_Mode_macro - Tolerance_Max_const OR FlowRate_output < FlowRate_lo_hd";
        attribute :>> subjectDescription = "ON > THERAPY mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.5.1 (REQ 17)"; }
    }
    requirement reqCs18 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-18"; :>> label = "Low reservoir notification"; }
        doc /* A reservoir volume under Low_Reservoir_const shall trigger the 'Low Reservoir' actions of REQ-CS-59 in THERAPY mode. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "reservoir volume < Low_Reservoir_const => 'Low Reservoir' actions taken";
        attribute :>> subjectDescription = "ON > THERAPY mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.5.1 (REQ 18)"; }
    }
    requirement reqCs19 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-19"; :>> label = "Over infusion flow rate pause"; }
        doc /* A flow that rises above the rate of the current mode by more than the tolerance windows allow shall move the pump from THERAPY to PAUSED mode and trigger the 'Over Infusion FlowRate' actions of REQ-CS-59. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "FlowRate_output > FlowRate_Mode_macro + Tolerance_Min_const for more than Max_Duration_OverInfusion_const OR FlowRate_output > FlowRate_Mode_macro + Tolerance_Max_const OR FlowRate_output > FlowRate_hi_hd";
        attribute :>> subjectDescription = "ON > THERAPY mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.5.2 (REQ 19)"; }
    }
    requirement reqCs20 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-20"; :>> label = "Over infusion VTBI pause"; }
        doc /* Infusing more than the maximum VTBI held in the drug database shall move the pump from THERAPY to PAUSED mode and trigger the 'Over Infusion VTBI' actions of REQ-CS-59. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Actual_Volume_Infused_macro > VTBI_hi_hd";
        attribute :>> subjectDescription = "ON > THERAPY mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.5.2 (REQ 20)"; }
    }
    requirement reqCs21 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-21"; :>> label = "Air embolism pause"; }
        doc /* Air in the hose shall move the pump from THERAPY to PAUSED mode and trigger the 'Air embolism' actions of REQ-CS-59 in two cases: one bubble is larger than Single_AirBubble_Volume_const, or all bubbles together exceed Cumulative_AirBubble_Volume_const within the time interval that constant is defined for. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "single bubble volume > Single_AirBubble_Volume_const OR cumulative bubble volume > Cumulative_AirBubble_Volume_const";
        attribute :>> subjectDescription = "ON > THERAPY mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.5.2 (REQ 21)"; }
    }
    requirement reqCs22 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-22"; :>> label = "Reverse delivery pause"; }
        doc /* Backward flow shall move the pump from THERAPY to PAUSED mode and trigger the 'Reverse Delivery' actions of REQ-CS-59 in two cases: one episode lasts longer than Rev_Delivery_Continuous_Duration_const, or all episodes together last longer than Rev_Delivery_Cumulative_Duration_const. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "continuous reverse delivery > Rev_Delivery_Continuous_Duration_const OR cumulative reverse delivery > Rev_Delivery_Cumulative_Duration_const";
        attribute :>> subjectDescription = "ON > THERAPY mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.5.2 (REQ 22)"; }
    }
    requirement reqCs23 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-23"; :>> label = "Empty reservoir pause"; }
        doc /* A reservoir volume under Empty_Reservoir_const shall move the pump from THERAPY to PAUSED mode and trigger the 'Empty Reservoir' actions of REQ-CS-59. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "reservoir volume < Empty_Reservoir_const => mode = PAUSED and 'Empty Reservoir' actions taken";
        attribute :>> subjectDescription = "ON > THERAPY mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.5.2 (REQ 23)"; }
    }

    // ── §4.1.6 ON > THERAPY > ACTIVE mode ───────────────────────
    requirement reqCs24 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-24"; :>> label = "Square bolus auto schedule"; }
        doc /* In ACTIVE mode, the pump shall start square boluses by itself, one per Interval_sbolus_prog and each lasting Duration_sbolus_prog, for as long as Duration_total_prog runs. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Square boluses are auto-scheduled by the system every Interval_sbolus_prog for Duration_sbolus_prog; no external trigger is required.";
        attribute :>> subjectDescription = "ON > THERAPY > ACTIVE mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.6.1 (REQ 24)"; }
    }
    requirement reqCs25 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-25"; :>> label = "Ignore patient bolus request conditions"; }
        doc /* In ACTIVE mode, the pump shall disregard a BolusRequest_prog and treat it as FALSE in any of these cases: (1) Inhibited_Infusion_macro is TRUE; (2) Inhibited_PatientBolus_macro is TRUE; (3) less than LockOutPeriod_pbolus_prog has passed since the last PATIENT BOLUS mode ended; (4) the number of patient boluses given under this prescription breaks the programmed limit; (5) a patient bolus is already running. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Source formal conditions: (3) (BolusRequest_prog time - most recent PATIENT BOLUS end time) > LockOutPeriod_pbolus_prog; (4) sum of occurrences of all PATIENT BOLUS modes > NumberMax_pbolus_prog (source prose and formal expressions are inconsistent; transcribed as written).";
        attribute :>> subjectDescription = "ON > THERAPY > ACTIVE mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.6.1 (REQ 25)"; }
    }
    requirement reqCs26 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-26"; :>> label = "Frequent bolus requests notification"; }
        doc /* In ACTIVE mode, a bolus request refused under case 3 or case 5 of REQ-CS-25 shall trigger the 'Frequent Bolus Requests' actions of REQ-CS-59. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "REQ 25 condition 3 or 5 => 'Frequent Bolus Requests' actions taken";
        attribute :>> subjectDescription = "ON > THERAPY > ACTIVE mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.6.1 (REQ 26)"; }
    }
    requirement reqCs27 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-27"; :>> label = "Bolus exceeded notification"; }
        doc /* In ACTIVE mode, a bolus request refused under case 4 of REQ-CS-25 shall trigger the 'Bolus Exceeded' actions of REQ-CS-59. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "REQ 25 condition 4 => 'Bolus Exceeded' actions taken";
        attribute :>> subjectDescription = "ON > THERAPY > ACTIVE mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.6.1 (REQ 27)"; }
    }
    requirement reqCs28 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-28"; :>> label = "Infusion complete to idle"; }
        doc /* The infusion is complete when it has run for at least the programmed total duration or has delivered at least the programmed maximum VTBI. The pump shall then go from ACTIVE to IDLE mode and carry out the 'Infusion Complete' actions of REQ-CS-59. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Actual_Infusion_Duration_macro >= Duration_total_prog OR Actual_Volume_Infused_macro >= VTBI_total_prog";
        attribute :>> subjectDescription = "ON > THERAPY > ACTIVE mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.6.2 (REQ 28)"; }
    }
    requirement reqCs29 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-29"; :>> label = "Manual inhibit to paused"; }
        doc /* Infusion_inhibit_prog shall move the pump from ACTIVE to PAUSED mode and trigger the 'Infusion Manually Inhibited' actions of REQ-CS-59. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Infusion_inhibit_prog => mode = PAUSED and 'Infusion Manually Inhibited' actions taken";
        attribute :>> subjectDescription = "ON > THERAPY > ACTIVE mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.6.2 (REQ 29)"; }
    }
    requirement reqCs30 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-30"; :>> label = "All inhibited to paused"; }
        doc /* The pump shall leave ACTIVE for PAUSED mode once Inhibited_Infusion_macro, Inhibited_Bolus_macro and Inhibited_PatientBolus_macro are all TRUE. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Inhibited_Infusion_macro AND Inhibited_Bolus_macro AND Inhibited_PatientBolus_macro => mode = PAUSED";
        attribute :>> subjectDescription = "ON > THERAPY > ACTIVE mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.6.2 (REQ 30)"; }
    }
    requirement reqCs31 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-31"; :>> label = "Basal to square bolus"; }
        doc /* A square bolus that falls due under REQ-CS-24 shall move the pump from BASAL to SQUARE BOLUS mode, provided that (1) Inhibited_Bolus_macro is FALSE, (2) Inhibited_Infusion_macro is FALSE, and (3) no BolusRequest_prog is pending, or the pending one is to be disregarded under REQ-CS-25. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "NOT Inhibited_Bolus_macro AND NOT Inhibited_Infusion_macro AND (no BolusRequest_prog OR a REQ 25 ignore condition holds)";
        attribute :>> subjectDescription = "ON > THERAPY > ACTIVE mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.6.2 (REQ 31)"; }
    }
    requirement reqCs32 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-32"; :>> label = "Basal to patient bolus"; }
        doc /* A BolusRequest_prog that no case of REQ-CS-25 rules out shall move the pump from BASAL to PATIENT BOLUS mode. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "BolusRequest_prog AND no REQ 25 ignore condition holds => mode = PATIENT BOLUS";
        attribute :>> subjectDescription = "ON > THERAPY > ACTIVE mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.6.2 (REQ 32)"; }
    }
    requirement reqCs33 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-33"; :>> label = "Square bolus to patient bolus"; }
        doc /* A BolusRequest_prog that no case of REQ-CS-25 rules out shall move the pump from SQUARE BOLUS to PATIENT BOLUS mode. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "BolusRequest_prog AND no REQ 25 ignore condition holds => mode = PATIENT BOLUS";
        attribute :>> subjectDescription = "ON > THERAPY > ACTIVE mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.6.2 (REQ 33)"; }
    }
    requirement reqCs34 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-34"; :>> label = "Square bolus to basal"; }
        doc /* A square bolus ends when its schedule under REQ-CS-24 runs out or when Inhibited_Bolus_macro becomes TRUE. The pump shall then return from SQUARE BOLUS to BASAL mode, provided that (1) Inhibited_Infusion_macro is FALSE and (2) no BolusRequest_prog is pending, or the pending one is to be disregarded under REQ-CS-25. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "(Inhibited_Bolus_macro OR scheduled end) AND NOT Inhibited_Infusion_macro AND (no BolusRequest_prog OR a REQ 25 ignore condition holds) => mode = BASAL";
        attribute :>> subjectDescription = "ON > THERAPY > ACTIVE mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.6.2 (REQ 34)"; }
    }
    requirement reqCs35 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-35"; :>> label = "Patient bolus to basal"; }
        doc /* A patient bolus ends when it has run for Duration_pbolus_prog or when Inhibited_PatientBolus_macro becomes TRUE. The pump shall then stop the bolus and go from PATIENT BOLUS to BASAL mode if Inhibited_Infusion_macro is FALSE and one of these holds: (1) the schedule has no square bolus running at that moment; (2) it has one, but Inhibited_Bolus_macro is TRUE. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "(Inhibited_PatientBolus_macro OR patient-bolus duration >= Duration_pbolus_prog) AND NOT Inhibited_Infusion_macro AND (no square bolus scheduled OR (square bolus scheduled AND Inhibited_Bolus_macro)) => mode = BASAL";
        attribute :>> subjectDescription = "ON > THERAPY > ACTIVE mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.6.2 (REQ 35)"; }
    }
    requirement reqCs36 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-36"; :>> label = "Patient bolus to square bolus"; }
        doc /* A patient bolus ends when it has run for Duration_pbolus_prog or when Inhibited_PatientBolus_macro becomes TRUE. The pump shall then stop the bolus and go from PATIENT BOLUS to SQUARE BOLUS mode if all of these hold: (1) Inhibited_Infusion_macro is FALSE; (2) the schedule has a square bolus running at that moment; (3) Inhibited_Bolus_macro is FALSE. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "(Inhibited_PatientBolus_macro OR patient-bolus duration >= Duration_pbolus_prog) AND NOT Inhibited_Infusion_macro AND square bolus scheduled AND NOT Inhibited_Bolus_macro => mode = SQUARE BOLUS";
        attribute :>> subjectDescription = "ON > THERAPY > ACTIVE mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.6.2 (REQ 36)"; }
    }
    requirement reqCs37 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-37"; :>> label = "Basal to pause on inhibit"; }
        doc /* The pump shall go from BASAL to PAUSED mode when Inhibited_Infusion_macro is TRUE. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Inhibited_Infusion_macro => mode = PAUSED";
        attribute :>> subjectDescription = "ON > THERAPY > ACTIVE mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.6.2 (REQ 37)"; }
    }
    requirement reqCs38 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-38"; :>> label = "Patient bolus to pause on inhibit"; }
        doc /* The pump shall go from PATIENT BOLUS to PAUSED mode when Inhibited_PatientBolus_macro and Inhibited_Infusion_macro are both TRUE. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Inhibited_PatientBolus_macro AND Inhibited_Infusion_macro => mode = PAUSED";
        attribute :>> subjectDescription = "ON > THERAPY > ACTIVE mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.6.2 (REQ 38)"; }
    }
    requirement reqCs39 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-39"; :>> label = "Square bolus to pause on inhibit"; }
        doc /* The pump shall go from SQUARE BOLUS to PAUSED mode when Inhibited_Bolus_macro and Inhibited_Infusion_macro are both TRUE. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Inhibited_Bolus_macro AND Inhibited_Infusion_macro => mode = PAUSED";
        attribute :>> subjectDescription = "ON > THERAPY > ACTIVE mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.6.2 (REQ 39)"; }
    }

    // ── §4.1.7–4.1.9 BASAL / SQUARE BOLUS / PATIENT BOLUS ───────
    requirement reqCs40 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-40"; :>> label = "Basal delivery rate"; }
        doc /* The flow in BASAL mode shall be FlowRate_basal_prog, give or take at most Tolerance_Max_const. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "FlowRate_output within Tolerance_Max_const of FlowRate_basal_prog";
        attribute :>> subjectDescription = "ON > THERAPY > ACTIVE > BASAL mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.7.1 (REQ 40)"; }
    }
    requirement reqCs41 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-41"; :>> label = "Square bolus delivery rate"; }
        doc /* The flow in SQUARE BOLUS mode shall be FlowRate_sbolus_prog, give or take at most Tolerance_Max_const. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "FlowRate_output within Tolerance_Max_const of FlowRate_sbolus_prog";
        attribute :>> subjectDescription = "ON > THERAPY > ACTIVE > SQUARE BOLUS mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.8.1 (REQ 41)"; }
    }
    requirement reqCs42 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-42"; :>> label = "Patient bolus delivery rate"; }
        doc /* The flow in PATIENT BOLUS mode shall be FlowRate_pbolus_prog, give or take at most Tolerance_Max_const. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "FlowRate_output within Tolerance_Max_const of FlowRate_pbolus_prog";
        attribute :>> subjectDescription = "ON > THERAPY > ACTIVE > PATIENT BOLUS mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.9.1 (REQ 42)"; }
    }

    // ── §4.1.10 ON > THERAPY > PAUSED mode ──────────────────────
    requirement reqCs43 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-43"; :>> label = "Paused KVO delivery"; }
        doc /* PAUSED mode shall keep the vein open: the pump may still deliver FlowRate_kvo_hd, give or take at most Tolerance_Max_const. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "FlowRate_Mode_macro = FlowRate_kvo_hd; FlowRate_output within Tolerance_Max_const of FlowRate_kvo_hd (KVO flow, not zero)";
        attribute :>> subjectDescription = "ON > THERAPY > PAUSED mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.10.1 (REQ 43)"; }
    }
    requirement reqCs44 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-44"; :>> label = "Paused time notification"; }
        doc /* Once the pump has been in PAUSED mode for longer than Max_PAUSED_Duration_const, it shall carry out the 'PAUSED Time' actions of REQ-CS-59. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "time in PAUSED > Max_PAUSED_Duration_const => 'PAUSED Time' actions taken";
        attribute :>> subjectDescription = "ON > THERAPY > PAUSED mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.10.1 (REQ 44)"; }
    }
    requirement reqCs45 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-45"; :>> label = "Paused initiate while inhibited no transition"; }
        doc /* Infusion_initiate_prog shall have no effect on the mode in PAUSED mode while Inhibited_Infusion_macro is TRUE. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Infusion_initiate_prog AND Inhibited_Infusion_macro => mode unchanged";
        attribute :>> subjectDescription = "ON > THERAPY > PAUSED mode";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.10.1 (REQ 45)"; }
    }
    requirement reqCs46 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-46"; :>> label = "Paused resume to basal"; }
        doc /* Infusion_initiate_prog shall resume therapy from PAUSED mode in BASAL mode (ON > THERAPY > ACTIVE > BASAL) if Inhibited_Infusion_macro is FALSE. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Infusion_initiate_prog AND NOT Inhibited_Infusion_macro => mode = ON > THERAPY > ACTIVE > BASAL";
        attribute :>> subjectDescription = "ON > THERAPY > PAUSED mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.10.2 (REQ 46)"; }
    }
    requirement reqCs47 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-47"; :>> label = "Paused inhibit to idle"; }
        doc /* Infusion_inhibit_prog in PAUSED mode shall end therapy: the pump goes to IDLE mode (ON > IDLE) and carries out the 'Infusion Stopped Manually' actions of REQ-CS-59. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Infusion_inhibit_prog => mode = ON > IDLE and 'Infusion Stopped Manually' actions taken";
        attribute :>> subjectDescription = "ON > THERAPY > PAUSED mode transitions";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.10.2 (REQ 47)"; }
    }

    // ═════ §4.2 Data Configuration Requirements ═════════════════
    requirement reqCs48 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-48"; :>> label = "Display saved prescription on config"; }
        doc /* In ON mode, DataConfig_prog (REQ-CS-08) shall bring up the saved prescription and the starting reservoir volume, or the defaults where nothing is saved. The fields appear in the order of sections 3.1.1 and 3.1.3 of the source. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::usability;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Displayed values equal saved values (or defaults) in the interface-specified order.";
        attribute :>> subjectDescription = "Data configuration";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.2 (REQ 48)"; }
    }
    requirement reqCs49 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-49"; :>> label = "Edit values one at a time"; }
        doc /* The clinician shall be able to change the values shown under REQ-CS-48 one by one, in the order in which they appear. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::usability;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Exactly one value is editable at a time, in display order.";
        attribute :>> subjectDescription = "Data configuration";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.2 (REQ 49)"; }
    }
    requirement reqCs50 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-50"; :>> label = "Allow initiate with new values"; }
        doc /* After an edit under REQ-CS-49, Infusion_initiate_prog shall be accepted for the changed set of values. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::usability;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Infusion_initiate_prog is accepted with the modified value set.";
        attribute :>> subjectDescription = "Data configuration";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.2 (REQ 50)"; }
    }
    requirement reqCs51 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-51"; :>> label = "Validate values on initiate"; }
        doc /* On the Infusion_initiate_prog of REQ-CS-50, the pump shall check each value against the condition that its Type Condition field states in sections 3.1.1 and 3.1.3 of the source. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Every entered value satisfies its Type Condition constraints before saving.";
        attribute :>> subjectDescription = "Data configuration";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.2 (REQ 51)"; }
    }
    requirement reqCs52 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-52"; :>> label = "Drug database not reachable"; }
        doc /* If the safe values of the drug database cannot be reached during the check of REQ-CS-51, the pump shall leave the values unsaved and carry out the 'Drug database not reachable' actions of REQ-CS-59. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Database unreachable => values not saved and 'Drug database not reachable' actions taken";
        attribute :>> subjectDescription = "Data configuration";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.2 (REQ 52)"; }
    }
    requirement reqCs53 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-53"; :>> label = "Drug safe value not present"; }
        doc /* If the drug database lacks one of the safe values of section 3.5 of the source during the check of REQ-CS-51, the pump shall skip the check for that field only, carry out the 'Drug safe value not present' actions of REQ-CS-59 and go on with the other checks. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Missing safe value => that field's validation skipped, 'Drug safe value not present' actions taken, validation continues";
        attribute :>> subjectDescription = "Data configuration";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.2 (REQ 53)"; }
    }
    requirement reqCs54 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-54"; :>> label = "Save validated prescription"; }
        doc /* When REQ-CS-51 and REQ-CS-52 raise no notification, the pump shall save the prescription, clear earlier notifications from REQ-CS-51, REQ-CS-52 and REQ-CS-53, and accept a start with the new values under REQ-CS-09. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Validation clean => values saved, prior validation notifications cleared, initiation enabled per REQ 9.";
        attribute :>> subjectDescription = "Data configuration";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.2 (REQ 54)"; }
    }
    requirement reqCs55 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-55"; :>> label = "Reject invalid prescription"; }
        doc /* When REQ-CS-51 or REQ-CS-52 raises a notification, the prescription shall stay unsaved. The clinician can correct the fields under REQ-CS-49, and the steps from REQ-CS-50 on repeat until every check passes as in REQ-CS-54. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Validation notification present => values not saved; edit-and-revalidate loop until clean.";
        attribute :>> subjectDescription = "Data configuration";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.2 (REQ 55)"; }
    }
    requirement reqCs56 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-56"; :>> label = "Remain in mode during config"; }
        doc /* Data configuration shall not disturb running therapy: the pump keeps its mode and the prescription in force until an infusion starts with the new prescription of REQ-CS-54. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Mode and active prescription are unchanged during configuration.";
        attribute :>> subjectDescription = "Data configuration";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.2 (REQ 56)"; }
    }
    requirement reqCs57 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-57"; :>> label = "Config warning notification"; }
        doc /* A configuration attempt that goes on without a break for longer than Config_Warning_Duration_const shall trigger the 'Config Time' actions of REQ-CS-59. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::usability;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "continuous configuration time > Config_Warning_Duration_const => 'Config Time' actions taken";
        attribute :>> subjectDescription = "Data configuration";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.2 (REQ 57)"; }
    }
    requirement reqCs58 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-58"; :>> label = "Max config duration clears"; }
        doc /* A configuration attempt that goes on without a break for longer than Max_Config_Duration_const shall be abandoned: the pump discards the unsaved prescription values and carries out the 'Unsaved Configuration Cleared' actions of REQ-CS-59. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::usability;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "continuous configuration time > Max_Config_Duration_const => unsaved values cleared ('Unsaved Configuration Cleared' is referenced by the source but absent from the REQ 59 table — a documented source inconsistency).";
        attribute :>> subjectDescription = "Data configuration";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.2 (REQ 58)"; }
    }

    // ═════ §4.3 Notification Requirements ═══════════════════════
    requirement reqCs59 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-59"; :>> label = "Notification action table"; }
        doc /* Each notification shall cause exactly the actions that the notification table assigns to it. For each of the 20 notifications, the table gives a priority (High, Med or Low) and says which of these actions apply: Visual, Audio, Inhibit Infusion, Inhibit Square Bolus, Inhibit Patient Bolus and Stop Bolus. Where another requirement conflicts with a notification requirement, the notification requirement wins. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "For every raised notification, the actions equal the NOTIF-01..NOTIF-20 table row: Inhibit Infusion => Inhibited_Infusion_macro = TRUE; Inhibit Square Bolus => Inhibited_Bolus_macro = TRUE; Inhibit Patient Bolus => Inhibited_PatientBolus_macro = TRUE; Stop Bolus => stop all boluses in progress.";
        attribute :>> subjectDescription = "Notification handling (see NOTIF-01..NOTIF-20)";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 (REQ 59)"; }
    }
    requirement reqCs60 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-60"; :>> label = "Highest priority actions first"; }
        doc /* Of several notifications that arise together with different priorities, the one with the highest priority shall decide the actions. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Simultaneous notifications with different priorities => actions of the highest priority notification are taken.";
        attribute :>> subjectDescription = "Notification precedence";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 (REQ 60)"; }
    }
    requirement reqCs61 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-61"; :>> label = "Most restrictive same priority"; }
        doc /* Of several notifications that arise together with equal priority but different actions, the most restrictive one shall decide the actions. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Order of restriction: Inhibit All Infusion > Inhibit Square Bolus > Inhibit Patient Bolus.";
        attribute :>> subjectDescription = "Notification precedence";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 (REQ 61)"; }
    }
    requirement reqCs62 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-62"; :>> label = "Most restrictive tie break"; }
        doc /* Of several notifications that arise together with equal priority and equal actions, the pump shall follow the one that REQ-CS-59 lists with the most restrictive actions. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Tie on priority and actions => REQ 59 restriction ordering breaks the tie.";
        attribute :>> subjectDescription = "Notification precedence";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 (REQ 62)"; }
    }
    requirement reqCs63 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-63"; :>> label = "Escalate to more restrictive"; }
        doc /* A new notification that has a higher priority than the one in effect, or the same priority and stricter actions, shall take over, and the pump shall carry out its actions from REQ-CS-59. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "In-effect notification is superseded by a higher-priority or more restrictive notification.";
        attribute :>> subjectDescription = "Notification precedence";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 (REQ 63)"; }
    }
    requirement reqCs64 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-64"; :>> label = "Low priority listed only"; }
        doc /* A low priority notification that arises while a high priority one is in effect shall join the list of active notifications and have no other effect. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Lower-priority notification is listed but its actions are not taken while a higher-priority notification is in effect.";
        attribute :>> subjectDescription = "Notification precedence";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 (REQ 64)"; }
    }
    requirement reqCs65 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-65"; :>> label = "Cancel notifications one at a time"; }
        doc /* The clinician shall be able to clear active notifications with Notification_cancel_prog, one per command and beginning at the top of the list. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::usability;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Cancellation proceeds one notification at a time from the head of the list.";
        attribute :>> subjectDescription = "Notification cancellation";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 (REQ 65)"; }
    }
    requirement reqCs66 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-66"; :>> label = "Cancel clears restrictions"; }
        doc /* Cancelling a notification with Notification_cancel_prog shall lift its restrictions and end its sound: Inhibited_Infusion_macro, Inhibited_Bolus_macro and Inhibited_PatientBolus_macro all become FALSE. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "After cancel: Inhibited_Infusion_macro = FALSE AND Inhibited_Bolus_macro = FALSE AND Inhibited_PatientBolus_macro = FALSE AND audio cleared for that notification.";
        attribute :>> subjectDescription = "Notification cancellation";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 (REQ 66)"; }
    }
    requirement reqCs67 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-67"; :>> label = "Next notification after cancel"; }
        doc /* After Notification_cancel_prog, the next active notification shall decide the actions. The highest priority comes first and, within one priority, the latest occurrence. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "After cancel, the next active notification (by priority, then recency) becomes the notification in effect.";
        attribute :>> subjectDescription = "Notification cancellation";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3 (REQ 67)"; }
    }

    // ── §4.3.1 Visual notification ──────────────────────────────
    requirement reqCs68 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-68"; :>> label = "Display active notifications ordered"; }
        doc /* Notification_Visual_output shall show every active notification, sorted by priority and then with the latest occurrence first. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::usability;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Notification_Visual_output lists active notifications ordered by priority, then most recent first.";
        attribute :>> subjectDescription = "Visual notification";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3.1 (REQ 68)"; }
    }
    requirement reqCs69 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-69"; :>> label = "Display notification name and time"; }
        doc /* The display shall give the name of each active notification and the time at which it occurred. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::usability;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Every active notification is shown with name and occurrence time.";
        attribute :>> subjectDescription = "Visual notification";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3.1 (REQ 69)"; }
    }
    requirement reqCs70 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-70"; :>> label = "Display simultaneous notifications"; }
        doc /* Notifications that arise together shall all be shown, sorted as REQ-CS-68 states. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::usability;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Simultaneous notifications are all displayed in REQ 68 order.";
        attribute :>> subjectDescription = "Visual notification";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3.1 (REQ 70)"; }
    }
    requirement reqCs71 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-71"; :>> label = "Remove cancelled notification from list"; }
        doc /* A notification cancelled with Notification_cancel_prog shall disappear from the list, and the display shall show those that remain. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::usability;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Cancelled notification disappears from the displayed list; remaining list stays displayed.";
        attribute :>> subjectDescription = "Visual notification";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3.1 (REQ 71)"; }
    }

    // ── §4.3.2 Audio notification ───────────────────────────────
    requirement reqCs72 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-72"; :>> label = "Audible sound per notification"; }
        doc /* Every notification for which REQ-CS-59 requires audio shall sound once at Audio_level_const when it occurs, except while the audio is disabled or silenced. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Audio-flagged notification => one audible sound at Audio_level_const (50 db for 2 seconds per I 8) unless Disable_audio_prog is set.";
        attribute :>> subjectDescription = "Audio notification";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3.2 (REQ 72)"; }
    }
    requirement reqCs73 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-73"; :>> label = "Audio disable silence enable"; }
        doc /* The clinician shall be able to turn the audible alarm off, silence it for a time, and turn it on again from either state. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::usability;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Notification_Audio_output = FALSE if Disable_audio_prog = 'PERM' (disabled) or 'TEMP' (silenced); Notification_Audio_output = TRUE if Disable_audio_prog = FALSE.";
        attribute :>> subjectDescription = "Audio notification";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3.2 (REQ 73)"; }
    }
    requirement reqCs74 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-74"; :>> label = "No audio while disabled"; }
        doc /* While Disable_audio_prog is 'PERM' or 'TEMP', the pump shall stay silent. Sound returns when Disable_audio_prog becomes FALSE. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::usability;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "No audible alarm while Disable_audio_prog is 'PERM' or 'TEMP'.";
        attribute :>> subjectDescription = "Audio notification";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3.2 (REQ 74)"; }
    }
    requirement reqCs75 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-75"; :>> label = "Temp silence auto reenable"; }
        doc /* Temporary silence shall end by itself: Audio_Enable_Duration_const minutes after Disable_audio_prog was set to 'TEMP', the pump sets it back to FALSE. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Temporary silence expires after Audio_Enable_Duration_const (30) minutes.";
        attribute :>> subjectDescription = "Audio notification";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3.2 (REQ 75)"; }
    }
    requirement reqCs76 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-76"; :>> label = "Reannunciate long active notifications"; }
        doc /* A notification with an audio alarm that stays active for longer than Audio_Enable_Duration_const minutes shall sound again as REQ-CS-72 states. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Audio-flagged notification active > Audio_Enable_Duration_const minutes => REQ 72 sound re-produced.";
        attribute :>> subjectDescription = "Audio notification";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.3.2 (REQ 76)"; }
    }

    // ═════ §4.4 Log Requirements ════════════════════════════════
    requirement reqCs77 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-77"; :>> label = "Log while on"; }
        doc /* Throughout ON mode, the pump shall keep a log of all operational data and all errors. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::regulatory;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Operational log and error log are recorded whenever the system is in ON mode.";
        attribute :>> subjectDescription = "Logging";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.4 (REQ 77)"; }
    }
    requirement reqCs78 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-78"; :>> label = "Operational log content"; }
        doc /* In ON mode, the pump shall add an entry to the 'Operational log' at each mode change and every Log_Interval_const minutes. An entry holds: (1) the date as dd/MM/yy; (2) the time as HH:MM:SS GMT; (3) the patient ID; (4) the prescription; (5) the mode in effect; (6) the flow rate at that moment. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::regulatory;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Operational log entries appear every Log_Interval_const (5) minutes and on every mode transition, with all six fields.";
        attribute :>> subjectDescription = "Logging";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.4 (REQ 78)"; }
    }
    requirement reqCs79 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-79"; :>> label = "Infusion complete log content"; }
        doc /* The 'Operational log' entry for a completed infusion (REQ-CS-28) shall hold, on top of the data of REQ-CS-78: (1) the whole volume infused under the prescription; (2) the whole time the prescription spent in ACTIVE mode. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::regulatory;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Infusion-complete log entry includes total volume infused and total ACTIVE-mode duration.";
        attribute :>> subjectDescription = "Logging";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.4 (REQ 79)"; }
    }
    requirement reqCs80 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-80"; :>> label = "Error log content"; }
        doc /* Each notification of REQ-CS-59 shall leave an entry in the error log with: (1) the date as dd/MM/yy; (2) the time as HH:MM:SS GMT; (3) what the notification says; (4) the mode in effect; (5) the volume of drug left. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::regulatory;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Every REQ 59 notification produces an error log entry with all five fields.";
        attribute :>> subjectDescription = "Logging";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.4 (REQ 80)"; }
    }
    requirement reqCs81 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-81"; :>> label = "Notification cancel log content"; }
        doc /* Each cancellation under REQ-CS-66 shall leave an entry in the 'Operational log' with: (1) the date as dd/MM/yy; (2) the time as HH:MM:SS GMT; (3) what the cancelled notification said. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::regulatory;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Every notification cancellation produces an operational log entry with all three fields.";
        attribute :>> subjectDescription = "Logging";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.4 (REQ 81)"; }
    }

    // ═════ §4.5 Security Requirements ═══════════════════════════
    requirement reqCs82 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-82"; :>> label = "Authorized clinicians only"; }
        doc /* Configuration of the pump shall be open to authorized clinicians and to nobody else. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::cybersecurity;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Configuration is rejected for unauthorized users.";
        attribute :>> subjectDescription = "System configuration access";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.5 (REQ 82)"; }
    }

    // ═════ Ch.5 Non-Behavioral Requirements ═════════════════════
    requirement reqCs83 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-83"; :>> label = "Drop resistance"; }
        doc /* The pump shall survive a fall of y m onto a laminate floor unbroken, when gravity is the only force acting on it. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::reliability;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Drop from height y m (value left open by the source) onto laminate floor causes no breakage.";
        attribute :>> subjectDescription = "GPCA enclosure";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §5.1 (REQ 83)"; }
    }
    requirement reqCs84 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-84"; :>> label = "Water resistance"; }
        doc /* The pump shall withstand less than x ml of a non-acidic liquid on any of its sides for up to 2 hours without letting it in. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::reliability;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Exposure to < x ml (value left open by the source) non-acidic liquid for up to 2 hours causes no ingress failure.";
        attribute :>> subjectDescription = "GPCA enclosure";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §5.1 (REQ 84)"; }
    }
    requirement reqCs85 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-85"; :>> label = "Log retention"; }
        doc /* Log entries shall remain available for the latest 30 days in the error log and the latest 15 days in the operational log. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::regulatory;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "error log retention >= Error_Log_Retention (30 days); operational log retention >= Operational_Log_Retention (15 days)";
        attribute :>> subjectDescription = "Logging";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §5.1 (REQ 85)"; }
    }
    requirement reqCs86 : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-CS-86"; :>> label = "Prescription retention"; }
        doc /* The prescription saved last shall remain available for 15 days. */
        attribute :>> sourceKind = RequirementSourceKind::sourceDocument;
        attribute :>> concernKind = ConcernKind::regulatory;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "saved prescription retention >= Prescription_Persist_Duration (15 days)";
        attribute :>> subjectDescription = "Prescription storage";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §5.1 (REQ 86)"; }
    }

    // ═════ MEMO extension requirements (REQ-X) ══════════════════
    // Not present in the CriSys source. These showcase how the MEMO
    // methodology extends a source specification with risk-driven
    // and hardware requirements. sourceKind = extension segregates
    // them from the REQ-CS family.
    requirement reqDrugLibraryLimits : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-X-01"; :>> label = "Prescription within drug library limits"; }
        doc /* When a prescription parameter is entered, the system shall reject values outside drug-library hard limits and shall require explicit confirmation for values outside soft limits. */
        attribute :>> sourceKind = RequirementSourceKind::extension;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Hard-limit violations cannot be saved; soft-limit violations require a distinct confirmation step; both are logged.";
        attribute :>> subjectDescription = "Config";
        attribute :>> actorDescription = "clinician";
        attribute :>> assumptionSummary = "drug library installed and current";
        attribute :>> guaranteeSummary = "no out-of-range prescription can be activated";
        @MemoIdentity { :>> sourceReference = "MEMO extension — hard/soft limit discipline beyond CriSys §4.2 validation (REQ-CS-51..55)"; }
        attribute :>> notation = RequirementNotationKind::ears;
        attribute :>> earsPattern = EarsPatternKind::eventDriven;
        attribute :>> obligation = ObligationKind::shall;
        attribute :>> conditionClause = "When a prescription parameter is entered";
        attribute :>> systemResponse = "reject hard-limit violations and require confirmation of soft-limit violations";
    }
    requirement reqPost : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-X-02"; :>> label = "Power on self test"; }
        doc /* On power-up, the system shall complete a self test of CPU, memory, watchdog, and safety sensors before permitting therapy, and shall remain locked out of therapy if any check fails. */
        attribute :>> sourceKind = RequirementSourceKind::extension;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Failed POST inhibits all infusion modes and raises a High-priority notification.";
        attribute :>> subjectDescription = "System_Monitor and Top_Level_Mode";
        attribute :>> actorDescription = "clinician";
        attribute :>> assumptionSummary = "hardware supports built-in test";
        attribute :>> guaranteeSummary = "no therapy on a device that failed self test";
        @MemoIdentity { :>> sourceReference = "MEMO extension — POST is not specified by the CriSys source"; }
        attribute :>> notation = RequirementNotationKind::ears;
        attribute :>> earsPattern = EarsPatternKind::eventDriven;
        attribute :>> obligation = ObligationKind::shall;
        attribute :>> conditionClause = "On power-up";
        attribute :>> systemResponse = "complete POST before permitting therapy";
    }
    requirement reqPowerLossRetention : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "REQ-X-03"; :>> label = "Prescription retained across power loss"; }
        doc /* If all power is lost, the system shall retain the confirmed prescription and event log, and on power restoration shall resume therapy only after clinician confirmation. */
        attribute :>> sourceKind = RequirementSourceKind::extension;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Stored prescription checksum verifies after power cycle; therapy does not auto-resume. Retention durations remain governed by REQ-CS-85/86.";
        attribute :>> subjectDescription = "Config and Top_Level_Mode";
        attribute :>> actorDescription = "clinician";
        attribute :>> assumptionSummary = "non-volatile storage available";
        attribute :>> guaranteeSummary = "no silent loss or silent resumption of therapy";
        @MemoIdentity { :>> sourceReference = "MEMO extension — power-loss behavior is not specified by the CriSys source"; }
        attribute :>> notation = RequirementNotationKind::ears;
        attribute :>> earsPattern = EarsPatternKind::unwantedBehavior;
        attribute :>> obligation = ObligationKind::shall;
        attribute :>> conditionClause = "If all power is lost";
        attribute :>> systemResponse = "retain prescription and log; resume only after confirmation";
    }
    requirement reqOcclusion : Requirement {
        attribute :>> requirementType = RequirementTypeKind::software;
        @MemoIdentity { :>> providedId = "REQ-X-04"; :>> label = "Occlusion detection and alarm"; }
        doc /* When downstream line pressure exceeds the occlusion threshold, the system shall pause infusion and raise a High-priority notification. */
        attribute :>> sourceKind = RequirementSourceKind::extension;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> safetyClass = SafetyClassKind::C;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Occlusion above threshold pauses infusion within one execution step and annunciates. Complements REQ-CS-17 under-infusion detection with a direct pressure measurement.";
        attribute :>> subjectDescription = "Alarm and Infusion_Manager";
        attribute :>> actorDescription = "patient";
        attribute :>> assumptionSummary = "pressure sensor calibrated";
        attribute :>> guaranteeSummary = "no sustained pumping against a blocked line";
        @MemoIdentity { :>> sourceReference = "MEMO extension — occlusion sensing is not specified by the CriSys source (under-infusion flow rate, REQ-CS-17, is the source-level effect)"; }
    }
    requirement reqDoorOpen : Requirement {
        attribute :>> requirementType = RequirementTypeKind::software;
        @MemoIdentity { :>> providedId = "REQ-X-05"; :>> label = "Door open prevents delivery"; }
        doc /* While the reservoir door is open or unlatched, the system shall not deliver drug and shall raise a Medium-priority notification if therapy was active. */
        attribute :>> sourceKind = RequirementSourceKind::extension;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> safetyClass = SafetyClassKind::C;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Flow command forced to zero whenever door state is open; notification raised on transition during ACTIVE.";
        attribute :>> subjectDescription = "Infusion_Manager";
        attribute :>> actorDescription = "clinician";
        attribute :>> assumptionSummary = "door sensor operational";
        attribute :>> guaranteeSummary = "no delivery with an unsecured fluid path";
        @MemoIdentity { :>> sourceReference = "MEMO extension — door interlock is not specified by the CriSys source"; }
        attribute :>> notation = RequirementNotationKind::ears;
        attribute :>> earsPattern = EarsPatternKind::stateDriven;
        attribute :>> obligation = ObligationKind::shall;
        attribute :>> conditionClause = "While the reservoir door is open";
        attribute :>> systemResponse = "inhibit delivery and notify if therapy was active";
    }
    requirement reqMaxHourlyDose : Requirement {
        attribute :>> requirementType = RequirementTypeKind::software;
        @MemoIdentity { :>> providedId = "REQ-X-06"; :>> label = "Maximum hourly dose enforcement"; }
        doc /* The system shall not deliver more than the prescribed maximum drug volume in any sliding one-hour window, counting basal, patient bolus, and square bolus contributions. */
        attribute :>> sourceKind = RequirementSourceKind::extension;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> safetyClass = SafetyClassKind::C;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Cumulative delivered volume in every one-hour window is at or below the prescribed maximum. Complements the CriSys total-VTBI ceiling (REQ-CS-20, REQ-CS-28).";
        attribute :>> subjectDescription = "Infusion_Manager";
        attribute :>> actorDescription = "patient";
        attribute :>> assumptionSummary = "delivered volume measurable per step";
        attribute :>> guaranteeSummary = "hourly dose ceiling never exceeded";
        @MemoIdentity { :>> sourceReference = "MEMO extension — sliding-window hourly limit is not specified by the CriSys source"; }
    }
    requirement reqEventLogging : Requirement {
        attribute :>> requirementType = RequirementTypeKind::software;
        @MemoIdentity { :>> providedId = "REQ-X-07"; :>> label = "Tamper evident therapy log"; }
        doc /* The system shall record therapy events in a timestamped, tamper-evident event log such that any modification of recorded entries is detectable. */
        attribute :>> sourceKind = RequirementSourceKind::extension;
        attribute :>> concernKind = ConcernKind::regulatory;
        attribute :>> safetyClass = SafetyClassKind::B;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Modification of a stored log entry is detectable. Log content and cadence are governed by REQ-CS-77..81; retention by REQ-CS-85.";
        attribute :>> subjectDescription = "Logging";
        attribute :>> actorDescription = "clinician and auditor";
        attribute :>> assumptionSummary = "real-time clock available";
        attribute :>> guaranteeSummary = "log tampering cannot go unnoticed";
        @MemoIdentity { :>> sourceReference = "MEMO extension — tamper evidence is not specified by the CriSys source (log content: REQ-CS-77..81)"; }
    }
    requirement reqWatchdogSafeState : Requirement {
        attribute :>> requirementType = RequirementTypeKind::software;
        @MemoIdentity { :>> providedId = "REQ-X-08"; :>> label = "Watchdog forces safe state"; }
        doc /* If the software fails to service the hardware watchdog within its timeout, the system shall force pump output to zero flow and raise a continuous audible alarm. */
        attribute :>> sourceKind = RequirementSourceKind::extension;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> safetyClass = SafetyClassKind::C;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Induced CPU hang results in zero flow and alarm within the watchdog timeout.";
        attribute :>> subjectDescription = "System_Monitor and watchdog hardware";
        attribute :>> actorDescription = "clinician";
        attribute :>> assumptionSummary = "watchdog electrically independent of CPU";
        attribute :>> guaranteeSummary = "runaway software cannot keep pumping";
        @MemoIdentity { :>> sourceReference = "MEMO extension — watchdog behavior is not specified by the CriSys source"; }
        attribute :>> notation = RequirementNotationKind::ears;
        attribute :>> earsPattern = EarsPatternKind::unwantedBehavior;
        attribute :>> obligation = ObligationKind::shall;
        attribute :>> conditionClause = "If the watchdog is not serviced within its timeout";
        attribute :>> systemResponse = "force zero flow and continuous alarm";
    }
    requirement reqStuckButton : Requirement {
        attribute :>> requirementType = RequirementTypeKind::software;
        @MemoIdentity { :>> providedId = "REQ-X-09"; :>> label = "Stuck bolus button detection"; }
        doc /* If the patient bolus button remains asserted for more than 60 seconds, the system shall treat the input as failed, ignore it, and raise a Medium-priority notification. */
        attribute :>> sourceKind = RequirementSourceKind::extension;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> safetyClass = SafetyClassKind::C;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Continuous assertion beyond 60 s produces no bolus and raises a notification. Complements REQ-CS-25/26 request-level filtering with an input-failure check.";
        attribute :>> subjectDescription = "Infusion_Manager";
        attribute :>> actorDescription = "patient";
        attribute :>> assumptionSummary = "button sampled every step";
        attribute :>> guaranteeSummary = "a shorted pendant cannot request repeated boluses";
        @MemoIdentity { :>> sourceReference = "MEMO extension — stuck-input detection is not specified by the CriSys source"; }
    }
    requirement reqFlowCrossCheck : Requirement {
        attribute :>> requirementType = RequirementTypeKind::software;
        @MemoIdentity { :>> providedId = "REQ-X-10"; :>> label = "Commanded vs measured flow cross check"; }
        doc /* The system shall compare measured delivered flow against commanded flow using an independent flow sensor, and shall raise a High-priority notification and pause infusion when the deviation exceeds Tolerance_Min_const for more than Max_Duration_OverInfusion_const. */
        attribute :>> sourceKind = RequirementSourceKind::extension;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> safetyClass = SafetyClassKind::C;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Injected flow deviation beyond Tolerance_Min_const (5 %) sustained past Max_Duration_OverInfusion_const pauses therapy and annunciates; detection is independent of motor control.";
        attribute :>> subjectDescription = "Alarm and Infusion_Manager";
        attribute :>> actorDescription = "patient";
        attribute :>> assumptionSummary = "independent flow sensor available";
        attribute :>> guaranteeSummary = "over- and under-infusion detected independently of motor control";
        @MemoIdentity { :>> sourceReference = "MEMO extension — independent cross-check channel beyond CriSys REQ-CS-17/19 tolerance monitoring; thresholds reuse App. A.4 constants"; }
    }
    requirement reqPumpAccuracy : Requirement {
        attribute :>> requirementType = RequirementTypeKind::hardware;
        @MemoIdentity { :>> providedId = "REQ-X-11"; :>> label = "Delivery accuracy"; }
        doc /* The pump mechanism shall deliver programmed volumes with an accuracy of plus or minus Tolerance_Min_const (5 percent) over the full rate range, so that the system-level flow tolerances of REQ-CS-16 are achievable. */
        attribute :>> sourceKind = RequirementSourceKind::extension;
        attribute :>> concernKind = ConcernKind::performance;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Gravimetric bench test across min/nominal/max rates within ±5% (Tolerance_Min_const).";
        attribute :>> subjectDescription = "PumpMotorAssembly";
        attribute :>> actorDescription = "patient";
        attribute :>> assumptionSummary = "approved administration set used";
        attribute :>> guaranteeSummary = "dose accuracy within labeling";
        @MemoIdentity { :>> sourceReference = "MEMO extension — mechanism-level accuracy budget derived from App. A.4 Tolerance_Min_const"; }
        attribute :>> electricalSafetyRelevant = false;
    }
    // --8<-- [start:requirement]
    requirement reqAlarmLoudness : Requirement {
        attribute :>> requirementType = RequirementTypeKind::hardware;
        @MemoIdentity { :>> providedId = "REQ-X-12"; :>> label = "Alarm sound pressure level"; }
        doc /* The audible annunciator shall produce notification tones at the sound level defined by Audio_level_const (50 db for 2 seconds per interface spec I 8), distinguishable by priority. */
        attribute :>> sourceKind = RequirementSourceKind::extension;
        attribute :>> concernKind = ConcernKind::usability;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Calibrated SPL measurement meets Audio_level_const for each priority tone.";
        attribute :>> subjectDescription = "AudibleAlarmAnnunciator";
        // --8<-- [end:requirement]
        attribute :>> actorDescription = "clinician";
        attribute :>> assumptionSummary = "ward ambient noise per IEC 60601-1-8 baseline";
        attribute :>> guaranteeSummary = "alarms audible at the ward station";
        @MemoIdentity { :>> sourceReference = "MEMO extension — hardware annunciator budget realizing CriSys I 8 / Audio_level_const"; }
        attribute :>> electricalSafetyRelevant = false;
    }
    requirement reqBatteryBackup : Requirement {
        attribute :>> requirementType = RequirementTypeKind::hardware;
        @MemoIdentity { :>> providedId = "REQ-X-13"; :>> label = "Battery backup duration"; }
        doc /* The battery shall sustain nominal therapy and alarm annunciation for at least 4 hours after loss of mains power. */
        attribute :>> sourceKind = RequirementSourceKind::extension;
        attribute :>> concernKind = ConcernKind::reliability;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "Discharge test at nominal rate exceeds 4 h with low-battery warning at 30 min remaining.";
        attribute :>> subjectDescription = "BatteryPack";
        attribute :>> actorDescription = "clinician";
        attribute :>> assumptionSummary = "battery within service life";
        attribute :>> guaranteeSummary = "transport and outage continuity";
        @MemoIdentity { :>> sourceReference = "MEMO extension — power backup is not specified by the CriSys source"; }
        attribute :>> electricalSafetyRelevant = true;
    }
    requirement reqFreeFlowPrevention : Requirement {
        attribute :>> requirementType = RequirementTypeKind::hardware;
        @MemoIdentity { :>> providedId = "REQ-X-14"; :>> label = "Mechanical free flow prevention"; }
        doc /* The fluid path shall include a mechanical anti-free-flow valve that blocks gravity flow whenever the administration set is disengaged from the pumping mechanism. */
        attribute :>> sourceKind = RequirementSourceKind::extension;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::approved;
        attribute :>> acceptanceCriteria = "No measurable flow under gravity head with set disengaged and door open.";
        attribute :>> subjectDescription = "AntiFreeFlowValve";
        attribute :>> actorDescription = "patient";
        attribute :>> assumptionSummary = "approved administration set used";
        attribute :>> guaranteeSummary = "free-flow overdose mechanically impossible";
        @MemoIdentity { :>> sourceReference = "MEMO extension — mechanical free-flow protection is not specified by the CriSys source"; }
        attribute :>> electricalSafetyRelevant = false;
    }
}
