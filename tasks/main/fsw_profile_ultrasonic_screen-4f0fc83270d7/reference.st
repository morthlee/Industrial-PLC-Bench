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
    JointPrepared : BOOL;
    MaterialQualified : BOOL;
    ToolQualified : BOOL;
    ProcedureQualified : BOOL;
    BackingSupported : BOOL;
    LateralFixtureQualified : BOOL;
    RunonTabQualified : BOOL;
    RunoffTabQualified : BOOL;
    PathQualified : BOOL;
    GuardLocked : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    ToolHome : BOOL;
    ToolAtStart : BOOL;
    ToolClear : BOOL;
    ToolInMaterial : BOOL;
    ShoulderContact : BOOL;
    AxisStopped : BOOL;
    SpindleStopped : BOOL;
    SpindleAtSpeed : BOOL;
    PathComplete : BOOL;
    OnRunoffTab : BOOL;
    ThermometryValid : BOOL;
    UnitReady : BOOL;
    UnitBusy : BOOL;
    UnitDone : BOOL;
    UnitAlarm : BOOL;
    RecordComplete : BOOL;
    SeamCoverageComplete : BOOL;
    DwellCoverageComplete : BOOL;
    RecordAccepted : BOOL;
    HandlingPermission : BOOL;
    SpindleRPM : REAL;
    AxialForceKN : REAL;
    ToolDepthMm : REAL;
    TravelMm : REAL;
    PartTempC : REAL;
    MinWeldForceKN : REAL;
    MaxWeldForceKN : REAL;
    MinWeldRPM : REAL;
    MaxWeldRPM : REAL;
    PeakRecordedTempC : REAL;
    ResultRecipe : DINT;
    DwellDurationMs : DINT;
    InspectReady : BOOL;
    InspectBusy : BOOL;
    InspectDone : BOOL;
    InspectAlarm : BOOL;
    InspectHeadsHome : BOOL;
    ScanDatumQualified : BOOL;
    ScanAccessQualified : BOOL;
    SurfacePrepared : BOOL;
    ProfileMethodQualified : BOOL;
    ProfileMasterValid : BOOL;
    OpticsClean : BOOL;
    InspectRecordComplete : BOOL;
    ProfileCoverageComplete : BOOL;
    UltrasonicMethodQualified : BOOL;
    ReferenceBlockValid : BOOL;
    CouplingQualified : BOOL;
    UltrasonicCoverageComplete : BOOL;
    UltrasonicAccepted : BOOL;
    InspectRecipe : DINT;
    InspectFeature : DINT;
    MaxSurfaceDepressionMm : REAL;
    MaxFlashHeightMm : REAL;
    ScanLengthMm : REAL;
    MinCouplingQuality : REAL;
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
    SpindlePermit : BOOL;
    PlungePermit : BOOL;
    DwellPermit : BOOL;
    TraversePermit : BOOL;
    WithdrawPermit : BOOL;
    SpindleStopRequest : BOOL;
    MotionAbort : BOOL;
    UnitExecute : BOOL;
    UnitAck : BOOL;
    UnitAbort : BOOL;
    CoolingRequest : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    UnloadPermit : BOOL;
    RequestedRecipe : DINT;
    InspectExecute : BOOL;
    InspectAck : BOOL;
    InspectAbort : BOOL;
    InspectRequestedRecipe : DINT;
    InspectRequestedFeature : DINT;
