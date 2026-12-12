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
    SpindleStopped : BOOL;
    ToolClear : BOOL;
    ChuckClosed : BOOL;
    ChuckOpen : BOOL;
    ClampPressureOK : BOOL;
    BarSupported : BOOL;
    PusherHome : BOOL;
    PusherContact : BOOL;
    FeedReady : BOOL;
    FeedBusy : BOOL;
    FeedDone : BOOL;
    FeedAlarm : BOOL;
    RemainingLengthMm : REAL;
    FeedTravelMm : REAL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    ContactBarCmd : BOOL;
    HoldBarCmd : BOOL;
    OpenChuckCmd : BOOL;
    CloseChuckCmd : BOOL;
    FeedExecute : BOOL;
    FeedAbort : BOOL;
    FeedAck : BOOL;
    RetractPusherCmd : BOOL;
    ReadyForMachining : BOOL;
    RemnantChangeRequired : BOOL;
    FeedDistanceMm : REAL;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_advanced : BOOL := FALSE;
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    v_resetGuard : BOOL := FALSE;
    v_faultTriggered : BOOL := FALSE;
    v_faultCode : DINT := 0;
    v_recoveryTriggered : BOOL := FALSE;
    v_transitionTriggered : BOOL := FALSE;
    v_newState : DINT := 0;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_elapsedMs := v_elapsedMs + CycleMs;

v_faultTriggered := FALSE;
v_recoveryTriggered := FALSE;
v_transitionTriggered := FALSE;
v_newState := v_state;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND NOT FeedAlarm AND SpindleStopped AND ToolClear AND ChuckClosed AND NOT ChuckOpen AND ClampPressureOK AND PusherHome AND NOT PusherContact AND NOT FeedBusy) AND (RemainingLengthMm = RemainingLengthMm AND RemainingLengthMm <= 3.4028234663852886e38 AND RemainingLengthMm >= -3.4028234663852886e38) AND (FeedTravelMm = FeedTravelMm AND FeedTravelMm <= 3.4028234663852886e38 AND FeedTravelMm >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_advanced := FALSE;
        v_error := 0;
        v_newState := 0;
        v_recoveryTriggered := TRUE;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_faultCode := 1;
        v_faultTriggered := TRUE;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faultCode := 2;
        v_faultTriggered := TRUE;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faultCode := 3;
        v_faultTriggered := TRUE;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_faultCode := 4;
        v_faultTriggered := TRUE;
    ELSIF NOT (RemainingLengthMm = RemainingLengthMm AND RemainingLengthMm <= 3.4028234663852886e38 AND RemainingLengthMm >= -3.4028234663852886e38) THEN
        v_faultCode := 900;
        v_faultTriggered := TRUE;
    ELSIF NOT (FeedTravelMm = FeedTravelMm AND FeedTravelMm <= 3.4028234663852886e38 AND FeedTravelMm >= -3.4028234663852886e38) THEN
        v_faultCode := 901;
        v_faultTriggered := TRUE;
    ELSIF FeedAlarm THEN
        v_faultCode := 5;
        v_faultTriggered := TRUE;
    ELSIF ChuckClosed AND ChuckOpen THEN
        v_faultCode := 10;
        v_faultTriggered := TRUE;
    ELSIF PusherHome AND PusherContact THEN
        v_faultCode := 11;
        v_faultTriggered := TRUE;
    ELSIF (RemainingLengthMm < 0.0) OR (RemainingLengthMm > 3000.0) OR (FeedTravelMm < 0.0) OR (FeedTravelMm > 40.2) THEN
        v_faultCode := 12;
        v_faultTriggered := TRUE;
    ELSIF ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999)) AND (NOT SpindleStopped OR NOT ToolClear) THEN
        v_faultCode := 13;
        v_faultTriggered := TRUE;
    ELSIF ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999)) AND NOT WorkpiecePresent THEN
        v_faultCode := 14;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND NOT BarSupported THEN
        v_faultCode := 15;
        v_faultTriggered := TRUE;
    ELSIF v_state = 10 AND (NOT ChuckClosed OR NOT ClampPressureOK) THEN
        v_faultCode := 16;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND NOT PusherContact THEN
        v_faultCode := 17;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 30) OR (v_state = 40)) AND NOT ChuckOpen THEN
        v_faultCode := 18;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 60) OR (v_state = 90)) AND (NOT ChuckClosed OR NOT ClampPressureOK) THEN
        v_faultCode := 19;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 20) OR (v_state = 30)) AND FeedDone AND NOT FeedBusy THEN
        v_faultCode := 20;
        v_faultTriggered := TRUE;
    ELSIF v_state = 40 AND NOT FeedBusy AND NOT FeedDone THEN
        v_faultCode := 21;
        v_faultTriggered := TRUE;
    ELSIF ((v_state <> 30) AND (v_state <> 40) AND (v_state <> 999)) AND FeedBusy THEN
        v_faultCode := 22;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 50) OR (v_state = 60) OR (v_state = 90)) AND RemainingLengthMm < 25.0 THEN
        v_faultCode := 23;
        v_faultTriggered := TRUE;
    END_IF;

    IF v_faultTriggered THEN
        v_error := v_faultCode;
        v_newState := 999;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND SpindleStopped AND ToolClear AND ChuckClosed AND ClampPressureOK AND BarSupported AND PusherHome AND FeedReady AND NOT FeedBusy AND NOT FeedDone AND RemainingLengthMm >= 65.0 THEN
                    v_advanced := FALSE;
                    v_newState := 10;
                    v_transitionTriggered := TRUE;
                ELSIF AutoMode AND v_startEdge AND WorkpiecePresent AND SpindleStopped AND ToolClear AND ChuckClosed AND ClampPressureOK AND BarSupported AND PusherHome AND FeedReady AND NOT FeedBusy AND NOT FeedDone AND RemainingLengthMm < 65.0 THEN
                    v_advanced := FALSE;
                    v_newState := 91;
                    v_transitionTriggered := TRUE;
                END_IF;
            10:
                IF PusherContact THEN
                    v_newState := 20;
                    v_transitionTriggered := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 110;
                    v_newState := 999;
                    v_transitionTriggered := TRUE;
                END_IF;
            20:
                IF ChuckOpen THEN
                    v_newState := 30;
                    v_transitionTriggered := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 120;
                    v_newState := 999;
                    v_transitionTriggered := TRUE;
                END_IF;
            30:
                IF FeedBusy THEN
                    v_newState := 40;
                    v_transitionTriggered := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 130;
                    v_newState := 999;
                    v_transitionTriggered := TRUE;
                END_IF;
            40:
                IF FeedDone AND NOT FeedBusy AND FeedTravelMm >= 39.8 AND RemainingLengthMm >= 25.0 THEN
                    v_advanced := TRUE;
                    v_newState := 50;
                    v_transitionTriggered := TRUE;
                ELSIF FeedDone AND NOT FeedBusy THEN
                    v_error := 24;
                    v_newState := 999;
                    v_transitionTriggered := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 140;
                    v_newState := 999;
                    v_transitionTriggered := TRUE;
                END_IF;
            50:
                IF ChuckClosed AND ClampPressureOK THEN
                    v_newState := 60;
                    v_transitionTriggered := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 150;
                    v_newState := 999;
                    v_transitionTriggered := TRUE;
                END_IF;
            60:
                IF PusherHome AND v_advanced THEN
                    v_newState := 90;
                    v_transitionTriggered := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 160;
                    v_newState := 999;
                    v_transitionTriggered := TRUE;
                END_IF;
            90:
                IF CycleAck THEN
                    v_newState := 0;
                    v_transitionTriggered := TRUE;
                END_IF;
            91:
                IF CycleAck THEN
                    v_newState := 0;
                    v_transitionTriggered := TRUE;
                END_IF;
        END_CASE;
    END_IF;
