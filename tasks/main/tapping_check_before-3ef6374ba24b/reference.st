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
    TapReady : BOOL;
    TapBusy : BOOL;
    TapDone : BOOL;
    ToolHome : BOOL;
    TapAlarm : BOOL;
    TorqueNm : REAL;
    TapStopped : BOOL;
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
    TapExecute : BOOL;
    TapAbort : BOOL;
    PitchMmCmd : REAL;
    SpeedRpmCmd : REAL;
    FeedMmMinCmd : REAL;
    TapAck : BOOL;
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
    v_machined : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_preChecked : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    fb_edge : User_RisingEdge;
END_VAR

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    IF v_state = 999 THEN
        IF ResetCmd AND (SafetyOK AND AirOK AND ToolHome AND NOT TapBusy AND NOT TapAlarm AND ClampOpen AND NOT ClampClosed AND NOT TapDone AND TapReady AND TapStopped AND CheckEnabled AND NOT CheckAlarm AND CheckClear AND NOT CheckBusy AND NOT CheckDone) AND (TorqueNm = TorqueNm AND TorqueNm <= 3.4028234663852886e38 AND TorqueNm >= -3.4028234663852886e38) AND (ToolLengthMm = ToolLengthMm AND ToolLengthMm <= 3.4028234663852886e38 AND ToolLengthMm >= -3.4028234663852886e38) THEN
            v_state := 0;
            v_error := 0;
            v_machined := FALSE;
            v_rejectLatched := FALSE;
            v_preChecked := FALSE;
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
        ELSIF NOT (TorqueNm = TorqueNm AND TorqueNm <= 3.4028234663852886e38 AND TorqueNm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (ToolLengthMm = ToolLengthMm AND ToolLengthMm <= 3.4028234663852886e38 AND ToolLengthMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT AirOK THEN
            v_state := 999;
            v_error := 5;
        ELSIF ClampClosed AND ClampOpen THEN
            v_state := 999;
            v_error := 6;
        ELSIF TapAlarm THEN
            v_state := 999;
            v_error := 20;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND NOT ClampClosed THEN
            v_state := 999;
            v_error := 21;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND NOT WorkpiecePresent THEN
            v_state := 999;
            v_error := 22;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND (TorqueNm > 8.0) THEN
            v_state := 999;
            v_error := 23;
        ELSIF (v_state = 20) AND TapDone AND NOT TapBusy THEN
            v_state := 999;
            v_error := 24;
        ELSIF (v_state = 30) AND NOT TapBusy AND NOT TapDone THEN
            v_state := 999;
            v_error := 25;
        ELSIF NOT CheckEnabled OR CheckAlarm THEN
            v_state := 999;
            v_error := 400;
        ELSIF CheckBusy AND CheckDone THEN
            v_state := 999;
            v_error := 401;
        ELSIF (v_state = 201) AND NOT CheckBusy AND NOT CheckDone THEN
            v_state := 999;
            v_error := 402;
        ELSIF CheckBusy AND NOT ((v_state = 200) OR (v_state = 201) OR (v_state = 202)) THEN
            v_state := 999;
            v_error := 403;
        ELSIF CheckDone AND NOT ((v_state = 201) OR (v_state = 202)) THEN
            v_state := 999;
            v_error := 404;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 90) OR (v_state = 91) OR (v_state = 203)) AND (NOT CheckClear OR CheckBusy) THEN
            v_state := 999;
            v_error := 405;
        ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 10) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50)) AND (NOT ToolHome OR NOT TapStopped OR TapBusy) THEN
            v_state := 999;
            v_error := 406;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND NOT ClampClosed THEN
            v_state := 999;
            v_error := 407;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND NOT WorkpiecePresent THEN
            v_state := 999;
            v_error := 408;
        ELSIF ToolLengthMm < 0.0 THEN
            v_state := 999;
            v_error := 409;
        ELSIF TapBusy AND TapDone THEN
            v_state := 999;
            v_error := 410;
        ELSIF TapBusy AND NOT ((v_state = 20) OR (v_state = 30)) THEN
            v_state := 999;
            v_error := 411;
        ELSIF TapDone AND NOT ((v_state = 30) OR (v_state = 40) OR (v_state = 41)) THEN
            v_state := 999;
            v_error := 412;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolHome AND TapReady AND NOT TapBusy AND NOT TapDone AND NOT TapAlarm AND TapStopped AND CheckEnabled AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND NOT CheckAlarm THEN
                        v_state := 10;
                        v_machined := FALSE;
                        v_rejectLatched := FALSE;
                        v_preChecked := FALSE;
                    END_IF;
                10:
                    IF ClampClosed AND WorkpiecePresent THEN
                        v_state := 200;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF TapBusy THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF TapDone AND NOT TapBusy THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF ToolHome AND TapStopped THEN
                        v_state := 41;
                        v_machined := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                50:
                    IF ClampOpen AND v_rejectLatched THEN
                        v_state := 91;
                    ELSIF ClampOpen AND v_machined AND NOT v_rejectLatched THEN
                        v_state := 90;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 150;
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
                    IF CheckDone AND NOT CheckBusy AND ToolLengthMm >= 59.8 AND ToolLengthMm <= 60.2 THEN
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
                        v_state := 50;
                    ELSIF v_preChecked THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 303;
                    END_IF;
                41:
                    IF NOT TapBusy AND NOT TapDone AND TapReady THEN
                        v_state := 42;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 141;
                    END_IF;
                42:
                    IF v_machined THEN
                        v_state := 50;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 142;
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
    Busy := NOT ((v_state = 0) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999));
    CycleDone := (v_state = 90) OR (v_state = 91);
    Fault := (v_state = 999);
    FaultCode := v_error;
    GoodCount := v_goodCount;
    RejectCount := v_rejectCount;
    ClampCloseCmd := (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203);
    ClampOpenCmd := (v_state = 50) AND ToolHome AND TapStopped AND NOT TapBusy AND NOT TapDone AND CheckClear AND NOT CheckBusy AND NOT CheckDone;
    TapExecute := (v_state = 20);
    TapAbort := (v_state = 999);
    PitchMmCmd := 1.0;
    IF (v_state = 20) OR (v_state = 30) OR (v_state = 40) THEN
        SpeedRpmCmd := 300.0;
        FeedMmMinCmd := 300.0;
    ELSE
        SpeedRpmCmd := 0.0;
        FeedMmMinCmd := 0.0;
    END_IF;
    TapAck := (v_state = 41);
    CheckExecute := (v_state = 200) AND ToolHome AND TapStopped AND NOT TapBusy AND NOT TapDone AND ClampClosed AND WorkpiecePresent;
    CheckAck := (v_state = 202);
    CheckAbort := (v_state = 999);
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);

END_FUNCTION_BLOCK