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
    BlankQualified : BOOL;
    MaterialQualified : BOOL;
    ToolQualified : BOOL;
    PilotQualified : BOOL;
    SupportQualified : BOOL;
    FixtureQualified : BOOL;
    CoolantQualified : BOOL;
    FilterReady : BOOL;
    ChipReturnClear : BOOL;
    GuardLocked : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    ToolHome : BOOL;
    ToolGuided : BOOL;
    AxisStopped : BOOL;
    SpindleStopped : BOOL;
    SpindleAtSpeed : BOOL;
    CoolantFlow : BOOL;
    PressureReleased : BOOL;
    UnitReady : BOOL;
    UnitBusy : BOOL;
    UnitDone : BOOL;
    UnitAlarm : BOOL;
    RecordComplete : BOOL;
    RecordAccepted : BOOL;
    DepthCoverageComplete : BOOL;
    HandlingPermission : BOOL;
    SpindleRPM : REAL;
    CoolantMPa : REAL;
    CoolantLpm : REAL;
    EndDepthMm : REAL;
    PeakTorqueNm : REAL;
    ResultRecipe : DINT;
    CuttingMs : DINT;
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
    PilotInsertCmd : BOOL;
    RetractToolCmd : BOOL;
    CoolantCmd : BOOL;
    DepressurizeRequest : BOOL;
    SpindlePermit : BOOL;
    FeedPermit : BOOL;
    StopMotionRequest : BOOL;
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
    fb_edge : User_RisingEdge;
    v_startEdge : BOOL;
    v_state : DINT;
    v_oldState : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_retained : BOOL;
    v_guidedSeen : BOOL;
    v_coolantSeen : BOOL;
    v_cycleStarted : BOOL;
    v_speedSeen : BOOL;
    v_recordSeen : BOOL;
    v_processGood : BOOL;
    v_rejectLatched : BOOL;
    v_stoppedVerified : BOOL;
    v_pressureCleared : BOOL;
    v_recordCleared : BOOL;
    v_toolReturned : BOOL;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;
    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    IF v_state = 999 THEN
        IF ResetCmd AND (SafetyOK AND DriveReady AND NOT DriveAlarm AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT ToolGuided AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone) AND (SpindleRPM = SpindleRPM AND SpindleRPM <= 3.4028234663852886e38 AND SpindleRPM >= -3.4028234663852886e38) AND (CoolantMPa = CoolantMPa AND CoolantMPa <= 3.4028234663852886e38 AND CoolantMPa >= -3.4028234663852886e38) AND (CoolantLpm = CoolantLpm AND CoolantLpm <= 3.4028234663852886e38 AND CoolantLpm >= -3.4028234663852886e38) AND (EndDepthMm = EndDepthMm AND EndDepthMm <= 3.4028234663852886e38 AND EndDepthMm >= -3.4028234663852886e38) AND (PeakTorqueNm = PeakTorqueNm AND PeakTorqueNm <= 3.4028234663852886e38 AND PeakTorqueNm >= -3.4028234663852886e38) THEN
            v_retained := FALSE;
            v_guidedSeen := FALSE;
            v_coolantSeen := FALSE;
            v_cycleStarted := FALSE;
            v_speedSeen := FALSE;
            v_recordSeen := FALSE;
            v_processGood := FALSE;
            v_rejectLatched := FALSE;
            v_stoppedVerified := FALSE;
            v_pressureCleared := FALSE;
            v_recordCleared := FALSE;
            v_toolReturned := FALSE;
            v_state := 0;
            v_error := 0;
            v_retained := FALSE;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_state := 999;
            v_error := 1;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_state := 999;
            v_error := 2;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_state := 999;
            v_error := 3;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_state := 999;
            v_error := 4;
        ELSIF NOT (SpindleRPM = SpindleRPM AND SpindleRPM <= 3.4028234663852886e38 AND SpindleRPM >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (CoolantMPa = CoolantMPa AND CoolantMPa <= 3.4028234663852886e38 AND CoolantMPa >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (CoolantLpm = CoolantLpm AND CoolantLpm <= 3.4028234663852886e38 AND CoolantLpm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT (EndDepthMm = EndDepthMm AND EndDepthMm <= 3.4028234663852886e38 AND EndDepthMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 903;
        ELSIF NOT (PeakTorqueNm = PeakTorqueNm AND PeakTorqueNm <= 3.4028234663852886e38 AND PeakTorqueNm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 904;
        ELSIF (NOT DriveReady) OR DriveAlarm OR UnitAlarm THEN
            v_state := 999;
            v_error := 5;
        ELSIF (ClampOpen AND ClampClosed) OR (ToolHome AND ToolGuided) OR (SpindleStopped AND SpindleAtSpeed) OR (UnitBusy AND UnitDone) THEN
            v_state := 999;
            v_error := 6;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND (NOT WorkpiecePresent OR NOT (BlankQualified AND MaterialQualified AND ToolQualified AND PilotQualified AND SupportQualified AND FixtureQualified AND CoolantQualified AND FilterReady AND ChipReturnClear AND GuardLocked)) THEN
            v_state := 999;
            v_error := 7;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
            v_state := 999;
            v_error := 8;
        ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND NOT (ToolGuided AND NOT ToolHome) THEN
            v_state := 999;
            v_error := 9;
        ELSIF ((v_state = 30) OR (v_state = 32) OR (v_state = 35)) AND NOT (CoolantFlow AND CoolantMPa >= 4.0 AND CoolantMPa <= 6.0 AND CoolantLpm >= 6.0 AND CoolantLpm <= 10.0) THEN
            v_state := 999;
            v_error := 10;
        ELSIF (v_state = 35) AND UnitBusy AND NOT (SpindleAtSpeed AND NOT SpindleStopped AND SpindleRPM >= 7500.0 AND SpindleRPM <= 8500.0) THEN
            v_state := 999;
            v_error := 11;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 90) OR (v_state = 91)) AND NOT (SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0) THEN
            v_state := 999;
            v_error := 12;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 55) OR (v_state = 60) OR (v_state = 90) OR (v_state = 91)) AND NOT (NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased) THEN
            v_state := 999;
            v_error := 13;
        ELSIF UnitBusy AND ((v_state <> 30) AND (v_state <> 32) AND (v_state <> 35)) THEN
            v_state := 999;
            v_error := 14;
        ELSIF UnitDone AND ((v_state <> 35) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50)) THEN
            v_state := 999;
            v_error := 15;
        ELSIF ((v_state = 32) OR (v_state = 35)) AND NOT UnitBusy AND NOT UnitDone THEN
            v_state := 999;
            v_error := 16;
        ELSIF UnitDone AND (NOT RecordComplete OR NOT DepthCoverageComplete OR ResultRecipe <> 81) THEN
            v_state := 999;
            v_error := 17;
        ELSIF ((v_state <> 30) AND (v_state <> 32) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
            v_state := 999;
            v_error := 18;
        ELSIF (SpindleRPM < 0.0) OR (SpindleRPM > 9000.0) OR (CoolantMPa < 0.0) OR (CoolantMPa > 8.0) OR (CoolantLpm < 0.0) OR (CoolantLpm > 15.0) OR (EndDepthMm < 0.0) OR (EndDepthMm > 100.0) OR (PeakTorqueNm < 0.0) OR (PeakTorqueNm > 5.0) OR (CuttingMs < 0) OR (CuttingMs > 60000) THEN
            v_state := 999;
            v_error := 19;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 90) OR (v_state = 91)) AND NOT AxisStopped THEN
            v_state := 999;
            v_error := 20;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND BlankQualified AND MaterialQualified AND ToolQualified AND PilotQualified AND SupportQualified AND FixtureQualified AND CoolantQualified AND FilterReady AND ChipReturnClear AND GuardLocked AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT ToolGuided AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_state := 10;
                        v_retained := FALSE;
                        v_guidedSeen := FALSE;
                        v_coolantSeen := FALSE;
                        v_cycleStarted := FALSE;
                        v_speedSeen := FALSE;
                        v_recordSeen := FALSE;
                        v_processGood := FALSE;
                        v_rejectLatched := FALSE;
                        v_stoppedVerified := FALSE;
                        v_pressureCleared := FALSE;
                        v_recordCleared := FALSE;
                        v_toolReturned := FALSE;
                    END_IF;
                10:
                    IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                        v_state := 20;
                        v_retained := TRUE;
                    ELSIF v_elapsedMs >= 6000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF ToolGuided AND NOT ToolHome AND AxisStopped THEN
                        v_state := 25;
                        v_guidedSeen := TRUE;
                    ELSIF v_elapsedMs >= 6000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                25:
                    IF CoolantFlow AND CoolantMPa >= 4.0 AND CoolantMPa <= 6.0 AND CoolantLpm >= 6.0 AND CoolantLpm <= 10.0 THEN
                        v_state := 30;
                        v_coolantSeen := TRUE;
                    ELSIF v_elapsedMs >= 6000 THEN
                        v_state := 999;
                        v_error := 125;
                    END_IF;
                30:
                    IF UnitBusy THEN
                        v_state := 32;
                        v_cycleStarted := TRUE;
                    ELSIF v_elapsedMs >= 6000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                32:
                    IF SpindleAtSpeed AND NOT SpindleStopped AND SpindleRPM >= 7500.0 AND SpindleRPM <= 8500.0 THEN
                        v_state := 35;
                        v_speedSeen := TRUE;
                    ELSIF v_elapsedMs >= 6000 THEN
                        v_state := 999;
                        v_error := 132;
                    END_IF;
                35:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted AND EndDepthMm >= 80.0 AND EndDepthMm <= 80.1 AND PeakTorqueNm >= 1.0 AND PeakTorqueNm <= 3.0 AND CuttingMs >= 12000 AND CuttingMs <= 20000 THEN
                        v_state := 40;
                        v_recordSeen := TRUE;
                        v_processGood := TRUE;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_state := 40;
                        v_recordSeen := TRUE;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 30000 THEN
                        v_state := 999;
                        v_error := 135;
                    END_IF;
                40:
                    IF SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped THEN
                        v_state := 45;
                        v_stoppedVerified := TRUE;
                    ELSIF v_elapsedMs >= 6000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                45:
                    IF NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased THEN
                        v_state := 50;
                        v_pressureCleared := TRUE;
                    ELSIF v_elapsedMs >= 6000 THEN
                        v_state := 999;
                        v_error := 145;
                    END_IF;
                50:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_state := 55;
                        v_recordCleared := TRUE;
                    ELSIF v_elapsedMs >= 6000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                55:
                    IF ToolHome AND NOT ToolGuided AND AxisStopped THEN
                        v_state := 60;
                        v_toolReturned := TRUE;
                    ELSIF v_elapsedMs >= 6000 THEN
                        v_state := 999;
                        v_error := 155;
                    END_IF;
                60:
                    IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
                        v_state := 91;
                        v_retained := FALSE;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_processGood AND NOT v_rejectLatched THEN
                        v_state := 90;
                        v_retained := FALSE;
                    ELSIF v_elapsedMs >= 6000 THEN
                        v_state := 999;
                        v_error := 160;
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) OR ((v_state = 999) AND v_retained AND NOT ClampOpen);
    ClampOpenCmd := (v_state = 60) AND ToolHome AND NOT ToolGuided AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND HandlingPermission;
    PilotInsertCmd := (v_state = 20) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND ToolQualified AND PilotQualified AND SupportQualified AND FixtureQualified AND CoolantQualified AND FilterReady AND ChipReturnClear AND GuardLocked AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone;
    RetractToolCmd := (v_state = 55) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone;
    CoolantCmd := ((v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40));
    DepressurizeRequest := ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999));
    SpindlePermit := ((v_state = 32) OR (v_state = 35)) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND ToolQualified AND PilotQualified AND SupportQualified AND FixtureQualified AND CoolantQualified AND FilterReady AND ChipReturnClear AND GuardLocked AND ToolGuided AND NOT ToolHome AND CoolantFlow AND CoolantMPa >= 4.0 AND CoolantMPa <= 6.0 AND CoolantLpm >= 6.0 AND CoolantLpm <= 10.0;
    FeedPermit := (v_state = 35) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND ToolQualified AND PilotQualified AND SupportQualified AND FixtureQualified AND CoolantQualified AND FilterReady AND ChipReturnClear AND GuardLocked AND ToolGuided AND NOT ToolHome AND CoolantFlow AND CoolantMPa >= 4.0 AND CoolantMPa <= 6.0 AND CoolantLpm >= 6.0 AND CoolantLpm <= 10.0 AND SpindleAtSpeed AND NOT SpindleStopped AND SpindleRPM >= 7500.0 AND SpindleRPM <= 8500.0;
    StopMotionRequest := ((v_state <> 20) AND (v_state <> 32) AND (v_state <> 35) AND (v_state <> 55));
    UnitExecute := (v_state = 30) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND ToolQualified AND PilotQualified AND SupportQualified AND FixtureQualified AND CoolantQualified AND FilterReady AND ChipReturnClear AND GuardLocked AND ToolGuided AND NOT ToolHome AND CoolantFlow AND CoolantMPa >= 4.0 AND CoolantMPa <= 6.0 AND CoolantLpm >= 6.0 AND CoolantLpm <= 10.0 AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND UnitReady AND NOT UnitBusy AND NOT UnitDone;
    UnitAck := (v_state = 50);
    UnitAbort := (v_state = 999);
    RequestedRecipe := 81;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := v_rejectLatched OR ((v_state = 999) AND v_cycleStarted);
    UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT ToolGuided AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND HandlingPermission;
END_FUNCTION_BLOCK