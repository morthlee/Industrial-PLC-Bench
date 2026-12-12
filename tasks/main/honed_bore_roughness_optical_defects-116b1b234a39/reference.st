FUNCTION_BLOCK User_RisingEdge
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
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_faultTriggered : BOOL;
    v_faultCode : DINT;
    v_newState : DINT;
    v_transitionFound : BOOL;
    v_recovered : BOOL;
    v_Retained : BOOL := FALSE;
    v_OilSeen : BOOL := FALSE;
    v_Inserted : BOOL := FALSE;
    v_CycleStarted : BOOL := FALSE;
    v_MotionSeen : BOOL := FALSE;
    v_CutEngaged : BOOL := FALSE;
    v_HoneSeen : BOOL := FALSE;
    v_HoneGood : BOOL := FALSE;
    v_StoppedVerified : BOOL := FALSE;
    v_CollapsedVerified : BOOL := FALSE;
    v_HoneCleared : BOOL := FALSE;
    v_ToolReturned : BOOL := FALSE;
    v_OilCleared : BOOL := FALSE;
    v_GaugePositioned : BOOL := FALSE;
    v_GaugeStarted : BOOL := FALSE;
    v_GaugeSeen : BOOL := FALSE;
    v_GaugeGood : BOOL := FALSE;
    v_GaugeCleared : BOOL := FALSE;
    v_GaugeReturned : BOOL := FALSE;
    v_RejectLatched : BOOL := FALSE;
    v_SurfaceStarted : BOOL := FALSE;
    v_SurfaceSeen : BOOL := FALSE;
    v_SurfaceGood : BOOL := FALSE;
    v_SurfaceCleared : BOOL := FALSE;
    v_SurfaceReturned : BOOL := FALSE;
    v_OpticalStarted : BOOL := FALSE;
    v_OpticalSeen : BOOL := FALSE;
    v_OpticalGood : BOOL := FALSE;
    v_OpticalCleared : BOOL := FALSE;
    v_OpticalReturned : BOOL := FALSE;
    fb_edge : User_RisingEdge;
    v_expectedFeature : DINT;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

