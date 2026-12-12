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
    AirOK : BOOL;
    MaterialQualified : BOOL;
    ToolingQualified : BOOL;
    FixtureQualified : BOOL;
    BacksideClear : BOOL;
    PartLocated : BOOL;
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    HolderCoolingOK : BOOL;
    LubeSafe : BOOL;
    LubeReady : BOOL;
    LubeBusy : BOOL;
    LubeDone : BOOL;
    LubeAlarm : BOOL;
    LubeHome : BOOL;
    FilmCoverageOK : BOOL;
    SpinReady : BOOL;
    SpinTurning : BOOL;
    SpinStopped : BOOL;
    SpinAlarm : BOOL;
    HeadHome : BOOL;
    AxisStopped : BOOL;
    FormReady : BOOL;
    FormBusy : BOOL;
    FormDone : BOOL;
    FormAlarm : BOOL;
    RecordComplete : BOOL;
    PhaseOrderOK : BOOL;
    HeatContactRecorded : BOOL;
    PenetrationRecorded : BOOL;
    FormingRecorded : BOOL;
    WithdrawalRecorded : BOOL;
    FullStroke : BOOL;
    HandlingTempOK : BOOL;
    WallMm : REAL;
    DoseMg : REAL;
    SpeedRpm : REAL;
    LiveThrustN : REAL;
    LiveTorqueNm : REAL;
    PeakThrustN : REAL;
    PeakTorqueNm : REAL;
    ShoulderGapMm : REAL;
    PartTempC : REAL;
    LubeRecipe : DINT;
    FormRecipe : DINT;
    EndDwellMs : DINT;
    InspectReady : BOOL;
    InspectBusy : BOOL;
    InspectDone : BOOL;
    InspectAlarm : BOOL;
    InspectHeadHome : BOOL;
    InspectMethodQualified : BOOL;
    InspectAccessQualified : BOOL;
    InspectDatumStable : BOOL;
    InspectPartClean : BOOL;
    InspectThermalReady : BOOL;
    GeometryCoverageComplete : BOOL;
    SurfaceCoverageComplete : BOOL;
    SurfaceAccepted : BOOL;
    BoreMinMm : REAL;
    BoreMaxMm : REAL;
    UsableBushingLengthMm : REAL;
    CollarHeightMm : REAL;
    InspectRecipe : DINT;
    IndexReady : BOOL;
    IndexBusy : BOOL;
    IndexDone : BOOL;
    IndexAlarm : BOOL;
    IndexLocked : BOOL;
    IndexAtA : BOOL;
    IndexAtB : BOOL;
    IndexPathQualified : BOOL;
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
    LubeExecute : BOOL;
    LubeAck : BOOL;
    LubeAbort : BOOL;
    SpinRunCmd : BOOL;
    SpinStopCmd : BOOL;
    FormExecute : BOOL;
    FormPermit : BOOL;
    FormAck : BOOL;
    FormAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    LubeRequest : DINT;
    FormRequest : DINT;
    InspectExecute : BOOL;
    InspectAck : BOOL;
    InspectAbort : BOOL;
    InspectRequest : DINT;
    IndexExecute : BOOL;
    IndexAck : BOOL;
    IndexAbort : BOOL;
    IndexTarget : DINT;
    HoleRequest : DINT;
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
    v_faultTriggered : BOOL;
    v_faultCode : DINT;
    v_transitionGoto : DINT;
    v_transitionSet : BOOL;
    v_Retained : BOOL := FALSE;
    v_LubeStarted : BOOL := FALSE;
    v_Lubricated : BOOL := FALSE;
    v_LubeCleared : BOOL := FALSE;
    v_FormStarted : BOOL := FALSE;
    v_RecordSeen : BOOL := FALSE;
    v_ProcessQualified : BOOL := FALSE;
    v_ToolReturned : BOOL := FALSE;
    v_SpinCleared : BOOL := FALSE;
    v_Cooled : BOOL := FALSE;
    v_RejectLatched : BOOL := FALSE;
    v_InspectStarted : BOOL := FALSE;
    v_GeometryQualified : BOOL := FALSE;
    v_SurfaceQualified : BOOL := FALSE;
    v_SecondHole : BOOL := FALSE;
    v_FirstHoleQualified : BOOL := FALSE;
    v_SecondHoleQualified : BOOL := FALSE;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

