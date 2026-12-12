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
    GripOpen : BOOL;
    GripClosed : BOOL;
    BladeOpen : BOOL;
    BladeClosed : BOOL;
    CarriageHome : BOOL;
    AtStripEnd : BOOL;
    AtCrimp : BOOL;
    SlugClear : BOOL;
    TerminalReady : BOOL;
    PressHome : BOOL;
    PressDone : BOOL;
    PressReady : BOOL;
    PressAlarm : BOOL;
    AirOK : BOOL;
    StripLengthMm : REAL;
    CrimpHeightMm : REAL;
    PeakForceN : REAL;
    SealReady : BOOL;
    SealBusy : BOOL;
    SealDone : BOOL;
    SealHome : BOOL;
    SealAlarm : BOOL;
    SealStock : BOOL;
    TrackMatched : BOOL;
    SealOnWire : BOOL;
    SealPositionMm : REAL;
    VisionReady : BOOL;
    VisionBusy : BOOL;
    VisionDone : BOOL;
    VisionOK : BOOL;
    VisionAlarm : BOOL;
    VisionJob : DINT;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    GripCloseCmd : BOOL;
    GripOpenCmd : BOOL;
    BladeCloseCmd : BOOL;
    BladeOpenCmd : BOOL;
    StripPullCmd : BOOL;
    SlugBlowCmd : BOOL;
    TransferCmd : BOOL;
    CrimpExecute : BOOL;
    PressAck : BOOL;
    CarriageReturnCmd : BOOL;
    AbortCmd : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    SealExecute : BOOL;
    SealAck : BOOL;
    SealAbort : BOOL;
    TargetSealPositionMm : REAL;
    VisionExecute : BOOL;
    VisionAck : BOOL;
    VisionAbort : BOOL;
    VisionJobRequest : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_stripped : BOOL := FALSE;
    v_qualified : BOOL := FALSE;
    v_sealed : BOOL := FALSE;
    v_stripOptPassed : BOOL := FALSE;
    v_crimpOptPassed : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    fb_edge : User_RiseEdge;
