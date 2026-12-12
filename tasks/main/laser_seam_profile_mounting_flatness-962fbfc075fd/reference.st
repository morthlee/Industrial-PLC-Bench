FUNCTION_BLOCK User_RiseEdge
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
    PartLocated : BOOL;
    JointRecipeQualified : BOOL;
    PathQualified : BOOL;
    GasRecipeQualified : BOOL;
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    LaserSafetyPermit : BOOL;
    CoolingWaterOK : BOOL;
    ExtractionOK : BOOL;
    LaserEmitting : BOOL;
    ShutterClosed : BOOL;
    HeadHome : BOOL;
    AxesStopped : BOOL;
    LocateReady : BOOL;
    LocateBusy : BOOL;
    LocateDone : BOOL;
    LocateAlarm : BOOL;
    LocateCoverageComplete : BOOL;
    WeldReady : BOOL;
    WeldBusy : BOOL;
    WeldDone : BOOL;
    WeldAlarm : BOOL;
    RecordComplete : BOOL;
    SeamCoverageComplete : BOOL;
    TrackingAccepted : BOOL;
    MonitorAccepted : BOOL;
    HandlingPermission : BOOL;
    LocateRecipe : DINT;
    WeldRecipe : DINT;
    GapMaxMm : REAL;
    OffsetAbsMm : REAL;
    GasFlowLMin : REAL;
    LineEnergyMinJMm : REAL;
    LineEnergyMaxJMm : REAL;
    PeakPowerW : REAL;
    PartTempC : REAL;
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
    ProfileCoverageComplete : BOOL;
    MountingPlaneCoverageComplete : BOOL;
    DatumEvaluationValid : BOOL;
    SurfaceContinuityAccepted : BOOL;
    InspectRecipe : DINT;
    SeamMinWidthMm : REAL;
    SeamMaxWidthMm : REAL;
    UndercutMaxMm : REAL;
    MountingFlatnessMm : REAL;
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
    LocateExecute : BOOL;
    LocateAck : BOOL;
    LocateAbort : BOOL;
    GasValveCmd : BOOL;
    WeldExecute : BOOL;
    WeldPermit : BOOL;
    WeldAck : BOOL;
    WeldAbort : BOOL;
    LaserInhibit : BOOL;
    ProcessOK : BOOL;
    ProcessNOK : BOOL;
    Quarantine : BOOL;
    LocateRequest : DINT;
    WeldRequest : DINT;
    InspectExecute : BOOL;
    InspectAck : BOOL;
    InspectAbort : BOOL;
    InspectRequest : DINT;
    UnloadPermit : BOOL;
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
    v_recovered : BOOL;
    v_faulted : BOOL;
    v_faultCode : DINT;
    v_transitioned : BOOL;
    v_goto : DINT;
    v_setRetained : BOOL;
    v_setLocateStarted : BOOL;
    v_setLocateSeen : BOOL;
    v_setLocateQualified : BOOL;
    v_setPreflowVerified : BOOL;
    v_setWeldStarted : BOOL;
    v_setWeldSeen : BOOL;
    v_setWeldQualified : BOOL;
    v_setEmissionOff : BOOL;
    v_setPostflowVerified : BOOL;
    v_setReleaseVerified : BOOL;
    v_setRejectLatched : BOOL;
    v_setReleasedForInspection : BOOL;
    v_setInspectStarted : BOOL;
    v_setProfileQualified : BOOL;
    v_setMountingQualified : BOOL;
    v_Retained : BOOL := FALSE;
    v_LocateStarted : BOOL := FALSE;
    v_LocateSeen : BOOL := FALSE;
    v_LocateQualified : BOOL := FALSE;
    v_PreflowVerified : BOOL := FALSE;
    v_WeldStarted : BOOL := FALSE;
    v_WeldSeen : BOOL := FALSE;
    v_WeldQualified : BOOL := FALSE;
    v_EmissionOff : BOOL := FALSE;
    v_PostflowVerified : BOOL := FALSE;
    v_ReleaseVerified : BOOL := FALSE;
    v_RejectLatched : BOOL := FALSE;
    v_ReleasedForInspection : BOOL := FALSE;
    v_InspectStarted : BOOL := FALSE;
    v_ProfileQualified : BOOL := FALSE;
    v_MountingQualified : BOOL := FALSE;
    fb_edge : User_RiseEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;
    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_resetGuard := (SafetyOK AND AirOK AND LaserSafetyPermit AND CoolingWaterOK AND ExtractionOK AND NOT LocateAlarm AND NOT WeldAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND NOT LaserEmitting AND ShutterClosed AND HeadHome AND AxesStopped AND LocateReady AND NOT LocateBusy AND NOT LocateDone AND WeldReady AND NOT WeldBusy AND NOT WeldDone AND (GasFlowLMin <= 0.5) AND (PartTempC <= 45.0) AND HandlingPermission AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectAccessQualified AND ReleasedSupportQualified AND NOT InspectAlarm) AND (GapMaxMm = GapMaxMm) AND (GapMaxMm <= 3.4028234663852886e38) AND (GapMaxMm >= -3.4028234663852886e38) AND (OffsetAbsMm = OffsetAbsMm) AND (OffsetAbsMm <= 3.4028234663852886e38) AND (OffsetAbsMm >= -3.4028234663852886e38) AND (GasFlowLMin = GasFlowLMin) AND (GasFlowLMin <= 3.4028234663852886e38) AND (GasFlowLMin >= -3.4028234663852886e38) AND (LineEnergyMinJMm = LineEnergyMinJMm) AND (LineEnergyMinJMm <= 3.4028234663852886e38) AND (LineEnergyMinJMm >= -3.4028234663852886e38) AND (LineEnergyMaxJMm = LineEnergyMaxJMm) AND (LineEnergyMaxJMm <= 3.4028234663852886e38) AND (LineEnergyMaxJMm >= -3.4028234663852886e38) AND (PeakPowerW = PeakPowerW) AND (PeakPowerW <= 3.4028234663852886e38) AND (PeakPowerW >= -3.4028234663852886e38) AND (PartTempC = PartTempC) AND (PartTempC <= 3.4028234663852886e38) AND (PartTempC >= -3.4028234663852886e38) AND (SeamMinWidthMm = SeamMinWidthMm) AND (SeamMinWidthMm <= 3.4028234663852886e38) AND (SeamMinWidthMm >= -3.4028234663852886e38) AND (SeamMaxWidthMm = SeamMaxWidthMm) AND (SeamMaxWidthMm <= 3.4028234663852886e38) AND (SeamMaxWidthMm >= -3.4028234663852886e38) AND (UndercutMaxMm = UndercutMaxMm) AND (UndercutMaxMm <= 3.4028234663852886e38) AND (UndercutMaxMm >= -3.4028234663852886e38) AND (MountingFlatnessMm = MountingFlatnessMm) AND (MountingFlatnessMm <= 3.4028234663852886e38) AND (MountingFlatnessMm >= -3.4028234663852886e38);

    v_recovered := FALSE;
    v_faulted := FALSE;
    v_faultCode := 0;
    v_transitioned := FALSE;
    v_goto := v_state;

    IF v_state = 999 THEN
        IF ResetCmd AND v_resetGuard THEN
            v_Retained := FALSE;
            v_LocateStarted := FALSE;
            v_LocateSeen := FALSE;
            v_LocateQualified := FALSE;
            v_PreflowVerified := FALSE;
            v_WeldStarted := FALSE;
            v_WeldSeen := FALSE;
            v_WeldQualified := FALSE;
            v_EmissionOff := FALSE;
            v_PostflowVerified := FALSE;
            v_ReleaseVerified := FALSE;
            v_RejectLatched := FALSE;
            v_ReleasedForInspection := FALSE;
            v_InspectStarted := FALSE;
            v_ProfileQualified := FALSE;
            v_MountingQualified := FALSE;
            v_error := 0;
            v_state := 0;
            v_recovered := TRUE;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_faulted := TRUE; v_faultCode := 1;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faulted := TRUE; v_faultCode := 2;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faulted := TRUE; v_faultCode := 3;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_faulted := TRUE; v_faultCode := 4;
        ELSIF NOT (GapMaxMm = GapMaxMm) OR NOT (GapMaxMm <= 3.4028234663852886e38) OR NOT (GapMaxMm >= -3.4028234663852886e38) THEN
            v_faulted := TRUE; v_faultCode := 900;
        ELSIF NOT (OffsetAbsMm = OffsetAbsMm) OR NOT (OffsetAbsMm <= 3.4028234663852886e38) OR NOT (OffsetAbsMm >= -3.4028234663852886e38) THEN
            v_faulted := TRUE; v_faultCode := 901;
        ELSIF NOT (GasFlowLMin = GasFlowLMin) OR NOT (GasFlowLMin <= 3.4028234663852886e38) OR NOT (GasFlowLMin >= -3.4028234663852886e38) THEN
            v_faulted := TRUE; v_faultCode := 902;
        ELSIF NOT (LineEnergyMinJMm = LineEnergyMinJMm) OR NOT (LineEnergyMinJMm <= 3.4028234663852886e38) OR NOT (LineEnergyMinJMm >= -3.4028234663852886e38) THEN
            v_faulted := TRUE; v_faultCode := 903;
        ELSIF NOT (LineEnergyMaxJMm = LineEnergyMaxJMm) OR NOT (LineEnergyMaxJMm <= 3.4028234663852886e38) OR NOT (LineEnergyMaxJMm >= -3.4028234663852886e38) THEN
            v_faulted := TRUE; v_faultCode := 904;
        ELSIF NOT (PeakPowerW = PeakPowerW) OR NOT (PeakPowerW <= 3.4028234663852886e38) OR NOT (PeakPowerW >= -3.4028234663852886e38) THEN
            v_faulted := TRUE; v_faultCode := 905;
        ELSIF NOT (PartTempC = PartTempC) OR NOT (PartTempC <= 3.4028234663852886e38) OR NOT (PartTempC >= -3.4028234663852886e38) THEN
            v_faulted := TRUE; v_faultCode := 906;
        ELSIF NOT (SeamMinWidthMm = SeamMinWidthMm) OR NOT (SeamMinWidthMm <= 3.4028234663852886e38) OR NOT (SeamMinWidthMm >= -3.4028234663852886e38) THEN
            v_faulted := TRUE; v_faultCode := 907;
        ELSIF NOT (SeamMaxWidthMm = SeamMaxWidthMm) OR NOT (SeamMaxWidthMm <= 3.4028234663852886e38) OR NOT (SeamMaxWidthMm >= -3.4028234663852886e38) THEN
            v_faulted := TRUE; v_faultCode := 908;
        ELSIF NOT (UndercutMaxMm = UndercutMaxMm) OR NOT (UndercutMaxMm <= 3.4028234663852886e38) OR NOT (UndercutMaxMm >= -3.4028234663852886e38) THEN
            v_faulted := TRUE; v_faultCode := 909;
        ELSIF NOT (MountingFlatnessMm = MountingFlatnessMm) OR NOT (MountingFlatnessMm <= 3.4028234663852886e38) OR NOT (MountingFlatnessMm >= -3.4028234663852886e38) THEN
            v_faulted := TRUE; v_faultCode := 910;
        ELSIF NOT AirOK THEN
            v_faulted := TRUE; v_faultCode := 5;
        ELSIF (NOT LaserSafetyPermit) OR (NOT CoolingWaterOK) OR (NOT ExtractionOK) THEN
            v_faulted := TRUE; v_faultCode := 6;
        ELSIF ClampOpen AND ClampClosed THEN
            v_faulted := TRUE; v_faultCode := 7;
        ELSIF LocateAlarm OR WeldAlarm THEN
            v_faulted := TRUE; v_faultCode := 8;
        ELSIF (LocateBusy AND LocateDone) OR (WeldBusy AND WeldDone) THEN
            v_faulted := TRUE; v_faultCode := 9;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND NOT ClampClosed THEN
            v_faulted := TRUE; v_faultCode := 10;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND NOT (WorkpiecePresent AND PartLocated AND JointRecipeQualified AND PathQualified AND GasRecipeQualified) THEN
            v_faulted := TRUE; v_faultCode := 11;
        ELSIF LaserEmitting AND ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 50)) THEN
            v_faulted := TRUE; v_faultCode := 12;
        ELSIF ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 999)) AND NOT ShutterClosed THEN
            v_faulted := TRUE; v_faultCode := 13;
        ELSIF LocateBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30)) THEN
            v_faulted := TRUE; v_faultCode := 14;
        ELSIF LocateDone AND ((v_state <> 25) AND (v_state <> 30)) THEN
            v_faulted := TRUE; v_faultCode := 15;
        ELSIF (v_state = 25) AND NOT LocateBusy AND NOT LocateDone THEN
            v_faulted := TRUE; v_faultCode := 16;
        ELSIF ((v_state = 25) OR (v_state = 30)) AND LocateDone AND ((LocateRecipe <> 45) OR NOT LocateCoverageComplete) THEN
            v_faulted := TRUE; v_faultCode := 17;
        ELSIF WeldBusy AND ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 55) AND (v_state <> 60)) THEN
            v_faulted := TRUE; v_faultCode := 18;
        ELSIF WeldDone AND ((v_state <> 45) AND (v_state <> 50) AND (v_state <> 55) AND (v_state <> 60)) THEN
            v_faulted := TRUE; v_faultCode := 19;
        ELSIF (v_state = 45) AND NOT WeldBusy AND NOT WeldDone THEN
            v_faulted := TRUE; v_faultCode := 20;
        ELSIF ((v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND WeldDone AND ((WeldRecipe <> 46) OR NOT RecordComplete OR NOT SeamCoverageComplete) THEN
            v_faulted := TRUE; v_faultCode := 21;
        ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT ((GasFlowLMin >= 10.0) AND (GasFlowLMin <= 20.0)) THEN
            v_faulted := TRUE; v_faultCode := 22;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35)) AND (NOT HeadHome OR NOT AxesStopped) THEN
            v_faulted := TRUE; v_faultCode := 23;
        ELSIF ((v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND NOT (NOT LaserEmitting AND ShutterClosed) THEN
            v_faulted := TRUE; v_faultCode := 24;
        ELSIF (v_state = 75) AND NOT (NOT LaserEmitting AND ShutterClosed AND HeadHome AND AxesStopped AND LocateReady AND NOT LocateBusy AND NOT LocateDone AND WeldReady AND NOT WeldBusy AND NOT WeldDone AND (GasFlowLMin <= 0.5) AND (PartTempC <= 45.0) AND HandlingPermission) THEN
            v_faulted := TRUE; v_faultCode := 25;
        ELSIF (GapMaxMm < 0.0) OR (GapMaxMm > 5.0) OR (OffsetAbsMm < 0.0) OR (OffsetAbsMm > 10.0) OR (GasFlowLMin < 0.0) OR (GasFlowLMin > 50.0) THEN
            v_faulted := TRUE; v_faultCode := 26;
        ELSIF (LineEnergyMinJMm < 0.0) OR (LineEnergyMinJMm > LineEnergyMaxJMm) OR (LineEnergyMaxJMm > 1000.0) OR (PeakPowerW < 0.0) OR (PeakPowerW > 10000.0) OR (PartTempC < -20.0) OR (PartTempC > 1000.0) THEN
            v_faulted := TRUE; v_faultCode := 27;
        ELSIF InspectAlarm THEN
            v_faulted := TRUE; v_faultCode := 700;
        ELSIF InspectBusy AND InspectDone THEN
            v_faulted := TRUE; v_faultCode := 701;
        ELSIF InspectBusy AND ((v_state <> 201) AND (v_state <> 202) AND (v_state <> 203)) THEN
            v_faulted := TRUE; v_faultCode := 702;
        ELSIF InspectDone AND ((v_state <> 202) AND (v_state <> 203)) THEN
            v_faulted := TRUE; v_faultCode := 703;
        ELSIF (v_state = 202) AND NOT InspectBusy AND NOT InspectDone THEN
            v_faulted := TRUE; v_faultCode := 704;
        ELSIF ((v_state = 202) OR (v_state = 203)) AND InspectDone AND ((InspectRecipe <> 48) OR NOT ProfileCoverageComplete OR NOT MountingPlaneCoverageComplete OR NOT DatumEvaluationValid) THEN
            v_faulted := TRUE; v_faultCode := 705;
        ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204)) AND ((NOT (ClampOpen AND NOT ClampClosed AND NOT LaserEmitting AND ShutterClosed AND HeadHome AND AxesStopped AND (GasFlowLMin <= 0.5) AND LocateReady AND NOT LocateBusy AND NOT LocateDone AND WeldReady AND NOT WeldBusy AND NOT WeldDone)) OR NOT WorkpiecePresent OR NOT PartLocated) THEN
            v_faulted := TRUE; v_faultCode := 706;
        ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204)) AND NOT (InspectMethodQualified AND InspectAccessQualified AND ReleasedSupportQualified) THEN
            v_faulted := TRUE; v_faultCode := 707;
        ELSIF ((v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND NOT (WorkpiecePresent AND PartLocated AND PartStable AND ThermalReady AND PartClean AND (PartTempC <= 45.0) AND HandlingPermission) THEN
            v_faulted := TRUE; v_faultCode := 708;
        ELSIF ((v_state <> 201) AND (v_state <> 202) AND (v_state <> 203) AND (v_state <> 204) AND (v_state <> 999)) AND NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome) THEN
            v_faulted := TRUE; v_faultCode := 709;
        ELSIF (SeamMinWidthMm < 0.0) OR (SeamMaxWidthMm > 10.0) OR (SeamMinWidthMm > SeamMaxWidthMm) OR (UndercutMaxMm < 0.0) OR (UndercutMaxMm > 3.0) OR (MountingFlatnessMm < 0.0) OR (MountingFlatnessMm > 10.0) THEN
            v_faulted := TRUE; v_faultCode := 710;
        END_IF;

        IF v_faulted THEN
            v_state := 999;
            v_error := v_faultCode;
        ELSE
            v_setRetained := v_Retained;
            v_setLocateStarted := v_LocateStarted;
            v_setLocateSeen := v_LocateSeen;
            v_setLocateQualified := v_LocateQualified;
            v_setPreflowVerified := v_PreflowVerified;
            v_setWeldStarted := v_WeldStarted;
            v_setWeldSeen := v_WeldSeen;
            v_setWeldQualified := v_WeldQualified;
            v_setEmissionOff := v_EmissionOff;
            v_setPostflowVerified := v_PostflowVerified;
            v_setReleaseVerified := v_ReleaseVerified;
            v_setRejectLatched := v_RejectLatched;
            v_setReleasedForInspection := v_ReleasedForInspection;
            v_setInspectStarted := v_InspectStarted;
            v_setProfileQualified := v_ProfileQualified;
            v_setMountingQualified := v_MountingQualified;

            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND PartLocated AND JointRecipeQualified AND PathQualified AND GasRecipeQualified AND ClampOpen AND NOT ClampClosed AND NOT LaserEmitting AND ShutterClosed AND HeadHome AND AxesStopped AND LocateReady AND NOT LocateBusy AND NOT LocateDone AND WeldReady AND NOT WeldBusy AND NOT WeldDone AND (GasFlowLMin <= 0.5) AND (PartTempC <= 45.0) AND HandlingPermission AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectAccessQualified AND ReleasedSupportQualified THEN
                        v_goto := 10;
                        v_setRetained := FALSE;
                        v_setLocateStarted := FALSE;
                        v_setLocateSeen := FALSE;
                        v_setLocateQualified := FALSE;
                        v_setPreflowVerified := FALSE;
                        v_setWeldStarted := FALSE;
                        v_setWeldSeen := FALSE;
                        v_setWeldQualified := FALSE;
                        v_setEmissionOff := FALSE;
                        v_setPostflowVerified := FALSE;
                        v_setReleaseVerified := FALSE;
                        v_setRejectLatched := FALSE;
                        v_setReleasedForInspection := FALSE;
                        v_setInspectStarted := FALSE;
                        v_setProfileQualified := FALSE;
                        v_setMountingQualified := FALSE;
                        v_transitioned := TRUE;
                    END_IF;
                10:
                    IF ClampClosed THEN
                        v_goto := 20;
                        v_setRetained := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 110;
                        v_transitioned := TRUE;
                    END_IF;
                20:
                    IF LocateBusy THEN
                        v_goto := 25;
                        v_setLocateStarted := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 120;
                        v_transitioned := TRUE;
                    END_IF;
                25:
                    IF LocateDone AND NOT LocateBusy AND (GapMaxMm <= 0.15) AND (OffsetAbsMm <= 0.3) THEN
                        v_goto := 30;
                        v_setLocateSeen := TRUE;
                        v_setLocateQualified := TRUE;
                        v_transitioned := TRUE;
                    ELSIF LocateDone AND NOT LocateBusy THEN
                        v_goto := 30;
                        v_setLocateSeen := TRUE;
                        v_setRejectLatched := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 125;
                        v_transitioned := TRUE;
                    END_IF;
                30:
                    IF LocateReady AND NOT LocateBusy AND NOT LocateDone AND v_RejectLatched THEN
                        v_goto := 70;
                        v_transitioned := TRUE;
                    ELSIF LocateReady AND NOT LocateBusy AND NOT LocateDone AND v_LocateQualified AND NOT v_RejectLatched THEN
                        v_goto := 32;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 130;
                        v_transitioned := TRUE;
                    END_IF;
                32:
                    IF (GasFlowLMin >= 10.0) AND (GasFlowLMin <= 20.0) THEN
                        v_goto := 35;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 132;
                        v_transitioned := TRUE;
                    END_IF;
                35:
                    IF v_elapsedMs >= 500 THEN
                        v_goto := 40;
                        v_setPreflowVerified := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 135;
                        v_transitioned := TRUE;
                    END_IF;
                40:
                    IF WeldBusy THEN
                        v_goto := 45;
                        v_setWeldStarted := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 140;
                        v_transitioned := TRUE;
                    END_IF;
                45:
                    IF WeldDone AND NOT WeldBusy AND MonitorAccepted AND TrackingAccepted AND (LineEnergyMinJMm >= 30.0) AND (LineEnergyMaxJMm <= 45.0) AND (PeakPowerW <= 1300.0) THEN
                        v_goto := 50;
                        v_setWeldSeen := TRUE;
                        v_setWeldQualified := TRUE;
                        v_transitioned := TRUE;
                    ELSIF WeldDone AND NOT WeldBusy THEN
                        v_goto := 50;
                        v_setWeldSeen := TRUE;
                        v_setRejectLatched := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 30000 THEN
                        v_goto := 999;
                        v_error := 145;
                        v_transitioned := TRUE;
                    END_IF;
                50:
                    IF NOT LaserEmitting AND ShutterClosed THEN
                        v_goto := 55;
                        v_setEmissionOff := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 150;
                        v_transitioned := TRUE;
                    END_IF;
                55:
                    IF v_elapsedMs >= 500 THEN
                        v_goto := 60;
                        v_setPostflowVerified := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 155;
                        v_transitioned := TRUE;
                    END_IF;
                60:
                    IF WeldReady AND NOT WeldBusy AND NOT WeldDone THEN
                        v_goto := 65;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 160;
                        v_transitioned := TRUE;
                    END_IF;
                65:
                    IF HeadHome AND AxesStopped AND (GasFlowLMin <= 0.5) THEN
                        v_goto := 70;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 165;
                        v_transitioned := TRUE;
                    END_IF;
                70:
                    IF NOT LaserEmitting AND ShutterClosed AND HeadHome AND AxesStopped AND LocateReady AND NOT LocateBusy AND NOT LocateDone AND WeldReady AND NOT WeldBusy AND NOT WeldDone AND (GasFlowLMin <= 0.5) AND (PartTempC <= 45.0) AND HandlingPermission THEN
                        v_goto := 75;
                        v_setReleaseVerified := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 30000 THEN
                        v_goto := 999;
                        v_error := 170;
                        v_transitioned := TRUE;
                    END_IF;
                75:
                    IF ClampOpen AND v_RejectLatched THEN
                        v_goto := 91;
                        v_setRetained := FALSE;
                        v_transitioned := TRUE;
                    ELSIF ClampOpen AND v_WeldQualified AND NOT v_RejectLatched THEN
                        v_goto := 200;
                        v_setRetained := FALSE;
                        v_setReleasedForInspection := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 175;
                        v_transitioned := TRUE;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_goto := 0;
                        v_transitioned := TRUE;
                    END_IF;
                91:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_goto := 0;
                        v_transitioned := TRUE;
                    END_IF;
                200:
                    IF (v_elapsedMs >= 300) AND WorkpiecePresent AND PartLocated AND PartStable AND ThermalReady AND PartClean AND (PartTempC <= 45.0) AND HandlingPermission AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome THEN
                        v_goto := 201;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 300;
                        v_transitioned := TRUE;
                    END_IF;
                201:
                    IF InspectBusy THEN
                        v_goto := 202;
                        v_setInspectStarted := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 301;
                        v_transitioned := TRUE;
                    END_IF;
                202:
                    IF InspectDone AND NOT InspectBusy AND SurfaceContinuityAccepted AND (SeamMinWidthMm >= 0.8) AND (SeamMaxWidthMm <= 1.4) AND (UndercutMaxMm <= 0.1) AND (MountingFlatnessMm <= 0.2) THEN
                        v_goto := 203;
                        v_setProfileQualified := TRUE;
                        v_setMountingQualified := TRUE;
                        v_transitioned := TRUE;
                    ELSIF InspectDone AND NOT InspectBusy THEN
                        v_goto := 203;
                        v_setRejectLatched := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 302;
                        v_transitioned := TRUE;
                    END_IF;
                203:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                        v_goto := 204;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 303;
                        v_transitioned := TRUE;
                    END_IF;
                204:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND v_RejectLatched THEN
                        v_goto := 91;
                        v_transitioned := TRUE;
                    ELSIF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND v_ProfileQualified AND NOT v_RejectLatched THEN
                        v_goto := 90;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 304;
                        v_transitioned := TRUE;
                    END_IF;
            END_CASE;

            IF v_transitioned THEN
                v_state := v_goto;
                v_Retained := v_setRetained;
                v_LocateStarted := v_setLocateStarted;
                v_LocateSeen := v_setLocateSeen;
                v_LocateQualified := v_setLocateQualified;
                v_PreflowVerified := v_setPreflowVerified;
                v_WeldStarted := v_setWeldStarted;
                v_WeldSeen := v_setWeldSeen;
                v_WeldQualified := v_setWeldQualified;
                v_EmissionOff := v_setEmissionOff;
                v_PostflowVerified := v_setPostflowVerified;
                v_ReleaseVerified := v_setReleaseVerified;
                v_RejectLatched := v_setRejectLatched;
                v_ReleasedForInspection := v_setReleasedForInspection;
                v_InspectStarted := v_setInspectStarted;
                v_ProfileQualified := v_setProfileQualified;
                v_MountingQualified := v_setMountingQualified;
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) OR ((v_state = 999) AND v_Retained AND NOT v_ReleasedForInspection AND NOT ClampOpen);
    ClampOpenCmd := (v_state = 75) AND NOT LaserEmitting AND ShutterClosed AND HeadHome AND AxesStopped AND LocateReady AND NOT LocateBusy AND NOT LocateDone AND WeldReady AND NOT WeldBusy AND NOT WeldDone AND (GasFlowLMin <= 0.5) AND (PartTempC <= 45.0) AND HandlingPermission;
    LocateExecute := (v_state = 20) AND ClampClosed AND NOT LaserEmitting AND ShutterClosed AND HeadHome AND AxesStopped AND WorkpiecePresent AND PartLocated AND JointRecipeQualified AND PathQualified AND GasRecipeQualified;
    LocateAck := (v_state = 30);
    LocateAbort := (v_state = 999);
    GasValveCmd := ((v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55));
    WeldExecute := (v_state = 40) AND ClampClosed AND (GasFlowLMin >= 10.0) AND (GasFlowLMin <= 20.0) AND WorkpiecePresent AND PartLocated AND JointRecipeQualified AND PathQualified AND GasRecipeQualified AND LaserSafetyPermit;
    WeldPermit := ((v_state = 40) OR (v_state = 45)) AND ClampClosed AND (GasFlowLMin >= 10.0) AND (GasFlowLMin <= 20.0) AND WorkpiecePresent AND PartLocated AND JointRecipeQualified AND PathQualified AND GasRecipeQualified AND LaserSafetyPermit AND CoolingWaterOK AND ExtractionOK;
    WeldAck := (v_state = 60);
    WeldAbort := (v_state = 999);
    LaserInhibit := ((v_state <> 40) AND (v_state <> 45));
    ProcessOK := (v_state = 90);
    ProcessNOK := (v_state = 91);
    Quarantine := (v_state = 91);
    LocateRequest := 45;
    WeldRequest := 46;
    InspectExecute := (v_state = 201) AND ClampOpen AND NOT ClampClosed AND NOT LaserEmitting AND ShutterClosed AND HeadHome AND AxesStopped AND (GasFlowLMin <= 0.5) AND LocateReady AND NOT LocateBusy AND NOT LocateDone AND WeldReady AND NOT WeldBusy AND NOT WeldDone AND WorkpiecePresent AND PartLocated AND PartStable AND ThermalReady AND PartClean AND (PartTempC <= 45.0) AND HandlingPermission AND InspectMethodQualified AND InspectAccessQualified AND ReleasedSupportQualified AND InspectHeadHome;
    InspectAck := (v_state = 203);
    InspectAbort := (v_state = 999);
    InspectRequest := 48;
    UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND ClampOpen AND NOT ClampClosed AND NOT LaserEmitting AND ShutterClosed AND HeadHome AND AxesStopped AND (GasFlowLMin <= 0.5) AND LocateReady AND NOT LocateBusy AND NOT LocateDone AND WeldReady AND NOT WeldBusy AND NOT WeldDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND (PartTempC <= 45.0) AND HandlingPermission;

END_FUNCTION_BLOCK