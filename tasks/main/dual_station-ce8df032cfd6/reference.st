FUNCTION_BLOCK User_RisingEdge
VAR_INPUT
    v_signal : BOOL;
END_VAR
VAR_OUTPUT
    v_edge : BOOL;
END_VAR
VAR
    v_prev : BOOL := FALSE;
END_VAR

v_edge := v_signal AND NOT v_prev;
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
    TableHome : BOOL;
    TableOther : BOOL;
    TableLocked : BOOL;
    TableReleased : BOOL;
    TableBusy : BOOL;
    TableAlarm : BOOL;
    LoaderHome : BOOL;
    ToolHome : BOOL;
    UnitsReady : BOOL;
    LoadBusy : BOOL;
    LoadDone : BOOL;
    MachineBusy : BOOL;
    MachineDone : BOOL;
    LoadAlarm : BOOL;
    MachineAlarm : BOOL;
    ProcessPartPresent : BOOL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    LoadExecute : BOOL;
    MachineExecute : BOOL;
    UnitsAbort : BOOL;
    UnitsAck : BOOL;
    TableUnlockCmd : BOOL;
    TableLockCmd : BOOL;
    TableExecute : BOOL;
    LoadCompleted : BOOL;
    MachineCompleted : BOOL;
    TableTargetSlot : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_oldState : DINT := 0;
    v_nextState : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_error : DINT := 0;
    v_startEdge : BOOL;
    v_loadStarted : BOOL := FALSE;
    v_machineStarted : BOOL := FALSE;
    v_loadFinished : BOOL := FALSE;
    v_machineFinished : BOOL := FALSE;
    v_targetOther : BOOL := FALSE;
    v_resetGuard : BOOL;
    v_faultFound : BOOL;
    v_transitionFound : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
v_nextState := v_oldState;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(v_signal := StartCmd, v_edge => v_startEdge);

v_resetGuard := SafetyOK AND LoaderHome AND ToolHome AND TableLocked AND NOT TableReleased AND NOT TableBusy AND NOT TableAlarm AND NOT LoadAlarm AND NOT MachineAlarm AND NOT LoadBusy AND NOT MachineBusy AND NOT (TableHome AND TableOther);

IF v_oldState = 999 THEN
    IF ResetCmd AND v_resetGuard THEN
        v_error := 0;
        v_loadStarted := FALSE;
        v_machineStarted := FALSE;
        v_loadFinished := FALSE;
        v_machineFinished := FALSE;
        v_targetOther := FALSE;
        v_nextState := 0;
    END_IF;