v_resetGuard := (SafetyOK AND AirOK AND HolderCoolingOK AND SpinReady AND NOT LubeAlarm AND NOT SpinAlarm AND NOT FormAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND HeadHome AND AxisStopped AND SpinStopped AND NOT SpinTurning AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND LubeHome AND FormReady AND NOT FormBusy AND NOT FormDone AND PartTempC <= 60.0 AND HandlingTempOK AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectAccessQualified AND NOT InspectAlarm AND NOT IndexAlarm AND IndexPathQualified AND IndexReady AND NOT IndexBusy AND NOT IndexDone AND IndexLocked AND IndexAtA AND NOT IndexAtB) AND (WallMm = WallMm AND WallMm <= 3.4028234663852886e38 AND WallMm >= -3.4028234663852886e38) AND (DoseMg = DoseMg AND DoseMg <= 3.4028234663852886e38 AND DoseMg >= -3.4028234663852886e38) AND (SpeedRpm = SpeedRpm AND SpeedRpm <= 3.4028234663852886e38 AND SpeedRpm >= -3.4028234663852886e38) AND (LiveThrustN = LiveThrustN AND LiveThrustN <= 3.4028234663852886e38 AND LiveThrustN >= -3.4028234663852886e38) AND (LiveTorqueNm = LiveTorqueNm AND LiveTorqueNm <= 3.4028234663852886e38 AND LiveTorqueNm >= -3.4028234663852886e38) AND (PeakThrustN = PeakThrustN AND PeakThrustN <= 3.4028234663852886e38 AND PeakThrustN >= -3.4028234663852886e38) AND (PeakTorqueNm = PeakTorqueNm AND PeakTorqueNm <= 3.4028234663852886e38 AND PeakTorqueNm >= -3.4028234663852886e38) AND (ShoulderGapMm = ShoulderGapMm AND ShoulderGapMm <= 3.4028234663852886e38 AND ShoulderGapMm >= -3.4028234663852886e38) AND (PartTempC = PartTempC AND PartTempC <= 3.4028234663852886e38 AND PartTempC >= -3.4028234663852886e38) AND (BoreMinMm = BoreMinMm AND BoreMinMm <= 3.4028234663852886e38 AND BoreMinMm >= -3.4028234663852886e38) AND (BoreMaxMm = BoreMaxMm AND BoreMaxMm <= 3.4028234663852886e38 AND BoreMaxMm >= -3.4028234663852886e38) AND (UsableBushingLengthMm = UsableBushingLengthMm AND UsableBushingLengthMm <= 3.4028234663852886e38 AND UsableBushingLengthMm >= -3.4028234663852886e38) AND (CollarHeightMm = CollarHeightMm AND CollarHeightMm <= 3.4028234663852886e38 AND CollarHeightMm >= -3.4028234663852886e38);

v_recovered := FALSE;
v_faultTriggered := FALSE;
v_faultCode := 0;
v_transitionGoto := 0;
v_transitionSet := FALSE;

