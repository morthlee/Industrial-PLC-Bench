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
    UpClosed : BOOL;
    UpOpen : BOOL;
    DownClosed : BOOL;
    DownOpen : BOOL;
    PocketOccupied : BOOL;
    ExitOccupied : BOOL;
    DownstreamReady : BOOL;
    QueueAvailable : BOOL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    UpCloseCmd : BOOL;
    UpOpenCmd : BOOL;
    DownCloseCmd : BOOL;
    DownOpenCmd : BOOL;
    FeedAccepted : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_startEdge : BOOL := FALSE;
    v_dispensed : BOOL := FALSE;
    v_refilled : BOOL := FALSE;
    v_oldState : DINT := 0;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;

v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

IF v_state = 999 THEN
    IF ResetCmd AND SafetyOK AND AirOK AND UpClosed AND NOT UpOpen AND DownClosed AND NOT DownOpen AND NOT ExitOccupied THEN
        v_dispensed := FALSE;
        v_refilled := FALSE;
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
    ELSIF NOT AirOK THEN
        v_state := 999;
        v_error := 5;
    ELSIF ((UpClosed AND UpOpen) OR (DownClosed AND DownOpen)) THEN
        v_state := 999;
        v_error := 10;
    ELSIF (NOT UpClosed) AND (NOT DownClosed) THEN
        v_state := 999;
        v_error := 11;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND (NOT UpClosed) THEN
        v_state := 999;
        v_error := 12;
    ELSIF ((v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80)) AND (NOT DownClosed) THEN
        v_state := 999;
        v_error := 13;
    ELSIF ((v_state = 20) OR (v_state = 30)) AND (NOT DownstreamReady) THEN
        v_state := 999;
        v_error := 14;
    ELSIF ((v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND (NOT ExitOccupied) THEN
        v_state := 999;
        v_error := 15;
    ELSIF (v_state = 80) AND (NOT UpClosed) THEN
        v_state := 999;
        v_error := 16;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND PocketOccupied AND UpClosed AND DownClosed AND NOT ExitOccupied THEN
                    v_state := 10;
                    v_dispensed := FALSE;
                    v_refilled := FALSE;
                END_IF;
            10:
                IF DownstreamReady AND NOT ExitOccupied AND PocketOccupied THEN
                    v_state := 20;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 110;
                END_IF;
            20:
                IF DownOpen THEN
                    v_state := 30;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            30:
                IF NOT PocketOccupied AND ExitOccupied THEN
                    v_state := 40;
                    v_dispensed := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            40:
                IF DownClosed THEN
                    v_state := 50;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            50:
                IF UpOpen THEN
                    v_state := 60;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            60:
                IF PocketOccupied THEN
                    v_state := 70;
                    v_refilled := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            70:
                IF UpClosed THEN
                    v_state := 80;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 170;
                END_IF;
            80:
                IF NOT ExitOccupied AND v_dispensed AND v_refilled THEN
                    v_state := 90;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 180;
                END_IF;
            90:
                IF CycleAck THEN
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
UpCloseCmd := ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 70) OR (v_state = 80) OR (v_state = 90) OR (v_state = 999));
UpOpenCmd := ((v_state = 50) OR (v_state = 60)) AND DownClosed AND NOT DownOpen;
DownCloseCmd := ((v_state = 0) OR (v_state = 10) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 90) OR (v_state = 999));
DownOpenCmd := ((v_state = 20) OR (v_state = 30)) AND UpClosed AND NOT UpOpen AND DownstreamReady;
FeedAccepted := (v_state = 90);

END_FUNCTION_BLOCK