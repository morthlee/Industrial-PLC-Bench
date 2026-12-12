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
    ProofReady : BOOL;
    ProofBusy : BOOL;
    ProofDone : BOOL;
    ProofAlarm : BOOL;
    ProofHome : BOOL;
    ProofMethodQualified : BOOL;
    ProofCalibrationValid : BOOL;
    ReactionQualified : BOOL;
    ProofGripQualified : BOOL;
    ProofGripEngaged : BOOL;
    ProofRecordComplete : BOOL;
    ProofTrialComplete : BOOL;
    PostReady : BOOL;
    PostBusy : BOOL;
    PostDone : BOOL;
    PostAlarm : BOOL;
    PostHome : BOOL;
    PostMethodQualified : BOOL;
    PostDatumValid : BOOL;
    PostAccessQualified : BOOL;
    FreeSheetGeometryQualified : BOOL;
    PostRecordComplete : BOOL;
    PostCoverageComplete : BOOL;
    ProofRecipe : DINT;
    ProofHoldMs : DINT;
    PostRecipe : DINT;
    ProofForceN : REAL;
    ProofMinHoldN : REAL;
    ProofPeakN : REAL;
    ProofMaxTravelMm : REAL;
    PostMaxDimpleMm : REAL;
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
    ProofExecute : BOOL;
    ProofHoldCmd : BOOL;
    ProofAck : BOOL;
    ProofUnloadCmd : BOOL;
    ProofRetractCmd : BOOL;
    ProofAbort : BOOL;
    PostExecute : BOOL;
    PostAck : BOOL;
    PostAbort : BOOL;
    ProofRequestedRecipe : DINT;
    PostRequestedRecipe : DINT;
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
    v_faultTriggered : BOOL;
    v_faultCode : DINT;
    v_transitioned : BOOL;
    v_goto : DINT;
    v_Retained : BOOL := FALSE;
    v_PrepStarted : BOOL := FALSE;
    v_PrepSeen : BOOL := FALSE;
    v_PrepGood : BOOL := FALSE;
    v_PrepCleared : BOOL := FALSE;
    v_WeldStarted : BOOL := FALSE;
    v_WeldSeen : BOOL := FALSE;
    v_WeldGood : BOOL := FALSE;
    v_WeldCleared : BOOL := FALSE;
    v_ReturnStarted : BOOL := FALSE;
    v_ReturnSeen : BOOL := FALSE;
    v_ReturnCleared : BOOL := FALSE;
    v_ReleaseVerified : BOOL := FALSE;
    v_RejectLatched : BOOL := FALSE;
    v_ProofStarted : BOOL := FALSE;
    v_ProofSeen : BOOL := FALSE;
    v_ProofGood : BOOL := FALSE;
    v_ProofCleared : BOOL := FALSE;
    v_ProofUnloaded : BOOL := FALSE;
    v_ProofReturned : BOOL := FALSE;
    v_ProofComplete : BOOL := FALSE;
    v_PostStarted : BOOL := FALSE;
    v_PostSeen : BOOL := FALSE;
    v_PostGood : BOOL := FALSE;
    v_PostCleared : BOOL := FALSE;
    fb_edge : User_RiseEdge;
