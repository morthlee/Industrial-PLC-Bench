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
    ProbeHome : BOOL;
    ProbeContact : BOOL;
    ProbeDone : BOOL;
    FinalDepthMm : REAL;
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
    ProbeDownCmd : BOOL;
    MeasureCmd : BOOL;
    ProbeUpCmd : BOOL;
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
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_Error : DINT;
    v_RejectLatched : BOOL;
    v_PostDepthOK : BOOL;
    v_Loaded : BOOL;
    v_PairOK : BOOL;
    v_Lubed : BOOL;
    v_startEdge : BOOL;
    v_oldState : DINT;
    fb_edge : User_RisingEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    IF v_state = 999 THEN
        IF ResetCmd AND (SafetyOK AND AirOK AND RamTop AND DriveReady AND NOT DriveAlarm AND ClampOpen AND NOT ClampClosed AND ProbeHome AND NOT ProbeContact AND NOT ProbeDone AND LoaderHome AND NOT LoaderBusy AND NOT LoaderDone AND NOT LoaderAlarm AND PairGaugeHome AND NOT PairGaugeSeated AND NOT PairGaugeDone AND OilNozzleHome AND NOT OilNozzleAtPart AND DoseReady AND NOT DoseBusy AND NOT DoseDone AND NOT DoseAlarm AND TankOK) AND (PositionMm = PositionMm AND PositionMm <= 3.4028234663852886e38 AND PositionMm >= -3.4028234663852886e38) AND (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38) AND (FinalDepthMm = FinalDepthMm AND FinalDepthMm <= 3.4028234663852886e38 AND FinalDepthMm >= -3.4028234663852886e38) AND (InterferenceMm = InterferenceMm AND InterferenceMm <= 3.4028234663852886e38 AND InterferenceMm >= -3.4028234663852886e38) AND (DeliveredMl = DeliveredMl AND DeliveredMl <= 3.4028234663852886e38 AND DeliveredMl >= -3.4028234663852886e38) THEN
            v_RejectLatched := FALSE;
            v_PostDepthOK := FALSE;
            v_Loaded := FALSE;
            v_PairOK := FALSE;
            v_Lubed := FALSE;
            v_state := 0;
            v_Error := 0;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_state := 999;
            v_Error := 1;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_state := 999;
            v_Error := 2;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_state := 999;
            v_Error := 3;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_state := 999;
            v_Error := 4;
        ELSIF NOT (PositionMm = PositionMm AND PositionMm <= 3.4028234663852886e38 AND PositionMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_Error := 900;
        ELSIF NOT (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_Error := 901;
        ELSIF NOT (FinalDepthMm = FinalDepthMm AND FinalDepthMm <= 3.4028234663852886e38 AND FinalDepthMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_Error := 902;
        ELSIF NOT (InterferenceMm = InterferenceMm AND InterferenceMm <= 3.4028234663852886e38 AND InterferenceMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_Error := 903;
        ELSIF NOT (DeliveredMl = DeliveredMl AND DeliveredMl <= 3.4028234663852886e38 AND DeliveredMl >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_Error := 904;
        ELSIF NOT AirOK THEN
            v_state := 999;
            v_Error := 5;
        ELSIF ClampClosed AND ClampOpen THEN
            v_state := 999;
            v_Error := 6;
        ELSIF DriveAlarm THEN
            v_state := 999;
            v_Error := 30;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND NOT ClampClosed THEN
            v_state := 999;
            v_Error := 31;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND NOT WorkpiecePresent THEN
            v_state := 999;
            v_Error := 32;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND (ForceN > 1000.0) THEN
            v_state := 999;
            v_Error := 33;
        ELSIF ProbeHome AND ProbeContact THEN
            v_state := 999;
            v_Error := 60;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 52) OR (v_state = 60)) AND NOT ProbeHome THEN
            v_state := 999;
            v_Error := 61;
        ELSIF ((v_state = 52) OR (v_state = 53) OR (v_state = 54) OR (v_state = 55) OR (v_state = 60)) AND NOT RamTop THEN
            v_state := 999;
            v_Error := 62;
        ELSIF ((v_state = 52) OR (v_state = 53) OR (v_state = 54) OR (v_state = 55)) AND (NOT ClampClosed OR NOT WorkpiecePresent) THEN
            v_state := 999;
            v_Error := 63;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 52) OR (v_state = 53)) AND ProbeDone THEN
            v_state := 999;
            v_Error := 64;
        ELSIF (v_state = 54) AND NOT ProbeContact THEN
            v_state := 999;
            v_Error := 65;
        ELSIF FinalDepthMm < 0.0 THEN
            v_state := 999;
            v_Error := 66;
        ELSIF NOT LoaderReady OR LoaderAlarm THEN
            v_state := 999;
            v_Error := 70;
        ELSIF LoaderBusy AND LoaderDone THEN
            v_state := 999;
            v_Error := 71;
        ELSIF (v_state = 17) AND NOT LoaderBusy AND NOT LoaderDone THEN
            v_state := 999;
            v_Error := 72;
        ELSIF PairGaugeHome AND PairGaugeSeated THEN
            v_state := 999;
            v_Error := 73;
        ELSIF (v_state = 12) AND NOT PairGaugeSeated THEN
            v_state := 999;
            v_Error := 74;
        ELSIF ((v_state = 10) OR (v_state = 11)) AND PairGaugeDone THEN
            v_state := 999;
            v_Error := 75;
        ELSIF NOT TankOK OR NOT DoseReady OR DoseAlarm THEN
            v_state := 999;
            v_Error := 76;
        ELSIF (OilNozzleHome AND OilNozzleAtPart) OR (DoseBusy AND DoseDone) THEN
            v_state := 999;
            v_Error := 77;
        ELSIF ((v_state = 102) OR (v_state = 103) OR (v_state = 104)) AND NOT OilNozzleAtPart THEN
            v_state := 999;
            v_Error := 78;
        ELSIF ((v_state = 10) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 101) OR (v_state = 102)) AND DoseDone THEN
            v_state := 999;
            v_Error := 79;
        ELSIF (v_state = 103) AND NOT DoseBusy AND NOT DoseDone THEN
            v_state := 999;
            v_Error := 80;
        ELSIF DoseBusy AND ((v_state <> 102) AND (v_state <> 103) AND (v_state <> 104)) THEN
            v_state := 999;
            v_Error := 94;
        ELSIF DeliveredMl < 0.0 THEN
            v_state := 999;
            v_Error := 81;
        ELSIF ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105)) AND NOT WorkpiecePresent THEN
            v_state := 999;
            v_Error := 82;
        ELSIF ((v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105)) AND NOT ClampClosed THEN
            v_state := 999;
            v_Error := 83;
        ELSIF ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105)) AND NOT RamTop THEN
            v_state := 999;
            v_Error := 84;
        ELSIF ((v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105) OR (v_state = 10) OR (v_state = 16)) AND NOT InsertStaged THEN
            v_state := 999;
            v_Error := 85;
        ELSIF ((v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105) OR (v_state = 10) OR (v_state = 16)) AND LoaderDone THEN
            v_state := 999;
            v_Error := 86;
        ELSIF ((v_state = 18) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 52) OR (v_state = 53) OR (v_state = 54) OR (v_state = 55)) AND NOT InsertAtPress THEN
            v_state := 999;
            v_Error := 87;
        ELSIF ((v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105) OR (v_state = 10) OR (v_state = 18) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 52) OR (v_state = 53) OR (v_state = 54) OR (v_state = 55) OR (v_state = 60)) AND (NOT LoaderHome OR LoaderBusy) THEN
            v_state := 999;
            v_Error := 88;
        ELSIF ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 52) OR (v_state = 53) OR (v_state = 54) OR (v_state = 55) OR (v_state = 60)) AND NOT PairGaugeHome THEN
            v_state := 999;
            v_Error := 89;
        ELSIF ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 52) OR (v_state = 53) OR (v_state = 54) OR (v_state = 55) OR (v_state = 60)) AND NOT OilNozzleHome THEN
            v_state := 999;
            v_Error := 92;
        ELSIF ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105)) AND (NOT ProbeHome OR ProbeDone) THEN
            v_state := 999;
            v_Error := 93;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND RamTop AND DriveReady AND NOT DriveAlarm AND ProbeHome AND NOT ProbeContact AND NOT ProbeDone AND InsertStaged AND NOT InsertAtPress AND LoaderReady AND LoaderHome AND NOT LoaderBusy AND NOT LoaderDone AND NOT LoaderAlarm AND PairGaugeHome AND NOT PairGaugeSeated AND NOT PairGaugeDone AND OilNozzleHome AND NOT OilNozzleAtPart AND DoseReady AND NOT DoseBusy AND NOT DoseDone AND NOT DoseAlarm AND TankOK THEN
                        v_state := 10;
                        v_RejectLatched := FALSE;
                        v_PostDepthOK := FALSE;
                        v_Loaded := FALSE;
                        v_PairOK := FALSE;
                        v_Lubed := FALSE;
                    END_IF;
                10:
                    IF ClampClosed THEN
                        v_state := 11;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 110;
                    END_IF;
                11:
                    IF PairGaugeSeated AND NOT PairGaugeDone THEN
                        v_state := 12;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 111;
                    END_IF;
                12:
                    IF PairGaugeDone AND (InterferenceMm >= 0.015) AND (InterferenceMm <= 0.035) THEN
                        v_state := 13;
                        v_PairOK := TRUE;
                    ELSIF PairGaugeDone THEN
                        v_state := 13;
                        v_RejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 112;
                    END_IF;
                13:
                    IF PairGaugeHome AND NOT PairGaugeDone AND v_RejectLatched THEN
                        v_state := 60;
                    ELSIF PairGaugeHome AND NOT PairGaugeDone AND v_PairOK THEN
                        v_state := 101;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 113;
                    END_IF;
                16:
                    IF LoaderBusy THEN
                        v_state := 17;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 116;
                    END_IF;
                17:
                    IF LoaderDone AND NOT LoaderBusy AND LoaderHome AND InsertAtPress THEN
                        v_state := 18;
                        v_Loaded := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 117;
                    END_IF;
                18:
                    IF NOT LoaderDone AND LoaderHome AND InsertAtPress THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 118;
                    END_IF;
                20:
                    IF PositionMm >= 2.0 THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 120;
                    END_IF;
                30:
                    IF PositionMm > 5.2 THEN
                        v_state := 50;
                        v_RejectLatched := TRUE;
                    ELSIF (PositionMm >= 4.8) AND (ForceN >= 800.0) THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 130;
                    END_IF;
                40:
                    IF (ForceN < 800.0) OR (PositionMm < 4.8) OR (PositionMm > 5.2) THEN
                        v_state := 50;
                        v_RejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 300 THEN
                        v_state := 50;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 140;
                    END_IF;
                50:
                    IF RamTop AND v_RejectLatched THEN
                        v_state := 60;
                    ELSIF RamTop THEN
                        v_state := 52;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 150;
                    END_IF;
                52:
                    IF v_elapsedMs >= 200 THEN
                        v_state := 53;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 152;
                    END_IF;
                53:
                    IF ProbeContact AND NOT ProbeDone THEN
                        v_state := 54;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 153;
                    END_IF;
                54:
                    IF ProbeDone AND (FinalDepthMm >= 4.8) AND (FinalDepthMm <= 5.2) THEN
                        v_state := 55;
                        v_PostDepthOK := TRUE;
                    ELSIF ProbeDone THEN
                        v_state := 55;
                        v_RejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 154;
                    END_IF;
                55:
                    IF ProbeHome AND NOT ProbeDone THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 155;
                    END_IF;
                60:
                    IF ClampOpen AND v_PostDepthOK AND NOT v_RejectLatched THEN
                        v_state := 90;
                    ELSIF ClampOpen AND v_RejectLatched THEN
                        v_state := 91;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 160;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_state := 0;
                    END_IF;
                91:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_state := 0;
                    END_IF;
                101:
                    IF OilNozzleAtPart THEN
                        v_state := 102;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 201;
                    END_IF;
                102:
                    IF DoseBusy THEN
                        v_state := 103;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 202;
                    END_IF;
                103:
                    IF DoseDone AND NOT DoseBusy AND (DeliveredMl >= 0.08) AND (DeliveredMl <= 0.12) THEN
                        v_state := 104;
                        v_Lubed := TRUE;
                    ELSIF DoseDone AND NOT DoseBusy THEN
                        v_state := 104;
                        v_RejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 203;
                    END_IF;
                104:
                    IF NOT DoseDone AND NOT DoseBusy THEN
                        v_state := 105;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 204;
                    END_IF;
                105:
                    IF OilNozzleHome AND v_RejectLatched THEN
                        v_state := 60;
                    ELSIF OilNozzleHome AND v_Lubed THEN
                        v_state := 16;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_Error := 205;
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
    FaultCode := v_Error;
    GoodCount := v_goodCount;
    RejectCount := v_rejectCount;

    ClampCloseCmd := ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 52) OR (v_state = 53) OR (v_state = 54) OR (v_state = 55));
    ClampOpenCmd := (v_state = 60) AND RamTop AND ProbeHome AND LoaderHome AND NOT LoaderBusy AND PairGaugeHome AND OilNozzleHome;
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
    ProbeDownCmd := (v_state = 53) AND RamTop AND ClampClosed AND WorkpiecePresent;
    MeasureCmd := (v_state = 54) AND RamTop AND ProbeContact AND ClampClosed;
    ProbeUpCmd := (v_state = 55) AND RamTop;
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