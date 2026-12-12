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
    HubLocated : BOOL;
    ShaftLocated : BOOL;
    GuideQualified : BOOL;
    FixtureQualified : BOOL;
    DrawingQualified : BOOL;
    MethodQualified : BOOL;
    ForceCalibrationValid : BOOL;
    TorqueCalibrationValid : BOOL;
    PositionCalibrationValid : BOOL;
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    UnitReady : BOOL;
    UnitBusy : BOOL;
    UnitDone : BOOL;
    UnitAlarm : BOOL;
    RecordComplete : BOOL;
    RecordAligned : BOOL;
    RecordAccepted : BOOL;
    ActualSplineEngaged : BOOL;
    LinearHome : BOOL;
    LinearStopped : BOOL;
    LinearHeld : BOOL;
    RotationStopped : BOOL;
    CouplerClear : BOOL;
    LoadRemoved : BOOL;
    HandlingPermission : BOOL;
    ResultStep : DINT;
    ResultRecipe : DINT;
    LiveForceN : REAL;
    LiveTorqueNm : REAL;
    LivePositionMm : REAL;
    LiveSpeedRpm : REAL;
    RecordSlipForceN : REAL;
    RecordSlipDepthMm : REAL;
    RecordSearchAngleDeg : REAL;
    RecordPressForceN : REAL;
    RecordPressPositionMm : REAL;
    GeoReady : BOOL;
    GeoBusy : BOOL;
    GeoDone : BOOL;
    GeoAlarm : BOOL;
    GeoHeadHome : BOOL;
    GeoMethodQualified : BOOL;
    GeoCalibrationValid : BOOL;
    DatumStable : BOOL;
    AccessQualified : BOOL;
    PartClean : BOOL;
    GeoRecordComplete : BOOL;
    GeoCoverageComplete : BOOL;
    GeoRecipe : DINT;
    GeoFeature : DINT;
    SeatingGapMm : REAL;
    TipHeightMm : REAL;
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
    UnitExecute : BOOL;
    UnitAck : BOOL;
    UnitAbort : BOOL;
    PressInhibit : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    UnloadPermit : BOOL;
    RequestedStep : DINT;
    RequestedRecipe : DINT;
    GeoExecute : BOOL;
    GeoAck : BOOL;
    GeoAbort : BOOL;
    GeoRequest : DINT;
    GeoRequestedRecipe : DINT;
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
    v_retained : BOOL;
    v_alignStarted : BOOL;
    v_alignSeen : BOOL;
    v_alignGood : BOOL;
    v_alignCleared : BOOL;
    v_pressStarted : BOOL;
    v_pressSeen : BOOL;
    v_pressGood : BOOL;
    v_pressCleared : BOOL;
    v_returnStarted : BOOL;
    v_returnSeen : BOOL;
    v_returnCleared : BOOL;
    v_releaseVerified : BOOL;
    v_rejectLatched : BOOL;
    v_gapStarted : BOOL;
    v_gapSeen : BOOL;
    v_gapGood : BOOL;
    v_gapCleared : BOOL;
    v_tipStarted : BOOL;
    v_tipSeen : BOOL;
    v_tipGood : BOOL;
    v_tipCleared : BOOL;
    v_geometryComplete : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_elapsedMs := v_elapsedMs + CycleMs;

