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
END_VAR
VAR
    v_state : DINT := 0;
    v_oldState : DINT := 0;
    v_nextState : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_error : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_holes : DINT := 0;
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

IF v_oldState = 999 THEN
    v_resetGuard := SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND HeadTop AND SpindleStopped AND NOT SpindleAtSpeed AND NOT HeadBottom AND IndexLocked AND NOT IndexReleased AND NOT IndexBusy AND NOT IndexAlarm;
    IF ResetCmd AND v_resetGuard THEN
        v_nextState := 0;
        v_error := 0;
        v_holes := 0;
    END_IF;
ELSE
    v_faultFound := FALSE;
    v_faultCode := 0;
    IF NOT SafetyOK THEN
        v_faultFound := TRUE;
        v_faultCode := 1;
    ELSIF StopCmd AND NOT (v_oldState = 0 OR v_oldState = 90 OR v_oldState = 91) THEN
        v_faultFound := TRUE;
        v_faultCode := 2;
    ELSIF NOT AutoMode AND NOT (v_oldState = 0 OR v_oldState = 90 OR v_oldState = 91) THEN
        v_faultFound := TRUE;
        v_faultCode := 3;
    ELSIF CycleMs <= 0 OR CycleMs > 100 THEN
        v_faultFound := TRUE;
        v_faultCode := 4;
    ELSIF NOT AirOK THEN
        v_faultFound := TRUE;
        v_faultCode := 5;
    ELSIF ClampClosed AND ClampOpen THEN
        v_faultFound := TRUE;
        v_faultCode := 6;
    ELSIF HeadTop AND HeadBottom THEN
        v_faultFound := TRUE;
        v_faultCode := 53;
    ELSIF IndexAlarm OR (IndexLocked AND IndexReleased) THEN
        v_faultFound := TRUE;
        v_faultCode := 54;
    ELSIF (v_oldState = 20 OR v_oldState = 30 OR v_oldState = 40 OR v_oldState = 50 OR v_oldState = 60 OR v_oldState = 65) AND (NOT IndexLocked OR IndexBusy) THEN
        v_faultFound := TRUE;
        v_faultCode := 55;
    ELSIF (v_oldState = 100 OR v_oldState = 110 OR v_oldState = 120 OR v_oldState = 130) AND (NOT HeadTop OR NOT SpindleStopped) THEN
        v_faultFound := TRUE;
        v_faultCode := 56;
    ELSIF (v_oldState = 110 OR v_oldState = 120) AND NOT IndexReleased THEN
        v_faultFound := TRUE;
        v_faultCode := 57;
    ELSIF NOT (v_oldState = 0 OR v_oldState = 10 OR v_oldState = 80 OR v_oldState = 90 OR v_oldState = 999) AND NOT ClampClosed THEN
        v_faultFound := TRUE;
        v_faultCode := 58;
    ELSIF NOT (v_oldState = 0 OR v_oldState = 10 OR v_oldState = 80 OR v_oldState = 90 OR v_oldState = 999) AND NOT WorkpiecePresent THEN
        v_faultFound := TRUE;
        v_faultCode := 59;
    ELSIF (v_oldState = 30 OR v_oldState = 40 OR v_oldState = 50 OR v_oldState = 60) AND NOT SpindleAtSpeed THEN
        v_faultFound := TRUE;
        v_faultCode := 60;
    ELSIF (v_oldState = 30 OR v_oldState = 40 OR v_oldState = 50 OR v_oldState = 60) AND v_oldState <> 30 AND NOT CoolantFlowOK THEN
        v_faultFound := TRUE;
        v_faultCode := 61;
    ELSIF SpindleAtSpeed AND SpindleStopped THEN
        v_faultFound := TRUE;
        v_faultCode := 62;
    END_IF;

    IF v_faultFound THEN
        v_nextState := 999;
        v_error := v_faultCode;
    ELSE
        CASE v_oldState OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND HeadTop AND SpindleStopped AND IndexLocked AND NOT IndexBusy AND IndexPosition = 0 AND NOT IndexAlarm THEN
                    v_nextState := 10;
                    v_holes := 0;
                END_IF;
            10:
                IF ClampClosed THEN
                    v_nextState := 20;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 110;
                END_IF;
            20:
                IF SpindleAtSpeed THEN
                    v_nextState := 30;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 120;
                END_IF;
            30:
                IF CoolantFlowOK THEN
                    v_nextState := 40;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 130;
                END_IF;
            40:
                IF HeadBottom THEN
                    v_nextState := 50;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 140;
                END_IF;
            50:
                IF v_elapsedMs >= 150 THEN
                    v_nextState := 60;
                    v_holes := v_holes + 1;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 150;
                END_IF;
            60:
                IF HeadTop THEN
                    v_nextState := 65;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 160;
                END_IF;
            65:
                IF SpindleStopped AND v_holes >= 2 THEN
                    v_nextState := 80;
                ELSIF SpindleStopped THEN
                    v_nextState := 100;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 165;
                END_IF;
            100:
                IF IndexReleased THEN
                    v_nextState := 110;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 200;
                END_IF;
            110:
                IF IndexBusy THEN
                    v_nextState := 120;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 210;
                END_IF;
            120:
                IF NOT IndexBusy AND IndexPosition = 1 THEN
                    v_nextState := 130;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 220;
                END_IF;
            130:
                IF IndexLocked THEN
                    v_nextState := 20;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 230;
                END_IF;
            80:
                IF ClampOpen THEN
                    v_nextState := 90;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 180;
                END_IF;
            90:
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
    END_IF;
    IF v_nextState = 91 THEN
        v_rejectCount := v_rejectCount + 1;
    END_IF;
END_IF;

v_state := v_nextState;

StateCode := v_state;
Busy := NOT (v_state = 0 OR v_state = 90 OR v_state = 91 OR v_state = 999);
CycleDone := (v_state = 90) OR (v_state = 91);
Fault := v_state = 999;
FaultCode := v_error;
GoodCount := v_goodCount;
RejectCount := v_rejectCount;
ClampCloseCmd := NOT (v_state = 0 OR v_state = 80 OR v_state = 90 OR v_state = 999);
ClampOpenCmd := (v_state = 80) AND HeadTop AND SpindleStopped;
SpindleRun := (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60);
FeedDown := v_state = 40;
FeedUp := v_state = 60;
CoolantRun := (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60);
IndexUnlockCmd := (v_state = 100) OR (v_state = 110) OR (v_state = 120);
IndexLockCmd := v_state = 130;
IndexExecute := v_state = 110;
IndexTarget := 1;
HolesDone := v_holes;

END_FUNCTION_BLOCK