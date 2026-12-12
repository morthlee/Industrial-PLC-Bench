FUNCTION_BLOCK User_RiseEdge
VAR_INPUT
    clk : BOOL;
END_VAR
VAR_OUTPUT
    q : BOOL;
END_VAR
VAR
    v_prev : BOOL := FALSE;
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
    FixtureQualified : BOOL;
    MandrelQualified : BOOL;
    AbrasiveQualified : BOOL;
    StrokeQualified : BOOL;
    GaugeQualified : BOOL;
    CalibrationValid : BOOL;
    GuardLocked : BOOL;
    OilQualified : BOOL;
    FilterReady : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    ToolHome : BOOL;
    ToolInBore : BOOL;
    AxisStopped : BOOL;
    StrokeParked : BOOL;
    StonesCollapsed : BOOL;
    StonesExpanded : BOOL;
    SpindleStopped : BOOL;
    SpindleAtSpeed : BOOL;
    StrokeRunning : BOOL;
    OilFlow : BOOL;
    DrainVerified : BOOL;
    UnitReady : BOOL;
    UnitBusy : BOOL;
    UnitDone : BOOL;
    UnitAlarm : BOOL;
    RecordComplete : BOOL;
    RecordAccepted : BOOL;
    StrokeCoverageComplete : BOOL;
    GaugeHome : BOOL;
    GaugeInPosition : BOOL;
    GaugeReady : BOOL;
    GaugeBusy : BOOL;
    GaugeDone : BOOL;
    GaugeAlarm : BOOL;
    GaugeRecordComplete : BOOL;
    GaugeCoverageComplete : BOOL;
    HandlingPermission : BOOL;
    StartBoreMm : REAL;
    SpindleRPM : REAL;
    StrokeRateSPM : REAL;
    OilFlowLpm : REAL;
    PeakFeedForceN : REAL;
    FinalMinBoreMm : REAL;
    FinalMaxBoreMm : REAL;
    ResultRecipe : DINT;
    CompletedStrokes : DINT;
    CuttingMs : DINT;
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
    OilCmd : BOOL;
    InsertToolCmd : BOOL;
    RetractToolCmd : BOOL;
    MotionAbort : BOOL;
    UnitExecute : BOOL;
    UnitAck : BOOL;
    UnitAbort : BOOL;
    FeedPermit : BOOL;
    StopMotionRequest : BOOL;
    CollapseStonesCmd : BOOL;
    GaugeInsertCmd : BOOL;
    GaugeRetractCmd : BOOL;
    GaugeExecute : BOOL;
    GaugeAck : BOOL;
    GaugeAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    UnloadPermit : BOOL;
    RequestedRecipe : DINT;
    RequestedGaugeRecipe : DINT;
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
    v_faultActive : BOOL;
    v_faultCode : DINT;
    v_newState : DINT;
    v_retained : BOOL := FALSE;
    v_oilSeen : BOOL := FALSE;
    v_inserted : BOOL := FALSE;
    v_cycleStarted : BOOL := FALSE;
    v_motionSeen : BOOL := FALSE;
    v_cutEngaged : BOOL := FALSE;
    v_honeSeen : BOOL := FALSE;
    v_honeGood : BOOL := FALSE;
    v_stoppedVerified : BOOL := FALSE;
    v_collapsedVerified : BOOL := FALSE;
    v_honeCleared : BOOL := FALSE;
    v_toolReturned : BOOL := FALSE;
    v_oilCleared : BOOL := FALSE;
    v_gaugePositioned : BOOL := FALSE;
    v_gaugeStarted : BOOL := FALSE;
    v_gaugeSeen : BOOL := FALSE;
    v_gaugeGood : BOOL := FALSE;
    v_gaugeCleared : BOOL := FALSE;
    v_gaugeReturned : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    fb_edge : User_RiseEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_faultActive := FALSE;
