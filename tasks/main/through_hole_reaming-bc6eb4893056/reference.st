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
END_VAR
VAR
    v_state : DINT := 0;
    v_error : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_stockChecked : BOOL := FALSE;
    v_cutSeen : BOOL := FALSE;
    v_depthReached : BOOL := FALSE;
    v_withdrawn : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_faultTriggered : BOOL;
    v_faultCode : DINT;
    fb_edge : User_RisingEdge;
END_VAR

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND DriveEnabled AND NOT DriveAlarm AND CoolantEnabled AND ToolIdentityValid AND PrepMeasurementValid AND HeadTop AND AxisStopped AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear) AND (PreBoreDiameterMm = PreBoreDiameterMm AND PreBoreDiameterMm <= 3.4028234663852886e38 AND PreBoreDiameterMm >= -3.4028234663852886e38) AND (DepthMm = DepthMm AND DepthMm <= 3.4028234663852886e38 AND DepthMm >= -3.4028234663852886e38) AND (SpindleRpm = SpindleRpm AND SpindleRpm <= 3.4028234663852886e38 AND SpindleRpm >= -3.4028234663852886e38) AND (CoolantPressureMPa = CoolantPressureMPa AND CoolantPressureMPa <= 3.4028234663852886e38 AND CoolantPressureMPa >= -3.4028234663852886e38) AND (TorqueNm = TorqueNm AND TorqueNm <= 3.4028234663852886e38 AND TorqueNm >= -3.4028234663852886e38);
        IF ResetCmd AND v_resetGuard THEN
            v_stockChecked := FALSE;
            v_cutSeen := FALSE;
            v_depthReached := FALSE;
            v_withdrawn := FALSE;
            v_rejectLatched := FALSE;
            v_state := 0;
            v_error := 0;
        END_IF;
    ELSE
        v_faultTriggered := FALSE;
        IF NOT SafetyOK THEN
            v_faultTriggered := TRUE;
            v_faultCode := 1;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 2;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 3;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 4;
        ELSIF NOT (PreBoreDiameterMm = PreBoreDiameterMm AND PreBoreDiameterMm <= 3.4028234663852886e38 AND PreBoreDiameterMm >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 900;
        ELSIF NOT (DepthMm = DepthMm AND DepthMm <= 3.4028234663852886e38 AND DepthMm >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 901;
        ELSIF NOT (SpindleRpm = SpindleRpm AND SpindleRpm <= 3.4028234663852886e38 AND SpindleRpm >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 902;
        ELSIF NOT (CoolantPressureMPa = CoolantPressureMPa AND CoolantPressureMPa <= 3.4028234663852886e38 AND CoolantPressureMPa >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 903;
        ELSIF NOT (TorqueNm = TorqueNm AND TorqueNm <= 3.4028234663852886e38 AND TorqueNm >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 904;
        ELSIF NOT AirOK THEN
            v_faultTriggered := TRUE;
            v_faultCode := 5;
        ELSIF ClampClosed AND ClampOpen THEN
            v_faultTriggered := TRUE;
            v_faultCode := 6;
        ELSIF (NOT DriveEnabled) OR DriveAlarm OR (NOT CoolantEnabled) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 7;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50)) AND (NOT WorkpiecePresent) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 8;
        ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50)) AND (NOT ClampClosed) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 9;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35)) AND (NOT ToolIdentityValid) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 10;
        ELSIF ((v_state = 10) OR (v_state = 15)) AND (NOT PrepMeasurementValid) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 11;
        ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40)) AND (NOT (CoolantFlow AND (CoolantPressureMPa >= 0.5) AND (CoolantPressureMPa <= 1.5))) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 12;
        ELSIF ((v_state = 30) OR (v_state = 35)) AND (NOT ((SpindleRpm >= 900.0) AND (SpindleRpm <= 1100.0) AND (NOT SpindleStopped))) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 13;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 40) OR (v_state = 50) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT HeadTop) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 14;
        ELSIF HeadTop AND (DepthMm > 0.1) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 15;
        ELSIF SpindleStopped AND (SpindleRpm > 1.0) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 16;
        ELSIF (DepthMm < 0.0) OR (DepthMm > 15.5) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 17;
        ELSIF (CoolantPressureMPa < 0.0) OR (CoolantPressureMPa > 1.6) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 18;
        ELSIF (TorqueNm < 0.0) OR (TorqueNm > 3.0) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 19;
        ELSIF (v_state = 30) AND (DepthMm >= 3.0) AND (TorqueNm < 0.1) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 20;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 50) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT SpindleStopped) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 21;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (CoolantFlow OR (CoolantPressureMPa > 0.05) OR (NOT CoolantReturnClear)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 22;
        ELSIF (PreBoreDiameterMm < 0.0) OR (SpindleRpm < 0.0) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 23;
        END_IF;

        IF v_faultTriggered THEN
            v_state := 999;
            v_error := v_faultCode;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolIdentityValid AND PrepMeasurementValid AND HeadTop AND AxisStopped AND SpindleStopped AND (SpindleRpm <= 1.0) AND (NOT CoolantFlow) AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear THEN
                        v_state := 10;
                        v_stockChecked := FALSE;
                        v_cutSeen := FALSE;
                        v_depthReached := FALSE;
                        v_withdrawn := FALSE;
                        v_rejectLatched := FALSE;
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
                    IF (SpindleRpm >= 900.0) AND (SpindleRpm <= 1100.0) AND (NOT SpindleStopped) THEN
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
                    IF (NOT CoolantFlow) AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                80:
                    IF ClampOpen AND v_rejectLatched THEN
                        v_state := 91;
                    ELSIF ClampOpen AND v_stockChecked AND v_cutSeen AND v_depthReached AND v_withdrawn AND (NOT v_rejectLatched) THEN
                        v_state := 90;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 180;
                    END_IF;
                90:
                    IF CycleAck AND (NOT WorkpiecePresent) THEN
                        v_state := 0;
                    END_IF;
                91:
                    IF CycleAck AND (NOT WorkpiecePresent) THEN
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50));
    ClampOpenCmd := (v_state = 80) AND HeadTop AND AxisStopped AND SpindleStopped AND (SpindleRpm <= 1.0) AND (NOT CoolantFlow) AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear;
    CoolantCmd := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40));
    SpindleRun := ((v_state = 25) OR (v_state = 30) OR (v_state = 35));
    FeedIn := (v_state = 30) AND ClampClosed AND WorkpiecePresent AND ToolIdentityValid AND (SpindleRpm >= 900.0) AND (SpindleRpm <= 1100.0) AND (NOT SpindleStopped) AND CoolantFlow AND (CoolantPressureMPa >= 0.5) AND (CoolantPressureMPa <= 1.5);
    FeedOut := (v_state = 35) AND ClampClosed AND WorkpiecePresent AND ToolIdentityValid AND (SpindleRpm >= 900.0) AND (SpindleRpm <= 1100.0) AND (NOT SpindleStopped) AND CoolantFlow AND (CoolantPressureMPa >= 0.5) AND (CoolantPressureMPa <= 1.5);
    MotionAbort := (v_state = 999);
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    DepthSetpointMm := 15.0;
    SpeedSetpointRpm := 1000.0;
END_FUNCTION_BLOCK