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
    NestClosed : BOOL;
    NestOpen : BOOL;
    StackPrepared : BOOL;
    ToolingQualified : BOOL;
    DieLocked : BOOL;
    HolderDown : BOOL;
    HolderUp : BOOL;
    PunchHome : BOOL;
    PunchContact : BOOL;
    AxisStopped : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    FeedReady : BOOL;
    FeedBusy : BOOL;
    FeedDone : BOOL;
    FeedAlarm : BOOL;
    FeederClear : BOOL;
    RivetPresent : BOOL;
    RivetMatched : BOOL;
    SetReady : BOOL;
    SetBusy : BOOL;
    SetDone : BOOL;
    SetAlarm : BOOL;
    SettingActive : BOOL;
    RivetConsumed : BOOL;
    CurveComplete : BOOL;
    CurveAccepted : BOOL;
    FeedCount : DINT;
    FeedRecipe : DINT;
    SetRecipe : DINT;
    ForceKN : REAL;
    PunchStrokeMm : REAL;
    PeakForceKN : REAL;
    FinalStrokeMm : REAL;
    HeadReady : BOOL;
    HeadBusy : BOOL;
    HeadDone : BOOL;
    HeadAlarm : BOOL;
    HeadProbeHome : BOOL;
    HeadReferenceValid : BOOL;
    HeadMethodQualified : BOOL;
    HeadDatumStable : BOOL;
    HeadCoverageComplete : BOOL;
    HeadHeightMm : REAL;
    HeadRecipe : DINT;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    NestCloseCmd : BOOL;
    NestOpenCmd : BOOL;
    FeedExecute : BOOL;
    FeedAck : BOOL;
    HolderDownCmd : BOOL;
    HolderUpCmd : BOOL;
    ApproachCmd : BOOL;
    SetExecute : BOOL;
    SetAck : BOOL;
    UnloadCmd : BOOL;
    PunchReturnCmd : BOOL;
    FeedAbort : BOOL;
    SetAbort : BOOL;
    AxisAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    FeedRequest : DINT;
    SetRequest : DINT;
    HeadExecute : BOOL;
    HeadAck : BOOL;
    HeadAbort : BOOL;
    HeadRequest : DINT;
END_VAR
VAR
    fb_edge : User_RiseEdge;
    v_startEdge : BOOL;
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_feedStarted : BOOL;
    v_fed : BOOL;
    v_contactReached : BOOL;
    v_setStarted : BOOL;
    v_settingSeen : BOOL;
    v_setQualified : BOOL;
    v_unloaded : BOOL;
    v_returned : BOOL;
    v_rejectLatched : BOOL;
    v_headStarted : BOOL;
    v_headQualified : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
