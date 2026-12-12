FUNCTION_BLOCK User_RisingEdge
VAR_INPUT
    clk : BOOL;
END_VAR
VAR_OUTPUT
    q : BOOL;
END_VAR
VAR
    v_prev : BOOL;
END_VAR
    q := clk AND NOT v_prev;
    v_prev := clk;
END_FUNCTION_BLOCK

FUNCTION_BLOCK DUT
VAR_INPUT
    SafetyOK : BOOL;
    AutoMode : BOOL;
    StartCmd : BOOL;
    StopCmd : BOOL;
    ResetCmd : BOOL;
    CycleAck : BOOL;
    WorkpiecePresent : BOOL;
    CycleMs : DINT;
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    LinerLocated : BOOL;
    MaterialQualified : BOOL;
    PreSkiveQualified : BOOL;
    ToolSettingQualified : BOOL;
    ExitClear : BOOL;
    LubricantQualified : BOOL;
    FilterQualified : BOOL;
    GuardLocked : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    PumpReady : BOOL;
    PumpAlarm : BOOL;
    SpindleAtSpeed : BOOL;
    SpindleStopped : BOOL;
    RotationForward : BOOL;
    HeadExpanded : BOOL;
    HeadCollapsed : BOOL;
    HeadHome : BOOL;
    AxisStopped : BOOL;
    UnitReady : BOOL;
    UnitBusy : BOOL;
    UnitDone : BOOL;
    UnitAlarm : BOOL;
    RecordComplete : BOOL;
    RecordAccepted : BOOL;
    FullBoreCovered : BOOL;
    CollapseConfirmed : BOOL;
    HandlingPermission : BOOL;
    PreBoreMinMm : REAL;
    PreBoreMaxMm : REAL;
    HeadDiameterMm : REAL;
    AxialPositionMm : REAL;
    RollingLoadKN : REAL;
    SpindleRpm : REAL;
    LubricantLpm : REAL;
    RecordMinRpm : REAL;
    RecordMaxRpm : REAL;
    RecordMinFeed : REAL;
    RecordMaxFeed : REAL;
    RecordPeakLoadKN : REAL;
    RecordLengthMm : REAL;
    PassCount : DINT;
    ResultRecipe : DINT;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    ClampCloseCmd : BOOL;
    ClampOpenCmd : BOOL;
    LubricantCmd : BOOL;
    SpindleRunPermit : BOOL;
    HeadExpandCmd : BOOL;
    HeadCollapseCmd : BOOL;
    ForwardFeedPermit : BOOL;
    ReturnPermit : BOOL;
    AxisStopRequest : BOOL;
    UnitExecute : BOOL;
    UnitAck : BOOL;
    UnitAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    UnloadPermit : BOOL;
    RequestedRecipe : DINT;
