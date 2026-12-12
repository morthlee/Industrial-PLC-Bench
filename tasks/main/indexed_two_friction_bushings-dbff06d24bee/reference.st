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
    MaterialQualified : BOOL;
    ToolingQualified : BOOL;
    FixtureQualified : BOOL;
    BacksideClear : BOOL;
    PartLocated : BOOL;
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    HolderCoolingOK : BOOL;
    LubeSafe : BOOL;
    LubeReady : BOOL;
    LubeBusy : BOOL;
    LubeDone : BOOL;
    LubeAlarm : BOOL;
    LubeHome : BOOL;
    FilmCoverageOK : BOOL;
    SpinReady : BOOL;
    SpinTurning : BOOL;
    SpinStopped : BOOL;
    SpinAlarm : BOOL;
    HeadHome : BOOL;
    AxisStopped : BOOL;
    FormReady : BOOL;
    FormBusy : BOOL;
    FormDone : BOOL;
    FormAlarm : BOOL;
    RecordComplete : BOOL;
    PhaseOrderOK : BOOL;
    HeatContactRecorded : BOOL;
    PenetrationRecorded : BOOL;
    FormingRecorded : BOOL;
    WithdrawalRecorded : BOOL;
    FullStroke : BOOL;
    HandlingTempOK : BOOL;
    WallMm : REAL;
    DoseMg : REAL;
    SpeedRpm : REAL;
    LiveThrustN : REAL;
    LiveTorqueNm : REAL;
    PeakThrustN : REAL;
    PeakTorqueNm : REAL;
    ShoulderGapMm : REAL;
    PartTempC : REAL;
    LubeRecipe : DINT;
    FormRecipe : DINT;
    EndDwellMs : DINT;
    IndexReady : BOOL;
    IndexBusy : BOOL;
    IndexDone : BOOL;
    IndexAlarm : BOOL;
    IndexLocked : BOOL;
    IndexAtA : BOOL;
    IndexAtB : BOOL;
    IndexPathQualified : BOOL;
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
    LubeExecute : BOOL;
    LubeAck : BOOL;
    LubeAbort : BOOL;
    SpinRunCmd : BOOL;
    SpinStopCmd : BOOL;
    FormExecute : BOOL;
    FormPermit : BOOL;
    FormAck : BOOL;
    FormAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    LubeRequest : DINT;
    FormRequest : DINT;
    IndexExecute : BOOL;
    IndexAck : BOOL;
    IndexAbort : BOOL;
    IndexTarget : DINT;
    HoleRequest : DINT;
END_VAR
VAR
    fb_edge : User_RiseEdge;
    v_startEdge : BOOL;
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_retained : BOOL;
    v_lubeStarted : BOOL;
    v_lubricated : BOOL;
    v_lubeCleared : BOOL;
    v_formStarted : BOOL;
    v_recordSeen : BOOL;
    v_processQualified : BOOL;
    v_toolReturned : BOOL;
    v_spinCleared : BOOL;
    v_cooled : BOOL;
    v_rejectLatched : BOOL;
    v_secondHole : BOOL;
    v_firstHoleQualified : BOOL;
    v_secondHoleQualified : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
