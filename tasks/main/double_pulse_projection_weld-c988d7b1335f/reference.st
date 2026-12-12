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
    NestOpen : BOOL;
    NestClosed : BOOL;
    InsertLocated : BOOL;
    ElectrodeHome : BOOL;
    ElectrodeContact : BOOL;
    CoolingWaterOK : BOOL;
    SupplyReady : BOOL;
    SupplyAlarm : BOOL;
    CurrentActive : BOOL;
    PulseDone : BOOL;
    ForceN : REAL;
    PulseCurrentKA : REAL;
    CollapseMm : REAL;
    PulseTimeMs : DINT;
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
    ElectrodeDownCmd : BOOL;
    ElectrodeUpCmd : BOOL;
    ForceHoldCmd : BOOL;
    PreheatStart : BOOL;
    MainStart : BOOL;
    PulseAck : BOOL;
    SupplyAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_preheatOK : BOOL := FALSE;
    v_mainOK : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_faultTriggered : BOOL;
    v_faultCode : DINT;
    v_resetGuard : BOOL;
    v_transitionDone : BOOL;
    v_newState : DINT;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_faultTriggered := FALSE;
v_faultCode := 0;

IF (NOT SafetyOK) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 1;
ELSIF (StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91))) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 2;
ELSIF ((NOT AutoMode) AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91))) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 3;
ELSIF ((CycleMs <= 0) OR (CycleMs > 100)) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 4;
ELSIF (NOT (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38)) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 900;
ELSIF (NOT (PulseCurrentKA = PulseCurrentKA AND PulseCurrentKA <= 3.4028234663852886e38 AND PulseCurrentKA >= -3.4028234663852886e38)) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 901;
ELSIF (NOT (CollapseMm = CollapseMm AND CollapseMm <= 3.4028234663852886e38 AND CollapseMm >= -3.4028234663852886e38)) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 902;
ELSIF ((NOT CoolingWaterOK) OR (NOT SupplyReady) OR SupplyAlarm) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 5;
ELSIF (NestOpen AND NestClosed) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 10;
ELSIF (ElectrodeHome AND ElectrodeContact) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 11;
ELSIF (((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70)) AND (NOT NestClosed)) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 12;
ELSIF (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND ((NOT WorkpiecePresent) OR (NOT InsertLocated))) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 13;
ELSIF (((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND ((NOT ElectrodeContact) OR (ForceN < 500.0))) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 14;
ELSIF (((v_state <> 30) AND (v_state <> 50) AND (v_state <> 999)) AND CurrentActive) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 15;
ELSIF (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 40)) AND PulseDone) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 16;
ELSIF ((ForceN < 0.0) OR (ForceN > 1200.0) OR (PulseCurrentKA < 0.0) OR (PulseCurrentKA > 10.0) OR (CollapseMm < 0.0) OR (CollapseMm > 0.8) OR (PulseTimeMs < 0)) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 17;
ELSIF (((v_state = 30) OR (v_state = 50)) AND (v_elapsedMs >= 500)) THEN
    v_faultTriggered := TRUE;
    v_faultCode := 18;
END_IF;

v_transitionDone := FALSE;
v_newState := v_state;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND CoolingWaterOK AND SupplyReady AND (NOT SupplyAlarm) AND NestOpen AND (NOT NestClosed) AND ElectrodeHome AND (NOT ElectrodeContact) AND (NOT CurrentActive) AND (NOT PulseDone)) AND (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38) AND (PulseCurrentKA = PulseCurrentKA AND PulseCurrentKA <= 3.4028234663852886e38 AND PulseCurrentKA >= -3.4028234663852886e38) AND (CollapseMm = CollapseMm AND CollapseMm <= 3.4028234663852886e38 AND CollapseMm >= -3.4028234663852886e38);
    IF (ResetCmd AND v_resetGuard) THEN
        v_preheatOK := FALSE;
        v_mainOK := FALSE;
        v_error := 0;
        v_newState := 0;
        v_transitionDone := TRUE;
    END_IF;
ELSIF v_faultTriggered THEN
    v_error := v_faultCode;
    v_newState := 999;
    v_transitionDone := TRUE;
