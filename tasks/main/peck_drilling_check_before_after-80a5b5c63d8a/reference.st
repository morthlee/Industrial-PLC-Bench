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
    HeadTop : BOOL;
    SpindleAtSpeed : BOOL;
    SpindleStopped : BOOL;
    CoolantFlowOK : BOOL;
    PositionMm : REAL;
    AxisReady : BOOL;
    AxisAlarm : BOOL;
    CheckEnabled : BOOL;
    CheckBusy : BOOL;
    CheckDone : BOOL;
    CheckClear : BOOL;
    CheckAlarm : BOOL;
    ToolLengthMm : REAL;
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
    SpindleRun : BOOL;
    FeedDown : BOOL;
    FeedUp : BOOL;
    CoolantRun : BOOL;
    TargetDepthMm : REAL;
    PeckCount : DINT;
    CheckExecute : BOOL;
    CheckAck : BOOL;
    CheckAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_error : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_depthTarget : REAL := 0.0;
    v_pecks : DINT := 0;
    v_machined : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_preChecked : BOOL := FALSE;
    v_postChecked : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_posValid : BOOL;
    v_toolValid : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

v_posValid := (PositionMm = PositionMm) AND (PositionMm <= 3.4028234663852886e38) AND (PositionMm >= -3.4028234663852886e38);
v_toolValid := (ToolLengthMm = ToolLengthMm) AND (ToolLengthMm <= 3.4028234663852886e38) AND (ToolLengthMm >= -3.4028234663852886e38);

v_resetGuard := (SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND HeadTop AND SpindleStopped AND NOT SpindleAtSpeed AND AxisReady AND NOT AxisAlarm AND (PositionMm >= -0.1) AND (PositionMm <= 0.1) AND CheckEnabled AND NOT CheckAlarm AND CheckClear AND NOT CheckBusy AND NOT CheckDone) AND v_posValid AND v_toolValid;

