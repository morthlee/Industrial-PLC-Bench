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
    HeadBottom : BOOL;
    SpindleAtSpeed : BOOL;
    SpindleStopped : BOOL;
    CoolantFlowOK : BOOL;
    IndexLocked : BOOL;
    IndexReleased : BOOL;
    IndexBusy : BOOL;
    IndexPosition : DINT;
    IndexAlarm : BOOL;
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
    IndexUnlockCmd : BOOL;
    IndexLockCmd : BOOL;
    IndexExecute : BOOL;
    IndexTarget : DINT;
    HolesDone : DINT;
    CheckExecute : BOOL;
    CheckAck : BOOL;
    CheckAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_oldState : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_holes : DINT := 0;
    v_machined : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_preChecked : BOOL := FALSE;
    v_postChecked : BOOL := FALSE;
    v_startEdge : BOOL := FALSE;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

IF v_state = 999 THEN
    IF ResetCmd AND (SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND HeadTop AND SpindleStopped AND NOT SpindleAtSpeed AND NOT HeadBottom AND IndexLocked AND NOT IndexReleased AND NOT IndexBusy AND NOT IndexAlarm AND CheckEnabled AND NOT CheckAlarm AND CheckClear AND NOT CheckBusy AND NOT CheckDone) AND (ToolLengthMm = ToolLengthMm AND ToolLengthMm <= 3.4028234663852886e38 AND ToolLengthMm >= -3.4028234663852886e38) THEN
        v_holes := 0;
        v_machined := FALSE;
        v_rejectLatched := FALSE;
        v_preChecked := FALSE;
        v_postChecked := FALSE;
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
ELSIF NOT (ToolLengthMm = ToolLengthMm AND ToolLengthMm <= 3.4028234663852886e38 AND ToolLengthMm >= -3.4028234663852886e38) THEN
    v_error := 900;
    v_state := 999;
ELSIF NOT AirOK THEN
    v_error := 5;
    v_state := 999;
ELSIF ClampClosed AND ClampOpen THEN
    v_error := 6;
    v_state := 999;
ELSIF HeadTop AND HeadBottom THEN
    v_error := 53;
    v_state := 999;
ELSIF IndexAlarm OR (IndexLocked AND IndexReleased) THEN
    v_error := 54;
    v_state := 999;
ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65)) AND (NOT IndexLocked OR IndexBusy) THEN
    v_error := 55;
    v_state := 999;
ELSIF ((v_state = 100) OR (v_state = 110) OR (v_state = 120) OR (v_state = 130)) AND (NOT HeadTop OR NOT SpindleStopped) THEN
    v_error := 56;
    v_state := 999;
ELSIF ((v_state = 110) OR (v_state = 120)) AND NOT IndexReleased THEN
    v_error := 57;
    v_state := 999;
ELSIF ((v_state <> 0) AND (v_state <> 10) AND (v_state <> 80) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999)) AND NOT ClampClosed THEN
    v_error := 58;
    v_state := 999;
ELSIF ((v_state <> 0) AND (v_state <> 10) AND (v_state <> 80) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999)) AND NOT WorkpiecePresent THEN
    v_error := 59;
    v_state := 999;
ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND NOT SpindleAtSpeed THEN
    v_error := 60;
    v_state := 999;
ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND (v_state <> 30) AND NOT CoolantFlowOK THEN
    v_error := 61;
    v_state := 999;
ELSIF SpindleAtSpeed AND SpindleStopped THEN
    v_error := 62;
    v_state := 999;
ELSIF NOT CheckEnabled OR CheckAlarm THEN
    v_error := 400;
    v_state := 999;
ELSIF CheckBusy AND CheckDone THEN
    v_error := 401;
    v_state := 999;
ELSIF ((v_state = 201) OR (v_state = 211)) AND NOT CheckBusy AND NOT CheckDone THEN
    v_error := 402;
    v_state := 999;
ELSIF CheckBusy AND NOT ((v_state = 200) OR (v_state = 210) OR (v_state = 201) OR (v_state = 211) OR (v_state = 202) OR (v_state = 212)) THEN
    v_error := 403;
    v_state := 999;
