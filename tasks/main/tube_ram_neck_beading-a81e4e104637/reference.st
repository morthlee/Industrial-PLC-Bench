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
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    TubePrepared : BOOL;
    TubeAtStop : BOOL;
    ToolingQualified : BOOL;
    StopIn : BOOL;
    StopClear : BOOL;
    RamHome : BOOL;
    FormEnd : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    LubeReady : BOOL;
    LubeBusy : BOOL;
    LubeDone : BOOL;
    LubeAlarm : BOOL;
    DoseComplete : BOOL;
    DoseAccepted : BOOL;
    RamPosMm : REAL;
    ForceKN : REAL;
    LubeRecipe : DINT;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    StopExtendCmd : BOOL;
    StopRetractCmd : BOOL;
    ClampCloseCmd : BOOL;
    ClampOpenCmd : BOOL;
    LubeExecute : BOOL;
    LubeAck : BOOL;
    LubeAbort : BOOL;
    FormFeedCmd : BOOL;
    FormHoldCmd : BOOL;
    UnloadCmd : BOOL;
    RetractCmd : BOOL;
    RamAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    LubeRequest : DINT;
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
    v_ramPosValid : BOOL;
    v_forceValid : BOOL;
    v_located : BOOL := FALSE;
    v_lubeStarted : BOOL := FALSE;
    v_lubed : BOOL := FALSE;
    v_neckWindowSeen : BOOL := FALSE;
    v_endReached : BOOL := FALSE;
    v_formQualified : BOOL := FALSE;
    v_unloaded : BOOL := FALSE;
    v_returned : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_ramPosValid := (RamPosMm = RamPosMm) AND (RamPosMm <= 3.4028234663852886e38) AND (RamPosMm >= -3.4028234663852886e38);
