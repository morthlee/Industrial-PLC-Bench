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
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    v_resetGuard : BOOL := FALSE;
    v_faultCode : DINT := 0;
    v_faultTriggered : BOOL := FALSE;
    v_transitionGoto : DINT := 0;
    v_transitionSet : BOOL := FALSE;
    v_setStripped : BOOL := FALSE;
    v_setQualified : BOOL := FALSE;
    v_setSealed : BOOL := FALSE;
    v_setStripOptPassed : BOOL := FALSE;
    v_setCrimpOptPassed : BOOL := FALSE;
    v_setError : BOOL := FALSE;
    v_setErrorVal : DINT := 0;
    v_realMax : REAL;
    v_realMin : REAL;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;

v_realMax := 3.4028234663852886e38;
v_realMin := -3.4028234663852886e38;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_elapsedMs := v_elapsedMs + CycleMs;

v_faultTriggered := FALSE;
v_faultCode := 0;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND PressReady AND NOT PressAlarm AND PressHome AND NOT PressDone AND GripOpen AND NOT GripClosed AND BladeOpen AND NOT BladeClosed AND CarriageHome AND NOT AtStripEnd AND NOT AtCrimp AND SealReady AND SealHome AND NOT SealBusy AND NOT SealDone AND NOT SealAlarm AND TrackMatched AND VisionReady AND NOT VisionBusy AND NOT VisionDone AND NOT VisionAlarm)
        AND (StripLengthMm = StripLengthMm AND StripLengthMm <= v_realMax AND StripLengthMm >= v_realMin)
        AND (CrimpHeightMm = CrimpHeightMm AND CrimpHeightMm <= v_realMax AND CrimpHeightMm >= v_realMin)
        AND (PeakForceN = PeakForceN AND PeakForceN <= v_realMax AND PeakForceN >= v_realMin)
        AND (SealPositionMm = SealPositionMm AND SealPositionMm <= v_realMax AND SealPositionMm >= v_realMin);
    
    IF ResetCmd AND v_resetGuard THEN
        v_stripped := FALSE;
        v_qualified := FALSE;
        v_sealed := FALSE;
        v_stripOptPassed := FALSE;
        v_crimpOptPassed := FALSE;
        v_error := 0;
        v_state := 0;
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
    ELSIF NOT (StripLengthMm = StripLengthMm AND StripLengthMm <= v_realMax AND StripLengthMm >= v_realMin) THEN
        v_faultCode := 900;
        v_faultTriggered := TRUE;
    ELSIF NOT (CrimpHeightMm = CrimpHeightMm AND CrimpHeightMm <= v_realMax AND CrimpHeightMm >= v_realMin) THEN
        v_faultCode := 901;
        v_faultTriggered := TRUE;
    ELSIF NOT (PeakForceN = PeakForceN AND PeakForceN <= v_realMax AND PeakForceN >= v_realMin) THEN
        v_faultCode := 902;
        v_faultTriggered := TRUE;
    ELSIF NOT (SealPositionMm = SealPositionMm AND SealPositionMm <= v_realMax AND SealPositionMm >= v_realMin) THEN
        v_faultCode := 903;
        v_faultTriggered := TRUE;
    ELSIF (NOT AirOK) OR (NOT PressReady) OR PressAlarm THEN
        v_faultCode := 5;
        v_faultTriggered := TRUE;
    ELSIF (GripOpen AND GripClosed) OR (BladeOpen AND BladeClosed) THEN
        v_faultCode := 10;
        v_faultTriggered := TRUE;
    ELSIF (CarriageHome AND (AtStripEnd OR AtCrimp)) OR (AtStripEnd AND AtCrimp) THEN
        v_faultCode := 11;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND NOT GripClosed THEN
        v_faultCode := 12;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND NOT WorkpiecePresent THEN
        v_faultCode := 13;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND NOT PressHome THEN
        v_faultCode := 14;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80)) AND NOT BladeOpen THEN
        v_faultCode := 15;
        v_faultTriggered := TRUE;
    ELSIF v_state = 30 AND NOT BladeClosed THEN
        v_faultCode := 16;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 50) OR (v_state = 60)) AND (NOT TerminalReady OR NOT SlugClear) THEN
        v_faultCode := 17;
        v_faultTriggered := TRUE;
    ELSIF v_state = 60 AND NOT AtCrimp THEN
        v_faultCode := 18;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND PressDone THEN
        v_faultCode := 19;
        v_faultTriggered := TRUE;
    ELSIF (StripLengthMm < 0.0) OR (CrimpHeightMm < 0.0) OR (PeakForceN < 0.0) OR (PeakForceN > 2000.0) THEN
        v_faultCode := 20;
        v_faultTriggered := TRUE;
    ELSIF SealAlarm OR NOT TrackMatched THEN
        v_faultCode := 450;
        v_faultTriggered := TRUE;
    ELSIF SealBusy AND SealDone THEN
        v_faultCode := 451;
        v_faultTriggered := TRUE;
    ELSIF SealBusy AND NOT ((v_state = 200) OR (v_state = 201) OR (v_state = 202)) THEN
        v_faultCode := 452;
        v_faultTriggered := TRUE;
    ELSIF SealDone AND NOT ((v_state = 201) OR (v_state = 202)) THEN
        v_faultCode := 453;
        v_faultTriggered := TRUE;
    ELSIF NOT ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 999)) AND NOT SealHome THEN
        v_faultCode := 454;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND (NOT GripClosed OR NOT BladeOpen OR NOT PressHome OR NOT WorkpiecePresent OR NOT CarriageHome) THEN
        v_faultCode := 455;
        v_faultTriggered := TRUE;
    ELSIF v_state = 200 AND NOT SealBusy AND NOT SealDone AND NOT SealStock THEN
        v_faultCode := 456;
        v_faultTriggered := TRUE;
    ELSIF v_state = 201 AND NOT SealBusy AND NOT SealDone THEN
        v_faultCode := 457;
        v_faultTriggered := TRUE;
    ELSIF v_sealed AND ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND (NOT SealOnWire OR SealPositionMm < 5.8 OR SealPositionMm > 6.2) THEN
        v_faultCode := 458;
        v_faultTriggered := TRUE;
    ELSIF SealPositionMm < 0.0 THEN
        v_faultCode := 459;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 46) OR (v_state = 47) OR (v_state = 48)) AND (VisionBusy OR VisionDone) AND VisionJob <> 1 THEN
        v_faultCode := 421;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 46) OR (v_state = 47) OR (v_state = 48)) AND NOT AtStripEnd THEN
        v_faultCode := 431;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 66) OR (v_state = 67) OR (v_state = 68)) AND (VisionBusy OR VisionDone) AND VisionJob <> 2 THEN
        v_faultCode := 422;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 66) OR (v_state = 67) OR (v_state = 68)) AND NOT AtCrimp THEN
        v_faultCode := 432;
        v_faultTriggered := TRUE;
    ELSIF VisionAlarm THEN
        v_faultCode := 440;
        v_faultTriggered := TRUE;
    ELSIF VisionBusy AND VisionDone THEN
        v_faultCode := 441;
        v_faultTriggered := TRUE;
    ELSIF VisionBusy AND NOT ((v_state = 46) OR (v_state = 66) OR (v_state = 47) OR (v_state = 67) OR (v_state = 48) OR (v_state = 68)) THEN
        v_faultCode := 442;
        v_faultTriggered := TRUE;
    ELSIF VisionDone AND NOT ((v_state = 47) OR (v_state = 67) OR (v_state = 48) OR (v_state = 68)) THEN
        v_faultCode := 443;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 47) OR (v_state = 67)) AND NOT VisionBusy AND NOT VisionDone THEN
        v_faultCode := 444;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 46) OR (v_state = 47) OR (v_state = 48) OR (v_state = 66) OR (v_state = 67) OR (v_state = 68)) AND (NOT GripClosed OR NOT BladeOpen OR NOT PressHome OR NOT WorkpiecePresent) THEN
        v_faultCode := 445;
        v_faultTriggered := TRUE;
    ELSIF v_sealed AND ((v_state = 46) OR (v_state = 47) OR (v_state = 48) OR (v_state = 66) OR (v_state = 67) OR (v_state = 68)) AND (NOT SealOnWire OR SealPositionMm < 5.8 OR SealPositionMm > 6.2) THEN
        v_faultCode := 460;
        v_faultTriggered := TRUE;
    END_IF;

    IF v_faultTriggered THEN
        v_error := v_faultCode;
        v_state := 999;
    ELSE
        v_transitionGoto := v_state;
        v_transitionSet := FALSE;
        v_setStripped := v_stripped;
        v_setQualified := v_qualified;
        v_setSealed := v_sealed;
        v_setStripOptPassed := v_stripOptPassed;
        v_setCrimpOptPassed := v_crimpOptPassed;
        v_setError := FALSE;
        v_setErrorVal := 0;

        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND GripOpen AND BladeOpen AND CarriageHome AND PressHome AND TerminalReady AND NOT PressDone AND SealReady AND SealHome AND SealStock AND TrackMatched AND NOT SealBusy AND NOT SealDone AND NOT SealOnWire AND VisionReady AND NOT VisionBusy AND NOT VisionDone AND NOT VisionAlarm THEN
                    v_transitionGoto := 10;
                    v_transitionSet := TRUE;
                    v_setStripped := FALSE;
                    v_setQualified := FALSE;
                    v_setSealed := FALSE;
                    v_setStripOptPassed := FALSE;
                    v_setCrimpOptPassed := FALSE;
                END_IF;
            10:
                IF GripClosed THEN
                    v_transitionGoto := 200;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_setError := TRUE;
                    v_setErrorVal := 110;
                END_IF;
            20:
                IF BladeClosed THEN
                    v_transitionGoto := 30;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_setError := TRUE;
                    v_setErrorVal := 120;
                END_IF;
            30:
                IF AtStripEnd AND StripLengthMm >= 4.8 AND StripLengthMm <= 5.2 THEN
                    v_transitionGoto := 40;
                    v_transitionSet := TRUE;
                    v_setStripped := TRUE;
                ELSIF AtStripEnd THEN
                    v_transitionGoto := 40;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_setError := TRUE;
                    v_setErrorVal := 130;
                END_IF;
            40:
                IF BladeOpen THEN
                    v_transitionGoto := 45;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_setError := TRUE;
                    v_setErrorVal := 140;
                END_IF;
            45:
                IF v_elapsedMs >= 200 AND SlugClear AND v_stripped THEN
                    v_transitionGoto := 46;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 200 AND SlugClear THEN
                    v_transitionGoto := 70;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_setError := TRUE;
                    v_setErrorVal := 145;
                END_IF;
            50:
                IF AtCrimp THEN
                    v_transitionGoto := 60;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_setError := TRUE;
                    v_setErrorVal := 150;
                END_IF;
            60:
                IF PressDone AND PressHome AND CrimpHeightMm >= 1.2 AND CrimpHeightMm <= 1.3 AND PeakForceN >= 800.0 AND PeakForceN <= 1400.0 THEN
                    v_transitionGoto := 65;
                    v_transitionSet := TRUE;
                    v_setQualified := TRUE;
                ELSIF PressDone AND PressHome THEN
                    v_transitionGoto := 65;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_setError := TRUE;
                    v_setErrorVal := 160;
                END_IF;
            65:
                IF NOT PressDone AND v_qualified THEN
                    v_transitionGoto := 66;
                    v_transitionSet := TRUE;
                ELSIF NOT PressDone THEN
                    v_transitionGoto := 70;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_setError := TRUE;
                    v_setErrorVal := 165;
                END_IF;
            70:
                IF CarriageHome THEN
                    v_transitionGoto := 80;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_setError := TRUE;
                    v_setErrorVal := 170;
                END_IF;
            80:
                IF GripOpen AND v_stripped AND v_qualified AND v_sealed AND SealOnWire AND SealPositionMm >= 5.8 AND SealPositionMm <= 6.2 AND v_stripOptPassed AND v_crimpOptPassed THEN
                    v_transitionGoto := 90;
                    v_transitionSet := TRUE;
                ELSIF GripOpen THEN
                    v_transitionGoto := 91;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_setError := TRUE;
                    v_setErrorVal := 180;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_transitionGoto := 0;
                    v_transitionSet := TRUE;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_transitionGoto := 0;
                    v_transitionSet := TRUE;
                END_IF;
            200:
                IF SealBusy THEN
                    v_transitionGoto := 201;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_setError := TRUE;
                    v_setErrorVal := 300;
                END_IF;
            201:
                IF SealDone AND NOT SealBusy AND SealHome AND SealOnWire AND SealPositionMm >= 5.8 AND SealPositionMm <= 6.2 THEN
                    v_transitionGoto := 202;
                    v_transitionSet := TRUE;
                    v_setSealed := TRUE;
                ELSIF SealDone AND NOT SealBusy AND SealHome THEN
                    v_transitionGoto := 202;
                    v_transitionSet := TRUE;
                    v_setSealed := FALSE;
                    v_setQualified := FALSE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_setError := TRUE;
                    v_setErrorVal := 301;
                END_IF;
            202:
                IF SealReady AND NOT SealDone AND NOT SealBusy AND SealHome THEN
                    v_transitionGoto := 203;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_setError := TRUE;
                    v_setErrorVal := 302;
                END_IF;
            203:
                IF v_sealed THEN
                    v_transitionGoto := 20;
                    v_transitionSet := TRUE;
                ELSIF NOT v_sealed THEN
                    v_transitionGoto := 70;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_setError := TRUE;
                    v_setErrorVal := 303;
                END_IF;
            46:
                IF VisionBusy THEN
                    v_transitionGoto := 47;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_setError := TRUE;
                    v_setErrorVal := 146;
                END_IF;
            47:
                IF VisionDone AND NOT VisionBusy AND VisionOK THEN
                    v_transitionGoto := 48;
                    v_transitionSet := TRUE;
                    v_setStripOptPassed := TRUE;
                ELSIF VisionDone AND NOT VisionBusy THEN
                    v_transitionGoto := 48;
                    v_transitionSet := TRUE;
                    v_setStripped := FALSE;
                    v_setQualified := FALSE;
                    v_setStripOptPassed := FALSE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_setError := TRUE;
                    v_setErrorVal := 147;
                END_IF;
            48:
                IF VisionReady AND NOT VisionDone AND NOT VisionBusy AND v_stripOptPassed THEN
                    v_transitionGoto := 50;
                    v_transitionSet := TRUE;
                ELSIF VisionReady AND NOT VisionDone AND NOT VisionBusy THEN
                    v_transitionGoto := 70;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_setError := TRUE;
                    v_setErrorVal := 148;
                END_IF;
            66:
                IF VisionBusy THEN
                    v_transitionGoto := 67;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_setError := TRUE;
                    v_setErrorVal := 166;
                END_IF;
            67:
                IF VisionDone AND NOT VisionBusy AND VisionOK THEN
                    v_transitionGoto := 68;
                    v_transitionSet := TRUE;
                    v_setCrimpOptPassed := TRUE;
                ELSIF VisionDone AND NOT VisionBusy THEN
                    v_transitionGoto := 68;
                    v_transitionSet := TRUE;
                    v_setQualified := FALSE;
                    v_setCrimpOptPassed := FALSE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_setError := TRUE;
                    v_setErrorVal := 167;
                END_IF;
            68:
                IF VisionReady AND NOT VisionDone AND NOT VisionBusy AND v_crimpOptPassed THEN
                    v_transitionGoto := 70;
                    v_transitionSet := TRUE;
                ELSIF VisionReady AND NOT VisionDone AND NOT VisionBusy THEN
                    v_transitionGoto := 70;
                    v_transitionSet := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_transitionSet := TRUE;
                    v_setError := TRUE;
                    v_setErrorVal := 168;
                END_IF;
        END_CASE;

        IF v_transitionSet THEN
            v_state := v_transitionGoto;
            v_stripped := v_setStripped;
            v_qualified := v_setQualified;
            v_sealed := v_setSealed;
            v_stripOptPassed := v_setStripOptPassed;
            v_crimpOptPassed := v_setCrimpOptPassed;
            IF v_setError THEN v_error := v_setErrorVal; END_IF;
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

GripCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 46) OR (v_state = 47) OR (v_state = 48) OR (v_state = 66) OR (v_state = 67) OR (v_state = 68));
GripOpenCmd := (v_state = 80) AND CarriageHome AND BladeOpen AND PressHome;
BladeCloseCmd := ((v_state = 20) OR (v_state = 30)) AND GripClosed AND PressHome;
BladeOpenCmd := ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 46) OR (v_state = 47) OR (v_state = 48) OR (v_state = 66) OR (v_state = 67) OR (v_state = 68));
StripPullCmd := (v_state = 30) AND BladeClosed AND GripClosed AND PressHome;
SlugBlowCmd := (v_state = 45) AND BladeOpen AND PressHome;
TransferCmd := (v_state = 50) AND v_stripped AND SlugClear AND BladeOpen AND GripClosed AND PressHome;
CrimpExecute := (v_state = 60) AND v_stripped AND SlugClear AND BladeOpen AND GripClosed AND AtCrimp AND TerminalReady;
PressAck := (v_state = 65) AND PressHome;
CarriageReturnCmd := (v_state = 70) AND BladeOpen AND PressHome;
AbortCmd := (v_state = 999);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
SealExecute := (v_state = 200) AND GripClosed AND BladeOpen AND PressHome AND CarriageHome AND SealReady AND SealHome AND SealStock;
SealAck := (v_state = 202) OR (CycleAck AND ((v_state = 0) OR (v_state = 90) OR (v_state = 91)));
SealAbort := (v_state = 999);
IF (v_state = 200) OR (v_state = 201) THEN
    TargetSealPositionMm := 6.0;
ELSE
    TargetSealPositionMm := 0.0;
END_IF;
VisionExecute := (((v_state = 46) AND AtStripEnd) OR ((v_state = 66) AND AtCrimp)) AND GripClosed AND BladeOpen AND PressHome AND WorkpiecePresent;
VisionAck := (v_state = 48) OR (v_state = 68);
VisionAbort := (v_state = 999);
IF (v_state = 46) OR (v_state = 47) OR (v_state = 48) THEN
    VisionJobRequest := 1;
ELSIF (v_state = 66) OR (v_state = 67) OR (v_state = 68) THEN
    VisionJobRequest := 2;
ELSE
    VisionJobRequest := 0;
END_IF;

END_FUNCTION_BLOCK