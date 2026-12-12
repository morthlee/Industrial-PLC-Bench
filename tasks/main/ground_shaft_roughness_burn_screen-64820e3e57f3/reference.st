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
        ClampOpen : BOOL;
        ClampClosed : BOOL;
        BlankQualified : BOOL;
        WheelQualified : BOOL;
        DressingQualified : BOOL;
        FixtureQualified : BOOL;
        GaugeMethodQualified : BOOL;
        CalibrationValid : BOOL;
        GuardLocked : BOOL;
        DriveReady : BOOL;
        DriveAlarm : BOOL;
        InfeedLimitOK : BOOL;
        CoolantFlow : BOOL;
        WheelAtSpeed : BOOL;
        WheelStopped : BOOL;
        WorkAtSpeed : BOOL;
        WorkStopped : BOOL;
        WheelClear : BOOL;
        WheelAtStart : BOOL;
        AxisStopped : BOOL;
        GaugeHome : BOOL;
        GaugeContact : BOOL;
        GaugeValid : BOOL;
        UnitReady : BOOL;
        UnitBusy : BOOL;
        UnitDone : BOOL;
        UnitAlarm : BOOL;
        RecordComplete : BOOL;
        FullRevolutionCovered : BOOL;
        HandlingPermission : BOOL;
        DiameterMm : REAL;
        WheelRPM : REAL;
        WorkRPM : REAL;
        PostMinDiameterMm : REAL;
        PostMaxDiameterMm : REAL;
        ReadingAgeMs : DINT;
        ResultRecipe : DINT;
        RecordWindowMs : DINT;
        InspectReady : BOOL;
        InspectBusy : BOOL;
        InspectDone : BOOL;
        InspectAlarm : BOOL;
        InspectHeadHome : BOOL;
        InspectMethodQualified : BOOL;
        InspectCalibrationValid : BOOL;
        PositionDatumQualified : BOOL;
        InspectAccessQualified : BOOL;
        SurfaceCleanDryVerified : BOOL;
        InspectRecordComplete : BOOL;
        RoughnessCoverageComplete : BOOL;
        FilterSetupVerified : BOOL;
        BurnCoverageComplete : BOOL;
        BurnAccepted : BOOL;
        FerromagneticVerified : BOOL;
        BurnMethodQualified : BOOL;
        BurnCalibrationValid : BOOL;
        ReferenceCouponValid : BOOL;
        MagneticEnvironmentValid : BOOL;
        ExcitationOff : BOOL;
        InspectRecipe : DINT;
        InspectFeature : DINT;
        RaUm : REAL;
        RzUm : REAL;
        EvaluationLengthMm : REAL;
        SurfaceTempC : REAL;
        BurnSignalMV : REAL;
        ExcitationCurrentA : REAL;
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
        CoolantCmd : BOOL;
        WheelRunCmd : BOOL;
        WorkRunCmd : BOOL;
        SpindleStopCmd : BOOL;
        GaugeCloseCmd : BOOL;
        GaugeOpenCmd : BOOL;
        ApproachCmd : BOOL;
        RoughFeedCmd : BOOL;
        FineFeedCmd : BOOL;
        SparkoutCmd : BOOL;
        RetractWheelCmd : BOOL;
        MotionAbort : BOOL;
        UnitExecute : BOOL;
        UnitAck : BOOL;
        UnitAbort : BOOL;
        QualityOK : BOOL;
        QualityNOK : BOOL;
        Quarantine : BOOL;
        UnloadPermit : BOOL;
        RequestedRecipe : DINT;
        InspectExecute : BOOL;
        InspectAck : BOOL;
        InspectAbort : BOOL;
        InspectRequestedRecipe : DINT;
        InspectRequestedFeature : DINT;
    END_VAR
    VAR
        v_state : DINT;
        v_elapsedMs : DINT;
        v_goodCount : DINT;
        v_rejectCount : DINT;
        v_error : DINT;
        v_startEdge : BOOL;
        v_resetGuard : BOOL;
        v_oldState : DINT;
        v_recovered : BOOL;
        v_faulted : BOOL;
        v_transitioned : BOOL;
        v_Retained : BOOL;
        v_CoolantSeen : BOOL;
        v_RotationSeen : BOOL;
        v_GaugeContactSeen : BOOL;
        v_BlankMeasured : BOOL;
        v_ApproachSeen : BOOL;
        v_RoughSeen : BOOL;
        v_FineSeen : BOOL;
        v_SparkCompleted : BOOL;
        v_WheelReturned : BOOL;
        v_PostStarted : BOOL;
        v_PostSeen : BOOL;
        v_PostGood : BOOL;
        v_PostCleared : BOOL;
        v_GaugeReturned : BOOL;
        v_StoppedVerified : BOOL;
        v_RejectLatched : BOOL;
        v_SurfaceStarted : BOOL;
        v_SurfaceSeen : BOOL;
        v_SurfaceGood : BOOL;
        v_SurfaceCleared : BOOL;
        v_SurfaceReturned : BOOL;
        v_BurnStarted : BOOL;
        v_BurnSeen : BOOL;
        v_BurnGood : BOOL;
        v_BurnCleared : BOOL;
        v_BurnReturned : BOOL;
        fb_edge : User_RiseEdge;
    END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_recovered := FALSE;
    v_faulted := FALSE;
    v_transitioned := FALSE;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND DriveReady AND NOT DriveAlarm AND NOT UnitAlarm AND InfeedLimitOK AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND WheelClear AND NOT WheelAtStart AND AxisStopped AND GaugeHome AND NOT GaugeContact AND WheelStopped AND NOT WheelAtSpeed AND WheelRPM <= 1.0 AND WorkStopped AND NOT WorkAtSpeed AND WorkRPM <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND NOT CoolantFlow AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND ExcitationOff AND ExcitationCurrentA <= 0.05 AND NOT InspectAlarm) AND (DiameterMm = DiameterMm AND DiameterMm <= 3.4028234663852886e38 AND DiameterMm >= -3.4028234663852886e38) AND (WheelRPM = WheelRPM AND WheelRPM <= 3.4028234663852886e38 AND WheelRPM >= -3.4028234663852886e38) AND (WorkRPM = WorkRPM AND WorkRPM <= 3.4028234663852886e38 AND WorkRPM >= -3.4028234663852886e38) AND (PostMinDiameterMm = PostMinDiameterMm AND PostMinDiameterMm <= 3.4028234663852886e38 AND PostMinDiameterMm >= -3.4028234663852886e38) AND (PostMaxDiameterMm = PostMaxDiameterMm AND PostMaxDiameterMm <= 3.4028234663852886e38 AND PostMaxDiameterMm >= -3.4028234663852886e38) AND (RaUm = RaUm AND RaUm <= 3.4028234663852886e38 AND RaUm >= -3.4028234663852886e38) AND (RzUm = RzUm AND RzUm <= 3.4028234663852886e38 AND RzUm >= -3.4028234663852886e38) AND (EvaluationLengthMm = EvaluationLengthMm AND EvaluationLengthMm <= 3.4028234663852886e38 AND EvaluationLengthMm >= -3.4028234663852886e38) AND (SurfaceTempC = SurfaceTempC AND SurfaceTempC <= 3.4028234663852886e38 AND SurfaceTempC >= -3.4028234663852886e38) AND (BurnSignalMV = BurnSignalMV AND BurnSignalMV <= 3.4028234663852886e38 AND BurnSignalMV >= -3.4028234663852886e38) AND (ExcitationCurrentA = ExcitationCurrentA AND ExcitationCurrentA <= 3.4028234663852886e38 AND ExcitationCurrentA >= -3.4028234663852886e38);
        IF ResetCmd AND v_resetGuard THEN
            v_Retained := FALSE;
            v_CoolantSeen := FALSE;
            v_RotationSeen := FALSE;
            v_GaugeContactSeen := FALSE;
            v_BlankMeasured := FALSE;
            v_ApproachSeen := FALSE;
            v_RoughSeen := FALSE;
            v_FineSeen := FALSE;
            v_SparkCompleted := FALSE;
            v_WheelReturned := FALSE;
            v_PostStarted := FALSE;
            v_PostSeen := FALSE;
            v_PostGood := FALSE;
            v_PostCleared := FALSE;
            v_GaugeReturned := FALSE;
            v_StoppedVerified := FALSE;
            v_RejectLatched := FALSE;
            v_SurfaceStarted := FALSE;
            v_SurfaceSeen := FALSE;
            v_SurfaceGood := FALSE;
            v_SurfaceCleared := FALSE;
            v_SurfaceReturned := FALSE;
            v_BurnStarted := FALSE;
            v_BurnSeen := FALSE;
            v_BurnGood := FALSE;
            v_BurnCleared := FALSE;
            v_BurnReturned := FALSE;
            v_state := 0;
            v_error := 0;
            v_recovered := TRUE;
            v_transitioned := TRUE;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_state := 999;
            v_error := 1;
            v_faulted := TRUE;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_state := 999;
            v_error := 2;
            v_faulted := TRUE;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_state := 999;
            v_error := 3;
            v_faulted := TRUE;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_state := 999;
            v_error := 4;
            v_faulted := TRUE;
        ELSIF NOT (DiameterMm = DiameterMm AND DiameterMm <= 3.4028234663852886e38 AND DiameterMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
            v_faulted := TRUE;
        ELSIF NOT (WheelRPM = WheelRPM AND WheelRPM <= 3.4028234663852886e38 AND WheelRPM >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
            v_faulted := TRUE;
        ELSIF NOT (WorkRPM = WorkRPM AND WorkRPM <= 3.4028234663852886e38 AND WorkRPM >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
            v_faulted := TRUE;
        ELSIF NOT (PostMinDiameterMm = PostMinDiameterMm AND PostMinDiameterMm <= 3.4028234663852886e38 AND PostMinDiameterMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 903;
            v_faulted := TRUE;
        ELSIF NOT (PostMaxDiameterMm = PostMaxDiameterMm AND PostMaxDiameterMm <= 3.4028234663852886e38 AND PostMaxDiameterMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 904;
            v_faulted := TRUE;
        ELSIF NOT (RaUm = RaUm AND RaUm <= 3.4028234663852886e38 AND RaUm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 905;
            v_faulted := TRUE;
        ELSIF NOT (RzUm = RzUm AND RzUm <= 3.4028234663852886e38 AND RzUm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 906;
            v_faulted := TRUE;
        ELSIF NOT (EvaluationLengthMm = EvaluationLengthMm AND EvaluationLengthMm <= 3.4028234663852886e38 AND EvaluationLengthMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 907;
            v_faulted := TRUE;
        ELSIF NOT (SurfaceTempC = SurfaceTempC AND SurfaceTempC <= 3.4028234663852886e38 AND SurfaceTempC >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 908;
            v_faulted := TRUE;
        ELSIF NOT (BurnSignalMV = BurnSignalMV AND BurnSignalMV <= 3.4028234663852886e38 AND BurnSignalMV >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 909;
            v_faulted := TRUE;
        ELSIF NOT (ExcitationCurrentA = ExcitationCurrentA AND ExcitationCurrentA <= 3.4028234663852886e38 AND ExcitationCurrentA >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 910;
            v_faulted := TRUE;
        ELSIF (NOT DriveReady) OR DriveAlarm OR UnitAlarm OR (NOT InfeedLimitOK) THEN
            v_state := 999;
            v_error := 5;
            v_faulted := TRUE;
        ELSIF (ClampOpen AND ClampClosed) OR (GaugeHome AND GaugeContact) OR (WheelAtSpeed AND WheelStopped) OR (WorkAtSpeed AND WorkStopped) OR (WheelClear AND WheelAtStart) OR (UnitBusy AND UnitDone) THEN
            v_state := 999;
            v_error := 6;
            v_faulted := TRUE;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND ((NOT WorkpiecePresent) OR (NOT (BlankQualified AND WheelQualified AND DressingQualified AND FixtureQualified AND GaugeMethodQualified AND CalibrationValid AND GuardLocked))) THEN
            v_state := 999;
            v_error := 7;
            v_faulted := TRUE;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 65) OR (v_state = 70)) AND (NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen)) THEN
            v_state := 999;
            v_error := 8;
            v_faulted := TRUE;
        ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 65)) AND (NOT CoolantFlow) THEN
            v_state := 999;
            v_error := 9;
            v_faulted := TRUE;
        ELSIF ((v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 65)) AND (NOT (WheelAtSpeed AND NOT WheelStopped AND WheelRPM >= 2800.0 AND WheelRPM <= 3200.0 AND WorkAtSpeed AND NOT WorkStopped AND WorkRPM >= 80.0 AND WorkRPM <= 120.0)) THEN
            v_state := 999;
            v_error := 10;
            v_faulted := TRUE;
        ELSIF ((v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62)) AND (NOT (GaugeContact AND NOT GaugeHome AND GaugeValid AND ReadingAgeMs >= 0 AND ReadingAgeMs <= 100)) THEN
            v_state := 999;
            v_error := 11;
            v_faulted := TRUE;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND (NOT (WheelClear AND NOT WheelAtStart AND AxisStopped)) THEN
            v_state := 999;
            v_error := 12;
            v_faulted := TRUE;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 70) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND (NOT (GaugeHome AND NOT GaugeContact)) THEN
            v_state := 999;
            v_error := 13;
            v_faulted := TRUE;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND (NOT (WheelStopped AND NOT WheelAtSpeed AND WheelRPM <= 1.0 AND WorkStopped AND NOT WorkAtSpeed AND WorkRPM <= 1.0)) THEN
            v_state := 999;
            v_error := 14;
            v_faulted := TRUE;
        ELSIF (UnitBusy AND ((v_state <> 60) AND (v_state <> 61) AND (v_state <> 62))) OR (UnitDone AND ((v_state <> 61) AND (v_state <> 62))) THEN
            v_state := 999;
            v_error := 15;
            v_faulted := TRUE;
        ELSIF (v_state = 61) AND (NOT UnitBusy) AND (NOT UnitDone) THEN
            v_state := 999;
            v_error := 16;
            v_faulted := TRUE;
        ELSIF UnitDone AND ((NOT RecordComplete) OR (NOT FullRevolutionCovered) OR (ResultRecipe <> 74) OR (RecordWindowMs < 750)) THEN
            v_state := 999;
            v_error := 17;
            v_faulted := TRUE;
        ELSIF ((v_state <> 60) AND (v_state <> 61) AND (v_state <> 62) AND (v_state <> 999)) AND (NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone)) THEN
            v_state := 999;
            v_error := 18;
            v_faulted := TRUE;
        ELSIF (DiameterMm < 24.8) OR (DiameterMm > 25.3) OR (WheelRPM < 0.0) OR (WheelRPM > 3300.0) OR (WorkRPM < 0.0) OR (WorkRPM > 130.0) OR (PostMinDiameterMm < 24.8) OR (PostMaxDiameterMm > 25.3) OR (PostMinDiameterMm > PostMaxDiameterMm) OR (ReadingAgeMs < 0) OR (ReadingAgeMs > 10000) OR (RecordWindowMs < 0) OR (RecordWindowMs > 5000) THEN
            v_state := 999;
            v_error := 19;
            v_faulted := TRUE;
        ELSIF InspectAlarm THEN
            v_state := 999;
            v_error := 700;
            v_faulted := TRUE;
        ELSIF InspectBusy AND InspectDone THEN
            v_state := 999;
            v_error := 701;
            v_faulted := TRUE;
        ELSIF InspectBusy AND ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 230) AND (v_state <> 235) AND (v_state <> 240)) THEN
            v_state := 999;
            v_error := 702;
            v_faulted := TRUE;
        ELSIF InspectDone AND ((v_state <> 205) AND (v_state <> 210) AND (v_state <> 235) AND (v_state <> 240)) THEN
            v_state := 999;
            v_error := 703;
            v_faulted := TRUE;
        ELSIF ((v_state = 205) OR (v_state = 235)) AND (NOT InspectBusy) AND (NOT InspectDone) THEN
            v_state := 999;
            v_error := 704;
            v_faulted := TRUE;
        ELSIF InspectDone AND ((NOT InspectRecordComplete) OR (InspectRecipe <> 76)) THEN
            v_state := 999;
            v_error := 705;
            v_faulted := TRUE;
        ELSIF InspectDone AND (((v_state = 205) OR (v_state = 210)) AND ((InspectFeature <> 1) OR (NOT RoughnessCoverageComplete) OR (NOT FilterSetupVerified) OR (EvaluationLengthMm < 4.0)) OR ((v_state = 235) OR (v_state = 240)) AND ((InspectFeature <> 2) OR (NOT BurnCoverageComplete))) THEN
            v_state := 999;
            v_error := 706;
            v_faulted := TRUE;
        ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) AND ((NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen)) OR (NOT (WheelClear AND NOT WheelAtStart AND AxisStopped AND GaugeHome AND NOT GaugeContact AND WheelStopped AND NOT WheelAtSpeed AND WheelRPM <= 1.0 AND WorkStopped AND NOT WorkAtSpeed AND WorkRPM <= 1.0 AND NOT CoolantFlow)) OR (NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone)) OR (NOT (BlankQualified AND WheelQualified AND DressingQualified AND FixtureQualified AND GaugeMethodQualified AND CalibrationValid AND GuardLocked)) OR (NOT (InspectMethodQualified AND InspectCalibrationValid AND PositionDatumQualified AND InspectAccessQualified)) OR (NOT (SurfaceCleanDryVerified AND SurfaceTempC >= 15.0 AND SurfaceTempC <= 30.0)) OR (NOT (FerromagneticVerified AND BurnMethodQualified AND BurnCalibrationValid AND ReferenceCouponValid AND MagneticEnvironmentValid))) THEN
            v_state := 999;
            v_error := 707;
            v_faulted := TRUE;
        ELSIF ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 220) AND (v_state <> 230) AND (v_state <> 235) AND (v_state <> 240) AND (v_state <> 250) AND (v_state <> 999)) AND (NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND ExcitationOff AND ExcitationCurrentA <= 0.05)) THEN
            v_state := 999;
            v_error := 708;
            v_faulted := TRUE;
        ELSIF (RaUm < 0.0) OR (RaUm > 20.0) OR (RzUm < 0.0) OR (RzUm > 100.0) OR (EvaluationLengthMm < 0.0) OR (EvaluationLengthMm > 20.0) OR (SurfaceTempC < 0.0) OR (SurfaceTempC > 80.0) OR (BurnSignalMV < 0.0) OR (BurnSignalMV > 200.0) OR (ExcitationCurrentA < 0.0) OR (ExcitationCurrentA > 1.0) THEN
            v_state := 999;
            v_error := 709;
            v_faulted := TRUE;
        ELSIF ((v_state <> 230) AND (v_state <> 235) AND (v_state <> 240) AND (v_state <> 999)) AND (NOT (ExcitationOff AND ExcitationCurrentA <= 0.05)) THEN
            v_state := 999;
            v_error := 710;
            v_faulted := TRUE;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND BlankQualified AND WheelQualified AND DressingQualified AND FixtureQualified AND GaugeMethodQualified AND CalibrationValid AND GuardLocked AND ClampOpen AND NOT ClampClosed AND WheelClear AND NOT WheelAtStart AND AxisStopped AND GaugeHome AND NOT GaugeContact AND WheelStopped AND NOT WheelAtSpeed AND WheelRPM <= 1.0 AND WorkStopped AND NOT WorkAtSpeed AND WorkRPM <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND NOT CoolantFlow AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND ExcitationOff AND ExcitationCurrentA <= 0.05 AND InspectMethodQualified AND InspectCalibrationValid AND PositionDatumQualified AND InspectAccessQualified AND FerromagneticVerified AND BurnMethodQualified AND BurnCalibrationValid AND ReferenceCouponValid AND MagneticEnvironmentValid THEN
                        v_state := 10;
                        v_Retained := FALSE;
                        v_CoolantSeen := FALSE;
                        v_RotationSeen := FALSE;
                        v_GaugeContactSeen := FALSE;
                        v_BlankMeasured := FALSE;
                        v_ApproachSeen := FALSE;
                        v_RoughSeen := FALSE;
                        v_FineSeen := FALSE;
                        v_SparkCompleted := FALSE;
                        v_WheelReturned := FALSE;
                        v_PostStarted := FALSE;
                        v_PostSeen := FALSE;
                        v_PostGood := FALSE;
                        v_PostCleared := FALSE;
                        v_GaugeReturned := FALSE;
                        v_StoppedVerified := FALSE;
                        v_RejectLatched := FALSE;
                        v_SurfaceStarted := FALSE;
                        v_SurfaceSeen := FALSE;
                        v_SurfaceGood := FALSE;
                        v_SurfaceCleared := FALSE;
                        v_SurfaceReturned := FALSE;
                        v_BurnStarted := FALSE;
                        v_BurnSeen := FALSE;
                        v_BurnGood := FALSE;
                        v_BurnCleared := FALSE;
                        v_BurnReturned := FALSE;
                        v_transitioned := TRUE;
                    END_IF;
                10:
                    IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                        v_state := 20;
                        v_Retained := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 110;
                        v_faulted := TRUE;
                    END_IF;
                20:
                    IF CoolantFlow THEN
                        v_state := 25;
                        v_CoolantSeen := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 120;
                        v_faulted := TRUE;
                    END_IF;
                25:
                    IF WheelAtSpeed AND NOT WheelStopped AND WheelRPM >= 2800.0 AND WheelRPM <= 3200.0 AND WorkAtSpeed AND NOT WorkStopped AND WorkRPM >= 80.0 AND WorkRPM <= 120.0 THEN
                        v_state := 30;
                        v_RotationSeen := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 125;
                        v_faulted := TRUE;
                    END_IF;
                30:
                    IF GaugeContact AND NOT GaugeHome AND GaugeValid AND ReadingAgeMs >= 0 AND ReadingAgeMs <= 100 THEN
                        v_state := 32;
                        v_GaugeContactSeen := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 130;
                        v_faulted := TRUE;
                    END_IF;
                32:
                    IF DiameterMm >= 25.08 AND DiameterMm <= 25.12 THEN
                        v_state := 35;
                        v_BlankMeasured := TRUE;
                        v_transitioned := TRUE;
                    ELSIF TRUE THEN
                        v_state := 999;
                        v_error := 82;
                        v_faulted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 132;
                        v_faulted := TRUE;
                    END_IF;
                35:
                    IF WheelAtStart AND NOT WheelClear AND AxisStopped THEN
                        v_state := 40;
                        v_ApproachSeen := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 135;
                        v_faulted := TRUE;
                    END_IF;
                40:
                    IF DiameterMm < 24.995 THEN
                        v_state := 55;
                        v_RejectLatched := TRUE;
                        v_transitioned := TRUE;
                    ELSIF DiameterMm <= 25.03 THEN
                        v_state := 45;
                        v_RoughSeen := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 140;
                        v_faulted := TRUE;
                    END_IF;
                45:
                    IF DiameterMm < 24.995 THEN
                        v_state := 55;
                        v_RejectLatched := TRUE;
                        v_transitioned := TRUE;
                    ELSIF DiameterMm <= 25.01 THEN
                        v_state := 50;
                        v_FineSeen := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 145;
                        v_faulted := TRUE;
                    END_IF;
                50:
                    IF DiameterMm < 24.995 THEN
                        v_state := 55;
                        v_RejectLatched := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 1000 THEN
                        v_state := 55;
                        v_SparkCompleted := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 150;
                        v_faulted := TRUE;
                    END_IF;
                55:
                    IF WheelClear AND NOT WheelAtStart AND AxisStopped AND v_RejectLatched THEN
                        v_state := 65;
                        v_WheelReturned := TRUE;
                        v_transitioned := TRUE;
                    ELSIF WheelClear AND NOT WheelAtStart AND AxisStopped AND NOT v_RejectLatched THEN
                        v_state := 60;
                        v_WheelReturned := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 155;
                        v_faulted := TRUE;
                    END_IF;
                60:
                    IF UnitBusy THEN
                        v_state := 61;
                        v_PostStarted := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 160;
                        v_faulted := TRUE;
                    END_IF;
                61:
                    IF UnitDone AND NOT UnitBusy AND PostMinDiameterMm >= 24.995 AND PostMaxDiameterMm <= 25.005 THEN
                        v_state := 62;
                        v_PostSeen := TRUE;
                        v_PostGood := TRUE;
                        v_transitioned := TRUE;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_state := 62;
                        v_PostSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 161;
                        v_faulted := TRUE;
                    END_IF;
                62:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_state := 65;
                        v_PostCleared := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 162;
                        v_faulted := TRUE;
                    END_IF;
                65:
                    IF GaugeHome AND NOT GaugeContact AND UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_state := 70;
                        v_GaugeReturned := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 165;
                        v_faulted := TRUE;
                    END_IF;
                70:
                    IF WheelClear AND NOT WheelAtStart AND AxisStopped AND GaugeHome AND NOT GaugeContact AND WheelStopped AND NOT WheelAtSpeed AND WheelRPM <= 1.0 AND WorkStopped AND NOT WorkAtSpeed AND WorkRPM <= 1.0 AND NOT CoolantFlow AND v_RejectLatched THEN
                        v_state := 75;
                        v_StoppedVerified := TRUE;
                        v_transitioned := TRUE;
                    ELSIF WheelClear AND NOT WheelAtStart AND AxisStopped AND GaugeHome AND NOT GaugeContact AND WheelStopped AND NOT WheelAtSpeed AND WheelRPM <= 1.0 AND WorkStopped AND NOT WorkAtSpeed AND WorkRPM <= 1.0 AND NOT CoolantFlow AND v_PostGood AND NOT v_RejectLatched THEN
                        v_state := 200;
                        v_StoppedVerified := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 170;
                        v_faulted := TRUE;
                    END_IF;
                75:
                    IF ClampOpen AND NOT ClampClosed AND v_RejectLatched THEN
                        v_state := 91;
                        v_Retained := FALSE;
                        v_transitioned := TRUE;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_PostGood AND NOT v_RejectLatched AND v_SurfaceGood AND v_BurnGood THEN
                        v_state := 90;
                        v_Retained := FALSE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 175;
                        v_faulted := TRUE;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_state := 0;
                        v_transitioned := TRUE;
                    END_IF;
                91:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_state := 0;
                        v_transitioned := TRUE;
                    END_IF;
                200:
                    IF InspectBusy THEN
                        v_state := 205;
                        v_SurfaceStarted := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 300;
                        v_faulted := TRUE;
                    END_IF;
                205:
                    IF InspectDone AND NOT InspectBusy AND RaUm <= 0.4 AND RzUm <= 2.5 THEN
                        v_state := 210;
                        v_SurfaceSeen := TRUE;
                        v_SurfaceGood := TRUE;
                        v_transitioned := TRUE;
                    ELSIF InspectDone AND NOT InspectBusy THEN
                        v_state := 210;
                        v_SurfaceSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 305;
                        v_faulted := TRUE;
                    END_IF;
                210:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                        v_state := 220;
                        v_SurfaceCleared := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 310;
                        v_faulted := TRUE;
                    END_IF;
                220:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND ExcitationOff AND ExcitationCurrentA <= 0.05 AND v_RejectLatched THEN
                        v_state := 75;
                        v_SurfaceReturned := TRUE;
                        v_transitioned := TRUE;
                    ELSIF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND ExcitationOff AND ExcitationCurrentA <= 0.05 AND v_SurfaceGood AND NOT v_RejectLatched THEN
                        v_state := 230;
                        v_SurfaceReturned := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 320;
                        v_faulted := TRUE;
                    END_IF;
                230:
                    IF InspectBusy THEN
                        v_state := 235;
                        v_BurnStarted := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 330;
                        v_faulted := TRUE;
                    END_IF;
                235:
                    IF InspectDone AND NOT InspectBusy AND BurnAccepted AND BurnSignalMV >= 30.0 AND BurnSignalMV <= 70.0 THEN
                        v_state := 240;
                        v_BurnSeen := TRUE;
                        v_BurnGood := TRUE;
                        v_transitioned := TRUE;
                    ELSIF InspectDone AND NOT InspectBusy THEN
                        v_state := 240;
                        v_BurnSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 335;
                        v_faulted := TRUE;
                    END_IF;
                240:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND ExcitationOff AND ExcitationCurrentA <= 0.05 THEN
                        v_state := 250;
                        v_BurnCleared := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 340;
                        v_faulted := TRUE;
                    END_IF;
                250:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND ExcitationOff AND ExcitationCurrentA <= 0.05 THEN
                        v_state := 75;
                        v_BurnReturned := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 350;
                        v_faulted := TRUE;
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
    ClampCloseCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 65) OR (v_state = 70)) OR ((v_state = 999) AND v_Retained AND NOT ClampOpen)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250));
    ClampOpenCmd := ((v_state = 75) AND WheelClear AND NOT WheelAtStart AND AxisStopped AND GaugeHome AND NOT GaugeContact AND WheelStopped AND NOT WheelAtSpeed AND WheelRPM <= 1.0 AND WorkStopped AND NOT WorkAtSpeed AND WorkRPM <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND NOT CoolantFlow AND HandlingPermission) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND ExcitationOff AND ExcitationCurrentA <= 0.05;
    CoolantCmd := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 65)) OR ((v_state = 999) AND NOT WheelClear);
    WheelRunCmd := (((v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 65)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND ExcitationOff AND ExcitationCurrentA <= 0.05;
    WorkRunCmd := (((v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 65)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND ExcitationOff AND ExcitationCurrentA <= 0.05;
    SpindleStopCmd := ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 70) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250));
    GaugeCloseCmd := (((v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND WheelAtSpeed AND NOT WheelStopped AND WheelRPM >= 2800.0 AND WheelRPM <= 3200.0 AND WorkAtSpeed AND NOT WorkStopped AND WorkRPM >= 80.0 AND WorkRPM <= 120.0) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND ExcitationOff AND ExcitationCurrentA <= 0.05;
    GaugeOpenCmd := ((v_state = 65) AND WheelClear AND NOT WheelAtStart AND AxisStopped AND UnitReady AND NOT UnitBusy AND NOT UnitDone) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND ExcitationOff AND ExcitationCurrentA <= 0.05;
    ApproachCmd := ((v_state = 35) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND WheelQualified AND DressingQualified AND FixtureQualified AND GaugeMethodQualified AND CalibrationValid AND GuardLocked AND WheelAtSpeed AND NOT WheelStopped AND WheelRPM >= 2800.0 AND WheelRPM <= 3200.0 AND WorkAtSpeed AND NOT WorkStopped AND WorkRPM >= 80.0 AND WorkRPM <= 120.0 AND GaugeContact AND NOT GaugeHome AND GaugeValid AND ReadingAgeMs >= 0 AND ReadingAgeMs <= 100 AND CoolantFlow AND InfeedLimitOK) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND ExcitationOff AND ExcitationCurrentA <= 0.05;
    RoughFeedCmd := ((v_state = 40) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND WheelQualified AND DressingQualified AND FixtureQualified AND GaugeMethodQualified AND CalibrationValid AND GuardLocked AND WheelAtSpeed AND NOT WheelStopped AND WheelRPM >= 2800.0 AND WheelRPM <= 3200.0 AND WorkAtSpeed AND NOT WorkStopped AND WorkRPM >= 80.0 AND WorkRPM <= 120.0 AND GaugeContact AND NOT GaugeHome AND GaugeValid AND ReadingAgeMs >= 0 AND ReadingAgeMs <= 100 AND CoolantFlow AND InfeedLimitOK) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND ExcitationOff AND ExcitationCurrentA <= 0.05;
    FineFeedCmd := ((v_state = 45) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND WheelQualified AND DressingQualified AND FixtureQualified AND GaugeMethodQualified AND CalibrationValid AND GuardLocked AND WheelAtSpeed AND NOT WheelStopped AND WheelRPM >= 2800.0 AND WheelRPM <= 3200.0 AND WorkAtSpeed AND NOT WorkStopped AND WorkRPM >= 80.0 AND WorkRPM <= 120.0 AND GaugeContact AND NOT GaugeHome AND GaugeValid AND ReadingAgeMs >= 0 AND ReadingAgeMs <= 100 AND CoolantFlow AND InfeedLimitOK) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND ExcitationOff AND ExcitationCurrentA <= 0.05;
    SparkoutCmd := ((v_state = 50) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND WheelQualified AND DressingQualified AND FixtureQualified AND GaugeMethodQualified AND CalibrationValid AND GuardLocked AND WheelAtSpeed AND NOT WheelStopped AND WheelRPM >= 2800.0 AND WheelRPM <= 3200.0 AND WorkAtSpeed AND NOT WorkStopped AND WorkRPM >= 80.0 AND WorkRPM <= 120.0 AND GaugeContact AND NOT GaugeHome AND GaugeValid AND ReadingAgeMs >= 0 AND ReadingAgeMs <= 100 AND CoolantFlow AND InfeedLimitOK) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND ExcitationOff AND ExcitationCurrentA <= 0.05;
    RetractWheelCmd := ((v_state = 55) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND WheelAtSpeed AND NOT WheelStopped AND WheelRPM >= 2800.0 AND WheelRPM <= 3200.0 AND WorkAtSpeed AND NOT WorkStopped AND WorkRPM >= 80.0 AND WorkRPM <= 120.0 AND CoolantFlow) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND ExcitationOff AND ExcitationCurrentA <= 0.05;
    MotionAbort := (v_state = 999);
    UnitExecute := ((v_state = 60) AND WheelClear AND NOT WheelAtStart AND AxisStopped AND GaugeContact AND NOT GaugeHome AND GaugeValid AND ReadingAgeMs >= 0 AND ReadingAgeMs <= 100 AND WheelAtSpeed AND NOT WheelStopped AND WheelRPM >= 2800.0 AND WheelRPM <= 3200.0 AND WorkAtSpeed AND NOT WorkStopped AND WorkRPM >= 80.0 AND WorkRPM <= 120.0 AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND UnitReady AND NOT UnitBusy AND NOT UnitDone) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND ExcitationOff AND ExcitationCurrentA <= 0.05;
    UnitAck := (v_state = 62);
    UnitAbort := (v_state = 999);
    RequestedRecipe := 74;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := v_RejectLatched OR ((v_state = 999) AND v_ApproachSeen);
    UnloadPermit := (((v_state = 90) OR (v_state = 91)) AND WheelClear AND NOT WheelAtStart AND AxisStopped AND GaugeHome AND NOT GaugeContact AND WheelStopped AND NOT WheelAtSpeed AND WheelRPM <= 1.0 AND WorkStopped AND NOT WorkAtSpeed AND WorkRPM <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND ClampOpen AND NOT ClampClosed AND NOT CoolantFlow AND HandlingPermission) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND ExcitationOff AND ExcitationCurrentA <= 0.05;
    InspectExecute := ((v_state = 200) OR (v_state = 230)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND WheelClear AND NOT WheelAtStart AND AxisStopped AND GaugeHome AND NOT GaugeContact AND WheelStopped AND NOT WheelAtSpeed AND WheelRPM <= 1.0 AND WorkStopped AND NOT WorkAtSpeed AND WorkRPM <= 1.0 AND NOT CoolantFlow AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND ExcitationOff AND ExcitationCurrentA <= 0.05 AND BlankQualified AND WheelQualified AND DressingQualified AND FixtureQualified AND GaugeMethodQualified AND CalibrationValid AND GuardLocked AND InspectMethodQualified AND InspectCalibrationValid AND PositionDatumQualified AND InspectAccessQualified AND SurfaceCleanDryVerified AND SurfaceTempC >= 15.0 AND SurfaceTempC <= 30.0 AND FerromagneticVerified AND BurnMethodQualified AND BurnCalibrationValid AND ReferenceCouponValid AND MagneticEnvironmentValid;
    InspectAck := ((v_state = 210) OR (v_state = 240)) AND ExcitationOff AND ExcitationCurrentA <= 0.05;
    InspectAbort := (v_state = 999);
    InspectRequestedRecipe := 76;
    IF (v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) THEN
        InspectRequestedFeature := 1;
    ELSIF (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250) THEN
        InspectRequestedFeature := 2;
    ELSE
        InspectRequestedFeature := 0;
    END_IF;
END_FUNCTION_BLOCK