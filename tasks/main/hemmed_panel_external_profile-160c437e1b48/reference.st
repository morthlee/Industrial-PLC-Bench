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
    OuterLocated : BOOL;
    InnerLocated : BOOL;
    NestQualified : BOOL;
    FlangePrepared : BOOL;
    RollerQualified : BOOL;
    PathQualified : BOOL;
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    RobotSafetyPermit : BOOL;
    RobotReady : BOOL;
    RobotBusy : BOOL;
    RobotDone : BOOL;
    RobotAlarm : BOOL;
    HeadHome : BOOL;
    AxesStopped : BOOL;
    RollerClear : BOOL;
    RecordComplete : BOOL;
    PathCoverageComplete : BOOL;
    ForceEnvelopeComplete : BOOL;
    RollerRotationAccepted : BOOL;
    ProfileAccepted : BOOL;
    HandlingPermission : BOOL;
    ResultPass : DINT;
    ResultRecipe : DINT;
    OuterThicknessMm : REAL;
    LiveForceN : REAL;
    RecordedMinForceN : REAL;
    RecordedMaxForceN : REAL;
    InspectReady : BOOL;
    InspectBusy : BOOL;
    InspectDone : BOOL;
    InspectAlarm : BOOL;
    InspectHeadHome : BOOL;
    InspectMethodQualified : BOOL;
    InspectAccessQualified : BOOL;
    ReleasedSupportQualified : BOOL;
    PartStable : BOOL;
    PartClean : BOOL;
    ProfileCoverageComplete : BOOL;
    SealCoverageComplete : BOOL;
    SealContinuous : BOOL;
    SealPositionAccepted : BOOL;
    SealingProcessQualified : BOOL;
    IncomingSealPrepared : BOOL;
    SealOpenTimeOK : BOOL;
    InspectRecipe : DINT;
    HemMinWidthMm : REAL;
    HemMaxWidthMm : REAL;
    HemMinHeightMm : REAL;
    HemMaxHeightMm : REAL;
    SealMinWidthMm : REAL;
    SealMaxWidthMm : REAL;
    SealMinHeightMm : REAL;
    SealMaxHeightMm : REAL;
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
    PassExecute : BOOL;
    RollPermit : BOOL;
    RelieveCmd : BOOL;
    RecordAck : BOOL;
    AbortCmd : BOOL;
    ForceOffCmd : BOOL;
    ProcessOK : BOOL;
    ProcessNOK : BOOL;
    Quarantine : BOOL;
    RequestedPass : DINT;
    RequestedRecipe : DINT;
    InspectExecute : BOOL;
    InspectAck : BOOL;
    InspectAbort : BOOL;
    UnloadPermit : BOOL;
    InspectRequest : DINT;
