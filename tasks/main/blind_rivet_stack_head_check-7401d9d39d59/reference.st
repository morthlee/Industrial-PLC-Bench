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
    v_headQualified : BOOL := FALSE;
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

IF v_state = 999 THEN
    IF ResetCmd AND (SafetyOK AND AirOK AND ToolHome AND NOT ToolAtWork AND ClampOpen AND NOT ClampClosed AND PullHome AND NOT SetBusy AND NOT SetAlarm AND NOT FeedBusy AND NOT FeedAlarm AND TubeClear AND NOT BinFull AND VacuumReady AND MeasureEnabled AND NOT MeasureAlarm AND MeasureReady AND NOT MeasureBusy AND NOT MeasureDone) AND (ContactForceN = ContactForceN AND ContactForceN <= 3.4028234663852886e38 AND ContactForceN >= -3.4028234663852886e38) AND (PeakForceN = PeakForceN AND PeakForceN <= 3.4028234663852886e38 AND PeakForceN >= -3.4028234663852886e38) AND (SetStrokeMm = SetStrokeMm AND SetStrokeMm <= 3.4028234663852886e38 AND SetStrokeMm >= -3.4028234663852886e38) AND (StackThicknessMm = StackThicknessMm AND StackThicknessMm <= 3.4028234663852886e38 AND StackThicknessMm >= -3.4028234663852886e38) AND (HeadHeightMm = HeadHeightMm AND HeadHeightMm <= 3.4028234663852886e38 AND HeadHeightMm >= -3.4028234663852886e38) AND (HeadTiltDeg = HeadTiltDeg AND HeadTiltDeg <= 3.4028234663852886e38 AND HeadTiltDeg >= -3.4028234663852886e38) THEN
        v_loaded := FALSE;
        v_qualified := FALSE;
        v_rejectLatched := FALSE;
        v_mandrelCollected := FALSE;
        v_stackQualified := FALSE;
        v_headQualified := FALSE;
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
    ELSIF NOT (StackThicknessMm = StackThicknessMm AND StackThicknessMm <= 3.4028234663852886e38 AND StackThicknessMm >= -3.4028234663852886e38) THEN
        v_error := 903;
        v_state := 999;
    ELSIF NOT (HeadHeightMm = HeadHeightMm AND HeadHeightMm <= 3.4028234663852886e38 AND HeadHeightMm >= -3.4028234663852886e38) THEN
        v_error := 904;
        v_state := 999;
    ELSIF NOT (HeadTiltDeg = HeadTiltDeg AND HeadTiltDeg <= 3.4028234663852886e38 AND HeadTiltDeg >= -3.4028234663852886e38) THEN
        v_error := 905;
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
    ELSIF (v_state = 20) AND FeedDone THEN
        v_error := 19;
        v_state := 999;
    ELSIF (v_state = 25) AND NOT FeedBusy AND NOT FeedDone THEN
        v_error := 20;
        v_state := 999;
    ELSIF (v_state = 45) AND (SetDone OR MandrelBroken) THEN
        v_error := 21;
        v_state := 999;
    ELSIF (v_state = 50) AND NOT SetBusy AND NOT SetDone THEN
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
    ELSIF (v_state = 50) AND SetDone AND NOT SetBusy AND NOT MandrelBroken THEN
        v_error := 27;
        v_state := 999;
    ELSIF ((v_state = 110) OR (v_state = 111) OR (v_state = 112)) AND (MeasureBusy OR MeasureDone) AND MeasureJob <> 1 THEN
        v_error := 81;
        v_state := 999;
    ELSIF (v_state = 110) AND MeasureDone THEN
        v_error := 83;
        v_state := 999;
    ELSIF (v_state = 111) AND NOT MeasureBusy AND NOT MeasureDone THEN
        v_error := 85;
        v_state := 999;
    ELSIF ((v_state = 120) OR (v_state = 121) OR (v_state = 122)) AND (MeasureBusy OR MeasureDone) AND MeasureJob <> 2 THEN
        v_error := 82;
        v_state := 999;
    ELSIF (v_state = 120) AND MeasureDone THEN
        v_error := 84;
        v_state := 999;
    ELSIF (v_state = 121) AND NOT MeasureBusy AND NOT MeasureDone THEN
        v_error := 86;
        v_state := 999;
    ELSIF NOT MeasureEnabled OR MeasureAlarm THEN
        v_error := 90;
        v_state := 999;
    ELSIF MeasureBusy AND MeasureDone THEN
        v_error := 91;
        v_state := 999;
    ELSIF ((v_state = 110) OR (v_state = 111) OR (v_state = 112) OR (v_state = 113) OR (v_state = 120) OR (v_state = 121) OR (v_state = 122) OR (v_state = 123)) AND (NOT ToolHome OR ToolAtWork OR NOT PullHome OR SetBusy OR FeedBusy) THEN
        v_error := 92;
        v_state := 999;
    ELSIF ((v_state = 110) OR (v_state = 111) OR (v_state = 112) OR (v_state = 113) OR (v_state = 120) OR (v_state = 121) OR (v_state = 122) OR (v_state = 123)) AND (NOT ClampClosed OR NOT WorkpiecePresent) THEN
        v_error := 93;
        v_state := 999;
    ELSIF MeasureBusy AND NOT ((v_state = 110) OR (v_state = 120) OR (v_state = 111) OR (v_state = 121) OR (v_state = 112) OR (v_state = 122)) THEN
        v_error := 94;
        v_state := 999;
    ELSIF MeasureDone AND NOT ((v_state = 111) OR (v_state = 121) OR (v_state = 112) OR (v_state = 122)) THEN
        v_error := 95;
        v_state := 999;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND NOT (MeasureReady AND NOT MeasureBusy AND NOT MeasureDone) THEN
        v_error := 96;
        v_state := 999;
    ELSIF StackThicknessMm < 0.0 OR HeadHeightMm < 0.0 OR HeadTiltDeg < 0.0 THEN
        v_error := 97;
        v_state := 999;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolHome AND HoleAligned AND FeedReady AND NOT FeedBusy AND NOT FeedDone AND RivetStock AND NOT RivetPresent AND VacuumReady AND TubeClear AND NOT BinFull AND SetReady AND NOT SetBusy AND NOT SetDone AND PullHome AND NOT MandrelBroken AND NOT SpentSeen AND MeasureEnabled AND NOT MeasureAlarm AND MeasureReady AND NOT MeasureBusy AND NOT MeasureDone THEN
                    v_loaded := FALSE;
                    v_qualified := FALSE;
                    v_rejectLatched := FALSE;
                    v_mandrelCollected := FALSE;
                    v_stackQualified := FALSE;
                    v_headQualified := FALSE;
                    v_state := 10;
                END_IF;
            10:
                IF ClampClosed THEN
                    v_state := 110;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 110;
                    v_state := 999;
                END_IF;
            20:
                IF FeedBusy THEN
                    v_state := 25;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 120;
                    v_state := 999;
                END_IF;
            25:
                IF FeedDone AND NOT FeedBusy AND RivetPresent AND NoseClosed THEN
                    v_loaded := TRUE;
                    v_state := 26;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 125;
                    v_state := 999;
                END_IF;
            26:
                IF FeedReady AND NOT FeedBusy AND NOT FeedDone THEN
                    v_state := 30;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 126;
                    v_state := 999;
                END_IF;
            30:
                IF ToolAtWork THEN
                    v_state := 40;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 130;
                    v_state := 999;
                END_IF;
            40:
                IF ContactForceN >= 80.0 AND ContactForceN <= 120.0 AND SetReady AND NOT SetBusy AND NOT SetDone AND PullHome AND NOT MandrelBroken AND NOT SpentSeen THEN
                    v_state := 45;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 140;
                    v_state := 999;
                END_IF;
            45:
                IF SetBusy THEN
                    v_state := 50;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 145;
                    v_state := 999;
                END_IF;
            50:
                IF SpentSeen AND MandrelBroken AND NOT v_mandrelCollected THEN
                    v_mandrelCollected := TRUE;
                ELSIF SetDone AND NOT SetBusy AND MandrelBroken AND CurveOK AND PeakForceN >= 3000.0 AND PeakForceN <= 5000.0 AND SetStrokeMm >= 3.0 AND SetStrokeMm <= 5.0 THEN
                    v_qualified := TRUE;
                    v_state := 55;
                ELSIF SetDone AND NOT SetBusy AND MandrelBroken THEN
                    v_rejectLatched := TRUE;
                    v_state := 55;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 150;
                    v_state := 999;
                END_IF;
            55:
                IF SpentSeen AND MandrelBroken AND NOT v_mandrelCollected THEN
                    v_mandrelCollected := TRUE;
                ELSIF PullHome AND NOT SetBusy THEN
                    v_state := 60;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 155;
                    v_state := 999;
                END_IF;
            60:
                IF SpentSeen AND MandrelBroken AND NOT v_mandrelCollected THEN
                    v_mandrelCollected := TRUE;
                ELSIF v_mandrelCollected AND PullHome AND NOT SetBusy THEN
                    v_state := 65;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 160;
                    v_state := 999;
                END_IF;
            65:
                IF ToolHome THEN
                    v_state := 120;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 165;
                    v_state := 999;
                END_IF;
            70:
                IF ClampOpen AND v_loaded AND v_qualified AND v_mandrelCollected AND NOT v_rejectLatched AND v_stackQualified AND v_headQualified THEN
                    v_state := 90;
                ELSIF ClampOpen THEN
                    v_rejectLatched := TRUE;
                    v_state := 91;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 170;
                    v_state := 999;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_state := 0;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_state := 0;
                END_IF;
            110:
                IF MeasureBusy THEN
                    v_state := 111;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 210;
                    v_state := 999;
                END_IF;
            111:
                IF MeasureDone AND NOT MeasureBusy AND ReferenceValid AND StackThicknessMm >= 2.8 AND StackThicknessMm <= 3.2 THEN
                    v_stackQualified := TRUE;
                    v_state := 112;
                ELSIF MeasureDone AND NOT MeasureBusy THEN
                    v_rejectLatched := TRUE;
                    v_state := 112;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 211;
                    v_state := 999;
                END_IF;
            112:
                IF MeasureReady AND NOT MeasureBusy AND NOT MeasureDone THEN
                    v_state := 113;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 212;
                    v_state := 999;
                END_IF;
            113:
                IF v_rejectLatched THEN
                    v_state := 70;
                ELSIF v_stackQualified THEN
                    v_state := 20;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 213;
                    v_state := 999;
                END_IF;
            120:
                IF MeasureBusy THEN
                    v_state := 121;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 220;
                    v_state := 999;
                END_IF;
            121:
                IF MeasureDone AND NOT MeasureBusy AND ReferenceValid AND HeadPresent AND HeadHeightMm >= 1.2 AND HeadHeightMm <= 1.6 AND HeadTiltDeg >= 0.0 AND HeadTiltDeg <= 1.0 THEN
                    v_headQualified := TRUE;
                    v_state := 122;
                ELSIF MeasureDone AND NOT MeasureBusy THEN
                    v_rejectLatched := TRUE;
                    v_state := 122;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 221;
                    v_state := 999;
                END_IF;
            122:
                IF MeasureReady AND NOT MeasureBusy AND NOT MeasureDone THEN
                    v_state := 123;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 222;
                    v_state := 999;
                END_IF;
            123:
                IF v_rejectLatched THEN
                    v_state := 70;
                ELSIF v_headQualified THEN
                    v_state := 70;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_error := 223;
                    v_state := 999;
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

ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 110) OR (v_state = 111) OR (v_state = 112) OR (v_state = 113) OR (v_state = 120) OR (v_state = 121) OR (v_state = 122) OR (v_state = 123));
ClampOpenCmd := (v_state = 70) AND ToolHome AND PullHome AND NOT SetBusy AND MeasureReady AND NOT MeasureBusy AND NOT MeasureDone AND (v_mandrelCollected OR (v_rejectLatched AND NOT v_loaded AND NOT v_stackQualified));
ToolAdvanceCmd := (v_state = 30);
ToolRetractCmd := (v_state = 65) AND PullHome AND NOT SetBusy AND v_mandrelCollected;
FeedCmd := (v_state = 20) AND ToolHome AND PullHome;
FeedAck := (v_state = 26) OR (CycleAck AND ((v_state = 0) OR (v_state = 90) OR (v_state = 91)));
SetExecute := (v_state = 45);
SetAbort := (v_state = 999);
SetAck := CycleAck AND ((v_state = 0) OR (v_state = 90) OR (v_state = 91)) AND PullHome AND NOT SetBusy;
VacuumCmd := (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 999);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);

IF (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) THEN
    ProfileRequest := 1;
ELSE
    ProfileRequest := 0;
END_IF;

MeasureExecute := ((v_state = 110) OR (v_state = 120)) AND ToolHome AND PullHome AND NOT SetBusy AND NOT FeedBusy AND ClampClosed;
MeasureAck := (v_state = 112) OR (v_state = 122);
MeasureAbort := (v_state = 999);

IF (v_state = 110) OR (v_state = 111) OR (v_state = 112) OR (v_state = 113) THEN
    MeasureRequest := 1;
ELSIF (v_state = 120) OR (v_state = 121) OR (v_state = 122) OR (v_state = 123) THEN
    MeasureRequest := 2;
ELSE
    MeasureRequest := 0;
END_IF;

END_FUNCTION_BLOCK