IF v_state = 999 THEN
    IF ResetCmd AND v_resetGuard THEN
        v_Retained := FALSE;
        v_LubeStarted := FALSE;
        v_Lubricated := FALSE;
        v_LubeCleared := FALSE;
        v_FormStarted := FALSE;
        v_RecordSeen := FALSE;
        v_ProcessQualified := FALSE;
        v_ToolReturned := FALSE;
        v_SpinCleared := FALSE;
        v_Cooled := FALSE;
        v_RejectLatched := FALSE;
        v_InspectStarted := FALSE;
        v_GeometryQualified := FALSE;
        v_SurfaceQualified := FALSE;
        v_SecondHole := FALSE;
        v_FirstHoleQualified := FALSE;
        v_SecondHoleQualified := FALSE;
        v_error := 0;
        v_state := 0;
        v_recovered := TRUE;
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
    ELSIF NOT (WallMm = WallMm AND WallMm <= 3.4028234663852886e38 AND WallMm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 900;
    ELSIF NOT (DoseMg = DoseMg AND DoseMg <= 3.4028234663852886e38 AND DoseMg >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 901;
    ELSIF NOT (SpeedRpm = SpeedRpm AND SpeedRpm <= 3.4028234663852886e38 AND SpeedRpm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 902;
    ELSIF NOT (LiveThrustN = LiveThrustN AND LiveThrustN <= 3.4028234663852886e38 AND LiveThrustN >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 903;
    ELSIF NOT (LiveTorqueNm = LiveTorqueNm AND LiveTorqueNm <= 3.4028234663852886e38 AND LiveTorqueNm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 904;
    ELSIF NOT (PeakThrustN = PeakThrustN AND PeakThrustN <= 3.4028234663852886e38 AND PeakThrustN >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 905;
    ELSIF NOT (PeakTorqueNm = PeakTorqueNm AND PeakTorqueNm <= 3.4028234663852886e38 AND PeakTorqueNm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 906;
    ELSIF NOT (ShoulderGapMm = ShoulderGapMm AND ShoulderGapMm <= 3.4028234663852886e38 AND ShoulderGapMm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 907;
    ELSIF NOT (PartTempC = PartTempC AND PartTempC <= 3.4028234663852886e38 AND PartTempC >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 908;
    ELSIF NOT (BoreMinMm = BoreMinMm AND BoreMinMm <= 3.4028234663852886e38 AND BoreMinMm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 909;
    ELSIF NOT (BoreMaxMm = BoreMaxMm AND BoreMaxMm <= 3.4028234663852886e38 AND BoreMaxMm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 910;
    ELSIF NOT (UsableBushingLengthMm = UsableBushingLengthMm AND UsableBushingLengthMm <= 3.4028234663852886e38 AND UsableBushingLengthMm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 911;
    ELSIF NOT (CollarHeightMm = CollarHeightMm AND CollarHeightMm <= 3.4028234663852886e38 AND CollarHeightMm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 912;
    ELSIF (NOT (AirOK AND HolderCoolingOK AND SpinReady)) OR LubeAlarm OR SpinAlarm OR FormAlarm THEN
        v_faultTriggered := TRUE;
        v_faultCode := 5;
    ELSIF (ClampOpen AND ClampClosed) OR (SpinTurning AND SpinStopped) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 6;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70)) AND (NOT WorkpiecePresent OR NOT PartLocated OR NOT (MaterialQualified AND ToolingQualified AND FixtureQualified AND BacksideClear AND WallMm >= 1.9 AND WallMm <= 2.1)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 7;
    ELSIF ((v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT ClampClosed THEN
        v_faultTriggered := TRUE;
        v_faultCode := 8;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 30) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91)) AND NOT (HeadHome AND AxisStopped) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 9;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 60) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91)) AND (NOT SpinStopped OR SpinTurning OR SpeedRpm > 5.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 10;
    ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND NOT (SpinTurning AND NOT SpinStopped AND SpeedRpm >= 3000.0 AND SpeedRpm <= 3400.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 11;
    ELSIF ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91)) AND (NOT (LubeReady AND NOT LubeBusy AND NOT LubeDone) OR NOT LubeHome) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 12;
    ELSIF ((v_state = 20) OR (v_state = 21)) AND NOT LubeSafe THEN
        v_faultTriggered := TRUE;
        v_faultCode := 13;
    ELSIF LubeBusy AND LubeDone THEN
        v_faultTriggered := TRUE;
        v_faultCode := 14;
    ELSIF LubeBusy AND NOT ((v_state = 20) OR (v_state = 21) OR (v_state = 22)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 15;
    ELSIF LubeDone AND NOT ((v_state = 21) OR (v_state = 22)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 16;
    ELSIF (v_state = 21) AND NOT LubeBusy AND NOT LubeDone THEN
        v_faultTriggered := TRUE;
        v_faultCode := 17;
    ELSIF FormBusy AND FormDone THEN
        v_faultTriggered := TRUE;
        v_faultCode := 18;
    ELSIF FormBusy AND NOT ((v_state = 35) OR (v_state = 40) OR (v_state = 45)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 19;
    ELSIF FormDone AND NOT ((v_state = 40) OR (v_state = 45)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 20;
    ELSIF (v_state = 40) AND NOT FormBusy AND NOT FormDone THEN
        v_faultTriggered := TRUE;
        v_faultCode := 21;
    ELSIF ((v_state = 40) OR (v_state = 45)) AND FormDone AND NOT (RecordComplete AND FormRecipe = 33) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 22;
    ELSIF NOT ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 999)) AND NOT (FormReady AND NOT FormBusy AND NOT FormDone) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 23;
    ELSIF ((v_state = 70) OR (v_state = 90) OR (v_state = 91)) AND (PartTempC > 60.0 OR NOT HandlingTempOK) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 24;
    ELSIF (WallMm < 0.0 OR WallMm > 10.0 OR DoseMg < 0.0 OR DoseMg > 50.0 OR SpeedRpm < 0.0 OR SpeedRpm > 4000.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 25;
    ELSIF (LiveThrustN < 0.0 OR LiveThrustN > 2500.0 OR LiveTorqueNm < 0.0 OR LiveTorqueNm > 25.0 OR PeakThrustN < 0.0 OR PeakThrustN > 2500.0 OR PeakTorqueNm < 0.0 OR PeakTorqueNm > 25.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 26;
    ELSIF (ShoulderGapMm < 0.0 OR ShoulderGapMm > 5.0 OR EndDwellMs < 0 OR EndDwellMs > 10000 OR PartTempC < 0.0 OR PartTempC > 900.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 27;
    ELSIF InspectAlarm THEN
        v_faultTriggered := TRUE;
        v_faultCode := 700;
    ELSIF InspectBusy AND InspectDone THEN
        v_faultTriggered := TRUE;
        v_faultCode := 701;
    ELSIF InspectBusy AND NOT ((v_state = 200) OR (v_state = 201) OR (v_state = 202)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 702;
    ELSIF InspectDone AND NOT ((v_state = 201) OR (v_state = 202)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 703;
    ELSIF (v_state = 201) AND NOT InspectBusy AND NOT InspectDone THEN
        v_faultTriggered := TRUE;
        v_faultCode := 704;
    ELSIF ((v_state = 201) OR (v_state = 202)) AND InspectDone AND (InspectRecipe <> 35 OR NOT GeometryCoverageComplete) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 705;
    ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND (NOT (ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND PartLocated) OR NOT (HeadHome AND AxisStopped AND SpinStopped AND NOT SpinTurning AND SpeedRpm <= 5.0 AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND LubeHome AND FormReady AND NOT FormBusy AND NOT FormDone) OR NOT (InspectMethodQualified AND InspectAccessQualified)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 706;
    ELSIF ((v_state = 201) OR (v_state = 202)) AND NOT (InspectDatumStable AND InspectPartClean AND InspectThermalReady AND PartTempC <= 40.0 AND HandlingTempOK) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 707;
    ELSIF NOT ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 999)) AND NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 708;
    ELSIF (BoreMinMm < 0.0 OR BoreMaxMm > 10.0 OR BoreMinMm > BoreMaxMm OR UsableBushingLengthMm < 0.0 OR UsableBushingLengthMm > 15.0 OR CollarHeightMm < 0.0 OR CollarHeightMm > 5.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 709;
    ELSIF IndexAlarm THEN
        v_faultTriggered := TRUE;
        v_faultCode := 800;
    ELSIF IndexAtA AND IndexAtB THEN
        v_faultTriggered := TRUE;
        v_faultCode := 801;
    ELSIF IndexBusy AND IndexDone THEN
        v_faultTriggered := TRUE;
        v_faultCode := 802;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 300)) AND (NOT (IndexReady AND NOT IndexBusy AND NOT IndexDone AND IndexLocked) OR (v_SecondHole AND NOT IndexAtB) OR (NOT v_SecondHole AND NOT IndexAtA)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 803;
    ELSIF ((v_state = 300) OR (v_state = 301) OR (v_state = 302) OR (v_state = 303)) AND (NOT (ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND PartLocated AND MaterialQualified AND ToolingQualified AND FixtureQualified AND BacksideClear) OR NOT (HeadHome AND AxisStopped AND SpinStopped AND NOT SpinTurning AND SpeedRpm <= 5.0 AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND LubeHome AND FormReady AND NOT FormBusy AND NOT FormDone AND PartTempC <= 60.0 AND HandlingTempOK) OR NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome) OR NOT IndexPathQualified) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 804;
    ELSIF IndexBusy AND NOT ((v_state = 301) OR (v_state = 302) OR (v_state = 303)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 805;
    ELSIF IndexDone AND NOT ((v_state = 302) OR (v_state = 303)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 806;
    ELSIF (v_state = 302) AND NOT IndexBusy AND NOT IndexDone THEN
        v_faultTriggered := TRUE;
        v_faultCode := 807;
    ELSIF (v_state = 302) AND IndexDone AND (NOT IndexLocked OR NOT ((v_SecondHole AND IndexAtA AND NOT IndexAtB) OR (NOT v_SecondHole AND IndexAtB AND NOT IndexAtA))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 808;
    ELSIF ((v_state = 0) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91)) AND (NOT (IndexReady AND NOT IndexBusy AND NOT IndexDone AND IndexLocked) OR NOT IndexAtA OR IndexAtB) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 809;
    END_IF;

    IF v_faultTriggered THEN
        v_error := v_faultCode;
        v_state := 999;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND PartLocated AND MaterialQualified AND ToolingQualified AND FixtureQualified AND BacksideClear AND WallMm >= 1.9 AND WallMm <= 2.1 AND AirOK AND HolderCoolingOK AND SpinReady AND ClampOpen AND NOT ClampClosed AND HeadHome AND AxisStopped AND SpinStopped AND NOT SpinTurning AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND LubeHome AND LubeSafe AND FormReady AND NOT FormBusy AND NOT FormDone AND PartTempC <= 60.0 AND HandlingTempOK AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectAccessQualified AND IndexReady AND NOT IndexBusy AND NOT IndexDone AND IndexLocked AND IndexAtA AND NOT IndexAtB AND IndexPathQualified THEN
                    v_transitionGoto := 10;
                    v_transitionSet := TRUE;
                    v_Retained := FALSE;
                    v_LubeStarted := FALSE;
                    v_Lubricated := FALSE;
                    v_LubeCleared := FALSE;
                    v_FormStarted := FALSE;
                    v_RecordSeen := FALSE;
                    v_ProcessQualified := FALSE;
                    v_ToolReturned := FALSE;
                    v_SpinCleared := FALSE;
                    v_Cooled := FALSE;
                    v_RejectLatched := FALSE;
                    v_InspectStarted := FALSE;
                    v_GeometryQualified := FALSE;
                    v_SurfaceQualified := FALSE;
                    v_SecondHole := FALSE;
                    v_FirstHoleQualified := FALSE;
                    v_SecondHoleQualified := FALSE;
                END_IF;
            10:
                IF ClampClosed AND NOT ClampOpen AND PartLocated AND WorkpiecePresent THEN
                    v_transitionGoto := 20;
                    v_transitionSet := TRUE;
                    v_Retained := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 110;
                END_IF;
            20:
                IF LubeBusy THEN
                    v_transitionGoto := 21;
                    v_transitionSet := TRUE;
                    v_LubeStarted := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 120;
                END_IF;
            21:
                IF LubeDone AND NOT LubeBusy AND FilmCoverageOK AND LubeRecipe = 34 AND DoseMg >= 8.0 AND DoseMg <= 12.0 THEN
                    v_transitionGoto := 22;
                    v_transitionSet := TRUE;
                    v_Lubricated := TRUE;
                ELSIF LubeDone AND NOT LubeBusy THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 621;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 121;
                END_IF;
            22:
                IF LubeReady AND NOT LubeBusy AND NOT LubeDone THEN
                    v_transitionGoto := 25;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 122;
                END_IF;
            25:
                IF LubeHome THEN
                    v_transitionGoto := 30;
                    v_transitionSet := TRUE;
                    v_LubeCleared := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 125;
                END_IF;
            30:
                IF SpinTurning AND NOT SpinStopped AND SpeedRpm >= 3000.0 AND SpeedRpm <= 3400.0 THEN
                    v_transitionGoto := 35;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 130;
                END_IF;
            35:
                IF FormBusy THEN
                    v_transitionGoto := 40;
                    v_transitionSet := TRUE;
                    v_FormStarted := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 135;
                END_IF;
            40:
                IF FormDone AND NOT FormBusy AND PhaseOrderOK AND HeatContactRecorded AND PenetrationRecorded AND FormingRecorded AND WithdrawalRecorded AND FullStroke AND PeakThrustN >= 800.0 AND PeakThrustN <= 1800.0 AND PeakTorqueNm <= 15.0 AND ShoulderGapMm >= 1.0 AND ShoulderGapMm <= 1.4 AND EndDwellMs <= 100 THEN
                    v_transitionGoto := 45;
                    v_transitionSet := TRUE;
                    v_RecordSeen := TRUE;
                    v_ProcessQualified := TRUE;
                ELSIF FormDone AND NOT FormBusy THEN
                    v_transitionGoto := 45;
                    v_transitionSet := TRUE;
                    v_RecordSeen := TRUE;
                    v_RejectLatched := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 140;
                END_IF;
            45:
                IF FormReady AND NOT FormBusy AND NOT FormDone THEN
                    v_transitionGoto := 50;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 145;
                END_IF;
            50:
                IF HeadHome AND AxisStopped THEN
                    v_transitionGoto := 55;
                    v_transitionSet := TRUE;
                    v_ToolReturned := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 150;
                END_IF;
            55:
                IF SpinStopped AND NOT SpinTurning AND SpeedRpm <= 5.0 THEN
                    v_transitionGoto := 60;
                    v_transitionSet := TRUE;
                    v_SpinCleared := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 155;
                END_IF;
            60:
                IF v_elapsedMs >= 500 AND PartTempC <= 60.0 AND HandlingTempOK AND v_RejectLatched THEN
                    v_transitionGoto := 300;
                    v_transitionSet := TRUE;
                    v_Cooled := TRUE;
                ELSIF v_elapsedMs >= 500 AND PartTempC <= 60.0 AND HandlingTempOK AND v_ProcessQualified AND NOT v_RejectLatched THEN
                    v_transitionGoto := 200;
                    v_transitionSet := TRUE;
                    v_Cooled := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 160;
                END_IF;
            70:
                IF ClampOpen AND NOT ClampClosed AND v_RejectLatched THEN
                    v_transitionGoto := 91;
                    v_transitionSet := TRUE;
                ELSIF ClampOpen AND NOT ClampClosed AND v_ProcessQualified AND NOT v_RejectLatched AND v_GeometryQualified AND v_FirstHoleQualified AND v_SecondHoleQualified THEN
                    v_transitionGoto := 90;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 170;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_transitionGoto := 0;
                    v_transitionSet := TRUE;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_transitionGoto := 0;
                    v_transitionSet := TRUE;
                END_IF;
            200:
                IF InspectBusy THEN
                    v_transitionGoto := 201;
                    v_transitionSet := TRUE;
                    v_InspectStarted := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 300;
                END_IF;
            201:
                IF InspectDone AND NOT InspectBusy AND BoreMinMm >= 5.35 AND BoreMaxMm <= 5.45 AND UsableBushingLengthMm >= 5.0 AND CollarHeightMm >= 1.0 AND CollarHeightMm <= 1.4 THEN
                    v_transitionGoto := 202;
                    v_transitionSet := TRUE;
                    v_GeometryQualified := TRUE;
                    v_SurfaceQualified := FALSE;
                ELSIF InspectDone AND NOT InspectBusy THEN
                    v_transitionGoto := 202;
                    v_transitionSet := TRUE;
                    v_RejectLatched := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 301;
                END_IF;
            202:
                IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                    v_transitionGoto := 203;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 302;
                END_IF;
            203:
                IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome THEN
                    v_transitionGoto := 300;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 303;
                END_IF;
            300:
                IF NOT v_SecondHole AND v_RejectLatched AND v_Retained AND v_LubeStarted AND v_Lubricated AND v_LubeCleared AND v_FormStarted AND v_RecordSeen AND v_ToolReturned AND v_SpinCleared AND v_Cooled THEN
                    v_transitionGoto := 70;
                    v_transitionSet := TRUE;
                ELSIF NOT v_SecondHole AND v_ProcessQualified AND NOT v_RejectLatched AND v_InspectStarted AND v_GeometryQualified AND v_Retained AND v_LubeStarted AND v_Lubricated AND v_LubeCleared AND v_FormStarted AND v_RecordSeen AND v_ToolReturned AND v_SpinCleared AND v_Cooled THEN
                    v_transitionGoto := 301;
                    v_transitionSet := TRUE;
                    v_FirstHoleQualified := TRUE;
                ELSIF v_SecondHole AND v_ProcessQualified AND NOT v_RejectLatched AND v_InspectStarted AND v_GeometryQualified AND v_Retained AND v_LubeStarted AND v_Lubricated AND v_LubeCleared AND v_FormStarted AND v_RecordSeen AND v_ToolReturned AND v_SpinCleared AND v_Cooled THEN
                    v_transitionGoto := 301;
                    v_transitionSet := TRUE;
                    v_SecondHoleQualified := TRUE;
                ELSIF v_SecondHole AND v_RejectLatched AND v_Retained AND v_LubeStarted AND v_Lubricated AND v_LubeCleared AND v_FormStarted AND v_RecordSeen AND v_ToolReturned AND v_SpinCleared AND v_Cooled THEN
                    v_transitionGoto := 301;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 400;
                END_IF;
            301:
                IF IndexBusy THEN
                    v_transitionGoto := 302;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 401;
                END_IF;
            302:
                IF IndexDone AND NOT IndexBusy AND IndexLocked AND ((v_SecondHole AND IndexAtA AND NOT IndexAtB) OR (NOT v_SecondHole AND IndexAtB AND NOT IndexAtA)) THEN
                    v_transitionGoto := 303;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 402;
                END_IF;
            303:
                IF IndexReady AND NOT IndexBusy AND NOT IndexDone AND IndexLocked AND v_SecondHole AND IndexAtA AND NOT IndexAtB THEN
                    v_transitionGoto := 70;
                    v_transitionSet := TRUE;
                ELSIF IndexReady AND NOT IndexBusy AND NOT IndexDone AND IndexLocked AND NOT v_SecondHole AND IndexAtB AND NOT IndexAtA THEN
                    v_transitionGoto := 20;
                    v_transitionSet := TRUE;
                    v_SecondHole := TRUE;
                    v_Retained := TRUE;
                    v_LubeStarted := FALSE;
                    v_Lubricated := FALSE;
                    v_LubeCleared := FALSE;
                    v_FormStarted := FALSE;
                    v_RecordSeen := FALSE;
                    v_ProcessQualified := FALSE;
                    v_ToolReturned := FALSE;
                    v_SpinCleared := FALSE;
                    v_Cooled := FALSE;
                    v_RejectLatched := FALSE;
                    v_InspectStarted := FALSE;
                    v_GeometryQualified := FALSE;
                    v_SurfaceQualified := FALSE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_error := 403;
                END_IF;
        END_CASE;

        IF v_transitionSet THEN
            v_state := v_transitionGoto;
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
ClampCloseCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) OR ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203))) OR ((v_state = 300) OR (v_state = 301) OR (v_state = 302) OR (v_state = 303));
ClampOpenCmd := (v_state = 70) AND HeadHome AND AxisStopped AND SpinStopped AND NOT SpinTurning AND SpeedRpm <= 5.0 AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND LubeHome AND FormReady AND NOT FormBusy AND NOT FormDone AND PartTempC <= 60.0 AND HandlingTempOK AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND IndexReady AND NOT IndexBusy AND NOT IndexDone AND IndexLocked AND IndexAtA AND NOT IndexAtB;
LubeExecute := (v_state = 20) AND ClampClosed AND NOT ClampOpen AND PartLocated AND WorkpiecePresent AND HeadHome AND AxisStopped AND SpinStopped AND NOT SpinTurning AND LubeSafe AND FormReady AND NOT FormBusy AND NOT FormDone;
LubeAck := (v_state = 22);
LubeAbort := (v_state = 999);
SpinRunCmd := ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND ClampClosed AND NOT ClampOpen AND PartLocated AND WorkpiecePresent AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND LubeHome AND HolderCoolingOK;
SpinStopCmd := (((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999)) OR ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203))) OR ((v_state = 300) OR (v_state = 301) OR (v_state = 302) OR (v_state = 303));
FormExecute := (v_state = 35) AND ClampClosed AND NOT ClampOpen AND PartLocated AND WorkpiecePresent AND MaterialQualified AND ToolingQualified AND FixtureQualified AND BacksideClear AND WallMm >= 1.9 AND WallMm <= 2.1 AND SpinTurning AND NOT SpinStopped AND SpeedRpm >= 3000.0 AND SpeedRpm <= 3400.0 AND HeadHome AND AxisStopped AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND LubeHome;
FormPermit := ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND ClampClosed AND NOT ClampOpen AND PartLocated AND WorkpiecePresent AND MaterialQualified AND ToolingQualified AND FixtureQualified AND BacksideClear AND WallMm >= 1.9 AND WallMm <= 2.1 AND SpinTurning AND NOT SpinStopped AND SpeedRpm >= 3000.0 AND SpeedRpm <= 3400.0 AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND LubeHome AND HolderCoolingOK;
FormAck := (v_state = 45);
FormAbort := (v_state = 999);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
Quarantine := (v_RejectLatched OR ((v_state = 999) AND v_FormStarted)) OR ((v_state = 999) AND v_FirstHoleQualified);
LubeRequest := 34;
FormRequest := 33;
InspectExecute := (v_state = 200) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND PartLocated AND HeadHome AND AxisStopped AND SpinStopped AND NOT SpinTurning AND SpeedRpm <= 5.0 AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND LubeHome AND FormReady AND NOT FormBusy AND NOT FormDone AND InspectMethodQualified AND InspectAccessQualified AND InspectDatumStable AND InspectPartClean AND InspectThermalReady AND PartTempC <= 40.0 AND HandlingTempOK AND InspectHeadHome;
InspectAck := (v_state = 202);
InspectAbort := (v_state = 999);
InspectRequest := 35;
IndexExecute := (v_state = 301) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND PartLocated AND MaterialQualified AND ToolingQualified AND FixtureQualified AND BacksideClear AND HeadHome AND AxisStopped AND SpinStopped AND NOT SpinTurning AND SpeedRpm <= 5.0 AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND LubeHome AND FormReady AND NOT FormBusy AND NOT FormDone AND PartTempC <= 60.0 AND HandlingTempOK AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND IndexPathQualified;
IndexAck := (v_state = 303);
IndexAbort := (v_state = 999);
IF v_SecondHole THEN
    IndexTarget := 1;
ELSE
    IndexTarget := 2;
END_IF;
IF v_SecondHole THEN
    HoleRequest := 2;
ELSE
    HoleRequest := 1;
END_IF;

END_FUNCTION_BLOCK