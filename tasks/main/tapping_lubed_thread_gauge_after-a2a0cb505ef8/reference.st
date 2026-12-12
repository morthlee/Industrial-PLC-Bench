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
    OilNozzleHome : BOOL;
    OilNozzleAtTap : BOOL;
    DoseEnabled : BOOL;
    DoseBusy : BOOL;
    DoseDone : BOOL;
    DoseAlarm : BOOL;
    TankOK : BOOL;
    SprayStopped : BOOL;
    DeliveredMl : REAL;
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
    OilNozzleExtendCmd : BOOL;
    OilNozzleRetractCmd : BOOL;
    DoseExecute : BOOL;
    DoseAck : BOOL;
    DoseAbort : BOOL;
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
    v_Lubed : BOOL := FALSE;
    v_GoPassed : BOOL := FALSE;
    v_NoGoPassed : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_faultTriggered : BOOL;
    v_faultCode : DINT;
    v_transitionGoto : DINT;
    v_setMachined : BOOL;
    v_setRejectLatched : BOOL;
    v_setPostChecked : BOOL;
    v_setLubed : BOOL;
    v_setGoPassed : BOOL;
    v_setNoGoPassed : BOOL;
    v_setError : DINT;
    v_hasSetMachined : BOOL;
    v_hasSetRejectLatched : BOOL;
    v_hasSetPostChecked : BOOL;
    v_hasSetLubed : BOOL;
    v_hasSetGoPassed : BOOL;
    v_hasSetNoGoPassed : BOOL;
    v_hasSetError : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

