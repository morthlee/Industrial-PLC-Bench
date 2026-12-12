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
    AirOK : BOOL;
    ClampClosed : BOOL;
    ClampOpen : BOOL;
    HeadHome : BOOL;
    AxisStopped : BOOL;
    SpindleStopped : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    ToolQualified : BOOL;
    BladeSetupValid : BOOL;
    BorePathQualified : BOOL;
    CoolantReady : BOOL;
    CoolantFlow : BOOL;
    CoolantReturnClear : BOOL;
    DepthMm : REAL;
    SpindleRpm : REAL;
    TorqueNm : REAL;
    CoolantPressureMPa : REAL;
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
    CoolantCmd : BOOL;
    SpindleRun : BOOL;
    FrontFeed : BOOL;
    RapidThrough : BOOL;
    BackFeed : BOOL;
    RapidWithdraw : BOOL;
    MotionAbort : BOOL;
    QualityOK : BOOL;
    SpeedSetpointRpm : REAL;
    MotionTargetMm : REAL;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_frontEngaged : BOOL := FALSE;
    v_frontComplete : BOOL := FALSE;
    v_beyondBack : BOOL := FALSE;
    v_backEngaged : BOOL := FALSE;
    v_backComplete : BOOL := FALSE;
    v_withdrawn : BOOL := FALSE;
    v_oldState : DINT;
    v_startEdge : BOOL;
    v_resetGuard : BOOL;
    v_realMax : REAL;
    v_realMin : REAL;
    fb_edge : User_RisingEdge;
END_VAR

