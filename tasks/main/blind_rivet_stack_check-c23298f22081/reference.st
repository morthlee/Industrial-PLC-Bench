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
    MeasureEnabled : BOOL;
    MeasureReady : BOOL;
    MeasureBusy : BOOL;
    MeasureDone : BOOL;
    MeasureAlarm : BOOL;
    ReferenceValid : BOOL;
    HeadPresent : BOOL;
    MeasureJob : DINT;
    StackThicknessMm : REAL;
    HeadHeightMm : REAL;
    HeadTiltDeg : REAL;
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
    MeasureExecute : BOOL;
    MeasureAck : BOOL;
    MeasureAbort : BOOL;
    MeasureRequest : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_loaded : BOOL := FALSE;
    v_qualified : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_mandrelCollected : BOOL := FALSE;
    v_stackQualified : BOOL := FALSE;
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    v_resetGuard : BOOL := FALSE;
    v_faultCode : DINT := 0;
    v_faultFound : BOOL := FALSE;
    v_transition : BOOL := FALSE;
    v_goto : DINT := 0;
    v_setLoaded : BOOL := FALSE;
    v_setQualified : BOOL := FALSE;
    v_setRejectLatched : BOOL := FALSE;
    v_setMandrelCollected : BOOL := FALSE;
    v_setStackQualified : BOOL := FALSE;
    v_hasSetLoaded : BOOL := FALSE;
    v_hasSetQualified : BOOL := FALSE;
    v_hasSetRejectLatched : BOOL := FALSE;
    v_hasSetMandrelCollected : BOOL := FALSE;
    v_hasSetStackQualified : BOOL := FALSE;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

v_resetGuard := (SafetyOK AND AirOK AND ToolHome AND NOT ToolAtWork AND ClampOpen AND NOT ClampClosed AND PullHome AND NOT SetBusy AND NOT SetAlarm AND NOT FeedBusy AND NOT FeedAlarm AND TubeClear AND NOT BinFull AND VacuumReady AND MeasureEnabled AND NOT MeasureAlarm AND MeasureReady AND NOT MeasureBusy AND NOT MeasureDone)
    AND (ContactForceN = ContactForceN AND ContactForceN <= 3.4028234663852886e38 AND ContactForceN >= -3.4028234663852886e38)
    AND (PeakForceN = PeakForceN AND PeakForceN <= 3.4028234663852886e38 AND PeakForceN >= -3.4028234663852886e38)
    AND (SetStrokeMm = SetStrokeMm AND SetStrokeMm <= 3.4028234663852886e38 AND SetStrokeMm >= -3.4028234663852886e38)
    AND (StackThicknessMm = StackThicknessMm AND StackThicknessMm <= 3.4028234663852886e38 AND StackThicknessMm >= -3.4028234663852886e38)
    AND (HeadHeightMm = HeadHeightMm AND HeadHeightMm <= 3.4028234663852886e38 AND HeadHeightMm >= -3.4028234663852886e38)
    AND (HeadTiltDeg = HeadTiltDeg AND HeadTiltDeg <= 3.4028234663852886e38 AND HeadTiltDeg >= -3.4028234663852886e38);

v_faultFound := FALSE;
v_faultCode := 0;

