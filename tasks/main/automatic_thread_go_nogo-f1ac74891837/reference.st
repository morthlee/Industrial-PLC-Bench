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
    GaugeEnabled : BOOL;
    GaugeReady : BOOL;
    GaugeBusy : BOOL;
    GaugeDone : BOOL;
    GaugeHome : BOOL;
    GaugeStopped : BOOL;
    GaugeAlarm : BOOL;
    FullDepth : BOOL;
    TorqueLimitReached : BOOL;
    SelectorEnabled : BOOL;
    SelectorBusy : BOOL;
    SelectorDone : BOOL;
    SelectorLocked : BOOL;
    SelectorAlarm : BOOL;
    MasterValid : BOOL;
    SelectedGauge : DINT;
    ActiveGauge : DINT;
    PenetrationMm : REAL;
    EngagementTurns : REAL;
    PeakTorqueNm : REAL;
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
    SelectExecute : BOOL;
    SelectAck : BOOL;
    SelectAbort : BOOL;
    GaugeExecute : BOOL;
    GaugeAck : BOOL;
    GaugeAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    SelectRequest : DINT;
    GaugeRequest : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_goPassed : BOOL := FALSE;
    v_noGoPassed : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    v_resetGuard : BOOL := FALSE;
    v_realMax : REAL := 3.4028234663852886e38;
    v_realMin : REAL := -3.4028234663852886e38;
    fb_edge : User_RisingEdge;
END_VAR

v_realMax := 3.4028234663852886e38;
v_realMin := -3.4028234663852886e38;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND GaugeEnabled AND NOT GaugeAlarm AND SelectorEnabled AND NOT SelectorAlarm AND MasterValid AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone)
        AND (PenetrationMm = PenetrationMm AND PenetrationMm <= v_realMax AND PenetrationMm >= v_realMin)
        AND (EngagementTurns = EngagementTurns AND EngagementTurns <= v_realMax AND EngagementTurns >= v_realMin)
        AND (PeakTorqueNm = PeakTorqueNm AND PeakTorqueNm <= v_realMax AND PeakTorqueNm >= v_realMin);
    IF ResetCmd AND v_resetGuard THEN
        v_goPassed := FALSE;
        v_noGoPassed := FALSE;
        v_rejectLatched := FALSE;
        v_error := 0;
        v_state := 0;
    END_IF;
ELSIF NOT SafetyOK THEN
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
ELSIF NOT (PenetrationMm = PenetrationMm AND PenetrationMm <= v_realMax AND PenetrationMm >= v_realMin) THEN
    v_state := 999;
    v_error := 900;
ELSIF NOT (EngagementTurns = EngagementTurns AND EngagementTurns <= v_realMax AND EngagementTurns >= v_realMin) THEN
    v_state := 999;
    v_error := 901;
ELSIF NOT (PeakTorqueNm = PeakTorqueNm AND PeakTorqueNm <= v_realMax AND PeakTorqueNm >= v_realMin) THEN
    v_state := 999;
    v_error := 902;
ELSIF NOT AirOK THEN
    v_state := 999;
    v_error := 5;
ELSIF ClampClosed AND ClampOpen THEN
    v_state := 999;
    v_error := 6;
ELSIF NOT GaugeEnabled OR GaugeAlarm OR NOT SelectorEnabled OR SelectorAlarm THEN
    v_state := 999;
    v_error := 7;
ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 33) OR (v_state = 34) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 53) OR (v_state = 54)) AND NOT WorkpiecePresent THEN
    v_state := 999;
    v_error := 8;
ELSIF ((v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 33) OR (v_state = 34) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 53) OR (v_state = 54)) AND NOT ClampClosed THEN
    v_state := 999;
    v_error := 9;
ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 33) OR (v_state = 34) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 53) OR (v_state = 54)) AND NOT MasterValid THEN
    v_state := 999;
    v_error := 10;
ELSIF (GaugeBusy AND GaugeDone) OR (SelectorBusy AND SelectorDone) THEN
    v_state := 999;
    v_error := 11;
ELSIF GaugeBusy AND ((v_state <> 30) AND (v_state <> 31) AND (v_state <> 33) AND (v_state <> 50) AND (v_state <> 51) AND (v_state <> 53)) THEN
    v_state := 999;
    v_error := 12;
