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
    v_retained : BOOL := FALSE;
    v_alignStarted : BOOL := FALSE;
    v_alignSeen : BOOL := FALSE;
    v_alignGood : BOOL := FALSE;
    v_alignCleared : BOOL := FALSE;
    v_pressStarted : BOOL := FALSE;
    v_pressSeen : BOOL := FALSE;
    v_pressGood : BOOL := FALSE;
    v_pressCleared : BOOL := FALSE;
    v_returnStarted : BOOL := FALSE;
    v_returnSeen : BOOL := FALSE;
    v_returnCleared : BOOL := FALSE;
    v_releaseVerified : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_gapStarted : BOOL := FALSE;
    v_gapSeen : BOOL := FALSE;
    v_gapGood : BOOL := FALSE;
    v_gapCleared : BOOL := FALSE;
    v_tipStarted : BOOL := FALSE;
    v_tipSeen : BOOL := FALSE;
    v_tipGood : BOOL := FALSE;
    v_tipCleared : BOOL := FALSE;
    v_geometryComplete : BOOL := FALSE;
    fb_edge : User_RisingEdge;
END_VAR

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    v_resetGuard := (SafetyOK AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND LinearHome AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1) AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome AND NOT GeoAlarm)
        AND (LiveForceN = LiveForceN) AND (LiveForceN <= 3.4028234663852886e38) AND (LiveForceN >= -3.4028234663852886e38)
        AND (LiveTorqueNm = LiveTorqueNm) AND (LiveTorqueNm <= 3.4028234663852886e38) AND (LiveTorqueNm >= -3.4028234663852886e38)
        AND (LivePositionMm = LivePositionMm) AND (LivePositionMm <= 3.4028234663852886e38) AND (LivePositionMm >= -3.4028234663852886e38)
        AND (LiveSpeedRpm = LiveSpeedRpm) AND (LiveSpeedRpm <= 3.4028234663852886e38) AND (LiveSpeedRpm >= -3.4028234663852886e38)
        AND (RecordSlipForceN = RecordSlipForceN) AND (RecordSlipForceN <= 3.4028234663852886e38) AND (RecordSlipForceN >= -3.4028234663852886e38)
        AND (RecordSlipDepthMm = RecordSlipDepthMm) AND (RecordSlipDepthMm <= 3.4028234663852886e38) AND (RecordSlipDepthMm >= -3.4028234663852886e38)
        AND (RecordSearchAngleDeg = RecordSearchAngleDeg) AND (RecordSearchAngleDeg <= 3.4028234663852886e38) AND (RecordSearchAngleDeg >= -3.4028234663852886e38)
        AND (RecordPressForceN = RecordPressForceN) AND (RecordPressForceN <= 3.4028234663852886e38) AND (RecordPressForceN >= -3.4028234663852886e38)
        AND (RecordPressPositionMm = RecordPressPositionMm) AND (RecordPressPositionMm <= 3.4028234663852886e38) AND (RecordPressPositionMm >= -3.4028234663852886e38)
        AND (SeatingGapMm = SeatingGapMm) AND (SeatingGapMm <= 3.4028234663852886e38) AND (SeatingGapMm >= -3.4028234663852886e38)
        AND (TipHeightMm = TipHeightMm) AND (TipHeightMm <= 3.4028234663852886e38) AND (TipHeightMm >= -3.4028234663852886e38);

    IF v_state = 999 THEN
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
            v_state := 0;
            v_error := 0;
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
        ELSIF NOT (LiveForceN = LiveForceN AND LiveForceN <= 3.4028234663852886e38 AND LiveForceN >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (LiveTorqueNm = LiveTorqueNm AND LiveTorqueNm <= 3.4028234663852886e38 AND LiveTorqueNm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (LivePositionMm = LivePositionMm AND LivePositionMm <= 3.4028234663852886e38 AND LivePositionMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT (LiveSpeedRpm = LiveSpeedRpm AND LiveSpeedRpm <= 3.4028234663852886e38 AND LiveSpeedRpm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 903;
        ELSIF NOT (RecordSlipForceN = RecordSlipForceN AND RecordSlipForceN <= 3.4028234663852886e38 AND RecordSlipForceN >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 904;
        ELSIF NOT (RecordSlipDepthMm = RecordSlipDepthMm AND RecordSlipDepthMm <= 3.4028234663852886e38 AND RecordSlipDepthMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 905;
        ELSIF NOT (RecordSearchAngleDeg = RecordSearchAngleDeg AND RecordSearchAngleDeg <= 3.4028234663852886e38 AND RecordSearchAngleDeg >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 906;
        ELSIF NOT (RecordPressForceN = RecordPressForceN AND RecordPressForceN <= 3.4028234663852886e38 AND RecordPressForceN >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 907;
        ELSIF NOT (RecordPressPositionMm = RecordPressPositionMm AND RecordPressPositionMm <= 3.4028234663852886e38 AND RecordPressPositionMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 908;
        ELSIF NOT (SeatingGapMm = SeatingGapMm AND SeatingGapMm <= 3.4028234663852886e38 AND SeatingGapMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 909;
        ELSIF NOT (TipHeightMm = TipHeightMm AND TipHeightMm <= 3.4028234663852886e38 AND TipHeightMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 910;
        ELSIF UnitAlarm THEN
            v_state := 999;
            v_error := 5;
        ELSIF (ClampOpen AND ClampClosed) OR (UnitBusy AND UnitDone) THEN
            v_state := 999;
            v_error := 6;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75)) AND (NOT WorkpiecePresent OR NOT (HubLocated AND ShaftLocated AND GuideQualified AND FixtureQualified AND DrawingQualified AND MethodQualified AND ForceCalibrationValid AND TorqueCalibrationValid AND PositionCalibrationValid)) THEN
            v_state := 999;
            v_error := 7;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
            v_state := 999;
            v_error := 8;
        ELSIF UnitBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70)) THEN
            v_state := 999;
            v_error := 9;
        ELSIF UnitDone AND ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 65) AND (v_state <> 70)) THEN
            v_state := 999;
            v_error := 10;
        ELSIF ((v_state = 25) OR (v_state = 45) OR (v_state = 65)) AND NOT UnitBusy AND NOT UnitDone THEN
            v_state := 999;
            v_error := 11;
        ELSIF UnitDone AND (NOT RecordComplete OR ResultRecipe <> 63) THEN
            v_state := 999;
            v_error := 12;
        ELSIF UnitDone AND (((v_state = 25) OR (v_state = 30)) AND ResultStep <> 1 OR ((v_state = 45) OR (v_state = 50)) AND ResultStep <> 2 OR ((v_state = 65) OR (v_state = 70)) AND ResultStep <> 3) THEN
            v_state := 999;
            v_error := 13;
        ELSIF ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
            v_state := 999;
            v_error := 14;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND NOT (LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND LinearHome AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1)) THEN
            v_state := 999;
            v_error := 15;
        ELSIF v_state = 20 AND NOT UnitBusy AND NOT (LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND LinearHome AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1)) THEN
            v_state := 999;
            v_error := 16;
        ELSIF v_state = 35 AND NOT (LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0)) THEN
            v_state := 999;
            v_error := 17;
        ELSIF v_state = 35 AND v_alignGood AND NOT v_rejectLatched AND NOT (LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND ActualSplineEngaged AND (LivePositionMm >= 2.0) AND (LivePositionMm <= 3.0)) THEN
            v_state := 999;
            v_error := 18;
        ELSIF v_state = 40 AND NOT UnitBusy AND NOT (LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND ActualSplineEngaged AND (LivePositionMm >= 2.0) AND (LivePositionMm <= 3.0)) THEN
            v_state := 999;
            v_error := 19;
        ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND (NOT ActualSplineEngaged OR NOT RotationStopped OR (LiveSpeedRpm <> 0.0)) THEN
            v_state := 999;
            v_error := 20;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35)) AND ((LiveForceN > 120.0) OR (LiveTorqueNm < -3.0) OR (LiveTorqueNm > 3.0) OR (LiveSpeedRpm < -8.0) OR (LiveSpeedRpm > 8.0)) THEN
            v_state := 999;
            v_error := 21;
        ELSIF (LiveForceN < 0.0) OR (LiveForceN > 1300.0) OR (LiveTorqueNm < -8.0) OR (LiveTorqueNm > 8.0) OR (LivePositionMm < 0.0) OR (LivePositionMm > 25.0) OR (LiveSpeedRpm < -20.0) OR (LiveSpeedRpm > 20.0) THEN
            v_state := 999;
            v_error := 22;
        ELSIF (RecordSlipForceN < 0.0) OR (RecordSlipForceN > 1300.0) OR (RecordSlipDepthMm < 0.0) OR (RecordSlipDepthMm > 25.0) OR (RecordSearchAngleDeg < 0.0) OR (RecordSearchAngleDeg > 360.0) OR (RecordPressForceN < 0.0) OR (RecordPressForceN > 1300.0) OR (RecordPressPositionMm < 0.0) OR (RecordPressPositionMm > 25.0) THEN
            v_state := 999;
            v_error := 23;
        ELSIF GeoAlarm THEN
            v_state := 999;
            v_error := 700;
        ELSIF GeoBusy AND GeoDone THEN
            v_state := 999;
            v_error := 701;
        ELSIF GeoBusy AND ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210)) THEN
            v_state := 999;
            v_error := 702;
        ELSIF GeoDone AND ((v_state <> 205) AND (v_state <> 210)) THEN
            v_state := 999;
            v_error := 703;
        ELSIF v_state = 205 AND NOT GeoBusy AND NOT GeoDone THEN
            v_state := 999;
            v_error := 704;
        ELSIF GeoDone AND (GeoRecipe <> 66 OR NOT GeoRecordComplete OR NOT GeoCoverageComplete) THEN
            v_state := 999;
            v_error := 705;
        ELSIF GeoDone AND (((v_state = 205) OR (v_state = 210)) AND GeoFeature <> 1 OR ((v_state = 235) OR (v_state = 240)) AND GeoFeature <> 2) THEN
            v_state := 999;
            v_error := 706;
        ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220)) AND (NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) OR NOT (HubLocated AND ShaftLocated AND GuideQualified AND FixtureQualified AND DrawingQualified AND MethodQualified AND ForceCalibrationValid AND TorqueCalibrationValid AND PositionCalibrationValid AND GeoMethodQualified AND GeoCalibrationValid AND DatumStable AND AccessQualified AND PartClean) OR NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) OR NOT (LinearHome AND LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1))) THEN
            v_state := 999;
            v_error := 707;
        ELSIF ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 220) AND (v_state <> 999)) AND NOT (GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome) THEN
            v_state := 999;
            v_error := 708;
        ELSIF (SeatingGapMm < 0.0) OR (SeatingGapMm > 2.0) OR (TipHeightMm < 0.0) OR (TipHeightMm > 25.0) THEN
            v_state := 999;
            v_error := 709;
        ELSE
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
                    END_IF;
                10:
                    IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                        v_state := 20;
                        v_retained := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF UnitBusy THEN
                        v_state := 25;
                        v_alignStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                25:
                    IF UnitDone AND NOT UnitBusy AND RecordAligned AND RecordAccepted AND (RecordSlipForceN >= 40.0) AND (RecordSlipForceN <= 80.0) AND (RecordSlipDepthMm >= 2.0) AND (RecordSlipDepthMm <= 3.0) AND (RecordSearchAngleDeg <= 30.0) THEN
                        v_state := 30;
                        v_alignSeen := TRUE;
                        v_alignGood := TRUE;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_state := 30;
                        v_alignSeen := TRUE;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 125;
                    END_IF;
                30:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_state := 35;
                        v_alignCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                35:
                    IF LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND v_rejectLatched THEN
                        v_state := 60;
                    ELSIF LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND ActualSplineEngaged AND (LivePositionMm >= 2.0) AND (LivePositionMm <= 3.0) AND v_alignGood AND NOT v_rejectLatched THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 135;
                    END_IF;
                40:
                    IF UnitBusy THEN
                        v_state := 45;
                        v_pressStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                45:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted AND (RecordPressForceN >= 900.0) AND (RecordPressForceN <= 1100.0) AND (RecordPressPositionMm >= 19.9) AND (RecordPressPositionMm <= 20.1) THEN
                        v_state := 50;
                        v_pressSeen := TRUE;
                        v_pressGood := TRUE;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_state := 50;
                        v_pressSeen := TRUE;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 145;
                    END_IF;
                50:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_state := 55;
                        v_pressCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                55:
                    IF LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 155;
                    END_IF;
                60:
                    IF UnitBusy THEN
                        v_state := 65;
                        v_returnStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                65:
                    IF UnitDone AND NOT UnitBusy THEN
                        v_state := 70;
                        v_returnSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 165;
                    END_IF;
                70:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_state := 72;
                        v_returnCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                72:
                    IF LinearHome AND LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1) AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome AND v_rejectLatched THEN
                        v_state := 75;
                        v_releaseVerified := TRUE;
                    ELSIF LinearHome AND LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1) AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome AND v_alignGood AND v_pressGood AND NOT v_rejectLatched AND v_geometryComplete THEN
                        v_state := 75;
                        v_releaseVerified := TRUE;
                    ELSIF LinearHome AND LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1) AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome AND v_alignGood AND v_pressGood AND NOT v_rejectLatched AND NOT v_geometryComplete THEN
                        v_state := 200;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 172;
                    END_IF;
                75:
                    IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
                        v_state := 91;
                        v_retained := FALSE;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_alignGood AND v_pressGood AND NOT v_rejectLatched THEN
                        v_state := 90;
                        v_retained := FALSE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 175;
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
                    IF GeoBusy THEN
                        v_state := 205;
                        v_gapStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 300;
                    END_IF;
                205:
                    IF GeoDone AND NOT GeoBusy AND (SeatingGapMm <= 0.05) THEN
                        v_state := 210;
                        v_gapSeen := TRUE;
                        v_gapGood := TRUE;
                    ELSIF GeoDone AND NOT GeoBusy THEN
                        v_state := 210;
                        v_gapSeen := TRUE;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 305;
                    END_IF;
                210:
                    IF GeoReady AND NOT GeoBusy AND NOT GeoDone THEN
                        v_state := 220;
                        v_gapCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 310;
                    END_IF;
                220:
                    IF GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome THEN
                        v_state := 72;
                        v_geometryComplete := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 320;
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
    ClampCloseCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) OR ((v_state = 999) AND v_retained AND NOT ClampOpen)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220));
    ClampOpenCmd := (v_state = 75) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND LinearHome AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1) AND HandlingPermission AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome;
    UnitExecute := ((v_state = 20) OR (v_state = 40) OR (v_state = 60)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND HubLocated AND ShaftLocated AND GuideQualified AND FixtureQualified AND DrawingQualified AND MethodQualified AND ForceCalibrationValid AND TorqueCalibrationValid AND PositionCalibrationValid AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND ((v_state <> 20) OR (LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND LinearHome AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1))) AND ((v_state <> 40) OR (LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND ActualSplineEngaged AND (LivePositionMm >= 2.0) AND (LivePositionMm <= 3.0))) AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome;
    UnitAck := ((v_state = 30) OR (v_state = 50) OR (v_state = 70));
    UnitAbort := (v_state = 999);
    PressInhibit := ((v_state <> 40) AND (v_state <> 45));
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
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := v_rejectLatched OR ((v_state = 999) AND v_alignStarted);
    UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND LinearHome AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND ClampOpen AND NOT ClampClosed AND HandlingPermission AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome;
    GeoExecute := (v_state = 200) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND HubLocated AND ShaftLocated AND GuideQualified AND FixtureQualified AND DrawingQualified AND MethodQualified AND ForceCalibrationValid AND TorqueCalibrationValid AND PositionCalibrationValid AND GeoMethodQualified AND GeoCalibrationValid AND DatumStable AND AccessQualified AND PartClean AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND LinearHome AND LinearStopped AND LinearHeld AND RotationStopped AND (LiveSpeedRpm = 0.0) AND CouplerClear AND LoadRemoved AND (LiveForceN <= 2.0) AND (LivePositionMm <= 0.1) AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome;
    GeoAck := (v_state = 210);
    GeoAbort := (v_state = 999);
    IF (v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) THEN
        GeoRequest := 1;
    ELSIF (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250) THEN
        GeoRequest := 2;
    ELSE
        GeoRequest := 0;
    END_IF;
    GeoRequestedRecipe := 66;
END_FUNCTION_BLOCK