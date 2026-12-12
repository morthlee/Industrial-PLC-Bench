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
    ClampClosed : BOOL;
    ClampOpen : BOOL;
    TapReady : BOOL;
    TapBusy : BOOL;
    TapDone : BOOL;
    ToolHome : BOOL;
    TapAlarm : BOOL;
    TorqueNm : REAL;
    TapStopped : BOOL;
    CheckEnabled : BOOL;
    CheckBusy : BOOL;
    CheckDone : BOOL;
    CheckClear : BOOL;
    CheckAlarm : BOOL;
    ToolLengthMm : REAL;
    GaugeEnabled : BOOL;
    GaugeReady : BOOL;
    GaugeBusy : BOOL;
    GaugeDone : BOOL;
    GaugeHome : BOOL;
    GaugeStopped : BOOL;
    GaugeAlarm : BOOL;
    FullDepth : BOOL;
    TorqueLimitReached : BOOL;
    SelectorEnabled : BOOL;
    SelectorBusy : BOOL;
    SelectorDone : BOOL;
    SelectorLocked : BOOL;
    SelectorAlarm : BOOL;
    MasterValid : BOOL;
    SelectedGauge : DINT;
    ActiveGauge : DINT;
    PenetrationMm : REAL;
    EngagementTurns : REAL;
    PeakTorqueNm : REAL;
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
    TapExecute : BOOL;
    TapAbort : BOOL;
    PitchMmCmd : REAL;
    SpeedRpmCmd : REAL;
    FeedMmMinCmd : REAL;
    TapAck : BOOL;
    CheckExecute : BOOL;
    CheckAck : BOOL;
    CheckAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    SelectExecute : BOOL;
    SelectAck : BOOL;
    SelectAbort : BOOL;
    GaugeExecute : BOOL;
    GaugeAck : BOOL;
    GaugeAbort : BOOL;
    SelectRequest : DINT;
    GaugeRequest : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_Machined : BOOL := FALSE;
    v_RejectLatched : BOOL := FALSE;
    v_PostChecked : BOOL := FALSE;
    v_GoPassed : BOOL := FALSE;
    v_NoGoPassed : BOOL := FALSE;
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    v_resetGuard : BOOL := FALSE;
    v_faultFound : BOOL := FALSE;
    v_faultCode : DINT := 0;
    v_transition : BOOL := FALSE;
    v_goto : DINT := 0;
    v_setMachined : BOOL := FALSE;
    v_setRejectLatched : BOOL := FALSE;
    v_setPostChecked : BOOL := FALSE;
    v_setGoPassed : BOOL := FALSE;
    v_setNoGoPassed : BOOL := FALSE;
    v_hasSetMachined : BOOL := FALSE;
    v_hasSetRejectLatched : BOOL := FALSE;
    v_hasSetPostChecked : BOOL := FALSE;
    v_hasSetGoPassed : BOOL := FALSE;
    v_hasSetNoGoPassed : BOOL := FALSE;
    v_hasSetError : BOOL := FALSE;
    v_setError : DINT := 0;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_faultFound := FALSE;
