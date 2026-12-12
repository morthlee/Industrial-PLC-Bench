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
    FixtureMatched : BOOL;
    TerminalHeld : BOOL;
    AxisHome : BOOL;
    AxisStopped : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    ForceModeReady : BOOL;
    CalibrationValid : BOOL;
    TareValid : BOOL;
    ForceN : REAL;
    PullMm : REAL;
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
    LoadRampCmd : BOOL;
    LoadHoldCmd : BOOL;
    UnloadCmd : BOOL;
    ReturnCmd : BOOL;
    AbortCmd : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    TargetForceN : REAL;
END_VAR
VAR
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_preloaded : BOOL;
    v_holdPassed : BOOL;
    v_startEdge : BOOL;
    v_oldState : DINT;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

IF v_state = 999 THEN
    IF ResetCmd AND (SafetyOK AND DriveReady AND NOT DriveAlarm AND ForceModeReady AND CalibrationValid AND TareValid AND FixtureMatched AND ClampOpen AND NOT ClampClosed AND AxisHome AND AxisStopped AND (ForceN >= -1.0) AND (ForceN <= 1.0) AND (PullMm >= -0.1) AND (PullMm <= 0.1) AND (ForceN = ForceN) AND (ForceN <= 3.4028234663852886e38) AND (ForceN >= -3.4028234663852886e38) AND (PullMm = PullMm) AND (PullMm <= 3.4028234663852886e38) AND (PullMm >= -3.4028234663852886e38)) THEN
        v_preloaded := FALSE;
        v_holdPassed := FALSE;
        v_error := 0;
        v_state := 0;
    END_IF;
ELSIF NOT SafetyOK THEN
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
ELSIF NOT ((ForceN = ForceN) AND (ForceN <= 3.4028234663852886e38) AND (ForceN >= -3.4028234663852886e38)) THEN
    v_error := 900;
    v_state := 999;
ELSIF NOT ((PullMm = PullMm) AND (PullMm <= 3.4028234663852886e38) AND (PullMm >= -3.4028234663852886e38)) THEN
    v_error := 901;
    v_state := 999;
ELSIF (NOT DriveReady) OR DriveAlarm OR (NOT ForceModeReady) THEN
    v_error := 5;
    v_state := 999;
ELSIF (NOT CalibrationValid) OR (NOT TareValid) OR (NOT FixtureMatched) THEN
    v_error := 6;
    v_state := 999;
ELSIF ClampOpen AND ClampClosed THEN
    v_error := 10;
    v_state := 999;
ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND (NOT ClampClosed) THEN
    v_error := 11;
    v_state := 999;
ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND ((NOT TerminalHeld) OR (NOT WorkpiecePresent)) THEN
    v_error := 12;
    v_state := 999;
ELSIF AxisHome AND (PullMm > 0.1) THEN
    v_error := 13;
    v_state := 999;
ELSIF (ForceN < -1.0) OR (ForceN > 80.0) OR (PullMm < -0.1) OR (PullMm > 6.0) THEN
    v_error := 14;
    v_state := 999;
ELSIF ((v_state = 60) OR (v_state = 70)) AND ((ForceN < -1.0) OR (ForceN > 1.0)) THEN
    v_error := 15;
    v_state := 999;
ELSE
    CASE v_state OF
        0:
            IF AutoMode AND v_startEdge AND WorkpiecePresent AND TerminalHeld AND ClampOpen AND (NOT ClampClosed) AND AxisHome AND AxisStopped AND (ForceN >= -1.0) AND (ForceN <= 1.0) THEN
                v_preloaded := FALSE;
                v_holdPassed := FALSE;
                v_state := 10;
            END_IF;
        10:
            IF ClampClosed AND TerminalHeld AND WorkpiecePresent AND AxisHome AND AxisStopped AND (ForceN <= 1.0) THEN
                v_state := 20;
            ELSIF v_elapsedMs >= 5000 THEN
                v_error := 110;
                v_state := 999;
            END_IF;
        20:
            IF (ForceN > 12.0) OR (PullMm >= 5.0) THEN
                v_state := 50;
            ELSIF (ForceN >= 8.0) AND (ForceN <= 12.0) THEN
                v_preloaded := TRUE;
                v_state := 30;
            ELSIF v_elapsedMs >= 5000 THEN
                v_error := 120;
                v_state := 999;
            END_IF;
        30:
            IF (ForceN < 5.0) OR (ForceN > 42.0) OR (PullMm >= 5.0) THEN
                v_state := 50;
            ELSIF (ForceN >= 38.0) AND (ForceN <= 42.0) THEN
                v_state := 40;
            ELSIF v_elapsedMs >= 5000 THEN
                v_error := 130;
                v_state := 999;
            END_IF;
        40:
            IF (ForceN < 38.0) OR (ForceN > 42.0) OR (PullMm >= 5.0) THEN
                v_state := 50;
            ELSIF v_elapsedMs >= 500 THEN
                v_holdPassed := TRUE;
                v_state := 50;
            ELSIF v_elapsedMs >= 5000 THEN
                v_error := 140;
                v_state := 999;
            END_IF;
        50:
            IF (ForceN >= -1.0) AND (ForceN <= 1.0) AND AxisStopped THEN
                v_state := 60;
            ELSIF v_elapsedMs >= 5000 THEN
                v_error := 150;
                v_state := 999;
            END_IF;
        60:
            IF AxisHome AND AxisStopped AND (ForceN >= -1.0) AND (ForceN <= 1.0) THEN
                v_state := 70;
            ELSIF v_elapsedMs >= 5000 THEN
                v_error := 160;
                v_state := 999;
            END_IF;
        70:
            IF ClampOpen AND v_holdPassed AND v_preloaded THEN
                v_state := 90;
            ELSIF ClampOpen THEN
                v_state := 91;
            ELSIF v_elapsedMs >= 5000 THEN
                v_error := 170;
                v_state := 999;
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
ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60));
ClampOpenCmd := (v_state = 70) AND AxisHome AND AxisStopped AND (ForceN >= -1.0) AND (ForceN <= 1.0);
LoadRampCmd := ((v_state = 20) OR (v_state = 30)) AND ClampClosed AND TerminalHeld AND ForceModeReady AND (((v_state = 20) AND (ForceN < 10.0)) OR ((v_state = 30) AND (ForceN < 40.0)));
LoadHoldCmd := (v_state = 40) AND ClampClosed AND TerminalHeld AND ForceModeReady;
UnloadCmd := (v_state = 50) AND ClampClosed AND TerminalHeld;
ReturnCmd := (v_state = 60) AND ClampClosed AND TerminalHeld AND (ForceN >= -1.0) AND (ForceN <= 1.0);
AbortCmd := (v_state = 999);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
IF v_state = 20 THEN
    TargetForceN := 10.0;
ELSIF (v_state = 30) OR (v_state = 40) THEN
    TargetForceN := 40.0;
ELSE
    TargetForceN := 0.0;
END_IF;
END_FUNCTION_BLOCK