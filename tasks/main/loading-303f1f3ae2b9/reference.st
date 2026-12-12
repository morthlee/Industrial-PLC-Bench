FUNCTION_BLOCK User_RisingEdge
VAR_INPUT
    signal : BOOL;
END_VAR
VAR_OUTPUT
    q : BOOL;
END_VAR
VAR
    v_prev : BOOL := FALSE;
END_VAR

q := signal AND NOT v_prev;
v_prev := signal;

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
    XPick : BOOL;
    XPlace : BOOL;
    ZTop : BOOL;
    ZBottom : BOOL;
    VacuumOK : BOOL;
    DestinationPermit : BOOL;
    DestinationOccupied : BOOL;
    RecoveredEmpty : BOOL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    MoveToPick : BOOL;
    MoveToPlace : BOOL;
    ZDownCmd : BOOL;
    ZUpCmd : BOOL;
    VacuumOn : BOOL;
    BlowOff : BOOL;
    TransferComplete : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_oldState : DINT := 0;
    v_nextState : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_error : DINT := 0;
    v_holding : BOOL := FALSE;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_startEdge : BOOL := FALSE;
    v_resetGuard : BOOL := FALSE;
    v_faultFound : BOOL := FALSE;
    v_faultCode : DINT := 0;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(signal := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_nextState := v_oldState;
v_elapsedMs := v_elapsedMs + CycleMs;

IF v_oldState = 999 THEN
    v_resetGuard := SafetyOK AND XPick AND ZTop AND RecoveredEmpty AND NOT (XPick AND XPlace) AND NOT (ZTop AND ZBottom);
    IF ResetCmd AND v_resetGuard THEN
        v_nextState := 0;
        v_error := 0;
        v_holding := FALSE;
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
    ELSIF XPick AND XPlace THEN
        v_faultFound := TRUE;
        v_faultCode := 40;
    ELSIF ZTop AND ZBottom THEN
        v_faultFound := TRUE;
        v_faultCode := 41;
    ELSIF (v_oldState = 30 OR v_oldState = 40 OR v_oldState = 50) AND NOT VacuumOK THEN
        v_faultFound := TRUE;
        v_faultCode := 42;
    ELSIF (v_oldState = 40 OR v_oldState = 50) AND (NOT DestinationPermit OR DestinationOccupied) THEN
        v_faultFound := TRUE;
        v_faultCode := 43;
    ELSIF (v_oldState = 40 OR v_oldState = 80) AND NOT ZTop THEN
        v_faultFound := TRUE;
        v_faultCode := 44;
    ELSIF v_oldState = 10 AND NOT WorkpiecePresent THEN
        v_faultFound := TRUE;
        v_faultCode := 45;
    ELSIF ((v_oldState = 50 OR v_oldState = 60) AND NOT XPlace) OR (v_oldState = 60 AND NOT ZBottom) THEN
        v_faultFound := TRUE;
        v_faultCode := 46;
    END_IF;

    IF v_faultFound THEN
        v_nextState := 999;
        v_error := v_faultCode;
    ELSE
        CASE v_oldState OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND XPick AND ZTop AND DestinationPermit AND NOT DestinationOccupied THEN
                    v_nextState := 10;
                END_IF;
            10:
                IF ZBottom THEN
                    v_nextState := 20;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 110;
                END_IF;
            20:
                IF VacuumOK THEN
                    v_nextState := 30;
                    v_holding := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 120;
                END_IF;
            30:
                IF ZTop THEN
                    v_nextState := 40;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 130;
                END_IF;
            40:
                IF XPlace THEN
                    v_nextState := 50;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 140;
                END_IF;
            50:
                IF ZBottom THEN
                    v_nextState := 60;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 150;
                END_IF;
            60:
                IF NOT VacuumOK AND DestinationOccupied THEN
                    v_nextState := 70;
                    v_holding := FALSE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 160;
                END_IF;
            70:
                IF ZTop THEN
                    v_nextState := 80;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 170;
                END_IF;
            80:
                IF XPick THEN
                    v_nextState := 90;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_nextState := 999;
                    v_error := 180;
                END_IF;
            90:
                IF CycleAck THEN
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
Busy := NOT (v_state = 0 OR v_state = 90 OR v_state = 91 OR v_state = 999);
CycleDone := (v_state = 90 OR v_state = 91);
Fault := (v_state = 999);
FaultCode := v_error;
GoodCount := v_goodCount;
RejectCount := v_rejectCount;
MoveToPick := (v_state = 80) AND ZTop;
MoveToPlace := (v_state = 40) AND ZTop;
ZDownCmd := (v_state = 10 OR v_state = 50);
ZUpCmd := (v_state = 30 OR v_state = 70);
VacuumOn := (v_state = 20 OR v_state = 30 OR v_state = 40 OR v_state = 50) OR (v_state = 999 AND v_holding);
BlowOff := (v_state = 60);
TransferComplete := (v_state = 90);

END_FUNCTION_BLOCK