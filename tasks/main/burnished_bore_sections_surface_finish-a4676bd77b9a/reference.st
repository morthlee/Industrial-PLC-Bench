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
    InspectReady : BOOL;
    InspectBusy : BOOL;
    InspectDone : BOOL;
    InspectAlarm : BOOL;
    GaugeHeadHome : BOOL;
    StylusHeadHome : BOOL;
    GaugeMethodQualified : BOOL;
    GaugeMasterValid : BOOL;
    SurfaceMethodQualified : BOOL;
    StylusCalibrationValid : BOOL;
    DatumQualified : BOOL;
    AccessQualified : BOOL;
    BoreCleanDryVerified : BOOL;
    InspectRecordComplete : BOOL;
    GaugeCoverageComplete : BOOL;
    SurfaceCoverageComplete : BOOL;
    FilterSetupVerified : BOOL;
    InspectRecipe : DINT;
    InspectFeature : DINT;
    UniqueSections : DINT;
    UniqueOrientations : DINT;
    BoreMinMm : REAL;
    BoreMaxMm : REAL;
    RaUm : REAL;
    RzUm : REAL;
    EvaluationLengthMm : REAL;
    BoreTempC : REAL;
    GaugeAirBar : REAL;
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
    InspectExecute : BOOL;
    InspectAck : BOOL;
    InspectAbort : BOOL;
    InspectRequestedRecipe : DINT;
    InspectRequestedFeature : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_oldState : DINT;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_startEdge : BOOL;
    v_resetGuard : BOOL;
    v_recovered : BOOL;
    v_faulted : BOOL;
    v_faultCode : DINT;
    v_faultHit : BOOL;
    v_transitionHit : BOOL;
    v_goto : DINT;
    v_Retained : BOOL := FALSE;
    v_LiquidSeen : BOOL := FALSE;
    v_RotationSeen : BOOL := FALSE;
    v_ExpandedSeen : BOOL := FALSE;
    v_Started : BOOL := FALSE;
    v_Traversed : BOOL := FALSE;
    v_CollapsedSeen : BOOL := FALSE;
    v_Returned : BOOL := FALSE;
    v_StoppedSeen : BOOL := FALSE;
    v_RecordSeen : BOOL := FALSE;
    v_ProcessGood : BOOL := FALSE;
    v_RecordCleared : BOOL := FALSE;
    v_DrySeen : BOOL := FALSE;
    v_RejectLatched : BOOL := FALSE;
    v_GaugeStarted : BOOL := FALSE;
    v_GaugeSeen : BOOL := FALSE;
    v_GaugeGood : BOOL := FALSE;
    v_GaugeCleared : BOOL := FALSE;
    v_GaugeReturned : BOOL := FALSE;
    v_SurfaceStarted : BOOL := FALSE;
    v_SurfaceSeen : BOOL := FALSE;
    v_SurfaceGood : BOOL := FALSE;
    v_SurfaceCleared : BOOL := FALSE;
    v_SurfaceReturned : BOOL := FALSE;
    fb_edge : User_RiseEdge;
    v_inspectFeatureExpected : DINT;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

v_faultHit := FALSE;
v_faultCode := 0;
v_transitionHit := FALSE;
v_goto := v_state;
v_recovered := FALSE;

IF (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250) THEN
    v_inspectFeatureExpected := 2;
ELSE
    v_inspectFeatureExpected := 1;
