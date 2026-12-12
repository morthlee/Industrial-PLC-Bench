FUNCTION_BLOCK User_RisingEdge
VAR_INPUT
    v_signal : BOOL;
END_VAR
VAR_OUTPUT
    v_rise : BOOL;
END_VAR
VAR
    v_prev : BOOL := FALSE;
END_VAR

v_rise := v_signal AND NOT v_prev;
v_prev := v_signal;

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
    RetractCmd : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    WindowOneOK : BOOL;
    WindowTwoOK : BOOL;
    PressAdvanceCmd : BOOL;
    TargetPositionMm : REAL;
END_VAR
VAR
    v_state : DINT := 0;
    v_oldState : DINT := 0;
    v_nextState : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_error : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_rejectLatched : BOOL := FALSE;
    v_windowOneSeen : BOOL := FALSE;
    v_windowTwoSeen : BOOL := FALSE;
    v_startEdge : BOOL := FALSE;
    v_resetGuard : BOOL := FALSE;
    v_faultFound : BOOL := FALSE;
    v_faultCode : DINT := 0;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(v_signal := StartCmd);
v_startEdge := fb_edge.v_rise;

v_oldState := v_state;
v_nextState := v_oldState;
v_elapsedMs := v_elapsedMs + CycleMs;

v_resetGuard := SafetyOK AND AirOK AND RamTop AND DriveReady AND NOT DriveAlarm AND ClampOpen AND NOT ClampClosed;
v_resetGuard := v_resetGuard AND (PositionMm = PositionMm) AND (PositionMm <= 3.4028234663852886e38) AND (PositionMm >= -3.4028234663852886e38);
v_resetGuard := v_resetGuard AND (ForceN = ForceN) AND (ForceN <= 3.4028234663852886e38) AND (ForceN >= -3.4028234663852886e38);

IF v_oldState = 999 THEN
    IF ResetCmd AND v_resetGuard THEN
        v_nextState := 0;
        v_error := 0;
        v_rejectLatched := FALSE;
        v_windowOneSeen := FALSE;
        v_windowTwoSeen := FALSE;
    END_IF;