ELSE
    CASE v_state OF
        0:
            IF (AutoMode AND v_startEdge AND WorkpiecePresent AND InsertLocated AND NestOpen AND ElectrodeHome AND (NOT CurrentActive) AND (NOT PulseDone)) THEN
                v_newState := 10;
                v_preheatOK := FALSE;
                v_mainOK := FALSE;
                v_transitionDone := TRUE;
            END_IF;
        10:
            IF NestClosed THEN
                v_newState := 20;
                v_transitionDone := TRUE;
            ELSIF (v_elapsedMs >= 3000) THEN
                v_newState := 999;
                v_error := 110;
                v_transitionDone := TRUE;
            END_IF;
        20:
            IF (ElectrodeContact AND (ForceN >= 600.0)) THEN
                v_newState := 25;
                v_transitionDone := TRUE;
            ELSIF (v_elapsedMs >= 3000) THEN
                v_newState := 999;
                v_error := 120;
                v_transitionDone := TRUE;
            END_IF;
        25:
            IF (v_elapsedMs >= 150) THEN
                v_newState := 30;
                v_transitionDone := TRUE;
            ELSIF (v_elapsedMs >= 3000) THEN
                v_newState := 999;
                v_error := 125;
                v_transitionDone := TRUE;
            END_IF;
        30:
            IF (PulseDone AND (NOT CurrentActive) AND (PulseCurrentKA >= 2.0) AND (PulseCurrentKA <= 3.0) AND (PulseTimeMs >= 30) AND (PulseTimeMs <= 60)) THEN
                v_newState := 35;
                v_preheatOK := TRUE;
                v_transitionDone := TRUE;
            ELSIF (PulseDone AND (NOT CurrentActive)) THEN
                v_newState := 35;
                v_transitionDone := TRUE;
            ELSIF (v_elapsedMs >= 3000) THEN
                v_newState := 999;
                v_error := 130;
                v_transitionDone := TRUE;
            END_IF;
        35:
            IF ((NOT PulseDone) AND v_preheatOK) THEN
                v_newState := 40;
                v_transitionDone := TRUE;
            ELSIF (NOT PulseDone) THEN
                v_newState := 60;
                v_transitionDone := TRUE;
            ELSIF (v_elapsedMs >= 3000) THEN
                v_newState := 999;
                v_error := 135;
                v_transitionDone := TRUE;
            END_IF;
        40:
            IF (v_elapsedMs >= 100) THEN
                v_newState := 50;
                v_transitionDone := TRUE;
            ELSIF (v_elapsedMs >= 3000) THEN
                v_newState := 999;
                v_error := 140;
                v_transitionDone := TRUE;
            END_IF;
        50:
            IF (PulseDone AND (NOT CurrentActive) AND (PulseCurrentKA >= 4.0) AND (PulseCurrentKA <= 6.0) AND (PulseTimeMs >= 100) AND (PulseTimeMs <= 150) AND (CollapseMm >= 0.2) AND (CollapseMm <= 0.5)) THEN
                v_newState := 55;
                v_mainOK := TRUE;
                v_transitionDone := TRUE;
            ELSIF (PulseDone AND (NOT CurrentActive)) THEN
                v_newState := 55;
                v_transitionDone := TRUE;
            ELSIF (v_elapsedMs >= 3000) THEN
                v_newState := 999;
                v_error := 150;
                v_transitionDone := TRUE;
            END_IF;
        55:
            IF (NOT PulseDone) THEN
                v_newState := 60;
                v_transitionDone := TRUE;
            ELSIF (v_elapsedMs >= 3000) THEN
                v_newState := 999;
                v_error := 155;
                v_transitionDone := TRUE;
            END_IF;
        60:
            IF (v_elapsedMs >= 300) THEN
                v_newState := 70;
                v_transitionDone := TRUE;
            ELSIF (v_elapsedMs >= 3000) THEN
                v_newState := 999;
                v_error := 160;
                v_transitionDone := TRUE;
            END_IF;
        70:
            IF ElectrodeHome THEN
                v_newState := 80;
                v_transitionDone := TRUE;
            ELSIF (v_elapsedMs >= 3000) THEN
                v_newState := 999;
                v_error := 170;
                v_transitionDone := TRUE;
            END_IF;
        80:
            IF (NestOpen AND v_preheatOK AND v_mainOK) THEN
                v_newState := 90;
                v_transitionDone := TRUE;
            ELSIF NestOpen THEN
                v_newState := 91;
                v_transitionDone := TRUE;
            ELSIF (v_elapsedMs >= 3000) THEN
                v_newState := 999;
                v_error := 180;
                v_transitionDone := TRUE;
            END_IF;
        90:
            IF (CycleAck AND (NOT WorkpiecePresent)) THEN
                v_newState := 0;
                v_transitionDone := TRUE;
            END_IF;
        91:
            IF (CycleAck AND (NOT WorkpiecePresent)) THEN
                v_newState := 0;
                v_transitionDone := TRUE;
            END_IF;
    END_CASE;
END_IF;

IF v_transitionDone THEN
    v_state := v_newState;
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
LockNestCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70));
UnlockNestCmd := (v_state = 80 AND ElectrodeHome AND (NOT CurrentActive));
ElectrodeDownCmd := (v_state = 20 AND NestClosed AND WorkpiecePresent);
ElectrodeUpCmd := (v_state = 70 AND (NOT CurrentActive));
ForceHoldCmd := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60));
PreheatStart := (v_state = 30 AND ElectrodeContact AND (ForceN >= 500.0) AND NestClosed AND CoolingWaterOK);
MainStart := (v_state = 50 AND v_preheatOK AND ElectrodeContact AND (ForceN >= 500.0) AND NestClosed AND CoolingWaterOK);
PulseAck := (((v_state = 35) OR (v_state = 55)) AND (NOT CurrentActive));
SupplyAbort := (v_state = 999);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);

END_FUNCTION_BLOCK