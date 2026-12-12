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
    HeadHome : BOOL;
    AxisStopped : BOOL;
    SpindleStopped : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    ToolQualified : BOOL;
    BladeSetupValid : BOOL;
    BorePathQualified : BOOL;
    CoolantReady : BOOL;
    CoolantFlow : BOOL;
    CoolantReturnClear : BOOL;
    DepthMm : REAL;
    SpindleRpm : REAL;
    TorqueNm : REAL;
    CoolantPressureMPa : REAL;
    ScanReady : BOOL;
    ScanBusy : BOOL;
    ScanDone : BOOL;
    ScanAlarm : BOOL;
    ScanReferenceValid : BOOL;
    SurfaceReady : BOOL;
    FrontCoverageComplete : BOOL;
    BackCoverageComplete : BOOL;
    ScanRecipe : DINT;
    FrontBurrMm : REAL;
    BackBurrMm : REAL;
    FrontEdgeWidthMm : REAL;
    BackEdgeWidthMm : REAL;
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
    CoolantCmd : BOOL;
    SpindleRun : BOOL;
    FrontFeed : BOOL;
    RapidThrough : BOOL;
    BackFeed : BOOL;
    RapidWithdraw : BOOL;
    MotionAbort : BOOL;
    QualityOK : BOOL;
    SpeedSetpointRpm : REAL;
    MotionTargetMm : REAL;
    ScanExecute : BOOL;
    ScanAck : BOOL;
    ScanAbort : BOOL;
    ScanRequest : DINT;
    QualityNOK : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_frontEngaged : BOOL := FALSE;
    v_frontComplete : BOOL := FALSE;
    v_beyondBack : BOOL := FALSE;
    v_backEngaged : BOOL := FALSE;
    v_backComplete : BOOL := FALSE;
    v_withdrawn : BOOL := FALSE;
    v_opticalQualified : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    v_resetGuard : BOOL := FALSE;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND DriveReady AND NOT DriveAlarm AND CoolantReady AND ToolQualified AND BladeSetupValid AND BorePathQualified AND HeadHome AND AxisStopped AND (DepthMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear AND ScanReady AND NOT ScanBusy AND NOT ScanDone AND ScanReferenceValid AND NOT ScanAlarm)
        AND (DepthMm = DepthMm AND (DepthMm <= 3.4028234663852886e38) AND (DepthMm >= -3.4028234663852886e38))
        AND (SpindleRpm = SpindleRpm AND (SpindleRpm <= 3.4028234663852886e38) AND (SpindleRpm >= -3.4028234663852886e38))
        AND (TorqueNm = TorqueNm AND (TorqueNm <= 3.4028234663852886e38) AND (TorqueNm >= -3.4028234663852886e38))
        AND (CoolantPressureMPa = CoolantPressureMPa AND (CoolantPressureMPa <= 3.4028234663852886e38) AND (CoolantPressureMPa >= -3.4028234663852886e38))
        AND (FrontBurrMm = FrontBurrMm AND (FrontBurrMm <= 3.4028234663852886e38) AND (FrontBurrMm >= -3.4028234663852886e38))
        AND (BackBurrMm = BackBurrMm AND (BackBurrMm <= 3.4028234663852886e38) AND (BackBurrMm >= -3.4028234663852886e38))
        AND (FrontEdgeWidthMm = FrontEdgeWidthMm AND (FrontEdgeWidthMm <= 3.4028234663852886e38) AND (FrontEdgeWidthMm >= -3.4028234663852886e38))
        AND (BackEdgeWidthMm = BackEdgeWidthMm AND (BackEdgeWidthMm <= 3.4028234663852886e38) AND (BackEdgeWidthMm >= -3.4028234663852886e38));

    IF ResetCmd AND v_resetGuard THEN
        v_frontEngaged := FALSE;
        v_frontComplete := FALSE;
        v_beyondBack := FALSE;
        v_backEngaged := FALSE;
        v_backComplete := FALSE;
        v_withdrawn := FALSE;
        v_opticalQualified := FALSE;
        v_rejectLatched := FALSE;
        v_error := 0;
        v_state := 0;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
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
    ELSIF NOT (DepthMm = DepthMm AND (DepthMm <= 3.4028234663852886e38) AND (DepthMm >= -3.4028234663852886e38)) THEN
        v_state := 999;
        v_error := 900;
    ELSIF NOT (SpindleRpm = SpindleRpm AND (SpindleRpm <= 3.4028234663852886e38) AND (SpindleRpm >= -3.4028234663852886e38)) THEN
        v_state := 999;
        v_error := 901;
    ELSIF NOT (TorqueNm = TorqueNm AND (TorqueNm <= 3.4028234663852886e38) AND (TorqueNm >= -3.4028234663852886e38)) THEN
        v_state := 999;
        v_error := 902;
    ELSIF NOT (CoolantPressureMPa = CoolantPressureMPa AND (CoolantPressureMPa <= 3.4028234663852886e38) AND (CoolantPressureMPa >= -3.4028234663852886e38)) THEN
        v_state := 999;
        v_error := 903;
    ELSIF NOT (FrontBurrMm = FrontBurrMm AND (FrontBurrMm <= 3.4028234663852886e38) AND (FrontBurrMm >= -3.4028234663852886e38)) THEN
        v_state := 999;
        v_error := 904;
    ELSIF NOT (BackBurrMm = BackBurrMm AND (BackBurrMm <= 3.4028234663852886e38) AND (BackBurrMm >= -3.4028234663852886e38)) THEN
        v_state := 999;
        v_error := 905;
    ELSIF NOT (FrontEdgeWidthMm = FrontEdgeWidthMm AND (FrontEdgeWidthMm <= 3.4028234663852886e38) AND (FrontEdgeWidthMm >= -3.4028234663852886e38)) THEN
        v_state := 999;
        v_error := 906;
    ELSIF NOT (BackEdgeWidthMm = BackEdgeWidthMm AND (BackEdgeWidthMm <= 3.4028234663852886e38) AND (BackEdgeWidthMm >= -3.4028234663852886e38)) THEN
        v_state := 999;
        v_error := 907;
    ELSIF NOT AirOK THEN
        v_state := 999;
        v_error := 5;
    ELSIF ClampClosed AND ClampOpen THEN
        v_state := 999;
        v_error := 6;
    ELSIF (NOT DriveReady) OR DriveAlarm OR (NOT CoolantReady) THEN
        v_state := 999;
        v_error := 7;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60)) AND (NOT WorkpiecePresent) THEN
        v_state := 999;
        v_error := 8;
    ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60)) AND (NOT ClampClosed) THEN
        v_state := 999;
        v_error := 9;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60)) AND (NOT (ToolQualified AND BladeSetupValid AND BorePathQualified)) THEN
        v_state := 999;
        v_error := 10;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND (NOT (CoolantFlow AND (CoolantPressureMPa >= 0.3) AND (CoolantPressureMPa <= 0.7))) THEN
        v_state := 999;
        v_error := 11;
    ELSIF ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45)) AND (NOT (NOT SpindleStopped AND (SpindleRpm >= 900.0) AND (SpindleRpm <= 1100.0))) THEN
        v_state := 999;
        v_error := 12;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 50) OR (v_state = 60) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT (HeadHome AND AxisStopped AND (DepthMm <= 0.05))) THEN
        v_state := 999;
        v_error := 13;
    ELSIF HeadHome AND (DepthMm > 0.05) THEN
        v_state := 999;
        v_error := 14;
    ELSIF SpindleStopped AND (SpindleRpm > 1.0) THEN
        v_state := 999;
        v_error := 15;
    ELSIF (DepthMm < 0.0) OR (DepthMm > 14.5) OR (SpindleRpm < 0.0) THEN
        v_state := 999;
        v_error := 16;
    ELSIF (TorqueNm < 0.0) OR (TorqueNm > 2.0) THEN
        v_state := 999;
        v_error := 17;
    ELSIF (CoolantPressureMPa < 0.0) OR (CoolantPressureMPa > 0.8) THEN
        v_state := 999;
        v_error := 18;
    ELSIF (v_state = 30) AND ((DepthMm > 4.5) OR ((DepthMm >= 3.0) AND (TorqueNm < 0.1))) THEN
        v_state := 999;
        v_error := 19;
    ELSIF (v_state = 35) AND (DepthMm < 4.0) THEN
        v_state := 999;
        v_error := 20;
    ELSIF (v_state = 40) AND ((DepthMm < 9.5) OR ((DepthMm <= 11.0) AND (TorqueNm < 0.1))) THEN
        v_state := 999;
        v_error := 21;
    ELSIF (v_state = 45) AND (DepthMm > 10.5) THEN
        v_state := 999;
        v_error := 22;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 60) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT SpindleStopped) THEN
        v_state := 999;
        v_error := 23;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (CoolantFlow OR (CoolantPressureMPa > 0.05) OR (NOT CoolantReturnClear)) THEN
        v_state := 999;
        v_error := 24;
    ELSIF ScanAlarm OR (NOT ScanReferenceValid) THEN
        v_state := 999;
        v_error := 700;
    ELSIF ScanBusy AND ScanDone THEN
        v_state := 999;
        v_error := 701;
    ELSIF ScanBusy AND ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212)) THEN
        v_state := 999;
        v_error := 702;
    ELSIF ScanDone AND ((v_state <> 211) AND (v_state <> 212)) THEN
        v_state := 999;
        v_error := 703;
    ELSIF (v_state = 211) AND (NOT ScanBusy) AND (NOT ScanDone) THEN
        v_state := 999;
        v_error := 704;
    ELSIF ((v_state = 211) OR (v_state = 212)) AND ScanDone AND (ScanRecipe <> 2) THEN
        v_state := 999;
        v_error := 705;
    ELSIF ((v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND (NOT (ClampClosed AND WorkpiecePresent AND HeadHome AND AxisStopped AND (DepthMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear)) THEN
        v_state := 999;
        v_error := 706;
    ELSIF ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212) AND (v_state <> 999)) AND (NOT (ScanReady AND NOT ScanBusy AND NOT ScanDone)) THEN
        v_state := 999;
        v_error := 707;
    ELSIF ((v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND (NOT SurfaceReady) THEN
        v_state := 999;
        v_error := 708;
    ELSIF (FrontBurrMm < 0.0) OR (BackBurrMm < 0.0) OR (FrontEdgeWidthMm < 0.0) OR (BackEdgeWidthMm < 0.0) THEN
        v_state := 999;
        v_error := 709;
    ELSIF ((v_state = 211) OR (v_state = 212)) AND ScanDone AND (NOT FrontCoverageComplete OR NOT BackCoverageComplete) THEN
        v_state := 999;
        v_error := 710;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolQualified AND BladeSetupValid AND BorePathQualified AND HeadHome AND AxisStopped AND (DepthMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear AND ScanReady AND NOT ScanBusy AND NOT ScanDone THEN
                    v_state := 10;
                    v_frontEngaged := FALSE;
                    v_frontComplete := FALSE;
                    v_beyondBack := FALSE;
                    v_backEngaged := FALSE;
                    v_backComplete := FALSE;
                    v_withdrawn := FALSE;
                    v_opticalQualified := FALSE;
                    v_rejectLatched := FALSE;
                END_IF;
            10:
                IF ClampClosed THEN
                    v_state := 15;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 110;
                END_IF;
            15:
                IF CoolantFlow AND (CoolantPressureMPa >= 0.3) AND (CoolantPressureMPa <= 0.7) THEN
                    v_state := 20;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 115;
                END_IF;
            20:
                IF NOT SpindleStopped AND (SpindleRpm >= 900.0) AND (SpindleRpm <= 1100.0) THEN
                    v_state := 30;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            30:
                IF (DepthMm >= 4.0) AND AxisStopped AND v_frontEngaged THEN
                    v_state := 35;
                    v_frontComplete := TRUE;
                ELSIF (NOT v_frontEngaged) AND (DepthMm >= 2.0) AND (TorqueNm >= 0.1) THEN
                    v_frontEngaged := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            35:
                IF (DepthMm >= 14.0) AND AxisStopped THEN
                    v_state := 40;
                    v_beyondBack := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 135;
                END_IF;
            40:
                IF (DepthMm <= 10.0) AND AxisStopped AND v_backEngaged THEN
                    v_state := 45;
                    v_backComplete := TRUE;
                ELSIF (NOT v_backEngaged) AND (DepthMm <= 12.0) AND (TorqueNm >= 0.1) THEN
                    v_backEngaged := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            45:
                IF HeadHome AND AxisStopped AND (DepthMm <= 0.05) THEN
                    v_state := 50;
                    v_withdrawn := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 145;
                END_IF;
            50:
                IF SpindleStopped AND (SpindleRpm <= 1.0) THEN
                    v_state := 60;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            60:
                IF NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear THEN
                    v_state := 210;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            80:
                IF ClampOpen AND HeadHome AND AxisStopped AND (DepthMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear AND v_rejectLatched THEN
                    v_state := 91;
                ELSIF ClampOpen AND HeadHome AND AxisStopped AND (DepthMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear AND v_opticalQualified AND (NOT v_rejectLatched) THEN
                    v_state := 90;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 180;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_state := 0;
                END_IF;
            210:
                IF ScanBusy THEN
                    v_state := 211;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 310;
                END_IF;
            211:
                IF ScanDone AND NOT ScanBusy AND (FrontBurrMm <= 0.03) AND (BackBurrMm <= 0.03) AND (FrontEdgeWidthMm >= 0.1) AND (FrontEdgeWidthMm <= 0.3) AND (BackEdgeWidthMm >= 0.1) AND (BackEdgeWidthMm <= 0.3) THEN
                    v_state := 212;
                    v_opticalQualified := TRUE;
                ELSIF ScanDone AND NOT ScanBusy THEN
                    v_state := 212;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 311;
                END_IF;
            212:
                IF ScanReady AND NOT ScanBusy AND NOT ScanDone THEN
                    v_state := 213;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 312;
                END_IF;
            213:
                IF v_opticalQualified OR v_rejectLatched THEN
                    v_state := 80;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 313;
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
ClampCloseCmd := ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60)) OR ((v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213));
ClampOpenCmd := (v_state = 80) AND HeadHome AND AxisStopped AND (DepthMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear AND ScanReady AND NOT ScanBusy AND NOT ScanDone;
CoolantCmd := ((v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50));
SpindleRun := ((v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45));
FrontFeed := (v_state = 30) AND ClampClosed AND WorkpiecePresent AND ToolQualified AND BladeSetupValid AND BorePathQualified AND NOT SpindleStopped AND (SpindleRpm >= 900.0) AND (SpindleRpm <= 1100.0) AND CoolantFlow AND (CoolantPressureMPa >= 0.3) AND (CoolantPressureMPa <= 0.7);
RapidThrough := (v_state = 35) AND v_frontComplete AND ClampClosed AND WorkpiecePresent AND ToolQualified AND BladeSetupValid AND BorePathQualified AND NOT SpindleStopped AND (SpindleRpm >= 900.0) AND (SpindleRpm <= 1100.0) AND CoolantFlow AND (CoolantPressureMPa >= 0.3) AND (CoolantPressureMPa <= 0.7);
BackFeed := (v_state = 40) AND v_beyondBack AND ClampClosed AND WorkpiecePresent AND ToolQualified AND BladeSetupValid AND BorePathQualified AND NOT SpindleStopped AND (SpindleRpm >= 900.0) AND (SpindleRpm <= 1100.0) AND CoolantFlow AND (CoolantPressureMPa >= 0.3) AND (CoolantPressureMPa <= 0.7);
RapidWithdraw := (v_state = 45) AND v_backComplete AND ClampClosed AND WorkpiecePresent AND ToolQualified AND BladeSetupValid AND BorePathQualified AND NOT SpindleStopped AND (SpindleRpm >= 900.0) AND (SpindleRpm <= 1100.0) AND CoolantFlow AND (CoolantPressureMPa >= 0.3) AND (CoolantPressureMPa <= 0.7);
MotionAbort := (v_state = 999);
QualityOK := (v_state = 90);
SpeedSetpointRpm := 1000.0;
IF v_state = 30 THEN
    MotionTargetMm := 4.0;
ELSIF v_state = 35 THEN
    MotionTargetMm := 14.0;
ELSIF v_state = 40 THEN
    MotionTargetMm := 10.0;
ELSE
    MotionTargetMm := 0.0;
END_IF;
ScanExecute := (v_state = 210) AND ClampClosed AND WorkpiecePresent AND HeadHome AND AxisStopped AND (DepthMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear AND ScanReferenceValid AND SurfaceReady AND NOT ScanAlarm;
ScanAck := (v_state = 212);
ScanAbort := (v_state = 999);
ScanRequest := 2;
QualityNOK := (v_state = 91);

END_FUNCTION_BLOCK