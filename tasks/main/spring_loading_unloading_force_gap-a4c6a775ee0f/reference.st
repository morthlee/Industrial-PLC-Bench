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

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND NOT TestAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND TestReady AND NOT TestBusy AND NOT TestDone AND AxisHome AND AxisStopped AND AxisHeld AND LoadRemoved AND (LiveForceN <= 2.0) AND (LiveHeightMm >= 44.0)) AND (LiveHeightMm = LiveHeightMm AND (LiveHeightMm <= 3.4028234663852886E38) AND (LiveHeightMm >= -3.4028234663852886E38)) AND (LiveForceN = LiveForceN AND (LiveForceN <= 3.4028234663852886E38) AND (LiveForceN >= -3.4028234663852886E38)) AND (RecordHeightMm = RecordHeightMm AND (RecordHeightMm <= 3.4028234663852886E38) AND (RecordHeightMm >= -3.4028234663852886E38)) AND (RecordForceN = RecordForceN AND (RecordForceN <= 3.4028234663852886E38) AND (RecordForceN >= -3.4028234663852886E38));
    IF ResetCmd AND v_resetGuard THEN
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
    ELSIF NOT (LiveHeightMm = LiveHeightMm AND (LiveHeightMm <= 3.4028234663852886E38) AND (LiveHeightMm >= -3.4028234663852886E38)) THEN
        v_state := 999;
        v_error := 900;
    ELSIF NOT (LiveForceN = LiveForceN AND (LiveForceN <= 3.4028234663852886E38) AND (LiveForceN >= -3.4028234663852886E38)) THEN
        v_state := 999;
        v_error := 901;
    ELSIF NOT (RecordHeightMm = RecordHeightMm AND (RecordHeightMm <= 3.4028234663852886E38) AND (RecordHeightMm >= -3.4028234663852886E38)) THEN
        v_state := 999;
        v_error := 902;
    ELSIF NOT (RecordForceN = RecordForceN AND (RecordForceN <= 3.4028234663852886E38) AND (RecordForceN >= -3.4028234663852886E38)) THEN
        v_state := 999;
        v_error := 903;
    ELSIF TestAlarm THEN
        v_state := 999;
        v_error := 5;
    ELSIF (ClampOpen AND ClampClosed) OR (TestBusy AND TestDone) THEN
        v_state := 999;
        v_error := 6;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75)) AND (NOT WorkpiecePresent OR NOT (SpringLocated AND NestQualified AND GuideQualified AND MethodQualified AND DrawingQualified AND CalibrationValid AND HeightCompensationValid)) THEN
        v_state := 999;
        v_error := 7;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) AND NOT (WorkpiecePresent AND SpringLocated AND ClampClosed AND NOT ClampOpen) THEN
        v_state := 999;
        v_error := 8;
    ELSIF TestBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 200) AND (v_state <> 205) AND (v_state <> 210)) THEN
        v_state := 999;
        v_error := 9;
    ELSIF TestDone AND ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 205) AND (v_state <> 210)) THEN
        v_state := 999;
        v_error := 10;
    ELSIF ((v_state = 25) OR (v_state = 45) OR (v_state = 65) OR (v_state = 205)) AND NOT TestBusy AND NOT TestDone THEN
        v_state := 999;
        v_error := 11;
    ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 45) OR (v_state = 50) OR (v_state = 65) OR (v_state = 70) OR (v_state = 205) OR (v_state = 210)) AND TestDone AND (ResultRecipe <> 55 OR NOT RecordComplete) THEN
        v_state := 999;
        v_error := 12;
    ELSIF ((v_state = 25) OR (v_state = 30)) AND TestDone AND (ResultStep <> 1 OR NOT ForceStable OR NOT HeightStable OR (RecordHeightMm < 34.95) OR (RecordHeightMm > 35.05) OR NOT ((LiveHeightMm >= 34.95) AND (LiveHeightMm <= 35.05) AND AxisStopped AND AxisHeld)) THEN
        v_state := 999;
        v_error := 13;
    ELSIF ((v_state = 45) OR (v_state = 50)) AND TestDone AND (ResultStep <> 2 OR NOT ForceStable OR NOT HeightStable OR (RecordHeightMm < 29.95) OR (RecordHeightMm > 30.05) OR NOT ((LiveHeightMm >= 29.95) AND (LiveHeightMm <= 30.05) AND AxisStopped AND AxisHeld)) THEN
        v_state := 999;
        v_error := 14;
    ELSIF ((v_state = 65) OR (v_state = 70)) AND TestDone AND (ResultStep <> 3) THEN
        v_state := 999;
        v_error := 15;
    ELSIF ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 999)) AND NOT (TestReady AND NOT TestBusy AND NOT TestDone) THEN
        v_state := 999;
        v_error := 16;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND NOT (AxisHome AND AxisStopped AND AxisHeld AND LoadRemoved AND (LiveForceN <= 2.0) AND (LiveHeightMm >= 44.0)) THEN
        v_state := 999;
        v_error := 17;
    ELSIF (v_state = 20) AND NOT TestBusy AND NOT (AxisHome AND AxisStopped AND AxisHeld AND LoadRemoved AND (LiveForceN <= 2.0) AND (LiveHeightMm >= 44.0)) THEN
        v_state := 999;
        v_error := 18;
    ELSIF ((v_state = 35) OR (v_state = 40)) AND NOT TestBusy AND NOT ((LiveHeightMm >= 34.95) AND (LiveHeightMm <= 35.05) AND AxisStopped AND AxisHeld) THEN
        v_state := 999;
        v_error := 19;
    ELSIF (v_state = 55) AND NOT ((LiveHeightMm >= 29.95) AND (LiveHeightMm <= 30.05) AND AxisStopped AND AxisHeld) THEN
        v_state := 999;
        v_error := 20;
    ELSIF (LiveHeightMm < 28.0) OR (LiveHeightMm > 60.0) OR (LiveForceN < 0.0) OR (LiveForceN > 260.0) OR (RecordHeightMm < 0.0) OR (RecordHeightMm > 60.0) OR (RecordForceN < 0.0) OR (RecordForceN > 260.0) THEN
        v_state := 999;
        v_error := 21;
    ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 215)) AND (NOT (WorkpiecePresent AND SpringLocated AND ClampClosed AND NOT ClampOpen) OR NOT (NestQualified AND GuideQualified AND MethodQualified AND DrawingQualified AND CalibrationValid AND HeightCompensationValid)) THEN
        v_state := 999;
        v_error := 700;
    ELSIF (v_state = 200) AND NOT TestBusy AND NOT ((LiveHeightMm >= 29.95) AND (LiveHeightMm <= 30.05) AND AxisStopped AND AxisHeld) THEN
        v_state := 999;
        v_error := 701;
    ELSIF ((v_state = 205) OR (v_state = 210)) AND TestDone AND (ResultStep <> 4 OR NOT ForceStable OR NOT HeightStable OR (RecordHeightMm < 34.95) OR (RecordHeightMm > 35.05) OR NOT ((LiveHeightMm >= 34.95) AND (LiveHeightMm <= 35.05) AND AxisStopped AND AxisHeld)) THEN
        v_state := 999;
        v_error := 702;
    ELSIF (v_state = 215) AND NOT ((LiveHeightMm >= 34.95) AND (LiveHeightMm <= 35.05) AND AxisStopped AND AxisHeld) THEN
        v_state := 999;
        v_error := 703;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND SpringLocated AND NestQualified AND GuideQualified AND MethodQualified AND DrawingQualified AND CalibrationValid AND HeightCompensationValid AND ClampOpen AND NOT ClampClosed AND TestReady AND NOT TestBusy AND NOT TestDone AND AxisHome AND AxisStopped AND AxisHeld AND LoadRemoved AND (LiveForceN <= 2.0) AND (LiveHeightMm >= 44.0) THEN
                    v_state := 10;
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
                END_IF;
            10:
                IF WorkpiecePresent AND SpringLocated AND ClampClosed AND NOT ClampOpen THEN
                    v_state := 20;
                    v_retained := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 110;
                END_IF;
            20:
                IF TestBusy THEN
                    v_state := 25;
                    v_firstStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            25:
                IF TestDone AND NOT TestBusy AND (RecordForceN >= 90.0) AND (RecordForceN <= 110.0) THEN
                    v_state := 30;
                    v_firstSeen := TRUE;
                    v_firstQualified := TRUE;
                    v_firstLoadingForceN := RecordForceN;
                ELSIF TestDone AND NOT TestBusy THEN
                    v_state := 30;
                    v_firstSeen := TRUE;
                    v_rejectLatched := TRUE;
                    v_firstLoadingForceN := RecordForceN;
                    v_firstQualified := FALSE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 125;
                END_IF;
            30:
                IF TestReady AND NOT TestBusy AND NOT TestDone THEN
                    v_state := 35;
                    v_firstCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            35:
                IF (LiveHeightMm >= 34.95) AND (LiveHeightMm <= 35.05) AND AxisStopped AND AxisHeld AND v_rejectLatched THEN
                    v_state := 60;
                ELSIF (LiveHeightMm >= 34.95) AND (LiveHeightMm <= 35.05) AND AxisStopped AND AxisHeld AND v_firstQualified AND NOT v_rejectLatched THEN
                    v_state := 40;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 135;
                END_IF;
            40:
                IF TestBusy THEN
                    v_state := 45;
                    v_secondStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            45:
                IF TestDone AND NOT TestBusy AND (RecordForceN >= 190.0) AND (RecordForceN <= 210.0) THEN
                    v_state := 50;
                    v_secondSeen := TRUE;
                    v_secondQualified := TRUE;
                ELSIF TestDone AND NOT TestBusy THEN
                    v_state := 50;
                    v_secondSeen := TRUE;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 145;
                END_IF;
            50:
                IF TestReady AND NOT TestBusy AND NOT TestDone THEN
                    v_state := 55;
                    v_secondCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            55:
                IF (LiveHeightMm >= 29.95) AND (LiveHeightMm <= 30.05) AND AxisStopped AND AxisHeld AND v_rejectLatched THEN
                    v_state := 60;
                ELSIF (LiveHeightMm >= 29.95) AND (LiveHeightMm <= 30.05) AND AxisStopped AND AxisHeld AND NOT v_rejectLatched AND v_secondQualified THEN
                    v_state := 200;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 155;
                END_IF;
            60:
                IF TestBusy THEN
                    v_state := 65;
                    v_returnStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            65:
                IF TestDone AND NOT TestBusy THEN
                    v_state := 70;
                    v_returnSeen := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 165;
                END_IF;
            70:
                IF TestReady AND NOT TestBusy AND NOT TestDone THEN
                    v_state := 72;
                    v_returnCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 170;
                END_IF;
            72:
                IF AxisHome AND AxisStopped AND AxisHeld AND LoadRemoved AND (LiveForceN <= 2.0) AND (LiveHeightMm >= 44.0) THEN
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
                ELSIF ClampOpen AND NOT ClampClosed AND v_firstQualified AND v_secondQualified AND NOT v_rejectLatched THEN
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
            200:
                IF TestBusy THEN
                    v_state := 205;
                    v_gapStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 300;
                END_IF;
            205:
                IF TestDone AND NOT TestBusy AND ((v_firstLoadingForceN - RecordForceN) >= 0.0) AND ((v_firstLoadingForceN - RecordForceN) <= 8.0) THEN
                    v_state := 210;
                    v_gapSeen := TRUE;
                    v_gapQualified := TRUE;
                ELSIF TestDone AND NOT TestBusy THEN
                    v_state := 210;
                    v_gapSeen := TRUE;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 305;
                END_IF;
            210:
                IF TestReady AND NOT TestBusy AND NOT TestDone THEN
                    v_state := 215;
                    v_gapCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 310;
                END_IF;
            215:
                IF (LiveHeightMm >= 34.95) AND (LiveHeightMm <= 35.05) AND AxisStopped AND AxisHeld THEN
                    v_state := 60;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 315;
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
ClampCloseCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) OR ((v_state = 999) AND v_retained AND NOT ClampOpen)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 215));
ClampOpenCmd := (v_state = 75) AND TestReady AND NOT TestBusy AND NOT TestDone AND AxisHome AND AxisStopped AND AxisHeld AND LoadRemoved AND (LiveForceN <= 2.0) AND (LiveHeightMm >= 44.0) AND HandlingPermission;
TestExecute := ((((v_state = 20) OR (v_state = 40) OR (v_state = 60)) AND WorkpiecePresent AND SpringLocated AND ClampClosed AND NOT ClampOpen AND NestQualified AND GuideQualified AND MethodQualified AND DrawingQualified AND CalibrationValid AND HeightCompensationValid AND TestReady AND NOT TestBusy AND NOT TestDone AND AxisStopped AND AxisHeld AND ((v_state <> 20) OR (AxisHome AND AxisStopped AND AxisHeld AND LoadRemoved AND (LiveForceN <= 2.0) AND (LiveHeightMm >= 44.0))) AND ((v_state <> 40) OR ((LiveHeightMm >= 34.95) AND (LiveHeightMm <= 35.05) AND AxisStopped AND AxisHeld))) OR ((v_state = 200) AND WorkpiecePresent AND SpringLocated AND ClampClosed AND NOT ClampOpen AND NestQualified AND GuideQualified AND MethodQualified AND DrawingQualified AND CalibrationValid AND HeightCompensationValid AND TestReady AND NOT TestBusy AND NOT TestDone AND (LiveHeightMm >= 29.95) AND (LiveHeightMm <= 30.05) AND AxisStopped AND AxisHeld));
TestAck := ((v_state = 30) OR (v_state = 50) OR (v_state = 70) OR (v_state = 210));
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
UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND AxisHome AND AxisStopped AND AxisHeld AND LoadRemoved AND (LiveForceN <= 2.0) AND (LiveHeightMm >= 44.0) AND TestReady AND NOT TestBusy AND NOT TestDone AND ClampOpen AND NOT ClampClosed AND HandlingPermission;

END_FUNCTION_BLOCK