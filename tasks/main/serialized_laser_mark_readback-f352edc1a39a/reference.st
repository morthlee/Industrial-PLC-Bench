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
    PartLocated : BOOL;
    FixtureQualified : BOOL;
    DrawingQualified : BOOL;
    MaterialQualified : BOOL;
    BlankSurfaceVerified : BOOL;
    SerialReserved : BOOL;
    GuardLocked : BOOL;
    ExtractionOK : BOOL;
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    MarkerReady : BOOL;
    MarkerBusy : BOOL;
    MarkerDone : BOOL;
    MarkerAlarm : BOOL;
    MarkerHeadHome : BOOL;
    BeamOff : BOOL;
    ShutterClosed : BOOL;
    MarkRecordComplete : BOOL;
    MarkAccepted : BOOL;
    ReaderReady : BOOL;
    ReaderBusy : BOOL;
    ReaderDone : BOOL;
    ReaderAlarm : BOOL;
    ReaderHeadHome : BOOL;
    ReaderMethodQualified : BOOL;
    ReaderCalibrationValid : BOOL;
    ReadRecordComplete : BOOL;
    CodeReadable : BOOL;
    GradeValid : BOOL;
    HandlingPermission : BOOL;
    JobSerial : DINT;
    MarkResultSerial : DINT;
    MarkResultRecipe : DINT;
    ReaderJobSerial : DINT;
    ReadSerial : DINT;
    ReadResultRecipe : DINT;
    CodeGrade : REAL;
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
    MarkExecute : BOOL;
    MarkAck : BOOL;
    MarkAbort : BOOL;
    LaserInhibit : BOOL;
    CloseShutterCmd : BOOL;
    ReadExecute : BOOL;
    ReadAck : BOOL;
    ReadAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    UnloadPermit : BOOL;
    RequestedSerial : DINT;
    MarkRecipe : DINT;
    ReadRecipe : DINT;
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
    v_Retained : BOOL := FALSE;
    v_MarkStarted : BOOL := FALSE;
    v_MarkSeen : BOOL := FALSE;
    v_MarkGood : BOOL := FALSE;
    v_MarkCleared : BOOL := FALSE;
    v_ReadStarted : BOOL := FALSE;
    v_ReadSeen : BOOL := FALSE;
    v_ReadGood : BOOL := FALSE;
    v_ReadCleared : BOOL := FALSE;
    v_Qualified : BOOL := FALSE;
    v_RejectLatched : BOOL := FALSE;
    v_ReleaseVerified : BOOL := FALSE;
    v_HeldSerial : DINT := 0;
    fb_edge : User_RisingEdge;
