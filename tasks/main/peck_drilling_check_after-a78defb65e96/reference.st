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
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_depthTarget : REAL := 0.0;
    v_pecks : DINT := 0;
    v_machined : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_postChecked : BOOL := FALSE;
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    v_resetGuard : BOOL := FALSE;
    v_faultTriggered : BOOL := FALSE;
    v_faultCode : DINT := 0;
    v_transitionGoto : DINT := 0;
    v_transitionSet : BOOL := FALSE;
    v_setDepthTarget : REAL := 0.0;
    v_setPecks : DINT := 0;
    v_setMachined : BOOL := FALSE;
    v_setRejectLatched : BOOL := FALSE;
    v_setPostChecked : BOOL := FALSE;
    v_setError : DINT := 0;
    v_hasSetDepthTarget : BOOL := FALSE;
    v_hasSetPecks : BOOL := FALSE;
    v_hasSetMachined : BOOL := FALSE;
    v_hasSetRejectLatched : BOOL := FALSE;
    v_hasSetPostChecked : BOOL := FALSE;
    v_hasSetError : BOOL := FALSE;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_faultTriggered := FALSE;
v_faultCode := 0;

IF NOT SafetyOK THEN
    v_faultTriggered := TRUE;
    v_faultCode := 1;
ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 2;
ELSIF (NOT AutoMode) AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 3;
ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 4;
ELSIF NOT (PositionMm = PositionMm AND PositionMm <= 3.4028234663852886e38 AND PositionMm >= -3.4028234663852886e38) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 900;
ELSIF NOT (ToolLengthMm = ToolLengthMm AND ToolLengthMm <= 3.4028234663852886e38 AND ToolLengthMm >= -3.4028234663852886e38) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 901;
ELSIF NOT AirOK THEN
    v_faultTriggered := TRUE;
    v_faultCode := 5;
ELSIF ClampClosed AND ClampOpen THEN
    v_faultTriggered := TRUE;
    v_faultCode := 6;
ELSIF AxisAlarm OR (((v_state <> 0) AND (v_state <> 90) AND (v_state <> 999)) AND (NOT AxisReady)) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 50;
ELSIF (PositionMm < -0.1) OR (PositionMm > 9.5) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 51;
ELSIF HeadTop AND (PositionMm > 0.1) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 52;
ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70)) AND (NOT ClampClosed) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 58;
ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70)) AND (NOT WorkpiecePresent) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 59;
ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND (NOT SpindleAtSpeed) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 60;
ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND (v_state <> 30) AND (NOT CoolantFlowOK) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 61;
ELSIF SpindleAtSpeed AND SpindleStopped THEN
    v_faultTriggered := TRUE;
    v_faultCode := 62;
ELSIF (NOT CheckEnabled) OR CheckAlarm THEN
    v_faultTriggered := TRUE;
    v_faultCode := 400;
ELSIF CheckBusy AND CheckDone THEN
    v_faultTriggered := TRUE;
    v_faultCode := 401;
