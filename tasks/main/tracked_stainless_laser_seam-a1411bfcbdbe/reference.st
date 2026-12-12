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
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

v_recovered := FALSE;
v_faulted := FALSE;
v_faultCode := 0;
v_transitioned := FALSE;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND LaserSafetyPermit AND CoolingWaterOK AND ExtractionOK AND NOT LocateAlarm AND NOT WeldAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND NOT LaserEmitting AND ShutterClosed AND HeadHome AND AxesStopped AND LocateReady AND NOT LocateBusy AND NOT LocateDone AND WeldReady AND NOT WeldBusy AND NOT WeldDone AND GasFlowLMin <= 0.5 AND PartTempC <= 45.0 AND HandlingPermission) AND (GapMaxMm = GapMaxMm AND GapMaxMm <= 3.4028234663852886e38 AND GapMaxMm >= -3.4028234663852886e38) AND (OffsetAbsMm = OffsetAbsMm AND OffsetAbsMm <= 3.4028234663852886e38 AND OffsetAbsMm >= -3.4028234663852886e38) AND (GasFlowLMin = GasFlowLMin AND GasFlowLMin <= 3.4028234663852886e38 AND GasFlowLMin >= -3.4028234663852886e38) AND (LineEnergyMinJMm = LineEnergyMinJMm AND LineEnergyMinJMm <= 3.4028234663852886e38 AND LineEnergyMinJMm >= -3.4028234663852886e38) AND (LineEnergyMaxJMm = LineEnergyMaxJMm AND LineEnergyMaxJMm <= 3.4028234663852886e38 AND LineEnergyMaxJMm >= -3.4028234663852886e38) AND (PeakPowerW = PeakPowerW AND PeakPowerW <= 3.4028234663852886e38 AND PeakPowerW >= -3.4028234663852886e38) AND (PartTempC = PartTempC AND PartTempC <= 3.4028234663852886e38 AND PartTempC >= -3.4028234663852886e38);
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
        v_error := 0;
        v_state := 0;
        v_recovered := TRUE;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_faulted := TRUE;
        v_faultCode := 1;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faulted := TRUE;
        v_faultCode := 2;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faulted := TRUE;
        v_faultCode := 3;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_faulted := TRUE;
        v_faultCode := 4;
    ELSIF NOT (GapMaxMm = GapMaxMm AND GapMaxMm <= 3.4028234663852886e38 AND GapMaxMm >= -3.4028234663852886e38) THEN
        v_faulted := TRUE;
        v_faultCode := 900;
    ELSIF NOT (OffsetAbsMm = OffsetAbsMm AND OffsetAbsMm <= 3.4028234663852886e38 AND OffsetAbsMm >= -3.4028234663852886e38) THEN
        v_faulted := TRUE;
        v_faultCode := 901;
    ELSIF NOT (GasFlowLMin = GasFlowLMin AND GasFlowLMin <= 3.4028234663852886e38 AND GasFlowLMin >= -3.4028234663852886e38) THEN
        v_faulted := TRUE;
        v_faultCode := 902;
    ELSIF NOT (LineEnergyMinJMm = LineEnergyMinJMm AND LineEnergyMinJMm <= 3.4028234663852886e38 AND LineEnergyMinJMm >= -3.4028234663852886e38) THEN
        v_faulted := TRUE;
        v_faultCode := 903;
    ELSIF NOT (LineEnergyMaxJMm = LineEnergyMaxJMm AND LineEnergyMaxJMm <= 3.4028234663852886e38 AND LineEnergyMaxJMm >= -3.4028234663852886e38) THEN
        v_faulted := TRUE;
        v_faultCode := 904;
    ELSIF NOT (PeakPowerW = PeakPowerW AND PeakPowerW <= 3.4028234663852886e38 AND PeakPowerW >= -3.4028234663852886e38) THEN
        v_faulted := TRUE;
        v_faultCode := 905;
    ELSIF NOT (PartTempC = PartTempC AND PartTempC <= 3.4028234663852886e38 AND PartTempC >= -3.4028234663852886e38) THEN
        v_faulted := TRUE;
        v_faultCode := 906;
    ELSIF NOT AirOK THEN
        v_faulted := TRUE;
        v_faultCode := 5;
    ELSIF (NOT LaserSafetyPermit) OR (NOT CoolingWaterOK) OR (NOT ExtractionOK) THEN
        v_faulted := TRUE;
        v_faultCode := 6;
    ELSIF ClampOpen AND ClampClosed THEN
        v_faulted := TRUE;
        v_faultCode := 7;
    ELSIF LocateAlarm OR WeldAlarm THEN
        v_faulted := TRUE;
        v_faultCode := 8;
    ELSIF (LocateBusy AND LocateDone) OR (WeldBusy AND WeldDone) THEN
        v_faulted := TRUE;
        v_faultCode := 9;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND NOT ClampClosed THEN
        v_faulted := TRUE;
        v_faultCode := 10;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND NOT (WorkpiecePresent AND PartLocated AND JointRecipeQualified AND PathQualified AND GasRecipeQualified) THEN
        v_faulted := TRUE;
        v_faultCode := 11;
    ELSIF LaserEmitting AND ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 50)) THEN
        v_faulted := TRUE;
        v_faultCode := 12;
    ELSIF ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 999)) AND NOT ShutterClosed THEN
        v_faulted := TRUE;
        v_faultCode := 13;
    ELSIF LocateBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30)) THEN
        v_faulted := TRUE;
        v_faultCode := 14;
    ELSIF LocateDone AND ((v_state <> 25) AND (v_state <> 30)) THEN
        v_faulted := TRUE;
        v_faultCode := 15;
    ELSIF v_state = 25 AND NOT LocateBusy AND NOT LocateDone THEN
        v_faulted := TRUE;
        v_faultCode := 16;
    ELSIF ((v_state = 25) OR (v_state = 30)) AND LocateDone AND (LocateRecipe <> 45 OR NOT LocateCoverageComplete) THEN
        v_faulted := TRUE;
        v_faultCode := 17;
    ELSIF WeldBusy AND ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 55) AND (v_state <> 60)) THEN
        v_faulted := TRUE;
        v_faultCode := 18;
    ELSIF WeldDone AND ((v_state <> 45) AND (v_state <> 50) AND (v_state <> 55) AND (v_state <> 60)) THEN
        v_faulted := TRUE;
        v_faultCode := 19;
    ELSIF v_state = 45 AND NOT WeldBusy AND NOT WeldDone THEN
        v_faulted := TRUE;
        v_faultCode := 20;
    ELSIF ((v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND WeldDone AND (WeldRecipe <> 46 OR NOT RecordComplete OR NOT SeamCoverageComplete) THEN
        v_faulted := TRUE;
        v_faultCode := 21;
    ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (GasFlowLMin >= 10.0 AND GasFlowLMin <= 20.0) THEN
        v_faulted := TRUE;
        v_faultCode := 22;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35)) AND (NOT HeadHome OR NOT AxesStopped) THEN
        v_faulted := TRUE;
        v_faultCode := 23;
    ELSIF ((v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND NOT (NOT LaserEmitting AND ShutterClosed) THEN
        v_faulted := TRUE;
        v_faultCode := 24;
    ELSIF v_state = 75 AND NOT (NOT LaserEmitting AND ShutterClosed AND HeadHome AND AxesStopped AND LocateReady AND NOT LocateBusy AND NOT LocateDone AND WeldReady AND NOT WeldBusy AND NOT WeldDone AND GasFlowLMin <= 0.5 AND PartTempC <= 45.0 AND HandlingPermission) THEN
        v_faulted := TRUE;
        v_faultCode := 25;
    ELSIF (GapMaxMm < 0.0) OR (GapMaxMm > 5.0) OR (OffsetAbsMm < 0.0) OR (OffsetAbsMm > 10.0) OR (GasFlowLMin < 0.0) OR (GasFlowLMin > 50.0) THEN
        v_faulted := TRUE;
        v_faultCode := 26;
    ELSIF (LineEnergyMinJMm < 0.0) OR (LineEnergyMinJMm > LineEnergyMaxJMm) OR (LineEnergyMaxJMm > 1000.0) OR (PeakPowerW < 0.0) OR (PeakPowerW > 10000.0) OR (PartTempC < -20.0) OR (PartTempC > 1000.0) THEN
        v_faulted := TRUE;
        v_faultCode := 27;
    END_IF;

    IF v_faulted THEN
        v_error := v_faultCode;
        v_state := 999;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND PartLocated AND JointRecipeQualified AND PathQualified AND GasRecipeQualified AND ClampOpen AND NOT ClampClosed AND NOT LaserEmitting AND ShutterClosed AND HeadHome AND AxesStopped AND LocateReady AND NOT LocateBusy AND NOT LocateDone AND WeldReady AND NOT WeldBusy AND NOT WeldDone AND GasFlowLMin <= 0.5 AND PartTempC <= 45.0 AND HandlingPermission THEN
                    v_state := 10;
                    v_transitioned := TRUE;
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
                END_IF;
            10:
                IF ClampClosed THEN
                    v_state := 20;
                    v_transitioned := TRUE;
                    v_Retained := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 110;
                    v_transitioned := TRUE;
                END_IF;
            20:
                IF LocateBusy THEN
                    v_state := 25;
                    v_transitioned := TRUE;
                    v_LocateStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 120;
                    v_transitioned := TRUE;
                END_IF;
            25:
                IF LocateDone AND NOT LocateBusy AND GapMaxMm <= 0.15 AND OffsetAbsMm <= 0.3 THEN
                    v_state := 30;
                    v_transitioned := TRUE;
                    v_LocateSeen := TRUE;
                    v_LocateQualified := TRUE;
                ELSIF LocateDone AND NOT LocateBusy THEN
                    v_state := 30;
                    v_transitioned := TRUE;
                    v_LocateSeen := TRUE;
                    v_RejectLatched := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 125;
                    v_transitioned := TRUE;
                END_IF;
            30:
                IF LocateReady AND NOT LocateBusy AND NOT LocateDone AND v_RejectLatched THEN
                    v_state := 70;
                    v_transitioned := TRUE;
                ELSIF LocateReady AND NOT LocateBusy AND NOT LocateDone AND v_LocateQualified AND NOT v_RejectLatched THEN
                    v_state := 32;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 130;
                    v_transitioned := TRUE;
                END_IF;
            32:
                IF GasFlowLMin >= 10.0 AND GasFlowLMin <= 20.0 THEN
                    v_state := 35;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 132;
                    v_transitioned := TRUE;
                END_IF;
            35:
                IF v_elapsedMs >= 500 THEN
                    v_state := 40;
                    v_transitioned := TRUE;
                    v_PreflowVerified := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 135;
                    v_transitioned := TRUE;
                END_IF;
            40:
                IF WeldBusy THEN
                    v_state := 45;
                    v_transitioned := TRUE;
                    v_WeldStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 140;
                    v_transitioned := TRUE;
                END_IF;
            45:
                IF WeldDone AND NOT WeldBusy AND MonitorAccepted AND TrackingAccepted AND LineEnergyMinJMm >= 30.0 AND LineEnergyMaxJMm <= 45.0 AND PeakPowerW <= 1300.0 THEN
                    v_state := 50;
                    v_transitioned := TRUE;
                    v_WeldSeen := TRUE;
                    v_WeldQualified := TRUE;
                ELSIF WeldDone AND NOT WeldBusy THEN
                    v_state := 50;
                    v_transitioned := TRUE;
                    v_WeldSeen := TRUE;
                    v_RejectLatched := TRUE;
                ELSIF v_elapsedMs >= 30000 THEN
                    v_state := 999;
                    v_error := 145;
                    v_transitioned := TRUE;
                END_IF;
            50:
                IF NOT LaserEmitting AND ShutterClosed THEN
                    v_state := 55;
                    v_transitioned := TRUE;
                    v_EmissionOff := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 150;
                    v_transitioned := TRUE;
                END_IF;
            55:
                IF v_elapsedMs >= 500 THEN
                    v_state := 60;
                    v_transitioned := TRUE;
                    v_PostflowVerified := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 155;
                    v_transitioned := TRUE;
                END_IF;
            60:
                IF WeldReady AND NOT WeldBusy AND NOT WeldDone THEN
                    v_state := 65;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 160;
                    v_transitioned := TRUE;
                END_IF;
            65:
                IF HeadHome AND AxesStopped AND GasFlowLMin <= 0.5 THEN
                    v_state := 70;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 165;
                    v_transitioned := TRUE;
                END_IF;
            70:
                IF NOT LaserEmitting AND ShutterClosed AND HeadHome AND AxesStopped AND LocateReady AND NOT LocateBusy AND NOT LocateDone AND WeldReady AND NOT WeldBusy AND NOT WeldDone AND GasFlowLMin <= 0.5 AND PartTempC <= 45.0 AND HandlingPermission THEN
                    v_state := 75;
                    v_transitioned := TRUE;
                    v_ReleaseVerified := TRUE;
                ELSIF v_elapsedMs >= 30000 THEN
                    v_state := 999;
                    v_error := 170;
                    v_transitioned := TRUE;
                END_IF;
            75:
                IF ClampOpen AND v_RejectLatched THEN
                    v_state := 91;
                    v_transitioned := TRUE;
                    v_Retained := FALSE;
                ELSIF ClampOpen AND v_WeldQualified AND NOT v_RejectLatched THEN
                    v_state := 90;
                    v_transitioned := TRUE;
                    v_Retained := FALSE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 175;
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
Busy := ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999));
CycleDone := ((v_state = 90) OR (v_state = 91));
Fault := (v_state = 999);
FaultCode := v_error;
GoodCount := v_goodCount;
RejectCount := v_rejectCount;
ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) OR ((v_state = 999) AND v_Retained AND NOT ClampOpen);
ClampOpenCmd := (v_state = 75) AND NOT LaserEmitting AND ShutterClosed AND HeadHome AND AxesStopped AND LocateReady AND NOT LocateBusy AND NOT LocateDone AND WeldReady AND NOT WeldBusy AND NOT WeldDone AND GasFlowLMin <= 0.5 AND PartTempC <= 45.0 AND HandlingPermission;
LocateExecute := (v_state = 20) AND ClampClosed AND NOT LaserEmitting AND ShutterClosed AND HeadHome AND AxesStopped AND WorkpiecePresent AND PartLocated AND JointRecipeQualified AND PathQualified AND GasRecipeQualified;
LocateAck := (v_state = 30);
LocateAbort := (v_state = 999);
GasValveCmd := ((v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55));
WeldExecute := (v_state = 40) AND ClampClosed AND GasFlowLMin >= 10.0 AND GasFlowLMin <= 20.0 AND WorkpiecePresent AND PartLocated AND JointRecipeQualified AND PathQualified AND GasRecipeQualified AND LaserSafetyPermit;
WeldPermit := ((v_state = 40) OR (v_state = 45)) AND ClampClosed AND GasFlowLMin >= 10.0 AND GasFlowLMin <= 20.0 AND WorkpiecePresent AND PartLocated AND JointRecipeQualified AND PathQualified AND GasRecipeQualified AND LaserSafetyPermit AND CoolingWaterOK AND ExtractionOK;
WeldAck := (v_state = 60);
WeldAbort := (v_state = 999);
LaserInhibit := ((v_state <> 40) AND (v_state <> 45));
ProcessOK := (v_state = 90);
ProcessNOK := (v_state = 91);
Quarantine := (v_state = 91);
LocateRequest := 45;
WeldRequest := 46;

END_FUNCTION_BLOCK