ELSIF CheckDone AND NOT ((v_state = 201) OR (v_state = 211) OR (v_state = 202) OR (v_state = 212)) THEN
    v_error := 404;
    v_state := 999;
ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 80) OR (v_state = 100) OR (v_state = 110) OR (v_state = 120) OR (v_state = 130) OR (v_state = 203) OR (v_state = 213)) AND (NOT CheckClear OR CheckBusy) THEN
    v_error := 405;
    v_state := 999;
ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND (NOT HeadTop OR NOT SpindleStopped OR NOT ClampClosed OR NOT WorkpiecePresent) THEN
    v_error := 406;
    v_state := 999;
ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 100) OR (v_state = 110) OR (v_state = 120) OR (v_state = 130) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND NOT WorkpiecePresent THEN
    v_error := 407;
    v_state := 999;
ELSIF ToolLengthMm < 0.0 THEN
    v_error := 408;
    v_state := 999;
ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND (NOT IndexLocked OR IndexBusy) THEN
    v_error := 409;
    v_state := 999;
ELSE
    CASE v_state OF
        0:
            IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND HeadTop AND SpindleStopped AND IndexLocked AND NOT IndexBusy AND IndexPosition = 0 AND NOT IndexAlarm AND CheckEnabled AND NOT CheckAlarm AND CheckClear AND NOT CheckBusy AND NOT CheckDone THEN
                v_holes := 0;
                v_machined := FALSE;
                v_rejectLatched := FALSE;
                v_preChecked := FALSE;
                v_postChecked := FALSE;
                v_state := 10;
            END_IF;
        10:
            IF ClampClosed AND WorkpiecePresent THEN
                v_state := 200;
            ELSIF v_elapsedMs >= 3000 THEN
                v_error := 110;
                v_state := 999;
            END_IF;
        20:
            IF SpindleAtSpeed THEN
                v_state := 30;
            ELSIF v_elapsedMs >= 3000 THEN
                v_error := 120;
                v_state := 999;
            END_IF;
        30:
            IF CoolantFlowOK THEN
                v_state := 40;
            ELSIF v_elapsedMs >= 3000 THEN
                v_error := 130;
                v_state := 999;
            END_IF;
        40:
            IF HeadBottom THEN
                v_state := 50;
            ELSIF v_elapsedMs >= 3000 THEN
                v_error := 140;
                v_state := 999;
            END_IF;
        50:
            IF v_elapsedMs >= 150 THEN
                v_holes := v_holes + 1;
                v_state := 60;
            ELSIF v_elapsedMs >= 3000 THEN
                v_error := 150;
                v_state := 999;
            END_IF;
        60:
            IF HeadTop THEN
                v_state := 65;
            ELSIF v_elapsedMs >= 3000 THEN
                v_error := 160;
                v_state := 999;
            END_IF;
        65:
            IF SpindleStopped THEN
                v_postChecked := FALSE;
                v_state := 210;
            ELSIF v_elapsedMs >= 3000 THEN
                v_error := 165;
                v_state := 999;
            END_IF;
        100:
            IF IndexReleased THEN
                v_state := 110;
            ELSIF v_elapsedMs >= 3000 THEN
                v_error := 200;
                v_state := 999;
            END_IF;
        110:
            IF IndexBusy THEN
                v_state := 120;
            ELSIF v_elapsedMs >= 3000 THEN
                v_error := 210;
                v_state := 999;
            END_IF;
        120:
            IF NOT IndexBusy AND IndexPosition = 1 THEN
                v_state := 130;
            ELSIF v_elapsedMs >= 3000 THEN
                v_error := 220;
                v_state := 999;
            END_IF;
        130:
            IF IndexLocked THEN
                v_state := 20;
            ELSIF v_elapsedMs >= 3000 THEN
                v_error := 230;
                v_state := 999;
            END_IF;
        80:
            IF ClampOpen AND v_rejectLatched THEN
                v_state := 91;
            ELSIF ClampOpen AND v_machined AND NOT v_rejectLatched THEN
                v_state := 90;
            ELSIF ClampOpen AND NOT v_machined AND NOT v_rejectLatched THEN
                v_state := 0;
            ELSIF v_elapsedMs >= 3000 THEN
                v_error := 180;
                v_state := 999;
            END_IF;
        90:
            IF CycleAck AND NOT WorkpiecePresent THEN
                v_state := 0;
            END_IF;
        200:
            IF CheckBusy THEN
                v_state := 201;
            ELSIF v_elapsedMs >= 3000 THEN
                v_error := 300;
                v_state := 999;
            END_IF;
        201:
            IF CheckDone AND NOT CheckBusy AND ToolLengthMm >= 49.8 AND ToolLengthMm <= 50.2 THEN
                v_preChecked := TRUE;
                v_state := 202;
            ELSIF CheckDone AND NOT CheckBusy THEN
                v_rejectLatched := TRUE;
                v_state := 202;
            ELSIF v_elapsedMs >= 3000 THEN
                v_error := 301;
                v_state := 999;
            END_IF;
        202:
            IF NOT CheckDone AND NOT CheckBusy AND CheckClear THEN
                v_state := 203;
            ELSIF v_elapsedMs >= 3000 THEN
                v_error := 302;
                v_state := 999;
            END_IF;
        203:
            IF v_rejectLatched THEN
                v_state := 80;
            ELSIF v_preChecked THEN
                v_state := 20;
            ELSIF v_elapsedMs >= 3000 THEN
                v_error := 303;
                v_state := 999;
            END_IF;
        210:
            IF CheckBusy THEN
                v_state := 211;
            ELSIF v_elapsedMs >= 3000 THEN
                v_error := 310;
                v_state := 999;
            END_IF;
        211:
            IF CheckDone AND NOT CheckBusy AND ToolLengthMm >= 49.8 AND ToolLengthMm <= 50.2 THEN
                v_postChecked := TRUE;
                v_state := 212;
            ELSIF CheckDone AND NOT CheckBusy THEN
                v_rejectLatched := TRUE;
                v_state := 212;
            ELSIF v_elapsedMs >= 3000 THEN
                v_error := 311;
                v_state := 999;
            END_IF;
        212:
            IF NOT CheckDone AND NOT CheckBusy AND CheckClear THEN
                v_state := 213;
            ELSIF v_elapsedMs >= 3000 THEN
                v_error := 312;
                v_state := 999;
            END_IF;
        213:
            IF v_rejectLatched THEN
                v_state := 80;
            ELSIF v_postChecked AND v_holes >= 2 THEN
                v_machined := TRUE;
                v_state := 80;
            ELSIF v_postChecked THEN
                v_state := 100;
            ELSIF v_elapsedMs >= 3000 THEN
                v_error := 313;
                v_state := 999;
            END_IF;
        91:
            IF CycleAck AND NOT WorkpiecePresent THEN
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
IF (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 100) OR (v_state = 110) OR (v_state = 120) OR (v_state = 130) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213) THEN
    ClampCloseCmd := TRUE;
