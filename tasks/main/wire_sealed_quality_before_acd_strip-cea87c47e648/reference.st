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
    ConductorContact : BOOL;
    MonitorReady : BOOL;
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
    MonitorAck : BOOL;
    VisionExecute : BOOL;
    VisionAck : BOOL;
    VisionAbort : BOOL;
    VisionJobRequest : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_error : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_stripped : BOOL := FALSE;
    v_qualified : BOOL := FALSE;
    v_sealed : BOOL := FALSE;
    v_conductorDamaged : BOOL := FALSE;
    v_stripOptPassed : BOOL := FALSE;
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    v_resetGuard : BOOL := FALSE;
    v_faultTriggered : BOOL := FALSE;
    v_faultCode : DINT := 0;
    v_transitionTarget : DINT := 0;
    v_hasTransition : BOOL := FALSE;
    v_setStripped : BOOL := FALSE;
    v_setQualified : BOOL := FALSE;
    v_setSealed : BOOL := FALSE;
    v_setConductorDamaged : BOOL := FALSE;
    v_setStripOptPassed : BOOL := FALSE;
    v_valStripped : BOOL := FALSE;
    v_valQualified : BOOL := FALSE;
    v_valSealed : BOOL := FALSE;
    v_valConductorDamaged : BOOL := FALSE;
    v_valStripOptPassed : BOOL := FALSE;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_faultTriggered := FALSE;
