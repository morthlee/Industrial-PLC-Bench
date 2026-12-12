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
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    v_resetGuard : BOOL := FALSE;
    v_faultTriggered : BOOL := FALSE;
    v_faultCode : DINT := 0;
    v_transitionGoto : DINT := 0;
    v_transitionTaken : BOOL := FALSE;
    v_realMax : REAL := 3.4028234663852886e38;
    v_realMin : REAL := -3.4028234663852886e38;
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
    fb_edge : User_RisingEdge;
END_VAR

    v_realMax := 3.4028234663852886e38;
    v_realMin := -3.4028234663852886e38;
    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;
    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_resetGuard := (SafetyOK AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND PostReady AND NOT PostBusy AND NOT PostDone AND PostHome AND NOT ProofAlarm AND NOT PostAlarm) AND (CapVoltageV = CapVoltageV AND CapVoltageV <= v_realMax AND CapVoltageV >= v_realMin) AND (PreloadN = PreloadN AND PreloadN <= v_realMax AND PreloadN >= v_realMin) AND (PrePulseVoltageV = PrePulseVoltageV AND PrePulseVoltageV <= v_realMax AND PrePulseVoltageV >= v_realMin) AND (PeakCurrentKA = PeakCurrentKA AND PeakCurrentKA <= v_realMax AND PeakCurrentKA >= v_realMin) AND (PulseDurationMs = PulseDurationMs AND PulseDurationMs <= v_realMax AND PulseDurationMs >= v_realMin) AND (PlungeMm = PlungeMm AND PlungeMm <= v_realMax AND PlungeMm >= v_realMin) AND (ProofForceN = ProofForceN AND ProofForceN <= v_realMax AND ProofForceN >= v_realMin) AND (ProofMinHoldN = ProofMinHoldN AND ProofMinHoldN <= v_realMax AND ProofMinHoldN >= v_realMin) AND (ProofPeakN = ProofPeakN AND ProofPeakN <= v_realMax AND ProofPeakN >= v_realMin) AND (ProofMaxTravelMm = ProofMaxTravelMm AND ProofMaxTravelMm <= v_realMax AND ProofMaxTravelMm >= v_realMin) AND (PostMaxDimpleMm = PostMaxDimpleMm AND PostMaxDimpleMm <= v_realMax AND PostMaxDimpleMm >= v_realMin);

    v_faultTriggered := FALSE;
    v_faultCode := 0;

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
            v_state := 0;
            v_elapsedMs := 0;
            v_error := 0;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_faultTriggered := TRUE;
            v_faultCode := 1;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 2;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 3;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 4;
        ELSIF NOT (CapVoltageV = CapVoltageV AND CapVoltageV <= v_realMax AND CapVoltageV >= v_realMin) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 900;
        ELSIF NOT (PreloadN = PreloadN AND PreloadN <= v_realMax AND PreloadN >= v_realMin) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 901;
        ELSIF NOT (PrePulseVoltageV = PrePulseVoltageV AND PrePulseVoltageV <= v_realMax AND PrePulseVoltageV >= v_realMin) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 902;
        ELSIF NOT (PeakCurrentKA = PeakCurrentKA AND PeakCurrentKA <= v_realMax AND PeakCurrentKA >= v_realMin) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 903;
        ELSIF NOT (PulseDurationMs = PulseDurationMs AND PulseDurationMs <= v_realMax AND PulseDurationMs >= v_realMin) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 904;
        ELSIF NOT (PlungeMm = PlungeMm AND PlungeMm <= v_realMax AND PlungeMm >= v_realMin) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 905;
        ELSIF NOT (ProofForceN = ProofForceN AND ProofForceN <= v_realMax AND ProofForceN >= v_realMin) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 906;
        ELSIF NOT (ProofMinHoldN = ProofMinHoldN AND ProofMinHoldN <= v_realMax AND ProofMinHoldN >= v_realMin) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 907;
        ELSIF NOT (ProofPeakN = ProofPeakN AND ProofPeakN <= v_realMax AND ProofPeakN >= v_realMin) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 908;
        ELSIF NOT (ProofMaxTravelMm = ProofMaxTravelMm AND ProofMaxTravelMm <= v_realMax AND ProofMaxTravelMm >= v_realMin) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 909;
        ELSIF NOT (PostMaxDimpleMm = PostMaxDimpleMm AND PostMaxDimpleMm <= v_realMax AND PostMaxDimpleMm >= v_realMin) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 910;
        ELSIF UnitAlarm THEN
            v_faultTriggered := TRUE;
            v_faultCode := 5;
        ELSIF (ClampOpen AND ClampClosed) OR (UnitBusy AND UnitDone) OR (ArcActive AND CurrentOffVerified) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 6;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75)) AND (NOT WorkpiecePresent OR NOT (SheetLocated AND FixtureQualified AND MaterialQualified AND RecipeQualified AND CalibrationValid AND EarthPathVerified AND GuardLocked AND ExtractionOK)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 7;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 8;
        ELSIF UnitBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 9;
        ELSIF UnitDone AND ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 65) AND (v_state <> 70)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 10;
        ELSIF ((v_state = 25) OR (v_state = 45) OR (v_state = 65)) AND NOT UnitBusy AND NOT UnitDone THEN
            v_faultTriggered := TRUE;
            v_faultCode := 11;
        ELSIF UnitDone AND (NOT RecordComplete OR ResultRecipe <> 67) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 12;
        ELSIF UnitDone AND (((v_state = 25) OR (v_state = 30)) AND ResultStep <> 1 OR ((v_state = 45) OR (v_state = 50)) AND ResultStep <> 2 OR ((v_state = 65) OR (v_state = 70)) AND ResultStep <> 3) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 13;
        ELSIF ((v_state = 65) OR (v_state = 70)) AND UnitDone AND NOT RecordAccepted THEN
            v_faultTriggered := TRUE;
            v_faultCode := 14;
        ELSIF ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 15;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND NOT (CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 16;
        ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (TipContact AND HeadStopped AND (PreloadN >= 200.0) AND (PreloadN <= 250.0)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 17;
        ELSIF ArcActive AND ((v_state <> 45) AND (v_state <> 50) AND (v_state <> 55) AND (v_state <> 999)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 18;
        ELSIF ((v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) AND (NOT (CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0)) OR NOT SolidifiedVerified) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 19;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40)) AND NOT v_RejectLatched AND (NOT StudLoaded OR NOT TipVerified) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 20;
        ELSIF (CapVoltageV < 0.0) OR (CapVoltageV > 120.0) OR (PreloadN < 0.0) OR (PreloadN > 300.0) OR (PrePulseVoltageV < 0.0) OR (PrePulseVoltageV > 120.0) OR (PeakCurrentKA < 0.0) OR (PeakCurrentKA > 10.0) OR (PulseDurationMs < 0.0) OR (PulseDurationMs > 10.0) OR (PlungeMm < 0.0) OR (PlungeMm > 3.0) OR (DischargeCount < 0) OR (DischargeCount > 2) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 21;
        ELSIF ProofAlarm OR PostAlarm THEN
            v_faultTriggered := TRUE;
            v_faultCode := 700;
        ELSIF (ProofBusy AND ProofDone) OR (PostBusy AND PostDone) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 701;
        ELSIF ProofBusy AND ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 702;
        ELSIF ProofDone AND ((v_state <> 205) AND (v_state <> 210)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 703;
        ELSIF v_state = 205 AND NOT ProofBusy AND NOT ProofDone THEN
            v_faultTriggered := TRUE;
            v_faultCode := 704;
        ELSIF ProofDone AND (NOT ProofRecordComplete OR ProofRecipe <> 68) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 705;
        ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 215) OR (v_state = 220)) AND (NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) OR NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) OR NOT (CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0))) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 706;
        ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 215) OR (v_state = 220)) AND (NOT (ProofMethodQualified AND ProofCalibrationValid AND ReactionQualified AND ProofGripQualified) OR NOT (PostReady AND NOT PostBusy AND NOT PostDone AND PostHome)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 707;
        ELSIF ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 215) AND (v_state <> 220) AND (v_state <> 999)) AND NOT (ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 708;
        ELSIF (ProofForceN < 0.0) OR (ProofForceN > 700.0) OR (ProofMinHoldN < 0.0) OR (ProofPeakN > 700.0) OR (ProofMinHoldN > ProofPeakN) OR (ProofMaxTravelMm < 0.0) OR (ProofMaxTravelMm > 0.5) OR (ProofHoldMs < 0) OR (ProofHoldMs > 10000) OR (PostMaxDimpleMm < 0.0) OR (PostMaxDimpleMm > 1.0) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 709;
        ELSIF PostBusy THEN
            v_faultTriggered := TRUE;
            v_faultCode := 710;
        ELSIF PostDone THEN
            v_faultTriggered := TRUE;
            v_faultCode := 711;
        ELSIF v_state <> 999 AND NOT (PostReady AND NOT PostBusy AND NOT PostDone AND PostHome) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 712;
        ELSIF ((v_state = 205) OR (v_state = 210) OR (v_state = 215)) AND NOT ProofGripEngaged THEN
            v_faultTriggered := TRUE;
            v_faultCode := 716;
        END_IF;

        IF v_faultTriggered THEN
            v_state := 999;
            v_error := v_faultCode;
        ELSE
            v_transitionTaken := FALSE;
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND StudLoaded AND TipVerified AND SheetLocated AND FixtureQualified AND MaterialQualified AND RecipeQualified AND CalibrationValid AND EarthPathVerified AND GuardLocked AND ExtractionOK AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND PostReady AND NOT PostBusy AND NOT PostDone AND PostHome AND ProofMethodQualified AND ProofCalibrationValid AND ReactionQualified AND ProofGripQualified THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 10;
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
                    END_IF;
                10:
                    IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 20;
                        v_Retained := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF UnitBusy THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 25;
                        v_PrepStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 999;
                        v_error := 120;
                    END_IF;
                25:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 30;
                        v_PrepSeen := TRUE;
                        v_PrepGood := TRUE;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 30;
                        v_PrepSeen := TRUE;
                        v_RejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 999;
                        v_error := 125;
                    END_IF;
                30:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 35;
                        v_PrepCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 999;
                        v_error := 130;
                    END_IF;
                35:
                    IF v_RejectLatched AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 60;
                    ELSIF v_PrepGood AND NOT v_RejectLatched AND TipContact AND HeadStopped AND (PreloadN >= 200.0) AND (PreloadN <= 250.0) AND ChargedVerified AND NOT BankIsolated AND (CapVoltageV >= 100.0) AND (CapVoltageV <= 110.0) AND CurrentOffVerified AND NOT ArcActive THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 40;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 999;
                        v_error := 135;
                    END_IF;
                40:
                    IF UnitBusy THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 45;
                        v_WeldStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 999;
                        v_error := 140;
                    END_IF;
                45:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted AND DischargeCount = 1 AND (PrePulseVoltageV >= 100.0) AND (PrePulseVoltageV <= 110.0) AND (PeakCurrentKA >= 3.0) AND (PeakCurrentKA <= 5.0) AND (PulseDurationMs >= 1.0) AND (PulseDurationMs <= 3.0) AND (PlungeMm >= 0.8) AND (PlungeMm <= 1.2) THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 50;
                        v_WeldSeen := TRUE;
                        v_WeldGood := TRUE;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 50;
                        v_WeldSeen := TRUE;
                        v_RejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 999;
                        v_error := 145;
                    END_IF;
                50:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 55;
                        v_WeldCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 999;
                        v_error := 150;
                    END_IF;
                55:
                    IF CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 60;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 999;
                        v_error := 155;
                    END_IF;
                60:
                    IF UnitBusy THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 65;
                        v_ReturnStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 999;
                        v_error := 160;
                    END_IF;
                65:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 70;
                        v_ReturnSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 999;
                        v_error := 165;
                    END_IF;
                70:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 72;
                        v_ReturnCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 999;
                        v_error := 170;
                    END_IF;
                72:
                    IF CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND PostReady AND NOT PostBusy AND NOT PostDone AND PostHome AND v_RejectLatched THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 75;
                        v_ReleaseVerified := TRUE;
                    ELSIF CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND PostReady AND NOT PostBusy AND NOT PostDone AND PostHome AND v_WeldGood AND NOT v_RejectLatched AND v_ProofComplete THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 75;
                        v_ReleaseVerified := TRUE;
                    ELSIF CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND PostReady AND NOT PostBusy AND NOT PostDone AND PostHome AND v_WeldGood AND NOT v_RejectLatched AND NOT v_ProofComplete THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 200;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 999;
                        v_error := 172;
                    END_IF;
                75:
                    IF ClampOpen AND NOT ClampClosed AND v_RejectLatched THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 91;
                        v_Retained := FALSE;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_WeldGood AND NOT v_RejectLatched THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 90;
                        v_Retained := FALSE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 999;
                        v_error := 175;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 0;
                    END_IF;
                91:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 0;
                    END_IF;
                200:
                    IF ProofBusy THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 205;
                        v_ProofStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 999;
                        v_error := 300;
                    END_IF;
                205:
                    IF ProofDone AND NOT ProofBusy AND ProofTrialComplete AND (ProofMinHoldN >= 500.0) AND (ProofPeakN <= 550.0) AND ProofHoldMs >= 500 AND (ProofMaxTravelMm <= 0.1) THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 210;
                        v_ProofSeen := TRUE;
                        v_ProofGood := TRUE;
                    ELSIF ProofDone AND NOT ProofBusy THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 210;
                        v_ProofSeen := TRUE;
                        v_RejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 999;
                        v_error := 305;
                    END_IF;
                210:
                    IF ProofReady AND NOT ProofBusy AND NOT ProofDone THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 215;
                        v_ProofCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 999;
                        v_error := 310;
                    END_IF;
                215:
                    IF ProofForceN <= 5.0 THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 220;
                        v_ProofUnloaded := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 999;
                        v_error := 315;
                    END_IF;
                220:
                    IF ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND v_RejectLatched THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 72;
                        v_ProofReturned := TRUE;
                        v_ProofComplete := TRUE;
                    ELSIF ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND v_ProofGood AND NOT v_RejectLatched THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 72;
                        v_ProofReturned := TRUE;
                        v_ProofComplete := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_transitionGoto := 999;
                        v_error := 320;
                    END_IF;
            END_CASE;

            IF v_transitionTaken THEN
                v_state := v_transitionGoto;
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
    ClampCloseCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) OR ((v_state = 999) AND v_Retained AND NOT ClampOpen)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 215) OR (v_state = 220));
    ClampOpenCmd := (v_state = 75) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0) AND HandlingPermission AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND PostReady AND NOT PostBusy AND NOT PostDone AND PostHome;
    UnitExecute := ((v_state = 20) OR (v_state = 40) OR (v_state = 60)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND SheetLocated AND FixtureQualified AND MaterialQualified AND RecipeQualified AND CalibrationValid AND EarthPathVerified AND GuardLocked AND ExtractionOK AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CurrentOffVerified AND NOT ArcActive AND ((v_state <> 20) OR (StudLoaded AND TipVerified AND CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified AND HeadHome AND HeadStopped AND NOT TipContact AND (PreloadN <= 2.0))) AND ((v_state <> 40) OR (TipContact AND HeadStopped AND (PreloadN >= 200.0) AND (PreloadN <= 250.0) AND ChargedVerified AND NOT BankIsolated AND (CapVoltageV >= 100.0) AND (CapVoltageV <= 110.0))) AND ((v_state <> 60) OR (CurrentOffVerified AND NOT ArcActive AND BankIsolated AND DischargeVerified AND (CapVoltageV <= 5.0) AND SolidifiedVerified)) AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND PostReady AND NOT PostBusy AND NOT PostDone AND PostHome;
    UnitAck := ((v_state = 30) OR (v_state = 70)) OR ((v_state = 50) AND CurrentOffVerified AND NOT ArcActive);
    UnitAbort := (v_state = 999);
    WeldPermit := (v_state = 45) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND SheetLocated AND FixtureQualified AND MaterialQualified AND RecipeQualified AND CalibrationValid AND EarthPathVerified AND GuardLocked AND ExtractionOK AND TipContact AND HeadStopped AND (PreloadN >= 200.0) AND (PreloadN <= 250.0);
    DumpRequest := (((v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999)) OR ((v_state = 35) AND v_RejectLatched)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 215) OR (v_state = 220));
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
    PostExecute := FALSE;
    PostAck := FALSE;
    PostAbort := (v_state = 999);
    PostRequestedRecipe := 69;
END_FUNCTION_BLOCK