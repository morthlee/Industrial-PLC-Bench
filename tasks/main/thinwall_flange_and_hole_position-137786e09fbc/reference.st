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
    InspectReady : BOOL;
    InspectBusy : BOOL;
    InspectDone : BOOL;
    InspectAlarm : BOOL;
    InspectHeadHome : BOOL;
    InspectMethodQualified : BOOL;
    InspectAccessQualified : BOOL;
    ReleasedSupportQualified : BOOL;
    PartStable : BOOL;
    ThermalReady : BOOL;
    PartClean : BOOL;
    FlatnessCoverageComplete : BOOL;
    HoleCoverageComplete : BOOL;
    DatumFrameValid : BOOL;
    FlangeFlatnessMm : REAL;
    MaxHolePositionMm : REAL;
    InspectRecipe : DINT;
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
    InspectExecute : BOOL;
    InspectAck : BOOL;
    InspectAbort : BOOL;
    InspectRequest : DINT;
    ReleaseToDownstream : BOOL;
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
    v_inspectStarted : BOOL := FALSE;
    v_flatnessQualified : BOOL := FALSE;
    v_holePositionQualified : BOOL := FALSE;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

v_resetGuard := (SafetyOK AND AirOK AND HydraulicReady AND NOT CNCAlarm AND NOT WorkpiecePresent AND MainOpen AND NOT MainClosed AND AuxOpen AND NOT AuxClosed AND (AuxBar <= 5.0) AND SupportRetracted AND NOT SupportContact AND NOT SupportLocked AND (SupportBar <= 5.0) AND CNCReady AND NOT CNCBusy AND NOT CNCDone AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectAccessQualified AND ReleasedSupportQualified AND NOT InspectAlarm) AND (AdvanceForceN = AdvanceForceN AND AdvanceForceN <= 3.4028234663852886e38 AND AdvanceForceN >= -3.4028234663852886e38) AND (SupportBar = SupportBar AND SupportBar <= 3.4028234663852886e38 AND SupportBar >= -3.4028234663852886e38) AND (AuxBar = AuxBar AND AuxBar <= 3.4028234663852886e38 AND AuxBar >= -3.4028234663852886e38) AND (DepthMm = DepthMm AND DepthMm <= 3.4028234663852886e38 AND DepthMm >= -3.4028234663852886e38) AND (PeakLoadPct = PeakLoadPct AND PeakLoadPct <= 3.4028234663852886e38 AND PeakLoadPct >= -3.4028234663852886e38) AND (FlangeFlatnessMm = FlangeFlatnessMm AND FlangeFlatnessMm <= 3.4028234663852886e38 AND FlangeFlatnessMm >= -3.4028234663852886e38) AND (MaxHolePositionMm = MaxHolePositionMm AND MaxHolePositionMm <= 3.4028234663852886e38 AND MaxHolePositionMm >= -3.4028234663852886e38);

