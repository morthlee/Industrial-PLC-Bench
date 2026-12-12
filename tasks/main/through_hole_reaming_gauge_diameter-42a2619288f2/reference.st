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
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_stockChecked : BOOL := FALSE;
    v_cutSeen : BOOL := FALSE;
    v_depthReached : BOOL := FALSE;
    v_withdrawn : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_boreQualified : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_gf : BOOL;
    v_gfCode : DINT;
    v_transition : BOOL;
    v_goto : DINT;
    v_setStockChecked : BOOL;
    v_setCutSeen : BOOL;
    v_setDepthReached : BOOL;
    v_setWithdrawn : BOOL;
    v_setRejectLatched : BOOL;
    v_setBoreQualified : BOOL;
    v_setError : BOOL;
    v_setErrorVal : DINT;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_gf := FALSE;
v_gfCode := 0;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND DriveEnabled AND NOT DriveAlarm AND CoolantEnabled AND ToolIdentityValid AND PrepMeasurementValid AND HeadTop AND AxisStopped AND SpindleStopped AND SpindleRpm <= 1.0 AND NOT CoolantFlow AND CoolantPressureMPa <= 0.05 AND CoolantReturnClear AND GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone AND GaugeEnabled AND NOT GaugeAlarm AND GaugeAirOK AND GaugeReferenceValid) AND (PreBoreDiameterMm = PreBoreDiameterMm AND PreBoreDiameterMm <= 3.4028234663852886e38 AND PreBoreDiameterMm >= -3.4028234663852886e38) AND (DepthMm = DepthMm AND DepthMm <= 3.4028234663852886e38 AND DepthMm >= -3.4028234663852886e38) AND (SpindleRpm = SpindleRpm AND SpindleRpm <= 3.4028234663852886e38 AND SpindleRpm >= -3.4028234663852886e38) AND (CoolantPressureMPa = CoolantPressureMPa AND CoolantPressureMPa <= 3.4028234663852886e38 AND CoolantPressureMPa >= -3.4028234663852886e38) AND (TorqueNm = TorqueNm AND TorqueNm <= 3.4028234663852886e38 AND TorqueNm >= -3.4028234663852886e38) AND (BoreDiameterMm = BoreDiameterMm AND BoreDiameterMm <= 3.4028234663852886e38 AND BoreDiameterMm >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_stockChecked := FALSE;
        v_cutSeen := FALSE;
        v_depthReached := FALSE;
        v_withdrawn := FALSE;
        v_rejectLatched := FALSE;
        v_boreQualified := FALSE;
        v_state := 0;
        v_error := 0;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_gf := TRUE;
        v_gfCode := 1;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_gf := TRUE;
        v_gfCode := 2;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_gf := TRUE;
        v_gfCode := 3;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_gf := TRUE;
        v_gfCode := 4;
    ELSIF NOT (PreBoreDiameterMm = PreBoreDiameterMm AND PreBoreDiameterMm <= 3.4028234663852886e38 AND PreBoreDiameterMm >= -3.4028234663852886e38) THEN
        v_gf := TRUE;
        v_gfCode := 900;
    ELSIF NOT (DepthMm = DepthMm AND DepthMm <= 3.4028234663852886e38 AND DepthMm >= -3.4028234663852886e38) THEN
        v_gf := TRUE;
        v_gfCode := 901;
    ELSIF NOT (SpindleRpm = SpindleRpm AND SpindleRpm <= 3.4028234663852886e38 AND SpindleRpm >= -3.4028234663852886e38) THEN
        v_gf := TRUE;
        v_gfCode := 902;
    ELSIF NOT (CoolantPressureMPa = CoolantPressureMPa AND CoolantPressureMPa <= 3.4028234663852886e38 AND CoolantPressureMPa >= -3.4028234663852886e38) THEN
        v_gf := TRUE;
        v_gfCode := 903;
    ELSIF NOT (TorqueNm = TorqueNm AND TorqueNm <= 3.4028234663852886e38 AND TorqueNm >= -3.4028234663852886e38) THEN
        v_gf := TRUE;
        v_gfCode := 904;
    ELSIF NOT (BoreDiameterMm = BoreDiameterMm AND BoreDiameterMm <= 3.4028234663852886e38 AND BoreDiameterMm >= -3.4028234663852886e38) THEN
        v_gf := TRUE;
        v_gfCode := 905;
    ELSIF NOT AirOK THEN
        v_gf := TRUE;
        v_gfCode := 5;
    ELSIF ClampClosed AND ClampOpen THEN
        v_gf := TRUE;
        v_gfCode := 6;
    ELSIF (NOT DriveEnabled) OR DriveAlarm OR (NOT CoolantEnabled) THEN
        v_gf := TRUE;
        v_gfCode := 7;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50)) AND (NOT WorkpiecePresent) THEN
        v_gf := TRUE;
        v_gfCode := 8;
    ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50)) AND (NOT ClampClosed) THEN
        v_gf := TRUE;
        v_gfCode := 9;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35)) AND (NOT ToolIdentityValid) THEN
        v_gf := TRUE;
        v_gfCode := 10;
    ELSIF ((v_state = 10) OR (v_state = 15)) AND (NOT PrepMeasurementValid) THEN
        v_gf := TRUE;
        v_gfCode := 11;
    ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40)) AND (NOT (CoolantFlow AND CoolantPressureMPa >= 0.5 AND CoolantPressureMPa <= 1.5)) THEN
        v_gf := TRUE;
        v_gfCode := 12;
    ELSIF ((v_state = 30) OR (v_state = 35)) AND (NOT (SpindleRpm >= 900.0 AND SpindleRpm <= 1100.0 AND NOT SpindleStopped)) THEN
        v_gf := TRUE;
        v_gfCode := 13;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 40) OR (v_state = 50) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT HeadTop) THEN
        v_gf := TRUE;
        v_gfCode := 14;
    ELSIF HeadTop AND (DepthMm > 0.1) THEN
        v_gf := TRUE;
        v_gfCode := 15;
    ELSIF SpindleStopped AND (SpindleRpm > 1.0) THEN
        v_gf := TRUE;
        v_gfCode := 16;
    ELSIF (DepthMm < 0.0) OR (DepthMm > 15.5) THEN
        v_gf := TRUE;
        v_gfCode := 17;
    ELSIF (CoolantPressureMPa < 0.0) OR (CoolantPressureMPa > 1.6) THEN
        v_gf := TRUE;
        v_gfCode := 18;
    ELSIF (TorqueNm < 0.0) OR (TorqueNm > 3.0) THEN
        v_gf := TRUE;
        v_gfCode := 19;
    ELSIF (v_state = 30) AND (DepthMm >= 3.0) AND (TorqueNm < 0.1) THEN
        v_gf := TRUE;
        v_gfCode := 20;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 50) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT SpindleStopped) THEN
        v_gf := TRUE;
        v_gfCode := 21;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (CoolantFlow OR (CoolantPressureMPa > 0.05) OR (NOT CoolantReturnClear)) THEN
        v_gf := TRUE;
        v_gfCode := 22;
    ELSIF (PreBoreDiameterMm < 0.0) OR (SpindleRpm < 0.0) THEN
        v_gf := TRUE;
        v_gfCode := 23;
    ELSIF NOT (GaugeEnabled AND NOT GaugeAlarm AND GaugeAirOK AND GaugeReferenceValid) THEN
        v_gf := TRUE;
        v_gfCode := 600;
    ELSIF GaugeBusy AND GaugeDone THEN
        v_gf := TRUE;
        v_gfCode := 601;
    ELSIF GaugeBusy AND ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212)) THEN
        v_gf := TRUE;
        v_gfCode := 602;
    ELSIF GaugeDone AND ((v_state <> 211) AND (v_state <> 212)) THEN
        v_gf := TRUE;
        v_gfCode := 603;
    ELSIF (v_state = 211) AND (NOT GaugeBusy) AND (NOT GaugeDone) THEN
        v_gf := TRUE;
        v_gfCode := 604;
    ELSIF ((v_state = 211) OR (v_state = 212)) AND GaugeDone AND (GaugeRecipe <> 1) THEN
        v_gf := TRUE;
        v_gfCode := 605;
    ELSIF ((v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND (NOT (HeadTop AND AxisStopped AND SpindleStopped AND SpindleRpm <= 1.0 AND NOT CoolantFlow AND CoolantPressureMPa <= 0.05 AND CoolantReturnClear AND ClampClosed AND WorkpiecePresent)) THEN
        v_gf := TRUE;
        v_gfCode := 606;
    ELSIF ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212) AND (v_state <> 999)) AND (NOT (GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone)) THEN
        v_gf := TRUE;
        v_gfCode := 607;
    ELSIF BoreDiameterMm < 0.0 THEN
        v_gf := TRUE;
        v_gfCode := 608;
    END_IF;

    IF v_gf THEN
        v_state := 999;
        v_error := v_gfCode;
    ELSE
        v_transition := FALSE;
        v_goto := v_state;
        v_setStockChecked := FALSE;
        v_setCutSeen := FALSE;
        v_setDepthReached := FALSE;
        v_setWithdrawn := FALSE;
        v_setRejectLatched := FALSE;
        v_setBoreQualified := FALSE;
        v_setError := FALSE;
        v_setErrorVal := 0;

        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolIdentityValid AND PrepMeasurementValid AND HeadTop AND AxisStopped AND SpindleStopped AND SpindleRpm <= 1.0 AND NOT CoolantFlow AND CoolantPressureMPa <= 0.05 AND CoolantReturnClear AND GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone AND GaugeEnabled AND NOT GaugeAlarm AND GaugeAirOK AND GaugeReferenceValid THEN
                    v_transition := TRUE;
                    v_goto := 10;
                    v_setStockChecked := TRUE;
                    v_stockChecked := FALSE;
                    v_setCutSeen := TRUE;
                    v_cutSeen := FALSE;
                    v_setDepthReached := TRUE;
                    v_depthReached := FALSE;
                    v_setWithdrawn := TRUE;
                    v_withdrawn := FALSE;
                    v_setRejectLatched := TRUE;
                    v_rejectLatched := FALSE;
                    v_setBoreQualified := TRUE;
                    v_boreQualified := FALSE;
                END_IF;
            10:
                IF ClampClosed THEN
                    v_transition := TRUE;
                    v_goto := 15;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setError := TRUE;
                    v_setErrorVal := 110;
                END_IF;
            15:
                IF PreBoreDiameterMm >= 9.7 AND PreBoreDiameterMm <= 9.85 THEN
                    v_transition := TRUE;
                    v_goto := 20;
                    v_setStockChecked := TRUE;
                    v_stockChecked := TRUE;
                ELSIF TRUE THEN
                    v_transition := TRUE;
                    v_goto := 80;
                    v_setRejectLatched := TRUE;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setError := TRUE;
                    v_setErrorVal := 115;
                END_IF;
            20:
                IF CoolantFlow AND CoolantPressureMPa >= 0.5 AND CoolantPressureMPa <= 1.5 THEN
                    v_transition := TRUE;
                    v_goto := 25;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setError := TRUE;
                    v_setErrorVal := 120;
                END_IF;
            25:
                IF SpindleRpm >= 900.0 AND SpindleRpm <= 1100.0 AND NOT SpindleStopped THEN
                    v_transition := TRUE;
                    v_goto := 30;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setError := TRUE;
                    v_setErrorVal := 125;
                END_IF;
            30:
                IF DepthMm >= 15.0 AND v_cutSeen THEN
                    v_transition := TRUE;
                    v_goto := 35;
                    v_setDepthReached := TRUE;
                    v_depthReached := TRUE;
                ELSIF (NOT v_cutSeen) AND (DepthMm >= 1.0) AND (TorqueNm >= 0.2) THEN
                    v_transition := TRUE;
                    v_goto := 30;
                    v_setCutSeen := TRUE;
                    v_cutSeen := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setError := TRUE;
                    v_setErrorVal := 130;
                END_IF;
            35:
                IF HeadTop AND AxisStopped THEN
                    v_transition := TRUE;
                    v_goto := 40;
                    v_setWithdrawn := TRUE;
                    v_withdrawn := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setError := TRUE;
                    v_setErrorVal := 135;
                END_IF;
            40:
                IF SpindleStopped AND SpindleRpm <= 1.0 THEN
                    v_transition := TRUE;
                    v_goto := 50;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setError := TRUE;
                    v_setErrorVal := 140;
                END_IF;
            50:
                IF (NOT CoolantFlow) AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear THEN
                    v_transition := TRUE;
                    v_goto := 210;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setError := TRUE;
                    v_setErrorVal := 150;
                END_IF;
            80:
                IF ClampOpen AND v_rejectLatched THEN
                    v_transition := TRUE;
                    v_goto := 91;
                ELSIF ClampOpen AND v_stockChecked AND v_cutSeen AND v_depthReached AND v_withdrawn AND (NOT v_rejectLatched) AND v_boreQualified THEN
                    v_transition := TRUE;
                    v_goto := 90;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setError := TRUE;
                    v_setErrorVal := 180;
                END_IF;
            90:
                IF CycleAck AND (NOT WorkpiecePresent) THEN
                    v_transition := TRUE;
                    v_goto := 0;
                END_IF;
            91:
                IF CycleAck AND (NOT WorkpiecePresent) THEN
                    v_transition := TRUE;
                    v_goto := 0;
                END_IF;
            210:
                IF GaugeBusy THEN
                    v_transition := TRUE;
                    v_goto := 211;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setError := TRUE;
                    v_setErrorVal := 310;
                END_IF;
            211:
                IF GaugeDone AND (NOT GaugeBusy) AND BoreDiameterMm >= 9.99 AND BoreDiameterMm <= 10.01 THEN
                    v_transition := TRUE;
                    v_goto := 212;
                    v_setBoreQualified := TRUE;
                    v_boreQualified := TRUE;
                ELSIF GaugeDone AND (NOT GaugeBusy) THEN
                    v_transition := TRUE;
                    v_goto := 212;
                    v_setRejectLatched := TRUE;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setError := TRUE;
                    v_setErrorVal := 311;
                END_IF;
            212:
                IF GaugeReady AND GaugeClear AND (NOT GaugeBusy) AND (NOT GaugeDone) THEN
                    v_transition := TRUE;
                    v_goto := 213;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setError := TRUE;
                    v_setErrorVal := 312;
                END_IF;
            213:
                IF v_boreQualified OR v_rejectLatched THEN
                    v_transition := TRUE;
                    v_goto := 80;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setError := TRUE;
                    v_setErrorVal := 313;
                END_IF;
        END_CASE;

        IF v_transition THEN
            v_state := v_goto;
            IF v_setError THEN
                v_error := v_setErrorVal;
            END_IF;
        END_IF;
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
ClampCloseCmd := ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213));
ClampOpenCmd := (v_state = 80) AND HeadTop AND AxisStopped AND SpindleStopped AND SpindleRpm <= 1.0 AND (NOT CoolantFlow) AND CoolantPressureMPa <= 0.05 AND CoolantReturnClear AND GaugeReady AND GaugeClear AND (NOT GaugeBusy) AND (NOT GaugeDone);
CoolantCmd := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40));
SpindleRun := ((v_state = 25) OR (v_state = 30) OR (v_state = 35));
FeedIn := (v_state = 30) AND ClampClosed AND WorkpiecePresent AND ToolIdentityValid AND SpindleRpm >= 900.0 AND SpindleRpm <= 1100.0 AND (NOT SpindleStopped) AND CoolantFlow AND CoolantPressureMPa >= 0.5 AND CoolantPressureMPa <= 1.5;
FeedOut := (v_state = 35) AND ClampClosed AND WorkpiecePresent AND ToolIdentityValid AND SpindleRpm >= 900.0 AND SpindleRpm <= 1100.0 AND (NOT SpindleStopped) AND CoolantFlow AND CoolantPressureMPa >= 0.5 AND CoolantPressureMPa <= 1.5;
MotionAbort := (v_state = 999);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
DepthSetpointMm := 15.0;
SpeedSetpointRpm := 1000.0;
GaugeExecute := (v_state = 210) AND HeadTop AND AxisStopped AND SpindleStopped AND SpindleRpm <= 1.0 AND (NOT CoolantFlow) AND CoolantPressureMPa <= 0.05 AND CoolantReturnClear AND ClampClosed AND WorkpiecePresent AND GaugeEnabled AND (NOT GaugeAlarm) AND GaugeAirOK AND GaugeReferenceValid;
GaugeAck := (v_state = 212);
GaugeAbort := (v_state = 999);
GaugeRequest := 1;

END_FUNCTION_BLOCK