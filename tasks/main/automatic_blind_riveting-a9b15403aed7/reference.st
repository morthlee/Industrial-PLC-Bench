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
    HoleAligned : BOOL;
    ToolHome : BOOL;
    ToolAtWork : BOOL;
    NoseClosed : BOOL;
    RivetPresent : BOOL;
    FeedReady : BOOL;
    FeedBusy : BOOL;
    FeedDone : BOOL;
    FeedAlarm : BOOL;
    RivetStock : BOOL;
    SetReady : BOOL;
    SetBusy : BOOL;
    SetDone : BOOL;
    SetAlarm : BOOL;
    PullHome : BOOL;
    MandrelBroken : BOOL;
    CurveOK : BOOL;
    VacuumReady : BOOL;
    VacuumFlow : BOOL;
    TubeClear : BOOL;
    BinFull : BOOL;
    SpentSeen : BOOL;
    ActiveProfile : DINT;
    ContactForceN : REAL;
    PeakForceN : REAL;
    SetStrokeMm : REAL;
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
    ToolAdvanceCmd : BOOL;
    ToolRetractCmd : BOOL;
    FeedCmd : BOOL;
    FeedAck : BOOL;
    SetExecute : BOOL;
    SetAbort : BOOL;
    SetAck : BOOL;
    VacuumCmd : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    ProfileRequest : DINT;
