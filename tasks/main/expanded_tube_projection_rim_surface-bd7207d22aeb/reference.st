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
        TubePrepared : BOOL;
        SheetPrepared : BOOL;
        ExpanderQualified : BOOL;
        DepthStopQualified : BOOL;
        CouponQualified : BOOL;
        CalibrationValid : BOOL;
        AntiRotationVerified : BOOL;
        LubricantFlow : BOOL;
        ToolHome : BOOL;
        CollarSeated : BOOL;
        MandrelReleased : BOOL;
        RollersCollapsed : BOOL;
        SpindleStopped : BOOL;
        ForwardRunning : BOOL;
        ReverseRunning : BOOL;
        DriveReady : BOOL;
        DriveAlarm : BOOL;
        UnitReady : BOOL;
        UnitBusy : BOOL;
        UnitDone : BOOL;
        UnitAlarm : BOOL;
        RecordComplete : BOOL;
        RecordAccepted : BOOL;
        TorqueCutoffReached : BOOL;
        GaugeReady : BOOL;
        GaugeBusy : BOOL;
        GaugeDone : BOOL;
        GaugeAlarm : BOOL;
        GaugeHome : BOOL;
        GaugeRecordComplete : BOOL;
        GaugeCoverageComplete : BOOL;
        GaugeCalibrationValid : BOOL;
        BoreCleanVerified : BOOL;
        HandlingPermission : BOOL;
        ResultRecipe : DINT;
        ResultStep : DINT;
        GaugeRecipe : DINT;
        InsertionDepthMm : REAL;
        SpeedRPM : REAL;
        LiveTorqueNm : REAL;
        PeakTorqueNm : REAL;
        MandrelTravelMm : REAL;
        GaugeMinIDMm : REAL;
        GaugeMaxIDMm : REAL;
        InspectReady : BOOL;
        InspectBusy : BOOL;
        InspectDone : BOOL;
        InspectAlarm : BOOL;
        InspectHeadHome : BOOL;
        InspectMethodQualified : BOOL;
        InspectCalibrationValid : BOOL;
        FaceDatumQualified : BOOL;
        InspectAccessQualified : BOOL;
        InspectClean : BOOL;
        InspectRecordComplete : BOOL;
        ProjectionCoverageComplete : BOOL;
        RimCoverageComplete : BOOL;
        RimSurfaceAccepted : BOOL;
        InspectRecipe : DINT;
        InspectFeature : DINT;
        MinProjectionMm : REAL;
        MaxProjectionMm : REAL;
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
        UnitExecute : BOOL;
        UnitAck : BOOL;
        UnitAbort : BOOL;
        StopDriveCmd : BOOL;
        GaugeExecute : BOOL;
        GaugeAck : BOOL;
        GaugeAbort : BOOL;
        ProcessOK : BOOL;
        ProcessNOK : BOOL;
        Quarantine : BOOL;
        UnloadPermit : BOOL;
        RequestedStep : DINT;
        RequestedRecipe : DINT;
        GaugeRequestedRecipe : DINT;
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
        v_realMax : REAL;
        v_realMin : REAL;
        v_Retained : BOOL;
        v_InsertStarted : BOOL;
        v_InsertSeen : BOOL;
        v_InsertCleared : BOOL;
        v_SeatedVerified : BOOL;
        v_RollStarted : BOOL;
        v_RollSeen : BOOL;
        v_RollGood : BOOL;
        v_RollCleared : BOOL;
        v_StoppedVerified : BOOL;
        v_ReverseStarted : BOOL;
        v_ReverseSeen : BOOL;
        v_ReverseCleared : BOOL;
        v_Returned : BOOL;
        v_GaugeStarted : BOOL;
        v_GaugeSeen : BOOL;
        v_GaugeGood : BOOL;
        v_GaugeCleared : BOOL;
        v_GaugeReturned : BOOL;
        v_ReleaseVerified : BOOL;
        v_RejectLatched : BOOL;
        v_ProjectionStarted : BOOL;
        v_ProjectionSeen : BOOL;
        v_ProjectionGood : BOOL;
        v_ProjectionCleared : BOOL;
        v_ProjectionReturned : BOOL;
        v_RimStarted : BOOL;
        v_RimSeen : BOOL;
        v_RimGood : BOOL;
        v_RimCleared : BOOL;
        v_RimReturned : BOOL;
        fb_edge : User_RisingEdge;
    END_VAR

    v_realMax := 3.4028234663852886e38;
    v_realMin := -3.4028234663852886e38;
    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;
    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND DriveReady AND NOT DriveAlarm AND NOT UnitAlarm AND NOT GaugeAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT CollarSeated AND MandrelReleased AND RollersCollapsed AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND (SpeedRPM <= 1.0) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND NOT LubricantFlow AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND NOT InspectAlarm)
            AND (InsertionDepthMm = InsertionDepthMm AND (InsertionDepthMm <= v_realMax) AND (InsertionDepthMm >= v_realMin))
            AND (SpeedRPM = SpeedRPM AND (SpeedRPM <= v_realMax) AND (SpeedRPM >= v_realMin))
            AND (LiveTorqueNm = LiveTorqueNm AND (LiveTorqueNm <= v_realMax) AND (LiveTorqueNm >= v_realMin))
            AND (PeakTorqueNm = PeakTorqueNm AND (PeakTorqueNm <= v_realMax) AND (PeakTorqueNm >= v_realMin))
            AND (MandrelTravelMm = MandrelTravelMm AND (MandrelTravelMm <= v_realMax) AND (MandrelTravelMm >= v_realMin))
            AND (GaugeMinIDMm = GaugeMinIDMm AND (GaugeMinIDMm <= v_realMax) AND (GaugeMinIDMm >= v_realMin))
            AND (GaugeMaxIDMm = GaugeMaxIDMm AND (GaugeMaxIDMm <= v_realMax) AND (GaugeMaxIDMm >= v_realMin))
            AND (MinProjectionMm = MinProjectionMm AND (MinProjectionMm <= v_realMax) AND (MinProjectionMm >= v_realMin))
            AND (MaxProjectionMm = MaxProjectionMm AND (MaxProjectionMm <= v_realMax) AND (MaxProjectionMm >= v_realMin));
        IF ResetCmd AND v_resetGuard THEN
            v_Retained := FALSE;
            v_InsertStarted := FALSE;
            v_InsertSeen := FALSE;
            v_InsertCleared := FALSE;
            v_SeatedVerified := FALSE;
            v_RollStarted := FALSE;
            v_RollSeen := FALSE;
            v_RollGood := FALSE;
            v_RollCleared := FALSE;
            v_StoppedVerified := FALSE;
            v_ReverseStarted := FALSE;
            v_ReverseSeen := FALSE;
            v_ReverseCleared := FALSE;
            v_Returned := FALSE;
            v_GaugeStarted := FALSE;
            v_GaugeSeen := FALSE;
            v_GaugeGood := FALSE;
            v_GaugeCleared := FALSE;
            v_GaugeReturned := FALSE;
            v_ReleaseVerified := FALSE;
            v_RejectLatched := FALSE;
            v_ProjectionStarted := FALSE;
            v_ProjectionSeen := FALSE;
            v_ProjectionGood := FALSE;
            v_ProjectionCleared := FALSE;
            v_ProjectionReturned := FALSE;
            v_RimStarted := FALSE;
            v_RimSeen := FALSE;
            v_RimGood := FALSE;
            v_RimCleared := FALSE;
            v_RimReturned := FALSE;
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
        ELSIF NOT (InsertionDepthMm = InsertionDepthMm AND (InsertionDepthMm <= v_realMax) AND (InsertionDepthMm >= v_realMin)) THEN
            v_error := 900;
            v_state := 999;
        ELSIF NOT (SpeedRPM = SpeedRPM AND (SpeedRPM <= v_realMax) AND (SpeedRPM >= v_realMin)) THEN
            v_error := 901;
            v_state := 999;
        ELSIF NOT (LiveTorqueNm = LiveTorqueNm AND (LiveTorqueNm <= v_realMax) AND (LiveTorqueNm >= v_realMin)) THEN
            v_error := 902;
            v_state := 999;
        ELSIF NOT (PeakTorqueNm = PeakTorqueNm AND (PeakTorqueNm <= v_realMax) AND (PeakTorqueNm >= v_realMin)) THEN
            v_error := 903;
            v_state := 999;
        ELSIF NOT (MandrelTravelMm = MandrelTravelMm AND (MandrelTravelMm <= v_realMax) AND (MandrelTravelMm >= v_realMin)) THEN
            v_error := 904;
            v_state := 999;
        ELSIF NOT (GaugeMinIDMm = GaugeMinIDMm AND (GaugeMinIDMm <= v_realMax) AND (GaugeMinIDMm >= v_realMin)) THEN
            v_error := 905;
            v_state := 999;
        ELSIF NOT (GaugeMaxIDMm = GaugeMaxIDMm AND (GaugeMaxIDMm <= v_realMax) AND (GaugeMaxIDMm >= v_realMin)) THEN
            v_error := 906;
            v_state := 999;
        ELSIF NOT (MinProjectionMm = MinProjectionMm AND (MinProjectionMm <= v_realMax) AND (MinProjectionMm >= v_realMin)) THEN
            v_error := 907;
            v_state := 999;
        ELSIF NOT (MaxProjectionMm = MaxProjectionMm AND (MaxProjectionMm <= v_realMax) AND (MaxProjectionMm >= v_realMin)) THEN
            v_error := 908;
            v_state := 999;
        ELSIF (NOT DriveReady) OR DriveAlarm OR UnitAlarm OR GaugeAlarm THEN
            v_error := 5;
            v_state := 999;
        ELSIF (ClampOpen AND ClampClosed) OR (UnitBusy AND UnitDone) OR (GaugeBusy AND GaugeDone) OR (ToolHome AND CollarSeated) OR (ForwardRunning AND ReverseRunning) OR (SpindleStopped AND (ForwardRunning OR ReverseRunning OR (SpeedRPM > 1.0))) THEN
            v_error := 6;
            v_state := 999;
        ELSIF (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 38) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 73) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) OR (v_state = 95))) AND (NOT WorkpiecePresent OR NOT (TubePrepared AND SheetPrepared AND ExpanderQualified AND DepthStopQualified AND CouponQualified AND CalibrationValid AND GaugeCalibrationValid)) THEN
            v_error := 7;
            v_state := 999;
        ELSIF (((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 38) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 73) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88))) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND AntiRotationVerified) THEN
            v_error := 8;
            v_state := 999;
        ELSIF (((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 38) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72))) AND NOT LubricantFlow THEN
            v_error := 9;
            v_state := 999;
        ELSIF UnitBusy AND ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70)) THEN
            v_error := 10;
            v_state := 999;
        ELSIF UnitDone AND ((v_state <> 30) AND (v_state <> 35) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 65) AND (v_state <> 70)) THEN
            v_error := 11;
            v_state := 999;
        ELSIF (((v_state = 30) OR (v_state = 45) OR (v_state = 65)) AND (NOT UnitBusy) AND (NOT UnitDone)) THEN
            v_error := 12;
            v_state := 999;
        ELSIF UnitDone AND (NOT RecordComplete OR (ResultRecipe <> 70)) THEN
            v_error := 13;
            v_state := 999;
        ELSIF UnitDone AND ((((v_state = 30) OR (v_state = 35)) AND (ResultStep <> 1)) OR (((v_state = 45) OR (v_state = 50)) AND (ResultStep <> 2)) OR (((v_state = 65) OR (v_state = 70)) AND (ResultStep <> 3))) THEN
            v_error := 14;
            v_state := 999;
        ELSIF (((v_state = 30) OR (v_state = 35) OR (v_state = 65) OR (v_state = 70)) AND UnitDone AND (NOT RecordAccepted)) THEN
            v_error := 15;
            v_state := 999;
        ELSIF ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
            v_error := 16;
            v_state := 999;
        ELSIF (ForwardRunning AND ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 999))) OR (ReverseRunning AND ((v_state <> 60) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 72) AND (v_state <> 999))) THEN
            v_error := 17;
            v_state := 999;
        ELSIF (((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 38) OR (v_state = 55) OR (v_state = 73) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) OR (v_state = 95) OR (v_state = 90) OR (v_state = 91))) AND NOT (SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND (SpeedRPM <= 1.0)) THEN
            v_error := 18;
            v_state := 999;
        ELSIF (((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55))) AND NOT (CollarSeated AND NOT ToolHome AND (InsertionDepthMm >= 20.0) AND (InsertionDepthMm <= 20.2)) THEN
            v_error := 19;
            v_state := 999;
        ELSIF (((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 73) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) OR (v_state = 95) OR (v_state = 90) OR (v_state = 91))) AND NOT (ToolHome AND NOT CollarSeated AND MandrelReleased AND RollersCollapsed AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND (SpeedRPM <= 1.0)) THEN
            v_error := 20;
            v_state := 999;
        ELSIF (GaugeBusy AND ((v_state <> 75) AND (v_state <> 80) AND (v_state <> 85))) OR (GaugeDone AND ((v_state <> 80) AND (v_state <> 85))) THEN
            v_error := 21;
            v_state := 999;
        ELSIF (v_state = 80) AND (NOT GaugeBusy) AND (NOT GaugeDone) THEN
            v_error := 22;
            v_state := 999;
        ELSIF GaugeDone AND (NOT GaugeRecordComplete OR NOT GaugeCoverageComplete OR (GaugeRecipe <> 71)) THEN
            v_error := 23;
            v_state := 999;
        ELSIF ((v_state <> 75) AND (v_state <> 80) AND (v_state <> 85) AND (v_state <> 88) AND (v_state <> 999)) AND NOT (GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome) THEN
            v_error := 24;
            v_state := 999;
        ELSIF (((v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88)) AND ((NOT BoreCleanVerified) OR LubricantFlow)) THEN
            v_error := 25;
            v_state := 999;
        ELSIF (InsertionDepthMm < 0.0) OR (InsertionDepthMm > 21.0) OR (SpeedRPM < 0.0) OR (SpeedRPM > 1000.0) OR (LiveTorqueNm < 0.0) OR (LiveTorqueNm > 16.0) OR (PeakTorqueNm < 0.0) OR (PeakTorqueNm > 16.0) OR (MandrelTravelMm < 0.0) OR (MandrelTravelMm > 9.0) OR (GaugeMinIDMm < 15.0) OR (GaugeMaxIDMm > 17.0) OR (GaugeMinIDMm > GaugeMaxIDMm) THEN
            v_error := 26;
            v_state := 999;
        ELSIF InspectAlarm THEN
            v_error := 700;
            v_state := 999;
        ELSIF InspectBusy AND InspectDone THEN
            v_error := 701;
            v_state := 999;
        ELSIF InspectBusy AND ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 230) AND (v_state <> 235) AND (v_state <> 240)) THEN
            v_error := 702;
            v_state := 999;
        ELSIF InspectDone AND ((v_state <> 205) AND (v_state <> 210) AND (v_state <> 235) AND (v_state <> 240)) THEN
            v_error := 703;
            v_state := 999;
        ELSIF (((v_state = 205) OR (v_state = 235)) AND (NOT InspectBusy) AND (NOT InspectDone)) THEN
            v_error := 704;
            v_state := 999;
        ELSIF InspectDone AND (NOT InspectRecordComplete OR (InspectRecipe <> 73)) THEN
            v_error := 705;
            v_state := 999;
        ELSIF InspectDone AND ((((v_state = 205) OR (v_state = 210)) AND ((InspectFeature <> 1) OR NOT ProjectionCoverageComplete)) OR (((v_state = 235) OR (v_state = 240)) AND ((InspectFeature <> 2) OR NOT RimCoverageComplete))) THEN
            v_error := 706;
            v_state := 999;
        ELSIF (((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250))) AND (NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND AntiRotationVerified) OR NOT (ToolHome AND NOT CollarSeated AND MandrelReleased AND RollersCollapsed AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND (SpeedRPM <= 1.0) AND NOT LubricantFlow) OR NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) OR NOT (GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome) OR NOT (TubePrepared AND SheetPrepared AND ExpanderQualified AND DepthStopQualified AND CouponQualified AND CalibrationValid AND GaugeCalibrationValid) OR NOT (InspectMethodQualified AND InspectCalibrationValid AND FaceDatumQualified AND InspectAccessQualified) OR NOT InspectClean) THEN
            v_error := 707;
            v_state := 999;
        ELSIF ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 220) AND (v_state <> 230) AND (v_state <> 235) AND (v_state <> 240) AND (v_state <> 250) AND (v_state <> 999)) AND NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome) THEN
            v_error := 708;
            v_state := 999;
        ELSIF (MinProjectionMm < -5.0) OR (MaxProjectionMm > 20.0) OR (MinProjectionMm > MaxProjectionMm) THEN
            v_error := 709;
            v_state := 999;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND TubePrepared AND SheetPrepared AND ExpanderQualified AND DepthStopQualified AND CouponQualified AND CalibrationValid AND GaugeCalibrationValid AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND ToolHome AND NOT CollarSeated AND MandrelReleased AND RollersCollapsed AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND (SpeedRPM <= 1.0) AND NOT LubricantFlow AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectCalibrationValid AND FaceDatumQualified AND InspectAccessQualified THEN
                        v_Retained := FALSE;
                        v_InsertStarted := FALSE;
                        v_InsertSeen := FALSE;
                        v_InsertCleared := FALSE;
                        v_SeatedVerified := FALSE;
                        v_RollStarted := FALSE;
                        v_RollSeen := FALSE;
                        v_RollGood := FALSE;
                        v_RollCleared := FALSE;
                        v_StoppedVerified := FALSE;
                        v_ReverseStarted := FALSE;
                        v_ReverseSeen := FALSE;
                        v_ReverseCleared := FALSE;
                        v_Returned := FALSE;
                        v_GaugeStarted := FALSE;
                        v_GaugeSeen := FALSE;
                        v_GaugeGood := FALSE;
                        v_GaugeCleared := FALSE;
                        v_GaugeReturned := FALSE;
                        v_ReleaseVerified := FALSE;
                        v_RejectLatched := FALSE;
                        v_ProjectionStarted := FALSE;
                        v_ProjectionSeen := FALSE;
                        v_ProjectionGood := FALSE;
                        v_ProjectionCleared := FALSE;
                        v_ProjectionReturned := FALSE;
                        v_RimStarted := FALSE;
                        v_RimSeen := FALSE;
                        v_RimGood := FALSE;
                        v_RimCleared := FALSE;
                        v_RimReturned := FALSE;
                        v_state := 10;
                    END_IF;
                10:
                    IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND AntiRotationVerified THEN
                        v_Retained := TRUE;
                        v_state := 20;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 110;
                        v_state := 999;
                    END_IF;
                20:
                    IF LubricantFlow THEN
                        v_state := 25;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 120;
                        v_state := 999;
                    END_IF;
                25:
                    IF UnitBusy THEN
                        v_InsertStarted := TRUE;
                        v_state := 30;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 125;
                        v_state := 999;
                    END_IF;
                30:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted THEN
                        v_InsertSeen := TRUE;
                        v_state := 35;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 130;
                        v_state := 999;
                    END_IF;
                35:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_InsertCleared := TRUE;
                        v_state := 38;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 135;
                        v_state := 999;
                    END_IF;
                38:
                    IF CollarSeated AND NOT ToolHome AND (InsertionDepthMm >= 20.0) AND (InsertionDepthMm <= 20.2) AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND (SpeedRPM <= 1.0) THEN
                        v_SeatedVerified := TRUE;
                        v_state := 40;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 138;
                        v_state := 999;
                    END_IF;
                40:
                    IF UnitBusy THEN
                        v_RollStarted := TRUE;
                        v_state := 45;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 140;
                        v_state := 999;
                    END_IF;
                45:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted AND TorqueCutoffReached AND (PeakTorqueNm >= 8.0) AND (PeakTorqueNm <= 10.0) AND (MandrelTravelMm >= 5.0) AND (MandrelTravelMm <= 7.0) THEN
                        v_RollSeen := TRUE;
                        v_RollGood := TRUE;
                        v_state := 50;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_RollSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_state := 50;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 145;
                        v_state := 999;
                    END_IF;
                50:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND (SpeedRPM <= 1.0) THEN
                        v_RollCleared := TRUE;
                        v_state := 55;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 150;
                        v_state := 999;
                    END_IF;
                55:
                    IF SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND (SpeedRPM <= 1.0) THEN
                        v_StoppedVerified := TRUE;
                        v_state := 60;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 155;
                        v_state := 999;
                    END_IF;
                60:
                    IF UnitBusy THEN
                        v_ReverseStarted := TRUE;
                        v_state := 65;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 160;
                        v_state := 999;
                    END_IF;
                65:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted THEN
                        v_ReverseSeen := TRUE;
                        v_state := 70;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 165;
                        v_state := 999;
                    END_IF;
                70:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_ReverseCleared := TRUE;
                        v_state := 72;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 170;
                        v_state := 999;
                    END_IF;
                72:
                    IF ToolHome AND NOT CollarSeated AND MandrelReleased AND RollersCollapsed AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND (SpeedRPM <= 1.0) THEN
                        v_Returned := TRUE;
                        v_state := 73;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 172;
                        v_state := 999;
                    END_IF;
                73:
                    IF NOT LubricantFlow AND v_RejectLatched THEN
                        v_ReleaseVerified := TRUE;
                        v_state := 95;
                    ELSIF NOT LubricantFlow AND v_RollGood AND NOT v_RejectLatched THEN
                        v_state := 75;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 173;
                        v_state := 999;
                    END_IF;
                75:
                    IF GaugeBusy THEN
                        v_GaugeStarted := TRUE;
                        v_state := 80;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 175;
                        v_state := 999;
                    END_IF;
                80:
                    IF GaugeDone AND NOT GaugeBusy AND (GaugeMinIDMm >= 16.04) AND (GaugeMaxIDMm <= 16.08) THEN
                        v_GaugeSeen := TRUE;
                        v_GaugeGood := TRUE;
                        v_state := 85;
                    ELSIF GaugeDone AND NOT GaugeBusy THEN
                        v_GaugeSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_state := 85;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 180;
                        v_state := 999;
                    END_IF;
                85:
                    IF GaugeReady AND NOT GaugeBusy AND NOT GaugeDone THEN
                        v_GaugeCleared := TRUE;
                        v_state := 88;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 185;
                        v_state := 999;
                    END_IF;
                88:
                    IF GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND v_RejectLatched THEN
                        v_GaugeReturned := TRUE;
                        v_ReleaseVerified := TRUE;
                        v_state := 95;
                    ELSIF GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND v_GaugeGood AND NOT v_RejectLatched THEN
                        v_GaugeReturned := TRUE;
                        v_state := 200;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 188;
                        v_state := 999;
                    END_IF;
                95:
                    IF ClampOpen AND NOT ClampClosed AND v_RejectLatched THEN
                        v_Retained := FALSE;
                        v_state := 91;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_RollGood AND v_GaugeGood AND NOT v_RejectLatched AND v_ProjectionGood AND v_RimGood THEN
                        v_Retained := FALSE;
                        v_state := 90;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 195;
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
                200:
                    IF InspectBusy THEN
                        v_ProjectionStarted := TRUE;
                        v_state := 205;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 300;
                        v_state := 999;
                    END_IF;
                205:
                    IF InspectDone AND NOT InspectBusy AND (MinProjectionMm >= 2.8) AND (MaxProjectionMm <= 3.2) THEN
                        v_ProjectionSeen := TRUE;
                        v_ProjectionGood := TRUE;
                        v_state := 210;
                    ELSIF InspectDone AND NOT InspectBusy THEN
                        v_ProjectionSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_state := 210;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 305;
                        v_state := 999;
                    END_IF;
                210:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                        v_ProjectionCleared := TRUE;
                        v_state := 220;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 310;
                        v_state := 999;
                    END_IF;
                220:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND v_RejectLatched THEN
                        v_ProjectionReturned := TRUE;
                        v_ReleaseVerified := TRUE;
                        v_state := 95;
                    ELSIF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND v_ProjectionGood AND NOT v_RejectLatched THEN
                        v_ProjectionReturned := TRUE;
                        v_state := 230;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 320;
                        v_state := 999;
                    END_IF;
                230:
                    IF InspectBusy THEN
                        v_RimStarted := TRUE;
                        v_state := 235;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 330;
                        v_state := 999;
                    END_IF;
                235:
                    IF InspectDone AND NOT InspectBusy AND RimSurfaceAccepted THEN
                        v_RimSeen := TRUE;
                        v_RimGood := TRUE;
                        v_state := 240;
                    ELSIF InspectDone AND NOT InspectBusy THEN
                        v_RimSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_state := 240;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 335;
                        v_state := 999;
                    END_IF;
                240:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                        v_RimCleared := TRUE;
                        v_state := 250;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 340;
                        v_state := 999;
                    END_IF;
                250:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome THEN
                        v_RimReturned := TRUE;
                        v_ReleaseVerified := TRUE;
                        v_state := 95;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 350;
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
    ClampCloseCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 38) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 73) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88)) OR ((v_state = 999) AND v_Retained AND NOT ClampOpen)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250));
    ClampOpenCmd := (v_state = 95) AND ToolHome AND NOT CollarSeated AND MandrelReleased AND RollersCollapsed AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND (SpeedRPM <= 1.0) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND NOT LubricantFlow AND HandlingPermission AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    LubricantCmd := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 38) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72));
    UnitExecute := (((v_state = 25) OR (v_state = 40) OR (v_state = 60)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND AntiRotationVerified AND TubePrepared AND SheetPrepared AND ExpanderQualified AND DepthStopQualified AND CouponQualified AND CalibrationValid AND GaugeCalibrationValid AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND LubricantFlow AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND (SpeedRPM <= 1.0) AND ((v_state <> 25) OR (ToolHome AND NOT CollarSeated AND MandrelReleased AND RollersCollapsed AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND (SpeedRPM <= 1.0))) AND ((v_state <> 40) OR (CollarSeated AND NOT ToolHome AND (InsertionDepthMm >= 20.0) AND (InsertionDepthMm <= 20.2))) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome);
    UnitAck := ((v_state = 35) OR (v_state = 70)) OR ((v_state = 50) AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND (SpeedRPM <= 1.0));
    UnitAbort := (v_state = 999);
    StopDriveCmd := ((v_state = 50) OR (v_state = 55) OR (v_state = 72) OR (v_state = 73) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) OR (v_state = 95) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250));
    GaugeExecute := (v_state = 75) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND AntiRotationVerified AND ToolHome AND NOT CollarSeated AND MandrelReleased AND RollersCollapsed AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND (SpeedRPM <= 1.0) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND BoreCleanVerified AND NOT LubricantFlow AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    GaugeAck := (v_state = 85);
    GaugeAbort := (v_state = 999);
    IF (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 38) THEN
        RequestedStep := 1;
    ELSIF (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) THEN
        RequestedStep := 2;
    ELSIF (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) THEN
        RequestedStep := 3;
    ELSE
        RequestedStep := 0;
    END_IF;
    RequestedRecipe := 70;
    GaugeRequestedRecipe := 71;
    ProcessOK := (v_state = 90);
    ProcessNOK := (v_state = 91);
    Quarantine := v_RejectLatched OR ((v_state = 999) AND v_RollStarted);
    UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND ToolHome AND NOT CollarSeated AND MandrelReleased AND RollersCollapsed AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND (SpeedRPM <= 1.0) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND ClampOpen AND NOT ClampClosed AND NOT LubricantFlow AND HandlingPermission AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
    InspectExecute := ((v_state = 200) OR (v_state = 230)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND AntiRotationVerified AND ToolHome AND NOT CollarSeated AND MandrelReleased AND RollersCollapsed AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND (SpeedRPM <= 1.0) AND NOT LubricantFlow AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND TubePrepared AND SheetPrepared AND ExpanderQualified AND DepthStopQualified AND CouponQualified AND CalibrationValid AND GaugeCalibrationValid AND InspectMethodQualified AND InspectCalibrationValid AND FaceDatumQualified AND InspectAccessQualified AND InspectClean;
    InspectAck := ((v_state = 210) OR (v_state = 240));
    InspectAbort := (v_state = 999);
    InspectRequestedRecipe := 73;
    IF (v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) THEN
        InspectRequestedFeature := 1;
    ELSIF (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250) THEN
        InspectRequestedFeature := 2;
    ELSE
        InspectRequestedFeature := 0;
    END_IF;
END_FUNCTION_BLOCK