END_VAR

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND AirOK AND HolderCoolingOK AND SpinReady AND NOT LubeAlarm AND NOT SpinAlarm AND NOT FormAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND HeadHome AND AxisStopped AND SpinStopped AND NOT SpinTurning AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND LubeHome AND FormReady AND NOT FormBusy AND NOT FormDone AND PartTempC <= 60.0 AND HandlingTempOK AND NOT IndexAlarm AND IndexPathQualified AND IndexReady AND NOT IndexBusy AND NOT IndexDone AND IndexLocked AND IndexAtA AND NOT IndexAtB) AND (WallMm = WallMm AND WallMm <= 3.4028234663852886e38 AND WallMm >= -3.4028234663852886e38) AND (DoseMg = DoseMg AND DoseMg <= 3.4028234663852886e38 AND DoseMg >= -3.4028234663852886e38) AND (SpeedRpm = SpeedRpm AND SpeedRpm <= 3.4028234663852886e38 AND SpeedRpm >= -3.4028234663852886e38) AND (LiveThrustN = LiveThrustN AND LiveThrustN <= 3.4028234663852886e38 AND LiveThrustN >= -3.4028234663852886e38) AND (LiveTorqueNm = LiveTorqueNm AND LiveTorqueNm <= 3.4028234663852886e38 AND LiveTorqueNm >= -3.4028234663852886e38) AND (PeakThrustN = PeakThrustN AND PeakThrustN <= 3.4028234663852886e38 AND PeakThrustN >= -3.4028234663852886e38) AND (PeakTorqueNm = PeakTorqueNm AND PeakTorqueNm <= 3.4028234663852886e38 AND PeakTorqueNm >= -3.4028234663852886e38) AND (ShoulderGapMm = ShoulderGapMm AND ShoulderGapMm <= 3.4028234663852886e38 AND ShoulderGapMm >= -3.4028234663852886e38) AND (PartTempC = PartTempC AND PartTempC <= 3.4028234663852886e38 AND PartTempC >= -3.4028234663852886e38);
        IF ResetCmd AND v_resetGuard THEN
            v_retained := FALSE;
            v_lubeStarted := FALSE;
            v_lubricated := FALSE;
            v_lubeCleared := FALSE;
            v_formStarted := FALSE;
            v_recordSeen := FALSE;
            v_processQualified := FALSE;
            v_toolReturned := FALSE;
            v_spinCleared := FALSE;
            v_cooled := FALSE;
            v_rejectLatched := FALSE;
            v_secondHole := FALSE;
            v_firstHoleQualified := FALSE;
            v_secondHoleQualified := FALSE;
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
        ELSIF NOT (WallMm = WallMm AND WallMm <= 3.4028234663852886e38 AND WallMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (DoseMg = DoseMg AND DoseMg <= 3.4028234663852886e38 AND DoseMg >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (SpeedRpm = SpeedRpm AND SpeedRpm <= 3.4028234663852886e38 AND SpeedRpm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT (LiveThrustN = LiveThrustN AND LiveThrustN <= 3.4028234663852886e38 AND LiveThrustN >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 903;
        ELSIF NOT (LiveTorqueNm = LiveTorqueNm AND LiveTorqueNm <= 3.4028234663852886e38 AND LiveTorqueNm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 904;
        ELSIF NOT (PeakThrustN = PeakThrustN AND PeakThrustN <= 3.4028234663852886e38 AND PeakThrustN >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 905;
        ELSIF NOT (PeakTorqueNm = PeakTorqueNm AND PeakTorqueNm <= 3.4028234663852886e38 AND PeakTorqueNm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 906;
        ELSIF NOT (ShoulderGapMm = ShoulderGapMm AND ShoulderGapMm <= 3.4028234663852886e38 AND ShoulderGapMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 907;
        ELSIF NOT (PartTempC = PartTempC AND PartTempC <= 3.4028234663852886e38 AND PartTempC >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 908;
        ELSIF (NOT (AirOK AND HolderCoolingOK AND SpinReady)) OR LubeAlarm OR SpinAlarm OR FormAlarm THEN
            v_state := 999;
            v_error := 5;
        ELSIF (ClampOpen AND ClampClosed) OR (SpinTurning AND SpinStopped) THEN
            v_state := 999;
            v_error := 6;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70)) AND (NOT WorkpiecePresent OR NOT PartLocated OR NOT (MaterialQualified AND ToolingQualified AND FixtureQualified AND BacksideClear AND WallMm >= 1.9 AND WallMm <= 2.1)) THEN
            v_state := 999;
            v_error := 7;
        ELSIF ((v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT ClampClosed THEN
            v_state := 999;
            v_error := 8;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 30) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91)) AND NOT (HeadHome AND AxisStopped) THEN
            v_state := 999;
            v_error := 9;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 60) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91)) AND (NOT SpinStopped OR SpinTurning OR SpeedRpm > 5.0) THEN
            v_state := 999;
            v_error := 10;
        ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND NOT (SpinTurning AND NOT SpinStopped AND SpeedRpm >= 3000.0 AND SpeedRpm <= 3400.0) THEN
            v_state := 999;
            v_error := 11;
        ELSIF ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91)) AND (NOT (LubeReady AND NOT LubeBusy AND NOT LubeDone) OR NOT LubeHome) THEN
            v_state := 999;
            v_error := 12;
        ELSIF ((v_state = 20) OR (v_state = 21)) AND NOT LubeSafe THEN
            v_state := 999;
            v_error := 13;
        ELSIF LubeBusy AND LubeDone THEN
            v_state := 999;
            v_error := 14;
        ELSIF LubeBusy AND ((v_state <> 20) AND (v_state <> 21) AND (v_state <> 22)) THEN
            v_state := 999;
            v_error := 15;
        ELSIF LubeDone AND ((v_state <> 21) AND (v_state <> 22)) THEN
            v_state := 999;
            v_error := 16;
        ELSIF (v_state = 21) AND NOT LubeBusy AND NOT LubeDone THEN
            v_state := 999;
            v_error := 17;
        ELSIF FormBusy AND FormDone THEN
            v_state := 999;
            v_error := 18;
        ELSIF FormBusy AND ((v_state <> 35) AND (v_state <> 40) AND (v_state <> 45)) THEN
            v_state := 999;
            v_error := 19;
        ELSIF FormDone AND ((v_state <> 40) AND (v_state <> 45)) THEN
            v_state := 999;
            v_error := 20;
        ELSIF (v_state = 40) AND NOT FormBusy AND NOT FormDone THEN
            v_state := 999;
            v_error := 21;
        ELSIF ((v_state = 40) OR (v_state = 45)) AND FormDone AND NOT (RecordComplete AND FormRecipe = 33) THEN
            v_state := 999;
            v_error := 22;
        ELSIF ((v_state <> 35) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 999)) AND NOT (FormReady AND NOT FormBusy AND NOT FormDone) THEN
            v_state := 999;
            v_error := 23;
        ELSIF ((v_state = 70) OR (v_state = 90) OR (v_state = 91)) AND (PartTempC > 60.0 OR NOT HandlingTempOK) THEN
            v_state := 999;
            v_error := 24;
        ELSIF (WallMm < 0.0 OR WallMm > 10.0 OR DoseMg < 0.0 OR DoseMg > 50.0 OR SpeedRpm < 0.0 OR SpeedRpm > 4000.0) THEN
            v_state := 999;
            v_error := 25;
        ELSIF (LiveThrustN < 0.0 OR LiveThrustN > 2500.0 OR LiveTorqueNm < 0.0 OR LiveTorqueNm > 25.0 OR PeakThrustN < 0.0 OR PeakThrustN > 2500.0 OR PeakTorqueNm < 0.0 OR PeakTorqueNm > 25.0) THEN
            v_state := 999;
            v_error := 26;
        ELSIF (ShoulderGapMm < 0.0 OR ShoulderGapMm > 5.0 OR EndDwellMs < 0 OR EndDwellMs > 10000 OR PartTempC < 0.0 OR PartTempC > 900.0) THEN
            v_state := 999;
            v_error := 27;
        ELSIF IndexAlarm THEN
            v_state := 999;
            v_error := 800;
        ELSIF IndexAtA AND IndexAtB THEN
            v_state := 999;
            v_error := 801;
        ELSIF IndexBusy AND IndexDone THEN
            v_state := 999;
            v_error := 802;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 300)) AND (NOT (IndexReady AND NOT IndexBusy AND NOT IndexDone AND IndexLocked) OR (v_secondHole AND NOT IndexAtB) OR (NOT v_secondHole AND NOT IndexAtA)) THEN
            v_state := 999;
            v_error := 803;
        ELSIF ((v_state = 300) OR (v_state = 301) OR (v_state = 302) OR (v_state = 303)) AND (NOT (ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND PartLocated AND MaterialQualified AND ToolingQualified AND FixtureQualified AND BacksideClear) OR NOT (HeadHome AND AxisStopped AND SpinStopped AND NOT SpinTurning AND SpeedRpm <= 5.0 AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND LubeHome AND FormReady AND NOT FormBusy AND NOT FormDone AND PartTempC <= 60.0 AND HandlingTempOK) OR NOT (TRUE) OR NOT IndexPathQualified) THEN
            v_state := 999;
            v_error := 804;
        ELSIF IndexBusy AND ((v_state <> 301) AND (v_state <> 302) AND (v_state <> 303)) THEN
            v_state := 999;
            v_error := 805;
        ELSIF IndexDone AND ((v_state <> 302) AND (v_state <> 303)) THEN
            v_state := 999;
            v_error := 806;
        ELSIF (v_state = 302) AND NOT IndexBusy AND NOT IndexDone THEN
            v_state := 999;
            v_error := 807;
        ELSIF (v_state = 302) AND IndexDone AND (NOT IndexLocked OR NOT ((v_secondHole AND IndexAtA AND NOT IndexAtB) OR (NOT v_secondHole AND IndexAtB AND NOT IndexAtA))) THEN
            v_state := 999;
            v_error := 808;
        ELSIF ((v_state = 0) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91)) AND (NOT (IndexReady AND NOT IndexBusy AND NOT IndexDone AND IndexLocked) OR NOT IndexAtA OR IndexAtB) THEN
            v_state := 999;
            v_error := 809;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND PartLocated AND MaterialQualified AND ToolingQualified AND FixtureQualified AND BacksideClear AND WallMm >= 1.9 AND WallMm <= 2.1 AND AirOK AND HolderCoolingOK AND SpinReady AND ClampOpen AND NOT ClampClosed AND HeadHome AND AxisStopped AND SpinStopped AND NOT SpinTurning AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND LubeHome AND LubeSafe AND FormReady AND NOT FormBusy AND NOT FormDone AND PartTempC <= 60.0 AND HandlingTempOK AND IndexReady AND NOT IndexBusy AND NOT IndexDone AND IndexLocked AND IndexAtA AND NOT IndexAtB AND IndexPathQualified THEN
                        v_state := 10;
                        v_retained := FALSE;
                        v_lubeStarted := FALSE;
                        v_lubricated := FALSE;
                        v_lubeCleared := FALSE;
                        v_formStarted := FALSE;
                        v_recordSeen := FALSE;
                        v_processQualified := FALSE;
                        v_toolReturned := FALSE;
                        v_spinCleared := FALSE;
                        v_cooled := FALSE;
                        v_rejectLatched := FALSE;
                        v_secondHole := FALSE;
                        v_firstHoleQualified := FALSE;
                        v_secondHoleQualified := FALSE;
                    END_IF;
                10:
                    IF ClampClosed AND NOT ClampOpen AND PartLocated AND WorkpiecePresent THEN
                        v_state := 20;
                        v_retained := TRUE;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF LubeBusy THEN
                        v_state := 21;
                        v_lubeStarted := TRUE;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                21:
                    IF LubeDone AND NOT LubeBusy AND FilmCoverageOK AND LubeRecipe = 34 AND DoseMg >= 8.0 AND DoseMg <= 12.0 THEN
                        v_state := 22;
                        v_lubricated := TRUE;
                    ELSIF LubeDone AND NOT LubeBusy THEN
                        v_state := 999;
                        v_error := 621;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 121;
                    END_IF;
                22:
                    IF LubeReady AND NOT LubeBusy AND NOT LubeDone THEN
                        v_state := 25;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 122;
                    END_IF;
                25:
                    IF LubeHome THEN
                        v_state := 30;
                        v_lubeCleared := TRUE;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 125;
                    END_IF;
                30:
                    IF SpinTurning AND NOT SpinStopped AND SpeedRpm >= 3000.0 AND SpeedRpm <= 3400.0 THEN
                        v_state := 35;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                35:
                    IF FormBusy THEN
                        v_state := 40;
                        v_formStarted := TRUE;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 135;
                    END_IF;
                40:
                    IF FormDone AND NOT FormBusy AND PhaseOrderOK AND HeatContactRecorded AND PenetrationRecorded AND FormingRecorded AND WithdrawalRecorded AND FullStroke AND PeakThrustN >= 800.0 AND PeakThrustN <= 1800.0 AND PeakTorqueNm <= 15.0 AND ShoulderGapMm >= 1.0 AND ShoulderGapMm <= 1.4 AND EndDwellMs <= 100 THEN
                        v_state := 45;
                        v_recordSeen := TRUE;
                        v_processQualified := TRUE;
                    ELSIF FormDone AND NOT FormBusy THEN
                        v_state := 45;
                        v_recordSeen := TRUE;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                45:
                    IF FormReady AND NOT FormBusy AND NOT FormDone THEN
                        v_state := 50;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 145;
                    END_IF;
                50:
                    IF HeadHome AND AxisStopped THEN
                        v_state := 55;
                        v_toolReturned := TRUE;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                55:
                    IF SpinStopped AND NOT SpinTurning AND SpeedRpm <= 5.0 THEN
                        v_state := 60;
                        v_spinCleared := TRUE;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 155;
                    END_IF;
                60:
                    IF v_elapsedMs >= 500 AND PartTempC <= 60.0 AND HandlingTempOK THEN
                        v_state := 300;
                        v_cooled := TRUE;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                70:
                    IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
                        v_state := 91;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_processQualified AND NOT v_rejectLatched AND v_firstHoleQualified AND v_secondHoleQualified THEN
                        v_state := 90;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_state := 0;
                    END_IF;
                91:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_state := 0;
                    END_IF;
                300:
                    IF NOT v_secondHole AND v_rejectLatched AND v_retained AND v_lubeStarted AND v_lubricated AND v_lubeCleared AND v_formStarted AND v_recordSeen AND v_toolReturned AND v_spinCleared AND v_cooled THEN
                        v_state := 70;
                    ELSIF NOT v_secondHole AND v_processQualified AND NOT v_rejectLatched AND v_retained AND v_lubeStarted AND v_lubricated AND v_lubeCleared AND v_formStarted AND v_recordSeen AND v_toolReturned AND v_spinCleared AND v_cooled THEN
                        v_state := 301;
                        v_firstHoleQualified := TRUE;
                    ELSIF v_secondHole AND v_processQualified AND NOT v_rejectLatched AND v_retained AND v_lubeStarted AND v_lubricated AND v_lubeCleared AND v_formStarted AND v_recordSeen AND v_toolReturned AND v_spinCleared AND v_cooled THEN
                        v_state := 301;
                        v_secondHoleQualified := TRUE;
                    ELSIF v_secondHole AND v_rejectLatched AND v_retained AND v_lubeStarted AND v_lubricated AND v_lubeCleared AND v_formStarted AND v_recordSeen AND v_toolReturned AND v_spinCleared AND v_cooled THEN
                        v_state := 301;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 400;
                    END_IF;
                301:
                    IF IndexBusy THEN
                        v_state := 302;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 401;
                    END_IF;
                302:
                    IF IndexDone AND NOT IndexBusy AND IndexLocked AND ((v_secondHole AND IndexAtA AND NOT IndexAtB) OR (NOT v_secondHole AND IndexAtB AND NOT IndexAtA)) THEN
                        v_state := 303;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 402;
                    END_IF;
                303:
                    IF IndexReady AND NOT IndexBusy AND NOT IndexDone AND IndexLocked AND v_secondHole AND IndexAtA AND NOT IndexAtB THEN
                        v_state := 70;
                    ELSIF IndexReady AND NOT IndexBusy AND NOT IndexDone AND IndexLocked AND NOT v_secondHole AND IndexAtB AND NOT IndexAtA THEN
                        v_state := 20;
                        v_secondHole := TRUE;
                        v_retained := TRUE;
                        v_lubeStarted := FALSE;
                        v_lubricated := FALSE;
                        v_lubeCleared := FALSE;
                        v_formStarted := FALSE;
                        v_recordSeen := FALSE;
                        v_processQualified := FALSE;
                        v_toolReturned := FALSE;
                        v_spinCleared := FALSE;
                        v_cooled := FALSE;
                        v_rejectLatched := FALSE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 403;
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) OR ((v_state = 300) OR (v_state = 301) OR (v_state = 302) OR (v_state = 303));
    ClampOpenCmd := (v_state = 70) AND HeadHome AND AxisStopped AND SpinStopped AND NOT SpinTurning AND SpeedRpm <= 5.0 AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND LubeHome AND FormReady AND NOT FormBusy AND NOT FormDone AND PartTempC <= 60.0 AND HandlingTempOK AND IndexReady AND NOT IndexBusy AND NOT IndexDone AND IndexLocked AND IndexAtA AND NOT IndexAtB;
    LubeExecute := (v_state = 20) AND ClampClosed AND NOT ClampOpen AND PartLocated AND WorkpiecePresent AND HeadHome AND AxisStopped AND SpinStopped AND NOT SpinTurning AND LubeSafe AND FormReady AND NOT FormBusy AND NOT FormDone;
    LubeAck := (v_state = 22);
    LubeAbort := (v_state = 999);
    LubeRequest := 34;
    SpinRunCmd := ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND ClampClosed AND NOT ClampOpen AND PartLocated AND WorkpiecePresent AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND LubeHome AND HolderCoolingOK;
    SpinStopCmd := ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999)) OR ((v_state = 300) OR (v_state = 301) OR (v_state = 302) OR (v_state = 303));
    FormExecute := (v_state = 35) AND ClampClosed AND NOT ClampOpen AND PartLocated AND WorkpiecePresent AND MaterialQualified AND ToolingQualified AND FixtureQualified AND BacksideClear AND WallMm >= 1.9 AND WallMm <= 2.1 AND SpinTurning AND NOT SpinStopped AND SpeedRpm >= 3000.0 AND SpeedRpm <= 3400.0 AND HeadHome AND AxisStopped AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND LubeHome;
    FormPermit := ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND ClampClosed AND NOT ClampOpen AND PartLocated AND WorkpiecePresent AND MaterialQualified AND ToolingQualified AND FixtureQualified AND BacksideClear AND WallMm >= 1.9 AND WallMm <= 2.1 AND SpinTurning AND NOT SpinStopped AND SpeedRpm >= 3000.0 AND SpeedRpm <= 3400.0 AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND LubeHome AND HolderCoolingOK;
    FormAck := (v_state = 45);
    FormAbort := (v_state = 999);
    FormRequest := 33;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := (v_rejectLatched OR ((v_state = 999) AND v_formStarted)) OR ((v_state = 999) AND v_firstHoleQualified);
    IndexExecute := (v_state = 301) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND PartLocated AND MaterialQualified AND ToolingQualified AND FixtureQualified AND BacksideClear AND HeadHome AND AxisStopped AND SpinStopped AND NOT SpinTurning AND SpeedRpm <= 5.0 AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND LubeHome AND FormReady AND NOT FormBusy AND NOT FormDone AND PartTempC <= 60.0 AND HandlingTempOK AND TRUE AND IndexPathQualified;
    IndexAck := (v_state = 303);
    IndexAbort := (v_state = 999);
    IF v_secondHole THEN
        IndexTarget := 1;
    ELSE
        IndexTarget := 2;
    END_IF;
    IF v_secondHole THEN
        HoleRequest := 2;
    ELSE
        HoleRequest := 1;
    END_IF;
END_FUNCTION_BLOCK