FUNCTION_BLOCK User_RiseEdge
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
    ClampClosed : BOOL;
    ClampOpen : BOOL;
    ToolHome : BOOL;
    ToolEngaged : BOOL;
    BitsPresent : BOOL;
    AReady : BOOL;
    ABusy : BOOL;
    ADone : BOOL;
    AStopped : BOOL;
    AAlarm : BOOL;
    AJob : DINT;
    ATorqueNm : REAL;
    AAngleDeg : REAL;
    BReady : BOOL;
    BBusy : BOOL;
    BDone : BOOL;
    BStopped : BOOL;
    BAlarm : BOOL;
    BJob : DINT;
    BTorqueNm : REAL;
    BAngleDeg : REAL;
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
    ToolDownCmd : BOOL;
    ToolUpCmd : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    JobRequest : DINT;
    TargetTorqueNm : REAL;
    AExecute : BOOL;
    AAbort : BOOL;
    AAck : BOOL;
    BExecute : BOOL;
    BAbort : BOOL;
    BAck : BOOL;
END_VAR
VAR
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_snugPassed : BOOL;
    v_qualified : BOOL;
    v_rejectLatched : BOOL;
    v_startEdge : BOOL;
    v_oldState : DINT;
    fb_edge : User_RiseEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    IF v_state = 999 THEN
        IF ResetCmd AND (SafetyOK AND AirOK AND ToolHome AND NOT ToolEngaged AND ClampOpen AND NOT ClampClosed AND NOT AAlarm AND NOT BAlarm AND AReady AND BReady AND NOT ABusy AND NOT BBusy AND NOT ADone AND NOT BDone AND AStopped AND BStopped) AND (ATorqueNm = ATorqueNm AND ATorqueNm <= 3.4028234663852886e38 AND ATorqueNm >= -3.4028234663852886e38) AND (AAngleDeg = AAngleDeg AND AAngleDeg <= 3.4028234663852886e38 AND AAngleDeg >= -3.4028234663852886e38) AND (BTorqueNm = BTorqueNm AND BTorqueNm <= 3.4028234663852886e38 AND BTorqueNm >= -3.4028234663852886e38) AND (BAngleDeg = BAngleDeg AND BAngleDeg <= 3.4028234663852886e38 AND BAngleDeg >= -3.4028234663852886e38) THEN
            v_snugPassed := FALSE;
            v_qualified := FALSE;
            v_rejectLatched := FALSE;
            v_error := 0;
            v_state := 0;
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
        ELSIF NOT (ATorqueNm = ATorqueNm AND ATorqueNm <= 3.4028234663852886e38 AND ATorqueNm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (AAngleDeg = AAngleDeg AND AAngleDeg <= 3.4028234663852886e38 AND AAngleDeg >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (BTorqueNm = BTorqueNm AND BTorqueNm <= 3.4028234663852886e38 AND BTorqueNm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT (BAngleDeg = BAngleDeg AND BAngleDeg <= 3.4028234663852886e38 AND BAngleDeg >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 903;
        ELSIF NOT AirOK THEN
            v_state := 999;
            v_error := 5;
        ELSIF ClampClosed AND ClampOpen THEN
            v_state := 999;
            v_error := 6;
        ELSIF ToolHome AND ToolEngaged THEN
            v_state := 999;
            v_error := 7;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 42) OR (v_state = 44) OR (v_state = 46) OR (v_state = 48) OR (v_state = 50) OR (v_state = 60)) AND NOT ClampClosed THEN
            v_state := 999;
            v_error := 8;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 42) OR (v_state = 44) OR (v_state = 46) OR (v_state = 48) OR (v_state = 50) OR (v_state = 60)) AND NOT WorkpiecePresent THEN
            v_state := 999;
            v_error := 9;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 42) OR (v_state = 44) OR (v_state = 46) OR (v_state = 48)) AND NOT BitsPresent THEN
            v_state := 999;
            v_error := 10;
        ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 42) OR (v_state = 44) OR (v_state = 46) OR (v_state = 48)) AND NOT ToolEngaged THEN
            v_state := 999;
            v_error := 11;
        ELSIF AAlarm THEN
            v_state := 999;
            v_error := 31;
        ELSIF ABusy AND AStopped THEN
            v_state := 999;
            v_error := 32;
        ELSIF (ATorqueNm < 0.0) OR (AAngleDeg < 0.0) THEN
            v_state := 999;
            v_error := 33;
        ELSIF ATorqueNm > 15.0 THEN
            v_state := 999;
            v_error := 34;
        ELSIF ((v_state = 30) OR (v_state = 46)) AND ADone THEN
            v_state := 999;
            v_error := 35;
        ELSIF ((v_state = 40) OR (v_state = 48)) AND NOT ABusy AND NOT ADone THEN
            v_state := 999;
            v_error := 36;
        ELSIF ((v_state = 30) OR (v_state = 40)) AND (ABusy OR ADone) AND AJob <> 1 THEN
            v_state := 999;
            v_error := 37;
        ELSIF ((v_state = 46) OR (v_state = 48)) AND (ABusy OR ADone) AND AJob <> 2 THEN
            v_state := 999;
            v_error := 38;
        ELSIF BAlarm THEN
            v_state := 999;
            v_error := 39;
        ELSIF BBusy AND BStopped THEN
            v_state := 999;
            v_error := 40;
        ELSIF (BTorqueNm < 0.0) OR (BAngleDeg < 0.0) THEN
            v_state := 999;
            v_error := 41;
        ELSIF BTorqueNm > 15.0 THEN
            v_state := 999;
            v_error := 42;
        ELSIF ((v_state = 30) OR (v_state = 46)) AND BDone THEN
            v_state := 999;
            v_error := 43;
        ELSIF ((v_state = 40) OR (v_state = 48)) AND NOT BBusy AND NOT BDone THEN
            v_state := 999;
            v_error := 44;
        ELSIF ((v_state = 30) OR (v_state = 40)) AND (BBusy OR BDone) AND BJob <> 1 THEN
            v_state := 999;
            v_error := 45;
        ELSIF ((v_state = 46) OR (v_state = 48)) AND (BBusy OR BDone) AND BJob <> 2 THEN
            v_state := 999;
            v_error := 46;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolHome AND BitsPresent AND AReady AND BReady AND NOT ABusy AND NOT BBusy AND NOT ADone AND NOT BDone AND AStopped AND BStopped THEN
                        v_snugPassed := FALSE;
                        v_qualified := FALSE;
                        v_rejectLatched := FALSE;
                        v_state := 10;
                    END_IF;
                10:
                    IF ClampClosed THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF ToolEngaged AND AReady AND BReady AND NOT ABusy AND NOT BBusy AND NOT ADone AND NOT BDone AND AStopped AND BStopped THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF ABusy AND BBusy THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF ADone AND BDone AND NOT ABusy AND NOT BBusy AND ATorqueNm >= 5.5 AND ATorqueNm <= 6.5 AND AAngleDeg >= 90.0 AND AAngleDeg <= 180.0 AND BTorqueNm >= 5.5 AND BTorqueNm <= 6.5 AND BAngleDeg >= 90.0 AND BAngleDeg <= 180.0 THEN
                        v_snugPassed := TRUE;
                        v_state := 42;
                    ELSIF ADone AND BDone AND NOT ABusy AND NOT BBusy THEN
                        v_rejectLatched := TRUE;
                        v_state := 50;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                42:
                    IF AStopped AND BStopped THEN
                        v_state := 44;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 142;
                    END_IF;
                44:
                    IF AReady AND BReady AND NOT ABusy AND NOT BBusy AND NOT ADone AND NOT BDone AND AStopped AND BStopped THEN
                        v_state := 46;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 144;
                    END_IF;
                46:
                    IF ABusy AND BBusy THEN
                        v_state := 48;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 146;
                    END_IF;
                48:
                    IF ADone AND BDone AND NOT ABusy AND NOT BBusy AND ATorqueNm >= 11.0 AND ATorqueNm <= 13.0 AND AAngleDeg >= 180.0 AND AAngleDeg <= 360.0 AND BTorqueNm >= 11.0 AND BTorqueNm <= 13.0 AND BAngleDeg >= 180.0 AND BAngleDeg <= 360.0 THEN
                        v_qualified := TRUE;
                        v_state := 50;
                    ELSIF ADone AND BDone AND NOT ABusy AND NOT BBusy THEN
                        v_rejectLatched := TRUE;
                        v_state := 50;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 148;
                    END_IF;
                50:
                    IF AStopped AND BStopped THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                60:
                    IF ToolHome THEN
                        v_state := 70;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                70:
                    IF ClampOpen AND v_snugPassed AND v_qualified AND NOT v_rejectLatched THEN
                        v_state := 90;
                    ELSIF ClampOpen THEN
                        v_rejectLatched := TRUE;
                        v_state := 91;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_state := 0;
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 42) OR (v_state = 44) OR (v_state = 46) OR (v_state = 48) OR (v_state = 50) OR (v_state = 60));
    ClampOpenCmd := (v_state = 70) AND ToolHome AND AStopped AND BStopped;
    ToolDownCmd := (v_state = 20);
    ToolUpCmd := (v_state = 60) AND AStopped AND BStopped;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    IF (v_state = 30) OR (v_state = 40) OR (v_state = 42) OR (v_state = 44) THEN
        JobRequest := 1;
    ELSIF (v_state = 46) OR (v_state = 48) OR (v_state = 50) THEN
        JobRequest := 2;
    ELSE
        JobRequest := 0;
    END_IF;
    IF (v_state = 30) OR (v_state = 40) THEN
        TargetTorqueNm := 6.0;
    ELSIF (v_state = 46) OR (v_state = 48) THEN
        TargetTorqueNm := 12.0;
    ELSE
        TargetTorqueNm := 0.0;
    END_IF;
    AExecute := ((v_state = 30) OR (v_state = 46));
    AAbort := (v_state = 999);
    AAck := (AStopped AND BStopped) AND ((v_state = 44) OR (CycleAck AND ((v_state = 0) OR (v_state = 90) OR (v_state = 91))));
    BExecute := ((v_state = 30) OR (v_state = 46));
    BAbort := (v_state = 999);
    BAck := (AStopped AND BStopped) AND ((v_state = 44) OR (CycleAck AND ((v_state = 0) OR (v_state = 90) OR (v_state = 91))));
END_FUNCTION_BLOCK