v_forceValid := (ForceKN = ForceKN) AND (ForceKN <= 3.4028234663852886e38) AND (ForceKN >= -3.4028234663852886e38);

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND DriveReady AND NOT DriveAlarm AND NOT LubeAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND RamHome AND NOT FormEnd AND RamPosMm <= 0.1 AND ForceKN <= 0.5 AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone) AND v_ramPosValid AND v_forceValid;
    IF ResetCmd AND v_resetGuard THEN
        v_state := 0;
        v_error := 0;
        v_located := FALSE;
        v_lubeStarted := FALSE;
        v_lubed := FALSE;
        v_neckWindowSeen := FALSE;
        v_endReached := FALSE;
        v_formQualified := FALSE;
        v_unloaded := FALSE;
        v_returned := FALSE;
        v_rejectLatched := FALSE;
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
    ELSIF NOT v_ramPosValid THEN
        v_state := 999;
        v_error := 900;
    ELSIF NOT v_forceValid THEN
        v_state := 999;
        v_error := 901;
    ELSIF (NOT AirOK) OR (NOT DriveReady) OR DriveAlarm OR LubeAlarm THEN
        v_state := 999;
        v_error := 5;
    ELSIF ((ClampOpen AND ClampClosed) OR (StopIn AND StopClear) OR (RamHome AND FormEnd)) THEN
        v_state := 999;
        v_error := 6;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 27) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND ((NOT WorkpiecePresent) OR (NOT TubePrepared) OR (NOT ToolingQualified)) THEN
        v_state := 999;
        v_error := 7;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 27) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60)) AND (NOT ClampClosed) THEN
        v_state := 999;
        v_error := 8;
    ELSIF ((v_state = 25) OR (v_state = 26) OR (v_state = 27) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND (NOT (StopClear AND NOT StopIn)) THEN
        v_state := 999;
        v_error := 9;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 27) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91)) AND (NOT (RamHome AND NOT FormEnd AND RamPosMm <= 0.1 AND ForceKN <= 0.5)) THEN
        v_state := 999;
        v_error := 10;
    ELSIF (v_state = 15) AND ((NOT StopIn) OR StopClear) THEN
        v_state := 999;
        v_error := 11;
    ELSIF (LubeBusy AND LubeDone) THEN
        v_state := 999;
        v_error := 12;
    ELSIF LubeBusy AND ((v_state <> 25) AND (v_state <> 26) AND (v_state <> 27)) THEN
        v_state := 999;
        v_error := 13;
    ELSIF LubeDone AND ((v_state <> 26) AND (v_state <> 27)) THEN
        v_state := 999;
        v_error := 14;
    ELSIF (v_state = 26) AND (NOT LubeBusy) AND (NOT LubeDone) THEN
        v_state := 999;
        v_error := 15;
    ELSIF ((v_state = 26) OR (v_state = 27)) AND LubeDone AND ((LubeRecipe <> 18) OR (NOT DoseComplete) OR (NOT DoseAccepted)) THEN
        v_state := 999;
        v_error := 16;
    ELSIF ((v_state <> 25) AND (v_state <> 26) AND (v_state <> 27) AND (v_state <> 999)) AND (NOT (LubeReady AND NOT LubeBusy AND NOT LubeDone)) THEN
        v_state := 999;
        v_error := 17;
    ELSIF (v_state = 40) AND (RamPosMm >= 2.0) AND (RamPosMm <= 3.5) AND ((ForceKN < 5.0) OR (ForceKN > 9.0)) THEN
        v_state := 999;
        v_error := 18;
    ELSIF ((v_state = 40) OR (v_state = 45)) AND FormEnd AND ((RamPosMm < 5.9) OR (RamPosMm > 6.1)) THEN
        v_state := 999;
        v_error := 19;
    ELSIF (v_state = 45) AND ((NOT (FormEnd AND RamPosMm >= 5.9 AND RamPosMm <= 6.1)) OR (NOT (ForceKN >= 12.0 AND ForceKN <= 18.0))) THEN
        v_state := 999;
        v_error := 20;
    ELSIF (v_state = 60) AND (ForceKN > 0.5) THEN
        v_state := 999;
        v_error := 21;
    ELSIF (ForceKN < 0.0) OR (ForceKN > 25.0) OR (RamPosMm < 0.0) OR (RamPosMm > 6.5) THEN
        v_state := 999;
        v_error := 22;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND TubePrepared AND ToolingQualified AND ClampOpen AND RamHome AND NOT FormEnd AND RamPosMm <= 0.1 AND ForceKN <= 0.5 AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone THEN
                    v_state := 10;
                    v_located := FALSE;
                    v_lubeStarted := FALSE;
                    v_lubed := FALSE;
                    v_neckWindowSeen := FALSE;
                    v_endReached := FALSE;
                    v_formQualified := FALSE;
                    v_unloaded := FALSE;
                    v_returned := FALSE;
                    v_rejectLatched := FALSE;
                END_IF;
            10:
                IF StopIn AND NOT StopClear THEN
                    v_state := 15;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 110;
                END_IF;
            15:
                IF TubeAtStop AND ClampClosed THEN
                    v_state := 20;
                    v_located := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 115;
                END_IF;
            20:
                IF StopClear AND NOT StopIn THEN
                    v_state := 25;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            25:
                IF LubeBusy THEN
                    v_state := 26;
                    v_lubeStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 125;
                END_IF;
            26:
                IF LubeDone AND NOT LubeBusy THEN
                    v_state := 27;
                    v_lubed := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 126;
                END_IF;
            27:
                IF LubeReady AND NOT LubeBusy AND NOT LubeDone THEN
                    v_state := 40;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 127;
                END_IF;
            40:
                IF FormEnd AND RamPosMm >= 5.9 AND RamPosMm <= 6.1 AND ForceKN >= 12.0 AND ForceKN <= 18.0 AND v_neckWindowSeen THEN
                    v_state := 45;
                    v_endReached := TRUE;
                ELSIF FormEnd AND RamPosMm >= 5.9 AND RamPosMm <= 6.1 THEN
                    v_state := 50;
                    v_endReached := TRUE;
                    v_rejectLatched := TRUE;
                ELSIF RamPosMm >= 2.0 AND RamPosMm <= 3.5 AND ForceKN >= 5.0 AND ForceKN <= 9.0 AND NOT v_neckWindowSeen THEN
                    v_neckWindowSeen := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            45:
                IF v_elapsedMs >= 200 THEN
                    v_state := 50;
                    v_formQualified := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 145;
                END_IF;
            50:
                IF ForceKN <= 0.5 THEN
                    v_state := 60;
                    v_unloaded := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            60:
                IF RamHome AND NOT FormEnd AND RamPosMm <= 0.1 AND ForceKN <= 0.5 THEN
                    v_state := 70;
                    v_returned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            70:
                IF ClampOpen AND v_rejectLatched THEN
                    v_state := 91;
                ELSIF ClampOpen AND v_formQualified AND NOT v_rejectLatched THEN
                    v_state := 90;
                ELSIF v_elapsedMs >= 5000 THEN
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
StopExtendCmd := ((v_state = 10) OR (v_state = 15)) AND RamHome AND NOT FormEnd AND RamPosMm <= 0.1 AND ForceKN <= 0.5;
StopRetractCmd := ((v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 27) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70));
ClampCloseCmd := ((v_state = 15) AND TubeAtStop) OR ((v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 27) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60));
ClampOpenCmd := (v_state = 70) AND RamHome AND NOT FormEnd AND RamPosMm <= 0.1 AND ForceKN <= 0.5 AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone;
LubeExecute := (v_state = 25) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND ToolingQualified AND StopClear AND NOT StopIn AND RamHome AND NOT FormEnd AND RamPosMm <= 0.1 AND ForceKN <= 0.5;
LubeAck := (v_state = 27);
LubeAbort := (v_state = 999);
LubeRequest := 18;
FormFeedCmd := (v_state = 40) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND ToolingQualified AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone;
FormHoldCmd := (v_state = 45) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND ToolingQualified AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone;
UnloadCmd := (v_state = 50) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND ToolingQualified AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone;
RetractCmd := (v_state = 60) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND ToolingQualified AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND ForceKN <= 0.5;
RamAbort := (v_state = 999);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
Quarantine := v_rejectLatched OR ((v_state = 999) AND (v_neckWindowSeen OR RamPosMm > 0.1));

END_FUNCTION_BLOCK