END_VAR
VAR
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_faultTriggered : BOOL;
    v_faultCode : DINT;
    v_Retained : BOOL;
    v_LiquidSeen : BOOL;
    v_RotationSeen : BOOL;
    v_ExpandedSeen : BOOL;
    v_Started : BOOL;
    v_Traversed : BOOL;
    v_CollapsedSeen : BOOL;
    v_Returned : BOOL;
    v_StoppedSeen : BOOL;
    v_RecordSeen : BOOL;
    v_ProcessGood : BOOL;
    v_RecordCleared : BOOL;
    v_DrySeen : BOOL;
    v_RejectLatched : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_resetGuard := SafetyOK AND DriveReady AND NOT DriveAlarm AND PumpReady AND NOT PumpAlarm AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND HeadHome AND AxisStopped AND AxialPositionMm <= 0.01 AND HeadCollapsed AND NOT HeadExpanded AND HeadDiameterMm <= 49.8 AND RollingLoadKN <= 0.2 AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRpm <= 1.0 AND LubricantLpm <= 0.01 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND (PreBoreMinMm = PreBoreMinMm AND PreBoreMinMm <= 3.4028234663852886e38 AND PreBoreMinMm >= -3.4028234663852886e38) AND (PreBoreMaxMm = PreBoreMaxMm AND PreBoreMaxMm <= 3.4028234663852886e38 AND PreBoreMaxMm >= -3.4028234663852886e38) AND (HeadDiameterMm = HeadDiameterMm AND HeadDiameterMm <= 3.4028234663852886e38 AND HeadDiameterMm >= -3.4028234663852886e38) AND (AxialPositionMm = AxialPositionMm AND AxialPositionMm <= 3.4028234663852886e38 AND AxialPositionMm >= -3.4028234663852886e38) AND (RollingLoadKN = RollingLoadKN AND RollingLoadKN <= 3.4028234663852886e38 AND RollingLoadKN >= -3.4028234663852886e38) AND (SpindleRpm = SpindleRpm AND SpindleRpm <= 3.4028234663852886e38 AND SpindleRpm >= -3.4028234663852886e38) AND (LubricantLpm = LubricantLpm AND LubricantLpm <= 3.4028234663852886e38 AND LubricantLpm >= -3.4028234663852886e38) AND (RecordMinRpm = RecordMinRpm AND RecordMinRpm <= 3.4028234663852886e38 AND RecordMinRpm >= -3.4028234663852886e38) AND (RecordMaxRpm = RecordMaxRpm AND RecordMaxRpm <= 3.4028234663852886e38 AND RecordMaxRpm >= -3.4028234663852886e38) AND (RecordMinFeed = RecordMinFeed AND RecordMinFeed <= 3.4028234663852886e38 AND RecordMinFeed >= -3.4028234663852886e38) AND (RecordMaxFeed = RecordMaxFeed AND RecordMaxFeed <= 3.4028234663852886e38 AND RecordMaxFeed >= -3.4028234663852886e38) AND (RecordPeakLoadKN = RecordPeakLoadKN AND RecordPeakLoadKN <= 3.4028234663852886e38 AND RecordPeakLoadKN >= -3.4028234663852886e38) AND (RecordLengthMm = RecordLengthMm AND RecordLengthMm <= 3.4028234663852886e38 AND RecordLengthMm >= -3.4028234663852886e38);

    v_faultTriggered := FALSE;
    v_faultCode := 0;

    IF v_state = 999 THEN
        IF ResetCmd AND v_resetGuard THEN
            v_Retained := FALSE;
            v_LiquidSeen := FALSE;
            v_RotationSeen := FALSE;
            v_ExpandedSeen := FALSE;
            v_Started := FALSE;
            v_Traversed := FALSE;
            v_CollapsedSeen := FALSE;
            v_Returned := FALSE;
            v_StoppedSeen := FALSE;
            v_RecordSeen := FALSE;
            v_ProcessGood := FALSE;
            v_RecordCleared := FALSE;
            v_DrySeen := FALSE;
            v_RejectLatched := FALSE;
            v_state := 0;
            v_error := 0;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_faultCode := 1;
            v_faultTriggered := TRUE;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultCode := 2;
            v_faultTriggered := TRUE;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultCode := 3;
            v_faultTriggered := TRUE;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_faultCode := 4;
            v_faultTriggered := TRUE;
        ELSIF NOT (PreBoreMinMm = PreBoreMinMm AND PreBoreMinMm <= 3.4028234663852886e38 AND PreBoreMinMm >= -3.4028234663852886e38) THEN
            v_faultCode := 900;
            v_faultTriggered := TRUE;
        ELSIF NOT (PreBoreMaxMm = PreBoreMaxMm AND PreBoreMaxMm <= 3.4028234663852886e38 AND PreBoreMaxMm >= -3.4028234663852886e38) THEN
            v_faultCode := 901;
            v_faultTriggered := TRUE;
        ELSIF NOT (HeadDiameterMm = HeadDiameterMm AND HeadDiameterMm <= 3.4028234663852886e38 AND HeadDiameterMm >= -3.4028234663852886e38) THEN
            v_faultCode := 902;
            v_faultTriggered := TRUE;
        ELSIF NOT (AxialPositionMm = AxialPositionMm AND AxialPositionMm <= 3.4028234663852886e38 AND AxialPositionMm >= -3.4028234663852886e38) THEN
            v_faultCode := 903;
            v_faultTriggered := TRUE;
        ELSIF NOT (RollingLoadKN = RollingLoadKN AND RollingLoadKN <= 3.4028234663852886e38 AND RollingLoadKN >= -3.4028234663852886e38) THEN
            v_faultCode := 904;
            v_faultTriggered := TRUE;
        ELSIF NOT (SpindleRpm = SpindleRpm AND SpindleRpm <= 3.4028234663852886e38 AND SpindleRpm >= -3.4028234663852886e38) THEN
            v_faultCode := 905;
            v_faultTriggered := TRUE;
        ELSIF NOT (LubricantLpm = LubricantLpm AND LubricantLpm <= 3.4028234663852886e38 AND LubricantLpm >= -3.4028234663852886e38) THEN
            v_faultCode := 906;
            v_faultTriggered := TRUE;
        ELSIF NOT (RecordMinRpm = RecordMinRpm AND RecordMinRpm <= 3.4028234663852886e38 AND RecordMinRpm >= -3.4028234663852886e38) THEN
            v_faultCode := 907;
            v_faultTriggered := TRUE;
        ELSIF NOT (RecordMaxRpm = RecordMaxRpm AND RecordMaxRpm <= 3.4028234663852886e38 AND RecordMaxRpm >= -3.4028234663852886e38) THEN
            v_faultCode := 908;
            v_faultTriggered := TRUE;
        ELSIF NOT (RecordMinFeed = RecordMinFeed AND RecordMinFeed <= 3.4028234663852886e38 AND RecordMinFeed >= -3.4028234663852886e38) THEN
            v_faultCode := 909;
            v_faultTriggered := TRUE;
        ELSIF NOT (RecordMaxFeed = RecordMaxFeed AND RecordMaxFeed <= 3.4028234663852886e38 AND RecordMaxFeed >= -3.4028234663852886e38) THEN
            v_faultCode := 910;
            v_faultTriggered := TRUE;
        ELSIF NOT (RecordPeakLoadKN = RecordPeakLoadKN AND RecordPeakLoadKN <= 3.4028234663852886e38 AND RecordPeakLoadKN >= -3.4028234663852886e38) THEN
            v_faultCode := 911;
            v_faultTriggered := TRUE;
        ELSIF NOT (RecordLengthMm = RecordLengthMm AND RecordLengthMm <= 3.4028234663852886e38 AND RecordLengthMm >= -3.4028234663852886e38) THEN
            v_faultCode := 912;
            v_faultTriggered := TRUE;
        ELSIF (NOT DriveReady) OR DriveAlarm OR (NOT PumpReady) OR PumpAlarm OR UnitAlarm THEN
            v_faultCode := 5;
            v_faultTriggered := TRUE;
        ELSIF (ClampOpen AND ClampClosed) OR (HeadExpanded AND HeadCollapsed) OR (SpindleAtSpeed AND SpindleStopped) OR (UnitBusy AND UnitDone) THEN
            v_faultCode := 6;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 23) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND (NOT WorkpiecePresent OR NOT (LinerLocated AND MaterialQualified AND PreSkiveQualified AND ToolSettingQualified AND ExitClear AND LubricantQualified AND FilterQualified AND GuardLocked)) THEN
            v_faultCode := 7;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 23) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
            v_faultCode := 8;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 20) OR (v_state = 23) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (LubricantLpm >= 1.0 AND LubricantLpm <= 2.0) THEN
            v_faultCode := 9;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 23) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40)) AND NOT (SpindleAtSpeed AND NOT SpindleStopped AND RotationForward AND SpindleRpm >= 180.0 AND SpindleRpm <= 220.0) THEN
            v_faultCode := 10;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 25) OR (v_state = 30)) AND NOT (HeadExpanded AND NOT HeadCollapsed AND HeadDiameterMm >= 50.0 AND HeadDiameterMm <= 50.02) THEN
            v_faultCode := 11;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT (HeadCollapsed AND NOT HeadExpanded AND HeadDiameterMm <= 49.8 AND RollingLoadKN <= 0.2) THEN
            v_faultCode := 12;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 23) OR (v_state = 25) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT (HeadHome AND AxisStopped AND AxialPositionMm <= 0.01) THEN
            v_faultCode := 13;
            v_faultTriggered := TRUE;
        ELSIF (v_state = 35) AND NOT (AxisStopped AND NOT HeadHome AND AxialPositionMm >= 40.0 AND AxialPositionMm <= 40.5) THEN
            v_faultCode := 14;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 23) OR (v_state = 25)) AND UnitDone THEN
            v_faultCode := 15;
            v_faultTriggered := TRUE;
        ELSIF (v_state = 30) AND NOT (UnitBusy OR UnitDone) THEN
            v_faultCode := 16;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND (NOT UnitDone OR UnitBusy) THEN
            v_faultCode := 17;
            v_faultTriggered := TRUE;
        ELSIF (v_state = 50) AND (NOT RecordComplete OR NOT FullBoreCovered OR NOT CollapseConfirmed OR PassCount <> 1 OR ResultRecipe <> 101) THEN
            v_faultCode := 18;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT (SpindleStopped AND NOT SpindleAtSpeed AND SpindleRpm <= 1.0) THEN
            v_faultCode := 19;
            v_faultTriggered := TRUE;
        ELSIF (RollingLoadKN > 3.0) OR (AxialPositionMm > 41.0) OR (HeadDiameterMm > 50.05) THEN
            v_faultCode := 20;
            v_faultTriggered := TRUE;
        ELSIF (PreBoreMinMm < 0.0) OR (PreBoreMaxMm > 100.0) OR (PreBoreMinMm > PreBoreMaxMm) OR (HeadDiameterMm < 0.0) OR (AxialPositionMm < 0.0) OR (RollingLoadKN < 0.0) OR (SpindleRpm < 0.0) OR (SpindleRpm > 500.0) OR (LubricantLpm < 0.0) OR (LubricantLpm > 10.0) OR (RecordMinRpm < 0.0) OR (RecordMaxRpm > 500.0) OR (RecordMinRpm > RecordMaxRpm) OR (RecordMinFeed < 0.0) OR (RecordMaxFeed > 1.0) OR (RecordMinFeed > RecordMaxFeed) OR (RecordPeakLoadKN < 0.0) OR (RecordPeakLoadKN > 10.0) OR (RecordLengthMm < 0.0) OR (RecordLengthMm > 200.0) OR (PassCount < 0) OR (PassCount > 10) THEN
            v_faultCode := 21;
            v_faultTriggered := TRUE;
        END_IF;

        IF v_faultTriggered THEN
            v_state := 999;
            v_error := v_faultCode;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND LinerLocated AND MaterialQualified AND PreSkiveQualified AND ToolSettingQualified AND ExitClear AND LubricantQualified AND FilterQualified AND GuardLocked AND PreBoreMinMm >= 49.96 AND PreBoreMaxMm <= 49.98 AND PreBoreMinMm <= PreBoreMaxMm AND ClampOpen AND NOT ClampClosed AND HeadHome AND AxisStopped AND AxialPositionMm <= 0.01 AND HeadCollapsed AND NOT HeadExpanded AND HeadDiameterMm <= 49.8 AND RollingLoadKN <= 0.2 AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRpm <= 1.0 AND LubricantLpm <= 0.01 AND UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_state := 10;
                        v_Retained := FALSE;
                        v_LiquidSeen := FALSE;
                        v_RotationSeen := FALSE;
                        v_ExpandedSeen := FALSE;
                        v_Started := FALSE;
                        v_Traversed := FALSE;
                        v_CollapsedSeen := FALSE;
                        v_Returned := FALSE;
                        v_StoppedSeen := FALSE;
                        v_RecordSeen := FALSE;
                        v_ProcessGood := FALSE;
                        v_RecordCleared := FALSE;
                        v_DrySeen := FALSE;
                        v_RejectLatched := FALSE;
                    END_IF;
                10:
                    IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                        v_state := 15;
                        v_Retained := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                15:
                    IF LubricantLpm >= 1.0 AND LubricantLpm <= 2.0 THEN
                        v_state := 20;
                        v_LiquidSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 115;
                    END_IF;
                20:
                    IF SpindleAtSpeed AND NOT SpindleStopped AND RotationForward AND SpindleRpm >= 180.0 AND SpindleRpm <= 220.0 THEN
                        v_state := 23;
                        v_RotationSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                23:
                    IF HeadExpanded AND NOT HeadCollapsed AND HeadDiameterMm >= 50.0 AND HeadDiameterMm <= 50.02 THEN
                        v_state := 25;
                        v_ExpandedSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 123;
                    END_IF;
                25:
                    IF UnitBusy THEN
                        v_state := 30;
                        v_Started := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 125;
                    END_IF;
                30:
                    IF UnitDone AND NOT UnitBusy AND AxisStopped AND NOT HeadHome AND AxialPositionMm >= 40.0 AND AxialPositionMm <= 40.5 THEN
                        v_state := 35;
                        v_Traversed := TRUE;
                    ELSIF v_elapsedMs >= 150000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                35:
                    IF HeadCollapsed AND NOT HeadExpanded AND HeadDiameterMm <= 49.8 AND RollingLoadKN <= 0.2 THEN
                        v_state := 40;
                        v_CollapsedSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 135;
                    END_IF;
                40:
                    IF HeadHome AND AxisStopped AND AxialPositionMm <= 0.01 THEN
                        v_state := 45;
                        v_Returned := TRUE;
                    ELSIF v_elapsedMs >= 20000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                45:
                    IF SpindleStopped AND NOT SpindleAtSpeed AND SpindleRpm <= 1.0 THEN
                        v_state := 50;
                        v_StoppedSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 145;
                    END_IF;
                50:
                    IF RecordAccepted AND RecordMinRpm >= 180.0 AND RecordMaxRpm <= 220.0 AND RecordMinFeed >= 0.1 AND RecordMaxFeed <= 0.2 AND RecordPeakLoadKN >= 1.0 AND RecordPeakLoadKN <= 2.0 AND RecordLengthMm >= 30.0 AND RecordLengthMm <= 30.5 THEN
                        v_state := 55;
                        v_RecordSeen := TRUE;
                        v_ProcessGood := TRUE;
                    ELSIF TRUE THEN
                        v_state := 55;
                        v_RecordSeen := TRUE;
                        v_RejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                55:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_state := 60;
                        v_RecordCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 155;
                    END_IF;
                60:
                    IF LubricantLpm <= 0.01 THEN
                        v_state := 65;
                        v_DrySeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                65:
                    IF ClampOpen AND NOT ClampClosed AND v_RejectLatched THEN
                        v_state := 91;
                        v_Retained := FALSE;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_ProcessGood AND NOT v_RejectLatched THEN
                        v_state := 90;
                        v_Retained := FALSE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 165;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_state := 0;
                    END_IF;
                91:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_state := 0;
                    END_IF;
            END_CASE;
        END_IF;
    END_IF;

    IF v_state <> v_oldState THEN
        v_elapsedMs := 0;
        IF v_state = 90 THEN
            v_goodCount := v_goodCount + 1;
        END_IF;
        IF v_state = 91 THEN
            v_rejectCount := v_rejectCount + 1;
        END_IF;
    END_IF;

    StateCode := v_state;
    Busy := ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999));
    CycleDone := ((v_state = 90) OR (v_state = 91));
    Fault := (v_state = 999);
    FaultCode := v_error;
    GoodCount := v_goodCount;
    RejectCount := v_rejectCount;
    ClampCloseCmd := ((v_state = 15) OR (v_state = 20) OR (v_state = 23) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 10)) OR ((v_state = 999) AND v_Retained AND NOT ClampOpen);
    ClampOpenCmd := (v_state = 65) AND HeadHome AND AxisStopped AND AxialPositionMm <= 0.01 AND HeadCollapsed AND NOT HeadExpanded AND HeadDiameterMm <= 49.8 AND RollingLoadKN <= 0.2 AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRpm <= 1.0 AND LubricantLpm <= 0.01 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND HandlingPermission;
    LubricantCmd := ((v_state = 15) OR (v_state = 20) OR (v_state = 23) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55));
    SpindleRunPermit := ((v_state = 20) OR (v_state = 23) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND LinerLocated AND MaterialQualified AND PreSkiveQualified AND ToolSettingQualified AND ExitClear AND LubricantQualified AND FilterQualified AND GuardLocked AND LubricantLpm >= 1.0 AND LubricantLpm <= 2.0;
    HeadExpandCmd := ((v_state = 23) OR (v_state = 25) OR (v_state = 30)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND LinerLocated AND MaterialQualified AND PreSkiveQualified AND ToolSettingQualified AND ExitClear AND LubricantQualified AND FilterQualified AND GuardLocked AND SpindleAtSpeed AND NOT SpindleStopped AND RotationForward AND SpindleRpm >= 180.0 AND SpindleRpm <= 220.0 AND LubricantLpm >= 1.0 AND LubricantLpm <= 2.0;
    HeadCollapseCmd := ((v_state = 35) OR (v_state = 40)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND LinerLocated AND MaterialQualified AND PreSkiveQualified AND ToolSettingQualified AND ExitClear AND LubricantQualified AND FilterQualified AND GuardLocked AND SpindleAtSpeed AND NOT SpindleStopped AND RotationForward AND SpindleRpm >= 180.0 AND SpindleRpm <= 220.0 AND LubricantLpm >= 1.0 AND LubricantLpm <= 2.0;
    ForwardFeedPermit := (v_state = 30) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND LinerLocated AND MaterialQualified AND PreSkiveQualified AND ToolSettingQualified AND ExitClear AND LubricantQualified AND FilterQualified AND GuardLocked AND SpindleAtSpeed AND NOT SpindleStopped AND RotationForward AND SpindleRpm >= 180.0 AND SpindleRpm <= 220.0 AND LubricantLpm >= 1.0 AND LubricantLpm <= 2.0 AND HeadExpanded AND NOT HeadCollapsed AND HeadDiameterMm >= 50.0 AND HeadDiameterMm <= 50.02 AND UnitBusy AND NOT UnitDone;
    ReturnPermit := (v_state = 40) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND LinerLocated AND MaterialQualified AND PreSkiveQualified AND ToolSettingQualified AND ExitClear AND LubricantQualified AND FilterQualified AND GuardLocked AND SpindleAtSpeed AND NOT SpindleStopped AND RotationForward AND SpindleRpm >= 180.0 AND SpindleRpm <= 220.0 AND LubricantLpm >= 1.0 AND LubricantLpm <= 2.0 AND HeadCollapsed AND NOT HeadExpanded AND HeadDiameterMm <= 49.8 AND RollingLoadKN <= 0.2 AND UnitDone AND NOT UnitBusy;
    AxisStopRequest := ((v_state <> 30) AND (v_state <> 40));
    UnitExecute := (v_state = 25) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND LinerLocated AND MaterialQualified AND PreSkiveQualified AND ToolSettingQualified AND ExitClear AND LubricantQualified AND FilterQualified AND GuardLocked AND PreBoreMinMm >= 49.96 AND PreBoreMaxMm <= 49.98 AND PreBoreMinMm <= PreBoreMaxMm AND SpindleAtSpeed AND NOT SpindleStopped AND RotationForward AND SpindleRpm >= 180.0 AND SpindleRpm <= 220.0 AND LubricantLpm >= 1.0 AND LubricantLpm <= 2.0 AND HeadExpanded AND NOT HeadCollapsed AND HeadDiameterMm >= 50.0 AND HeadDiameterMm <= 50.02 AND HeadHome AND AxisStopped AND AxialPositionMm <= 0.01 AND UnitReady AND NOT UnitBusy AND NOT UnitDone;
    UnitAck := (v_state = 55);
    UnitAbort := (v_state = 999);
    RequestedRecipe := 101;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := v_RejectLatched OR ((v_state = 999) AND v_Started);
    UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND ClampOpen AND NOT ClampClosed AND HeadHome AND AxisStopped AND AxialPositionMm <= 0.01 AND HeadCollapsed AND NOT HeadExpanded AND HeadDiameterMm <= 49.8 AND RollingLoadKN <= 0.2 AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRpm <= 1.0 AND LubricantLpm <= 0.01 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND HandlingPermission;
END_FUNCTION_BLOCK