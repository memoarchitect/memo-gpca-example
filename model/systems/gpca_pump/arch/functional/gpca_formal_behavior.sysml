package memo_examples_gpca_pump_gpca_formal_behavior {
    private import memo::*;
    private import ScalarValues::*;


    private import memo_examples_gpca_pump_gpca_architecture::*;
    // ═════════════════════════════════════════════════════════════
    // Formal assume/guarantee properties translated 1:1 from the
    // CriSys AADL AGREE annexes (GPCA_SW.aadl composite contract;
    // CITE-002) and the compositional verification package
    // (CITE-003). Alarm responses bound flow to FlowRate_KVO —
    // keep-vein-open — except empty reservoir, where the source
    // guarantees zero flow.
    // ═════════════════════════════════════════════════════════════
    // The GPCA_SW composite contract carries every assumption and guarantee
    // below; the source verifies it compositionally over the 8 subcomponents.
    // Each subcomponent contract carries its own AGREE guarantees, below.
    requirement gpcaSwContract : Contract {
        @MemoIdentity { :>> providedId = "CTR-000"; :>> label = "GPCA SW composite contract"; :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, GPCA_SW.aadl AGREE annex"; }
        subject :>> component = gpcaSoftware;
        assume assumeVtbiHighPositive;
        assume assumeEmptyReservoirPositive;
        assume assumeValidPrescriptionSaved;
        require guaranteeExclusiveMode;
        require guaranteeOffMode;
        require guaranteeInitialStart;
        require guaranteeOffToOn;
        require guaranteeEmptyReservoirNoFlow;
        require guaranteeVtbiKvo;
        require guaranteeAirInLineKvo;
        require guaranteeOcclusionKvo;
        require guaranteeDoorOpenKvo;
        require guaranteeAlarmStopsSameStep;
        require guaranteeLockoutPreventsBolus;
    }
    requirement topLevelContract : Contract {
        @MemoIdentity { :>> providedId = "CTR-001"; :>> label = "Top level mode contract"; :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Top_Level_Mode.aadl AGREE annex"; }
        subject :>> component = gpcaSoftware.tlm;
        require guaranteeTlmSystemStartImpliesSystemOn;
        require guaranteeTlmNotSystemStartImpliesSystemOff;
    }
    requirement infusionManagerContract : Contract {
        @MemoIdentity { :>> providedId = "CTR-002"; :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Infusion_Manager.aadl AGREE annex"; }
        subject :>> component = gpcaSoftware.infusionMgr;
        require guaranteeImModeRange;
        require guaranteeImInitialSystemOnImpliesIdle;
        require guaranteeImSystemOnImpliesIdle;
        require guaranteeImNotSystemOnImpliesMode0;
        require guaranteeImAlarmL4ImpliesFlowRateZero;
        require guaranteeImAlarmL3ImpliesFlowRateKvo;
        require guaranteeImInfusionCancelImpliesFlow0;
    }
    requirement alarmContract : Contract {
        @MemoIdentity { :>> providedId = "CTR-003"; :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Alarm.aadl AGREE annex"; }
        subject :>> component = gpcaSoftware.alarm;
        require guaranteeAlarmAlarmRange;
        require guaranteeAlarmEmptyReservoirImpliesAlarmL4;
        require guaranteeAlarmVolumeInfusedGrtVtbiHiCausesGrtL3Alarm;
        require guaranteeAlarmAirInLineImpliesGrtL3Alarm;
        require guaranteeAlarmOcclusionImpliesGrtL3Alarm;
        require guaranteeAlarmDoorOpenImpliesGrtL3Alarm;
        require guaranteeAlarmAlarmGteL3CausesAudioOutputEqAudioLevel;
        require guaranteeAlarmNoAudioIfAudioDisabled;
    }

    requirement configContract : Contract {
        @MemoIdentity { :>> providedId = "CTR-004"; :>> label = "Config contract"; :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Config.aadl AGREE annex"; }
        subject :>> component = gpcaSoftware.config;
        require guaranteeConfigFlowRateKvoGt0;
    }
    requirement systemStatusContract : Contract {
        @MemoIdentity { :>> providedId = "CTR-005"; :>> label = "System Status contract"; :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, System_Status.aadl AGREE annex"; }
        subject :>> component = gpcaSoftware.systemStatus;
        require guaranteeSysStatEmptyReservoirCondition;
        require guaranteeSysStatModeGrt1ImpliesInTherapy;
    }
    // ── Assumptions (GPCA_SW.aadl) ──────────────────────────────
    requirement assumeVtbiHighPositive : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::assumption;
        @MemoIdentity { :>> providedId = "AP-002"; :>> label = "VTBI high positive"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "assume DB_IN.VTBI_High > 0";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, GPCA_SW.aadl AGREE annex"; }
    }
    requirement assumeEmptyReservoirPositive : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::assumption;
        @MemoIdentity { :>> providedId = "AP-003"; :>> label = "Empty reservoir const positive"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "assume CONST_IN.Empty_Reservoir > 0";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, GPCA_SW.aadl AGREE annex"; }
    }
    requirement assumeValidPrescriptionSaved : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::assumption;
        @MemoIdentity { :>> providedId = "AP-001"; :>> label = "Valid prescription saved before therapy"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "assume a saved prescription is available before infusion initiation";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.3.1 (REQ 7)"; }
    }

    // ── Guarantees (GPCA_SW.aadl AGREE annex, 1:1) ──────────────
    requirement guaranteeExclusiveMode : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-001"; :>> label = "Mode range"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee mode_range: GPCA_SW_OUT.Current_System_Mode in {0, 1, 2, 3, 4, 6, 7, 8} (source enumeration omits 5)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, GPCA_SW.aadl AGREE annex (REQ 1)"; }
    }
    requirement guaranteeOffMode : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-004"; :>> label = "Not start implies mode zero"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee not(OP_CMD_IN.System_Start) => GPCA_SW_OUT.Current_System_Mode = 0";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, GPCA_SW.aadl AGREE annex"; }
    }
    requirement guaranteeInitialStart : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-005"; :>> label = "Initial system start implies mode one"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee sys_initial and OP_CMD_IN.System_Start => GPCA_SW_OUT.Current_System_Mode = 1";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, GPCA_SW.aadl AGREE annex (REQ 4 allocation: TLM System_Start -> System_On; IM System_On -> mode 1)"; }
    }
    requirement guaranteeOffToOn : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-006"; :>> label = "Off to on implies mode one"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee not(sys_initial) and pre(GPCA_SW_OUT.Current_System_Mode) = 0 and OP_CMD_IN.System_Start => GPCA_SW_OUT.Current_System_Mode = 1";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, GPCA_SW.aadl AGREE annex (REQ 4)"; }
    }
    requirement guaranteeEmptyReservoirNoFlow : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-007"; :>> label = "Empty reservoir implies no flow"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee (OP_CMD_IN.System_Start and pre(Current_System_Mode) > 1 and GPCA_SW_OUT.Reservoir_Volume < CONST_IN.Empty_Reservoir) => GPCA_SW_OUT.Commanded_Flow_Rate = 0";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, GPCA_SW.aadl AGREE annex (REQ 59 'Empty Reservoir')"; }
    }
    requirement guaranteeVtbiKvo : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-008"; :>> label = "Over VTBI implies flow at most KVO"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee (OP_CMD_IN.System_Start and pre(Current_System_Mode) > 1 and GPCA_SW_OUT.Volume_Infused > DB_IN.VTBI_High) => GPCA_SW_OUT.Commanded_Flow_Rate <= GPCA_SW_OUT.Flow_Rate_KVO";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, GPCA_SW.aadl AGREE annex (over-infusion => keep-vein-open, not zero)"; }
    }
    requirement guaranteeAirInLineKvo : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-009"; :>> label = "Air in line implies flow at most KVO"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee (OP_CMD_IN.System_Start and SENSOR_IN.Air_In_Line) => GPCA_SW_OUT.Commanded_Flow_Rate <= GPCA_SW_OUT.Flow_Rate_KVO";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, GPCA_SW.aadl AGREE annex (REQ 21 'Air embolism')"; }
    }
    requirement guaranteeOcclusionKvo : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-010"; :>> label = "Occlusion implies flow at most KVO"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee (OP_CMD_IN.System_Start and SENSOR_IN.Occlusion) => GPCA_SW_OUT.Commanded_Flow_Rate <= GPCA_SW_OUT.Flow_Rate_KVO";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, GPCA_SW.aadl AGREE annex"; }
    }
    requirement guaranteeDoorOpenKvo : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-011"; :>> label = "Door open implies flow at most KVO"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee (OP_CMD_IN.System_Start and SENSOR_IN.Door_Open) => GPCA_SW_OUT.Commanded_Flow_Rate <= GPCA_SW_OUT.Flow_Rate_KVO";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, GPCA_SW.aadl AGREE annex"; }
    }
    requirement guaranteeAlarmStopsSameStep : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-003"; :>> label = "Same step alarm KVO guarantee"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee an infusion-inhibiting notification in a step implies Commanded_Flow_Rate <= Flow_Rate_KVO in the same step (ALARM_OUT -> IM.ALARM_IN is an immediate connection)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, GPCA_SW.aadl (ALARM_to_IM immediate) with the flow <= KVO guarantees above"; }
    }
    requirement guaranteeLockoutPreventsBolus : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-002"; :>> label = "Lockout guarantee"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee a BolusRequest_prog inside the LockOutPeriod_pbolus_prog window is ignored and no PATIENT BOLUS is initiated";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.6.1 (REQ 25.3, REQ 26)"; }
    }

    // ── Temporal properties over the mode machine ───────────────
    requirement temporalNoInvalidTransition : BehaviorProperty {
        @MemoIdentity { :>> providedId = "BP-010"; :>> label = "No invalid transition"; }
        attribute :>> propertyKind = BehaviorPropertyKind::temporalProperty;
        attribute :>> languageKind = PropertyLanguageKind::ltlLike;
        attribute :>> formalExpression = "G(mode transitions follow only the edges of the Fig 4.1 hierarchy as constrained by REQ 4-5, 12-13, 19-23, 28-39, 46-47)";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1 Fig 4.1"; }
    }
    requirement temporalPauseOnCriticalAlarm : BehaviorProperty {
        @MemoIdentity { :>> providedId = "BP-011"; :>> label = "Pause at KVO on inhibiting notification"; }
        attribute :>> propertyKind = BehaviorPropertyKind::safetyProperty;
        attribute :>> languageKind = PropertyLanguageKind::ltlLike;
        attribute :>> formalExpression = "G(infusion_inhibiting_notification -> X (mode = PAUSED and Commanded_Flow_Rate <= Flow_Rate_KVO))";
        @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.5.2 (REQ 19-23) and §4.1.10.1 (REQ 43)"; }
    }

    // ── Subcomponent guarantees (each subsystem's AGREE annex, 1:1) ──
    requirement guaranteeTlmSystemStartImpliesSystemOn : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-101"; :>> label = "Top_Level_Mode system start implies system on"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee system_start_implies_system_on: (OP_CMD_IN.System_Start ) => (TLM_MODE_OUT.System_On)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Top_Level_Mode.aadl AGREE annex"; }
    }
    requirement guaranteeTlmNotSystemStartImpliesSystemOff : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-102"; :>> label = "Top_Level_Mode not system start implies system off"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee not_system_start_implies_system_off: not(OP_CMD_IN.System_Start ) => not(TLM_MODE_OUT.System_On)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Top_Level_Mode.aadl AGREE annex"; }
    }
    requirement guaranteeAlarmAlarmRange : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-103"; :>> label = "Alarm alarm range"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee alarm_range: (ALARM_OUT.Highest_Level_Alarm = 1) or (ALARM_OUT.Highest_Level_Alarm = 2) or (ALARM_OUT.Highest_Level_Alarm = 3) or (ALARM_OUT.Highest_Level_Alarm = 4)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Alarm.aadl AGREE annex"; }
    }
    requirement guaranteeAlarmEmptyReservoirImpliesAlarmL4 : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-104"; :>> label = "Alarm empty reservoir implies alarm L4"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee empty_reservoir_implies_alarm_L4: ((TLM_MODE_IN.System_On and (SYS_STAT_IN.In_Therapy) and (SYS_STAT_IN.Reservoir_Empty) ) => (ALARM_OUT.Highest_Level_Alarm = 4) )";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Alarm.aadl AGREE annex"; }
    }
    requirement guaranteeAlarmVolumeInfusedGrtVtbiHiCausesGrtL3Alarm : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-105"; :>> label = "Alarm volume infused grt VTBI Hi causes grt L3 alarm"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee volume_infused_grt_VTBI_Hi_causes_grt_L3_alarm: ((TLM_MODE_IN.System_On and (SYS_STAT_IN.In_Therapy) and (SYS_STAT_IN.Volume_Infused > DB_IN.VTBI_High ) ) => (ALARM_OUT.Highest_Level_Alarm >= 3) )";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Alarm.aadl AGREE annex"; }
    }
    requirement guaranteeAlarmAirInLineImpliesGrtL3Alarm : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-106"; :>> label = "Alarm air in line implies grt L3 alarm"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee air_in_line_implies_grt_L3_alarm: ((TLM_MODE_IN.System_On and (SENSOR_IN.Air_In_Line)) => (ALARM_OUT.Highest_Level_Alarm >= 3))";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Alarm.aadl AGREE annex"; }
    }
    requirement guaranteeAlarmOcclusionImpliesGrtL3Alarm : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-107"; :>> label = "Alarm occlusion implies grt L3 alarm"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee occlusion_implies_grt_L3_alarm: ((TLM_MODE_IN.System_On and (SENSOR_IN.Occlusion)) => (ALARM_OUT.Highest_Level_Alarm >= 3))";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Alarm.aadl AGREE annex"; }
    }
    requirement guaranteeAlarmDoorOpenImpliesGrtL3Alarm : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-108"; :>> label = "Alarm door open implies grt L3 alarm"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee door_open_implies_grt_L3_alarm: ((TLM_MODE_IN.System_On and (SENSOR_IN.Door_Open)) => (ALARM_OUT.Highest_Level_Alarm >= 3))";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Alarm.aadl AGREE annex"; }
    }
    requirement guaranteeAlarmAlarmGteL3CausesAudioOutputEqAudioLevel : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-109"; :>> label = "Alarm alarm gte L3 causes audio output EQ audio level"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee alarm_gte_L3_causes_audio_output_EQ_audio_level: ((TLM_MODE_IN.System_On and (ALARM_OUT.Highest_Level_Alarm >= 3) and (OP_CMD_IN.Disable_Audio = 0)) => (ALARM_OUT.Audio_Notification_Command = CONST_IN.Audio_Level) and (ALARM_OUT.Is_Audio_Disabled = 0) )";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Alarm.aadl AGREE annex"; }
    }
    requirement guaranteeAlarmNoAudioIfAudioDisabled : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-110"; :>> label = "Alarm no audio if audio disabled"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee no_audio_if_audio_disabled: ((TLM_MODE_IN.System_On and (OP_CMD_IN.Disable_Audio > 0)) => (ALARM_OUT.Audio_Notification_Command = 0) and (ALARM_OUT.Is_Audio_Disabled = OP_CMD_IN.Disable_Audio) )";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Alarm.aadl AGREE annex"; }
    }
    requirement guaranteeImModeRange : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-111"; :>> label = "Infusion_Manager mode range"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee mode_range: (IM_OUT.Current_System_Mode = 0) or (IM_OUT.Current_System_Mode = 1) or (IM_OUT.Current_System_Mode = 2) or (IM_OUT.Current_System_Mode = 3) or (IM_OUT.Current_System_Mode = 4) or (IM_OUT.Current_System_Mode = 6) or (IM_OUT.Current_System_Mode = 7) or (IM_OUT.Current_System_Mode = 8)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Infusion_Manager.aadl AGREE annex"; }
    }
    requirement guaranteeImInitialSystemOnImpliesIdle : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-112"; :>> label = "Infusion_Manager initial system on implies idle"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee initial_system_on_implies_idle: IM_initial and TLM_MODE_IN.System_On => (IM_OUT.Current_System_Mode = 1)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Infusion_Manager.aadl AGREE annex"; }
    }
    requirement guaranteeImSystemOnImpliesIdle : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-113"; :>> label = "Infusion_Manager system on implies idle"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee system_on_implies_idle: not(IM_initial) and (pre(IM_OUT.Current_System_Mode) = 0) and (TLM_MODE_IN.System_On) => (IM_OUT.Current_System_Mode = 1 and IM_OUT.Commanded_Flow_Rate = 0)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Infusion_Manager.aadl AGREE annex"; }
    }
    requirement guaranteeImNotSystemOnImpliesMode0 : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-114"; :>> label = "Infusion_Manager not system on implies mode 0"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee not_system_on_implies_mode_0: not(TLM_MODE_IN.System_On) => (IM_OUT.Current_System_Mode = 0)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Infusion_Manager.aadl AGREE annex"; }
    }
    requirement guaranteeImAlarmL4ImpliesFlowRateZero : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-115"; :>> label = "Infusion_Manager alarm L4 implies flow rate zero"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee alarm_L4_implies_flow_rate_zero: (((TLM_MODE_IN.System_On) and (ALARM_IN.Highest_Level_Alarm = 4)) => (IM_OUT.Commanded_Flow_Rate = 0))";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Infusion_Manager.aadl AGREE annex"; }
    }
    requirement guaranteeImAlarmL3ImpliesFlowRateKvo : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-116"; :>> label = "Infusion_Manager alarm L3 implies flow rate kvo"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee alarm_L3_implies_flow_rate_kvo: (((TLM_MODE_IN.System_On) and (ALARM_IN.Highest_Level_Alarm = 3)) => (IM_OUT.Commanded_Flow_Rate = CONFIG_IN.Flow_Rate_KVO))";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Infusion_Manager.aadl AGREE annex"; }
    }
    requirement guaranteeImInfusionCancelImpliesFlow0 : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-117"; :>> label = "Infusion_Manager infusion cancel implies flow 0"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee infusion_cancel_implies_flow_0: true -> (TLM_MODE_IN.System_On and OP_CMD_IN.Infusion_Cancel ) => (IM_OUT.Commanded_Flow_Rate = 0)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Infusion_Manager.aadl AGREE annex"; }
    }
    requirement guaranteeConfigFlowRateKvoGt0 : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-118"; :>> label = "Config flow rate kvo gt 0"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee flow_rate_kvo_gt_0: (TLM_MODE_IN.System_On => (CONFIG_OUT.Flow_Rate_KVO > 0))";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, Config.aadl AGREE annex"; }
    }
    requirement guaranteeSysStatEmptyReservoirCondition : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-119"; :>> label = "System_Status empty reservoir condition"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee empty_reservoir_condition: ((TLM_MODE_IN.System_On and (SYS_STAT_OUT.Reservoir_Volume < CONST_IN.Empty_Reservoir) ) => SYS_STAT_OUT.Reservoir_Empty)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, System_Status.aadl AGREE annex"; }
    }
    requirement guaranteeSysStatModeGrt1ImpliesInTherapy : BehaviorProperty {
        attribute :>> propertyKind = BehaviorPropertyKind::guarantee;
        @MemoIdentity { :>> providedId = "GP-120"; :>> label = "System_Status mode grt 1 implies In Therapy"; }
        attribute :>> languageKind = PropertyLanguageKind::agreeLike;
        attribute :>> formalExpression = "guarantee mode_grt_1_implies_In_Therapy: ((TLM_MODE_IN.System_On and (IM_IN.Current_System_Mode > 1)) => SYS_STAT_OUT.In_Therapy)";
        @MemoIdentity { :>> sourceReference = "CITE-002: CriSys GPCA AADL v2.0, System_Status.aadl AGREE annex"; }
    }
}
