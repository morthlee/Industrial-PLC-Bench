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
    v_transitioned : BOOL;
    v_newState : DINT;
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
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_faultTriggered := FALSE;
v_faultCode := 0;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND LinearStopped AND LinearHeld AND RotationStopped AND LiveSpeedRpm = 0.0 AND LinearHome AND CouplerClear AND LoadRemoved AND LiveForceN <= 2.0 AND LivePositionMm <= 0.1) AND (LiveForceN = LiveForceN AND LiveForceN <= 3.4028234663852886e38 AND LiveForceN >= -3.4028234663852886e38) AND (LiveTorqueNm = LiveTorqueNm AND LiveTorqueNm <= 3.4028234663852886e38 AND LiveTorqueNm >= -3.4028234663852886e38) AND (LivePositionMm = LivePositionMm AND LivePositionMm <= 3.4028234663852886e38 AND LivePositionMm >= -3.4028234663852886e38) AND (LiveSpeedRpm = LiveSpeedRpm AND LiveSpeedRpm <= 3.4028234663852886e38 AND LiveSpeedRpm >= -3.4028234663852886e38) AND (RecordSlipForceN = RecordSlipForceN AND RecordSlipForceN <= 3.4028234663852886e38 AND RecordSlipForceN >= -3.4028234663852886e38) AND (RecordSlipDepthMm = RecordSlipDepthMm AND RecordSlipDepthMm <= 3.4028234663852886e38 AND RecordSlipDepthMm >= -3.4028234663852886e38) AND (RecordSearchAngleDeg = RecordSearchAngleDeg AND RecordSearchAngleDeg <= 3.4028234663852886e38 AND RecordSearchAngleDeg >= -3.4028234663852886e38) AND (RecordPressForceN = RecordPressForceN AND RecordPressForceN <= 3.4028234663852886e38 AND RecordPressForceN >= -3.4028234663852886e38) AND (RecordPressPositionMm = RecordPressPositionMm AND RecordPressPositionMm <= 3.4028234663852886e38 AND RecordPressPositionMm >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_state := 0;
        v_error := 0;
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
    ELSIF NOT (LiveForceN = LiveForceN AND LiveForceN <= 3.4028234663852886e38 AND LiveForceN >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 900;
    ELSIF NOT (LiveTorqueNm = LiveTorqueNm AND LiveTorqueNm <= 3.4028234663852886e38 AND LiveTorqueNm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 901;
    ELSIF NOT (LivePositionMm = LivePositionMm AND LivePositionMm <= 3.4028234663852886e38 AND LivePositionMm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 902;
    ELSIF NOT (LiveSpeedRpm = LiveSpeedRpm AND LiveSpeedRpm <= 3.4028234663852886e38 AND LiveSpeedRpm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 903;
    ELSIF NOT (RecordSlipForceN = RecordSlipForceN AND RecordSlipForceN <= 3.4028234663852886e38 AND RecordSlipForceN >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 904;
    ELSIF NOT (RecordSlipDepthMm = RecordSlipDepthMm AND RecordSlipDepthMm <= 3.4028234663852886e38 AND RecordSlipDepthMm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 905;
    ELSIF NOT (RecordSearchAngleDeg = RecordSearchAngleDeg AND RecordSearchAngleDeg <= 3.4028234663852886e38 AND RecordSearchAngleDeg >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 906;
    ELSIF NOT (RecordPressForceN = RecordPressForceN AND RecordPressForceN <= 3.4028234663852886e38 AND RecordPressForceN >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 907;
    ELSIF NOT (RecordPressPositionMm = RecordPressPositionMm AND RecordPressPositionMm <= 3.4028234663852886e38 AND RecordPressPositionMm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 908;
    ELSIF UnitAlarm THEN
        v_faultTriggered := TRUE;
        v_faultCode := 5;
    ELSIF (ClampOpen AND ClampClosed) OR (UnitBusy AND UnitDone) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 6;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75)) AND (NOT WorkpiecePresent OR NOT (HubLocated AND ShaftLocated AND GuideQualified AND FixtureQualified AND DrawingQualified AND MethodQualified AND ForceCalibrationValid AND TorqueCalibrationValid AND PositionCalibrationValid)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 7;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 8;
    ELSIF UnitBusy AND NOT ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 9;
    ELSIF UnitDone AND NOT ((v_state = 25) OR (v_state = 30) OR (v_state = 45) OR (v_state = 50) OR (v_state = 65) OR (v_state = 70)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 10;
    ELSIF ((v_state = 25) OR (v_state = 45) OR (v_state = 65)) AND NOT UnitBusy AND NOT UnitDone THEN
        v_faultTriggered := TRUE;
        v_faultCode := 11;
    ELSIF UnitDone AND (NOT RecordComplete OR ResultRecipe <> 63) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 12;
    ELSIF UnitDone AND (((v_state = 25) OR (v_state = 30)) AND ResultStep <> 1 OR ((v_state = 45) OR (v_state = 50)) AND ResultStep <> 2 OR ((v_state = 65) OR (v_state = 70)) AND ResultStep <> 3) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 13;
    ELSIF NOT ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 14;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND NOT (LinearStopped AND LinearHeld AND RotationStopped AND LiveSpeedRpm = 0.0 AND LinearHome AND CouplerClear AND LoadRemoved AND LiveForceN <= 2.0 AND LivePositionMm <= 0.1) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 15;
    ELSIF (v_state = 20) AND NOT UnitBusy AND NOT (LinearStopped AND LinearHeld AND RotationStopped AND LiveSpeedRpm = 0.0 AND LinearHome AND CouplerClear AND LoadRemoved AND LiveForceN <= 2.0 AND LivePositionMm <= 0.1) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 16;
    ELSIF (v_state = 35) AND NOT (LinearStopped AND LinearHeld AND RotationStopped AND LiveSpeedRpm = 0.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 17;
    ELSIF (v_state = 35) AND v_alignGood AND NOT v_rejectLatched AND NOT (LinearStopped AND LinearHeld AND RotationStopped AND LiveSpeedRpm = 0.0 AND ActualSplineEngaged AND LivePositionMm >= 2.0 AND LivePositionMm <= 3.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 18;
    ELSIF (v_state = 40) AND NOT UnitBusy AND NOT (LinearStopped AND LinearHeld AND RotationStopped AND LiveSpeedRpm = 0.0 AND ActualSplineEngaged AND LivePositionMm >= 2.0 AND LivePositionMm <= 3.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 19;
    ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND (NOT ActualSplineEngaged OR NOT RotationStopped OR LiveSpeedRpm <> 0.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 20;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35)) AND (LiveForceN > 120.0 OR LiveTorqueNm < -3.0 OR LiveTorqueNm > 3.0 OR LiveSpeedRpm < -8.0 OR LiveSpeedRpm > 8.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 21;
    ELSIF (LiveForceN < 0.0) OR (LiveForceN > 1300.0) OR (LiveTorqueNm < -8.0) OR (LiveTorqueNm > 8.0) OR (LivePositionMm < 0.0) OR (LivePositionMm > 25.0) OR (LiveSpeedRpm < -20.0) OR (LiveSpeedRpm > 20.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 22;
    ELSIF (RecordSlipForceN < 0.0) OR (RecordSlipForceN > 1300.0) OR (RecordSlipDepthMm < 0.0) OR (RecordSlipDepthMm > 25.0) OR (RecordSearchAngleDeg < 0.0) OR (RecordSearchAngleDeg > 360.0) OR (RecordPressForceN < 0.0) OR (RecordPressForceN > 1300.0) OR (RecordPressPositionMm < 0.0) OR (RecordPressPositionMm > 25.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 23;
    END_IF;

    IF v_faultTriggered THEN
        v_state := 999;
        v_error := v_faultCode;
    ELSE
        v_transitioned := FALSE;
        v_newState := v_state;
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND HubLocated AND ShaftLocated AND GuideQualified AND FixtureQualified AND DrawingQualified AND MethodQualified AND ForceCalibrationValid AND TorqueCalibrationValid AND PositionCalibrationValid AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND LinearStopped AND LinearHeld AND RotationStopped AND LiveSpeedRpm = 0.0 AND LinearHome AND CouplerClear AND LoadRemoved AND LiveForceN <= 2.0 AND LivePositionMm <= 0.1 THEN
                    v_newState := 10;
                    v_transitioned := TRUE;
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
                END_IF;
            10:
                IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                    v_newState := 20;
                    v_transitioned := TRUE;
                    v_retained := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 110;
                END_IF;
            20:
                IF UnitBusy THEN
                    v_newState := 25;
                    v_transitioned := TRUE;
                    v_alignStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 120;
                END_IF;
            25:
                IF UnitDone AND NOT UnitBusy AND RecordAligned AND RecordAccepted AND RecordSlipForceN >= 40.0 AND RecordSlipForceN <= 80.0 AND RecordSlipDepthMm >= 2.0 AND RecordSlipDepthMm <= 3.0 AND RecordSearchAngleDeg <= 30.0 THEN
                    v_newState := 30;
                    v_transitioned := TRUE;
                    v_alignSeen := TRUE;
                    v_alignGood := TRUE;
                ELSIF UnitDone AND NOT UnitBusy THEN
                    v_newState := 30;
                    v_transitioned := TRUE;
                    v_alignSeen := TRUE;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 125;
                END_IF;
            30:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_newState := 35;
                    v_transitioned := TRUE;
                    v_alignCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 130;
                END_IF;
            35:
                IF LinearStopped AND LinearHeld AND RotationStopped AND LiveSpeedRpm = 0.0 AND v_rejectLatched THEN
                    v_newState := 60;
                    v_transitioned := TRUE;
                ELSIF LinearStopped AND LinearHeld AND RotationStopped AND LiveSpeedRpm = 0.0 AND ActualSplineEngaged AND LivePositionMm >= 2.0 AND LivePositionMm <= 3.0 AND v_alignGood AND NOT v_rejectLatched THEN
                    v_newState := 40;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 135;
                END_IF;
            40:
                IF UnitBusy THEN
                    v_newState := 45;
                    v_transitioned := TRUE;
                    v_pressStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 140;
                END_IF;
            45:
                IF UnitDone AND NOT UnitBusy AND RecordAccepted AND RecordPressForceN >= 900.0 AND RecordPressForceN <= 1100.0 AND RecordPressPositionMm >= 19.9 AND RecordPressPositionMm <= 20.1 THEN
                    v_newState := 50;
                    v_transitioned := TRUE;
                    v_pressSeen := TRUE;
                    v_pressGood := TRUE;
                ELSIF UnitDone AND NOT UnitBusy THEN
                    v_newState := 50;
                    v_transitioned := TRUE;
                    v_pressSeen := TRUE;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 145;
                END_IF;
            50:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_newState := 55;
                    v_transitioned := TRUE;
                    v_pressCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 150;
                END_IF;
            55:
                IF LinearStopped AND LinearHeld AND RotationStopped AND LiveSpeedRpm = 0.0 THEN
                    v_newState := 60;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 155;
                END_IF;
            60:
                IF UnitBusy THEN
                    v_newState := 65;
                    v_transitioned := TRUE;
                    v_returnStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 160;
                END_IF;
            65:
                IF UnitDone AND NOT UnitBusy THEN
                    v_newState := 70;
                    v_transitioned := TRUE;
                    v_returnSeen := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 165;
                END_IF;
            70:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_newState := 72;
                    v_transitioned := TRUE;
                    v_returnCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 170;
                END_IF;
            72:
                IF LinearStopped AND LinearHeld AND RotationStopped AND LiveSpeedRpm = 0.0 AND LinearHome AND CouplerClear AND LoadRemoved AND LiveForceN <= 2.0 AND LivePositionMm <= 0.1 THEN
                    v_newState := 75;
                    v_transitioned := TRUE;
                    v_releaseVerified := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 172;
                END_IF;
            75:
                IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
                    v_newState := 91;
                    v_transitioned := TRUE;
                    v_retained := FALSE;
                ELSIF ClampOpen AND NOT ClampClosed AND v_alignGood AND v_pressGood AND NOT v_rejectLatched THEN
                    v_newState := 90;
                    v_transitioned := TRUE;
                    v_retained := FALSE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 175;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_newState := 0;
                    v_transitioned := TRUE;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_newState := 0;
                    v_transitioned := TRUE;
                END_IF;
        END_CASE;
        IF v_transitioned THEN
            v_state := v_newState;
        END_IF;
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
ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) OR ((v_state = 999) AND v_retained AND NOT ClampOpen);
ClampOpenCmd := (v_state = 75) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND LinearStopped AND LinearHeld AND RotationStopped AND LiveSpeedRpm = 0.0 AND LinearHome AND CouplerClear AND LoadRemoved AND LiveForceN <= 2.0 AND LivePositionMm <= 0.1 AND HandlingPermission;
UnitExecute := ((v_state = 20) OR (v_state = 40) OR (v_state = 60)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND HubLocated AND ShaftLocated AND GuideQualified AND FixtureQualified AND DrawingQualified AND MethodQualified AND ForceCalibrationValid AND TorqueCalibrationValid AND PositionCalibrationValid AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND LinearStopped AND LinearHeld AND RotationStopped AND LiveSpeedRpm = 0.0 AND ((v_state <> 20) OR (LinearStopped AND LinearHeld AND RotationStopped AND LiveSpeedRpm = 0.0 AND LinearHome AND CouplerClear AND LoadRemoved AND LiveForceN <= 2.0 AND LivePositionMm <= 0.1)) AND ((v_state <> 40) OR (LinearStopped AND LinearHeld AND RotationStopped AND LiveSpeedRpm = 0.0 AND ActualSplineEngaged AND LivePositionMm >= 2.0 AND LivePositionMm <= 3.0));
UnitAck := ((v_state = 30) OR (v_state = 50) OR (v_state = 70));
UnitAbort := (v_state = 999);
PressInhibit := NOT ((v_state = 40) OR (v_state = 45));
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
UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND LinearStopped AND LinearHeld AND RotationStopped AND LiveSpeedRpm = 0.0 AND LinearHome AND CouplerClear AND LoadRemoved AND LiveForceN <= 2.0 AND LivePositionMm <= 0.1 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND ClampOpen AND NOT ClampClosed AND HandlingPermission;

END_FUNCTION_BLOCK