v_realMax := 3.4028234663852886e38;
v_realMin := -3.4028234663852886e38;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND DriveReady AND NOT DriveAlarm AND CoolantReady AND ToolQualified AND BladeSetupValid AND BorePathQualified AND HeadHome AND AxisStopped AND DepthMm <= 0.05 AND SpindleStopped AND SpindleRpm <= 1.0 AND NOT CoolantFlow AND CoolantPressureMPa <= 0.05 AND CoolantReturnClear)
        AND (DepthMm = DepthMm AND DepthMm <= v_realMax AND DepthMm >= v_realMin)
        AND (SpindleRpm = SpindleRpm AND SpindleRpm <= v_realMax AND SpindleRpm >= v_realMin)
        AND (TorqueNm = TorqueNm AND TorqueNm <= v_realMax AND TorqueNm >= v_realMin)
        AND (CoolantPressureMPa = CoolantPressureMPa AND CoolantPressureMPa <= v_realMax AND CoolantPressureMPa >= v_realMin);
    IF ResetCmd AND v_resetGuard THEN
        v_frontEngaged := FALSE;
        v_frontComplete := FALSE;
        v_beyondBack := FALSE;
        v_backEngaged := FALSE;
        v_backComplete := FALSE;
        v_withdrawn := FALSE;
        v_state := 0;
        v_error := 0;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_state := 999;
        v_error := 1;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90)) THEN
        v_state := 999;
        v_error := 2;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90)) THEN
        v_state := 999;
        v_error := 3;
    ELSIF (CycleMs <= 0 OR CycleMs > 100) THEN
        v_state := 999;
        v_error := 4;
    ELSIF NOT (DepthMm = DepthMm AND DepthMm <= v_realMax AND DepthMm >= v_realMin) THEN
        v_state := 999;
        v_error := 900;
    ELSIF NOT (SpindleRpm = SpindleRpm AND SpindleRpm <= v_realMax AND SpindleRpm >= v_realMin) THEN
        v_state := 999;
        v_error := 901;
    ELSIF NOT (TorqueNm = TorqueNm AND TorqueNm <= v_realMax AND TorqueNm >= v_realMin) THEN
        v_state := 999;
        v_error := 902;
    ELSIF NOT (CoolantPressureMPa = CoolantPressureMPa AND CoolantPressureMPa <= v_realMax AND CoolantPressureMPa >= v_realMin) THEN
        v_state := 999;
        v_error := 903;
    ELSIF NOT AirOK THEN
        v_state := 999;
        v_error := 5;
    ELSIF ClampClosed AND ClampOpen THEN
        v_state := 999;
        v_error := 6;
    ELSIF (NOT DriveReady OR DriveAlarm OR NOT CoolantReady) THEN
        v_state := 999;
        v_error := 7;
    ELSIF ((v_state = 10 OR v_state = 15 OR v_state = 20 OR v_state = 30 OR v_state = 35 OR v_state = 40 OR v_state = 45 OR v_state = 50 OR v_state = 60) AND NOT WorkpiecePresent) THEN
        v_state := 999;
        v_error := 8;
    ELSIF ((v_state = 15 OR v_state = 20 OR v_state = 30 OR v_state = 35 OR v_state = 40 OR v_state = 45 OR v_state = 50 OR v_state = 60) AND NOT ClampClosed) THEN
        v_state := 999;
        v_error := 9;
    ELSIF ((v_state = 10 OR v_state = 15 OR v_state = 20 OR v_state = 30 OR v_state = 35 OR v_state = 40 OR v_state = 45 OR v_state = 50 OR v_state = 60) AND NOT (ToolQualified AND BladeSetupValid AND BorePathQualified)) THEN
        v_state := 999;
        v_error := 10;
    ELSIF ((v_state = 20 OR v_state = 30 OR v_state = 35 OR v_state = 40 OR v_state = 45 OR v_state = 50) AND NOT (CoolantFlow AND CoolantPressureMPa >= 0.3 AND CoolantPressureMPa <= 0.7)) THEN
        v_state := 999;
        v_error := 11;
    ELSIF ((v_state = 30 OR v_state = 35 OR v_state = 40 OR v_state = 45) AND NOT (NOT SpindleStopped AND SpindleRpm >= 900.0 AND SpindleRpm <= 1100.0)) THEN
        v_state := 999;
        v_error := 12;
    ELSIF ((v_state = 0 OR v_state = 10 OR v_state = 15 OR v_state = 20 OR v_state = 50 OR v_state = 60 OR v_state = 80 OR v_state = 90) AND NOT (HeadHome AND AxisStopped AND DepthMm <= 0.05)) THEN
        v_state := 999;
        v_error := 13;
    ELSIF HeadHome AND DepthMm > 0.05 THEN
        v_state := 999;
        v_error := 14;
    ELSIF SpindleStopped AND SpindleRpm > 1.0 THEN
        v_state := 999;
        v_error := 15;
    ELSIF (DepthMm < 0.0 OR DepthMm > 14.5 OR SpindleRpm < 0.0) THEN
        v_state := 999;
        v_error := 16;
    ELSIF (TorqueNm < 0.0 OR TorqueNm > 2.0) THEN
        v_state := 999;
        v_error := 17;
    ELSIF (CoolantPressureMPa < 0.0 OR CoolantPressureMPa > 0.8) THEN
        v_state := 999;
        v_error := 18;
    ELSIF (v_state = 30 AND (DepthMm > 4.5 OR (DepthMm >= 3.0 AND TorqueNm < 0.1))) THEN
        v_state := 999;
        v_error := 19;
    ELSIF (v_state = 35 AND DepthMm < 4.0) THEN
        v_state := 999;
        v_error := 20;
    ELSIF (v_state = 40 AND (DepthMm < 9.5 OR (DepthMm <= 11.0 AND TorqueNm < 0.1))) THEN
        v_state := 999;
        v_error := 21;
    ELSIF (v_state = 45 AND DepthMm > 10.5) THEN
        v_state := 999;
        v_error := 22;
    ELSIF ((v_state = 0 OR v_state = 10 OR v_state = 15 OR v_state = 60 OR v_state = 80 OR v_state = 90) AND NOT SpindleStopped) THEN
        v_state := 999;
        v_error := 23;
    ELSIF ((v_state = 0 OR v_state = 10 OR v_state = 80 OR v_state = 90) AND (CoolantFlow OR CoolantPressureMPa > 0.05 OR NOT CoolantReturnClear)) THEN
        v_state := 999;
        v_error := 24;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolQualified AND BladeSetupValid AND BorePathQualified AND HeadHome AND AxisStopped AND DepthMm <= 0.05 AND SpindleStopped AND SpindleRpm <= 1.0 AND NOT CoolantFlow AND CoolantPressureMPa <= 0.05 AND CoolantReturnClear THEN
                    v_state := 10;
                    v_frontEngaged := FALSE;
                    v_frontComplete := FALSE;
                    v_beyondBack := FALSE;
                    v_backEngaged := FALSE;
                    v_backComplete := FALSE;
                    v_withdrawn := FALSE;
                END_IF;
            10:
                IF ClampClosed THEN
                    v_state := 15;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 110;
                END_IF;
            15:
                IF CoolantFlow AND CoolantPressureMPa >= 0.3 AND CoolantPressureMPa <= 0.7 THEN
                    v_state := 20;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 115;
                END_IF;
            20:
                IF NOT SpindleStopped AND SpindleRpm >= 900.0 AND SpindleRpm <= 1100.0 THEN
                    v_state := 30;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            30:
                IF DepthMm >= 4.0 AND AxisStopped AND v_frontEngaged THEN
                    v_state := 35;
                    v_frontComplete := TRUE;
                ELSIF NOT v_frontEngaged AND DepthMm >= 2.0 AND TorqueNm >= 0.1 THEN
                    v_frontEngaged := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            35:
                IF DepthMm >= 14.0 AND AxisStopped THEN
                    v_state := 40;
                    v_beyondBack := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 135;
                END_IF;
            40:
                IF DepthMm <= 10.0 AND AxisStopped AND v_backEngaged THEN
                    v_state := 45;
                    v_backComplete := TRUE;
                ELSIF NOT v_backEngaged AND DepthMm <= 12.0 AND TorqueNm >= 0.1 THEN
                    v_backEngaged := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            45:
                IF HeadHome AND AxisStopped AND DepthMm <= 0.05 THEN
                    v_state := 50;
                    v_withdrawn := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 145;
                END_IF;
            50:
                IF SpindleStopped AND SpindleRpm <= 1.0 THEN
                    v_state := 60;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            60:
                IF NOT CoolantFlow AND CoolantPressureMPa <= 0.05 AND CoolantReturnClear THEN
                    v_state := 80;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            80:
                IF ClampOpen AND HeadHome AND AxisStopped AND DepthMm <= 0.05 AND SpindleStopped AND SpindleRpm <= 1.0 AND NOT CoolantFlow AND CoolantPressureMPa <= 0.05 AND CoolantReturnClear THEN
                    v_state := 90;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 180;
                END_IF;
            90:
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
    ELSIF v_state = 91 THEN
        v_rejectCount := v_rejectCount + 1;
    END_IF;
