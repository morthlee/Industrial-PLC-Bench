FUNCTION_BLOCK User_RisingEdge
VAR_INPUT
    x : BOOL;
END_VAR
VAR_OUTPUT
    q : BOOL;
END_VAR
VAR
    v_prev : BOOL;
END_VAR

q := x AND NOT v_prev;
v_prev := x;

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
    RamTop : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    PositionMm : REAL;
    ForceN : REAL;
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
    ApproachCmd : BOOL;
    ForceModeCmd : BOOL;
    RetractCmd : BOOL;
    ForceSetpointN : REAL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_error : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_rejectLatched : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    fb_startEdge : User_RisingEdge;
END_VAR

v_oldState := v_state;

fb_startEdge(x := StartCmd);
v_startEdge := fb_startEdge.q;

v_elapsedMs := v_elapsedMs + CycleMs;

IF v_state = 999 THEN
    IF ResetCmd AND (
        SafetyOK AND AirOK AND RamTop AND DriveReady AND NOT DriveAlarm AND ClampOpen AND NOT ClampClosed
    ) AND (
        PositionMm = PositionMm AND PositionMm <= 3.4028234663852886e38 AND PositionMm >= -3.4028234663852886e38
    ) AND (
        ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38
    ) THEN
        v_rejectLatched := FALSE;
        v_state := 0;
        v_error := 0;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_state := 999;
        v_error := 1;
    ELSIF StopCmd AND NOT (v_state = 0 OR v_state = 90 OR v_state = 91) THEN
        v_state := 999;
        v_error := 2;
    ELSIF NOT AutoMode AND NOT (v_state = 0 OR v_state = 90 OR v_state = 91) THEN
        v_state := 999;
        v_error := 3;
    ELSIF CycleMs <= 0 OR CycleMs > 100 THEN
        v_state := 999;
        v_error := 4;
    ELSIF NOT (PositionMm = PositionMm AND PositionMm <= 3.4028234663852886e38 AND PositionMm >= -3.4028234663852886e38) THEN
        v_state := 999;
        v_error := 900;
    ELSIF NOT (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38) THEN
        v_state := 999;
        v_error := 901;
    ELSIF NOT AirOK THEN
        v_state := 999;
        v_error := 5;
    ELSIF ClampClosed AND ClampOpen THEN
        v_state := 999;
        v_error := 6;
    ELSIF DriveAlarm THEN
        v_state := 999;
        v_error := 30;
    ELSIF (v_state = 20 OR v_state = 30 OR v_state = 40 OR v_state = 50) AND NOT ClampClosed THEN
        v_state := 999;
        v_error := 31;
    ELSIF (v_state = 10 OR v_state = 20 OR v_state = 30 OR v_state = 40) AND NOT WorkpiecePresent THEN
        v_state := 999;
        v_error := 32;
    ELSIF (v_state = 20 OR v_state = 30 OR v_state = 40) AND ForceN > 1000.0 THEN
        v_state := 999;
        v_error := 33;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND RamTop AND DriveReady AND NOT DriveAlarm THEN
                    v_rejectLatched := FALSE;
                    v_state := 10;
                END_IF;
            10:
                IF ClampClosed THEN
                    v_state := 20;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 110;
                END_IF;
            20:
                IF PositionMm >= 2.0 THEN
                    v_state := 30;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            30:
                IF PositionMm > 5.2 THEN
                    v_rejectLatched := TRUE;
                    v_state := 50;
                ELSIF PositionMm >= 4.8 AND ForceN >= 800.0 THEN
                    v_state := 40;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            40:
                IF ForceN < 800.0 OR PositionMm < 4.8 OR PositionMm > 5.2 THEN
                    v_rejectLatched := TRUE;
                    v_state := 50;
                ELSIF v_elapsedMs >= 300 THEN
                    v_state := 50;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            50:
                IF RamTop THEN
                    v_state := 60;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            60:
                IF ClampOpen AND NOT v_rejectLatched THEN
                    v_state := 90;
                ELSIF ClampOpen AND v_rejectLatched THEN
                    v_state := 91;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_state := 0;
                END_IF;
            91:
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
    END_IF;
    IF v_state = 91 THEN
        v_rejectCount := v_rejectCount + 1;
    END_IF;
END_IF;

StateCode := v_state;
Busy := NOT (v_state = 0 OR v_state = 90 OR v_state = 91 OR v_state = 999);
CycleDone := (v_state = 90 OR v_state = 91);
Fault := (v_state = 999);
FaultCode := v_error;
GoodCount := v_goodCount;
RejectCount := v_rejectCount;
ClampCloseCmd := (v_state = 10 OR v_state = 20 OR v_state = 30 OR v_state = 40 OR v_state = 50);
ClampOpenCmd := (v_state = 60 AND RamTop);
ApproachCmd := (v_state = 20);
ForceModeCmd := (v_state = 30 OR v_state = 40);
RetractCmd := (v_state = 50);
IF (v_state = 30 OR v_state = 40) THEN
    ForceSetpointN := 900.0;
ELSE
    ForceSetpointN := 0.0;
END_IF;
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);

END_FUNCTION_BLOCK