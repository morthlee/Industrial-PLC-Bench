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
    SpringLocated : BOOL;
    NestQualified : BOOL;
    GuideQualified : BOOL;
    MethodQualified : BOOL;
    DrawingQualified : BOOL;
    CalibrationValid : BOOL;
    HeightCompensationValid : BOOL;
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    TestReady : BOOL;
    TestBusy : BOOL;
    TestDone : BOOL;
    TestAlarm : BOOL;
    AxisHome : BOOL;
    AxisStopped : BOOL;
    AxisHeld : BOOL;
    LoadRemoved : BOOL;
    RecordComplete : BOOL;
    ForceStable : BOOL;
    HeightStable : BOOL;
    HandlingPermission : BOOL;
    ResultStep : DINT;
    ResultRecipe : DINT;
    LiveHeightMm : REAL;
    LiveForceN : REAL;
    RecordHeightMm : REAL;
    RecordForceN : REAL;
    LengthReady : BOOL;
    LengthBusy : BOOL;
    LengthDone : BOOL;
    LengthAlarm : BOOL;
    LengthHeadHome : BOOL;
    LengthMethodQualified : BOOL;
    LengthCoverageComplete : BOOL;
    ReleasedSupportQualified : BOOL;
    PartStable : BOOL;
    ThermalReady : BOOL;
    LengthRecipe : DINT;
    FreeLengthMm : REAL;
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
    TestExecute : BOOL;
    TestAck : BOOL;
    TestAbort : BOOL;
    CompressionInhibit : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    UnloadPermit : BOOL;
    RequestedStep : DINT;
    RequestedRecipe : DINT;
    LengthExecute : BOOL;
    LengthAck : BOOL;
    LengthAbort : BOOL;
    LengthRequest : DINT;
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
    v_retained : BOOL := FALSE;
    v_firstStarted : BOOL := FALSE;
    v_firstSeen : BOOL := FALSE;
    v_firstQualified : BOOL := FALSE;
    v_firstCleared : BOOL := FALSE;
    v_secondStarted : BOOL := FALSE;
    v_secondSeen : BOOL := FALSE;
    v_secondQualified : BOOL := FALSE;
    v_secondCleared : BOOL := FALSE;
    v_returnStarted : BOOL := FALSE;
    v_returnSeen : BOOL := FALSE;
    v_returnCleared : BOOL := FALSE;
    v_releaseVerified : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_gapStarted : BOOL := FALSE;
    v_gapSeen : BOOL := FALSE;
    v_gapQualified : BOOL := FALSE;
    v_gapCleared : BOOL := FALSE;
    v_releasedForLength : BOOL := FALSE;
    v_lengthStarted : BOOL := FALSE;
    v_lengthQualified : BOOL := FALSE;
    v_firstLoadingForceN : REAL := 0.0;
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
    v_goto := v_state;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND NOT TestAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND TestReady AND NOT TestBusy AND NOT TestDone AND AxisHome AND AxisStopped AND AxisHeld AND LoadRemoved AND (LiveForceN <= 2.0) AND (LiveHeightMm >= 44.0) AND LengthReady AND NOT LengthBusy AND NOT LengthDone AND LengthHeadHome AND LengthMethodQualified AND ReleasedSupportQualified AND NOT LengthAlarm) AND (LiveHeightMm = LiveHeightMm AND (LiveHeightMm <= 3.4028234663852886e38) AND (LiveHeightMm >= -3.4028234663852886e38)) AND (LiveForceN = LiveForceN AND (LiveForceN <= 3.4028234663852886e38) AND (LiveForceN >= -3.4028234663852886e38)) AND (RecordHeightMm = RecordHeightMm AND (RecordHeightMm <= 3.4028234663852886e38) AND (RecordHeightMm >= -3.4028234663852886e38)) AND (RecordForceN = RecordForceN AND (RecordForceN <= 3.4028234663852886e38) AND (RecordForceN >= -3.4028234663852886e38)) AND (FreeLengthMm = FreeLengthMm AND (FreeLengthMm <= 3.4028234663852886e38) AND (FreeLengthMm >= -3.4028234663852886e38));
        IF ResetCmd AND v_resetGuard THEN
            v_recovered := TRUE;
            v_retained := FALSE;
            v_firstStarted := FALSE;
            v_firstSeen := FALSE;
            v_firstQualified := FALSE;
            v_firstCleared := FALSE;
            v_secondStarted := FALSE;
            v_secondSeen := FALSE;
            v_secondQualified := FALSE;
            v_secondCleared := FALSE;
            v_returnStarted := FALSE;
            v_returnSeen := FALSE;
            v_returnCleared := FALSE;
            v_releaseVerified := FALSE;
            v_rejectLatched := FALSE;
            v_gapStarted := FALSE;
            v_gapSeen := FALSE;
            v_gapQualified := FALSE;
            v_gapCleared := FALSE;
            v_releasedForLength := FALSE;
            v_lengthStarted := FALSE;
            v_lengthQualified := FALSE;
            v_firstLoadingForceN := 0.0;
            v_goto := 0;
            v_error := 0;
            v_transitioned := TRUE;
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
        ELSIF NOT (LiveHeightMm = LiveHeightMm AND (LiveHeightMm <= 3.4028234663852886e38) AND (LiveHeightMm >= -3.4028234663852886e38)) THEN
            v_faulted := TRUE;
            v_faultCode := 900;
        ELSIF NOT (LiveForceN = LiveForceN AND (LiveForceN <= 3.4028234663852886e38) AND (LiveForceN >= -3.4028234663852886e38)) THEN
            v_faulted := TRUE;
            v_faultCode := 901;
        ELSIF NOT (RecordHeightMm = RecordHeightMm AND (RecordHeightMm <= 3.4028234663852886e38) AND (RecordHeightMm >= -3.4028234663852886e38)) THEN
            v_faulted := TRUE;
            v_faultCode := 902;
        ELSIF NOT (RecordForceN = RecordForceN AND (RecordForceN <= 3.4028234663852886e38) AND (RecordForceN >= -3.4028234663852886e38)) THEN
            v_faulted := TRUE;
            v_faultCode := 903;
        ELSIF NOT (FreeLengthMm = FreeLengthMm AND (FreeLengthMm <= 3.4028234663852886e38) AND (FreeLengthMm >= -3.4028234663852886e38)) THEN
            v_faulted := TRUE;
            v_faultCode := 904;
        ELSIF TestAlarm THEN
            v_faulted := TRUE;
            v_faultCode := 5;
        ELSIF (ClampOpen AND ClampClosed) OR (TestBusy AND TestDone) THEN
            v_faulted := TRUE;
            v_faultCode := 6;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75)) AND (NOT WorkpiecePresent OR NOT (SpringLocated AND NestQualified AND GuideQualified AND MethodQualified AND DrawingQualified AND CalibrationValid AND HeightCompensationValid)) THEN
            v_faulted := TRUE;
            v_faultCode := 7;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) AND NOT (WorkpiecePresent AND SpringLocated AND ClampClosed AND NOT ClampOpen) THEN
            v_faulted := TRUE;
            v_faultCode := 8;
        ELSIF TestBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 200) AND (v_state <> 205) AND (v_state <> 210)) THEN
            v_faulted := TRUE;
            v_faultCode := 9;
        ELSIF TestDone AND ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 205) AND (v_state <> 210)) THEN
            v_faulted := TRUE;
            v_faultCode := 10;
        ELSIF ((v_state = 25) OR (v_state = 45) OR (v_state = 65) OR (v_state = 205)) AND NOT TestBusy AND NOT TestDone THEN
            v_faulted := TRUE;
            v_faultCode := 11;
        ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 45) OR (v_state = 50) OR (v_state = 65) OR (v_state = 70) OR (v_state = 205) OR (v_state = 210)) AND TestDone AND ((ResultRecipe <> 55) OR NOT RecordComplete) THEN
            v_faulted := TRUE;
            v_faultCode := 12;
        ELSIF ((v_state = 25) OR (v_state = 30)) AND TestDone AND ((ResultStep <> 1) OR NOT ForceStable OR NOT HeightStable OR (RecordHeightMm < 34.95) OR (RecordHeightMm > 35.05) OR NOT ((LiveHeightMm >= 34.95) AND (LiveHeightMm <= 35.05) AND AxisStopped AND AxisHeld)) THEN
            v_faulted := TRUE;
            v_faultCode := 13;
        ELSIF ((v_state = 45) OR (v_state = 50)) AND TestDone AND ((ResultStep <> 2) OR NOT ForceStable OR NOT HeightStable OR (RecordHeightMm < 29.95) OR (RecordHeightMm > 30.05) OR NOT ((LiveHeightMm >= 29.95) AND (LiveHeightMm <= 30.05) AND AxisStopped AND AxisHeld)) THEN
            v_faulted := TRUE;
            v_faultCode := 14;
        ELSIF ((v_state = 65) OR (v_state = 70)) AND TestDone AND (ResultStep <> 3) THEN
            v_faulted := TRUE;
            v_faultCode := 15;
        ELSIF ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 999)) AND NOT (TestReady AND NOT TestBusy AND NOT TestDone) THEN
            v_faulted := TRUE;
            v_faultCode := 16;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND NOT (AxisHome AND AxisStopped AND AxisHeld AND LoadRemoved AND (LiveForceN <= 2.0) AND (LiveHeightMm >= 44.0)) THEN
            v_faulted := TRUE;
            v_faultCode := 17;
        ELSIF (v_state = 20) AND NOT TestBusy AND NOT (AxisHome AND AxisStopped AND AxisHeld AND LoadRemoved AND (LiveForceN <= 2.0) AND (LiveHeightMm >= 44.0)) THEN
            v_faulted := TRUE;
            v_faultCode := 18;
        ELSIF ((v_state = 35) OR (v_state = 40)) AND NOT TestBusy AND NOT ((LiveHeightMm >= 34.95) AND (LiveHeightMm <= 35.05) AND AxisStopped AND AxisHeld) THEN
            v_faulted := TRUE;
            v_faultCode := 19;
        ELSIF (v_state = 55) AND NOT ((LiveHeightMm >= 29.95) AND (LiveHeightMm <= 30.05) AND AxisStopped AND AxisHeld) THEN
            v_faulted := TRUE;
            v_faultCode := 20;
        ELSIF (LiveHeightMm < 28.0) OR (LiveHeightMm > 60.0) OR (LiveForceN < 0.0) OR (LiveForceN > 260.0) OR (RecordHeightMm < 0.0) OR (RecordHeightMm > 60.0) OR (RecordForceN < 0.0) OR (RecordForceN > 260.0) THEN
            v_faulted := TRUE;
            v_faultCode := 21;
        ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 215)) AND (NOT (WorkpiecePresent AND SpringLocated AND ClampClosed AND NOT ClampOpen) OR NOT (NestQualified AND GuideQualified AND MethodQualified AND DrawingQualified AND CalibrationValid AND HeightCompensationValid)) THEN
            v_faulted := TRUE;
            v_faultCode := 700;
        ELSIF (v_state = 200) AND NOT TestBusy AND NOT ((LiveHeightMm >= 29.95) AND (LiveHeightMm <= 30.05) AND AxisStopped AND AxisHeld) THEN
            v_faulted := TRUE;
            v_faultCode := 701;
        ELSIF ((v_state = 205) OR (v_state = 210)) AND TestDone AND ((ResultStep <> 4) OR NOT ForceStable OR NOT HeightStable OR (RecordHeightMm < 34.95) OR (RecordHeightMm > 35.05) OR NOT ((LiveHeightMm >= 34.95) AND (LiveHeightMm <= 35.05) AND AxisStopped AND AxisHeld)) THEN
            v_faulted := TRUE;
            v_faultCode := 702;
        ELSIF (v_state = 215) AND NOT ((LiveHeightMm >= 34.95) AND (LiveHeightMm <= 35.05) AND AxisStopped AND AxisHeld) THEN
            v_faulted := TRUE;
            v_faultCode := 703;
        ELSIF LengthAlarm THEN
            v_faulted := TRUE;
            v_faultCode := 710;
        ELSIF LengthBusy AND LengthDone THEN
            v_faulted := TRUE;
            v_faultCode := 711;
        ELSIF LengthBusy AND ((v_state <> 301) AND (v_state <> 302) AND (v_state <> 303)) THEN
            v_faulted := TRUE;
            v_faultCode := 712;
        ELSIF LengthDone AND ((v_state <> 302) AND (v_state <> 303)) THEN
            v_faulted := TRUE;
            v_faultCode := 713;
        ELSIF (v_state = 302) AND NOT LengthBusy AND NOT LengthDone THEN
            v_faulted := TRUE;
            v_faultCode := 714;
        ELSIF ((v_state = 302) OR (v_state = 303)) AND LengthDone AND ((LengthRecipe <> 56) OR NOT LengthCoverageComplete) THEN
            v_faulted := TRUE;
            v_faultCode := 715;
        ELSIF ((v_state = 300) OR (v_state = 301) OR (v_state = 302) OR (v_state = 303) OR (v_state = 304)) AND (NOT (ClampOpen AND NOT ClampClosed AND AxisHome AND AxisStopped AND AxisHeld AND LoadRemoved AND (LiveForceN <= 2.0) AND (LiveHeightMm >= 44.0) AND TestReady AND NOT TestBusy AND NOT TestDone) OR NOT WorkpiecePresent OR NOT SpringLocated OR NOT (LengthMethodQualified AND ReleasedSupportQualified)) THEN
            v_faulted := TRUE;
            v_faultCode := 716;
        ELSIF ((v_state = 301) OR (v_state = 302) OR (v_state = 303)) AND NOT (WorkpiecePresent AND SpringLocated AND PartStable AND ThermalReady) THEN
            v_faulted := TRUE;
            v_faultCode := 717;
        ELSIF ((v_state <> 301) AND (v_state <> 302) AND (v_state <> 303) AND (v_state <> 304) AND (v_state <> 999)) AND NOT (LengthReady AND NOT LengthBusy AND NOT LengthDone AND LengthHeadHome) THEN
            v_faulted := TRUE;
            v_faultCode := 718;
        ELSIF (FreeLengthMm < 0.0) OR (FreeLengthMm > 60.0) THEN
            v_faulted := TRUE;
            v_faultCode := 719;
        END_IF;

        IF v_faulted THEN
            v_goto := 999;
            v_error := v_faultCode;
            v_transitioned := TRUE;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND SpringLocated AND NestQualified AND GuideQualified AND MethodQualified AND DrawingQualified AND CalibrationValid AND HeightCompensationValid AND ClampOpen AND NOT ClampClosed AND TestReady AND NOT TestBusy AND NOT TestDone AND AxisHome AND AxisStopped AND AxisHeld AND LoadRemoved AND (LiveForceN <= 2.0) AND (LiveHeightMm >= 44.0) AND LengthMethodQualified AND ReleasedSupportQualified AND LengthReady AND NOT LengthBusy AND NOT LengthDone AND LengthHeadHome THEN
                        v_goto := 10;
                        v_retained := FALSE;
                        v_firstStarted := FALSE;
                        v_firstSeen := FALSE;
                        v_firstQualified := FALSE;
                        v_firstCleared := FALSE;
                        v_secondStarted := FALSE;
                        v_secondSeen := FALSE;
                        v_secondQualified := FALSE;
                        v_secondCleared := FALSE;
                        v_returnStarted := FALSE;
                        v_returnSeen := FALSE;
                        v_returnCleared := FALSE;
                        v_releaseVerified := FALSE;
                        v_rejectLatched := FALSE;
                        v_gapStarted := FALSE;
                        v_gapSeen := FALSE;
                        v_gapQualified := FALSE;
                        v_gapCleared := FALSE;
                        v_releasedForLength := FALSE;
                        v_lengthStarted := FALSE;
                        v_lengthQualified := FALSE;
                        v_firstLoadingForceN := 0.0;
                        v_transitioned := TRUE;
                    END_IF;
                10:
                    IF WorkpiecePresent AND SpringLocated AND ClampClosed AND NOT ClampOpen THEN
                        v_goto := 20;
                        v_retained := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 110;
                        v_transitioned := TRUE;
                    END_IF;
                20:
                    IF TestBusy THEN
                        v_goto := 25;
                        v_firstStarted := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 120;
                        v_transitioned := TRUE;
                    END_IF;
                25:
                    IF TestDone AND NOT TestBusy AND (RecordForceN >= 90.0) AND (RecordForceN <= 110.0) THEN
                        v_goto := 30;
                        v_firstSeen := TRUE;
                        v_firstQualified := TRUE;
                        v_firstLoadingForceN := RecordForceN;
                        v_transitioned := TRUE;
                    ELSIF TestDone AND NOT TestBusy THEN
                        v_goto := 30;
                        v_firstSeen := TRUE;
                        v_rejectLatched := TRUE;
                        v_firstLoadingForceN := RecordForceN;
                        v_firstQualified := FALSE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 125;
                        v_transitioned := TRUE;
                    END_IF;
                30:
                    IF TestReady AND NOT TestBusy AND NOT TestDone THEN
                        v_goto := 35;
                        v_firstCleared := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 130;
                        v_transitioned := TRUE;
                    END_IF;
                35:
                    IF (LiveHeightMm >= 34.95) AND (LiveHeightMm <= 35.05) AND AxisStopped AND AxisHeld AND v_rejectLatched THEN
                        v_goto := 60;
                        v_transitioned := TRUE;
                    ELSIF (LiveHeightMm >= 34.95) AND (LiveHeightMm <= 35.05) AND AxisStopped AND AxisHeld AND v_firstQualified AND NOT v_rejectLatched THEN
                        v_goto := 40;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 135;
                        v_transitioned := TRUE;
                    END_IF;
                40:
                    IF TestBusy THEN
                        v_goto := 45;
                        v_secondStarted := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 140;
                        v_transitioned := TRUE;
                    END_IF;
                45:
                    IF TestDone AND NOT TestBusy AND (RecordForceN >= 190.0) AND (RecordForceN <= 210.0) THEN
                        v_goto := 50;
                        v_secondSeen := TRUE;
                        v_secondQualified := TRUE;
                        v_transitioned := TRUE;
                    ELSIF TestDone AND NOT TestBusy THEN
                        v_goto := 50;
                        v_secondSeen := TRUE;
                        v_rejectLatched := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 145;
                        v_transitioned := TRUE;
                    END_IF;
                50:
                    IF TestReady AND NOT TestBusy AND NOT TestDone THEN
                        v_goto := 55;
                        v_secondCleared := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 150;
                        v_transitioned := TRUE;
                    END_IF;
                55:
                    IF (LiveHeightMm >= 29.95) AND (LiveHeightMm <= 30.05) AND AxisStopped AND AxisHeld AND v_rejectLatched THEN
                        v_goto := 60;
                        v_transitioned := TRUE;
                    ELSIF (LiveHeightMm >= 29.95) AND (LiveHeightMm <= 30.05) AND AxisStopped AND AxisHeld AND NOT v_rejectLatched AND v_secondQualified THEN
                        v_goto := 200;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 155;
                        v_transitioned := TRUE;
                    END_IF;
                60:
                    IF TestBusy THEN
                        v_goto := 65;
                        v_returnStarted := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 160;
                        v_transitioned := TRUE;
                    END_IF;
                65:
                    IF TestDone AND NOT TestBusy THEN
                        v_goto := 70;
                        v_returnSeen := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 165;
                        v_transitioned := TRUE;
                    END_IF;
                70:
                    IF TestReady AND NOT TestBusy AND NOT TestDone THEN
                        v_goto := 72;
                        v_returnCleared := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 170;
                        v_transitioned := TRUE;
                    END_IF;
                72:
                    IF AxisHome AND AxisStopped AND AxisHeld AND LoadRemoved AND (LiveForceN <= 2.0) AND (LiveHeightMm >= 44.0) THEN
                        v_goto := 75;
                        v_releaseVerified := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 172;
                        v_transitioned := TRUE;
                    END_IF;
                75:
                    IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
                        v_goto := 91;
                        v_retained := FALSE;
                        v_transitioned := TRUE;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_firstQualified AND v_secondQualified AND NOT v_rejectLatched THEN
                        v_goto := 300;
                        v_retained := FALSE;
                        v_releasedForLength := TRUE;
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
                    IF TestBusy THEN
                        v_goto := 205;
                        v_gapStarted := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 300;
                        v_transitioned := TRUE;
                    END_IF;
                205:
                    IF TestDone AND NOT TestBusy AND ((v_firstLoadingForceN - RecordForceN) >= 0.0) AND ((v_firstLoadingForceN - RecordForceN) <= 8.0) THEN
                        v_goto := 210;
                        v_gapSeen := TRUE;
                        v_gapQualified := TRUE;
                        v_transitioned := TRUE;
                    ELSIF TestDone AND NOT TestBusy THEN
                        v_goto := 210;
                        v_gapSeen := TRUE;
                        v_rejectLatched := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 305;
                        v_transitioned := TRUE;
                    END_IF;
                210:
                    IF TestReady AND NOT TestBusy AND NOT TestDone THEN
                        v_goto := 215;
                        v_gapCleared := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 310;
                        v_transitioned := TRUE;
                    END_IF;
                215:
                    IF (LiveHeightMm >= 34.95) AND (LiveHeightMm <= 35.05) AND AxisStopped AND AxisHeld THEN
                        v_goto := 60;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 315;
                        v_transitioned := TRUE;
                    END_IF;
                300:
                    IF v_elapsedMs >= 300 AND WorkpiecePresent AND SpringLocated AND PartStable AND ThermalReady AND LengthReady AND NOT LengthBusy AND NOT LengthDone AND LengthHeadHome THEN
                        v_goto := 301;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 400;
                        v_transitioned := TRUE;
                    END_IF;
                301:
                    IF LengthBusy THEN
                        v_goto := 302;
                        v_lengthStarted := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 401;
                        v_transitioned := TRUE;
                    END_IF;
                302:
                    IF LengthDone AND NOT LengthBusy AND (FreeLengthMm >= 39.8) AND (FreeLengthMm <= 40.2) THEN
                        v_goto := 303;
                        v_lengthQualified := TRUE;
                        v_transitioned := TRUE;
                    ELSIF LengthDone AND NOT LengthBusy THEN
                        v_goto := 303;
                        v_rejectLatched := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 402;
                        v_transitioned := TRUE;
                    END_IF;
                303:
                    IF LengthReady AND NOT LengthBusy AND NOT LengthDone THEN
                        v_goto := 304;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 403;
                        v_transitioned := TRUE;
                    END_IF;
                304:
                    IF LengthReady AND NOT LengthBusy AND NOT LengthDone AND LengthHeadHome AND v_rejectLatched THEN
                        v_goto := 91;
                        v_transitioned := TRUE;
                    ELSIF LengthReady AND NOT LengthBusy AND NOT LengthDone AND LengthHeadHome AND v_lengthQualified AND NOT v_rejectLatched THEN
                        v_goto := 90;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_goto := 999;
                        v_error := 404;
                        v_transitioned := TRUE;
                    END_IF;
            END_CASE;
        END_IF;
    END_IF;

    IF v_transitioned THEN
        v_state := v_goto;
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
    ClampCloseCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) OR ((v_state = 999) AND v_retained AND NOT v_releasedForLength AND NOT ClampOpen)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 215));
    ClampOpenCmd := (v_state = 75) AND TestReady AND NOT TestBusy AND NOT TestDone AND AxisHome AND AxisStopped AND AxisHeld AND LoadRemoved AND (LiveForceN <= 2.0) AND (LiveHeightMm >= 44.0) AND HandlingPermission;
    TestExecute := (((v_state = 20) OR (v_state = 40) OR (v_state = 60)) AND WorkpiecePresent AND SpringLocated AND ClampClosed AND NOT ClampOpen AND SpringLocated AND NestQualified AND GuideQualified AND MethodQualified AND DrawingQualified AND CalibrationValid AND HeightCompensationValid AND TestReady AND NOT TestBusy AND NOT TestDone AND AxisStopped AND AxisHeld AND ((v_state <> 20) OR (AxisHome AND AxisStopped AND AxisHeld AND LoadRemoved AND (LiveForceN <= 2.0) AND (LiveHeightMm >= 44.0))) AND ((v_state <> 40) OR ((LiveHeightMm >= 34.95) AND (LiveHeightMm <= 35.05) AND AxisStopped AND AxisHeld))) OR ((v_state = 200) AND WorkpiecePresent AND SpringLocated AND ClampClosed AND NOT ClampOpen AND NestQualified AND GuideQualified AND MethodQualified AND DrawingQualified AND CalibrationValid AND HeightCompensationValid AND TestReady AND NOT TestBusy AND NOT TestDone AND (LiveHeightMm >= 29.95) AND (LiveHeightMm <= 30.05) AND AxisStopped AND AxisHeld);
    TestAck := ((v_state = 30) OR (v_state = 50) OR (v_state = 70)) OR (v_state = 210);
    TestAbort := (v_state = 999);
    CompressionInhibit := ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 55));
    IF (v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 215) THEN
        RequestedStep := 4;
    ELSIF (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) THEN
        RequestedStep := 1;
    ELSIF (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) THEN
        RequestedStep := 2;
    ELSIF (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75) THEN
        RequestedStep := 3;
    ELSE
        RequestedStep := 0;
    END_IF;
    RequestedRecipe := 55;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := v_rejectLatched OR ((v_state = 999) AND v_firstStarted);
    UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND AxisHome AND AxisStopped AND AxisHeld AND LoadRemoved AND (LiveForceN <= 2.0) AND (LiveHeightMm >= 44.0) AND TestReady AND NOT TestBusy AND NOT TestDone AND ClampOpen AND NOT ClampClosed AND HandlingPermission AND LengthReady AND NOT LengthBusy AND NOT LengthDone AND LengthHeadHome;
    LengthExecute := (v_state = 301) AND ClampOpen AND NOT ClampClosed AND AxisHome AND AxisStopped AND AxisHeld AND LoadRemoved AND (LiveForceN <= 2.0) AND (LiveHeightMm >= 44.0) AND TestReady AND NOT TestBusy AND NOT TestDone AND LengthMethodQualified AND ReleasedSupportQualified AND WorkpiecePresent AND SpringLocated AND PartStable AND ThermalReady AND LengthReady AND NOT LengthBusy AND NOT LengthDone AND LengthHeadHome;
    LengthAck := (v_state = 303) AND ClampOpen AND NOT ClampClosed AND AxisHome AND AxisStopped AND AxisHeld AND LoadRemoved AND (LiveForceN <= 2.0) AND (LiveHeightMm >= 44.0) AND TestReady AND NOT TestBusy AND NOT TestDone;
    LengthAbort := (v_state = 999);
    IF (v_state = 300) OR (v_state = 301) OR (v_state = 302) OR (v_state = 303) OR (v_state = 304) THEN
        LengthRequest := 56;
    ELSE
        LengthRequest := 0;
    END_IF;

END_FUNCTION_BLOCK