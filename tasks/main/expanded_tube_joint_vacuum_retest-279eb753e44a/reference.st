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
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    ExpandedJointQualified : BOOL;
    TubeClean : BOOL;
    SheetFaceUsable : BOOL;
    NonWeldedJoint : BOOL;
    NoOverlappingFlare : BOOL;
    SealSetQualified : BOOL;
    JointAccessQualified : BOOL;
    TesterQualified : BOOL;
    CalibrationValid : BOOL;
    AirOK : BOOL;
    HeadHome : BOOL;
    HeadSeated : BOOL;
    SealOpen : BOOL;
    SealClosed : BOOL;
    VacuumIsolated : BOOL;
    IndexLocked : BOOL;
    IndexMoving : BOOL;
    UnitReady : BOOL;
    UnitBusy : BOOL;
    UnitDone : BOOL;
    UnitAlarm : BOOL;
    RecordComplete : BOOL;
    RecordAccepted : BOOL;
    FullWindowCovered : BOOL;
    HandlingPermission : BOOL;
    VacuumKPa : REAL;
    SealPressureBar : REAL;
    IndexAngleDeg : REAL;
    RecordMinVacuumKPa : REAL;
    RecordMaxLossKPa : REAL;
    ResultRecipe : DINT;
    ResultRound : DINT;
    RecordHoldMs : DINT;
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
    HeadSeatCmd : BOOL;
    HeadRetractCmd : BOOL;
    SealCloseCmd : BOOL;
    SealOpenCmd : BOOL;
    VacuumOnCmd : BOOL;
    VentCmd : BOOL;
    Index45Cmd : BOOL;
    IndexZeroCmd : BOOL;
    UnitExecute : BOOL;
    UnitAck : BOOL;
    UnitAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    RetestRecovered : BOOL;
    Quarantine : BOOL;
    UnloadPermit : BOOL;
    RequestedRecipe : DINT;
    RequestedRound : DINT;
END_VAR
VAR
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_startEdge : BOOL;
    v_retained : BOOL;
    v_retestUsed : BOOL;
    v_firstFailed : BOOL;
    v_rejectLatched : BOOL;
    v_seatedSeen : BOOL;
    v_sealedSeen : BOOL;
    v_evacuated : BOOL;
    v_isolatedSeen : BOOL;
    v_testStarted : BOOL;
    v_testSeen : BOOL;
    v_testGood : BOOL;
    v_testCleared : BOOL;
    v_vented : BOOL;
    v_sealReleased : BOOL;
    v_headReturned : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_faultTriggered : BOOL;
    v_faultCode : DINT;
    v_realMax : REAL;
    v_realMin : REAL;
    v_roundCheck : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

v_realMax := 3.4028234663852886e38;
v_realMin := -3.4028234663852886e38;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

