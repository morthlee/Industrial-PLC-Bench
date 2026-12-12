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
    HydraulicReady : BOOL;
    FixtureQualified : BOOL;
    CapacityQualified : BOOL;
    PartSeated : BOOL;
    MainOpen : BOOL;
    MainClosed : BOOL;
    SupportRetracted : BOOL;
    SupportContact : BOOL;
    SupportLocked : BOOL;
    SequenceValveReady : BOOL;
    AuxOpen : BOOL;
    AuxClosed : BOOL;
    CNCReady : BOOL;
    CNCBusy : BOOL;
    CNCDone : BOOL;
    CNCAlarm : BOOL;
    ToolHome : BOOL;
    SpindleStopped : BOOL;
    CuttingMotion : BOOL;
    RecordComplete : BOOL;
    PathComplete : BOOL;
    ProcessAccepted : BOOL;
    AdvanceForceN : REAL;
    SupportBar : REAL;
    AuxBar : REAL;
    DepthMm : REAL;
    PeakLoadPct : REAL;
    CNCRecipe : DINT;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    MainCloseCmd : BOOL;
    MainOpenCmd : BOOL;
    SupportAdvanceCmd : BOOL;
    SupportLockCmd : BOOL;
    SupportUnlockCmd : BOOL;
    SupportRetractCmd : BOOL;
    AuxCloseCmd : BOOL;
    AuxOpenCmd : BOOL;
    CNCExecute : BOOL;
    CNCPermit : BOOL;
    CNCAck : BOOL;
    CNCAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    CNCRequest : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_faultFound : BOOL;
    v_faultCode : DINT;
    v_transitionTaken : BOOL;
    v_gotoState : DINT;
    v_mainRetained : BOOL := FALSE;
    v_contactSeen : BOOL := FALSE;
    v_supportSecured : BOOL := FALSE;
    v_auxRetained : BOOL := FALSE;
    v_cutStarted : BOOL := FALSE;
    v_resultSeen : BOOL := FALSE;
    v_cutQualified : BOOL := FALSE;
    v_toolReturned : BOOL := FALSE;
    v_auxReleased : BOOL := FALSE;
    v_supportReleased : BOOL := FALSE;
    v_supportWithdrawn : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND HydraulicReady AND NOT CNCAlarm AND NOT WorkpiecePresent AND MainOpen AND NOT MainClosed AND AuxOpen AND NOT AuxClosed AND AuxBar <= 5.0 AND SupportRetracted AND NOT SupportContact AND NOT SupportLocked AND SupportBar <= 5.0 AND CNCReady AND NOT CNCBusy AND NOT CNCDone AND ToolHome AND SpindleStopped AND NOT CuttingMotion) AND (AdvanceForceN = AdvanceForceN AND AdvanceForceN <= 3.4028234663852886e38 AND AdvanceForceN >= -3.4028234663852886e38) AND (SupportBar = SupportBar AND SupportBar <= 3.4028234663852886e38 AND SupportBar >= -3.4028234663852886e38) AND (AuxBar = AuxBar AND AuxBar <= 3.4028234663852886e38 AND AuxBar >= -3.4028234663852886e38) AND (DepthMm = DepthMm AND DepthMm <= 3.4028234663852886e38 AND DepthMm >= -3.4028234663852886e38) AND (PeakLoadPct = PeakLoadPct AND PeakLoadPct <= 3.4028234663852886e38 AND PeakLoadPct >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_mainRetained := FALSE;
        v_contactSeen := FALSE;
        v_supportSecured := FALSE;
        v_auxRetained := FALSE;
        v_cutStarted := FALSE;
        v_resultSeen := FALSE;
        v_cutQualified := FALSE;
        v_toolReturned := FALSE;
        v_auxReleased := FALSE;
        v_supportReleased := FALSE;
        v_supportWithdrawn := FALSE;
        v_rejectLatched := FALSE;
        v_error := 0;
        v_state := 0;
    END_IF;
ELSE
    v_faultFound := FALSE;
    v_faultCode := 0;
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
    ELSIF NOT (AdvanceForceN = AdvanceForceN AND AdvanceForceN <= 3.4028234663852886e38 AND AdvanceForceN >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 900;
    ELSIF NOT (SupportBar = SupportBar AND SupportBar <= 3.4028234663852886e38 AND SupportBar >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 901;
    ELSIF NOT (AuxBar = AuxBar AND AuxBar <= 3.4028234663852886e38 AND AuxBar >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 902;
    ELSIF NOT (DepthMm = DepthMm AND DepthMm <= 3.4028234663852886e38 AND DepthMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 903;
    ELSIF NOT (PeakLoadPct = PeakLoadPct AND PeakLoadPct <= 3.4028234663852886e38 AND PeakLoadPct >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 904;
    ELSIF (NOT AirOK) OR (NOT HydraulicReady) OR CNCAlarm THEN
        v_faultFound := TRUE;
        v_faultCode := 5;
    ELSIF ((MainOpen AND MainClosed) OR (AuxOpen AND AuxClosed) OR (SupportRetracted AND SupportContact)) THEN
        v_faultFound := TRUE;
        v_faultCode := 6;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88)) AND ((NOT WorkpiecePresent) OR (NOT PartSeated) OR (NOT FixtureQualified) OR (NOT CapacityQualified)) THEN
        v_faultFound := TRUE;
        v_faultCode := 7;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND (NOT MainClosed) THEN
        v_faultFound := TRUE;
        v_faultCode := 8;
    ELSIF ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND ((NOT SupportContact) OR SupportRetracted) THEN
        v_faultFound := TRUE;
        v_faultCode := 9;
    ELSIF ((v_state = 30) OR (v_state = 35)) AND ((AdvanceForceN < 2.0) OR (AdvanceForceN > 8.0)) THEN
        v_faultFound := TRUE;
        v_faultCode := 10;
    ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND (NOT (SupportContact AND NOT SupportRetracted AND SupportLocked AND SupportBar >= 80.0 AND SupportBar <= 120.0 AND SequenceValveReady)) THEN
        v_faultFound := TRUE;
        v_faultCode := 11;
    ELSIF ((v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND (NOT (AuxClosed AND NOT AuxOpen AND AuxBar >= 40.0 AND AuxBar <= 60.0)) THEN
        v_faultFound := TRUE;
        v_faultCode := 12;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) OR (v_state = 90) OR (v_state = 91)) AND ((NOT AuxOpen) OR AuxClosed OR (AuxBar > 5.0)) THEN
        v_faultFound := TRUE;
        v_faultCode := 13;
    ELSIF ((v_state = 85) OR (v_state = 88) OR (v_state = 90) OR (v_state = 91)) AND (SupportLocked OR (SupportBar > 5.0)) THEN
        v_faultFound := TRUE;
        v_faultCode := 14;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) OR (v_state = 90) OR (v_state = 91)) AND (NOT (ToolHome AND SpindleStopped AND NOT CuttingMotion)) THEN
        v_faultFound := TRUE;
        v_faultCode := 15;
    ELSIF (CNCBusy AND CNCDone) THEN
        v_faultFound := TRUE;
        v_faultCode := 16;
    ELSIF CNCBusy AND ((v_state <> 50) AND (v_state <> 60) AND (v_state <> 65)) THEN
        v_faultFound := TRUE;
        v_faultCode := 17;
    ELSIF CNCDone AND ((v_state <> 60) AND (v_state <> 65)) THEN
        v_faultFound := TRUE;
        v_faultCode := 18;
    ELSIF (v_state = 60) AND (NOT CNCBusy) AND (NOT CNCDone) THEN
        v_faultFound := TRUE;
        v_faultCode := 19;
    ELSIF ((v_state = 60) OR (v_state = 65)) AND CNCDone AND ((CNCRecipe <> 28) OR (NOT RecordComplete)) THEN
        v_faultFound := TRUE;
        v_faultCode := 20;
    ELSIF ((v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 999)) AND (NOT (CNCReady AND NOT CNCBusy AND NOT CNCDone)) THEN
        v_faultFound := TRUE;
        v_faultCode := 21;
    ELSIF (AdvanceForceN < 0.0) OR (AdvanceForceN > 12.0) OR (SupportBar < 0.0) OR (SupportBar > 150.0) OR (AuxBar < 0.0) OR (AuxBar > 80.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 22;
    ELSIF (DepthMm < 0.0) OR (DepthMm > 5.0) OR (PeakLoadPct < 0.0) OR (PeakLoadPct > 95.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 23;
    END_IF;

    IF v_faultFound THEN
        v_state := 999;
        v_error := v_faultCode;
    ELSE
        v_transitionTaken := FALSE;
        v_gotoState := v_state;
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND PartSeated AND FixtureQualified AND CapacityQualified AND MainOpen AND NOT MainClosed AND SupportRetracted AND NOT SupportContact AND NOT SupportLocked AND SupportBar <= 5.0 AND AuxOpen AND NOT AuxClosed AND AuxBar <= 5.0 AND CNCReady AND NOT CNCBusy AND NOT CNCDone AND ToolHome AND SpindleStopped AND NOT CuttingMotion THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 10;
                    v_mainRetained := FALSE;
                    v_contactSeen := FALSE;
                    v_supportSecured := FALSE;
                    v_auxRetained := FALSE;
                    v_cutStarted := FALSE;
                    v_resultSeen := FALSE;
                    v_cutQualified := FALSE;
                    v_toolReturned := FALSE;
                    v_auxReleased := FALSE;
                    v_supportReleased := FALSE;
                    v_supportWithdrawn := FALSE;
                    v_rejectLatched := FALSE;
                END_IF;
            10:
                IF MainClosed AND NOT MainOpen AND PartSeated AND WorkpiecePresent THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 20;
                    v_mainRetained := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 999;
                    v_error := 110;
                END_IF;
            20:
                IF SupportContact AND NOT SupportRetracted AND AdvanceForceN >= 2.0 AND AdvanceForceN <= 8.0 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 30;
                    v_contactSeen := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 999;
                    v_error := 120;
                END_IF;
            30:
                IF SupportContact AND NOT SupportRetracted AND SupportLocked AND SupportBar >= 80.0 AND SupportBar <= 120.0 AND SequenceValveReady THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 35;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 999;
                    v_error := 130;
                END_IF;
            35:
                IF SupportContact AND NOT SupportRetracted AND SupportLocked AND SupportBar >= 80.0 AND SupportBar <= 120.0 AND SequenceValveReady AND v_elapsedMs >= 200 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 40;
                    v_supportSecured := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 999;
                    v_error := 135;
                END_IF;
            40:
                IF AuxClosed AND NOT AuxOpen AND AuxBar >= 40.0 AND AuxBar <= 60.0 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 45;
                    v_auxRetained := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 999;
                    v_error := 140;
                END_IF;
            45:
                IF AuxClosed AND NOT AuxOpen AND AuxBar >= 40.0 AND AuxBar <= 60.0 AND v_elapsedMs >= 200 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 50;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 999;
                    v_error := 145;
                END_IF;
            50:
                IF CNCBusy THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 60;
                    v_cutStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 999;
                    v_error := 150;
                END_IF;
            60:
                IF CNCDone AND NOT CNCBusy AND PathComplete AND ProcessAccepted AND DepthMm >= 2.0 AND DepthMm <= 2.1 AND PeakLoadPct <= 70.0 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 65;
                    v_resultSeen := TRUE;
                    v_cutQualified := TRUE;
                ELSIF CNCDone AND NOT CNCBusy THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 65;
                    v_resultSeen := TRUE;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 999;
                    v_error := 160;
                END_IF;
            65:
                IF CNCReady AND NOT CNCBusy AND NOT CNCDone THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 70;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 999;
                    v_error := 165;
                END_IF;
            70:
                IF ToolHome AND SpindleStopped AND NOT CuttingMotion THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 75;
                    v_toolReturned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 999;
                    v_error := 170;
                END_IF;
            75:
                IF AuxOpen AND NOT AuxClosed AND AuxBar <= 5.0 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 80;
                    v_auxReleased := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 999;
                    v_error := 175;
                END_IF;
            80:
                IF NOT SupportLocked AND SupportBar <= 5.0 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 85;
                    v_supportReleased := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 999;
                    v_error := 180;
                END_IF;
            85:
                IF SupportRetracted AND NOT SupportContact THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 88;
                    v_supportWithdrawn := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 999;
                    v_error := 185;
                END_IF;
            88:
                IF MainOpen AND NOT MainClosed AND v_rejectLatched THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 91;
                ELSIF MainOpen AND NOT MainClosed AND v_cutQualified AND NOT v_rejectLatched THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 90;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 999;
                    v_error := 188;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 0;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_transitionTaken := TRUE;
                    v_gotoState := 0;
                END_IF;
        END_CASE;
        IF v_transitionTaken THEN
            v_state := v_gotoState;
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
MainCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85));
MainOpenCmd := (v_state = 88) AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND CNCReady AND NOT CNCBusy AND NOT CNCDone AND AuxOpen AND NOT AuxClosed AND AuxBar <= 5.0 AND SupportRetracted AND NOT SupportContact AND NOT SupportLocked AND SupportBar <= 5.0;
SupportAdvanceCmd := ((v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80));
SupportLockCmd := ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND MainClosed AND NOT MainOpen AND PartSeated AND WorkpiecePresent;
SupportUnlockCmd := (v_state = 80) AND MainClosed AND NOT MainOpen AND PartSeated AND WorkpiecePresent AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND CNCReady AND NOT CNCBusy AND NOT CNCDone AND AuxOpen AND NOT AuxClosed AND AuxBar <= 5.0;
SupportRetractCmd := (v_state = 85) AND MainClosed AND NOT MainOpen AND PartSeated AND WorkpiecePresent AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND NOT SupportLocked AND SupportBar <= 5.0 AND AuxOpen AND NOT AuxClosed AND AuxBar <= 5.0;
AuxCloseCmd := ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND MainClosed AND NOT MainOpen AND PartSeated AND WorkpiecePresent AND SupportContact AND NOT SupportRetracted AND SupportLocked AND SupportBar >= 80.0 AND SupportBar <= 120.0 AND SequenceValveReady;
AuxOpenCmd := (v_state = 75) AND MainClosed AND NOT MainOpen AND PartSeated AND WorkpiecePresent AND SupportContact AND NOT SupportRetracted AND SupportLocked AND SupportBar >= 80.0 AND SupportBar <= 120.0 AND SequenceValveReady AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND CNCReady AND NOT CNCBusy AND NOT CNCDone;
CNCExecute := (v_state = 50) AND MainClosed AND NOT MainOpen AND PartSeated AND WorkpiecePresent AND SupportContact AND NOT SupportRetracted AND SupportLocked AND SupportBar >= 80.0 AND SupportBar <= 120.0 AND SequenceValveReady AND AuxClosed AND NOT AuxOpen AND AuxBar >= 40.0 AND AuxBar <= 60.0 AND ToolHome AND SpindleStopped AND NOT CuttingMotion;
CNCPermit := ((v_state = 50) OR (v_state = 60)) AND MainClosed AND NOT MainOpen AND PartSeated AND WorkpiecePresent AND SupportContact AND NOT SupportRetracted AND SupportLocked AND SupportBar >= 80.0 AND SupportBar <= 120.0 AND SequenceValveReady AND AuxClosed AND NOT AuxOpen AND AuxBar >= 40.0 AND AuxBar <= 60.0;
CNCAck := (v_state = 65);
CNCAbort := (v_state = 999);
CNCRequest := 28;
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
Quarantine := v_rejectLatched OR ((v_state = 999) AND v_cutStarted);

END_FUNCTION_BLOCK