v_faultCode := 0;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND ToolHome AND NOT TapBusy AND NOT TapAlarm AND ClampOpen AND NOT ClampClosed AND NOT TapDone AND TapReady AND TapStopped AND CheckEnabled AND NOT CheckAlarm AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND GaugeEnabled AND NOT GaugeAlarm AND SelectorEnabled AND NOT SelectorAlarm AND MasterValid AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone)
    AND (TorqueNm = TorqueNm AND TorqueNm <= 3.4028234663852886e38 AND TorqueNm >= -3.4028234663852886e38)
    AND (ToolLengthMm = ToolLengthMm AND ToolLengthMm <= 3.4028234663852886e38 AND ToolLengthMm >= -3.4028234663852886e38)
    AND (PenetrationMm = PenetrationMm AND PenetrationMm <= 3.4028234663852886e38 AND PenetrationMm >= -3.4028234663852886e38)
    AND (EngagementTurns = EngagementTurns AND EngagementTurns <= 3.4028234663852886e38 AND EngagementTurns >= -3.4028234663852886e38)
    AND (PeakTorqueNm = PeakTorqueNm AND PeakTorqueNm <= 3.4028234663852886e38 AND PeakTorqueNm >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_Machined := FALSE;
        v_RejectLatched := FALSE;
        v_PostChecked := FALSE;
        v_GoPassed := FALSE;
        v_NoGoPassed := FALSE;
        v_error := 0;
        v_state := 0;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_faultFound := TRUE;
        v_faultCode := 1;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faultFound := TRUE;
        v_faultCode := 2;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faultFound := TRUE;
        v_faultCode := 3;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_faultFound := TRUE;
        v_faultCode := 4;
    ELSIF NOT (TorqueNm = TorqueNm AND TorqueNm <= 3.4028234663852886e38 AND TorqueNm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 900;
    ELSIF NOT (ToolLengthMm = ToolLengthMm AND ToolLengthMm <= 3.4028234663852886e38 AND ToolLengthMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 901;
    ELSIF NOT (PenetrationMm = PenetrationMm AND PenetrationMm <= 3.4028234663852886e38 AND PenetrationMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 902;
    ELSIF NOT (EngagementTurns = EngagementTurns AND EngagementTurns <= 3.4028234663852886e38 AND EngagementTurns >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 903;
    ELSIF NOT (PeakTorqueNm = PeakTorqueNm AND PeakTorqueNm <= 3.4028234663852886e38 AND PeakTorqueNm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 904;
    ELSIF NOT AirOK THEN
        v_faultFound := TRUE;
        v_faultCode := 5;
    ELSIF ClampClosed AND ClampOpen THEN
        v_faultFound := TRUE;
        v_faultCode := 6;
    ELSIF TapAlarm THEN
        v_faultFound := TRUE;
        v_faultCode := 20;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND NOT ClampClosed THEN
        v_faultFound := TRUE;
        v_faultCode := 21;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND NOT WorkpiecePresent THEN
        v_faultFound := TRUE;
        v_faultCode := 22;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND (TorqueNm > 8.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 23;
    ELSIF (v_state = 20) AND TapDone AND NOT TapBusy THEN
        v_faultFound := TRUE;
        v_faultCode := 24;
    ELSIF (v_state = 30) AND NOT TapBusy AND NOT TapDone THEN
        v_faultFound := TRUE;
        v_faultCode := 25;
    ELSIF NOT CheckEnabled OR CheckAlarm THEN
        v_faultFound := TRUE;
        v_faultCode := 400;
    ELSIF CheckBusy AND CheckDone THEN
        v_faultFound := TRUE;
        v_faultCode := 401;
    ELSIF (v_state = 211) AND NOT CheckBusy AND NOT CheckDone THEN
        v_faultFound := TRUE;
        v_faultCode := 402;
    ELSIF CheckBusy AND NOT ((v_state = 210) OR (v_state = 211) OR (v_state = 212)) THEN
        v_faultFound := TRUE;
        v_faultCode := 403;
    ELSIF CheckDone AND NOT ((v_state = 211) OR (v_state = 212)) THEN
        v_faultFound := TRUE;
        v_faultCode := 404;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 90) OR (v_state = 91) OR (v_state = 213)) AND (NOT CheckClear OR CheckBusy) THEN
        v_faultFound := TRUE;
        v_faultCode := 405;
    ELSIF ((v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213) OR (v_state = 10) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50)) AND (NOT ToolHome OR NOT TapStopped OR TapBusy) THEN
        v_faultFound := TRUE;
        v_faultCode := 406;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND NOT ClampClosed THEN
        v_faultFound := TRUE;
        v_faultCode := 407;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND NOT WorkpiecePresent THEN
        v_faultFound := TRUE;
        v_faultCode := 408;
    ELSIF ToolLengthMm < 0.0 THEN
        v_faultFound := TRUE;
        v_faultCode := 409;
    ELSIF TapBusy AND TapDone THEN
        v_faultFound := TRUE;
        v_faultCode := 410;
    ELSIF TapBusy AND NOT ((v_state = 20) OR (v_state = 30)) THEN
        v_faultFound := TRUE;
        v_faultCode := 411;
    ELSIF TapDone AND NOT ((v_state = 30) OR (v_state = 40) OR (v_state = 41)) THEN
        v_faultFound := TRUE;
        v_faultCode := 412;
    ELSIF NOT GaugeEnabled OR GaugeAlarm OR NOT SelectorEnabled OR SelectorAlarm THEN
        v_faultFound := TRUE;
        v_faultCode := 707;
    ELSIF ((v_state = 10) OR (v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354)) AND NOT WorkpiecePresent THEN
        v_faultFound := TRUE;
        v_faultCode := 708;
    ELSIF ((v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354)) AND NOT ClampClosed THEN
        v_faultFound := TRUE;
        v_faultCode := 709;
    ELSIF ((v_state = 10) OR (v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354)) AND NOT MasterValid THEN
        v_faultFound := TRUE;
        v_faultCode := 710;
    ELSIF (GaugeBusy AND GaugeDone) OR (SelectorBusy AND SelectorDone) THEN
        v_faultFound := TRUE;
        v_faultCode := 711;
    ELSIF GaugeBusy AND NOT ((v_state = 330) OR (v_state = 331) OR (v_state = 333) OR (v_state = 350) OR (v_state = 351) OR (v_state = 353)) THEN
        v_faultFound := TRUE;
        v_faultCode := 712;
    ELSIF GaugeDone AND NOT ((v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353)) THEN
        v_faultFound := TRUE;
        v_faultCode := 713;
    ELSIF ((v_state = 331) OR (v_state = 351)) AND NOT GaugeBusy AND NOT GaugeDone THEN
        v_faultFound := TRUE;
        v_faultCode := 714;
    ELSIF SelectorBusy AND NOT ((v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342)) THEN
        v_faultFound := TRUE;
        v_faultCode := 715;
    ELSIF SelectorDone AND NOT ((v_state = 321) OR (v_state = 322) OR (v_state = 341) OR (v_state = 342)) THEN
        v_faultFound := TRUE;
        v_faultCode := 716;
    ELSIF ((v_state = 321) OR (v_state = 341)) AND NOT SelectorBusy AND NOT SelectorDone THEN
        v_faultFound := TRUE;
        v_faultCode := 717;
    ELSIF ((v_state = 10) OR (v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 354) OR (v_state = 80)) AND NOT (GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone) THEN
        v_faultFound := TRUE;
        v_faultCode := 718;
    ELSIF ((v_state = 10) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354) OR (v_state = 80)) AND NOT (SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone) THEN
        v_faultFound := TRUE;
        v_faultCode := 719;
    ELSIF ((v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334)) AND (SelectedGauge <> 1) THEN
        v_faultFound := TRUE;
        v_faultCode := 720;
    ELSIF ((v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354)) AND (SelectedGauge <> 2) THEN
        v_faultFound := TRUE;
        v_faultCode := 721;
    ELSIF ((v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333)) AND (GaugeBusy OR GaugeDone) AND (ActiveGauge <> 1) THEN
        v_faultFound := TRUE;
        v_faultCode := 722;
    ELSIF ((v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353)) AND (GaugeBusy OR GaugeDone) AND (ActiveGauge <> 2) THEN
        v_faultFound := TRUE;
        v_faultCode := 723;
    ELSIF (v_state = 321) AND SelectorDone AND (SelectedGauge <> 1) THEN
        v_faultFound := TRUE;
        v_faultCode := 724;
    ELSIF (v_state = 341) AND SelectorDone AND (SelectedGauge <> 2) THEN
        v_faultFound := TRUE;
        v_faultCode := 725;
    ELSIF ((v_state = 333) OR (v_state = 353)) AND (NOT GaugeHome OR NOT GaugeStopped) THEN
        v_faultFound := TRUE;
        v_faultCode := 726;
    ELSIF (PenetrationMm < 0.0) OR (EngagementTurns < 0.0) OR (PeakTorqueNm < 0.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 727;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 90) OR (v_state = 91) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND (NOT (GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone) OR NOT (SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone)) THEN
        v_faultFound := TRUE;
        v_faultCode := 740;
    ELSIF ((v_state = 50) OR (v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354) OR (v_state = 80)) AND NOT (ToolHome AND TapStopped AND TapReady AND NOT TapBusy AND NOT TapDone AND CheckClear AND NOT CheckBusy AND NOT CheckDone) THEN
        v_faultFound := TRUE;
        v_faultCode := 741;
    ELSIF ((v_state = 50) OR (v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354)) AND (NOT ClampClosed OR NOT WorkpiecePresent) THEN
        v_faultFound := TRUE;
        v_faultCode := 742;
    END_IF;

    IF v_faultFound THEN
        v_state := 999;
        v_error := v_faultCode;
    ELSE
        v_transition := FALSE;
        v_goto := 0;
        v_hasSetMachined := FALSE;
        v_hasSetRejectLatched := FALSE;
        v_hasSetPostChecked := FALSE;
        v_hasSetGoPassed := FALSE;
        v_hasSetNoGoPassed := FALSE;
        v_hasSetError := FALSE;
        v_setError := 0;

        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolHome AND TapReady AND NOT TapBusy AND NOT TapDone AND NOT TapAlarm AND TapStopped AND CheckEnabled AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND NOT CheckAlarm AND MasterValid AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone THEN
                    v_transition := TRUE;
                    v_goto := 10;
                    v_hasSetMachined := TRUE;
                    v_setMachined := FALSE;
                    v_hasSetRejectLatched := TRUE;
                    v_setRejectLatched := FALSE;
                    v_hasSetPostChecked := TRUE;
                    v_setPostChecked := FALSE;
                    v_hasSetGoPassed := TRUE;
                    v_setGoPassed := FALSE;
                    v_hasSetNoGoPassed := TRUE;
                    v_setNoGoPassed := FALSE;
                END_IF;
            10:
                IF ClampClosed AND WorkpiecePresent THEN
                    v_transition := TRUE;
                    v_goto := 20;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 110;
                END_IF;
            20:
                IF TapBusy THEN
                    v_transition := TRUE;
                    v_goto := 30;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 120;
                END_IF;
            30:
                IF TapDone AND NOT TapBusy THEN
                    v_transition := TRUE;
                    v_goto := 40;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 130;
                END_IF;
            40:
                IF ToolHome AND TapStopped THEN
                    v_transition := TRUE;
                    v_goto := 41;
                    v_hasSetMachined := TRUE;
                    v_setMachined := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 140;
                END_IF;
            50:
                IF v_RejectLatched THEN
                    v_transition := TRUE;
                    v_goto := 80;
                ELSIF v_Machined AND NOT v_RejectLatched AND ToolHome AND TapStopped AND TapReady AND NOT TapBusy AND NOT TapDone AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone THEN
                    v_transition := TRUE;
                    v_goto := 320;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 150;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_transition := TRUE;
                    v_goto := 0;
                END_IF;
            210:
                IF CheckBusy THEN
                    v_transition := TRUE;
                    v_goto := 211;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 310;
                END_IF;
            211:
                IF CheckDone AND NOT CheckBusy AND (ToolLengthMm >= 59.8) AND (ToolLengthMm <= 60.2) THEN
                    v_transition := TRUE;
                    v_goto := 212;
                    v_hasSetPostChecked := TRUE;
                    v_setPostChecked := TRUE;
                ELSIF CheckDone AND NOT CheckBusy THEN
                    v_transition := TRUE;
                    v_goto := 212;
                    v_hasSetRejectLatched := TRUE;
                    v_setRejectLatched := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 311;
                END_IF;
            212:
                IF NOT CheckDone AND NOT CheckBusy AND CheckClear THEN
                    v_transition := TRUE;
                    v_goto := 213;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 312;
                END_IF;
            213:
                IF v_RejectLatched THEN
                    v_transition := TRUE;
                    v_goto := 50;
                ELSIF v_PostChecked THEN
                    v_transition := TRUE;
                    v_goto := 50;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 313;
                END_IF;
            41:
                IF NOT TapBusy AND NOT TapDone AND TapReady THEN
                    v_transition := TRUE;
                    v_goto := 42;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 141;
                END_IF;
            42:
                IF v_Machined THEN
                    v_transition := TRUE;
                    v_goto := 210;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 142;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_transition := TRUE;
                    v_goto := 0;
                END_IF;
            80:
                IF ClampOpen AND v_RejectLatched THEN
                    v_transition := TRUE;
                    v_goto := 91;
                ELSIF ClampOpen AND v_Machined AND NOT v_RejectLatched THEN
                    v_transition := TRUE;
                    v_goto := 90;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 150;
                END_IF;
            320:
                IF SelectorBusy THEN
                    v_transition := TRUE;
                    v_goto := 321;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 120;
                END_IF;
            321:
                IF SelectorDone AND NOT SelectorBusy AND SelectorLocked AND (SelectedGauge = 1) THEN
                    v_transition := TRUE;
                    v_goto := 322;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 121;
                END_IF;
            322:
                IF SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone AND (SelectedGauge = 1) THEN
                    v_transition := TRUE;
                    v_goto := 330;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 122;
                END_IF;
            330:
                IF GaugeBusy THEN
                    v_transition := TRUE;
                    v_goto := 331;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 130;
                END_IF;
            331:
                IF GaugeDone AND NOT GaugeBusy AND FullDepth AND (PenetrationMm >= 7.9) AND (PenetrationMm <= 8.1) AND (PeakTorqueNm >= 0.05) AND (PeakTorqueNm <= 0.8) THEN
                    v_transition := TRUE;
                    v_goto := 332;
                    v_hasSetGoPassed := TRUE;
                    v_setGoPassed := TRUE;
                ELSIF GaugeDone AND NOT GaugeBusy THEN
                    v_transition := TRUE;
                    v_goto := 332;
                    v_hasSetRejectLatched := TRUE;
                    v_setRejectLatched := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 131;
                END_IF;
            332:
                IF GaugeHome AND GaugeStopped THEN
                    v_transition := TRUE;
                    v_goto := 333;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 132;
                END_IF;
            333:
                IF GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone THEN
                    v_transition := TRUE;
                    v_goto := 334;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 133;
                END_IF;
            334:
                IF v_RejectLatched THEN
                    v_transition := TRUE;
                    v_goto := 80;
                ELSIF v_GoPassed THEN
                    v_transition := TRUE;
                    v_goto := 340;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 134;
                END_IF;
            340:
                IF SelectorBusy THEN
                    v_transition := TRUE;
                    v_goto := 341;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 140;
                END_IF;
            341:
                IF SelectorDone AND NOT SelectorBusy AND SelectorLocked AND (SelectedGauge = 2) THEN
                    v_transition := TRUE;
                    v_goto := 342;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 141;
                END_IF;
            342:
                IF SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone AND (SelectedGauge = 2) THEN
                    v_transition := TRUE;
                    v_goto := 350;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 142;
                END_IF;
            350:
                IF GaugeBusy THEN
                    v_transition := TRUE;
                    v_goto := 351;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 150;
                END_IF;
            351:
                IF GaugeDone AND NOT GaugeBusy AND TorqueLimitReached AND (EngagementTurns <= 2.0) AND (PeakTorqueNm >= 0.15) AND (PeakTorqueNm <= 0.8) THEN
                    v_transition := TRUE;
                    v_goto := 352;
                    v_hasSetNoGoPassed := TRUE;
                    v_setNoGoPassed := TRUE;
                ELSIF GaugeDone AND NOT GaugeBusy THEN
                    v_transition := TRUE;
                    v_goto := 352;
                    v_hasSetRejectLatched := TRUE;
                    v_setRejectLatched := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 151;
                END_IF;
            352:
                IF GaugeHome AND GaugeStopped THEN
                    v_transition := TRUE;
                    v_goto := 353;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 152;
                END_IF;
            353:
                IF GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone THEN
                    v_transition := TRUE;
                    v_goto := 354;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 153;
                END_IF;
            354:
                IF v_RejectLatched OR (v_GoPassed AND v_NoGoPassed) THEN
                    v_transition := TRUE;
                    v_goto := 80;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transition := TRUE;
                    v_goto := 999;
                    v_hasSetError := TRUE;
                    v_setError := 154;
                END_IF;
        END_CASE;

        IF v_transition THEN
            v_state := v_goto;
            IF v_hasSetMachined THEN
                v_Machined := v_setMachined;
            END_IF;
            IF v_hasSetRejectLatched THEN
                v_RejectLatched := v_setRejectLatched;
            END_IF;
            IF v_hasSetPostChecked THEN
                v_PostChecked := v_setPostChecked;
            END_IF;
            IF v_hasSetGoPassed THEN
                v_GoPassed := v_setGoPassed;
            END_IF;
            IF v_hasSetNoGoPassed THEN
                v_NoGoPassed := v_setNoGoPassed;
            END_IF;
            IF v_hasSetError THEN
                v_error := v_setError;
            END_IF;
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
IF (v_state = 0) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999) THEN
    Busy := FALSE;
ELSE
    Busy := TRUE;
END_IF;
IF (v_state = 90) OR (v_state = 91) THEN
    CycleDone := TRUE;
ELSE
    CycleDone := FALSE;
END_IF;
IF v_state = 999 THEN
    Fault := TRUE;
ELSE
    Fault := FALSE;
END_IF;
FaultCode := v_error;
GoodCount := v_goodCount;
RejectCount := v_rejectCount;

IF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) OR ((v_state = 50) OR (v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354)) THEN
    ClampCloseCmd := TRUE;
ELSE
    ClampCloseCmd := FALSE;
END_IF;

IF (v_state = 80) AND ToolHome AND TapStopped AND NOT TapBusy AND NOT TapDone AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone THEN
    ClampOpenCmd := TRUE;
ELSE
    ClampOpenCmd := FALSE;
END_IF;

IF (v_state = 20) AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone THEN
    TapExecute := TRUE;
ELSE
    TapExecute := FALSE;
END_IF;

IF v_state = 999 THEN
    TapAbort := TRUE;
ELSE
    TapAbort := FALSE;
END_IF;

PitchMmCmd := 1.0;
IF (v_state = 20) OR (v_state = 30) OR (v_state = 40) THEN
    SpeedRpmCmd := 300.0;
    FeedMmMinCmd := 300.0;
ELSE
    SpeedRpmCmd := 0.0;
    FeedMmMinCmd := 0.0;
END_IF;

IF v_state = 41 THEN
    TapAck := TRUE;
ELSE
    TapAck := FALSE;
END_IF;

IF (v_state = 210) AND ToolHome AND TapStopped AND NOT TapBusy AND NOT TapDone AND ClampClosed AND WorkpiecePresent AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone THEN
    CheckExecute := TRUE;
ELSE
    CheckExecute := FALSE;
END_IF;

IF v_state = 212 THEN
    CheckAck := TRUE;
ELSE
    CheckAck := FALSE;
END_IF;

IF v_state = 999 THEN
    CheckAbort := TRUE;
ELSE
    CheckAbort := FALSE;
END_IF;

IF v_state = 90 THEN
    QualityOK := TRUE;
ELSE
    QualityOK := FALSE;
END_IF;

IF v_state = 91 THEN
    QualityNOK := TRUE;
ELSE
    QualityNOK := FALSE;
END_IF;

IF ((v_state = 320) OR (v_state = 340)) AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND ClampClosed AND WorkpiecePresent AND ToolHome AND TapStopped AND TapReady AND NOT TapBusy AND NOT TapDone AND CheckClear AND NOT CheckBusy AND NOT CheckDone THEN
    SelectExecute := TRUE;
ELSE
    SelectExecute := FALSE;
END_IF;

IF (v_state = 322) OR (v_state = 342) THEN
    SelectAck := TRUE;
ELSE
    SelectAck := FALSE;
END_IF;

IF v_state = 999 THEN
    SelectAbort := TRUE;
ELSE
    SelectAbort := FALSE;
END_IF;

IF (v_state = 320) OR (v_state = 321) OR (v_state = 322) THEN
    SelectRequest := 1;
ELSIF (v_state = 340) OR (v_state = 341) OR (v_state = 342) THEN
    SelectRequest := 2;
ELSE
    SelectRequest := 0;
END_IF;

IF ((v_state = 330) OR (v_state = 350)) AND GaugeReady AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone AND ClampClosed AND WorkpiecePresent AND ToolHome AND TapStopped AND TapReady AND NOT TapBusy AND NOT TapDone AND CheckClear AND NOT CheckBusy AND NOT CheckDone THEN
    GaugeExecute := TRUE;
ELSE
    GaugeExecute := FALSE;
END_IF;

IF ((v_state = 333) OR (v_state = 353)) AND GaugeHome AND GaugeStopped THEN
    GaugeAck := TRUE;
ELSE
    GaugeAck := FALSE;
END_IF;

IF v_state = 999 THEN
    GaugeAbort := TRUE;
ELSE
    GaugeAbort := FALSE;
END_IF;

IF (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) THEN
    GaugeRequest := 1;
ELSIF (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) THEN
    GaugeRequest := 2;
ELSE
    GaugeRequest := 0;
END_IF;

END_FUNCTION_BLOCK