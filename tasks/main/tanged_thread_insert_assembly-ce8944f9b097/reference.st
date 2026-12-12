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
    PilotThreadOK : BOOL;
    InsertReady : BOOL;
    InsertTypeOK : BOOL;
    InstallEnabled : BOOL;
    InstallReady : BOOL;
    InstallBusy : BOOL;
    InstallDone : BOOL;
    InstallAlarm : BOOL;
    MandrelHome : BOOL;
    MandrelStopped : BOOL;
    BreakEnabled : BOOL;
    BreakReady : BOOL;
    BreakBusy : BOOL;
    BreakDone : BOOL;
    BreakAlarm : BOOL;
    PunchHome : BOOL;
    PunchAtTang : BOOL;
    PunchStopped : BOOL;
    TangBroken : BOOL;
    CollectorReady : BOOL;
    CollectorRunning : BOOL;
    CollectorStopped : BOOL;
    TubeClear : BOOL;
    BinFull : BOOL;
    TangReceipt : BOOL;
    TopCoilDepthMm : REAL;
    InstallTorqueNm : REAL;
    BreakStrokeMm : REAL;
    BreakPeakForceN : REAL;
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
    InstallExecute : BOOL;
    InstallAck : BOOL;
    InstallAbort : BOOL;
    PunchAdvanceCmd : BOOL;
    PunchRetractCmd : BOOL;
    BreakExecute : BOOL;
    BreakAck : BOOL;
    BreakAbort : BOOL;
    CollectCmd : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_installed : BOOL := FALSE;
    v_breakQualified : BOOL := FALSE;
    v_tangCollected : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_faultCode : DINT;
    v_faultTriggered : BOOL;
    v_realMax : REAL;
    v_realMin : REAL;
    fb_edge : User_RisingEdge;
END_VAR

v_realMax := 3.4028234663852886e38;
v_realMin := -3.4028234663852886e38;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND InstallEnabled AND NOT InstallAlarm AND BreakEnabled AND NOT BreakAlarm AND MandrelHome AND MandrelStopped AND InstallReady AND NOT InstallBusy AND NOT InstallDone AND PunchHome AND NOT PunchAtTang AND PunchStopped AND BreakReady AND NOT BreakBusy AND NOT BreakDone AND NOT TangBroken AND CollectorStopped AND NOT CollectorRunning AND TubeClear AND NOT BinFull AND NOT TangReceipt) AND (TopCoilDepthMm = TopCoilDepthMm AND TopCoilDepthMm <= v_realMax AND TopCoilDepthMm >= v_realMin) AND (InstallTorqueNm = InstallTorqueNm AND InstallTorqueNm <= v_realMax AND InstallTorqueNm >= v_realMin) AND (BreakStrokeMm = BreakStrokeMm AND BreakStrokeMm <= v_realMax AND BreakStrokeMm >= v_realMin) AND (BreakPeakForceN = BreakPeakForceN AND BreakPeakForceN <= v_realMax AND BreakPeakForceN >= v_realMin);
    IF ResetCmd AND v_resetGuard THEN
        v_installed := FALSE;
        v_breakQualified := FALSE;
        v_tangCollected := FALSE;
        v_rejectLatched := FALSE;
        v_state := 0;
        v_error := 0;
    END_IF;
