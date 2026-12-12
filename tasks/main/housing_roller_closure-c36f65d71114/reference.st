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
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    SealDetected : BOOL;
    HeadHome : BOOL;
    AtApproach : BOOL;
    SpinAtSpeed : BOOL;
    SpinStopped : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    FormingZMm : REAL;
    ForceN : REAL;
    ClosureDiameterMm : REAL;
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
    SpinRunCmd : BOOL;
    SpinStopCmd : BOOL;
    ApproachCmd : BOOL;
    FormFeedCmd : BOOL;
    FormHoldCmd : BOOL;
    RetractCmd : BOOL;
    AbortCmd : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
END_VAR
VAR
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_windowSeen : BOOL;
    v_qualified : BOOL;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    fb_edge : User_RiseEdge;
END_VAR

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND DriveReady AND NOT DriveAlarm AND HeadHome AND NOT AtApproach AND SpinStopped AND NOT SpinAtSpeed AND ClampOpen AND NOT ClampClosed)
                         AND (FormingZMm = FormingZMm AND FormingZMm <= 3.4028234663852886e38 AND FormingZMm >= -3.4028234663852886e38)
                         AND (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38)
                         AND (ClosureDiameterMm = ClosureDiameterMm AND ClosureDiameterMm <= 3.4028234663852886e38 AND ClosureDiameterMm >= -3.4028234663852886e38);
        IF ResetCmd AND v_resetGuard THEN
            v_windowSeen := FALSE;
            v_qualified := FALSE;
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
        ELSIF NOT (FormingZMm = FormingZMm AND FormingZMm <= 3.4028234663852886e38 AND FormingZMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (ClosureDiameterMm = ClosureDiameterMm AND ClosureDiameterMm <= 3.4028234663852886e38 AND ClosureDiameterMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
        ELSIF (NOT DriveReady) OR DriveAlarm THEN
            v_state := 999;
            v_error := 5;
        ELSIF ClampOpen AND ClampClosed THEN
            v_state := 999;
            v_error := 10;
        ELSIF HeadHome AND AtApproach THEN
            v_state := 999;
            v_error := 11;
        ELSIF SpinAtSpeed AND SpinStopped THEN
            v_state := 999;
            v_error := 12;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND NOT ClampClosed THEN
            v_state := 999;
            v_error := 13;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND NOT WorkpiecePresent THEN
            v_state := 999;
            v_error := 14;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30)) AND NOT SealDetected THEN
            v_state := 999;
            v_error := 15;
        ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND NOT SpinAtSpeed THEN
            v_state := 999;
            v_error := 16;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 70) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND NOT SpinStopped THEN
            v_state := 999;
            v_error := 17;
        ELSIF (ForceN < 0.0) OR (ForceN > 500.0) OR (FormingZMm < 0.0) OR (FormingZMm > 5.3) OR (ClosureDiameterMm < 0.0) THEN
            v_state := 999;
            v_error := 18;
        ELSIF ((v_state = 10) OR (v_state = 20)) AND NOT HeadHome THEN
            v_state := 999;
            v_error := 19;
        ELSIF (v_state = 40) AND (FormingZMm >= 2.0) AND (FormingZMm <= 3.0) AND ((ForceN < 100.0) OR (ForceN > 220.0)) THEN
            v_state := 999;
            v_error := 20;
        ELSIF (v_state = 50) AND ((ForceN < 200.0) OR (ForceN > 400.0)) THEN
            v_state := 999;
            v_error := 21;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND SealDetected AND ClampOpen AND HeadHome AND SpinStopped THEN
                        v_state := 10;
                        v_windowSeen := FALSE;
                        v_qualified := FALSE;
                    END_IF;
                10:
                    IF ClampClosed THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF SpinAtSpeed THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF AtApproach THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF (FormingZMm >= 5.0) AND v_windowSeen AND (ClosureDiameterMm >= 24.8) AND (ClosureDiameterMm <= 25.2) AND (ForceN >= 200.0) AND (ForceN <= 400.0) THEN
                        v_state := 50;
                        v_qualified := TRUE;
                    ELSIF (FormingZMm >= 5.0) AND (ForceN >= 200.0) AND (ForceN <= 400.0) THEN
                        v_state := 50;
                    ELSIF FormingZMm >= 5.0 THEN
                        v_state := 60;
                    ELSIF (FormingZMm >= 2.0) AND (FormingZMm <= 3.0) AND NOT v_windowSeen THEN
                        v_windowSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                50:
                    IF v_elapsedMs >= 200 THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                60:
                    IF SpinStopped THEN
                        v_state := 70;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                70:
                    IF HeadHome THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                80:
                    IF ClampOpen AND v_qualified AND v_windowSeen THEN
                        v_state := 90;
                    ELSIF ClampOpen THEN
                        v_state := 91;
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
    CycleDone := ((v_state = 90) OR (v_state = 91));
    Fault := (v_state = 999);
    FaultCode := v_error;
    GoodCount := v_goodCount;
    RejectCount := v_rejectCount;
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70));
    ClampOpenCmd := (v_state = 80) AND HeadHome AND SpinStopped;
    SpinRunCmd := ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND ClampClosed AND WorkpiecePresent;
    SpinStopCmd := ((v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999));
    ApproachCmd := (v_state = 30) AND SpinAtSpeed AND ClampClosed;
    FormFeedCmd := (v_state = 40) AND SpinAtSpeed AND ClampClosed AND WorkpiecePresent;
    FormHoldCmd := (v_state = 50) AND SpinAtSpeed AND ClampClosed;
    RetractCmd := (v_state = 70) AND SpinStopped;
    AbortCmd := (v_state = 999);
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);

END_FUNCTION_BLOCK