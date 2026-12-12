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
    FerromagneticStock : BOOL;
    ContactClean : BOOL;
    PartLocated : BOOL;
    PoleCoverageQualified : BOOL;
    LoadPlanQualified : BOOL;
    FixtureQualified : BOOL;
    ControllerPowered : BOOL;
    ControllerAlarm : BOOL;
    MagReady : BOOL;
    MagBusy : BOOL;
    MagDone : BOOL;
    MagRecordAccepted : BOOL;
    Magnetized : BOOL;
    Released : BOOL;
    MillingEnable : BOOL;
    SwitchThermalReady : BOOL;
    ReleaseAuthorized : BOOL;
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
    MagResultOperation : DINT;
    CNCRecipe : DINT;
    StockThicknessMm : REAL;
    ChuckTempC : REAL;
    DepthMm : REAL;
    PeakLoadPct : REAL;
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
    PlaneCoverageComplete : BOOL;
    PocketCoverageComplete : BOOL;
    DatumPlaneValid : BOOL;
    TopFlatnessMm : REAL;
    PocketMinDepthMm : REAL;
    PocketMaxDepthMm : REAL;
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
    MagExecute : BOOL;
    DemagExecute : BOOL;
    MagAck : BOOL;
    CNCExecute : BOOL;
    CNCPermit : BOOL;
    CNCAck : BOOL;
    CNCAbort : BOOL;
    UnloadPermit : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    CNCRequest : DINT;
    InspectExecute : BOOL;
    InspectAck : BOOL;
    InspectAbort : BOOL;
    InspectRequest : DINT;
