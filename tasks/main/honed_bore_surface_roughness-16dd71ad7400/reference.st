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
    InspectReady : BOOL;
    InspectBusy : BOOL;
    InspectDone : BOOL;
    InspectAlarm : BOOL;
    InspectHeadHome : BOOL;
    InspectMethodQualified : BOOL;
    InspectCalibrationValid : BOOL;
    BoreDatumQualified : BOOL;
    InspectAccessQualified : BOOL;
    BoreCleanDryVerified : BOOL;
    InspectRecordComplete : BOOL;
    RoughnessCoverageComplete : BOOL;
    FilterSetupVerified : BOOL;
    OpticalCoverageComplete : BOOL;
    OpticalAccepted : BOOL;
    OpticalMethodQualified : BOOL;
    OpticalCalibrationValid : BOOL;
    WindowCleanVerified : BOOL;
    LightingVerified : BOOL;
    InspectRecipe : DINT;
    InspectFeature : DINT;
    RaUm : REAL;
    RzUm : REAL;
    EvaluationLengthMm : REAL;
    BoreTempC : REAL;
    MaxScratchWidthMm : REAL;
    MaxPitAreaMm2 : REAL;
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
    InspectExecute : BOOL;
    InspectAck : BOOL;
    InspectAbort : BOOL;
    InspectRequestedRecipe : DINT;
    InspectRequestedFeature : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    v_resetGuard : BOOL := FALSE;
    v_realMax : REAL;
    v_realMin : REAL;
    v_recover : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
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
    v_surfaceStarted : BOOL := FALSE;
    v_surfaceSeen : BOOL := FALSE;
    v_surfaceGood : BOOL := FALSE;
    v_surfaceCleared : BOOL := FALSE;
    v_surfaceReturned : BOOL := FALSE;
    v_opticalStarted : BOOL := FALSE;
    v_opticalSeen : BOOL := FALSE;
    v_opticalGood : BOOL := FALSE;
    v_opticalCleared : BOOL := FALSE;
    v_opticalReturned : BOOL := FALSE;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_realMax := 3.4028234663852886E38;
v_realMin := -3.4028234663852886E38;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;
v_recover := FALSE;

v_resetGuard := (SafetyOK AND DriveReady AND NOT DriveAlarm AND NOT UnitAlarm AND NOT GaugeAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND GaugeHome AND NOT GaugeInPosition AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND NOT InspectAlarm)
AND (StartBoreMm = StartBoreMm AND StartBoreMm <= v_realMax AND StartBoreMm >= v_realMin)
AND (SpindleRPM = SpindleRPM AND SpindleRPM <= v_realMax AND SpindleRPM >= v_realMin)
AND (StrokeRateSPM = StrokeRateSPM AND StrokeRateSPM <= v_realMax AND StrokeRateSPM >= v_realMin)
AND (OilFlowLpm = OilFlowLpm AND OilFlowLpm <= v_realMax AND OilFlowLpm >= v_realMin)
AND (PeakFeedForceN = PeakFeedForceN AND PeakFeedForceN <= v_realMax AND PeakFeedForceN >= v_realMin)
AND (FinalMinBoreMm = FinalMinBoreMm AND FinalMinBoreMm <= v_realMax AND FinalMinBoreMm >= v_realMin)
AND (FinalMaxBoreMm = FinalMaxBoreMm AND FinalMaxBoreMm <= v_realMax AND FinalMaxBoreMm >= v_realMin)
AND (RaUm = RaUm AND RaUm <= v_realMax AND RaUm >= v_realMin)
AND (RzUm = RzUm AND RzUm <= v_realMax AND RzUm >= v_realMin)
AND (EvaluationLengthMm = EvaluationLengthMm AND EvaluationLengthMm <= v_realMax AND EvaluationLengthMm >= v_realMin)
AND (BoreTempC = BoreTempC AND BoreTempC <= v_realMax AND BoreTempC >= v_realMin)
AND (MaxScratchWidthMm = MaxScratchWidthMm AND MaxScratchWidthMm <= v_realMax AND MaxScratchWidthMm >= v_realMin)
AND (MaxPitAreaMm2 = MaxPitAreaMm2 AND MaxPitAreaMm2 <= v_realMax AND MaxPitAreaMm2 >= v_realMin);

