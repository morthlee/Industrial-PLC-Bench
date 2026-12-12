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
    GripOpen : BOOL;
    GripClosed : BOOL;
    BladeOpen : BOOL;
    BladeClosed : BOOL;
    CarriageHome : BOOL;
    AtStripEnd : BOOL;
    AtCrimp : BOOL;
    SlugClear : BOOL;
    TerminalReady : BOOL;
    PressHome : BOOL;
    PressDone : BOOL;
    PressReady : BOOL;
    PressAlarm : BOOL;
    AirOK : BOOL;
    StripLengthMm : REAL;
    CrimpHeightMm : REAL;
    PeakForceN : REAL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    GripCloseCmd : BOOL;
    GripOpenCmd : BOOL;
    BladeCloseCmd : BOOL;
    BladeOpenCmd : BOOL;
    StripPullCmd : BOOL;
    SlugBlowCmd : BOOL;
    TransferCmd : BOOL;
    CrimpExecute : BOOL;
    PressAck : BOOL;
    CarriageReturnCmd : BOOL;
    AbortCmd : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_stripped : BOOL := FALSE;
    v_qualified : BOOL := FALSE;
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    v_resetGuard : BOOL := FALSE;
    v_faultDetected : BOOL := FALSE;
    v_faultCode : DINT := 0;
    v_transitionGoto : DINT := 0;
    v_hasTransition : BOOL := FALSE;
    v_setStripped : BOOL := FALSE;
    v_setQualified : BOOL := FALSE;
    v_setError : DINT := 0;
    v_hasSetError : BOOL := FALSE;
    v_hasSetStripped : BOOL := FALSE;
    v_hasSetQualified : BOOL := FALSE;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_faultDetected := FALSE;
v_faultCode := 0;

IF NOT SafetyOK THEN
    v_faultDetected := TRUE;
    v_faultCode := 1;
ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
    v_faultDetected := TRUE;
    v_faultCode := 2;
ELSIF (NOT AutoMode) AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
    v_faultDetected := TRUE;
    v_faultCode := 3;
ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
    v_faultDetected := TRUE;
    v_faultCode := 4;
ELSIF NOT (StripLengthMm = StripLengthMm AND StripLengthMm <= 3.4028234663852886e38 AND StripLengthMm >= -3.4028234663852886e38) THEN
    v_faultDetected := TRUE;
    v_faultCode := 900;
ELSIF NOT (CrimpHeightMm = CrimpHeightMm AND CrimpHeightMm <= 3.4028234663852886e38 AND CrimpHeightMm >= -3.4028234663852886e38) THEN
    v_faultDetected := TRUE;
    v_faultCode := 901;
ELSIF NOT (PeakForceN = PeakForceN AND PeakForceN <= 3.4028234663852886e38 AND PeakForceN >= -3.4028234663852886e38) THEN
    v_faultDetected := TRUE;
    v_faultCode := 902;
ELSIF (NOT AirOK) OR (NOT PressReady) OR PressAlarm THEN
    v_faultDetected := TRUE;
    v_faultCode := 5;
ELSIF ((GripOpen AND GripClosed) OR (BladeOpen AND BladeClosed)) THEN
    v_faultDetected := TRUE;
    v_faultCode := 10;
ELSIF ((CarriageHome AND (AtStripEnd OR AtCrimp)) OR (AtStripEnd AND AtCrimp)) THEN
    v_faultDetected := TRUE;
    v_faultCode := 11;
ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND (NOT GripClosed) THEN
    v_faultDetected := TRUE;
    v_faultCode := 12;
ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND (NOT WorkpiecePresent) THEN
    v_faultDetected := TRUE;
    v_faultCode := 13;
ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT PressHome) THEN
    v_faultDetected := TRUE;
    v_faultCode := 14;
ELSIF ((v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80)) AND (NOT BladeOpen) THEN
    v_faultDetected := TRUE;
    v_faultCode := 15;
ELSIF (v_state = 30) AND (NOT BladeClosed) THEN
    v_faultDetected := TRUE;
    v_faultCode := 16;
ELSIF ((v_state = 50) OR (v_state = 60)) AND ((NOT TerminalReady) OR (NOT SlugClear)) THEN
    v_faultDetected := TRUE;
    v_faultCode := 17;
ELSIF (v_state = 60) AND (NOT AtCrimp) THEN
    v_faultDetected := TRUE;
    v_faultCode := 18;
ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND PressDone THEN
    v_faultDetected := TRUE;
    v_faultCode := 19;
ELSIF (StripLengthMm < 0.0) OR (CrimpHeightMm < 0.0) OR (PeakForceN < 0.0) OR (PeakForceN > 2000.0) THEN
    v_faultDetected := TRUE;
    v_faultCode := 20;