ELSE
    v_faultTriggered := FALSE;
    v_faultCode := 0;
    IF NOT SafetyOK THEN
        v_faultCode := 1;
        v_faultTriggered := TRUE;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faultCode := 2;
        v_faultTriggered := TRUE;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faultCode := 3;
        v_faultTriggered := TRUE;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_faultCode := 4;
        v_faultTriggered := TRUE;
    ELSIF NOT (TopCoilDepthMm = TopCoilDepthMm AND TopCoilDepthMm <= v_realMax AND TopCoilDepthMm >= v_realMin) THEN
        v_faultCode := 900;
        v_faultTriggered := TRUE;
    ELSIF NOT (InstallTorqueNm = InstallTorqueNm AND InstallTorqueNm <= v_realMax AND InstallTorqueNm >= v_realMin) THEN
        v_faultCode := 901;
        v_faultTriggered := TRUE;
    ELSIF NOT (BreakStrokeMm = BreakStrokeMm AND BreakStrokeMm <= v_realMax AND BreakStrokeMm >= v_realMin) THEN
        v_faultCode := 902;
        v_faultTriggered := TRUE;
    ELSIF NOT (BreakPeakForceN = BreakPeakForceN AND BreakPeakForceN <= v_realMax AND BreakPeakForceN >= v_realMin) THEN
        v_faultCode := 903;
        v_faultTriggered := TRUE;
    ELSIF NOT AirOK THEN
        v_faultCode := 5;
        v_faultTriggered := TRUE;
    ELSIF ClampClosed AND ClampOpen THEN
        v_faultCode := 6;
        v_faultTriggered := TRUE;
    ELSIF (NOT InstallEnabled) OR InstallAlarm OR (NOT BreakEnabled) OR BreakAlarm THEN
        v_faultCode := 7;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 23) OR (v_state = 24) OR (v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 33) OR (v_state = 34) OR (v_state = 35) OR (v_state = 36) OR (v_state = 37)) AND NOT WorkpiecePresent THEN
        v_faultCode := 8;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 23) OR (v_state = 24) OR (v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 33) OR (v_state = 34) OR (v_state = 35) OR (v_state = 36) OR (v_state = 37)) AND NOT ClampClosed THEN
        v_faultCode := 9;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 10) OR (v_state = 20)) AND ((NOT PilotThreadOK) OR (NOT InsertReady) OR (NOT InsertTypeOK)) THEN
        v_faultCode := 10;
        v_faultTriggered := TRUE;
    ELSIF (InstallBusy AND InstallDone) OR (BreakBusy AND BreakDone) THEN
        v_faultCode := 11;
        v_faultTriggered := TRUE;
    ELSIF PunchHome AND PunchAtTang THEN
        v_faultCode := 12;
        v_faultTriggered := TRUE;
    ELSIF CollectorRunning AND CollectorStopped THEN
        v_faultCode := 13;
        v_faultTriggered := TRUE;
    ELSIF InstallBusy AND ((v_state <> 20) AND (v_state <> 21) AND (v_state <> 23)) THEN
        v_faultCode := 14;
        v_faultTriggered := TRUE;
    ELSIF InstallDone AND ((v_state <> 21) AND (v_state <> 22) AND (v_state <> 23)) THEN
        v_faultCode := 15;
        v_faultTriggered := TRUE;
    ELSIF (v_state = 21) AND NOT InstallBusy AND NOT InstallDone THEN
        v_faultCode := 16;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 23) OR (v_state = 24)) AND NOT (PunchHome AND NOT PunchAtTang AND PunchStopped AND BreakReady AND NOT BreakBusy AND NOT BreakDone AND NOT TangBroken) THEN
        v_faultCode := 17;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 33) OR (v_state = 34) OR (v_state = 35) OR (v_state = 36) OR (v_state = 37) OR (v_state = 80)) AND NOT (MandrelHome AND MandrelStopped AND InstallReady AND NOT InstallBusy AND NOT InstallDone) THEN
        v_faultCode := 18;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 23) OR (v_state = 24) OR (v_state = 30)) AND TangReceipt THEN
        v_faultCode := 19;
        v_faultTriggered := TRUE;
    ELSIF BreakBusy AND ((v_state <> 32) AND (v_state <> 33) AND (v_state <> 35)) THEN
        v_faultCode := 20;
        v_faultTriggered := TRUE;
    ELSIF BreakDone AND ((v_state <> 33) AND (v_state <> 34) AND (v_state <> 35)) THEN
        v_faultCode := 21;
        v_faultTriggered := TRUE;
    ELSIF (v_state = 33) AND NOT BreakBusy AND NOT BreakDone THEN
        v_faultCode := 22;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 32) OR (v_state = 33)) AND NOT PunchAtTang THEN
        v_faultCode := 23;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 31) OR (v_state = 32) OR (v_state = 33) OR (v_state = 34) OR (v_state = 35) OR (v_state = 36)) AND ((NOT CollectorRunning) OR CollectorStopped) THEN
        v_faultCode := 24;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 33) OR (v_state = 34) OR (v_state = 35) OR (v_state = 36)) AND ((NOT CollectorReady) OR (NOT TubeClear) OR BinFull) THEN
        v_faultCode := 25;
        v_faultTriggered := TRUE;
    ELSIF (v_state = 33) AND BreakDone AND NOT BreakBusy AND NOT TangBroken THEN
        v_faultCode := 26;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 33) OR (v_state = 34)) AND TangReceipt AND NOT TangBroken THEN
        v_faultCode := 27;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 33) OR (v_state = 34) OR (v_state = 35) OR (v_state = 36)) AND TangReceipt AND v_tangCollected THEN
        v_faultCode := 28;
        v_faultTriggered := TRUE;
    ELSIF (v_state = 34) AND ((NOT TangBroken) OR (NOT PunchStopped) OR BreakBusy) THEN
        v_faultCode := 29;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 35) OR (v_state = 36) OR (v_state = 37) OR (v_state = 80)) AND ((NOT PunchHome) OR PunchAtTang OR (NOT PunchStopped)) THEN
        v_faultCode := 30;
        v_faultTriggered := TRUE;
    ELSIF (TopCoilDepthMm < 0.0) OR (InstallTorqueNm < 0.0) OR (BreakStrokeMm < 0.0) OR (BreakPeakForceN < 0.0) THEN
        v_faultCode := 31;
        v_faultTriggered := TRUE;
    END_IF;

    IF v_faultTriggered THEN
        v_state := 999;
        v_error := v_faultCode;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND PilotThreadOK AND InsertReady AND InsertTypeOK AND CollectorReady AND CollectorStopped AND NOT CollectorRunning AND TubeClear AND NOT BinFull AND NOT TangReceipt AND MandrelHome AND MandrelStopped AND InstallReady AND NOT InstallBusy AND NOT InstallDone AND PunchHome AND NOT PunchAtTang AND PunchStopped AND BreakReady AND NOT BreakBusy AND NOT BreakDone AND NOT TangBroken THEN
                    v_state := 10;
                    v_installed := FALSE;
                    v_breakQualified := FALSE;
                    v_tangCollected := FALSE;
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
                IF InstallBusy THEN
                    v_state := 21;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            21:
                IF InstallDone AND NOT InstallBusy AND TopCoilDepthMm >= 0.75 AND TopCoilDepthMm <= 1.5 AND InstallTorqueNm >= 0.1 AND InstallTorqueNm <= 1.2 THEN
                    v_state := 22;
                    v_installed := TRUE;
                ELSIF InstallDone AND NOT InstallBusy THEN
                    v_state := 22;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 121;
                END_IF;
            22:
                IF MandrelHome AND MandrelStopped THEN
                    v_state := 23;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 122;
                END_IF;
            23:
                IF MandrelHome AND MandrelStopped AND InstallReady AND NOT InstallBusy AND NOT InstallDone THEN
                    v_state := 24;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 123;
                END_IF;
            24:
                IF v_rejectLatched THEN
                    v_state := 80;
                ELSIF v_installed THEN
                    v_state := 30;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 124;
                END_IF;
            30:
                IF CollectorRunning AND NOT CollectorStopped THEN
                    v_state := 31;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            31:
                IF PunchAtTang AND NOT PunchHome THEN
                    v_state := 32;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 131;
                END_IF;
            32:
                IF BreakBusy THEN
                    v_state := 33;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 132;
                END_IF;
            33:
                IF TangReceipt AND TangBroken AND NOT v_tangCollected THEN
                    v_state := 33;
                    v_tangCollected := TRUE;
                ELSIF BreakDone AND NOT BreakBusy AND TangBroken AND BreakStrokeMm >= 0.8 AND BreakStrokeMm <= 1.2 AND BreakPeakForceN >= 80.0 AND BreakPeakForceN <= 180.0 THEN
                    v_state := 34;
                    v_breakQualified := TRUE;
                ELSIF BreakDone AND NOT BreakBusy AND TangBroken THEN
                    v_state := 34;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 133;
                END_IF;
            34:
                IF TangReceipt AND TangBroken AND NOT v_tangCollected THEN
                    v_state := 34;
                    v_tangCollected := TRUE;
                ELSIF PunchHome AND NOT PunchAtTang AND PunchStopped THEN
                    v_state := 35;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 134;
                END_IF;
            35:
                IF TangReceipt AND NOT v_tangCollected THEN
                    v_state := 35;
                    v_tangCollected := TRUE;
                ELSIF PunchHome AND NOT PunchAtTang AND PunchStopped AND BreakReady AND NOT BreakBusy AND NOT BreakDone AND NOT TangBroken THEN
                    v_state := 36;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 135;
                END_IF;
            36:
                IF TangReceipt AND NOT v_tangCollected THEN
                    v_state := 36;
                    v_tangCollected := TRUE;
                ELSIF v_tangCollected THEN
                    v_state := 37;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 136;
                END_IF;
            37:
                IF CollectorStopped AND NOT CollectorRunning THEN
                    v_state := 80;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 137;
                END_IF;
            80:
                IF ClampOpen AND v_rejectLatched THEN
                    v_state := 91;
                ELSIF ClampOpen AND v_installed AND v_breakQualified AND v_tangCollected AND NOT v_rejectLatched THEN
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
ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 23) OR (v_state = 24) OR (v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 33) OR (v_state = 34) OR (v_state = 35) OR (v_state = 36) OR (v_state = 37));
ClampOpenCmd := (v_state = 80) AND MandrelHome AND MandrelStopped AND InstallReady AND NOT InstallBusy AND NOT InstallDone AND PunchHome AND NOT PunchAtTang AND PunchStopped AND BreakReady AND NOT BreakBusy AND NOT BreakDone AND NOT TangBroken AND CollectorStopped AND NOT CollectorRunning;
InstallExecute := (v_state = 20) AND PunchHome AND NOT PunchAtTang AND PunchStopped AND BreakReady AND NOT BreakBusy AND NOT BreakDone AND NOT TangBroken AND ClampClosed AND WorkpiecePresent;
InstallAck := (v_state = 23) AND MandrelHome AND MandrelStopped;
InstallAbort := (v_state = 999);
PunchAdvanceCmd := (v_state = 31) AND MandrelHome AND MandrelStopped AND InstallReady AND NOT InstallBusy AND NOT InstallDone AND CollectorRunning AND v_installed AND ClampClosed;
BreakExecute := (v_state = 32) AND MandrelHome AND MandrelStopped AND InstallReady AND NOT InstallBusy AND NOT InstallDone AND PunchAtTang AND v_installed AND CollectorRunning AND ClampClosed;
PunchRetractCmd := (v_state = 34) AND TangBroken AND PunchStopped AND NOT BreakBusy AND MandrelHome AND MandrelStopped AND InstallReady AND NOT InstallBusy AND NOT InstallDone;
BreakAck := (v_state = 35) AND PunchHome AND PunchStopped;
BreakAbort := (v_state = 999);
CollectCmd := ((v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 33) OR (v_state = 34) OR (v_state = 35) OR (v_state = 36) OR (v_state = 999)) AND CollectorReady AND TubeClear AND NOT BinFull;
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);

END_FUNCTION_BLOCK