END_VAR
VAR
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_magStarted : BOOL;
    v_magRecordSeen : BOOL;
    v_holdingQualified : BOOL;
    v_cutStarted : BOOL;
    v_recordSeen : BOOL;
    v_cutQualified : BOOL;
    v_toolReturned : BOOL;
    v_demagStarted : BOOL;
    v_demagRecordSeen : BOOL;
    v_releaseVerified : BOOL;
    v_rejectLatched : BOOL;
    v_inspectStarted : BOOL;
    v_flatnessQualified : BOOL;
    v_pocketQualified : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;
    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND NOT ControllerAlarm AND NOT CNCAlarm AND ControllerPowered AND NOT WorkpiecePresent AND Released AND NOT Magnetized AND NOT MillingEnable AND MagReady AND NOT MagBusy AND NOT MagDone AND CNCReady AND NOT CNCBusy AND NOT CNCDone AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectAccessQualified AND ReleasedSupportQualified AND NOT InspectAlarm) AND (StockThicknessMm = StockThicknessMm AND StockThicknessMm <= 3.4028234663852886e38 AND StockThicknessMm >= -3.4028234663852886e38) AND (ChuckTempC = ChuckTempC AND ChuckTempC <= 3.4028234663852886e38 AND ChuckTempC >= -3.4028234663852886e38) AND (DepthMm = DepthMm AND DepthMm <= 3.4028234663852886e38 AND DepthMm >= -3.4028234663852886e38) AND (PeakLoadPct = PeakLoadPct AND PeakLoadPct <= 3.4028234663852886e38 AND PeakLoadPct >= -3.4028234663852886e38) AND (TopFlatnessMm = TopFlatnessMm AND TopFlatnessMm <= 3.4028234663852886e38 AND TopFlatnessMm >= -3.4028234663852886e38) AND (PocketMinDepthMm = PocketMinDepthMm AND PocketMinDepthMm <= 3.4028234663852886e38 AND PocketMinDepthMm >= -3.4028234663852886e38) AND (PocketMaxDepthMm = PocketMaxDepthMm AND PocketMaxDepthMm <= 3.4028234663852886e38 AND PocketMaxDepthMm >= -3.4028234663852886e38);
        IF ResetCmd AND v_resetGuard THEN
            v_magStarted := FALSE;
            v_magRecordSeen := FALSE;
            v_holdingQualified := FALSE;
            v_cutStarted := FALSE;
            v_recordSeen := FALSE;
            v_cutQualified := FALSE;
            v_toolReturned := FALSE;
            v_demagStarted := FALSE;
            v_demagRecordSeen := FALSE;
            v_releaseVerified := FALSE;
            v_rejectLatched := FALSE;
            v_inspectStarted := FALSE;
            v_flatnessQualified := FALSE;
            v_pocketQualified := FALSE;
            v_state := 0;
            v_error := 0;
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
        ELSIF NOT (StockThicknessMm = StockThicknessMm AND StockThicknessMm <= 3.4028234663852886e38 AND StockThicknessMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (ChuckTempC = ChuckTempC AND ChuckTempC <= 3.4028234663852886e38 AND ChuckTempC >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (DepthMm = DepthMm AND DepthMm <= 3.4028234663852886e38 AND DepthMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT (PeakLoadPct = PeakLoadPct AND PeakLoadPct <= 3.4028234663852886e38 AND PeakLoadPct >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 903;
        ELSIF NOT (TopFlatnessMm = TopFlatnessMm AND TopFlatnessMm <= 3.4028234663852886e38 AND TopFlatnessMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 904;
        ELSIF NOT (PocketMinDepthMm = PocketMinDepthMm AND PocketMinDepthMm <= 3.4028234663852886e38 AND PocketMinDepthMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 905;
        ELSIF NOT (PocketMaxDepthMm = PocketMaxDepthMm AND PocketMaxDepthMm <= 3.4028234663852886e38 AND PocketMaxDepthMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 906;
        ELSIF (NOT ControllerPowered) OR ControllerAlarm OR CNCAlarm THEN
            v_state := 999;
            v_error := 5;
        ELSIF (Magnetized AND Released) OR (MagBusy AND MagDone) OR (CNCBusy AND CNCDone) THEN
            v_state := 999;
            v_error := 6;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND NOT (WorkpiecePresent AND FerromagneticStock AND ContactClean AND PartLocated AND PoleCoverageQualified AND LoadPlanQualified AND FixtureQualified AND StockThicknessMm >= 20.0 AND StockThicknessMm <= 30.0) THEN
            v_state := 999;
            v_error := 7;
        ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT (Magnetized AND NOT Released AND MillingEnable) THEN
            v_state := 999;
            v_error := 8;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND NOT (ToolHome AND SpindleStopped AND NOT CuttingMotion) THEN
            v_state := 999;
            v_error := 9;
        ELSIF MagBusy AND NOT ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) THEN
            v_state := 999;
            v_error := 10;
        ELSIF MagDone AND NOT ((v_state = 20) OR (v_state = 25) OR (v_state = 65) OR (v_state = 70)) THEN
            v_state := 999;
            v_error := 11;
        ELSIF ((v_state = 20) OR (v_state = 65)) AND NOT MagBusy AND NOT MagDone THEN
            v_state := 999;
            v_error := 12;
        ELSIF ((v_state = 20) OR (v_state = 25)) AND MagDone AND ((MagResultOperation <> 1) OR NOT MagRecordAccepted) THEN
            v_state := 999;
            v_error := 13;
        ELSIF ((v_state = 65) OR (v_state = 70)) AND MagDone AND ((MagResultOperation <> 2) OR NOT MagRecordAccepted) THEN
            v_state := 999;
            v_error := 14;
        ELSIF NOT ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 999)) AND NOT (MagReady AND NOT MagBusy AND NOT MagDone) THEN
            v_state := 999;
            v_error := 15;
        ELSIF CNCBusy AND NOT ((v_state = 40) OR (v_state = 45) OR (v_state = 50)) THEN
            v_state := 999;
            v_error := 16;
        ELSIF CNCDone AND NOT ((v_state = 45) OR (v_state = 50)) THEN
            v_state := 999;
            v_error := 17;
        ELSIF (v_state = 45) AND NOT CNCBusy AND NOT CNCDone THEN
            v_state := 999;
            v_error := 18;
        ELSIF ((v_state = 45) OR (v_state = 50)) AND CNCDone AND ((CNCRecipe <> 37) OR NOT RecordComplete) THEN
            v_state := 999;
            v_error := 19;
        ELSIF NOT ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 999)) AND NOT (CNCReady AND NOT CNCBusy AND NOT CNCDone) THEN
            v_state := 999;
            v_error := 20;
        ELSIF ((v_state = 90) OR (v_state = 91)) AND NOT (Released AND NOT Magnetized AND NOT MillingEnable) THEN
            v_state := 999;
            v_error := 21;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 65) OR (v_state = 70)) AND NOT SwitchThermalReady THEN
            v_state := 999;
            v_error := 22;
        ELSIF ((v_state = 65) OR (v_state = 70)) AND NOT ReleaseAuthorized THEN
            v_state := 999;
            v_error := 23;
        ELSIF (StockThicknessMm < 0.0) OR (StockThicknessMm > 100.0) OR (ChuckTempC < -10.0) OR (ChuckTempC > 60.0) OR (DepthMm < 0.0) OR (DepthMm > 2.5) OR (PeakLoadPct < 0.0) OR (PeakLoadPct > 95.0) THEN
            v_state := 999;
            v_error := 24;
        ELSIF InspectAlarm THEN
            v_state := 999;
            v_error := 700;
        ELSIF InspectBusy AND InspectDone THEN
            v_state := 999;
            v_error := 701;
        ELSIF InspectBusy AND NOT ((v_state = 201) OR (v_state = 202) OR (v_state = 203)) THEN
            v_state := 999;
            v_error := 702;
        ELSIF InspectDone AND NOT ((v_state = 202) OR (v_state = 203)) THEN
            v_state := 999;
            v_error := 703;
        ELSIF (v_state = 202) AND NOT InspectBusy AND NOT InspectDone THEN
            v_state := 999;
            v_error := 704;
        ELSIF ((v_state = 202) OR (v_state = 203)) AND InspectDone AND ((InspectRecipe <> 40) OR NOT PlaneCoverageComplete OR NOT PocketCoverageComplete OR NOT DatumPlaneValid) THEN
            v_state := 999;
            v_error := 705;
        ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204)) AND (NOT (Released AND NOT Magnetized AND NOT MillingEnable AND MagReady AND NOT MagBusy AND NOT MagDone AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND CNCReady AND NOT CNCBusy AND NOT CNCDone) OR NOT WorkpiecePresent OR NOT PartLocated) THEN
            v_state := 999;
            v_error := 706;
        ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204)) AND NOT (InspectMethodQualified AND InspectAccessQualified AND ReleasedSupportQualified) THEN
            v_state := 999;
            v_error := 707;
        ELSIF ((v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND (NOT PartStable OR NOT ThermalReady OR NOT PartClean) THEN
            v_state := 999;
            v_error := 708;
        ELSIF NOT ((v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204) OR (v_state = 999)) AND NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome) THEN
            v_state := 999;
            v_error := 709;
        ELSIF (TopFlatnessMm < 0.0) OR (TopFlatnessMm > 2.0) OR (PocketMinDepthMm < 0.0) OR (PocketMaxDepthMm > 5.0) OR (PocketMinDepthMm > PocketMaxDepthMm) THEN
            v_state := 999;
            v_error := 710;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND FerromagneticStock AND ContactClean AND PartLocated AND PoleCoverageQualified AND LoadPlanQualified AND FixtureQualified AND StockThicknessMm >= 20.0 AND StockThicknessMm <= 30.0 AND ControllerPowered AND SwitchThermalReady AND ChuckTempC <= 40.0 AND Released AND NOT Magnetized AND NOT MillingEnable AND MagReady AND NOT MagBusy AND NOT MagDone AND CNCReady AND NOT CNCBusy AND NOT CNCDone AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectAccessQualified AND ReleasedSupportQualified THEN
                        v_state := 10;
                        v_magStarted := FALSE;
                        v_magRecordSeen := FALSE;
                        v_holdingQualified := FALSE;
                        v_cutStarted := FALSE;
                        v_recordSeen := FALSE;
                        v_cutQualified := FALSE;
                        v_toolReturned := FALSE;
                        v_demagStarted := FALSE;
                        v_demagRecordSeen := FALSE;
                        v_releaseVerified := FALSE;
                        v_rejectLatched := FALSE;
                        v_inspectStarted := FALSE;
                        v_flatnessQualified := FALSE;
                        v_pocketQualified := FALSE;
                    END_IF;
                10:
                    IF MagBusy THEN
                        v_state := 20;
                        v_magStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF MagDone AND NOT MagBusy THEN
                        v_state := 25;
                        v_magRecordSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                25:
                    IF MagReady AND NOT MagBusy AND NOT MagDone THEN
                        v_state := 30;
                        v_holdingQualified := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 125;
                    END_IF;
                30:
                    IF v_elapsedMs >= 200 THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF CNCBusy THEN
                        v_state := 45;
                        v_cutStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                45:
                    IF CNCDone AND NOT CNCBusy AND PathComplete AND ProcessAccepted AND DepthMm >= 1.95 AND DepthMm <= 2.05 AND PeakLoadPct <= 70.0 THEN
                        v_state := 50;
                        v_recordSeen := TRUE;
                        v_cutQualified := TRUE;
                    ELSIF CNCDone AND NOT CNCBusy THEN
                        v_state := 50;
                        v_recordSeen := TRUE;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 145;
                    END_IF;
                50:
                    IF CNCReady AND NOT CNCBusy AND NOT CNCDone THEN
                        v_state := 55;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                55:
                    IF ToolHome AND SpindleStopped AND NOT CuttingMotion THEN
                        v_state := 60;
                        v_toolReturned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 155;
                    END_IF;
                60:
                    IF MagBusy THEN
                        v_state := 65;
                        v_demagStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                65:
                    IF MagDone AND NOT MagBusy THEN
                        v_state := 70;
                        v_demagRecordSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 165;
                    END_IF;
                70:
                    IF MagReady AND NOT MagBusy AND NOT MagDone THEN
                        v_state := 75;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                75:
                    IF Released AND NOT Magnetized AND NOT MillingEnable AND v_rejectLatched THEN
                        v_state := 91;
                        v_releaseVerified := TRUE;
                    ELSIF Released AND NOT Magnetized AND NOT MillingEnable AND v_cutQualified AND NOT v_rejectLatched THEN
                        v_state := 200;
                        v_releaseVerified := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 175;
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
                    IF v_elapsedMs >= 300 AND WorkpiecePresent AND PartLocated AND PartStable AND ThermalReady AND PartClean AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome THEN
                        v_state := 201;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 300;
                    END_IF;
                201:
                    IF InspectBusy THEN
                        v_state := 202;
                        v_inspectStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 301;
                    END_IF;
                202:
                    IF InspectDone AND NOT InspectBusy AND TopFlatnessMm <= 0.05 AND PocketMinDepthMm >= 1.95 AND PocketMaxDepthMm <= 2.05 THEN
                        v_state := 203;
                        v_flatnessQualified := TRUE;
                        v_pocketQualified := TRUE;
                    ELSIF InspectDone AND NOT InspectBusy THEN
                        v_state := 203;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 302;
                    END_IF;
                203:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                        v_state := 204;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 303;
                    END_IF;
                204:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND v_rejectLatched THEN
                        v_state := 91;
                    ELSIF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND v_flatnessQualified AND NOT v_rejectLatched THEN
                        v_state := 90;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 304;
                    END_IF;
            END_CASE;
        END_IF;
    END_IF;

    IF v_state <> v_oldState THEN
        v_elapsedMs := 0;
        IF v_state = 90 THEN
            v_goodCount := v_goodCount + 1;
        ELSIF v_state = 91 THEN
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
    MagExecute := (v_state = 10) AND WorkpiecePresent AND FerromagneticStock AND ContactClean AND PartLocated AND PoleCoverageQualified AND LoadPlanQualified AND FixtureQualified AND StockThicknessMm >= 20.0 AND StockThicknessMm <= 30.0 AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND CNCReady AND NOT CNCBusy AND NOT CNCDone AND ControllerPowered AND SwitchThermalReady AND ChuckTempC <= 40.0;
    DemagExecute := (v_state = 60) AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND CNCReady AND NOT CNCBusy AND NOT CNCDone AND Magnetized AND NOT Released AND MillingEnable AND ReleaseAuthorized AND ControllerPowered AND SwitchThermalReady AND ChuckTempC <= 40.0;
    MagAck := ((v_state = 25) OR (v_state = 70));
    CNCExecute := (v_state = 40) AND WorkpiecePresent AND FerromagneticStock AND ContactClean AND PartLocated AND PoleCoverageQualified AND LoadPlanQualified AND FixtureQualified AND StockThicknessMm >= 20.0 AND StockThicknessMm <= 30.0 AND Magnetized AND NOT Released AND MillingEnable AND MagReady AND NOT MagBusy AND NOT MagDone AND ToolHome AND SpindleStopped AND NOT CuttingMotion;
    CNCPermit := ((v_state = 40) OR (v_state = 45)) AND WorkpiecePresent AND FerromagneticStock AND ContactClean AND PartLocated AND PoleCoverageQualified AND LoadPlanQualified AND FixtureQualified AND StockThicknessMm >= 20.0 AND StockThicknessMm <= 30.0 AND Magnetized AND NOT Released AND MillingEnable AND MagReady AND NOT MagBusy AND NOT MagDone AND ControllerPowered AND ChuckTempC <= 60.0;
    CNCAck := (v_state = 50);
    CNCAbort := (v_state = 999);
    UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND v_releaseVerified AND Released AND NOT Magnetized AND NOT MillingEnable AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND CNCReady AND NOT CNCBusy AND NOT CNCDone AND MagReady AND NOT MagBusy AND NOT MagDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := v_rejectLatched OR ((v_state = 999) AND v_cutStarted);
    CNCRequest := 37;
    InspectExecute := (v_state = 201) AND Released AND NOT Magnetized AND NOT MillingEnable AND MagReady AND NOT MagBusy AND NOT MagDone AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND CNCReady AND NOT CNCBusy AND NOT CNCDone AND WorkpiecePresent AND PartLocated AND PartStable AND ThermalReady AND PartClean AND InspectMethodQualified AND InspectAccessQualified AND ReleasedSupportQualified AND InspectHeadHome;
    InspectAck := (v_state = 203);
    InspectAbort := (v_state = 999);
    InspectRequest := 40;
END_FUNCTION_BLOCK