END_IF;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND PressReady AND (NOT PressAlarm) AND PressHome AND (NOT PressDone) AND GripOpen AND (NOT GripClosed) AND BladeOpen AND (NOT BladeClosed) AND CarriageHome AND (NOT AtStripEnd) AND (NOT AtCrimp)) AND (StripLengthMm = StripLengthMm AND StripLengthMm <= 3.4028234663852886e38 AND StripLengthMm >= -3.4028234663852886e38) AND (CrimpHeightMm = CrimpHeightMm AND CrimpHeightMm <= 3.4028234663852886e38 AND CrimpHeightMm >= -3.4028234663852886e38) AND (PeakForceN = PeakForceN AND PeakForceN <= 3.4028234663852886e38 AND PeakForceN >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_stripped := FALSE;
        v_qualified := FALSE;
        v_state := 0;
        v_error := 0;
    END_IF;
ELSIF v_faultDetected THEN
    v_state := 999;
    v_error := v_faultCode;
ELSE
    v_hasTransition := FALSE;
    v_transitionGoto := 0;
    v_hasSetStripped := FALSE;
    v_hasSetQualified := FALSE;
    v_hasSetError := FALSE;
    v_setStripped := FALSE;
    v_setQualified := FALSE;
    v_setError := 0;

    CASE v_state OF
        0:
            IF AutoMode AND v_startEdge AND WorkpiecePresent AND GripOpen AND BladeOpen AND CarriageHome AND PressHome AND TerminalReady AND (NOT PressDone) THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 10;
                v_hasSetStripped := TRUE;
                v_setStripped := FALSE;
                v_hasSetQualified := TRUE;
                v_setQualified := FALSE;
            END_IF;
        10:
            IF GripClosed THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 20;
            ELSIF v_elapsedMs >= 3000 THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 999;
                v_hasSetError := TRUE;
                v_setError := 110;
            END_IF;
        20:
            IF BladeClosed THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 30;
            ELSIF v_elapsedMs >= 3000 THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 999;
                v_hasSetError := TRUE;
                v_setError := 120;
            END_IF;
        30:
            IF AtStripEnd AND (StripLengthMm >= 4.8) AND (StripLengthMm <= 5.2) THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 40;
                v_hasSetStripped := TRUE;
                v_setStripped := TRUE;
            ELSIF AtStripEnd THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 40;
            ELSIF v_elapsedMs >= 3000 THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 999;
                v_hasSetError := TRUE;
                v_setError := 130;
            END_IF;
        40:
            IF BladeOpen THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 45;
            ELSIF v_elapsedMs >= 3000 THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 999;
                v_hasSetError := TRUE;
                v_setError := 140;
            END_IF;
        45:
            IF (v_elapsedMs >= 200) AND SlugClear AND v_stripped THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 50;
            ELSIF (v_elapsedMs >= 200) AND SlugClear THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 70;
            ELSIF v_elapsedMs >= 3000 THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 999;
                v_hasSetError := TRUE;
                v_setError := 145;
            END_IF;
        50:
            IF AtCrimp THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 60;
            ELSIF v_elapsedMs >= 3000 THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 999;
                v_hasSetError := TRUE;
                v_setError := 150;
            END_IF;
        60:
            IF PressDone AND PressHome AND (CrimpHeightMm >= 1.2) AND (CrimpHeightMm <= 1.3) AND (PeakForceN >= 800.0) AND (PeakForceN <= 1400.0) THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 65;
                v_hasSetQualified := TRUE;
                v_setQualified := TRUE;
            ELSIF PressDone AND PressHome THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 65;
            ELSIF v_elapsedMs >= 3000 THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 999;
                v_hasSetError := TRUE;
                v_setError := 160;
            END_IF;
        65:
            IF (NOT PressDone) THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 70;
            ELSIF v_elapsedMs >= 3000 THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 999;
                v_hasSetError := TRUE;
                v_setError := 165;
            END_IF;
        70:
            IF CarriageHome THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 80;
            ELSIF v_elapsedMs >= 3000 THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 999;
                v_hasSetError := TRUE;
                v_setError := 170;
            END_IF;
        80:
            IF GripOpen AND v_stripped AND v_qualified THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 90;
            ELSIF GripOpen THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 91;
            ELSIF v_elapsedMs >= 3000 THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 999;
                v_hasSetError := TRUE;
                v_setError := 180;
            END_IF;
        90:
            IF CycleAck AND (NOT WorkpiecePresent) THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 0;
            END_IF;
        91:
            IF CycleAck AND (NOT WorkpiecePresent) THEN
                v_hasTransition := TRUE;
                v_transitionGoto := 0;
            END_IF;
    END_CASE;

    IF v_hasTransition THEN
        IF v_hasSetStripped THEN
            v_stripped := v_setStripped;
        END_IF;
        IF v_hasSetQualified THEN
            v_qualified := v_setQualified;
        END_IF;
        IF v_hasSetError THEN
            v_error := v_setError;
        END_IF;
        v_state := v_transitionGoto;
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
Busy := (v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999);
CycleDone := (v_state = 90) OR (v_state = 91);
Fault := (v_state = 999);
FaultCode := v_error;
GoodCount := v_goodCount;
RejectCount := v_rejectCount;

GripCloseCmd := (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70);
GripOpenCmd := (v_state = 80) AND CarriageHome AND BladeOpen AND PressHome;
BladeCloseCmd := ((v_state = 20) OR (v_state = 30)) AND GripClosed AND PressHome;
BladeOpenCmd := (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80);
StripPullCmd := (v_state = 30) AND BladeClosed AND GripClosed AND PressHome;
SlugBlowCmd := (v_state = 45) AND BladeOpen AND PressHome;
TransferCmd := (v_state = 50) AND v_stripped AND SlugClear AND BladeOpen AND GripClosed AND PressHome;
CrimpExecute := (v_state = 60) AND v_stripped AND SlugClear AND BladeOpen AND GripClosed AND AtCrimp AND TerminalReady;
PressAck := (v_state = 65) AND PressHome;
CarriageReturnCmd := (v_state = 70) AND BladeOpen AND PressHome;
AbortCmd := (v_state = 999);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);

END_FUNCTION_BLOCK