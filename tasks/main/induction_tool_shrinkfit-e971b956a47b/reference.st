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
    HolderUpper : BOOL;
    HolderLower : BOOL;
    HeaterUp : BOOL;
    HeaterDown : BOOL;
    HeatingActive : BOOL;
    HeaterReady : BOOL;
    HeaterAlarm : BOOL;
    CarrierHome : BOOL;
    CarrierInserted : BOOL;
    ToolInGripper : BOOL;
    ToolSeated : BOOL;
    GripperOpen : BOOL;
    AirOK : BOOL;
    CoolantFlow : BOOL;
    TemperatureC : REAL;
    InsertionMm : REAL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    HeaterDownCmd : BOOL;
    HeaterUpCmd : BOOL;
    HeatCmd : BOOL;
    InsertCmd : BOOL;
    CarrierRetractCmd : BOOL;
    GripperOpenCmd : BOOL;
    AirCoolCmd : BOOL;
    HolderDownCmd : BOOL;
    HolderUpCmd : BOOL;
    CoolantCmd : BOOL;
    AssemblyReady : BOOL;
    AbortCmd : BOOL;
END_VAR
VAR
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_heated : BOOL;
    v_inserted : BOOL;
    v_cooled : BOOL;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    fb_edge : User_RiseEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;
    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND HeaterReady AND NOT HeaterAlarm AND HeaterUp AND NOT HeaterDown AND NOT HeatingActive AND CarrierHome AND NOT CarrierInserted AND HolderUpper AND NOT HolderLower AND (TemperatureC <= 40.0)) AND (TemperatureC = TemperatureC AND TemperatureC <= 3.4028234663852886e38 AND TemperatureC >= -3.4028234663852886e38) AND (InsertionMm = InsertionMm AND InsertionMm <= 3.4028234663852886e38 AND InsertionMm >= -3.4028234663852886e38);
        IF ResetCmd AND v_resetGuard THEN
            v_heated := FALSE;
            v_inserted := FALSE;
            v_cooled := FALSE;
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
        ELSIF NOT (TemperatureC = TemperatureC AND TemperatureC <= 3.4028234663852886e38 AND TemperatureC >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (InsertionMm = InsertionMm AND InsertionMm <= 3.4028234663852886e38 AND InsertionMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF HeaterAlarm OR NOT HeaterReady THEN
            v_state := 999;
            v_error := 5;
        ELSIF HolderUpper AND HolderLower THEN
            v_state := 999;
            v_error := 10;
        ELSIF HeaterUp AND HeaterDown THEN
            v_state := 999;
            v_error := 11;
        ELSIF CarrierHome AND CarrierInserted THEN
            v_state := 999;
            v_error := 12;
        ELSIF (TemperatureC < 0.0) OR (TemperatureC > 350.0) OR (InsertionMm < 0.0) OR (InsertionMm > 31.0) THEN
            v_state := 999;
            v_error := 13;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 100) OR (v_state = 110) OR (v_state = 120)) AND NOT WorkpiecePresent THEN
            v_state := 999;
            v_error := 14;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND NOT HolderUpper THEN
            v_state := 999;
            v_error := 15;
        ELSIF v_state = 20 AND (NOT HeaterDown OR NOT CarrierHome) THEN
            v_state := 999;
            v_error := 16;
        ELSIF ((v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 100) OR (v_state = 110) OR (v_state = 120) OR (v_state = 90)) AND (NOT HeaterUp OR HeatingActive) THEN
            v_state := 999;
            v_error := 17;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 90)) AND HeatingActive THEN
            v_state := 999;
            v_error := 18;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND NOT ToolInGripper THEN
            v_state := 999;
            v_error := 19;
        ELSIF ((v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 100) OR (v_state = 110) OR (v_state = 120) OR (v_state = 90)) AND NOT ToolSeated THEN
            v_state := 999;
            v_error := 20;
        ELSIF ((v_state = 70) OR (v_state = 80) OR (v_state = 100) OR (v_state = 110) OR (v_state = 120)) AND NOT CarrierHome THEN
            v_state := 999;
            v_error := 21;
        ELSIF ((v_state = 70) OR (v_state = 100) OR (v_state = 110)) AND NOT AirOK THEN
            v_state := 999;
            v_error := 22;
        ELSIF ((v_state = 100) OR (v_state = 110)) AND NOT HolderLower THEN
            v_state := 999;
            v_error := 23;
        ELSIF v_state = 100 AND v_elapsedMs >= 500 AND NOT CoolantFlow THEN
            v_state := 999;
            v_error := 24;
        ELSIF ((v_state = 30) OR (v_state = 40)) AND TemperatureC < 250.0 THEN
            v_state := 999;
            v_error := 25;
        ELSIF v_state = 30 AND v_elapsedMs >= 500 AND HeatingActive THEN
            v_state := 999;
            v_error := 26;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND HolderUpper AND HeaterUp AND CarrierHome AND ToolInGripper AND NOT GripperOpen AND TemperatureC <= 40.0 AND NOT HeatingActive THEN
                        v_state := 10;
                        v_heated := FALSE;
                        v_inserted := FALSE;
                        v_cooled := FALSE;
                    END_IF;
                10:
                    IF HeaterDown THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 40000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF v_elapsedMs >= 8000 AND TemperatureC >= 280.0 THEN
                        v_state := 30;
                        v_heated := TRUE;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 120;
                    ELSIF v_elapsedMs >= 40000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF NOT HeatingActive AND HeaterUp THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 40000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF CarrierInserted AND ToolSeated AND InsertionMm >= 29.8 THEN
                        v_state := 50;
                        v_inserted := TRUE;
                    ELSIF v_elapsedMs >= 40000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                50:
                    IF GripperOpen AND NOT ToolInGripper THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 40000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                60:
                    IF CarrierHome THEN
                        v_state := 70;
                    ELSIF v_elapsedMs >= 40000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                70:
                    IF v_elapsedMs >= 2000 THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 40000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                80:
                    IF HolderLower THEN
                        v_state := 100;
                    ELSIF v_elapsedMs >= 40000 THEN
                        v_state := 999;
                        v_error := 180;
                    END_IF;
                100:
                    IF v_elapsedMs >= 30000 AND TemperatureC <= 45.0 AND CoolantFlow THEN
                        v_state := 110;
                        v_cooled := TRUE;
                    ELSIF v_elapsedMs >= 40000 THEN
                        v_state := 999;
                        v_error := 200;
                    END_IF;
                110:
                    IF v_elapsedMs >= 2000 THEN
                        v_state := 120;
                    ELSIF v_elapsedMs >= 40000 THEN
                        v_state := 999;
                        v_error := 210;
                    END_IF;
                120:
                    IF HolderUpper THEN
                        v_state := 90;
                    ELSIF v_elapsedMs >= 40000 THEN
                        v_state := 999;
                        v_error := 220;
                    END_IF;
                90:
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
    HeaterDownCmd := (v_state = 10) AND HolderUpper AND CarrierHome;
    HeaterUpCmd := (v_state = 30) AND NOT HeatingActive;
    HeatCmd := (v_state = 20) AND HeaterDown AND HolderUpper AND CarrierHome;
    InsertCmd := (v_state = 40) AND HeaterUp AND NOT HeatingActive AND HolderUpper AND ToolInGripper;
    GripperOpenCmd := (v_state = 50) AND v_inserted AND ToolSeated;
    CarrierRetractCmd := (v_state = 60) AND GripperOpen AND ToolSeated;
    AirCoolCmd := ((v_state = 70) OR (v_state = 110)) AND CarrierHome AND HeaterUp AND NOT HeatingActive AND AirOK;
    HolderDownCmd := (v_state = 80) AND CarrierHome AND HeaterUp AND NOT HeatingActive;
    CoolantCmd := (v_state = 100) AND HolderLower AND HeaterUp AND CarrierHome AND NOT HeatingActive;
    HolderUpCmd := (v_state = 120) AND v_cooled AND CarrierHome AND HeaterUp AND NOT HeatingActive;
    AssemblyReady := (v_state = 90) AND HolderUpper AND v_cooled AND v_inserted AND ToolSeated AND TemperatureC <= 45.0;
    AbortCmd := (v_state = 999);
END_FUNCTION_BLOCK