END_IF;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND DriveReady AND NOT DriveAlarm AND PumpReady AND NOT PumpAlarm AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND HeadHome AND AxisStopped AND (AxialPositionMm <= 0.01) AND HeadCollapsed AND NOT HeadExpanded AND (HeadDiameterMm <= 49.8) AND (RollingLoadKN <= 0.2) AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRpm <= 1.0) AND (LubricantLpm <= 0.01) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND GaugeHeadHome AND StylusHeadHome AND NOT InspectAlarm)
        AND (PreBoreMinMm = PreBoreMinMm AND (PreBoreMinMm <= 3.4028234663852886e38) AND (PreBoreMinMm >= -3.4028234663852886e38))
        AND (PreBoreMaxMm = PreBoreMaxMm AND (PreBoreMaxMm <= 3.4028234663852886e38) AND (PreBoreMaxMm >= -3.4028234663852886e38))
        AND (HeadDiameterMm = HeadDiameterMm AND (HeadDiameterMm <= 3.4028234663852886e38) AND (HeadDiameterMm >= -3.4028234663852886e38))
        AND (AxialPositionMm = AxialPositionMm AND (AxialPositionMm <= 3.4028234663852886e38) AND (AxialPositionMm >= -3.4028234663852886e38))
        AND (RollingLoadKN = RollingLoadKN AND (RollingLoadKN <= 3.4028234663852886e38) AND (RollingLoadKN >= -3.4028234663852886e38))
        AND (SpindleRpm = SpindleRpm AND (SpindleRpm <= 3.4028234663852886e38) AND (SpindleRpm >= -3.4028234663852886e38))
        AND (LubricantLpm = LubricantLpm AND (LubricantLpm <= 3.4028234663852886e38) AND (LubricantLpm >= -3.4028234663852886e38))
        AND (RecordMinRpm = RecordMinRpm AND (RecordMinRpm <= 3.4028234663852886e38) AND (RecordMinRpm >= -3.4028234663852886e38))
        AND (RecordMaxRpm = RecordMaxRpm AND (RecordMaxRpm <= 3.4028234663852886e38) AND (RecordMaxRpm >= -3.4028234663852886e38))
        AND (RecordMinFeed = RecordMinFeed AND (RecordMinFeed <= 3.4028234663852886e38) AND (RecordMinFeed >= -3.4028234663852886e38))
        AND (RecordMaxFeed = RecordMaxFeed AND (RecordMaxFeed <= 3.4028234663852886e38) AND (RecordMaxFeed >= -3.4028234663852886e38))
        AND (RecordPeakLoadKN = RecordPeakLoadKN AND (RecordPeakLoadKN <= 3.4028234663852886e38) AND (RecordPeakLoadKN >= -3.4028234663852886e38))
        AND (RecordLengthMm = RecordLengthMm AND (RecordLengthMm <= 3.4028234663852886e38) AND (RecordLengthMm >= -3.4028234663852886e38))
        AND (BoreMinMm = BoreMinMm AND (BoreMinMm <= 3.4028234663852886e38) AND (BoreMinMm >= -3.4028234663852886e38))
        AND (BoreMaxMm = BoreMaxMm AND (BoreMaxMm <= 3.4028234663852886e38) AND (BoreMaxMm >= -3.4028234663852886e38))
        AND (RaUm = RaUm AND (RaUm <= 3.4028234663852886e38) AND (RaUm >= -3.4028234663852886e38))
        AND (RzUm = RzUm AND (RzUm <= 3.4028234663852886e38) AND (RzUm >= -3.4028234663852886e38))
        AND (EvaluationLengthMm = EvaluationLengthMm AND (EvaluationLengthMm <= 3.4028234663852886e38) AND (EvaluationLengthMm >= -3.4028234663852886e38))
        AND (BoreTempC = BoreTempC AND (BoreTempC <= 3.4028234663852886e38) AND (BoreTempC >= -3.4028234663852886e38))
        AND (GaugeAirBar = GaugeAirBar AND (GaugeAirBar <= 3.4028234663852886e38) AND (GaugeAirBar >= -3.4028234663852886e38));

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
        v_GaugeStarted := FALSE;
        v_GaugeSeen := FALSE;
        v_GaugeGood := FALSE;
        v_GaugeCleared := FALSE;
        v_GaugeReturned := FALSE;
        v_SurfaceStarted := FALSE;
        v_SurfaceSeen := FALSE;
        v_SurfaceGood := FALSE;
        v_SurfaceCleared := FALSE;
        v_SurfaceReturned := FALSE;
        
        v_error := 0;
        v_state := 0;
        v_recovered := TRUE;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_faultHit := TRUE;
        v_faultCode := 1;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faultHit := TRUE;
        v_faultCode := 2;
    ELSIF (NOT AutoMode) AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faultHit := TRUE;
        v_faultCode := 3;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_faultHit := TRUE;
        v_faultCode := 4;
    ELSIF NOT (PreBoreMinMm = PreBoreMinMm AND (PreBoreMinMm <= 3.4028234663852886e38) AND (PreBoreMinMm >= -3.4028234663852886e38)) THEN
        v_faultHit := TRUE;
        v_faultCode := 900;
    ELSIF NOT (PreBoreMaxMm = PreBoreMaxMm AND (PreBoreMaxMm <= 3.4028234663852886e38) AND (PreBoreMaxMm >= -3.4028234663852886e38)) THEN
        v_faultHit := TRUE;
        v_faultCode := 901;
    ELSIF NOT (HeadDiameterMm = HeadDiameterMm AND (HeadDiameterMm <= 3.4028234663852886e38) AND (HeadDiameterMm >= -3.4028234663852886e38)) THEN
        v_faultHit := TRUE;
        v_faultCode := 902;
    ELSIF NOT (AxialPositionMm = AxialPositionMm AND (AxialPositionMm <= 3.4028234663852886e38) AND (AxialPositionMm >= -3.4028234663852886e38)) THEN
        v_faultHit := TRUE;
        v_faultCode := 903;
    ELSIF NOT (RollingLoadKN = RollingLoadKN AND (RollingLoadKN <= 3.4028234663852886e38) AND (RollingLoadKN >= -3.4028234663852886e38)) THEN
        v_faultHit := TRUE;
        v_faultCode := 904;
    ELSIF NOT (SpindleRpm = SpindleRpm AND (SpindleRpm <= 3.4028234663852886e38) AND (SpindleRpm >= -3.4028234663852886e38)) THEN
        v_faultHit := TRUE;
        v_faultCode := 905;
    ELSIF NOT (LubricantLpm = LubricantLpm AND (LubricantLpm <= 3.4028234663852886e38) AND (LubricantLpm >= -3.4028234663852886e38)) THEN
        v_faultHit := TRUE;
        v_faultCode := 906;
    ELSIF NOT (RecordMinRpm = RecordMinRpm AND (RecordMinRpm <= 3.4028234663852886e38) AND (RecordMinRpm >= -3.4028234663852886e38)) THEN
        v_faultHit := TRUE;
        v_faultCode := 907;
    ELSIF NOT (RecordMaxRpm = RecordMaxRpm AND (RecordMaxRpm <= 3.4028234663852886e38) AND (RecordMaxRpm >= -3.4028234663852886e38)) THEN
        v_faultHit := TRUE;
        v_faultCode := 908;
    ELSIF NOT (RecordMinFeed = RecordMinFeed AND (RecordMinFeed <= 3.4028234663852886e38) AND (RecordMinFeed >= -3.4028234663852886e38)) THEN
        v_faultHit := TRUE;
        v_faultCode := 909;
    ELSIF NOT (RecordMaxFeed = RecordMaxFeed AND (RecordMaxFeed <= 3.4028234663852886e38) AND (RecordMaxFeed >= -3.4028234663852886e38)) THEN
        v_faultHit := TRUE;
        v_faultCode := 910;
    ELSIF NOT (RecordPeakLoadKN = RecordPeakLoadKN AND (RecordPeakLoadKN <= 3.4028234663852886e38) AND (RecordPeakLoadKN >= -3.4028234663852886e38)) THEN
        v_faultHit := TRUE;
        v_faultCode := 911;
    ELSIF NOT (RecordLengthMm = RecordLengthMm AND (RecordLengthMm <= 3.4028234663852886e38) AND (RecordLengthMm >= -3.4028234663852886e38)) THEN
        v_faultHit := TRUE;
        v_faultCode := 912;
    ELSIF NOT (BoreMinMm = BoreMinMm AND (BoreMinMm <= 3.4028234663852886e38) AND (BoreMinMm >= -3.4028234663852886e38)) THEN
        v_faultHit := TRUE;
        v_faultCode := 913;
    ELSIF NOT (BoreMaxMm = BoreMaxMm AND (BoreMaxMm <= 3.4028234663852886e38) AND (BoreMaxMm >= -3.4028234663852886e38)) THEN
        v_faultHit := TRUE;
        v_faultCode := 914;
    ELSIF NOT (RaUm = RaUm AND (RaUm <= 3.4028234663852886e38) AND (RaUm >= -3.4028234663852886e38)) THEN
        v_faultHit := TRUE;
        v_faultCode := 915;
    ELSIF NOT (RzUm = RzUm AND (RzUm <= 3.4028234663852886e38) AND (RzUm >= -3.4028234663852886e38)) THEN
        v_faultHit := TRUE;
        v_faultCode := 916;
    ELSIF NOT (EvaluationLengthMm = EvaluationLengthMm AND (EvaluationLengthMm <= 3.4028234663852886e38) AND (EvaluationLengthMm >= -3.4028234663852886e38)) THEN
        v_faultHit := TRUE;
        v_faultCode := 917;
    ELSIF NOT (BoreTempC = BoreTempC AND (BoreTempC <= 3.4028234663852886e38) AND (BoreTempC >= -3.4028234663852886e38)) THEN
        v_faultHit := TRUE;
        v_faultCode := 918;
    ELSIF NOT (GaugeAirBar = GaugeAirBar AND (GaugeAirBar <= 3.4028234663852886e38) AND (GaugeAirBar >= -3.4028234663852886e38)) THEN
        v_faultHit := TRUE;
        v_faultCode := 919;
    ELSIF (NOT DriveReady) OR DriveAlarm OR (NOT PumpReady) OR PumpAlarm OR UnitAlarm THEN
        v_faultHit := TRUE;
        v_faultCode := 5;
    ELSIF (ClampOpen AND ClampClosed) OR (HeadExpanded AND HeadCollapsed) OR (SpindleAtSpeed AND SpindleStopped) OR (UnitBusy AND UnitDone) THEN
        v_faultHit := TRUE;
        v_faultCode := 6;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 23) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND ((NOT WorkpiecePresent) OR NOT (LinerLocated AND MaterialQualified AND PreSkiveQualified AND ToolSettingQualified AND ExitClear AND LubricantQualified AND FilterQualified AND GuardLocked)) THEN
        v_faultHit := TRUE;
        v_faultCode := 7;
    ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 23) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
        v_faultHit := TRUE;
        v_faultCode := 8;
    ELSIF ((v_state = 20) OR (v_state = 23) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (LubricantLpm >= 1.0 AND LubricantLpm <= 2.0) THEN
        v_faultHit := TRUE;
        v_faultCode := 9;
    ELSIF ((v_state = 23) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40)) AND NOT (SpindleAtSpeed AND NOT SpindleStopped AND RotationForward AND SpindleRpm >= 180.0 AND SpindleRpm <= 220.0) THEN
        v_faultHit := TRUE;
        v_faultCode := 10;
    ELSIF ((v_state = 25) OR (v_state = 30)) AND NOT (HeadExpanded AND NOT HeadCollapsed AND HeadDiameterMm >= 50.0 AND HeadDiameterMm <= 50.02) THEN
        v_faultHit := TRUE;
        v_faultCode := 11;
    ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT (HeadCollapsed AND NOT HeadExpanded AND HeadDiameterMm <= 49.8 AND RollingLoadKN <= 0.2) THEN
        v_faultHit := TRUE;
        v_faultCode := 12;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 23) OR (v_state = 25) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT (HeadHome AND AxisStopped AND AxialPositionMm <= 0.01) THEN
        v_faultHit := TRUE;
        v_faultCode := 13;
    ELSIF (v_state = 35) AND NOT (AxisStopped AND NOT HeadHome AND AxialPositionMm >= 40.0 AND AxialPositionMm <= 40.5) THEN
        v_faultHit := TRUE;
        v_faultCode := 14;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 23) OR (v_state = 25)) AND UnitDone THEN
        v_faultHit := TRUE;
        v_faultCode := 15;
    ELSIF (v_state = 30) AND NOT (UnitBusy OR UnitDone) THEN
        v_faultHit := TRUE;
        v_faultCode := 16;
    ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND (NOT UnitDone OR UnitBusy) THEN
        v_faultHit := TRUE;
        v_faultCode := 17;
    ELSIF (v_state = 50) AND (NOT RecordComplete OR NOT FullBoreCovered OR NOT CollapseConfirmed OR PassCount <> 1 OR ResultRecipe <> 101) THEN
        v_faultHit := TRUE;
        v_faultCode := 18;
    ELSIF ((v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT (SpindleStopped AND NOT SpindleAtSpeed AND SpindleRpm <= 1.0) THEN
        v_faultHit := TRUE;
        v_faultCode := 19;
    ELSIF (RollingLoadKN > 3.0) OR (AxialPositionMm > 41.0) OR (HeadDiameterMm > 50.05) THEN
        v_faultHit := TRUE;
        v_faultCode := 20;
    ELSIF (PreBoreMinMm < 0.0) OR (PreBoreMaxMm > 100.0) OR (PreBoreMinMm > PreBoreMaxMm) OR (HeadDiameterMm < 0.0) OR (AxialPositionMm < 0.0) OR (RollingLoadKN < 0.0) OR (SpindleRpm < 0.0) OR (SpindleRpm > 500.0) OR (LubricantLpm < 0.0) OR (LubricantLpm > 10.0) OR (RecordMinRpm < 0.0) OR (RecordMaxRpm > 500.0) OR (RecordMinRpm > RecordMaxRpm) OR (RecordMinFeed < 0.0) OR (RecordMaxFeed > 1.0) OR (RecordMinFeed > RecordMaxFeed) OR (RecordPeakLoadKN < 0.0) OR (RecordPeakLoadKN > 10.0) OR (RecordLengthMm < 0.0) OR (RecordLengthMm > 200.0) OR (PassCount < 0) OR (PassCount > 10) THEN
        v_faultHit := TRUE;
        v_faultCode := 21;
    ELSIF InspectAlarm THEN
        v_faultHit := TRUE;
        v_faultCode := 801;
    ELSIF InspectBusy AND InspectDone THEN
        v_faultHit := TRUE;
        v_faultCode := 802;
    ELSIF InspectDone AND ((v_state <> 205) AND (v_state <> 210) AND (v_state <> 235) AND (v_state <> 240)) THEN
        v_faultHit := TRUE;
        v_faultCode := 803;
    ELSIF ((v_state = 205) OR (v_state = 235)) AND NOT InspectBusy AND NOT InspectDone THEN
        v_faultHit := TRUE;
        v_faultCode := 804;
    ELSIF InspectDone AND (NOT InspectRecordComplete OR InspectRecipe <> 103 OR InspectFeature <> v_inspectFeatureExpected) THEN
        v_faultHit := TRUE;
        v_faultCode := 805;
    ELSIF InspectDone AND ((v_state = 205) OR (v_state = 210)) AND (NOT GaugeCoverageComplete OR UniqueSections <> 3 OR UniqueOrientations <> 4) THEN
        v_faultHit := TRUE;
        v_faultCode := 806;
    ELSIF InspectDone AND ((v_state = 235) OR (v_state = 240)) AND (NOT SurfaceCoverageComplete OR NOT FilterSetupVerified OR EvaluationLengthMm <> 4.0) THEN
        v_faultHit := TRUE;
        v_faultCode := 807;
    ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) AND (NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) OR NOT (HeadHome AND AxisStopped AND AxialPositionMm <= 0.01 AND HeadCollapsed AND NOT HeadExpanded AND HeadDiameterMm <= 49.8 AND RollingLoadKN <= 0.2 AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRpm <= 1.0 AND LubricantLpm <= 0.01 AND UnitReady AND NOT UnitBusy AND NOT UnitDone) OR NOT (GaugeMethodQualified AND GaugeMasterValid AND SurfaceMethodQualified AND StylusCalibrationValid AND DatumQualified AND AccessQualified) OR NOT (BoreCleanDryVerified AND BoreTempC >= 15.0 AND BoreTempC <= 30.0)) THEN
        v_faultHit := TRUE;
        v_faultCode := 808;
    ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220)) AND (NOT StylusHeadHome OR NOT (GaugeAirBar >= 2.9 AND GaugeAirBar <= 3.1)) THEN
        v_faultHit := TRUE;
        v_faultCode := 809;
    ELSIF ((v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) AND NOT GaugeHeadHome THEN
        v_faultHit := TRUE;
        v_faultCode := 810;
    ELSIF NOT ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250) OR (v_state = 999)) AND NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND GaugeHeadHome AND StylusHeadHome) THEN
        v_faultHit := TRUE;
        v_faultCode := 811;
    ELSIF (BoreMinMm < 0.0) OR (BoreMaxMm > 100.0) OR (BoreMinMm > BoreMaxMm) OR (RaUm < 0.0) OR (RaUm > 20.0) OR (RzUm < 0.0) OR (RzUm > 100.0) OR (EvaluationLengthMm < 0.0) OR (EvaluationLengthMm > 20.0) OR (BoreTempC < 0.0) OR (BoreTempC > 80.0) OR (GaugeAirBar < 0.0) OR (GaugeAirBar > 6.0) OR (UniqueSections < 0) OR (UniqueSections > 20) OR (UniqueOrientations < 0) OR (UniqueOrientations > 20) THEN
        v_faultHit := TRUE;
        v_faultCode := 812;
    END_IF;

    IF v_faultHit THEN
        v_state := 999;
        v_error := v_faultCode;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND LinerLocated AND MaterialQualified AND PreSkiveQualified AND ToolSettingQualified AND ExitClear AND LubricantQualified AND FilterQualified AND GuardLocked AND (PreBoreMinMm >= 49.96) AND (PreBoreMaxMm <= 49.98) AND (PreBoreMinMm <= PreBoreMaxMm) AND ClampOpen AND NOT ClampClosed AND HeadHome AND AxisStopped AND (AxialPositionMm <= 0.01) AND HeadCollapsed AND NOT HeadExpanded AND (HeadDiameterMm <= 49.8) AND (RollingLoadKN <= 0.2) AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRpm <= 1.0) AND (LubricantLpm <= 0.01) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND GaugeHeadHome AND StylusHeadHome AND GaugeMethodQualified AND GaugeMasterValid AND SurfaceMethodQualified AND StylusCalibrationValid AND DatumQualified AND AccessQualified AND (GaugeAirBar >= 2.9) AND (GaugeAirBar <= 3.1) THEN
                    v_transitionHit := TRUE;
                    v_goto := 10;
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
                    v_GaugeStarted := FALSE;
                    v_GaugeSeen := FALSE;
                    v_GaugeGood := FALSE;
                    v_GaugeCleared := FALSE;
                    v_GaugeReturned := FALSE;
                    v_SurfaceStarted := FALSE;
                    v_SurfaceSeen := FALSE;
                    v_SurfaceGood := FALSE;
                    v_SurfaceCleared := FALSE;
                    v_SurfaceReturned := FALSE;
                END_IF;
            10:
                IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                    v_transitionHit := TRUE;
                    v_goto := 15;
                    v_Retained := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 110;
                END_IF;
            15:
                IF (LubricantLpm >= 1.0) AND (LubricantLpm <= 2.0) THEN
                    v_transitionHit := TRUE;
                    v_goto := 20;
                    v_LiquidSeen := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 115;
                END_IF;
            20:
                IF SpindleAtSpeed AND NOT SpindleStopped AND RotationForward AND (SpindleRpm >= 180.0) AND (SpindleRpm <= 220.0) THEN
                    v_transitionHit := TRUE;
                    v_goto := 23;
                    v_RotationSeen := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 120;
                END_IF;
            23:
                IF HeadExpanded AND NOT HeadCollapsed AND (HeadDiameterMm >= 50.0) AND (HeadDiameterMm <= 50.02) THEN
                    v_transitionHit := TRUE;
                    v_goto := 25;
                    v_ExpandedSeen := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 123;
                END_IF;
            25:
                IF UnitBusy THEN
                    v_transitionHit := TRUE;
                    v_goto := 30;
                    v_Started := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 125;
                END_IF;
            30:
                IF UnitDone AND NOT UnitBusy AND AxisStopped AND NOT HeadHome AND (AxialPositionMm >= 40.0) AND (AxialPositionMm <= 40.5) THEN
                    v_transitionHit := TRUE;
                    v_goto := 35;
                    v_Traversed := TRUE;
                ELSIF v_elapsedMs >= 150000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 130;
                END_IF;
            35:
                IF HeadCollapsed AND NOT HeadExpanded AND (HeadDiameterMm <= 49.8) AND (RollingLoadKN <= 0.2) THEN
                    v_transitionHit := TRUE;
                    v_goto := 40;
                    v_CollapsedSeen := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 135;
                END_IF;
            40:
                IF HeadHome AND AxisStopped AND (AxialPositionMm <= 0.01) THEN
                    v_transitionHit := TRUE;
                    v_goto := 45;
                    v_Returned := TRUE;
                ELSIF v_elapsedMs >= 20000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 140;
                END_IF;
            45:
                IF SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRpm <= 1.0) THEN
                    v_transitionHit := TRUE;
                    v_goto := 50;
                    v_StoppedSeen := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 145;
                END_IF;
            50:
                IF RecordAccepted AND (RecordMinRpm >= 180.0) AND (RecordMaxRpm <= 220.0) AND (RecordMinFeed >= 0.1) AND (RecordMaxFeed <= 0.2) AND (RecordPeakLoadKN >= 1.0) AND (RecordPeakLoadKN <= 2.0) AND (RecordLengthMm >= 30.0) AND (RecordLengthMm <= 30.5) THEN
                    v_transitionHit := TRUE;
                    v_goto := 55;
                    v_RecordSeen := TRUE;
                    v_ProcessGood := TRUE;
                ELSIF TRUE THEN
                    v_transitionHit := TRUE;
                    v_goto := 55;
                    v_RecordSeen := TRUE;
                    v_RejectLatched := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 150;
                END_IF;
            55:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_transitionHit := TRUE;
                    v_goto := 60;
                    v_RecordCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 155;
                END_IF;
            60:
                IF (LubricantLpm <= 0.01) AND v_RejectLatched THEN
                    v_transitionHit := TRUE;
                    v_goto := 65;
                    v_DrySeen := TRUE;
                ELSIF (LubricantLpm <= 0.01) AND v_ProcessGood AND NOT v_RejectLatched THEN
                    v_transitionHit := TRUE;
                    v_goto := 200;
                    v_DrySeen := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 160;
                END_IF;
            65:
                IF ClampOpen AND NOT ClampClosed AND v_RejectLatched THEN
                    v_transitionHit := TRUE;
                    v_goto := 91;
                    v_Retained := FALSE;
                ELSIF ClampOpen AND NOT ClampClosed AND v_ProcessGood AND NOT v_RejectLatched AND v_GaugeGood AND v_SurfaceGood THEN
                    v_transitionHit := TRUE;
                    v_goto := 90;
                    v_Retained := FALSE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 165;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_transitionHit := TRUE;
                    v_goto := 0;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_transitionHit := TRUE;
                    v_goto := 0;
                END_IF;
            200:
                IF InspectBusy THEN
                    v_transitionHit := TRUE;
                    v_goto := 205;
                    v_GaugeStarted := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 300;
                END_IF;
            205:
                IF InspectDone AND NOT InspectBusy AND (BoreMinMm >= 50.0) AND (BoreMaxMm <= 50.02) THEN
                    v_transitionHit := TRUE;
                    v_goto := 210;
                    v_GaugeSeen := TRUE;
                    v_GaugeGood := TRUE;
                ELSIF InspectDone AND NOT InspectBusy THEN
                    v_transitionHit := TRUE;
                    v_goto := 210;
                    v_GaugeSeen := TRUE;
                    v_RejectLatched := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 305;
                END_IF;
            210:
                IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                    v_transitionHit := TRUE;
                    v_goto := 220;
                    v_GaugeCleared := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 310;
                END_IF;
            220:
                IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND GaugeHeadHome AND StylusHeadHome AND v_RejectLatched THEN
                    v_transitionHit := TRUE;
                    v_goto := 65;
                    v_GaugeReturned := TRUE;
                ELSIF InspectReady AND NOT InspectBusy AND NOT InspectDone AND GaugeHeadHome AND StylusHeadHome AND v_GaugeGood AND NOT v_RejectLatched THEN
                    v_transitionHit := TRUE;
                    v_goto := 230;
                    v_GaugeReturned := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 320;
                END_IF;
            230:
                IF InspectBusy THEN
                    v_transitionHit := TRUE;
                    v_goto := 235;
                    v_SurfaceStarted := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 330;
                END_IF;
            235:
                IF InspectDone AND NOT InspectBusy AND (RaUm <= 0.2) AND (RzUm <= 1.6) THEN
                    v_transitionHit := TRUE;
                    v_goto := 240;
                    v_SurfaceSeen := TRUE;
                    v_SurfaceGood := TRUE;
                ELSIF InspectDone AND NOT InspectBusy THEN
                    v_transitionHit := TRUE;
                    v_goto := 240;
                    v_SurfaceSeen := TRUE;
                    v_RejectLatched := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 335;
                END_IF;
            240:
                IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                    v_transitionHit := TRUE;
                    v_goto := 250;
                    v_SurfaceCleared := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 340;
                END_IF;
            250:
                IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND GaugeHeadHome AND StylusHeadHome THEN
                    v_transitionHit := TRUE;
                    v_goto := 65;
                    v_SurfaceReturned := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionHit := TRUE;
                    v_goto := 999;
                    v_error := 350;
                END_IF;
        END_CASE;

        IF v_transitionHit THEN
            v_state := v_goto;
        END_IF;
    END_IF;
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
IF (v_state = 0) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999) THEN
    Busy := FALSE;