IF v_state = 999 THEN
    IF ResetCmd AND v_resetGuard THEN
        v_loaded := FALSE;
        v_qualified := FALSE;
        v_rejectLatched := FALSE;
        v_mandrelCollected := FALSE;
        v_stackQualified := FALSE;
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
    ELSIF NOT (ContactForceN = ContactForceN AND ContactForceN <= 3.4028234663852886e38 AND ContactForceN >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 900;
    ELSIF NOT (PeakForceN = PeakForceN AND PeakForceN <= 3.4028234663852886e38 AND PeakForceN >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 901;
    ELSIF NOT (SetStrokeMm = SetStrokeMm AND SetStrokeMm <= 3.4028234663852886e38 AND SetStrokeMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 902;
    ELSIF NOT (StackThicknessMm = StackThicknessMm AND StackThicknessMm <= 3.4028234663852886e38 AND StackThicknessMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 903;
    ELSIF NOT (HeadHeightMm = HeadHeightMm AND HeadHeightMm <= 3.4028234663852886e38 AND HeadHeightMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 904;
    ELSIF NOT (HeadTiltDeg = HeadTiltDeg AND HeadTiltDeg <= 3.4028234663852886e38 AND HeadTiltDeg >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 905;
    ELSIF NOT AirOK THEN
        v_faultFound := TRUE;
        v_faultCode := 5;
    ELSIF ClampClosed AND ClampOpen THEN
        v_faultFound := TRUE;
        v_faultCode := 6;
    ELSIF ToolHome AND ToolAtWork THEN
        v_faultFound := TRUE;
        v_faultCode := 7;
    ELSIF FeedAlarm OR SetAlarm THEN
        v_faultFound := TRUE;
        v_faultCode := 8;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT ClampClosed THEN
        v_faultFound := TRUE;
        v_faultCode := 9;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT WorkpiecePresent THEN
        v_faultFound := TRUE;
        v_faultCode := 10;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45)) AND NOT HoleAligned THEN
        v_faultFound := TRUE;
        v_faultCode := 11;
    ELSIF ((v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45)) AND (NOT RivetPresent OR NOT NoseClosed) THEN
        v_faultFound := TRUE;
        v_faultCode := 12;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 26)) AND NOT ToolHome THEN
        v_faultFound := TRUE;
        v_faultCode := 13;
    ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT ToolAtWork THEN
        v_faultFound := TRUE;
        v_faultCode := 14;
    ELSIF ((v_state = 45) OR (v_state = 50)) AND NOT (ContactForceN >= 80.0 AND ContactForceN <= 120.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 15;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND (NOT VacuumReady OR BinFull OR NOT TubeClear) THEN
        v_faultFound := TRUE;
        v_faultCode := 16;
    ELSIF ((v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT VacuumFlow THEN
        v_faultFound := TRUE;
        v_faultCode := 17;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45)) AND SpentSeen THEN
        v_faultFound := TRUE;
        v_faultCode := 18;
    ELSIF v_state = 20 AND FeedDone THEN
        v_faultFound := TRUE;
        v_faultCode := 19;
    ELSIF v_state = 25 AND NOT FeedBusy AND NOT FeedDone THEN
        v_faultFound := TRUE;
        v_faultCode := 20;
    ELSIF v_state = 45 AND (SetDone OR MandrelBroken) THEN
        v_faultFound := TRUE;
        v_faultCode := 21;
    ELSIF v_state = 50 AND NOT SetBusy AND NOT SetDone THEN
        v_faultFound := TRUE;
        v_faultCode := 22;
    ELSIF ((v_state = 45) OR (v_state = 50)) AND (SetBusy OR SetDone) AND ActiveProfile <> 1 THEN
        v_faultFound := TRUE;
        v_faultCode := 23;
    ELSIF ((v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND SpentSeen AND NOT MandrelBroken THEN
        v_faultFound := TRUE;
        v_faultCode := 24;
    ELSIF ContactForceN < 0.0 OR PeakForceN < 0.0 OR SetStrokeMm < 0.0 THEN
        v_faultFound := TRUE;
        v_faultCode := 25;
    ELSIF PeakForceN > 6000.0 OR SetStrokeMm > 8.0 THEN
        v_faultFound := TRUE;
        v_faultCode := 26;
    ELSIF v_state = 50 AND SetDone AND NOT SetBusy AND NOT MandrelBroken THEN
        v_faultFound := TRUE;
        v_faultCode := 27;
    ELSIF ((v_state = 110) OR (v_state = 111) OR (v_state = 112)) AND (MeasureBusy OR MeasureDone) AND MeasureJob <> 1 THEN
        v_faultFound := TRUE;
        v_faultCode := 81;
    ELSIF v_state = 110 AND MeasureDone THEN
        v_faultFound := TRUE;
        v_faultCode := 83;
    ELSIF v_state = 111 AND NOT MeasureBusy AND NOT MeasureDone THEN
        v_faultFound := TRUE;
        v_faultCode := 85;
    ELSIF NOT MeasureEnabled OR MeasureAlarm THEN
        v_faultFound := TRUE;
        v_faultCode := 90;
    ELSIF MeasureBusy AND MeasureDone THEN
        v_faultFound := TRUE;
        v_faultCode := 91;
    ELSIF ((v_state = 110) OR (v_state = 111) OR (v_state = 112) OR (v_state = 113)) AND (NOT ToolHome OR ToolAtWork OR NOT PullHome OR SetBusy OR FeedBusy) THEN
        v_faultFound := TRUE;
        v_faultCode := 92;
    ELSIF ((v_state = 110) OR (v_state = 111) OR (v_state = 112) OR (v_state = 113)) AND (NOT ClampClosed OR NOT WorkpiecePresent) THEN
        v_faultFound := TRUE;
        v_faultCode := 93;
    ELSIF MeasureBusy AND NOT ((v_state = 110) OR (v_state = 111) OR (v_state = 112)) THEN
        v_faultFound := TRUE;
        v_faultCode := 94;
    ELSIF MeasureDone AND NOT ((v_state = 111) OR (v_state = 112)) THEN
        v_faultFound := TRUE;
        v_faultCode := 95;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND NOT (MeasureReady AND NOT MeasureBusy AND NOT MeasureDone) THEN
        v_faultFound := TRUE;
        v_faultCode := 96;
    ELSIF StackThicknessMm < 0.0 OR HeadHeightMm < 0.0 OR HeadTiltDeg < 0.0 THEN
        v_faultFound := TRUE;
        v_faultCode := 97;
    END_IF;

    IF v_faultFound THEN
        v_state := 999;
        v_error := v_faultCode;
    ELSE
        v_transition := FALSE;
        v_goto := 0;
        v_hasSetLoaded := FALSE;
        v_hasSetQualified := FALSE;
        v_hasSetRejectLatched := FALSE;
        v_hasSetMandrelCollected := FALSE;
        v_hasSetStackQualified := FALSE;

        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolHome AND HoleAligned AND FeedReady AND NOT FeedBusy AND NOT FeedDone AND RivetStock AND NOT RivetPresent AND VacuumReady AND TubeClear AND NOT BinFull AND SetReady AND NOT SetBusy AND NOT SetDone AND PullHome AND NOT MandrelBroken AND NOT SpentSeen AND MeasureEnabled AND NOT MeasureAlarm AND MeasureReady AND NOT MeasureBusy AND NOT MeasureDone THEN
                    v_transition := TRUE;
                    v_goto := 10;
                    v_hasSetLoaded := TRUE;
                    v_setLoaded := FALSE;
                    v_hasSetQualified := TRUE;
                    v_setQualified := FALSE;
                    v_hasSetRejectLatched := TRUE;
                    v_setRejectLatched := FALSE;
                    v_hasSetMandrelCollected := TRUE;
                    v_setMandrelCollected := FALSE;
                    v_hasSetStackQualified := TRUE;
                    v_setStackQualified := FALSE;
                END_IF;
            10:
                IF ClampClosed THEN
                    v_transition := TRUE;
                    v_goto := 110;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 110;
                END_IF;
            20:
                IF FeedBusy THEN
                    v_transition := TRUE;
                    v_goto := 25;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 120;
                END_IF;
            25:
                IF FeedDone AND NOT FeedBusy AND RivetPresent AND NoseClosed THEN
                    v_transition := TRUE;
                    v_goto := 26;
                    v_hasSetLoaded := TRUE;
                    v_setLoaded := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 125;
                END_IF;
            26:
                IF FeedReady AND NOT FeedBusy AND NOT FeedDone THEN
                    v_transition := TRUE;
                    v_goto := 30;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 126;
                END_IF;
            30:
                IF ToolAtWork THEN
                    v_transition := TRUE;
                    v_goto := 40;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 130;
                END_IF;
            40:
                IF ContactForceN >= 80.0 AND ContactForceN <= 120.0 AND SetReady AND NOT SetBusy AND NOT SetDone AND PullHome AND NOT MandrelBroken AND NOT SpentSeen THEN
                    v_transition := TRUE;
                    v_goto := 45;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 140;
                END_IF;
            45:
                IF SetBusy THEN
                    v_transition := TRUE;
                    v_goto := 50;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 145;
                END_IF;
            50:
                IF SpentSeen AND MandrelBroken AND NOT v_mandrelCollected THEN
                    v_transition := TRUE;
                    v_goto := 50;
                    v_hasSetMandrelCollected := TRUE;
                    v_setMandrelCollected := TRUE;
                ELSIF SetDone AND NOT SetBusy AND MandrelBroken AND CurveOK AND PeakForceN >= 3000.0 AND PeakForceN <= 5000.0 AND SetStrokeMm >= 3.0 AND SetStrokeMm <= 5.0 THEN
                    v_transition := TRUE;
                    v_goto := 55;
                    v_hasSetQualified := TRUE;
                    v_setQualified := TRUE;
                ELSIF SetDone AND NOT SetBusy AND MandrelBroken THEN
                    v_transition := TRUE;
                    v_goto := 55;
                    v_hasSetRejectLatched := TRUE;
                    v_setRejectLatched := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 150;
                END_IF;
            55:
                IF SpentSeen AND MandrelBroken AND NOT v_mandrelCollected THEN
                    v_transition := TRUE;
                    v_goto := 55;
                    v_hasSetMandrelCollected := TRUE;
                    v_setMandrelCollected := TRUE;
                ELSIF PullHome AND NOT SetBusy THEN
                    v_transition := TRUE;
                    v_goto := 60;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 155;
                END_IF;
            60:
                IF SpentSeen AND MandrelBroken AND NOT v_mandrelCollected THEN
                    v_transition := TRUE;
                    v_goto := 60;
                    v_hasSetMandrelCollected := TRUE;
                    v_setMandrelCollected := TRUE;
                ELSIF v_mandrelCollected AND PullHome AND NOT SetBusy THEN
                    v_transition := TRUE;
                    v_goto := 65;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 160;
                END_IF;
            65:
                IF ToolHome THEN
                    v_transition := TRUE;
                    v_goto := 70;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 165;
                END_IF;
            70:
                IF ClampOpen AND v_loaded AND v_qualified AND v_mandrelCollected AND NOT v_rejectLatched AND v_stackQualified THEN
                    v_transition := TRUE;
                    v_goto := 90;
                ELSIF ClampOpen THEN
                    v_transition := TRUE;
                    v_goto := 91;
                    v_hasSetRejectLatched := TRUE;
                    v_setRejectLatched := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 170;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_transition := TRUE;
                    v_goto := 0;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_transition := TRUE;
                    v_goto := 0;
                END_IF;
            110:
                IF MeasureBusy THEN
                    v_transition := TRUE;
                    v_goto := 111;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 210;
                END_IF;
            111:
                IF MeasureDone AND NOT MeasureBusy AND ReferenceValid AND StackThicknessMm >= 2.8 AND StackThicknessMm <= 3.2 THEN
                    v_transition := TRUE;
                    v_goto := 112;
                    v_hasSetStackQualified := TRUE;
                    v_setStackQualified := TRUE;
                ELSIF MeasureDone AND NOT MeasureBusy THEN
                    v_transition := TRUE;
                    v_goto := 112;
                    v_hasSetRejectLatched := TRUE;
                    v_setRejectLatched := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 211;
                END_IF;
            112:
                IF MeasureReady AND NOT MeasureBusy AND NOT MeasureDone THEN
                    v_transition := TRUE;
                    v_goto := 113;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 212;
                END_IF;
            113:
                IF v_rejectLatched THEN
                    v_transition := TRUE;
                    v_goto := 70;
                ELSIF v_stackQualified THEN
                    v_transition := TRUE;
                    v_goto := 20;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 213;
                END_IF;
        END_CASE;

        IF v_transition THEN
            IF v_hasSetLoaded THEN
                v_loaded := v_setLoaded;
            END_IF;
            IF v_hasSetQualified THEN
                v_qualified := v_setQualified;
            END_IF;
            IF v_hasSetRejectLatched THEN
                v_rejectLatched := v_setRejectLatched;
            END_IF;
            IF v_hasSetMandrelCollected THEN
                v_mandrelCollected := v_setMandrelCollected;
            END_IF;
            IF v_hasSetStackQualified THEN
                v_stackQualified := v_setStackQualified;
            END_IF;
            v_state := v_goto;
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

ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 110) OR (v_state = 111) OR (v_state = 112) OR (v_state = 113));

ClampOpenCmd := (v_state = 70) AND ToolHome AND PullHome AND NOT SetBusy AND MeasureReady AND NOT MeasureBusy AND NOT MeasureDone AND (v_mandrelCollected OR (v_rejectLatched AND NOT v_loaded AND NOT v_stackQualified));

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

MeasureExecute := (v_state = 110) AND ToolHome AND PullHome AND NOT SetBusy AND NOT FeedBusy AND ClampClosed;
MeasureAck := (v_state = 112);
MeasureAbort := (v_state = 999);

IF (v_state = 110) OR (v_state = 111) OR (v_state = 112) OR (v_state = 113) THEN
    MeasureRequest := 1;
ELSIF (v_state = 120) OR (v_state = 121) OR (v_state = 122) OR (v_state = 123) THEN
    MeasureRequest := 2;
ELSE
    MeasureRequest := 0;
END_IF;

END_FUNCTION_BLOCK