v_recovered := FALSE;
v_faulted := FALSE;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND LinearHome AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1) AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome AND NOT GeoAlarm)
        AND (LiveForceN = LiveForceN AND LiveForceN <= 3.4028234663852886E38 AND LiveForceN >= -3.4028234663852886E38)
        AND (LiveTorqueNm = LiveTorqueNm AND LiveTorqueNm <= 3.4028234663852886E38 AND LiveTorqueNm >= -3.4028234663852886E38)
        AND (LivePositionMm = LivePositionMm AND LivePositionMm <= 3.4028234663852886E38 AND LivePositionMm >= -3.4028234663852886E38)
        AND (LiveSpeedRpm = LiveSpeedRpm AND LiveSpeedRpm <= 3.4028234663852886E38 AND LiveSpeedRpm >= -3.4028234663852886E38)
        AND (RecordSlipForceN = RecordSlipForceN AND RecordSlipForceN <= 3.4028234663852886E38 AND RecordSlipForceN >= -3.4028234663852886E38)
        AND (RecordSlipDepthMm = RecordSlipDepthMm AND RecordSlipDepthMm <= 3.4028234663852886E38 AND RecordSlipDepthMm >= -3.4028234663852886E38)
        AND (RecordSearchAngleDeg = RecordSearchAngleDeg AND RecordSearchAngleDeg <= 3.4028234663852886E38 AND RecordSearchAngleDeg >= -3.4028234663852886E38)
        AND (RecordPressForceN = RecordPressForceN AND RecordPressForceN <= 3.4028234663852886E38 AND RecordPressForceN >= -3.4028234663852886E38)
        AND (RecordPressPositionMm = RecordPressPositionMm AND RecordPressPositionMm <= 3.4028234663852886E38 AND RecordPressPositionMm >= -3.4028234663852886E38)
        AND (SeatingGapMm = SeatingGapMm AND SeatingGapMm <= 3.4028234663852886E38 AND SeatingGapMm >= -3.4028234663852886E38)
        AND (TipHeightMm = TipHeightMm AND TipHeightMm <= 3.4028234663852886E38 AND TipHeightMm >= -3.4028234663852886E38);
    IF ResetCmd AND v_resetGuard THEN
        v_retained := FALSE;
        v_alignStarted := FALSE;
        v_alignSeen := FALSE;
        v_alignGood := FALSE;
        v_alignCleared := FALSE;
        v_pressStarted := FALSE;
        v_pressSeen := FALSE;
        v_pressGood := FALSE;
        v_pressCleared := FALSE;
        v_returnStarted := FALSE;
        v_returnSeen := FALSE;
        v_returnCleared := FALSE;
        v_releaseVerified := FALSE;
        v_rejectLatched := FALSE;
        v_gapStarted := FALSE;
        v_gapSeen := FALSE;
        v_gapGood := FALSE;
        v_gapCleared := FALSE;
        v_tipStarted := FALSE;
        v_tipSeen := FALSE;
        v_tipGood := FALSE;
        v_tipCleared := FALSE;
        v_geometryComplete := FALSE;
        v_error := 0;
        v_state := 0;
        v_recovered := TRUE;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_state := 999;
        v_error := 1;
        v_faulted := TRUE;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_state := 999;
        v_error := 2;
        v_faulted := TRUE;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_state := 999;
        v_error := 3;
        v_faulted := TRUE;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_state := 999;
        v_error := 4;
        v_faulted := TRUE;
    ELSIF NOT (LiveForceN = LiveForceN AND LiveForceN <= 3.4028234663852886E38 AND LiveForceN >= -3.4028234663852886E38) THEN
        v_state := 999;
        v_error := 900;
        v_faulted := TRUE;
    ELSIF NOT (LiveTorqueNm = LiveTorqueNm AND LiveTorqueNm <= 3.4028234663852886E38 AND LiveTorqueNm >= -3.4028234663852886E38) THEN
        v_state := 999;
        v_error := 901;
        v_faulted := TRUE;
    ELSIF NOT (LivePositionMm = LivePositionMm AND LivePositionMm <= 3.4028234663852886E38 AND LivePositionMm >= -3.4028234663852886E38) THEN
        v_state := 999;
        v_error := 902;
        v_faulted := TRUE;
    ELSIF NOT (LiveSpeedRpm = LiveSpeedRpm AND LiveSpeedRpm <= 3.4028234663852886E38 AND LiveSpeedRpm >= -3.4028234663852886E38) THEN
        v_state := 999;
        v_error := 903;
        v_faulted := TRUE;
    ELSIF NOT (RecordSlipForceN = RecordSlipForceN AND RecordSlipForceN <= 3.4028234663852886E38 AND RecordSlipForceN >= -3.4028234663852886E38) THEN
        v_state := 999;
        v_error := 904;
        v_faulted := TRUE;
    ELSIF NOT (RecordSlipDepthMm = RecordSlipDepthMm AND RecordSlipDepthMm <= 3.4028234663852886E38 AND RecordSlipDepthMm >= -3.4028234663852886E38) THEN
        v_state := 999;
        v_error := 905;
        v_faulted := TRUE;
    ELSIF NOT (RecordSearchAngleDeg = RecordSearchAngleDeg AND RecordSearchAngleDeg <= 3.4028234663852886E38 AND RecordSearchAngleDeg >= -3.4028234663852886E38) THEN
        v_state := 999;
        v_error := 906;
        v_faulted := TRUE;
    ELSIF NOT (RecordPressForceN = RecordPressForceN AND RecordPressForceN <= 3.4028234663852886E38 AND RecordPressForceN >= -3.4028234663852886E38) THEN
        v_state := 999;
        v_error := 907;
        v_faulted := TRUE;
    ELSIF NOT (RecordPressPositionMm = RecordPressPositionMm AND RecordPressPositionMm <= 3.4028234663852886E38 AND RecordPressPositionMm >= -3.4028234663852886E38) THEN
        v_state := 999;
        v_error := 908;
        v_faulted := TRUE;
    ELSIF NOT (SeatingGapMm = SeatingGapMm AND SeatingGapMm <= 3.4028234663852886E38 AND SeatingGapMm >= -3.4028234663852886E38) THEN
        v_state := 999;
        v_error := 909;
        v_faulted := TRUE;
    ELSIF NOT (TipHeightMm = TipHeightMm AND TipHeightMm <= 3.4028234663852886E38 AND TipHeightMm >= -3.4028234663852886E38) THEN
        v_state := 999;
        v_error := 910;
        v_faulted := TRUE;
    ELSIF UnitAlarm THEN
        v_state := 999;
        v_error := 5;
        v_faulted := TRUE;
    ELSIF (ClampOpen AND ClampClosed) OR (UnitBusy AND UnitDone) THEN
        v_state := 999;
        v_error := 6;
        v_faulted := TRUE;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75)) AND (NOT WorkpiecePresent OR NOT (HubLocated AND ShaftLocated AND GuideQualified AND FixtureQualified AND DrawingQualified AND MethodQualified AND ForceCalibrationValid AND TorqueCalibrationValid AND PositionCalibrationValid)) THEN
        v_state := 999;
        v_error := 7;
        v_faulted := TRUE;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
        v_state := 999;
        v_error := 8;
        v_faulted := TRUE;
    ELSIF UnitBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70)) THEN
        v_state := 999;
        v_error := 9;
        v_faulted := TRUE;
    ELSIF UnitDone AND ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 65) AND (v_state <> 70)) THEN
        v_state := 999;
        v_error := 10;
        v_faulted := TRUE;
    ELSIF ((v_state = 25) OR (v_state = 45) OR (v_state = 65)) AND NOT UnitBusy AND NOT UnitDone THEN
        v_state := 999;
        v_error := 11;
        v_faulted := TRUE;
    ELSIF UnitDone AND (NOT RecordComplete OR ResultRecipe <> 63) THEN
        v_state := 999;
        v_error := 12;
        v_faulted := TRUE;
    ELSIF UnitDone AND (((v_state = 25) OR (v_state = 30)) AND ResultStep <> 1) OR (UnitDone AND ((v_state = 45) OR (v_state = 50)) AND ResultStep <> 2) OR (UnitDone AND ((v_state = 65) OR (v_state = 70)) AND ResultStep <> 3) THEN
        v_state := 999;
        v_error := 13;
        v_faulted := TRUE;
    ELSIF ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
        v_state := 999;
        v_error := 14;
        v_faulted := TRUE;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND NOT (LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND LinearHome AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1)) THEN
        v_state := 999;
        v_error := 15;
        v_faulted := TRUE;
    ELSIF (v_state = 20) AND NOT UnitBusy AND NOT (LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND LinearHome AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1)) THEN
        v_state := 999;
        v_error := 16;
        v_faulted := TRUE;
    ELSIF (v_state = 35) AND NOT (LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0)) THEN
        v_state := 999;
        v_error := 17;
        v_faulted := TRUE;
    ELSIF (v_state = 35) AND v_alignGood AND NOT v_rejectLatched AND NOT (LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND ActualSplineEngaged AND (LivePositionMm >= 2.0) AND (LivePositionMm <= 3.0)) THEN
        v_state := 999;
        v_error := 18;
        v_faulted := TRUE;
    ELSIF (v_state = 40) AND NOT UnitBusy AND NOT (LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND ActualSplineEngaged AND (LivePositionMm >= 2.0) AND (LivePositionMm <= 3.0)) THEN
        v_state := 999;
        v_error := 19;
        v_faulted := TRUE;
    ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND (NOT ActualSplineEngaged OR NOT RotationStopped OR (LiveSpeedRpm <> 0.0)) THEN
        v_state := 999;
        v_error := 20;
        v_faulted := TRUE;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35)) AND ((LiveForceN > 120.0) OR (LiveTorqueNm < -3.0) OR (LiveTorqueNm > 3.0) OR (LiveSpeedRpm < -8.0) OR (LiveSpeedRpm > 8.0)) THEN
        v_state := 999;
        v_error := 21;
        v_faulted := TRUE;
    ELSIF (LiveForceN < 0.0) OR (LiveForceN > 1300.0) OR (LiveTorqueNm < -8.0) OR (LiveTorqueNm > 8.0) OR (LivePositionMm < 0.0) OR (LivePositionMm > 25.0) OR (LiveSpeedRpm < -20.0) OR (LiveSpeedRpm > 20.0) THEN
        v_state := 999;
        v_error := 22;
        v_faulted := TRUE;
    ELSIF (RecordSlipForceN < 0.0) OR (RecordSlipForceN > 1300.0) OR (RecordSlipDepthMm < 0.0) OR (RecordSlipDepthMm > 25.0) OR (RecordSearchAngleDeg < 0.0) OR (RecordSearchAngleDeg > 360.0) OR (RecordPressForceN < 0.0) OR (RecordPressForceN > 1300.0) OR (RecordPressPositionMm < 0.0) OR (RecordPressPositionMm > 25.0) THEN
        v_state := 999;
        v_error := 23;
        v_faulted := TRUE;
    ELSIF GeoAlarm THEN
        v_state := 999;
        v_error := 700;
        v_faulted := TRUE;
    ELSIF GeoBusy AND GeoDone THEN
        v_state := 999;
        v_error := 701;
        v_faulted := TRUE;
    ELSIF GeoBusy AND ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 230) AND (v_state <> 235) AND (v_state <> 240)) THEN
        v_state := 999;
        v_error := 702;
        v_faulted := TRUE;
    ELSIF GeoDone AND ((v_state <> 205) AND (v_state <> 210) AND (v_state <> 235) AND (v_state <> 240)) THEN
        v_state := 999;
        v_error := 703;
        v_faulted := TRUE;
    ELSIF ((v_state = 205) OR (v_state = 235)) AND NOT GeoBusy AND NOT GeoDone THEN
        v_state := 999;
        v_error := 704;
        v_faulted := TRUE;
    ELSIF GeoDone AND (GeoRecipe <> 66 OR NOT GeoRecordComplete OR NOT GeoCoverageComplete) THEN
        v_state := 999;
        v_error := 705;
        v_faulted := TRUE;
    ELSIF GeoDone AND (((v_state = 205) OR (v_state = 210)) AND GeoFeature <> 1) OR (GeoDone AND ((v_state = 235) OR (v_state = 240)) AND GeoFeature <> 2) THEN
        v_state := 999;
        v_error := 706;
        v_faulted := TRUE;
    ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) AND (NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) OR NOT (HubLocated AND ShaftLocated AND GuideQualified AND FixtureQualified AND DrawingQualified AND MethodQualified AND ForceCalibrationValid AND TorqueCalibrationValid AND PositionCalibrationValid AND GeoMethodQualified AND GeoCalibrationValid AND DatumStable AND AccessQualified AND PartClean) OR NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) OR NOT (LinearHome AND LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1))) THEN
        v_state := 999;
        v_error := 707;
        v_faulted := TRUE;
    ELSIF ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 220) AND (v_state <> 230) AND (v_state <> 235) AND (v_state <> 240) AND (v_state <> 250) AND (v_state <> 999)) AND NOT (GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome) THEN
        v_state := 999;
        v_error := 708;
        v_faulted := TRUE;
    ELSIF (SeatingGapMm < 0.0) OR (SeatingGapMm > 2.0) OR (TipHeightMm < 0.0) OR (TipHeightMm > 25.0) THEN
        v_state := 999;
        v_error := 709;
        v_faulted := TRUE;
    ELSE
        v_transitioned := FALSE;
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND HubLocated AND ShaftLocated AND GuideQualified AND FixtureQualified AND DrawingQualified AND MethodQualified AND ForceCalibrationValid AND TorqueCalibrationValid AND PositionCalibrationValid AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND LinearHome AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1) AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome AND HubLocated AND ShaftLocated AND GuideQualified AND FixtureQualified AND DrawingQualified AND MethodQualified AND ForceCalibrationValid AND TorqueCalibrationValid AND PositionCalibrationValid AND GeoMethodQualified AND GeoCalibrationValid AND DatumStable AND AccessQualified AND PartClean THEN
                    v_state := 10;
                    v_retained := FALSE;
                    v_alignStarted := FALSE;
                    v_alignSeen := FALSE;
                    v_alignGood := FALSE;
                    v_alignCleared := FALSE;
                    v_pressStarted := FALSE;
                    v_pressSeen := FALSE;
                    v_pressGood := FALSE;
                    v_pressCleared := FALSE;
                    v_returnStarted := FALSE;
                    v_returnSeen := FALSE;
                    v_returnCleared := FALSE;
                    v_releaseVerified := FALSE;
                    v_rejectLatched := FALSE;
                    v_gapStarted := FALSE;
                    v_gapSeen := FALSE;
                    v_gapGood := FALSE;
                    v_gapCleared := FALSE;
                    v_tipStarted := FALSE;
                    v_tipSeen := FALSE;
                    v_tipGood := FALSE;
                    v_tipCleared := FALSE;
                    v_geometryComplete := FALSE;
                    v_transitioned := TRUE;
                END_IF;
            10:
                IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                    v_state := 20;
                    v_retained := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 110;
                    v_transitioned := TRUE;
                END_IF;
            20:
                IF UnitBusy THEN
                    v_state := 25;
                    v_alignStarted := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 120;
                    v_transitioned := TRUE;
                END_IF;
            25:
                IF UnitDone AND NOT UnitBusy AND RecordAligned AND RecordAccepted AND (RecordSlipForceN >= 40.0) AND (RecordSlipForceN <= 80.0) AND (RecordSlipDepthMm >= 2.0) AND (RecordSlipDepthMm <= 3.0) AND (RecordSearchAngleDeg <= 30.0) THEN
                    v_state := 30;
                    v_alignSeen := TRUE;
                    v_alignGood := TRUE;
                    v_transitioned := TRUE;
                ELSIF UnitDone AND NOT UnitBusy THEN
                    v_state := 30;
                    v_alignSeen := TRUE;
                    v_rejectLatched := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 125;
                    v_transitioned := TRUE;
                END_IF;
            30:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_state := 35;
                    v_alignCleared := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 130;
                    v_transitioned := TRUE;
                END_IF;
            35:
                IF LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND v_rejectLatched THEN
                    v_state := 60;
                    v_transitioned := TRUE;
                ELSIF LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND ActualSplineEngaged AND (LivePositionMm >= 2.0) AND (LivePositionMm <= 3.0) AND v_alignGood AND NOT v_rejectLatched THEN
                    v_state := 40;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 135;
                    v_transitioned := TRUE;
                END_IF;
            40:
                IF UnitBusy THEN
                    v_state := 45;
                    v_pressStarted := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 140;
                    v_transitioned := TRUE;
                END_IF;
            45:
                IF UnitDone AND NOT UnitBusy AND RecordAccepted AND (RecordPressForceN >= 900.0) AND (RecordPressForceN <= 1100.0) AND (RecordPressPositionMm >= 19.9) AND (RecordPressPositionMm <= 20.1) THEN
                    v_state := 50;
                    v_pressSeen := TRUE;
                    v_pressGood := TRUE;
                    v_transitioned := TRUE;
                ELSIF UnitDone AND NOT UnitBusy THEN
                    v_state := 50;
                    v_pressSeen := TRUE;
                    v_rejectLatched := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 145;
                    v_transitioned := TRUE;
                END_IF;
            50:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_state := 55;
                    v_pressCleared := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 150;
                    v_transitioned := TRUE;
                END_IF;
            55:
                IF LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) THEN
                    v_state := 60;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 155;
                    v_transitioned := TRUE;
                END_IF;
            60:
                IF UnitBusy THEN
                    v_state := 65;
                    v_returnStarted := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 160;
                    v_transitioned := TRUE;
                END_IF;
            65:
                IF UnitDone AND NOT UnitBusy THEN
                    v_state := 70;
                    v_returnSeen := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 165;
                    v_transitioned := TRUE;
                END_IF;
            70:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_state := 72;
                    v_returnCleared := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 170;
                    v_transitioned := TRUE;
                END_IF;
            72:
                IF LinearHome AND LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1) AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome AND v_rejectLatched THEN
                    v_state := 75;
                    v_releaseVerified := TRUE;
                    v_transitioned := TRUE;
                ELSIF LinearHome AND LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1) AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome AND v_alignGood AND v_pressGood AND NOT v_rejectLatched AND v_geometryComplete THEN
                    v_state := 75;
                    v_releaseVerified := TRUE;
                    v_transitioned := TRUE;
                ELSIF LinearHome AND LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1) AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome AND v_alignGood AND v_pressGood AND NOT v_rejectLatched AND NOT v_geometryComplete THEN
                    v_state := 200;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 172;
                    v_transitioned := TRUE;
                END_IF;
            75:
                IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
                    v_state := 91;
                    v_retained := FALSE;
                    v_transitioned := TRUE;
                ELSIF ClampOpen AND NOT ClampClosed AND v_alignGood AND v_pressGood AND NOT v_rejectLatched THEN
                    v_state := 90;
                    v_retained := FALSE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 175;
                    v_transitioned := TRUE;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_state := 0;
                    v_transitioned := TRUE;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_state := 0;
                    v_transitioned := TRUE;
                END_IF;
            200:
                IF GeoBusy THEN
                    v_state := 205;
                    v_gapStarted := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 300;
                    v_transitioned := TRUE;
                END_IF;
            205:
                IF GeoDone AND NOT GeoBusy AND (SeatingGapMm <= 0.05) THEN
                    v_state := 210;
                    v_gapSeen := TRUE;
                    v_gapGood := TRUE;
                    v_transitioned := TRUE;
                ELSIF GeoDone AND NOT GeoBusy THEN
                    v_state := 210;
                    v_gapSeen := TRUE;
                    v_rejectLatched := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 305;
                    v_transitioned := TRUE;
                END_IF;
            210:
                IF GeoReady AND NOT GeoBusy AND NOT GeoDone THEN
                    v_state := 220;
                    v_gapCleared := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 310;
                    v_transitioned := TRUE;
                END_IF;
            220:
                IF GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome AND v_rejectLatched THEN
                    v_state := 72;
                    v_geometryComplete := TRUE;
                    v_transitioned := TRUE;
                ELSIF GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome AND v_gapGood AND NOT v_rejectLatched THEN
                    v_state := 230;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 320;
                    v_transitioned := TRUE;
                END_IF;
            230:
                IF GeoBusy THEN
                    v_state := 235;
                    v_tipStarted := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 330;
                    v_transitioned := TRUE;
                END_IF;
            235:
                IF GeoDone AND NOT GeoBusy AND (TipHeightMm >= 9.9) AND (TipHeightMm <= 10.1) THEN
                    v_state := 240;
                    v_tipSeen := TRUE;
                    v_tipGood := TRUE;
                    v_transitioned := TRUE;
                ELSIF GeoDone AND NOT GeoBusy THEN
                    v_state := 240;
                    v_tipSeen := TRUE;
                    v_rejectLatched := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 335;
                    v_transitioned := TRUE;
                END_IF;
            240:
                IF GeoReady AND NOT GeoBusy AND NOT GeoDone THEN
                    v_state := 250;
                    v_tipCleared := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 340;
                    v_transitioned := TRUE;
                END_IF;
            250:
                IF GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome THEN
                    v_state := 72;
                    v_geometryComplete := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 350;
                    v_transitioned := TRUE;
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
IF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) OR ((v_state = 999) AND v_retained AND NOT ClampOpen) OR (v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250) THEN
    ClampCloseCmd := TRUE;
