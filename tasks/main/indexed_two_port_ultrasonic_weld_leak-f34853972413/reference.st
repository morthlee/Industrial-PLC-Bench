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
    HornHome : BOOL;
    HornContact : BOOL;
    AxisStopped : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    AcousticGuardClosed : BOOL;
    PartsSeated : BOOL;
    MaterialMatched : BOOL;
    EnergyDirectorPresent : BOOL;
    ToolingQualified : BOOL;
    GeneratorReady : BOOL;
    GeneratorBusy : BOOL;
    GeneratorDone : BOOL;
    GeneratorAlarm : BOOL;
    SonicsActive : BOOL;
    JointSolidified : BOOL;
    ForceN : REAL;
    WeldEnergyJ : REAL;
    CollapseMm : REAL;
    WeldTimeMs : DINT;
    GeneratorRecipe : DINT;
    IndexReady : BOOL;
    IndexBusy : BOOL;
    IndexDone : BOOL;
    IndexAlarm : BOOL;
    IndexLocked : BOOL;
    IndexAtA : BOOL;
    IndexAtB : BOOL;
    LeakReady : BOOL;
    LeakBusy : BOOL;
    LeakDone : BOOL;
    LeakAlarm : BOOL;
    ConnectorClear : BOOL;
    LeakReferenceValid : BOOL;
    PartTestReady : BOOL;
    LeakRecipe : DINT;
    ResidualPressureKPa : REAL;
    TestPressureKPa : REAL;
    LeakDropPa : REAL;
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
    ApproachCmd : BOOL;
    ForceHoldCmd : BOOL;
    UnloadCmd : BOOL;
    RetractCmd : BOOL;
    WeldExecute : BOOL;
    GeneratorAck : BOOL;
    GeneratorAbort : BOOL;
    AxisAbort : BOOL;
    Quarantine : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    WeldRequest : DINT;
    IndexExecute : BOOL;
    IndexAck : BOOL;
    IndexAbort : BOOL;
    IndexTarget : DINT;
    JointRequest : DINT;
    LeakExecute : BOOL;
    LeakAck : BOOL;
    LeakAbort : BOOL;
    LeakRequest : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_triggerReached : BOOL := FALSE;
    v_weldStarted : BOOL := FALSE;
    v_sonicsSeen : BOOL := FALSE;
    v_weldQualified : BOOL := FALSE;
    v_held : BOOL := FALSE;
    v_unloaded : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_secondJoint : BOOL := FALSE;
    v_firstJointQualified : BOOL := FALSE;
    v_secondJointQualified : BOOL := FALSE;
    v_leakQualified : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_faultCode : DINT;
    v_faultFound : BOOL;
    v_transition : BOOL;
    v_goto : DINT;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

