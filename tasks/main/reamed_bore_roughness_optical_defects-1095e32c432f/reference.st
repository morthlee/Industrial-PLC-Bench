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
        ClampOpen : BOOL;
        ClampClosed : BOOL;
        BlankQualified : BOOL;
        MaterialQualified : BOOL;
        ThroughHoleVerified : BOOL;
        ToolQualified : BOOL;
        HolderRunoutQualified : BOOL;
        AlignmentQualified : BOOL;
        FixtureQualified : BOOL;
        ExitClearanceVerified : BOOL;
        CoolantQualified : BOOL;
        FilterReady : BOOL;
        ChipExitClear : BOOL;
        GuardLocked : BOOL;
        DriveReady : BOOL;
        DriveAlarm : BOOL;
        ToolHome : BOOL;
        ToolInBore : BOOL;
        BackEdgeClear : BOOL;
        AxisStopped : BOOL;
        SpindleStopped : BOOL;
        SpindleAtSpeed : BOOL;
        CuttingDirection : BOOL;
        CoolantFlow : BOOL;
        PressureReleased : BOOL;
        UnitReady : BOOL;
        UnitBusy : BOOL;
        UnitDone : BOOL;
        UnitAlarm : BOOL;
        RecordComplete : BOOL;
        RecordAccepted : BOOL;
        FullFeedCoverage : BOOL;
        FullReturnCoverage : BOOL;
        ContinuousFeedVerified : BOOL;
        NoReverseVerified : BOOL;
        GaugeReady : BOOL;
        GaugeBusy : BOOL;
        GaugeDone : BOOL;
        GaugeAlarm : BOOL;
        GaugeHome : BOOL;
        GaugeComplete : BOOL;
        GaugeCoverageComplete : BOOL;
        GaugeCalibrated : BOOL;
        BoreCleanVerified : BOOL;
        HandlingPermission : BOOL;
        PreBoreMinMm : REAL;
        PreBoreMaxMm : REAL;
        SpindleRPM : REAL;
        CoolantMPa : REAL;
        CoolantLpm : REAL;
        TravelMm : REAL;
        PeakTorqueNm : REAL;
        RecordedMinRPM : REAL;
        RecordedMaxRPM : REAL;
        RecordedMinFeed : REAL;
        RecordedMaxFeed : REAL;
        BoreMinMm : REAL;
        BoreMaxMm : REAL;
        ResultRecipe : DINT;
        GaugeRecipe : DINT;
        InspectReady : BOOL;
        InspectBusy : BOOL;
        InspectDone : BOOL;
        InspectAlarm : BOOL;
        InspectHeadHome : BOOL;
        InspectMethodQualified : BOOL;
        InspectCalibrationValid : BOOL;
        BoreDatumQualified : BOOL;
        InspectAccessQualified : BOOL;
        BoreCleanDryVerified : BOOL;
        InspectRecordComplete : BOOL;
        RoughnessCoverageComplete : BOOL;
        FilterSetupVerified : BOOL;
        OpticalCoverageComplete : BOOL;
        OpticalAccepted : BOOL;
        OpticalMethodQualified : BOOL;
        OpticalCalibrationValid : BOOL;
        WindowCleanVerified : BOOL;
        LightingVerified : BOOL;
        InspectRecipe : DINT;
        InspectFeature : DINT;
        RaUm : REAL;
        RzUm : REAL;
        EvaluationLengthMm : REAL;
        BoreTempC : REAL;
        MaxScratchWidthMm : REAL;
        MaxPitAreaMm2 : REAL;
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
        DepressurizeRequest : BOOL;
        SpindleForwardPermit : BOOL;
        FeedInPermit : BOOL;
        FeedOutPermit : BOOL;
        SpindleStopRequest : BOOL;
        MotionAbort : BOOL;
        UnitExecute : BOOL;
        UnitAck : BOOL;
        UnitAbort : BOOL;
        CleanBoreRequest : BOOL;
        GaugeExecute : BOOL;
        GaugeAck : BOOL;
        GaugeAbort : BOOL;
        QualityOK : BOOL;
        QualityNOK : BOOL;
        Quarantine : BOOL;
        UnloadPermit : BOOL;
        RequestedRecipe : DINT;
        GaugeRequestedRecipe : DINT;
        InspectExecute : BOOL;
        InspectAck : BOOL;
        InspectAbort : BOOL;
        InspectRequestedRecipe : DINT;
        InspectRequestedFeature : DINT;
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
        v_recovered : BOOL;
        v_faulted : BOOL;
        v_faultCode : DINT;
        v_transitioned : BOOL;
        v_nextState : DINT;
        v_Retained : BOOL := FALSE;
        v_CoolantSeen : BOOL := FALSE;
        v_CycleStarted : BOOL := FALSE;
        v_SpeedSeen : BOOL := FALSE;
        v_ThroughSeen : BOOL := FALSE;
        v_Returned : BOOL := FALSE;
        v_StoppedVerified : BOOL := FALSE;
        v_RecordSeen : BOOL := FALSE;
        v_ProcessGood : BOOL := FALSE;
        v_RecordCleared : BOOL := FALSE;
        v_DryVerified : BOOL := FALSE;
        v_GaugeStarted : BOOL := FALSE;
        v_GaugeSeen : BOOL := FALSE;
        v_GaugeGood : BOOL := FALSE;
        v_GaugeCleared : BOOL := FALSE;
        v_GaugeReturned : BOOL := FALSE;
        v_RejectLatched : BOOL := FALSE;
        v_SurfaceStarted : BOOL := FALSE;
        v_SurfaceSeen : BOOL := FALSE;
        v_SurfaceGood : BOOL := FALSE;
        v_SurfaceCleared : BOOL := FALSE;
        v_SurfaceReturned : BOOL := FALSE;
        v_OpticalStarted : BOOL := FALSE;
        v_OpticalSeen : BOOL := FALSE;
        v_OpticalGood : BOOL := FALSE;
        v_OpticalCleared : BOOL := FALSE;
        v_OpticalReturned : BOOL := FALSE;
        fb_edge : User_RisingEdge;
    END_VAR

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    v_resetGuard := SafetyOK AND DriveReady AND NOT DriveAlarm AND NOT UnitAlarm AND NOT GaugeAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT ToolInBore AND AxisStopped AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND NOT CoolantFlow AND (CoolantMPa <= 0.1) AND (CoolantLpm <= 0.1) AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND NOT InspectAlarm AND (PreBoreMinMm = PreBoreMinMm) AND (PreBoreMinMm <= 3.4028234663852886e38) AND (PreBoreMinMm >= -3.4028234663852886e38) AND (PreBoreMaxMm = PreBoreMaxMm) AND (PreBoreMaxMm <= 3.4028234663852886e38) AND (PreBoreMaxMm >= -3.4028234663852886e38) AND (SpindleRPM = SpindleRPM) AND (SpindleRPM <= 3.4028234663852886e38) AND (SpindleRPM >= -3.4028234663852886e38) AND (CoolantMPa = CoolantMPa) AND (CoolantMPa <= 3.4028234663852886e38) AND (CoolantMPa >= -3.4028234663852886e38) AND (CoolantLpm = CoolantLpm) AND (CoolantLpm <= 3.4028234663852886e38) AND (CoolantLpm >= -3.4028234663852886e38) AND (TravelMm = TravelMm) AND (TravelMm <= 3.4028234663852886e38) AND (TravelMm >= -3.4028234663852886e38) AND (PeakTorqueNm = PeakTorqueNm) AND (PeakTorqueNm <= 3.4028234663852886e38) AND (PeakTorqueNm >= -3.4028234663852886e38) AND (RecordedMinRPM = RecordedMinRPM) AND (RecordedMinRPM <= 3.4028234663852886e38) AND (RecordedMinRPM >= -3.4028234663852886e38) AND (RecordedMaxRPM = RecordedMaxRPM) AND (RecordedMaxRPM <= 3.4028234663852886e38) AND (RecordedMaxRPM >= -3.4028234663852886e38) AND (RecordedMinFeed = RecordedMinFeed) AND (RecordedMinFeed <= 3.4028234663852886e38) AND (RecordedMinFeed >= -3.4028234663852886e38) AND (RecordedMaxFeed = RecordedMaxFeed) AND (RecordedMaxFeed <= 3.4028234663852886e38) AND (RecordedMaxFeed >= -3.4028234663852886e38) AND (BoreMinMm = BoreMinMm) AND (BoreMinMm <= 3.4028234663852886e38) AND (BoreMinMm >= -3.4028234663852886e38) AND (BoreMaxMm = BoreMaxMm) AND (BoreMaxMm <= 3.4028234663852886e38) AND (BoreMaxMm >= -3.4028234663852886e38) AND (RaUm = RaUm) AND (RaUm <= 3.4028234663852886e38) AND (RaUm >= -3.4028234663852886e38) AND (RzUm = RzUm) AND (RzUm <= 3.4028234663852886e38) AND (RzUm >= -3.4028234663852886e38) AND (EvaluationLengthMm = EvaluationLengthMm) AND (EvaluationLengthMm <= 3.4028234663852886e38) AND (EvaluationLengthMm >= -3.4028234663852886e38) AND (BoreTempC = BoreTempC) AND (BoreTempC <= 3.4028234663852886e38) AND (BoreTempC >= -3.4028234663852886e38) AND (MaxScratchWidthMm = MaxScratchWidthMm) AND (MaxScratchWidthMm <= 3.4028234663852886e38) AND (MaxScratchWidthMm >= -3.4028234663852886e38) AND (MaxPitAreaMm2 = MaxPitAreaMm2) AND (MaxPitAreaMm2 <= 3.4028234663852886e38) AND (MaxPitAreaMm2 >= -3.4028234663852886e38);

    v_recovered := FALSE;
    v_faulted := FALSE;
    v_faultCode := 0;
    v_transitioned := FALSE;
    v_nextState := v_state;

    IF v_state = 999 THEN
        IF ResetCmd AND v_resetGuard THEN
            v_Retained := FALSE;
            v_CoolantSeen := FALSE;
            v_CycleStarted := FALSE;
            v_SpeedSeen := FALSE;
            v_ThroughSeen := FALSE;
            v_Returned := FALSE;
            v_StoppedVerified := FALSE;
            v_RecordSeen := FALSE;
            v_ProcessGood := FALSE;
            v_RecordCleared := FALSE;
            v_DryVerified := FALSE;
            v_GaugeStarted := FALSE;
            v_GaugeSeen := FALSE;
            v_GaugeGood := FALSE;
            v_GaugeCleared := FALSE;
            v_GaugeReturned := FALSE;
            v_RejectLatched := FALSE;
            v_SurfaceStarted := FALSE;
            v_SurfaceSeen := FALSE;
            v_SurfaceGood := FALSE;
            v_SurfaceCleared := FALSE;
            v_SurfaceReturned := FALSE;
            v_OpticalStarted := FALSE;
            v_OpticalSeen := FALSE;
            v_OpticalGood := FALSE;
            v_OpticalCleared := FALSE;
            v_OpticalReturned := FALSE;
            v_error := 0;
            v_nextState := 0;
            v_recovered := TRUE;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_faulted := TRUE;
            v_faultCode := 1;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faulted := TRUE;
            v_faultCode := 2;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faulted := TRUE;
            v_faultCode := 3;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_faulted := TRUE;
            v_faultCode := 4;
        ELSIF NOT (PreBoreMinMm = PreBoreMinMm) OR (PreBoreMinMm > 3.4028234663852886e38) OR (PreBoreMinMm < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 900;
        ELSIF NOT (PreBoreMaxMm = PreBoreMaxMm) OR (PreBoreMaxMm > 3.4028234663852886e38) OR (PreBoreMaxMm < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 901;
        ELSIF NOT (SpindleRPM = SpindleRPM) OR (SpindleRPM > 3.4028234663852886e38) OR (SpindleRPM < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 902;
        ELSIF NOT (CoolantMPa = CoolantMPa) OR (CoolantMPa > 3.4028234663852886e38) OR (CoolantMPa < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 903;
        ELSIF NOT (CoolantLpm = CoolantLpm) OR (CoolantLpm > 3.4028234663852886e38) OR (CoolantLpm < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 904;
        ELSIF NOT (TravelMm = TravelMm) OR (TravelMm > 3.4028234663852886e38) OR (TravelMm < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 905;
        ELSIF NOT (PeakTorqueNm = PeakTorqueNm) OR (PeakTorqueNm > 3.4028234663852886e38) OR (PeakTorqueNm < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 906;
        ELSIF NOT (RecordedMinRPM = RecordedMinRPM) OR (RecordedMinRPM > 3.4028234663852886e38) OR (RecordedMinRPM < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 907;
        ELSIF NOT (RecordedMaxRPM = RecordedMaxRPM) OR (RecordedMaxRPM > 3.4028234663852886e38) OR (RecordedMaxRPM < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 908;
        ELSIF NOT (RecordedMinFeed = RecordedMinFeed) OR (RecordedMinFeed > 3.4028234663852886e38) OR (RecordedMinFeed < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 909;
        ELSIF NOT (RecordedMaxFeed = RecordedMaxFeed) OR (RecordedMaxFeed > 3.4028234663852886e38) OR (RecordedMaxFeed < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 910;
        ELSIF NOT (BoreMinMm = BoreMinMm) OR (BoreMinMm > 3.4028234663852886e38) OR (BoreMinMm < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 911;
        ELSIF NOT (BoreMaxMm = BoreMaxMm) OR (BoreMaxMm > 3.4028234663852886e38) OR (BoreMaxMm < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 912;
        ELSIF NOT (RaUm = RaUm) OR (RaUm > 3.4028234663852886e38) OR (RaUm < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 913;
        ELSIF NOT (RzUm = RzUm) OR (RzUm > 3.4028234663852886e38) OR (RzUm < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 914;
        ELSIF NOT (EvaluationLengthMm = EvaluationLengthMm) OR (EvaluationLengthMm > 3.4028234663852886e38) OR (EvaluationLengthMm < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 915;
        ELSIF NOT (BoreTempC = BoreTempC) OR (BoreTempC > 3.4028234663852886e38) OR (BoreTempC < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 916;
        ELSIF NOT (MaxScratchWidthMm = MaxScratchWidthMm) OR (MaxScratchWidthMm > 3.4028234663852886e38) OR (MaxScratchWidthMm < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 917;
        ELSIF NOT (MaxPitAreaMm2 = MaxPitAreaMm2) OR (MaxPitAreaMm2 > 3.4028234663852886e38) OR (MaxPitAreaMm2 < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 918;
        ELSIF (NOT DriveReady) OR DriveAlarm OR UnitAlarm OR GaugeAlarm THEN
            v_faulted := TRUE;
            v_faultCode := 5;
        ELSIF (ClampOpen AND ClampClosed) OR (ToolHome AND ToolInBore) OR (SpindleStopped AND SpindleAtSpeed) OR (UnitBusy AND UnitDone) OR (GaugeBusy AND GaugeDone) THEN
            v_faulted := TRUE;
            v_faultCode := 6;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND ((NOT WorkpiecePresent) OR (NOT (BlankQualified AND MaterialQualified AND ThroughHoleVerified AND ToolQualified AND HolderRunoutQualified AND AlignmentQualified AND FixtureQualified AND ExitClearanceVerified AND CoolantQualified AND FilterReady AND ChipExitClear AND GuardLocked)) OR (NOT GaugeCalibrated)) THEN
            v_faulted := TRUE;
            v_faultCode := 7;
        ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND (NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen)) THEN
            v_faulted := TRUE;
            v_faultCode := 8;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND (NOT (CoolantFlow AND (CoolantMPa >= 0.3) AND (CoolantMPa <= 0.6) AND (CoolantLpm >= 3.0) AND (CoolantLpm <= 5.0))) THEN
            v_faulted := TRUE;
            v_faultCode := 9;
        ELSIF ((v_state = 30) OR (v_state = 35)) AND (NOT (SpindleAtSpeed AND NOT SpindleStopped AND CuttingDirection AND (SpindleRPM >= 800.0) AND (SpindleRPM <= 1000.0))) THEN
            v_faulted := TRUE;
            v_faultCode := 10;
        ELSIF ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 999)) AND (NOT (SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0))) THEN
            v_faulted := TRUE;
            v_faultCode := 11;
        ELSIF ((v_state <> 30) AND (v_state <> 35) AND (v_state <> 999)) AND (NOT (ToolHome AND NOT ToolInBore AND AxisStopped)) THEN
            v_faulted := TRUE;
            v_faultCode := 12;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT (NOT CoolantFlow AND (CoolantMPa <= 0.1) AND (CoolantLpm <= 0.1) AND PressureReleased)) THEN
            v_faulted := TRUE;
            v_faultCode := 13;
        ELSIF UnitBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 45)) THEN
            v_faulted := TRUE;
            v_faultCode := 14;
        ELSIF UnitDone AND ((v_state <> 45) AND (v_state <> 50)) THEN
            v_faulted := TRUE;
            v_faultCode := 15;
        ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45)) AND (NOT UnitBusy) AND (NOT UnitDone) THEN
            v_faulted := TRUE;
            v_faultCode := 16;
        ELSIF UnitDone AND ((NOT RecordComplete) OR (NOT FullFeedCoverage) OR (NOT FullReturnCoverage) OR (NOT ContinuousFeedVerified) OR (NOT NoReverseVerified) OR (ResultRecipe <> 87) OR (RecordedMinRPM > RecordedMaxRPM) OR (RecordedMinFeed > RecordedMaxFeed)) THEN
            v_faulted := TRUE;
            v_faultCode := 17;
        ELSIF ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 999)) AND (NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone)) THEN
            v_faulted := TRUE;
            v_faultCode := 18;
        ELSIF (GaugeBusy AND ((v_state <> 60) AND (v_state <> 65))) OR (GaugeDone AND ((v_state <> 65) AND (v_state <> 70))) THEN
            v_faulted := TRUE;
            v_faultCode := 19;
        ELSIF (v_state = 65) AND (NOT GaugeBusy) AND (NOT GaugeDone) THEN
            v_faulted := TRUE;
            v_faultCode := 20;
        ELSIF GaugeDone AND ((NOT GaugeComplete) OR (NOT GaugeCoverageComplete) OR (GaugeRecipe <> 88) OR (BoreMinMm > BoreMaxMm)) THEN
            v_faulted := TRUE;
            v_faultCode := 21;
        ELSIF ((v_state <> 60) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 75) AND (v_state <> 999)) AND (NOT (GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome)) THEN
            v_faulted := TRUE;
            v_faultCode := 22;
        ELSIF ((v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND (NOT BoreCleanVerified) THEN
            v_faulted := TRUE;
            v_faultCode := 23;
        ELSIF (PreBoreMinMm < 9.0) OR (PreBoreMaxMm > 10.5) OR (PreBoreMinMm > PreBoreMaxMm) OR (SpindleRPM < 0.0) OR (SpindleRPM > 1500.0) OR (CoolantMPa < 0.0) OR (CoolantMPa > 2.0) OR (CoolantLpm < 0.0) OR (CoolantLpm > 10.0) OR (TravelMm < 0.0) OR (TravelMm > 25.0) OR (PeakTorqueNm < 0.0) OR (PeakTorqueNm > 3.0) OR (RecordedMinRPM < 0.0) OR (RecordedMaxRPM > 1500.0) OR (RecordedMinFeed < 0.0) OR (RecordedMaxFeed > 500.0) OR (BoreMinMm < 9.0) OR (BoreMaxMm > 11.0) THEN
            v_faulted := TRUE;
            v_faultCode := 24;
        ELSIF InspectAlarm THEN
            v_faulted := TRUE;
            v_faultCode := 801;
        ELSIF InspectBusy AND InspectDone THEN
            v_faulted := TRUE;
            v_faultCode := 802;
        ELSIF InspectDone AND ((v_state <> 205) AND (v_state <> 210) AND (v_state <> 235) AND (v_state <> 240)) THEN
            v_faulted := TRUE;
            v_faultCode := 803;
        ELSIF ((v_state = 205) OR (v_state = 235)) AND (NOT InspectBusy) AND (NOT InspectDone) THEN
            v_faulted := TRUE;
            v_faultCode := 804;
        ELSIF InspectDone AND ((NOT InspectRecordComplete) OR (InspectRecipe <> 89) OR (((v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) AND (InspectFeature <> 2)) OR (((v_state <> 230) AND (v_state <> 235) AND (v_state <> 240) AND (v_state <> 250)) AND (InspectFeature <> 1))) THEN
            v_faulted := TRUE;
            v_faultCode := 805;
        ELSIF InspectDone AND ((((v_state = 205) OR (v_state = 210)) AND ((NOT RoughnessCoverageComplete) OR (NOT FilterSetupVerified) OR (EvaluationLengthMm <> 4.0))) OR (((v_state = 235) OR (v_state = 240)) AND (NOT OpticalCoverageComplete))) THEN
            v_faulted := TRUE;
            v_faultCode := 806;
        ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) AND ((NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen)) OR (NOT (GuardLocked AND ToolHome AND NOT ToolInBore AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND AxisStopped AND GaugeHome AND NOT CoolantFlow AND (CoolantMPa <= 0.1) AND (CoolantLpm <= 0.1) AND PressureReleased AND BoreCleanVerified)) OR (NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone)) OR (NOT (InspectMethodQualified AND InspectCalibrationValid AND BoreDatumQualified AND InspectAccessQualified)) OR (NOT (BoreCleanDryVerified AND (BoreTempC >= 15.0) AND (BoreTempC <= 30.0)))) THEN
            v_faulted := TRUE;
            v_faultCode := 807;
        ELSIF ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 220) AND (v_state <> 230) AND (v_state <> 235) AND (v_state <> 240) AND (v_state <> 250) AND (v_state <> 999)) AND (NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome)) THEN
            v_faulted := TRUE;
            v_faultCode := 808;
        ELSIF (RaUm < 0.0) OR (RaUm > 20.0) OR (RzUm < 0.0) OR (RzUm > 100.0) OR (EvaluationLengthMm < 0.0) OR (EvaluationLengthMm > 20.0) OR (BoreTempC < 0.0) OR (BoreTempC > 80.0) OR (MaxScratchWidthMm < 0.0) OR (MaxScratchWidthMm > 10.0) OR (MaxPitAreaMm2 < 0.0) OR (MaxPitAreaMm2 > 10.0) THEN
            v_faulted := TRUE;
            v_faultCode := 809;
        ELSIF ((v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) AND (NOT (OpticalMethodQualified AND OpticalCalibrationValid AND WindowCleanVerified AND LightingVerified)) THEN
            v_faulted := TRUE;
            v_faultCode := 810;
        END_IF;

        IF v_faulted THEN
            v_nextState := 999;
            v_error := v_faultCode;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND BlankQualified AND MaterialQualified AND ThroughHoleVerified AND ToolQualified AND HolderRunoutQualified AND AlignmentQualified AND FixtureQualified AND ExitClearanceVerified AND CoolantQualified AND FilterReady AND ChipExitClear AND GuardLocked AND (PreBoreMinMm >= 9.7) AND (PreBoreMaxMm <= 9.85) AND (PreBoreMinMm <= PreBoreMaxMm) AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT ToolInBore AND AxisStopped AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND NOT CoolantFlow AND (CoolantMPa <= 0.1) AND (CoolantLpm <= 0.1) AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND GaugeCalibrated AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectCalibrationValid AND BoreDatumQualified AND InspectAccessQualified AND OpticalMethodQualified AND OpticalCalibrationValid AND WindowCleanVerified AND LightingVerified THEN
                        v_nextState := 10;
                        v_Retained := FALSE;
                        v_CoolantSeen := FALSE;
                        v_CycleStarted := FALSE;
                        v_SpeedSeen := FALSE;
                        v_ThroughSeen := FALSE;
                        v_Returned := FALSE;
                        v_StoppedVerified := FALSE;
                        v_RecordSeen := FALSE;
                        v_ProcessGood := FALSE;
                        v_RecordCleared := FALSE;
                        v_DryVerified := FALSE;
                        v_GaugeStarted := FALSE;
                        v_GaugeSeen := FALSE;
                        v_GaugeGood := FALSE;
                        v_GaugeCleared := FALSE;
                        v_GaugeReturned := FALSE;
                        v_RejectLatched := FALSE;
                        v_SurfaceStarted := FALSE;
                        v_SurfaceSeen := FALSE;
                        v_SurfaceGood := FALSE;
                        v_SurfaceCleared := FALSE;
                        v_SurfaceReturned := FALSE;
                        v_OpticalStarted := FALSE;
                        v_OpticalSeen := FALSE;
                        v_OpticalGood := FALSE;
                        v_OpticalCleared := FALSE;
                        v_OpticalReturned := FALSE;
                        v_transitioned := TRUE;
                    END_IF;
                10:
                    IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                        v_nextState := 15;
                        v_Retained := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 110;
                        v_transitioned := TRUE;
                    END_IF;
                15:
                    IF CoolantFlow AND (CoolantMPa >= 0.3) AND (CoolantMPa <= 0.6) AND (CoolantLpm >= 3.0) AND (CoolantLpm <= 5.0) THEN
                        v_nextState := 20;
                        v_CoolantSeen := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 115;
                        v_transitioned := TRUE;
                    END_IF;
                20:
                    IF UnitBusy THEN
                        v_nextState := 25;
                        v_CycleStarted := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 120;
                        v_transitioned := TRUE;
                    END_IF;
                25:
                    IF SpindleAtSpeed AND NOT SpindleStopped AND CuttingDirection AND (SpindleRPM >= 800.0) AND (SpindleRPM <= 1000.0) THEN
                        v_nextState := 30;
                        v_SpeedSeen := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 125;
                        v_transitioned := TRUE;
                    END_IF;
                30:
                    IF BackEdgeClear AND (TravelMm >= 22.0) AND (TravelMm <= 22.2) AND AxisStopped THEN
                        v_nextState := 35;
                        v_ThroughSeen := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 20000 THEN
                        v_nextState := 999;
                        v_error := 130;
                        v_transitioned := TRUE;
                    END_IF;
                35:
                    IF ToolHome AND NOT ToolInBore AND AxisStopped THEN
                        v_nextState := 40;
                        v_Returned := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 20000 THEN
                        v_nextState := 999;
                        v_error := 135;
                        v_transitioned := TRUE;
                    END_IF;
                40:
                    IF SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND AxisStopped THEN
                        v_nextState := 45;
                        v_StoppedVerified := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 140;
                        v_transitioned := TRUE;
                    END_IF;
                45:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted AND (PeakTorqueNm >= 0.4) AND (PeakTorqueNm <= 1.2) AND (RecordedMinRPM >= 800.0) AND (RecordedMaxRPM <= 1000.0) AND (RecordedMinFeed >= 120.0) AND (RecordedMaxFeed <= 180.0) THEN
                        v_nextState := 50;
                        v_RecordSeen := TRUE;
                        v_ProcessGood := TRUE;
                        v_transitioned := TRUE;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_nextState := 50;
                        v_RecordSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 145;
                        v_transitioned := TRUE;
                    END_IF;
                50:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_nextState := 55;
                        v_RecordCleared := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 150;
                        v_transitioned := TRUE;
                    END_IF;
                55:
                    IF NOT CoolantFlow AND (CoolantMPa <= 0.1) AND (CoolantLpm <= 0.1) AND PressureReleased AND BoreCleanVerified AND v_RejectLatched THEN
                        v_nextState := 80;
                        v_DryVerified := TRUE;
                        v_transitioned := TRUE;
                    ELSIF NOT CoolantFlow AND (CoolantMPa <= 0.1) AND (CoolantLpm <= 0.1) AND PressureReleased AND BoreCleanVerified AND v_ProcessGood AND NOT v_RejectLatched THEN
                        v_nextState := 60;
                        v_DryVerified := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 155;
                        v_transitioned := TRUE;
                    END_IF;
                60:
                    IF GaugeBusy THEN
                        v_nextState := 65;
                        v_GaugeStarted := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 160;
                        v_transitioned := TRUE;
                    END_IF;
                65:
                    IF GaugeDone AND NOT GaugeBusy AND (BoreMinMm >= 10.0) AND (BoreMaxMm <= 10.018) THEN
                        v_nextState := 70;
                        v_GaugeSeen := TRUE;
                        v_GaugeGood := TRUE;
                        v_transitioned := TRUE;
                    ELSIF GaugeDone AND NOT GaugeBusy THEN
                        v_nextState := 70;
                        v_GaugeSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 165;
                        v_transitioned := TRUE;
                    END_IF;
                70:
                    IF GaugeReady AND NOT GaugeBusy AND NOT GaugeDone THEN
                        v_nextState := 75;
                        v_GaugeCleared := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 170;
                        v_transitioned := TRUE;
                    END_IF;
                75:
                    IF GaugeHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND v_RejectLatched THEN
                        v_nextState := 80;
                        v_GaugeReturned := TRUE;
                        v_transitioned := TRUE;
                    ELSIF GaugeHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND v_GaugeGood AND NOT v_RejectLatched THEN
                        v_nextState := 200;
                        v_GaugeReturned := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 175;
                        v_transitioned := TRUE;
                    END_IF;
                80:
                    IF ClampOpen AND NOT ClampClosed AND v_RejectLatched THEN
                        v_nextState := 91;
                        v_Retained := FALSE;
                        v_transitioned := TRUE;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_ProcessGood AND v_GaugeGood AND NOT v_RejectLatched AND v_SurfaceGood AND v_OpticalGood THEN
                        v_nextState := 90;
                        v_Retained := FALSE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 180;
                        v_transitioned := TRUE;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_nextState := 0;
                        v_transitioned := TRUE;
                    END_IF;
                91:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_nextState := 0;
                        v_transitioned := TRUE;
                    END_IF;
                200:
                    IF InspectBusy THEN
                        v_nextState := 205;
                        v_SurfaceStarted := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 300;
                        v_transitioned := TRUE;
                    END_IF;
                205:
                    IF InspectDone AND NOT InspectBusy AND (RaUm <= 0.4) AND (RzUm <= 2.5) THEN
                        v_nextState := 210;
                        v_SurfaceSeen := TRUE;
                        v_SurfaceGood := TRUE;
                        v_transitioned := TRUE;
                    ELSIF InspectDone AND NOT InspectBusy THEN
                        v_nextState := 210;
                        v_SurfaceSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 305;
                        v_transitioned := TRUE;
                    END_IF;
                210:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                        v_nextState := 220;
                        v_SurfaceCleared := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 310;
                        v_transitioned := TRUE;
                    END_IF;
                220:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND v_RejectLatched THEN
                        v_nextState := 80;
                        v_SurfaceReturned := TRUE;
                        v_transitioned := TRUE;
                    ELSIF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND v_SurfaceGood AND NOT v_RejectLatched THEN
                        v_nextState := 230;
                        v_SurfaceReturned := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 320;
                        v_transitioned := TRUE;
                    END_IF;
                230:
                    IF InspectBusy THEN
                        v_nextState := 235;
                        v_OpticalStarted := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 330;
                        v_transitioned := TRUE;
                    END_IF;
                235:
                    IF InspectDone AND NOT InspectBusy AND OpticalAccepted AND (MaxScratchWidthMm <= 0.2) AND (MaxPitAreaMm2 <= 0.05) THEN
                        v_nextState := 240;
                        v_OpticalSeen := TRUE;
                        v_OpticalGood := TRUE;
                        v_transitioned := TRUE;
                    ELSIF InspectDone AND NOT InspectBusy THEN
                        v_nextState := 240;
                        v_OpticalSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 335;
                        v_transitioned := TRUE;
                    END_IF;
                240:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                        v_nextState := 250;
                        v_OpticalCleared := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 340;
                        v_transitioned := TRUE;
                    END_IF;
                250:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome THEN
                        v_nextState := 80;
                        v_OpticalReturned := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_nextState := 999;
                        v_error := 350;
                        v_transitioned := TRUE;
                    END_IF;
            END_CASE;
        END_IF;
    END_IF;

    v_state := v_nextState;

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
    ClampCloseCmd := (((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 10)) OR ((v_state = 999) AND v_Retained AND NOT ClampOpen)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250));
    ClampOpenCmd := ((v_state = 80) AND ToolHome AND NOT ToolInBore AND AxisStopped AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND NOT CoolantFlow AND (CoolantMPa <= 0.1) AND (CoolantLpm <= 0.1) AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND HandlingPermission) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    CoolantCmd := ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50));
    DepressurizeRequest := (((v_state <> 15) AND (v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)));
    SpindleForwardPermit := (((v_state = 25) OR (v_state = 30) OR (v_state = 35)) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND ThroughHoleVerified AND ToolQualified AND HolderRunoutQualified AND AlignmentQualified AND FixtureQualified AND ExitClearanceVerified AND CoolantQualified AND FilterReady AND ChipExitClear AND GuardLocked AND CoolantFlow AND (CoolantMPa >= 0.3) AND (CoolantMPa <= 0.6) AND (CoolantLpm >= 3.0) AND (CoolantLpm <= 5.0) AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    FeedInPermit := ((v_state = 30) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND ThroughHoleVerified AND ToolQualified AND HolderRunoutQualified AND AlignmentQualified AND FixtureQualified AND ExitClearanceVerified AND CoolantQualified AND FilterReady AND ChipExitClear AND GuardLocked AND CoolantFlow AND (CoolantMPa >= 0.3) AND (CoolantMPa <= 0.6) AND (CoolantLpm >= 3.0) AND (CoolantLpm <= 5.0) AND SpindleAtSpeed AND NOT SpindleStopped AND CuttingDirection AND (SpindleRPM >= 800.0) AND (SpindleRPM <= 1000.0) AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    FeedOutPermit := ((v_state = 35) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND ThroughHoleVerified AND ToolQualified AND HolderRunoutQualified AND AlignmentQualified AND FixtureQualified AND ExitClearanceVerified AND CoolantQualified AND FilterReady AND ChipExitClear AND GuardLocked AND CoolantFlow AND (CoolantMPa >= 0.3) AND (CoolantMPa <= 0.6) AND (CoolantLpm >= 3.0) AND (CoolantLpm <= 5.0) AND SpindleAtSpeed AND NOT SpindleStopped AND CuttingDirection AND (SpindleRPM >= 800.0) AND (SpindleRPM <= 1000.0) AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    SpindleStopRequest := (((v_state <> 25) AND (v_state <> 30) AND (v_state <> 35)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)));
    MotionAbort := (v_state = 999);
    UnitExecute := ((v_state = 20) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND ThroughHoleVerified AND ToolQualified AND HolderRunoutQualified AND AlignmentQualified AND FixtureQualified AND ExitClearanceVerified AND CoolantQualified AND FilterReady AND ChipExitClear AND GuardLocked AND (PreBoreMinMm >= 9.7) AND (PreBoreMaxMm <= 9.85) AND (PreBoreMinMm <= PreBoreMaxMm) AND ToolHome AND NOT ToolInBore AND AxisStopped AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND CoolantFlow AND (CoolantMPa >= 0.3) AND (CoolantMPa <= 0.6) AND (CoolantLpm >= 3.0) AND (CoolantLpm <= 5.0) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    UnitAck := (v_state = 50);
    UnitAbort := (v_state = 999);
    CleanBoreRequest := (v_state = 55) AND ToolHome AND NOT ToolInBore AND AxisStopped AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND NOT CoolantFlow AND (CoolantMPa <= 0.1) AND (CoolantLpm <= 0.1) AND PressureReleased;
    GaugeExecute := ((v_state = 60) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ToolHome AND NOT ToolInBore AND AxisStopped AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND NOT CoolantFlow AND (CoolantMPa <= 0.1) AND (CoolantLpm <= 0.1) AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND BoreCleanVerified AND GaugeCalibrated) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    GaugeAck := (v_state = 70);
    GaugeAbort := (v_state = 999);
    RequestedRecipe := 87;
    GaugeRequestedRecipe := 88;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := v_RejectLatched OR ((v_state = 999) AND v_CycleStarted);
    UnloadPermit := (((v_state = 90) OR (v_state = 91)) AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT ToolInBore AND AxisStopped AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND NOT CoolantFlow AND (CoolantMPa <= 0.1) AND (CoolantLpm <= 0.1) AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND HandlingPermission) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    InspectExecute := ((v_state = 200) OR (v_state = 230)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND GuardLocked AND ToolHome AND NOT ToolInBore AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND AxisStopped AND GaugeHome AND NOT CoolantFlow AND (CoolantMPa <= 0.1) AND (CoolantLpm <= 0.1) AND PressureReleased AND BoreCleanVerified AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectCalibrationValid AND BoreDatumQualified AND InspectAccessQualified AND BoreCleanDryVerified AND (BoreTempC >= 15.0) AND (BoreTempC <= 30.0) AND ((v_state <> 230) OR (OpticalMethodQualified AND OpticalCalibrationValid AND WindowCleanVerified AND LightingVerified));
    InspectAck := ((v_state = 210) OR (v_state = 240));
    InspectAbort := (v_state = 999);
    InspectRequestedRecipe := 89;
    IF (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250) THEN
        InspectRequestedFeature := 2;
    ELSE
        InspectRequestedFeature := 1;
    END_IF;
END_FUNCTION_BLOCK