END_IF;

StateCode := v_state;
IF ((v_state = 0) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999)) THEN
    Busy := FALSE;
ELSE
    Busy := TRUE;
END_IF;
IF ((v_state = 90) OR (v_state = 91)) THEN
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
IF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60)) THEN
    ClampCloseCmd := TRUE;
ELSE
    ClampCloseCmd := FALSE;
END_IF;
IF (v_state = 80 AND HeadHome AND AxisStopped AND DepthMm <= 0.05 AND SpindleStopped AND SpindleRpm <= 1.0 AND NOT CoolantFlow AND CoolantPressureMPa <= 0.05 AND CoolantReturnClear) THEN
    ClampOpenCmd := TRUE;
ELSE
    ClampOpenCmd := FALSE;
END_IF;
IF ((v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) THEN
    CoolantCmd := TRUE;
ELSE
    CoolantCmd := FALSE;
END_IF;
IF ((v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45)) THEN
    SpindleRun := TRUE;
ELSE
    SpindleRun := FALSE;
END_IF;
IF (v_state = 30 AND ClampClosed AND WorkpiecePresent AND ToolQualified AND BladeSetupValid AND BorePathQualified AND NOT SpindleStopped AND SpindleRpm >= 900.0 AND SpindleRpm <= 1100.0 AND CoolantFlow AND CoolantPressureMPa >= 0.3 AND CoolantPressureMPa <= 0.7) THEN
    FrontFeed := TRUE;
ELSE
    FrontFeed := FALSE;
END_IF;
IF (v_state = 35 AND v_frontComplete AND ClampClosed AND WorkpiecePresent AND ToolQualified AND BladeSetupValid AND BorePathQualified AND NOT SpindleStopped AND SpindleRpm >= 900.0 AND SpindleRpm <= 1100.0 AND CoolantFlow AND CoolantPressureMPa >= 0.3 AND CoolantPressureMPa <= 0.7) THEN
    RapidThrough := TRUE;
ELSE
    RapidThrough := FALSE;
END_IF;
IF (v_state = 40 AND v_beyondBack AND ClampClosed AND WorkpiecePresent AND ToolQualified AND BladeSetupValid AND BorePathQualified AND NOT SpindleStopped AND SpindleRpm >= 900.0 AND SpindleRpm <= 1100.0 AND CoolantFlow AND CoolantPressureMPa >= 0.3 AND CoolantPressureMPa <= 0.7) THEN
    BackFeed := TRUE;
ELSE
    BackFeed := FALSE;
END_IF;
IF (v_state = 45 AND v_backComplete AND ClampClosed AND WorkpiecePresent AND ToolQualified AND BladeSetupValid AND BorePathQualified AND NOT SpindleStopped AND SpindleRpm >= 900.0 AND SpindleRpm <= 1100.0 AND CoolantFlow AND CoolantPressureMPa >= 0.3 AND CoolantPressureMPa <= 0.7) THEN
    RapidWithdraw := TRUE;
ELSE
    RapidWithdraw := FALSE;
END_IF;
IF v_state = 999 THEN
    MotionAbort := TRUE;
ELSE
    MotionAbort := FALSE;
END_IF;
IF v_state = 90 THEN
    QualityOK := TRUE;
ELSE
    QualityOK := FALSE;
END_IF;
SpeedSetpointRpm := 1000.0;
IF v_state = 30 THEN
    MotionTargetMm := 4.0;
ELSIF v_state = 35 THEN
    MotionTargetMm := 14.0;
ELSIF v_state = 40 THEN
    MotionTargetMm := 10.0;
ELSE
    MotionTargetMm := 0.0;
END_IF;

END_FUNCTION_BLOCK