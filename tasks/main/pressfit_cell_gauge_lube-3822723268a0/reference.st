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
    RamTop : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    PositionMm : REAL;
    ForceN : REAL;
    InsertStaged : BOOL;
    InsertAtPress : BOOL;
    LoaderHome : BOOL;
    LoaderReady : BOOL;
    LoaderBusy : BOOL;
    LoaderDone : BOOL;
    LoaderAlarm : BOOL;
    PairGaugeHome : BOOL;
    PairGaugeSeated : BOOL;
    PairGaugeDone : BOOL;
    InterferenceMm : REAL;
    OilNozzleHome : BOOL;
    OilNozzleAtPart : BOOL;
    DoseReady : BOOL;
    DoseBusy : BOOL;
    DoseDone : BOOL;
    DoseAlarm : BOOL;
    TankOK : BOOL;
    DeliveredMl : REAL;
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
    ForceModeCmd : BOOL;
    RetractCmd : BOOL;
    ForceSetpointN : REAL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    LoadExecute : BOOL;
    LoadAck : BOOL;
    LoadAbort : BOOL;
    PairGaugeInsertCmd : BOOL;
    PairGaugeMeasureCmd : BOOL;
    PairGaugeRetractCmd : BOOL;
    OilNozzleExtendCmd : BOOL;
    DoseExecute : BOOL;
    DoseAck : BOOL;
    OilNozzleRetractCmd : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_rejectLatched : BOOL := FALSE;
    v_loaded : BOOL := FALSE;
    v_pairOK : BOOL := FALSE;
    v_lubed : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_resetGuard := (SafetyOK AND AirOK AND RamTop AND DriveReady AND NOT DriveAlarm AND ClampOpen AND NOT ClampClosed AND LoaderHome AND NOT LoaderBusy AND NOT LoaderDone AND NOT LoaderAlarm AND PairGaugeHome AND NOT PairGaugeSeated AND NOT PairGaugeDone AND OilNozzleHome AND NOT OilNozzleAtPart AND DoseReady AND NOT DoseBusy AND NOT DoseDone AND NOT DoseAlarm AND TankOK) AND (PositionMm = PositionMm AND PositionMm <= 3.4028234663852886e38 AND PositionMm >= -3.4028234663852886e38) AND (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38) AND (InterferenceMm = InterferenceMm AND InterferenceMm <= 3.4028234663852886e38 AND InterferenceMm >= -3.4028234663852886e38) AND (DeliveredMl = DeliveredMl AND DeliveredMl <= 3.4028234663852886e38 AND DeliveredMl >= -3.4028234663852886e38);

    IF v_state = 999 THEN
        IF ResetCmd AND v_resetGuard THEN
            v_rejectLatched := FALSE;
            v_loaded := FALSE;
            v_pairOK := FALSE;
            v_lubed := FALSE;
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
        ELSIF NOT (PositionMm = PositionMm AND PositionMm <= 3.4028234663852886e38 AND PositionMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (InterferenceMm = InterferenceMm AND InterferenceMm <= 3.4028234663852886e38 AND InterferenceMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT (DeliveredMl = DeliveredMl AND DeliveredMl <= 3.4028234663852886e38 AND DeliveredMl >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 903;
        ELSIF NOT AirOK THEN
            v_state := 999;
            v_error := 5;
        ELSIF ClampClosed AND ClampOpen THEN
            v_state := 999;
            v_error := 6;
        ELSIF DriveAlarm THEN
            v_state := 999;
            v_error := 30;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND NOT ClampClosed THEN
            v_state := 999;
            v_error := 31;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND NOT WorkpiecePresent THEN
            v_state := 999;
            v_error := 32;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND (ForceN > 1000.0) THEN
            v_state := 999;
            v_error := 33;
        ELSIF (NOT LoaderReady) OR LoaderAlarm THEN
            v_state := 999;
            v_error := 70;
        ELSIF LoaderBusy AND LoaderDone THEN
            v_state := 999;
            v_error := 71;
        ELSIF (v_state = 17) AND NOT LoaderBusy AND NOT LoaderDone THEN
            v_state := 999;
            v_error := 72;
        ELSIF PairGaugeHome AND PairGaugeSeated THEN
            v_state := 999;
            v_error := 73;
        ELSIF (v_state = 12) AND NOT PairGaugeSeated THEN
            v_state := 999;
            v_error := 74;
        ELSIF ((v_state = 10) OR (v_state = 11)) AND PairGaugeDone THEN
            v_state := 999;
            v_error := 75;
        ELSIF (NOT TankOK) OR (NOT DoseReady) OR DoseAlarm THEN
            v_state := 999;
            v_error := 76;
        ELSIF ((OilNozzleHome AND OilNozzleAtPart) OR (DoseBusy AND DoseDone)) THEN
            v_state := 999;
            v_error := 77;
        ELSIF ((v_state = 102) OR (v_state = 103) OR (v_state = 104)) AND NOT OilNozzleAtPart THEN
            v_state := 999;
            v_error := 78;
        ELSIF ((v_state = 10) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 101) OR (v_state = 102)) AND DoseDone THEN
            v_state := 999;
            v_error := 79;
        ELSIF (v_state = 103) AND NOT DoseBusy AND NOT DoseDone THEN
            v_state := 999;
            v_error := 80;
        ELSIF DoseBusy AND ((v_state <> 102) AND (v_state <> 103) AND (v_state <> 104)) THEN
            v_state := 999;
            v_error := 94;
        ELSIF DeliveredMl < 0.0 THEN
            v_state := 999;
            v_error := 81;
        ELSIF ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105)) AND NOT WorkpiecePresent THEN
            v_state := 999;
            v_error := 82;
        ELSIF ((v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105)) AND NOT ClampClosed THEN
            v_state := 999;
            v_error := 83;
        ELSIF ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105)) AND NOT RamTop THEN
            v_state := 999;
            v_error := 84;
        ELSIF ((v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105) OR (v_state = 10) OR (v_state = 16)) AND NOT InsertStaged THEN
            v_state := 999;
            v_error := 85;
        ELSIF ((v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105) OR (v_state = 10) OR (v_state = 16)) AND LoaderDone THEN
            v_state := 999;
            v_error := 86;
        ELSIF ((v_state = 18) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND NOT InsertAtPress THEN
            v_state := 999;
            v_error := 87;
        ELSIF ((v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105) OR (v_state = 10) OR (v_state = 18) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND ((NOT LoaderHome) OR LoaderBusy) THEN
            v_state := 999;
            v_error := 88;
        ELSIF ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND NOT PairGaugeHome THEN
            v_state := 999;
            v_error := 89;
        ELSIF ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND NOT OilNozzleHome THEN
            v_state := 999;
            v_error := 92;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND RamTop AND DriveReady AND NOT DriveAlarm AND InsertStaged AND NOT InsertAtPress AND LoaderReady AND LoaderHome AND NOT LoaderBusy AND NOT LoaderDone AND NOT LoaderAlarm AND PairGaugeHome AND NOT PairGaugeSeated AND NOT PairGaugeDone AND OilNozzleHome AND NOT OilNozzleAtPart AND DoseReady AND NOT DoseBusy AND NOT DoseDone AND NOT DoseAlarm AND TankOK THEN
                        v_state := 10;
                        v_rejectLatched := FALSE;
                        v_loaded := FALSE;
                        v_pairOK := FALSE;
                        v_lubed := FALSE;
                    END_IF;
                10:
                    IF ClampClosed THEN
                        v_state := 11;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                11:
                    IF PairGaugeSeated AND NOT PairGaugeDone THEN
                        v_state := 12;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 111;
                    END_IF;
                12:
                    IF PairGaugeDone AND (InterferenceMm >= 0.015) AND (InterferenceMm <= 0.035) THEN
                        v_state := 13;
                        v_pairOK := TRUE;
                    ELSIF PairGaugeDone THEN
                        v_state := 13;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 112;
                    END_IF;
                13:
                    IF PairGaugeHome AND NOT PairGaugeDone AND v_rejectLatched THEN
                        v_state := 60;
                    ELSIF PairGaugeHome AND NOT PairGaugeDone AND v_pairOK THEN
                        v_state := 101;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 113;
                    END_IF;
                101:
                    IF OilNozzleAtPart THEN
                        v_state := 102;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 201;
                    END_IF;
                102:
                    IF DoseBusy THEN
                        v_state := 103;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 202;
                    END_IF;
                103:
                    IF DoseDone AND NOT DoseBusy AND (DeliveredMl >= 0.08) AND (DeliveredMl <= 0.12) THEN
                        v_state := 104;
                        v_lubed := TRUE;
                    ELSIF DoseDone AND NOT DoseBusy THEN
                        v_state := 104;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 203;
                    END_IF;
                104:
                    IF NOT DoseDone AND NOT DoseBusy THEN
                        v_state := 105;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 204;
                    END_IF;
                105:
                    IF OilNozzleHome AND v_rejectLatched THEN
                        v_state := 60;
                    ELSIF OilNozzleHome AND v_lubed THEN
                        v_state := 16;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 205;
                    END_IF;
                16:
                    IF LoaderBusy THEN
                        v_state := 17;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 116;
                    END_IF;
                17:
                    IF LoaderDone AND NOT LoaderBusy AND LoaderHome AND InsertAtPress THEN
                        v_state := 18;
                        v_loaded := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 117;
                    END_IF;
                18:
                    IF NOT LoaderDone AND LoaderHome AND InsertAtPress THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 118;
                    END_IF;
                20:
                    IF PositionMm >= 2.0 THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF PositionMm > 5.2 THEN
                        v_state := 50;
                        v_rejectLatched := TRUE;
                    ELSIF (PositionMm >= 4.8) AND (ForceN >= 800.0) THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF (ForceN < 800.0) OR (PositionMm < 4.8) OR (PositionMm > 5.2) THEN
                        v_state := 50;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 300 THEN
                        v_state := 50;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                50:
                    IF RamTop THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                60:
                    IF ClampOpen AND NOT v_rejectLatched THEN
                        v_state := 90;
                    ELSIF ClampOpen AND v_rejectLatched THEN
                        v_state := 91;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 160;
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

    ClampCloseCmd := ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50));
    ClampOpenCmd := (v_state = 60) AND RamTop AND LoaderHome AND NOT LoaderBusy AND PairGaugeHome AND OilNozzleHome;
    ApproachCmd := (v_state = 20);
    ForceModeCmd := ((v_state = 30) OR (v_state = 40));
    RetractCmd := (v_state = 50);
    IF (v_state = 30) OR (v_state = 40) THEN
        ForceSetpointN := 900.0;
    ELSE
        ForceSetpointN := 0.0;
    END_IF;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    LoadExecute := (v_state = 16) AND PairGaugeHome AND OilNozzleHome AND RamTop AND ClampClosed AND InsertStaged;
    LoadAck := (v_state = 18);
    LoadAbort := (v_state = 999);
    PairGaugeInsertCmd := (v_state = 11) AND RamTop AND ClampClosed AND InsertStaged AND LoaderHome;
    PairGaugeMeasureCmd := (v_state = 12) AND PairGaugeSeated AND RamTop AND InsertStaged;
    PairGaugeRetractCmd := (v_state = 13) AND RamTop AND LoaderHome;
    OilNozzleExtendCmd := (v_state = 101) AND RamTop AND ClampClosed AND InsertStaged AND LoaderHome;
    DoseExecute := (v_state = 102) AND OilNozzleAtPart AND InsertStaged;
    DoseAck := (v_state = 104);
    OilNozzleRetractCmd := (v_state = 105) AND NOT DoseBusy AND RamTop AND LoaderHome;

END_FUNCTION_BLOCK