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
    IndexReady : BOOL;
    IndexBusy : BOOL;
    IndexDone : BOOL;
    IndexAlarm : BOOL;
    IndexLocked : BOOL;
    IndexAtA : BOOL;
    IndexAtB : BOOL;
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
    IndexExecute : BOOL;
    IndexAck : BOOL;
    IndexAbort : BOOL;
    IndexTarget : DINT;
    HoleRequest : DINT;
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
    v_secondHole : BOOL := FALSE;
    v_firstHoleComplete : BOOL := FALSE;
    v_secondHoleComplete : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_faultCode : DINT;
    v_faultFound : BOOL;
    v_transition : BOOL;
    v_goto : DINT;
    v_setError : DINT;
    v_setErrorValid : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_faultFound := FALSE;
v_faultCode := 0;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND DriveReady AND NOT DriveAlarm AND CoolantReady AND ToolQualified AND BladeSetupValid AND BorePathQualified AND HeadHome AND AxisStopped AND (DepthMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear AND NOT IndexAlarm AND IndexReady AND IndexLocked AND NOT IndexBusy AND NOT IndexDone AND IndexAtA AND NOT IndexAtB) AND (DepthMm = DepthMm) AND (DepthMm <= 3.4028234663852886E38) AND (DepthMm >= -3.4028234663852886E38) AND (SpindleRpm = SpindleRpm) AND (SpindleRpm <= 3.4028234663852886E38) AND (SpindleRpm >= -3.4028234663852886E38) AND (TorqueNm = TorqueNm) AND (TorqueNm <= 3.4028234663852886E38) AND (TorqueNm >= -3.4028234663852886E38) AND (CoolantPressureMPa = CoolantPressureMPa) AND (CoolantPressureMPa <= 3.4028234663852886E38) AND (CoolantPressureMPa >= -3.4028234663852886E38);
    
    IF ResetCmd AND v_resetGuard THEN
        v_frontEngaged := FALSE;
        v_frontComplete := FALSE;
        v_beyondBack := FALSE;
        v_backEngaged := FALSE;
        v_backComplete := FALSE;
        v_withdrawn := FALSE;
        v_secondHole := FALSE;
        v_firstHoleComplete := FALSE;
        v_secondHoleComplete := FALSE;
        
        v_error := 0;
        v_state := 0;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_faultFound := TRUE;
        v_faultCode := 1;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90)) THEN
        v_faultFound := TRUE;
        v_faultCode := 2;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90)) THEN
        v_faultFound := TRUE;
        v_faultCode := 3;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_faultFound := TRUE;
        v_faultCode := 4;
    ELSIF NOT (DepthMm = DepthMm) OR NOT (DepthMm <= 3.4028234663852886E38) OR NOT (DepthMm >= -3.4028234663852886E38) THEN
        v_faultFound := TRUE;
        v_faultCode := 900;
    ELSIF NOT (SpindleRpm = SpindleRpm) OR NOT (SpindleRpm <= 3.4028234663852886E38) OR NOT (SpindleRpm >= -3.4028234663852886E38) THEN
        v_faultFound := TRUE;
        v_faultCode := 901;
    ELSIF NOT (TorqueNm = TorqueNm) OR NOT (TorqueNm <= 3.4028234663852886E38) OR NOT (TorqueNm >= -3.4028234663852886E38) THEN
        v_faultFound := TRUE;
        v_faultCode := 902;
    ELSIF NOT (CoolantPressureMPa = CoolantPressureMPa) OR NOT (CoolantPressureMPa <= 3.4028234663852886E38) OR NOT (CoolantPressureMPa >= -3.4028234663852886E38) THEN
        v_faultFound := TRUE;
        v_faultCode := 903;
    ELSIF NOT AirOK THEN
        v_faultFound := TRUE;
        v_faultCode := 5;
    ELSIF ClampClosed AND ClampOpen THEN
        v_faultFound := TRUE;
        v_faultCode := 6;
    ELSIF (NOT DriveReady) OR DriveAlarm OR (NOT CoolantReady) THEN
        v_faultFound := TRUE;
        v_faultCode := 7;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60)) AND (NOT WorkpiecePresent) THEN
        v_faultFound := TRUE;
        v_faultCode := 8;
    ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60)) AND (NOT ClampClosed) THEN
        v_faultFound := TRUE;
        v_faultCode := 9;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60)) AND (NOT (ToolQualified AND BladeSetupValid AND BorePathQualified)) THEN
        v_faultFound := TRUE;
        v_faultCode := 10;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND (NOT (CoolantFlow AND (CoolantPressureMPa >= 0.3) AND (CoolantPressureMPa <= 0.7))) THEN
        v_faultFound := TRUE;
        v_faultCode := 11;
    ELSIF ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45)) AND (NOT (NOT SpindleStopped AND (SpindleRpm >= 900.0) AND (SpindleRpm <= 1100.0))) THEN
        v_faultFound := TRUE;
        v_faultCode := 12;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 50) OR (v_state = 60) OR (v_state = 80) OR (v_state = 90)) AND (NOT (HeadHome AND AxisStopped AND (DepthMm <= 0.05))) THEN
        v_faultFound := TRUE;
        v_faultCode := 13;
    ELSIF HeadHome AND (DepthMm > 0.05) THEN
        v_faultFound := TRUE;
        v_faultCode := 14;
    ELSIF SpindleStopped AND (SpindleRpm > 1.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 15;
    ELSIF (DepthMm < 0.0) OR (DepthMm > 14.5) OR (SpindleRpm < 0.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 16;
    ELSIF (TorqueNm < 0.0) OR (TorqueNm > 2.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 17;
    ELSIF (CoolantPressureMPa < 0.0) OR (CoolantPressureMPa > 0.8) THEN
        v_faultFound := TRUE;
        v_faultCode := 18;
    ELSIF v_state = 30 AND ((DepthMm > 4.5) OR ((DepthMm >= 3.0) AND (TorqueNm < 0.1))) THEN
        v_faultFound := TRUE;
        v_faultCode := 19;
    ELSIF v_state = 35 AND (DepthMm < 4.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 20;
    ELSIF v_state = 40 AND ((DepthMm < 9.5) OR ((DepthMm <= 11.0) AND (TorqueNm < 0.1))) THEN
        v_faultFound := TRUE;
        v_faultCode := 21;
    ELSIF v_state = 45 AND (DepthMm > 10.5) THEN
        v_faultFound := TRUE;
        v_faultCode := 22;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 60) OR (v_state = 80) OR (v_state = 90)) AND (NOT SpindleStopped) THEN
        v_faultFound := TRUE;
        v_faultCode := 23;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 80) OR (v_state = 90)) AND (CoolantFlow OR (CoolantPressureMPa > 0.05) OR (NOT CoolantReturnClear)) THEN
        v_faultFound := TRUE;
        v_faultCode := 24;
    ELSIF IndexAlarm THEN
        v_faultFound := TRUE;
        v_faultCode := 600;
    ELSIF IndexAtA AND IndexAtB THEN
        v_faultFound := TRUE;
        v_faultCode := 601;
    ELSIF IndexBusy AND IndexDone THEN
        v_faultFound := TRUE;
        v_faultCode := 602;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 200)) AND ((NOT (IndexReady AND IndexLocked AND NOT IndexBusy AND NOT IndexDone)) OR (v_secondHole AND (NOT IndexAtB)) OR ((NOT v_secondHole) AND (NOT IndexAtA))) THEN
        v_faultFound := TRUE;
        v_faultCode := 603;
    ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND ((NOT ClampClosed) OR (NOT WorkpiecePresent) OR (NOT (HeadHome AND AxisStopped AND (DepthMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear))) THEN
        v_faultFound := TRUE;
        v_faultCode := 604;
    ELSIF IndexBusy AND ((v_state <> 201) AND (v_state <> 202) AND (v_state <> 203)) THEN
        v_faultFound := TRUE;
        v_faultCode := 605;
    ELSIF IndexDone AND ((v_state <> 202) AND (v_state <> 203)) THEN
        v_faultFound := TRUE;
        v_faultCode := 606;
    ELSIF v_state = 202 AND (NOT IndexBusy) AND (NOT IndexDone) THEN
        v_faultFound := TRUE;
        v_faultCode := 607;
    ELSIF v_state = 202 AND IndexDone AND ((NOT IndexLocked) OR (NOT ((v_secondHole AND IndexAtA AND NOT IndexAtB) OR ((NOT v_secondHole) AND IndexAtB AND NOT IndexAtA)))) THEN
        v_faultFound := TRUE;
        v_faultCode := 608;
    ELSIF ((v_state = 0) OR (v_state = 80) OR (v_state = 90)) AND ((NOT (IndexReady AND IndexLocked AND NOT IndexBusy AND NOT IndexDone)) OR (NOT IndexAtA) OR IndexAtB) THEN
        v_faultFound := TRUE;
        v_faultCode := 609;
    END_IF;

    IF v_faultFound THEN
        v_error := v_faultCode;
        v_state := 999;
    ELSE
        v_transition := FALSE;
        v_goto := v_state;
        v_setErrorValid := FALSE;
        
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolQualified AND BladeSetupValid AND BorePathQualified AND HeadHome AND AxisStopped AND (DepthMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear AND IndexReady AND IndexLocked AND NOT IndexBusy AND NOT IndexDone AND IndexAtA AND NOT IndexAtB THEN
                    v_transition := TRUE;
                    v_goto := 10;
                    v_frontEngaged := FALSE;
                    v_frontComplete := FALSE;
                    v_beyondBack := FALSE;
                    v_backEngaged := FALSE;
                    v_backComplete := FALSE;
                    v_withdrawn := FALSE;
                    v_secondHole := FALSE;
                    v_firstHoleComplete := FALSE;
                    v_secondHoleComplete := FALSE;
                END_IF;
            10:
                IF ClampClosed THEN
                    v_transition := TRUE;
                    v_goto := 15;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setErrorValid := TRUE;
                    v_setError := 110;
                END_IF;
            15:
                IF CoolantFlow AND (CoolantPressureMPa >= 0.3) AND (CoolantPressureMPa <= 0.7) THEN
                    v_transition := TRUE;
                    v_goto := 20;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setErrorValid := TRUE;
                    v_setError := 115;
                END_IF;
            20:
                IF (NOT SpindleStopped) AND (SpindleRpm >= 900.0) AND (SpindleRpm <= 1100.0) THEN
                    v_transition := TRUE;
                    v_goto := 30;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setErrorValid := TRUE;
                    v_setError := 120;
                END_IF;
            30:
                IF (DepthMm >= 4.0) AND AxisStopped AND v_frontEngaged THEN
                    v_transition := TRUE;
                    v_goto := 35;
                    v_frontComplete := TRUE;
                ELSIF (NOT v_frontEngaged) AND (DepthMm >= 2.0) AND (TorqueNm >= 0.1) THEN
                    v_transition := TRUE;
                    v_goto := 30;
                    v_frontEngaged := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setErrorValid := TRUE;
                    v_setError := 130;
                END_IF;
            35:
                IF (DepthMm >= 14.0) AND AxisStopped THEN
                    v_transition := TRUE;
                    v_goto := 40;
                    v_beyondBack := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setErrorValid := TRUE;
                    v_setError := 135;
                END_IF;
            40:
                IF (DepthMm <= 10.0) AND AxisStopped AND v_backEngaged THEN
                    v_transition := TRUE;
                    v_goto := 45;
                    v_backComplete := TRUE;
                ELSIF (NOT v_backEngaged) AND (DepthMm <= 12.0) AND (TorqueNm >= 0.1) THEN
                    v_transition := TRUE;
                    v_goto := 40;
                    v_backEngaged := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setErrorValid := TRUE;
                    v_setError := 140;
                END_IF;
            45:
                IF HeadHome AND AxisStopped AND (DepthMm <= 0.05) THEN
                    v_transition := TRUE;
                    v_goto := 50;
                    v_withdrawn := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setErrorValid := TRUE;
                    v_setError := 145;
                END_IF;
            50:
                IF SpindleStopped AND (SpindleRpm <= 1.0) THEN
                    v_transition := TRUE;
                    v_goto := 60;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setErrorValid := TRUE;
                    v_setError := 150;
                END_IF;
            60:
                IF (NOT CoolantFlow) AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear THEN
                    v_transition := TRUE;
                    v_goto := 200;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setErrorValid := TRUE;
                    v_setError := 160;
                END_IF;
            80:
                IF ClampOpen AND HeadHome AND AxisStopped AND (DepthMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear AND v_firstHoleComplete AND v_secondHoleComplete THEN
                    v_transition := TRUE;
                    v_goto := 90;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setErrorValid := TRUE;
                    v_setError := 180;
                END_IF;
            90:
                IF CycleAck AND (NOT WorkpiecePresent) THEN
                    v_transition := TRUE;
                    v_goto := 0;
                END_IF;
            200:
                IF (NOT v_secondHole) AND v_frontEngaged AND v_frontComplete AND v_beyondBack AND v_backEngaged AND v_backComplete AND v_withdrawn THEN
                    v_transition := TRUE;
                    v_goto := 201;
                    v_firstHoleComplete := TRUE;
                ELSIF v_secondHole AND v_frontEngaged AND v_frontComplete AND v_beyondBack AND v_backEngaged AND v_backComplete AND v_withdrawn THEN
                    v_transition := TRUE;
                    v_goto := 201;
                    v_secondHoleComplete := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setErrorValid := TRUE;
                    v_setError := 300;
                END_IF;
            201:
                IF IndexBusy THEN
                    v_transition := TRUE;
                    v_goto := 202;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setErrorValid := TRUE;
                    v_setError := 301;
                END_IF;
            202:
                IF IndexDone AND (NOT IndexBusy) AND IndexLocked AND ((v_secondHole AND IndexAtA AND NOT IndexAtB) OR ((NOT v_secondHole) AND IndexAtB AND NOT IndexAtA)) THEN
                    v_transition := TRUE;
                    v_goto := 203;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setErrorValid := TRUE;
                    v_setError := 302;
                END_IF;
            203:
                IF IndexReady AND IndexLocked AND (NOT IndexBusy) AND (NOT IndexDone) AND v_secondHole AND IndexAtA AND (NOT IndexAtB) THEN
                    v_transition := TRUE;
                    v_goto := 80;
                ELSIF IndexReady AND IndexLocked AND (NOT IndexBusy) AND (NOT IndexDone) AND (NOT v_secondHole) AND IndexAtB AND (NOT IndexAtA) THEN
                    v_transition := TRUE;
                    v_goto := 15;
                    v_secondHole := TRUE;
                    v_frontEngaged := FALSE;
                    v_frontComplete := FALSE;
                    v_beyondBack := FALSE;
                    v_backEngaged := FALSE;
                    v_backComplete := FALSE;
                    v_withdrawn := FALSE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_setErrorValid := TRUE;
                    v_setError := 303;
                END_IF;
        END_CASE;

        IF v_transition THEN
            IF v_setErrorValid THEN
                v_error := v_setError;
            END_IF;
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

ClampCloseCmd := ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60)) OR ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203));

ClampOpenCmd := (v_state = 80) AND HeadHome AND AxisStopped AND (DepthMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear AND IndexReady AND IndexLocked AND NOT IndexBusy AND NOT IndexDone AND IndexAtA AND NOT IndexAtB;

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

IndexExecute := (v_state = 201) AND HeadHome AND AxisStopped AND (DepthMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT CoolantFlow AND (CoolantPressureMPa <= 0.05) AND CoolantReturnClear AND ClampClosed AND WorkpiecePresent;

IndexAck := (v_state = 203);

IndexAbort := (v_state = 999);

IF v_secondHole THEN
    IndexTarget := 1;
ELSE
    IndexTarget := 2;
END_IF;

IF v_secondHole THEN
    HoleRequest := 2;
ELSE
    HoleRequest := 1;
END_IF;

END_FUNCTION_BLOCK