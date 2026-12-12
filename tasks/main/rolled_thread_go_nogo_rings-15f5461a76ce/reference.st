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
    AirOK : BOOL;
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    BlankPrepared : BOOL;
    RollToolingQualified : BOOL;
    ShoulderClearanceQualified : BOOL;
    LubricantFlow : BOOL;
    SpindleStopped : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    HeadHome : BOOL;
    HeadPreposition : BOOL;
    RollingContact : BOOL;
    RollEnd : BOOL;
    RollReady : BOOL;
    RollBusy : BOOL;
    RollDone : BOOL;
    RollAlarm : BOOL;
    RecordComplete : BOOL;
    ProcessAccepted : BOOL;
    FeedOverride100 : BOOL;
    SingleBlockOff : BOOL;
    SpeedRPM : REAL;
    CenterMarginMm : REAL;
    ContactRevolutions : REAL;
    RollRecipe : DINT;
    RingMethodQualified : BOOL;
    RingAccessQualified : BOOL;
    ThreadClean : BOOL;
    RingAlignmentValid : BOOL;
    GoReady : BOOL;
    GoBusy : BOOL;
    GoDone : BOOL;
    GoAlarm : BOOL;
    GoHome : BOOL;
    GoRecordComplete : BOOL;
    GoTrialComplete : BOOL;
    GoRecipe : DINT;
    GoPeakTorqueNm : REAL;
    GoFullLength : BOOL;
    GoDepthMm : REAL;
    NoGoReady : BOOL;
    NoGoBusy : BOOL;
    NoGoDone : BOOL;
    NoGoAlarm : BOOL;
    NoGoHome : BOOL;
    NoGoRecordComplete : BOOL;
    NoGoTrialComplete : BOOL;
    NoGoRecipe : DINT;
    NoGoPeakTorqueNm : REAL;
    NoGoBlocked : BOOL;
    NoGoEntryTurns : REAL;
    NoGoTrialTorqueNm : REAL;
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
    LubricantCmd : BOOL;
    SpinRunCmd : BOOL;
    SpinStopCmd : BOOL;
    ApproachCmd : BOOL;
    RollExecute : BOOL;
    RollAck : BOOL;
    RollAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    RollRequest : DINT;
    GoExecute : BOOL;
    GoAck : BOOL;
    GoAbort : BOOL;
    GoRequest : DINT;
    NoGoExecute : BOOL;
    NoGoAck : BOOL;
    NoGoAbort : BOOL;
    NoGoRequest : DINT;
END_VAR
VAR
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_clamped : BOOL;
    v_prepositioned : BOOL;
    v_rollingStarted : BOOL;
    v_contactSeen : BOOL;
    v_endSeen : BOOL;
    v_rollQualified : BOOL;
    v_returned : BOOL;
    v_rejectLatched : BOOL;
    v_goStarted : BOOL;
    v_goQualified : BOOL;
    v_noGoStarted : BOOL;
    v_noGoQualified : BOOL;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    fb_edge : User_RiseEdge;
