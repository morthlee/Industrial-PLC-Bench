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
    VisionReady : BOOL;
    VisionBusy : BOOL;
    VisionDone : BOOL;
    VisionOK : BOOL;
    VisionAlarm : BOOL;
    VisionJob : DINT;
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
    VisionExecute : BOOL;
    VisionAck : BOOL;
    VisionAbort : BOOL;
    VisionJobRequest : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_oldState : DINT;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_startEdge : BOOL;
    v_stripped : BOOL := FALSE;
    v_qualified : BOOL := FALSE;
    v_stripOptPassed : BOOL := FALSE;
    v_resetGuard : BOOL;
    v_faultCode : DINT;
    v_faultActive : BOOL;
    fb_edge : User_RiseEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_faultActive := FALSE;
v_faultCode := 0;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND PressReady AND NOT PressAlarm AND PressHome AND NOT PressDone AND GripOpen AND NOT GripClosed AND BladeOpen AND NOT BladeClosed AND CarriageHome AND NOT AtStripEnd AND NOT AtCrimp AND VisionReady AND NOT VisionBusy AND NOT VisionDone AND NOT VisionAlarm) AND (StripLengthMm = StripLengthMm AND StripLengthMm <= 3.4028234663852886e38 AND StripLengthMm >= -3.4028234663852886e38) AND (CrimpHeightMm = CrimpHeightMm AND CrimpHeightMm <= 3.4028234663852886e38 AND CrimpHeightMm >= -3.4028234663852886e38) AND (PeakForceN = PeakForceN AND PeakForceN <= 3.4028234663852886e38 AND PeakForceN >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_stripped := FALSE;
        v_qualified := FALSE;
        v_stripOptPassed := FALSE;
        v_state := 0;
        v_error := 0;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_faultActive := TRUE;
        v_faultCode := 1;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faultActive := TRUE;
        v_faultCode := 2;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faultActive := TRUE;
        v_faultCode := 3;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_faultActive := TRUE;
        v_faultCode := 4;
    ELSIF NOT (StripLengthMm = StripLengthMm AND StripLengthMm <= 3.4028234663852886e38 AND StripLengthMm >= -3.4028234663852886e38) THEN
        v_faultActive := TRUE;
        v_faultCode := 900;
    ELSIF NOT (CrimpHeightMm = CrimpHeightMm AND CrimpHeightMm <= 3.4028234663852886e38 AND CrimpHeightMm >= -3.4028234663852886e38) THEN
        v_faultActive := TRUE;
        v_faultCode := 901;
    ELSIF NOT (PeakForceN = PeakForceN AND PeakForceN <= 3.4028234663852886e38 AND PeakForceN >= -3.4028234663852886e38) THEN
        v_faultActive := TRUE;
        v_faultCode := 902;
    ELSIF (NOT AirOK) OR (NOT PressReady) OR PressAlarm THEN
        v_faultActive := TRUE;
        v_faultCode := 5;
    ELSIF (GripOpen AND GripClosed) OR (BladeOpen AND BladeClosed) THEN
        v_faultActive := TRUE;
        v_faultCode := 10;
    ELSIF (CarriageHome AND (AtStripEnd OR AtCrimp)) OR (AtStripEnd AND AtCrimp) THEN
        v_faultActive := TRUE;
        v_faultCode := 11;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND NOT GripClosed THEN
        v_faultActive := TRUE;
        v_faultCode := 12;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND NOT WorkpiecePresent THEN
        v_faultActive := TRUE;
        v_faultCode := 13;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND NOT PressHome THEN
        v_faultActive := TRUE;
        v_faultCode := 14;
    ELSIF ((v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80)) AND NOT BladeOpen THEN
        v_faultActive := TRUE;
        v_faultCode := 15;
    ELSIF (v_state = 30) AND NOT BladeClosed THEN
        v_faultActive := TRUE;
        v_faultCode := 16;
    ELSIF ((v_state = 50) OR (v_state = 60)) AND (NOT TerminalReady OR NOT SlugClear) THEN
        v_faultActive := TRUE;
        v_faultCode := 17;
    ELSIF (v_state = 60) AND NOT AtCrimp THEN
        v_faultActive := TRUE;
        v_faultCode := 18;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND PressDone THEN
        v_faultActive := TRUE;
        v_faultCode := 19;
    ELSIF (StripLengthMm < 0.0) OR (CrimpHeightMm < 0.0) OR (PeakForceN < 0.0) OR (PeakForceN > 2000.0) THEN
        v_faultActive := TRUE;
        v_faultCode := 20;
    ELSIF ((v_state = 46) OR (v_state = 47) OR (v_state = 48)) AND (VisionBusy OR VisionDone) AND (VisionJob <> 1) THEN
        v_faultActive := TRUE;
        v_faultCode := 421;
    ELSIF ((v_state = 46) OR (v_state = 47) OR (v_state = 48)) AND NOT AtStripEnd THEN
        v_faultActive := TRUE;
        v_faultCode := 431;
    ELSIF VisionAlarm THEN
        v_faultActive := TRUE;
        v_faultCode := 440;
    ELSIF VisionBusy AND VisionDone THEN
        v_faultActive := TRUE;
        v_faultCode := 441;
    ELSIF VisionBusy AND NOT ((v_state = 46) OR (v_state = 47) OR (v_state = 48)) THEN
        v_faultActive := TRUE;
        v_faultCode := 442;
    ELSIF VisionDone AND NOT ((v_state = 47) OR (v_state = 48)) THEN
        v_faultActive := TRUE;
        v_faultCode := 443;
    ELSIF (v_state = 47) AND NOT VisionBusy AND NOT VisionDone THEN
        v_faultActive := TRUE;
        v_faultCode := 444;
    ELSIF ((v_state = 46) OR (v_state = 47) OR (v_state = 48)) AND (NOT GripClosed OR NOT BladeOpen OR NOT PressHome OR NOT WorkpiecePresent) THEN
        v_faultActive := TRUE;
        v_faultCode := 445;
    END_IF;

    IF v_faultActive THEN
        v_state := 999;
        v_error := v_faultCode;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND GripOpen AND BladeOpen AND CarriageHome AND PressHome AND TerminalReady AND NOT PressDone AND VisionReady AND NOT VisionBusy AND NOT VisionDone AND NOT VisionAlarm THEN
                    v_state := 10;
                    v_stripped := FALSE;
                    v_qualified := FALSE;
                    v_stripOptPassed := FALSE;
                END_IF;
            10:
                IF GripClosed THEN
                    v_state := 20;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 110;
                END_IF;
            20:
                IF BladeClosed THEN
                    v_state := 30;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            30:
                IF AtStripEnd AND (StripLengthMm >= 4.8) AND (StripLengthMm <= 5.2) THEN
                    v_state := 40;
                    v_stripped := TRUE;
                ELSIF AtStripEnd THEN
                    v_state := 40;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            40:
                IF BladeOpen THEN
                    v_state := 45;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            45:
                IF (v_elapsedMs >= 200) AND SlugClear AND v_stripped THEN
                    v_state := 46;
                ELSIF (v_elapsedMs >= 200) AND SlugClear THEN
                    v_state := 70;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 145;
                END_IF;
            50:
                IF AtCrimp THEN
                    v_state := 60;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            60:
                IF PressDone AND PressHome AND (CrimpHeightMm >= 1.2) AND (CrimpHeightMm <= 1.3) AND (PeakForceN >= 800.0) AND (PeakForceN <= 1400.0) THEN
                    v_state := 65;
                    v_qualified := TRUE;
                ELSIF PressDone AND PressHome THEN
                    v_state := 65;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            65:
                IF NOT PressDone THEN
                    v_state := 70;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 165;
                END_IF;
            70:
                IF CarriageHome THEN
                    v_state := 80;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 170;
                END_IF;
            80:
                IF GripOpen AND v_stripped AND v_qualified AND v_stripOptPassed THEN
                    v_state := 90;
                ELSIF GripOpen THEN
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
            46:
                IF VisionBusy THEN
                    v_state := 47;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 146;
                END_IF;
            47:
                IF VisionDone AND NOT VisionBusy AND VisionOK THEN
                    v_state := 48;
                    v_stripOptPassed := TRUE;
                ELSIF VisionDone AND NOT VisionBusy THEN
                    v_state := 48;
                    v_stripped := FALSE;
                    v_qualified := FALSE;
                    v_stripOptPassed := FALSE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 147;
                END_IF;
            48:
                IF VisionReady AND NOT VisionDone AND NOT VisionBusy AND v_stripOptPassed THEN
                    v_state := 50;
                ELSIF VisionReady AND NOT VisionDone AND NOT VisionBusy THEN
                    v_state := 70;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 148;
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
IF (v_state = 0) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999) THEN
    Busy := FALSE;
