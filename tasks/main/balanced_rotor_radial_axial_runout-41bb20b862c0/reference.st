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
    RotorSeated : BOOL;
    AdapterQualified : BOOL;
    DrawingQualified : BOOL;
    MethodQualified : BOOL;
    CalibrationValid : BOOL;
    GuardLocked : BOOL;
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    UnitReady : BOOL;
    UnitBusy : BOOL;
    UnitDone : BOOL;
    UnitAlarm : BOOL;
    RotorStopped : BOOL;
    RotorLocked : BOOL;
    IndexInPosition : BOOL;
    ToolHome : BOOL;
    DrillStopped : BOOL;
    ExtractionOK : BOOL;
    RecordComplete : BOOL;
    SpeedWindowValid : BOOL;
    MeasurementStable : BOOL;
    PlanAvailable : BOOL;
    PlanBoundToCurrentRotor : BOOL;
    DrillComplete : BOOL;
    DepthWithinPlan : BOOL;
    HandlingPermission : BOOL;
    ResultStep : DINT;
    ResultRecipe : DINT;
    ResidualGmm : REAL;
    PlanAngleDeg : REAL;
    PlanDepthMm : REAL;
    ActualDepthMm : REAL;
    GeoReady : BOOL;
    GeoBusy : BOOL;
    GeoDone : BOOL;
    GeoAlarm : BOOL;
    GeoHeadHome : BOOL;
    GeoMethodQualified : BOOL;
    GeoCalibrationValid : BOOL;
    DatumQualified : BOOL;
    GeoCoverageComplete : BOOL;
    GeoSpeedValid : BOOL;
    GeoRecordComplete : BOOL;
    GeoRecipe : DINT;
    GeoFeature : DINT;
    RunoutMm : REAL;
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
    UnitExecute : BOOL;
    UnitAck : BOOL;
    UnitAbort : BOOL;
    UnlockRotorCmd : BOOL;
    RotationInhibit : BOOL;
    DrillingInhibit : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    UnloadPermit : BOOL;
    RequestedStep : DINT;
    RequestedRecipe : DINT;
    GeoExecute : BOOL;
    GeoAck : BOOL;
    GeoAbort : BOOL;
    GeoRequest : DINT;
    GeoRequestedRecipe : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    v_resetGuard : BOOL := FALSE;
    v_faultFound : BOOL := FALSE;
    v_faultCode : DINT := 0;
    v_transitioned : BOOL := FALSE;
    v_Retained : BOOL := FALSE;
    v_InitialStarted : BOOL := FALSE;
    v_InitialSeen : BOOL := FALSE;
    v_InitialCleared : BOOL := FALSE;
    v_InitialGood : BOOL := FALSE;
    v_PlanAuthorized : BOOL := FALSE;
    v_IndexStarted : BOOL := FALSE;
    v_IndexSeen : BOOL := FALSE;
    v_IndexCleared : BOOL := FALSE;
    v_DrillStarted : BOOL := FALSE;
    v_DrillSeen : BOOL := FALSE;
    v_DrillCleared : BOOL := FALSE;
    v_CheckStarted : BOOL := FALSE;
    v_CheckSeen : BOOL := FALSE;
    v_CheckCleared : BOOL := FALSE;
    v_ReleaseVerified : BOOL := FALSE;
    v_Qualified : BOOL := FALSE;
    v_RejectLatched : BOOL := FALSE;
    v_RadialStarted : BOOL := FALSE;
    v_RadialSeen : BOOL := FALSE;
    v_RadialGood : BOOL := FALSE;
    v_RadialCleared : BOOL := FALSE;
    v_AxialStarted : BOOL := FALSE;
    v_AxialSeen : BOOL := FALSE;
    v_AxialGood : BOOL := FALSE;
    v_AxialCleared : BOOL := FALSE;
    v_GeometryComplete : BOOL := FALSE;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND RotorStopped AND NOT RotorLocked AND ToolHome AND DrillStopped AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome AND NOT GeoAlarm) AND (ResidualGmm = ResidualGmm AND ResidualGmm <= 3.4028234663852886e38 AND ResidualGmm >= -3.4028234663852886e38) AND (PlanAngleDeg = PlanAngleDeg AND PlanAngleDeg <= 3.4028234663852886e38 AND PlanAngleDeg >= -3.4028234663852886e38) AND (PlanDepthMm = PlanDepthMm AND PlanDepthMm <= 3.4028234663852886e38 AND PlanDepthMm >= -3.4028234663852886e38) AND (ActualDepthMm = ActualDepthMm AND ActualDepthMm <= 3.4028234663852886e38 AND ActualDepthMm >= -3.4028234663852886e38) AND (RunoutMm = RunoutMm AND RunoutMm <= 3.4028234663852886e38 AND RunoutMm >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_Retained := FALSE;
        v_InitialStarted := FALSE;
        v_InitialSeen := FALSE;
        v_InitialCleared := FALSE;
        v_InitialGood := FALSE;
        v_PlanAuthorized := FALSE;
        v_IndexStarted := FALSE;
        v_IndexSeen := FALSE;
        v_IndexCleared := FALSE;
        v_DrillStarted := FALSE;
        v_DrillSeen := FALSE;
        v_DrillCleared := FALSE;
        v_CheckStarted := FALSE;
        v_CheckSeen := FALSE;
        v_CheckCleared := FALSE;
        v_ReleaseVerified := FALSE;
        v_Qualified := FALSE;
        v_RejectLatched := FALSE;
        v_RadialStarted := FALSE;
        v_RadialSeen := FALSE;
        v_RadialGood := FALSE;
        v_RadialCleared := FALSE;
        v_AxialStarted := FALSE;
        v_AxialSeen := FALSE;
        v_AxialGood := FALSE;
        v_AxialCleared := FALSE;
        v_GeometryComplete := FALSE;
        v_state := 0;
        v_error := 0;
    END_IF;
ELSE
    v_faultFound := FALSE;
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
    ELSIF NOT (ResidualGmm = ResidualGmm AND ResidualGmm <= 3.4028234663852886e38 AND ResidualGmm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 900;
    ELSIF NOT (PlanAngleDeg = PlanAngleDeg AND PlanAngleDeg <= 3.4028234663852886e38 AND PlanAngleDeg >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 901;
    ELSIF NOT (PlanDepthMm = PlanDepthMm AND PlanDepthMm <= 3.4028234663852886e38 AND PlanDepthMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 902;
    ELSIF NOT (ActualDepthMm = ActualDepthMm AND ActualDepthMm <= 3.4028234663852886e38 AND ActualDepthMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 903;
    ELSIF NOT (RunoutMm = RunoutMm AND RunoutMm <= 3.4028234663852886e38 AND RunoutMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 904;
    ELSIF UnitAlarm THEN
        v_faultFound := TRUE;
        v_faultCode := 5;
    ELSIF (ClampOpen AND ClampClosed) OR (UnitBusy AND UnitDone) THEN
        v_faultFound := TRUE;
        v_faultCode := 6;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 46) OR (v_state = 47) OR (v_state = 48) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 66) OR (v_state = 67) OR (v_state = 70) OR (v_state = 75)) AND (NOT WorkpiecePresent OR NOT (RotorSeated AND AdapterQualified AND DrawingQualified AND MethodQualified AND CalibrationValid AND GuardLocked)) THEN
        v_faultFound := TRUE;
        v_faultCode := 7;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 46) OR (v_state = 47) OR (v_state = 48) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 66) OR (v_state = 67) OR (v_state = 70)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
        v_faultFound := TRUE;
        v_faultCode := 8;
    ELSIF UnitBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 45) AND (v_state <> 46) AND (v_state <> 47) AND (v_state <> 50) AND (v_state <> 51) AND (v_state <> 52) AND (v_state <> 65) AND (v_state <> 66) AND (v_state <> 67)) THEN
        v_faultFound := TRUE;
        v_faultCode := 9;
    ELSIF UnitDone AND ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 46) AND (v_state <> 47) AND (v_state <> 51) AND (v_state <> 52) AND (v_state <> 66) AND (v_state <> 67)) THEN
        v_faultFound := TRUE;
        v_faultCode := 10;
    ELSIF ((v_state = 25) OR (v_state = 46) OR (v_state = 51) OR (v_state = 66)) AND NOT UnitBusy AND NOT UnitDone THEN
        v_faultFound := TRUE;
        v_faultCode := 11;
    ELSIF UnitDone AND ((v_state = 25) OR (v_state = 30) OR (v_state = 46) OR (v_state = 47) OR (v_state = 51) OR (v_state = 52) OR (v_state = 66) OR (v_state = 67)) AND (ResultRecipe <> 57 OR NOT RecordComplete) THEN
        v_faultFound := TRUE;
        v_faultCode := 12;
    ELSIF UnitDone AND (((v_state = 25) OR (v_state = 30)) AND (ResultStep <> 1) OR ((v_state = 46) OR (v_state = 47)) AND (ResultStep <> 2) OR ((v_state = 51) OR (v_state = 52)) AND (ResultStep <> 3) OR ((v_state = 66) OR (v_state = 67)) AND (ResultStep <> 4)) THEN
        v_faultFound := TRUE;
        v_faultCode := 13;
    ELSIF UnitDone AND ((v_state = 25) OR (v_state = 30) OR (v_state = 66) OR (v_state = 67)) AND (NOT SpeedWindowValid OR NOT MeasurementStable) THEN
        v_faultFound := TRUE;
        v_faultCode := 14;
    ELSIF ((v_state = 45) OR (v_state = 46) OR (v_state = 47) OR (v_state = 48) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 55) OR (v_state = 60)) AND NOT (PlanAvailable AND PlanBoundToCurrentRotor AND PlanDepthMm > 0.0 AND PlanDepthMm <= 2.0 AND PlanAngleDeg >= 0.0 AND PlanAngleDeg < 360.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 15;
    ELSIF ((v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 55)) AND (NOT RotorStopped OR NOT RotorLocked OR NOT IndexInPosition) THEN
        v_faultFound := TRUE;
        v_faultCode := 16;
    ELSIF ((v_state = 50) OR (v_state = 51) OR (v_state = 52)) AND NOT ExtractionOK THEN
        v_faultFound := TRUE;
        v_faultCode := 17;
    ELSIF UnitDone AND ((v_state = 46) OR (v_state = 47)) AND (NOT RotorStopped OR NOT RotorLocked OR NOT IndexInPosition) THEN
        v_faultFound := TRUE;
        v_faultCode := 18;
    ELSIF UnitDone AND ((v_state = 51) OR (v_state = 52)) AND (NOT DrillComplete OR NOT DepthWithinPlan OR ActualDepthMm <= 0.0 OR ActualDepthMm > 2.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 19;
    ELSIF ((v_state <> 50) AND (v_state <> 51) AND (v_state <> 52) AND (v_state <> 55) AND (v_state <> 999)) AND (NOT ToolHome OR NOT DrillStopped) THEN
        v_faultFound := TRUE;
        v_faultCode := 20;
    ELSIF ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 45) AND (v_state <> 46) AND (v_state <> 47) AND (v_state <> 65) AND (v_state <> 66) AND (v_state <> 67) AND (v_state <> 999) AND (v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 230) AND (v_state <> 235) AND (v_state <> 240)) AND NOT RotorStopped THEN
        v_faultFound := TRUE;
        v_faultCode := 21;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 65) OR (v_state = 66) OR (v_state = 67)) AND RotorLocked THEN
        v_faultFound := TRUE;
        v_faultCode := 22;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND NOT (RotorStopped AND NOT RotorLocked AND ToolHome AND DrillStopped) THEN
        v_faultFound := TRUE;
        v_faultCode := 23;
    ELSIF (ResidualGmm < 0.0 OR ResidualGmm > 100.0 OR PlanDepthMm < 0.0 OR PlanDepthMm > 10.0 OR PlanAngleDeg < 0.0 OR PlanAngleDeg > 360.0 OR ActualDepthMm < 0.0 OR ActualDepthMm > 10.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 24;
    ELSIF GeoAlarm THEN
        v_faultFound := TRUE;
        v_faultCode := 700;
    ELSIF GeoBusy AND GeoDone THEN
        v_faultFound := TRUE;
        v_faultCode := 701;
    ELSIF GeoBusy AND ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 230) AND (v_state <> 235) AND (v_state <> 240)) THEN
        v_faultFound := TRUE;
        v_faultCode := 702;
    ELSIF GeoDone AND ((v_state <> 205) AND (v_state <> 210) AND (v_state <> 235) AND (v_state <> 240)) THEN
        v_faultFound := TRUE;
        v_faultCode := 703;
    ELSIF ((v_state = 205) OR (v_state = 235)) AND NOT GeoBusy AND NOT GeoDone THEN
        v_faultFound := TRUE;
        v_faultCode := 704;
    ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) AND (NOT (WorkpiecePresent AND RotorSeated AND ClampClosed AND NOT ClampOpen) OR NOT (AdapterQualified AND DrawingQualified AND MethodQualified AND CalibrationValid AND GuardLocked AND GeoMethodQualified AND GeoCalibrationValid AND DatumQualified) OR NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) OR NOT ToolHome OR NOT DrillStopped OR RotorLocked) THEN
        v_faultFound := TRUE;
        v_faultCode := 705;
    ELSIF GeoDone AND (GeoRecipe <> 58 OR NOT GeoRecordComplete OR NOT GeoCoverageComplete OR NOT GeoSpeedValid) THEN
        v_faultFound := TRUE;
        v_faultCode := 706;
    ELSIF GeoDone AND (((v_state = 205) OR (v_state = 210)) AND (GeoFeature <> 1) OR ((v_state = 235) OR (v_state = 240)) AND (GeoFeature <> 2)) THEN
        v_faultFound := TRUE;
        v_faultCode := 707;
    ELSIF ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 220) AND (v_state <> 230) AND (v_state <> 235) AND (v_state <> 240) AND (v_state <> 250) AND (v_state <> 999)) AND NOT (GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome) THEN
        v_faultFound := TRUE;
        v_faultCode := 708;
    ELSIF (RunoutMm < 0.0 OR RunoutMm > 1.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 709;
    END_IF;

    IF v_faultFound THEN
        v_state := 999;
        v_error := v_faultCode;
    ELSE
        v_transitioned := FALSE;
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND RotorSeated AND AdapterQualified AND DrawingQualified AND MethodQualified AND CalibrationValid AND GuardLocked AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND RotorStopped AND NOT RotorLocked AND ToolHome AND DrillStopped AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome AND AdapterQualified AND DrawingQualified AND MethodQualified AND CalibrationValid AND GuardLocked AND GeoMethodQualified AND GeoCalibrationValid AND DatumQualified THEN
                    v_Retained := FALSE;
                    v_InitialStarted := FALSE;
                    v_InitialSeen := FALSE;
                    v_InitialCleared := FALSE;
                    v_InitialGood := FALSE;
                    v_PlanAuthorized := FALSE;
                    v_IndexStarted := FALSE;
                    v_IndexSeen := FALSE;
                    v_IndexCleared := FALSE;
                    v_DrillStarted := FALSE;
                    v_DrillSeen := FALSE;
                    v_DrillCleared := FALSE;
                    v_CheckStarted := FALSE;
                    v_CheckSeen := FALSE;
                    v_CheckCleared := FALSE;
                    v_ReleaseVerified := FALSE;
                    v_Qualified := FALSE;
                    v_RejectLatched := FALSE;
                    v_RadialStarted := FALSE;
                    v_RadialSeen := FALSE;
                    v_RadialGood := FALSE;
                    v_RadialCleared := FALSE;
                    v_AxialStarted := FALSE;
                    v_AxialSeen := FALSE;
                    v_AxialGood := FALSE;
                    v_AxialCleared := FALSE;
                    v_GeometryComplete := FALSE;
                    v_state := 10;
                    v_transitioned := TRUE;
                END_IF;
            10:
                IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                    v_Retained := TRUE;
                    v_state := 20;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 110;
                    v_transitioned := TRUE;
                END_IF;
            20:
                IF UnitBusy THEN
                    v_InitialStarted := TRUE;
                    v_state := 25;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 120;
                    v_transitioned := TRUE;
                END_IF;
            25:
                IF UnitDone AND NOT UnitBusy AND ResidualGmm <= 1.0 THEN
                    v_InitialSeen := TRUE;
                    v_InitialGood := TRUE;
                    v_Qualified := TRUE;
                    v_state := 30;
                    v_transitioned := TRUE;
                ELSIF UnitDone AND NOT UnitBusy AND PlanAvailable AND PlanBoundToCurrentRotor AND PlanDepthMm > 0.0 AND PlanDepthMm <= 2.0 AND PlanAngleDeg >= 0.0 AND PlanAngleDeg < 360.0 THEN
                    v_InitialSeen := TRUE;
                    v_PlanAuthorized := TRUE;
                    v_state := 30;
                    v_transitioned := TRUE;
                ELSIF UnitDone AND NOT UnitBusy THEN
                    v_InitialSeen := TRUE;
                    v_RejectLatched := TRUE;
                    v_state := 30;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 125;
                    v_transitioned := TRUE;
                END_IF;
            30:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone AND RotorStopped THEN
                    v_InitialCleared := TRUE;
                    v_state := 40;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 130;
                    v_transitioned := TRUE;
                END_IF;
            40:
                IF v_InitialGood OR v_RejectLatched THEN
                    v_state := 70;
                    v_transitioned := TRUE;
                ELSIF v_PlanAuthorized AND NOT v_Qualified AND NOT v_RejectLatched THEN
                    v_state := 45;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 140;
                    v_transitioned := TRUE;
                END_IF;
            45:
                IF UnitBusy THEN
                    v_IndexStarted := TRUE;
                    v_state := 46;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 145;
                    v_transitioned := TRUE;
                END_IF;
            46:
                IF UnitDone AND NOT UnitBusy THEN
                    v_IndexSeen := TRUE;
                    v_state := 47;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 146;
                    v_transitioned := TRUE;
                END_IF;
            47:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_IndexCleared := TRUE;
                    v_state := 48;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 147;
                    v_transitioned := TRUE;
                END_IF;
            48:
                IF RotorStopped AND RotorLocked AND IndexInPosition AND ToolHome AND DrillStopped THEN
                    v_state := 50;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 148;
                    v_transitioned := TRUE;
                END_IF;
            50:
                IF UnitBusy THEN
                    v_DrillStarted := TRUE;
                    v_state := 51;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 150;
                    v_transitioned := TRUE;
                END_IF;
            51:
                IF UnitDone AND NOT UnitBusy THEN
                    v_DrillSeen := TRUE;
                    v_state := 52;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 151;
                    v_transitioned := TRUE;
                END_IF;
            52:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_DrillCleared := TRUE;
                    v_state := 55;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 152;
                    v_transitioned := TRUE;
                END_IF;
            55:
                IF ToolHome AND DrillStopped AND RotorStopped THEN
                    v_state := 60;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 155;
                    v_transitioned := TRUE;
                END_IF;
            60:
                IF NOT RotorLocked AND RotorStopped AND ToolHome AND DrillStopped THEN
                    v_state := 65;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 160;
                    v_transitioned := TRUE;
                END_IF;
            65:
                IF UnitBusy THEN
                    v_CheckStarted := TRUE;
                    v_state := 66;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 165;
                    v_transitioned := TRUE;
                END_IF;
            66:
                IF UnitDone AND NOT UnitBusy AND ResidualGmm <= 1.0 THEN
                    v_CheckSeen := TRUE;
                    v_Qualified := TRUE;
                    v_state := 67;
                    v_transitioned := TRUE;
                ELSIF UnitDone AND NOT UnitBusy THEN
                    v_CheckSeen := TRUE;
                    v_RejectLatched := TRUE;
                    v_state := 67;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 166;
                    v_transitioned := TRUE;
                END_IF;
            67:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone AND RotorStopped THEN
                    v_CheckCleared := TRUE;
                    v_state := 70;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 167;
                    v_transitioned := TRUE;
                END_IF;
            70:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone AND RotorStopped AND NOT RotorLocked AND ToolHome AND DrillStopped AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome AND v_RejectLatched THEN
                    v_ReleaseVerified := TRUE;
                    v_state := 75;
                    v_transitioned := TRUE;
                ELSIF UnitReady AND NOT UnitBusy AND NOT UnitDone AND RotorStopped AND NOT RotorLocked AND ToolHome AND DrillStopped AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome AND v_Qualified AND NOT v_RejectLatched AND v_GeometryComplete THEN
                    v_ReleaseVerified := TRUE;
                    v_state := 75;
                    v_transitioned := TRUE;
                ELSIF UnitReady AND NOT UnitBusy AND NOT UnitDone AND RotorStopped AND NOT RotorLocked AND ToolHome AND DrillStopped AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome AND v_Qualified AND NOT v_RejectLatched AND NOT v_GeometryComplete THEN
                    v_state := 200;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 170;
                    v_transitioned := TRUE;
                END_IF;
            75:
                IF ClampOpen AND NOT ClampClosed AND v_RejectLatched THEN
                    v_Retained := FALSE;
                    v_state := 91;
                    v_transitioned := TRUE;
                ELSIF ClampOpen AND NOT ClampClosed AND v_Qualified AND NOT v_RejectLatched THEN
                    v_Retained := FALSE;
                    v_state := 90;
                    v_transitioned := TRUE;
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
            200:
                IF GeoBusy THEN
                    v_RadialStarted := TRUE;
                    v_state := 205;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 300;
                    v_transitioned := TRUE;
                END_IF;
            205:
                IF GeoDone AND NOT GeoBusy AND RunoutMm <= 0.05 THEN
                    v_RadialSeen := TRUE;
                    v_RadialGood := TRUE;
                    v_state := 210;
                    v_transitioned := TRUE;
                ELSIF GeoDone AND NOT GeoBusy THEN
                    v_RadialSeen := TRUE;
                    v_RejectLatched := TRUE;
                    v_Qualified := FALSE;
                    v_state := 210;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 305;
                    v_transitioned := TRUE;
                END_IF;
            210:
                IF GeoReady AND NOT GeoBusy AND NOT GeoDone AND RotorStopped THEN
                    v_RadialCleared := TRUE;
                    v_state := 220;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 310;
                    v_transitioned := TRUE;
                END_IF;
            220:
                IF GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome AND RotorStopped AND NOT RotorLocked AND ToolHome AND DrillStopped AND v_RejectLatched THEN
                    v_GeometryComplete := TRUE;
                    v_state := 70;
                    v_transitioned := TRUE;
                ELSIF GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome AND RotorStopped AND NOT RotorLocked AND ToolHome AND DrillStopped AND v_RadialGood AND NOT v_RejectLatched THEN
                    v_state := 230;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 320;
                    v_transitioned := TRUE;
                END_IF;
            230:
                IF GeoBusy THEN
                    v_AxialStarted := TRUE;
                    v_state := 235;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 330;
                    v_transitioned := TRUE;
                END_IF;
            235:
                IF GeoDone AND NOT GeoBusy AND RunoutMm <= 0.03 THEN
                    v_AxialSeen := TRUE;
                    v_AxialGood := TRUE;
                    v_state := 240;
                    v_transitioned := TRUE;
                ELSIF GeoDone AND NOT GeoBusy THEN
                    v_AxialSeen := TRUE;
                    v_RejectLatched := TRUE;
                    v_Qualified := FALSE;
                    v_state := 240;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 335;
                    v_transitioned := TRUE;
                END_IF;
            240:
                IF GeoReady AND NOT GeoBusy AND NOT GeoDone AND RotorStopped THEN
                    v_AxialCleared := TRUE;
                    v_state := 250;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 340;
                    v_transitioned := TRUE;
                END_IF;
            250:
                IF GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome AND RotorStopped AND NOT RotorLocked AND ToolHome AND DrillStopped THEN
                    v_GeometryComplete := TRUE;
                    v_state := 70;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 350;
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
ClampCloseCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 46) OR (v_state = 47) OR (v_state = 48) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 66) OR (v_state = 67) OR (v_state = 70)) OR ((v_state = 999) AND v_Retained AND NOT ClampOpen)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250));
ClampOpenCmd := (v_state = 75) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND RotorStopped AND NOT RotorLocked AND ToolHome AND DrillStopped AND HandlingPermission AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome;
UnitExecute := ((v_state = 20) OR (v_state = 45) OR (v_state = 50) OR (v_state = 65)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND RotorSeated AND AdapterQualified AND DrawingQualified AND MethodQualified AND CalibrationValid AND GuardLocked AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND RotorStopped AND ToolHome AND DrillStopped AND (((v_state <> 20) AND (v_state <> 65)) OR NOT RotorLocked) AND ((v_state <> 45) OR (v_PlanAuthorized AND PlanAvailable AND PlanBoundToCurrentRotor AND PlanDepthMm > 0.0 AND PlanDepthMm <= 2.0 AND PlanAngleDeg >= 0.0 AND PlanAngleDeg < 360.0)) AND ((v_state <> 50) OR (v_IndexSeen AND v_IndexCleared AND RotorLocked AND IndexInPosition AND ExtractionOK AND PlanAvailable AND PlanBoundToCurrentRotor AND PlanDepthMm > 0.0 AND PlanDepthMm <= 2.0 AND PlanAngleDeg >= 0.0 AND PlanAngleDeg < 360.0)) AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome;
UnitAck := ((v_state = 47) OR (v_state = 52)) OR (((v_state = 30) OR (v_state = 67)) AND RotorStopped);
UnitAbort := (v_state = 999);
UnlockRotorCmd := (v_state = 60) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND RotorStopped AND ToolHome AND DrillStopped;
RotationInhibit := (((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 45) AND (v_state <> 46) AND (v_state <> 47) AND (v_state <> 65) AND (v_state <> 66) AND (v_state <> 67)) AND ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 230) AND (v_state <> 235) AND (v_state <> 240)));
DrillingInhibit := ((v_state <> 50) AND (v_state <> 51) AND (v_state <> 52) AND (v_state <> 55));
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
Quarantine := v_RejectLatched OR ((v_state = 999) AND v_InitialStarted);
UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND RotorStopped AND NOT RotorLocked AND ToolHome AND DrillStopped AND ClampOpen AND NOT ClampClosed AND HandlingPermission AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome;
IF (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) THEN
    RequestedStep := 1;
