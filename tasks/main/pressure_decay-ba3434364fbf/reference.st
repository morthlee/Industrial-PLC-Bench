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
        SealClosed : BOOL;
        SealOpen : BOOL;
        PressureKPa : REAL;
    END_VAR
    VAR_OUTPUT
        StateCode : DINT;
        Busy : BOOL;
        CycleDone : BOOL;
        Fault : BOOL;
        FaultCode : DINT;
        GoodCount : DINT;
        RejectCount : DINT;
        SealCloseCmd : BOOL;
        SealOpenCmd : BOOL;
        FillValve : BOOL;
        DumpValve : BOOL;
        QualityOK : BOOL;
        QualityNOK : BOOL;
        MeasuredDropKPa : REAL;
    END_VAR
    VAR
        v_state : DINT := 0;
        v_oldState : DINT;
        v_elapsedMs : DINT := 0;
        v_goodCount : DINT := 0;
        v_rejectCount : DINT := 0;
        v_error : DINT := 0;
        v_rejectLatched : BOOL := FALSE;
        v_testPassed : BOOL := FALSE;
        v_startPressure : REAL := 0.0;
        v_measuredDrop : REAL := 0.0;
        v_startEdge : BOOL;
        fb_startEdge : User_RisingEdge;
    END_VAR

    v_oldState := v_state;

    fb_startEdge(clk := StartCmd, q => v_startEdge);

    v_elapsedMs := v_elapsedMs + CycleMs;

    IF v_state = 999 THEN
        IF ResetCmd AND (SafetyOK AND AirOK AND SealOpen AND NOT SealClosed AND PressureKPa >= -1.0 AND PressureKPa <= 5.0) AND (PressureKPa = PressureKPa AND PressureKPa <= 3.4028234663852886e38 AND PressureKPa >= -3.4028234663852886e38) THEN
            v_rejectLatched := FALSE;
            v_testPassed := FALSE;
            v_startPressure := 0.0;
            v_measuredDrop := 0.0;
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
        ELSIF CycleMs <= 0 OR CycleMs > 100 THEN
            v_state := 999;
            v_error := 4;
        ELSIF NOT (PressureKPa = PressureKPa AND PressureKPa <= 3.4028234663852886e38 AND PressureKPa >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT AirOK THEN
            v_state := 999;
            v_error := 5;
        ELSIF SealClosed AND SealOpen THEN
            v_state := 999;
            v_error := 6;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND NOT SealClosed THEN
            v_state := 999;
            v_error := 80;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND NOT WorkpiecePresent THEN
            v_state := 999;
            v_error := 81;
        ELSIF PressureKPa < -1.0 OR PressureKPa > 400.0 THEN
            v_state := 999;
            v_error := 82;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND SealOpen AND PressureKPa <= 5.0 THEN
                        v_rejectLatched := FALSE;
                        v_testPassed := FALSE;
                        v_startPressure := 0.0;
                        v_measuredDrop := 0.0;
                        v_state := 10;
                    END_IF;
                10:
                    IF SealClosed THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF PressureKPa >= 300.0 THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF PressureKPa < 280.0 THEN
                        v_rejectLatched := TRUE;
                        v_state := 50;
                    ELSIF v_elapsedMs >= 500 THEN
                        v_startPressure := PressureKPa;
                        v_state := 40;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF PressureKPa > v_startPressure + 5.0 THEN
                        v_state := 999;
                        v_error := 83;
                    ELSIF v_elapsedMs >= 500 AND v_startPressure - PressureKPa <= 10.0 THEN
                        v_testPassed := TRUE;
                        v_measuredDrop := v_startPressure - PressureKPa;
                        v_state := 50;
                    ELSIF v_elapsedMs >= 500 THEN
                        v_rejectLatched := TRUE;
                        v_measuredDrop := v_startPressure - PressureKPa;
                        v_state := 50;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                50:
                    IF PressureKPa <= 5.0 THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                60:
                    IF SealOpen AND v_testPassed AND NOT v_rejectLatched THEN
                        v_state := 90;
                    ELSIF SealOpen THEN
                        v_rejectLatched := TRUE;
                        v_state := 91;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 160;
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
    Fault := v_state = 999;
    FaultCode := v_error;
    GoodCount := v_goodCount;
    RejectCount := v_rejectCount;
    SealCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) OR (v_state = 999 AND PressureKPa > 5.0);
    SealOpenCmd := v_state = 60 AND PressureKPa <= 5.0;
    FillValve := v_state = 20;
    DumpValve := ((v_state = 50) OR (v_state = 60) OR (v_state = 999));
    QualityOK := v_state = 90;
    QualityNOK := v_state = 91;
    MeasuredDropKPa := v_measuredDrop;
END_FUNCTION_BLOCK