ELSE
    Busy := TRUE;
END_IF;
IF (v_state = 90) OR (v_state = 91) THEN
    CycleDone := TRUE;
ELSE
    CycleDone := FALSE;
END_IF;
IF v_state = 999 THEN
    Fault := TRUE;
ELSE
    Fault := FALSE;
END_IF;
FaultCode := v_error;
GoodCount := v_goodCount;
RejectCount := v_rejectCount;

IF ((v_state = 15) OR (v_state = 20) OR (v_state = 23) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 10)) OR ((v_state = 999) AND v_Retained AND NOT ClampOpen) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) THEN
    ClampCloseCmd := TRUE;
ELSE
    ClampCloseCmd := FALSE;
END_IF;

IF (v_state = 65) AND HeadHome AND AxisStopped AND (AxialPositionMm <= 0.01) AND HeadCollapsed AND NOT HeadExpanded AND (HeadDiameterMm <= 49.8) AND (RollingLoadKN <= 0.2) AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRpm <= 1.0) AND (LubricantLpm <= 0.01) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND HandlingPermission AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND GaugeHeadHome AND StylusHeadHome THEN
    ClampOpenCmd := TRUE;
ELSE
    ClampOpenCmd := FALSE;
END_IF;

IF ((v_state = 15) OR (v_state = 20) OR (v_state = 23) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND GaugeHeadHome AND StylusHeadHome THEN
    LubricantCmd := TRUE;
ELSE
    LubricantCmd := FALSE;
END_IF;

IF ((v_state = 20) OR (v_state = 23) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND LinerLocated AND MaterialQualified AND PreSkiveQualified AND ToolSettingQualified AND ExitClear AND LubricantQualified AND FilterQualified AND GuardLocked AND (LubricantLpm >= 1.0) AND (LubricantLpm <= 2.0) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND GaugeHeadHome AND StylusHeadHome THEN
    SpindleRunPermit := TRUE;
ELSE
    SpindleRunPermit := FALSE;
END_IF;

IF ((v_state = 23) OR (v_state = 25) OR (v_state = 30)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND LinerLocated AND MaterialQualified AND PreSkiveQualified AND ToolSettingQualified AND ExitClear AND LubricantQualified AND FilterQualified AND GuardLocked AND SpindleAtSpeed AND NOT SpindleStopped AND RotationForward AND (SpindleRpm >= 180.0) AND (SpindleRpm <= 220.0) AND (LubricantLpm >= 1.0) AND (LubricantLpm <= 2.0) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND GaugeHeadHome AND StylusHeadHome THEN
    HeadExpandCmd := TRUE;
ELSE
    HeadExpandCmd := FALSE;
END_IF;

IF ((v_state = 35) OR (v_state = 40)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND LinerLocated AND MaterialQualified AND PreSkiveQualified AND ToolSettingQualified AND ExitClear AND LubricantQualified AND FilterQualified AND GuardLocked AND SpindleAtSpeed AND NOT SpindleStopped AND RotationForward AND (SpindleRpm >= 180.0) AND (SpindleRpm <= 220.0) AND (LubricantLpm >= 1.0) AND (LubricantLpm <= 2.0) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND GaugeHeadHome AND StylusHeadHome THEN
    HeadCollapseCmd := TRUE;
ELSE
    HeadCollapseCmd := FALSE;
END_IF;

IF (v_state = 30) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND LinerLocated AND MaterialQualified AND PreSkiveQualified AND ToolSettingQualified AND ExitClear AND LubricantQualified AND FilterQualified AND GuardLocked AND SpindleAtSpeed AND NOT SpindleStopped AND RotationForward AND (SpindleRpm >= 180.0) AND (SpindleRpm <= 220.0) AND (LubricantLpm >= 1.0) AND (LubricantLpm <= 2.0) AND HeadExpanded AND NOT HeadCollapsed AND (HeadDiameterMm >= 50.0) AND (HeadDiameterMm <= 50.02) AND UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND GaugeHeadHome AND StylusHeadHome THEN
    ForwardFeedPermit := TRUE;
ELSE
    ForwardFeedPermit := FALSE;
END_IF;

IF (v_state = 40) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND LinerLocated AND MaterialQualified AND PreSkiveQualified AND ToolSettingQualified AND ExitClear AND LubricantQualified AND FilterQualified AND GuardLocked AND SpindleAtSpeed AND NOT SpindleStopped AND RotationForward AND (SpindleRpm >= 180.0) AND (SpindleRpm <= 220.0) AND (LubricantLpm >= 1.0) AND (LubricantLpm <= 2.0) AND HeadCollapsed AND NOT HeadExpanded AND (HeadDiameterMm <= 49.8) AND (RollingLoadKN <= 0.2) AND UnitDone AND NOT UnitBusy AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND GaugeHeadHome AND StylusHeadHome THEN
    ReturnPermit := TRUE;
ELSE
    ReturnPermit := FALSE;
END_IF;

IF (v_state = 30) OR (v_state = 40) THEN
    AxisStopRequest := FALSE;
ELSE
    AxisStopRequest := TRUE;
END_IF;

IF (v_state = 25) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND LinerLocated AND MaterialQualified AND PreSkiveQualified AND ToolSettingQualified AND ExitClear AND LubricantQualified AND FilterQualified AND GuardLocked AND (PreBoreMinMm >= 49.96) AND (PreBoreMaxMm <= 49.98) AND (PreBoreMinMm <= PreBoreMaxMm) AND SpindleAtSpeed AND NOT SpindleStopped AND RotationForward AND (SpindleRpm >= 180.0) AND (SpindleRpm <= 220.0) AND (LubricantLpm >= 1.0) AND (LubricantLpm <= 2.0) AND HeadExpanded AND NOT HeadCollapsed AND (HeadDiameterMm >= 50.0) AND (HeadDiameterMm <= 50.02) AND HeadHome AND AxisStopped AND (AxialPositionMm <= 0.01) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND GaugeHeadHome AND StylusHeadHome THEN
    UnitExecute := TRUE;
ELSE
    UnitExecute := FALSE;
END_IF;

IF v_state = 55 THEN
    UnitAck := TRUE;
ELSE
    UnitAck := FALSE;
END_IF;

IF v_state = 999 THEN
    UnitAbort := TRUE;
ELSE
    UnitAbort := FALSE;
END_IF;

RequestedRecipe := 101;

IF v_state = 90 THEN
    QualityOK := TRUE;
ELSE
    QualityOK := FALSE;
END_IF;

IF v_state = 91 THEN
    QualityNOK := TRUE;
ELSE
    QualityNOK := FALSE;
END_IF;

IF v_RejectLatched OR ((v_state = 999) AND v_Started) THEN
    Quarantine := TRUE;
ELSE
    Quarantine := FALSE;
END_IF;

IF ((v_state = 90) OR (v_state = 91)) AND ClampOpen AND NOT ClampClosed AND HeadHome AND AxisStopped AND (AxialPositionMm <= 0.01) AND HeadCollapsed AND NOT HeadExpanded AND (HeadDiameterMm <= 49.8) AND (RollingLoadKN <= 0.2) AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRpm <= 1.0) AND (LubricantLpm <= 0.01) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND HandlingPermission AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND GaugeHeadHome AND StylusHeadHome THEN
    UnloadPermit := TRUE;
ELSE
    UnloadPermit := FALSE;
END_IF;

IF ((v_state = 200) OR (v_state = 230)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND HeadHome AND AxisStopped AND (AxialPositionMm <= 0.01) AND HeadCollapsed AND NOT HeadExpanded AND (HeadDiameterMm <= 49.8) AND (RollingLoadKN <= 0.2) AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRpm <= 1.0) AND (LubricantLpm <= 0.01) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND GaugeHeadHome AND StylusHeadHome AND GaugeMethodQualified AND GaugeMasterValid AND SurfaceMethodQualified AND StylusCalibrationValid AND DatumQualified AND AccessQualified AND BoreCleanDryVerified AND (BoreTempC >= 15.0) AND (BoreTempC <= 30.0) AND ((v_state <> 200) OR ((GaugeAirBar >= 2.9) AND (GaugeAirBar <= 3.1))) THEN
    InspectExecute := TRUE;
ELSE
    InspectExecute := FALSE;
END_IF;

IF (v_state = 210) OR (v_state = 240) THEN
    InspectAck := TRUE;
ELSE
    InspectAck := FALSE;
END_IF;

IF v_state = 999 THEN
    InspectAbort := TRUE;
ELSE
    InspectAbort := FALSE;
END_IF;

InspectRequestedRecipe := 103;

IF (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250) THEN
    InspectRequestedFeature := 2;
ELSE
    InspectRequestedFeature := 1;
END_IF;

END_FUNCTION_BLOCK