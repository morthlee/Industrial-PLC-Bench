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
    ConductiveStockQualified : BOOL;
    PathQualified : BOOL;
    StartHoleQualified : BOOL;
    WireQualified : BOOL;
    GuideQualified : BOOL;
    CoreSupportQualified : BOOL;
    DatumQualified : BOOL;
    GuardLocked : BOOL;
    GeneratorReady : BOOL;
    GeneratorAlarm : BOOL;
    PulseActive : BOOL;
    PulseOffVerified : BOOL;
    WireThreaded : BOOL;
    WireBroken : BOOL;
    WireMoving : BOOL;
    WireStopped : BOOL;
    WireCleared : BOOL;
    TensionReleased : BOOL;
    AxisStopped : BOOL;
    AxisParked : BOOL;
    NozzleHome : BOOL;
    TankLevelOK : BOOL;
    TankEmpty : BOOL;
    FlushingOK : BOOL;
    FilterReady : BOOL;
    ResinReady : BOOL;
    WaterTempValid : BOOL;
    UnitReady : BOOL;
    UnitBusy : BOOL;
    UnitDone : BOOL;
    UnitAlarm : BOOL;
    ContourComplete : BOOL;
    CoreCaptured : BOOL;
    RecordComplete : BOOL;
    RecordAccepted : BOOL;
    PathCoverageComplete : BOOL;
    DischargeCoverageComplete : BOOL;
    CoreRobotReady : BOOL;
    CoreRobotBusy : BOOL;
    CoreRobotDone : BOOL;
    CoreRobotAlarm : BOOL;
    CoreRobotHome : BOOL;
    CoreGripped : BOOL;
    CoreInTray : BOOL;
    CoreAbsent : BOOL;
    CoreVacuumOff : BOOL;
    CoreRecordComplete : BOOL;
    HandlingPermission : BOOL;
    ConductivityUS : REAL;
    WaterTempC : REAL;
    WireTensionN : REAL;
    WireSpeedMMin : REAL;
    FlushLpm : REAL;
    PathLengthMm : REAL;
    RecordMaxConductivityUS : REAL;
    RecordMinTensionN : REAL;
    ResultRecipe : DINT;
    CoreRecipe : DINT;
    InspectReady : BOOL;
    InspectBusy : BOOL;
    InspectDone : BOOL;
    InspectAlarm : BOOL;
    InspectHeadHome : BOOL;
    InspectMethodQualified : BOOL;
    InspectCalibrationValid : BOOL;
    FrameDatumQualified : BOOL;
    InspectAccessQualified : BOOL;
    PartCleanDryVerified : BOOL;
    WindowCleanVerified : BOOL;
    LightingVerified : BOOL;
    InspectRecordComplete : BOOL;
    ContourCoverageComplete : BOOL;
    AlignmentValid : BOOL;
    RoughnessMethodQualified : BOOL;
    RoughnessCalibrationValid : BOOL;
    RoughnessCoverageComplete : BOOL;
    FilterSetupVerified : BOOL;
    InspectRecipe : DINT;
    InspectFeature : DINT;
    OpeningWidthMm : REAL;
    OpeningHeightMm : REAL;
    MaxProfileDeviationMm : REAL;
    PartTempC : REAL;
    RaUm : REAL;
    RzUm : REAL;
    EvaluationLengthMm : REAL;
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
    DielectricDemand : BOOL;
    FlushDemand : BOOL;
    WireFeedPermit : BOOL;
    WireStopRequest : BOOL;
    PulsePermit : BOOL;
    PowerOffRequest : BOOL;
    ContourFeedPermit : BOOL;
    UnitExecute : BOOL;
    UnitAck : BOOL;
    UnitAbort : BOOL;
    WireClearParkRequest : BOOL;
    DrainRequest : BOOL;
    CoreExecute : BOOL;
    CoreAck : BOOL;
    CoreAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    UnloadPermit : BOOL;
    RequestedRecipe : DINT;
    CoreRequestedRecipe : DINT;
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
    v_faultFound : BOOL;
    v_faultCode : DINT;
    v_transitioned : BOOL;
    v_goto : DINT;
    v_Retained : BOOL := FALSE;
    v_Filled : BOOL := FALSE;
    v_WireEstablished : BOOL := FALSE;
    v_CycleStarted : BOOL := FALSE;
    v_SparkSeen : BOOL := FALSE;
    v_CutSeen : BOOL := FALSE;
    v_OffSeen : BOOL := FALSE;
    v_WireStoppedSeen : BOOL := FALSE;
    v_RecordSeen : BOOL := FALSE;
    v_ProcessGood : BOOL := FALSE;
    v_RecordCleared : BOOL := FALSE;
    v_ClearanceSeen : BOOL := FALSE;
    v_Drained : BOOL := FALSE;
    v_CoreStarted : BOOL := FALSE;
    v_CoreSeen : BOOL := FALSE;
    v_CoreCleared : BOOL := FALSE;
    v_RobotReturned : BOOL := FALSE;
    v_RejectLatched : BOOL := FALSE;
    v_ContourStarted : BOOL := FALSE;
    v_ContourSeen : BOOL := FALSE;
    v_ContourGood : BOOL := FALSE;
    v_ContourCleared : BOOL := FALSE;
    v_ContourReturned : BOOL := FALSE;
    v_SurfaceStarted : BOOL := FALSE;
    v_SurfaceSeen : BOOL := FALSE;
    v_SurfaceGood : BOOL := FALSE;
    v_SurfaceCleared : BOOL := FALSE;
    v_SurfaceReturned : BOOL := FALSE;
    fb_edge : User_RisingEdge;
    v_expectedFeature : DINT;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;
    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;
    IF (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250) THEN
        v_expectedFeature := 2;
    ELSE
        v_expectedFeature := 1;
    END_IF;

    v_faultFound := FALSE;
    v_faultCode := 0;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND GeneratorReady AND NOT GeneratorAlarm AND NOT UnitAlarm AND NOT CoreRobotAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND WireSpeedMMin <= 0.1 AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND FlushLpm <= 0.1 AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND NOT InspectAlarm) AND (ConductivityUS = ConductivityUS AND ConductivityUS <= 3.4028234663852886e38 AND ConductivityUS >= -3.4028234663852886e38) AND (WaterTempC = WaterTempC AND WaterTempC <= 3.4028234663852886e38 AND WaterTempC >= -3.4028234663852886e38) AND (WireTensionN = WireTensionN AND WireTensionN <= 3.4028234663852886e38 AND WireTensionN >= -3.4028234663852886e38) AND (WireSpeedMMin = WireSpeedMMin AND WireSpeedMMin <= 3.4028234663852886e38 AND WireSpeedMMin >= -3.4028234663852886e38) AND (FlushLpm = FlushLpm AND FlushLpm <= 3.4028234663852886e38 AND FlushLpm >= -3.4028234663852886e38) AND (PathLengthMm = PathLengthMm AND PathLengthMm <= 3.4028234663852886e38 AND PathLengthMm >= -3.4028234663852886e38) AND (RecordMaxConductivityUS = RecordMaxConductivityUS AND RecordMaxConductivityUS <= 3.4028234663852886e38 AND RecordMaxConductivityUS >= -3.4028234663852886e38) AND (RecordMinTensionN = RecordMinTensionN AND RecordMinTensionN <= 3.4028234663852886e38 AND RecordMinTensionN >= -3.4028234663852886e38) AND (OpeningWidthMm = OpeningWidthMm AND OpeningWidthMm <= 3.4028234663852886e38 AND OpeningWidthMm >= -3.4028234663852886e38) AND (OpeningHeightMm = OpeningHeightMm AND OpeningHeightMm <= 3.4028234663852886e38 AND OpeningHeightMm >= -3.4028234663852886e38) AND (MaxProfileDeviationMm = MaxProfileDeviationMm AND MaxProfileDeviationMm <= 3.4028234663852886e38 AND MaxProfileDeviationMm >= -3.4028234663852886e38) AND (PartTempC = PartTempC AND PartTempC <= 3.4028234663852886e38 AND PartTempC >= -3.4028234663852886e38) AND (RaUm = RaUm AND RaUm <= 3.4028234663852886e38 AND RaUm >= -3.4028234663852886e38) AND (RzUm = RzUm AND RzUm <= 3.4028234663852886e38 AND RzUm >= -3.4028234663852886e38) AND (EvaluationLengthMm = EvaluationLengthMm AND EvaluationLengthMm <= 3.4028234663852886e38 AND EvaluationLengthMm >= -3.4028234663852886e38);
        IF ResetCmd AND v_resetGuard THEN
            v_Retained := FALSE;
            v_Filled := FALSE;
            v_WireEstablished := FALSE;
            v_CycleStarted := FALSE;
            v_SparkSeen := FALSE;
            v_CutSeen := FALSE;
            v_OffSeen := FALSE;
            v_WireStoppedSeen := FALSE;
            v_RecordSeen := FALSE;
            v_ProcessGood := FALSE;
            v_RecordCleared := FALSE;
            v_ClearanceSeen := FALSE;
            v_Drained := FALSE;
            v_CoreStarted := FALSE;
            v_CoreSeen := FALSE;
            v_CoreCleared := FALSE;
            v_RobotReturned := FALSE;
            v_RejectLatched := FALSE;
            v_ContourStarted := FALSE;
            v_ContourSeen := FALSE;
            v_ContourGood := FALSE;
            v_ContourCleared := FALSE;
            v_ContourReturned := FALSE;
            v_SurfaceStarted := FALSE;
            v_SurfaceSeen := FALSE;
            v_SurfaceGood := FALSE;
            v_SurfaceCleared := FALSE;
            v_SurfaceReturned := FALSE;
            v_state := 0;
            v_error := 0;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_faultFound := TRUE;
            v_faultCode := 1;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultFound := TRUE;
            v_faultCode := 2;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultFound := TRUE;
            v_faultCode := 3;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_faultFound := TRUE;
            v_faultCode := 4;
        ELSIF NOT (ConductivityUS = ConductivityUS AND ConductivityUS <= 3.4028234663852886e38 AND ConductivityUS >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 900;
        ELSIF NOT (WaterTempC = WaterTempC AND WaterTempC <= 3.4028234663852886e38 AND WaterTempC >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 901;
        ELSIF NOT (WireTensionN = WireTensionN AND WireTensionN <= 3.4028234663852886e38 AND WireTensionN >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 902;
        ELSIF NOT (WireSpeedMMin = WireSpeedMMin AND WireSpeedMMin <= 3.4028234663852886e38 AND WireSpeedMMin >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 903;
        ELSIF NOT (FlushLpm = FlushLpm AND FlushLpm <= 3.4028234663852886e38 AND FlushLpm >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 904;
        ELSIF NOT (PathLengthMm = PathLengthMm AND PathLengthMm <= 3.4028234663852886e38 AND PathLengthMm >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 905;
        ELSIF NOT (RecordMaxConductivityUS = RecordMaxConductivityUS AND RecordMaxConductivityUS <= 3.4028234663852886e38 AND RecordMaxConductivityUS >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 906;
        ELSIF NOT (RecordMinTensionN = RecordMinTensionN AND RecordMinTensionN <= 3.4028234663852886e38 AND RecordMinTensionN >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 907;
        ELSIF NOT (OpeningWidthMm = OpeningWidthMm AND OpeningWidthMm <= 3.4028234663852886e38 AND OpeningWidthMm >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 908;
        ELSIF NOT (OpeningHeightMm = OpeningHeightMm AND OpeningHeightMm <= 3.4028234663852886e38 AND OpeningHeightMm >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 909;
        ELSIF NOT (MaxProfileDeviationMm = MaxProfileDeviationMm AND MaxProfileDeviationMm <= 3.4028234663852886e38 AND MaxProfileDeviationMm >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 910;
        ELSIF NOT (PartTempC = PartTempC AND PartTempC <= 3.4028234663852886e38 AND PartTempC >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 911;
        ELSIF NOT (RaUm = RaUm AND RaUm <= 3.4028234663852886e38 AND RaUm >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 912;
        ELSIF NOT (RzUm = RzUm AND RzUm <= 3.4028234663852886e38 AND RzUm >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 913;
        ELSIF NOT (EvaluationLengthMm = EvaluationLengthMm AND EvaluationLengthMm <= 3.4028234663852886e38 AND EvaluationLengthMm >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 914;
        ELSIF (NOT GeneratorReady) OR GeneratorAlarm OR UnitAlarm OR CoreRobotAlarm THEN
            v_faultFound := TRUE;
            v_faultCode := 5;
        ELSIF (ClampOpen AND ClampClosed) OR (PulseActive AND PulseOffVerified) OR (WireMoving AND WireStopped) OR (UnitBusy AND UnitDone) OR (CoreRobotBusy AND CoreRobotDone) OR (TankEmpty AND TankLevelOK) THEN
            v_faultFound := TRUE;
            v_faultCode := 6;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND (NOT WorkpiecePresent OR NOT (ConductiveStockQualified AND PathQualified AND StartHoleQualified AND WireQualified AND GuideQualified AND CoreSupportQualified AND DatumQualified AND GuardLocked AND FilterReady AND ResinReady)) THEN
            v_faultFound := TRUE;
            v_faultCode := 7;
        ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
            v_faultFound := TRUE;
            v_faultCode := 8;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (TankLevelOK AND NOT TankEmpty AND ConductivityUS >= 5.0 AND ConductivityUS <= 15.0 AND WaterTempValid AND WaterTempC >= 18.0 AND WaterTempC <= 24.0) THEN
            v_faultFound := TRUE;
            v_faultCode := 9;
        ELSIF ((v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35)) AND (NOT (WireThreaded AND NOT WireBroken AND WireMoving AND NOT WireStopped AND WireSpeedMMin >= 4.0 AND WireSpeedMMin <= 6.0 AND WireTensionN >= 8.0 AND WireTensionN <= 12.0) OR NOT (FlushingOK AND FlushLpm >= 2.0 AND FlushLpm <= 4.0)) THEN
            v_faultFound := TRUE;
            v_faultCode := 10;
        ELSIF WireBroken AND ((v_state <> 0) AND (v_state <> 55) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 75) AND (v_state <> 80) AND (v_state <> 85) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultFound := TRUE;
            v_faultCode := 11;
        ELSIF PulseActive AND ((v_state <> 28) AND (v_state <> 30) AND (v_state <> 35)) THEN
            v_faultFound := TRUE;
            v_faultCode := 12;
        ELSIF (v_state = 30) AND NOT PulseActive THEN
            v_faultFound := TRUE;
            v_faultCode := 13;
        ELSIF ContourComplete AND (v_state = 30) AND NOT CoreCaptured THEN
            v_faultFound := TRUE;
            v_faultCode := 14;
        ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT CoreCaptured THEN
            v_faultFound := TRUE;
            v_faultCode := 15;
        ELSIF (UnitBusy AND ((v_state <> 25) AND (v_state <> 28) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 45))) OR (UnitDone AND ((v_state <> 45) AND (v_state <> 50))) THEN
            v_faultFound := TRUE;
            v_faultCode := 16;
        ELSIF ((v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45)) AND NOT UnitBusy AND NOT UnitDone THEN
            v_faultFound := TRUE;
            v_faultCode := 17;
        ELSIF UnitDone AND (NOT RecordComplete OR NOT PathCoverageComplete OR NOT DischargeCoverageComplete OR ResultRecipe <> 90) THEN
            v_faultFound := TRUE;
            v_faultCode := 18;
        ELSIF ((v_state <> 25) AND (v_state <> 28) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
            v_faultFound := TRUE;
            v_faultCode := 19;
        ELSIF ((v_state <> 65) AND (v_state <> 70) AND (v_state <> 75) AND (v_state <> 80) AND (v_state <> 999)) AND NOT (CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff) THEN
            v_faultFound := TRUE;
            v_faultCode := 20;
        ELSIF (CoreRobotBusy AND ((v_state <> 65) AND (v_state <> 70))) OR (CoreRobotDone AND ((v_state <> 70) AND (v_state <> 75))) THEN
            v_faultFound := TRUE;
            v_faultCode := 21;
        ELSIF (v_state = 70) AND NOT CoreRobotBusy AND NOT CoreRobotDone THEN
            v_faultFound := TRUE;
            v_faultCode := 22;
        ELSIF CoreRobotDone AND (NOT CoreRecordComplete OR CoreRecipe <> 91 OR NOT CoreInTray OR NOT CoreAbsent) THEN
            v_faultFound := TRUE;
            v_faultCode := 23;
        ELSIF ((v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND (NOT (PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND WireSpeedMMin <= 0.1 AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone) OR NOT (TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND FlushLpm <= 0.1)) THEN
            v_faultFound := TRUE;
            v_faultCode := 24;
        ELSIF (v_state = 70) AND NOT CoreInTray AND NOT CoreGripped THEN
            v_faultFound := TRUE;
            v_faultCode := 25;
        ELSIF (ConductivityUS < 0.0) OR (ConductivityUS > 100.0) OR (WaterTempC < 0.0) OR (WaterTempC > 60.0) OR (WireTensionN < 0.0) OR (WireTensionN > 30.0) OR (WireSpeedMMin < 0.0) OR (WireSpeedMMin > 20.0) OR (FlushLpm < 0.0) OR (FlushLpm > 10.0) OR (PathLengthMm < 0.0) OR (PathLengthMm > 50.0) OR (RecordMaxConductivityUS < 0.0) OR (RecordMaxConductivityUS > 100.0) OR (RecordMinTensionN < 0.0) OR (RecordMinTensionN > 30.0) THEN
            v_faultFound := TRUE;
            v_faultCode := 26;
        ELSIF InspectAlarm THEN
            v_faultFound := TRUE;
            v_faultCode := 801;
        ELSIF InspectBusy AND InspectDone THEN
            v_faultFound := TRUE;
            v_faultCode := 802;
        ELSIF InspectDone AND ((v_state <> 205) AND (v_state <> 210) AND (v_state <> 235) AND (v_state <> 240)) THEN
            v_faultFound := TRUE;
            v_faultCode := 803;
        ELSIF ((v_state = 205) OR (v_state = 235)) AND NOT InspectBusy AND NOT InspectDone THEN
            v_faultFound := TRUE;
            v_faultCode := 804;
        ELSIF InspectDone AND (NOT InspectRecordComplete OR InspectRecipe <> 94 OR InspectFeature <> v_expectedFeature) THEN
            v_faultFound := TRUE;
            v_faultCode := 805;
        ELSIF InspectDone AND ((((v_state = 205) OR (v_state = 210)) AND (NOT ContourCoverageComplete OR NOT AlignmentValid)) OR (((v_state = 235) OR (v_state = 240)) AND (NOT RoughnessCoverageComplete OR NOT FilterSetupVerified OR EvaluationLengthMm <> 2.5))) THEN
            v_faultFound := TRUE;
            v_faultCode := 806;
        ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) AND (NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) OR NOT (GuardLocked AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND WireSpeedMMin <= 0.1 AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND FlushLpm <= 0.1 AND CoreAbsent AND CoreInTray) OR NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff) OR NOT (InspectMethodQualified AND InspectCalibrationValid AND FrameDatumQualified AND InspectAccessQualified AND WindowCleanVerified AND LightingVerified) OR NOT (PartCleanDryVerified AND PartTempC >= 18.0 AND PartTempC <= 24.0)) THEN
            v_faultFound := TRUE;
            v_faultCode := 807;
        ELSIF ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 220) AND (v_state <> 230) AND (v_state <> 235) AND (v_state <> 240) AND (v_state <> 250) AND (v_state <> 999)) AND NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome) THEN
            v_faultFound := TRUE;
            v_faultCode := 808;
        ELSIF (OpeningWidthMm < 0.0) OR (OpeningWidthMm > 20.0) OR (OpeningHeightMm < 0.0) OR (OpeningHeightMm > 20.0) OR (MaxProfileDeviationMm < 0.0) OR (MaxProfileDeviationMm > 5.0) OR (PartTempC < 0.0) OR (PartTempC > 80.0) OR (RaUm < 0.0) OR (RaUm > 50.0) OR (RzUm < 0.0) OR (RzUm > 200.0) OR (EvaluationLengthMm < 0.0) OR (EvaluationLengthMm > 20.0) THEN
            v_faultFound := TRUE;
            v_faultCode := 809;
        ELSIF ((v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) AND NOT (RoughnessMethodQualified AND RoughnessCalibrationValid) THEN
            v_faultFound := TRUE;
            v_faultCode := 810;
        END_IF;

        IF v_faultFound THEN
            v_state := 999;
            v_error := v_faultCode;
        ELSE
            v_transitioned := FALSE;
            v_goto := v_state;
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ConductiveStockQualified AND PathQualified AND StartHoleQualified AND WireQualified AND GuideQualified AND CoreSupportQualified AND DatumQualified AND GuardLocked AND FilterReady AND ResinReady AND ClampOpen AND NOT ClampClosed AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND WireSpeedMMin <= 0.1 AND WireThreaded AND NOT WireBroken AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND FlushLpm <= 0.1 AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectCalibrationValid AND FrameDatumQualified AND InspectAccessQualified AND WindowCleanVerified AND LightingVerified AND RoughnessMethodQualified AND RoughnessCalibrationValid THEN
                        v_transitioned := TRUE;
                        v_goto := 10;
                        v_Retained := FALSE;
                        v_Filled := FALSE;
                        v_WireEstablished := FALSE;
                        v_CycleStarted := FALSE;
                        v_SparkSeen := FALSE;
                        v_CutSeen := FALSE;
                        v_OffSeen := FALSE;
                        v_WireStoppedSeen := FALSE;
                        v_RecordSeen := FALSE;
                        v_ProcessGood := FALSE;
                        v_RecordCleared := FALSE;
                        v_ClearanceSeen := FALSE;
                        v_Drained := FALSE;
                        v_CoreStarted := FALSE;
                        v_CoreSeen := FALSE;
                        v_CoreCleared := FALSE;
                        v_RobotReturned := FALSE;
                        v_RejectLatched := FALSE;
                        v_ContourStarted := FALSE;
                        v_ContourSeen := FALSE;
                        v_ContourGood := FALSE;
                        v_ContourCleared := FALSE;
                        v_ContourReturned := FALSE;
                        v_SurfaceStarted := FALSE;
                        v_SurfaceSeen := FALSE;
                        v_SurfaceGood := FALSE;
                        v_SurfaceCleared := FALSE;
                        v_SurfaceReturned := FALSE;
                    END_IF;
                10:
                    IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                        v_transitioned := TRUE;
                        v_goto := 15;
                        v_Retained := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 110;
                    END_IF;
                15:
                    IF TankLevelOK AND NOT TankEmpty AND ConductivityUS >= 5.0 AND ConductivityUS <= 15.0 AND WaterTempValid AND WaterTempC >= 18.0 AND WaterTempC <= 24.0 THEN
                        v_transitioned := TRUE;
                        v_goto := 20;
                        v_Filled := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 115;
                    END_IF;
                20:
                    IF WireThreaded AND NOT WireBroken AND WireMoving AND NOT WireStopped AND WireSpeedMMin >= 4.0 AND WireSpeedMMin <= 6.0 AND WireTensionN >= 8.0 AND WireTensionN <= 12.0 AND FlushingOK AND FlushLpm >= 2.0 AND FlushLpm <= 4.0 THEN
                        v_transitioned := TRUE;
                        v_goto := 25;
                        v_WireEstablished := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 120;
                    END_IF;
                25:
                    IF UnitBusy THEN
                        v_transitioned := TRUE;
                        v_goto := 28;
                        v_CycleStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 125;
                    END_IF;
                28:
                    IF PulseActive AND NOT PulseOffVerified THEN
                        v_transitioned := TRUE;
                        v_goto := 30;
                        v_SparkSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 128;
                    END_IF;
                30:
                    IF ContourComplete AND AxisStopped AND CoreCaptured THEN
                        v_transitioned := TRUE;
                        v_goto := 35;
                        v_CutSeen := TRUE;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 130;
                    END_IF;
                35:
                    IF PulseOffVerified AND NOT PulseActive THEN
                        v_transitioned := TRUE;
                        v_goto := 40;
                        v_OffSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 135;
                    END_IF;
                40:
                    IF WireStopped AND NOT WireMoving AND WireSpeedMMin <= 0.1 AND TensionReleased THEN
                        v_transitioned := TRUE;
                        v_goto := 45;
                        v_WireStoppedSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 140;
                    END_IF;
                45:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted AND PathLengthMm >= 19.9 AND PathLengthMm <= 20.1 AND RecordMaxConductivityUS <= 15.0 AND RecordMinTensionN >= 8.0 THEN
                        v_transitioned := TRUE;
                        v_goto := 50;
                        v_RecordSeen := TRUE;
                        v_ProcessGood := TRUE;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_transitioned := TRUE;
                        v_goto := 50;
                        v_RecordSeen := TRUE;
                        v_RejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 145;
                    END_IF;
                50:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_transitioned := TRUE;
                        v_goto := 55;
                        v_RecordCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 150;
                    END_IF;
                55:
                    IF PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND WireSpeedMMin <= 0.1 AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_transitioned := TRUE;
                        v_goto := 60;
                        v_ClearanceSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 155;
                    END_IF;
                60:
                    IF TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND FlushLpm <= 0.1 THEN
                        v_transitioned := TRUE;
                        v_goto := 65;
                        v_Drained := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 160;
                    END_IF;
                65:
                    IF CoreRobotBusy AND CoreGripped THEN
                        v_transitioned := TRUE;
                        v_goto := 70;
                        v_CoreStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 165;
                    END_IF;
                70:
                    IF CoreRobotDone AND NOT CoreRobotBusy AND CoreInTray AND CoreAbsent THEN
                        v_transitioned := TRUE;
                        v_goto := 75;
                        v_CoreSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 170;
                    END_IF;
                75:
                    IF CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone THEN
                        v_transitioned := TRUE;
                        v_goto := 80;
                        v_CoreCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 175;
                    END_IF;
                80:
                    IF CoreRobotHome AND CoreVacuumOff AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND v_RejectLatched THEN
                        v_transitioned := TRUE;
                        v_goto := 85;
                        v_RobotReturned := TRUE;
                    ELSIF CoreRobotHome AND CoreVacuumOff AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND v_ProcessGood AND NOT v_RejectLatched THEN
                        v_transitioned := TRUE;
                        v_goto := 200;
                        v_RobotReturned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 180;
                    END_IF;
                85:
                    IF ClampOpen AND NOT ClampClosed AND v_RejectLatched THEN
                        v_transitioned := TRUE;
                        v_goto := 91;
                        v_Retained := FALSE;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_ProcessGood AND NOT v_RejectLatched AND v_ContourGood AND v_SurfaceGood THEN
                        v_transitioned := TRUE;
                        v_goto := 90;
                        v_Retained := FALSE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 185;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_transitioned := TRUE;
                        v_goto := 0;
                    END_IF;
                91:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_transitioned := TRUE;
                        v_goto := 0;
                    END_IF;
                200:
                    IF InspectBusy THEN
                        v_transitioned := TRUE;
                        v_goto := 205;
                        v_ContourStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 300;
                    END_IF;
                205:
                    IF InspectDone AND NOT InspectBusy AND OpeningWidthMm >= 5.975 AND OpeningWidthMm <= 6.025 AND OpeningHeightMm >= 3.975 AND OpeningHeightMm <= 4.025 AND MaxProfileDeviationMm <= 0.05 THEN
                        v_transitioned := TRUE;
                        v_goto := 210;
                        v_ContourSeen := TRUE;
                        v_ContourGood := TRUE;
                    ELSIF InspectDone AND NOT InspectBusy THEN
                        v_transitioned := TRUE;
                        v_goto := 210;
                        v_ContourSeen := TRUE;
                        v_RejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 305;
                    END_IF;
                210:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                        v_transitioned := TRUE;
                        v_goto := 220;
                        v_ContourCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 310;
                    END_IF;
                220:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND v_RejectLatched THEN
                        v_transitioned := TRUE;
                        v_goto := 85;
                        v_ContourReturned := TRUE;
                    ELSIF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND v_ContourGood AND NOT v_RejectLatched THEN
                        v_transitioned := TRUE;
                        v_goto := 230;
                        v_ContourReturned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 320;
                    END_IF;
                230:
                    IF InspectBusy THEN
                        v_transitioned := TRUE;
                        v_goto := 235;
                        v_SurfaceStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 330;
                    END_IF;
                235:
                    IF InspectDone AND NOT InspectBusy AND RaUm <= 3.2 AND RzUm <= 16.0 THEN
                        v_transitioned := TRUE;
                        v_goto := 240;
                        v_SurfaceSeen := TRUE;
                        v_SurfaceGood := TRUE;
                    ELSIF InspectDone AND NOT InspectBusy THEN
                        v_transitioned := TRUE;
                        v_goto := 240;
                        v_SurfaceSeen := TRUE;
                        v_RejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 335;
                    END_IF;
                240:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                        v_transitioned := TRUE;
                        v_goto := 250;
                        v_SurfaceCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 340;
                    END_IF;
                250:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome THEN
                        v_transitioned := TRUE;
                        v_goto := 85;
                        v_SurfaceReturned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 350;
                    END_IF;
            END_CASE;
            IF v_transitioned THEN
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
    Busy := ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999));
    CycleDone := ((v_state = 90) OR (v_state = 91));
    Fault := (v_state = 999);
    FaultCode := v_error;
    GoodCount := v_goodCount;
    RejectCount := v_rejectCount;
    ClampCloseCmd := (((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 10)) OR ((v_state = 999) AND v_Retained AND NOT ClampOpen)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250));
    ClampOpenCmd := ((v_state = 85) AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND WireSpeedMMin <= 0.1 AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND FlushLpm <= 0.1 AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND CoreAbsent AND CoreInTray AND HandlingPermission) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    DielectricDemand := ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) OR NOT (PulseOffVerified AND NOT PulseActive);
    FlushDemand := ((v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35)) OR NOT (PulseOffVerified AND NOT PulseActive);
    WireFeedPermit := (((v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ConductiveStockQualified AND PathQualified AND StartHoleQualified AND WireQualified AND GuideQualified AND CoreSupportQualified AND DatumQualified AND GuardLocked AND FilterReady AND ResinReady AND TankLevelOK AND NOT TankEmpty AND ConductivityUS >= 5.0 AND ConductivityUS <= 15.0 AND WaterTempValid AND WaterTempC >= 18.0 AND WaterTempC <= 24.0 AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND NOT WireBroken) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    WireStopRequest := ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 28) AND (v_state <> 30) AND (v_state <> 35));
    PulsePermit := (((v_state = 28) OR (v_state = 30)) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ConductiveStockQualified AND PathQualified AND StartHoleQualified AND WireQualified AND GuideQualified AND CoreSupportQualified AND DatumQualified AND GuardLocked AND FilterReady AND ResinReady AND TankLevelOK AND NOT TankEmpty AND ConductivityUS >= 5.0 AND ConductivityUS <= 15.0 AND WaterTempValid AND WaterTempC >= 18.0 AND WaterTempC <= 24.0 AND FlushingOK AND FlushLpm >= 2.0 AND FlushLpm <= 4.0 AND WireThreaded AND NOT WireBroken AND WireMoving AND NOT WireStopped AND WireSpeedMMin >= 4.0 AND WireSpeedMMin <= 6.0 AND WireTensionN >= 8.0 AND WireTensionN <= 12.0 AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    PowerOffRequest := ((v_state <> 28) AND (v_state <> 30));
    ContourFeedPermit := ((v_state = 30) AND PulseActive AND NOT PulseOffVerified AND UnitBusy AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ConductiveStockQualified AND PathQualified AND StartHoleQualified AND WireQualified AND GuideQualified AND CoreSupportQualified AND DatumQualified AND GuardLocked AND FilterReady AND ResinReady AND TankLevelOK AND NOT TankEmpty AND ConductivityUS >= 5.0 AND ConductivityUS <= 15.0 AND WaterTempValid AND WaterTempC >= 18.0 AND WaterTempC <= 24.0 AND FlushingOK AND FlushLpm >= 2.0 AND FlushLpm <= 4.0 AND WireThreaded AND NOT WireBroken AND WireMoving AND NOT WireStopped AND WireSpeedMMin >= 4.0 AND WireSpeedMMin <= 6.0 AND WireTensionN >= 8.0 AND WireTensionN <= 12.0 AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    UnitExecute := ((v_state = 25) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ConductiveStockQualified AND PathQualified AND StartHoleQualified AND WireQualified AND GuideQualified AND CoreSupportQualified AND DatumQualified AND GuardLocked AND FilterReady AND ResinReady AND TankLevelOK AND NOT TankEmpty AND ConductivityUS >= 5.0 AND ConductivityUS <= 15.0 AND WaterTempValid AND WaterTempC >= 18.0 AND WaterTempC <= 24.0 AND FlushingOK AND FlushLpm >= 2.0 AND FlushLpm <= 4.0 AND WireThreaded AND NOT WireBroken AND WireMoving AND NOT WireStopped AND WireSpeedMMin >= 4.0 AND WireSpeedMMin <= 6.0 AND WireTensionN >= 8.0 AND WireTensionN <= 12.0 AND PulseOffVerified AND NOT PulseActive AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    UnitAck := (v_state = 50);
    UnitAbort := (v_state = 999);
    WireClearParkRequest := (v_state = 55) AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND WireSpeedMMin <= 0.1 AND TensionReleased AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff;
    DrainRequest := (((v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND WireSpeedMMin <= 0.1 AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250));
    CoreExecute := ((v_state = 65) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND WireSpeedMMin <= 0.1 AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND FlushLpm <= 0.1 AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND CoreCaptured) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    CoreAck := (v_state = 75);
    CoreAbort := (v_state = 999);
    RequestedRecipe := 90;
    CoreRequestedRecipe := 91;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := v_RejectLatched OR ((v_state = 999) AND v_CycleStarted);
    UnloadPermit := (((v_state = 90) OR (v_state = 91)) AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND WireSpeedMMin <= 0.1 AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND FlushLpm <= 0.1 AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND ClampOpen AND NOT ClampClosed AND CoreAbsent AND HandlingPermission) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    InspectExecute := ((v_state = 200) OR (v_state = 230)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND GuardLocked AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND WireSpeedMMin <= 0.1 AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND FlushLpm <= 0.1 AND CoreAbsent AND CoreInTray AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectCalibrationValid AND FrameDatumQualified AND InspectAccessQualified AND WindowCleanVerified AND LightingVerified AND PartCleanDryVerified AND PartTempC >= 18.0 AND PartTempC <= 24.0 AND ((v_state <> 230) OR (RoughnessMethodQualified AND RoughnessCalibrationValid));
    InspectAck := ((v_state = 210) OR (v_state = 240));
    InspectAbort := (v_state = 999);
    InspectRequestedRecipe := 94;
    IF (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250) THEN
        InspectRequestedFeature := 2;
    ELSE
        InspectRequestedFeature := 1;
    END_IF;
END_FUNCTION_BLOCK