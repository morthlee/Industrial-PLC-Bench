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
    GripClosed : BOOL;
    GripOpen : BOOL;
    CarriageHome : BOOL;
    AtCrimp : BOOL;
    AxisStopped : BOOL;
    ComponentsMatched : BOOL;
    DieMatched : BOOL;
    PreparationValid : BOOL;
    InsertionMarkOK : BOOL;
    CrimpReady : BOOL;
    CrimpBusy : BOOL;
    CrimpDone : BOOL;
    CrimpAlarm : BOOL;
    CrimpOpen : BOOL;
    CrimpTargetReached : BOOL;
    GaugeReady : BOOL;
    GaugeBusy : BOOL;
    GaugeDone : BOOL;
    GaugeAlarm : BOOL;
    GaugeClear : BOOL;
    GaugeReferenceValid : BOOL;
    FourReadingsValid : BOOL;
    CrimpRecipe : DINT;
    GaugeRecipe : DINT;
    InsertionDepthMm : REAL;
    CrimpPressureMPa : REAL;
    MeanDiameterMm : REAL;
    OvalityMm : REAL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    GripCloseCmd : BOOL;
    GripOpenCmd : BOOL;
    TransferToCrimp : BOOL;
    ReturnToGauge : BOOL;
    CrimpExecute : BOOL;
    CrimpAck : BOOL;
    GaugeExecute : BOOL;
    GaugeAck : BOOL;
    AbortCmd : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    CrimpRequest : DINT;
    GaugeRequest : DINT;