END_VAR
VAR
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_error : DINT;
    v_resetGuard : BOOL;
    v_faultFound : BOOL;
    v_faultCode : DINT;
    v_transitioned : BOOL;
    v_newState : DINT;
    v_Retained : BOOL;
    v_Positioned : BOOL;
    v_CycleStarted : BOOL;
    v_SpeedSeen : BOOL;
    v_Plunged : BOOL;
    v_Dwelled : BOOL;
    v_Traversed : BOOL;
    v_Withdrawn : BOOL;
    v_StoppedVerified : BOOL;
    v_RecordSeen : BOOL;
    v_ProcessGood : BOOL;
    v_RejectLatched : BOOL;
    v_RecordCleared : BOOL;
    v_Cooled : BOOL;
    v_ProfileStarted : BOOL;
    v_ProfileSeen : BOOL;
    v_ProfileGood : BOOL;
    v_ProfileCleared : BOOL;
    v_ProfileReturned : BOOL;
    v_UltrasonicStarted : BOOL;
    v_UltrasonicSeen : BOOL;
    v_UltrasonicGood : BOOL;
    v_UltrasonicCleared : BOOL;
    v_UltrasonicReturned : BOOL;
    fb_edge : User_RisingEdge;
    v_inspectFeatureExpected : DINT;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;
    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_resetGuard := SafetyOK AND DriveReady AND NOT DriveAlarm AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND ToolHome AND ToolClear AND NOT ToolInMaterial AND NOT ShoulderContact AND (AxialForceKN <= 0.1) AND AxisStopped AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND ThermometryValid AND (PartTempC <= 40.0) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome AND NOT InspectAlarm;
    v_resetGuard := v_resetGuard AND (SpindleRPM = SpindleRPM) AND (SpindleRPM <= 3.4028234663852886E38) AND (SpindleRPM >= -3.4028234663852886E38);
    v_resetGuard := v_resetGuard AND (AxialForceKN = AxialForceKN) AND (AxialForceKN <= 3.4028234663852886E38) AND (AxialForceKN >= -3.4028234663852886E38);
    v_resetGuard := v_resetGuard AND (ToolDepthMm = ToolDepthMm) AND (ToolDepthMm <= 3.4028234663852886E38) AND (ToolDepthMm >= -3.4028234663852886E38);
    v_resetGuard := v_resetGuard AND (TravelMm = TravelMm) AND (TravelMm <= 3.4028234663852886E38) AND (TravelMm >= -3.4028234663852886E38);
    v_resetGuard := v_resetGuard AND (PartTempC = PartTempC) AND (PartTempC <= 3.4028234663852886E38) AND (PartTempC >= -3.4028234663852886E38);
    v_resetGuard := v_resetGuard AND (MinWeldForceKN = MinWeldForceKN) AND (MinWeldForceKN <= 3.4028234663852886E38) AND (MinWeldForceKN >= -3.4028234663852886E38);
    v_resetGuard := v_resetGuard AND (MaxWeldForceKN = MaxWeldForceKN) AND (MaxWeldForceKN <= 3.4028234663852886E38) AND (MaxWeldForceKN >= -3.4028234663852886E38);
    v_resetGuard := v_resetGuard AND (MinWeldRPM = MinWeldRPM) AND (MinWeldRPM <= 3.4028234663852886E38) AND (MinWeldRPM >= -3.4028234663852886E38);
    v_resetGuard := v_resetGuard AND (MaxWeldRPM = MaxWeldRPM) AND (MaxWeldRPM <= 3.4028234663852886E38) AND (MaxWeldRPM >= -3.4028234663852886E38);
    v_resetGuard := v_resetGuard AND (PeakRecordedTempC = PeakRecordedTempC) AND (PeakRecordedTempC <= 3.4028234663852886E38) AND (PeakRecordedTempC >= -3.4028234663852886E38);
    v_resetGuard := v_resetGuard AND (MaxSurfaceDepressionMm = MaxSurfaceDepressionMm) AND (MaxSurfaceDepressionMm <= 3.4028234663852886E38) AND (MaxSurfaceDepressionMm >= -3.4028234663852886E38);
    v_resetGuard := v_resetGuard AND (MaxFlashHeightMm = MaxFlashHeightMm) AND (MaxFlashHeightMm <= 3.4028234663852886E38) AND (MaxFlashHeightMm >= -3.4028234663852886E38);
    v_resetGuard := v_resetGuard AND (ScanLengthMm = ScanLengthMm) AND (ScanLengthMm <= 3.4028234663852886E38) AND (ScanLengthMm >= -3.4028234663852886E38);
    v_resetGuard := v_resetGuard AND (MinCouplingQuality = MinCouplingQuality) AND (MinCouplingQuality <= 3.4028234663852886E38) AND (MinCouplingQuality >= -3.4028234663852886E38);

    IF (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250) THEN
        v_inspectFeatureExpected := 2;
    ELSE
        v_inspectFeatureExpected := 1;
    END_IF;

    v_faultFound := FALSE;
    v_faultCode := 0;
    v_newState := v_state;
    v_transitioned := FALSE;

    IF v_state = 999 THEN
        IF ResetCmd AND v_resetGuard THEN
            v_Retained := FALSE;
            v_Positioned := FALSE;
            v_CycleStarted := FALSE;
            v_SpeedSeen := FALSE;
            v_Plunged := FALSE;
            v_Dwelled := FALSE;
            v_Traversed := FALSE;
            v_Withdrawn := FALSE;
            v_StoppedVerified := FALSE;
            v_RecordSeen := FALSE;
            v_ProcessGood := FALSE;
            v_RejectLatched := FALSE;
            v_RecordCleared := FALSE;
            v_Cooled := FALSE;
            v_ProfileStarted := FALSE;
            v_ProfileSeen := FALSE;
            v_ProfileGood := FALSE;
            v_ProfileCleared := FALSE;
            v_ProfileReturned := FALSE;
            v_UltrasonicStarted := FALSE;
            v_UltrasonicSeen := FALSE;
            v_UltrasonicGood := FALSE;
            v_UltrasonicCleared := FALSE;
            v_UltrasonicReturned := FALSE;
            v_error := 0;
            v_newState := 0;
            v_transitioned := TRUE;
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
        ELSIF NOT (SpindleRPM = SpindleRPM) OR (SpindleRPM > 3.4028234663852886E38) OR (SpindleRPM < -3.4028234663852886E38) THEN
            v_faultFound := TRUE;
            v_faultCode := 900;
        ELSIF NOT (AxialForceKN = AxialForceKN) OR (AxialForceKN > 3.4028234663852886E38) OR (AxialForceKN < -3.4028234663852886E38) THEN
            v_faultFound := TRUE;
            v_faultCode := 901;
        ELSIF NOT (ToolDepthMm = ToolDepthMm) OR (ToolDepthMm > 3.4028234663852886E38) OR (ToolDepthMm < -3.4028234663852886E38) THEN
            v_faultFound := TRUE;
            v_faultCode := 902;
        ELSIF NOT (TravelMm = TravelMm) OR (TravelMm > 3.4028234663852886E38) OR (TravelMm < -3.4028234663852886E38) THEN
            v_faultFound := TRUE;
            v_faultCode := 903;
        ELSIF NOT (PartTempC = PartTempC) OR (PartTempC > 3.4028234663852886E38) OR (PartTempC < -3.4028234663852886E38) THEN
            v_faultFound := TRUE;
            v_faultCode := 904;
        ELSIF NOT (MinWeldForceKN = MinWeldForceKN) OR (MinWeldForceKN > 3.4028234663852886E38) OR (MinWeldForceKN < -3.4028234663852886E38) THEN
            v_faultFound := TRUE;
            v_faultCode := 905;
        ELSIF NOT (MaxWeldForceKN = MaxWeldForceKN) OR (MaxWeldForceKN > 3.4028234663852886E38) OR (MaxWeldForceKN < -3.4028234663852886E38) THEN
            v_faultFound := TRUE;
            v_faultCode := 906;
        ELSIF NOT (MinWeldRPM = MinWeldRPM) OR (MinWeldRPM > 3.4028234663852886E38) OR (MinWeldRPM < -3.4028234663852886E38) THEN
            v_faultFound := TRUE;
            v_faultCode := 907;
        ELSIF NOT (MaxWeldRPM = MaxWeldRPM) OR (MaxWeldRPM > 3.4028234663852886E38) OR (MaxWeldRPM < -3.4028234663852886E38) THEN
            v_faultFound := TRUE;
            v_faultCode := 908;
        ELSIF NOT (PeakRecordedTempC = PeakRecordedTempC) OR (PeakRecordedTempC > 3.4028234663852886E38) OR (PeakRecordedTempC < -3.4028234663852886E38) THEN
            v_faultFound := TRUE;
            v_faultCode := 909;
        ELSIF NOT (MaxSurfaceDepressionMm = MaxSurfaceDepressionMm) OR (MaxSurfaceDepressionMm > 3.4028234663852886E38) OR (MaxSurfaceDepressionMm < -3.4028234663852886E38) THEN
            v_faultFound := TRUE;
            v_faultCode := 910;
        ELSIF NOT (MaxFlashHeightMm = MaxFlashHeightMm) OR (MaxFlashHeightMm > 3.4028234663852886E38) OR (MaxFlashHeightMm < -3.4028234663852886E38) THEN
            v_faultFound := TRUE;
            v_faultCode := 911;
        ELSIF NOT (ScanLengthMm = ScanLengthMm) OR (ScanLengthMm > 3.4028234663852886E38) OR (ScanLengthMm < -3.4028234663852886E38) THEN
            v_faultFound := TRUE;
            v_faultCode := 912;
        ELSIF NOT (MinCouplingQuality = MinCouplingQuality) OR (MinCouplingQuality > 3.4028234663852886E38) OR (MinCouplingQuality < -3.4028234663852886E38) THEN
            v_faultFound := TRUE;
            v_faultCode := 913;
        ELSIF (NOT DriveReady) OR DriveAlarm OR UnitAlarm THEN
            v_faultFound := TRUE;
            v_faultCode := 5;
        ELSIF (ClampOpen AND ClampClosed) OR (ToolClear AND (ToolInMaterial OR ShoulderContact)) OR (ToolHome AND NOT ToolClear) OR (SpindleStopped AND SpindleAtSpeed) OR (UnitBusy AND UnitDone) THEN
            v_faultFound := TRUE;
            v_faultCode := 6;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND (NOT WorkpiecePresent OR NOT (JointPrepared AND MaterialQualified AND ToolQualified AND ProcedureQualified AND BackingSupported AND LateralFixtureQualified AND RunonTabQualified AND RunoffTabQualified AND PathQualified AND GuardLocked)) THEN
            v_faultFound := TRUE;
            v_faultCode := 7;
        ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
            v_faultFound := TRUE;
            v_faultCode := 8;
        ELSIF ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45)) AND NOT (SpindleAtSpeed AND NOT SpindleStopped AND (SpindleRPM >= 1000.0) AND (SpindleRPM <= 1200.0)) THEN
            v_faultFound := TRUE;
            v_faultCode := 9;
        ELSIF ((v_state = 35) OR (v_state = 40)) AND NOT (ToolInMaterial AND NOT ToolClear AND ShoulderContact AND (ToolDepthMm >= 2.8) AND (ToolDepthMm <= 2.9) AND (AxialForceKN >= 3.0) AND (AxialForceKN <= 4.0)) THEN
            v_faultFound := TRUE;
            v_faultCode := 10;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35)) AND NOT ToolAtStart THEN
            v_faultFound := TRUE;
            v_faultCode := 11;
        ELSIF (v_state = 45) AND (NOT OnRunoffTab OR NOT PathComplete) THEN
            v_faultFound := TRUE;
            v_faultCode := 12;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91)) AND NOT (SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0)) THEN
            v_faultFound := TRUE;
            v_faultCode := 13;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91)) AND NOT (ToolClear AND NOT ToolInMaterial AND NOT ShoulderContact AND (AxialForceKN <= 0.1)) THEN
            v_faultFound := TRUE;
            v_faultCode := 14;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 35) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91)) AND NOT AxisStopped THEN
            v_faultFound := TRUE;
            v_faultCode := 15;
        ELSIF UnitBusy AND NOT ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) THEN
            v_faultFound := TRUE;
            v_faultCode := 16;
        ELSIF UnitDone AND NOT ((v_state = 55) OR (v_state = 60)) THEN
            v_faultFound := TRUE;
            v_faultCode := 17;
        ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT UnitBusy AND NOT UnitDone THEN
            v_faultFound := TRUE;
            v_faultCode := 18;
        ELSIF UnitDone AND (NOT RecordComplete OR NOT SeamCoverageComplete OR NOT DwellCoverageComplete OR (ResultRecipe <> 83) OR (MinWeldForceKN > MaxWeldForceKN) OR (MinWeldRPM > MaxWeldRPM)) THEN
            v_faultFound := TRUE;
            v_faultCode := 19;
        ELSIF NOT ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
            v_faultFound := TRUE;
            v_faultCode := 20;
        ELSIF NOT ThermometryValid THEN
            v_faultFound := TRUE;
            v_faultCode := 21;
        ELSIF (SpindleRPM < 0.0) OR (SpindleRPM > 1500.0) OR (AxialForceKN < 0.0) OR (AxialForceKN > 5.0) OR (ToolDepthMm < 0.0) OR (ToolDepthMm > 3.5) OR (TravelMm < 0.0) OR (TravelMm > 65.0) OR (PartTempC < 0.0) OR (PartTempC > 600.0) OR (MinWeldForceKN < 0.0) OR (MinWeldForceKN > 5.0) OR (MaxWeldForceKN < 0.0) OR (MaxWeldForceKN > 5.0) OR (MinWeldRPM < 0.0) OR (MinWeldRPM > 1500.0) OR (MaxWeldRPM < 0.0) OR (MaxWeldRPM > 1500.0) OR (PeakRecordedTempC < 0.0) OR (PeakRecordedTempC > 600.0) OR (DwellDurationMs < 0) OR (DwellDurationMs > 10000) THEN
            v_faultFound := TRUE;
            v_faultCode := 22;
        ELSIF InspectAlarm THEN
            v_faultFound := TRUE;
            v_faultCode := 801;
        ELSIF InspectBusy AND InspectDone THEN
            v_faultFound := TRUE;
            v_faultCode := 802;
        ELSIF InspectDone AND NOT ((v_state = 205) OR (v_state = 210) OR (v_state = 235) OR (v_state = 240)) THEN
            v_faultFound := TRUE;
            v_faultCode := 803;
        ELSIF ((v_state = 205) OR (v_state = 235)) AND NOT InspectBusy AND NOT InspectDone THEN
            v_faultFound := TRUE;
            v_faultCode := 804;
        ELSIF InspectDone AND (NOT InspectRecordComplete OR (InspectRecipe <> 84) OR (InspectFeature <> v_inspectFeatureExpected)) THEN
            v_faultFound := TRUE;
            v_faultCode := 805;
        ELSIF InspectDone AND ((ScanLengthMm < 60.0) OR (ScanLengthMm > 60.5) OR (((v_state = 205) OR (v_state = 210)) AND NOT ProfileCoverageComplete) OR (((v_state = 235) OR (v_state = 240)) AND (NOT UltrasonicCoverageComplete OR (MinCouplingQuality < 0.8)))) THEN
            v_faultFound := TRUE;
            v_faultCode := 806;
        ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) AND (NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) OR NOT (GuardLocked AND ToolHome AND ToolClear AND NOT ToolInMaterial AND NOT ShoulderContact AND (AxialForceKN <= 0.1) AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND AxisStopped) OR NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) OR NOT (ScanDatumQualified AND ScanAccessQualified AND ProfileMethodQualified AND ProfileMasterValid AND OpticsClean) OR NOT (SurfacePrepared AND ThermometryValid AND (PartTempC <= 40.0))) THEN
            v_faultFound := TRUE;
            v_faultCode := 807;
        ELSIF NOT ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250) OR (v_state = 999)) AND NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome) THEN
            v_faultFound := TRUE;
            v_faultCode := 808;
        ELSIF (MaxSurfaceDepressionMm < 0.0) OR (MaxSurfaceDepressionMm > 3.0) OR (MaxFlashHeightMm < 0.0) OR (MaxFlashHeightMm > 3.0) OR (ScanLengthMm < 0.0) OR (ScanLengthMm > 100.0) OR (MinCouplingQuality < 0.0) OR (MinCouplingQuality > 1.0) THEN
            v_faultFound := TRUE;
            v_faultCode := 809;
        ELSIF ((v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) AND NOT (UltrasonicMethodQualified AND ReferenceBlockValid AND CouplingQualified) THEN
            v_faultFound := TRUE;
            v_faultCode := 810;
        END_IF;

        IF v_faultFound THEN
            v_error := v_faultCode;
            v_newState := 999;
            v_transitioned := TRUE;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND JointPrepared AND MaterialQualified AND ToolQualified AND ProcedureQualified AND BackingSupported AND LateralFixtureQualified AND RunonTabQualified AND RunoffTabQualified AND PathQualified AND GuardLocked AND ClampOpen AND NOT ClampClosed AND ToolHome AND ToolClear AND NOT ToolInMaterial AND NOT ShoulderContact AND (AxialForceKN <= 0.1) AND AxisStopped AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND ThermometryValid AND (PartTempC <= 40.0) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome AND ScanDatumQualified AND ScanAccessQualified AND ProfileMethodQualified AND ProfileMasterValid AND OpticsClean AND UltrasonicMethodQualified AND ReferenceBlockValid AND CouplingQualified THEN
                        v_Retained := FALSE;
                        v_Positioned := FALSE;
                        v_CycleStarted := FALSE;
                        v_SpeedSeen := FALSE;
                        v_Plunged := FALSE;
                        v_Dwelled := FALSE;
                        v_Traversed := FALSE;
                        v_Withdrawn := FALSE;
                        v_StoppedVerified := FALSE;
                        v_RecordSeen := FALSE;
                        v_ProcessGood := FALSE;
                        v_RejectLatched := FALSE;
                        v_RecordCleared := FALSE;
                        v_Cooled := FALSE;
                        v_ProfileStarted := FALSE;
                        v_ProfileSeen := FALSE;
                        v_ProfileGood := FALSE;
                        v_ProfileCleared := FALSE;
                        v_ProfileReturned := FALSE;
                        v_UltrasonicStarted := FALSE;
                        v_UltrasonicSeen := FALSE;
                        v_UltrasonicGood := FALSE;
                        v_UltrasonicCleared := FALSE;
                        v_UltrasonicReturned := FALSE;
                        v_newState := 10;
                        v_transitioned := TRUE;
                    END_IF;
                10:
                    IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                        v_Retained := TRUE;
                        v_newState := 15;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 110;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
                15:
                    IF ToolAtStart AND AxisStopped THEN
                        v_Positioned := TRUE;
                        v_newState := 20;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 115;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
                20:
                    IF UnitBusy THEN
                        v_CycleStarted := TRUE;
                        v_newState := 25;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 120;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
                25:
                    IF SpindleAtSpeed AND NOT SpindleStopped AND (SpindleRPM >= 1000.0) AND (SpindleRPM <= 1200.0) THEN
                        v_SpeedSeen := TRUE;
                        v_newState := 30;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 125;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
                30:
                    IF ToolInMaterial AND NOT ToolClear AND ShoulderContact AND (ToolDepthMm >= 2.8) AND (ToolDepthMm <= 2.9) AND (AxialForceKN >= 3.0) AND (AxialForceKN <= 4.0) AND AxisStopped THEN
                        v_Plunged := TRUE;
                        v_newState := 35;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 130;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
                35:
                    IF v_elapsedMs >= 1000 THEN
                        v_Dwelled := TRUE;
                        v_newState := 40;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 135;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
                40:
                    IF PathComplete AND OnRunoffTab AND (TravelMm >= 60.0) AND (TravelMm <= 60.5) AND AxisStopped THEN
                        v_Traversed := TRUE;
                        v_newState := 45;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 20000 THEN
                        v_error := 140;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
                45:
                    IF ToolHome AND ToolClear AND NOT ToolInMaterial AND NOT ShoulderContact AND (AxialForceKN <= 0.1) AND AxisStopped THEN
                        v_Withdrawn := TRUE;
                        v_newState := 50;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 145;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
                50:
                    IF SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND AxisStopped THEN
                        v_StoppedVerified := TRUE;
                        v_newState := 55;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 150;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
                55:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted AND (MinWeldForceKN >= 3.0) AND (MaxWeldForceKN <= 4.0) AND (MinWeldRPM >= 1000.0) AND (MaxWeldRPM <= 1200.0) AND (PeakRecordedTempC <= 520.0) AND (DwellDurationMs >= 1000) AND (DwellDurationMs <= 2000) THEN
                        v_RecordSeen := TRUE;
                        v_ProcessGood := TRUE;
                        v_newState := 60;
                        v_transitioned := TRUE;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_RecordSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_newState := 60;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 155;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
                60:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_RecordCleared := TRUE;
                        v_newState := 65;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 160;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
                65:
                    IF ThermometryValid AND (PartTempC <= 40.0) AND v_RejectLatched THEN
                        v_Cooled := TRUE;
                        v_newState := 70;
                        v_transitioned := TRUE;
                    ELSIF ThermometryValid AND (PartTempC <= 40.0) AND v_ProcessGood AND NOT v_RejectLatched THEN
                        v_Cooled := TRUE;
                        v_newState := 200;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 20000 THEN
                        v_error := 165;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
                70:
                    IF ClampOpen AND NOT ClampClosed AND v_RejectLatched THEN
                        v_Retained := FALSE;
                        v_newState := 91;
                        v_transitioned := TRUE;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_ProcessGood AND NOT v_RejectLatched AND v_ProfileGood AND v_UltrasonicGood THEN
                        v_Retained := FALSE;
                        v_newState := 90;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 170;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_newState := 0;
                        v_transitioned := TRUE;
                    END_IF;
                91:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_newState := 0;
                        v_transitioned := TRUE;
                    END_IF;
                200:
                    IF InspectBusy THEN
                        v_ProfileStarted := TRUE;
                        v_newState := 205;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 300;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
                205:
                    IF InspectDone AND NOT InspectBusy AND (MaxSurfaceDepressionMm <= 0.2) AND (MaxFlashHeightMm <= 0.3) THEN
                        v_ProfileSeen := TRUE;
                        v_ProfileGood := TRUE;
                        v_newState := 210;
                        v_transitioned := TRUE;
                    ELSIF InspectDone AND NOT InspectBusy THEN
                        v_ProfileSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_newState := 210;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 305;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
                210:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                        v_ProfileCleared := TRUE;
                        v_newState := 220;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 310;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
                220:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome AND v_RejectLatched THEN
                        v_ProfileReturned := TRUE;
                        v_newState := 70;
                        v_transitioned := TRUE;
                    ELSIF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome AND v_ProfileGood AND NOT v_RejectLatched THEN
                        v_ProfileReturned := TRUE;
                        v_newState := 230;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 320;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
                230:
                    IF InspectBusy THEN
                        v_UltrasonicStarted := TRUE;
                        v_newState := 235;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 330;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
                235:
                    IF InspectDone AND NOT InspectBusy AND UltrasonicAccepted THEN
                        v_UltrasonicSeen := TRUE;
                        v_UltrasonicGood := TRUE;
                        v_newState := 240;
                        v_transitioned := TRUE;
                    ELSIF InspectDone AND NOT InspectBusy THEN
                        v_UltrasonicSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_newState := 240;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 335;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
                240:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                        v_UltrasonicCleared := TRUE;
                        v_newState := 250;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 340;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
                250:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome THEN
                        v_UltrasonicReturned := TRUE;
                        v_newState := 70;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 350;
                        v_newState := 999;
                        v_transitioned := TRUE;
                    END_IF;
            END_CASE;
        END_IF;
    END_IF;

    IF v_transitioned THEN
        v_state := v_newState;
        v_elapsedMs := 0;
        IF v_state = 90 THEN
            v_goodCount := v_goodCount + 1;
        END_IF;
        IF v_state = 91 THEN
            v_rejectCount := v_rejectCount + 1;
        END_IF;
    END_IF;

    StateCode := v_state;
    Busy := NOT ((v_state = 0) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999));
    CycleDone := (v_state = 90) OR (v_state = 91);
    Fault := (v_state = 999);
    FaultCode := v_error;
    GoodCount := v_goodCount;
    RejectCount := v_rejectCount;
    ClampCloseCmd := (((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) OR ((v_state = 999) AND v_Retained AND NOT ClampOpen)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250));
    ClampOpenCmd := (v_state = 70) AND ToolHome AND ToolClear AND NOT ToolInMaterial AND NOT ShoulderContact AND (AxialForceKN <= 0.1) AND AxisStopped AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND ThermometryValid AND (PartTempC <= 40.0) AND HandlingPermission AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    ApproachCmd := (v_state = 15) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND JointPrepared AND MaterialQualified AND ToolQualified AND ProcedureQualified AND BackingSupported AND LateralFixtureQualified AND RunonTabQualified AND RunoffTabQualified AND PathQualified AND GuardLocked AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND ToolClear AND NOT ToolInMaterial AND NOT ShoulderContact AND (AxialForceKN <= 0.1) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    SpindlePermit := (((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45)) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND JointPrepared AND MaterialQualified AND ToolQualified AND ProcedureQualified AND BackingSupported AND LateralFixtureQualified AND RunonTabQualified AND RunoffTabQualified AND PathQualified AND GuardLocked) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    PlungePermit := (v_state = 30) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND JointPrepared AND MaterialQualified AND ToolQualified AND ProcedureQualified AND BackingSupported AND LateralFixtureQualified AND RunonTabQualified AND RunoffTabQualified AND PathQualified AND GuardLocked AND SpindleAtSpeed AND NOT SpindleStopped AND (SpindleRPM >= 1000.0) AND (SpindleRPM <= 1200.0) AND UnitBusy AND NOT UnitDone AND ToolAtStart AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    DwellPermit := (v_state = 35) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND JointPrepared AND MaterialQualified AND ToolQualified AND ProcedureQualified AND BackingSupported AND LateralFixtureQualified AND RunonTabQualified AND RunoffTabQualified AND PathQualified AND GuardLocked AND SpindleAtSpeed AND NOT SpindleStopped AND (SpindleRPM >= 1000.0) AND (SpindleRPM <= 1200.0) AND ToolInMaterial AND NOT ToolClear AND ShoulderContact AND (ToolDepthMm >= 2.8) AND (ToolDepthMm <= 2.9) AND (AxialForceKN >= 3.0) AND (AxialForceKN <= 4.0) AND AxisStopped AND UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    TraversePermit := (v_state = 40) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND JointPrepared AND MaterialQualified AND ToolQualified AND ProcedureQualified AND BackingSupported AND LateralFixtureQualified AND RunonTabQualified AND RunoffTabQualified AND PathQualified AND GuardLocked AND SpindleAtSpeed AND NOT SpindleStopped AND (SpindleRPM >= 1000.0) AND (SpindleRPM <= 1200.0) AND ToolInMaterial AND NOT ToolClear AND ShoulderContact AND (ToolDepthMm >= 2.8) AND (ToolDepthMm <= 2.9) AND (AxialForceKN >= 3.0) AND (AxialForceKN <= 4.0) AND UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    WithdrawPermit := (v_state = 45) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND JointPrepared AND MaterialQualified AND ToolQualified AND ProcedureQualified AND BackingSupported AND LateralFixtureQualified AND RunonTabQualified AND RunoffTabQualified AND PathQualified AND GuardLocked AND SpindleAtSpeed AND NOT SpindleStopped AND (SpindleRPM >= 1000.0) AND (SpindleRPM <= 1200.0) AND OnRunoffTab AND PathComplete AND UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    SpindleStopRequest := ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250));
    MotionAbort := (v_state = 999);
    UnitExecute := (v_state = 20) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND JointPrepared AND MaterialQualified AND ToolQualified AND ProcedureQualified AND BackingSupported AND LateralFixtureQualified AND RunonTabQualified AND RunoffTabQualified AND PathQualified AND GuardLocked AND ToolAtStart AND ToolClear AND NOT ToolInMaterial AND NOT ShoulderContact AND (AxialForceKN <= 0.1) AND AxisStopped AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    UnitAck := (v_state = 60);
    UnitAbort := (v_state = 999);
    RequestedRecipe := 83;
    CoolingRequest := ((v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250));
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := v_RejectLatched OR ((v_state = 999) AND v_CycleStarted);
    UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND ClampOpen AND NOT ClampClosed AND ToolHome AND ToolClear AND NOT ToolInMaterial AND NOT ShoulderContact AND (AxialForceKN <= 0.1) AND AxisStopped AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND ThermometryValid AND (PartTempC <= 40.0) AND HandlingPermission AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    InspectExecute := ((v_state = 200) OR (v_state = 230)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND GuardLocked AND ToolHome AND ToolClear AND NOT ToolInMaterial AND NOT ShoulderContact AND (AxialForceKN <= 0.1) AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND AxisStopped AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome AND ScanDatumQualified AND ScanAccessQualified AND ProfileMethodQualified AND ProfileMasterValid AND OpticsClean AND SurfacePrepared AND ThermometryValid AND (PartTempC <= 40.0) AND ((v_state <> 230) OR (UltrasonicMethodQualified AND ReferenceBlockValid AND CouplingQualified));
    InspectAck := (v_state = 210) OR (v_state = 240);
    InspectAbort := (v_state = 999);
    InspectRequestedRecipe := 84;
    IF (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250) THEN
        InspectRequestedFeature := 2;
    ELSE
        InspectRequestedFeature := 1;
    END_IF;
END_FUNCTION_BLOCK