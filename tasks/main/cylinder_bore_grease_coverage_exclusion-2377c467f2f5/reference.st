FUNCTION_BLOCK User_RiseEdge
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
    AdapterHome : BOOL;
    AdapterIn : BOOL;
    AxisStopped : BOOL;
    BoreClean : BOOL;
    GreaseMatched : BOOL;
    AdapterQualified : BOOL;
    SupplyReady : BOOL;
    MeterReady : BOOL;
    MeterBusy : BOOL;
    MeterDone : BOOL;
    MeterAlarm : BOOL;
    ValveClosed : BOOL;
    FlowValid : BOOL;
    DispenseAlarm : BOOL;
    MeterRecipe : DINT;
    ShotVolumeMl : REAL;
    FlowMlS : REAL;
    TipPressureMPa : REAL;
    InspectReady : BOOL;
    InspectBusy : BOOL;
    InspectDone : BOOL;
    InspectAlarm : BOOL;
    InspectClear : BOOL;
    ReferenceValid : BOOL;
    AllViewsComplete : BOOL;
    InspectRecipe : DINT;
    CoatedAreaPct : REAL;
    BondLandGreaseAreaMm2 : REAL;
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
    MeterReset : BOOL;
    MeterAck : BOOL;
    AdapterAdvance : BOOL;
    AdapterReturn : BOOL;
    DispenseOpen : BOOL;
    FineFlow : BOOL;
    AbortCmd : BOOL;
    Quarantine : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    MeterRequest : DINT;
    InspectExecute : BOOL;
    InspectAck : BOOL;
    InspectAbort : BOOL;
    InspectRequest : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_zeroed : BOOL := FALSE;
    v_shotStarted : BOOL := FALSE;
    v_flowSeen : BOOL := FALSE;
    v_fineEntered : BOOL := FALSE;
    v_doseQualified : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_coverageQualified : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    fb_edge : User_RiseEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    IF v_state = 999 THEN
        IF ResetCmd AND (SafetyOK AND AirOK AND SupplyReady AND NOT MeterAlarm AND NOT DispenseAlarm AND FlowValid AND ClampOpen AND NOT ClampClosed AND NOT WorkpiecePresent AND AdapterHome AND NOT AdapterIn AND AxisStopped AND ValveClosed AND FlowMlS <= 0.01 AND TipPressureMPa <= 0.1 AND MeterReady AND NOT MeterBusy AND NOT MeterDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectClear AND ReferenceValid AND NOT InspectAlarm) AND (ShotVolumeMl = ShotVolumeMl AND ShotVolumeMl <= 3.4028234663852886e38 AND ShotVolumeMl >= -3.4028234663852886e38) AND (FlowMlS = FlowMlS AND FlowMlS <= 3.4028234663852886e38 AND FlowMlS >= -3.4028234663852886e38) AND (TipPressureMPa = TipPressureMPa AND TipPressureMPa <= 3.4028234663852886e38 AND TipPressureMPa >= -3.4028234663852886e38) AND (CoatedAreaPct = CoatedAreaPct AND CoatedAreaPct <= 3.4028234663852886e38 AND CoatedAreaPct >= -3.4028234663852886e38) AND (BondLandGreaseAreaMm2 = BondLandGreaseAreaMm2 AND BondLandGreaseAreaMm2 <= 3.4028234663852886e38 AND BondLandGreaseAreaMm2 >= -3.4028234663852886e38) THEN
            v_zeroed := FALSE;
            v_shotStarted := FALSE;
            v_flowSeen := FALSE;
            v_fineEntered := FALSE;
            v_doseQualified := FALSE;
            v_rejectLatched := FALSE;
            v_coverageQualified := FALSE;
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
        ELSIF (CycleMs <= 0 OR CycleMs > 100) THEN
            v_state := 999;
            v_error := 4;
        ELSIF NOT (ShotVolumeMl = ShotVolumeMl AND ShotVolumeMl <= 3.4028234663852886e38 AND ShotVolumeMl >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (FlowMlS = FlowMlS AND FlowMlS <= 3.4028234663852886e38 AND FlowMlS >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (TipPressureMPa = TipPressureMPa AND TipPressureMPa <= 3.4028234663852886e38 AND TipPressureMPa >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT (CoatedAreaPct = CoatedAreaPct AND CoatedAreaPct <= 3.4028234663852886e38 AND CoatedAreaPct >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 903;
        ELSIF NOT (BondLandGreaseAreaMm2 = BondLandGreaseAreaMm2 AND BondLandGreaseAreaMm2 <= 3.4028234663852886e38 AND BondLandGreaseAreaMm2 >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 904;
        ELSIF (NOT AirOK OR NOT SupplyReady OR MeterAlarm OR DispenseAlarm OR NOT FlowValid) THEN
            v_state := 999;
            v_error := 5;
        ELSIF ((ClampClosed AND ClampOpen) OR (AdapterHome AND AdapterIn)) THEN
            v_state := 999;
            v_error := 6;
        ELSIF ((v_state = 10 OR v_state = 20 OR v_state = 21 OR v_state = 22 OR v_state = 30 OR v_state = 40 OR v_state = 41 OR v_state = 45 OR v_state = 50 OR v_state = 60) AND NOT WorkpiecePresent) THEN
            v_state := 999;
            v_error := 7;
        ELSIF ((v_state = 20 OR v_state = 21 OR v_state = 22 OR v_state = 30 OR v_state = 40 OR v_state = 41 OR v_state = 45 OR v_state = 50 OR v_state = 60) AND NOT ClampClosed) THEN
            v_state := 999;
            v_error := 8;
        ELSIF ((v_state = 10 OR v_state = 20 OR v_state = 21 OR v_state = 22 OR v_state = 30 OR v_state = 40 OR v_state = 41 OR v_state = 45 OR v_state = 50 OR v_state = 60) AND NOT (BoreClean AND GreaseMatched AND AdapterQualified)) THEN
            v_state := 999;
            v_error := 9;
        ELSIF ((v_state = 40 OR v_state = 41 OR v_state = 45 OR v_state = 50) AND NOT (AdapterIn AND NOT AdapterHome AND AxisStopped)) THEN
            v_state := 999;
            v_error := 10;
        ELSIF ((v_state = 0 OR v_state = 10 OR v_state = 20 OR v_state = 21 OR v_state = 22 OR v_state = 80 OR v_state = 90 OR v_state = 91) AND NOT (AdapterHome AND NOT AdapterIn AND AxisStopped)) THEN
            v_state := 999;
            v_error := 11;
        ELSIF NOT (v_state = 40 OR v_state = 41 OR v_state = 45 OR v_state = 999) AND NOT (ValveClosed AND FlowMlS <= 0.01 AND TipPressureMPa <= 0.1) THEN
            v_state := 999;
            v_error := 12;
        ELSIF (ShotVolumeMl < 0.0 OR ShotVolumeMl > 6.0 OR FlowMlS < 0.0 OR FlowMlS > 5.0 OR TipPressureMPa < 0.0 OR TipPressureMPa > 3.0) THEN
            v_state := 999;
            v_error := 13;
        ELSIF ((v_state = 40 OR v_state = 41) AND ShotVolumeMl >= 4.5 AND NOT v_flowSeen) THEN
            v_state := 999;
            v_error := 14;
        ELSIF (v_state = 41 AND FlowMlS > 1.5) THEN
            v_state := 999;
            v_error := 15;
        ELSIF ((v_state = 40 OR v_state = 41) AND v_elapsedMs >= 500 AND FlowMlS < 0.5) THEN
            v_state := 999;
            v_error := 16;
        ELSIF (MeterBusy AND MeterDone) THEN
            v_state := 999;
            v_error := 17;
        ELSIF (MeterBusy AND NOT (v_state = 20 OR v_state = 21 OR v_state = 22)) THEN
            v_state := 999;
            v_error := 18;
        ELSIF (MeterDone AND NOT (v_state = 21 OR v_state = 22)) THEN
            v_state := 999;
            v_error := 19;
        ELSIF (v_state = 21 AND NOT MeterBusy AND NOT MeterDone) THEN
            v_state := 999;
            v_error := 20;
        ELSIF ((v_state = 21 OR v_state = 22) AND MeterDone AND MeterRecipe <> 8) THEN
            v_state := 999;
            v_error := 21;
        ELSIF NOT (v_state = 20 OR v_state = 21 OR v_state = 22 OR v_state = 999) AND NOT (MeterReady AND NOT MeterBusy AND NOT MeterDone) THEN
            v_state := 999;
            v_error := 22;
        ELSIF ((v_state = 22 OR v_state = 30) AND ShotVolumeMl > 0.001) THEN
            v_state := 999;
            v_error := 23;
        ELSIF (InspectAlarm OR NOT ReferenceValid) THEN
            v_state := 999;
            v_error := 700;
        ELSIF (InspectBusy AND InspectDone) THEN
            v_state := 999;
            v_error := 701;
        ELSIF (InspectBusy AND NOT (v_state = 70 OR v_state = 71 OR v_state = 72)) THEN
            v_state := 999;
            v_error := 702;
        ELSIF (InspectDone AND NOT (v_state = 71 OR v_state = 72)) THEN
            v_state := 999;
            v_error := 703;
        ELSIF (v_state = 71 AND NOT InspectBusy AND NOT InspectDone) THEN
            v_state := 999;
            v_error := 704;
        ELSIF ((v_state = 71 OR v_state = 72) AND InspectDone AND (InspectRecipe <> 12 OR NOT AllViewsComplete)) THEN
            v_state := 999;
            v_error := 705;
        ELSIF ((v_state = 70 OR v_state = 71 OR v_state = 72) AND (NOT (ClampClosed AND WorkpiecePresent) OR NOT (AdapterHome AND NOT AdapterIn AND AxisStopped) OR NOT (ValveClosed AND FlowMlS <= 0.01 AND TipPressureMPa <= 0.1))) THEN
            v_state := 999;
            v_error := 706;
        ELSIF NOT (v_state = 70 OR v_state = 71 OR v_state = 72 OR v_state = 999) AND NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectClear) THEN
            v_state := 999;
            v_error := 707;
        ELSIF (CoatedAreaPct < 0.0 OR CoatedAreaPct > 100.0 OR BondLandGreaseAreaMm2 < 0.0) THEN
            v_state := 999;
            v_error := 708;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND AdapterHome AND NOT AdapterIn AND AxisStopped AND ValveClosed AND FlowMlS <= 0.01 AND TipPressureMPa <= 0.1 AND MeterReady AND NOT MeterBusy AND NOT MeterDone AND BoreClean AND GreaseMatched AND AdapterQualified AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectClear THEN
                        v_state := 10;
                        v_zeroed := FALSE;
                        v_shotStarted := FALSE;
                        v_flowSeen := FALSE;
                        v_fineEntered := FALSE;
                        v_doseQualified := FALSE;
                        v_rejectLatched := FALSE;
                        v_coverageQualified := FALSE;
                    END_IF;
                10:
                    IF ClampClosed THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF MeterBusy THEN
                        v_state := 21;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                21:
                    IF MeterDone AND NOT MeterBusy AND ShotVolumeMl <= 0.001 THEN
                        v_state := 22;
                        v_zeroed := TRUE;
                    ELSIF MeterDone AND NOT MeterBusy THEN
                        v_state := 999;
                        v_error := 221;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 121;
                    END_IF;
                22:
                    IF MeterReady AND NOT MeterBusy AND NOT MeterDone THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 122;
                    END_IF;
                30:
                    IF AdapterIn AND NOT AdapterHome AND AxisStopped THEN
                        v_state := 40;
                        v_shotStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF ShotVolumeMl >= 4.5 AND v_flowSeen THEN
                        v_state := 41;
                        v_fineEntered := TRUE;
                    ELSIF FlowMlS >= 0.5 AND FlowMlS <= 5.0 AND NOT v_flowSeen THEN
                        v_flowSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                41:
                    IF ShotVolumeMl >= 5.0 THEN
                        v_state := 45;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 141;
                    END_IF;
                45:
                    IF ValveClosed AND FlowMlS <= 0.01 AND TipPressureMPa <= 0.1 AND v_elapsedMs >= 200 THEN
                        v_state := 50;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 145;
                    END_IF;
                50:
                    IF ShotVolumeMl >= 4.9 AND ShotVolumeMl <= 5.1 THEN
                        v_state := 60;
                        v_doseQualified := TRUE;
                    ELSIF TRUE THEN
                        v_state := 60;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                60:
                    IF AdapterHome AND NOT AdapterIn AND AxisStopped AND v_rejectLatched THEN
                        v_state := 80;
                    ELSIF AdapterHome AND NOT AdapterIn AND AxisStopped AND v_doseQualified AND NOT v_rejectLatched THEN
                        v_state := 70;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                70:
                    IF InspectBusy THEN
                        v_state := 71;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                71:
                    IF InspectDone AND NOT InspectBusy AND CoatedAreaPct >= 98.0 AND BondLandGreaseAreaMm2 <= 0.5 THEN
                        v_state := 72;
                        v_coverageQualified := TRUE;
                    ELSIF InspectDone AND NOT InspectBusy THEN
                        v_state := 72;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 171;
                    END_IF;
                72:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectClear THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 172;
                    END_IF;
                80:
                    IF ClampOpen AND v_rejectLatched THEN
                        v_state := 91;
                    ELSIF ClampOpen AND v_doseQualified AND NOT v_rejectLatched AND v_coverageQualified THEN
                        v_state := 90;
                    ELSIF v_elapsedMs >= 5000 THEN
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
    CycleDone := (v_state = 90 OR v_state = 91);
    Fault := (v_state = 999);
    FaultCode := v_error;
    GoodCount := v_goodCount;
    RejectCount := v_rejectCount;
    ClampCloseCmd := (v_state = 10 OR v_state = 20 OR v_state = 21 OR v_state = 22 OR v_state = 30 OR v_state = 40 OR v_state = 41 OR v_state = 45 OR v_state = 50 OR v_state = 60 OR v_state = 70 OR v_state = 71 OR v_state = 72);
    ClampOpenCmd := (v_state = 80 AND AdapterHome AND NOT AdapterIn AND AxisStopped AND ValveClosed AND FlowMlS <= 0.01 AND TipPressureMPa <= 0.1 AND MeterReady AND NOT MeterBusy AND NOT MeterDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectClear);
    MeterReset := (v_state = 20 AND ClampClosed AND AdapterHome AND NOT AdapterIn AND AxisStopped AND ValveClosed AND FlowMlS <= 0.01 AND TipPressureMPa <= 0.1 AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectClear);
    MeterAck := (v_state = 22);
    AdapterAdvance := (v_state = 30 AND ClampClosed AND WorkpiecePresent AND v_zeroed AND ValveClosed AND FlowMlS <= 0.01 AND TipPressureMPa <= 0.1 AND MeterReady AND NOT MeterBusy AND NOT MeterDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectClear);
    AdapterReturn := (v_state = 60 AND ClampClosed AND WorkpiecePresent AND ValveClosed AND FlowMlS <= 0.01 AND TipPressureMPa <= 0.1 AND MeterReady AND NOT MeterBusy AND NOT MeterDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectClear);
    DispenseOpen := ((v_state = 40 OR v_state = 41) AND AdapterIn AND NOT AdapterHome AND AxisStopped AND ClampClosed AND WorkpiecePresent AND v_zeroed AND BoreClean AND GreaseMatched AND AdapterQualified AND MeterReady AND NOT MeterBusy AND NOT MeterDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectClear);
    FineFlow := (v_state = 41);
    AbortCmd := (v_state = 999);
    Quarantine := (v_rejectLatched OR (v_state = 999 AND v_shotStarted));
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    MeterRequest := 8;
    InspectExecute := (v_state = 70 AND ClampClosed AND WorkpiecePresent AND AdapterHome AND NOT AdapterIn AND AxisStopped AND ValveClosed AND FlowMlS <= 0.01 AND TipPressureMPa <= 0.1 AND ReferenceValid AND NOT InspectAlarm);
    InspectAck := (v_state = 72);
    InspectAbort := (v_state = 999);
    InspectRequest := 12;

END_FUNCTION_BLOCK