END_VAR
VAR
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_insertionQualified : BOOL;
    v_crimpCompleted : BOOL;
    v_crimpQualified : BOOL;
    v_dimensionQualified : BOOL;
    v_rejectLatched : BOOL;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_resetGuard := (SafetyOK AND AirOK AND NOT CrimpAlarm AND NOT GaugeAlarm AND GaugeReferenceValid AND GripOpen AND NOT GripClosed AND ComponentsMatched AND DieMatched AND PreparationValid AND CarriageHome AND NOT AtCrimp AND AxisStopped AND CrimpReady AND NOT CrimpBusy AND NOT CrimpDone AND CrimpOpen AND (CrimpPressureMPa <= 0.1) AND GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone) AND (InsertionDepthMm = InsertionDepthMm AND InsertionDepthMm <= 3.4028234663852886e38 AND InsertionDepthMm >= -3.4028234663852886e38) AND (CrimpPressureMPa = CrimpPressureMPa AND CrimpPressureMPa <= 3.4028234663852886e38 AND CrimpPressureMPa >= -3.4028234663852886e38) AND (MeanDiameterMm = MeanDiameterMm AND MeanDiameterMm <= 3.4028234663852886e38 AND MeanDiameterMm >= -3.4028234663852886e38) AND (OvalityMm = OvalityMm AND OvalityMm <= 3.4028234663852886e38 AND OvalityMm >= -3.4028234663852886e38);

    IF v_state = 999 THEN
        IF ResetCmd AND v_resetGuard THEN
            v_insertionQualified := FALSE;
            v_crimpCompleted := FALSE;
            v_crimpQualified := FALSE;
            v_dimensionQualified := FALSE;
            v_rejectLatched := FALSE;
            v_error := 0;
            v_state := 0;
            v_elapsedMs := 0;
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
        ELSIF NOT (InsertionDepthMm = InsertionDepthMm AND InsertionDepthMm <= 3.4028234663852886e38 AND InsertionDepthMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (CrimpPressureMPa = CrimpPressureMPa AND CrimpPressureMPa <= 3.4028234663852886e38 AND CrimpPressureMPa >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (MeanDiameterMm = MeanDiameterMm AND MeanDiameterMm <= 3.4028234663852886e38 AND MeanDiameterMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT (OvalityMm = OvalityMm AND OvalityMm <= 3.4028234663852886e38 AND OvalityMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 903;
        ELSIF (NOT AirOK) OR CrimpAlarm OR GaugeAlarm OR NOT GaugeReferenceValid THEN
            v_state := 999;
            v_error := 5;
        ELSIF GripClosed AND GripOpen THEN
            v_state := 999;
            v_error := 6;
        ELSIF CarriageHome AND AtCrimp THEN
            v_state := 999;
            v_error := 7;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 40) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52)) AND NOT WorkpiecePresent THEN
            v_state := 999;
            v_error := 8;
        ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 40) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52)) AND NOT GripClosed THEN
            v_state := 999;
            v_error := 9;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 40) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52)) AND NOT (ComponentsMatched AND DieMatched AND PreparationValid) THEN
            v_state := 999;
            v_error := 10;
        ELSIF CrimpBusy AND CrimpDone THEN
            v_state := 999;
            v_error := 11;
        ELSIF CrimpBusy AND ((v_state <> 30) AND (v_state <> 31)) THEN
            v_state := 999;
            v_error := 12;
        ELSIF CrimpDone AND ((v_state <> 31) AND (v_state <> 32)) THEN
            v_state := 999;
            v_error := 13;
        ELSIF (v_state = 31) AND NOT CrimpBusy AND NOT CrimpDone THEN
            v_state := 999;
            v_error := 14;
        ELSIF ((v_state = 31) OR (v_state = 32)) AND CrimpDone AND (CrimpRecipe <> 7) THEN
            v_state := 999;
            v_error := 15;
        ELSIF ((v_state = 30) OR (v_state = 31) OR (v_state = 32)) AND NOT (AtCrimp AND NOT CarriageHome AND AxisStopped AND GripClosed AND WorkpiecePresent) THEN
            v_state := 999;
            v_error := 16;
        ELSIF ((v_state <> 30) AND (v_state <> 31) AND (v_state <> 32) AND (v_state <> 999)) AND NOT (CrimpReady AND NOT CrimpBusy AND NOT CrimpDone AND CrimpOpen AND (CrimpPressureMPa <= 0.1)) THEN
            v_state := 999;
            v_error := 17;
        ELSIF GaugeBusy AND GaugeDone THEN
            v_state := 999;
            v_error := 18;
        ELSIF GaugeBusy AND ((v_state <> 50) AND (v_state <> 51) AND (v_state <> 52)) THEN
            v_state := 999;
            v_error := 19;
        ELSIF GaugeDone AND ((v_state <> 51) AND (v_state <> 52)) THEN
            v_state := 999;
            v_error := 20;
        ELSIF (v_state = 51) AND NOT GaugeBusy AND NOT GaugeDone THEN
            v_state := 999;
            v_error := 21;
        ELSIF ((v_state = 51) OR (v_state = 52)) AND GaugeDone AND (GaugeRecipe <> 7) THEN
            v_state := 999;
            v_error := 22;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND NOT (CarriageHome AND NOT AtCrimp AND AxisStopped) THEN
            v_state := 999;
            v_error := 23;
        ELSIF ((v_state <> 50) AND (v_state <> 51) AND (v_state <> 52) AND (v_state <> 999)) AND NOT (GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone) THEN
            v_state := 999;
            v_error := 24;
        ELSIF (InsertionDepthMm < 0.0) OR (MeanDiameterMm < 0.0) OR (OvalityMm < 0.0) THEN
            v_state := 999;
            v_error := 25;
        ELSIF (CrimpPressureMPa < 0.0) OR (CrimpPressureMPa > 30.0) THEN
            v_state := 999;
            v_error := 26;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND GripOpen AND ComponentsMatched AND DieMatched AND PreparationValid AND CarriageHome AND NOT AtCrimp AND AxisStopped AND CrimpReady AND NOT CrimpBusy AND NOT CrimpDone AND CrimpOpen AND (CrimpPressureMPa <= 0.1) AND GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone THEN
                        v_state := 10;
                        v_insertionQualified := FALSE;
                        v_crimpCompleted := FALSE;
                        v_crimpQualified := FALSE;
                        v_dimensionQualified := FALSE;
                        v_rejectLatched := FALSE;
                    END_IF;
                10:
                    IF GripClosed THEN
                        v_state := 15;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                15:
                    IF InsertionMarkOK AND (InsertionDepthMm >= 34.5) AND (InsertionDepthMm <= 35.5) THEN
                        v_state := 20;
                        v_insertionQualified := TRUE;
                    ELSIF TRUE THEN
                        v_state := 80;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 115;
                    END_IF;
                20:
                    IF AtCrimp AND AxisStopped THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF CrimpBusy THEN
                        v_state := 31;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                31:
                    IF CrimpDone AND NOT CrimpBusy AND CrimpOpen AND (CrimpPressureMPa <= 0.1) AND CrimpTargetReached THEN
                        v_state := 32;
                        v_crimpCompleted := TRUE;
                        v_crimpQualified := TRUE;
                    ELSIF CrimpDone AND NOT CrimpBusy AND CrimpOpen AND (CrimpPressureMPa <= 0.1) THEN
                        v_state := 32;
                        v_crimpCompleted := TRUE;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 131;
                    END_IF;
                32:
                    IF CrimpReady AND NOT CrimpBusy AND NOT CrimpDone AND CrimpOpen AND (CrimpPressureMPa <= 0.1) THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 132;
                    END_IF;
                40:
                    IF CarriageHome AND NOT AtCrimp AND AxisStopped AND v_rejectLatched THEN
                        v_state := 80;
                    ELSIF CarriageHome AND NOT AtCrimp AND AxisStopped AND v_crimpQualified THEN
                        v_state := 50;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                50:
                    IF GaugeBusy THEN
                        v_state := 51;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                51:
                    IF GaugeDone AND NOT GaugeBusy AND FourReadingsValid AND (MeanDiameterMm >= 23.3) AND (MeanDiameterMm <= 23.5) AND (OvalityMm >= 0.0) AND (OvalityMm <= 0.2) AND InsertionMarkOK THEN
                        v_state := 52;
                        v_dimensionQualified := TRUE;
                    ELSIF GaugeDone AND NOT GaugeBusy THEN
                        v_state := 52;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 151;
                    END_IF;
                52:
                    IF GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 152;
                    END_IF;
                80:
                    IF GripOpen AND v_rejectLatched THEN
                        v_state := 91;
                    ELSIF GripOpen AND v_insertionQualified AND v_crimpCompleted AND v_crimpQualified AND v_dimensionQualified AND NOT v_rejectLatched THEN
                        v_state := 90;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 180;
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
    GripCloseCmd := ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 40) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52));
    GripOpenCmd := (v_state = 80) AND CarriageHome AND NOT AtCrimp AND AxisStopped AND CrimpReady AND NOT CrimpBusy AND NOT CrimpDone AND CrimpOpen AND (CrimpPressureMPa <= 0.1) AND GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone;
    TransferToCrimp := (v_state = 20) AND GripClosed AND WorkpiecePresent AND v_insertionQualified AND CrimpReady AND NOT CrimpBusy AND NOT CrimpDone AND CrimpOpen AND (CrimpPressureMPa <= 0.1) AND GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone;
    ReturnToGauge := (v_state = 40) AND GripClosed AND WorkpiecePresent AND v_crimpCompleted AND CrimpReady AND NOT CrimpBusy AND NOT CrimpDone AND CrimpOpen AND (CrimpPressureMPa <= 0.1) AND GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone;
    CrimpExecute := (v_state = 30) AND v_insertionQualified AND AtCrimp AND NOT CarriageHome AND AxisStopped AND GripClosed AND WorkpiecePresent AND ComponentsMatched AND DieMatched AND PreparationValid AND GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone;
    CrimpAck := (v_state = 32);
    GaugeExecute := (v_state = 50) AND v_crimpQualified AND CarriageHome AND NOT AtCrimp AND AxisStopped AND GripClosed AND WorkpiecePresent AND CrimpReady AND NOT CrimpBusy AND NOT CrimpDone AND CrimpOpen AND (CrimpPressureMPa <= 0.1);
    GaugeAck := (v_state = 52);
    AbortCmd := (v_state = 999);
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    CrimpRequest := 7;
    GaugeRequest := 7;
END_FUNCTION_BLOCK