END_VAR
VAR
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_startEdge : BOOL;
    v_resetGuard : BOOL;
    v_recovered : BOOL;
    v_faulted : BOOL;
    v_oldState : DINT;
    v_retained : BOOL;
    v_preStarted : BOOL;
    v_preSeen : BOOL;
    v_preQualified : BOOL;
    v_preRelieved : BOOL;
    v_preCleared : BOOL;
    v_preParked : BOOL;
    v_finalStarted : BOOL;
    v_finalSeen : BOOL;
    v_finalQualified : BOOL;
    v_finalRelieved : BOOL;
    v_finalCleared : BOOL;
    v_finalParked : BOOL;
    v_releaseVerified : BOOL;
    v_rejectLatched : BOOL;
    v_releasedForInspection : BOOL;
    v_inspectStarted : BOOL;
    v_profileQualified : BOOL;
    v_sealQualified : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;
    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_recovered := FALSE;
    v_faulted := FALSE;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND AirOK AND RobotSafetyPermit AND NOT RobotAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND RobotReady AND NOT RobotBusy AND NOT RobotDone AND RollerClear AND (LiveForceN <= 30.0) AND AxesStopped AND HeadHome AND HandlingPermission AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectAccessQualified AND ReleasedSupportQualified AND NOT InspectAlarm) AND (OuterThicknessMm = OuterThicknessMm AND OuterThicknessMm <= 3.4028234663852886e38 AND OuterThicknessMm >= -3.4028234663852886e38) AND (LiveForceN = LiveForceN AND LiveForceN <= 3.4028234663852886e38 AND LiveForceN >= -3.4028234663852886e38) AND (RecordedMinForceN = RecordedMinForceN AND RecordedMinForceN <= 3.4028234663852886e38 AND RecordedMinForceN >= -3.4028234663852886e38) AND (RecordedMaxForceN = RecordedMaxForceN AND RecordedMaxForceN <= 3.4028234663852886e38 AND RecordedMaxForceN >= -3.4028234663852886e38) AND (HemMinWidthMm = HemMinWidthMm AND HemMinWidthMm <= 3.4028234663852886e38 AND HemMinWidthMm >= -3.4028234663852886e38) AND (HemMaxWidthMm = HemMaxWidthMm AND HemMaxWidthMm <= 3.4028234663852886e38 AND HemMaxWidthMm >= -3.4028234663852886e38) AND (HemMinHeightMm = HemMinHeightMm AND HemMinHeightMm <= 3.4028234663852886e38 AND HemMinHeightMm >= -3.4028234663852886e38) AND (HemMaxHeightMm = HemMaxHeightMm AND HemMaxHeightMm <= 3.4028234663852886e38 AND HemMaxHeightMm >= -3.4028234663852886e38) AND (SealMinWidthMm = SealMinWidthMm AND SealMinWidthMm <= 3.4028234663852886e38 AND SealMinWidthMm >= -3.4028234663852886e38) AND (SealMaxWidthMm = SealMaxWidthMm AND SealMaxWidthMm <= 3.4028234663852886e38 AND SealMaxWidthMm >= -3.4028234663852886e38) AND (SealMinHeightMm = SealMinHeightMm AND SealMinHeightMm <= 3.4028234663852886e38 AND SealMinHeightMm >= -3.4028234663852886e38) AND (SealMaxHeightMm = SealMaxHeightMm AND SealMaxHeightMm <= 3.4028234663852886e38 AND SealMaxHeightMm >= -3.4028234663852886e38);
        IF ResetCmd AND v_resetGuard THEN
            v_state := 0;
            v_error := 0;
            v_recovered := TRUE;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_state := 999; v_error := 1; v_faulted := TRUE;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_state := 999; v_error := 2; v_faulted := TRUE;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_state := 999; v_error := 3; v_faulted := TRUE;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_state := 999; v_error := 4; v_faulted := TRUE;
        ELSIF NOT (OuterThicknessMm = OuterThicknessMm AND OuterThicknessMm <= 3.4028234663852886e38 AND OuterThicknessMm >= -3.4028234663852886e38) THEN
            v_state := 999; v_error := 900; v_faulted := TRUE;
        ELSIF NOT (LiveForceN = LiveForceN AND LiveForceN <= 3.4028234663852886e38 AND LiveForceN >= -3.4028234663852886e38) THEN
            v_state := 999; v_error := 901; v_faulted := TRUE;
        ELSIF NOT (RecordedMinForceN = RecordedMinForceN AND RecordedMinForceN <= 3.4028234663852886e38 AND RecordedMinForceN >= -3.4028234663852886e38) THEN
            v_state := 999; v_error := 902; v_faulted := TRUE;
        ELSIF NOT (RecordedMaxForceN = RecordedMaxForceN AND RecordedMaxForceN <= 3.4028234663852886e38 AND RecordedMaxForceN >= -3.4028234663852886e38) THEN
            v_state := 999; v_error := 903; v_faulted := TRUE;
        ELSIF NOT (HemMinWidthMm = HemMinWidthMm AND HemMinWidthMm <= 3.4028234663852886e38 AND HemMinWidthMm >= -3.4028234663852886e38) THEN
            v_state := 999; v_error := 904; v_faulted := TRUE;
        ELSIF NOT (HemMaxWidthMm = HemMaxWidthMm AND HemMaxWidthMm <= 3.4028234663852886e38 AND HemMaxWidthMm >= -3.4028234663852886e38) THEN
            v_state := 999; v_error := 905; v_faulted := TRUE;
        ELSIF NOT (HemMinHeightMm = HemMinHeightMm AND HemMinHeightMm <= 3.4028234663852886e38 AND HemMinHeightMm >= -3.4028234663852886e38) THEN
            v_state := 999; v_error := 906; v_faulted := TRUE;
        ELSIF NOT (HemMaxHeightMm = HemMaxHeightMm AND HemMaxHeightMm <= 3.4028234663852886e38 AND HemMaxHeightMm >= -3.4028234663852886e38) THEN
            v_state := 999; v_error := 907; v_faulted := TRUE;
        ELSIF NOT (SealMinWidthMm = SealMinWidthMm AND SealMinWidthMm <= 3.4028234663852886e38 AND SealMinWidthMm >= -3.4028234663852886e38) THEN
            v_state := 999; v_error := 908; v_faulted := TRUE;
        ELSIF NOT (SealMaxWidthMm = SealMaxWidthMm AND SealMaxWidthMm <= 3.4028234663852886e38 AND SealMaxWidthMm >= -3.4028234663852886e38) THEN
            v_state := 999; v_error := 909; v_faulted := TRUE;
        ELSIF NOT (SealMinHeightMm = SealMinHeightMm AND SealMinHeightMm <= 3.4028234663852886e38 AND SealMinHeightMm >= -3.4028234663852886e38) THEN
            v_state := 999; v_error := 910; v_faulted := TRUE;
        ELSIF NOT (SealMaxHeightMm = SealMaxHeightMm AND SealMaxHeightMm <= 3.4028234663852886e38 AND SealMaxHeightMm >= -3.4028234663852886e38) THEN
            v_state := 999; v_error := 911; v_faulted := TRUE;
        ELSIF (NOT AirOK) OR (NOT RobotSafetyPermit) OR RobotAlarm THEN
            v_state := 999; v_error := 5; v_faulted := TRUE;
        ELSIF ClampOpen AND ClampClosed THEN
            v_state := 999; v_error := 6; v_faulted := TRUE;
        ELSIF RobotBusy AND RobotDone THEN
            v_state := 999; v_error := 7; v_faulted := TRUE;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND NOT ClampClosed THEN
            v_state := 999; v_error := 8; v_faulted := TRUE;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND NOT (WorkpiecePresent AND OuterLocated AND InnerLocated AND NestQualified AND FlangePrepared AND RollerQualified AND PathQualified AND (OuterThicknessMm >= 0.75) AND (OuterThicknessMm <= 0.85)) THEN
            v_state := 999; v_error := 9; v_faulted := TRUE;
        ELSIF RobotBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 55) AND (v_state <> 60)) THEN
            v_state := 999; v_error := 10; v_faulted := TRUE;
        ELSIF RobotDone AND ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 50) AND (v_state <> 55) AND (v_state <> 60)) THEN
            v_state := 999; v_error := 11; v_faulted := TRUE;
        ELSIF ((v_state = 25) OR (v_state = 50)) AND NOT RobotBusy AND NOT RobotDone THEN
            v_state := 999; v_error := 12; v_faulted := TRUE;
        ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 35)) AND RobotDone AND (ResultPass <> 1 OR ResultRecipe <> 51) THEN
            v_state := 999; v_error := 13; v_faulted := TRUE;
        ELSIF ((v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND RobotDone AND (ResultPass <> 2 OR ResultRecipe <> 52) THEN
            v_state := 999; v_error := 14; v_faulted := TRUE;
        ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND RobotDone AND (NOT RecordComplete OR NOT PathCoverageComplete OR NOT ForceEnvelopeComplete) THEN
            v_state := 999; v_error := 15; v_faulted := TRUE;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 70) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91) OR ((v_state = 20) AND NOT RobotBusy) OR ((v_state = 45) AND NOT RobotBusy)) AND (NOT HeadHome OR NOT AxesStopped OR NOT RollerClear OR (LiveForceN > 30.0)) THEN
            v_state := 999; v_error := 16; v_faulted := TRUE;
        ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 60) OR (v_state = 65)) AND (NOT RollerClear OR (LiveForceN > 30.0)) THEN
            v_state := 999; v_error := 17; v_faulted := TRUE;
        ELSIF v_state = 75 AND NOT (RobotReady AND NOT RobotBusy AND NOT RobotDone AND RollerClear AND (LiveForceN <= 30.0) AND AxesStopped AND HeadHome AND HandlingPermission) THEN
            v_state := 999; v_error := 18; v_faulted := TRUE;
        ELSIF (OuterThicknessMm < 0.0) OR (OuterThicknessMm > 5.0) OR (LiveForceN < 0.0) OR (LiveForceN > 1800.0) OR (RecordedMinForceN < 0.0) OR (RecordedMinForceN > RecordedMaxForceN) OR (RecordedMaxForceN > 3000.0) THEN
            v_state := 999; v_error := 19; v_faulted := TRUE;
        ELSIF InspectAlarm THEN
            v_state := 999; v_error := 700; v_faulted := TRUE;
        ELSIF InspectBusy AND InspectDone THEN
            v_state := 999; v_error := 701; v_faulted := TRUE;
        ELSIF InspectBusy AND ((v_state <> 201) AND (v_state <> 202) AND (v_state <> 203)) THEN
            v_state := 999; v_error := 702; v_faulted := TRUE;
        ELSIF InspectDone AND ((v_state <> 202) AND (v_state <> 203)) THEN
            v_state := 999; v_error := 703; v_faulted := TRUE;
        ELSIF v_state = 202 AND NOT InspectBusy AND NOT InspectDone THEN
            v_state := 999; v_error := 704; v_faulted := TRUE;
        ELSIF ((v_state = 202) OR (v_state = 203)) AND InspectDone AND (InspectRecipe <> 53 OR NOT ProfileCoverageComplete) THEN
            v_state := 999; v_error := 705; v_faulted := TRUE;
        ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204)) AND (NOT (ClampOpen AND NOT ClampClosed AND RobotReady AND NOT RobotBusy AND NOT RobotDone AND HeadHome AND AxesStopped AND RollerClear AND (LiveForceN <= 30.0)) OR NOT WorkpiecePresent OR NOT OuterLocated OR NOT InnerLocated) THEN
            v_state := 999; v_error := 706; v_faulted := TRUE;
        ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204)) AND NOT (InspectMethodQualified AND InspectAccessQualified AND ReleasedSupportQualified) THEN
            v_state := 999; v_error := 707; v_faulted := TRUE;
        ELSIF ((v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND NOT (WorkpiecePresent AND OuterLocated AND InnerLocated AND PartStable AND PartClean AND HandlingPermission) THEN
            v_state := 999; v_error := 708; v_faulted := TRUE;
        ELSIF ((v_state <> 201) AND (v_state <> 202) AND (v_state <> 203) AND (v_state <> 204) AND (v_state <> 999)) AND NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome) THEN
            v_state := 999; v_error := 709; v_faulted := TRUE;
        ELSIF (HemMinWidthMm < 0.0) OR (HemMinWidthMm > HemMaxWidthMm) OR (HemMaxWidthMm > 30.0) OR (HemMinHeightMm < 0.0) OR (HemMinHeightMm > HemMaxHeightMm) OR (HemMaxHeightMm > 20.0) THEN
            v_state := 999; v_error := 710; v_faulted := TRUE;
        ELSIF (SealMinWidthMm < 0.0) OR (SealMinWidthMm > SealMaxWidthMm) OR (SealMaxWidthMm > 30.0) OR (SealMinHeightMm < 0.0) OR (SealMinHeightMm > SealMaxHeightMm) OR (SealMaxHeightMm > 20.0) THEN
            v_state := 999; v_error := 711; v_faulted := TRUE;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND OuterLocated AND InnerLocated AND NestQualified AND FlangePrepared AND RollerQualified AND PathQualified AND (OuterThicknessMm >= 0.75) AND (OuterThicknessMm <= 0.85) AND ClampOpen AND NOT ClampClosed AND RobotReady AND NOT RobotBusy AND NOT RobotDone AND RollerClear AND (LiveForceN <= 30.0) AND AxesStopped AND HeadHome AND HandlingPermission AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectAccessQualified AND ReleasedSupportQualified THEN
                        v_state := 10;
                        v_retained := FALSE; v_preStarted := FALSE; v_preSeen := FALSE; v_preQualified := FALSE; v_preRelieved := FALSE; v_preCleared := FALSE; v_preParked := FALSE; v_finalStarted := FALSE; v_finalSeen := FALSE; v_finalQualified := FALSE; v_finalRelieved := FALSE; v_finalCleared := FALSE; v_finalParked := FALSE; v_releaseVerified := FALSE; v_rejectLatched := FALSE; v_releasedForInspection := FALSE; v_inspectStarted := FALSE; v_profileQualified := FALSE; v_sealQualified := FALSE;
                    END_IF;
                10:
                    IF ClampClosed THEN
                        v_state := 20;
                        v_retained := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999; v_error := 110; v_faulted := TRUE;
                    END_IF;
                20:
                    IF RobotBusy THEN
                        v_state := 25;
                        v_preStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999; v_error := 120; v_faulted := TRUE;
                    END_IF;
                25:
                    IF RobotDone AND NOT RobotBusy AND (RecordedMinForceN >= 300.0) AND (RecordedMaxForceN <= 600.0) AND ProfileAccepted AND RollerRotationAccepted THEN
                        v_state := 30;
                        v_preSeen := TRUE; v_preQualified := TRUE;
                    ELSIF RobotDone AND NOT RobotBusy THEN
                        v_state := 30;
                        v_preSeen := TRUE; v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 30000 THEN
                        v_state := 999; v_error := 125; v_faulted := TRUE;
                    END_IF;
                30:
                    IF RollerClear AND (LiveForceN <= 30.0) AND AxesStopped THEN
                        v_state := 35;
                        v_preRelieved := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999; v_error := 130; v_faulted := TRUE;
                    END_IF;
                35:
                    IF RobotReady AND NOT RobotBusy AND NOT RobotDone THEN
                        v_state := 40;
                        v_preCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999; v_error := 135; v_faulted := TRUE;
                    END_IF;
                40:
                    IF RobotReady AND NOT RobotBusy AND NOT RobotDone AND RollerClear AND (LiveForceN <= 30.0) AND AxesStopped AND HeadHome AND v_rejectLatched THEN
                        v_state := 70;
                        v_preParked := TRUE;
                    ELSIF RobotReady AND NOT RobotBusy AND NOT RobotDone AND RollerClear AND (LiveForceN <= 30.0) AND AxesStopped AND HeadHome AND v_preQualified AND NOT v_rejectLatched THEN
                        v_state := 45;
                        v_preParked := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999; v_error := 140; v_faulted := TRUE;
                    END_IF;
                45:
                    IF RobotBusy THEN
                        v_state := 50;
                        v_finalStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999; v_error := 145; v_faulted := TRUE;
                    END_IF;
                50:
                    IF RobotDone AND NOT RobotBusy AND (RecordedMinForceN >= 800.0) AND (RecordedMaxForceN <= 1200.0) AND ProfileAccepted AND RollerRotationAccepted THEN
                        v_state := 55;
                        v_finalSeen := TRUE; v_finalQualified := TRUE;
                    ELSIF RobotDone AND NOT RobotBusy THEN
                        v_state := 55;
                        v_finalSeen := TRUE; v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 30000 THEN
                        v_state := 999; v_error := 150; v_faulted := TRUE;
                    END_IF;
                55:
                    IF RollerClear AND (LiveForceN <= 30.0) AND AxesStopped THEN
                        v_state := 60;
                        v_finalRelieved := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999; v_error := 155; v_faulted := TRUE;
                    END_IF;
                60:
                    IF RobotReady AND NOT RobotBusy AND NOT RobotDone THEN
                        v_state := 65;
                        v_finalCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999; v_error := 160; v_faulted := TRUE;
                    END_IF;
                65:
                    IF RobotReady AND NOT RobotBusy AND NOT RobotDone AND RollerClear AND (LiveForceN <= 30.0) AND AxesStopped AND HeadHome THEN
                        v_state := 70;
                        v_finalParked := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999; v_error := 165; v_faulted := TRUE;
                    END_IF;
                70:
                    IF RobotReady AND NOT RobotBusy AND NOT RobotDone AND RollerClear AND (LiveForceN <= 30.0) AND AxesStopped AND HeadHome AND HandlingPermission THEN
                        v_state := 75;
                        v_releaseVerified := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999; v_error := 170; v_faulted := TRUE;
                    END_IF;
                75:
                    IF ClampOpen AND v_rejectLatched THEN
                        v_state := 91;
                        v_retained := FALSE;
                    ELSIF ClampOpen AND v_finalQualified AND NOT v_rejectLatched THEN
                        v_state := 200;
                        v_retained := FALSE; v_releasedForInspection := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999; v_error := 175; v_faulted := TRUE;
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
                    IF v_elapsedMs >= 300 AND WorkpiecePresent AND OuterLocated AND InnerLocated AND PartStable AND PartClean AND HandlingPermission AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome THEN
                        v_state := 201;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999; v_error := 300; v_faulted := TRUE;
                    END_IF;
                201:
                    IF InspectBusy THEN
                        v_state := 202;
                        v_inspectStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999; v_error := 301; v_faulted := TRUE;
                    END_IF;
                202:
                    IF InspectDone AND NOT InspectBusy AND (HemMinWidthMm >= 6.0) AND (HemMaxWidthMm <= 10.0) AND (HemMinHeightMm >= 2.0) AND (HemMaxHeightMm <= 4.0) THEN
                        v_state := 203;
                        v_profileQualified := TRUE; v_sealQualified := FALSE;
                    ELSIF InspectDone AND NOT InspectBusy THEN
                        v_state := 203;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999; v_error := 302; v_faulted := TRUE;
                    END_IF;
                203:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                        v_state := 204;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999; v_error := 303; v_faulted := TRUE;
                    END_IF;
                204:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND v_rejectLatched THEN
                        v_state := 91;
                    ELSIF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND v_profileQualified AND NOT v_rejectLatched THEN
                        v_state := 90;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999; v_error := 304; v_faulted := TRUE;
                    END_IF;
            END_CASE;
        END_IF;
    END_IF;

    IF v_recovered THEN
        v_retained := FALSE; v_preStarted := FALSE; v_preSeen := FALSE; v_preQualified := FALSE; v_preRelieved := FALSE; v_preCleared := FALSE; v_preParked := FALSE; v_finalStarted := FALSE; v_finalSeen := FALSE; v_finalQualified := FALSE; v_finalRelieved := FALSE; v_finalCleared := FALSE; v_finalParked := FALSE; v_releaseVerified := FALSE; v_rejectLatched := FALSE; v_releasedForInspection := FALSE; v_inspectStarted := FALSE; v_profileQualified := FALSE; v_sealQualified := FALSE;
        v_retained := FALSE;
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) OR ((v_state = 999) AND v_retained AND NOT v_releasedForInspection AND NOT ClampOpen);
    ClampOpenCmd := (v_state = 75) AND RobotReady AND NOT RobotBusy AND NOT RobotDone AND RollerClear AND (LiveForceN <= 30.0) AND AxesStopped AND HeadHome AND HandlingPermission;
    PassExecute := ((v_state = 20) OR (v_state = 45)) AND ClampClosed AND WorkpiecePresent AND OuterLocated AND InnerLocated AND NestQualified AND FlangePrepared AND RollerQualified AND PathQualified AND (OuterThicknessMm >= 0.75) AND (OuterThicknessMm <= 0.85) AND RobotSafetyPermit AND RobotReady AND NOT RobotBusy AND NOT RobotDone AND RollerClear AND (LiveForceN <= 30.0) AND AxesStopped AND HeadHome;
    RollPermit := ((v_state = 20) OR (v_state = 25) OR (v_state = 45) OR (v_state = 50)) AND ClampClosed AND WorkpiecePresent AND OuterLocated AND InnerLocated AND NestQualified AND FlangePrepared AND RollerQualified AND PathQualified AND (OuterThicknessMm >= 0.75) AND (OuterThicknessMm <= 0.85) AND RobotSafetyPermit;
    RelieveCmd := ((v_state = 30) OR (v_state = 55)) AND ClampClosed AND RobotSafetyPermit AND RobotDone AND NOT RobotBusy;
    RecordAck := ((v_state = 35) OR (v_state = 60)) AND RollerClear AND (LiveForceN <= 30.0) AND AxesStopped;
    AbortCmd := (v_state = 999);
    ForceOffCmd := ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 45) AND (v_state <> 50));
    IF (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) THEN
        RequestedPass := 1;
    ELSIF (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) THEN
        RequestedPass := 2;
    ELSE
        RequestedPass := 0;
    END_IF;
    IF (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) THEN
        RequestedRecipe := 51;
    ELSIF (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) THEN
        RequestedRecipe := 52;
    ELSE
        RequestedRecipe := 0;
    END_IF;
    ProcessOK := (v_state = 90);
    ProcessNOK := (v_state = 91);
    Quarantine := (v_state = 91);
    InspectExecute := (v_state = 201) AND ClampOpen AND NOT ClampClosed AND RobotReady AND NOT RobotBusy AND NOT RobotDone AND HeadHome AND AxesStopped AND RollerClear AND (LiveForceN <= 30.0) AND InspectMethodQualified AND InspectAccessQualified AND ReleasedSupportQualified AND WorkpiecePresent AND OuterLocated AND InnerLocated AND PartStable AND PartClean AND HandlingPermission AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    InspectAck := (v_state = 203) AND ClampOpen AND NOT ClampClosed AND RobotReady AND NOT RobotBusy AND NOT RobotDone AND HeadHome AND AxesStopped AND RollerClear AND (LiveForceN <= 30.0);
    InspectAbort := (v_state = 999);
    IF (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204) THEN
        InspectRequest := 53;
    ELSE
        InspectRequest := 0;
    END_IF;
    UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND ClampOpen AND NOT ClampClosed AND RobotReady AND NOT RobotBusy AND NOT RobotDone AND HeadHome AND AxesStopped AND RollerClear AND (LiveForceN <= 30.0) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND HandlingPermission;
END_FUNCTION_BLOCK