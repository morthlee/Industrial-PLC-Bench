FUNCTION_BLOCK User_RiseEdge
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
    SheetLocated : BOOL;
    StudLoaded : BOOL;
    TipVerified : BOOL;
    FixtureQualified : BOOL;
    MaterialQualified : BOOL;
    RecipeQualified : BOOL;
    CalibrationValid : BOOL;
    EarthPathVerified : BOOL;
    GuardLocked : BOOL;
    ExtractionOK : BOOL;
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    UnitReady : BOOL;
    UnitBusy : BOOL;
    UnitDone : BOOL;
    UnitAlarm : BOOL;
    RecordComplete : BOOL;
    RecordAccepted : BOOL;
    HeadHome : BOOL;
    HeadStopped : BOOL;
    TipContact : BOOL;
    ChargedVerified : BOOL;
    ArcActive : BOOL;
    CurrentOffVerified : BOOL;
    BankIsolated : BOOL;
    DischargeVerified : BOOL;
    SolidifiedVerified : BOOL;
    HandlingPermission : BOOL;
    ResultStep : DINT;
    ResultRecipe : DINT;
    DischargeCount : DINT;
    CapVoltageV : REAL;
    PreloadN : REAL;
    PrePulseVoltageV : REAL;
    PeakCurrentKA : REAL;
    PulseDurationMs : REAL;
    PlungeMm : REAL;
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
    WeldPermit : BOOL;
    DumpRequest : BOOL;
    ProcessOK : BOOL;
    ProcessNOK : BOOL;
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
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_realMax : REAL;
    v_realMin : REAL;
    v_retained : BOOL := FALSE;
    v_prepStarted : BOOL := FALSE;
    v_prepSeen : BOOL := FALSE;
    v_prepGood : BOOL := FALSE;
    v_prepCleared : BOOL := FALSE;
    v_weldStarted : BOOL := FALSE;
    v_weldSeen : BOOL := FALSE;
    v_weldGood : BOOL := FALSE;
    v_weldCleared : BOOL := FALSE;
    v_returnStarted : BOOL := FALSE;
    v_returnSeen : BOOL := FALSE;
    v_returnCleared : BOOL := FALSE;
    v_releaseVerified : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    fb_edge : User_RiseEdge;
