FUNCTION_BLOCK User_RisingEdge
VAR_INPUT
    clk : BOOL;
END_VAR
VAR_OUTPUT
    q : BOOL := FALSE;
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
    TapReady : BOOL;
    TapBusy : BOOL;
    TapDone : BOOL;
    ToolHome : BOOL;
    TapAlarm : BOOL;
    TorqueNm : REAL;
END_VAR
VAR_OUTPUT
    StateCode : DINT := 0;
    Busy : BOOL := FALSE;
    CycleDone : BOOL := FALSE;
    Fault : BOOL := FALSE;
    FaultCode : DINT := 0;
    GoodCount : DINT := 0;
    RejectCount : DINT := 0;
    ClampCloseCmd : BOOL := FALSE;
    ClampOpenCmd : BOOL := FALSE;
    TapExecute : BOOL := FALSE;
    TapAbort : BOOL := FALSE;
    PitchMmCmd : REAL := 1.0;
    SpeedRpmCmd : REAL := 0.0;
    FeedMmMinCmd : REAL := 0.0;
END_VAR
VAR
    v_state : DINT := 0;
    v_oldState : DINT := 0;
    v_nextState : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_error : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_startEdge : BOOL := FALSE;
    v_resetGuard : BOOL := FALSE;
    v_torqueValid : BOOL := FALSE;
    fb_startEdge : User_RisingEdge;
END_VAR

    v_oldState := v_state;
    v_nextState := v_oldState;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_startEdge(clk := StartCmd);
    v_startEdge := fb_startEdge.q;

    v_torqueValid := (TorqueNm = TorqueNm) AND (TorqueNm <= 3.4028234663852886e38) AND (TorqueNm >= -3.4028234663852886e38);
    v_resetGuard := SafetyOK AND AirOK AND ToolHome AND NOT TapBusy AND NOT TapAlarm AND ClampOpen AND NOT ClampClosed AND v_torqueValid;

    IF v_oldState = 999 THEN
        IF ResetCmd AND v_resetGuard THEN
            v_nextState := 0;
            v_error := 0;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_nextState := 999;
            v_error := 1;
        ELSIF StopCmd AND NOT (v_oldState = 0 OR v_oldState = 90 OR v_oldState = 91) THEN
            v_nextState := 999;
            v_error := 2;
        ELSIF NOT AutoMode AND NOT (v_oldState = 0 OR v_oldState = 90 OR v_oldState = 91) THEN
            v_nextState := 999;
            v_error := 3;
        ELSIF CycleMs <= 0 OR CycleMs > 100 THEN
            v_nextState := 999;
            v_error := 4;
        ELSIF NOT v_torqueValid THEN
            v_nextState := 999;
            v_error := 900;
        ELSIF NOT AirOK THEN
            v_nextState := 999;
            v_error := 5;
        ELSIF ClampClosed AND ClampOpen THEN
            v_nextState := 999;
            v_error := 6;
        ELSIF TapAlarm THEN
            v_nextState := 999;
            v_error := 20;
        ELSIF (v_oldState = 20 OR v_oldState = 30 OR v_oldState = 40) AND NOT ClampClosed THEN
            v_nextState := 999;
            v_error := 21;
        ELSIF (v_oldState = 10 OR v_oldState = 20 OR v_oldState = 30 OR v_oldState = 40) AND NOT WorkpiecePresent THEN
            v_nextState := 999;
            v_error := 22;
        ELSIF (v_oldState = 20 OR v_oldState = 30 OR v_oldState = 40) AND TorqueNm > 8.0 THEN
            v_nextState := 999;
            v_error := 23;
        ELSIF v_oldState = 20 AND TapDone AND NOT TapBusy THEN
            v_nextState := 999;
            v_error := 24;
        ELSIF v_oldState = 30 AND NOT TapBusy AND NOT TapDone THEN
            v_nextState := 999;
            v_error := 25;
        ELSE
            CASE v_oldState OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolHome AND TapReady AND NOT TapBusy AND NOT TapDone AND NOT TapAlarm THEN
                        v_nextState := 10;
                    END_IF;
                10:
                    IF ClampClosed THEN
                        v_nextState := 20;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_nextState := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF TapBusy THEN
                        v_nextState := 30;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_nextState := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF TapDone AND NOT TapBusy THEN
                        v_nextState := 40;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_nextState := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF ToolHome THEN
                        v_nextState := 50;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_nextState := 999;
                        v_error := 140;
                    END_IF;
                50:
                    IF ClampOpen THEN
                        v_nextState := 90;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_nextState := 999;
                        v_error := 150;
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
    CycleDone := (v_state = 90 OR v_state = 91);
    Fault := v_state = 999;
    FaultCode := v_error;
    GoodCount := v_goodCount;
    RejectCount := v_rejectCount;
    ClampCloseCmd := (v_state = 10 OR v_state = 20 OR v_state = 30 OR v_state = 40);
    ClampOpenCmd := v_state = 50 AND ToolHome AND NOT TapBusy;
    TapExecute := v_state = 20;
    TapAbort := v_state = 999;
    PitchMmCmd := 1.0;
    IF v_state = 20 OR v_state = 30 OR v_state = 40 THEN
        SpeedRpmCmd := 300.0;
        FeedMmMinCmd := 300.0;
    ELSE
        SpeedRpmCmd := 0.0;
        FeedMmMinCmd := 0.0;
    END_IF;

END_FUNCTION_BLOCK