v_faultCode := 0;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND DriveReady AND NOT DriveAlarm AND NOT UnitAlarm AND NOT GaugeAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND GaugeHome AND NOT GaugeInPosition AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified) AND (StartBoreMm = StartBoreMm AND StartBoreMm <= 3.4028234663852886e38 AND StartBoreMm >= -3.4028234663852886e38) AND (SpindleRPM = SpindleRPM AND SpindleRPM <= 3.4028234663852886e38 AND SpindleRPM >= -3.4028234663852886e38) AND (StrokeRateSPM = StrokeRateSPM AND StrokeRateSPM <= 3.4028234663852886e38 AND StrokeRateSPM >= -3.4028234663852886e38) AND (OilFlowLpm = OilFlowLpm AND OilFlowLpm <= 3.4028234663852886e38 AND OilFlowLpm >= -3.4028234663852886e38) AND (PeakFeedForceN = PeakFeedForceN AND PeakFeedForceN <= 3.4028234663852886e38 AND PeakFeedForceN >= -3.4028234663852886e38) AND (FinalMinBoreMm = FinalMinBoreMm AND FinalMinBoreMm <= 3.4028234663852886e38 AND FinalMinBoreMm >= -3.4028234663852886e38) AND (FinalMaxBoreMm = FinalMaxBoreMm AND FinalMaxBoreMm <= 3.4028234663852886e38 AND FinalMaxBoreMm >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_retained := FALSE;
        v_oilSeen := FALSE;
        v_inserted := FALSE;
        v_cycleStarted := FALSE;
        v_motionSeen := FALSE;
        v_cutEngaged := FALSE;
        v_honeSeen := FALSE;
        v_honeGood := FALSE;
        v_stoppedVerified := FALSE;
        v_collapsedVerified := FALSE;
        v_honeCleared := FALSE;
        v_toolReturned := FALSE;
        v_oilCleared := FALSE;
        v_gaugePositioned := FALSE;
        v_gaugeStarted := FALSE;
        v_gaugeSeen := FALSE;
        v_gaugeGood := FALSE;
        v_gaugeCleared := FALSE;
        v_gaugeReturned := FALSE;
        v_rejectLatched := FALSE;
        v_state := 0;
        v_error := 0;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_faultActive := TRUE;
        v_faultCode := 1;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faultActive := TRUE;
        v_faultCode := 2;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faultActive := TRUE;
        v_faultCode := 3;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_faultActive := TRUE;
        v_faultCode := 4;
    ELSIF NOT (StartBoreMm = StartBoreMm AND StartBoreMm <= 3.4028234663852886e38 AND StartBoreMm >= -3.4028234663852886e38) THEN
        v_faultActive := TRUE;
        v_faultCode := 900;
    ELSIF NOT (SpindleRPM = SpindleRPM AND SpindleRPM <= 3.4028234663852886e38 AND SpindleRPM >= -3.4028234663852886e38) THEN
        v_faultActive := TRUE;
        v_faultCode := 901;
    ELSIF NOT (StrokeRateSPM = StrokeRateSPM AND StrokeRateSPM <= 3.4028234663852886e38 AND StrokeRateSPM >= -3.4028234663852886e38) THEN
        v_faultActive := TRUE;
        v_faultCode := 902;
    ELSIF NOT (OilFlowLpm = OilFlowLpm AND OilFlowLpm <= 3.4028234663852886e38 AND OilFlowLpm >= -3.4028234663852886e38) THEN
        v_faultActive := TRUE;
        v_faultCode := 903;
    ELSIF NOT (PeakFeedForceN = PeakFeedForceN AND PeakFeedForceN <= 3.4028234663852886e38 AND PeakFeedForceN >= -3.4028234663852886e38) THEN
        v_faultActive := TRUE;
        v_faultCode := 904;
    ELSIF NOT (FinalMinBoreMm = FinalMinBoreMm AND FinalMinBoreMm <= 3.4028234663852886e38 AND FinalMinBoreMm >= -3.4028234663852886e38) THEN
        v_faultActive := TRUE;
        v_faultCode := 905;
    ELSIF NOT (FinalMaxBoreMm = FinalMaxBoreMm AND FinalMaxBoreMm <= 3.4028234663852886e38 AND FinalMaxBoreMm >= -3.4028234663852886e38) THEN
        v_faultActive := TRUE;
        v_faultCode := 906;
    ELSIF (NOT DriveReady) OR DriveAlarm OR UnitAlarm OR GaugeAlarm THEN
        v_faultActive := TRUE;
        v_faultCode := 5;
    ELSIF (ClampOpen AND ClampClosed) OR (ToolHome AND ToolInBore) OR (StonesCollapsed AND StonesExpanded) OR (SpindleStopped AND SpindleAtSpeed) OR (AxisStopped AND StrokeRunning) OR (GaugeHome AND GaugeInPosition) OR (UnitBusy AND UnitDone) OR (GaugeBusy AND GaugeDone) THEN
        v_faultActive := TRUE;
        v_faultCode := 6;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND (NOT WorkpiecePresent OR NOT (BlankQualified AND MaterialQualified AND FixtureQualified AND MandrelQualified AND AbrasiveQualified AND StrokeQualified AND GaugeQualified AND CalibrationValid AND GuardLocked AND OilQualified AND FilterReady)) THEN
        v_faultActive := TRUE;
        v_faultCode := 7;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
        v_faultActive := TRUE;
        v_faultCode := 8;
    ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (OilFlow AND OilFlowLpm >= 4.0 AND OilFlowLpm <= 6.0) THEN
        v_faultActive := TRUE;
        v_faultCode := 9;
    ELSIF ((v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND NOT (ToolInBore AND NOT ToolHome) THEN
        v_faultActive := TRUE;
        v_faultCode := 10;
    ELSIF ((v_state = 33) OR (v_state = 35)) AND UnitBusy AND NOT (SpindleAtSpeed AND NOT SpindleStopped AND SpindleRPM >= 550.0 AND SpindleRPM <= 650.0 AND StrokeRunning AND StrokeRateSPM >= 220.0 AND StrokeRateSPM <= 260.0) THEN
        v_faultActive := TRUE;
        v_faultCode := 11;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND NOT (SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0) THEN
        v_faultActive := TRUE;
        v_faultCode := 12;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND (NOT StonesCollapsed OR StonesExpanded) THEN
        v_faultActive := TRUE;
        v_faultCode := 13;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND NOT (ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded) THEN
        v_faultActive := TRUE;
        v_faultCode := 14;
    ELSIF NOT ((v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 999)) AND NOT (GaugeHome AND NOT GaugeInPosition) THEN
        v_faultActive := TRUE;
        v_faultCode := 15;
    ELSIF (UnitBusy AND NOT ((v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35))) OR (UnitDone AND NOT ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50))) THEN
        v_faultActive := TRUE;
        v_faultCode := 16;
    ELSIF ((v_state = 32) OR (v_state = 33) OR (v_state = 35)) AND NOT UnitBusy AND NOT UnitDone THEN
        v_faultActive := TRUE;
        v_faultCode := 17;
    ELSIF UnitDone AND (NOT RecordComplete OR NOT StrokeCoverageComplete OR ResultRecipe <> 77) THEN
        v_faultActive := TRUE;
        v_faultCode := 18;
    ELSIF NOT ((v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
        v_faultActive := TRUE;
        v_faultCode := 19;
    ELSIF (GaugeBusy AND NOT ((v_state = 70) OR (v_state = 72) OR (v_state = 75))) OR (GaugeDone AND NOT ((v_state = 72) OR (v_state = 75))) THEN
        v_faultActive := TRUE;
        v_faultCode := 20;
    ELSIF (v_state = 72) AND NOT GaugeBusy AND NOT GaugeDone THEN
        v_faultActive := TRUE;
        v_faultCode := 21;
    ELSIF GaugeDone AND (NOT GaugeRecordComplete OR NOT GaugeCoverageComplete OR GaugeRecipe <> 78) THEN
        v_faultActive := TRUE;
        v_faultCode := 22;
    ELSIF ((v_state = 70) OR (v_state = 72) OR (v_state = 75)) AND (NOT GaugeInPosition OR GaugeHome) THEN
        v_faultActive := TRUE;
        v_faultCode := 23;
    ELSIF (v_state = 35) AND UnitBusy AND (NOT StonesExpanded OR StonesCollapsed) THEN
        v_faultActive := TRUE;
        v_faultCode := 25;
    ELSIF ((v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND NOT (NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified) THEN
        v_faultActive := TRUE;
        v_faultCode := 26;
    ELSIF (StartBoreMm < 17.8) OR (StartBoreMm > 18.2) OR (SpindleRPM < 0.0) OR (SpindleRPM > 700.0) OR (StrokeRateSPM < 0.0) OR (StrokeRateSPM > 300.0) OR (OilFlowLpm < 0.0) OR (OilFlowLpm > 8.0) OR (PeakFeedForceN < 0.0) OR (PeakFeedForceN > 500.0) OR (FinalMinBoreMm < 17.8) OR (FinalMaxBoreMm > 18.2) OR (FinalMinBoreMm > FinalMaxBoreMm) OR (CompletedStrokes < 0) OR (CompletedStrokes > 100) OR (CuttingMs < 0) OR (CuttingMs > 10000) THEN
        v_faultActive := TRUE;
        v_faultCode := 24;
    END_IF;

    IF v_faultActive THEN
        v_state := 999;
        v_error := v_faultCode;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND BlankQualified AND MaterialQualified AND FixtureQualified AND MandrelQualified AND AbrasiveQualified AND StrokeQualified AND GaugeQualified AND CalibrationValid AND GuardLocked AND OilQualified AND FilterReady AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND NOT GaugeInPosition AND NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND StartBoreMm >= 17.95 AND StartBoreMm <= 17.97 THEN
                    v_state := 10;
                    v_retained := FALSE;
                    v_oilSeen := FALSE;
                    v_inserted := FALSE;
                    v_cycleStarted := FALSE;
                    v_motionSeen := FALSE;
                    v_cutEngaged := FALSE;
                    v_honeSeen := FALSE;
                    v_honeGood := FALSE;
                    v_stoppedVerified := FALSE;
                    v_collapsedVerified := FALSE;
                    v_honeCleared := FALSE;
                    v_toolReturned := FALSE;
                    v_oilCleared := FALSE;
                    v_gaugePositioned := FALSE;
                    v_gaugeStarted := FALSE;
                    v_gaugeSeen := FALSE;
                    v_gaugeGood := FALSE;
                    v_gaugeCleared := FALSE;
                    v_gaugeReturned := FALSE;
                    v_rejectLatched := FALSE;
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
                IF OilFlow AND OilFlowLpm >= 4.0 AND OilFlowLpm <= 6.0 THEN
                    v_state := 25;
                    v_oilSeen := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            25:
                IF ToolInBore AND NOT ToolHome AND AxisStopped AND StrokeParked THEN
                    v_state := 30;
                    v_inserted := TRUE;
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
                IF SpindleAtSpeed AND NOT SpindleStopped AND SpindleRPM >= 550.0 AND SpindleRPM <= 650.0 AND StrokeRunning AND StrokeRateSPM >= 220.0 AND StrokeRateSPM <= 260.0 THEN
                    v_state := 33;
                    v_motionSeen := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999;
                    v_error := 132;
                END_IF;
            33:
                IF StonesExpanded AND NOT StonesCollapsed THEN
                    v_state := 35;
                    v_cutEngaged := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999;
                    v_error := 133;
                END_IF;
            35:
                IF UnitDone AND NOT UnitBusy AND RecordAccepted AND CompletedStrokes >= 12 AND CompletedStrokes <= 20 AND CuttingMs >= 3000 AND CuttingMs <= 5000 AND PeakFeedForceN >= 180.0 AND PeakFeedForceN <= 220.0 THEN
                    v_state := 40;
                    v_honeSeen := TRUE;
                    v_honeGood := TRUE;
                ELSIF UnitDone AND NOT UnitBusy THEN
                    v_state := 40;
                    v_honeSeen := TRUE;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999;
                    v_error := 135;
                END_IF;
            40:
                IF SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND StrokeParked THEN
                    v_state := 45;
                    v_stoppedVerified := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            45:
                IF StonesCollapsed AND NOT StonesExpanded THEN
                    v_state := 50;
                    v_collapsedVerified := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999;
                    v_error := 145;
                END_IF;
            50:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_state := 55;
                    v_honeCleared := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            55:
                IF ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND AxisStopped THEN
                    v_state := 60;
                    v_toolReturned := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999;
                    v_error := 155;
                END_IF;
            60:
                IF NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND v_rejectLatched THEN
                    v_state := 85;
                    v_oilCleared := TRUE;
                ELSIF NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND v_honeGood AND NOT v_rejectLatched THEN
                    v_state := 65;
                    v_oilCleared := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            65:
                IF GaugeInPosition AND NOT GaugeHome THEN
                    v_state := 70;
                    v_gaugePositioned := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999;
                    v_error := 165;
                END_IF;
            70:
                IF GaugeBusy THEN
                    v_state := 72;
                    v_gaugeStarted := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999;
                    v_error := 170;
                END_IF;
            72:
                IF GaugeDone AND NOT GaugeBusy AND FinalMinBoreMm >= 18.0 AND FinalMaxBoreMm <= 18.01 THEN
                    v_state := 75;
                    v_gaugeSeen := TRUE;
                    v_gaugeGood := TRUE;
                ELSIF GaugeDone AND NOT GaugeBusy THEN
                    v_state := 75;
                    v_gaugeSeen := TRUE;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999;
                    v_error := 172;
                END_IF;
            75:
                IF GaugeReady AND NOT GaugeBusy AND NOT GaugeDone THEN
                    v_state := 80;
                    v_gaugeCleared := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999;
                    v_error := 175;
                END_IF;
            80:
                IF GaugeHome AND NOT GaugeInPosition THEN
                    v_state := 85;
                    v_gaugeReturned := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999;
                    v_error := 180;
                END_IF;
            85:
                IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
                    v_state := 91;
                    v_retained := FALSE;
                ELSIF ClampOpen AND NOT ClampClosed AND v_honeGood AND v_gaugeGood AND NOT v_rejectLatched THEN
                    v_state := 90;
                    v_retained := FALSE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999;
                    v_error := 185;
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
ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80)) OR ((v_state = 999) AND v_retained AND NOT ClampOpen);
ClampOpenCmd := (v_state = 85) AND ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND GaugeHome AND NOT GaugeInPosition AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND HandlingPermission;
OilCmd := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) OR ((v_state = 999) AND ToolInBore);
InsertToolCmd := (v_state = 25) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND FixtureQualified AND MandrelQualified AND AbrasiveQualified AND StrokeQualified AND GaugeQualified AND CalibrationValid AND GuardLocked AND OilQualified AND FilterReady AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND StonesCollapsed AND NOT StonesExpanded AND OilFlow AND OilFlowLpm >= 4.0 AND OilFlowLpm <= 6.0 AND GaugeHome AND NOT GaugeInPosition;
RetractToolCmd := (v_state = 55) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND StrokeParked AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND OilFlow AND OilFlowLpm >= 4.0 AND OilFlowLpm <= 6.0 AND GaugeHome AND NOT GaugeInPosition;
MotionAbort := (v_state = 999);
UnitExecute := (v_state = 30) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND FixtureQualified AND MandrelQualified AND AbrasiveQualified AND StrokeQualified AND GaugeQualified AND CalibrationValid AND GuardLocked AND OilQualified AND FilterReady AND ToolInBore AND NOT ToolHome AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND StonesCollapsed AND NOT StonesExpanded AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND OilFlow AND OilFlowLpm >= 4.0 AND OilFlowLpm <= 6.0 AND GaugeHome AND NOT GaugeInPosition;
UnitAck := (v_state = 50);
UnitAbort := (v_state = 999);
FeedPermit := ((v_state = 33) OR (v_state = 35)) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND FixtureQualified AND MandrelQualified AND AbrasiveQualified AND StrokeQualified AND GaugeQualified AND CalibrationValid AND GuardLocked AND OilQualified AND FilterReady AND ToolInBore AND NOT ToolHome AND SpindleAtSpeed AND NOT SpindleStopped AND SpindleRPM >= 550.0 AND SpindleRPM <= 650.0 AND StrokeRunning AND StrokeRateSPM >= 220.0 AND StrokeRateSPM <= 260.0 AND OilFlow AND OilFlowLpm >= 4.0 AND OilFlowLpm <= 6.0 AND GaugeHome AND NOT GaugeInPosition;
StopMotionRequest := ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999));
CollapseStonesCmd := (v_state = 45) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ToolInBore AND NOT ToolHome AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND StrokeParked;
GaugeInsertCmd := (v_state = 65) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified;
GaugeRetractCmd := (v_state = 80) AND ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone;
GaugeExecute := (v_state = 70) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeInPosition AND NOT GaugeHome AND NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified;
GaugeAck := (v_state = 75);
GaugeAbort := (v_state = 999);
RequestedRecipe := 77;
RequestedGaugeRecipe := 78;
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
Quarantine := v_rejectLatched OR ((v_state = 999) AND v_cutEngaged);
UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND GaugeHome AND NOT GaugeInPosition AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND ClampOpen AND NOT ClampClosed AND HandlingPermission;

END_FUNCTION_BLOCK