END_VAR

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    IF v_state = 999 THEN
        IF ResetCmd AND (SafetyOK AND AirOK AND PressReady AND NOT PressAlarm AND PressHome AND NOT PressDone AND GripOpen AND NOT GripClosed AND BladeOpen AND NOT BladeClosed AND CarriageHome AND NOT AtStripEnd AND NOT AtCrimp AND SealReady AND SealHome AND NOT SealBusy AND NOT SealDone AND NOT SealAlarm AND TrackMatched AND VisionReady AND NOT VisionBusy AND NOT VisionDone AND NOT VisionAlarm) AND (StripLengthMm = StripLengthMm AND StripLengthMm <= 3.4028234663852886e38 AND StripLengthMm >= -3.4028234663852886e38) AND (CrimpHeightMm = CrimpHeightMm AND CrimpHeightMm <= 3.4028234663852886e38 AND CrimpHeightMm >= -3.4028234663852886e38) AND (PeakForceN = PeakForceN AND PeakForceN <= 3.4028234663852886e38 AND PeakForceN >= -3.4028234663852886e38) AND (SealPositionMm = SealPositionMm AND SealPositionMm <= 3.4028234663852886e38 AND SealPositionMm >= -3.4028234663852886e38) THEN
            v_stripped := FALSE;
            v_qualified := FALSE;
            v_sealed := FALSE;
            v_stripOptPassed := FALSE;
            v_crimpOptPassed := FALSE;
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
        ELSIF (CycleMs <= 0 OR CycleMs > 100) THEN
            v_state := 999;
            v_error := 4;
        ELSIF NOT (StripLengthMm = StripLengthMm AND StripLengthMm <= 3.4028234663852886e38 AND StripLengthMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (CrimpHeightMm = CrimpHeightMm AND CrimpHeightMm <= 3.4028234663852886e38 AND CrimpHeightMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (PeakForceN = PeakForceN AND PeakForceN <= 3.4028234663852886e38 AND PeakForceN >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT (SealPositionMm = SealPositionMm AND SealPositionMm <= 3.4028234663852886e38 AND SealPositionMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 903;
        ELSIF (NOT AirOK OR NOT PressReady OR PressAlarm) THEN
            v_state := 999;
            v_error := 5;
        ELSIF ((GripOpen AND GripClosed) OR (BladeOpen AND BladeClosed)) THEN
            v_state := 999;
            v_error := 10;
        ELSIF ((CarriageHome AND (AtStripEnd OR AtCrimp)) OR (AtStripEnd AND AtCrimp)) THEN
            v_state := 999;
            v_error := 11;
        ELSIF ((v_state = 20 OR v_state = 30 OR v_state = 40 OR v_state = 45 OR v_state = 50 OR v_state = 60 OR v_state = 65 OR v_state = 70) AND NOT GripClosed) THEN
            v_state := 999;
            v_error := 12;
        ELSIF ((v_state = 10 OR v_state = 20 OR v_state = 30 OR v_state = 40 OR v_state = 45 OR v_state = 50 OR v_state = 60 OR v_state = 65 OR v_state = 70) AND NOT WorkpiecePresent) THEN
            v_state := 999;
            v_error := 13;
        ELSIF ((v_state = 10 OR v_state = 20 OR v_state = 30 OR v_state = 40 OR v_state = 45 OR v_state = 50 OR v_state = 65 OR v_state = 70 OR v_state = 80 OR v_state = 90 OR v_state = 91) AND NOT PressHome) THEN
            v_state := 999;
            v_error := 14;
        ELSIF ((v_state = 45 OR v_state = 50 OR v_state = 60 OR v_state = 65 OR v_state = 70 OR v_state = 80) AND NOT BladeOpen) THEN
            v_state := 999;
            v_error := 15;
        ELSIF (v_state = 30 AND NOT BladeClosed) THEN
            v_state := 999;
            v_error := 16;
        ELSIF ((v_state = 50 OR v_state = 60) AND (NOT TerminalReady OR NOT SlugClear)) THEN
            v_state := 999;
            v_error := 17;
        ELSIF (v_state = 60 AND NOT AtCrimp) THEN
            v_state := 999;
            v_error := 18;
        ELSIF ((v_state = 10 OR v_state = 20 OR v_state = 30 OR v_state = 40 OR v_state = 45 OR v_state = 50) AND PressDone) THEN
            v_state := 999;
            v_error := 19;
        ELSIF (StripLengthMm < 0.0 OR CrimpHeightMm < 0.0 OR PeakForceN < 0.0 OR PeakForceN > 2000.0) THEN
            v_state := 999;
            v_error := 20;
        ELSIF (SealAlarm OR NOT TrackMatched) THEN
            v_state := 999;
            v_error := 450;
        ELSIF (SealBusy AND SealDone) THEN
            v_state := 999;
            v_error := 451;
        ELSIF (SealBusy AND NOT (v_state = 200 OR v_state = 201 OR v_state = 202)) THEN
            v_state := 999;
            v_error := 452;
        ELSIF (SealDone AND NOT (v_state = 201 OR v_state = 202)) THEN
            v_state := 999;
            v_error := 453;
        ELSIF (NOT (v_state = 200 OR v_state = 201 OR v_state = 202 OR v_state = 999) AND NOT SealHome) THEN
            v_state := 999;
            v_error := 454;
        ELSIF ((v_state = 200 OR v_state = 201 OR v_state = 202 OR v_state = 203) AND (NOT GripClosed OR NOT BladeOpen OR NOT PressHome OR NOT WorkpiecePresent OR NOT AtStripEnd)) THEN
            v_state := 999;
            v_error := 455;
        ELSIF (v_state = 200 AND NOT SealBusy AND NOT SealDone AND NOT SealStock) THEN
            v_state := 999;
            v_error := 456;
        ELSIF (v_state = 201 AND NOT SealBusy AND NOT SealDone) THEN
            v_state := 999;
            v_error := 457;
        ELSIF (v_sealed AND (v_state = 20 OR v_state = 30 OR v_state = 40 OR v_state = 45 OR v_state = 50 OR v_state = 60 OR v_state = 65 OR v_state = 70) AND (NOT SealOnWire OR SealPositionMm < 5.8 OR SealPositionMm > 6.2)) THEN
            v_state := 999;
            v_error := 458;
        ELSIF (SealPositionMm < 0.0) THEN
            v_state := 999;
            v_error := 459;
        ELSIF ((v_state = 46 OR v_state = 47 OR v_state = 48) AND (VisionBusy OR VisionDone) AND VisionJob <> 1) THEN
            v_state := 999;
            v_error := 421;
        ELSIF ((v_state = 46 OR v_state = 47 OR v_state = 48) AND NOT AtStripEnd) THEN
            v_state := 999;
            v_error := 431;
        ELSIF ((v_state = 66 OR v_state = 67 OR v_state = 68) AND (VisionBusy OR VisionDone) AND VisionJob <> 2) THEN
            v_state := 999;
            v_error := 422;
        ELSIF ((v_state = 66 OR v_state = 67 OR v_state = 68) AND NOT AtCrimp) THEN
            v_state := 999;
            v_error := 432;
        ELSIF VisionAlarm THEN
            v_state := 999;
            v_error := 440;
        ELSIF (VisionBusy AND VisionDone) THEN
            v_state := 999;
            v_error := 441;
        ELSIF (VisionBusy AND NOT (v_state = 46 OR v_state = 66 OR v_state = 47 OR v_state = 67 OR v_state = 48 OR v_state = 68)) THEN
            v_state := 999;
            v_error := 442;
        ELSIF (VisionDone AND NOT (v_state = 47 OR v_state = 67 OR v_state = 48 OR v_state = 68)) THEN
            v_state := 999;
            v_error := 443;
        ELSIF ((v_state = 47 OR v_state = 67) AND NOT VisionBusy AND NOT VisionDone) THEN
            v_state := 999;
            v_error := 444;
        ELSIF ((v_state = 46 OR v_state = 47 OR v_state = 48 OR v_state = 66 OR v_state = 67 OR v_state = 68) AND (NOT GripClosed OR NOT BladeOpen OR NOT PressHome OR NOT WorkpiecePresent)) THEN
            v_state := 999;
            v_error := 445;
        ELSIF (v_sealed AND (v_state = 46 OR v_state = 47 OR v_state = 48 OR v_state = 66 OR v_state = 67 OR v_state = 68) AND (NOT SealOnWire OR SealPositionMm < 5.8 OR SealPositionMm > 6.2)) THEN
            v_state := 999;
            v_error := 460;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND GripOpen AND BladeOpen AND CarriageHome AND PressHome AND TerminalReady AND NOT PressDone AND SealReady AND SealHome AND SealStock AND TrackMatched AND NOT SealBusy AND NOT SealDone AND NOT SealOnWire AND VisionReady AND NOT VisionBusy AND NOT VisionDone AND NOT VisionAlarm THEN
                        v_stripped := FALSE;
                        v_qualified := FALSE;
                        v_sealed := FALSE;
                        v_stripOptPassed := FALSE;
                        v_crimpOptPassed := FALSE;
                        v_state := 10;
                    END_IF;
                10:
                    IF GripClosed THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF BladeClosed THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF AtStripEnd AND StripLengthMm >= 4.8 AND StripLengthMm <= 5.2 THEN
                        v_stripped := TRUE;
                        v_state := 40;
                    ELSIF AtStripEnd THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF BladeOpen THEN
                        v_state := 45;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                45:
                    IF v_elapsedMs >= 200 AND SlugClear AND v_stripped THEN
                        v_state := 200;
                    ELSIF v_elapsedMs >= 200 AND SlugClear THEN
                        v_state := 70;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 145;
                    END_IF;
                50:
                    IF AtCrimp THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                60:
                    IF PressDone AND PressHome AND CrimpHeightMm >= 1.2 AND CrimpHeightMm <= 1.3 AND PeakForceN >= 800.0 AND PeakForceN <= 1400.0 THEN
                        v_qualified := TRUE;
                        v_state := 65;
                    ELSIF PressDone AND PressHome THEN
                        v_state := 65;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                65:
                    IF NOT PressDone AND v_qualified THEN
                        v_state := 66;
                    ELSIF NOT PressDone THEN
                        v_state := 70;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 165;
                    END_IF;
                70:
                    IF CarriageHome THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                80:
                    IF GripOpen AND v_stripped AND v_qualified AND v_sealed AND SealOnWire AND SealPositionMm >= 5.8 AND SealPositionMm <= 6.2 AND v_stripOptPassed AND v_crimpOptPassed THEN
                        v_state := 90;
                    ELSIF GripOpen THEN
                        v_state := 91;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 180;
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
                    IF SealBusy THEN
                        v_state := 201;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 300;
                    END_IF;
                201:
                    IF SealDone AND NOT SealBusy AND SealHome AND SealOnWire AND SealPositionMm >= 5.8 AND SealPositionMm <= 6.2 THEN
                        v_sealed := TRUE;
                        v_state := 202;
                    ELSIF SealDone AND NOT SealBusy AND SealHome THEN
                        v_sealed := FALSE;
                        v_qualified := FALSE;
                        v_state := 202;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 301;
                    END_IF;
                202:
                    IF SealReady AND NOT SealDone AND NOT SealBusy AND SealHome THEN
                        v_state := 203;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 302;
                    END_IF;
                203:
                    IF v_sealed THEN
                        v_state := 46;
                    ELSIF NOT v_sealed THEN
                        v_state := 70;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 303;
                    END_IF;
                46:
                    IF VisionBusy THEN
                        v_state := 47;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 146;
                    END_IF;
                47:
                    IF VisionDone AND NOT VisionBusy AND VisionOK THEN
                        v_stripOptPassed := TRUE;
                        v_state := 48;
                    ELSIF VisionDone AND NOT VisionBusy THEN
                        v_stripped := FALSE;
                        v_qualified := FALSE;
                        v_stripOptPassed := FALSE;
                        v_state := 48;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 147;
                    END_IF;
                48:
                    IF VisionReady AND NOT VisionDone AND NOT VisionBusy AND v_stripOptPassed THEN
                        v_state := 50;
                    ELSIF VisionReady AND NOT VisionDone AND NOT VisionBusy THEN
                        v_state := 70;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 148;
                    END_IF;
                66:
                    IF VisionBusy THEN
                        v_state := 67;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 166;
                    END_IF;
                67:
                    IF VisionDone AND NOT VisionBusy AND VisionOK THEN
                        v_crimpOptPassed := TRUE;
                        v_state := 68;
                    ELSIF VisionDone AND NOT VisionBusy THEN
                        v_qualified := FALSE;
                        v_crimpOptPassed := FALSE;
                        v_state := 68;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 167;
                    END_IF;
                68:
                    IF VisionReady AND NOT VisionDone AND NOT VisionBusy AND v_crimpOptPassed THEN
                        v_state := 70;
                    ELSIF VisionReady AND NOT VisionDone AND NOT VisionBusy THEN
                        v_state := 70;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 168;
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
    CycleDone := (v_state = 90 OR v_state = 91);
    Fault := (v_state = 999);
    FaultCode := v_error;
    GoodCount := v_goodCount;
    RejectCount := v_rejectCount;
    GripCloseCmd := ((v_state = 10 OR v_state = 20 OR v_state = 30 OR v_state = 40 OR v_state = 45 OR v_state = 50 OR v_state = 60 OR v_state = 65 OR v_state = 70) OR (v_state = 200 OR v_state = 201 OR v_state = 202 OR v_state = 203) OR (v_state = 46 OR v_state = 47 OR v_state = 48 OR v_state = 66 OR v_state = 67 OR v_state = 68));
    GripOpenCmd := (v_state = 80 AND CarriageHome AND BladeOpen AND PressHome);
    BladeCloseCmd := ((v_state = 20 OR v_state = 30) AND GripClosed AND PressHome);
    BladeOpenCmd := ((v_state = 40 OR v_state = 45 OR v_state = 50 OR v_state = 60 OR v_state = 65 OR v_state = 70 OR v_state = 80) OR (v_state = 200 OR v_state = 201 OR v_state = 202 OR v_state = 203) OR (v_state = 46 OR v_state = 47 OR v_state = 48 OR v_state = 66 OR v_state = 67 OR v_state = 68));
    StripPullCmd := (v_state = 30 AND BladeClosed AND GripClosed AND PressHome);
    SlugBlowCmd := (v_state = 45 AND BladeOpen AND PressHome);
    TransferCmd := (v_state = 50 AND v_stripped AND SlugClear AND BladeOpen AND GripClosed AND PressHome);
    CrimpExecute := (v_state = 60 AND v_stripped AND SlugClear AND BladeOpen AND GripClosed AND AtCrimp AND TerminalReady);
    PressAck := (v_state = 65 AND PressHome);
    CarriageReturnCmd := (v_state = 70 AND BladeOpen AND PressHome);
    AbortCmd := (v_state = 999);
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    SealExecute := (v_state = 200 AND GripClosed AND BladeOpen AND PressHome AND AtStripEnd AND SealReady AND SealHome AND SealStock);
    SealAck := (v_state = 202 OR (CycleAck AND (v_state = 0 OR v_state = 90 OR v_state = 91)));
    SealAbort := (v_state = 999);
    IF (v_state = 200 OR v_state = 201) THEN
        TargetSealPositionMm := 6.0;
    ELSE
        TargetSealPositionMm := 0.0;
    END_IF;
    VisionExecute := (((v_state = 46 AND AtStripEnd) OR (v_state = 66 AND AtCrimp)) AND GripClosed AND BladeOpen AND PressHome AND WorkpiecePresent);
    VisionAck := (v_state = 48 OR v_state = 68);
    VisionAbort := (v_state = 999);
    IF (v_state = 46 OR v_state = 47 OR v_state = 48) THEN
        VisionJobRequest := 1;
    ELSIF (v_state = 66 OR v_state = 67 OR v_state = 68) THEN
        VisionJobRequest := 2;
    ELSE
        VisionJobRequest := 0;
    END_IF;
END_FUNCTION_BLOCK