END_IF;

IF v_newState <> v_oldState THEN
    v_elapsedMs := 0;
    IF v_newState = 90 THEN
        v_goodCount := v_goodCount + 1;
    END_IF;
    IF v_newState = 91 THEN
        v_rejectCount := v_rejectCount + 1;
    END_IF;
END_IF;

v_state := v_newState;

StateCode := v_state;
Busy := ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999));
CycleDone := ((v_state = 90) OR (v_state = 91));
Fault := (v_state = 999);
FaultCode := v_error;
GoodCount := v_goodCount;
RejectCount := v_rejectCount;
ContactBarCmd := (v_state = 10) AND ChuckClosed AND ClampPressureOK AND SpindleStopped;
HoldBarCmd := ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50));
OpenChuckCmd := ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND PusherContact AND BarSupported AND SpindleStopped;
CloseChuckCmd := (v_state = 50) AND NOT FeedBusy;
FeedExecute := (v_state = 30) AND ChuckOpen AND NOT ChuckClosed AND PusherContact AND BarSupported AND SpindleStopped;
FeedAbort := (v_state = 999);
FeedAck := CycleAck AND ((v_state = 0) OR (v_state = 90) OR (v_state = 91));
RetractPusherCmd := (v_state = 60) AND ChuckClosed AND ClampPressureOK AND NOT FeedBusy;
ReadyForMachining := (v_state = 90) AND ChuckClosed AND NOT ChuckOpen AND ClampPressureOK AND PusherHome AND NOT FeedBusy AND RemainingLengthMm >= 25.0;
RemnantChangeRequired := (v_state = 91);
FeedDistanceMm := 40.0;

END_FUNCTION_BLOCK