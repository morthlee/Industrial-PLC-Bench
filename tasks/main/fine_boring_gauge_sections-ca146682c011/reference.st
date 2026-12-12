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
    SpindleAtSpeed : BOOL;
    SpindleStopped : BOOL;
    SpindleOriented : BOOL;
    ShiftClear : BOOL;
    ShiftCentered : BOOL;
    DriveAlarm : BOOL;
    DepthMm : REAL;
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
    SpindleRun : BOOL;
    SpindleOrientCmd : BOOL;
    FeedDown : BOOL;
    FeedUp : BOOL;
    ShiftOutCmd : BOOL;
    CenterCmd : BOOL;
    DepthSetpointMm : REAL;
    GaugeExecute : BOOL;
    GaugeAck : BOOL;
    GaugeAbort : BOOL;
    GaugeRequest : DINT;
    QualityOK : BOOL;
    QualityNOK : BOOL;
END_VAR
VAR
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_Machined : BOOL;
    v_BoreQualified : BOOL;
    v_RejectLatched : BOOL;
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
        v_resetGuard := (SafetyOK AND AirOK AND NOT DriveAlarm AND HeadTop AND ShiftCentered AND NOT ShiftClear AND SpindleStopped AND NOT SpindleAtSpeed AND ClampOpen AND NOT ClampClosed AND GaugeEnabled AND NOT GaugeAlarm AND GaugeAirOK AND GaugeReferenceValid AND GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone) AND (DepthMm = DepthMm AND DepthMm <= 3.4028234663852886e38 AND DepthMm >= -3.4028234663852886e38) AND (BoreDiameterMm = BoreDiameterMm AND BoreDiameterMm <= 3.4028234663852886e38 AND BoreDiameterMm >= -3.4028234663852886e38) AND (LowerDiameterMm = LowerDiameterMm AND LowerDiameterMm <= 3.4028234663852886e38 AND LowerDiameterMm >= -3.4028234663852886e38) AND (SectionDifferenceUm = SectionDifferenceUm AND SectionDifferenceUm <= 3.4028234663852886e38 AND SectionDifferenceUm >= -3.4028234663852886e38);
        IF ResetCmd AND v_resetGuard THEN
            v_Machined := FALSE;
            v_BoreQualified := FALSE;
            v_RejectLatched := FALSE;
            v_error := 0;
            v_state := 0;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_error := 1;
            v_state := 999;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_error := 2;
            v_state := 999;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_error := 3;
            v_state := 999;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_error := 4;
            v_state := 999;
        ELSIF NOT (DepthMm = DepthMm AND DepthMm <= 3.4028234663852886e38 AND DepthMm >= -3.4028234663852886e38) THEN
            v_error := 900;
            v_state := 999;
        ELSIF NOT (BoreDiameterMm = BoreDiameterMm AND BoreDiameterMm <= 3.4028234663852886e38 AND BoreDiameterMm >= -3.4028234663852886e38) THEN
            v_error := 901;
            v_state := 999;
        ELSIF NOT (LowerDiameterMm = LowerDiameterMm AND LowerDiameterMm <= 3.4028234663852886e38 AND LowerDiameterMm >= -3.4028234663852886e38) THEN
            v_error := 902;
            v_state := 999;
        ELSIF NOT (SectionDifferenceUm = SectionDifferenceUm AND SectionDifferenceUm <= 3.4028234663852886e38 AND SectionDifferenceUm >= -3.4028234663852886e38) THEN
            v_error := 903;
            v_state := 999;
        ELSIF NOT AirOK THEN
            v_error := 5;
            v_state := 999;
        ELSIF ClampClosed AND ClampOpen THEN
            v_error := 6;
            v_state := 999;
        ELSIF SpindleAtSpeed AND SpindleStopped THEN
            v_error := 10;
            v_state := 999;
        ELSIF ShiftClear AND ShiftCentered THEN
            v_error := 11;
            v_state := 999;
        ELSIF DriveAlarm THEN
            v_error := 12;
            v_state := 999;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 100)) AND NOT ClampClosed THEN
            v_error := 13;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 100)) AND NOT WorkpiecePresent THEN
            v_error := 14;
            v_state := 999;
        ELSIF ((v_state = 30) OR (v_state = 40)) AND NOT SpindleAtSpeed THEN
            v_error := 15;
            v_state := 999;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND NOT ShiftCentered THEN
            v_error := 16;
            v_state := 999;
        ELSIF ((v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 100)) AND NOT SpindleStopped THEN
            v_error := 17;
            v_state := 999;
        ELSIF ((v_state = 70) OR (v_state = 80)) AND NOT SpindleOriented THEN
            v_error := 18;
            v_state := 999;
        ELSIF (v_state = 80) AND NOT ShiftClear THEN
            v_error := 19;
            v_state := 999;
        ELSIF ((v_state = 100) OR (v_state = 110)) AND NOT HeadTop THEN
            v_error := 20;
            v_state := 999;
        ELSIF (DepthMm < -0.5) OR (DepthMm > 13.0) THEN
            v_error := 21;
            v_state := 999;
        ELSIF NOT (GaugeEnabled AND NOT GaugeAlarm AND GaugeAirOK AND GaugeReferenceValid) THEN
            v_error := 600;
            v_state := 999;
        ELSIF GaugeBusy AND GaugeDone THEN
            v_error := 601;
            v_state := 999;
        ELSIF GaugeBusy AND ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212)) THEN
            v_error := 602;
            v_state := 999;
        ELSIF GaugeDone AND ((v_state <> 211) AND (v_state <> 212)) THEN
            v_error := 603;
            v_state := 999;
        ELSIF (v_state = 211) AND NOT GaugeBusy AND NOT GaugeDone THEN
            v_error := 604;
            v_state := 999;
        ELSIF ((v_state = 211) OR (v_state = 212)) AND GaugeDone AND (GaugeRecipe <> 2) THEN
            v_error := 605;
            v_state := 999;
        ELSIF ((v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND NOT (HeadTop AND SpindleStopped AND ShiftCentered AND NOT ShiftClear AND ClampClosed AND WorkpiecePresent) THEN
            v_error := 606;
            v_state := 999;
        ELSIF ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212) AND (v_state <> 999)) AND NOT (GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone) THEN
            v_error := 607;
            v_state := 999;
        ELSIF (BoreDiameterMm < 0.0) OR (LowerDiameterMm < 0.0) THEN
            v_error := 608;
            v_state := 999;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND HeadTop AND ShiftCentered AND SpindleStopped AND GaugeEnabled AND NOT GaugeAlarm AND GaugeAirOK AND GaugeReferenceValid AND GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone THEN
                        v_Machined := FALSE;
                        v_BoreQualified := FALSE;
                        v_RejectLatched := FALSE;
                        v_state := 10;
                    END_IF;
                10:
                    IF ClampClosed THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 110;
                        v_state := 999;
                    END_IF;
                20:
                    IF SpindleAtSpeed THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 120;
                        v_state := 999;
                    END_IF;
                30:
                    IF DepthMm >= 12.0 THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 130;
                        v_state := 999;
                    END_IF;
                40:
                    IF v_elapsedMs >= 300 THEN
                        v_Machined := TRUE;
                        v_state := 50;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 140;
                        v_state := 999;
                    END_IF;
                50:
                    IF SpindleStopped THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 150;
                        v_state := 999;
                    END_IF;
                60:
                    IF SpindleOriented THEN
                        v_state := 70;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 160;
                        v_state := 999;
                    END_IF;
                70:
                    IF ShiftClear THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 170;
                        v_state := 999;
                    END_IF;
                80:
                    IF HeadTop THEN
                        v_state := 100;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 180;
                        v_state := 999;
                    END_IF;
                100:
                    IF ShiftCentered THEN
                        v_state := 210;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 200;
                        v_state := 999;
                    END_IF;
                110:
                    IF ClampOpen AND v_RejectLatched THEN
                        v_state := 91;
                    ELSIF ClampOpen AND v_Machined AND v_BoreQualified AND NOT v_RejectLatched THEN
                        v_state := 90;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 210;
                        v_state := 999;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_state := 0;
                    END_IF;
                210:
                    IF GaugeBusy THEN
                        v_state := 211;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 310;
                        v_state := 999;
                    END_IF;
                211:
                    IF GaugeDone AND NOT GaugeBusy AND (BoreDiameterMm >= 19.99) AND (BoreDiameterMm <= 20.01) AND (LowerDiameterMm >= 19.99) AND (LowerDiameterMm <= 20.01) AND (SectionDifferenceUm >= -5.0) AND (SectionDifferenceUm <= 5.0) THEN
                        v_BoreQualified := TRUE;
                        v_state := 212;
                    ELSIF GaugeDone AND NOT GaugeBusy THEN
                        v_RejectLatched := TRUE;
                        v_state := 212;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 311;
                        v_state := 999;
                    END_IF;
                212:
                    IF GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone THEN
                        v_state := 213;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 312;
                        v_state := 999;
                    END_IF;
                213:
                    IF v_BoreQualified OR v_RejectLatched THEN
                        v_state := 110;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 313;
                        v_state := 999;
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 100) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213));
    ClampOpenCmd := (v_state = 110) AND HeadTop AND ShiftCentered AND SpindleStopped AND GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone;
    SpindleRun := ((v_state = 20) OR (v_state = 30) OR (v_state = 40));
    SpindleOrientCmd := ((v_state = 60) OR (v_state = 70) OR (v_state = 80)) AND SpindleStopped;
    FeedDown := (v_state = 30);
    FeedUp := (v_state = 80) AND ShiftClear AND SpindleOriented AND SpindleStopped;
    ShiftOutCmd := ((v_state = 70) OR (v_state = 80)) AND SpindleStopped AND SpindleOriented;
    CenterCmd := (v_state = 100) AND HeadTop AND SpindleStopped;
    DepthSetpointMm := 12.0;
    GaugeExecute := (v_state = 210) AND HeadTop AND SpindleStopped AND ShiftCentered AND NOT ShiftClear AND ClampClosed AND WorkpiecePresent AND GaugeEnabled AND NOT GaugeAlarm AND GaugeAirOK AND GaugeReferenceValid;
    GaugeAck := (v_state = 212);
    GaugeAbort := (v_state = 999);
    GaugeRequest := 2;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);

END_FUNCTION_BLOCK