IF ((v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) THEN
    v_expectedFeature := 2;
ELSE
    v_expectedFeature := 1;
END_IF;

v_faultTriggered := FALSE;
v_faultCode := 0;
v_newState := v_state;
v_transitionFound := FALSE;
v_recovered := FALSE;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND DriveReady AND NOT DriveAlarm AND NOT UnitAlarm AND NOT GaugeAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND GaugeHome AND NOT GaugeInPosition AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND NOT InspectAlarm) AND (StartBoreMm = StartBoreMm AND StartBoreMm <= 3.4028234663852886e38 AND StartBoreMm >= -3.4028234663852886e38) AND (SpindleRPM = SpindleRPM AND SpindleRPM <= 3.4028234663852886e38 AND SpindleRPM >= -3.4028234663852886e38) AND (StrokeRateSPM = StrokeRateSPM AND StrokeRateSPM <= 3.4028234663852886e38 AND StrokeRateSPM >= -3.4028234663852886e38) AND (OilFlowLpm = OilFlowLpm AND OilFlowLpm <= 3.4028234663852886e38 AND OilFlowLpm >= -3.4028234663852886e38) AND (PeakFeedForceN = PeakFeedForceN AND PeakFeedForceN <= 3.4028234663852886e38 AND PeakFeedForceN >= -3.4028234663852886e38) AND (FinalMinBoreMm = FinalMinBoreMm AND FinalMinBoreMm <= 3.4028234663852886e38 AND FinalMinBoreMm >= -3.4028234663852886e38) AND (FinalMaxBoreMm = FinalMaxBoreMm AND FinalMaxBoreMm <= 3.4028234663852886e38 AND FinalMaxBoreMm >= -3.4028234663852886e38) AND (RaUm = RaUm AND RaUm <= 3.4028234663852886e38 AND RaUm >= -3.4028234663852886e38) AND (RzUm = RzUm AND RzUm <= 3.4028234663852886e38 AND RzUm >= -3.4028234663852886e38) AND (EvaluationLengthMm = EvaluationLengthMm AND EvaluationLengthMm <= 3.4028234663852886e38 AND EvaluationLengthMm >= -3.4028234663852886e38) AND (BoreTempC = BoreTempC AND BoreTempC <= 3.4028234663852886e38 AND BoreTempC >= -3.4028234663852886e38) AND (MaxScratchWidthMm = MaxScratchWidthMm AND MaxScratchWidthMm <= 3.4028234663852886e38 AND MaxScratchWidthMm >= -3.4028234663852886e38) AND (MaxPitAreaMm2 = MaxPitAreaMm2 AND MaxPitAreaMm2 <= 3.4028234663852886e38 AND MaxPitAreaMm2 >= -3.4028234663852886e38);
    
    IF ResetCmd AND v_resetGuard THEN
        v_recovered := TRUE;
        v_Retained := FALSE;
        v_OilSeen := FALSE;
        v_Inserted := FALSE;
        v_CycleStarted := FALSE;
        v_MotionSeen := FALSE;
        v_CutEngaged := FALSE;
        v_HoneSeen := FALSE;
        v_HoneGood := FALSE;
        v_StoppedVerified := FALSE;
        v_CollapsedVerified := FALSE;
        v_HoneCleared := FALSE;
        v_ToolReturned := FALSE;
        v_OilCleared := FALSE;
        v_GaugePositioned := FALSE;
        v_GaugeStarted := FALSE;
        v_GaugeSeen := FALSE;
        v_GaugeGood := FALSE;
        v_GaugeCleared := FALSE;
        v_GaugeReturned := FALSE;
        v_RejectLatched := FALSE;
        v_SurfaceStarted := FALSE;
        v_SurfaceSeen := FALSE;
        v_SurfaceGood := FALSE;
        v_SurfaceCleared := FALSE;
        v_SurfaceReturned := FALSE;
        v_OpticalStarted := FALSE;
        v_OpticalSeen := FALSE;
        v_OpticalGood := FALSE;
        v_OpticalCleared := FALSE;
        v_OpticalReturned := FALSE;
        v_newState := 0;
        v_error := 0;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_faultTriggered := TRUE;
        v_faultCode := 1;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 2;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 3;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 4;
    ELSIF NOT (StartBoreMm = StartBoreMm AND StartBoreMm <= 3.4028234663852886e38 AND StartBoreMm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 900;
    ELSIF NOT (SpindleRPM = SpindleRPM AND SpindleRPM <= 3.4028234663852886e38 AND SpindleRPM >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 901;
    ELSIF NOT (StrokeRateSPM = StrokeRateSPM AND StrokeRateSPM <= 3.4028234663852886e38 AND StrokeRateSPM >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 902;
    ELSIF NOT (OilFlowLpm = OilFlowLpm AND OilFlowLpm <= 3.4028234663852886e38 AND OilFlowLpm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 903;
    ELSIF NOT (PeakFeedForceN = PeakFeedForceN AND PeakFeedForceN <= 3.4028234663852886e38 AND PeakFeedForceN >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 904;
    ELSIF NOT (FinalMinBoreMm = FinalMinBoreMm AND FinalMinBoreMm <= 3.4028234663852886e38 AND FinalMinBoreMm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 905;
    ELSIF NOT (FinalMaxBoreMm = FinalMaxBoreMm AND FinalMaxBoreMm <= 3.4028234663852886e38 AND FinalMaxBoreMm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 906;
    ELSIF NOT (RaUm = RaUm AND RaUm <= 3.4028234663852886e38 AND RaUm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 907;
    ELSIF NOT (RzUm = RzUm AND RzUm <= 3.4028234663852886e38 AND RzUm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 908;
    ELSIF NOT (EvaluationLengthMm = EvaluationLengthMm AND EvaluationLengthMm <= 3.4028234663852886e38 AND EvaluationLengthMm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 909;
    ELSIF NOT (BoreTempC = BoreTempC AND BoreTempC <= 3.4028234663852886e38 AND BoreTempC >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 910;
    ELSIF NOT (MaxScratchWidthMm = MaxScratchWidthMm AND MaxScratchWidthMm <= 3.4028234663852886e38 AND MaxScratchWidthMm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 911;
    ELSIF NOT (MaxPitAreaMm2 = MaxPitAreaMm2 AND MaxPitAreaMm2 <= 3.4028234663852886e38 AND MaxPitAreaMm2 >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 912;
    ELSIF (NOT DriveReady) OR DriveAlarm OR UnitAlarm OR GaugeAlarm THEN
        v_faultTriggered := TRUE;
        v_faultCode := 5;
    ELSIF (ClampOpen AND ClampClosed) OR (ToolHome AND ToolInBore) OR (StonesCollapsed AND StonesExpanded) OR (SpindleStopped AND SpindleAtSpeed) OR (AxisStopped AND StrokeRunning) OR (GaugeHome AND GaugeInPosition) OR (UnitBusy AND UnitDone) OR (GaugeBusy AND GaugeDone) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 6;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND (NOT WorkpiecePresent OR NOT (BlankQualified AND MaterialQualified AND FixtureQualified AND MandrelQualified AND AbrasiveQualified AND StrokeQualified AND GaugeQualified AND CalibrationValid AND GuardLocked AND OilQualified AND FilterReady)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 7;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 8;
    ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (OilFlow AND OilFlowLpm >= 4.0 AND OilFlowLpm <= 6.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 9;
    ELSIF ((v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND NOT (ToolInBore AND NOT ToolHome) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 10;
    ELSIF ((v_state = 33) OR (v_state = 35)) AND UnitBusy AND NOT (SpindleAtSpeed AND NOT SpindleStopped AND SpindleRPM >= 550.0 AND SpindleRPM <= 650.0 AND StrokeRunning AND StrokeRateSPM >= 220.0 AND StrokeRateSPM <= 260.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 11;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND NOT (SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 12;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND (NOT StonesCollapsed OR StonesExpanded) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 13;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND NOT (ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 14;
    ELSIF NOT ((v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 999)) AND NOT (GaugeHome AND NOT GaugeInPosition) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 15;
    ELSIF (UnitBusy AND NOT ((v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35))) OR (UnitDone AND NOT ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 16;
    ELSIF ((v_state = 32) OR (v_state = 33) OR (v_state = 35)) AND NOT UnitBusy AND NOT UnitDone THEN
        v_faultTriggered := TRUE;
        v_faultCode := 17;
    ELSIF UnitDone AND (NOT RecordComplete OR NOT StrokeCoverageComplete OR ResultRecipe <> 77) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 18;
    ELSIF NOT ((v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 19;
    ELSIF (GaugeBusy AND NOT ((v_state = 70) OR (v_state = 72) OR (v_state = 75))) OR (GaugeDone AND NOT ((v_state = 72) OR (v_state = 75))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 20;
    ELSIF (v_state = 72) AND NOT GaugeBusy AND NOT GaugeDone THEN
        v_faultTriggered := TRUE;
        v_faultCode := 21;
    ELSIF GaugeDone AND (NOT GaugeRecordComplete OR NOT GaugeCoverageComplete OR GaugeRecipe <> 78) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 22;
    ELSIF ((v_state = 70) OR (v_state = 72) OR (v_state = 75)) AND (NOT GaugeInPosition OR GaugeHome) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 23;
    ELSIF (v_state = 35) AND UnitBusy AND (NOT StonesExpanded OR StonesCollapsed) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 25;
    ELSIF ((v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND NOT (NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 26;
    ELSIF (StartBoreMm < 17.8) OR (StartBoreMm > 18.2) OR (SpindleRPM < 0.0) OR (SpindleRPM > 700.0) OR (StrokeRateSPM < 0.0) OR (StrokeRateSPM > 300.0) OR (OilFlowLpm < 0.0) OR (OilFlowLpm > 8.0) OR (PeakFeedForceN < 0.0) OR (PeakFeedForceN > 500.0) OR (FinalMinBoreMm < 17.8) OR (FinalMaxBoreMm > 18.2) OR (FinalMinBoreMm > FinalMaxBoreMm) OR (CompletedStrokes < 0) OR (CompletedStrokes > 100) OR (CuttingMs < 0) OR (CuttingMs > 10000) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 24;
    ELSIF InspectAlarm THEN
        v_faultTriggered := TRUE;
        v_faultCode := 801;
    ELSIF InspectBusy AND InspectDone THEN
        v_faultTriggered := TRUE;
        v_faultCode := 802;
    ELSIF InspectDone AND NOT ((v_state = 205) OR (v_state = 210) OR (v_state = 235) OR (v_state = 240)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 803;
    ELSIF ((v_state = 205) OR (v_state = 235)) AND NOT InspectBusy AND NOT InspectDone THEN
        v_faultTriggered := TRUE;
        v_faultCode := 804;
    ELSIF InspectDone AND (NOT InspectRecordComplete OR InspectRecipe <> 79 OR (InspectFeature <> v_expectedFeature)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 805;
    ELSIF InspectDone AND ((((v_state = 205) OR (v_state = 210)) AND (NOT RoughnessCoverageComplete OR NOT FilterSetupVerified OR EvaluationLengthMm <> 4.0)) OR (((v_state = 235) OR (v_state = 240)) AND NOT OpticalCoverageComplete)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 806;
    ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) AND (NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) OR NOT (ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND GaugeHome AND NOT GaugeInPosition AND NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified) OR NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone) OR NOT (InspectMethodQualified AND InspectCalibrationValid AND BoreDatumQualified AND InspectAccessQualified) OR NOT (BoreCleanDryVerified AND BoreTempC >= 15.0 AND BoreTempC <= 30.0)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 807;
    ELSIF NOT ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250) OR (v_state = 999)) AND NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 808;
    ELSIF (RaUm < 0.0) OR (RaUm > 20.0) OR (RzUm < 0.0) OR (RzUm > 100.0) OR (EvaluationLengthMm < 0.0) OR (EvaluationLengthMm > 20.0) OR (BoreTempC < 0.0) OR (BoreTempC > 80.0) OR (MaxScratchWidthMm < 0.0) OR (MaxScratchWidthMm > 10.0) OR (MaxPitAreaMm2 < 0.0) OR (MaxPitAreaMm2 > 10.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 809;
    ELSIF ((v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) AND NOT (OpticalMethodQualified AND OpticalCalibrationValid AND WindowCleanVerified AND LightingVerified) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 810;
    END_IF;

    IF v_faultTriggered THEN
        v_newState := 999;
        v_error := v_faultCode;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND BlankQualified AND MaterialQualified AND FixtureQualified AND MandrelQualified AND AbrasiveQualified AND StrokeQualified AND GaugeQualified AND CalibrationValid AND GuardLocked AND OilQualified AND FilterReady AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND NOT GaugeInPosition AND NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND StartBoreMm >= 17.95 AND StartBoreMm <= 17.97 AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectCalibrationValid AND BoreDatumQualified AND InspectAccessQualified AND OpticalMethodQualified AND OpticalCalibrationValid AND WindowCleanVerified AND LightingVerified THEN
                    v_newState := 10;
                    v_transitionFound := TRUE;
                    v_Retained := FALSE;
                    v_OilSeen := FALSE;
                    v_Inserted := FALSE;
                    v_CycleStarted := FALSE;
                    v_MotionSeen := FALSE;
                    v_CutEngaged := FALSE;
                    v_HoneSeen := FALSE;
                    v_HoneGood := FALSE;
                    v_StoppedVerified := FALSE;
                    v_CollapsedVerified := FALSE;
                    v_HoneCleared := FALSE;
                    v_ToolReturned := FALSE;
                    v_OilCleared := FALSE;
                    v_GaugePositioned := FALSE;
                    v_GaugeStarted := FALSE;
                    v_GaugeSeen := FALSE;
                    v_GaugeGood := FALSE;
                    v_GaugeCleared := FALSE;
                    v_GaugeReturned := FALSE;
                    v_RejectLatched := FALSE;
                    v_SurfaceStarted := FALSE;
                    v_SurfaceSeen := FALSE;
                    v_SurfaceGood := FALSE;
                    v_SurfaceCleared := FALSE;
                    v_SurfaceReturned := FALSE;
                    v_OpticalStarted := FALSE;
                    v_OpticalSeen := FALSE;
                    v_OpticalGood := FALSE;
                    v_OpticalCleared := FALSE;
                    v_OpticalReturned := FALSE;
                END_IF;
            10:
                IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                    v_newState := 20;
                    v_transitionFound := TRUE;
                    v_Retained := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_newState := 999;
                    v_error := 110;
                    v_transitionFound := TRUE;
                END_IF;
            20:
                IF OilFlow AND OilFlowLpm >= 4.0 AND OilFlowLpm <= 6.0 THEN
                    v_newState := 25;
                    v_transitionFound := TRUE;
                    v_OilSeen := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_newState := 999;
                    v_error := 120;
                    v_transitionFound := TRUE;
                END_IF;
            25:
                IF ToolInBore AND NOT ToolHome AND AxisStopped AND StrokeParked THEN
                    v_newState := 30;
                    v_transitionFound := TRUE;
                    v_Inserted := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_newState := 999;
                    v_error := 125;
                    v_transitionFound := TRUE;
                END_IF;
            30:
                IF UnitBusy THEN
                    v_newState := 32;
                    v_transitionFound := TRUE;
                    v_CycleStarted := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_newState := 999;
                    v_error := 130;
                    v_transitionFound := TRUE;
                END_IF;
            32:
                IF SpindleAtSpeed AND NOT SpindleStopped AND SpindleRPM >= 550.0 AND SpindleRPM <= 650.0 AND StrokeRunning AND StrokeRateSPM >= 220.0 AND StrokeRateSPM <= 260.0 THEN
                    v_newState := 33;
                    v_transitionFound := TRUE;
                    v_MotionSeen := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_newState := 999;
                    v_error := 132;
                    v_transitionFound := TRUE;
                END_IF;
            33:
                IF StonesExpanded AND NOT StonesCollapsed THEN
                    v_newState := 35;
                    v_transitionFound := TRUE;
                    v_CutEngaged := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_newState := 999;
                    v_error := 133;
                    v_transitionFound := TRUE;
                END_IF;
            35:
                IF UnitDone AND NOT UnitBusy AND RecordAccepted AND CompletedStrokes >= 12 AND CompletedStrokes <= 20 AND CuttingMs >= 3000 AND CuttingMs <= 5000 AND PeakFeedForceN >= 180.0 AND PeakFeedForceN <= 220.0 THEN
                    v_newState := 40;
                    v_transitionFound := TRUE;
                    v_HoneSeen := TRUE;
                    v_HoneGood := TRUE;
                ELSIF UnitDone AND NOT UnitBusy THEN
                    v_newState := 40;
                    v_transitionFound := TRUE;
                    v_HoneSeen := TRUE;
                    v_RejectLatched := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_newState := 999;
                    v_error := 135;
                    v_transitionFound := TRUE;
                END_IF;
            40:
                IF SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND StrokeParked THEN
                    v_newState := 45;
                    v_transitionFound := TRUE;
                    v_StoppedVerified := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_newState := 999;
                    v_error := 140;
                    v_transitionFound := TRUE;
                END_IF;
            45:
                IF StonesCollapsed AND NOT StonesExpanded THEN
                    v_newState := 50;
                    v_transitionFound := TRUE;
                    v_CollapsedVerified := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_newState := 999;
                    v_error := 145;
                    v_transitionFound := TRUE;
                END_IF;
            50:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_newState := 55;
                    v_transitionFound := TRUE;
                    v_HoneCleared := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_newState := 999;
                    v_error := 150;
                    v_transitionFound := TRUE;
                END_IF;
            55:
                IF ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND AxisStopped THEN
                    v_newState := 60;
                    v_transitionFound := TRUE;
                    v_ToolReturned := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_newState := 999;
                    v_error := 155;
                    v_transitionFound := TRUE;
                END_IF;
            60:
                IF NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND v_RejectLatched THEN
                    v_newState := 85;
                    v_transitionFound := TRUE;
                    v_OilCleared := TRUE;
                ELSIF NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND v_HoneGood AND NOT v_RejectLatched THEN
                    v_newState := 65;
                    v_transitionFound := TRUE;
                    v_OilCleared := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_newState := 999;
                    v_error := 160;
                    v_transitionFound := TRUE;
                END_IF;
            65:
                IF GaugeInPosition AND NOT GaugeHome THEN
                    v_newState := 70;
                    v_transitionFound := TRUE;
                    v_GaugePositioned := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_newState := 999;
                    v_error := 165;
                    v_transitionFound := TRUE;
                END_IF;
            70:
                IF GaugeBusy THEN
                    v_newState := 72;
                    v_transitionFound := TRUE;
                    v_GaugeStarted := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_newState := 999;
                    v_error := 170;
                    v_transitionFound := TRUE;
                END_IF;
            72:
                IF GaugeDone AND NOT GaugeBusy AND FinalMinBoreMm >= 18.0 AND FinalMaxBoreMm <= 18.01 THEN
                    v_newState := 75;
                    v_transitionFound := TRUE;
                    v_GaugeSeen := TRUE;
                    v_GaugeGood := TRUE;
                ELSIF GaugeDone AND NOT GaugeBusy THEN
                    v_newState := 75;
                    v_transitionFound := TRUE;
                    v_GaugeSeen := TRUE;
                    v_RejectLatched := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_newState := 999;
                    v_error := 172;
                    v_transitionFound := TRUE;
                END_IF;
            75:
                IF GaugeReady AND NOT GaugeBusy AND NOT GaugeDone THEN
                    v_newState := 80;
                    v_transitionFound := TRUE;
                    v_GaugeCleared := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_newState := 999;
                    v_error := 175;
                    v_transitionFound := TRUE;
                END_IF;
            80:
                IF GaugeHome AND NOT GaugeInPosition AND v_RejectLatched THEN
                    v_newState := 85;
                    v_transitionFound := TRUE;
                    v_GaugeReturned := TRUE;
                ELSIF GaugeHome AND NOT GaugeInPosition AND v_GaugeGood AND NOT v_RejectLatched THEN
                    v_newState := 200;
                    v_transitionFound := TRUE;
                    v_GaugeReturned := TRUE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_newState := 999;
                    v_error := 180;
                    v_transitionFound := TRUE;
                END_IF;
            85:
                IF ClampOpen AND NOT ClampClosed AND v_RejectLatched THEN
                    v_newState := 91;
                    v_transitionFound := TRUE;
                    v_Retained := FALSE;
                ELSIF ClampOpen AND NOT ClampClosed AND v_HoneGood AND v_GaugeGood AND NOT v_RejectLatched AND v_SurfaceGood AND v_OpticalGood THEN
                    v_newState := 90;
                    v_transitionFound := TRUE;
                    v_Retained := FALSE;
                ELSIF v_elapsedMs >= 6000 THEN
                    v_newState := 999;
                    v_error := 185;
                    v_transitionFound := TRUE;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_newState := 0;
                    v_transitionFound := TRUE;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_newState := 0;
                    v_transitionFound := TRUE;
                END_IF;
            200:
                IF InspectBusy THEN
                    v_newState := 205;
                    v_transitionFound := TRUE;
                    v_SurfaceStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 300;
                    v_transitionFound := TRUE;
                END_IF;
            205:
                IF InspectDone AND NOT InspectBusy AND RaUm <= 0.4 AND RzUm <= 2.5 THEN
                    v_newState := 210;
                    v_transitionFound := TRUE;
                    v_SurfaceSeen := TRUE;
                    v_SurfaceGood := TRUE;
                ELSIF InspectDone AND NOT InspectBusy THEN
                    v_newState := 210;
                    v_transitionFound := TRUE;
                    v_SurfaceSeen := TRUE;
                    v_RejectLatched := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 305;
                    v_transitionFound := TRUE;
                END_IF;
            210:
                IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                    v_newState := 220;
                    v_transitionFound := TRUE;
                    v_SurfaceCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 310;
                    v_transitionFound := TRUE;
                END_IF;
            220:
                IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND v_RejectLatched THEN
                    v_newState := 85;
                    v_transitionFound := TRUE;
                    v_SurfaceReturned := TRUE;
                ELSIF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND v_SurfaceGood AND NOT v_RejectLatched THEN
                    v_newState := 230;
                    v_transitionFound := TRUE;
                    v_SurfaceReturned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 320;
                    v_transitionFound := TRUE;
                END_IF;
            230:
                IF InspectBusy THEN
                    v_newState := 235;
                    v_transitionFound := TRUE;
                    v_OpticalStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 330;
                    v_transitionFound := TRUE;
                END_IF;
            235:
                IF InspectDone AND NOT InspectBusy AND OpticalAccepted AND MaxScratchWidthMm <= 0.2 AND MaxPitAreaMm2 <= 0.05 THEN
                    v_newState := 240;
                    v_transitionFound := TRUE;
                    v_OpticalSeen := TRUE;
                    v_OpticalGood := TRUE;
                ELSIF InspectDone AND NOT InspectBusy THEN
                    v_newState := 240;
                    v_transitionFound := TRUE;
                    v_OpticalSeen := TRUE;
                    v_RejectLatched := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 335;
                    v_transitionFound := TRUE;
                END_IF;
            240:
                IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                    v_newState := 250;
                    v_transitionFound := TRUE;
                    v_OpticalCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 340;
                    v_transitionFound := TRUE;
                END_IF;
            250:
                IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome THEN
                    v_newState := 85;
                    v_transitionFound := TRUE;
                    v_OpticalReturned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 350;
                    v_transitionFound := TRUE;
                END_IF;
        END_CASE;
    END_IF;
END_IF;

v_state := v_newState;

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

ClampCloseCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80)) OR ((v_state = 999) AND v_Retained AND NOT ClampOpen)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250));

ClampOpenCmd := (v_state = 85) AND ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND GaugeHome AND NOT GaugeInPosition AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND HandlingPermission AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;

OilCmd := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 33) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) OR ((v_state = 999) AND ToolInBore);

InsertToolCmd := (v_state = 25) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND FixtureQualified AND MandrelQualified AND AbrasiveQualified AND StrokeQualified AND GaugeQualified AND CalibrationValid AND GuardLocked AND OilQualified AND FilterReady AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND StonesCollapsed AND NOT StonesExpanded AND OilFlow AND OilFlowLpm >= 4.0 AND OilFlowLpm <= 6.0 AND GaugeHome AND NOT GaugeInPosition AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;

RetractToolCmd := (v_state = 55) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND StrokeParked AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND OilFlow AND OilFlowLpm >= 4.0 AND OilFlowLpm <= 6.0 AND GaugeHome AND NOT GaugeInPosition AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;

MotionAbort := (v_state = 999);

UnitExecute := (v_state = 30) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND FixtureQualified AND MandrelQualified AND AbrasiveQualified AND StrokeQualified AND GaugeQualified AND CalibrationValid AND GuardLocked AND OilQualified AND FilterReady AND ToolInBore AND NOT ToolHome AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND StonesCollapsed AND NOT StonesExpanded AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND OilFlow AND OilFlowLpm >= 4.0 AND OilFlowLpm <= 6.0 AND GaugeHome AND NOT GaugeInPosition AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;

UnitAck := (v_state = 50);

UnitAbort := (v_state = 999);

FeedPermit := (((v_state = 33) OR (v_state = 35)) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND FixtureQualified AND MandrelQualified AND AbrasiveQualified AND StrokeQualified AND GaugeQualified AND CalibrationValid AND GuardLocked AND OilQualified AND FilterReady AND ToolInBore AND NOT ToolHome AND SpindleAtSpeed AND NOT SpindleStopped AND SpindleRPM >= 550.0 AND SpindleRPM <= 650.0 AND StrokeRunning AND StrokeRateSPM >= 220.0 AND StrokeRateSPM <= 260.0 AND OilFlow AND OilFlowLpm >= 4.0 AND OilFlowLpm <= 6.0 AND GaugeHome AND NOT GaugeInPosition) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;

StopMotionRequest := ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250));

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

Quarantine := v_RejectLatched OR ((v_state = 999) AND v_CutEngaged);

UnloadPermit := (((v_state = 90) OR (v_state = 91)) AND ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND GaugeHome AND NOT GaugeInPosition AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND ClampOpen AND NOT ClampClosed AND HandlingPermission) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;

InspectExecute := (((v_state = 200) OR (v_state = 230)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ToolHome AND NOT ToolInBore AND StonesCollapsed AND NOT StonesExpanded AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT StrokeRunning AND StrokeRateSPM <= 1.0 AND GaugeHome AND NOT GaugeInPosition AND NOT OilFlow AND OilFlowLpm <= 0.1 AND DrainVerified AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectCalibrationValid AND BoreDatumQualified AND InspectAccessQualified AND BoreCleanDryVerified AND BoreTempC >= 15.0 AND BoreTempC <= 30.0) AND (v_state <> 230 OR (OpticalMethodQualified AND OpticalCalibrationValid AND WindowCleanVerified AND LightingVerified));

InspectAck := ((v_state = 210) OR (v_state = 240));

InspectAbort := (v_state = 999);

InspectRequestedRecipe := 79;

IF ((v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) THEN
    InspectRequestedFeature := 2;
ELSE
    InspectRequestedFeature := 1;
END_IF;

END_FUNCTION_BLOCK