v_faultCode := 0;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND PressReady AND NOT PressAlarm AND PressHome AND NOT PressDone AND GripOpen AND NOT GripClosed AND BladeOpen AND NOT BladeClosed AND CarriageHome AND NOT AtStripEnd AND NOT AtCrimp AND SealReady AND SealHome AND NOT SealBusy AND NOT SealDone AND NOT SealAlarm AND TrackMatched AND MonitorReady AND NOT ConductorContact AND VisionReady AND NOT VisionBusy AND NOT VisionDone AND NOT VisionAlarm) AND (StripLengthMm = StripLengthMm AND StripLengthMm <= 3.4028234663852886e38 AND StripLengthMm >= -3.4028234663852886e38) AND (CrimpHeightMm = CrimpHeightMm AND CrimpHeightMm <= 3.4028234663852886e38 AND CrimpHeightMm >= -3.4028234663852886e38) AND (PeakForceN = PeakForceN AND PeakForceN <= 3.4028234663852886e38 AND PeakForceN >= -3.4028234663852886e38) AND (SealPositionMm = SealPositionMm AND SealPositionMm <= 3.4028234663852886e38 AND SealPositionMm >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_stripped := FALSE;
        v_qualified := FALSE;
        v_sealed := FALSE;
        v_conductorDamaged := FALSE;
        v_stripOptPassed := FALSE;
        v_state := 0;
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
    ELSIF NOT (StripLengthMm = StripLengthMm AND StripLengthMm <= 3.4028234663852886e38 AND StripLengthMm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 900;
    ELSIF NOT (CrimpHeightMm = CrimpHeightMm AND CrimpHeightMm <= 3.4028234663852886e38 AND CrimpHeightMm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 901;
    ELSIF NOT (PeakForceN = PeakForceN AND PeakForceN <= 3.4028234663852886e38 AND PeakForceN >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 902;
    ELSIF NOT (SealPositionMm = SealPositionMm AND SealPositionMm <= 3.4028234663852886e38 AND SealPositionMm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 903;
    ELSIF (NOT AirOK) OR (NOT PressReady) OR PressAlarm THEN
        v_faultTriggered := TRUE;
        v_faultCode := 5;
    ELSIF ((GripOpen AND GripClosed) OR (BladeOpen AND BladeClosed)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 10;
    ELSIF ((CarriageHome AND (AtStripEnd OR AtCrimp)) OR (AtStripEnd AND AtCrimp)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 11;
    ELSIF ((v_state = 20 OR v_state = 30 OR v_state = 40 OR v_state = 45 OR v_state = 50 OR v_state = 60 OR v_state = 65 OR v_state = 70) AND NOT GripClosed) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 12;
    ELSIF ((v_state = 10 OR v_state = 20 OR v_state = 30 OR v_state = 40 OR v_state = 45 OR v_state = 50 OR v_state = 60 OR v_state = 65 OR v_state = 70) AND NOT WorkpiecePresent) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 13;
    ELSIF ((v_state = 10 OR v_state = 20 OR v_state = 30 OR v_state = 40 OR v_state = 45 OR v_state = 50 OR v_state = 65 OR v_state = 70 OR v_state = 80 OR v_state = 90 OR v_state = 91) AND NOT PressHome) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 14;
    ELSIF ((v_state = 45 OR v_state = 50 OR v_state = 60 OR v_state = 65 OR v_state = 70 OR v_state = 80) AND NOT BladeOpen) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 15;
    ELSIF (v_state = 30 AND NOT BladeClosed) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 16;
    ELSIF ((v_state = 50 OR v_state = 60) AND (NOT TerminalReady OR NOT SlugClear)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 17;
    ELSIF (v_state = 60 AND NOT AtCrimp) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 18;
    ELSIF ((v_state = 10 OR v_state = 20 OR v_state = 30 OR v_state = 40 OR v_state = 45 OR v_state = 50) AND PressDone) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 19;
    ELSIF (StripLengthMm < 0.0) OR (CrimpHeightMm < 0.0) OR (PeakForceN < 0.0) OR (PeakForceN > 2000.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 20;
    ELSIF SealAlarm OR NOT TrackMatched THEN
        v_faultTriggered := TRUE;
        v_faultCode := 450;
    ELSIF (SealBusy AND SealDone) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 451;
    ELSIF (SealBusy AND ((v_state <> 200) AND (v_state <> 201) AND (v_state <> 202))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 452;
    ELSIF (SealDone AND ((v_state <> 201) AND (v_state <> 202))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 453;
    ELSIF (((v_state <> 200) AND (v_state <> 201) AND (v_state <> 202) AND (v_state <> 999)) AND NOT SealHome) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 454;
    ELSIF ((v_state = 200 OR v_state = 201 OR v_state = 202 OR v_state = 203) AND (NOT GripClosed OR NOT BladeOpen OR NOT PressHome OR NOT WorkpiecePresent OR NOT CarriageHome)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 455;
    ELSIF (v_state = 200 AND NOT SealBusy AND NOT SealDone AND NOT SealStock) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 456;
    ELSIF (v_state = 201 AND NOT SealBusy AND NOT SealDone) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 457;
    ELSIF (v_sealed AND (v_state = 20 OR v_state = 30 OR v_state = 40 OR v_state = 45 OR v_state = 50 OR v_state = 60 OR v_state = 65 OR v_state = 70) AND (NOT SealOnWire OR SealPositionMm < 5.8 OR SealPositionMm > 6.2)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 458;
    ELSIF (SealPositionMm < 0.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 459;
    ELSIF NOT MonitorReady THEN
        v_faultTriggered := TRUE;
        v_faultCode := 410;
    ELSIF (ConductorContact AND ((v_state <> 0) AND (v_state <> 20) AND (v_state <> 30) AND (v_state <> 90) AND (v_state <> 91)) AND NOT v_conductorDamaged) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 411;
    ELSIF ((v_state = 46 OR v_state = 47 OR v_state = 48) AND (VisionBusy OR VisionDone) AND VisionJob <> 1) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 421;
    ELSIF ((v_state = 46 OR v_state = 47 OR v_state = 48) AND NOT AtStripEnd) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 431;
    ELSIF VisionAlarm THEN
        v_faultTriggered := TRUE;
        v_faultCode := 440;
    ELSIF (VisionBusy AND VisionDone) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 441;
    ELSIF (VisionBusy AND NOT ((v_state = 46) OR (v_state = 47) OR (v_state = 48))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 442;
    ELSIF (VisionDone AND NOT ((v_state = 47) OR (v_state = 48))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 443;
    ELSIF ((v_state = 47) AND NOT VisionBusy AND NOT VisionDone) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 444;
    ELSIF ((v_state = 46 OR v_state = 47 OR v_state = 48) AND (NOT GripClosed OR NOT BladeOpen OR NOT PressHome OR NOT WorkpiecePresent)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 445;
    ELSIF (v_sealed AND (v_state = 46 OR v_state = 47 OR v_state = 48) AND (NOT SealOnWire OR SealPositionMm < 5.8 OR SealPositionMm > 6.2)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 460;
    END_IF;

    IF v_faultTriggered THEN
        v_state := 999;
        v_error := v_faultCode;
    ELSE
        v_hasTransition := FALSE;
        v_transitionTarget := 0;
        v_setStripped := FALSE;
        v_setQualified := FALSE;
        v_setSealed := FALSE;
        v_setConductorDamaged := FALSE;
        v_setStripOptPassed := FALSE;
        v_valStripped := FALSE;
        v_valQualified := FALSE;
        v_valSealed := FALSE;
        v_valConductorDamaged := FALSE;
        v_valStripOptPassed := FALSE;

        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND GripOpen AND BladeOpen AND CarriageHome AND PressHome AND TerminalReady AND NOT PressDone AND SealReady AND SealHome AND SealStock AND TrackMatched AND NOT SealBusy AND NOT SealDone AND NOT SealOnWire AND MonitorReady AND NOT ConductorContact AND VisionReady AND NOT VisionBusy AND NOT VisionDone AND NOT VisionAlarm THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 10;
                    v_setStripped := TRUE; v_valStripped := FALSE;
                    v_setQualified := TRUE; v_valQualified := FALSE;
                    v_setSealed := TRUE; v_valSealed := FALSE;
                    v_setConductorDamaged := TRUE; v_valConductorDamaged := FALSE;
                    v_setStripOptPassed := TRUE; v_valStripOptPassed := FALSE;
                END_IF;
            10:
                IF GripClosed THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 200;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                    v_error := 110;
                END_IF;
            20:
                IF ConductorContact THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 40;
                    v_setConductorDamaged := TRUE; v_valConductorDamaged := TRUE;
                    v_setStripped := TRUE; v_valStripped := FALSE;
                    v_setQualified := TRUE; v_valQualified := FALSE;
                ELSIF BladeClosed THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 30;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                    v_error := 120;
                END_IF;
            30:
                IF ConductorContact THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 40;
                    v_setConductorDamaged := TRUE; v_valConductorDamaged := TRUE;
                    v_setStripped := TRUE; v_valStripped := FALSE;
                    v_setQualified := TRUE; v_valQualified := FALSE;
                ELSIF AtStripEnd AND StripLengthMm >= 4.8 AND StripLengthMm <= 5.2 THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 40;
                    v_setStripped := TRUE; v_valStripped := TRUE;
                ELSIF AtStripEnd THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 40;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                    v_error := 130;
                END_IF;
            40:
                IF BladeOpen THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 45;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                    v_error := 140;
                END_IF;
            45:
                IF v_elapsedMs >= 200 AND SlugClear AND v_stripped THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 46;
                ELSIF v_elapsedMs >= 200 AND SlugClear THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 70;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                    v_error := 145;
                END_IF;
            50:
                IF AtCrimp THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 60;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                    v_error := 150;
                END_IF;
            60:
                IF PressDone AND PressHome AND CrimpHeightMm >= 1.2 AND CrimpHeightMm <= 1.3 AND PeakForceN >= 800.0 AND PeakForceN <= 1400.0 THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 65;
                    v_setQualified := TRUE; v_valQualified := TRUE;
                ELSIF PressDone AND PressHome THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 65;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                    v_error := 160;
                END_IF;
            65:
                IF NOT PressDone THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 70;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                    v_error := 165;
                END_IF;
            70:
                IF CarriageHome THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 80;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                    v_error := 170;
                END_IF;
            80:
                IF GripOpen AND v_stripped AND v_qualified AND v_sealed AND SealOnWire AND SealPositionMm >= 5.8 AND SealPositionMm <= 6.2 AND v_stripOptPassed THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 90;
                ELSIF GripOpen THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 91;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                    v_error := 180;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 0;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 0;
                END_IF;
            200:
                IF SealBusy THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 201;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                    v_error := 300;
                END_IF;
            201:
                IF SealDone AND NOT SealBusy AND SealHome AND SealOnWire AND SealPositionMm >= 5.8 AND SealPositionMm <= 6.2 THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 202;
                    v_setSealed := TRUE; v_valSealed := TRUE;
                ELSIF SealDone AND NOT SealBusy AND SealHome THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 202;
                    v_setSealed := TRUE; v_valSealed := FALSE;
                    v_setQualified := TRUE; v_valQualified := FALSE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                    v_error := 301;
                END_IF;
            202:
                IF SealReady AND NOT SealDone AND NOT SealBusy AND SealHome THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 203;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                    v_error := 302;
                END_IF;
            203:
                IF v_sealed THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 20;
                ELSIF NOT v_sealed THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 70;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                    v_error := 303;
                END_IF;
            46:
                IF VisionBusy THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 47;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                    v_error := 146;
                END_IF;
            47:
                IF VisionDone AND NOT VisionBusy AND VisionOK THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 48;
                    v_setStripOptPassed := TRUE; v_valStripOptPassed := TRUE;
                ELSIF VisionDone AND NOT VisionBusy THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 48;
                    v_setStripped := TRUE; v_valStripped := FALSE;
                    v_setQualified := TRUE; v_valQualified := FALSE;
                    v_setStripOptPassed := TRUE; v_valStripOptPassed := FALSE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                    v_error := 147;
                END_IF;
            48:
                IF VisionReady AND NOT VisionDone AND NOT VisionBusy AND v_stripOptPassed THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 50;
                ELSIF VisionReady AND NOT VisionDone AND NOT VisionBusy THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 70;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                    v_error := 148;
                END_IF;
        END_CASE;

        IF v_hasTransition THEN
            v_state := v_transitionTarget;
            IF v_setStripped THEN v_stripped := v_valStripped; END_IF;
            IF v_setQualified THEN v_qualified := v_valQualified; END_IF;
            IF v_setSealed THEN v_sealed := v_valSealed; END_IF;
            IF v_setConductorDamaged THEN v_conductorDamaged := v_valConductorDamaged; END_IF;
            IF v_setStripOptPassed THEN v_stripOptPassed := v_valStripOptPassed; END_IF;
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

GripCloseCmd := ((v_state = 10 OR v_state = 20 OR v_state = 30 OR v_state = 40 OR v_state = 45 OR v_state = 50 OR v_state = 60 OR v_state = 65 OR v_state = 70) OR (v_state = 200 OR v_state = 201 OR v_state = 202 OR v_state = 203) OR (v_state = 46 OR v_state = 47 OR v_state = 48));
GripOpenCmd := (v_state = 80 AND CarriageHome AND BladeOpen AND PressHome);
BladeCloseCmd := ((v_state = 20 OR v_state = 30) AND GripClosed AND PressHome);
BladeOpenCmd := ((v_state = 40 OR v_state = 45 OR v_state = 50 OR v_state = 60 OR v_state = 65 OR v_state = 70 OR v_state = 80) OR (v_state = 200 OR v_state = 201 OR v_state = 202 OR v_state = 203) OR (v_state = 46 OR v_state = 47 OR v_state = 48));
StripPullCmd := (v_state = 30 AND BladeClosed AND GripClosed AND PressHome);
SlugBlowCmd := (v_state = 45 AND BladeOpen AND PressHome);
TransferCmd := (v_state = 50 AND v_stripped AND SlugClear AND BladeOpen AND GripClosed AND PressHome);
CrimpExecute := (v_state = 60 AND v_stripped AND SlugClear AND BladeOpen AND GripClosed AND AtCrimp AND TerminalReady);
PressAck := (v_state = 65 AND PressHome);
CarriageReturnCmd := (v_state = 70 AND BladeOpen AND PressHome);
AbortCmd := (v_state = 999);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
SealExecute := (v_state = 200 AND GripClosed AND BladeOpen AND PressHome AND CarriageHome AND SealReady AND SealHome AND SealStock);
SealAck := (v_state = 202) OR (CycleAck AND ((v_state = 0) OR (v_state = 90) OR (v_state = 91)));
SealAbort := (v_state = 999);
IF (v_state = 200 OR v_state = 201) THEN
    TargetSealPositionMm := 6.0;
ELSE
    TargetSealPositionMm := 0.0;
END_IF;
MonitorAck := CycleAck AND ((v_state = 0) OR (v_state = 90) OR (v_state = 91));
VisionExecute := ((v_state = 46 AND AtStripEnd) AND GripClosed AND BladeOpen AND PressHome AND WorkpiecePresent);
VisionAck := (v_state = 48);
VisionAbort := (v_state = 999);
IF (v_state = 46 OR v_state = 47 OR v_state = 48) THEN
    VisionJobRequest := 1;
ELSE
    VisionJobRequest := 0;
END_IF;

END_FUNCTION_BLOCK