ELSE
    Busy := TRUE;
END_IF;
IF (v_state = 90) OR (v_state = 91) THEN
    CycleDone := TRUE;
ELSE
    CycleDone := FALSE;
END_IF;
IF v_state = 999 THEN
    Fault := TRUE;
ELSE
    Fault := FALSE;
END_IF;
FaultCode := v_error;
GoodCount := v_goodCount;
RejectCount := v_rejectCount;

IF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) OR ((v_state = 46) OR (v_state = 47) OR (v_state = 48)) THEN
    GripCloseCmd := TRUE;
ELSE
    GripCloseCmd := FALSE;
END_IF;
IF (v_state = 80) AND CarriageHome AND BladeOpen AND PressHome THEN
    GripOpenCmd := TRUE;
ELSE
    GripOpenCmd := FALSE;
END_IF;
IF ((v_state = 20) OR (v_state = 30)) AND GripClosed AND PressHome THEN
    BladeCloseCmd := TRUE;
ELSE
    BladeCloseCmd := FALSE;
END_IF;
IF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80)) OR ((v_state = 46) OR (v_state = 47) OR (v_state = 48)) THEN
    BladeOpenCmd := TRUE;
ELSE
    BladeOpenCmd := FALSE;
END_IF;
IF (v_state = 30) AND BladeClosed AND GripClosed AND PressHome THEN
    StripPullCmd := TRUE;