END_VAR

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    v_resetGuard := (SafetyOK AND AirOK AND DriveReady AND NOT DriveAlarm AND NOT RollAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND HeadHome AND NOT HeadPreposition AND NOT RollingContact AND NOT RollEnd AND (CenterMarginMm >= 7.9) AND SpindleStopped AND (SpeedRPM <= 1.0) AND RollReady AND NOT RollBusy AND NOT RollDone AND NOT LubricantFlow AND GoReady AND NOT GoBusy AND NOT GoDone AND GoHome AND NoGoReady AND NOT NoGoBusy AND NOT NoGoDone AND NoGoHome AND RingMethodQualified AND RingAccessQualified AND ThreadClean AND RingAlignmentValid AND NOT GoAlarm AND NOT NoGoAlarm)
    AND (SpeedRPM = SpeedRPM AND SpeedRPM <= 3.4028234663852886e38 AND SpeedRPM >= -3.4028234663852886e38)
    AND (CenterMarginMm = CenterMarginMm AND CenterMarginMm <= 3.4028234663852886e38 AND CenterMarginMm >= -3.4028234663852886e38)
    AND (ContactRevolutions = ContactRevolutions AND ContactRevolutions <= 3.4028234663852886e38 AND ContactRevolutions >= -3.4028234663852886e38)
    AND (GoPeakTorqueNm = GoPeakTorqueNm AND GoPeakTorqueNm <= 3.4028234663852886e38 AND GoPeakTorqueNm >= -3.4028234663852886e38)
    AND (GoDepthMm = GoDepthMm AND GoDepthMm <= 3.4028234663852886e38 AND GoDepthMm >= -3.4028234663852886e38)
    AND (NoGoPeakTorqueNm = NoGoPeakTorqueNm AND NoGoPeakTorqueNm <= 3.4028234663852886e38 AND NoGoPeakTorqueNm >= -3.4028234663852886e38)
    AND (NoGoEntryTurns = NoGoEntryTurns AND NoGoEntryTurns <= 3.4028234663852886e38 AND NoGoEntryTurns >= -3.4028234663852886e38)
    AND (NoGoTrialTorqueNm = NoGoTrialTorqueNm AND NoGoTrialTorqueNm <= 3.4028234663852886e38 AND NoGoTrialTorqueNm >= -3.4028234663852886e38);

    IF v_state = 999 THEN
        IF ResetCmd AND v_resetGuard THEN
            v_clamped := FALSE;
            v_prepositioned := FALSE;
            v_rollingStarted := FALSE;
            v_contactSeen := FALSE;
            v_endSeen := FALSE;
            v_rollQualified := FALSE;
            v_returned := FALSE;
            v_rejectLatched := FALSE;
            v_goStarted := FALSE;
            v_goQualified := FALSE;
            v_noGoStarted := FALSE;
            v_noGoQualified := FALSE;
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
        ELSIF NOT (SpeedRPM = SpeedRPM AND SpeedRPM <= 3.4028234663852886e38 AND SpeedRPM >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (CenterMarginMm = CenterMarginMm AND CenterMarginMm <= 3.4028234663852886e38 AND CenterMarginMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (ContactRevolutions = ContactRevolutions AND ContactRevolutions <= 3.4028234663852886e38 AND ContactRevolutions >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT (GoPeakTorqueNm = GoPeakTorqueNm AND GoPeakTorqueNm <= 3.4028234663852886e38 AND GoPeakTorqueNm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 903;
        ELSIF NOT (GoDepthMm = GoDepthMm AND GoDepthMm <= 3.4028234663852886e38 AND GoDepthMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 904;
        ELSIF NOT (NoGoPeakTorqueNm = NoGoPeakTorqueNm AND NoGoPeakTorqueNm <= 3.4028234663852886e38 AND NoGoPeakTorqueNm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 905;
        ELSIF NOT (NoGoEntryTurns = NoGoEntryTurns AND NoGoEntryTurns <= 3.4028234663852886e38 AND NoGoEntryTurns >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 906;
        ELSIF NOT (NoGoTrialTorqueNm = NoGoTrialTorqueNm AND NoGoTrialTorqueNm <= 3.4028234663852886e38 AND NoGoTrialTorqueNm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 907;
        ELSIF (NOT AirOK) OR (NOT DriveReady) OR DriveAlarm OR RollAlarm THEN
            v_state := 999;
            v_error := 5;
        ELSIF ((ClampOpen AND ClampClosed) OR (HeadHome AND HeadPreposition) OR (HeadHome AND (RollingContact OR RollEnd)) OR (SpindleStopped AND (SpeedRPM > 1.0))) THEN
            v_state := 999;
            v_error := 6;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND ((NOT WorkpiecePresent) OR (NOT (BlankPrepared AND RollToolingQualified AND ShoulderClearanceQualified))) THEN
            v_state := 999;
            v_error := 7;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75)) AND (NOT ClampClosed) THEN
            v_state := 999;
            v_error := 8;
        ELSIF ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND (NOT LubricantFlow) THEN
            v_state := 999;
            v_error := 9;
        ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND (NOT ((SpeedRPM >= 580.0) AND (SpeedRPM <= 620.0) AND (NOT SpindleStopped))) THEN
            v_state := 999;
            v_error := 10;
        ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND ((NOT FeedOverride100) OR (NOT SingleBlockOff)) THEN
            v_state := 999;
            v_error := 11;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT (HeadHome AND NOT HeadPreposition AND NOT RollingContact AND NOT RollEnd AND (CenterMarginMm >= 7.9))) THEN
            v_state := 999;
            v_error := 12;
        ELSIF (v_state = 35) AND RollingContact THEN
            v_state := 999;
            v_error := 13;
        ELSIF (v_state = 40) AND (NOT RollBusy) AND ((NOT HeadPreposition) OR RollingContact) THEN
            v_state := 999;
            v_error := 14;
        ELSIF RollBusy AND RollDone THEN
            v_state := 999;
            v_error := 15;
        ELSIF RollBusy AND ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 55)) THEN
            v_state := 999;
            v_error := 16;
        ELSIF RollDone AND ((v_state <> 45) AND (v_state <> 50) AND (v_state <> 55)) THEN
            v_state := 999;
            v_error := 17;
        ELSIF ((v_state = 45) AND (NOT RollBusy) AND (NOT RollDone)) OR ((v_state = 50) AND (NOT RollDone)) THEN
            v_state := 999;
            v_error := 18;
        ELSIF ((v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND RollDone AND ((RollRecipe <> 21) OR (NOT RecordComplete)) THEN
            v_state := 999;
            v_error := 19;
        ELSIF ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 55) AND (v_state <> 999)) AND (NOT (RollReady AND NOT RollBusy AND NOT RollDone)) THEN
            v_state := 999;
            v_error := 20;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT (SpindleStopped AND (SpeedRPM <= 1.0))) THEN
            v_state := 999;
            v_error := 21;
        ELSIF (CenterMarginMm < 0.0) OR (CenterMarginMm > 8.1) OR (SpeedRPM < 0.0) OR (SpeedRPM > 650.0) OR (ContactRevolutions < 0.0) OR (ContactRevolutions >= 35.0) THEN
            v_state := 999;
            v_error := 22;
        ELSIF GoAlarm THEN
            v_state := 999;
            v_error := 700;
        ELSIF GoBusy AND GoDone THEN
            v_state := 999;
            v_error := 701;
        ELSIF GoBusy AND ((v_state <> 200) AND (v_state <> 201) AND (v_state <> 202)) THEN
            v_state := 999;
            v_error := 702;
        ELSIF GoDone AND ((v_state <> 201) AND (v_state <> 202)) THEN
            v_state := 999;
            v_error := 703;
        ELSIF (v_state = 201) AND (NOT GoBusy) AND (NOT GoDone) THEN
            v_state := 999;
            v_error := 704;
        ELSIF ((v_state = 201) OR (v_state = 202)) AND GoDone AND ((GoRecipe <> 26) OR (NOT GoRecordComplete) OR (NOT GoTrialComplete)) THEN
            v_state := 999;
            v_error := 705;
        ELSIF ((v_state <> 200) AND (v_state <> 201) AND (v_state <> 202) AND (v_state <> 203) AND (v_state <> 999)) AND (NOT (GoReady AND NOT GoBusy AND NOT GoDone AND GoHome)) THEN
            v_state := 999;
            v_error := 706;
        ELSIF (GoPeakTorqueNm < 0.0) OR (GoPeakTorqueNm > 1.0) THEN
            v_state := 999;
            v_error := 707;
        ELSIF NoGoAlarm THEN
            v_state := 999;
            v_error := 710;
        ELSIF NoGoBusy AND NoGoDone THEN
            v_state := 999;
            v_error := 711;
        ELSIF NoGoBusy AND ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212)) THEN
            v_state := 999;
            v_error := 712;
        ELSIF NoGoDone AND ((v_state <> 211) AND (v_state <> 212)) THEN
            v_state := 999;
            v_error := 713;
        ELSIF (v_state = 211) AND (NOT NoGoBusy) AND (NOT NoGoDone) THEN
            v_state := 999;
            v_error := 714;
        ELSIF ((v_state = 211) OR (v_state = 212)) AND NoGoDone AND ((NoGoRecipe <> 27) OR (NOT NoGoRecordComplete) OR (NOT NoGoTrialComplete)) THEN
            v_state := 999;
            v_error := 715;
        ELSIF ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212) AND (v_state <> 213) AND (v_state <> 999)) AND (NOT (NoGoReady AND NOT NoGoBusy AND NOT NoGoDone AND NoGoHome)) THEN
            v_state := 999;
            v_error := 716;
        ELSIF (NoGoPeakTorqueNm < 0.0) OR (NoGoPeakTorqueNm > 1.0) THEN
            v_state := 999;
            v_error := 717;
        ELSIF (NoGoEntryTurns < 0.0) OR (NoGoEntryTurns > 4.0) OR (NoGoTrialTorqueNm < 0.0) OR (NoGoTrialTorqueNm > 1.0) THEN
            v_state := 999;
            v_error := 790;
        ELSIF (GoDepthMm < 0.0) OR (GoDepthMm > 9.0) THEN
            v_state := 999;
            v_error := 791;
        ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND ((NOT (ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND BlankPrepared AND RollToolingQualified AND ShoulderClearanceQualified)) OR (NOT (HeadHome AND NOT HeadPreposition AND NOT RollingContact AND NOT RollEnd AND (CenterMarginMm >= 7.9) AND SpindleStopped AND (SpeedRPM <= 1.0) AND NOT LubricantFlow AND RollReady AND NOT RollBusy AND NOT RollDone)) OR (NOT (RingMethodQualified AND RingAccessQualified AND ThreadClean AND RingAlignmentValid))) THEN
            v_state := 999;
            v_error := 792;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND BlankPrepared AND RollToolingQualified AND ShoulderClearanceQualified AND ClampOpen AND HeadHome AND NOT HeadPreposition AND NOT RollingContact AND NOT RollEnd AND (CenterMarginMm >= 7.9) AND SpindleStopped AND (SpeedRPM <= 1.0) AND RollReady AND NOT RollBusy AND NOT RollDone AND NOT LubricantFlow AND GoReady AND NOT GoBusy AND NOT GoDone AND GoHome AND NoGoReady AND NOT NoGoBusy AND NOT NoGoDone AND NoGoHome AND RingMethodQualified AND RingAccessQualified AND ThreadClean AND RingAlignmentValid THEN
                        v_state := 10;
                        v_clamped := FALSE;
                        v_prepositioned := FALSE;
                        v_rollingStarted := FALSE;
                        v_contactSeen := FALSE;
                        v_endSeen := FALSE;
                        v_rollQualified := FALSE;
                        v_returned := FALSE;
                        v_rejectLatched := FALSE;
                        v_goStarted := FALSE;
                        v_goQualified := FALSE;
                        v_noGoStarted := FALSE;
                        v_noGoQualified := FALSE;
                    END_IF;
                10:
                    IF ClampClosed AND NOT ClampOpen THEN
                        v_state := 20;
                        v_clamped := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF LubricantFlow THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF (SpeedRPM >= 580.0) AND (SpeedRPM <= 620.0) AND NOT SpindleStopped THEN
                        v_state := 35;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                35:
                    IF HeadPreposition AND NOT HeadHome AND NOT RollingContact AND (CenterMarginMm >= 3.9) THEN
                        v_state := 40;
                        v_prepositioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 135;
                    END_IF;
                40:
                    IF RollBusy THEN
                        v_state := 45;
                        v_rollingStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                45:
                    IF RollDone AND NOT RollBusy THEN
                        v_state := 50;
                    ELSIF RollEnd AND v_contactSeen AND NOT v_endSeen THEN
                        v_endSeen := TRUE;
                    ELSIF RollingContact AND NOT v_contactSeen THEN
                        v_contactSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 145;
                    END_IF;
                50:
                    IF ProcessAccepted AND v_contactSeen AND v_endSeen AND (ContactRevolutions >= 18.0) AND (ContactRevolutions <= 26.0) THEN
                        v_state := 55;
                        v_rollQualified := TRUE;
                    ELSIF TRUE THEN
                        v_state := 55;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                55:
                    IF RollReady AND NOT RollBusy AND NOT RollDone THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 155;
                    END_IF;
                60:
                    IF HeadHome AND NOT HeadPreposition AND NOT RollingContact AND NOT RollEnd AND (CenterMarginMm >= 7.9) THEN
                        v_state := 70;
                        v_returned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                70:
                    IF SpindleStopped AND (SpeedRPM <= 1.0) THEN
                        v_state := 75;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                75:
                    IF NOT LubricantFlow AND v_rejectLatched THEN
                        v_state := 80;
                    ELSIF NOT LubricantFlow AND v_rollQualified AND NOT v_rejectLatched THEN
                        v_state := 200;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 175;
                    END_IF;
                80:
                    IF ClampOpen AND v_rejectLatched THEN
                        v_state := 91;
                    ELSIF ClampOpen AND v_rollQualified AND NOT v_rejectLatched AND v_goQualified AND v_noGoQualified THEN
                        v_state := 90;
                    ELSIF v_elapsedMs >= 5000 THEN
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
                    IF GoBusy THEN
                        v_state := 201;
                        v_goStarted := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 300;
                    END_IF;
                201:
                    IF GoDone AND NOT GoBusy AND GoFullLength AND (GoDepthMm >= 8.0) AND (GoDepthMm <= 8.2) AND (GoPeakTorqueNm <= 0.3) THEN
                        v_state := 202;
                        v_goQualified := TRUE;
                    ELSIF GoDone AND NOT GoBusy THEN
                        v_state := 202;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 301;
                    END_IF;
                202:
                    IF GoReady AND NOT GoBusy AND NOT GoDone THEN
                        v_state := 203;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 302;
                    END_IF;
                203:
                    IF GoReady AND NOT GoBusy AND NOT GoDone AND GoHome AND v_rejectLatched THEN
                        v_state := 80;
                    ELSIF GoReady AND NOT GoBusy AND NOT GoDone AND GoHome AND v_goQualified AND NOT v_rejectLatched THEN
                        v_state := 210;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 303;
                    END_IF;
                210:
                    IF NoGoBusy THEN
                        v_state := 211;
                        v_noGoStarted := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 310;
                    END_IF;
                211:
                    IF NoGoDone AND NOT NoGoBusy AND NoGoBlocked AND (NoGoEntryTurns <= 2.0) AND (NoGoTrialTorqueNm >= 0.1) AND (NoGoTrialTorqueNm <= 0.2) AND (NoGoPeakTorqueNm <= 0.3) THEN
                        v_state := 212;
                        v_noGoQualified := TRUE;
                    ELSIF NoGoDone AND NOT NoGoBusy THEN
                        v_state := 212;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 311;
                    END_IF;
                212:
                    IF NoGoReady AND NOT NoGoBusy AND NOT NoGoDone THEN
                        v_state := 213;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 312;
                    END_IF;
                213:
                    IF NoGoReady AND NOT NoGoBusy AND NOT NoGoDone AND NoGoHome THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 313;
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75)) OR ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213));
    ClampOpenCmd := (v_state = 80) AND HeadHome AND NOT HeadPreposition AND NOT RollingContact AND NOT RollEnd AND (CenterMarginMm >= 7.9) AND SpindleStopped AND (SpeedRPM <= 1.0) AND RollReady AND NOT RollBusy AND NOT RollDone AND NOT LubricantFlow AND GoReady AND NOT GoBusy AND NOT GoDone AND GoHome AND NoGoReady AND NOT NoGoBusy AND NOT NoGoDone AND NoGoHome;
    LubricantCmd := ((v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70));
    SpinRunCmd := ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND LubricantFlow;
    SpinStopCmd := ((v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 999)) OR ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213));
    ApproachCmd := (v_state = 35) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND BlankPrepared AND RollToolingQualified AND ShoulderClearanceQualified AND LubricantFlow AND (SpeedRPM >= 580.0) AND (SpeedRPM <= 620.0) AND NOT SpindleStopped AND FeedOverride100 AND SingleBlockOff AND RollReady AND NOT RollBusy AND NOT RollDone AND NOT RollingContact;
    RollExecute := (v_state = 40) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND BlankPrepared AND RollToolingQualified AND ShoulderClearanceQualified AND LubricantFlow AND (SpeedRPM >= 580.0) AND (SpeedRPM <= 620.0) AND NOT SpindleStopped AND FeedOverride100 AND SingleBlockOff AND HeadPreposition AND NOT HeadHome AND NOT RollingContact;
    RollAck := (v_state = 55);
    RollAbort := (v_state = 999);
    RollRequest := 21;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := v_rejectLatched OR ((v_state = 999) AND v_rollingStarted);
    GoExecute := (v_state = 200) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND BlankPrepared AND RollToolingQualified AND ShoulderClearanceQualified AND HeadHome AND NOT HeadPreposition AND NOT RollingContact AND NOT RollEnd AND (CenterMarginMm >= 7.9) AND SpindleStopped AND (SpeedRPM <= 1.0) AND NOT LubricantFlow AND RollReady AND NOT RollBusy AND NOT RollDone AND RingMethodQualified AND RingAccessQualified AND ThreadClean AND RingAlignmentValid AND GoHome AND NoGoReady AND NOT NoGoBusy AND NOT NoGoDone AND NoGoHome;
    GoAck := (v_state = 202);
    GoAbort := (v_state = 999);
    GoRequest := 26;
    NoGoExecute := (v_state = 210) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND BlankPrepared AND RollToolingQualified AND ShoulderClearanceQualified AND HeadHome AND NOT HeadPreposition AND NOT RollingContact AND NOT RollEnd AND (CenterMarginMm >= 7.9) AND SpindleStopped AND (SpeedRPM <= 1.0) AND NOT LubricantFlow AND RollReady AND NOT RollBusy AND NOT RollDone AND RingMethodQualified AND RingAccessQualified AND ThreadClean AND RingAlignmentValid AND NoGoHome AND GoReady AND NOT GoBusy AND NOT GoDone AND GoHome;
    NoGoAck := (v_state = 212);
    NoGoAbort := (v_state = 999);
    NoGoRequest := 27;

END_FUNCTION_BLOCK