ELSE
    ClampCloseCmd := FALSE;
END_IF;
IF v_state = 80 AND HeadTop AND SpindleStopped AND CheckClear AND NOT CheckBusy AND NOT CheckDone THEN
    ClampOpenCmd := TRUE;
ELSE
    ClampOpenCmd := FALSE;
END_IF;
IF (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) THEN
    SpindleRun := TRUE;
ELSE
    SpindleRun := FALSE;
END_IF;
IF v_state = 40 THEN
    FeedDown := TRUE;
ELSE
    FeedDown := FALSE;
END_IF;
IF v_state = 60 THEN
    FeedUp := TRUE;
ELSE
    FeedUp := FALSE;
END_IF;
IF (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) THEN
    CoolantRun := TRUE;
ELSE
    CoolantRun := FALSE;
END_IF;
IF (v_state = 100) OR (v_state = 110) OR (v_state = 120) THEN
    IndexUnlockCmd := TRUE;
ELSE
    IndexUnlockCmd := FALSE;
END_IF;
IF v_state = 130 THEN
    IndexLockCmd := TRUE;
ELSE
    IndexLockCmd := FALSE;
END_IF;
IF v_state = 110 THEN
    IndexExecute := TRUE;
ELSE
    IndexExecute := FALSE;
END_IF;
IndexTarget := 1;
HolesDone := v_holes;
IF ((v_state = 200) OR (v_state = 210)) AND HeadTop AND SpindleStopped AND ClampClosed AND WorkpiecePresent AND IndexLocked AND NOT IndexBusy THEN
    CheckExecute := TRUE;
ELSE
    CheckExecute := FALSE;
END_IF;
IF (v_state = 202) OR (v_state = 212) THEN
    CheckAck := TRUE;
ELSE
    CheckAck := FALSE;
END_IF;
IF v_state = 999 THEN
    CheckAbort := TRUE;
ELSE
    CheckAbort := FALSE;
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

END_FUNCTION_BLOCK