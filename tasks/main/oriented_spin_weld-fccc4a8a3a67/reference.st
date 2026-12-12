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
    HeadHome : BOOL;
    HeadContact : BOOL;
    SpinAtSpeed : BOOL;
    SpinStopped : BOOL;
    OrientationDone : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    ForceN : REAL;
    EnergyJ : REAL;
    CollapseMm : REAL;
    AngleDeg : REAL;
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
    ApproachCmd : BOOL;
    RetractCmd : BOOL;
    SpinRunCmd : BOOL;
    OrientStopCmd : BOOL;
    ForceHoldCmd : BOOL;
    EnergyReset : BOOL;
    AbortCmd : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_weldQualified : BOOL := FALSE;
    v_held : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_fault : BOOL;
    v_faultCode : DINT;
    v_goto : DINT;
    v_setWeldQualified : BOOL;
    v_setHeld : BOOL;
    v_hasSetWeldQualified : BOOL;
    v_hasSetHeld : BOOL;
    fb_edge : User_RiseEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_fault := FALSE;
    v_faultCode := 0;
    v_goto := v_state;
    v_hasSetWeldQualified := FALSE;
    v_hasSetHeld := FALSE;
    v_setWeldQualified := FALSE;
    v_setHeld := FALSE;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND DriveReady AND NOT DriveAlarm AND HeadHome AND NOT HeadContact AND SpinStopped AND NOT SpinAtSpeed AND ClampOpen AND NOT ClampClosed)
            AND (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38)
            AND (EnergyJ = EnergyJ AND EnergyJ <= 3.4028234663852886e38 AND EnergyJ >= -3.4028234663852886e38)
            AND (CollapseMm = CollapseMm AND CollapseMm <= 3.4028234663852886e38 AND CollapseMm >= -3.4028234663852886e38)
            AND (AngleDeg = AngleDeg AND AngleDeg <= 3.4028234663852886e38 AND AngleDeg >= -3.4028234663852886e38);
        IF ResetCmd AND v_resetGuard THEN
            v_weldQualified := FALSE;
            v_held := FALSE;
            v_error := 0;
            v_goto := 0;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_fault := TRUE;
            v_faultCode := 1;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_fault := TRUE;
            v_faultCode := 2;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_fault := TRUE;
            v_faultCode := 3;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_fault := TRUE;
            v_faultCode := 4;
        ELSIF NOT (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38) THEN
            v_fault := TRUE;
            v_faultCode := 900;
        ELSIF NOT (EnergyJ = EnergyJ AND EnergyJ <= 3.4028234663852886e38 AND EnergyJ >= -3.4028234663852886e38) THEN
            v_fault := TRUE;
            v_faultCode := 901;
        ELSIF NOT (CollapseMm = CollapseMm AND CollapseMm <= 3.4028234663852886e38 AND CollapseMm >= -3.4028234663852886e38) THEN
            v_fault := TRUE;
            v_faultCode := 902;
        ELSIF NOT (AngleDeg = AngleDeg AND AngleDeg <= 3.4028234663852886e38 AND AngleDeg >= -3.4028234663852886e38) THEN
            v_fault := TRUE;
            v_faultCode := 903;
        ELSIF DriveAlarm OR NOT DriveReady THEN
            v_fault := TRUE;
            v_faultCode := 5;
        ELSIF ClampOpen AND ClampClosed THEN
            v_fault := TRUE;
            v_faultCode := 10;
        ELSIF HeadHome AND HeadContact THEN
            v_fault := TRUE;
            v_faultCode := 11;
        ELSIF SpinAtSpeed AND SpinStopped THEN
            v_fault := TRUE;
            v_faultCode := 12;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND NOT ClampClosed THEN
            v_fault := TRUE;
            v_faultCode := 13;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND NOT WorkpiecePresent THEN
            v_fault := TRUE;
            v_faultCode := 14;
        ELSIF ((v_state = 10) OR (v_state = 20)) AND NOT HeadHome THEN
            v_fault := TRUE;
            v_faultCode := 15;
        ELSIF ((v_state = 30) OR (v_state = 40)) AND NOT SpinAtSpeed THEN
            v_fault := TRUE;
            v_faultCode := 16;
        ELSIF ((v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND (NOT HeadContact OR ForceN < 150.0) THEN
            v_fault := TRUE;
            v_faultCode := 17;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND NOT SpinStopped THEN
            v_fault := TRUE;
            v_faultCode := 18;
        ELSIF v_state = 60 AND (NOT OrientationDone OR AngleDeg < 119.0 OR AngleDeg > 121.0) THEN
            v_fault := TRUE;
            v_faultCode := 19;
        ELSIF ForceN > 400.0 OR CollapseMm > 0.8 THEN
            v_fault := TRUE;
            v_faultCode := 20;
        ELSIF ForceN < 0.0 OR EnergyJ < 0.0 OR CollapseMm < 0.0 OR AngleDeg < 0.0 OR AngleDeg >= 360.0 THEN
            v_fault := TRUE;
            v_faultCode := 21;
        END_IF;

        IF NOT v_fault THEN
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND HeadHome AND SpinStopped THEN
                        v_goto := 10;
                        v_hasSetWeldQualified := TRUE;
                        v_setWeldQualified := FALSE;
                        v_hasSetHeld := TRUE;
                        v_setHeld := FALSE;
                    END_IF;
                10:
                    IF ClampClosed THEN
                        v_goto := 20;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF SpinAtSpeed AND EnergyJ = 0.0 THEN
                        v_goto := 30;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF HeadContact AND ForceN >= 200.0 THEN
                        v_goto := 40;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF EnergyJ >= 600.0 AND CollapseMm >= 0.3 AND CollapseMm <= 0.6 THEN
                        v_goto := 50;
                        v_hasSetWeldQualified := TRUE;
                        v_setWeldQualified := TRUE;
                    ELSIF EnergyJ >= 600.0 OR v_elapsedMs >= 4000 THEN
                        v_goto := 50;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 140;
                    END_IF;
                50:
                    IF SpinStopped AND OrientationDone AND AngleDeg >= 119.0 AND AngleDeg <= 121.0 THEN
                        v_goto := 60;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 150;
                    END_IF;
                60:
                    IF v_elapsedMs >= 600 THEN
                        v_goto := 70;
                        v_hasSetHeld := TRUE;
                        v_setHeld := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 160;
                    END_IF;
                70:
                    IF HeadHome THEN
                        v_goto := 80;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 170;
                    END_IF;
                80:
                    IF ClampOpen AND v_weldQualified AND v_held THEN
                        v_goto := 90;
                    ELSIF ClampOpen THEN
                        v_goto := 91;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 180;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_goto := 0;
                    END_IF;
                91:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_goto := 0;
                    END_IF;
            END_CASE;
        END_IF;

        IF v_fault THEN
            v_goto := 999;
            v_error := v_faultCode;
        END_IF;
    END_IF;

    IF v_goto <> v_state THEN
        v_state := v_goto;
        v_elapsedMs := 0;
        IF v_state = 90 THEN
            v_goodCount := v_goodCount + 1;
        END_IF;
        IF v_state = 91 THEN
            v_rejectCount := v_rejectCount + 1;
        END_IF;
    END_IF;

    IF v_hasSetWeldQualified THEN
        v_weldQualified := v_setWeldQualified;
    END_IF;
    IF v_hasSetHeld THEN
        v_held := v_setHeld;
    END_IF;

    StateCode := v_state;
    Busy := ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999));
    CycleDone := ((v_state = 90) OR (v_state = 91));
    Fault := (v_state = 999);
    FaultCode := v_error;
    GoodCount := v_goodCount;
    RejectCount := v_rejectCount;
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70));
    ClampOpenCmd := (v_state = 80 AND HeadHome AND SpinStopped);
    ApproachCmd := (v_state = 30 AND SpinAtSpeed AND ClampClosed AND WorkpiecePresent);
    RetractCmd := (v_state = 70 AND SpinStopped);
    SpinRunCmd := ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND ClampClosed AND WorkpiecePresent;
    OrientStopCmd := (v_state = 50);
    ForceHoldCmd := ((v_state = 40) OR (v_state = 50) OR (v_state = 60));
    EnergyReset := (v_state = 20);
    AbortCmd := (v_state = 999);
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);

END_FUNCTION_BLOCK