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
    HeadTop : BOOL;
    AxisStopped : BOOL;
    SpindleStopped : BOOL;
    DriveEnabled : BOOL;
    DriveAlarm : BOOL;
    ToolIdentityValid : BOOL;
    PrepMeasurementValid : BOOL;
    CoolantEnabled : BOOL;
    CoolantFlow : BOOL;
    CoolantReturnClear : BOOL;
    PreBoreDiameterMm : REAL;
    DepthMm : REAL;
    SpindleRpm : REAL;
    CoolantPressureMPa : REAL;
    TorqueNm : REAL;
    GaugeEnabled : BOOL;
    GaugeReady : BOOL;
    GaugeBusy : BOOL;
    GaugeDone : BOOL;
    GaugeAlarm : BOOL;
    GaugeClear : BOOL;
    GaugeAirOK : BOOL;
    GaugeReferenceValid : BOOL;
    GaugeRecipe : DINT;
    BoreDiameterMm : REAL;
    LowerDiameterMm : REAL;
    SectionDifferenceUm : REAL;
    PurgeEnabled : BOOL;
    PurgeFlow : BOOL;
    PurgeStopped : BOOL;
    PurgeNozzleClear : BOOL;
    ExtractionOK : BOOL;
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
    CoolantCmd : BOOL;
    SpindleRun : BOOL;
    FeedIn : BOOL;
    FeedOut : BOOL;
    MotionAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    DepthSetpointMm : REAL;
    SpeedSetpointRpm : REAL;
    GaugeExecute : BOOL;
    GaugeAck : BOOL;
    GaugeAbort : BOOL;
    GaugeRequest : DINT;
    BorePurgeCmd : BOOL;