IF v_state = 999 THEN
    IF ResetCmd AND v_resetGuard THEN
        v_recover := TRUE;
        v_state := 0;
        v_error := 0;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_state := 999; v_error := 1;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_state := 999; v_error := 2;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_state := 999; v_error := 3;
    ELSIF (CycleMs <= 0 OR CycleMs > 100) THEN
        v_state := 999; v_error := 4;
    ELSIF (NOT (StartBoreMm = StartBoreMm)) OR (StartBoreMm > v_realMax) OR (StartBoreMm < v_realMin) THEN
        v_state := 999; v_error := 900;
    ELSIF (NOT (SpindleRPM = SpindleRPM)) OR (SpindleRPM > v_realMax) OR (SpindleRPM < v_realMin) THEN
        v_state := 999; v_error := 901;
    ELSIF (NOT (StrokeRateSPM = StrokeRateSPM)) OR (StrokeRateSPM > v_realMax) OR (StrokeRateSPM < v_realMin) THEN
        v_state := 999; v_error := 902;
    ELSIF (NOT (OilFlowLpm = OilFlowLpm)) OR (OilFlowLpm > v_realMax) OR (OilFlowLpm < v_realMin) THEN
        v_state := 999; v_error := 903;
    ELSIF (NOT (PeakFeedForceN = PeakFeedForceN)) OR (PeakFeedForceN > v_realMax) OR (PeakFeedForceN < v_realMin) THEN
        v_state := 999; v_error := 904;
    ELSIF (NOT (FinalMinBoreMm = FinalMinBoreMm)) OR (FinalMinBoreMm > v_realMax) OR (FinalMinBoreMm < v_realMin) THEN
        v_state := 999; v_error := 905;
    ELSIF (NOT (FinalMaxBoreMm = FinalMaxBoreMm)) OR (FinalMaxBoreMm > v_realMax) OR (FinalMaxBoreMm < v_realMin) THEN
        v_state := 999; v_error := 906;
    ELSIF (NOT (RaUm = RaUm)) OR (RaUm > v_realMax) OR (RaUm < v_realMin) THEN
        v_state := 999; v_error := 907;
    ELSIF (NOT (RzUm = RzUm)) OR (RzUm > v_realMax) OR (RzUm < v_realMin) THEN
        v_state := 999; v_error := 908;
    ELSIF (NOT (EvaluationLengthMm = EvaluationLengthMm)) OR (EvaluationLengthMm > v_realMax) OR (EvaluationLengthMm < v_realMin) THEN
        v_state := 999; v_error := 909;
    ELSIF (NOT (BoreTempC = BoreTempC)) OR (BoreTempC > v_realMax) OR (BoreTempC < v_realMin) THEN
        v_state := 999; v_error := 910;
    ELSIF (NOT (MaxScratchWidthMm = MaxScratchWidthMm)) OR (MaxScratchWidthMm > v_realMax) OR (MaxScratchWidthMm < v_realMin) THEN
        v_state := 999; v_error := 911;
    ELSIF (NOT (MaxPitAreaMm2 = MaxPitAreaMm2)) OR (MaxPitAreaMm2 > v_realMax) OR (MaxPitAreaMm2 < v_realMin) THEN
        v_state := 999; v_error := 912;
    ELSIF (NOT DriveReady OR DriveAlarm OR UnitAlarm OR GaugeAlarm) THEN
        v_state := 999; v_error := 5;
    ELSIF (ClampOpen AND ClampClosed) OR (ToolHome AND ToolInBore) OR (StonesCollapsed AND StonesExpanded) OR (SpindleStopped AND SpindleAtSpeed) OR (AxisStopped AND StrokeRunning) OR (GaugeHome AND GaugeInPosition) OR (UnitBusy AND UnitDone) OR (GaugeBusy AND GaugeDone) THEN
        v_state := 999; v_error := 6;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND (NOT WorkpiecePresent OR NOT (BlankQualified AND MaterialQualified AND FixtureQualified AND MandrelQualified AND AbrasiveQualified AND StrokeQualified AND GaugeQualified AND CalibrationValid AND GuardLocked AND OilQualified AND FilterReady)) THEN
        v_state := 999; v_error := 7;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
        v_state := 999; v_error := 8;
    ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (OilFlow AND OilFlowLpm >= 4.0 AND OilFlowLpm <= 6.0) THEN
        v_state := 999; v_error := 9;
    ELSIF ((v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND NOT (ToolInBore AND NOT ToolHome) THEN
        v_state := 999; v_error := 10;
    ELSIF ((v_state = 33) OR (v_state = 35)) AND UnitBusy AND NOT (SpindleAtSpeed AND NOT SpindleStopped AND SpindleRPM >= 550.0 AND SpindleRPM <= 650.0 AND StrokeRunning AND StrokeRateSPM >= 220.0 AND StrokeRateSPM <= 260.0) THEN
        v_state := 999; v_error := 11;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND NOT (SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0) THEN
        v_state := 999; v_error := 12;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND (NOT StonesCollapsed OR StonesExpanded) THEN
        v_state := 999; v_error := 13;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND NOT (ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded) THEN
        v_state := 999; v_error := 14;
    ELSIF NOT ((v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 999)) AND NOT (GaugeHome AND NOT GaugeInPosition) THEN
        v_state := 999; v_error := 15;
    ELSIF (UnitBusy AND NOT ((v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35))) OR (UnitDone AND NOT ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50))) THEN
        v_state := 999; v_error := 16;
    ELSIF ((v_state = 32) OR (v_state = 33) OR (v_state = 35)) AND NOT UnitBusy AND NOT UnitDone THEN
        v_state := 999; v_error := 17;
    ELSIF UnitDone AND (NOT RecordComplete OR NOT StrokeCoverageComplete OR ResultRecipe <> 77) THEN
        v_state := 999; v_error := 18;
    ELSIF NOT ((v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
        v_state := 999; v_error := 19;
    ELSIF (GaugeBusy AND NOT ((v_state = 70) OR (v_state = 72) OR (v_state = 75))) OR (GaugeDone AND NOT ((v_state = 72) OR (v_state = 75))) THEN
        v_state := 999; v_error := 20;
    ELSIF v_state = 72 AND NOT GaugeBusy AND NOT GaugeDone THEN
        v_state := 999; v_error := 21;
    ELSIF GaugeDone AND (NOT GaugeRecordComplete OR NOT GaugeCoverageComplete OR GaugeRecipe <> 78) THEN
        v_state := 999; v_error := 22;
    ELSIF ((v_state = 70) OR (v_state = 72) OR (v_state = 75)) AND (NOT GaugeInPosition OR GaugeHome) THEN
        v_state := 999; v_error := 23;
    ELSIF v_state = 35 AND UnitBusy AND (NOT StonesExpanded OR StonesCollapsed) THEN
        v_state := 999; v_error := 25;
    ELSIF ((v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND NOT (NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified) THEN
        v_state := 999; v_error := 26;
    ELSIF (StartBoreMm < 17.8 OR StartBoreMm > 18.2 OR SpindleRPM < 0.0 OR SpindleRPM > 700.0 OR StrokeRateSPM < 0.0 OR StrokeRateSPM > 300.0 OR OilFlowLpm < 0.0 OR OilFlowLpm > 8.0 OR PeakFeedForceN < 0.0 OR PeakFeedForceN > 500.0 OR FinalMinBoreMm < 17.8 OR FinalMaxBoreMm > 18.2 OR FinalMinBoreMm > FinalMaxBoreMm OR CompletedStrokes < 0 OR CompletedStrokes > 100 OR CuttingMs < 0 OR CuttingMs > 10000) THEN
        v_state := 999; v_error := 24;
    ELSIF InspectAlarm THEN
        v_state := 999; v_error := 801;
    ELSIF InspectBusy AND InspectDone THEN
        v_state := 999; v_error := 802;
    ELSIF InspectDone AND NOT ((v_state = 205) OR (v_state = 210)) THEN
        v_state := 999; v_error := 803;
    ELSIF v_state = 205 AND NOT InspectBusy AND NOT InspectDone THEN
        v_state := 999; v_error := 804;
    ELSIF InspectDone AND (NOT InspectRecordComplete OR InspectRecipe <> 79 OR (InspectFeature <> 1 AND NOT ((v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)))) THEN
        v_state := 999; v_error := 805;
    ELSIF InspectDone AND (((v_state = 205) OR (v_state = 210)) AND (NOT RoughnessCoverageComplete OR NOT FilterSetupVerified OR EvaluationLengthMm <> 4.0)) THEN
        v_state := 999; v_error := 806;
    ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220)) AND (NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) OR NOT (ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND GaugeHome AND NOT GaugeInPosition AND NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified) OR NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone) OR NOT (InspectMethodQualified AND InspectCalibrationValid AND BoreDatumQualified AND InspectAccessQualified) OR NOT (BoreCleanDryVerified AND BoreTempC >= 15.0 AND BoreTempC <= 30.0)) THEN
        v_state := 999; v_error := 807;
    ELSIF NOT ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 999)) AND NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome) THEN
        v_state := 999; v_error := 808;
    ELSIF (RaUm < 0.0 OR RaUm > 20.0 OR RzUm < 0.0 OR RzUm > 100.0 OR EvaluationLengthMm < 0.0 OR EvaluationLengthMm > 20.0 OR BoreTempC < 0.0 OR BoreTempC > 80.0 OR MaxScratchWidthMm < 0.0 OR MaxScratchWidthMm > 10.0 OR MaxPitAreaMm2 < 0.0 OR MaxPitAreaMm2 > 10.0) THEN
        v_state := 999; v_error := 809;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND BlankQualified AND MaterialQualified AND FixtureQualified AND MandrelQualified AND AbrasiveQualified AND StrokeQualified AND GaugeQualified AND CalibrationValid AND GuardLocked AND OilQualified AND FilterReady AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND NOT GaugeInPosition AND NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND StartBoreMm >= 17.95 AND StartBoreMm <= 17.97 AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectCalibrationValid AND BoreDatumQualified AND InspectAccessQualified THEN
                    v_state := 10;
                    v_retained := FALSE; v_oilSeen := FALSE; v_inserted := FALSE; v_cycleStarted := FALSE; v_motionSeen := FALSE; v_cutEngaged := FALSE; v_honeSeen := FALSE; v_honeGood := FALSE; v_stoppedVerified := FALSE; v_collapsedVerified := FALSE; v_honeCleared := FALSE; v_toolReturned := FALSE; v_oilCleared := FALSE; v_gaugePositioned := FALSE; v_gaugeStarted := FALSE; v_gaugeSeen := FALSE; v_gaugeGood := FALSE; v_gaugeCleared := FALSE; v_gaugeReturned := FALSE; v_rejectLatched := FALSE; v_surfaceStarted := FALSE; v_surfaceSeen := FALSE; v_surfaceGood := FALSE; v_surfaceCleared := FALSE; v_surfaceReturned := FALSE; v_opticalStarted := FALSE; v_opticalSeen := FALSE; v_opticalGood := FALSE; v_opticalCleared := FALSE; v_opticalReturned := FALSE;
                END_IF;
            10:
                IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                    v_state := 20; v_retained := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999; v_error := 110;
                END_IF;
            20:
                IF OilFlow AND OilFlowLpm >= 4.0 AND OilFlowLpm <= 6.0 THEN
                    v_state := 25; v_oilSeen := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999; v_error := 120;
                END_IF;
            25:
                IF ToolInBore AND NOT ToolHome AND AxisStopped AND StrokeParked THEN
                    v_state := 30; v_inserted := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999; v_error := 125;
                END_IF;
            30:
                IF UnitBusy THEN
                    v_state := 32; v_cycleStarted := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999; v_error := 130;
                END_IF;
            32:
                IF SpindleAtSpeed AND NOT SpindleStopped AND SpindleRPM >= 550.0 AND SpindleRPM <= 650.0 AND StrokeRunning AND StrokeRateSPM >= 220.0 AND StrokeRateSPM <= 260.0 THEN
                    v_state := 33; v_motionSeen := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999; v_error := 132;
                END_IF;
            33:
                IF StonesExpanded AND NOT StonesCollapsed THEN
                    v_state := 35; v_cutEngaged := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999; v_error := 133;
                END_IF;
            35:
                IF UnitDone AND NOT UnitBusy AND RecordAccepted AND CompletedStrokes >= 12 AND CompletedStrokes <= 20 AND CuttingMs >= 3000 AND CuttingMs <= 5000 AND PeakFeedForceN >= 180.0 AND PeakFeedForceN <= 220.0 THEN
                    v_state := 40; v_honeSeen := TRUE; v_honeGood := TRUE;
                ELSIF UnitDone AND NOT UnitBusy THEN
                    v_state := 40; v_honeSeen := TRUE; v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999; v_error := 135;
                END_IF;
            40:
                IF SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND StrokeParked THEN
                    v_state := 45; v_stoppedVerified := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999; v_error := 140;
                END_IF;
            45:
                IF StonesCollapsed AND NOT StonesExpanded THEN
                    v_state := 50; v_collapsedVerified := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999; v_error := 145;
                END_IF;
            50:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_state := 55; v_honeCleared := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999; v_error := 150;
                END_IF;
            55:
                IF ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND AxisStopped THEN
                    v_state := 60; v_toolReturned := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999; v_error := 155;
                END_IF;
            60:
                IF NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND v_rejectLatched THEN
                    v_state := 85; v_oilCleared := TRUE;
                ELSIF NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND v_honeGood AND NOT v_rejectLatched THEN
                    v_state := 65; v_oilCleared := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999; v_error := 160;
                END_IF;
            65:
                IF GaugeInPosition AND NOT GaugeHome THEN
                    v_state := 70; v_gaugePositioned := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999; v_error := 165;
                END_IF;
            70:
                IF GaugeBusy THEN
                    v_state := 72; v_gaugeStarted := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999; v_error := 170;
                END_IF;
            72:
                IF GaugeDone AND NOT GaugeBusy AND FinalMinBoreMm >= 18.0 AND FinalMaxBoreMm <= 18.01 THEN
                    v_state := 75; v_gaugeSeen := TRUE; v_gaugeGood := TRUE;
                ELSIF GaugeDone AND NOT GaugeBusy THEN
                    v_state := 75; v_gaugeSeen := TRUE; v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999; v_error := 172;
                END_IF;
            75:
                IF GaugeReady AND NOT GaugeBusy AND NOT GaugeDone THEN
                    v_state := 80; v_gaugeCleared := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999; v_error := 175;
                END_IF;
            80:
                IF GaugeHome AND NOT GaugeInPosition AND v_rejectLatched THEN
                    v_state := 85; v_gaugeReturned := TRUE;
                ELSIF GaugeHome AND NOT GaugeInPosition AND v_gaugeGood AND NOT v_rejectLatched THEN
                    v_state := 200; v_gaugeReturned := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999; v_error := 180;
                END_IF;
            85:
                IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
                    v_state := 91; v_retained := FALSE;
                ELSIF ClampOpen AND NOT ClampClosed AND v_honeGood AND v_gaugeGood AND NOT v_rejectLatched AND v_surfaceGood THEN
                    v_state := 90; v_retained := FALSE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_state := 999; v_error := 185;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_state := 0;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_state := 0;
                END_IF;
            200:
                IF InspectBusy THEN
                    v_state := 205; v_surfaceStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999; v_error := 300;
                END_IF;
            205:
                IF InspectDone AND NOT InspectBusy AND RaUm <= 0.4 AND RzUm <= 2.5 THEN
                    v_state := 210; v_surfaceSeen := TRUE; v_surfaceGood := TRUE;
                ELSIF InspectDone AND NOT InspectBusy THEN
                    v_state := 210; v_surfaceSeen := TRUE; v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999; v_error := 305;
                END_IF;
            210:
                IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                    v_state := 220; v_surfaceCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999; v_error := 310;
                END_IF;
            220:
                IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome THEN
                    v_state := 85; v_surfaceReturned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999; v_error := 320;
                END_IF;
        END_CASE;
    END_IF;