IF v_state = 999 THEN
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
        v_inspectStarted := FALSE;
        v_flatnessQualified := FALSE;
        v_holePositionQualified := FALSE;
        v_error := 0;
        v_state := 0;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_error := 1;
        v_state := 999;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_error := 2;
        v_state := 999;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_error := 3;
        v_state := 999;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_error := 4;
        v_state := 999;
    ELSIF NOT (AdvanceForceN = AdvanceForceN AND AdvanceForceN <= 3.4028234663852886e38 AND AdvanceForceN >= -3.4028234663852886e38) THEN
        v_error := 900;
        v_state := 999;
    ELSIF NOT (SupportBar = SupportBar AND SupportBar <= 3.4028234663852886e38 AND SupportBar >= -3.4028234663852886e38) THEN
        v_error := 901;
        v_state := 999;
    ELSIF NOT (AuxBar = AuxBar AND AuxBar <= 3.4028234663852886e38 AND AuxBar >= -3.4028234663852886e38) THEN
        v_error := 902;
        v_state := 999;
    ELSIF NOT (DepthMm = DepthMm AND DepthMm <= 3.4028234663852886e38 AND DepthMm >= -3.4028234663852886e38) THEN
        v_error := 903;
        v_state := 999;
    ELSIF NOT (PeakLoadPct = PeakLoadPct AND PeakLoadPct <= 3.4028234663852886e38 AND PeakLoadPct >= -3.4028234663852886e38) THEN
        v_error := 904;
        v_state := 999;
    ELSIF NOT (FlangeFlatnessMm = FlangeFlatnessMm AND FlangeFlatnessMm <= 3.4028234663852886e38 AND FlangeFlatnessMm >= -3.4028234663852886e38) THEN
        v_error := 905;
        v_state := 999;
    ELSIF NOT (MaxHolePositionMm = MaxHolePositionMm AND MaxHolePositionMm <= 3.4028234663852886e38 AND MaxHolePositionMm >= -3.4028234663852886e38) THEN
        v_error := 906;
        v_state := 999;
    ELSIF (NOT AirOK) OR (NOT HydraulicReady) OR CNCAlarm THEN
        v_error := 5;
        v_state := 999;
    ELSIF (MainOpen AND MainClosed) OR (AuxOpen AND AuxClosed) OR (SupportRetracted AND SupportContact) THEN
        v_error := 6;
        v_state := 999;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88)) AND ((NOT WorkpiecePresent) OR (NOT PartSeated) OR (NOT FixtureQualified) OR (NOT CapacityQualified)) THEN
        v_error := 7;
        v_state := 999;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND (NOT MainClosed) THEN
        v_error := 8;
        v_state := 999;
    ELSIF ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND ((NOT SupportContact) OR SupportRetracted) THEN
        v_error := 9;
        v_state := 999;
    ELSIF ((v_state = 30) OR (v_state = 35)) AND ((AdvanceForceN < 2.0) OR (AdvanceForceN > 8.0)) THEN
        v_error := 10;
        v_state := 999;
    ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND (NOT (SupportContact AND NOT SupportRetracted AND SupportLocked AND (SupportBar >= 80.0) AND (SupportBar <= 120.0) AND SequenceValveReady)) THEN
        v_error := 11;
        v_state := 999;
    ELSIF ((v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND (NOT (AuxClosed AND NOT AuxOpen AND (AuxBar >= 40.0) AND (AuxBar <= 60.0))) THEN
        v_error := 12;
        v_state := 999;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) OR (v_state = 90) OR (v_state = 91)) AND ((NOT AuxOpen) OR AuxClosed OR (AuxBar > 5.0)) THEN
        v_error := 13;
        v_state := 999;
    ELSIF ((v_state = 85) OR (v_state = 88) OR (v_state = 90) OR (v_state = 91)) AND (SupportLocked OR (SupportBar > 5.0)) THEN
        v_error := 14;
        v_state := 999;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) OR (v_state = 90) OR (v_state = 91)) AND (NOT (ToolHome AND SpindleStopped AND NOT CuttingMotion)) THEN
        v_error := 15;
        v_state := 999;
    ELSIF CNCBusy AND CNCDone THEN
        v_error := 16;
        v_state := 999;
    ELSIF CNCBusy AND ((v_state <> 50) AND (v_state <> 60) AND (v_state <> 65)) THEN
        v_error := 17;
        v_state := 999;
    ELSIF CNCDone AND ((v_state <> 60) AND (v_state <> 65)) THEN
        v_error := 18;
        v_state := 999;
    ELSIF (v_state = 60) AND (NOT CNCBusy) AND (NOT CNCDone) THEN
        v_error := 19;
        v_state := 999;
    ELSIF ((v_state = 60) OR (v_state = 65)) AND CNCDone AND ((CNCRecipe <> 28) OR (NOT RecordComplete)) THEN
        v_error := 20;
        v_state := 999;
    ELSIF ((v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 999)) AND (NOT (CNCReady AND NOT CNCBusy AND NOT CNCDone)) THEN
        v_error := 21;
        v_state := 999;
    ELSIF (AdvanceForceN < 0.0) OR (AdvanceForceN > 12.0) OR (SupportBar < 0.0) OR (SupportBar > 150.0) OR (AuxBar < 0.0) OR (AuxBar > 80.0) THEN
        v_error := 22;
        v_state := 999;
    ELSIF (DepthMm < 0.0) OR (DepthMm > 5.0) OR (PeakLoadPct < 0.0) OR (PeakLoadPct > 95.0) THEN
        v_error := 23;
        v_state := 999;
    ELSIF InspectAlarm THEN
        v_error := 700;
        v_state := 999;
    ELSIF InspectBusy AND InspectDone THEN
        v_error := 701;
        v_state := 999;
    ELSIF InspectBusy AND ((v_state <> 201) AND (v_state <> 202) AND (v_state <> 203)) THEN
        v_error := 702;
        v_state := 999;
    ELSIF InspectDone AND ((v_state <> 202) AND (v_state <> 203)) THEN
        v_error := 703;
        v_state := 999;
    ELSIF (v_state = 202) AND (NOT InspectBusy) AND (NOT InspectDone) THEN
        v_error := 704;
        v_state := 999;
    ELSIF ((v_state = 202) OR (v_state = 203)) AND InspectDone AND ((InspectRecipe <> 32) OR (NOT FlatnessCoverageComplete) OR (NOT HoleCoverageComplete) OR (NOT DatumFrameValid)) THEN
        v_error := 705;
        v_state := 999;
    ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204)) AND ((NOT (MainOpen AND NOT MainClosed AND AuxOpen AND NOT AuxClosed AND (AuxBar <= 5.0) AND SupportRetracted AND NOT SupportContact AND NOT SupportLocked AND (SupportBar <= 5.0) AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND CNCReady AND NOT CNCBusy AND NOT CNCDone)) OR (NOT WorkpiecePresent) OR (NOT PartSeated)) THEN
        v_error := 706;
        v_state := 999;
    ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204)) AND (NOT (InspectMethodQualified AND InspectAccessQualified AND ReleasedSupportQualified)) THEN
        v_error := 707;
        v_state := 999;
    ELSIF ((v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND ((NOT PartStable) OR (NOT ThermalReady) OR (NOT PartClean)) THEN
        v_error := 708;
        v_state := 999;
    ELSIF ((v_state <> 201) AND (v_state <> 202) AND (v_state <> 203) AND (v_state <> 204) AND (v_state <> 999)) AND (NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome)) THEN
        v_error := 709;
        v_state := 999;
    ELSIF (FlangeFlatnessMm < 0.0) OR (FlangeFlatnessMm > 2.0) OR (MaxHolePositionMm < 0.0) OR (MaxHolePositionMm > 5.0) THEN
        v_error := 710;
        v_state := 999;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND PartSeated AND FixtureQualified AND CapacityQualified AND MainOpen AND NOT MainClosed AND SupportRetracted AND NOT SupportContact AND NOT SupportLocked AND (SupportBar <= 5.0) AND AuxOpen AND NOT AuxClosed AND (AuxBar <= 5.0) AND CNCReady AND NOT CNCBusy AND NOT CNCDone AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectAccessQualified AND ReleasedSupportQualified THEN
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
                    v_inspectStarted := FALSE;
                    v_flatnessQualified := FALSE;
                    v_holePositionQualified := FALSE;
                    v_state := 10;
                END_IF;
            10:
                IF MainClosed AND NOT MainOpen AND PartSeated AND WorkpiecePresent THEN
                    v_mainRetained := TRUE;
                    v_state := 20;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 110;
                    v_state := 999;
                END_IF;
            20:
                IF SupportContact AND NOT SupportRetracted AND (AdvanceForceN >= 2.0) AND (AdvanceForceN <= 8.0) THEN
                    v_contactSeen := TRUE;
                    v_state := 30;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 120;
                    v_state := 999;
                END_IF;
            30:
                IF SupportContact AND NOT SupportRetracted AND SupportLocked AND (SupportBar >= 80.0) AND (SupportBar <= 120.0) AND SequenceValveReady THEN
                    v_state := 35;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 130;
                    v_state := 999;
                END_IF;
            35:
                IF SupportContact AND NOT SupportRetracted AND SupportLocked AND (SupportBar >= 80.0) AND (SupportBar <= 120.0) AND SequenceValveReady AND v_elapsedMs >= 200 THEN
                    v_supportSecured := TRUE;
                    v_state := 40;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 135;
                    v_state := 999;
                END_IF;
            40:
                IF AuxClosed AND NOT AuxOpen AND (AuxBar >= 40.0) AND (AuxBar <= 60.0) THEN
                    v_auxRetained := TRUE;
                    v_state := 45;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 140;
                    v_state := 999;
                END_IF;
            45:
                IF AuxClosed AND NOT AuxOpen AND (AuxBar >= 40.0) AND (AuxBar <= 60.0) AND v_elapsedMs >= 200 THEN
                    v_state := 50;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 145;
                    v_state := 999;
                END_IF;
            50:
                IF CNCBusy THEN
                    v_cutStarted := TRUE;
                    v_state := 60;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 150;
                    v_state := 999;
                END_IF;
            60:
                IF CNCDone AND NOT CNCBusy AND PathComplete AND ProcessAccepted AND (DepthMm >= 2.0) AND (DepthMm <= 2.1) AND (PeakLoadPct <= 70.0) THEN
                    v_resultSeen := TRUE;
                    v_cutQualified := TRUE;
                    v_state := 65;
                ELSIF CNCDone AND NOT CNCBusy THEN
                    v_resultSeen := TRUE;
                    v_rejectLatched := TRUE;
                    v_state := 65;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 160;
                    v_state := 999;
                END_IF;
            65:
                IF CNCReady AND NOT CNCBusy AND NOT CNCDone THEN
                    v_state := 70;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 165;
                    v_state := 999;
                END_IF;
            70:
                IF ToolHome AND SpindleStopped AND NOT CuttingMotion THEN
                    v_toolReturned := TRUE;
                    v_state := 75;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 170;
                    v_state := 999;
                END_IF;
            75:
                IF AuxOpen AND NOT AuxClosed AND (AuxBar <= 5.0) THEN
                    v_auxReleased := TRUE;
                    v_state := 80;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 175;
                    v_state := 999;
                END_IF;
            80:
                IF NOT SupportLocked AND (SupportBar <= 5.0) THEN
                    v_supportReleased := TRUE;
                    v_state := 85;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 180;
                    v_state := 999;
                END_IF;
            85:
                IF SupportRetracted AND NOT SupportContact THEN
                    v_supportWithdrawn := TRUE;
                    v_state := 88;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 185;
                    v_state := 999;
                END_IF;
            88:
                IF MainOpen AND NOT MainClosed AND v_rejectLatched THEN
                    v_state := 91;
                ELSIF MainOpen AND NOT MainClosed AND v_cutQualified AND NOT v_rejectLatched THEN
                    v_state := 200;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 188;
                    v_state := 999;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_state := 0;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_state := 0;
                END_IF;
            200:
                IF v_elapsedMs >= 300 AND WorkpiecePresent AND PartSeated AND PartStable AND ThermalReady AND PartClean AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome THEN
                    v_state := 201;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 300;
                    v_state := 999;
                END_IF;
            201:
                IF InspectBusy THEN
                    v_inspectStarted := TRUE;
                    v_state := 202;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 301;
                    v_state := 999;
                END_IF;
            202:
                IF InspectDone AND NOT InspectBusy AND (FlangeFlatnessMm <= 0.05) AND (MaxHolePositionMm <= 0.1) THEN
                    v_flatnessQualified := TRUE;
                    v_holePositionQualified := TRUE;
                    v_state := 203;
                ELSIF InspectDone AND NOT InspectBusy THEN
                    v_rejectLatched := TRUE;
                    v_state := 203;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 302;
                    v_state := 999;
                END_IF;
            203:
                IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                    v_state := 204;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 303;
                    v_state := 999;
                END_IF;
            204:
                IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND v_rejectLatched THEN
                    v_state := 91;
                ELSIF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND v_flatnessQualified AND NOT v_rejectLatched THEN
                    v_state := 90;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 304;
                    v_state := 999;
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
MainCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85));
MainOpenCmd := (v_state = 88) AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND CNCReady AND NOT CNCBusy AND NOT CNCDone AND AuxOpen AND NOT AuxClosed AND (AuxBar <= 5.0) AND SupportRetracted AND NOT SupportContact AND NOT SupportLocked AND (SupportBar <= 5.0);
SupportAdvanceCmd := ((v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80));
SupportLockCmd := (((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND MainClosed AND NOT MainOpen AND PartSeated AND WorkpiecePresent);
SupportUnlockCmd := (v_state = 80) AND MainClosed AND NOT MainOpen AND PartSeated AND WorkpiecePresent AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND CNCReady AND NOT CNCBusy AND NOT CNCDone AND AuxOpen AND NOT AuxClosed AND (AuxBar <= 5.0);
SupportRetractCmd := (v_state = 85) AND MainClosed AND NOT MainOpen AND PartSeated AND WorkpiecePresent AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND NOT SupportLocked AND (SupportBar <= 5.0) AND AuxOpen AND NOT AuxClosed AND (AuxBar <= 5.0);
AuxCloseCmd := (((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND MainClosed AND NOT MainOpen AND PartSeated AND WorkpiecePresent AND SupportContact AND NOT SupportRetracted AND SupportLocked AND (SupportBar >= 80.0) AND (SupportBar <= 120.0) AND SequenceValveReady);
AuxOpenCmd := (v_state = 75) AND MainClosed AND NOT MainOpen AND PartSeated AND WorkpiecePresent AND SupportContact AND NOT SupportRetracted AND SupportLocked AND (SupportBar >= 80.0) AND (SupportBar <= 120.0) AND SequenceValveReady AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND CNCReady AND NOT CNCBusy AND NOT CNCDone;
CNCExecute := (v_state = 50) AND MainClosed AND NOT MainOpen AND PartSeated AND WorkpiecePresent AND SupportContact AND NOT SupportRetracted AND SupportLocked AND (SupportBar >= 80.0) AND (SupportBar <= 120.0) AND SequenceValveReady AND AuxClosed AND NOT AuxOpen AND (AuxBar >= 40.0) AND (AuxBar <= 60.0) AND ToolHome AND SpindleStopped AND NOT CuttingMotion;
CNCPermit := (((v_state = 50) OR (v_state = 60)) AND MainClosed AND NOT MainOpen AND PartSeated AND WorkpiecePresent AND SupportContact AND NOT SupportRetracted AND SupportLocked AND (SupportBar >= 80.0) AND (SupportBar <= 120.0) AND SequenceValveReady AND AuxClosed AND NOT AuxOpen AND (AuxBar >= 40.0) AND (AuxBar <= 60.0));
CNCAck := (v_state = 65);
CNCAbort := (v_state = 999);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
Quarantine := v_rejectLatched OR ((v_state = 999) AND v_cutStarted);
CNCRequest := 28;
InspectExecute := (v_state = 201) AND MainOpen AND NOT MainClosed AND AuxOpen AND NOT AuxClosed AND (AuxBar <= 5.0) AND SupportRetracted AND NOT SupportContact AND NOT SupportLocked AND (SupportBar <= 5.0) AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND CNCReady AND NOT CNCBusy AND NOT CNCDone AND WorkpiecePresent AND PartSeated AND PartStable AND ThermalReady AND PartClean AND InspectMethodQualified AND InspectAccessQualified AND ReleasedSupportQualified AND InspectHeadHome;
InspectAck := (v_state = 203);
InspectAbort := (v_state = 999);
InspectRequest := 32;
ReleaseToDownstream := (((v_state = 90) OR (v_state = 91)) AND MainOpen AND NOT MainClosed AND AuxOpen AND NOT AuxClosed AND (AuxBar <= 5.0) AND SupportRetracted AND NOT SupportContact AND NOT SupportLocked AND (SupportBar <= 5.0) AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND CNCReady AND NOT CNCBusy AND NOT CNCDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome);

END_FUNCTION_BLOCK