END_VAR
VAR
    v_state : DINT;
    v_error : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_stockChecked : BOOL;
    v_cutSeen : BOOL;
    v_depthReached : BOOL;
    v_withdrawn : BOOL;
    v_rejectLatched : BOOL;
    v_boreQualified : BOOL;
    v_cleaningComplete : BOOL;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    fb_edge : User_RiseEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_resetGuard := (SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND DriveEnabled AND NOT DriveAlarm AND CoolantEnabled AND ToolIdentityValid AND PrepMeasurementValid AND HeadTop AND AxisStopped AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear AND GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone AND GaugeEnabled AND NOT GaugeAlarm AND GaugeAirOK AND GaugeReferenceValid AND PurgeEnabled AND ExtractionOK AND PurgeStopped AND NOT PurgeFlow AND PurgeNozzleClear) AND (PreBoreDiameterMm = PreBoreDiameterMm AND PreBoreDiameterMm <= 3.4028234663852886e38 AND PreBoreDiameterMm >= -3.4028234663852886e38) AND (DepthMm = DepthMm AND DepthMm <= 3.4028234663852886e38 AND DepthMm >= -3.4028234663852886e38) AND (SpindleRpm = SpindleRpm AND SpindleRpm <= 3.4028234663852886e38 AND SpindleRpm >= -3.4028234663852886e38) AND (CoolantPressureMPa = CoolantPressureMPa AND CoolantPressureMPa <= 3.4028234663852886e38 AND CoolantPressureMPa >= -3.4028234663852886e38) AND (TorqueNm = TorqueNm AND TorqueNm <= 3.4028234663852886e38 AND TorqueNm >= -3.4028234663852886e38) AND (BoreDiameterMm = BoreDiameterMm AND BoreDiameterMm <= 3.4028234663852886e38 AND BoreDiameterMm >= -3.4028234663852886e38) AND (LowerDiameterMm = LowerDiameterMm AND LowerDiameterMm <= 3.4028234663852886e38 AND LowerDiameterMm >= -3.4028234663852886e38) AND (SectionDifferenceUm = SectionDifferenceUm AND SectionDifferenceUm <= 3.4028234663852886e38 AND SectionDifferenceUm >= -3.4028234663852886e38);

    IF v_state = 999 THEN
        IF ResetCmd AND v_resetGuard THEN
            v_stockChecked := FALSE;
            v_cutSeen := FALSE;
            v_depthReached := FALSE;
            v_withdrawn := FALSE;
            v_rejectLatched := FALSE;
            v_boreQualified := FALSE;
            v_cleaningComplete := FALSE;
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
        ELSIF NOT (PreBoreDiameterMm = PreBoreDiameterMm AND PreBoreDiameterMm <= 3.4028234663852886e38 AND PreBoreDiameterMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (DepthMm = DepthMm AND DepthMm <= 3.4028234663852886e38 AND DepthMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (SpindleRpm = SpindleRpm AND SpindleRpm <= 3.4028234663852886e38 AND SpindleRpm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT (CoolantPressureMPa = CoolantPressureMPa AND CoolantPressureMPa <= 3.4028234663852886e38 AND CoolantPressureMPa >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 903;
        ELSIF NOT (TorqueNm = TorqueNm AND TorqueNm <= 3.4028234663852886e38 AND TorqueNm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 904;
        ELSIF NOT (BoreDiameterMm = BoreDiameterMm AND BoreDiameterMm <= 3.4028234663852886e38 AND BoreDiameterMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 905;
        ELSIF NOT (LowerDiameterMm = LowerDiameterMm AND LowerDiameterMm <= 3.4028234663852886e38 AND LowerDiameterMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 906;
        ELSIF NOT (SectionDifferenceUm = SectionDifferenceUm AND SectionDifferenceUm <= 3.4028234663852886e38 AND SectionDifferenceUm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 907;
        ELSIF NOT AirOK THEN
            v_state := 999;
            v_error := 5;
        ELSIF ClampClosed AND ClampOpen THEN
            v_state := 999;
            v_error := 6;
        ELSIF (NOT DriveEnabled) OR DriveAlarm OR (NOT CoolantEnabled) THEN
            v_state := 999;
            v_error := 7;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50)) AND NOT WorkpiecePresent THEN
            v_state := 999;
            v_error := 8;
        ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50)) AND NOT ClampClosed THEN
            v_state := 999;
            v_error := 9;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35)) AND NOT ToolIdentityValid THEN
            v_state := 999;
            v_error := 10;
        ELSIF ((v_state = 10) OR (v_state = 15)) AND NOT PrepMeasurementValid THEN
            v_state := 999;
            v_error := 11;
        ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40)) AND NOT (CoolantFlow AND (CoolantPressureMPa >= 0.5) AND (CoolantPressureMPa <= 1.5)) THEN
            v_state := 999;
            v_error := 12;
        ELSIF ((v_state = 30) OR (v_state = 35)) AND NOT ((SpindleRpm >= 900.0) AND (SpindleRpm <= 1100.0) AND NOT SpindleStopped) THEN
            v_state := 999;
            v_error := 13;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 40) OR (v_state = 50) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND NOT HeadTop THEN
            v_state := 999;
            v_error := 14;
        ELSIF HeadTop AND (DepthMm > 0.1) THEN
            v_state := 999;
            v_error := 15;
        ELSIF SpindleStopped AND (SpindleRpm > 1.0) THEN
            v_state := 999;
            v_error := 16;
        ELSIF (DepthMm < 0.0) OR (DepthMm > 15.5) THEN
            v_state := 999;
            v_error := 17;
        ELSIF (CoolantPressureMPa < 0.0) OR (CoolantPressureMPa > 1.6) THEN
            v_state := 999;
            v_error := 18;
        ELSIF (TorqueNm < 0.0) OR (TorqueNm > 3.0) THEN
            v_state := 999;
            v_error := 19;
        ELSIF (v_state = 30) AND (DepthMm >= 3.0) AND (TorqueNm < 0.1) THEN
            v_state := 999;
            v_error := 20;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 50) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND NOT SpindleStopped THEN
            v_state := 999;
            v_error := 21;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (CoolantFlow OR (CoolantPressureMPa > 0.05) OR NOT CoolantReturnClear) THEN
            v_state := 999;
            v_error := 22;
        ELSIF (PreBoreDiameterMm < 0.0) OR (SpindleRpm < 0.0) THEN
            v_state := 999;
            v_error := 23;
        ELSIF NOT (GaugeEnabled AND NOT GaugeAlarm AND GaugeAirOK AND GaugeReferenceValid) THEN
            v_state := 999;
            v_error := 600;
        ELSIF GaugeBusy AND GaugeDone THEN
            v_state := 999;
            v_error := 601;
        ELSIF GaugeBusy AND ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212)) THEN
            v_state := 999;
            v_error := 602;
        ELSIF GaugeDone AND ((v_state <> 211) AND (v_state <> 212)) THEN
            v_state := 999;
            v_error := 603;
        ELSIF (v_state = 211) AND NOT GaugeBusy AND NOT GaugeDone THEN
            v_state := 999;
            v_error := 604;
        ELSIF ((v_state = 211) OR (v_state = 212)) AND GaugeDone AND (GaugeRecipe <> 2) THEN
            v_state := 999;
            v_error := 605;
        ELSIF ((v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND NOT (HeadTop AND AxisStopped AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear AND ClampClosed AND WorkpiecePresent) THEN
            v_state := 999;
            v_error := 606;
        ELSIF ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212) AND (v_state <> 999)) AND NOT (GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone) THEN
            v_state := 999;
            v_error := 607;
        ELSIF (BoreDiameterMm < 0.0) OR (LowerDiameterMm < 0.0) THEN
            v_state := 999;
            v_error := 608;
        ELSIF (NOT PurgeEnabled) OR (NOT ExtractionOK) THEN
            v_state := 999;
            v_error := 610;
        ELSIF PurgeFlow AND PurgeStopped THEN
            v_state := 999;
            v_error := 611;
        ELSIF (v_state = 201) AND (NOT PurgeFlow OR PurgeStopped) THEN
            v_state := 999;
            v_error := 612;
        ELSIF ((v_state <> 200) AND (v_state <> 201) AND (v_state <> 202) AND (v_state <> 999)) AND NOT (PurgeStopped AND NOT PurgeFlow AND PurgeNozzleClear) THEN
            v_state := 999;
            v_error := 613;
        ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202)) AND NOT (HeadTop AND AxisStopped AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear AND ClampClosed AND WorkpiecePresent AND GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone) THEN
            v_state := 999;
            v_error := 614;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolIdentityValid AND PrepMeasurementValid AND HeadTop AND AxisStopped AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear AND GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone AND GaugeEnabled AND NOT GaugeAlarm AND GaugeAirOK AND GaugeReferenceValid AND PurgeEnabled AND ExtractionOK AND PurgeStopped AND NOT PurgeFlow AND PurgeNozzleClear THEN
                        v_state := 10;
                        v_stockChecked := FALSE;
                        v_cutSeen := FALSE;
                        v_depthReached := FALSE;
                        v_withdrawn := FALSE;
                        v_rejectLatched := FALSE;
                        v_boreQualified := FALSE;
                        v_cleaningComplete := FALSE;
                    END_IF;
                10:
                    IF ClampClosed THEN
                        v_state := 15;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                15:
                    IF (PreBoreDiameterMm >= 9.7) AND (PreBoreDiameterMm <= 9.85) THEN
                        v_state := 20;
                        v_stockChecked := TRUE;
                    ELSIF TRUE THEN
                        v_state := 80;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 115;
                    END_IF;
                20:
                    IF CoolantFlow AND (CoolantPressureMPa >= 0.5) AND (CoolantPressureMPa <= 1.5) THEN
                        v_state := 25;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                25:
                    IF (SpindleRpm >= 900.0) AND (SpindleRpm <= 1100.0) AND NOT SpindleStopped THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 125;
                    END_IF;
                30:
                    IF (DepthMm >= 15.0) AND v_cutSeen THEN
                        v_state := 35;
                        v_depthReached := TRUE;
                    ELSIF (NOT v_cutSeen) AND (DepthMm >= 1.0) AND (TorqueNm >= 0.2) THEN
                        v_state := 30;
                        v_cutSeen := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                35:
                    IF HeadTop AND AxisStopped THEN
                        v_state := 40;
                        v_withdrawn := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 135;
                    END_IF;
                40:
                    IF SpindleStopped AND (SpindleRpm <= 1.0) THEN
                        v_state := 50;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                50:
                    IF NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear THEN
                        v_state := 200;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                80:
                    IF ClampOpen AND v_rejectLatched THEN
                        v_state := 91;
                    ELSIF ClampOpen AND v_stockChecked AND v_cutSeen AND v_depthReached AND v_withdrawn AND NOT v_rejectLatched AND v_boreQualified THEN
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
                210:
                    IF GaugeBusy THEN
                        v_state := 211;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 310;
                    END_IF;
                211:
                    IF GaugeDone AND NOT GaugeBusy AND (BoreDiameterMm >= 9.99) AND (BoreDiameterMm <= 10.01) AND (LowerDiameterMm >= 9.99) AND (LowerDiameterMm <= 10.01) AND (SectionDifferenceUm >= -5.0) AND (SectionDifferenceUm <= 5.0) THEN
                        v_state := 212;
                        v_boreQualified := TRUE;
                    ELSIF GaugeDone AND NOT GaugeBusy THEN
                        v_state := 212;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 311;
                    END_IF;
                212:
                    IF GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone THEN
                        v_state := 213;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 312;
                    END_IF;
                213:
                    IF v_boreQualified OR v_rejectLatched THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 313;
                    END_IF;
                200:
                    IF PurgeFlow AND NOT PurgeStopped THEN
                        v_state := 201;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 300;
                    END_IF;
                201:
                    IF v_elapsedMs >= 300 THEN
                        v_state := 202;
                        v_cleaningComplete := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 301;
                    END_IF;
                202:
                    IF PurgeStopped AND NOT PurgeFlow AND PurgeNozzleClear THEN
                        v_state := 210;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 302;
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
    ClampCloseCmd := (((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50)) OR ((v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213))) OR ((v_state = 200) OR (v_state = 201) OR (v_state = 202));
    ClampOpenCmd := (v_state = 80) AND HeadTop AND AxisStopped AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear AND GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone AND PurgeStopped AND NOT PurgeFlow AND PurgeNozzleClear;
    CoolantCmd := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40));
    SpindleRun := ((v_state = 25) OR (v_state = 30) OR (v_state = 35));
    FeedIn := (v_state = 30) AND ClampClosed AND WorkpiecePresent AND ToolIdentityValid AND (SpindleRpm >= 900.0) AND (SpindleRpm <= 1100.0) AND NOT SpindleStopped AND CoolantFlow AND (CoolantPressureMPa >= 0.5) AND (CoolantPressureMPa <= 1.5);
    FeedOut := (v_state = 35) AND ClampClosed AND WorkpiecePresent AND ToolIdentityValid AND (SpindleRpm >= 900.0) AND (SpindleRpm <= 1100.0) AND NOT SpindleStopped AND CoolantFlow AND (CoolantPressureMPa >= 0.5) AND (CoolantPressureMPa <= 1.5);
    MotionAbort := (v_state = 999);
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    DepthSetpointMm := 15.0;
    SpeedSetpointRpm := 1000.0;
    GaugeExecute := (v_state = 210) AND HeadTop AND AxisStopped AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear AND ClampClosed AND WorkpiecePresent AND GaugeEnabled AND NOT GaugeAlarm AND GaugeAirOK AND GaugeReferenceValid AND v_cleaningComplete AND PurgeStopped AND NOT PurgeFlow AND PurgeNozzleClear;
    GaugeAck := (v_state = 212);
    GaugeAbort := (v_state = 999);
    GaugeRequest := 2;
    BorePurgeCmd := ((v_state = 200) OR (v_state = 201)) AND HeadTop AND AxisStopped AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear AND ClampClosed AND WorkpiecePresent AND GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone AND PurgeEnabled AND ExtractionOK;

END_FUNCTION_BLOCK