ELSIF (v_state = 45) OR (v_state = 46) OR (v_state = 47) OR (v_state = 48) THEN
    RequestedStep := 2;
ELSIF (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 55) OR (v_state = 60) THEN
    RequestedStep := 3;
ELSIF (v_state = 65) OR (v_state = 66) OR (v_state = 67) THEN
    RequestedStep := 4;
ELSE
    RequestedStep := 0;
END_IF;
RequestedRecipe := 57;
GeoExecute := ((v_state = 200) OR (v_state = 230)) AND GeoReady AND NOT GeoBusy AND NOT GeoDone AND GeoHeadHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND WorkpiecePresent AND RotorSeated AND ClampClosed AND NOT ClampOpen AND AdapterQualified AND DrawingQualified AND MethodQualified AND CalibrationValid AND GuardLocked AND GeoMethodQualified AND GeoCalibrationValid AND DatumQualified AND RotorStopped AND NOT RotorLocked AND ToolHome AND DrillStopped;
GeoAck := ((v_state = 210) OR (v_state = 240)) AND RotorStopped;
GeoAbort := (v_state = 999);
IF (v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) THEN
    GeoRequest := 1;
ELSIF (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250) THEN
    GeoRequest := 2;
ELSE
    GeoRequest := 0;
END_IF;
GeoRequestedRecipe := 58;

END_FUNCTION_BLOCK