ELSIF GaugeDone AND ((v_state <> 31) AND (v_state <> 32) AND (v_state <> 33) AND (v_state <> 51) AND (v_state <> 52) AND (v_state <> 53)) THEN
    v_state := 999;
    v_error := 13;
ELSIF ((v_state = 31) OR (v_state = 51)) AND NOT GaugeBusy AND NOT GaugeDone THEN
    v_state := 999;
    v_error := 14;
ELSIF SelectorBusy AND ((v_state <> 20) AND (v_state <> 21) AND (v_state <> 22) AND (v_state <> 40) AND (v_state <> 41) AND (v_state <> 42)) THEN
    v_state := 999;
    v_error := 15;
ELSIF SelectorDone AND ((v_state <> 21) AND (v_state <> 22) AND (v_state <> 41) AND (v_state <> 42)) THEN
    v_state := 999;
    v_error := 16;
ELSIF ((v_state = 21) OR (v_state = 41)) AND NOT SelectorBusy AND NOT SelectorDone THEN
    v_state := 999;
    v_error := 17;
ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 34) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 54) OR (v_state = 80)) AND NOT (GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone) THEN
    v_state := 999;
    v_error := 18;
ELSIF ((v_state = 10) OR (v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 33) OR (v_state = 34) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 53) OR (v_state = 54) OR (v_state = 80)) AND NOT (SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone) THEN
    v_state := 999;
    v_error := 19;
ELSIF ((v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 33) OR (v_state = 34)) AND SelectedGauge <> 1 THEN
    v_state := 999;
    v_error := 20;
ELSIF ((v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 53) OR (v_state = 54)) AND SelectedGauge <> 2 THEN
    v_state := 999;
    v_error := 21;
ELSIF ((v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 33)) AND (GaugeBusy OR GaugeDone) AND ActiveGauge <> 1 THEN
    v_state := 999;
    v_error := 22;
ELSIF ((v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 53)) AND (GaugeBusy OR GaugeDone) AND ActiveGauge <> 2 THEN
    v_state := 999;
    v_error := 23;
ELSIF v_state = 21 AND SelectorDone AND SelectedGauge <> 1 THEN
    v_state := 999;
    v_error := 24;
ELSIF v_state = 41 AND SelectorDone AND SelectedGauge <> 2 THEN
    v_state := 999;
    v_error := 25;
ELSIF ((v_state = 33) OR (v_state = 53)) AND (NOT GaugeHome OR NOT GaugeStopped) THEN
    v_state := 999;
    v_error := 26;
ELSIF PenetrationMm < 0.0 OR EngagementTurns < 0.0 OR PeakTorqueNm < 0.0 THEN
    v_state := 999;
    v_error := 27;
