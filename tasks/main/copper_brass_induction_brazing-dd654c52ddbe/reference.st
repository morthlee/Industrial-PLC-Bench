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
        ClampClosed : BOOL;
        ClampOpen : BOOL;
        JointLocated : BOOL;
        FillerPresent : BOOL;
        FluxPresent : BOOL;
        CoilHome : BOOL;
        CoilInPosition : BOOL;
        CoilCoolingFlow : BOOL;
        RFReady : BOOL;
        RFActive : BOOL;
        RFAlarm : BOOL;
        TemperatureValid : BOOL;
        QuenchFlow : BOOL;
        InspectionReady : BOOL;
        InspectionBusy : BOOL;
        InspectionDone : BOOL;
        SurfaceOK : BOOL;
        JointTempC : REAL;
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
        CoilInCmd : BOOL;
        CoilOutCmd : BOOL;
        HeatCmd : BOOL;
        PowerOffCmd : BOOL;
        QuenchCmd : BOOL;
        InspectCmd : BOOL;
        InspectionAck : BOOL;
        QualityOK : BOOL;
        QualityNOK : BOOL;
        TargetTempC : REAL;
    END_VAR
    VAR
        v_state : DINT := 0;
        v_error : DINT := 0;
        v_elapsedMs : DINT := 0;
        v_goodCount : DINT := 0;
        v_rejectCount : DINT := 0;
        v_prepared : BOOL := FALSE;
        v_brazed : BOOL := FALSE;
        v_cooled : BOOL := FALSE;
        v_surfacePassed : BOOL := FALSE;
        v_rejectLatched : BOOL := FALSE;
        v_startEdge : BOOL;
        v_oldState : DINT;
        v_resetGuard : BOOL;
        fb_edge : User_RisingEdge;
    END_VAR

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND AirOK AND RFReady AND NOT RFAlarm AND CoilCoolingFlow AND TemperatureValid AND CoilHome AND NOT CoilInPosition AND NOT RFActive AND NOT QuenchFlow AND ClampOpen AND NOT ClampClosed AND (JointTempC >= 0.0) AND (JointTempC <= 45.0) AND InspectionReady AND NOT InspectionBusy AND NOT InspectionDone) AND (JointTempC = JointTempC) AND (JointTempC <= 3.4028234663852886e38) AND (JointTempC >= -3.4028234663852886e38);
        IF ResetCmd AND v_resetGuard THEN
            v_prepared := FALSE;
            v_brazed := FALSE;
            v_cooled := FALSE;
            v_surfacePassed := FALSE;
            v_rejectLatched := FALSE;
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
        ELSIF NOT (JointTempC = JointTempC) OR NOT (JointTempC <= 3.4028234663852886e38) OR NOT (JointTempC >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT AirOK THEN
            v_state := 999;
            v_error := 5;
        ELSIF ClampClosed AND ClampOpen THEN
            v_state := 999;
            v_error := 6;
        ELSIF CoilHome AND CoilInPosition THEN
            v_state := 999;
            v_error := 7;
        ELSIF RFAlarm OR NOT RFReady OR NOT CoilCoolingFlow THEN
            v_state := 999;
            v_error := 8;
        ELSIF NOT TemperatureValid OR (JointTempC < 0.0) OR (JointTempC > 800.0) THEN
            v_state := 999;
            v_error := 9;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 82) OR (v_state = 84) OR (v_state = 86)) AND NOT ClampClosed THEN
            v_state := 999;
            v_error := 10;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 82) OR (v_state = 84) OR (v_state = 86)) AND (NOT WorkpiecePresent OR NOT JointLocated) THEN
            v_state := 999;
            v_error := 11;
        ELSIF ((v_state = 10) OR (v_state = 20)) AND (NOT FillerPresent OR NOT FluxPresent) THEN
            v_state := 999;
            v_error := 12;
        ELSIF ((v_state = 30) OR (v_state = 40)) AND NOT CoilInPosition THEN
            v_state := 999;
            v_error := 13;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 82) OR (v_state = 84) OR (v_state = 86) OR (v_state = 88) OR (v_state = 90) OR (v_state = 91)) AND RFActive THEN
            v_state := 999;
            v_error := 14;
        ELSIF v_state = 30 AND v_elapsedMs >= 500 AND NOT RFActive THEN
            v_state := 999;
            v_error := 15;
        ELSIF v_state = 40 AND NOT RFActive THEN
            v_state := 999;
            v_error := 16;
        ELSIF v_state = 50 AND v_elapsedMs >= 500 AND RFActive THEN
            v_state := 999;
            v_error := 17;
        ELSIF ((v_state = 70) OR (v_state = 80) OR (v_state = 82) OR (v_state = 84) OR (v_state = 86) OR (v_state = 88)) AND NOT CoilHome THEN
            v_state := 999;
            v_error := 18;
        ELSIF QuenchFlow AND (RFActive OR ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60))) THEN
            v_state := 999;
            v_error := 19;
        ELSIF v_state = 70 AND v_elapsedMs >= 500 AND NOT QuenchFlow THEN
            v_state := 999;
            v_error := 20;
        ELSIF ((v_state = 82) OR (v_state = 84) OR (v_state = 86) OR (v_state = 88)) AND (JointTempC > 45.0 OR QuenchFlow) THEN
            v_state := 999;
            v_error := 21;
        ELSIF v_state = 82 AND InspectionDone THEN
            v_state := 999;
            v_error := 22;
        ELSIF v_state = 84 AND NOT InspectionBusy AND NOT InspectionDone THEN
            v_state := 999;
            v_error := 23;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND JointLocated AND FillerPresent AND FluxPresent AND ClampOpen AND CoilHome AND NOT RFActive AND NOT QuenchFlow AND (JointTempC <= 45.0) AND InspectionReady AND NOT InspectionBusy AND NOT InspectionDone THEN
                        v_state := 10;
                        v_prepared := FALSE;
                        v_brazed := FALSE;
                        v_cooled := FALSE;
                        v_surfacePassed := FALSE;
                        v_rejectLatched := FALSE;
                    END_IF;
                10:
                    IF ClampClosed AND JointLocated AND FillerPresent AND FluxPresent THEN
                        v_state := 20;
                        v_prepared := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF CoilInPosition THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF JointTempC > 750.0 THEN
                        v_state := 50;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 60000 AND (JointTempC >= 720.0) AND RFActive THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 90000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF (JointTempC < 720.0) OR (JointTempC > 750.0) THEN
                        v_state := 50;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 1000 THEN
                        v_state := 50;
                        v_brazed := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                50:
                    IF NOT RFActive THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                60:
                    IF CoilHome AND NOT RFActive THEN
                        v_state := 70;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                70:
                    IF v_elapsedMs >= 1000 AND QuenchFlow AND (JointTempC <= 45.0) THEN
                        v_state := 80;
                        v_cooled := TRUE;
                    ELSIF v_elapsedMs >= 30000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                80:
                    IF v_elapsedMs >= 1000 AND NOT QuenchFlow AND (JointTempC <= 45.0) AND v_rejectLatched THEN
                        v_state := 88;
                    ELSIF v_elapsedMs >= 1000 AND NOT QuenchFlow AND (JointTempC <= 45.0) AND InspectionReady AND NOT InspectionBusy AND NOT InspectionDone THEN
                        v_state := 82;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 180;
                    END_IF;
                82:
                    IF InspectionBusy THEN
                        v_state := 84;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 182;
                    END_IF;
                84:
                    IF InspectionDone AND NOT InspectionBusy AND SurfaceOK THEN
                        v_state := 86;
                        v_surfacePassed := TRUE;
                    ELSIF InspectionDone AND NOT InspectionBusy THEN
                        v_state := 86;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 184;
                    END_IF;
                86:
                    IF InspectionReady AND NOT InspectionBusy AND NOT InspectionDone THEN
                        v_state := 88;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 186;
                    END_IF;
                88:
                    IF ClampOpen AND v_brazed AND v_cooled AND v_surfacePassed AND NOT v_rejectLatched THEN
                        v_state := 90;
                    ELSIF ClampOpen THEN
                        v_state := 91;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 188;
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 82) OR (v_state = 84) OR (v_state = 86));
    ClampOpenCmd := (v_state = 88) AND CoilHome AND NOT RFActive AND NOT QuenchFlow AND (JointTempC <= 45.0);
    CoilInCmd := (v_state = 20) AND ClampClosed AND NOT RFActive;
    CoilOutCmd := (v_state = 60) AND NOT RFActive;
    HeatCmd := ((v_state = 30) OR (v_state = 40));
    PowerOffCmd := NOT ((v_state = 30) OR (v_state = 40));
    QuenchCmd := (v_state = 70) AND CoilHome AND NOT RFActive;
    InspectCmd := (v_state = 82) AND v_cooled AND NOT QuenchFlow AND (JointTempC <= 45.0);
    InspectionAck := (v_state = 86) OR (CycleAck AND ((v_state = 0) OR (v_state = 90) OR (v_state = 91)));
    IF (v_state = 30) OR (v_state = 40) THEN
        TargetTempC := 732.0;
    ELSE
        TargetTempC := 0.0;
    END_IF;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
END_FUNCTION_BLOCK