END_VAR

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    v_resetGuard := (SafetyOK AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND PostReady AND NOT PostBusy AND NOT PostDone AND PostHome AND NOT ProofAlarm AND NOT PostAlarm)
        AND (CapVoltageV = CapVoltageV AND CapVoltageV <= 3.4028234663852886E38 AND CapVoltageV >= -3.4028234663852886E38)
        AND (PreloadN = PreloadN AND PreloadN <= 3.4028234663852886E38 AND PreloadN >= -3.4028234663852886E38)
        AND (PrePulseVoltageV = PrePulseVoltageV AND PrePulseVoltageV <= 3.4028234663852886E38 AND PrePulseVoltageV >= -3.4028234663852886E38)
        AND (PeakCurrentKA = PeakCurrentKA AND PeakCurrentKA <= 3.4028234663852886E38 AND PeakCurrentKA >= -3.4028234663852886E38)
        AND (PulseDurationMs = PulseDurationMs AND PulseDurationMs <= 3.4028234663852886E38 AND PulseDurationMs >= -3.4028234663852886E38)
        AND (PlungeMm = PlungeMm AND PlungeMm <= 3.4028234663852886E38 AND PlungeMm >= -3.4028234663852886E38)
        AND (ProofForceN = ProofForceN AND ProofForceN <= 3.4028234663852886E38 AND ProofForceN >= -3.4028234663852886E38)
        AND (ProofMinHoldN = ProofMinHoldN AND ProofMinHoldN <= 3.4028234663852886E38 AND ProofMinHoldN >= -3.4028234663852886E38)
        AND (ProofPeakN = ProofPeakN AND ProofPeakN <= 3.4028234663852886E38 AND ProofPeakN >= -3.4028234663852886E38)
        AND (ProofMaxTravelMm = ProofMaxTravelMm AND ProofMaxTravelMm <= 3.4028234663852886E38 AND ProofMaxTravelMm >= -3.4028234663852886E38)
        AND (PostMaxDimpleMm = PostMaxDimpleMm AND PostMaxDimpleMm <= 3.4028234663852886E38 AND PostMaxDimpleMm >= -3.4028234663852886E38);

    v_faultTriggered := FALSE;
    v_faultCode := 0;
    v_transitioned := FALSE;
    v_goto := v_state;

    IF v_state = 999 THEN
        IF ResetCmd AND v_resetGuard THEN
            v_Retained := FALSE;
            v_PrepStarted := FALSE;
            v_PrepSeen := FALSE;
            v_PrepGood := FALSE;
            v_PrepCleared := FALSE;
            v_WeldStarted := FALSE;
            v_WeldSeen := FALSE;
            v_WeldGood := FALSE;
            v_WeldCleared := FALSE;
            v_ReturnStarted := FALSE;
            v_ReturnSeen := FALSE;
            v_ReturnCleared := FALSE;
            v_ReleaseVerified := FALSE;
            v_RejectLatched := FALSE;
            v_ProofStarted := FALSE;
            v_ProofSeen := FALSE;
            v_ProofGood := FALSE;
            v_ProofCleared := FALSE;
            v_ProofUnloaded := FALSE;
            v_ProofReturned := FALSE;
            v_ProofComplete := FALSE;
            v_PostStarted := FALSE;
            v_PostSeen := FALSE;
            v_PostGood := FALSE;
            v_PostCleared := FALSE;
            v_error := 0;
            v_state := 0;
            v_transitioned := TRUE;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_faultCode := 1;
            v_faultTriggered := TRUE;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultCode := 2;
            v_faultTriggered := TRUE;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultCode := 3;
            v_faultTriggered := TRUE;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_faultCode := 4;
            v_faultTriggered := TRUE;
        ELSIF NOT (CapVoltageV = CapVoltageV AND CapVoltageV <= 3.4028234663852886E38 AND CapVoltageV >= -3.4028234663852886E38) THEN
            v_faultCode := 900;
            v_faultTriggered := TRUE;
        ELSIF NOT (PreloadN = PreloadN AND PreloadN <= 3.4028234663852886E38 AND PreloadN >= -3.4028234663852886E38) THEN
            v_faultCode := 901;
            v_faultTriggered := TRUE;
        ELSIF NOT (PrePulseVoltageV = PrePulseVoltageV AND PrePulseVoltageV <= 3.4028234663852886E38 AND PrePulseVoltageV >= -3.4028234663852886E38) THEN
            v_faultCode := 902;
            v_faultTriggered := TRUE;
        ELSIF NOT (PeakCurrentKA = PeakCurrentKA AND PeakCurrentKA <= 3.4028234663852886E38 AND PeakCurrentKA >= -3.4028234663852886E38) THEN
            v_faultCode := 903;
            v_faultTriggered := TRUE;
        ELSIF NOT (PulseDurationMs = PulseDurationMs AND PulseDurationMs <= 3.4028234663852886E38 AND PulseDurationMs >= -3.4028234663852886E38) THEN
            v_faultCode := 904;
            v_faultTriggered := TRUE;
        ELSIF NOT (PlungeMm = PlungeMm AND PlungeMm <= 3.4028234663852886E38 AND PlungeMm >= -3.4028234663852886E38) THEN
            v_faultCode := 905;
            v_faultTriggered := TRUE;
        ELSIF NOT (ProofForceN = ProofForceN AND ProofForceN <= 3.4028234663852886E38 AND ProofForceN >= -3.4028234663852886E38) THEN
            v_faultCode := 906;
            v_faultTriggered := TRUE;
        ELSIF NOT (ProofMinHoldN = ProofMinHoldN AND ProofMinHoldN <= 3.4028234663852886E38 AND ProofMinHoldN >= -3.4028234663852886E38) THEN
            v_faultCode := 907;
            v_faultTriggered := TRUE;
        ELSIF NOT (ProofPeakN = ProofPeakN AND ProofPeakN <= 3.4028234663852886E38 AND ProofPeakN >= -3.4028234663852886E38) THEN
            v_faultCode := 908;
            v_faultTriggered := TRUE;
        ELSIF NOT (ProofMaxTravelMm = ProofMaxTravelMm AND ProofMaxTravelMm <= 3.4028234663852886E38 AND ProofMaxTravelMm >= -3.4028234663852886E38) THEN
            v_faultCode := 909;
            v_faultTriggered := TRUE;
        ELSIF NOT (PostMaxDimpleMm = PostMaxDimpleMm AND PostMaxDimpleMm <= 3.4028234663852886E38 AND PostMaxDimpleMm >= -3.4028234663852886E38) THEN
            v_faultCode := 910;
            v_faultTriggered := TRUE;
        ELSIF UnitAlarm THEN
            v_faultCode := 5;
            v_faultTriggered := TRUE;
        ELSIF (ClampOpen AND ClampClosed) OR (UnitBusy AND UnitDone) OR (ArcActive AND CurrentOffVerified) THEN
            v_faultCode := 6;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75)) AND (NOT WorkpiecePresent OR NOT (SheetLocated AND FixtureQualified AND MaterialQualified AND RecipeQualified AND CalibrationValid AND EarthPathVerified AND GuardLocked AND ExtractionOK)) THEN
            v_faultCode := 7;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
            v_faultCode := 8;
            v_faultTriggered := TRUE;
        ELSIF UnitBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70)) THEN
            v_faultCode := 9;
            v_faultTriggered := TRUE;
        ELSIF UnitDone AND ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 65) AND (v_state <> 70)) THEN
            v_faultCode := 10;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 25) OR (v_state = 45) OR (v_state = 65)) AND NOT UnitBusy AND NOT UnitDone THEN
            v_faultCode := 11;
            v_faultTriggered := TRUE;
        ELSIF UnitDone AND (NOT RecordComplete OR ResultRecipe <> 67) THEN
            v_faultCode := 12;
            v_faultTriggered := TRUE;
        ELSIF (UnitDone AND ((v_state = 25) OR (v_state = 30)) AND ResultStep <> 1) OR (UnitDone AND ((v_state = 45) OR (v_state = 50)) AND ResultStep <> 2) OR (UnitDone AND ((v_state = 65) OR (v_state = 70)) AND ResultStep <> 3) THEN
            v_faultCode := 13;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 65) OR (v_state = 70)) AND UnitDone AND NOT RecordAccepted THEN
            v_faultCode := 14;
            v_faultTriggered := TRUE;
        ELSIF ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
            v_faultCode := 15;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND NOT (CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0)) THEN
            v_faultCode := 16;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (TipContact AND HeadStopped AND (PreloadN >= 200.0) AND (PreloadN <= 250.0)) THEN
            v_faultCode := 17;
            v_faultTriggered := TRUE;
        ELSIF ArcActive AND ((v_state <> 45) AND (v_state <> 50) AND (v_state <> 55) AND (v_state <> 999)) THEN
            v_faultCode := 18;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) AND (NOT (CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0)) OR NOT SolidifiedVerified) THEN
            v_faultCode := 19;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40)) AND NOT v_RejectLatched AND (NOT StudLoaded OR NOT TipVerified) THEN
            v_faultCode := 20;
            v_faultTriggered := TRUE;
        ELSIF (CapVoltageV < 0.0) OR (CapVoltageV > 120.0) OR (PreloadN < 0.0) OR (PreloadN > 300.0) OR (PrePulseVoltageV < 0.0) OR (PrePulseVoltageV > 120.0) OR (PeakCurrentKA < 0.0) OR (PeakCurrentKA > 10.0) OR (PulseDurationMs < 0.0) OR (PulseDurationMs > 10.0) OR (PlungeMm < 0.0) OR (PlungeMm > 3.0) OR (DischargeCount < 0) OR (DischargeCount > 2) THEN
            v_faultCode := 21;
            v_faultTriggered := TRUE;
        ELSIF ProofAlarm OR PostAlarm THEN
            v_faultCode := 700;
            v_faultTriggered := TRUE;
        ELSIF (ProofBusy AND ProofDone) OR (PostBusy AND PostDone) THEN
            v_faultCode := 701;
            v_faultTriggered := TRUE;
        ELSIF ProofBusy AND ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210)) THEN
            v_faultCode := 702;
            v_faultTriggered := TRUE;
        ELSIF ProofDone AND ((v_state <> 205) AND (v_state <> 210)) THEN
            v_faultCode := 703;
            v_faultTriggered := TRUE;
        ELSIF v_state = 205 AND NOT ProofBusy AND NOT ProofDone THEN
            v_faultCode := 704;
            v_faultTriggered := TRUE;
        ELSIF ProofDone AND (NOT ProofRecordComplete OR ProofRecipe <> 68) THEN
            v_faultCode := 705;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 215) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) AND (NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) OR NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) OR NOT (CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0))) THEN
            v_faultCode := 706;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 215) OR (v_state = 220)) AND (NOT (ProofMethodQualified AND ProofCalibrationValid AND ReactionQualified AND ProofGripQualified) OR NOT (PostReady AND NOT PostBusy AND NOT PostDone AND PostHome)) THEN
            v_faultCode := 707;
            v_faultTriggered := TRUE;
        ELSIF ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 215) AND (v_state <> 220) AND (v_state <> 999)) AND NOT (ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0)) THEN
            v_faultCode := 708;
            v_faultTriggered := TRUE;
        ELSIF (ProofForceN < 0.0) OR (ProofForceN > 700.0) OR (ProofMinHoldN < 0.0) OR (ProofPeakN > 700.0) OR (ProofMinHoldN > ProofPeakN) OR (ProofMaxTravelMm < 0.0) OR (ProofMaxTravelMm > 0.5) OR (ProofHoldMs < 0) OR (ProofHoldMs > 10000) OR (PostMaxDimpleMm < 0.0) OR (PostMaxDimpleMm > 1.0) THEN
            v_faultCode := 709;
            v_faultTriggered := TRUE;
        ELSIF PostBusy AND ((v_state <> 230) AND (v_state <> 235) AND (v_state <> 240)) THEN
            v_faultCode := 710;
            v_faultTriggered := TRUE;
        ELSIF PostDone AND ((v_state <> 235) AND (v_state <> 240)) THEN
            v_faultCode := 711;
            v_faultTriggered := TRUE;
        ELSIF ((v_state <> 230) AND (v_state <> 235) AND (v_state <> 240) AND (v_state <> 250) AND (v_state <> 999)) AND NOT (PostReady AND NOT PostBusy AND NOT PostDone AND PostHome) THEN
            v_faultCode := 712;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 205) OR (v_state = 210) OR (v_state = 215)) AND NOT ProofGripEngaged THEN
            v_faultCode := 716;
            v_faultTriggered := TRUE;
        ELSIF v_state = 235 AND NOT PostBusy AND NOT PostDone THEN
            v_faultCode := 713;
            v_faultTriggered := TRUE;
        ELSIF PostDone AND (NOT PostRecordComplete OR NOT PostCoverageComplete OR PostRecipe <> 69) THEN
            v_faultCode := 714;
            v_faultTriggered := TRUE;
        ELSIF ((v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) AND NOT (PostMethodQualified AND PostDatumValid AND PostAccessQualified AND FreeSheetGeometryQualified) THEN
            v_faultCode := 715;
            v_faultTriggered := TRUE;
        END_IF;

        IF v_faultTriggered THEN
            v_error := v_faultCode;
            v_state := 999;
            v_transitioned := TRUE;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND StudLoaded AND TipVerified AND SheetLocated AND FixtureQualified AND MaterialQualified AND RecipeQualified AND CalibrationValid AND EarthPathVerified AND GuardLocked AND ExtractionOK AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND PostReady AND NOT PostBusy AND NOT PostDone AND PostHome AND ProofMethodQualified AND ProofCalibrationValid AND ReactionQualified AND ProofGripQualified AND PostMethodQualified AND PostDatumValid AND PostAccessQualified AND FreeSheetGeometryQualified THEN
                        v_Retained := FALSE;
                        v_PrepStarted := FALSE;
                        v_PrepSeen := FALSE;
                        v_PrepGood := FALSE;
                        v_PrepCleared := FALSE;
                        v_WeldStarted := FALSE;
                        v_WeldSeen := FALSE;
                        v_WeldGood := FALSE;
                        v_WeldCleared := FALSE;
                        v_ReturnStarted := FALSE;
                        v_ReturnSeen := FALSE;
                        v_ReturnCleared := FALSE;
                        v_ReleaseVerified := FALSE;
                        v_RejectLatched := FALSE;
                        v_ProofStarted := FALSE;
                        v_ProofSeen := FALSE;
                        v_ProofGood := FALSE;
                        v_ProofCleared := FALSE;
                        v_ProofUnloaded := FALSE;
                        v_ProofReturned := FALSE;
                        v_ProofComplete := FALSE;
                        v_PostStarted := FALSE;
                        v_PostSeen := FALSE;
                        v_PostGood := FALSE;
                        v_PostCleared := FALSE;
                        v_state := 10;
                        v_transitioned := TRUE;
                    END_IF;
                10:
                    IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                        v_Retained := TRUE;
                        v_state := 20;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 110;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                20:
                    IF UnitBusy THEN
                        v_PrepStarted := TRUE;
                        v_state := 25;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 120;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                25:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted THEN
                        v_PrepSeen := TRUE;
                        v_PrepGood := TRUE;
                        v_state := 30;
                        v_transitioned := TRUE;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_PrepSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_state := 30;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 125;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                30:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_PrepCleared := TRUE;
                        v_state := 35;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 130;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                35:
                    IF v_RejectLatched AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified THEN
                        v_state := 60;
                        v_transitioned := TRUE;
                    ELSIF v_PrepGood AND NOT v_RejectLatched AND TipContact AND HeadStopped AND (PreloadN >= 200.0) AND (PreloadN <= 250.0) AND ChargedVerified AND NOT BankIsolated AND (CapVoltageV >= 100.0) AND (CapVoltageV <= 110.0) AND CurrentOffVerified AND NOT ArcActive THEN
                        v_state := 40;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 135;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                40:
                    IF UnitBusy THEN
                        v_WeldStarted := TRUE;
                        v_state := 45;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 140;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                45:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted AND DischargeCount = 1 AND (PrePulseVoltageV >= 100.0) AND (PrePulseVoltageV <= 110.0) AND (PeakCurrentKA >= 3.0) AND (PeakCurrentKA <= 5.0) AND (PulseDurationMs >= 1.0) AND (PulseDurationMs <= 3.0) AND (PlungeMm >= 0.8) AND (PlungeMm <= 1.2) THEN
                        v_WeldSeen := TRUE;
                        v_WeldGood := TRUE;
                        v_state := 50;
                        v_transitioned := TRUE;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_WeldSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_state := 50;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 145;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                50:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive THEN
                        v_WeldCleared := TRUE;
                        v_state := 55;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 150;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                55:
                    IF CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified THEN
                        v_state := 60;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 155;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                60:
                    IF UnitBusy THEN
                        v_ReturnStarted := TRUE;
                        v_state := 65;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 160;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                65:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted THEN
                        v_ReturnSeen := TRUE;
                        v_state := 70;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 165;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                70:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_ReturnCleared := TRUE;
                        v_state := 72;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 170;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                72:
                    IF CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND PostReady AND NOT PostBusy AND NOT PostDone AND PostHome AND v_RejectLatched THEN
                        v_ReleaseVerified := TRUE;
                        v_state := 75;
                        v_transitioned := TRUE;
                    ELSIF CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND PostReady AND NOT PostBusy AND NOT PostDone AND PostHome AND v_WeldGood AND NOT v_RejectLatched AND v_ProofComplete THEN
                        v_ReleaseVerified := TRUE;
                        v_state := 75;
                        v_transitioned := TRUE;
                    ELSIF CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND PostReady AND NOT PostBusy AND NOT PostDone AND PostHome AND v_WeldGood AND NOT v_RejectLatched AND NOT v_ProofComplete THEN
                        v_state := 200;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 172;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                75:
                    IF ClampOpen AND NOT ClampClosed AND v_RejectLatched THEN
                        v_Retained := FALSE;
                        v_state := 91;
                        v_transitioned := TRUE;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_WeldGood AND NOT v_RejectLatched THEN
                        v_Retained := FALSE;
                        v_state := 90;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 175;
                        v_state := 999;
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
                    IF ProofBusy THEN
                        v_ProofStarted := TRUE;
                        v_state := 205;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 300;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                205:
                    IF ProofDone AND NOT ProofBusy AND ProofTrialComplete AND (ProofMinHoldN >= 500.0) AND (ProofPeakN <= 550.0) AND ProofHoldMs >= 500 AND (ProofMaxTravelMm <= 0.1) THEN
                        v_ProofSeen := TRUE;
                        v_ProofGood := TRUE;
                        v_state := 210;
                        v_transitioned := TRUE;
                    ELSIF ProofDone AND NOT ProofBusy THEN
                        v_ProofSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_state := 210;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 305;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                210:
                    IF ProofReady AND NOT ProofBusy AND NOT ProofDone THEN
                        v_ProofCleared := TRUE;
                        v_state := 215;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 310;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                215:
                    IF ProofForceN <= 5.0 THEN
                        v_ProofUnloaded := TRUE;
                        v_state := 220;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 315;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                220:
                    IF ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND v_RejectLatched THEN
                        v_ProofReturned := TRUE;
                        v_ProofComplete := TRUE;
                        v_state := 72;
                        v_transitioned := TRUE;
                    ELSIF ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND v_ProofGood AND NOT v_RejectLatched THEN
                        v_ProofReturned := TRUE;
                        v_state := 230;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 320;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                230:
                    IF PostBusy THEN
                        v_PostStarted := TRUE;
                        v_state := 235;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 330;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                235:
                    IF PostDone AND NOT PostBusy AND (PostMaxDimpleMm <= 0.05) THEN
                        v_PostSeen := TRUE;
                        v_PostGood := TRUE;
                        v_state := 240;
                        v_transitioned := TRUE;
                    ELSIF PostDone AND NOT PostBusy THEN
                        v_PostSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_state := 240;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 335;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                240:
                    IF PostReady AND NOT PostBusy AND NOT PostDone THEN
                        v_PostCleared := TRUE;
                        v_state := 250;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 340;
                        v_state := 999;
                        v_transitioned := TRUE;
                    END_IF;
                250:
                    IF PostReady AND NOT PostBusy AND NOT PostDone AND PostHome THEN
                        v_ProofComplete := TRUE;
                        v_state := 72;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 350;
                        v_state := 999;
                        v_transitioned := TRUE;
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

    ClampCloseCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) OR ((v_state = 999) AND v_Retained AND NOT ClampOpen)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 215) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250));
    ClampOpenCmd := (v_state = 75) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) AND HandlingPermission AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND PostReady AND NOT PostBusy AND NOT PostDone AND PostHome;
    UnitExecute := ((v_state = 20) OR (v_state = 40) OR (v_state = 60)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND SheetLocated AND FixtureQualified AND MaterialQualified AND RecipeQualified AND CalibrationValid AND EarthPathVerified AND GuardLocked AND ExtractionOK AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive AND ((v_state <> 20) OR (StudLoaded AND TipVerified AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0))) AND ((v_state <> 40) OR (TipContact AND HeadStopped AND (PreloadN >= 200.0) AND (PreloadN <= 250.0) AND ChargedVerified AND NOT BankIsolated AND (CapVoltageV >= 100.0) AND (CapVoltageV <= 110.0))) AND ((v_state <> 60) OR (CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified)) AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND PostReady AND NOT PostBusy AND NOT PostDone AND PostHome;
    UnitAck := ((v_state = 30) OR (v_state = 70)) OR ((v_state = 50) AND CurrentOffVerified AND NOT ArcActive);
    UnitAbort := (v_state = 999);
    WeldPermit := (v_state = 45) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND SheetLocated AND FixtureQualified AND MaterialQualified AND RecipeQualified AND CalibrationValid AND EarthPathVerified AND GuardLocked AND ExtractionOK AND TipContact AND HeadStopped AND (PreloadN >= 200.0) AND (PreloadN <= 250.0);
    DumpRequest := (((v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999)) OR ((v_state = 35) AND v_RejectLatched)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 215) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250));
    ProcessOK := (v_state = 90);
    ProcessNOK := (v_state = 91);
    Quarantine := v_RejectLatched OR ((v_state = 999) AND v_WeldStarted);
    UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) AND ClampOpen AND NOT ClampClosed AND HandlingPermission AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND PostReady AND NOT PostBusy AND NOT PostDone AND PostHome;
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
    ProofExecute := (v_state = 200) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) AND ProofMethodQualified AND ProofCalibrationValid AND ReactionQualified AND ProofGripQualified AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND PostReady AND NOT PostBusy AND NOT PostDone AND PostHome;
    ProofHoldCmd := ((v_state = 205) OR (v_state = 210)) AND ProofGripEngaged AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) AND ProofMethodQualified AND ProofCalibrationValid AND ReactionQualified AND ProofGripQualified AND PostReady AND NOT PostBusy AND NOT PostDone AND PostHome;
    ProofAck := (v_state = 210);
    ProofUnloadCmd := (v_state = 215) AND ProofGripEngaged AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) AND ProofReady AND NOT ProofBusy AND NOT ProofDone;
    ProofRetractCmd := (v_state = 220) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND (ProofForceN <= 5.0);
    ProofAbort := (v_state = 999);
    ProofRequestedRecipe := 68;
    PostExecute := (v_state = 230) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND PostReady AND NOT PostBusy AND NOT PostDone AND PostHome AND PostMethodQualified AND PostDatumValid AND PostAccessQualified AND FreeSheetGeometryQualified;
    PostAck := (v_state = 240);
    PostAbort := (v_state = 999);
    PostRequestedRecipe := 69;
END_FUNCTION_BLOCK