v_faultTriggered := FALSE;
v_faultCode := 0;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND ToolHome AND NOT TapBusy AND NOT TapAlarm AND ClampOpen AND NOT ClampClosed AND NOT TapDone AND TapReady AND TapStopped AND CheckEnabled AND NOT CheckAlarm AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND OilNozzleHome AND NOT OilNozzleAtTap AND NOT DoseBusy AND NOT DoseDone AND SprayStopped AND DoseEnabled AND NOT DoseAlarm AND TankOK AND GaugeEnabled AND NOT GaugeAlarm AND SelectorEnabled AND NOT SelectorAlarm AND MasterValid AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone) AND (TorqueNm = TorqueNm AND TorqueNm <= 3.4028234663852886e38 AND TorqueNm >= -3.4028234663852886e38) AND (ToolLengthMm = ToolLengthMm AND ToolLengthMm <= 3.4028234663852886e38 AND ToolLengthMm >= -3.4028234663852886e38) AND (DeliveredMl = DeliveredMl AND DeliveredMl <= 3.4028234663852886e38 AND DeliveredMl >= -3.4028234663852886e38) AND (PenetrationMm = PenetrationMm AND PenetrationMm <= 3.4028234663852886e38 AND PenetrationMm >= -3.4028234663852886e38) AND (EngagementTurns = EngagementTurns AND EngagementTurns <= 3.4028234663852886e38 AND EngagementTurns >= -3.4028234663852886e38) AND (PeakTorqueNm = PeakTorqueNm AND PeakTorqueNm <= 3.4028234663852886e38 AND PeakTorqueNm >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_Machined := FALSE;
        v_RejectLatched := FALSE;
        v_PostChecked := FALSE;
        v_Lubed := FALSE;
        v_GoPassed := FALSE;
        v_NoGoPassed := FALSE;
        v_error := 0;
        v_state := 0;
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
    ELSIF (CycleMs <= 0 OR CycleMs > 100) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 4;
    ELSIF NOT (TorqueNm = TorqueNm AND TorqueNm <= 3.4028234663852886e38 AND TorqueNm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 900;
    ELSIF NOT (ToolLengthMm = ToolLengthMm AND ToolLengthMm <= 3.4028234663852886e38 AND ToolLengthMm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 901;
    ELSIF NOT (DeliveredMl = DeliveredMl AND DeliveredMl <= 3.4028234663852886e38 AND DeliveredMl >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 902;
    ELSIF NOT (PenetrationMm = PenetrationMm AND PenetrationMm <= 3.4028234663852886e38 AND PenetrationMm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 903;
    ELSIF NOT (EngagementTurns = EngagementTurns AND EngagementTurns <= 3.4028234663852886e38 AND EngagementTurns >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 904;
    ELSIF NOT (PeakTorqueNm = PeakTorqueNm AND PeakTorqueNm <= 3.4028234663852886e38 AND PeakTorqueNm >= -3.4028234663852886e38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 905;
    ELSIF NOT AirOK THEN
        v_faultTriggered := TRUE;
        v_faultCode := 5;
    ELSIF ClampClosed AND ClampOpen THEN
        v_faultTriggered := TRUE;
        v_faultCode := 6;
    ELSIF TapAlarm THEN
        v_faultTriggered := TRUE;
        v_faultCode := 20;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND NOT ClampClosed THEN
        v_faultTriggered := TRUE;
        v_faultCode := 21;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND NOT WorkpiecePresent THEN
        v_faultTriggered := TRUE;
        v_faultCode := 22;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND TorqueNm > 8.0 THEN
        v_faultTriggered := TRUE;
        v_faultCode := 23;
    ELSIF v_state = 20 AND TapDone AND NOT TapBusy THEN
        v_faultTriggered := TRUE;
        v_faultCode := 24;
    ELSIF v_state = 30 AND NOT TapBusy AND NOT TapDone THEN
        v_faultTriggered := TRUE;
        v_faultCode := 25;
    ELSIF NOT CheckEnabled OR CheckAlarm THEN
        v_faultTriggered := TRUE;
        v_faultCode := 400;
    ELSIF CheckBusy AND CheckDone THEN
        v_faultTriggered := TRUE;
        v_faultCode := 401;
    ELSIF v_state = 211 AND NOT CheckBusy AND NOT CheckDone THEN
        v_faultTriggered := TRUE;
        v_faultCode := 402;
    ELSIF CheckBusy AND NOT ((v_state = 210) OR (v_state = 211) OR (v_state = 212)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 403;
    ELSIF CheckDone AND NOT ((v_state = 211) OR (v_state = 212)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 404;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 90) OR (v_state = 91) OR (v_state = 213)) AND (NOT CheckClear OR CheckBusy) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 405;
    ELSIF ((v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213) OR (v_state = 10) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50)) AND (NOT ToolHome OR NOT TapStopped OR TapBusy) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 406;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND NOT ClampClosed THEN
        v_faultTriggered := TRUE;
        v_faultCode := 407;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND NOT WorkpiecePresent THEN
        v_faultTriggered := TRUE;
        v_faultCode := 408;
    ELSIF ToolLengthMm < 0.0 THEN
        v_faultTriggered := TRUE;
        v_faultCode := 409;
    ELSIF TapBusy AND TapDone THEN
        v_faultTriggered := TRUE;
        v_faultCode := 410;
    ELSIF TapBusy AND NOT ((v_state = 20) OR (v_state = 30)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 411;
    ELSIF TapDone AND NOT ((v_state = 30) OR (v_state = 40) OR (v_state = 41)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 412;
    ELSIF NOT DoseEnabled OR DoseAlarm OR NOT TankOK THEN
        v_faultTriggered := TRUE;
        v_faultCode := 430;
    ELSIF ((OilNozzleHome AND OilNozzleAtTap) OR (DoseBusy AND DoseDone)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 431;
    ELSIF ((v_state = 220) OR (v_state = 221) OR (v_state = 222) OR (v_state = 223) OR (v_state = 224) OR (v_state = 225)) AND (NOT ToolHome OR NOT TapStopped OR TapBusy OR TapDone OR NOT ClampClosed OR NOT WorkpiecePresent OR NOT CheckClear OR CheckBusy OR CheckDone) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 432;
    ELSIF ((v_state = 221) OR (v_state = 222) OR (v_state = 223)) AND NOT OilNozzleAtTap THEN
        v_faultTriggered := TRUE;
        v_faultCode := 433;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 90) OR (v_state = 91) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213) OR (v_state = 225)) AND NOT (OilNozzleHome AND NOT OilNozzleAtTap AND NOT DoseBusy AND NOT DoseDone AND SprayStopped) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 434;
    ELSIF DoseBusy AND NOT ((v_state = 221) OR (v_state = 222) OR (v_state = 223)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 435;
    ELSIF DoseDone AND NOT ((v_state = 222) OR (v_state = 223)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 436;
    ELSIF v_state = 222 AND NOT DoseBusy AND NOT DoseDone THEN
        v_faultTriggered := TRUE;
        v_faultCode := 437;
    ELSIF DeliveredMl < 0.0 THEN
        v_faultTriggered := TRUE;
        v_faultCode := 438;
    ELSIF NOT GaugeEnabled OR GaugeAlarm OR (NOT SelectorEnabled) OR SelectorAlarm THEN
        v_faultTriggered := TRUE;
        v_faultCode := 707;
    ELSIF ((v_state = 10) OR (v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354)) AND (NOT WorkpiecePresent) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 708;
    ELSIF ((v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354)) AND (NOT ClampClosed) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 709;
    ELSIF ((v_state = 10) OR (v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354)) AND (NOT MasterValid) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 710;
    ELSIF (GaugeBusy AND GaugeDone) OR (SelectorBusy AND SelectorDone) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 711;
    ELSIF GaugeBusy AND NOT ((v_state = 330) OR (v_state = 331) OR (v_state = 333) OR (v_state = 350) OR (v_state = 351) OR (v_state = 353)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 712;
    ELSIF GaugeDone AND NOT ((v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 713;
    ELSIF ((v_state = 331) OR (v_state = 351)) AND (NOT GaugeBusy) AND (NOT GaugeDone) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 714;
    ELSIF SelectorBusy AND NOT ((v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 715;
    ELSIF SelectorDone AND NOT ((v_state = 321) OR (v_state = 322) OR (v_state = 341) OR (v_state = 342)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 716;
    ELSIF ((v_state = 321) OR (v_state = 341)) AND (NOT SelectorBusy) AND (NOT SelectorDone) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 717;
    ELSIF ((v_state = 10) OR (v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 354) OR (v_state = 80)) AND (NOT (GaugeHome AND GaugeStopped AND GaugeReady AND (NOT GaugeBusy) AND (NOT GaugeDone))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 718;
    ELSIF ((v_state = 10) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354) OR (v_state = 80)) AND (NOT (SelectorLocked AND (NOT SelectorBusy) AND (NOT SelectorDone))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 719;
    ELSIF ((v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334)) AND SelectedGauge <> 1 THEN
        v_faultTriggered := TRUE;
        v_faultCode := 720;
    ELSIF ((v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354)) AND SelectedGauge <> 2 THEN
        v_faultTriggered := TRUE;
        v_faultCode := 721;
    ELSIF ((v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333)) AND (GaugeBusy OR GaugeDone) AND (ActiveGauge <> 1) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 722;
    ELSIF ((v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353)) AND (GaugeBusy OR GaugeDone) AND (ActiveGauge <> 2) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 723;
    ELSIF v_state = 321 AND SelectorDone AND (SelectedGauge <> 1) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 724;
    ELSIF v_state = 341 AND SelectorDone AND (SelectedGauge <> 2) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 725;
    ELSIF ((v_state = 333) OR (v_state = 353)) AND (NOT GaugeHome OR NOT GaugeStopped) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 726;
    ELSIF PenetrationMm < 0.0 OR EngagementTurns < 0.0 OR PeakTorqueNm < 0.0 THEN
        v_faultTriggered := TRUE;
        v_faultCode := 727;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 90) OR (v_state = 91) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213) OR (v_state = 220) OR (v_state = 221) OR (v_state = 222) OR (v_state = 223) OR (v_state = 224) OR (v_state = 225)) AND (NOT (GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone) OR NOT (SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 740;
    ELSIF ((v_state = 50) OR (v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354) OR (v_state = 80)) AND NOT (ToolHome AND TapStopped AND TapReady AND NOT TapBusy AND NOT TapDone AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND OilNozzleHome AND NOT OilNozzleAtTap AND NOT DoseBusy AND NOT DoseDone AND SprayStopped) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 741;
    ELSIF ((v_state = 50) OR (v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354)) AND (NOT ClampClosed OR NOT WorkpiecePresent) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 742;
    END_IF;

    IF v_faultTriggered THEN
        v_state := 999;
        v_error := v_faultCode;
    ELSE
        v_transitionGoto := -1;
        v_hasSetMachined := FALSE;
        v_hasSetRejectLatched := FALSE;
        v_hasSetPostChecked := FALSE;
        v_hasSetLubed := FALSE;
        v_hasSetGoPassed := FALSE;
        v_hasSetNoGoPassed := FALSE;
        v_hasSetError := FALSE;

        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolHome AND TapReady AND NOT TapBusy AND NOT TapDone AND NOT TapAlarm AND TapStopped AND CheckEnabled AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND NOT CheckAlarm AND OilNozzleHome AND NOT OilNozzleAtTap AND NOT DoseBusy AND NOT DoseDone AND SprayStopped AND DoseEnabled AND NOT DoseAlarm AND TankOK AND MasterValid AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone THEN
                    v_transitionGoto := 10;
                    v_hasSetMachined := TRUE; v_setMachined := FALSE;
                    v_hasSetRejectLatched := TRUE; v_setRejectLatched := FALSE;
                    v_hasSetPostChecked := TRUE; v_setPostChecked := FALSE;
                    v_hasSetLubed := TRUE; v_setLubed := FALSE;
                    v_hasSetGoPassed := TRUE; v_setGoPassed := FALSE;
                    v_hasSetNoGoPassed := TRUE; v_setNoGoPassed := FALSE;
                END_IF;
            10:
                IF ClampClosed AND WorkpiecePresent THEN
                    v_transitionGoto := 220;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 110;
                END_IF;
            20:
                IF TapBusy THEN
                    v_transitionGoto := 30;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 120;
                END_IF;
            30:
                IF TapDone AND NOT TapBusy THEN
                    v_transitionGoto := 40;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 130;
                END_IF;
            40:
                IF ToolHome AND TapStopped THEN
                    v_transitionGoto := 41;
                    v_hasSetMachined := TRUE; v_setMachined := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 140;
                END_IF;
            50:
                IF v_RejectLatched THEN
                    v_transitionGoto := 80;
                ELSIF v_Machined AND NOT v_RejectLatched AND ToolHome AND TapStopped AND TapReady AND NOT TapBusy AND NOT TapDone AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND OilNozzleHome AND NOT OilNozzleAtTap AND NOT DoseBusy AND NOT DoseDone AND SprayStopped AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone THEN
                    v_transitionGoto := 320;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 150;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_transitionGoto := 0;
                END_IF;
            210:
                IF CheckBusy THEN
                    v_transitionGoto := 211;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 310;
                END_IF;
            211:
                IF CheckDone AND NOT CheckBusy AND ToolLengthMm >= 59.8 AND ToolLengthMm <= 60.2 THEN
                    v_transitionGoto := 212;
                    v_hasSetPostChecked := TRUE; v_setPostChecked := TRUE;
                ELSIF CheckDone AND NOT CheckBusy THEN
                    v_transitionGoto := 212;
                    v_hasSetRejectLatched := TRUE; v_setRejectLatched := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 311;
                END_IF;
            212:
                IF NOT CheckDone AND NOT CheckBusy AND CheckClear THEN
                    v_transitionGoto := 213;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 312;
                END_IF;
            213:
                IF v_RejectLatched THEN
                    v_transitionGoto := 50;
                ELSIF v_PostChecked THEN
                    v_transitionGoto := 50;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 313;
                END_IF;
            41:
                IF NOT TapBusy AND NOT TapDone AND TapReady THEN
                    v_transitionGoto := 42;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 141;
                END_IF;
            42:
                IF v_Machined THEN
                    v_transitionGoto := 210;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 142;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_transitionGoto := 0;
                END_IF;
            220:
                IF OilNozzleAtTap THEN
                    v_transitionGoto := 221;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 320;
                END_IF;
            221:
                IF DoseBusy THEN
                    v_transitionGoto := 222;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 321;
                END_IF;
            222:
                IF DoseDone AND NOT DoseBusy AND DeliveredMl >= 0.02 AND DeliveredMl <= 0.03 THEN
                    v_transitionGoto := 223;
                    v_hasSetLubed := TRUE; v_setLubed := TRUE;
                ELSIF DoseDone AND NOT DoseBusy THEN
                    v_transitionGoto := 223;
                    v_hasSetRejectLatched := TRUE; v_setRejectLatched := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 322;
                END_IF;
            223:
                IF NOT DoseBusy AND NOT DoseDone AND SprayStopped THEN
                    v_transitionGoto := 224;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 323;
                END_IF;
            224:
                IF OilNozzleHome AND NOT OilNozzleAtTap THEN
                    v_transitionGoto := 225;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 324;
                END_IF;
            225:
                IF v_RejectLatched THEN
                    v_transitionGoto := 50;
                ELSIF v_Lubed THEN
                    v_transitionGoto := 20;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 325;
                END_IF;
            80:
                IF ClampOpen AND v_RejectLatched THEN
                    v_transitionGoto := 91;
                ELSIF ClampOpen AND v_Machined AND NOT v_RejectLatched THEN
                    v_transitionGoto := 90;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 150;
                END_IF;
            320:
                IF SelectorBusy THEN
                    v_transitionGoto := 321;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 120;
                END_IF;
            321:
                IF SelectorDone AND (NOT SelectorBusy) AND SelectorLocked AND (SelectedGauge = 1) THEN
                    v_transitionGoto := 322;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 121;
                END_IF;
            322:
                IF SelectorLocked AND (NOT SelectorBusy) AND (NOT SelectorDone) AND (SelectedGauge = 1) THEN
                    v_transitionGoto := 330;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 122;
                END_IF;
            330:
                IF GaugeBusy THEN
                    v_transitionGoto := 331;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 130;
                END_IF;
            331:
                IF GaugeDone AND (NOT GaugeBusy) AND FullDepth AND (PenetrationMm >= 7.9) AND (PenetrationMm <= 8.1) AND (PeakTorqueNm >= 0.05) AND (PeakTorqueNm <= 0.8) THEN
                    v_transitionGoto := 332;
                    v_hasSetGoPassed := TRUE; v_setGoPassed := TRUE;
                ELSIF GaugeDone AND (NOT GaugeBusy) THEN
                    v_transitionGoto := 332;
                    v_hasSetRejectLatched := TRUE; v_setRejectLatched := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 131;
                END_IF;
            332:
                IF GaugeHome AND GaugeStopped THEN
                    v_transitionGoto := 333;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 132;
                END_IF;
            333:
                IF GaugeHome AND GaugeStopped AND GaugeReady AND (NOT GaugeBusy) AND (NOT GaugeDone) THEN
                    v_transitionGoto := 334;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 133;
                END_IF;
            334:
                IF v_RejectLatched THEN
                    v_transitionGoto := 80;
                ELSIF v_GoPassed THEN
                    v_transitionGoto := 340;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 134;
                END_IF;
            340:
                IF SelectorBusy THEN
                    v_transitionGoto := 341;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 140;
                END_IF;
            341:
                IF SelectorDone AND (NOT SelectorBusy) AND SelectorLocked AND (SelectedGauge = 2) THEN
                    v_transitionGoto := 342;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 141;
                END_IF;
            342:
                IF SelectorLocked AND (NOT SelectorBusy) AND (NOT SelectorDone) AND (SelectedGauge = 2) THEN
                    v_transitionGoto := 350;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 142;
                END_IF;
            350:
                IF GaugeBusy THEN
                    v_transitionGoto := 351;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 150;
                END_IF;
            351:
                IF GaugeDone AND (NOT GaugeBusy) AND TorqueLimitReached AND (EngagementTurns <= 2.0) AND (PeakTorqueNm >= 0.15) AND (PeakTorqueNm <= 0.8) THEN
                    v_transitionGoto := 352;
                    v_hasSetNoGoPassed := TRUE; v_setNoGoPassed := TRUE;
                ELSIF GaugeDone AND (NOT GaugeBusy) THEN
                    v_transitionGoto := 352;
                    v_hasSetRejectLatched := TRUE; v_setRejectLatched := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 151;
                END_IF;
            352:
                IF GaugeHome AND GaugeStopped THEN
                    v_transitionGoto := 353;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 152;
                END_IF;
            353:
                IF GaugeHome AND GaugeStopped AND GaugeReady AND (NOT GaugeBusy) AND (NOT GaugeDone) THEN
                    v_transitionGoto := 354;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 153;
                END_IF;
            354:
                IF v_RejectLatched OR (v_GoPassed AND v_NoGoPassed) THEN
                    v_transitionGoto := 80;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionGoto := 999;
                    v_hasSetError := TRUE; v_setError := 154;
                END_IF;
        END_CASE;

        IF v_transitionGoto <> -1 THEN
            v_state := v_transitionGoto;
            IF v_hasSetMachined THEN v_Machined := v_setMachined; END_IF;
            IF v_hasSetRejectLatched THEN v_RejectLatched := v_setRejectLatched; END_IF;
            IF v_hasSetPostChecked THEN v_PostChecked := v_setPostChecked; END_IF;
            IF v_hasSetLubed THEN v_Lubed := v_setLubed; END_IF;
            IF v_hasSetGoPassed THEN v_GoPassed := v_setGoPassed; END_IF;
            IF v_hasSetNoGoPassed THEN v_NoGoPassed := v_setNoGoPassed; END_IF;
            IF v_hasSetError THEN v_error := v_setError; END_IF;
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

ClampCloseCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) OR ((v_state = 220) OR (v_state = 221) OR (v_state = 222) OR (v_state = 223) OR (v_state = 224) OR (v_state = 225))) OR ((v_state = 50) OR (v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354));
ClampOpenCmd := (v_state = 80) AND ToolHome AND TapStopped AND NOT TapBusy AND NOT TapDone AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND OilNozzleHome AND NOT OilNozzleAtTap AND NOT DoseBusy AND NOT DoseDone AND SprayStopped AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone;
TapExecute := (v_state = 20) AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone;
TapAbort := (v_state = 999);
PitchMmCmd := 1.0;
IF (v_state = 20) OR (v_state = 30) OR (v_state = 40) THEN
    SpeedRpmCmd := 300.0;
    FeedMmMinCmd := 300.0;
ELSE
    SpeedRpmCmd := 0.0;
    FeedMmMinCmd := 0.0;
END_IF;
TapAck := (v_state = 41);
CheckExecute := (v_state = 210) AND ToolHome AND TapStopped AND NOT TapBusy AND NOT TapDone AND ClampClosed AND WorkpiecePresent AND OilNozzleHome AND NOT OilNozzleAtTap AND NOT DoseBusy AND NOT DoseDone AND SprayStopped AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone;
CheckAck := (v_state = 212);
CheckAbort := (v_state = 999);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
OilNozzleExtendCmd := (v_state = 220) AND ToolHome AND TapStopped AND NOT TapBusy AND NOT TapDone AND ClampClosed AND WorkpiecePresent AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone;
DoseExecute := (v_state = 221) AND OilNozzleAtTap AND ToolHome AND TapStopped AND NOT TapBusy AND NOT TapDone AND ClampClosed AND WorkpiecePresent AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone;
DoseAck := (v_state = 223);
DoseAbort := (v_state = 999);
OilNozzleRetractCmd := (v_state = 224) AND NOT DoseBusy AND NOT DoseDone AND SprayStopped AND ToolHome AND TapStopped AND NOT TapBusy AND NOT TapDone AND ClampClosed AND WorkpiecePresent AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone;
SelectExecute := ((v_state = 320) OR (v_state = 340)) AND GaugeHome AND GaugeStopped AND GaugeReady AND (NOT GaugeBusy) AND (NOT GaugeDone) AND ClampClosed AND WorkpiecePresent AND ToolHome AND TapStopped AND TapReady AND NOT TapBusy AND NOT TapDone AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND OilNozzleHome AND NOT OilNozzleAtTap AND NOT DoseBusy AND NOT DoseDone AND SprayStopped;
SelectAck := ((v_state = 322) OR (v_state = 342));
SelectAbort := (v_state = 999);
IF (v_state = 320) OR (v_state = 321) OR (v_state = 322) THEN
    SelectRequest := 1;
ELSIF (v_state = 340) OR (v_state = 341) OR (v_state = 342) THEN
    SelectRequest := 2;
ELSE
    SelectRequest := 0;
END_IF;
GaugeExecute := ((v_state = 330) OR (v_state = 350)) AND GaugeReady AND SelectorLocked AND (NOT SelectorBusy) AND (NOT SelectorDone) AND ClampClosed AND WorkpiecePresent AND ToolHome AND TapStopped AND TapReady AND NOT TapBusy AND NOT TapDone AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND OilNozzleHome AND NOT OilNozzleAtTap AND NOT DoseBusy AND NOT DoseDone AND SprayStopped;
GaugeAck := ((v_state = 333) OR (v_state = 353)) AND GaugeHome AND GaugeStopped;
GaugeAbort := (v_state = 999);
IF (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) THEN
    GaugeRequest := 1;
ELSIF (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) THEN
    GaugeRequest := 2;
ELSE
    GaugeRequest := 0;
END_IF;

END_FUNCTION_BLOCK