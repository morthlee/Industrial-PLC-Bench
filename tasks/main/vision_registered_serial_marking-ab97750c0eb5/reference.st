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
    VisionReady : BOOL;
    VisionBusy : BOOL;
    VisionDone : BOOL;
    VisionAlarm : BOOL;
    VisionQualifiedSetup : BOOL;
    LightingQualified : BOOL;
    VisionRecordComplete : BOOL;
    PoseFound : BOOL;
    UniquePart : BOOL;
    AlignReady : BOOL;
    AlignBusy : BOOL;
    AlignDone : BOOL;
    AlignAlarm : BOOL;
    AlignmentAccepted : BOOL;
    AppliedPoseValid : BOOL;
    VisionJobSerial : DINT;
    VisionRecipe : DINT;
    PoseToken : DINT;
    AlignJobSerial : DINT;
    AlignResultToken : DINT;
    AlignResultRecipe : DINT;
    AppliedSerial : DINT;
    AppliedToken : DINT;
    OffsetXmm : REAL;
    OffsetYmm : REAL;
    AngleDeg : REAL;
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
    VisionExecute : BOOL;
    VisionAck : BOOL;
    VisionAbort : BOOL;
    AlignExecute : BOOL;
    AlignAck : BOOL;
    AlignAbort : BOOL;
    VisionRequestRecipe : DINT;
    AlignRequestRecipe : DINT;
    RequestedPoseToken : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_startEdge : BOOL;
    v_resetGuard : BOOL;
    v_oldState : DINT;
    v_retained : BOOL := FALSE;
    v_markStarted : BOOL := FALSE;
    v_markSeen : BOOL := FALSE;
    v_markGood : BOOL := FALSE;
    v_markCleared : BOOL := FALSE;
    v_readStarted : BOOL := FALSE;
    v_readSeen : BOOL := FALSE;
    v_readGood : BOOL := FALSE;
    v_readCleared : BOOL := FALSE;
    v_qualified : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_releaseVerified : BOOL := FALSE;
    v_heldSerial : DINT := 0;
    v_visionStarted : BOOL := FALSE;
    v_visionSeen : BOOL := FALSE;
    v_poseQualified : BOOL := FALSE;
    v_visionCleared : BOOL := FALSE;
    v_alignStarted : BOOL := FALSE;
    v_alignSeen : BOOL := FALSE;
    v_alignGood : BOOL := FALSE;
    v_alignCleared : BOOL := FALSE;
    v_preMarkReject : BOOL := FALSE;
    v_heldPoseToken : DINT := 0;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND NOT MarkerAlarm AND NOT ReaderAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND ReaderReady AND NOT ReaderBusy AND NOT ReaderDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome AND VisionReady AND NOT VisionBusy AND NOT VisionDone AND AlignReady AND NOT AlignBusy AND NOT AlignDone AND NOT VisionAlarm AND NOT AlignAlarm) AND (CodeGrade = CodeGrade AND CodeGrade <= 3.4028234663852886e38 AND CodeGrade >= -3.4028234663852886e38) AND (OffsetXmm = OffsetXmm AND OffsetXmm <= 3.4028234663852886e38 AND OffsetXmm >= -3.4028234663852886e38) AND (OffsetYmm = OffsetYmm AND OffsetYmm <= 3.4028234663852886e38 AND OffsetYmm >= -3.4028234663852886e38) AND (AngleDeg = AngleDeg AND AngleDeg <= 3.4028234663852886e38 AND AngleDeg >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_retained := FALSE;
        v_markStarted := FALSE;
        v_markSeen := FALSE;
        v_markGood := FALSE;
        v_markCleared := FALSE;
        v_readStarted := FALSE;
        v_readSeen := FALSE;
        v_readGood := FALSE;
        v_readCleared := FALSE;
        v_qualified := FALSE;
        v_rejectLatched := FALSE;
        v_releaseVerified := FALSE;
        v_heldSerial := 0;
        v_visionStarted := FALSE;
        v_visionSeen := FALSE;
        v_poseQualified := FALSE;
        v_visionCleared := FALSE;
        v_alignStarted := FALSE;
        v_alignSeen := FALSE;
        v_alignGood := FALSE;
        v_alignCleared := FALSE;
        v_preMarkReject := FALSE;
        v_heldPoseToken := 0;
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
    ELSIF NOT (CodeGrade = CodeGrade AND CodeGrade <= 3.4028234663852886e38 AND CodeGrade >= -3.4028234663852886e38) THEN
        v_state := 999;
        v_error := 900;
    ELSIF NOT (OffsetXmm = OffsetXmm AND OffsetXmm <= 3.4028234663852886e38 AND OffsetXmm >= -3.4028234663852886e38) THEN
        v_state := 999;
        v_error := 901;
    ELSIF NOT (OffsetYmm = OffsetYmm AND OffsetYmm <= 3.4028234663852886e38 AND OffsetYmm >= -3.4028234663852886e38) THEN
        v_state := 999;
        v_error := 902;
    ELSIF NOT (AngleDeg = AngleDeg AND AngleDeg <= 3.4028234663852886e38 AND AngleDeg >= -3.4028234663852886e38) THEN
        v_state := 999;
        v_error := 903;
    ELSIF MarkerAlarm OR ReaderAlarm THEN
        v_state := 999;
        v_error := 5;
    ELSIF (ClampOpen AND ClampClosed) OR (MarkerBusy AND MarkerDone) OR (ReaderBusy AND ReaderDone) THEN
        v_state := 999;
        v_error := 6;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70) OR (v_state = 75)) AND (NOT WorkpiecePresent OR NOT (PartLocated AND FixtureQualified AND DrawingQualified AND MaterialQualified AND GuardLocked AND ReaderMethodQualified AND ReaderCalibrationValid)) THEN
        v_state := 999;
        v_error := 7;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
        v_state := 999;
        v_error := 8;
    ELSIF MarkerBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30)) THEN
        v_state := 999;
        v_error := 9;
    ELSIF MarkerDone AND ((v_state <> 25) AND (v_state <> 30)) THEN
        v_state := 999;
        v_error := 10;
    ELSIF (v_state = 25) AND NOT MarkerBusy AND NOT MarkerDone THEN
        v_state := 999;
        v_error := 11;
    ELSIF MarkerDone AND (NOT MarkRecordComplete OR MarkResultRecipe <> 59 OR MarkResultSerial <> v_heldSerial) THEN
        v_state := 999;
        v_error := 12;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30)) AND NOT ExtractionOK THEN
        v_state := 999;
        v_error := 13;
    ELSIF ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 999)) AND (NOT BeamOff OR NOT ShutterClosed) THEN
        v_state := 999;
        v_error := 14;
    ELSIF ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 999)) AND NOT MarkerHeadHome THEN
        v_state := 999;
        v_error := 15;
    ELSIF ReaderBusy AND ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 50)) THEN
        v_state := 999;
        v_error := 16;
    ELSIF ReaderDone AND ((v_state <> 45) AND (v_state <> 50)) THEN
        v_state := 999;
        v_error := 17;
    ELSIF (v_state = 45) AND NOT ReaderBusy AND NOT ReaderDone THEN
        v_state := 999;
        v_error := 18;
    ELSIF ReaderDone AND (NOT ReadRecordComplete OR NOT GradeValid OR ReadResultRecipe <> 60 OR ReaderJobSerial <> v_heldSerial) THEN
        v_state := 999;
        v_error := 19;
    ELSIF ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 55) AND (v_state <> 999)) AND NOT ReaderHeadHome THEN
        v_state := 999;
        v_error := 20;
    ELSIF (CodeGrade < 0.0) OR (CodeGrade > 4.0) THEN
        v_state := 999;
        v_error := 21;
    ELSIF VisionAlarm OR AlignAlarm THEN
        v_state := 999;
        v_error := 700;
    ELSIF (VisionBusy AND VisionDone) OR (AlignBusy AND AlignDone) THEN
        v_state := 999;
        v_error := 701;
    ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 215) OR (v_state = 220) OR (v_state = 225) OR (v_state = 230) OR (v_state = 235)) AND (NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) OR NOT (PartLocated AND FixtureQualified AND DrawingQualified AND MaterialQualified AND GuardLocked AND VisionQualifiedSetup AND LightingQualified) OR NOT (MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND ReaderReady AND NOT ReaderBusy AND NOT ReaderDone) OR NOT (BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome)) THEN
        v_state := 999;
        v_error := 702;
    ELSIF VisionBusy AND ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210)) THEN
        v_state := 999;
        v_error := 703;
    ELSIF VisionDone AND ((v_state <> 205) AND (v_state <> 210)) THEN
        v_state := 999;
        v_error := 704;
    ELSIF (v_state = 205) AND NOT VisionBusy AND NOT VisionDone THEN
        v_state := 999;
        v_error := 705;
    ELSIF VisionDone AND (NOT VisionRecordComplete OR VisionRecipe <> 61 OR VisionJobSerial <> v_heldSerial OR PoseToken <= 0) THEN
        v_state := 999;
        v_error := 706;
    ELSIF AlignBusy AND ((v_state <> 220) AND (v_state <> 225) AND (v_state <> 230)) THEN
        v_state := 999;
        v_error := 707;
    ELSIF AlignDone AND ((v_state <> 225) AND (v_state <> 230)) THEN
        v_state := 999;
        v_error := 708;
    ELSIF (v_state = 225) AND NOT AlignBusy AND NOT AlignDone THEN
        v_state := 999;
        v_error := 709;
    ELSIF AlignDone AND (AlignResultRecipe <> 62 OR AlignJobSerial <> v_heldSerial OR AlignResultToken <> v_heldPoseToken) THEN
        v_state := 999;
        v_error := 710;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35)) AND NOT (AppliedPoseValid AND AppliedSerial = v_heldSerial AND AppliedToken = v_heldPoseToken) THEN
        v_state := 999;
        v_error := 711;
    ELSIF (OffsetXmm < -100.0) OR (OffsetXmm > 100.0) OR (OffsetYmm < -100.0) OR (OffsetYmm > 100.0) OR (AngleDeg < -180.0) OR (AngleDeg > 180.0) THEN
        v_state := 999;
        v_error := 712;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND PartLocated AND FixtureQualified AND DrawingQualified AND MaterialQualified AND GuardLocked AND ReaderMethodQualified AND ReaderCalibrationValid AND SerialReserved AND BlankSurfaceVerified AND JobSerial > 0 AND ClampOpen AND NOT ClampClosed AND MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND ReaderReady AND NOT ReaderBusy AND NOT ReaderDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome AND VisionReady AND NOT VisionBusy AND NOT VisionDone AND AlignReady AND NOT AlignBusy AND NOT AlignDone AND VisionQualifiedSetup AND LightingQualified THEN
                    v_state := 10;
                    v_retained := FALSE;
                    v_markStarted := FALSE;
                    v_markSeen := FALSE;
                    v_markGood := FALSE;
                    v_markCleared := FALSE;
                    v_readStarted := FALSE;
                    v_readSeen := FALSE;
                    v_readGood := FALSE;
                    v_readCleared := FALSE;
                    v_qualified := FALSE;
                    v_rejectLatched := FALSE;
                    v_releaseVerified := FALSE;
                    v_heldSerial := JobSerial;
                    v_visionStarted := FALSE;
                    v_visionSeen := FALSE;
                    v_poseQualified := FALSE;
                    v_visionCleared := FALSE;
                    v_alignStarted := FALSE;
                    v_alignSeen := FALSE;
                    v_alignGood := FALSE;
                    v_alignCleared := FALSE;
                    v_preMarkReject := FALSE;
                    v_heldPoseToken := 0;
                END_IF;
            10:
                IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                    v_state := 200;
                    v_retained := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 110;
                END_IF;
            20:
                IF MarkerBusy THEN
                    v_state := 25;
                    v_markStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            25:
                IF MarkerDone AND NOT MarkerBusy AND MarkAccepted THEN
                    v_state := 30;
                    v_markSeen := TRUE;
                    v_markGood := TRUE;
                ELSIF MarkerDone AND NOT MarkerBusy THEN
                    v_state := 30;
                    v_markSeen := TRUE;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 125;
                END_IF;
            30:
                IF MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND BeamOff AND ShutterClosed THEN
                    v_state := 35;
                    v_markCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            35:
                IF MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome AND v_rejectLatched THEN
                    v_state := 70;
                ELSIF MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome AND v_markGood AND NOT v_rejectLatched THEN
                    v_state := 40;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 135;
                END_IF;
            40:
                IF ReaderBusy THEN
                    v_state := 45;
                    v_readStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            45:
                IF ReaderDone AND NOT ReaderBusy AND CodeReadable AND ReadSerial = v_heldSerial AND CodeGrade >= 2.0 THEN
                    v_state := 50;
                    v_readSeen := TRUE;
                    v_readGood := TRUE;
                    v_qualified := TRUE;
                ELSIF ReaderDone AND NOT ReaderBusy THEN
                    v_state := 50;
                    v_readSeen := TRUE;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 145;
                END_IF;
            50:
                IF ReaderReady AND NOT ReaderBusy AND NOT ReaderDone THEN
                    v_state := 55;
                    v_readCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            55:
                IF ReaderReady AND NOT ReaderBusy AND NOT ReaderDone AND ReaderHeadHome THEN
                    v_state := 70;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 155;
                END_IF;
            70:
                IF MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND ReaderReady AND NOT ReaderBusy AND NOT ReaderDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome THEN
                    v_state := 75;
                    v_releaseVerified := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 170;
                END_IF;
            75:
                IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
                    v_state := 91;
                    v_retained := FALSE;
                ELSIF ClampOpen AND NOT ClampClosed AND v_qualified AND NOT v_rejectLatched THEN
                    v_state := 90;
                    v_retained := FALSE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 175;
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
                IF VisionBusy THEN
                    v_state := 205;
                    v_visionStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 300;
                END_IF;
            205:
                IF VisionDone AND NOT VisionBusy AND PoseFound AND UniquePart AND OffsetXmm >= -2.0 AND OffsetXmm <= 2.0 AND OffsetYmm >= -2.0 AND OffsetYmm <= 2.0 AND AngleDeg >= -5.0 AND AngleDeg <= 5.0 THEN
                    v_state := 210;
                    v_visionSeen := TRUE;
                    v_poseQualified := TRUE;
                    v_heldPoseToken := PoseToken;
                ELSIF VisionDone AND NOT VisionBusy THEN
                    v_state := 210;
                    v_visionSeen := TRUE;
                    v_preMarkReject := TRUE;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 305;
                END_IF;
            210:
                IF VisionReady AND NOT VisionBusy AND NOT VisionDone THEN
                    v_state := 215;
                    v_visionCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 310;
                END_IF;
            215:
                IF VisionReady AND NOT VisionBusy AND NOT VisionDone AND AlignReady AND NOT AlignBusy AND NOT AlignDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome AND v_preMarkReject THEN
                    v_state := 70;
                ELSIF VisionReady AND NOT VisionBusy AND NOT VisionDone AND AlignReady AND NOT AlignBusy AND NOT AlignDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome AND v_poseQualified AND NOT v_preMarkReject THEN
                    v_state := 220;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 315;
                END_IF;
            220:
                IF AlignBusy THEN
                    v_state := 225;
                    v_alignStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 320;
                END_IF;
            225:
                IF AlignDone AND NOT AlignBusy AND AlignmentAccepted THEN
                    v_state := 230;
                    v_alignSeen := TRUE;
                    v_alignGood := TRUE;
                ELSIF AlignDone AND NOT AlignBusy THEN
                    v_state := 230;
                    v_alignSeen := TRUE;
                    v_preMarkReject := TRUE;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 325;
                END_IF;
            230:
                IF AlignReady AND NOT AlignBusy AND NOT AlignDone THEN
                    v_state := 235;
                    v_alignCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 330;
                END_IF;
            235:
                IF AlignReady AND NOT AlignBusy AND NOT AlignDone AND VisionReady AND NOT VisionBusy AND NOT VisionDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome AND v_preMarkReject THEN
                    v_state := 70;
                ELSIF AlignReady AND NOT AlignBusy AND NOT AlignDone AND VisionReady AND NOT VisionBusy AND NOT VisionDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome AND v_alignGood AND NOT v_preMarkReject AND AppliedPoseValid AND AppliedSerial = v_heldSerial AND AppliedToken = v_heldPoseToken THEN
                    v_state := 20;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 335;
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
ClampCloseCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70) OR ((v_state = 999) AND v_retained AND NOT ClampOpen)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 215) OR (v_state = 220) OR (v_state = 225) OR (v_state = 230) OR (v_state = 235)));
ClampOpenCmd := (v_state = 75) AND MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND ReaderReady AND NOT ReaderBusy AND NOT ReaderDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome AND HandlingPermission AND VisionReady AND NOT VisionBusy AND NOT VisionDone AND AlignReady AND NOT AlignBusy AND NOT AlignDone;
MarkExecute := (v_state = 20) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND PartLocated AND FixtureQualified AND DrawingQualified AND MaterialQualified AND GuardLocked AND ReaderMethodQualified AND ReaderCalibrationValid AND MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND ReaderReady AND NOT ReaderBusy AND NOT ReaderDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome AND ExtractionOK AND v_heldSerial > 0 AND v_poseQualified AND v_visionCleared AND v_alignGood AND v_alignCleared AND AppliedPoseValid AND AppliedSerial = v_heldSerial AND AppliedToken = v_heldPoseToken;
MarkAck := (v_state = 30) AND BeamOff AND ShutterClosed;
MarkAbort := (v_state = 999);
LaserInhibit := ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30));
CloseShutterCmd := ((v_state <> 20) AND (v_state <> 25));
ReadExecute := (v_state = 40) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND PartLocated AND FixtureQualified AND DrawingQualified AND MaterialQualified AND GuardLocked AND ReaderMethodQualified AND ReaderCalibrationValid AND MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND ReaderReady AND NOT ReaderBusy AND NOT ReaderDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome AND v_markGood AND v_markCleared;
ReadAck := (v_state = 50);
ReadAbort := (v_state = 999);
RequestedSerial := v_heldSerial;
MarkRecipe := 59;
ReadRecipe := 60;
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
Quarantine := v_rejectLatched OR ((v_state = 999) AND v_markStarted);
UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND ReaderReady AND NOT ReaderBusy AND NOT ReaderDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome AND ClampOpen AND NOT ClampClosed AND HandlingPermission AND VisionReady AND NOT VisionBusy AND NOT VisionDone AND AlignReady AND NOT AlignBusy AND NOT AlignDone;
VisionExecute := (v_state = 200) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND PartLocated AND FixtureQualified AND DrawingQualified AND MaterialQualified AND GuardLocked AND VisionQualifiedSetup AND LightingQualified AND MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND ReaderReady AND NOT ReaderBusy AND NOT ReaderDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome AND VisionReady AND NOT VisionBusy AND NOT VisionDone AND AlignReady AND NOT AlignBusy AND NOT AlignDone;
VisionAck := (v_state = 210);
VisionAbort := (v_state = 999);
VisionRequestRecipe := 61;
AlignExecute := (v_state = 220) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND PartLocated AND FixtureQualified AND DrawingQualified AND MaterialQualified AND GuardLocked AND VisionQualifiedSetup AND LightingQualified AND MarkerReady AND NOT MarkerBusy AND NOT MarkerDone AND ReaderReady AND NOT ReaderBusy AND NOT ReaderDone AND BeamOff AND ShutterClosed AND MarkerHeadHome AND ReaderHeadHome AND VisionReady AND NOT VisionBusy AND NOT VisionDone AND AlignReady AND NOT AlignBusy AND NOT AlignDone AND v_poseQualified AND v_visionCleared AND v_heldPoseToken > 0;
AlignAck := (v_state = 230);
AlignAbort := (v_state = 999);
AlignRequestRecipe := 62;
RequestedPoseToken := v_heldPoseToken;

END_FUNCTION_BLOCK