END_IF;

IF v_recover THEN
    v_retained := FALSE; v_oilSeen := FALSE; v_inserted := FALSE; v_cycleStarted := FALSE; v_motionSeen := FALSE; v_cutEngaged := FALSE; v_honeSeen := FALSE; v_honeGood := FALSE; v_stoppedVerified := FALSE; v_collapsedVerified := FALSE; v_honeCleared := FALSE; v_toolReturned := FALSE; v_oilCleared := FALSE; v_gaugePositioned := FALSE; v_gaugeStarted := FALSE; v_gaugeSeen := FALSE; v_gaugeGood := FALSE; v_gaugeCleared := FALSE; v_gaugeReturned := FALSE; v_rejectLatched := FALSE; v_surfaceStarted := FALSE; v_surfaceSeen := FALSE; v_surfaceGood := FALSE; v_surfaceCleared := FALSE; v_surfaceReturned := FALSE; v_opticalStarted := FALSE; v_opticalSeen := FALSE; v_opticalGood := FALSE; v_opticalCleared := FALSE; v_opticalReturned := FALSE;
    v_recover := FALSE;
END_IF;

IF v_state <> v_oldState THEN
    v_elapsedMs := 0;
    IF v_state = 90 THEN
        v_goodCount := v_goodCount + 1;
    ELSIF v_state = 91 THEN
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
ClampCloseCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80)) OR ((v_state = 999) AND v_retained AND NOT ClampOpen)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220));
ClampOpenCmd := (v_state = 85) AND ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND GaugeHome AND NOT GaugeInPosition AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND HandlingPermission AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
OilCmd := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) OR ((v_state = 999) AND ToolInBore);
InsertToolCmd := (v_state = 25) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND FixtureQualified AND MandrelQualified AND AbrasiveQualified AND StrokeQualified AND GaugeQualified AND CalibrationValid AND GuardLocked AND OilQualified AND FilterReady AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND StonesCollapsed AND NOT StonesExpanded AND OilFlow AND OilFlowLpm >= 4.0 AND OilFlowLpm <= 6.0 AND GaugeHome AND NOT GaugeInPosition AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
RetractToolCmd := (v_state = 55) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND StrokeParked AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND OilFlow AND OilFlowLpm >= 4.0 AND OilFlowLpm <= 6.0 AND GaugeHome AND NOT GaugeInPosition AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
MotionAbort := (v_state = 999);
UnitExecute := (v_state = 30) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND FixtureQualified AND MandrelQualified AND AbrasiveQualified AND StrokeQualified AND GaugeQualified AND CalibrationValid AND GuardLocked AND OilQualified AND FilterReady AND ToolInBore AND NOT ToolHome AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND StonesCollapsed AND NOT StonesExpanded AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND OilFlow AND OilFlowLpm >= 4.0 AND OilFlowLpm <= 6.0 AND GaugeHome AND NOT GaugeInPosition AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
UnitAck := (v_state = 50);
UnitAbort := (v_state = 999);
FeedPermit := (((v_state = 33) OR (v_state = 35)) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND FixtureQualified AND MandrelQualified AND AbrasiveQualified AND StrokeQualified AND GaugeQualified AND CalibrationValid AND GuardLocked AND OilQualified AND FilterReady AND ToolInBore AND NOT ToolHome AND SpindleAtSpeed AND NOT SpindleStopped AND SpindleRPM >= 550.0 AND SpindleRPM <= 650.0 AND StrokeRunning AND StrokeRateSPM >= 220.0 AND StrokeRateSPM <= 260.0 AND OilFlow AND OilFlowLpm >= 4.0 AND OilFlowLpm <= 6.0 AND GaugeHome AND NOT GaugeInPosition) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
StopMotionRequest := ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220));
CollapseStonesCmd := (v_state = 45) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ToolInBore AND NOT ToolHome AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND StrokeParked AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
GaugeInsertCmd := (v_state = 65) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
GaugeRetractCmd := (v_state = 80) AND ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone;
GaugeExecute := (v_state = 70) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeInPosition AND NOT GaugeHome AND NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
GaugeAck := (v_state = 75);
GaugeAbort := (v_state = 999);
RequestedRecipe := 77;
RequestedGaugeRecipe := 78;
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
Quarantine := v_rejectLatched OR ((v_state = 999) AND v_cutEngaged);
UnloadPermit := (((v_state = 90) OR (v_state = 91)) AND ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND GaugeHome AND NOT GaugeInPosition AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND ClampOpen AND NOT ClampClosed AND HandlingPermission) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
InspectExecute := (v_state = 200) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND GaugeHome AND NOT GaugeInPosition AND NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectCalibrationValid AND BoreDatumQualified AND InspectAccessQualified AND BoreCleanDryVerified AND BoreTempC >= 15.0 AND BoreTempC <= 30.0;
InspectAck := (v_state = 210);
InspectAbort := (v_state = 999);
InspectRequestedRecipe := 79;
IF ((v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) THEN
    InspectRequestedFeature := 2;
ELSE
    InspectRequestedFeature := 1;
END_IF;

END_FUNCTION_BLOCK