IF v_state = 999 THEN
    IF ResetCmd AND v_resetGuard THEN
        v_depthTarget := 0.0;
        v_pecks := 0;
        v_machined := FALSE;
        v_rejectLatched := FALSE;
        v_preChecked := FALSE;
        v_postChecked := FALSE;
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
    ELSIF NOT v_posValid THEN
        v_state := 999;
        v_error := 900;
    ELSIF NOT v_toolValid THEN
        v_state := 999;
        v_error := 901;
    ELSIF NOT AirOK THEN
        v_state := 999;
        v_error := 5;
    ELSIF ClampClosed AND ClampOpen THEN
        v_state := 999;
        v_error := 6;
    ELSIF AxisAlarm OR (((v_state <> 0) AND (v_state <> 90) AND (v_state <> 999)) AND NOT AxisReady) THEN
        v_state := 999;
        v_error := 50;
    ELSIF (PositionMm < -0.1) OR (PositionMm > 9.5) THEN
        v_state := 999;
        v_error := 51;
    ELSIF HeadTop AND (PositionMm > 0.1) THEN
        v_state := 999;
        v_error := 52;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70)) AND NOT ClampClosed THEN
        v_state := 999;
        v_error := 58;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70)) AND NOT WorkpiecePresent THEN
        v_state := 999;
        v_error := 59;
    ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT SpindleAtSpeed THEN
        v_state := 999;
        v_error := 60;
    ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND (v_state <> 30) AND NOT CoolantFlowOK THEN
        v_state := 999;
        v_error := 61;
    ELSIF SpindleAtSpeed AND SpindleStopped THEN
        v_state := 999;
        v_error := 62;
    ELSIF NOT CheckEnabled OR CheckAlarm THEN
        v_state := 999;
        v_error := 400;
    ELSIF CheckBusy AND CheckDone THEN
        v_state := 999;
        v_error := 401;
    ELSIF ((v_state = 201) OR (v_state = 211)) AND NOT CheckBusy AND NOT CheckDone THEN
        v_state := 999;
        v_error := 402;
    ELSIF CheckBusy AND NOT ((v_state = 200) OR (v_state = 210) OR (v_state = 201) OR (v_state = 211) OR (v_state = 202) OR (v_state = 212)) THEN
        v_state := 999;
        v_error := 403;
    ELSIF CheckDone AND NOT ((v_state = 201) OR (v_state = 211) OR (v_state = 202) OR (v_state = 212)) THEN
        v_state := 999;
        v_error := 404;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70) OR (v_state = 80) OR (v_state = 203) OR (v_state = 213)) AND (NOT CheckClear OR CheckBusy) THEN
        v_state := 999;
        v_error := 405;
    ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND (NOT HeadTop OR NOT SpindleStopped OR NOT ClampClosed OR NOT WorkpiecePresent) THEN
        v_state := 999;
        v_error := 406;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND NOT WorkpiecePresent THEN
        v_state := 999;
        v_error := 407;
    ELSIF ToolLengthMm < 0.0 THEN
        v_state := 999;
        v_error := 408;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND HeadTop AND SpindleStopped AND AxisReady AND NOT AxisAlarm AND CheckEnabled AND NOT CheckAlarm AND CheckClear AND NOT CheckBusy AND NOT CheckDone THEN
                    v_state := 10;
                    v_depthTarget := 3.0;
                    v_pecks := 0;
                    v_machined := FALSE;
                    v_rejectLatched := FALSE;
                    v_preChecked := FALSE;
                    v_postChecked := FALSE;
                END_IF;
            10:
                IF ClampClosed AND WorkpiecePresent THEN
                    v_state := 200;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 110;
                END_IF;
            20:
                IF SpindleAtSpeed THEN
                    v_state := 30;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            30:
                IF CoolantFlowOK THEN
                    v_state := 40;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            40:
                IF PositionMm >= v_depthTarget THEN
                    v_state := 45;
                    v_pecks := v_pecks + 1;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            45:
                IF v_elapsedMs >= 150 THEN
                    v_state := 50;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 145;
                END_IF;
            50:
                IF HeadTop THEN
                    v_state := 55;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            55:
                IF v_elapsedMs >= 100 AND v_depthTarget >= 9.0 THEN
                    v_state := 70;
                    v_machined := TRUE;
                ELSIF v_elapsedMs >= 100 THEN
                    v_state := 40;
                    v_depthTarget := v_depthTarget + 3.0;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 155;
                END_IF;
            70:
                IF SpindleStopped THEN
                    v_state := 210;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 170;
                END_IF;
            80:
                IF ClampOpen AND v_rejectLatched THEN
                    v_state := 91;
                ELSIF ClampOpen AND v_machined AND NOT v_rejectLatched THEN
                    v_state := 90;
                ELSIF ClampOpen AND NOT v_machined AND NOT v_rejectLatched THEN
                    v_state := 0;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 180;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_state := 0;
                END_IF;
            200:
                IF CheckBusy THEN
                    v_state := 201;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 300;
                END_IF;
            201:
                IF CheckDone AND NOT CheckBusy AND ToolLengthMm >= 49.8 AND ToolLengthMm <= 50.2 THEN
                    v_state := 202;
                    v_preChecked := TRUE;
                ELSIF CheckDone AND NOT CheckBusy THEN
                    v_state := 202;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 301;
                END_IF;
            202:
                IF NOT CheckDone AND NOT CheckBusy AND CheckClear THEN
                    v_state := 203;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 302;
                END_IF;
            203:
                IF v_rejectLatched THEN
                    v_state := 80;
                ELSIF v_preChecked THEN
                    v_state := 20;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 303;
                END_IF;
            210:
                IF CheckBusy THEN
                    v_state := 211;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 310;
                END_IF;
            211:
                IF CheckDone AND NOT CheckBusy AND ToolLengthMm >= 49.8 AND ToolLengthMm <= 50.2 THEN
                    v_state := 212;
                    v_postChecked := TRUE;
                ELSIF CheckDone AND NOT CheckBusy THEN
                    v_state := 212;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 311;
                END_IF;
            212:
                IF NOT CheckDone AND NOT CheckBusy AND CheckClear THEN
                    v_state := 213;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 312;
                END_IF;
            213:
                IF v_rejectLatched THEN
                    v_state := 80;
                ELSIF v_postChecked THEN
                    v_state := 80;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 313;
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
ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213));
ClampOpenCmd := (v_state = 80) AND HeadTop AND SpindleStopped AND CheckClear AND NOT CheckBusy AND NOT CheckDone;
SpindleRun := ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55));
FeedDown := (v_state = 40);
FeedUp := (v_state = 50);
CoolantRun := ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60));
TargetDepthMm := v_depthTarget;
PeckCount := v_pecks;
CheckExecute := ((v_state = 200) OR (v_state = 210)) AND HeadTop AND SpindleStopped AND ClampClosed AND WorkpiecePresent;
CheckAck := ((v_state = 202) OR (v_state = 212));
CheckAbort := (v_state = 999);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);

END_FUNCTION_BLOCK