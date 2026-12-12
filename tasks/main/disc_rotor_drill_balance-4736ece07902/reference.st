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
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_startEdge : BOOL;
    v_resetGuard : BOOL;
    v_oldState : DINT;
    v_newState : DINT;
    v_retained : BOOL := FALSE;
    v_initialStarted : BOOL := FALSE;
    v_initialSeen : BOOL := FALSE;
    v_initialCleared : BOOL := FALSE;
    v_initialGood : BOOL := FALSE;
    v_planAuthorized : BOOL := FALSE;
    v_indexStarted : BOOL := FALSE;
    v_indexSeen : BOOL := FALSE;
    v_indexCleared : BOOL := FALSE;
    v_drillStarted : BOOL := FALSE;
    v_drillSeen : BOOL := FALSE;
    v_drillCleared : BOOL := FALSE;
    v_checkStarted : BOOL := FALSE;
    v_checkSeen : BOOL := FALSE;
    v_checkCleared : BOOL := FALSE;
    v_releaseVerified : BOOL := FALSE;
    v_qualified : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    fb_edge : User_RisingEdge;
END_VAR

    v_oldState := v_state;
    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;
    v_elapsedMs := v_elapsedMs + CycleMs;

    IF v_state = 999 THEN
        v_resetGuard := SafetyOK AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND RotorStopped AND NOT RotorLocked AND ToolHome AND DrillStopped AND (ResidualGmm = ResidualGmm) AND (ResidualGmm <= 3.4028234663852886e38) AND (ResidualGmm >= -3.4028234663852886e38) AND (PlanAngleDeg = PlanAngleDeg) AND (PlanAngleDeg <= 3.4028234663852886e38) AND (PlanAngleDeg >= -3.4028234663852886e38) AND (PlanDepthMm = PlanDepthMm) AND (PlanDepthMm <= 3.4028234663852886e38) AND (PlanDepthMm >= -3.4028234663852886e38) AND (ActualDepthMm = ActualDepthMm) AND (ActualDepthMm <= 3.4028234663852886e38) AND (ActualDepthMm >= -3.4028234663852886e38);
        IF ResetCmd AND v_resetGuard THEN
            v_retained := FALSE;
            v_initialStarted := FALSE;
            v_initialSeen := FALSE;
            v_initialCleared := FALSE;
            v_initialGood := FALSE;
            v_planAuthorized := FALSE;
            v_indexStarted := FALSE;
            v_indexSeen := FALSE;
            v_indexCleared := FALSE;
            v_drillStarted := FALSE;
            v_drillSeen := FALSE;
            v_drillCleared := FALSE;
            v_checkStarted := FALSE;
            v_checkSeen := FALSE;
            v_checkCleared := FALSE;
            v_releaseVerified := FALSE;
            v_qualified := FALSE;
            v_rejectLatched := FALSE;
            v_error := 0;
            v_newState := 0;
        ELSE
            v_newState := 999;
        END_IF;
    ELSE
        v_newState := v_state;
        IF NOT SafetyOK THEN
            v_error := 1;
            v_newState := 999;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_error := 2;
            v_newState := 999;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_error := 3;
            v_newState := 999;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_error := 4;
            v_newState := 999;
        ELSIF NOT ((ResidualGmm = ResidualGmm) AND (ResidualGmm <= 3.4028234663852886e38) AND (ResidualGmm >= -3.4028234663852886e38)) THEN
            v_error := 900;
            v_newState := 999;
        ELSIF NOT ((PlanAngleDeg = PlanAngleDeg) AND (PlanAngleDeg <= 3.4028234663852886e38) AND (PlanAngleDeg >= -3.4028234663852886e38)) THEN
            v_error := 901;
            v_newState := 999;
        ELSIF NOT ((PlanDepthMm = PlanDepthMm) AND (PlanDepthMm <= 3.4028234663852886e38) AND (PlanDepthMm >= -3.4028234663852886e38)) THEN
            v_error := 902;
            v_newState := 999;
        ELSIF NOT ((ActualDepthMm = ActualDepthMm) AND (ActualDepthMm <= 3.4028234663852886e38) AND (ActualDepthMm >= -3.4028234663852886e38)) THEN
            v_error := 903;
            v_newState := 999;
        ELSIF UnitAlarm THEN
            v_error := 5;
            v_newState := 999;
        ELSIF (ClampOpen AND ClampClosed) OR (UnitBusy AND UnitDone) THEN
            v_error := 6;
            v_newState := 999;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 46) OR (v_state = 47) OR (v_state = 48) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 66) OR (v_state = 67) OR (v_state = 70) OR (v_state = 75)) AND (NOT WorkpiecePresent OR NOT (RotorSeated AND AdapterQualified AND DrawingQualified AND MethodQualified AND CalibrationValid AND GuardLocked)) THEN
            v_error := 7;
            v_newState := 999;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 46) OR (v_state = 47) OR (v_state = 48) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 66) OR (v_state = 67) OR (v_state = 70)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
            v_error := 8;
            v_newState := 999;
        ELSIF UnitBusy AND NOT ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 45) OR (v_state = 46) OR (v_state = 47) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 65) OR (v_state = 66) OR (v_state = 67)) THEN
            v_error := 9;
            v_newState := 999;
        ELSIF UnitDone AND NOT ((v_state = 25) OR (v_state = 30) OR (v_state = 46) OR (v_state = 47) OR (v_state = 51) OR (v_state = 52) OR (v_state = 66) OR (v_state = 67)) THEN
            v_error := 10;
            v_newState := 999;
        ELSIF ((v_state = 25) OR (v_state = 46) OR (v_state = 51) OR (v_state = 66)) AND NOT UnitBusy AND NOT UnitDone THEN
            v_error := 11;
            v_newState := 999;
        ELSIF UnitDone AND ((v_state = 25) OR (v_state = 30) OR (v_state = 46) OR (v_state = 47) OR (v_state = 51) OR (v_state = 52) OR (v_state = 66) OR (v_state = 67)) AND (ResultRecipe <> 57 OR NOT RecordComplete) THEN
            v_error := 12;
            v_newState := 999;
        ELSIF UnitDone AND (((v_state = 25) OR (v_state = 30)) AND (ResultStep <> 1)) OR (UnitDone AND (((v_state = 46) OR (v_state = 47)) AND (ResultStep <> 2))) OR (UnitDone AND (((v_state = 51) OR (v_state = 52)) AND (ResultStep <> 3))) OR (UnitDone AND (((v_state = 66) OR (v_state = 67)) AND (ResultStep <> 4))) THEN
            v_error := 13;
            v_newState := 999;
        ELSIF UnitDone AND ((v_state = 25) OR (v_state = 30) OR (v_state = 66) OR (v_state = 67)) AND (NOT SpeedWindowValid OR NOT MeasurementStable) THEN
            v_error := 14;
            v_newState := 999;
        ELSIF ((v_state = 45) OR (v_state = 46) OR (v_state = 47) OR (v_state = 48) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 55) OR (v_state = 60)) AND NOT (PlanAvailable AND PlanBoundToCurrentRotor AND (PlanDepthMm > 0.0) AND (PlanDepthMm <= 2.0) AND (PlanAngleDeg >= 0.0) AND (PlanAngleDeg < 360.0)) THEN
            v_error := 15;
            v_newState := 999;
        ELSIF ((v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 55)) AND (NOT RotorStopped OR NOT RotorLocked OR NOT IndexInPosition) THEN
            v_error := 16;
            v_newState := 999;
        ELSIF ((v_state = 50) OR (v_state = 51) OR (v_state = 52)) AND NOT ExtractionOK THEN
            v_error := 17;
            v_newState := 999;
        ELSIF UnitDone AND ((v_state = 46) OR (v_state = 47)) AND (NOT RotorStopped OR NOT RotorLocked OR NOT IndexInPosition) THEN
            v_error := 18;
            v_newState := 999;
        ELSIF UnitDone AND ((v_state = 51) OR (v_state = 52)) AND (NOT DrillComplete OR NOT DepthWithinPlan OR (ActualDepthMm <= 0.0) OR (ActualDepthMm > 2.0)) THEN
            v_error := 19;
            v_newState := 999;
        ELSIF NOT ((v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 55) OR (v_state = 999)) AND (NOT ToolHome OR NOT DrillStopped) THEN
            v_error := 20;
            v_newState := 999;
        ELSIF NOT ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 45) OR (v_state = 46) OR (v_state = 47) OR (v_state = 65) OR (v_state = 66) OR (v_state = 67) OR (v_state = 999)) AND NOT RotorStopped THEN
            v_error := 21;
            v_newState := 999;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 65) OR (v_state = 66) OR (v_state = 67)) AND RotorLocked THEN
            v_error := 22;
            v_newState := 999;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND NOT (RotorStopped AND NOT RotorLocked AND ToolHome AND DrillStopped) THEN
            v_error := 23;
            v_newState := 999;
        ELSIF (ResidualGmm < 0.0) OR (ResidualGmm > 100.0) OR (PlanDepthMm < 0.0) OR (PlanDepthMm > 10.0) OR (PlanAngleDeg < 0.0) OR (PlanAngleDeg > 360.0) OR (ActualDepthMm < 0.0) OR (ActualDepthMm > 10.0) THEN
            v_error := 24;
            v_newState := 999;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND RotorSeated AND AdapterQualified AND DrawingQualified AND MethodQualified AND CalibrationValid AND GuardLocked AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND RotorStopped AND NOT RotorLocked AND ToolHome AND DrillStopped THEN
                        v_newState := 10;
                        v_retained := FALSE;
                        v_initialStarted := FALSE;
                        v_initialSeen := FALSE;
                        v_initialCleared := FALSE;
                        v_initialGood := FALSE;
                        v_planAuthorized := FALSE;
                        v_indexStarted := FALSE;
                        v_indexSeen := FALSE;
                        v_indexCleared := FALSE;
                        v_drillStarted := FALSE;
                        v_drillSeen := FALSE;
                        v_drillCleared := FALSE;
                        v_checkStarted := FALSE;
                        v_checkSeen := FALSE;
                        v_checkCleared := FALSE;
                        v_releaseVerified := FALSE;
                        v_qualified := FALSE;
                        v_rejectLatched := FALSE;
                    END_IF;
                10:
                    IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                        v_newState := 20;
                        v_retained := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_newState := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF UnitBusy THEN
                        v_newState := 25;
                        v_initialStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_newState := 999;
                        v_error := 120;
                    END_IF;
                25:
                    IF UnitDone AND NOT UnitBusy AND (ResidualGmm <= 1.0) THEN
                        v_newState := 30;
                        v_initialSeen := TRUE;
                        v_initialGood := TRUE;
                        v_qualified := TRUE;
                    ELSIF UnitDone AND NOT UnitBusy AND PlanAvailable AND PlanBoundToCurrentRotor AND (PlanDepthMm > 0.0) AND (PlanDepthMm <= 2.0) AND (PlanAngleDeg >= 0.0) AND (PlanAngleDeg < 360.0) THEN
                        v_newState := 30;
                        v_initialSeen := TRUE;
                        v_planAuthorized := TRUE;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_newState := 30;
                        v_initialSeen := TRUE;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_newState := 999;
                        v_error := 125;
                    END_IF;
                30:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone AND RotorStopped THEN
                        v_newState := 40;
                        v_initialCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_newState := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF v_initialGood OR v_rejectLatched THEN
                        v_newState := 70;
                    ELSIF v_planAuthorized AND NOT v_qualified AND NOT v_rejectLatched THEN
                        v_newState := 45;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_newState := 999;
                        v_error := 140;
                    END_IF;
                45:
                    IF UnitBusy THEN
                        v_newState := 46;
                        v_indexStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_newState := 999;
                        v_error := 145;
                    END_IF;
                46:
                    IF UnitDone AND NOT UnitBusy THEN
                        v_newState := 47;
                        v_indexSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_newState := 999;
                        v_error := 146;
                    END_IF;
                47:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_newState := 48;
                        v_indexCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_newState := 999;
                        v_error := 147;
                    END_IF;
                48:
                    IF RotorStopped AND RotorLocked AND IndexInPosition AND ToolHome AND DrillStopped THEN
                        v_newState := 50;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_newState := 999;
                        v_error := 148;
                    END_IF;
                50:
                    IF UnitBusy THEN
                        v_newState := 51;
                        v_drillStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_newState := 999;
                        v_error := 150;
                    END_IF;
                51:
                    IF UnitDone AND NOT UnitBusy THEN
                        v_newState := 52;
                        v_drillSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_newState := 999;
                        v_error := 151;
                    END_IF;
                52:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_newState := 55;
                        v_drillCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_newState := 999;
                        v_error := 152;
                    END_IF;
                55:
                    IF ToolHome AND DrillStopped AND RotorStopped THEN
                        v_newState := 60;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_newState := 999;
                        v_error := 155;
                    END_IF;
                60:
                    IF NOT RotorLocked AND RotorStopped AND ToolHome AND DrillStopped THEN
                        v_newState := 65;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_newState := 999;
                        v_error := 160;
                    END_IF;
                65:
                    IF UnitBusy THEN
                        v_newState := 66;
                        v_checkStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_newState := 999;
                        v_error := 165;
                    END_IF;
                66:
                    IF UnitDone AND NOT UnitBusy AND (ResidualGmm <= 1.0) THEN
                        v_newState := 67;
                        v_checkSeen := TRUE;
                        v_qualified := TRUE;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_newState := 67;
                        v_checkSeen := TRUE;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_newState := 999;
                        v_error := 166;
                    END_IF;
                67:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone AND RotorStopped THEN
                        v_newState := 70;
                        v_checkCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_newState := 999;
                        v_error := 167;
                    END_IF;
                70:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone AND RotorStopped AND NOT RotorLocked AND ToolHome AND DrillStopped THEN
                        v_newState := 75;
                        v_releaseVerified := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_newState := 999;
                        v_error := 170;
                    END_IF;
                75:
                    IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
                        v_newState := 91;
                        v_retained := FALSE;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_qualified AND NOT v_rejectLatched THEN
                        v_newState := 90;
                        v_retained := FALSE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_newState := 999;
                        v_error := 175;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_newState := 0;
                    END_IF;
                91:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_newState := 0;
                    END_IF;
            END_CASE;
        END_IF;
    END_IF;

    IF v_newState <> v_oldState THEN
        v_elapsedMs := 0;
        IF v_newState = 90 THEN
            v_goodCount := v_goodCount + 1;
        END_IF;
        IF v_newState = 91 THEN
            v_rejectCount := v_rejectCount + 1;
        END_IF;
    END_IF;
    v_state := v_newState;

    StateCode := v_state;
    Busy := NOT ((v_state = 0) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999));
    CycleDone := (v_state = 90) OR (v_state = 91);
    Fault := (v_state = 999);
    FaultCode := v_error;
    GoodCount := v_goodCount;
    RejectCount := v_rejectCount;
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 46) OR (v_state = 47) OR (v_state = 48) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 66) OR (v_state = 67) OR (v_state = 70)) OR ((v_state = 999) AND v_retained AND NOT ClampOpen);
    ClampOpenCmd := (v_state = 75) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND RotorStopped AND NOT RotorLocked AND ToolHome AND DrillStopped AND HandlingPermission;
    UnitExecute := ((v_state = 20) OR (v_state = 45) OR (v_state = 50) OR (v_state = 65)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND RotorSeated AND AdapterQualified AND DrawingQualified AND MethodQualified AND CalibrationValid AND GuardLocked AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND RotorStopped AND ToolHome AND DrillStopped AND (NOT ((v_state = 20) OR (v_state = 65)) OR NOT RotorLocked) AND (v_state <> 45 OR (v_planAuthorized AND PlanAvailable AND PlanBoundToCurrentRotor AND (PlanDepthMm > 0.0) AND (PlanDepthMm <= 2.0) AND (PlanAngleDeg >= 0.0) AND (PlanAngleDeg < 360.0))) AND (v_state <> 50 OR (v_indexSeen AND v_indexCleared AND RotorLocked AND IndexInPosition AND ExtractionOK AND PlanAvailable AND PlanBoundToCurrentRotor AND (PlanDepthMm > 0.0) AND (PlanDepthMm <= 2.0) AND (PlanAngleDeg >= 0.0) AND (PlanAngleDeg < 360.0)));
    UnitAck := ((v_state = 47) OR (v_state = 52)) OR (((v_state = 30) OR (v_state = 67)) AND RotorStopped);
    UnitAbort := (v_state = 999);
    UnlockRotorCmd := (v_state = 60) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND RotorStopped AND ToolHome AND DrillStopped;
    RotationInhibit := NOT ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 45) OR (v_state = 46) OR (v_state = 47) OR (v_state = 65) OR (v_state = 66) OR (v_state = 67));
    DrillingInhibit := NOT ((v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 55));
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
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := v_rejectLatched OR ((v_state = 999) AND v_initialStarted);
    UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND RotorStopped AND NOT RotorLocked AND ToolHome AND DrillStopped AND ClampOpen AND NOT ClampClosed AND HandlingPermission;
END_FUNCTION_BLOCK