END_VAR

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND AirOK AND DriveReady AND NOT DriveAlarm AND NOT FeedAlarm AND NOT SetAlarm AND NestOpen AND NOT NestClosed AND HolderUp AND NOT HolderDown AND NOT WorkpiecePresent AND NOT RivetPresent AND PunchHome AND NOT PunchContact AND AxisStopped AND PunchStrokeMm <= 0.05 AND ForceKN <= 1.0 AND FeedReady AND NOT FeedBusy AND NOT FeedDone AND FeederClear AND SetReady AND NOT SetBusy AND NOT SetDone AND NOT SettingActive AND HeadReady AND NOT HeadBusy AND NOT HeadDone AND HeadProbeHome AND HeadReferenceValid AND HeadMethodQualified AND NOT HeadAlarm) AND (ForceKN = ForceKN AND ForceKN <= 3.4028234663852886e38 AND ForceKN >= -3.4028234663852886e38) AND (PunchStrokeMm = PunchStrokeMm AND PunchStrokeMm <= 3.4028234663852886e38 AND PunchStrokeMm >= -3.4028234663852886e38) AND (PeakForceKN = PeakForceKN AND PeakForceKN <= 3.4028234663852886e38 AND PeakForceKN >= -3.4028234663852886e38) AND (FinalStrokeMm = FinalStrokeMm AND FinalStrokeMm <= 3.4028234663852886e38 AND FinalStrokeMm >= -3.4028234663852886e38) AND (HeadHeightMm = HeadHeightMm AND HeadHeightMm <= 3.4028234663852886e38 AND HeadHeightMm >= -3.4028234663852886e38);
        IF ResetCmd AND v_resetGuard THEN
            v_feedStarted := FALSE;
            v_fed := FALSE;
            v_contactReached := FALSE;
            v_setStarted := FALSE;
            v_settingSeen := FALSE;
            v_setQualified := FALSE;
            v_unloaded := FALSE;
            v_returned := FALSE;
            v_rejectLatched := FALSE;
            v_headStarted := FALSE;
            v_headQualified := FALSE;
            v_error := 0;
            v_state := 0;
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
        ELSIF NOT (ForceKN = ForceKN AND ForceKN <= 3.4028234663852886e38 AND ForceKN >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (PunchStrokeMm = PunchStrokeMm AND PunchStrokeMm <= 3.4028234663852886e38 AND PunchStrokeMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (PeakForceKN = PeakForceKN AND PeakForceKN <= 3.4028234663852886e38 AND PeakForceKN >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT (FinalStrokeMm = FinalStrokeMm AND FinalStrokeMm <= 3.4028234663852886e38 AND FinalStrokeMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 903;
        ELSIF NOT (HeadHeightMm = HeadHeightMm AND HeadHeightMm <= 3.4028234663852886e38 AND HeadHeightMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 904;
        ELSIF (NOT AirOK) OR (NOT DriveReady) OR DriveAlarm OR FeedAlarm OR SetAlarm THEN
            v_state := 999;
            v_error := 5;
        ELSIF ((NestClosed AND NestOpen) OR (HolderDown AND HolderUp) OR (PunchHome AND PunchContact)) THEN
            v_state := 999;
            v_error := 6;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80)) AND ((NOT WorkpiecePresent) OR (NOT StackPrepared) OR (NOT ToolingQualified) OR (NOT DieLocked)) THEN
            v_state := 999;
            v_error := 7;
        ELSIF ((v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND (NOT NestClosed) THEN
            v_state := 999;
            v_error := 8;
        ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60)) AND ((NOT HolderDown) OR HolderUp) THEN
            v_state := 999;
            v_error := 9;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 70) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT (PunchHome AND NOT PunchContact AND AxisStopped AND PunchStrokeMm <= 0.05 AND ForceKN <= 1.0)) THEN
            v_state := 999;
            v_error := 10;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT HolderUp) THEN
            v_state := 999;
            v_error := 11;
        ELSIF FeedBusy AND FeedDone THEN
            v_state := 999;
            v_error := 12;
        ELSIF FeedBusy AND ((v_state <> 20) AND (v_state <> 21) AND (v_state <> 22)) THEN
            v_state := 999;
            v_error := 13;
        ELSIF FeedDone AND ((v_state <> 21) AND (v_state <> 22)) THEN
            v_state := 999;
            v_error := 14;
        ELSIF (v_state = 21) AND (NOT FeedBusy) AND (NOT FeedDone) THEN
            v_state := 999;
            v_error := 15;
        ELSIF ((v_state = 21) OR (v_state = 22)) AND FeedDone AND ((FeedCount <> 1) OR (FeedRecipe <> 6) OR (NOT RivetPresent) OR (NOT RivetMatched)) THEN
            v_state := 999;
            v_error := 16;
        ELSIF ((v_state <> 20) AND (v_state <> 21) AND (v_state <> 22) AND (v_state <> 999)) AND (NOT (FeedReady AND NOT FeedBusy AND NOT FeedDone AND FeederClear)) THEN
            v_state := 999;
            v_error := 17;
        ELSIF ((v_state = 25) OR (v_state = 30) OR ((v_state = 40) AND (NOT SetBusy))) AND ((NOT RivetPresent) OR (NOT RivetMatched)) THEN
            v_state := 999;
            v_error := 18;
        ELSIF SetBusy AND SetDone THEN
            v_state := 999;
            v_error := 19;
        ELSIF SetBusy AND ((v_state <> 40) AND (v_state <> 41) AND (v_state <> 42)) THEN
            v_state := 999;
            v_error := 20;
        ELSIF SetDone AND ((v_state <> 41) AND (v_state <> 42)) THEN
            v_state := 999;
            v_error := 21;
        ELSIF (v_state = 41) AND (NOT SetBusy) AND (NOT SetDone) THEN
            v_state := 999;
            v_error := 22;
        ELSIF ((v_state = 41) OR (v_state = 42)) AND SetDone AND ((SetRecipe <> 8) OR (NOT CurveComplete) OR (NOT RivetConsumed) OR RivetPresent) THEN
            v_state := 999;
            v_error := 23;
        ELSIF SettingActive AND ((v_state <> 40) AND (v_state <> 41)) THEN
            v_state := 999;
            v_error := 24;
        ELSIF ((v_state <> 40) AND (v_state <> 41) AND (v_state <> 42) AND (v_state <> 999)) AND (NOT (SetReady AND NOT SetBusy AND NOT SetDone AND NOT SettingActive)) THEN
            v_state := 999;
            v_error := 25;
        ELSIF ((v_state = 60) OR (v_state = 70) OR (v_state = 80)) AND (ForceKN > 1.0) THEN
            v_state := 999;
            v_error := 26;
        ELSIF (ForceKN < 0.0) OR (ForceKN > 60.0) OR (PunchStrokeMm < 0.0) OR (PunchStrokeMm > 6.0) OR (PeakForceKN < 0.0) OR (PeakForceKN > 60.0) OR (FinalStrokeMm < 0.0) OR (FinalStrokeMm > 6.0) THEN
            v_state := 999;
            v_error := 27;
        ELSIF HeadAlarm THEN
            v_state := 999;
            v_error := 700;
        ELSIF HeadBusy AND HeadDone THEN
            v_state := 999;
            v_error := 701;
        ELSIF HeadBusy AND ((v_state <> 200) AND (v_state <> 201) AND (v_state <> 202)) THEN
            v_state := 999;
            v_error := 702;
        ELSIF HeadDone AND ((v_state <> 201) AND (v_state <> 202)) THEN
            v_state := 999;
            v_error := 703;
        ELSIF (v_state = 201) AND (NOT HeadBusy) AND (NOT HeadDone) THEN
            v_state := 999;
            v_error := 704;
        ELSIF ((v_state = 201) OR (v_state = 202)) AND HeadDone AND ((HeadRecipe <> 9) OR (NOT HeadCoverageComplete)) THEN
            v_state := 999;
            v_error := 705;
        ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND ((NOT (NestClosed AND NOT NestOpen AND WorkpiecePresent AND StackPrepared AND DieLocked AND ToolingQualified)) OR (NOT (PunchHome AND NOT PunchContact AND AxisStopped AND PunchStrokeMm <= 0.05 AND ForceKN <= 1.0 AND HolderUp AND NOT HolderDown)) OR (NOT (FeedReady AND NOT FeedBusy AND NOT FeedDone AND FeederClear)) OR (NOT (SetReady AND NOT SetBusy AND NOT SetDone AND NOT SettingActive))) THEN
            v_state := 999;
            v_error := 706;
        ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND ((NOT HeadReferenceValid) OR (NOT HeadMethodQualified)) THEN
            v_state := 999;
            v_error := 707;
        ELSIF ((v_state = 201) OR (v_state = 202)) AND (NOT HeadDatumStable) THEN
            v_state := 999;
            v_error := 708;
        ELSIF ((v_state <> 200) AND (v_state <> 201) AND (v_state <> 202) AND (v_state <> 203) AND (v_state <> 999)) AND (NOT (HeadReady AND NOT HeadBusy AND NOT HeadDone AND HeadProbeHome)) THEN
            v_state := 999;
            v_error := 709;
        ELSIF (HeadHeightMm < -1.0) OR (HeadHeightMm > 2.0) THEN
            v_state := 999;
            v_error := 710;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND StackPrepared AND ToolingQualified AND DieLocked AND NestOpen AND HolderUp AND NOT HolderDown AND NOT RivetPresent AND PunchHome AND NOT PunchContact AND AxisStopped AND PunchStrokeMm <= 0.05 AND ForceKN <= 1.0 AND FeedReady AND NOT FeedBusy AND NOT FeedDone AND FeederClear AND SetReady AND NOT SetBusy AND NOT SetDone AND NOT SettingActive AND HeadReady AND NOT HeadBusy AND NOT HeadDone AND HeadProbeHome AND HeadReferenceValid AND HeadMethodQualified THEN
                        v_feedStarted := FALSE;
                        v_fed := FALSE;
                        v_contactReached := FALSE;
                        v_setStarted := FALSE;
                        v_settingSeen := FALSE;
                        v_setQualified := FALSE;
                        v_unloaded := FALSE;
                        v_returned := FALSE;
                        v_rejectLatched := FALSE;
                        v_headStarted := FALSE;
                        v_headQualified := FALSE;
                        v_state := 10;
                    END_IF;
                10:
                    IF NestClosed THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF FeedBusy THEN
                        v_feedStarted := TRUE;
                        v_state := 21;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                21:
                    IF FeedDone AND NOT FeedBusy AND FeedCount = 1 AND RivetPresent AND RivetMatched THEN
                        v_fed := TRUE;
                        v_state := 22;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 121;
                    END_IF;
                22:
                    IF FeedReady AND NOT FeedBusy AND NOT FeedDone AND FeederClear THEN
                        v_state := 25;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 122;
                    END_IF;
                25:
                    IF HolderDown AND NOT HolderUp THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 125;
                    END_IF;
                30:
                    IF PunchContact AND NOT PunchHome AND AxisStopped AND ForceKN >= 1.0 AND ForceKN <= 3.0 THEN
                        v_contactReached := TRUE;
                        v_state := 40;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF SetBusy THEN
                        v_setStarted := TRUE;
                        v_state := 41;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                41:
                    IF SettingActive AND NOT v_settingSeen THEN
                        v_settingSeen := TRUE;
                    ELSIF SetDone AND NOT SetBusy AND NOT SettingActive AND v_settingSeen AND CurveAccepted AND PeakForceKN >= 30.0 AND PeakForceKN <= 45.0 AND FinalStrokeMm >= 4.8 AND FinalStrokeMm <= 5.2 THEN
                        v_setQualified := TRUE;
                        v_state := 42;
                    ELSIF SetDone AND NOT SetBusy AND NOT SettingActive THEN
                        v_rejectLatched := TRUE;
                        v_state := 42;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 141;
                    END_IF;
                42:
                    IF SetReady AND NOT SetBusy AND NOT SetDone AND NOT SettingActive THEN
                        v_state := 50;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 142;
                    END_IF;
                50:
                    IF ForceKN <= 1.0 THEN
                        v_unloaded := TRUE;
                        v_state := 60;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                60:
                    IF PunchHome AND NOT PunchContact AND AxisStopped AND PunchStrokeMm <= 0.05 AND ForceKN <= 1.0 THEN
                        v_returned := TRUE;
                        v_state := 70;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                70:
                    IF HolderUp AND NOT HolderDown AND v_rejectLatched THEN
                        v_state := 80;
                    ELSIF HolderUp AND NOT HolderDown AND v_setQualified AND NOT v_rejectLatched THEN
                        v_state := 200;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                80:
                    IF NestOpen AND v_rejectLatched THEN
                        v_state := 91;
                    ELSIF NestOpen AND v_setQualified AND NOT v_rejectLatched AND v_headQualified THEN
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
                    IF HeadBusy THEN
                        v_headStarted := TRUE;
                        v_state := 201;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 300;
                    END_IF;
                201:
                    IF HeadDone AND NOT HeadBusy AND HeadHeightMm >= -0.1 AND HeadHeightMm <= 0.2 THEN
                        v_headQualified := TRUE;
                        v_state := 202;
                    ELSIF HeadDone AND NOT HeadBusy THEN
                        v_rejectLatched := TRUE;
                        v_state := 202;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 301;
                    END_IF;
                202:
                    IF HeadReady AND NOT HeadBusy AND NOT HeadDone THEN
                        v_state := 203;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 302;
                    END_IF;
                203:
                    IF HeadReady AND NOT HeadBusy AND NOT HeadDone AND HeadProbeHome THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 303;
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
    NestCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203));
    NestOpenCmd := (v_state = 80) AND HolderUp AND NOT HolderDown AND PunchHome AND NOT PunchContact AND AxisStopped AND PunchStrokeMm <= 0.05 AND ForceKN <= 1.0 AND FeedReady AND NOT FeedBusy AND NOT FeedDone AND FeederClear AND SetReady AND NOT SetBusy AND NOT SetDone AND NOT SettingActive AND HeadReady AND NOT HeadBusy AND NOT HeadDone AND HeadProbeHome;
    FeedExecute := (v_state = 20) AND NestClosed AND WorkpiecePresent AND StackPrepared AND DieLocked AND ToolingQualified AND HolderUp AND PunchHome AND NOT PunchContact AND AxisStopped AND PunchStrokeMm <= 0.05 AND ForceKN <= 1.0 AND SetReady AND NOT SetBusy AND NOT SetDone AND NOT SettingActive AND NOT RivetPresent;
    FeedAck := (v_state = 22);
    HolderDownCmd := ((v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60));
    HolderUpCmd := (v_state = 70) AND PunchHome AND NOT PunchContact AND AxisStopped AND PunchStrokeMm <= 0.05 AND ForceKN <= 1.0 AND SetReady AND NOT SetBusy AND NOT SetDone AND NOT SettingActive;
    ApproachCmd := (v_state = 30) AND NestClosed AND WorkpiecePresent AND StackPrepared AND DieLocked AND ToolingQualified AND HolderDown AND RivetPresent AND RivetMatched AND FeedReady AND NOT FeedBusy AND NOT FeedDone AND FeederClear AND SetReady AND NOT SetBusy AND NOT SetDone AND NOT SettingActive;
    SetExecute := (v_state = 40) AND NestClosed AND WorkpiecePresent AND StackPrepared AND DieLocked AND ToolingQualified AND HolderDown AND RivetPresent AND RivetMatched AND PunchContact AND NOT PunchHome AND AxisStopped AND ForceKN >= 1.0 AND ForceKN <= 3.0 AND FeedReady AND NOT FeedBusy AND NOT FeedDone AND FeederClear;
    SetAck := (v_state = 42) AND NOT SettingActive;
    UnloadCmd := (v_state = 50) AND HolderDown AND SetReady AND NOT SetBusy AND NOT SetDone AND NOT SettingActive;
    PunchReturnCmd := (v_state = 60) AND HolderDown AND ForceKN <= 1.0 AND FeedReady AND NOT FeedBusy AND NOT FeedDone AND FeederClear AND SetReady AND NOT SetBusy AND NOT SetDone AND NOT SettingActive;
    FeedAbort := (v_state = 999);
    SetAbort := (v_state = 999);
    AxisAbort := (v_state = 999);
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := v_rejectLatched OR ((v_state = 999) AND v_feedStarted);
    FeedRequest := 6;
    SetRequest := 8;
    HeadExecute := (v_state = 200) AND NestClosed AND NOT NestOpen AND WorkpiecePresent AND StackPrepared AND DieLocked AND ToolingQualified AND PunchHome AND NOT PunchContact AND AxisStopped AND PunchStrokeMm <= 0.05 AND ForceKN <= 1.0 AND HolderUp AND NOT HolderDown AND FeedReady AND NOT FeedBusy AND NOT FeedDone AND FeederClear AND SetReady AND NOT SetBusy AND NOT SetDone AND NOT SettingActive AND HeadReferenceValid AND HeadMethodQualified AND HeadDatumStable AND HeadProbeHome;
    HeadAck := (v_state = 202);
    HeadAbort := (v_state = 999);
    HeadRequest := 9;
END_FUNCTION_BLOCK