END_VAR

    v_realMax := 3.4028234663852886e38;
    v_realMin := -3.4028234663852886e38;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    v_resetGuard := (SafetyOK AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0))
    AND (CapVoltageV = CapVoltageV AND CapVoltageV <= v_realMax AND CapVoltageV >= v_realMin)
    AND (PreloadN = PreloadN AND PreloadN <= v_realMax AND PreloadN >= v_realMin)
    AND (PrePulseVoltageV = PrePulseVoltageV AND PrePulseVoltageV <= v_realMax AND PrePulseVoltageV >= v_realMin)
    AND (PeakCurrentKA = PeakCurrentKA AND PeakCurrentKA <= v_realMax AND PeakCurrentKA >= v_realMin)
    AND (PulseDurationMs = PulseDurationMs AND PulseDurationMs <= v_realMax AND PulseDurationMs >= v_realMin)
    AND (PlungeMm = PlungeMm AND PlungeMm <= v_realMax AND PlungeMm >= v_realMin);

    IF v_state = 999 THEN
        IF ResetCmd AND v_resetGuard THEN
            v_retained := FALSE;
            v_prepStarted := FALSE;
            v_prepSeen := FALSE;
            v_prepGood := FALSE;
            v_prepCleared := FALSE;
            v_weldStarted := FALSE;
            v_weldSeen := FALSE;
            v_weldGood := FALSE;
            v_weldCleared := FALSE;
            v_returnStarted := FALSE;
            v_returnSeen := FALSE;
            v_returnCleared := FALSE;
            v_releaseVerified := FALSE;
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
        ELSIF NOT (CapVoltageV = CapVoltageV AND CapVoltageV <= v_realMax AND CapVoltageV >= v_realMin) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (PreloadN = PreloadN AND PreloadN <= v_realMax AND PreloadN >= v_realMin) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (PrePulseVoltageV = PrePulseVoltageV AND PrePulseVoltageV <= v_realMax AND PrePulseVoltageV >= v_realMin) THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT (PeakCurrentKA = PeakCurrentKA AND PeakCurrentKA <= v_realMax AND PeakCurrentKA >= v_realMin) THEN
            v_state := 999;
            v_error := 903;
        ELSIF NOT (PulseDurationMs = PulseDurationMs AND PulseDurationMs <= v_realMax AND PulseDurationMs >= v_realMin) THEN
            v_state := 999;
            v_error := 904;
        ELSIF NOT (PlungeMm = PlungeMm AND PlungeMm <= v_realMax AND PlungeMm >= v_realMin) THEN
            v_state := 999;
            v_error := 905;
        ELSIF UnitAlarm THEN
            v_state := 999;
            v_error := 5;
        ELSIF (ClampOpen AND ClampClosed) OR (UnitBusy AND UnitDone) OR (ArcActive AND CurrentOffVerified) THEN
            v_state := 999;
            v_error := 6;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75)) AND (NOT WorkpiecePresent OR NOT (SheetLocated AND FixtureQualified AND MaterialQualified AND RecipeQualified AND CalibrationValid AND EarthPathVerified AND GuardLocked AND ExtractionOK)) THEN
            v_state := 999;
            v_error := 7;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
            v_state := 999;
            v_error := 8;
        ELSIF UnitBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70)) THEN
            v_state := 999;
            v_error := 9;
        ELSIF UnitDone AND ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 65) AND (v_state <> 70)) THEN
            v_state := 999;
            v_error := 10;
        ELSIF ((v_state = 25) OR (v_state = 45) OR (v_state = 65)) AND NOT UnitBusy AND NOT UnitDone THEN
            v_state := 999;
            v_error := 11;
        ELSIF UnitDone AND (NOT RecordComplete OR ResultRecipe <> 67) THEN
            v_state := 999;
            v_error := 12;
        ELSIF UnitDone AND (((v_state = 25) OR (v_state = 30)) AND (ResultStep <> 1) OR ((v_state = 45) OR (v_state = 50)) AND (ResultStep <> 2) OR ((v_state = 65) OR (v_state = 70)) AND (ResultStep <> 3)) THEN
            v_state := 999;
            v_error := 13;
        ELSIF ((v_state = 65) OR (v_state = 70)) AND UnitDone AND NOT RecordAccepted THEN
            v_state := 999;
            v_error := 14;
        ELSIF ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
            v_state := 999;
            v_error := 15;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND NOT (CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0)) THEN
            v_state := 999;
            v_error := 16;
        ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (TipContact AND HeadStopped AND (PreloadN >= 200.0) AND (PreloadN <= 250.0)) THEN
            v_state := 999;
            v_error := 17;
        ELSIF ArcActive AND ((v_state <> 45) AND (v_state <> 50) AND (v_state <> 55) AND (v_state <> 999)) THEN
            v_state := 999;
            v_error := 18;
        ELSIF ((v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) AND (NOT (CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0)) OR NOT SolidifiedVerified) THEN
            v_state := 999;
            v_error := 19;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40)) AND NOT v_rejectLatched AND (NOT StudLoaded OR NOT TipVerified) THEN
            v_state := 999;
            v_error := 20;
        ELSIF (CapVoltageV < 0.0) OR (CapVoltageV > 120.0) OR (PreloadN < 0.0) OR (PreloadN > 300.0) OR (PrePulseVoltageV < 0.0) OR (PrePulseVoltageV > 120.0) OR (PeakCurrentKA < 0.0) OR (PeakCurrentKA > 10.0) OR (PulseDurationMs < 0.0) OR (PulseDurationMs > 10.0) OR (PlungeMm < 0.0) OR (PlungeMm > 3.0) OR (DischargeCount < 0) OR (DischargeCount > 2) THEN
            v_state := 999;
            v_error := 21;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND StudLoaded AND TipVerified AND SheetLocated AND FixtureQualified AND MaterialQualified AND RecipeQualified AND CalibrationValid AND EarthPathVerified AND GuardLocked AND ExtractionOK AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) THEN
                        v_state := 10;
                        v_retained := FALSE;
                        v_prepStarted := FALSE;
                        v_prepSeen := FALSE;
                        v_prepGood := FALSE;
                        v_prepCleared := FALSE;
                        v_weldStarted := FALSE;
                        v_weldSeen := FALSE;
                        v_weldGood := FALSE;
                        v_weldCleared := FALSE;
                        v_returnStarted := FALSE;
                        v_returnSeen := FALSE;
                        v_returnCleared := FALSE;
                        v_releaseVerified := FALSE;
                        v_rejectLatched := FALSE;
                    END_IF;
                10:
                    IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                        v_state := 20;
                        v_retained := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF UnitBusy THEN
                        v_state := 25;
                        v_prepStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                25:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted THEN
                        v_state := 30;
                        v_prepSeen := TRUE;
                        v_prepGood := TRUE;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_state := 30;
                        v_prepSeen := TRUE;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 125;
                    END_IF;
                30:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_state := 35;
                        v_prepCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                35:
                    IF v_rejectLatched AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified THEN
                        v_state := 60;
                    ELSIF v_prepGood AND NOT v_rejectLatched AND TipContact AND HeadStopped AND (PreloadN >= 200.0) AND (PreloadN <= 250.0) AND ChargedVerified AND NOT BankIsolated AND (CapVoltageV >= 100.0) AND (CapVoltageV <= 110.0) AND CurrentOffVerified AND NOT ArcActive THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 135;
                    END_IF;
                40:
                    IF UnitBusy THEN
                        v_state := 45;
                        v_weldStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                45:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted AND DischargeCount = 1 AND (PrePulseVoltageV >= 100.0) AND (PrePulseVoltageV <= 110.0) AND (PeakCurrentKA >= 3.0) AND (PeakCurrentKA <= 5.0) AND (PulseDurationMs >= 1.0) AND (PulseDurationMs <= 3.0) AND (PlungeMm >= 0.8) AND (PlungeMm <= 1.2) THEN
                        v_state := 50;
                        v_weldSeen := TRUE;
                        v_weldGood := TRUE;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_state := 50;
                        v_weldSeen := TRUE;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 145;
                    END_IF;
                50:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive THEN
                        v_state := 55;
                        v_weldCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                55:
                    IF CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 155;
                    END_IF;
                60:
                    IF UnitBusy THEN
                        v_state := 65;
                        v_returnStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                65:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted THEN
                        v_state := 70;
                        v_returnSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 165;
                    END_IF;
                70:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_state := 72;
                        v_returnCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                72:
                    IF CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) THEN
                        v_state := 75;
                        v_releaseVerified := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 172;
                    END_IF;
                75:
                    IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
                        v_state := 91;
                        v_retained := FALSE;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_weldGood AND NOT v_rejectLatched THEN
                        v_state := 90;
                        v_retained := FALSE;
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) OR ((v_state = 999) AND v_retained AND NOT ClampOpen);
    ClampOpenCmd := (v_state = 75) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) AND HandlingPermission;
    UnitExecute := ((v_state = 20) OR (v_state = 40) OR (v_state = 60)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND SheetLocated AND FixtureQualified AND MaterialQualified AND RecipeQualified AND CalibrationValid AND EarthPathVerified AND GuardLocked AND ExtractionOK AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive AND ((v_state <> 20) OR (StudLoaded AND TipVerified AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0))) AND ((v_state <> 40) OR (TipContact AND HeadStopped AND (PreloadN >= 200.0) AND (PreloadN <= 250.0) AND ChargedVerified AND NOT BankIsolated AND (CapVoltageV >= 100.0) AND (CapVoltageV <= 110.0))) AND ((v_state <> 60) OR (CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified));
    UnitAck := ((v_state = 30) OR (v_state = 70)) OR ((v_state = 50) AND CurrentOffVerified AND NOT ArcActive);
    UnitAbort := (v_state = 999);
    WeldPermit := (v_state = 45) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND SheetLocated AND FixtureQualified AND MaterialQualified AND RecipeQualified AND CalibrationValid AND EarthPathVerified AND GuardLocked AND ExtractionOK AND TipContact AND HeadStopped AND (PreloadN >= 200.0) AND (PreloadN <= 250.0);
    DumpRequest := ((v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999)) OR ((v_state = 35) AND v_rejectLatched);
    ProcessOK := (v_state = 90);
    ProcessNOK := (v_state = 91);
    Quarantine := v_rejectLatched OR ((v_state = 999) AND v_weldStarted);
    UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) AND ClampOpen AND NOT ClampClosed AND HandlingPermission;
    IF (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) THEN
        RequestedStep := 1;
    ELSIF (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) THEN
        RequestedStep := 2;
    ELSIF (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) THEN
        RequestedStep := 3;
    ELSE
        RequestedStep := 0;
    END_IF;
    RequestedRecipe := 67;
END_FUNCTION_BLOCK