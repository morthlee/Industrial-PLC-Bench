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
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_oldState : DINT;
    v_startEdge : BOOL;
    v_resetGuard : BOOL;
    v_Retained : BOOL;
    v_Filled : BOOL;
    v_WireEstablished : BOOL;
    v_CycleStarted : BOOL;
    v_SparkSeen : BOOL;
    v_CutSeen : BOOL;
    v_OffSeen : BOOL;
    v_WireStoppedSeen : BOOL;
    v_RecordSeen : BOOL;
    v_ProcessGood : BOOL;
    v_RecordCleared : BOOL;
    v_ClearanceSeen : BOOL;
    v_Drained : BOOL;
    v_CoreStarted : BOOL;
    v_CoreSeen : BOOL;
    v_CoreCleared : BOOL;
    v_RobotReturned : BOOL;
    v_RejectLatched : BOOL;
    v_ContourStarted : BOOL;
    v_ContourSeen : BOOL;
    v_ContourGood : BOOL;
    v_ContourCleared : BOOL;
    v_ContourReturned : BOOL;
    v_SurfaceStarted : BOOL;
    v_SurfaceSeen : BOOL;
    v_SurfaceGood : BOOL;
    v_SurfaceCleared : BOOL;
    v_SurfaceReturned : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;
    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND GeneratorReady AND NOT GeneratorAlarm AND NOT UnitAlarm AND NOT CoreRobotAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND (FlushLpm <= 0.1) AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND NOT InspectAlarm) AND (ConductivityUS = ConductivityUS AND (ConductivityUS <= 3.4028234663852886e38) AND (ConductivityUS >= -3.4028234663852886e38)) AND (WaterTempC = WaterTempC AND (WaterTempC <= 3.4028234663852886e38) AND (WaterTempC >= -3.4028234663852886e38)) AND (WireTensionN = WireTensionN AND (WireTensionN <= 3.4028234663852886e38) AND (WireTensionN >= -3.4028234663852886e38)) AND (WireSpeedMMin = WireSpeedMMin AND (WireSpeedMMin <= 3.4028234663852886e38) AND (WireSpeedMMin >= -3.4028234663852886e38)) AND (FlushLpm = FlushLpm AND (FlushLpm <= 3.4028234663852886e38) AND (FlushLpm >= -3.4028234663852886e38)) AND (PathLengthMm = PathLengthMm AND (PathLengthMm <= 3.4028234663852886e38) AND (PathLengthMm >= -3.4028234663852886e38)) AND (RecordMaxConductivityUS = RecordMaxConductivityUS AND (RecordMaxConductivityUS <= 3.4028234663852886e38) AND (RecordMaxConductivityUS >= -3.4028234663852886e38)) AND (RecordMinTensionN = RecordMinTensionN AND (RecordMinTensionN <= 3.4028234663852886e38) AND (RecordMinTensionN >= -3.4028234663852886e38)) AND (OpeningWidthMm = OpeningWidthMm AND (OpeningWidthMm <= 3.4028234663852886e38) AND (OpeningWidthMm >= -3.4028234663852886e38)) AND (OpeningHeightMm = OpeningHeightMm AND (OpeningHeightMm <= 3.4028234663852886e38) AND (OpeningHeightMm >= -3.4028234663852886e38)) AND (MaxProfileDeviationMm = MaxProfileDeviationMm AND (MaxProfileDeviationMm <= 3.4028234663852886e38) AND (MaxProfileDeviationMm >= -3.4028234663852886e38)) AND (PartTempC = PartTempC AND (PartTempC <= 3.4028234663852886e38) AND (PartTempC >= -3.4028234663852886e38)) AND (RaUm = RaUm AND (RaUm <= 3.4028234663852886e38) AND (RaUm >= -3.4028234663852886e38)) AND (RzUm = RzUm AND (RzUm <= 3.4028234663852886e38) AND (RzUm >= -3.4028234663852886e38)) AND (EvaluationLengthMm = EvaluationLengthMm AND (EvaluationLengthMm <= 3.4028234663852886e38) AND (EvaluationLengthMm >= -3.4028234663852886e38));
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
            v_Retained := FALSE;
            v_error := 0;
            v_state := 0;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_error := 1;
            v_state := 999;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_error := 2;
            v_state := 999;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_error := 3;
            v_state := 999;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_error := 4;
            v_state := 999;
        ELSIF NOT (ConductivityUS = ConductivityUS AND (ConductivityUS <= 3.4028234663852886e38) AND (ConductivityUS >= -3.4028234663852886e38)) THEN
            v_error := 900;
            v_state := 999;
        ELSIF NOT (WaterTempC = WaterTempC AND (WaterTempC <= 3.4028234663852886e38) AND (WaterTempC >= -3.4028234663852886e38)) THEN
            v_error := 901;
            v_state := 999;
        ELSIF NOT (WireTensionN = WireTensionN AND (WireTensionN <= 3.4028234663852886e38) AND (WireTensionN >= -3.4028234663852886e38)) THEN
            v_error := 902;
            v_state := 999;
        ELSIF NOT (WireSpeedMMin = WireSpeedMMin AND (WireSpeedMMin <= 3.4028234663852886e38) AND (WireSpeedMMin >= -3.4028234663852886e38)) THEN
            v_error := 903;
            v_state := 999;
        ELSIF NOT (FlushLpm = FlushLpm AND (FlushLpm <= 3.4028234663852886e38) AND (FlushLpm >= -3.4028234663852886e38)) THEN
            v_error := 904;
            v_state := 999;
        ELSIF NOT (PathLengthMm = PathLengthMm AND (PathLengthMm <= 3.4028234663852886e38) AND (PathLengthMm >= -3.4028234663852886e38)) THEN
            v_error := 905;
            v_state := 999;
        ELSIF NOT (RecordMaxConductivityUS = RecordMaxConductivityUS AND (RecordMaxConductivityUS <= 3.4028234663852886e38) AND (RecordMaxConductivityUS >= -3.4028234663852886e38)) THEN
            v_error := 906;
            v_state := 999;
        ELSIF NOT (RecordMinTensionN = RecordMinTensionN AND (RecordMinTensionN <= 3.4028234663852886e38) AND (RecordMinTensionN >= -3.4028234663852886e38)) THEN
            v_error := 907;
            v_state := 999;
        ELSIF NOT (OpeningWidthMm = OpeningWidthMm AND (OpeningWidthMm <= 3.4028234663852886e38) AND (OpeningWidthMm >= -3.4028234663852886e38)) THEN
            v_error := 908;
            v_state := 999;
        ELSIF NOT (OpeningHeightMm = OpeningHeightMm AND (OpeningHeightMm <= 3.4028234663852886e38) AND (OpeningHeightMm >= -3.4028234663852886e38)) THEN
            v_error := 909;
            v_state := 999;
        ELSIF NOT (MaxProfileDeviationMm = MaxProfileDeviationMm AND (MaxProfileDeviationMm <= 3.4028234663852886e38) AND (MaxProfileDeviationMm >= -3.4028234663852886e38)) THEN
            v_error := 910;
            v_state := 999;
        ELSIF NOT (PartTempC = PartTempC AND (PartTempC <= 3.4028234663852886e38) AND (PartTempC >= -3.4028234663852886e38)) THEN
            v_error := 911;
            v_state := 999;
        ELSIF NOT (RaUm = RaUm AND (RaUm <= 3.4028234663852886e38) AND (RaUm >= -3.4028234663852886e38)) THEN
            v_error := 912;
            v_state := 999;
        ELSIF NOT (RzUm = RzUm AND (RzUm <= 3.4028234663852886e38) AND (RzUm >= -3.4028234663852886e38)) THEN
            v_error := 913;
            v_state := 999;
        ELSIF NOT (EvaluationLengthMm = EvaluationLengthMm AND (EvaluationLengthMm <= 3.4028234663852886e38) AND (EvaluationLengthMm >= -3.4028234663852886e38)) THEN
            v_error := 914;
            v_state := 999;
        ELSIF (NOT GeneratorReady) OR GeneratorAlarm OR UnitAlarm OR CoreRobotAlarm THEN
            v_error := 5;
            v_state := 999;
        ELSIF (ClampOpen AND ClampClosed) OR (PulseActive AND PulseOffVerified) OR (WireMoving AND WireStopped) OR (UnitBusy AND UnitDone) OR (CoreRobotBusy AND CoreRobotDone) OR (TankEmpty AND TankLevelOK) THEN
            v_error := 6;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND (NOT WorkpiecePresent OR NOT (ConductiveStockQualified AND PathQualified AND StartHoleQualified AND WireQualified AND GuideQualified AND CoreSupportQualified AND DatumQualified AND GuardLocked AND FilterReady AND ResinReady)) THEN
            v_error := 7;
            v_state := 999;
        ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
            v_error := 8;
            v_state := 999;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (TankLevelOK AND NOT TankEmpty AND (ConductivityUS >= 5.0) AND (ConductivityUS <= 15.0) AND WaterTempValid AND (WaterTempC >= 18.0) AND (WaterTempC <= 24.0)) THEN
            v_error := 9;
            v_state := 999;
        ELSIF ((v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35)) AND (NOT (WireThreaded AND NOT WireBroken AND WireMoving AND NOT WireStopped AND (WireSpeedMMin >= 4.0) AND (WireSpeedMMin <= 6.0) AND (WireTensionN >= 8.0) AND (WireTensionN <= 12.0)) OR NOT (FlushingOK AND (FlushLpm >= 2.0) AND (FlushLpm <= 4.0))) THEN
            v_error := 10;
            v_state := 999;
        ELSIF WireBroken AND ((v_state <> 0) AND (v_state <> 55) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 75) AND (v_state <> 80) AND (v_state <> 85) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_error := 11;
            v_state := 999;
        ELSIF PulseActive AND ((v_state <> 28) AND (v_state <> 30) AND (v_state <> 35)) THEN
            v_error := 12;
            v_state := 999;
        ELSIF (v_state = 30) AND NOT PulseActive THEN
            v_error := 13;
            v_state := 999;
        ELSIF ContourComplete AND (v_state = 30) AND NOT CoreCaptured THEN
            v_error := 14;
            v_state := 999;
        ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT CoreCaptured THEN
            v_error := 15;
            v_state := 999;
        ELSIF (UnitBusy AND ((v_state <> 25) AND (v_state <> 28) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 45))) OR (UnitDone AND ((v_state <> 45) AND (v_state <> 50))) THEN
            v_error := 16;
            v_state := 999;
        ELSIF ((v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45)) AND NOT UnitBusy AND NOT UnitDone THEN
            v_error := 17;
            v_state := 999;
        ELSIF UnitDone AND (NOT RecordComplete OR NOT PathCoverageComplete OR NOT DischargeCoverageComplete OR ResultRecipe <> 90) THEN
            v_error := 18;
            v_state := 999;
        ELSIF ((v_state <> 25) AND (v_state <> 28) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
            v_error := 19;
            v_state := 999;
        ELSIF ((v_state <> 65) AND (v_state <> 70) AND (v_state <> 75) AND (v_state <> 80) AND (v_state <> 999)) AND NOT (CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff) THEN
            v_error := 20;
            v_state := 999;
        ELSIF (CoreRobotBusy AND ((v_state <> 65) AND (v_state <> 70))) OR (CoreRobotDone AND ((v_state <> 70) AND (v_state <> 75))) THEN
            v_error := 21;
            v_state := 999;
        ELSIF (v_state = 70) AND NOT CoreRobotBusy AND NOT CoreRobotDone THEN
            v_error := 22;
            v_state := 999;
        ELSIF CoreRobotDone AND (NOT CoreRecordComplete OR CoreRecipe <> 91 OR NOT CoreInTray OR NOT CoreAbsent) THEN
            v_error := 23;
            v_state := 999;
        ELSIF ((v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND (NOT (PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone) OR NOT (TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND (FlushLpm <= 0.1))) THEN
            v_error := 24;
            v_state := 999;
        ELSIF (v_state = 70) AND NOT CoreInTray AND NOT CoreGripped THEN
            v_error := 25;
            v_state := 999;
        ELSIF (ConductivityUS < 0.0) OR (ConductivityUS > 100.0) OR (WaterTempC < 0.0) OR (WaterTempC > 60.0) OR (WireTensionN < 0.0) OR (WireTensionN > 30.0) OR (WireSpeedMMin < 0.0) OR (WireSpeedMMin > 20.0) OR (FlushLpm < 0.0) OR (FlushLpm > 10.0) OR (PathLengthMm < 0.0) OR (PathLengthMm > 50.0) OR (RecordMaxConductivityUS < 0.0) OR (RecordMaxConductivityUS > 100.0) OR (RecordMinTensionN < 0.0) OR (RecordMinTensionN > 30.0) THEN
            v_error := 26;
            v_state := 999;
        ELSIF InspectAlarm THEN
            v_error := 801;
            v_state := 999;
        ELSIF InspectBusy AND InspectDone THEN
            v_error := 802;
            v_state := 999;
        ELSIF InspectDone AND ((v_state <> 205) AND (v_state <> 210)) THEN
            v_error := 803;
            v_state := 999;
        ELSIF (v_state = 205) AND NOT InspectBusy AND NOT InspectDone THEN
            v_error := 804;
            v_state := 999;
        ELSIF InspectDone AND (NOT InspectRecordComplete OR InspectRecipe <> 94 OR InspectFeature <> 1) THEN
            v_error := 805;
            v_state := 999;
        ELSIF InspectDone AND (((v_state = 205) OR (v_state = 210)) AND (NOT ContourCoverageComplete OR NOT AlignmentValid)) THEN
            v_error := 806;
            v_state := 999;
        ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220)) AND (NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) OR NOT (GuardLocked AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND (FlushLpm <= 0.1) AND CoreAbsent AND CoreInTray) OR NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff) OR NOT (InspectMethodQualified AND InspectCalibrationValid AND FrameDatumQualified AND InspectAccessQualified AND WindowCleanVerified AND LightingVerified) OR NOT (PartCleanDryVerified AND (PartTempC >= 18.0) AND (PartTempC <= 24.0))) THEN
            v_error := 807;
            v_state := 999;
        ELSIF ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 220) AND (v_state <> 999)) AND NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome) THEN
            v_error := 808;
            v_state := 999;
        ELSIF (OpeningWidthMm < 0.0) OR (OpeningWidthMm > 20.0) OR (OpeningHeightMm < 0.0) OR (OpeningHeightMm > 20.0) OR (MaxProfileDeviationMm < 0.0) OR (MaxProfileDeviationMm > 5.0) OR (PartTempC < 0.0) OR (PartTempC > 80.0) OR (RaUm < 0.0) OR (RaUm > 50.0) OR (RzUm < 0.0) OR (RzUm > 200.0) OR (EvaluationLengthMm < 0.0) OR (EvaluationLengthMm > 20.0) THEN
            v_error := 809;
            v_state := 999;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ConductiveStockQualified AND PathQualified AND StartHoleQualified AND WireQualified AND GuideQualified AND CoreSupportQualified AND DatumQualified AND GuardLocked AND FilterReady AND ResinReady AND ClampOpen AND NOT ClampClosed AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND WireThreaded AND NOT WireBroken AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND (FlushLpm <= 0.1) AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectCalibrationValid AND FrameDatumQualified AND InspectAccessQualified AND WindowCleanVerified AND LightingVerified THEN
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
                        v_state := 10;
                    END_IF;
                10:
                    IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                        v_Retained := TRUE;
                        v_state := 15;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 110;
                        v_state := 999;
                    END_IF;
                15:
                    IF TankLevelOK AND NOT TankEmpty AND (ConductivityUS >= 5.0) AND (ConductivityUS <= 15.0) AND WaterTempValid AND (WaterTempC >= 18.0) AND (WaterTempC <= 24.0) THEN
                        v_Filled := TRUE;
                        v_state := 20;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 115;
                        v_state := 999;
                    END_IF;
                20:
                    IF WireThreaded AND NOT WireBroken AND WireMoving AND NOT WireStopped AND (WireSpeedMMin >= 4.0) AND (WireSpeedMMin <= 6.0) AND (WireTensionN >= 8.0) AND (WireTensionN <= 12.0) AND FlushingOK AND (FlushLpm >= 2.0) AND (FlushLpm <= 4.0) THEN
                        v_WireEstablished := TRUE;
                        v_state := 25;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 120;
                        v_state := 999;
                    END_IF;
                25:
                    IF UnitBusy THEN
                        v_CycleStarted := TRUE;
                        v_state := 28;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 125;
                        v_state := 999;
                    END_IF;
                28:
                    IF PulseActive AND NOT PulseOffVerified THEN
                        v_SparkSeen := TRUE;
                        v_state := 30;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 128;
                        v_state := 999;
                    END_IF;
                30:
                    IF ContourComplete AND AxisStopped AND CoreCaptured THEN
                        v_CutSeen := TRUE;
                        v_state := 35;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_error := 130;
                        v_state := 999;
                    END_IF;
                35:
                    IF PulseOffVerified AND NOT PulseActive THEN
                        v_OffSeen := TRUE;
                        v_state := 40;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 135;
                        v_state := 999;
                    END_IF;
                40:
                    IF WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND TensionReleased THEN
                        v_WireStoppedSeen := TRUE;
                        v_state := 45;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 140;
                        v_state := 999;
                    END_IF;
                45:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted AND (PathLengthMm >= 19.9) AND (PathLengthMm <= 20.1) AND (RecordMaxConductivityUS <= 15.0) AND (RecordMinTensionN >= 8.0) THEN
                        v_RecordSeen := TRUE;
                        v_ProcessGood := TRUE;
                        v_state := 50;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_RecordSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_state := 50;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 145;
                        v_state := 999;
                    END_IF;
                50:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_RecordCleared := TRUE;
                        v_state := 55;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 150;
                        v_state := 999;
                    END_IF;
                55:
                    IF PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_ClearanceSeen := TRUE;
                        v_state := 60;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 155;
                        v_state := 999;
                    END_IF;
                60:
                    IF TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND (FlushLpm <= 0.1) THEN
                        v_Drained := TRUE;
                        v_state := 65;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 160;
                        v_state := 999;
                    END_IF;
                65:
                    IF CoreRobotBusy AND CoreGripped THEN
                        v_CoreStarted := TRUE;
                        v_state := 70;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 165;
                        v_state := 999;
                    END_IF;
                70:
                    IF CoreRobotDone AND NOT CoreRobotBusy AND CoreInTray AND CoreAbsent THEN
                        v_CoreSeen := TRUE;
                        v_state := 75;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 170;
                        v_state := 999;
                    END_IF;
                75:
                    IF CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone THEN
                        v_CoreCleared := TRUE;
                        v_state := 80;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 175;
                        v_state := 999;
                    END_IF;
                80:
                    IF CoreRobotHome AND CoreVacuumOff AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND v_RejectLatched THEN
                        v_RobotReturned := TRUE;
                        v_state := 85;
                    ELSIF CoreRobotHome AND CoreVacuumOff AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND v_ProcessGood AND NOT v_RejectLatched THEN
                        v_RobotReturned := TRUE;
                        v_state := 200;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 180;
                        v_state := 999;
                    END_IF;
                85:
                    IF ClampOpen AND NOT ClampClosed AND v_RejectLatched THEN
                        v_Retained := FALSE;
                        v_state := 91;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_ProcessGood AND NOT v_RejectLatched AND v_ContourGood THEN
                        v_Retained := FALSE;
                        v_state := 90;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 185;
                        v_state := 999;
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
                        v_ContourStarted := TRUE;
                        v_state := 205;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 300;
                        v_state := 999;
                    END_IF;
                205:
                    IF InspectDone AND NOT InspectBusy AND (OpeningWidthMm >= 5.975) AND (OpeningWidthMm <= 6.025) AND (OpeningHeightMm >= 3.975) AND (OpeningHeightMm <= 4.025) AND (MaxProfileDeviationMm <= 0.05) THEN
                        v_ContourSeen := TRUE;
                        v_ContourGood := TRUE;
                        v_state := 210;
                    ELSIF InspectDone AND NOT InspectBusy THEN
                        v_ContourSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_state := 210;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 305;
                        v_state := 999;
                    END_IF;
                210:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                        v_ContourCleared := TRUE;
                        v_state := 220;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 310;
                        v_state := 999;
                    END_IF;
                220:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome THEN
                        v_ContourReturned := TRUE;
                        v_state := 85;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 320;
                        v_state := 999;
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
    ClampCloseCmd := (((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 10)) OR ((v_state = 999) AND v_Retained AND NOT ClampOpen)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220));
    ClampOpenCmd := ((v_state = 85) AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND (FlushLpm <= 0.1) AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND CoreAbsent AND CoreInTray AND HandlingPermission) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    DielectricDemand := ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) OR NOT (PulseOffVerified AND NOT PulseActive);
    FlushDemand := ((v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35)) OR NOT (PulseOffVerified AND NOT PulseActive);
    WireFeedPermit := (((v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ConductiveStockQualified AND PathQualified AND StartHoleQualified AND WireQualified AND GuideQualified AND CoreSupportQualified AND DatumQualified AND GuardLocked AND FilterReady AND ResinReady AND TankLevelOK AND NOT TankEmpty AND (ConductivityUS >= 5.0) AND (ConductivityUS <= 15.0) AND WaterTempValid AND (WaterTempC >= 18.0) AND (WaterTempC <= 24.0) AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND NOT WireBroken) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    WireStopRequest := ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 28) AND (v_state <> 30) AND (v_state <> 35));
    PulsePermit := (((v_state = 28) OR (v_state = 30)) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ConductiveStockQualified AND PathQualified AND StartHoleQualified AND WireQualified AND GuideQualified AND CoreSupportQualified AND DatumQualified AND GuardLocked AND FilterReady AND ResinReady AND TankLevelOK AND NOT TankEmpty AND (ConductivityUS >= 5.0) AND (ConductivityUS <= 15.0) AND WaterTempValid AND (WaterTempC >= 18.0) AND (WaterTempC <= 24.0) AND FlushingOK AND (FlushLpm >= 2.0) AND (FlushLpm <= 4.0) AND WireThreaded AND NOT WireBroken AND WireMoving AND NOT WireStopped AND (WireSpeedMMin >= 4.0) AND (WireSpeedMMin <= 6.0) AND (WireTensionN >= 8.0) AND (WireTensionN <= 12.0) AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    PowerOffRequest := ((v_state <> 28) AND (v_state <> 30));
    ContourFeedPermit := ((v_state = 30) AND PulseActive AND NOT PulseOffVerified AND UnitBusy AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ConductiveStockQualified AND PathQualified AND StartHoleQualified AND WireQualified AND GuideQualified AND CoreSupportQualified AND DatumQualified AND GuardLocked AND FilterReady AND ResinReady AND TankLevelOK AND NOT TankEmpty AND (ConductivityUS >= 5.0) AND (ConductivityUS <= 15.0) AND WaterTempValid AND (WaterTempC >= 18.0) AND (WaterTempC <= 24.0) AND FlushingOK AND (FlushLpm >= 2.0) AND (FlushLpm <= 4.0) AND WireThreaded AND NOT WireBroken AND WireMoving AND NOT WireStopped AND (WireSpeedMMin >= 4.0) AND (WireSpeedMMin <= 6.0) AND (WireTensionN >= 8.0) AND (WireTensionN <= 12.0) AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    UnitExecute := ((v_state = 25) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ConductiveStockQualified AND PathQualified AND StartHoleQualified AND WireQualified AND GuideQualified AND CoreSupportQualified AND DatumQualified AND GuardLocked AND FilterReady AND ResinReady AND TankLevelOK AND NOT TankEmpty AND (ConductivityUS >= 5.0) AND (ConductivityUS <= 15.0) AND WaterTempValid AND (WaterTempC >= 18.0) AND (WaterTempC <= 24.0) AND FlushingOK AND (FlushLpm >= 2.0) AND (FlushLpm <= 4.0) AND WireThreaded AND NOT WireBroken AND WireMoving AND NOT WireStopped AND (WireSpeedMMin >= 4.0) AND (WireSpeedMMin <= 6.0) AND (WireTensionN >= 8.0) AND (WireTensionN <= 12.0) AND PulseOffVerified AND NOT PulseActive AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    UnitAck := (v_state = 50);
    UnitAbort := (v_state = 999);
    WireClearParkRequest := (v_state = 55) AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND TensionReleased AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff;
    DrainRequest := (((v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220));
    CoreExecute := ((v_state = 65) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND (FlushLpm <= 0.1) AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND CoreCaptured) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    CoreAck := (v_state = 75);
    CoreAbort := (v_state = 999);
    RequestedRecipe := 90;
    CoreRequestedRecipe := 91;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := v_RejectLatched OR ((v_state = 999) AND v_CycleStarted);
    UnloadPermit := (((v_state = 90) OR (v_state = 91)) AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND (FlushLpm <= 0.1) AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND ClampOpen AND NOT ClampClosed AND CoreAbsent AND HandlingPermission) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    InspectExecute := (v_state = 200) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND GuardLocked AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND (FlushLpm <= 0.1) AND CoreAbsent AND CoreInTray AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectCalibrationValid AND FrameDatumQualified AND InspectAccessQualified AND WindowCleanVerified AND LightingVerified AND PartCleanDryVerified AND (PartTempC >= 18.0) AND (PartTempC <= 24.0);
    InspectAck := (v_state = 210);
    InspectAbort := (v_state = 999);
    InspectRequestedRecipe := 94;
    InspectRequestedFeature := 1;
END_FUNCTION_BLOCK