v_faultTriggered := FALSE;
v_faultCode := 0;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND HeadHome AND NOT HeadSeated AND SealOpen AND NOT SealClosed AND SealPressureBar <= 0.2 AND VacuumKPa <= 1.0 AND VacuumIsolated AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND IndexLocked AND NOT IndexMoving AND IndexAngleDeg >= 0.0 AND IndexAngleDeg <= 0.5) AND (VacuumKPa = VacuumKPa AND VacuumKPa <= v_realMax AND VacuumKPa >= v_realMin) AND (SealPressureBar = SealPressureBar AND SealPressureBar <= v_realMax AND SealPressureBar >= v_realMin) AND (IndexAngleDeg = IndexAngleDeg AND IndexAngleDeg <= v_realMax AND IndexAngleDeg >= v_realMin) AND (RecordMinVacuumKPa = RecordMinVacuumKPa AND RecordMinVacuumKPa <= v_realMax AND RecordMinVacuumKPa >= v_realMin) AND (RecordMaxLossKPa = RecordMaxLossKPa AND RecordMaxLossKPa <= v_realMax AND RecordMaxLossKPa >= v_realMin);
    IF ResetCmd AND v_resetGuard THEN
        v_retained := FALSE;
        v_retestUsed := FALSE;
        v_firstFailed := FALSE;
        v_rejectLatched := FALSE;
        v_seatedSeen := FALSE;
        v_sealedSeen := FALSE;
        v_evacuated := FALSE;
        v_isolatedSeen := FALSE;
        v_testStarted := FALSE;
        v_testSeen := FALSE;
        v_testGood := FALSE;
        v_testCleared := FALSE;
        v_vented := FALSE;
        v_sealReleased := FALSE;
        v_headReturned := FALSE;
        v_error := 0;
        v_state := 0;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_faultTriggered := TRUE;
        v_faultCode := 1;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 2;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 3;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 4;
    ELSIF NOT (VacuumKPa = VacuumKPa AND VacuumKPa <= v_realMax AND VacuumKPa >= v_realMin) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 900;
    ELSIF NOT (SealPressureBar = SealPressureBar AND SealPressureBar <= v_realMax AND SealPressureBar >= v_realMin) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 901;
    ELSIF NOT (IndexAngleDeg = IndexAngleDeg AND IndexAngleDeg <= v_realMax AND IndexAngleDeg >= v_realMin) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 902;
    ELSIF NOT (RecordMinVacuumKPa = RecordMinVacuumKPa AND RecordMinVacuumKPa <= v_realMax AND RecordMinVacuumKPa >= v_realMin) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 903;
    ELSIF NOT (RecordMaxLossKPa = RecordMaxLossKPa AND RecordMaxLossKPa <= v_realMax AND RecordMaxLossKPa >= v_realMin) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 904;
    ELSIF (NOT AirOK) OR UnitAlarm THEN
        v_faultTriggered := TRUE;
        v_faultCode := 5;
    ELSIF (ClampOpen AND ClampClosed) OR (HeadHome AND HeadSeated) OR (SealOpen AND SealClosed) OR (UnitBusy AND UnitDone) OR (IndexMoving AND IndexLocked) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 6;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 100) OR (v_state = 80) OR (v_state = 85)) AND (NOT WorkpiecePresent OR NOT (ExpandedJointQualified AND TubeClean AND SheetFaceUsable AND NonWeldedJoint AND NoOverlappingFlare AND SealSetQualified AND JointAccessQualified AND TesterQualified AND CalibrationValid)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 7;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 100) OR (v_state = 80)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 8;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND NOT (((IndexLocked AND NOT IndexMoving AND IndexAngleDeg >= 0.0 AND IndexAngleDeg <= 0.5 AND NOT v_retestUsed) OR (IndexLocked AND NOT IndexMoving AND IndexAngleDeg >= 44.5 AND IndexAngleDeg <= 45.5 AND v_retestUsed))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 9;
    ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT (HeadSeated AND NOT HeadHome) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 10;
    ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT (SealClosed AND NOT SealOpen AND SealPressureBar >= 4.0 AND SealPressureBar <= 7.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 11;
    ELSIF ((v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT VacuumIsolated THEN
        v_faultTriggered := TRUE;
        v_faultCode := 12;
    ELSIF ((v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91) OR (v_state = 100)) AND NOT (SealOpen AND NOT SealClosed AND SealPressureBar <= 0.2 AND VacuumKPa <= 1.0 AND VacuumIsolated) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 13;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91) OR (v_state = 100)) AND NOT (HeadHome AND NOT HeadSeated AND SealOpen AND NOT SealClosed AND SealPressureBar <= 0.2 AND VacuumKPa <= 1.0 AND VacuumIsolated AND UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 14;
    ELSIF (UnitBusy AND ((v_state <> 45) AND (v_state <> 50) AND (v_state <> 55))) OR (UnitDone AND ((v_state <> 50) AND (v_state <> 55))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 15;
    ELSIF (v_state = 50) AND NOT UnitBusy AND NOT UnitDone THEN
        v_faultTriggered := TRUE;
        v_faultCode := 16;
    ELSIF UnitDone AND (NOT RecordComplete OR NOT FullWindowCovered OR ResultRecipe <> 72 OR RecordHoldMs < 1000 OR (v_retestUsed AND ResultRound <> 2) OR (NOT v_retestUsed AND ResultRound <> 1)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 17;
    ELSIF ((v_state <> 45) AND (v_state <> 50) AND (v_state <> 55) AND (v_state <> 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 18;
    ELSIF (VacuumKPa < 0.0) OR (VacuumKPa > 90.0) OR (SealPressureBar < 0.0) OR (SealPressureBar > 7.5) OR (IndexAngleDeg < 0.0) OR (IndexAngleDeg > 46.0) OR (RecordMinVacuumKPa < 0.0) OR (RecordMinVacuumKPa > 90.0) OR (RecordMaxLossKPa < 0.0) OR (RecordMaxLossKPa > 90.0) OR (RecordHoldMs < 0) OR (RecordHoldMs > 5000) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 19;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND NOT (IndexLocked AND NOT IndexMoving AND IndexAngleDeg >= 0.0 AND IndexAngleDeg <= 0.5) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 20;
    END_IF;

    IF v_faultTriggered THEN
        v_state := 999;
        v_error := v_faultCode;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND ExpandedJointQualified AND TubeClean AND SheetFaceUsable AND NonWeldedJoint AND NoOverlappingFlare AND SealSetQualified AND JointAccessQualified AND TesterQualified AND CalibrationValid AND WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND HeadHome AND NOT HeadSeated AND SealOpen AND NOT SealClosed AND SealPressureBar <= 0.2 AND VacuumKPa <= 1.0 AND VacuumIsolated AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND IndexLocked AND NOT IndexMoving AND IndexAngleDeg >= 0.0 AND IndexAngleDeg <= 0.5 THEN
                    v_state := 10;
                    v_retained := FALSE;
                    v_retestUsed := FALSE;
                    v_firstFailed := FALSE;
                    v_rejectLatched := FALSE;
                    v_seatedSeen := FALSE;
                    v_sealedSeen := FALSE;
                    v_evacuated := FALSE;
                    v_isolatedSeen := FALSE;
                    v_testStarted := FALSE;
                    v_testSeen := FALSE;
                    v_testGood := FALSE;
                    v_testCleared := FALSE;
                    v_vented := FALSE;
                    v_sealReleased := FALSE;
                    v_headReturned := FALSE;
                END_IF;
            10:
                IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                    v_state := 20;
                    v_retained := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 110;
                END_IF;
            20:
                IF HeadSeated AND NOT HeadHome THEN
                    v_state := 25;
                    v_seatedSeen := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            25:
                IF SealClosed AND NOT SealOpen AND SealPressureBar >= 4.0 AND SealPressureBar <= 7.0 THEN
                    v_state := 30;
                    v_sealedSeen := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 125;
                END_IF;
            30:
                IF VacuumKPa >= 55.0 THEN
                    v_state := 40;
                    v_evacuated := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            40:
                IF VacuumIsolated AND UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_state := 45;
                    v_isolatedSeen := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            45:
                IF UnitBusy THEN
                    v_state := 50;
                    v_testStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 145;
                END_IF;
            50:
                IF UnitDone AND NOT UnitBusy AND RecordAccepted AND RecordMinVacuumKPa >= 50.0 AND RecordMaxLossKPa <= 2.0 THEN
                    v_state := 55;
                    v_testSeen := TRUE;
                    v_testGood := TRUE;
                ELSIF UnitDone AND NOT UnitBusy AND v_retestUsed THEN
                    v_state := 55;
                    v_testSeen := TRUE;
                    v_rejectLatched := TRUE;
                ELSIF UnitDone AND NOT UnitBusy THEN
                    v_state := 55;
                    v_testSeen := TRUE;
                    v_firstFailed := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            55:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_state := 60;
                    v_testCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 155;
                END_IF;
            60:
                IF VacuumKPa <= 1.0 AND VacuumIsolated THEN
                    v_state := 65;
                    v_vented := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            65:
                IF SealOpen AND NOT SealClosed AND SealPressureBar <= 0.2 THEN
                    v_state := 70;
                    v_sealReleased := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 165;
                END_IF;
            70:
                IF HeadHome AND NOT HeadSeated AND SealOpen AND NOT SealClosed AND SealPressureBar <= 0.2 AND VacuumKPa <= 1.0 AND VacuumIsolated AND UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_state := 75;
                    v_headReturned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 170;
                END_IF;
            75:
                IF v_firstFailed AND NOT v_retestUsed AND NOT v_testGood AND NOT v_rejectLatched THEN
                    v_state := 100;
                ELSIF v_testGood OR v_rejectLatched THEN
                    v_state := 80;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 175;
                END_IF;
            100:
                IF IndexLocked AND NOT IndexMoving AND IndexAngleDeg >= 44.5 AND IndexAngleDeg <= 45.5 THEN
                    v_state := 20;
                    v_retestUsed := TRUE;
                    v_seatedSeen := FALSE;
                    v_sealedSeen := FALSE;
                    v_evacuated := FALSE;
                    v_isolatedSeen := FALSE;
                    v_testStarted := FALSE;
                    v_testSeen := FALSE;
                    v_testGood := FALSE;
                    v_testCleared := FALSE;
                    v_vented := FALSE;
                    v_sealReleased := FALSE;
                    v_headReturned := FALSE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 200;
                END_IF;
            80:
                IF IndexLocked AND NOT IndexMoving AND IndexAngleDeg >= 0.0 AND IndexAngleDeg <= 0.5 THEN
                    v_state := 85;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 180;
                END_IF;
            85:
                IF ClampOpen AND NOT ClampClosed AND v_testGood AND NOT v_rejectLatched THEN
                    v_state := 90;
                    v_retained := FALSE;
                ELSIF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
                    v_state := 91;
                    v_retained := FALSE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 185;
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
ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 100) OR (v_state = 80)) OR ((v_state = 999) AND v_retained AND NOT ClampOpen);
ClampOpenCmd := (v_state = 85) AND HeadHome AND NOT HeadSeated AND SealOpen AND NOT SealClosed AND SealPressureBar <= 0.2 AND VacuumKPa <= 1.0 AND VacuumIsolated AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND IndexLocked AND NOT IndexMoving AND IndexAngleDeg >= 0.0 AND IndexAngleDeg <= 0.5 AND HandlingPermission;
HeadSeatCmd := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND (((IndexLocked AND NOT IndexMoving AND IndexAngleDeg >= 0.0 AND IndexAngleDeg <= 0.5 AND NOT v_retestUsed) OR (IndexLocked AND NOT IndexMoving AND IndexAngleDeg >= 44.5 AND IndexAngleDeg <= 45.5 AND v_retestUsed)));
HeadRetractCmd := (v_state = 70) AND SealOpen AND NOT SealClosed AND SealPressureBar <= 0.2 AND VacuumKPa <= 1.0 AND VacuumIsolated AND UnitReady AND NOT UnitBusy AND NOT UnitDone;
SealCloseCmd := ((v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) OR ((v_state = 999) AND ((VacuumKPa > 1.0) OR (SealPressureBar > 0.2)) AND NOT SealOpen);
SealOpenCmd := (v_state = 65) AND VacuumKPa <= 1.0 AND VacuumIsolated AND UnitReady AND NOT UnitBusy AND NOT UnitDone;
VacuumOnCmd := (v_state = 30) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND HeadSeated AND NOT HeadHome AND SealClosed AND NOT SealOpen AND SealPressureBar >= 4.0 AND SealPressureBar <= 7.0;
VentCmd := (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91) OR (v_state = 100) OR (v_state = 999);
Index45Cmd := (v_state = 100) AND HeadHome AND NOT HeadSeated AND SealOpen AND NOT SealClosed AND SealPressureBar <= 0.2 AND VacuumKPa <= 1.0 AND VacuumIsolated AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen;
IndexZeroCmd := (v_state = 80) AND HeadHome AND NOT HeadSeated AND SealOpen AND NOT SealClosed AND SealPressureBar <= 0.2 AND VacuumKPa <= 1.0 AND VacuumIsolated AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen;
UnitExecute := (v_state = 45) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND HeadSeated AND NOT HeadHome AND SealClosed AND NOT SealOpen AND SealPressureBar >= 4.0 AND SealPressureBar <= 7.0 AND VacuumIsolated AND UnitReady AND NOT UnitBusy AND NOT UnitDone;
UnitAck := (v_state = 55);
UnitAbort := (v_state = 999);
RequestedRecipe := 72;
IF v_retestUsed THEN
    RequestedRound := 2;
ELSE
    RequestedRound := 1;
END_IF;
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
RetestRecovered := (v_state = 90) AND v_retestUsed AND v_firstFailed;
Quarantine := v_rejectLatched OR ((v_state = 999) AND v_testStarted);
UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND HeadHome AND NOT HeadSeated AND SealOpen AND NOT SealClosed AND SealPressureBar <= 0.2 AND VacuumKPa <= 1.0 AND VacuumIsolated AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND IndexLocked AND NOT IndexMoving AND IndexAngleDeg >= 0.0 AND IndexAngleDeg <= 0.5 AND ClampOpen AND NOT ClampClosed AND HandlingPermission;

END_FUNCTION_BLOCK