v_faultFound := FALSE;
v_faultCode := 0;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND DriveReady AND NOT DriveAlarm AND NOT GeneratorAlarm AND ClampOpen AND NOT ClampClosed AND NOT WorkpiecePresent AND HornHome AND NOT HornContact AND AxisStopped AND (ForceN <= 5.0) AND GeneratorReady AND NOT GeneratorBusy AND NOT GeneratorDone AND NOT SonicsActive AND NOT IndexAlarm AND IndexReady AND IndexLocked AND NOT IndexBusy AND NOT IndexDone AND IndexAtA AND NOT IndexAtB AND LeakReady AND ConnectorClear AND NOT LeakBusy AND NOT LeakDone AND (ResidualPressureKPa <= 5.0) AND LeakReferenceValid AND NOT LeakAlarm) AND (ForceN = ForceN) AND (ForceN <= 3.4028234663852886e38) AND (ForceN >= -3.4028234663852886e38) AND (WeldEnergyJ = WeldEnergyJ) AND (WeldEnergyJ <= 3.4028234663852886e38) AND (WeldEnergyJ >= -3.4028234663852886e38) AND (CollapseMm = CollapseMm) AND (CollapseMm <= 3.4028234663852886e38) AND (CollapseMm >= -3.4028234663852886e38) AND (ResidualPressureKPa = ResidualPressureKPa) AND (ResidualPressureKPa <= 3.4028234663852886e38) AND (ResidualPressureKPa >= -3.4028234663852886e38) AND (TestPressureKPa = TestPressureKPa) AND (TestPressureKPa <= 3.4028234663852886e38) AND (TestPressureKPa >= -3.4028234663852886e38) AND (LeakDropPa = LeakDropPa) AND (LeakDropPa <= 3.4028234663852886e38) AND (LeakDropPa >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_state := 0;
        v_error := 0;
        v_triggerReached := FALSE;
        v_weldStarted := FALSE;
        v_sonicsSeen := FALSE;
        v_weldQualified := FALSE;
        v_held := FALSE;
        v_unloaded := FALSE;
        v_rejectLatched := FALSE;
        v_secondJoint := FALSE;
        v_firstJointQualified := FALSE;
        v_secondJointQualified := FALSE;
        v_leakQualified := FALSE;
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
    ELSIF NOT (ForceN = ForceN) OR NOT (ForceN <= 3.4028234663852886e38) OR NOT (ForceN >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 900;
    ELSIF NOT (WeldEnergyJ = WeldEnergyJ) OR NOT (WeldEnergyJ <= 3.4028234663852886e38) OR NOT (WeldEnergyJ >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 901;
    ELSIF NOT (CollapseMm = CollapseMm) OR NOT (CollapseMm <= 3.4028234663852886e38) OR NOT (CollapseMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 902;
    ELSIF NOT (ResidualPressureKPa = ResidualPressureKPa) OR NOT (ResidualPressureKPa <= 3.4028234663852886e38) OR NOT (ResidualPressureKPa >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 903;
    ELSIF NOT (TestPressureKPa = TestPressureKPa) OR NOT (TestPressureKPa <= 3.4028234663852886e38) OR NOT (TestPressureKPa >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 904;
    ELSIF NOT (LeakDropPa = LeakDropPa) OR NOT (LeakDropPa <= 3.4028234663852886e38) OR NOT (LeakDropPa >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 905;
    ELSIF (NOT AirOK) OR (NOT DriveReady) OR DriveAlarm OR GeneratorAlarm THEN
        v_faultFound := TRUE;
        v_faultCode := 5;
    ELSIF (ClampClosed AND ClampOpen) OR (HornHome AND HornContact) THEN
        v_faultFound := TRUE;
        v_faultCode := 6;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80)) AND ((NOT WorkpiecePresent) OR (NOT PartsSeated) OR (NOT AcousticGuardClosed) OR (NOT (MaterialMatched AND EnergyDirectorPresent AND ToolingQualified))) THEN
        v_faultFound := TRUE;
        v_faultCode := 7;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND (NOT ClampClosed) THEN
        v_faultFound := TRUE;
        v_faultCode := 8;
    ELSIF ((v_state = 25) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50)) AND (NOT (HornContact AND (NOT HornHome) AND (ForceN >= 80.0))) THEN
        v_faultFound := TRUE;
        v_faultCode := 9;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT (HornHome AND (NOT HornContact) AND AxisStopped AND (ForceN <= 5.0))) THEN
        v_faultFound := TRUE;
        v_faultCode := 10;
    ELSIF ((v_state <> 40) AND (v_state <> 41) AND (v_state <> 999)) AND SonicsActive THEN
        v_faultFound := TRUE;
        v_faultCode := 11;
    ELSIF ((v_state = 60) OR (v_state = 70) OR (v_state = 80)) AND (NOT JointSolidified) THEN
        v_faultFound := TRUE;
        v_faultCode := 12;
    ELSIF (v_state = 70) AND (ForceN > 5.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 13;
    ELSIF (ForceN < 0.0) OR (ForceN > 250.0) OR (WeldEnergyJ < 0.0) OR (WeldEnergyJ > 300.0) OR (CollapseMm < 0.0) OR (CollapseMm > 0.8) OR (WeldTimeMs < 0) OR (WeldTimeMs > 2000) THEN
        v_faultFound := TRUE;
        v_faultCode := 14;
    ELSIF GeneratorBusy AND GeneratorDone THEN
        v_faultFound := TRUE;
        v_faultCode := 15;
    ELSIF GeneratorBusy AND ((v_state <> 40) AND (v_state <> 41) AND (v_state <> 42)) THEN
        v_faultFound := TRUE;
        v_faultCode := 16;
    ELSIF GeneratorDone AND ((v_state <> 41) AND (v_state <> 42)) THEN
        v_faultFound := TRUE;
        v_faultCode := 17;
    ELSIF (v_state = 41) AND (NOT GeneratorBusy) AND (NOT GeneratorDone) THEN
        v_faultFound := TRUE;
        v_faultCode := 18;
    ELSIF ((v_state = 41) OR (v_state = 42)) AND GeneratorDone AND (GeneratorRecipe <> 4) THEN
        v_faultFound := TRUE;
        v_faultCode := 19;
    ELSIF ((v_state <> 40) AND (v_state <> 41) AND (v_state <> 42) AND (v_state <> 999)) AND (NOT (GeneratorReady AND (NOT GeneratorBusy) AND (NOT GeneratorDone) AND (NOT SonicsActive))) THEN
        v_faultFound := TRUE;
        v_faultCode := 20;
    ELSIF IndexAlarm THEN
        v_faultFound := TRUE;
        v_faultCode := 600;
    ELSIF IndexAtA AND IndexAtB THEN
        v_faultFound := TRUE;
        v_faultCode := 601;
    ELSIF IndexBusy AND IndexDone THEN
        v_faultFound := TRUE;
        v_faultCode := 602;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 200)) AND ((NOT (IndexReady AND IndexLocked AND (NOT IndexBusy) AND (NOT IndexDone))) OR ((v_secondJoint) AND (NOT IndexAtB)) OR ((NOT v_secondJoint) AND (NOT IndexAtA))) THEN
        v_faultFound := TRUE;
        v_faultCode := 603;
    ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND ((NOT (ClampClosed AND WorkpiecePresent AND PartsSeated AND AcousticGuardClosed)) OR (NOT (HornHome AND (NOT HornContact) AND AxisStopped AND (ForceN <= 5.0) AND JointSolidified AND (NOT SonicsActive) AND GeneratorReady AND (NOT GeneratorBusy) AND (NOT GeneratorDone)))) THEN
        v_faultFound := TRUE;
        v_faultCode := 604;
    ELSIF IndexBusy AND ((v_state <> 201) AND (v_state <> 202) AND (v_state <> 203)) THEN
        v_faultFound := TRUE;
        v_faultCode := 605;
    ELSIF IndexDone AND ((v_state <> 202) AND (v_state <> 203)) THEN
        v_faultFound := TRUE;
        v_faultCode := 606;
    ELSIF (v_state = 202) AND (NOT IndexBusy) AND (NOT IndexDone) THEN
        v_faultFound := TRUE;
        v_faultCode := 607;
    ELSIF (v_state = 202) AND IndexDone AND ((NOT IndexLocked) OR (NOT ((v_secondJoint AND IndexAtA AND (NOT IndexAtB)) OR ((NOT v_secondJoint) AND IndexAtB AND (NOT IndexAtA))))) THEN
        v_faultFound := TRUE;
        v_faultCode := 608;
    ELSIF ((v_state = 0) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND ((NOT (IndexReady AND IndexLocked AND (NOT IndexBusy) AND (NOT IndexDone))) OR (NOT IndexAtA) OR IndexAtB) THEN
        v_faultFound := TRUE;
        v_faultCode := 609;
    ELSIF LeakAlarm OR (NOT LeakReferenceValid) THEN
        v_faultFound := TRUE;
        v_faultCode := 700;
    ELSIF (ResidualPressureKPa < -1.0) OR (ResidualPressureKPa > 40.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 701;
    ELSIF LeakBusy AND LeakDone THEN
        v_faultFound := TRUE;
        v_faultCode := 702;
    ELSIF LeakBusy AND ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212)) THEN
        v_faultFound := TRUE;
        v_faultCode := 703;
    ELSIF LeakDone AND ((v_state <> 211) AND (v_state <> 212)) THEN
        v_faultFound := TRUE;
        v_faultCode := 704;
    ELSIF (v_state = 211) AND (NOT LeakBusy) AND (NOT LeakDone) THEN
        v_faultFound := TRUE;
        v_faultCode := 705;
    ELSIF ((v_state = 211) OR (v_state = 212)) AND LeakDone AND (LeakRecipe <> 7) THEN
        v_faultFound := TRUE;
        v_faultCode := 706;
    ELSIF ((v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND (NOT (ClampClosed AND (NOT ClampOpen) AND WorkpiecePresent AND PartsSeated AND AcousticGuardClosed AND JointSolidified AND HornHome AND (NOT HornContact) AND AxisStopped AND (ForceN <= 5.0))) THEN
        v_faultFound := TRUE;
        v_faultCode := 707;
    ELSIF ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212) AND (v_state <> 999)) AND (NOT (LeakReady AND ConnectorClear AND (NOT LeakBusy) AND (NOT LeakDone) AND (ResidualPressureKPa <= 5.0))) THEN
        v_faultFound := TRUE;
        v_faultCode := 708;
    ELSIF ((v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND (NOT PartTestReady) THEN
        v_faultFound := TRUE;
        v_faultCode := 709;
    ELSIF (TestPressureKPa < 0.0) OR (TestPressureKPa > 40.0) OR (LeakDropPa < -10.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 710;
    ELSIF ((v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND (NOT (IndexReady AND IndexLocked AND IndexAtA AND (NOT IndexAtB) AND (NOT IndexBusy) AND (NOT IndexDone))) THEN
        v_faultFound := TRUE;
        v_faultCode := 610;
    END_IF;

    IF v_faultFound THEN
        v_state := 999;
        v_error := v_faultCode;
    ELSE
        v_transition := FALSE;
        v_goto := v_state;
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND PartsSeated AND ClampOpen AND AcousticGuardClosed AND HornHome AND (NOT HornContact) AND AxisStopped AND (ForceN <= 5.0) AND GeneratorReady AND (NOT GeneratorBusy) AND (NOT GeneratorDone) AND (NOT SonicsActive) AND MaterialMatched AND EnergyDirectorPresent AND ToolingQualified AND IndexReady AND IndexLocked AND (NOT IndexBusy) AND (NOT IndexDone) AND IndexAtA AND (NOT IndexAtB) AND LeakReady AND ConnectorClear AND (NOT LeakBusy) AND (NOT LeakDone) AND (ResidualPressureKPa <= 5.0) THEN
                    v_transition := TRUE;
                    v_goto := 10;
                    v_triggerReached := FALSE;
                    v_weldStarted := FALSE;
                    v_sonicsSeen := FALSE;
                    v_weldQualified := FALSE;
                    v_held := FALSE;
                    v_unloaded := FALSE;
                    v_rejectLatched := FALSE;
                    v_secondJoint := FALSE;
                    v_firstJointQualified := FALSE;
                    v_secondJointQualified := FALSE;
                    v_leakQualified := FALSE;
                END_IF;
            10:
                IF ClampClosed THEN
                    v_transition := TRUE;
                    v_goto := 20;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 110;
                END_IF;
            20:
                IF HornContact AND (ForceN >= 100.0) THEN
                    v_transition := TRUE;
                    v_goto := 25;
                    v_triggerReached := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 120;
                END_IF;
            25:
                IF GeneratorReady AND (NOT GeneratorBusy) AND (NOT GeneratorDone) AND (NOT SonicsActive) THEN
                    v_transition := TRUE;
                    v_goto := 40;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 125;
                END_IF;
            40:
                IF GeneratorBusy THEN
                    v_transition := TRUE;
                    v_goto := 41;
                    v_weldStarted := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 140;
                END_IF;
            41:
                IF SonicsActive AND (NOT v_sonicsSeen) THEN
                    v_transition := TRUE;
                    v_goto := 41;
                    v_sonicsSeen := TRUE;
                ELSIF GeneratorDone AND (NOT GeneratorBusy) AND (NOT SonicsActive) AND v_sonicsSeen AND (WeldEnergyJ >= 190.0) AND (WeldEnergyJ <= 210.0) AND (CollapseMm >= 0.2) AND (CollapseMm <= 0.4) AND (WeldTimeMs >= 200) AND (WeldTimeMs <= 1000) THEN
                    v_transition := TRUE;
                    v_goto := 42;
                    v_weldQualified := TRUE;
                ELSIF GeneratorDone AND (NOT GeneratorBusy) AND (NOT SonicsActive) THEN
                    v_transition := TRUE;
                    v_goto := 42;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 141;
                END_IF;
            42:
                IF GeneratorReady AND (NOT GeneratorBusy) AND (NOT GeneratorDone) AND (NOT SonicsActive) THEN
                    v_transition := TRUE;
                    v_goto := 50;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 142;
                END_IF;
            50:
                IF (v_elapsedMs >= 400) AND JointSolidified THEN
                    v_transition := TRUE;
                    v_goto := 60;
                    v_held := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 150;
                END_IF;
            60:
                IF ForceN <= 5.0 THEN
                    v_transition := TRUE;
                    v_goto := 70;
                    v_unloaded := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 160;
                END_IF;
            70:
                IF HornHome AND (NOT HornContact) AND AxisStopped AND (ForceN <= 5.0) THEN
                    v_transition := TRUE;
                    v_goto := 200;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 170;
                END_IF;
            80:
                IF ClampOpen AND v_rejectLatched THEN
                    v_transition := TRUE;
                    v_goto := 91;
                ELSIF ClampOpen AND v_weldQualified AND (NOT v_rejectLatched) AND v_firstJointQualified AND v_secondJointQualified AND v_leakQualified THEN
                    v_transition := TRUE;
                    v_goto := 90;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 180;
                END_IF;
            90:
                IF CycleAck AND (NOT WorkpiecePresent) THEN
                    v_transition := TRUE;
                    v_goto := 0;
                END_IF;
            91:
                IF CycleAck AND (NOT WorkpiecePresent) THEN
                    v_transition := TRUE;
                    v_goto := 0;
                END_IF;
            200:
                IF (NOT v_secondJoint) AND v_rejectLatched AND v_triggerReached AND v_weldStarted AND v_held AND v_unloaded THEN
                    v_transition := TRUE;
                    v_goto := 80;
                ELSIF (NOT v_secondJoint) AND v_weldQualified AND (NOT v_rejectLatched) AND v_triggerReached AND v_weldStarted AND v_held AND v_unloaded THEN
                    v_transition := TRUE;
                    v_goto := 201;
                    v_firstJointQualified := TRUE;
                ELSIF v_secondJoint AND v_weldQualified AND (NOT v_rejectLatched) AND v_triggerReached AND v_weldStarted AND v_held AND v_unloaded THEN
                    v_transition := TRUE;
                    v_goto := 201;
                    v_secondJointQualified := TRUE;
                ELSIF v_secondJoint AND v_rejectLatched AND v_triggerReached AND v_weldStarted AND v_held AND v_unloaded THEN
                    v_transition := TRUE;
                    v_goto := 201;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 300;
                END_IF;
            201:
                IF IndexBusy THEN
                    v_transition := TRUE;
                    v_goto := 202;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 301;
                END_IF;
            202:
                IF IndexDone AND (NOT IndexBusy) AND IndexLocked AND ((v_secondJoint AND IndexAtA AND (NOT IndexAtB)) OR ((NOT v_secondJoint) AND IndexAtB AND (NOT IndexAtA))) THEN
                    v_transition := TRUE;
                    v_goto := 203;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 302;
                END_IF;
            203:
                IF IndexReady AND IndexLocked AND (NOT IndexBusy) AND (NOT IndexDone) AND v_secondJoint AND IndexAtA AND (NOT IndexAtB) AND v_rejectLatched THEN
                    v_transition := TRUE;
                    v_goto := 80;
                ELSIF IndexReady AND IndexLocked AND (NOT IndexBusy) AND (NOT IndexDone) AND v_secondJoint AND IndexAtA AND (NOT IndexAtB) AND v_firstJointQualified AND v_secondJointQualified AND (NOT v_rejectLatched) THEN
                    v_transition := TRUE;
                    v_goto := 210;
                ELSIF IndexReady AND IndexLocked AND (NOT IndexBusy) AND (NOT IndexDone) AND (NOT v_secondJoint) AND IndexAtB AND (NOT IndexAtA) THEN
                    v_transition := TRUE;
                    v_goto := 20;
                    v_secondJoint := TRUE;
                    v_triggerReached := FALSE;
                    v_weldStarted := FALSE;
                    v_sonicsSeen := FALSE;
                    v_weldQualified := FALSE;
                    v_held := FALSE;
                    v_unloaded := FALSE;
                    v_rejectLatched := FALSE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 303;
                END_IF;
            210:
                IF LeakBusy THEN
                    v_transition := TRUE;
                    v_goto := 211;
                ELSIF v_elapsedMs >= 8000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 310;
                END_IF;
            211:
                IF LeakDone AND (NOT LeakBusy) AND (TestPressureKPa >= 28.0) AND (TestPressureKPa <= 32.0) AND (LeakDropPa >= -10.0) AND (LeakDropPa <= 100.0) THEN
                    v_transition := TRUE;
                    v_goto := 212;
                    v_leakQualified := TRUE;
                ELSIF LeakDone AND (NOT LeakBusy) THEN
                    v_transition := TRUE;
                    v_goto := 212;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 8000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 311;
                END_IF;
            212:
                IF LeakReady AND ConnectorClear AND (NOT LeakBusy) AND (NOT LeakDone) AND (ResidualPressureKPa <= 5.0) THEN
                    v_transition := TRUE;
                    v_goto := 213;
                ELSIF v_elapsedMs >= 8000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 312;
                END_IF;
            213:
                IF v_leakQualified OR v_rejectLatched THEN
                    v_transition := TRUE;
                    v_goto := 80;
                ELSIF v_elapsedMs >= 8000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_error := 313;
                END_IF;
        END_CASE;
        IF v_transition THEN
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
ClampCloseCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) OR ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203))) OR ((v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213));
ClampOpenCmd := (v_state = 80) AND HornHome AND (NOT HornContact) AND AxisStopped AND (ForceN <= 5.0) AND GeneratorReady AND (NOT GeneratorBusy) AND (NOT GeneratorDone) AND (NOT SonicsActive) AND IndexReady AND IndexLocked AND (NOT IndexBusy) AND (NOT IndexDone) AND IndexAtA AND (NOT IndexAtB) AND LeakReady AND ConnectorClear AND (NOT LeakBusy) AND (NOT LeakDone) AND (ResidualPressureKPa <= 5.0);
ApproachCmd := (v_state = 20) AND ClampClosed AND WorkpiecePresent AND PartsSeated AND GeneratorReady AND (NOT GeneratorBusy) AND (NOT GeneratorDone) AND (NOT SonicsActive);
ForceHoldCmd := ((v_state = 25) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50));
UnloadCmd := (v_state = 60) AND GeneratorReady AND (NOT GeneratorBusy) AND (NOT GeneratorDone) AND (NOT SonicsActive) AND JointSolidified;
RetractCmd := (v_state = 70) AND (ForceN <= 5.0) AND GeneratorReady AND (NOT GeneratorBusy) AND (NOT GeneratorDone) AND (NOT SonicsActive);
WeldExecute := (v_state = 40) AND ClampClosed AND WorkpiecePresent AND PartsSeated AND HornContact AND (NOT HornHome) AND (ForceN >= 80.0) AND MaterialMatched AND EnergyDirectorPresent AND ToolingQualified AND AcousticGuardClosed;
GeneratorAck := (v_state = 42) AND (NOT SonicsActive);
GeneratorAbort := (v_state = 999);
AxisAbort := (v_state = 999);
Quarantine := (v_rejectLatched OR ((v_state = 999) AND v_weldStarted)) OR ((v_state = 999) AND v_firstJointQualified);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
WeldRequest := 4;
IndexExecute := (v_state = 201) AND HornHome AND (NOT HornContact) AND AxisStopped AND (ForceN <= 5.0) AND JointSolidified AND (NOT SonicsActive) AND GeneratorReady AND (NOT GeneratorBusy) AND (NOT GeneratorDone) AND ClampClosed AND WorkpiecePresent AND PartsSeated AND AcousticGuardClosed AND LeakReady AND ConnectorClear AND (NOT LeakBusy) AND (NOT LeakDone) AND (ResidualPressureKPa <= 5.0);
IndexAck := (v_state = 203);
IndexAbort := (v_state = 999);
IF v_secondJoint THEN
    IndexTarget := 1;
ELSE
    IndexTarget := 2;
END_IF;
IF v_secondJoint THEN
    JointRequest := 2;
ELSE
    JointRequest := 1;
END_IF;
LeakExecute := (v_state = 210) AND ClampClosed AND (NOT ClampOpen) AND WorkpiecePresent AND PartsSeated AND AcousticGuardClosed AND JointSolidified AND HornHome AND (NOT HornContact) AND AxisStopped AND (ForceN <= 5.0) AND PartTestReady AND LeakReferenceValid AND (NOT LeakAlarm) AND IndexReady AND IndexLocked AND IndexAtA AND (NOT IndexAtB) AND (NOT IndexBusy) AND (NOT IndexDone) AND v_firstJointQualified AND v_secondJointQualified;
LeakAck := (v_state = 212);
LeakAbort := (v_state = 999);
LeakRequest := 7;
END_FUNCTION_BLOCK