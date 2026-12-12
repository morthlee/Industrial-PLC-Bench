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
    NutAvailable : BOOL;
    NutTypeOK : BOOL;
    HoleQualified : BOOL;
    ToolHome : BOOL;
    ToolSeated : BOOL;
    MandrelEngaged : BOOL;
    MandrelClear : BOOL;
    SpindleStopped : BOOL;
    PullHome : BOOL;
    UnitEnabled : BOOL;
    UnitReady : BOOL;
    UnitBusy : BOOL;
    UnitDone : BOOL;
    UnitAlarm : BOOL;
    JobOK : BOOL;
    ResultJob : DINT;
    PeakForceKN : REAL;
    SetStrokeMm : REAL;
    ResidualForceKN : REAL;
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
    ToolAdvanceCmd : BOOL;
    ToolRetractCmd : BOOL;
    UnitExecute : BOOL;
    UnitAck : BOOL;
    UnitAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    JobRequest : DINT;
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
    v_threaded : BOOL := FALSE;
    v_setQualified : BOOL := FALSE;
    v_unthreaded : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_goPassed : BOOL := FALSE;
    v_noGoPassed : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_resetGuard := (SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT ToolSeated AND UnitEnabled AND NOT UnitAlarm AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SpindleStopped AND PullHome AND MandrelClear AND NOT MandrelEngaged AND (ResidualForceKN >= 0.0) AND (ResidualForceKN <= 0.1) AND GaugeEnabled AND NOT GaugeAlarm AND SelectorEnabled AND NOT SelectorAlarm AND MasterValid AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone) AND (PeakForceKN = PeakForceKN) AND (PeakForceKN <= 3.4028234663852886e38) AND (PeakForceKN >= -3.4028234663852886e38) AND (SetStrokeMm = SetStrokeMm) AND (SetStrokeMm <= 3.4028234663852886e38) AND (SetStrokeMm >= -3.4028234663852886e38) AND (ResidualForceKN = ResidualForceKN) AND (ResidualForceKN <= 3.4028234663852886e38) AND (ResidualForceKN >= -3.4028234663852886e38) AND (PenetrationMm = PenetrationMm) AND (PenetrationMm <= 3.4028234663852886e38) AND (PenetrationMm >= -3.4028234663852886e38) AND (EngagementTurns = EngagementTurns) AND (EngagementTurns <= 3.4028234663852886e38) AND (EngagementTurns >= -3.4028234663852886e38) AND (PeakTorqueNm = PeakTorqueNm) AND (PeakTorqueNm <= 3.4028234663852886e38) AND (PeakTorqueNm >= -3.4028234663852886e38);

    IF v_state = 999 THEN
        IF ResetCmd AND v_resetGuard THEN
            v_threaded := FALSE;
            v_setQualified := FALSE;
            v_unthreaded := FALSE;
            v_rejectLatched := FALSE;
            v_goPassed := FALSE;
            v_noGoPassed := FALSE;
            v_error := 0;
            v_state := 0;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_error := 1;
            v_state := 999;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_error := 2;
            v_state := 999;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_error := 3;
            v_state := 999;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_error := 4;
            v_state := 999;
        ELSIF NOT (PeakForceKN = PeakForceKN) OR NOT (PeakForceKN <= 3.4028234663852886e38) OR NOT (PeakForceKN >= -3.4028234663852886e38) THEN
            v_error := 900;
            v_state := 999;
        ELSIF NOT (SetStrokeMm = SetStrokeMm) OR NOT (SetStrokeMm <= 3.4028234663852886e38) OR NOT (SetStrokeMm >= -3.4028234663852886e38) THEN
            v_error := 901;
            v_state := 999;
        ELSIF NOT (ResidualForceKN = ResidualForceKN) OR NOT (ResidualForceKN <= 3.4028234663852886e38) OR NOT (ResidualForceKN >= -3.4028234663852886e38) THEN
            v_error := 902;
            v_state := 999;
        ELSIF NOT (PenetrationMm = PenetrationMm) OR NOT (PenetrationMm <= 3.4028234663852886e38) OR NOT (PenetrationMm >= -3.4028234663852886e38) THEN
            v_error := 903;
            v_state := 999;
        ELSIF NOT (EngagementTurns = EngagementTurns) OR NOT (EngagementTurns <= 3.4028234663852886e38) OR NOT (EngagementTurns >= -3.4028234663852886e38) THEN
            v_error := 904;
            v_state := 999;
        ELSIF NOT (PeakTorqueNm = PeakTorqueNm) OR NOT (PeakTorqueNm <= 3.4028234663852886e38) OR NOT (PeakTorqueNm >= -3.4028234663852886e38) THEN
            v_error := 905;
            v_state := 999;
        ELSIF NOT AirOK THEN
            v_error := 5;
            v_state := 999;
        ELSIF ClampClosed AND ClampOpen THEN
            v_error := 6;
            v_state := 999;
        ELSIF NOT UnitEnabled OR UnitAlarm THEN
            v_error := 7;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 43) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 60)) AND NOT WorkpiecePresent THEN
            v_error := 8;
            v_state := 999;
        ELSIF ((v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 43) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 60)) AND NOT ClampClosed THEN
            v_error := 9;
            v_state := 999;
        ELSIF ToolHome AND ToolSeated THEN
            v_error := 10;
            v_state := 999;
        ELSIF MandrelEngaged AND MandrelClear THEN
            v_error := 11;
            v_state := 999;
        ELSIF UnitBusy AND UnitDone THEN
            v_error := 12;
            v_state := 999;
        ELSIF UnitBusy AND ((v_state <> 20) AND (v_state <> 21) AND (v_state <> 40) AND (v_state <> 41) AND (v_state <> 50) AND (v_state <> 51)) THEN
            v_error := 13;
            v_state := 999;
        ELSIF UnitDone AND ((v_state <> 21) AND (v_state <> 22) AND (v_state <> 41) AND (v_state <> 42) AND (v_state <> 43) AND (v_state <> 51) AND (v_state <> 52)) THEN
            v_error := 14;
            v_state := 999;
        ELSIF ((v_state = 21) OR (v_state = 41) OR (v_state = 51)) AND NOT UnitBusy AND NOT UnitDone THEN
            v_error := 15;
            v_state := 999;
        ELSIF ((v_state = 21) OR (v_state = 22)) AND UnitDone AND (ResultJob <> 1) THEN
            v_error := 16;
            v_state := 999;
        ELSIF ((v_state = 41) OR (v_state = 42) OR (v_state = 43)) AND UnitDone AND (ResultJob <> 2) THEN
            v_error := 17;
            v_state := 999;
        ELSIF ((v_state = 51) OR (v_state = 52)) AND UnitDone AND (ResultJob <> 3) THEN
            v_error := 18;
            v_state := 999;
        ELSIF ((v_state = 21) OR (v_state = 51)) AND UnitDone AND NOT JobOK THEN
            v_error := 19;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 20)) AND (NOT NutAvailable OR NOT NutTypeOK OR NOT HoleQualified) THEN
            v_error := 20;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22)) AND (NOT ToolHome OR ToolSeated) THEN
            v_error := 21;
            v_state := 999;
        ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 43) OR (v_state = 50)) AND NOT (MandrelEngaged AND NOT MandrelClear) THEN
            v_error := 22;
            v_state := 999;
        ELSIF ((v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 43) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52)) AND (NOT ToolSeated OR ToolHome) THEN
            v_error := 23;
            v_state := 999;
        ELSIF ((v_state = 22) OR (v_state = 30) OR (v_state = 43) OR (v_state = 52) OR (v_state = 60) OR (v_state = 80)) AND (NOT SpindleStopped OR NOT PullHome) THEN
            v_error := 24;
            v_state := 999;
        ELSIF ((v_state = 43) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 60) OR (v_state = 80)) AND NOT ((ResidualForceKN >= 0.0) AND (ResidualForceKN <= 0.1)) THEN
            v_error := 25;
            v_state := 999;
        ELSIF ((v_state = 52) OR (v_state = 60) OR (v_state = 80)) AND NOT (MandrelClear AND NOT MandrelEngaged) THEN
            v_error := 26;
            v_state := 999;
        ELSIF ((v_state = 30) OR (v_state = 60) OR (v_state = 80)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone AND SpindleStopped AND PullHome) THEN
            v_error := 27;
            v_state := 999;
        ELSIF (PeakForceKN < 0.0) OR (SetStrokeMm < 0.0) OR (ResidualForceKN < 0.0) THEN
            v_error := 28;
            v_state := 999;
        ELSIF NOT GaugeEnabled OR GaugeAlarm OR NOT SelectorEnabled OR SelectorAlarm THEN
            v_error := 707;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354)) AND NOT WorkpiecePresent THEN
            v_error := 708;
            v_state := 999;
        ELSIF ((v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354)) AND NOT ClampClosed THEN
            v_error := 709;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354)) AND NOT MasterValid THEN
            v_error := 710;
            v_state := 999;
        ELSIF (GaugeBusy AND GaugeDone) OR (SelectorBusy AND SelectorDone) THEN
            v_error := 711;
            v_state := 999;
        ELSIF GaugeBusy AND ((v_state <> 330) AND (v_state <> 331) AND (v_state <> 333) AND (v_state <> 350) AND (v_state <> 351) AND (v_state <> 353)) THEN
            v_error := 712;
            v_state := 999;
        ELSIF GaugeDone AND ((v_state <> 331) AND (v_state <> 332) AND (v_state <> 333) AND (v_state <> 351) AND (v_state <> 352) AND (v_state <> 353)) THEN
            v_error := 713;
            v_state := 999;
        ELSIF ((v_state = 331) OR (v_state = 351)) AND NOT GaugeBusy AND NOT GaugeDone THEN
            v_error := 714;
            v_state := 999;
        ELSIF SelectorBusy AND ((v_state <> 320) AND (v_state <> 321) AND (v_state <> 322) AND (v_state <> 340) AND (v_state <> 341) AND (v_state <> 342)) THEN
            v_error := 715;
            v_state := 999;
        ELSIF SelectorDone AND ((v_state <> 321) AND (v_state <> 322) AND (v_state <> 341) AND (v_state <> 342)) THEN
            v_error := 716;
            v_state := 999;
        ELSIF ((v_state = 321) OR (v_state = 341)) AND NOT SelectorBusy AND NOT SelectorDone THEN
            v_error := 717;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 354) OR (v_state = 180)) AND NOT (GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone) THEN
            v_error := 718;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354) OR (v_state = 180)) AND NOT (SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone) THEN
            v_error := 719;
            v_state := 999;
        ELSIF ((v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334)) AND (SelectedGauge <> 1) THEN
            v_error := 720;
            v_state := 999;
        ELSIF ((v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354)) AND (SelectedGauge <> 2) THEN
            v_error := 721;
            v_state := 999;
        ELSIF ((v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333)) AND (GaugeBusy OR GaugeDone) AND (ActiveGauge <> 1) THEN
            v_error := 722;
            v_state := 999;
        ELSIF ((v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353)) AND (GaugeBusy OR GaugeDone) AND (ActiveGauge <> 2) THEN
            v_error := 723;
            v_state := 999;
        ELSIF (v_state = 321) AND SelectorDone AND (SelectedGauge <> 1) THEN
            v_error := 724;
            v_state := 999;
        ELSIF (v_state = 341) AND SelectorDone AND (SelectedGauge <> 2) THEN
            v_error := 725;
            v_state := 999;
        ELSIF ((v_state = 333) OR (v_state = 353)) AND (NOT GaugeHome OR NOT GaugeStopped) THEN
            v_error := 726;
            v_state := 999;
        ELSIF (PenetrationMm < 0.0) OR (EngagementTurns < 0.0) OR (PeakTorqueNm < 0.0) THEN
            v_error := 727;
            v_state := 999;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 43) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 60) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT (GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone) OR NOT (SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone)) THEN
            v_error := 740;
            v_state := 999;
        ELSIF ((v_state = 80) OR (v_state = 180) OR (v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354)) AND NOT (ToolHome AND NOT ToolSeated AND MandrelClear AND NOT MandrelEngaged AND SpindleStopped AND PullHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND (ResidualForceKN >= 0.0) AND (ResidualForceKN <= 0.1)) THEN
            v_error := 741;
            v_state := 999;
        ELSIF ((v_state = 80) OR (v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354)) AND (NOT WorkpiecePresent OR NOT ClampClosed) THEN
            v_error := 742;
            v_state := 999;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND HoleQualified AND NutAvailable AND NutTypeOK AND ToolHome AND NOT ToolSeated AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SpindleStopped AND PullHome AND MandrelClear AND NOT MandrelEngaged AND (ResidualForceKN >= 0.0) AND (ResidualForceKN <= 0.1) AND MasterValid AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone THEN
                        v_threaded := FALSE;
                        v_setQualified := FALSE;
                        v_unthreaded := FALSE;
                        v_rejectLatched := FALSE;
                        v_goPassed := FALSE;
                        v_noGoPassed := FALSE;
                        v_state := 10;
                    END_IF;
                10:
                    IF ClampClosed THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 110;
                        v_state := 999;
                    END_IF;
                20:
                    IF UnitBusy THEN
                        v_state := 21;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 120;
                        v_state := 999;
                    END_IF;
                21:
                    IF UnitDone AND NOT UnitBusy AND JobOK AND MandrelEngaged AND NOT MandrelClear AND SpindleStopped THEN
                        v_threaded := TRUE;
                        v_state := 22;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 121;
                        v_state := 999;
                    END_IF;
                22:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone AND SpindleStopped AND PullHome THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 122;
                        v_state := 999;
                    END_IF;
                30:
                    IF ToolSeated AND NOT ToolHome THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 130;
                        v_state := 999;
                    END_IF;
                40:
                    IF UnitBusy THEN
                        v_state := 41;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 140;
                        v_state := 999;
                    END_IF;
                41:
                    IF UnitDone AND NOT UnitBusy AND JobOK AND (PeakForceKN >= 8.0) AND (PeakForceKN <= 12.0) AND (SetStrokeMm >= 0.8) AND (SetStrokeMm <= 1.2) THEN
                        v_setQualified := TRUE;
                        v_state := 42;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_rejectLatched := TRUE;
                        v_state := 42;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 141;
                        v_state := 999;
                    END_IF;
                42:
                    IF PullHome AND SpindleStopped AND (ResidualForceKN >= 0.0) AND (ResidualForceKN <= 0.1) THEN
                        v_state := 43;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 142;
                        v_state := 999;
                    END_IF;
                43:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone AND SpindleStopped AND PullHome THEN
                        v_state := 50;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 143;
                        v_state := 999;
                    END_IF;
                50:
                    IF UnitBusy THEN
                        v_state := 51;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 150;
                        v_state := 999;
                    END_IF;
                51:
                    IF UnitDone AND NOT UnitBusy AND JobOK AND MandrelClear AND NOT MandrelEngaged AND SpindleStopped THEN
                        v_unthreaded := TRUE;
                        v_state := 52;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 151;
                        v_state := 999;
                    END_IF;
                52:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone AND SpindleStopped AND PullHome THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 152;
                        v_state := 999;
                    END_IF;
                60:
                    IF ToolHome AND NOT ToolSeated THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 160;
                        v_state := 999;
                    END_IF;
                80:
                    IF v_rejectLatched THEN
                        v_state := 180;
                    ELSIF v_setQualified AND v_unthreaded AND NOT v_rejectLatched AND ToolHome AND NOT ToolSeated AND MandrelClear AND NOT MandrelEngaged AND SpindleStopped AND PullHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND (ResidualForceKN >= 0.0) AND (ResidualForceKN <= 0.1) AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone THEN
                        v_state := 320;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 180;
                        v_state := 999;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_state := 0;
                    END_IF;
                91:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_state := 0;
                    END_IF;
                180:
                    IF ClampOpen AND v_rejectLatched THEN
                        v_state := 91;
                    ELSIF ClampOpen AND v_setQualified AND v_unthreaded AND NOT v_rejectLatched AND v_goPassed AND v_noGoPassed THEN
                        v_state := 90;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 180;
                        v_state := 999;
                    END_IF;
                320:
                    IF SelectorBusy THEN
                        v_state := 321;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 120;
                        v_state := 999;
                    END_IF;
                321:
                    IF SelectorDone AND NOT SelectorBusy AND SelectorLocked AND (SelectedGauge = 1) THEN
                        v_state := 322;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 121;
                        v_state := 999;
                    END_IF;
                322:
                    IF SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone AND (SelectedGauge = 1) THEN
                        v_state := 330;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 122;
                        v_state := 999;
                    END_IF;
                330:
                    IF GaugeBusy THEN
                        v_state := 331;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 130;
                        v_state := 999;
                    END_IF;
                331:
                    IF GaugeDone AND NOT GaugeBusy AND FullDepth AND (PenetrationMm >= 7.9) AND (PenetrationMm <= 8.1) AND (PeakTorqueNm >= 0.05) AND (PeakTorqueNm <= 0.8) THEN
                        v_goPassed := TRUE;
                        v_state := 332;
                    ELSIF GaugeDone AND NOT GaugeBusy THEN
                        v_rejectLatched := TRUE;
                        v_state := 332;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 131;
                        v_state := 999;
                    END_IF;
                332:
                    IF GaugeHome AND GaugeStopped THEN
                        v_state := 333;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 132;
                        v_state := 999;
                    END_IF;
                333:
                    IF GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone THEN
                        v_state := 334;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 133;
                        v_state := 999;
                    END_IF;
                334:
                    IF v_rejectLatched THEN
                        v_state := 180;
                    ELSIF v_goPassed THEN
                        v_state := 340;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 134;
                        v_state := 999;
                    END_IF;
                340:
                    IF SelectorBusy THEN
                        v_state := 341;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 140;
                        v_state := 999;
                    END_IF;
                341:
                    IF SelectorDone AND NOT SelectorBusy AND SelectorLocked AND (SelectedGauge = 2) THEN
                        v_state := 342;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 141;
                        v_state := 999;
                    END_IF;
                342:
                    IF SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone AND (SelectedGauge = 2) THEN
                        v_state := 350;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 142;
                        v_state := 999;
                    END_IF;
                350:
                    IF GaugeBusy THEN
                        v_state := 351;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 150;
                        v_state := 999;
                    END_IF;
                351:
                    IF GaugeDone AND NOT GaugeBusy AND TorqueLimitReached AND (EngagementTurns <= 2.0) AND (PeakTorqueNm >= 0.15) AND (PeakTorqueNm <= 0.8) THEN
                        v_noGoPassed := TRUE;
                        v_state := 352;
                    ELSIF GaugeDone AND NOT GaugeBusy THEN
                        v_rejectLatched := TRUE;
                        v_state := 352;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 151;
                        v_state := 999;
                    END_IF;
                352:
                    IF GaugeHome AND GaugeStopped THEN
                        v_state := 353;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 152;
                        v_state := 999;
                    END_IF;
                353:
                    IF GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone THEN
                        v_state := 354;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 153;
                        v_state := 999;
                    END_IF;
                354:
                    IF v_rejectLatched OR (v_goPassed AND v_noGoPassed) THEN
                        v_state := 180;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 154;
                        v_state := 999;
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 43) OR (v_state = 50) OR (v_state = 51) OR (v_state = 52) OR (v_state = 60)) OR ((v_state = 80) OR (v_state = 320) OR (v_state = 321) OR (v_state = 322) OR (v_state = 330) OR (v_state = 331) OR (v_state = 332) OR (v_state = 333) OR (v_state = 334) OR (v_state = 340) OR (v_state = 341) OR (v_state = 342) OR (v_state = 350) OR (v_state = 351) OR (v_state = 352) OR (v_state = 353) OR (v_state = 354));
    ClampOpenCmd := (v_state = 180) AND ToolHome AND NOT ToolSeated AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SpindleStopped AND PullHome AND MandrelClear AND NOT MandrelEngaged AND (ResidualForceKN >= 0.0) AND (ResidualForceKN <= 0.1) AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone;
    ToolAdvanceCmd := (v_state = 30) AND v_threaded AND MandrelEngaged AND NOT MandrelClear AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SpindleStopped AND PullHome AND ClampClosed AND WorkpiecePresent AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone;
    ToolRetractCmd := (v_state = 60) AND v_unthreaded AND MandrelClear AND NOT MandrelEngaged AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SpindleStopped AND PullHome AND (ResidualForceKN >= 0.0) AND (ResidualForceKN <= 0.1) AND ClampClosed AND WorkpiecePresent AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone;
    UnitExecute := ClampClosed AND WorkpiecePresent AND (((v_state = 20) AND ToolHome AND NOT ToolSeated AND NutAvailable AND NutTypeOK AND MandrelClear AND NOT MandrelEngaged) OR ((v_state = 40) AND v_threaded AND ToolSeated AND NOT ToolHome AND MandrelEngaged AND NOT MandrelClear) OR ((v_state = 50) AND v_threaded AND ToolSeated AND NOT ToolHome AND MandrelEngaged AND NOT MandrelClear AND PullHome AND (ResidualForceKN >= 0.0) AND (ResidualForceKN <= 0.1))) AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone;
    UnitAck := ((v_state = 22) OR (v_state = 43) OR (v_state = 52)) AND SpindleStopped AND PullHome AND (ResidualForceKN >= 0.0) AND (ResidualForceKN <= 0.1);
    UnitAbort := (v_state = 999);
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    IF (v_state = 20) OR (v_state = 21) OR (v_state = 22) THEN
        JobRequest := 1;
    ELSIF (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 43) THEN
        JobRequest := 2;
    ELSIF (v_state = 50) OR (v_state = 51) OR (v_state = 52) THEN
        JobRequest := 3;
    ELSE
        JobRequest := 0;
    END_IF;
    SelectExecute := ((v_state = 320) OR (v_state = 340)) AND GaugeHome AND GaugeStopped AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND ClampClosed AND WorkpiecePresent AND ToolHome AND NOT ToolSeated AND MandrelClear AND NOT MandrelEngaged AND SpindleStopped AND PullHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND (ResidualForceKN >= 0.0) AND (ResidualForceKN <= 0.1);
    SelectAck := ((v_state = 322) OR (v_state = 342));
    SelectAbort := (v_state = 999);
    IF (v_state = 320) OR (v_state = 321) OR (v_state = 322) THEN
        SelectRequest := 1;
    ELSIF (v_state = 340) OR (v_state = 341) OR (v_state = 342) THEN
        SelectRequest := 2;
    ELSE
        SelectRequest := 0;
    END_IF;
    GaugeExecute := ((v_state = 330) OR (v_state = 350)) AND GaugeReady AND SelectorLocked AND NOT SelectorBusy AND NOT SelectorDone AND ClampClosed AND WorkpiecePresent AND ToolHome AND NOT ToolSeated AND MandrelClear AND NOT MandrelEngaged AND SpindleStopped AND PullHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND (ResidualForceKN >= 0.0) AND (ResidualForceKN <= 0.1);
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