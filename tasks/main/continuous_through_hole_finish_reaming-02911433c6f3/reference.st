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
    ThroughHoleVerified : BOOL;
    ToolQualified : BOOL;
    HolderRunoutQualified : BOOL;
    AlignmentQualified : BOOL;
    FixtureQualified : BOOL;
    ExitClearanceVerified : BOOL;
    CoolantQualified : BOOL;
    FilterReady : BOOL;
    ChipExitClear : BOOL;
    GuardLocked : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    ToolHome : BOOL;
    ToolInBore : BOOL;
    BackEdgeClear : BOOL;
    AxisStopped : BOOL;
    SpindleStopped : BOOL;
    SpindleAtSpeed : BOOL;
    CuttingDirection : BOOL;
    CoolantFlow : BOOL;
    PressureReleased : BOOL;
    UnitReady : BOOL;
    UnitBusy : BOOL;
    UnitDone : BOOL;
    UnitAlarm : BOOL;
    RecordComplete : BOOL;
    RecordAccepted : BOOL;
    FullFeedCoverage : BOOL;
    FullReturnCoverage : BOOL;
    ContinuousFeedVerified : BOOL;
    NoReverseVerified : BOOL;
    GaugeReady : BOOL;
    GaugeBusy : BOOL;
    GaugeDone : BOOL;
    GaugeAlarm : BOOL;
    GaugeHome : BOOL;
    GaugeComplete : BOOL;
    GaugeCoverageComplete : BOOL;
    GaugeCalibrated : BOOL;
    BoreCleanVerified : BOOL;
    HandlingPermission : BOOL;
    PreBoreMinMm : REAL;
    PreBoreMaxMm : REAL;
    SpindleRPM : REAL;
    CoolantMPa : REAL;
    CoolantLpm : REAL;
    TravelMm : REAL;
    PeakTorqueNm : REAL;
    RecordedMinRPM : REAL;
    RecordedMaxRPM : REAL;
    RecordedMinFeed : REAL;
    RecordedMaxFeed : REAL;
    BoreMinMm : REAL;
    BoreMaxMm : REAL;
    ResultRecipe : DINT;
    GaugeRecipe : DINT;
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
    CoolantCmd : BOOL;
    DepressurizeRequest : BOOL;
    SpindleForwardPermit : BOOL;
    FeedInPermit : BOOL;
    FeedOutPermit : BOOL;
    SpindleStopRequest : BOOL;
    MotionAbort : BOOL;
    UnitExecute : BOOL;
    UnitAck : BOOL;
    UnitAbort : BOOL;
    CleanBoreRequest : BOOL;
    GaugeExecute : BOOL;
    GaugeAck : BOOL;
    GaugeAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    UnloadPermit : BOOL;
    RequestedRecipe : DINT;
    GaugeRequestedRecipe : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_recovered : BOOL;
    v_faulted : BOOL;
    v_transitioned : BOOL;
    v_newState : DINT;
    v_retained : BOOL := FALSE;
    v_coolantSeen : BOOL := FALSE;
    v_cycleStarted : BOOL := FALSE;
    v_speedSeen : BOOL := FALSE;
    v_throughSeen : BOOL := FALSE;
    v_returned : BOOL := FALSE;
    v_stoppedVerified : BOOL := FALSE;
    v_recordSeen : BOOL := FALSE;
    v_processGood : BOOL := FALSE;
    v_recordCleared : BOOL := FALSE;
    v_dryVerified : BOOL := FALSE;
    v_gaugeStarted : BOOL := FALSE;
    v_gaugeSeen : BOOL := FALSE;
    v_gaugeGood : BOOL := FALSE;
    v_gaugeCleared : BOOL := FALSE;
    v_gaugeReturned : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_recovered := FALSE;