END_VAR
VAR
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_loaded : BOOL;
    v_qualified : BOOL;
    v_rejectLatched : BOOL;
    v_mandrelCollected : BOOL;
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
        v_resetGuard := (SafetyOK AND AirOK AND ToolHome AND NOT ToolAtWork AND ClampOpen AND NOT ClampClosed AND PullHome AND NOT SetBusy AND NOT SetAlarm AND NOT FeedBusy AND NOT FeedAlarm AND TubeClear AND NOT BinFull AND VacuumReady)
            AND (ContactForceN = ContactForceN AND ContactForceN <= 3.4028234663852886e38 AND ContactForceN >= -3.4028234663852886e38)
            AND (PeakForceN = PeakForceN AND PeakForceN <= 3.4028234663852886e38 AND PeakForceN >= -3.4028234663852886e38)
            AND (SetStrokeMm = SetStrokeMm AND SetStrokeMm <= 3.4028234663852886e38 AND SetStrokeMm >= -3.4028234663852886e38);
        IF ResetCmd AND v_resetGuard THEN
            v_loaded := FALSE;
            v_qualified := FALSE;
            v_rejectLatched := FALSE;
            v_mandrelCollected := FALSE;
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
        ELSIF NOT (ContactForceN = ContactForceN AND ContactForceN <= 3.4028234663852886e38 AND ContactForceN >= -3.4028234663852886e38) THEN
            v_error := 900;
            v_state := 999;
        ELSIF NOT (PeakForceN = PeakForceN AND PeakForceN <= 3.4028234663852886e38 AND PeakForceN >= -3.4028234663852886e38) THEN
            v_error := 901;
            v_state := 999;
        ELSIF NOT (SetStrokeMm = SetStrokeMm AND SetStrokeMm <= 3.4028234663852886e38 AND SetStrokeMm >= -3.4028234663852886e38) THEN
            v_error := 902;
            v_state := 999;
        ELSIF NOT AirOK THEN
            v_error := 5;
            v_state := 999;
        ELSIF ClampClosed AND ClampOpen THEN
            v_error := 6;
            v_state := 999;
        ELSIF ToolHome AND ToolAtWork THEN
            v_error := 7;
            v_state := 999;
        ELSIF FeedAlarm OR SetAlarm THEN
            v_error := 8;
            v_state := 999;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT ClampClosed THEN
            v_error := 9;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT WorkpiecePresent THEN
            v_error := 10;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45)) AND NOT HoleAligned THEN
            v_error := 11;
            v_state := 999;
        ELSIF ((v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45)) AND (NOT RivetPresent OR NOT NoseClosed) THEN
            v_error := 12;
            v_state := 999;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 26)) AND NOT ToolHome THEN
            v_error := 13;
            v_state := 999;
        ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT ToolAtWork THEN
            v_error := 14;
            v_state := 999;
        ELSIF ((v_state = 45) OR (v_state = 50)) AND NOT (ContactForceN >= 80.0 AND ContactForceN <= 120.0) THEN
            v_error := 15;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND (NOT VacuumReady OR BinFull OR NOT TubeClear) THEN
            v_error := 16;
            v_state := 999;
        ELSIF ((v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT VacuumFlow THEN
            v_error := 17;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45)) AND SpentSeen THEN
            v_error := 18;
            v_state := 999;
        ELSIF v_state = 20 AND FeedDone THEN
            v_error := 19;
            v_state := 999;
        ELSIF v_state = 25 AND NOT FeedBusy AND NOT FeedDone THEN
            v_error := 20;
            v_state := 999;
        ELSIF v_state = 45 AND (SetDone OR MandrelBroken) THEN
            v_error := 21;
            v_state := 999;
        ELSIF v_state = 50 AND NOT SetBusy AND NOT SetDone THEN
            v_error := 22;
            v_state := 999;
        ELSIF ((v_state = 45) OR (v_state = 50)) AND (SetBusy OR SetDone) AND ActiveProfile <> 1 THEN
            v_error := 23;
            v_state := 999;
        ELSIF ((v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND SpentSeen AND NOT MandrelBroken THEN
            v_error := 24;
            v_state := 999;
        ELSIF ContactForceN < 0.0 OR PeakForceN < 0.0 OR SetStrokeMm < 0.0 THEN
            v_error := 25;
            v_state := 999;
        ELSIF PeakForceN > 6000.0 OR SetStrokeMm > 8.0 THEN
            v_error := 26;
            v_state := 999;
        ELSIF v_state = 50 AND SetDone AND NOT SetBusy AND NOT MandrelBroken THEN
            v_error := 27;
            v_state := 999;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolHome AND HoleAligned AND FeedReady AND NOT FeedBusy AND NOT FeedDone AND RivetStock AND NOT RivetPresent AND VacuumReady AND TubeClear AND NOT BinFull AND SetReady AND NOT SetBusy AND NOT SetDone AND PullHome AND NOT MandrelBroken AND NOT SpentSeen THEN
                        v_state := 10;
                        v_loaded := FALSE;
                        v_qualified := FALSE;
                        v_rejectLatched := FALSE;
                        v_mandrelCollected := FALSE;
                    END_IF;
                10:
                    IF ClampClosed THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF FeedBusy THEN
                        v_state := 25;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                25:
                    IF FeedDone AND NOT FeedBusy AND RivetPresent AND NoseClosed THEN
                        v_state := 26;
                        v_loaded := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 125;
                    END_IF;
                26:
                    IF FeedReady AND NOT FeedBusy AND NOT FeedDone THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 126;
                    END_IF;
                30:
                    IF ToolAtWork THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF ContactForceN >= 80.0 AND ContactForceN <= 120.0 AND SetReady AND NOT SetBusy AND NOT SetDone AND PullHome AND NOT MandrelBroken AND NOT SpentSeen THEN
                        v_state := 45;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                45:
                    IF SetBusy THEN
                        v_state := 50;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 145;
                    END_IF;
                50:
                    IF SpentSeen AND MandrelBroken AND NOT v_mandrelCollected THEN
                        v_mandrelCollected := TRUE;
                    ELSIF SetDone AND NOT SetBusy AND MandrelBroken AND CurveOK AND PeakForceN >= 3000.0 AND PeakForceN <= 5000.0 AND SetStrokeMm >= 3.0 AND SetStrokeMm <= 5.0 THEN
                        v_state := 55;
                        v_qualified := TRUE;
                    ELSIF SetDone AND NOT SetBusy AND MandrelBroken THEN
                        v_state := 55;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                55:
                    IF SpentSeen AND MandrelBroken AND NOT v_mandrelCollected THEN
                        v_mandrelCollected := TRUE;
                    ELSIF PullHome AND NOT SetBusy THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 155;
                    END_IF;
                60:
                    IF SpentSeen AND MandrelBroken AND NOT v_mandrelCollected THEN
                        v_mandrelCollected := TRUE;
                    ELSIF v_mandrelCollected AND PullHome AND NOT SetBusy THEN
                        v_state := 65;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                65:
                    IF ToolHome THEN
                        v_state := 70;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 165;
                    END_IF;
                70:
                    IF ClampOpen AND v_loaded AND v_qualified AND v_mandrelCollected AND NOT v_rejectLatched THEN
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65));
    ClampOpenCmd := (v_state = 70) AND ToolHome AND PullHome AND NOT SetBusy AND v_mandrelCollected;
    ToolAdvanceCmd := (v_state = 30);
    ToolRetractCmd := (v_state = 65) AND PullHome AND NOT SetBusy AND v_mandrelCollected;
    FeedCmd := (v_state = 20) AND ToolHome AND PullHome;
    FeedAck := (v_state = 26) OR (CycleAck AND ((v_state = 0) OR (v_state = 90) OR (v_state = 91)));
    SetExecute := (v_state = 45);
    SetAbort := (v_state = 999);
    SetAck := CycleAck AND ((v_state = 0) OR (v_state = 90) OR (v_state = 91)) AND PullHome AND NOT SetBusy;
    VacuumCmd := ((v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 999));
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    IF (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) THEN
        ProfileRequest := 1;
    ELSE
        ProfileRequest := 0;
    END_IF;
END_FUNCTION_BLOCK