ELSE
    ClampCloseCmd := FALSE;
END_IF;
IF (v_state = 75) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND LinearHome AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1) AND HandlingPermission AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome THEN
    ClampOpenCmd := TRUE;
ELSE
    ClampOpenCmd := FALSE;
END_IF;
IF ((v_state = 20) OR (v_state = 40) OR (v_state = 60)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND HubLocated AND ShaftLocated AND GuideQualified AND FixtureQualified AND DrawingQualified AND MethodQualified AND ForceCalibrationValid AND TorqueCalibrationValid AND PositionCalibrationValid AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND ((v_state <> 20) OR (LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND LinearHome AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1))) AND ((v_state <> 40) OR (LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND ActualSplineEngaged AND (LivePositionMm >= 2.0) AND (LivePositionMm <= 3.0))) AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome THEN
    UnitExecute := TRUE;
ELSE
    UnitExecute := FALSE;
END_IF;
IF (v_state = 30) OR (v_state = 50) OR (v_state = 70) THEN
    UnitAck := TRUE;
ELSE
    UnitAck := FALSE;
END_IF;
IF v_state = 999 THEN
    UnitAbort := TRUE;
ELSE
    UnitAbort := FALSE;
END_IF;
IF (v_state = 40) OR (v_state = 45) THEN
    PressInhibit := FALSE;
