FUNCTION_BLOCK User_RiseEdge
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
    AxisHome : BOOL;
    SpindleStopped : BOOL;
    SpindleLocked : BOOL;
    SpindleUnlocked : BOOL;
    ReliefReady : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    AxialMm : REAL;
    RadialMm : REAL;
    ThrustN : REAL;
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
    SpindleLockCmd : BOOL;
    SpindleUnlockCmd : BOOL;
    RadialOneCmd : BOOL;
    RadialTwoCmd : BOOL;
    RadialThreeCmd : BOOL;
    CutFeedCmd : BOOL;
    BackoffCmd : BOOL;
    ReturnCmd : BOOL;
    AbortCmd : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
END_VAR
VAR
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_loadOne : BOOL;
    v_loadTwo : BOOL;
    v_loadThree : BOOL;
    v_startEdge : BOOL;
    v_oldState : DINT;
    fb_edge : User_RiseEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

IF v_state = 999 THEN
    IF ResetCmd THEN
        IF (SafetyOK AND DriveReady AND NOT DriveAlarm AND ClampOpen AND NOT ClampClosed AND SpindleStopped AND SpindleUnlocked AND NOT SpindleLocked AND AxisHome AND (AxialMm <= -29.9) AND (RadialMm <= -0.19)) AND (AxialMm = AxialMm AND AxialMm <= 3.4028234663852886e38 AND AxialMm >= -3.4028234663852886e38) AND (RadialMm = RadialMm AND RadialMm <= 3.4028234663852886e38 AND RadialMm >= -3.4028234663852886e38) AND (ThrustN = ThrustN AND ThrustN <= 3.4028234663852886e38 AND ThrustN >= -3.4028234663852886e38) THEN
            v_loadOne := FALSE;
            v_loadTwo := FALSE;
            v_loadThree := FALSE;
            v_error := 0;
            v_state := 0;
        END_IF;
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
    ELSIF NOT (AxialMm = AxialMm AND AxialMm <= 3.4028234663852886e38 AND AxialMm >= -3.4028234663852886e38) THEN
        v_state := 999;
        v_error := 900;
    ELSIF NOT (RadialMm = RadialMm AND RadialMm <= 3.4028234663852886e38 AND RadialMm >= -3.4028234663852886e38) THEN
        v_state := 999;
        v_error := 901;
    ELSIF NOT (ThrustN = ThrustN AND ThrustN <= 3.4028234663852886e38 AND ThrustN >= -3.4028234663852886e38) THEN
        v_state := 999;
        v_error := 902;
    ELSIF (NOT DriveReady) OR DriveAlarm OR (NOT SpindleStopped) THEN
        v_state := 999;
        v_error := 5;
    ELSIF ClampOpen AND ClampClosed THEN
        v_state := 999;
        v_error := 10;
    ELSIF SpindleLocked AND SpindleUnlocked THEN
        v_state := 999;
        v_error := 11;
    ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 82)) AND (NOT ClampClosed) THEN
        v_state := 999;
        v_error := 12;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 82)) AND (NOT WorkpiecePresent) THEN
        v_state := 999;
        v_error := 13;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND (NOT SpindleLocked) THEN
        v_state := 999;
        v_error := 14;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 82)) AND (NOT ReliefReady) THEN
        v_state := 999;
        v_error := 15;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 45) OR (v_state = 65) OR (v_state = 82) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND ((NOT AxisHome) OR (AxialMm > -29.9)) THEN
        v_state := 999;
        v_error := 16;
    ELSIF ((v_state = 35) OR (v_state = 55) OR (v_state = 75)) AND (AxialMm < 20.0) THEN
        v_state := 999;
        v_error := 17;
    ELSIF ((v_state = 40) OR (v_state = 60) OR (v_state = 80)) AND (RadialMm > -0.19) THEN
        v_state := 999;
        v_error := 18;
    ELSIF (AxialMm < -30.1) OR (AxialMm > 20.2) OR (RadialMm < -0.3) OR (RadialMm > 0.11) OR (ThrustN < 0.0) OR (ThrustN > 1500.0) THEN
        v_state := 999;
        v_error := 19;
    ELSIF (v_state = 30) AND ((RadialMm < 0.029) OR (RadialMm > 0.031)) THEN
        v_state := 999;
        v_error := 20;
    ELSIF (v_state = 50) AND ((RadialMm < 0.059) OR (RadialMm > 0.061)) THEN
        v_state := 999;
        v_error := 21;
    ELSIF (v_state = 70) AND ((RadialMm < 0.089) OR (RadialMm > 0.091)) THEN
        v_state := 999;
        v_error := 22;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND AxisHome AND (AxialMm <= -29.9) AND SpindleStopped AND SpindleUnlocked AND ReliefReady THEN
                    v_loadOne := FALSE;
                    v_loadTwo := FALSE;
                    v_loadThree := FALSE;
                    v_state := 10;
                END_IF;
            10:
                IF ClampClosed THEN
                    v_state := 15;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 110;
                END_IF;
            15:
                IF SpindleLocked THEN
                    v_state := 20;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 115;
                END_IF;
            20:
                IF (RadialMm >= 0.029) AND (RadialMm <= 0.031) THEN
                    v_state := 30;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            30:
                IF AxialMm >= 20.0 THEN
                    v_state := 35;
                ELSIF (AxialMm >= 2.0) AND (AxialMm <= 16.0) AND (ThrustN >= 200.0) AND (NOT v_loadOne) THEN
                    v_loadOne := TRUE;
                    v_state := 30;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            35:
                IF RadialMm <= -0.19 THEN
                    v_state := 40;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 135;
                END_IF;
            40:
                IF AxisHome AND (AxialMm <= -29.9) THEN
                    v_state := 45;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            45:
                IF (RadialMm >= 0.059) AND (RadialMm <= 0.061) THEN
                    v_state := 50;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 145;
                END_IF;
            50:
                IF AxialMm >= 20.0 THEN
                    v_state := 55;
                ELSIF (AxialMm >= 2.0) AND (AxialMm <= 16.0) AND (ThrustN >= 200.0) AND (NOT v_loadTwo) THEN
                    v_loadTwo := TRUE;
                    v_state := 50;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            55:
                IF RadialMm <= -0.19 THEN
                    v_state := 60;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 155;
                END_IF;
            60:
                IF AxisHome AND (AxialMm <= -29.9) THEN
                    v_state := 65;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            65:
                IF (RadialMm >= 0.089) AND (RadialMm <= 0.091) THEN
                    v_state := 70;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 165;
                END_IF;
            70:
                IF AxialMm >= 20.0 THEN
                    v_state := 75;
                ELSIF (AxialMm >= 2.0) AND (AxialMm <= 16.0) AND (ThrustN >= 200.0) AND (NOT v_loadThree) THEN
                    v_loadThree := TRUE;
                    v_state := 70;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 170;
                END_IF;
            75:
                IF RadialMm <= -0.19 THEN
                    v_state := 80;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 175;
                END_IF;
            80:
                IF AxisHome AND (AxialMm <= -29.9) THEN
                    v_state := 82;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 180;
                END_IF;
            82:
                IF SpindleUnlocked THEN
                    v_state := 85;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 182;
                END_IF;
            85:
                IF ClampOpen AND v_loadOne AND v_loadTwo AND v_loadThree THEN
                    v_state := 90;
                ELSIF ClampOpen THEN
                    v_state := 91;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 185;
                END_IF;
            90:
                IF CycleAck AND (NOT WorkpiecePresent) THEN
                    v_state := 0;
                END_IF;
            91:
                IF CycleAck AND (NOT WorkpiecePresent) THEN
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
Busy := ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999));
CycleDone := ((v_state = 90) OR (v_state = 91));
Fault := (v_state = 999);
FaultCode := v_error;
GoodCount := v_goodCount;
RejectCount := v_rejectCount;
ClampCloseCmd := ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 82));
ClampOpenCmd := (v_state = 85) AND AxisHome AND (RadialMm <= -0.19) AND SpindleStopped AND SpindleUnlocked;
SpindleLockCmd := ((v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80));
SpindleUnlockCmd := (v_state = 82) AND AxisHome AND (RadialMm <= -0.19);
RadialOneCmd := (v_state = 20) AND AxisHome AND SpindleLocked;
RadialTwoCmd := (v_state = 45) AND AxisHome AND SpindleLocked;
RadialThreeCmd := (v_state = 65) AND AxisHome AND SpindleLocked;
CutFeedCmd := (((v_state = 30) OR (v_state = 50) OR (v_state = 70)) AND SpindleLocked AND SpindleStopped AND ClampClosed AND ReliefReady);
BackoffCmd := (((v_state = 35) OR (v_state = 55) OR (v_state = 75)) AND (AxialMm >= 20.0) AND SpindleLocked);
ReturnCmd := (((v_state = 40) OR (v_state = 60) OR (v_state = 80)) AND (RadialMm <= -0.19) AND SpindleLocked);
AbortCmd := (v_state = 999);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);

END_FUNCTION_BLOCK