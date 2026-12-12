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
    ShaftLocated : BOOL;
    SupportQualified : BOOL;
    MaterialQualified : BOOL;
    RecipeQualified : BOOL;
    MetrologyQualified : BOOL;
    CalibrationValid : BOOL;
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    UnitReady : BOOL;
    UnitBusy : BOOL;
    UnitDone : BOOL;
    UnitAlarm : BOOL;
    RecordComplete : BOOL;
    CoverageComplete : BOOL;
    PlanValid : BOOL;
    RecordAccepted : BOOL;
    AtCorrectionAngle : BOOL;
    SpindleStopped : BOOL;
    SpindleHeld : BOOL;
    ProbeHome : BOOL;
    RamHome : BOOL;
    LoadRemoved : BOOL;
    CrackDetected : BOOL;
    HandlingPermission : BOOL;
    ResultStep : DINT;
    ResultCycle : DINT;
    ResultRecipe : DINT;
    PlanCycle : DINT;
    AppliedPlanCycle : DINT;
    RunoutMm : REAL;
    LiveForceN : REAL;
    LiveStrokeMm : REAL;
    LiveSpeedRpm : REAL;
    RecordPeakForceN : REAL;
    RecordStrokeMm : REAL;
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
    UnitExecute : BOOL;
    UnitAck : BOOL;
    UnitAbort : BOOL;
    CorrectionInhibit : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    UnloadPermit : BOOL;
    RequestedStep : DINT;
    RequestedCycle : DINT;
    RequestedRecipe : DINT;
    CorrectionsUsed : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_error : DINT := 0;
    v_retained : BOOL := FALSE;
    v_scanStarted : BOOL := FALSE;
    v_scanSeen : BOOL := FALSE;
    v_scanCleared : BOOL := FALSE;
    v_qualified : BOOL := FALSE;
    v_needsCorrection : BOOL := FALSE;
    v_orientStarted : BOOL := FALSE;
    v_orientSeen : BOOL := FALSE;
    v_orientGood : BOOL := FALSE;
    v_orientCleared : BOOL := FALSE;
    v_correctionStarted : BOOL := FALSE;
    v_correctionSeen : BOOL := FALSE;
    v_correctionGood : BOOL := FALSE;
    v_correctionCleared : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_releaseVerified : BOOL := FALSE;
    v_correctionCount : DINT := 0;
    v_measuredCycle : DINT := -1;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_faultCode : DINT;
    v_faultTriggered : BOOL;
    v_transitioned : BOOL;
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

v_faultCode := 0;
v_faultTriggered := FALSE;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND NOT UnitAlarm AND NOT CrackDetected AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SpindleStopped AND SpindleHeld AND LiveSpeedRpm = 0.0 AND ProbeHome AND RamHome AND LoadRemoved AND LiveForceN <= 2.0 AND LiveStrokeMm <= 0.1)
        AND (RunoutMm = RunoutMm AND RunoutMm <= v_realMax AND RunoutMm >= v_realMin)
        AND (LiveForceN = LiveForceN AND LiveForceN <= v_realMax AND LiveForceN >= v_realMin)
        AND (LiveStrokeMm = LiveStrokeMm AND LiveStrokeMm <= v_realMax AND LiveStrokeMm >= v_realMin)
        AND (LiveSpeedRpm = LiveSpeedRpm AND LiveSpeedRpm <= v_realMax AND LiveSpeedRpm >= v_realMin)
        AND (RecordPeakForceN = RecordPeakForceN AND RecordPeakForceN <= v_realMax AND RecordPeakForceN >= v_realMin)
        AND (RecordStrokeMm = RecordStrokeMm AND RecordStrokeMm <= v_realMax AND RecordStrokeMm >= v_realMin);

    IF ResetCmd AND v_resetGuard THEN
        v_retained := FALSE;
        v_scanStarted := FALSE;
        v_scanSeen := FALSE;
        v_scanCleared := FALSE;
        v_qualified := FALSE;
        v_needsCorrection := FALSE;
        v_orientStarted := FALSE;
        v_orientSeen := FALSE;
        v_orientGood := FALSE;
        v_orientCleared := FALSE;
        v_correctionStarted := FALSE;
        v_correctionSeen := FALSE;
        v_correctionGood := FALSE;
        v_correctionCleared := FALSE;
        v_rejectLatched := FALSE;
        v_releaseVerified := FALSE;
        v_correctionCount := 0;
        v_measuredCycle := -1;
        v_state := 0;
        v_error := 0;
        v_transitioned := TRUE;
    ELSE
        v_transitioned := FALSE;
    END_IF;
