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
        SpindleAtSpeed : BOOL;
        SpindleStopped : BOOL;
        SpindleOriented : BOOL;
        ShiftClear : BOOL;
        ShiftCentered : BOOL;
        DriveAlarm : BOOL;
        DepthMm : REAL;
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
    END_VAR
    VAR
        v_state : DINT := 0;
        v_elapsedMs : DINT := 0;
        v_goodCount : DINT := 0;
        v_rejectCount : DINT := 0;
        v_error : DINT := 0;
        v_machined : BOOL := FALSE;
        v_startEdge : BOOL;
        v_oldState : DINT;
        v_resetGuard : BOOL;
        v_faultFound : BOOL;
        v_faultCode : DINT;
        v_transitionFound : BOOL;
        v_gotoState : DINT;
        v_setMachined : BOOL;
        v_setError : DINT;
        v_setErrorValid : BOOL;
        fb_startEdge : User_RisingEdge;
    END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_startEdge(clk := StartCmd);
    v_startEdge := fb_startEdge.q;

    v_faultFound := FALSE;
    v_faultCode := 0;
    v_transitionFound := FALSE;
    v_gotoState := v_state;
    v_setMachined := v_machined;
    v_setError := v_error;
    v_setErrorValid := FALSE;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND AirOK AND NOT DriveAlarm AND HeadTop AND ShiftCentered AND NOT ShiftClear AND SpindleStopped AND NOT SpindleAtSpeed AND ClampOpen AND NOT ClampClosed) AND (DepthMm = DepthMm AND DepthMm <= 3.4028234663852886e38 AND DepthMm >= -3.4028234663852886e38);
        IF ResetCmd AND v_resetGuard THEN
            v_machined := FALSE;
            v_state := 0;
            v_error := 0;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_faultFound := TRUE;
            v_faultCode := 1;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultFound := TRUE;
            v_faultCode := 2;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultFound := TRUE;
            v_faultCode := 3;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_faultFound := TRUE;
            v_faultCode := 4;
        ELSIF NOT (DepthMm = DepthMm AND DepthMm <= 3.4028234663852886e38 AND DepthMm >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 900;
        ELSIF NOT AirOK THEN
            v_faultFound := TRUE;
            v_faultCode := 5;
        ELSIF ClampClosed AND ClampOpen THEN
            v_faultFound := TRUE;
            v_faultCode := 6;
        ELSIF SpindleAtSpeed AND SpindleStopped THEN
            v_faultFound := TRUE;
            v_faultCode := 10;
        ELSIF ShiftClear AND ShiftCentered THEN
            v_faultFound := TRUE;
            v_faultCode := 11;
        ELSIF DriveAlarm THEN
            v_faultFound := TRUE;
            v_faultCode := 12;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 100)) AND NOT ClampClosed THEN
            v_faultFound := TRUE;
            v_faultCode := 13;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 100)) AND NOT WorkpiecePresent THEN
            v_faultFound := TRUE;
            v_faultCode := 14;
        ELSIF ((v_state = 30) OR (v_state = 40)) AND NOT SpindleAtSpeed THEN
            v_faultFound := TRUE;
            v_faultCode := 15;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND NOT ShiftCentered THEN
            v_faultFound := TRUE;
            v_faultCode := 16;
        ELSIF ((v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 100)) AND NOT SpindleStopped THEN
            v_faultFound := TRUE;
            v_faultCode := 17;
        ELSIF ((v_state = 70) OR (v_state = 80)) AND NOT SpindleOriented THEN
            v_faultFound := TRUE;
            v_faultCode := 18;
        ELSIF (v_state = 80) AND NOT ShiftClear THEN
            v_faultFound := TRUE;
            v_faultCode := 19;
        ELSIF ((v_state = 100) OR (v_state = 110)) AND NOT HeadTop THEN
            v_faultFound := TRUE;
            v_faultCode := 20;
        ELSIF (DepthMm < -0.5) OR (DepthMm > 13.0) THEN
            v_faultFound := TRUE;
            v_faultCode := 21;
        END_IF;

        IF v_faultFound THEN
            v_state := 999;
            v_error := v_faultCode;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND HeadTop AND ShiftCentered AND SpindleStopped THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 10;
                        v_setMachined := FALSE;
                    END_IF;
                10:
                    IF ClampClosed THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 20;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 999;
                        v_setError := 110;
                        v_setErrorValid := TRUE;
                    END_IF;
                20:
                    IF SpindleAtSpeed THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 30;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 999;
                        v_setError := 120;
                        v_setErrorValid := TRUE;
                    END_IF;
                30:
                    IF DepthMm >= 12.0 THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 40;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 999;
                        v_setError := 130;
                        v_setErrorValid := TRUE;
                    END_IF;
                40:
                    IF v_elapsedMs >= 300 THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 50;
                        v_setMachined := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 999;
                        v_setError := 140;
                        v_setErrorValid := TRUE;
                    END_IF;
                50:
                    IF SpindleStopped THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 60;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 999;
                        v_setError := 150;
                        v_setErrorValid := TRUE;
                    END_IF;
                60:
                    IF SpindleOriented THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 70;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 999;
                        v_setError := 160;
                        v_setErrorValid := TRUE;
                    END_IF;
                70:
                    IF ShiftClear THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 80;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 999;
                        v_setError := 170;
                        v_setErrorValid := TRUE;
                    END_IF;
                80:
                    IF HeadTop THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 100;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 999;
                        v_setError := 180;
                        v_setErrorValid := TRUE;
                    END_IF;
                100:
                    IF ShiftCentered THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 110;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 999;
                        v_setError := 200;
                        v_setErrorValid := TRUE;
                    END_IF;
                110:
                    IF ClampOpen AND v_machined THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 90;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 999;
                        v_setError := 210;
                        v_setErrorValid := TRUE;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_transitionFound := TRUE;
                        v_gotoState := 0;
                    END_IF;
            END_CASE;

            IF v_transitionFound THEN
                v_state := v_gotoState;
                v_machined := v_setMachined;
                IF v_setErrorValid THEN
                    v_error := v_setError;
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 100));
    ClampOpenCmd := (v_state = 110) AND HeadTop AND ShiftCentered AND SpindleStopped;
    SpindleRun := ((v_state = 20) OR (v_state = 30) OR (v_state = 40));
    SpindleOrientCmd := ((v_state = 60) OR (v_state = 70) OR (v_state = 80)) AND SpindleStopped;
    FeedDown := (v_state = 30);
    FeedUp := (v_state = 80) AND ShiftClear AND SpindleOriented AND SpindleStopped;
    ShiftOutCmd := ((v_state = 70) OR (v_state = 80)) AND SpindleStopped AND SpindleOriented;
    CenterCmd := (v_state = 100) AND HeadTop AND SpindleStopped;
    DepthSetpointMm := 12.0;

END_FUNCTION_BLOCK