END_VAR

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND NOT MarkerAlarm AND NOT ReaderAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND ReaderReady AND NOT ReaderBusy AND NOT ReaderDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome) AND (CodeGrade = CodeGrade AND CodeGrade <= 3.4028234663852886e38 AND CodeGrade >= -3.4028234663852886e38);
        IF ResetCmd AND v_resetGuard THEN
            v_Retained := FALSE;
            v_MarkStarted := FALSE;
            v_MarkSeen := FALSE;
            v_MarkGood := FALSE;
            v_MarkCleared := FALSE;
            v_ReadStarted := FALSE;
            v_ReadSeen := FALSE;
            v_ReadGood := FALSE;
            v_ReadCleared := FALSE;
            v_Qualified := FALSE;
            v_RejectLatched := FALSE;
            v_ReleaseVerified := FALSE;
            v_HeldSerial := 0;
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
        ELSIF (CycleMs <= 0 OR CycleMs > 100) THEN
            v_error := 4;
            v_state := 999;
        ELSIF NOT (CodeGrade = CodeGrade AND CodeGrade <= 3.4028234663852886e38 AND CodeGrade >= -3.4028234663852886e38) THEN
            v_error := 900;
            v_state := 999;
        ELSIF MarkerAlarm OR ReaderAlarm THEN
            v_error := 5;
            v_state := 999;
        ELSIF (ClampOpen AND ClampClosed) OR (MarkerBusy AND MarkerDone) OR (ReaderBusy AND ReaderDone) THEN
            v_error := 6;
            v_state := 999;
        ELSIF ((v_state = 10 OR v_state = 20 OR v_state = 25 OR v_state = 30 OR v_state = 35 OR v_state = 40 OR v_state = 45 OR v_state = 50 OR v_state = 55 OR v_state = 70 OR v_state = 75) AND (NOT WorkpiecePresent OR NOT (PartLocated AND FixtureQualified AND DrawingQualified AND MaterialQualified AND GuardLocked AND ReaderMethodQualified AND ReaderCalibrationValid))) THEN
            v_error := 7;
            v_state := 999;
        ELSIF ((v_state = 20 OR v_state = 25 OR v_state = 30 OR v_state = 35 OR v_state = 40 OR v_state = 45 OR v_state = 50 OR v_state = 55 OR v_state = 70) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen)) THEN
            v_error := 8;
            v_state := 999;
        ELSIF MarkerBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30)) THEN
            v_error := 9;
            v_state := 999;
        ELSIF MarkerDone AND ((v_state <> 25) AND (v_state <> 30)) THEN
            v_error := 10;
            v_state := 999;
        ELSIF (v_state = 25) AND (NOT MarkerBusy) AND (NOT MarkerDone) THEN
            v_error := 11;
            v_state := 999;
        ELSIF MarkerDone AND (NOT MarkRecordComplete OR MarkResultRecipe <> 59 OR MarkResultSerial <> v_HeldSerial) THEN
            v_error := 12;
            v_state := 999;
        ELSIF ((v_state = 20 OR v_state = 25 OR v_state = 30) AND NOT ExtractionOK) THEN
            v_error := 13;
            v_state := 999;
        ELSIF ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 999)) AND (NOT BeamOff OR NOT ShutterClosed) THEN
            v_error := 14;
            v_state := 999;
        ELSIF ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 999)) AND NOT MarkerHeadHome THEN
            v_error := 15;
            v_state := 999;
        ELSIF ReaderBusy AND ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 50)) THEN
            v_error := 16;
            v_state := 999;
        ELSIF ReaderDone AND ((v_state <> 45) AND (v_state <> 50)) THEN
            v_error := 17;
            v_state := 999;
        ELSIF (v_state = 45) AND (NOT ReaderBusy) AND (NOT ReaderDone) THEN
            v_error := 18;
            v_state := 999;
        ELSIF ReaderDone AND (NOT ReadRecordComplete OR NOT GradeValid OR ReadResultRecipe <> 60 OR ReaderJobSerial <> v_HeldSerial) THEN
            v_error := 19;
            v_state := 999;
        ELSIF ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 55) AND (v_state <> 999)) AND NOT ReaderHeadHome THEN
            v_error := 20;
            v_state := 999;
        ELSIF (CodeGrade < 0.0 OR CodeGrade > 4.0) THEN
            v_error := 21;
            v_state := 999;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND PartLocated AND FixtureQualified AND DrawingQualified AND MaterialQualified AND GuardLocked AND ReaderMethodQualified AND ReaderCalibrationValid AND SerialReserved AND BlankSurfaceVerified AND JobSerial > 0 AND ClampOpen AND NOT ClampClosed AND MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND ReaderReady AND NOT ReaderBusy AND NOT ReaderDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome THEN
                        v_Retained := FALSE;
                        v_MarkStarted := FALSE;
                        v_MarkSeen := FALSE;
                        v_MarkGood := FALSE;
                        v_MarkCleared := FALSE;
                        v_ReadStarted := FALSE;
                        v_ReadSeen := FALSE;
                        v_ReadGood := FALSE;
                        v_ReadCleared := FALSE;
                        v_Qualified := FALSE;
                        v_RejectLatched := FALSE;
                        v_ReleaseVerified := FALSE;
                        v_HeldSerial := JobSerial;
                        v_state := 10;
                    END_IF;
                10:
                    IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                        v_Retained := TRUE;
                        v_state := 20;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 110;
                        v_state := 999;
                    END_IF;
                20:
                    IF MarkerBusy THEN
                        v_MarkStarted := TRUE;
                        v_state := 25;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 120;
                        v_state := 999;
                    END_IF;
                25:
                    IF MarkerDone AND NOT MarkerBusy AND MarkAccepted THEN
                        v_MarkSeen := TRUE;
                        v_MarkGood := TRUE;
                        v_state := 30;
                    ELSIF MarkerDone AND NOT MarkerBusy THEN
                        v_MarkSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_state := 30;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 125;
                        v_state := 999;
                    END_IF;
                30:
                    IF MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND BeamOff AND ShutterClosed THEN
                        v_MarkCleared := TRUE;
                        v_state := 35;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 130;
                        v_state := 999;
                    END_IF;
                35:
                    IF MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome AND v_RejectLatched THEN
                        v_state := 70;
                    ELSIF MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome AND v_MarkGood AND NOT v_RejectLatched THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 135;
                        v_state := 999;
                    END_IF;
                40:
                    IF ReaderBusy THEN
                        v_ReadStarted := TRUE;
                        v_state := 45;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 140;
                        v_state := 999;
                    END_IF;
                45:
                    IF ReaderDone AND NOT ReaderBusy AND CodeReadable AND ReadSerial = v_HeldSerial AND CodeGrade >= 2.0 THEN
                        v_ReadSeen := TRUE;
                        v_ReadGood := TRUE;
                        v_Qualified := TRUE;
                        v_state := 50;
                    ELSIF ReaderDone AND NOT ReaderBusy THEN
                        v_ReadSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_state := 50;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 145;
                        v_state := 999;
                    END_IF;
                50:
                    IF ReaderReady AND NOT ReaderBusy AND NOT ReaderDone THEN
                        v_ReadCleared := TRUE;
                        v_state := 55;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 150;
                        v_state := 999;
                    END_IF;
                55:
                    IF ReaderReady AND NOT ReaderBusy AND NOT ReaderDone AND ReaderHeadHome THEN
                        v_state := 70;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 155;
                        v_state := 999;
                    END_IF;
                70:
                    IF MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND ReaderReady AND NOT ReaderBusy AND NOT ReaderDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome THEN
                        v_ReleaseVerified := TRUE;
                        v_state := 75;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 170;
                        v_state := 999;
                    END_IF;
                75:
                    IF ClampOpen AND NOT ClampClosed AND v_RejectLatched THEN
                        v_Retained := FALSE;
                        v_state := 91;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_Qualified AND NOT v_RejectLatched THEN
                        v_Retained := FALSE;
                        v_state := 90;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 175;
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
    ClampCloseCmd := ((v_state = 10 OR v_state = 20 OR v_state = 25 OR v_state = 30 OR v_state = 35 OR v_state = 40 OR v_state = 45 OR v_state = 50 OR v_state = 55 OR v_state = 70) OR ((v_state = 999) AND v_Retained AND NOT ClampOpen));
    ClampOpenCmd := (v_state = 75) AND MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND ReaderReady AND NOT ReaderBusy AND NOT ReaderDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome AND HandlingPermission;
    MarkExecute := (v_state = 20) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND PartLocated AND FixtureQualified AND DrawingQualified AND MaterialQualified AND GuardLocked AND ReaderMethodQualified AND ReaderCalibrationValid AND MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND ReaderReady AND NOT ReaderBusy AND NOT ReaderDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome AND ExtractionOK AND v_HeldSerial > 0;
    MarkAck := (v_state = 30) AND BeamOff AND ShutterClosed;
    MarkAbort := (v_state = 999);
    LaserInhibit := ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30));
    CloseShutterCmd := ((v_state <> 20) AND (v_state <> 25));
    ReadExecute := (v_state = 40) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND PartLocated AND FixtureQualified AND DrawingQualified AND MaterialQualified AND GuardLocked AND ReaderMethodQualified AND ReaderCalibrationValid AND MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND ReaderReady AND NOT ReaderBusy AND NOT ReaderDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome AND v_MarkGood AND v_MarkCleared;
    ReadAck := (v_state = 50);
    ReadAbort := (v_state = 999);
    RequestedSerial := v_HeldSerial;
    MarkRecipe := 59;
    ReadRecipe := 60;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := v_RejectLatched OR ((v_state = 999) AND v_MarkStarted);
    UnloadPermit := ((v_state = 90 OR v_state = 91)) AND MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND ReaderReady AND NOT ReaderBusy AND NOT ReaderDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome AND ClampOpen AND NOT ClampClosed AND HandlingPermission;

END_FUNCTION_BLOCK