ELSE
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
    ELSIF NOT (RunoutMm = RunoutMm AND RunoutMm <= v_realMax AND RunoutMm >= v_realMin) THEN
        v_faultCode := 900;
        v_faultTriggered := TRUE;
    ELSIF NOT (LiveForceN = LiveForceN AND LiveForceN <= v_realMax AND LiveForceN >= v_realMin) THEN
        v_faultCode := 901;
        v_faultTriggered := TRUE;
    ELSIF NOT (LiveStrokeMm = LiveStrokeMm AND LiveStrokeMm <= v_realMax AND LiveStrokeMm >= v_realMin) THEN
        v_faultCode := 902;
        v_faultTriggered := TRUE;
    ELSIF NOT (LiveSpeedRpm = LiveSpeedRpm AND LiveSpeedRpm <= v_realMax AND LiveSpeedRpm >= v_realMin) THEN
        v_faultCode := 903;
        v_faultTriggered := TRUE;
    ELSIF NOT (RecordPeakForceN = RecordPeakForceN AND RecordPeakForceN <= v_realMax AND RecordPeakForceN >= v_realMin) THEN
        v_faultCode := 904;
        v_faultTriggered := TRUE;
    ELSIF NOT (RecordStrokeMm = RecordStrokeMm AND RecordStrokeMm <= v_realMax AND RecordStrokeMm >= v_realMin) THEN
        v_faultCode := 905;
        v_faultTriggered := TRUE;
    ELSIF UnitAlarm OR CrackDetected THEN
        v_faultCode := 5;
        v_faultTriggered := TRUE;
    ELSIF (ClampOpen AND ClampClosed) OR (UnitBusy AND UnitDone) THEN
        v_faultCode := 6;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND (NOT WorkpiecePresent OR NOT (ShaftLocated AND SupportQualified AND MaterialQualified AND RecipeQualified AND MetrologyQualified AND CalibrationValid)) THEN
        v_faultCode := 7;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
        v_faultCode := 8;
        v_faultTriggered := TRUE;
    ELSIF UnitBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70)) THEN
        v_faultCode := 9;
        v_faultTriggered := TRUE;
    ELSIF UnitDone AND ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 65) AND (v_state <> 70)) THEN
        v_faultCode := 10;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 25) OR (v_state = 45) OR (v_state = 65)) AND NOT UnitBusy AND NOT UnitDone THEN
        v_faultCode := 11;
        v_faultTriggered := TRUE;
    ELSIF UnitDone AND (NOT RecordComplete OR ResultRecipe <> 64 OR ResultCycle <> v_correctionCount) THEN
        v_faultCode := 12;
        v_faultTriggered := TRUE;
    ELSIF UnitDone AND (((v_state = 25) OR (v_state = 30)) AND ResultStep <> 1) OR (UnitDone AND ((v_state = 45) OR (v_state = 50)) AND ResultStep <> 2) OR (UnitDone AND ((v_state = 65) OR (v_state = 70)) AND ResultStep <> 3) THEN
        v_faultCode := 13;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 25) OR (v_state = 30)) AND UnitDone AND NOT CoverageComplete THEN
        v_faultCode := 14;
        v_faultTriggered := TRUE;
    ELSIF ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
        v_faultCode := 15;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND NOT (SpindleStopped AND SpindleHeld AND LiveSpeedRpm = 0.0 AND ProbeHome AND RamHome AND LoadRemoved AND LiveForceN <= 2.0 AND LiveStrokeMm <= 0.1) THEN
        v_faultCode := 16;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (RamHome AND LoadRemoved AND LiveForceN <= 2.0 AND LiveStrokeMm <= 0.1) THEN
        v_faultCode := 17;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND (NOT PlanValid OR PlanCycle <> v_correctionCount) THEN
        v_faultCode := 18;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND NOT (SpindleStopped AND SpindleHeld AND LiveSpeedRpm = 0.0 AND ProbeHome AND AtCorrectionAngle AND AppliedPlanCycle = v_correctionCount) THEN
        v_faultCode := 19;
        v_faultTriggered := TRUE;
    ELSIF (LiveForceN < 0.0) OR (LiveForceN > 1300.0) OR (LiveStrokeMm < 0.0) OR (LiveStrokeMm > 2.5) OR (LiveSpeedRpm < -10.0) OR (LiveSpeedRpm > 10.0) THEN
        v_faultCode := 20;
        v_faultTriggered := TRUE;
    ELSIF (RunoutMm < 0.0) OR (RunoutMm > 5.0) OR (RecordPeakForceN < 0.0) OR (RecordPeakForceN > 1300.0) OR (RecordStrokeMm < 0.0) OR (RecordStrokeMm > 2.5) THEN
        v_faultCode := 21;
        v_faultTriggered := TRUE;
    END_IF;

    IF v_faultTriggered THEN
        v_state := 999;
        v_error := v_faultCode;
        v_transitioned := TRUE;
    ELSE
        v_transitioned := FALSE;
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ShaftLocated AND SupportQualified AND MaterialQualified AND RecipeQualified AND MetrologyQualified AND CalibrationValid AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SpindleStopped AND SpindleHeld AND LiveSpeedRpm = 0.0 AND ProbeHome AND RamHome AND LoadRemoved AND LiveForceN <= 2.0 AND LiveStrokeMm <= 0.1 THEN
                    v_state := 10;
                    v_retained := FALSE;
                    v_scanStarted := FALSE;
                    v_scanSeen := FALSE;
                    v_scanCleared := FALSE;
                    v_qualified := FALSE;
                    v_needsCorrection := FALSE;
                    v_orientStarted := FALSE;
                    v_orientSeen := FALSE;
                    v_orientGood := FALSE;
                    v_orientCleared := FALSE;
                    v_correctionStarted := FALSE;
                    v_correctionSeen := FALSE;
                    v_correctionGood := FALSE;
                    v_correctionCleared := FALSE;
                    v_rejectLatched := FALSE;
                    v_releaseVerified := FALSE;
                    v_correctionCount := 0;
                    v_measuredCycle := -1;
                    v_transitioned := TRUE;
                END_IF;
            10:
                IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                    v_state := 20;
                    v_retained := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 110;
                    v_transitioned := TRUE;
                END_IF;
            20:
                IF UnitBusy THEN
                    v_state := 25;
                    v_scanStarted := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 120;
                    v_transitioned := TRUE;
                END_IF;
            25:
                IF UnitDone AND NOT UnitBusy AND RunoutMm <= 0.05 THEN
                    v_state := 30;
                    v_scanSeen := TRUE;
                    v_qualified := TRUE;
                    v_measuredCycle := v_correctionCount;
                    v_transitioned := TRUE;
                ELSIF UnitDone AND NOT UnitBusy AND RunoutMm <= 0.3 AND v_correctionCount < 3 AND PlanValid THEN
                    v_state := 30;
                    v_scanSeen := TRUE;
                    v_needsCorrection := TRUE;
                    v_measuredCycle := v_correctionCount;
                    v_transitioned := TRUE;
                ELSIF UnitDone AND NOT UnitBusy THEN
                    v_state := 30;
                    v_scanSeen := TRUE;
                    v_rejectLatched := TRUE;
                    v_measuredCycle := v_correctionCount;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 125;
                    v_transitioned := TRUE;
                END_IF;
            30:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_state := 35;
                    v_scanCleared := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 130;
                    v_transitioned := TRUE;
                END_IF;
            35:
                IF SpindleStopped AND SpindleHeld AND LiveSpeedRpm = 0.0 AND ProbeHome AND RamHome AND LoadRemoved AND LiveForceN <= 2.0 AND LiveStrokeMm <= 0.1 AND (v_qualified OR v_rejectLatched) THEN
                    v_state := 80;
                    v_transitioned := TRUE;
                ELSIF SpindleStopped AND SpindleHeld AND LiveSpeedRpm = 0.0 AND ProbeHome AND RamHome AND LoadRemoved AND LiveForceN <= 2.0 AND LiveStrokeMm <= 0.1 AND v_needsCorrection AND NOT v_qualified AND NOT v_rejectLatched THEN
                    v_state := 40;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 135;
                    v_transitioned := TRUE;
                END_IF;
            40:
                IF UnitBusy THEN
                    v_state := 45;
                    v_orientStarted := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 140;
                    v_transitioned := TRUE;
                END_IF;
            45:
                IF UnitDone AND NOT UnitBusy AND RecordAccepted THEN
                    v_state := 50;
                    v_orientSeen := TRUE;
                    v_orientGood := TRUE;
                    v_transitioned := TRUE;
                ELSIF UnitDone AND NOT UnitBusy THEN
                    v_state := 50;
                    v_orientSeen := TRUE;
                    v_rejectLatched := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 145;
                    v_transitioned := TRUE;
                END_IF;
            50:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_state := 55;
                    v_orientCleared := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 150;
                    v_transitioned := TRUE;
                END_IF;
            55:
                IF SpindleStopped AND SpindleHeld AND LiveSpeedRpm = 0.0 AND ProbeHome AND RamHome AND LoadRemoved AND LiveForceN <= 2.0 AND LiveStrokeMm <= 0.1 AND v_rejectLatched THEN
                    v_state := 80;
                    v_transitioned := TRUE;
                ELSIF SpindleStopped AND SpindleHeld AND LiveSpeedRpm = 0.0 AND ProbeHome AND AtCorrectionAngle AND AppliedPlanCycle = v_correctionCount AND RamHome AND LoadRemoved AND LiveForceN <= 2.0 AND LiveStrokeMm <= 0.1 AND v_orientGood AND NOT v_rejectLatched THEN
                    v_state := 60;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 155;
                    v_transitioned := TRUE;
                END_IF;
            60:
                IF UnitBusy THEN
                    v_state := 65;
                    v_correctionStarted := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 160;
                    v_transitioned := TRUE;
                END_IF;
            65:
                IF UnitDone AND NOT UnitBusy AND RecordAccepted AND RecordPeakForceN <= 1200.0 AND RecordStrokeMm <= 2.0 THEN
                    v_state := 70;
                    v_correctionSeen := TRUE;
                    v_correctionGood := TRUE;
                    v_transitioned := TRUE;
                ELSIF UnitDone AND NOT UnitBusy THEN
                    v_state := 70;
                    v_correctionSeen := TRUE;
                    v_rejectLatched := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 165;
                    v_transitioned := TRUE;
                END_IF;
            70:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_state := 75;
                    v_correctionCleared := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 170;
                    v_transitioned := TRUE;
                END_IF;
            75:
                IF SpindleStopped AND SpindleHeld AND LiveSpeedRpm = 0.0 AND ProbeHome AND RamHome AND LoadRemoved AND LiveForceN <= 2.0 AND LiveStrokeMm <= 0.1 AND v_rejectLatched THEN
                    v_state := 80;
                    v_correctionCount := v_correctionCount + 1;
                    v_transitioned := TRUE;
                ELSIF SpindleStopped AND SpindleHeld AND LiveSpeedRpm = 0.0 AND ProbeHome AND RamHome AND LoadRemoved AND LiveForceN <= 2.0 AND LiveStrokeMm <= 0.1 AND v_correctionGood AND NOT v_rejectLatched THEN
                    v_state := 20;
                    v_correctionCount := v_correctionCount + 1;
                    v_scanStarted := FALSE;
                    v_scanSeen := FALSE;
                    v_scanCleared := FALSE;
                    v_qualified := FALSE;
                    v_needsCorrection := FALSE;
                    v_orientStarted := FALSE;
                    v_orientSeen := FALSE;
                    v_orientGood := FALSE;
                    v_orientCleared := FALSE;
                    v_correctionStarted := FALSE;
                    v_correctionSeen := FALSE;
                    v_correctionGood := FALSE;
                    v_correctionCleared := FALSE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 175;
                    v_transitioned := TRUE;
                END_IF;
            80:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone AND SpindleStopped AND SpindleHeld AND LiveSpeedRpm = 0.0 AND ProbeHome AND RamHome AND LoadRemoved AND LiveForceN <= 2.0 AND LiveStrokeMm <= 0.1 THEN
                    v_state := 85;
                    v_releaseVerified := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 180;
                    v_transitioned := TRUE;
                END_IF;
            85:
                IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
                    v_state := 91;
                    v_retained := FALSE;
                    v_transitioned := TRUE;
                ELSIF ClampOpen AND NOT ClampClosed AND v_qualified AND NOT v_rejectLatched THEN
                    v_state := 90;
                    v_retained := FALSE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 185;
                    v_transitioned := TRUE;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_state := 0;
                    v_transitioned := TRUE;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_state := 0;
                    v_transitioned := TRUE;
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
IF ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999)) THEN
    Busy := TRUE;