ELSE
    v_faultFound := FALSE;
    IF NOT SafetyOK THEN
        v_error := 1;
        v_nextState := 999;
        v_faultFound := TRUE;
    ELSIF StopCmd AND NOT ((v_oldState = 0) OR (v_oldState = 90) OR (v_oldState = 91)) THEN
        v_error := 2;
        v_nextState := 999;
        v_faultFound := TRUE;
    ELSIF NOT AutoMode AND NOT ((v_oldState = 0) OR (v_oldState = 90) OR (v_oldState = 91)) THEN
        v_error := 3;
        v_nextState := 999;
        v_faultFound := TRUE;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_error := 4;
        v_nextState := 999;
        v_faultFound := TRUE;
    ELSIF TableAlarm OR LoadAlarm OR MachineAlarm THEN
        v_error := 80;
        v_nextState := 999;
        v_faultFound := TRUE;
    ELSIF (TableHome AND TableOther) OR (TableLocked AND TableReleased) THEN
        v_error := 81;
        v_nextState := 999;
        v_faultFound := TRUE;
    ELSIF ((v_oldState = 20) OR (v_oldState = 30)) AND (NOT TableLocked OR TableBusy) THEN
        v_error := 82;
        v_nextState := 999;
        v_faultFound := TRUE;
    ELSIF ((v_oldState = 40) OR (v_oldState = 50) OR (v_oldState = 60) OR (v_oldState = 70)) AND (NOT LoaderHome OR NOT ToolHome OR LoadBusy OR MachineBusy) THEN
        v_error := 83;
        v_nextState := 999;
        v_faultFound := TRUE;
    ELSIF (v_oldState = 20) AND LoadDone AND NOT v_loadStarted AND NOT LoadBusy THEN
        v_error := 84;
        v_nextState := 999;
        v_faultFound := TRUE;
    ELSIF (v_oldState = 20) AND MachineDone AND NOT v_machineStarted AND NOT MachineBusy THEN
        v_error := 85;
        v_nextState := 999;
        v_faultFound := TRUE;
    ELSIF (v_oldState = 20) AND v_loadStarted AND NOT v_loadFinished AND NOT LoadBusy AND NOT LoadDone THEN
        v_error := 86;
        v_nextState := 999;
        v_faultFound := TRUE;
    ELSIF (v_oldState = 20) AND v_machineStarted AND NOT v_machineFinished AND NOT MachineBusy AND NOT MachineDone THEN
        v_error := 87;
        v_nextState := 999;
        v_faultFound := TRUE;
    ELSIF ((v_oldState = 50) OR (v_oldState = 60)) AND NOT TableReleased THEN
        v_error := 88;
        v_nextState := 999;
        v_faultFound := TRUE;
    END_IF;

    IF NOT v_faultFound THEN
        v_transitionFound := FALSE;
        CASE v_oldState OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ProcessPartPresent AND UnitsReady AND LoaderHome AND ToolHome AND TableLocked AND NOT TableBusy AND (TableHome OR TableOther) AND NOT LoadBusy AND NOT MachineBusy AND NOT LoadDone AND NOT MachineDone THEN
                    v_loadStarted := FALSE;
                    v_machineStarted := FALSE;
                    v_loadFinished := FALSE;
                    v_machineFinished := FALSE;
                    v_targetOther := TableHome;
                    v_nextState := 20;
                    v_transitionFound := TRUE;
                END_IF;
            20:
                IF v_loadFinished AND v_machineFinished THEN
                    v_nextState := 30;
                    v_transitionFound := TRUE;
                ELSIF LoadBusy AND NOT v_loadStarted THEN
                    v_loadStarted := TRUE;
                    v_nextState := 20;
                    v_transitionFound := TRUE;
                ELSIF MachineBusy AND NOT v_machineStarted THEN
                    v_machineStarted := TRUE;
                    v_nextState := 20;
                    v_transitionFound := TRUE;
                ELSIF v_loadStarted AND LoadDone AND NOT LoadBusy AND NOT v_loadFinished THEN
                    v_loadFinished := TRUE;
                    v_nextState := 20;
                    v_transitionFound := TRUE;
                ELSIF v_machineStarted AND MachineDone AND NOT MachineBusy AND NOT v_machineFinished THEN
                    v_machineFinished := TRUE;
                    v_nextState := 20;
                    v_transitionFound := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 120;
                    v_nextState := 999;
                    v_transitionFound := TRUE;
                END_IF;
            30:
                IF LoaderHome AND ToolHome AND NOT LoadBusy AND NOT MachineBusy THEN
                    v_nextState := 40;
                    v_transitionFound := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 130;
                    v_nextState := 999;
                    v_transitionFound := TRUE;
                END_IF;
            40:
                IF TableReleased THEN
                    v_nextState := 50;
                    v_transitionFound := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 140;
                    v_nextState := 999;
                    v_transitionFound := TRUE;
                END_IF;
            50:
                IF TableBusy THEN
                    v_nextState := 60;
                    v_transitionFound := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 150;
                    v_nextState := 999;
                    v_transitionFound := TRUE;
                END_IF;
            60:
                IF NOT TableBusy AND ((v_targetOther AND TableOther) OR (NOT v_targetOther AND TableHome)) THEN
                    v_nextState := 70;
                    v_transitionFound := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 160;
                    v_nextState := 999;
                    v_transitionFound := TRUE;
                END_IF;
            70:
                IF TableLocked THEN
                    v_nextState := 90;
                    v_transitionFound := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 170;
                    v_nextState := 999;
                    v_transitionFound := TRUE;
                END_IF;
            90:
                IF CycleAck THEN
                    v_nextState := 0;
                    v_transitionFound := TRUE;
                END_IF;
        END_CASE;
    END_IF;
END_IF;

IF v_nextState <> v_oldState THEN
    v_elapsedMs := 0;
    IF v_nextState = 90 THEN
        GoodCount := GoodCount + 1;
    END_IF;
    IF v_nextState = 91 THEN
        RejectCount := RejectCount + 1;
    END_IF;
END_IF;

v_state := v_nextState;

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
LoadExecute := (v_state = 20) AND NOT v_loadStarted;
MachineExecute := (v_state = 20) AND NOT v_machineStarted;
IF v_state = 999 THEN
    UnitsAbort := TRUE;
ELSE
    UnitsAbort := FALSE;
END_IF;
UnitsAck := CycleAck AND ((v_state = 0) OR (v_state = 90));
IF (v_state = 40) OR (v_state = 50) OR (v_state = 60) THEN
    TableUnlockCmd := TRUE;
ELSE
    TableUnlockCmd := FALSE;
END_IF;
IF v_state = 70 THEN
    TableLockCmd := TRUE;
ELSE
    TableLockCmd := FALSE;
END_IF;
IF v_state = 50 THEN
    TableExecute := TRUE;
ELSE
    TableExecute := FALSE;
END_IF;
LoadCompleted := v_loadFinished;
MachineCompleted := v_machineFinished;
IF v_targetOther THEN
    TableTargetSlot := 1;
ELSE
    TableTargetSlot := 0;
END_IF;

END_FUNCTION_BLOCK