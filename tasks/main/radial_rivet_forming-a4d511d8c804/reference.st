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
    NestOpen : BOOL;
    NestClosed : BOOL;
    ProbeHome : BOOL;
    ProbeContact : BOOL;
    HeadHome : BOOL;
    UnitReady : BOOL;
    UnitBusy : BOOL;
    UnitDone : BOOL;
    UnitStopped : BOOL;
    UnitAlarm : BOOL;
    ProtrusionMm : REAL;
    HeadHeightMm : REAL;
    PeakForceKN : REAL;
    FormTimeMs : DINT;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    LockNestCmd : BOOL;
    UnlockNestCmd : BOOL;
    ProbeDownCmd : BOOL;
    ProbeUpCmd : BOOL;
    FormExecute : BOOL;
    UnitAck : BOOL;
    UnitAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_protrusionOK : BOOL := FALSE;
    v_qualified : BOOL := FALSE;
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    fb_edge : User_RiseEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    IF v_state = 999 THEN
        IF ResetCmd AND (SafetyOK AND NOT UnitAlarm AND HeadHome AND UnitStopped AND NOT UnitBusy AND NOT UnitDone AND ProbeHome AND NOT ProbeContact AND NestOpen AND NOT NestClosed) AND (ProtrusionMm = ProtrusionMm AND ProtrusionMm <= 3.4028234663852886e38 AND ProtrusionMm >= -3.4028234663852886e38) AND (HeadHeightMm = HeadHeightMm AND HeadHeightMm <= 3.4028234663852886e38 AND HeadHeightMm >= -3.4028234663852886e38) AND (PeakForceKN = PeakForceKN AND PeakForceKN <= 3.4028234663852886e38 AND PeakForceKN >= -3.4028234663852886e38) THEN
            v_protrusionOK := FALSE;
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
        ELSIF NOT (ProtrusionMm = ProtrusionMm AND ProtrusionMm <= 3.4028234663852886e38 AND ProtrusionMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (HeadHeightMm = HeadHeightMm AND HeadHeightMm <= 3.4028234663852886e38 AND HeadHeightMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (PeakForceKN = PeakForceKN AND PeakForceKN <= 3.4028234663852886e38 AND PeakForceKN >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
        ELSIF UnitAlarm THEN
            v_state := 999;
            v_error := 5;
        ELSIF NestOpen AND NestClosed THEN
            v_state := 999;
            v_error := 10;
        ELSIF ProbeHome AND ProbeContact THEN
            v_state := 999;
            v_error := 11;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND NOT NestClosed THEN
            v_state := 999;
            v_error := 12;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND NOT WorkpiecePresent THEN
            v_state := 999;
            v_error := 13;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30)) AND (NOT HeadHome OR NOT UnitStopped OR UnitBusy) THEN
            v_state := 999;
            v_error := 14;
        ELSIF ((v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80)) AND NOT ProbeHome THEN
            v_state := 999;
            v_error := 15;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND UnitDone AND NOT UnitBusy THEN
            v_state := 999;
            v_error := 16;
        ELSIF v_state = 50 AND NOT UnitBusy AND NOT UnitDone THEN
            v_state := 999;
            v_error := 17;
        ELSIF ((v_state = 60) OR (v_state = 70) OR (v_state = 80)) AND UnitBusy THEN
            v_state := 999;
            v_error := 18;
        ELSIF (ProtrusionMm < 0.0) OR (HeadHeightMm < 0.0) OR (PeakForceKN < 0.0) OR (FormTimeMs < 0) THEN
            v_state := 999;
            v_error := 19;
        ELSIF PeakForceKN > 6.0 THEN
            v_state := 999;
            v_error := 20;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND NestOpen AND ProbeHome AND HeadHome AND UnitReady AND UnitStopped AND NOT UnitBusy AND NOT UnitDone THEN
                        v_protrusionOK := FALSE;
                        v_qualified := FALSE;
                        v_state := 10;
                    END_IF;
                10:
                    IF NestClosed THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF ProbeContact AND ProtrusionMm >= 5.0 AND ProtrusionMm <= 7.0 THEN
                        v_protrusionOK := TRUE;
                        v_state := 30;
                    ELSIF ProbeContact THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF ProbeHome AND v_protrusionOK THEN
                        v_state := 40;
                    ELSIF ProbeHome THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF UnitBusy THEN
                        v_state := 50;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                50:
                    IF UnitDone AND NOT UnitBusy AND HeadHeightMm >= 2.8 AND HeadHeightMm <= 3.2 AND PeakForceKN >= 3.0 AND PeakForceKN <= 5.0 AND FormTimeMs >= 300 AND FormTimeMs <= 1500 THEN
                        v_qualified := TRUE;
                        v_state := 60;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                60:
                    IF HeadHome AND UnitStopped THEN
                        v_state := 70;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                70:
                    IF NOT UnitDone AND HeadHome AND UnitStopped THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                80:
                    IF NestOpen AND v_qualified AND v_protrusionOK THEN
                        v_state := 90;
                    ELSIF NestOpen THEN
                        v_state := 91;
                    ELSIF v_elapsedMs >= 3000 THEN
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
        ELSIF v_state = 91 THEN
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
    LockNestCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70));
    UnlockNestCmd := (v_state = 80) AND ProbeHome AND HeadHome AND UnitStopped AND NOT UnitBusy;
    ProbeDownCmd := (v_state = 20) AND NestClosed AND HeadHome AND UnitStopped;
    ProbeUpCmd := (v_state = 30) AND HeadHome AND UnitStopped;
    FormExecute := (v_state = 40) AND v_protrusionOK AND ProbeHome AND NestClosed AND WorkpiecePresent;
    UnitAck := (v_state = 70) OR (CycleAck AND ((v_state = 0) OR (v_state = 90) OR (v_state = 91)));
    UnitAbort := (v_state = 999);
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);

END_FUNCTION_BLOCK