ELSE
    PressInhibit := TRUE;
END_IF;
IF (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) THEN
    RequestedStep := 1;
ELSIF (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) THEN
    RequestedStep := 2;
ELSIF (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) THEN
    RequestedStep := 3;
ELSE
    RequestedStep := 0;
END_IF;
RequestedRecipe := 63;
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
IF v_rejectLatched OR ((v_state = 999) AND v_alignStarted) THEN
    Quarantine := TRUE;
ELSE
    Quarantine := FALSE;
END_IF;
IF ((v_state = 90) OR (v_state = 91)) AND LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND LinearHome AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND ClampOpen AND NOT ClampClosed AND HandlingPermission AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome THEN
    UnloadPermit := TRUE;
ELSE
    UnloadPermit := FALSE;
END_IF;
IF ((v_state = 200) OR (v_state = 230)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND HubLocated AND ShaftLocated AND GuideQualified AND FixtureQualified AND DrawingQualified AND MethodQualified AND ForceCalibrationValid AND TorqueCalibrationValid AND PositionCalibrationValid AND GeoMethodQualified AND GeoCalibrationValid AND DatumStable AND AccessQualified AND PartClean AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND LinearHome AND LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1) AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome THEN
    GeoExecute := TRUE;
ELSE
    GeoExecute := FALSE;
END_IF;
IF (v_state = 210) OR (v_state = 240) THEN
    GeoAck := TRUE;
ELSE
    GeoAck := FALSE;
END_IF;
IF v_state = 999 THEN
    GeoAbort := TRUE;
ELSE
    GeoAbort := FALSE;
END_IF;
IF (v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) THEN
    GeoRequest := 1;
ELSIF (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250) THEN
    GeoRequest := 2;
ELSE
    GeoRequest := 0;
END_IF;
GeoRequestedRecipe := 66;

END_FUNCTION_BLOCK