ELSE
    CASE v_state OF
        0:
            IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND MasterValid AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone THEN
                v_state := 10;
                v_goPassed := FALSE;
                v_noGoPassed := FALSE;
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
            IF SelectorBusy THEN
                v_state := 21;
            ELSIF v_elapsedMs >= 3000 THEN
                v_state := 999;
                v_error := 120;
            END_IF;
        21:
            IF SelectorDone AND NOT SelectorBusy AND SelectorLocked AND SelectedGauge = 1 THEN
                v_state := 22;
            ELSIF v_elapsedMs >= 3000 THEN
                v_state := 999;
                v_error := 121;
            END_IF;
        22:
            IF SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone AND SelectedGauge = 1 THEN
                v_state := 30;
            ELSIF v_elapsedMs >= 3000 THEN
                v_state := 999;
                v_error := 122;
            END_IF;
        30:
            IF GaugeBusy THEN
                v_state := 31;
            ELSIF v_elapsedMs >= 3000 THEN
                v_state := 999;
                v_error := 130;
            END_IF;
        31:
            IF GaugeDone AND NOT GaugeBusy AND FullDepth AND PenetrationMm >= 7.9 AND PenetrationMm <= 8.1 AND PeakTorqueNm >= 0.05 AND PeakTorqueNm <= 0.8 THEN
                v_state := 32;
                v_goPassed := TRUE;
            ELSIF GaugeDone AND NOT GaugeBusy THEN
                v_state := 32;
                v_rejectLatched := TRUE;
            ELSIF v_elapsedMs >= 3000 THEN
                v_state := 999;
                v_error := 131;
            END_IF;
        32:
            IF GaugeHome AND GaugeStopped THEN
                v_state := 33;
            ELSIF v_elapsedMs >= 3000 THEN
                v_state := 999;
                v_error := 132;
            END_IF;
        33:
            IF GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone THEN
                v_state := 34;
            ELSIF v_elapsedMs >= 3000 THEN
                v_state := 999;
                v_error := 133;
            END_IF;
        34:
            IF v_rejectLatched THEN
                v_state := 80;
            ELSIF v_goPassed THEN
                v_state := 40;
            ELSIF v_elapsedMs >= 3000 THEN
                v_state := 999;
                v_error := 134;
            END_IF;
        40:
            IF SelectorBusy THEN
                v_state := 41;
            ELSIF v_elapsedMs >= 3000 THEN
                v_state := 999;
                v_error := 140;
            END_IF;
        41:
            IF SelectorDone AND NOT SelectorBusy AND SelectorLocked AND SelectedGauge = 2 THEN
                v_state := 42;
            ELSIF v_elapsedMs >= 3000 THEN
                v_state := 999;
                v_error := 141;
            END_IF;
        42:
            IF SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone AND SelectedGauge = 2 THEN
                v_state := 50;
            ELSIF v_elapsedMs >= 3000 THEN
                v_state := 999;
                v_error := 142;
            END_IF;
        50:
            IF GaugeBusy THEN
                v_state := 51;
            ELSIF v_elapsedMs >= 3000 THEN
                v_state := 999;
                v_error := 150;
            END_IF;
        51:
            IF GaugeDone AND NOT GaugeBusy AND TorqueLimitReached AND EngagementTurns <= 2.0 AND PeakTorqueNm >= 0.15 AND PeakTorqueNm <= 0.8 THEN
                v_state := 52;
                v_noGoPassed := TRUE;
            ELSIF GaugeDone AND NOT GaugeBusy THEN
                v_state := 52;
                v_rejectLatched := TRUE;
            ELSIF v_elapsedMs >= 3000 THEN
                v_state := 999;
                v_error := 151;
            END_IF;
        52:
            IF GaugeHome AND GaugeStopped THEN
                v_state := 53;
            ELSIF v_elapsedMs >= 3000 THEN
                v_state := 999;
                v_error := 152;
            END_IF;
        53:
            IF GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone THEN
                v_state := 54;
            ELSIF v_elapsedMs >= 3000 THEN
                v_state := 999;
                v_error := 153;
            END_IF;
        54:
            IF v_rejectLatched OR (v_goPassed AND v_noGoPassed) THEN
                v_state := 80;
            ELSIF v_elapsedMs >= 3000 THEN
                v_state := 999;
                v_error := 154;
            END_IF;
        80:
            IF ClampOpen AND v_rejectLatched THEN
                v_state := 91;
            ELSIF ClampOpen AND v_goPassed AND v_noGoPassed AND NOT v_rejectLatched THEN
                v_state := 90;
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
ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 33) OR (v_state = 34) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 53) OR (v_state = 54));
ClampOpenCmd := (v_state = 80) AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone;
SelectExecute := ((v_state = 20) OR (v_state = 40)) AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND ClampClosed AND WorkpiecePresent;
SelectAck := ((v_state = 22) OR (v_state = 42));
SelectAbort := (v_state = 999);
IF ((v_state = 20) OR (v_state = 21) OR (v_state = 22)) THEN
    SelectRequest := 1;
ELSIF ((v_state = 40) OR (v_state = 41) OR (v_state = 42)) THEN
    SelectRequest := 2;
ELSE
    SelectRequest := 0;
END_IF;
GaugeExecute := ((v_state = 30) OR (v_state = 50)) AND GaugeReady AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone AND ClampClosed AND WorkpiecePresent;
GaugeAck := ((v_state = 33) OR (v_state = 53)) AND GaugeHome AND GaugeStopped;
GaugeAbort := (v_state = 999);
IF ((v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 33)) THEN
    GaugeRequest := 1;
ELSIF ((v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 53)) THEN
    GaugeRequest := 2;
ELSE
    GaugeRequest := 0;
END_IF;
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);

END_FUNCTION_BLOCK