v_faulted := FALSE;
v_transitioned := FALSE;
v_newState := v_state;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND DriveReady AND NOT DriveAlarm AND NOT UnitAlarm AND NOT GaugeAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT ToolInBore AND AxisStopped AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome) AND (PreBoreMinMm = PreBoreMinMm AND PreBoreMinMm <= 3.4028234663852886e38 AND PreBoreMinMm >= -3.4028234663852886e38) AND (PreBoreMaxMm = PreBoreMaxMm AND PreBoreMaxMm <= 3.4028234663852886e38 AND PreBoreMaxMm >= -3.4028234663852886e38) AND (SpindleRPM = SpindleRPM AND SpindleRPM <= 3.4028234663852886e38 AND SpindleRPM >= -3.4028234663852886e38) AND (CoolantMPa = CoolantMPa AND CoolantMPa <= 3.4028234663852886e38 AND CoolantMPa >= -3.4028234663852886e38) AND (CoolantLpm = CoolantLpm AND CoolantLpm <= 3.4028234663852886e38 AND CoolantLpm >= -3.4028234663852886e38) AND (TravelMm = TravelMm AND TravelMm <= 3.4028234663852886e38 AND TravelMm >= -3.4028234663852886e38) AND (PeakTorqueNm = PeakTorqueNm AND PeakTorqueNm <= 3.4028234663852886e38 AND PeakTorqueNm >= -3.4028234663852886e38) AND (RecordedMinRPM = RecordedMinRPM AND RecordedMinRPM <= 3.4028234663852886e38 AND RecordedMinRPM >= -3.4028234663852886e38) AND (RecordedMaxRPM = RecordedMaxRPM AND RecordedMaxRPM <= 3.4028234663852886e38 AND RecordedMaxRPM >= -3.4028234663852886e38) AND (RecordedMinFeed = RecordedMinFeed AND RecordedMinFeed <= 3.4028234663852886e38 AND RecordedMinFeed >= -3.4028234663852886e38) AND (RecordedMaxFeed = RecordedMaxFeed AND RecordedMaxFeed <= 3.4028234663852886e38 AND RecordedMaxFeed >= -3.4028234663852886e38) AND (BoreMinMm = BoreMinMm AND BoreMinMm <= 3.4028234663852886e38 AND BoreMinMm >= -3.4028234663852886e38) AND (BoreMaxMm = BoreMaxMm AND BoreMaxMm <= 3.4028234663852886e38 AND BoreMaxMm >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_retained := FALSE;
        v_coolantSeen := FALSE;
        v_cycleStarted := FALSE;
        v_speedSeen := FALSE;
        v_throughSeen := FALSE;
        v_returned := FALSE;
        v_stoppedVerified := FALSE;
        v_recordSeen := FALSE;
        v_processGood := FALSE;
        v_recordCleared := FALSE;
        v_dryVerified := FALSE;
        v_gaugeStarted := FALSE;
        v_gaugeSeen := FALSE;
        v_gaugeGood := FALSE;
        v_gaugeCleared := FALSE;
        v_gaugeReturned := FALSE;
        v_rejectLatched := FALSE;
        v_error := 0;
        v_newState := 0;
        v_recovered := TRUE;
        v_transitioned := TRUE;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_error := 1;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_error := 2;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_error := 3;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_error := 4;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF NOT (PreBoreMinMm = PreBoreMinMm AND PreBoreMinMm <= 3.4028234663852886e38 AND PreBoreMinMm >= -3.4028234663852886e38) THEN
        v_error := 900;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF NOT (PreBoreMaxMm = PreBoreMaxMm AND PreBoreMaxMm <= 3.4028234663852886e38 AND PreBoreMaxMm >= -3.4028234663852886e38) THEN
        v_error := 901;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF NOT (SpindleRPM = SpindleRPM AND SpindleRPM <= 3.4028234663852886e38 AND SpindleRPM >= -3.4028234663852886e38) THEN
        v_error := 902;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF NOT (CoolantMPa = CoolantMPa AND CoolantMPa <= 3.4028234663852886e38 AND CoolantMPa >= -3.4028234663852886e38) THEN
        v_error := 903;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF NOT (CoolantLpm = CoolantLpm AND CoolantLpm <= 3.4028234663852886e38 AND CoolantLpm >= -3.4028234663852886e38) THEN
        v_error := 904;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF NOT (TravelMm = TravelMm AND TravelMm <= 3.4028234663852886e38 AND TravelMm >= -3.4028234663852886e38) THEN
        v_error := 905;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF NOT (PeakTorqueNm = PeakTorqueNm AND PeakTorqueNm <= 3.4028234663852886e38 AND PeakTorqueNm >= -3.4028234663852886e38) THEN
        v_error := 906;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF NOT (RecordedMinRPM = RecordedMinRPM AND RecordedMinRPM <= 3.4028234663852886e38 AND RecordedMinRPM >= -3.4028234663852886e38) THEN
        v_error := 907;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF NOT (RecordedMaxRPM = RecordedMaxRPM AND RecordedMaxRPM <= 3.4028234663852886e38 AND RecordedMaxRPM >= -3.4028234663852886e38) THEN
        v_error := 908;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF NOT (RecordedMinFeed = RecordedMinFeed AND RecordedMinFeed <= 3.4028234663852886e38 AND RecordedMinFeed >= -3.4028234663852886e38) THEN
        v_error := 909;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF NOT (RecordedMaxFeed = RecordedMaxFeed AND RecordedMaxFeed <= 3.4028234663852886e38 AND RecordedMaxFeed >= -3.4028234663852886e38) THEN
        v_error := 910;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF NOT (BoreMinMm = BoreMinMm AND BoreMinMm <= 3.4028234663852886e38 AND BoreMinMm >= -3.4028234663852886e38) THEN
        v_error := 911;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF NOT (BoreMaxMm = BoreMaxMm AND BoreMaxMm <= 3.4028234663852886e38 AND BoreMaxMm >= -3.4028234663852886e38) THEN
        v_error := 912;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF (NOT DriveReady) OR DriveAlarm OR UnitAlarm OR GaugeAlarm THEN
        v_error := 5;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF ((ClampOpen AND ClampClosed) OR (ToolHome AND ToolInBore) OR (SpindleStopped AND SpindleAtSpeed) OR (UnitBusy AND UnitDone) OR (GaugeBusy AND GaugeDone)) THEN
        v_error := 6;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND ((NOT WorkpiecePresent) OR (NOT (BlankQualified AND MaterialQualified AND ThroughHoleVerified AND ToolQualified AND HolderRunoutQualified AND AlignmentQualified AND FixtureQualified AND ExitClearanceVerified AND CoolantQualified AND FilterReady AND ChipExitClear AND GuardLocked)) OR (NOT GaugeCalibrated)) THEN
        v_error := 7;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND (NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen)) THEN
        v_error := 8;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND (NOT (CoolantFlow AND CoolantMPa >= 0.3 AND CoolantMPa <= 0.6 AND CoolantLpm >= 3.0 AND CoolantLpm <= 5.0)) THEN
        v_error := 9;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF ((v_state = 30) OR (v_state = 35)) AND (NOT (SpindleAtSpeed AND NOT SpindleStopped AND CuttingDirection AND SpindleRPM >= 800.0 AND SpindleRPM <= 1000.0)) THEN
        v_error := 10;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 999)) AND (NOT (SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0)) THEN
        v_error := 11;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF ((v_state <> 30) AND (v_state <> 35) AND (v_state <> 999)) AND (NOT (ToolHome AND NOT ToolInBore AND AxisStopped)) THEN
        v_error := 12;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT (NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased)) THEN
        v_error := 13;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF UnitBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 45)) THEN
        v_error := 14;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF UnitDone AND ((v_state <> 45) AND (v_state <> 50)) THEN
        v_error := 15;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45)) AND (NOT UnitBusy) AND (NOT UnitDone) THEN
        v_error := 16;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF UnitDone AND ((NOT RecordComplete) OR (NOT FullFeedCoverage) OR (NOT FullReturnCoverage) OR (NOT ContinuousFeedVerified) OR (NOT NoReverseVerified) OR (ResultRecipe <> 87) OR (RecordedMinRPM > RecordedMaxRPM) OR (RecordedMinFeed > RecordedMaxFeed)) THEN
        v_error := 17;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 999)) AND (NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone)) THEN
        v_error := 18;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF (GaugeBusy AND ((v_state <> 60) AND (v_state <> 65))) OR (GaugeDone AND ((v_state <> 65) AND (v_state <> 70))) THEN
        v_error := 19;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF (v_state = 65) AND (NOT GaugeBusy) AND (NOT GaugeDone) THEN
        v_error := 20;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF GaugeDone AND ((NOT GaugeComplete) OR (NOT GaugeCoverageComplete) OR (GaugeRecipe <> 88) OR (BoreMinMm > BoreMaxMm)) THEN
        v_error := 21;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF ((v_state <> 60) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 75) AND (v_state <> 999)) AND (NOT (GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome)) THEN
        v_error := 22;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF ((v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND (NOT BoreCleanVerified) THEN
        v_error := 23;
        v_newState := 999;
        v_faulted := TRUE;
    ELSIF (PreBoreMinMm < 9.0) OR (PreBoreMaxMm > 10.5) OR (PreBoreMinMm > PreBoreMaxMm) OR (SpindleRPM < 0.0) OR (SpindleRPM > 1500.0) OR (CoolantMPa < 0.0) OR (CoolantMPa > 2.0) OR (CoolantLpm < 0.0) OR (CoolantLpm > 10.0) OR (TravelMm < 0.0) OR (TravelMm > 25.0) OR (PeakTorqueNm < 0.0) OR (PeakTorqueNm > 3.0) OR (RecordedMinRPM < 0.0) OR (RecordedMaxRPM > 1500.0) OR (RecordedMinFeed < 0.0) OR (RecordedMaxFeed > 500.0) OR (BoreMinMm < 9.0) OR (BoreMaxMm > 11.0) THEN
        v_error := 24;
        v_newState := 999;
        v_faulted := TRUE;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND BlankQualified AND MaterialQualified AND ThroughHoleVerified AND ToolQualified AND HolderRunoutQualified AND AlignmentQualified AND FixtureQualified AND ExitClearanceVerified AND CoolantQualified AND FilterReady AND ChipExitClear AND GuardLocked AND (PreBoreMinMm >= 9.7) AND (PreBoreMaxMm <= 9.85) AND (PreBoreMinMm <= PreBoreMaxMm) AND ClampOpen AND (NOT ClampClosed) AND ToolHome AND (NOT ToolInBore) AND AxisStopped AND SpindleStopped AND (NOT SpindleAtSpeed) AND (SpindleRPM <= 1.0) AND (NOT CoolantFlow) AND (CoolantMPa <= 0.1) AND (CoolantLpm <= 0.1) AND PressureReleased AND UnitReady AND (NOT UnitBusy) AND (NOT UnitDone) AND GaugeReady AND (NOT GaugeBusy) AND (NOT GaugeDone) AND GaugeHome AND GaugeCalibrated THEN
                    v_newState := 10;
                    v_retained := FALSE;
                    v_coolantSeen := FALSE;
                    v_cycleStarted := FALSE;
                    v_speedSeen := FALSE;
                    v_throughSeen := FALSE;
                    v_returned := FALSE;
                    v_stoppedVerified := FALSE;
                    v_recordSeen := FALSE;
                    v_processGood := FALSE;
                    v_recordCleared := FALSE;
                    v_dryVerified := FALSE;
                    v_gaugeStarted := FALSE;
                    v_gaugeSeen := FALSE;
                    v_gaugeGood := FALSE;
                    v_gaugeCleared := FALSE;
                    v_gaugeReturned := FALSE;
                    v_rejectLatched := FALSE;
                    v_transitioned := TRUE;
                END_IF;
            10:
                IF WorkpiecePresent AND ClampClosed AND (NOT ClampOpen) THEN
                    v_newState := 15;
                    v_retained := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 110;
                    v_faulted := TRUE;
                    v_transitioned := TRUE;
                END_IF;
            15:
                IF CoolantFlow AND (CoolantMPa >= 0.3) AND (CoolantMPa <= 0.6) AND (CoolantLpm >= 3.0) AND (CoolantLpm <= 5.0) THEN
                    v_newState := 20;
                    v_coolantSeen := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 115;
                    v_faulted := TRUE;
                    v_transitioned := TRUE;
                END_IF;
            20:
                IF UnitBusy THEN
                    v_newState := 25;
                    v_cycleStarted := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 120;
                    v_faulted := TRUE;
                    v_transitioned := TRUE;
                END_IF;
            25:
                IF SpindleAtSpeed AND (NOT SpindleStopped) AND CuttingDirection AND (SpindleRPM >= 800.0) AND (SpindleRPM <= 1000.0) THEN
                    v_newState := 30;
                    v_speedSeen := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 125;
                    v_faulted := TRUE;
                    v_transitioned := TRUE;
                END_IF;
            30:
                IF BackEdgeClear AND (TravelMm >= 22.0) AND (TravelMm <= 22.2) AND AxisStopped THEN
                    v_newState := 35;
                    v_throughSeen := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 20000 THEN
                    v_newState := 999;
                    v_error := 130;
                    v_faulted := TRUE;
                    v_transitioned := TRUE;
                END_IF;
            35:
                IF ToolHome AND (NOT ToolInBore) AND AxisStopped THEN
                    v_newState := 40;
                    v_returned := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 20000 THEN
                    v_newState := 999;
                    v_error := 135;
                    v_faulted := TRUE;
                    v_transitioned := TRUE;
                END_IF;
            40:
                IF SpindleStopped AND (NOT SpindleAtSpeed) AND (SpindleRPM <= 1.0) AND AxisStopped THEN
                    v_newState := 45;
                    v_stoppedVerified := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 140;
                    v_faulted := TRUE;
                    v_transitioned := TRUE;
                END_IF;
            45:
                IF UnitDone AND (NOT UnitBusy) AND RecordAccepted AND (PeakTorqueNm >= 0.4) AND (PeakTorqueNm <= 1.2) AND (RecordedMinRPM >= 800.0) AND (RecordedMaxRPM <= 1000.0) AND (RecordedMinFeed >= 120.0) AND (RecordedMaxFeed <= 180.0) THEN
                    v_newState := 50;
                    v_recordSeen := TRUE;
                    v_processGood := TRUE;
                    v_transitioned := TRUE;
                ELSIF UnitDone AND (NOT UnitBusy) THEN
                    v_newState := 50;
                    v_recordSeen := TRUE;
                    v_rejectLatched := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 145;
                    v_faulted := TRUE;
                    v_transitioned := TRUE;
                END_IF;
            50:
                IF UnitReady AND (NOT UnitBusy) AND (NOT UnitDone) THEN
                    v_newState := 55;
                    v_recordCleared := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 150;
                    v_faulted := TRUE;
                    v_transitioned := TRUE;
                END_IF;
            55:
                IF (NOT CoolantFlow) AND (CoolantMPa <= 0.1) AND (CoolantLpm <= 0.1) AND PressureReleased AND BoreCleanVerified AND v_rejectLatched THEN
                    v_newState := 80;
                    v_dryVerified := TRUE;
                    v_transitioned := TRUE;
                ELSIF (NOT CoolantFlow) AND (CoolantMPa <= 0.1) AND (CoolantLpm <= 0.1) AND PressureReleased AND BoreCleanVerified AND v_processGood AND (NOT v_rejectLatched) THEN
                    v_newState := 60;
                    v_dryVerified := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 155;
                    v_faulted := TRUE;
                    v_transitioned := TRUE;
                END_IF;
            60:
                IF GaugeBusy THEN
                    v_newState := 65;
                    v_gaugeStarted := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 160;
                    v_faulted := TRUE;
                    v_transitioned := TRUE;
                END_IF;
            65:
                IF GaugeDone AND (NOT GaugeBusy) AND (BoreMinMm >= 10.0) AND (BoreMaxMm <= 10.018) THEN
                    v_newState := 70;
                    v_gaugeSeen := TRUE;
                    v_gaugeGood := TRUE;
                    v_transitioned := TRUE;
                ELSIF GaugeDone AND (NOT GaugeBusy) THEN
                    v_newState := 70;
                    v_gaugeSeen := TRUE;
                    v_rejectLatched := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 165;
                    v_faulted := TRUE;
                    v_transitioned := TRUE;
                END_IF;
            70:
                IF GaugeReady AND (NOT GaugeBusy) AND (NOT GaugeDone) THEN
                    v_newState := 75;
                    v_gaugeCleared := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 170;
                    v_faulted := TRUE;
                    v_transitioned := TRUE;
                END_IF;
            75:
                IF GaugeReady AND (NOT GaugeBusy) AND (NOT GaugeDone) AND GaugeHome THEN
                    v_newState := 80;
                    v_gaugeReturned := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 175;
                    v_faulted := TRUE;
                    v_transitioned := TRUE;
                END_IF;
            80:
                IF ClampOpen AND (NOT ClampClosed) AND v_rejectLatched THEN
                    v_newState := 91;
                    v_retained := FALSE;
                    v_transitioned := TRUE;
                ELSIF ClampOpen AND (NOT ClampClosed) AND v_processGood AND v_gaugeGood AND (NOT v_rejectLatched) THEN
                    v_newState := 90;
                    v_retained := FALSE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 180;
                    v_faulted := TRUE;
                    v_transitioned := TRUE;
                END_IF;
            90:
                IF CycleAck AND (NOT WorkpiecePresent) THEN
                    v_newState := 0;
                    v_transitioned := TRUE;
                END_IF;
            91:
                IF CycleAck AND (NOT WorkpiecePresent) THEN
                    v_newState := 0;
                    v_transitioned := TRUE;
                END_IF;
        END_CASE;
    END_IF;
END_IF;

IF v_newState <> v_oldState THEN
    v_elapsedMs := 0;
    IF v_newState = 90 THEN
        v_goodCount := v_goodCount + 1;
    END_IF;
    IF v_newState = 91 THEN
        v_rejectCount := v_rejectCount + 1;
    END_IF;
END_IF;

v_state := v_newState;

StateCode := v_state;
Busy := ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999));
CycleDone := ((v_state = 90) OR (v_state = 91));
Fault := (v_state = 999);
FaultCode := v_error;
GoodCount := v_goodCount;
RejectCount := v_rejectCount;
ClampCloseCmd := ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 10)) OR ((v_state = 999) AND v_retained AND (NOT ClampOpen));
ClampOpenCmd := (v_state = 80) AND ToolHome AND (NOT ToolInBore) AND AxisStopped AND SpindleStopped AND (NOT SpindleAtSpeed) AND (SpindleRPM <= 1.0) AND (NOT CoolantFlow) AND (CoolantMPa <= 0.1) AND (CoolantLpm <= 0.1) AND PressureReleased AND UnitReady AND (NOT UnitBusy) AND (NOT UnitDone) AND GaugeReady AND (NOT GaugeBusy) AND (NOT GaugeDone) AND GaugeHome AND HandlingPermission;
CoolantCmd := ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50));
DepressurizeRequest := ((v_state <> 15) AND (v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50));
SpindleForwardPermit := ((v_state = 25) OR (v_state = 30) OR (v_state = 35)) AND UnitBusy AND (NOT UnitDone) AND WorkpiecePresent AND ClampClosed AND (NOT ClampOpen) AND BlankQualified AND MaterialQualified AND ThroughHoleVerified AND ToolQualified AND HolderRunoutQualified AND AlignmentQualified AND FixtureQualified AND ExitClearanceVerified AND CoolantQualified AND FilterReady AND ChipExitClear AND GuardLocked AND CoolantFlow AND (CoolantMPa >= 0.3) AND (CoolantMPa <= 0.6) AND (CoolantLpm >= 3.0) AND (CoolantLpm <= 5.0) AND GaugeReady AND (NOT GaugeBusy) AND (NOT GaugeDone) AND GaugeHome;
FeedInPermit := (v_state = 30) AND UnitBusy AND (NOT UnitDone) AND WorkpiecePresent AND ClampClosed AND (NOT ClampOpen) AND BlankQualified AND MaterialQualified AND ThroughHoleVerified AND ToolQualified AND HolderRunoutQualified AND AlignmentQualified AND FixtureQualified AND ExitClearanceVerified AND CoolantQualified AND FilterReady AND ChipExitClear AND GuardLocked AND CoolantFlow AND (CoolantMPa >= 0.3) AND (CoolantMPa <= 0.6) AND (CoolantLpm >= 3.0) AND (CoolantLpm <= 5.0) AND SpindleAtSpeed AND (NOT SpindleStopped) AND CuttingDirection AND (SpindleRPM >= 800.0) AND (SpindleRPM <= 1000.0) AND GaugeReady AND (NOT GaugeBusy) AND (NOT GaugeDone) AND GaugeHome;
FeedOutPermit := (v_state = 35) AND UnitBusy AND (NOT UnitDone) AND WorkpiecePresent AND ClampClosed AND (NOT ClampOpen) AND BlankQualified AND MaterialQualified AND ThroughHoleVerified AND ToolQualified AND HolderRunoutQualified AND AlignmentQualified AND FixtureQualified AND ExitClearanceVerified AND CoolantQualified AND FilterReady AND ChipExitClear AND GuardLocked AND CoolantFlow AND (CoolantMPa >= 0.3) AND (CoolantMPa <= 0.6) AND (CoolantLpm >= 3.0) AND (CoolantLpm <= 5.0) AND SpindleAtSpeed AND (NOT SpindleStopped) AND CuttingDirection AND (SpindleRPM >= 800.0) AND (SpindleRPM <= 1000.0) AND GaugeReady AND (NOT GaugeBusy) AND (NOT GaugeDone) AND GaugeHome;
SpindleStopRequest := ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 35));
MotionAbort := (v_state = 999);
UnitExecute := (v_state = 20) AND WorkpiecePresent AND ClampClosed AND (NOT ClampOpen) AND BlankQualified AND MaterialQualified AND ThroughHoleVerified AND ToolQualified AND HolderRunoutQualified AND AlignmentQualified AND FixtureQualified AND ExitClearanceVerified AND CoolantQualified AND FilterReady AND ChipExitClear AND GuardLocked AND (PreBoreMinMm >= 9.7) AND (PreBoreMaxMm <= 9.85) AND (PreBoreMinMm <= PreBoreMaxMm) AND ToolHome AND (NOT ToolInBore) AND AxisStopped AND SpindleStopped AND (NOT SpindleAtSpeed) AND (SpindleRPM <= 1.0) AND CoolantFlow AND (CoolantMPa >= 0.3) AND (CoolantMPa <= 0.6) AND (CoolantLpm >= 3.0) AND (CoolantLpm <= 5.0) AND UnitReady AND (NOT UnitBusy) AND (NOT UnitDone) AND GaugeReady AND (NOT GaugeBusy) AND (NOT GaugeDone) AND GaugeHome;
UnitAck := (v_state = 50);
UnitAbort := (v_state = 999);
CleanBoreRequest := (v_state = 55) AND ToolHome AND (NOT ToolInBore) AND AxisStopped AND SpindleStopped AND (NOT SpindleAtSpeed) AND (SpindleRPM <= 1.0) AND UnitReady AND (NOT UnitBusy) AND (NOT UnitDone) AND (NOT CoolantFlow) AND (CoolantMPa <= 0.1) AND (CoolantLpm <= 0.1) AND PressureReleased;
GaugeExecute := (v_state = 60) AND WorkpiecePresent AND ClampClosed AND (NOT ClampOpen) AND ToolHome AND (NOT ToolInBore) AND AxisStopped AND SpindleStopped AND (NOT SpindleAtSpeed) AND (SpindleRPM <= 1.0) AND (NOT CoolantFlow) AND (CoolantMPa <= 0.1) AND (CoolantLpm <= 0.1) AND PressureReleased AND UnitReady AND (NOT UnitBusy) AND (NOT UnitDone) AND GaugeReady AND (NOT GaugeBusy) AND (NOT GaugeDone) AND GaugeHome AND BoreCleanVerified AND GaugeCalibrated;
GaugeAck := (v_state = 70);
GaugeAbort := (v_state = 999);
RequestedRecipe := 87;
GaugeRequestedRecipe := 88;
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
Quarantine := v_rejectLatched OR ((v_state = 999) AND v_cycleStarted);
UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND ClampOpen AND (NOT ClampClosed) AND ToolHome AND (NOT ToolInBore) AND AxisStopped AND SpindleStopped AND (NOT SpindleAtSpeed) AND (SpindleRPM <= 1.0) AND (NOT CoolantFlow) AND (CoolantMPa <= 0.1) AND (CoolantLpm <= 0.1) AND PressureReleased AND UnitReady AND (NOT UnitBusy) AND (NOT UnitDone) AND GaugeReady AND (NOT GaugeBusy) AND (NOT GaugeDone) AND GaugeHome AND HandlingPermission;

END_FUNCTION_BLOCK