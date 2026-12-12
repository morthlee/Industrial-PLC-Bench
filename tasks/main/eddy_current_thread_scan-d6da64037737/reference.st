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
    ProbeHome : BOOL;
    AtEntry : BOOL;
    AtScanEnd : BOOL;
    AxisStopped : BOOL;
    AxisAlarm : BOOL;
    ProbeHealthy : BOOL;
    EncoderOK : BOOL;
    ReferenceValid : BOOL;
    AcqReady : BOOL;
    AcqBusy : BOOL;
    AcqDone : BOOL;
    AcqAlarm : BOOL;
    FullProfile : BOOL;
    ThreadOK : BOOL;
    ActiveProfile : DINT;
    PositionMm : REAL;
    ProfileSpanMm : REAL;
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
    MoveEntryCmd : BOOL;
    ScanAdvanceCmd : BOOL;
    ProbeReturnCmd : BOOL;
    AxisAbort : BOOL;
    AcqStart : BOOL;
    AcqFinish : BOOL;
    AcqAck : BOOL;
    AcqAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    ProfileRequest : DINT;
END_VAR
VAR
    v_state : DINT;
    v_error : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_measured : BOOL;
    v_qualified : BOOL;
    v_rejectLatched : BOOL;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_posValid : BOOL;
    v_spanValid : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_posValid := (PositionMm = PositionMm) AND (PositionMm <= 3.4028234663852886e38) AND (PositionMm >= -3.4028234663852886e38);
    v_spanValid := (ProfileSpanMm = ProfileSpanMm) AND (ProfileSpanMm <= 3.4028234663852886e38) AND (ProfileSpanMm >= -3.4028234663852886e38);

    v_resetGuard := (SafetyOK AND AirOK AND ProbeHome AND NOT AtEntry AND NOT AtScanEnd AND AxisStopped AND NOT AxisAlarm AND ProbeHealthy AND EncoderOK AND ReferenceValid AND NOT AcqAlarm AND ClampOpen AND NOT ClampClosed AND AcqReady AND NOT AcqBusy AND NOT AcqDone) AND v_posValid AND v_spanValid;

    IF v_state = 999 THEN
        IF ResetCmd AND v_resetGuard THEN
            v_measured := FALSE;
            v_qualified := FALSE;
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
        ELSIF NOT v_posValid THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT v_spanValid THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT AirOK THEN
            v_state := 999;
            v_error := 5;
        ELSIF ClampClosed AND ClampOpen THEN
            v_state := 999;
            v_error := 6;
        ELSIF (ProbeHome AND (AtEntry OR AtScanEnd)) OR (AtEntry AND AtScanEnd) THEN
            v_state := 999;
            v_error := 7;
        ELSIF AxisAlarm OR AcqAlarm OR NOT ProbeHealthy THEN
            v_state := 999;
            v_error := 8;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT ClampClosed THEN
            v_state := 999;
            v_error := 9;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT WorkpiecePresent THEN
            v_state := 999;
            v_error := 10;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND (NOT EncoderOK OR NOT ReferenceValid) THEN
            v_state := 999;
            v_error := 11;
        ELSIF AcqBusy AND AcqDone THEN
            v_state := 999;
            v_error := 12;
        ELSIF ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 999)) AND (AcqBusy OR AcqDone) THEN
            v_state := 999;
            v_error := 13;
        ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 40)) AND AcqDone THEN
            v_state := 999;
            v_error := 14;
        ELSIF ((v_state = 30) OR (v_state = 40)) AND NOT AcqBusy THEN
            v_state := 999;
            v_error := 15;
        ELSIF v_state = 45 AND NOT AcqBusy AND NOT AcqDone THEN
            v_state := 999;
            v_error := 16;
        ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45)) AND (AcqBusy OR AcqDone) AND ActiveProfile <> 1 THEN
            v_state := 999;
            v_error := 17;
        ELSIF v_state = 25 AND (NOT (AtEntry AND PositionMm >= 1.9 AND PositionMm <= 2.1) OR NOT AxisStopped) THEN
            v_state := 999;
            v_error := 18;
        ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND NOT (AtScanEnd AND PositionMm >= 11.9 AND PositionMm <= 12.1) THEN
            v_state := 999;
            v_error := 19;
        ELSIF ((v_state = 45) OR (v_state = 50) OR (v_state = 70)) AND NOT AxisStopped THEN
            v_state := 999;
            v_error := 20;
        ELSIF v_state = 60 AND NOT ProbeHome THEN
            v_state := 999;
            v_error := 21;
        ELSIF PositionMm < 0.0 OR PositionMm > 13.0 OR ProfileSpanMm < 0.0 THEN
            v_state := 999;
            v_error := 22;
        ELSIF ProbeHome AND PositionMm > 0.2 THEN
            v_state := 999;
            v_error := 23;
        ELSIF v_state = 20 AND AtEntry AND NOT (AtEntry AND PositionMm >= 1.9 AND PositionMm <= 2.1) THEN
            v_state := 999;
            v_error := 24;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ProbeHome AND AxisStopped AND EncoderOK AND ReferenceValid AND AcqReady AND NOT AcqBusy AND NOT AcqDone THEN
                        v_state := 10;
                        v_measured := FALSE;
                        v_qualified := FALSE;
                        v_rejectLatched := FALSE;
                    END_IF;
                10:
                    IF ClampClosed THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF AtEntry AND PositionMm >= 1.9 AND PositionMm <= 2.1 AND AxisStopped AND AcqReady AND NOT AcqBusy AND NOT AcqDone THEN
                        v_state := 25;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                25:
                    IF AcqBusy THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 125;
                    END_IF;
                30:
                    IF AtScanEnd AND PositionMm >= 11.9 AND PositionMm <= 12.1 THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF AxisStopped THEN
                        v_state := 45;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                45:
                    IF AcqDone AND NOT AcqBusy AND FullProfile AND ThreadOK AND ProfileSpanMm >= 9.9 AND ProfileSpanMm <= 10.1 THEN
                        v_state := 50;
                        v_measured := TRUE;
                        v_qualified := TRUE;
                    ELSIF AcqDone AND NOT AcqBusy THEN
                        v_state := 50;
                        v_measured := TRUE;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 145;
                    END_IF;
                50:
                    IF AcqReady AND NOT AcqBusy AND NOT AcqDone THEN
                        v_state := 55;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                55:
                    IF ProbeHome THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 155;
                    END_IF;
                60:
                    IF AxisStopped AND AcqReady AND NOT AcqBusy AND NOT AcqDone THEN
                        v_state := 70;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                70:
                    IF ClampOpen AND v_measured AND v_qualified AND NOT v_rejectLatched THEN
                        v_state := 90;
                    ELSIF ClampOpen THEN
                        v_state := 91;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 170;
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
    CycleDone := (v_state = 90) OR (v_state = 91);
    Fault := v_state = 999;
    FaultCode := v_error;
    GoodCount := v_goodCount;
    RejectCount := v_rejectCount;
    ClampCloseCmd := (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60);
    ClampOpenCmd := v_state = 70 AND ProbeHome AND AxisStopped AND NOT AcqBusy AND NOT AcqDone;
    MoveEntryCmd := v_state = 20 AND AcqReady AND NOT AcqBusy AND NOT AcqDone;
    ScanAdvanceCmd := v_state = 30 AND AcqBusy AND NOT AcqDone;
    ProbeReturnCmd := v_state = 55 AND AcqReady AND NOT AcqBusy AND NOT AcqDone;
    AxisAbort := v_state = 999;
    AcqStart := v_state = 25 AND AcqReady;
    AcqFinish := v_state = 45 AND AxisStopped AND AtScanEnd;
    AcqAck := v_state = 50 AND AxisStopped;
    AcqAbort := v_state = 999;
    IF (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) THEN
        ProfileRequest := 1;
    ELSE
        ProfileRequest := 0;
    END_IF;
    QualityOK := v_state = 90;
    QualityNOK := v_state = 91;
END_FUNCTION_BLOCK