ELSIF (v_state = 211) AND (NOT CheckBusy) AND (NOT CheckDone) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 402;
ELSIF CheckBusy AND ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212)) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 403;
ELSIF CheckDone AND ((v_state <> 211) AND (v_state <> 212)) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 404;
ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70) OR (v_state = 80) OR (v_state = 213)) AND ((NOT CheckClear) OR CheckBusy) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 405;
ELSIF ((v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND ((NOT HeadTop) OR (NOT SpindleStopped) OR (NOT ClampClosed) OR (NOT WorkpiecePresent)) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 406;
ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND (NOT WorkpiecePresent) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 407;
ELSIF ToolLengthMm < 0.0 THEN
    v_faultTriggered := TRUE;
    v_faultCode := 408;
END_IF;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND ClampOpen AND (NOT ClampClosed) AND HeadTop AND SpindleStopped AND (NOT SpindleAtSpeed) AND AxisReady AND (NOT AxisAlarm) AND (PositionMm >= -0.1) AND (PositionMm <= 0.1) AND CheckEnabled AND (NOT CheckAlarm) AND CheckClear AND (NOT CheckBusy) AND (NOT CheckDone)) AND (PositionMm = PositionMm AND PositionMm <= 3.4028234663852886e38 AND PositionMm >= -3.4028234663852886e38) AND (ToolLengthMm = ToolLengthMm AND ToolLengthMm <= 3.4028234663852886e38 AND ToolLengthMm >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_depthTarget := 0.0;
        v_pecks := 0;
        v_machined := FALSE;
        v_rejectLatched := FALSE;
        v_postChecked := FALSE;
        v_error := 0;
        v_state := 0;
    END_IF;
ELSIF v_faultTriggered THEN
    v_state := 999;
    v_error := v_faultCode;
ELSE
    v_transitionGoto := 0;
    v_transitionSet := FALSE;
    v_hasSetDepthTarget := FALSE;
    v_hasSetPecks := FALSE;
    v_hasSetMachined := FALSE;
    v_hasSetRejectLatched := FALSE;
    v_hasSetPostChecked := FALSE;
    v_hasSetError := FALSE;

    CASE v_state OF
        0:
            IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND HeadTop AND SpindleStopped AND AxisReady AND (NOT AxisAlarm) AND CheckEnabled AND (NOT CheckAlarm) AND CheckClear AND (NOT CheckBusy) AND (NOT CheckDone) THEN
                v_transitionGoto := 10;
                v_transitionSet := TRUE;
                v_setDepthTarget := 3.0;
                v_hasSetDepthTarget := TRUE;
                v_setPecks := 0;
                v_hasSetPecks := TRUE;
                v_setMachined := FALSE;
                v_hasSetMachined := TRUE;
                v_setRejectLatched := FALSE;
                v_hasSetRejectLatched := TRUE;
                v_setPostChecked := FALSE;
                v_hasSetPostChecked := TRUE;
            END_IF;
        10:
            IF ClampClosed AND WorkpiecePresent THEN
                v_transitionGoto := 20;
                v_transitionSet := TRUE;
            ELSIF v_elapsedMs >= 3000 THEN
                v_transitionGoto := 999;
                v_transitionSet := TRUE;
                v_setError := 110;
                v_hasSetError := TRUE;
            END_IF;
        20:
            IF SpindleAtSpeed THEN
                v_transitionGoto := 30;
                v_transitionSet := TRUE;
            ELSIF v_elapsedMs >= 3000 THEN
                v_transitionGoto := 999;
                v_transitionSet := TRUE;
                v_setError := 120;
                v_hasSetError := TRUE;
            END_IF;
        30:
            IF CoolantFlowOK THEN
                v_transitionGoto := 40;
                v_transitionSet := TRUE;
            ELSIF v_elapsedMs >= 3000 THEN
                v_transitionGoto := 999;
                v_transitionSet := TRUE;
                v_setError := 130;
                v_hasSetError := TRUE;
            END_IF;
        40:
            IF PositionMm >= v_depthTarget THEN
                v_transitionGoto := 45;
                v_transitionSet := TRUE;
                v_setPecks := v_pecks + 1;
                v_hasSetPecks := TRUE;
            ELSIF v_elapsedMs >= 3000 THEN
                v_transitionGoto := 999;
                v_transitionSet := TRUE;
                v_setError := 140;
                v_hasSetError := TRUE;
            END_IF;
        45:
            IF v_elapsedMs >= 150 THEN
                v_transitionGoto := 50;
                v_transitionSet := TRUE;
            ELSIF v_elapsedMs >= 3000 THEN
                v_transitionGoto := 999;
                v_transitionSet := TRUE;
                v_setError := 145;
                v_hasSetError := TRUE;
            END_IF;
        50:
            IF HeadTop THEN
                v_transitionGoto := 55;
                v_transitionSet := TRUE;
            ELSIF v_elapsedMs >= 3000 THEN
                v_transitionGoto := 999;
                v_transitionSet := TRUE;
                v_setError := 150;
                v_hasSetError := TRUE;
            END_IF;
        55:
            IF (v_elapsedMs >= 100) AND (v_depthTarget >= 9.0) THEN
                v_transitionGoto := 70;
                v_transitionSet := TRUE;
                v_setMachined := TRUE;
                v_hasSetMachined := TRUE;
            ELSIF v_elapsedMs >= 100 THEN
                v_transitionGoto := 40;
                v_transitionSet := TRUE;
                v_setDepthTarget := v_depthTarget + 3.0;
                v_hasSetDepthTarget := TRUE;
            ELSIF v_elapsedMs >= 3000 THEN
                v_transitionGoto := 999;
                v_transitionSet := TRUE;
                v_setError := 155;
                v_hasSetError := TRUE;
            END_IF;
        70:
            IF SpindleStopped THEN
                v_transitionGoto := 210;
                v_transitionSet := TRUE;
            ELSIF v_elapsedMs >= 3000 THEN
                v_transitionGoto := 999;
                v_transitionSet := TRUE;
                v_setError := 170;
                v_hasSetError := TRUE;
            END_IF;
        80:
            IF ClampOpen AND v_rejectLatched THEN
                v_transitionGoto := 91;
                v_transitionSet := TRUE;
            ELSIF ClampOpen AND v_machined AND (NOT v_rejectLatched) THEN
                v_transitionGoto := 90;
                v_transitionSet := TRUE;
            ELSIF ClampOpen AND (NOT v_machined) AND (NOT v_rejectLatched) THEN
                v_transitionGoto := 0;
                v_transitionSet := TRUE;
            ELSIF v_elapsedMs >= 3000 THEN
                v_transitionGoto := 999;
                v_transitionSet := TRUE;
                v_setError := 180;
                v_hasSetError := TRUE;
            END_IF;
        90:
            IF CycleAck AND (NOT WorkpiecePresent) THEN
                v_transitionGoto := 0;
                v_transitionSet := TRUE;
            END_IF;
        210:
            IF CheckBusy THEN
                v_transitionGoto := 211;
                v_transitionSet := TRUE;
            ELSIF v_elapsedMs >= 3000 THEN
                v_transitionGoto := 999;
                v_transitionSet := TRUE;
                v_setError := 310;
                v_hasSetError := TRUE;
            END_IF;
        211:
            IF CheckDone AND (NOT CheckBusy) AND (ToolLengthMm >= 49.8) AND (ToolLengthMm <= 50.2) THEN
                v_transitionGoto := 212;
                v_transitionSet := TRUE;
                v_setPostChecked := TRUE;
                v_hasSetPostChecked := TRUE;
            ELSIF CheckDone AND (NOT CheckBusy) THEN
                v_transitionGoto := 212;
                v_transitionSet := TRUE;
                v_setRejectLatched := TRUE;
                v_hasSetRejectLatched := TRUE;
            ELSIF v_elapsedMs >= 3000 THEN
                v_transitionGoto := 999;
                v_transitionSet := TRUE;
                v_setError := 311;
                v_hasSetError := TRUE;
            END_IF;
        212:
            IF (NOT CheckDone) AND (NOT CheckBusy) AND CheckClear THEN
                v_transitionGoto := 213;
                v_transitionSet := TRUE;
            ELSIF v_elapsedMs >= 3000 THEN
                v_transitionGoto := 999;
                v_transitionSet := TRUE;
                v_setError := 312;
                v_hasSetError := TRUE;
            END_IF;
        213:
            IF v_rejectLatched THEN
                v_transitionGoto := 80;
                v_transitionSet := TRUE;
            ELSIF v_postChecked THEN
                v_transitionGoto := 80;
                v_transitionSet := TRUE;
            ELSIF v_elapsedMs >= 3000 THEN
                v_transitionGoto := 999;
                v_transitionSet := TRUE;
                v_setError := 313;
                v_hasSetError := TRUE;
            END_IF;
        91:
            IF CycleAck AND (NOT WorkpiecePresent) THEN
                v_transitionGoto := 0;
                v_transitionSet := TRUE;
            END_IF;
    END_CASE;

    IF v_transitionSet THEN
        IF v_hasSetDepthTarget THEN
            v_depthTarget := v_setDepthTarget;
        END_IF;
        IF v_hasSetPecks THEN
            v_pecks := v_setPecks;
        END_IF;
        IF v_hasSetMachined THEN
            v_machined := v_setMachined;
        END_IF;
        IF v_hasSetRejectLatched THEN
            v_rejectLatched := v_setRejectLatched;
        END_IF;
        IF v_hasSetPostChecked THEN
            v_postChecked := v_setPostChecked;
        END_IF;
        IF v_hasSetError THEN
            v_error := v_setError;
        END_IF;
        v_state := v_transitionGoto;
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
ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213));
ClampOpenCmd := (v_state = 80) AND HeadTop AND SpindleStopped AND CheckClear AND (NOT CheckBusy) AND (NOT CheckDone);
SpindleRun := ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55));
FeedDown := (v_state = 40);
FeedUp := (v_state = 50);
CoolantRun := ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60));
TargetDepthMm := v_depthTarget;
PeckCount := v_pecks;
CheckExecute := (v_state = 210) AND HeadTop AND SpindleStopped AND ClampClosed AND WorkpiecePresent;
CheckAck := (v_state = 212);
CheckAbort := (v_state = 999);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);

END_FUNCTION_BLOCK