ELSE
    Busy := FALSE;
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
IF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) OR ((v_state = 999) AND v_retained AND NOT ClampOpen) THEN
    ClampCloseCmd := TRUE;
ELSE
    ClampCloseCmd := FALSE;
END_IF;
IF (v_state = 85) AND SpindleStopped AND SpindleHeld AND LiveSpeedRpm = 0.0 AND ProbeHome AND RamHome AND LoadRemoved AND LiveForceN <= 2.0 AND LiveStrokeMm <= 0.1 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND HandlingPermission THEN
    ClampOpenCmd := TRUE;
ELSE
    ClampOpenCmd := FALSE;
END_IF;
IF ((v_state = 20) OR (v_state = 40) OR (v_state = 60)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ShaftLocated AND SupportQualified AND MaterialQualified AND RecipeQualified AND MetrologyQualified AND CalibrationValid AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SpindleStopped AND SpindleHeld AND LiveSpeedRpm = 0.0 AND ProbeHome AND RamHome AND LoadRemoved AND LiveForceN <= 2.0 AND LiveStrokeMm <= 0.1 AND ((v_state <> 40) OR (v_needsCorrection AND PlanValid AND PlanCycle = v_correctionCount)) AND ((v_state <> 60) OR (v_correctionCount < 3 AND v_needsCorrection AND SpindleStopped AND SpindleHeld AND LiveSpeedRpm = 0.0 AND ProbeHome AND AtCorrectionAngle AND AppliedPlanCycle = v_correctionCount)) THEN
    UnitExecute := TRUE;
ELSE
    UnitExecute := FALSE;
END_IF;
IF (v_state = 30) OR (v_state = 50) OR (v_state = 70) THEN
    UnitAck := TRUE;
ELSE
    UnitAck := FALSE;
END_IF;
IF v_state = 999 THEN
    UnitAbort := TRUE;
ELSE
    UnitAbort := FALSE;
END_IF;
IF (v_state <> 60) AND (v_state <> 65) THEN
    CorrectionInhibit := TRUE;
ELSE
    CorrectionInhibit := FALSE;
END_IF;
IF (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) THEN
    RequestedStep := 1;
ELSIF (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) THEN
    RequestedStep := 2;
ELSIF (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) THEN
    RequestedStep := 3;
ELSE
    RequestedStep := 0;
END_IF;
RequestedCycle := v_correctionCount;
RequestedRecipe := 64;
CorrectionsUsed := v_correctionCount;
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
IF v_rejectLatched OR ((v_state = 999) AND v_scanStarted) THEN
    Quarantine := TRUE;
ELSE
    Quarantine := FALSE;
END_IF;
IF ((v_state = 90) OR (v_state = 91)) AND SpindleStopped AND SpindleHeld AND LiveSpeedRpm = 0.0 AND ProbeHome AND RamHome AND LoadRemoved AND LiveForceN <= 2.0 AND LiveStrokeMm <= 0.1 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND ClampOpen AND NOT ClampClosed AND HandlingPermission THEN
    UnloadPermit := TRUE;
ELSE
    UnloadPermit := FALSE;
END_IF;

END_FUNCTION_BLOCK