ELSE
    StripPullCmd := FALSE;
END_IF;
IF (v_state = 45) AND BladeOpen AND PressHome THEN
    SlugBlowCmd := TRUE;
ELSE
    SlugBlowCmd := FALSE;
END_IF;
IF (v_state = 50) AND v_stripped AND SlugClear AND BladeOpen AND GripClosed AND PressHome THEN
    TransferCmd := TRUE;
ELSE
    TransferCmd := FALSE;
END_IF;
IF (v_state = 60) AND v_stripped AND SlugClear AND BladeOpen AND GripClosed AND AtCrimp AND TerminalReady THEN
    CrimpExecute := TRUE;
ELSE
    CrimpExecute := FALSE;
END_IF;
IF (v_state = 65) AND PressHome THEN
    PressAck := TRUE;
ELSE
    PressAck := FALSE;
END_IF;
IF (v_state = 70) AND BladeOpen AND PressHome THEN
    CarriageReturnCmd := TRUE;
ELSE
    CarriageReturnCmd := FALSE;
END_IF;
IF v_state = 999 THEN
    AbortCmd := TRUE;
ELSE
    AbortCmd := FALSE;
END_IF;
IF v_state = 90 THEN
    QualityOK := TRUE;
ELSE
    QualityOK := FALSE;
END_IF;
IF v_state = 91 THEN
    QualityNOK := TRUE;
ELSE
    QualityNOK := FALSE;
END_IF;
IF (v_state = 46) AND AtStripEnd AND GripClosed AND BladeOpen AND PressHome AND WorkpiecePresent THEN
    VisionExecute := TRUE;
ELSE
    VisionExecute := FALSE;
END_IF;
IF v_state = 48 THEN
    VisionAck := TRUE;
ELSE
    VisionAck := FALSE;
END_IF;
IF v_state = 999 THEN
    VisionAbort := TRUE;
ELSE
    VisionAbort := FALSE;
END_IF;
IF (v_state = 46) OR (v_state = 47) OR (v_state = 48) THEN
    VisionJobRequest := 1;
ELSE
    VisionJobRequest := 0;
END_IF;

END_FUNCTION_BLOCK