ELSE
    v_faultFound := FALSE;
    v_faultCode := 0;
    IF NOT SafetyOK THEN
        v_faultFound := TRUE;
        v_faultCode := 1;
    ELSIF StopCmd AND (v_oldState <> 0) AND (v_oldState <> 90) AND (v_oldState <> 91) THEN
        v_faultFound := TRUE;
        v_faultCode := 2;
    ELSIF NOT AutoMode AND (v_oldState <> 0) AND (v_oldState <> 90) AND (v_oldState <> 91) THEN
        v_faultFound := TRUE;
        v_faultCode := 3;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_faultFound := TRUE;
        v_faultCode := 4;
    ELSIF NOT (PositionMm = PositionMm AND PositionMm <= 3.4028234663852886e38 AND PositionMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 900;
    ELSIF NOT (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 901;
    ELSIF NOT AirOK THEN
        v_faultFound := TRUE;
        v_faultCode := 5;
    ELSIF ClampClosed AND ClampOpen THEN
        v_faultFound := TRUE;
        v_faultCode := 6;
    ELSIF DriveAlarm OR ((v_oldState <> 0) AND (v_oldState <> 90) AND (v_oldState <> 91) AND (v_oldState <> 999) AND NOT DriveReady) THEN
        v_faultFound := TRUE;
        v_faultCode := 70;
    ELSIF ((v_oldState = 20) OR (v_oldState = 30) OR (v_oldState = 35) OR (v_oldState = 40) OR (v_oldState = 45) OR (v_oldState = 50)) AND NOT ClampClosed THEN
        v_faultFound := TRUE;
        v_faultCode := 71;
    ELSIF ((v_oldState = 10) OR (v_oldState = 20) OR (v_oldState = 30) OR (v_oldState = 35) OR (v_oldState = 40) OR (v_oldState = 45)) AND NOT WorkpiecePresent THEN
        v_faultFound := TRUE;
        v_faultCode := 72;
    ELSIF ((v_oldState = 20) OR (v_oldState = 30) OR (v_oldState = 35) OR (v_oldState = 40) OR (v_oldState = 45)) AND (ForceN > 1100.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 73;
    ELSIF (PositionMm < -0.1) OR (PositionMm > 5.6) THEN
        v_faultFound := TRUE;
        v_faultCode := 74;
    END_IF;

    IF v_faultFound THEN
        v_nextState := 999;
        v_error := v_faultCode;
    ELSE
        CASE v_oldState OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND RamTop AND DriveReady AND NOT DriveAlarm THEN
                    v_nextState := 10;
                    v_rejectLatched := FALSE;
                    v_windowOneSeen := FALSE;
                    v_windowTwoSeen := FALSE;
                END_IF;
            10:
                IF ClampClosed THEN
                    v_nextState := 20;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 110;
                END_IF;
            20:
                IF PositionMm >= 1.0 THEN
                    v_nextState := 30;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 120;
                END_IF;
            30:
                IF (PositionMm > 2.5) AND NOT v_windowOneSeen THEN
                    v_nextState := 50;
                    v_rejectLatched := TRUE;
                ELSIF PositionMm > 2.5 THEN
                    v_nextState := 35;
                ELSIF (PositionMm >= 1.5) AND ((ForceN < 200.0) OR (ForceN > 400.0)) THEN
                    v_nextState := 50;
                    v_rejectLatched := TRUE;
                ELSIF (PositionMm >= 1.5) AND NOT v_windowOneSeen THEN
                    v_nextState := 30;
                    v_windowOneSeen := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 130;
                END_IF;
            35:
                IF (PositionMm > 4.5) AND NOT v_windowTwoSeen THEN
                    v_nextState := 50;
                    v_rejectLatched := TRUE;
                ELSIF PositionMm > 4.5 THEN
                    v_nextState := 40;
                ELSIF (PositionMm >= 3.5) AND ((ForceN < 500.0) OR (ForceN > 700.0)) THEN
                    v_nextState := 50;
                    v_rejectLatched := TRUE;
                ELSIF (PositionMm >= 3.5) AND NOT v_windowTwoSeen THEN
                    v_nextState := 35;
                    v_windowTwoSeen := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 135;
                END_IF;
            40:
                IF PositionMm > 5.2 THEN
                    v_nextState := 50;
                    v_rejectLatched := TRUE;
                ELSIF (PositionMm >= 4.8) AND (ForceN >= 800.0) AND (ForceN <= 1000.0) THEN
                    v_nextState := 45;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 140;
                END_IF;
            45:
                IF (PositionMm < 4.8) OR (PositionMm > 5.2) OR (ForceN < 800.0) OR (ForceN > 1000.0) THEN
                    v_nextState := 50;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 300 THEN
                    v_nextState := 50;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 145;
                END_IF;
            50:
                IF RamTop THEN
                    v_nextState := 60;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 150;
                END_IF;
            60:
                IF ClampOpen AND v_rejectLatched THEN
                    v_nextState := 91;
                ELSIF ClampOpen THEN
                    v_nextState := 90;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 160;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_nextState := 0;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_nextState := 0;
                END_IF;
        END_CASE;
    END_IF;
END_IF;

IF v_nextState <> v_oldState THEN
    v_elapsedMs := 0;
    IF v_nextState = 90 THEN
        v_goodCount := v_goodCount + 1;
    ELSIF v_nextState = 91 THEN
        v_rejectCount := v_rejectCount + 1;
    END_IF;
END_IF;

v_state := v_nextState;

StateCode := v_state;
Busy := (v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999);
CycleDone := (v_state = 90) OR (v_state = 91);
Fault := v_state = 999;
FaultCode := v_error;
GoodCount := v_goodCount;
RejectCount := v_rejectCount;
ClampCloseCmd := (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50);
ClampOpenCmd := (v_state = 60) AND RamTop;
ApproachCmd := v_state = 20;
RetractCmd := v_state = 50;
QualityOK := v_state = 90;
QualityNOK := v_state = 91;
PressAdvanceCmd := (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45);
TargetPositionMm := 5.0;
WindowOneOK := v_windowOneSeen;
WindowTwoOK := v_windowTwoSeen;

END_FUNCTION_BLOCK