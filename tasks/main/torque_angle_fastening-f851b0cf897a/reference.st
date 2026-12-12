FUNCTION_BLOCK User_RiseEdge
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
    ToolHome : BOOL;
    ToolEngaged : BOOL;
    BitPresent : BOOL;
    UnitReady : BOOL;
    UnitBusy : BOOL;
    UnitDone : BOOL;
    UnitStopped : BOOL;
    UnitAlarm : BOOL;
    TorqueNm : REAL;
    AngleDeg : REAL;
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
    ToolDownCmd : BOOL;
    ToolUpCmd : BOOL;
    UnitExecute : BOOL;
    UnitAbort : BOOL;
    UnitAck : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    TargetTorqueNm : REAL;
END_VAR
VAR
    v_state : DINT := 0;
    v_oldState : DINT;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_qualified : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_startEdge : BOOL;
    v_resetGuard : BOOL;
    v_torqueValid : BOOL;
    v_angleValid : BOOL;
    fb_startEdge : User_RiseEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_startEdge(clk := StartCmd);
v_startEdge := fb_startEdge.q;

v_torqueValid := (TorqueNm = TorqueNm) AND (TorqueNm <= 3.4028234663852886e38) AND (TorqueNm >= -3.4028234663852886e38);
v_angleValid := (AngleDeg = AngleDeg) AND (AngleDeg <= 3.4028234663852886e38) AND (AngleDeg >= -3.4028234663852886e38);

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND ToolHome AND NOT ToolEngaged AND UnitStopped AND NOT UnitBusy AND NOT UnitAlarm AND ClampOpen AND NOT ClampClosed AND TorqueNm >= 0.0 AND AngleDeg >= 0.0) AND v_torqueValid AND v_angleValid;
    IF ResetCmd AND v_resetGuard THEN
        v_qualified := FALSE;
        v_rejectLatched := FALSE;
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
    ELSIF NOT v_torqueValid THEN
        v_state := 999;
        v_error := 900;
    ELSIF NOT v_angleValid THEN
        v_state := 999;
        v_error := 901;
    ELSIF NOT AirOK THEN
        v_state := 999;
        v_error := 5;
    ELSIF ClampClosed AND ClampOpen THEN
        v_state := 999;
        v_error := 6;
    ELSIF ToolHome AND ToolEngaged THEN
        v_state := 999;
        v_error := 84;
    ELSIF UnitAlarm THEN
        v_state := 999;
        v_error := 85;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND NOT ClampClosed THEN
        v_state := 999;
        v_error := 86;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND NOT WorkpiecePresent THEN
        v_state := 999;
        v_error := 87;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND NOT BitPresent THEN
        v_state := 999;
        v_error := 88;
    ELSIF ((v_state = 30) OR (v_state = 40)) AND NOT ToolEngaged THEN
        v_state := 999;
        v_error := 89;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND (TorqueNm > 15.0) THEN
        v_state := 999;
        v_error := 92;
    ELSIF (v_state = 30) AND UnitDone AND NOT UnitBusy THEN
        v_state := 999;
        v_error := 93;
    ELSIF (v_state = 40) AND NOT UnitBusy AND NOT UnitDone THEN
        v_state := 999;
        v_error := 94;
    ELSIF (TorqueNm < 0.0) OR (AngleDeg < 0.0) THEN
        v_state := 999;
        v_error := 95;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolHome AND BitPresent AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND UnitStopped THEN
                    v_qualified := FALSE;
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
                IF ToolEngaged THEN
                    v_state := 30;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            30:
                IF UnitBusy THEN
                    v_state := 40;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            40:
                IF UnitDone AND NOT UnitBusy AND (TorqueNm >= 11.0) AND (TorqueNm <= 13.0) AND (AngleDeg >= 180.0) AND (AngleDeg <= 360.0) THEN
                    v_qualified := TRUE;
                    v_state := 50;
                ELSIF UnitDone AND NOT UnitBusy THEN
                    v_rejectLatched := TRUE;
                    v_state := 50;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            50:
                IF UnitStopped THEN
                    v_state := 60;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            60:
                IF ToolHome THEN
                    v_state := 70;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            70:
                IF ClampOpen AND v_qualified AND NOT v_rejectLatched THEN
                    v_state := 90;
                ELSIF ClampOpen THEN
                    v_rejectLatched := TRUE;
                    v_state := 91;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 170;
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
    ELSIF v_state = 91 THEN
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
IF (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) THEN
    ClampCloseCmd := TRUE;
ELSE
    ClampCloseCmd := FALSE;
END_IF;
IF (v_state = 70) AND ToolHome AND UnitStopped THEN
    ClampOpenCmd := TRUE;
ELSE
    ClampOpenCmd := FALSE;
END_IF;
IF v_state = 20 THEN
    ToolDownCmd := TRUE;
ELSE
    ToolDownCmd := FALSE;
END_IF;
IF (v_state = 60) AND UnitStopped THEN
    ToolUpCmd := TRUE;
ELSE
    ToolUpCmd := FALSE;
END_IF;
IF v_state = 30 THEN
    UnitExecute := TRUE;
ELSE
    UnitExecute := FALSE;
END_IF;
IF v_state = 999 THEN
    UnitAbort := TRUE;
ELSE
    UnitAbort := FALSE;
END_IF;
IF CycleAck AND ((v_state = 0) OR (v_state = 90) OR (v_state = 91)) THEN
    UnitAck := TRUE;
ELSE
    UnitAck := FALSE;
END_IF;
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
IF (v_state = 30) OR (v_state = 40) THEN
    TargetTorqueNm := 12.0;
ELSE
    TargetTorqueNm := 0.0;
END_IF;

END_FUNCTION_BLOCK