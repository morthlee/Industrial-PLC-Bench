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
        BlankPrepared : BOOL;
        MaterialQualified : BOOL;
        FixtureQualified : BOOL;
        StackQualified : BOOL;
        MatchedTooling : BOOL;
        MandrelWearChecked : BOOL;
        NosecapQualified : BOOL;
        ProcedureQualified : BOOL;
        GuardLocked : BOOL;
        DriveReady : BOOL;
        DriveAlarm : BOOL;
        ToolHome : BOOL;
        NoseSeated : BOOL;
        AxisStopped : BOOL;
        MandrelForward : BOOL;
        MandrelRetracted : BOOL;
        SleeveOnMandrel : BOOL;
        SleeveInHole : BOOL;
        SleeveUnused : BOOL;
        SleeveCodeMatched : BOOL;
        DryFilmVerified : BOOL;
        SleeveGone : BOOL;
        DisposalVerified : BOOL;
        EjectorHome : BOOL;
        UnitReady : BOOL;
        UnitBusy : BOOL;
        UnitDone : BOOL;
        UnitAlarm : BOOL;
        RecordComplete : BOOL;
        RecordAccepted : BOOL;
        FullStrokeRecorded : BOOL;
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
        LiveForceKN : REAL;
        HydraulicMPa : REAL;
        PeakPullForceKN : REAL;
        PullStrokeMm : REAL;
        GaugeMinMm : REAL;
        GaugeMaxMm : REAL;
        ResultRecipe : DINT;
        GaugeRecipe : DINT;
        GaugeFeature : DINT;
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
        MandrelExtendCmd : BOOL;
        SleeveLoadCmd : BOOL;
        ToolInsertCmd : BOOL;
        ToolReturnCmd : BOOL;
        UnitExecute : BOOL;
        UnitAck : BOOL;
        UnitAbort : BOOL;
        DepressurizeRequest : BOOL;
        SleeveEjectCmd : BOOL;
        EjectorReturnCmd : BOOL;
        GaugeExecute : BOOL;
        GaugeAck : BOOL;
        GaugeAbort : BOOL;
        MotionAbort : BOOL;
        QualityOK : BOOL;
        QualityNOK : BOOL;
        Quarantine : BOOL;
        UnloadPermit : BOOL;
        RequestedRecipe : DINT;
        GaugeRequestedRecipe : DINT;
        GaugeRequestedFeature : DINT;
    END_VAR
    VAR
        v_state : DINT;
        v_elapsedMs : DINT;
        v_goodCount : DINT;
        v_rejectCount : DINT;
        v_error : DINT;
        v_startEdge : BOOL;
        v_oldState : DINT;
        v_resetGuard : BOOL;
        v_recovered : BOOL;
        v_faulted : BOOL;
        v_faultCode : DINT;
        v_transitioned : BOOL;
        v_goto : DINT;
        v_Retained : BOOL;
        v_PreStarted : BOOL;
        v_PreSeen : BOOL;
        v_PreGood : BOOL;
        v_PreCleared : BOOL;
        v_PreReturned : BOOL;
        v_SleeveLoaded : BOOL;
        v_Inserted : BOOL;
        v_PullStarted : BOOL;
        v_RecordSeen : BOOL;
        v_PullGood : BOOL;
        v_Unloaded : BOOL;
        v_RecordCleared : BOOL;
        v_ToolReturned : BOOL;
        v_SleeveDisposed : BOOL;
        v_PostStarted : BOOL;
        v_PostSeen : BOOL;
        v_PostGood : BOOL;
        v_PostCleared : BOOL;
        v_PostReturned : BOOL;
        v_RejectLatched : BOOL;
        fb_edge : User_RisingEdge;
    END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_resetGuard := SafetyOK AND DriveReady AND NOT DriveAlarm AND NOT UnitAlarm AND NOT GaugeAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT NoseSeated AND AxisStopped AND (LiveForceKN <= 0.1) AND (HydraulicMPa <= 0.1) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND NOT SleeveOnMandrel AND NOT SleeveInHole AND SleeveGone AND EjectorHome AND (LiveForceKN = LiveForceKN) AND (LiveForceKN <= 3.4028234663852886e38) AND (LiveForceKN >= -3.4028234663852886e38) AND (HydraulicMPa = HydraulicMPa) AND (HydraulicMPa <= 3.4028234663852886e38) AND (HydraulicMPa >= -3.4028234663852886e38) AND (PeakPullForceKN = PeakPullForceKN) AND (PeakPullForceKN <= 3.4028234663852886e38) AND (PeakPullForceKN >= -3.4028234663852886e38) AND (PullStrokeMm = PullStrokeMm) AND (PullStrokeMm <= 3.4028234663852886e38) AND (PullStrokeMm >= -3.4028234663852886e38) AND (GaugeMinMm = GaugeMinMm) AND (GaugeMinMm <= 3.4028234663852886e38) AND (GaugeMinMm >= -3.4028234663852886e38) AND (GaugeMaxMm = GaugeMaxMm) AND (GaugeMaxMm <= 3.4028234663852886e38) AND (GaugeMaxMm >= -3.4028234663852886e38);

    v_recovered := FALSE;
    v_faulted := FALSE;
    v_faultCode := 0;
    v_transitioned := FALSE;
    v_goto := v_state;

    IF v_state = 999 THEN
        IF ResetCmd AND v_resetGuard THEN
            v_Retained := FALSE;
            v_PreStarted := FALSE;
            v_PreSeen := FALSE;
            v_PreGood := FALSE;
            v_PreCleared := FALSE;
            v_PreReturned := FALSE;
            v_SleeveLoaded := FALSE;
            v_Inserted := FALSE;
            v_PullStarted := FALSE;
            v_RecordSeen := FALSE;
            v_PullGood := FALSE;
            v_Unloaded := FALSE;
            v_RecordCleared := FALSE;
            v_ToolReturned := FALSE;
            v_SleeveDisposed := FALSE;
            v_PostStarted := FALSE;
            v_PostSeen := FALSE;
            v_PostGood := FALSE;
            v_PostCleared := FALSE;
            v_PostReturned := FALSE;
            v_RejectLatched := FALSE;
            v_error := 0;
            v_state := 0;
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
        ELSIF NOT (LiveForceKN = LiveForceKN) OR (LiveForceKN > 3.4028234663852886e38) OR (LiveForceKN < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 900;
        ELSIF NOT (HydraulicMPa = HydraulicMPa) OR (HydraulicMPa > 3.4028234663852886e38) OR (HydraulicMPa < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 901;
        ELSIF NOT (PeakPullForceKN = PeakPullForceKN) OR (PeakPullForceKN > 3.4028234663852886e38) OR (PeakPullForceKN < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 902;
        ELSIF NOT (PullStrokeMm = PullStrokeMm) OR (PullStrokeMm > 3.4028234663852886e38) OR (PullStrokeMm < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 903;
        ELSIF NOT (GaugeMinMm = GaugeMinMm) OR (GaugeMinMm > 3.4028234663852886e38) OR (GaugeMinMm < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 904;
        ELSIF NOT (GaugeMaxMm = GaugeMaxMm) OR (GaugeMaxMm > 3.4028234663852886e38) OR (GaugeMaxMm < -3.4028234663852886e38) THEN
            v_faulted := TRUE;
            v_faultCode := 905;
        ELSIF (NOT DriveReady) OR DriveAlarm OR UnitAlarm OR GaugeAlarm THEN
            v_faulted := TRUE;
            v_faultCode := 5;
        ELSIF (ClampOpen AND ClampClosed) OR (ToolHome AND NoseSeated) OR (MandrelForward AND MandrelRetracted) OR (UnitBusy AND UnitDone) OR (GaugeBusy AND GaugeDone) OR (SleeveGone AND (SleeveOnMandrel OR SleeveInHole)) THEN
            v_faulted := TRUE;
            v_faultCode := 6;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 110) OR (v_state = 115) OR (v_state = 120) OR (v_state = 125) OR (v_state = 130)) AND (NOT WorkpiecePresent OR NOT (BlankPrepared AND MaterialQualified AND FixtureQualified AND StackQualified AND MatchedTooling AND MandrelWearChecked AND NosecapQualified AND ProcedureQualified AND GuardLocked AND GaugeCalibrationValid)) THEN
            v_faulted := TRUE;
            v_faultCode := 7;
        ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 110) OR (v_state = 115) OR (v_state = 120) OR (v_state = 125)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
            v_faulted := TRUE;
            v_faultCode := 8;
        ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45)) AND NOT (SleeveUnused AND SleeveCodeMatched AND DryFilmVerified) THEN
            v_faulted := TRUE;
            v_faultCode := 9;
        ELSIF ((v_state = 40) OR ((v_state = 45) AND NOT UnitBusy)) AND (NOT SleeveOnMandrel OR NOT MandrelForward OR MandrelRetracted) THEN
            v_faulted := TRUE;
            v_faultCode := 10;
        ELSIF ((v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND (NOT NoseSeated OR ToolHome OR NOT SleeveInHole) THEN
            v_faulted := TRUE;
            v_faultCode := 11;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 110) OR (v_state = 115) OR (v_state = 120) OR (v_state = 125) OR (v_state = 130) OR (v_state = 90) OR (v_state = 91)) AND NOT (ToolHome AND NOT NoseSeated AND AxisStopped AND (LiveForceKN <= 0.1) AND (HydraulicMPa <= 0.1)) THEN
            v_faulted := TRUE;
            v_faultCode := 12;
        ELSIF NOT ((v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 65) OR (v_state = 999)) AND NOT ((v_state = 45) AND UnitBusy) AND NOT AxisStopped THEN
            v_faulted := TRUE;
            v_faultCode := 13;
        ELSIF ((v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 110) OR (v_state = 115) OR (v_state = 120) OR (v_state = 125)) AND (NOT MandrelRetracted OR MandrelForward OR NOT ((LiveForceKN <= 0.1) AND (HydraulicMPa <= 0.1))) THEN
            v_faulted := TRUE;
            v_faultCode := 14;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 80) OR (v_state = 110) OR (v_state = 115) OR (v_state = 120) OR (v_state = 125) OR (v_state = 130) OR (v_state = 90) OR (v_state = 91)) AND NOT (NOT SleeveOnMandrel AND NOT SleeveInHole AND SleeveGone AND EjectorHome) THEN
            v_faulted := TRUE;
            v_faultCode := 15;
        ELSIF UnitBusy AND NOT ((v_state = 45) OR (v_state = 50)) THEN
            v_faulted := TRUE;
            v_faultCode := 16;
        ELSIF UnitDone AND NOT ((v_state = 50) OR (v_state = 55) OR (v_state = 60)) THEN
            v_faulted := TRUE;
            v_faultCode := 17;
        ELSIF (v_state = 50) AND NOT UnitBusy AND NOT UnitDone THEN
            v_faulted := TRUE;
            v_faultCode := 18;
        ELSIF UnitDone AND (NOT RecordComplete OR NOT FullStrokeRecorded OR ResultRecipe <> 85) THEN
            v_faulted := TRUE;
            v_faultCode := 19;
        ELSIF NOT ((v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
            v_faulted := TRUE;
            v_faultCode := 20;
        ELSIF (GaugeBusy AND NOT ((v_state = 15) OR (v_state = 20) OR (v_state = 110) OR (v_state = 115))) OR (GaugeDone AND NOT ((v_state = 20) OR (v_state = 25) OR (v_state = 115) OR (v_state = 120))) THEN
            v_faulted := TRUE;
            v_faultCode := 21;
        ELSIF ((v_state = 20) OR (v_state = 115)) AND NOT GaugeBusy AND NOT GaugeDone THEN
            v_faulted := TRUE;
            v_faultCode := 22;
        ELSIF GaugeDone AND (NOT GaugeRecordComplete OR NOT GaugeCoverageComplete OR GaugeRecipe <> 86 OR (GaugeFeature <> 2 AND ((v_state = 110) OR (v_state = 115) OR (v_state = 120) OR (v_state = 125))) OR (GaugeFeature <> 1 AND NOT ((v_state = 110) OR (v_state = 115) OR (v_state = 120) OR (v_state = 125))) OR (GaugeMinMm > GaugeMaxMm)) THEN
            v_faulted := TRUE;
            v_faultCode := 23;
        ELSIF NOT ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 110) OR (v_state = 115) OR (v_state = 120) OR (v_state = 125) OR (v_state = 999)) AND NOT (GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome) THEN
            v_faulted := TRUE;
            v_faultCode := 24;
        ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 110) OR (v_state = 115) OR (v_state = 120) OR (v_state = 125)) AND NOT BoreCleanVerified THEN
            v_faulted := TRUE;
            v_faultCode := 25;
        ELSIF (LiveForceKN < 0.0) OR (LiveForceKN > 20.0) OR (HydraulicMPa < 0.0) OR (HydraulicMPa > 30.0) OR (PeakPullForceKN < 0.0) OR (PeakPullForceKN > 20.0) OR (PullStrokeMm < 0.0) OR (PullStrokeMm > 30.0) OR (GaugeMinMm < 7.0) OR (GaugeMinMm > 9.0) OR (GaugeMaxMm < 7.0) OR (GaugeMaxMm > 9.0) THEN
            v_faulted := TRUE;
            v_faultCode := 26;
        END_IF;

        IF v_faulted THEN
            v_error := v_faultCode;
            v_state := 999;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND BlankPrepared AND MaterialQualified AND FixtureQualified AND StackQualified AND MatchedTooling AND MandrelWearChecked AND NosecapQualified AND ProcedureQualified AND GuardLocked AND GaugeCalibrationValid AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT NoseSeated AND AxisStopped AND (LiveForceKN <= 0.1) AND (HydraulicMPa <= 0.1) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND NOT SleeveOnMandrel AND NOT SleeveInHole AND SleeveGone AND EjectorHome AND SleeveUnused AND SleeveCodeMatched AND DryFilmVerified THEN
                        v_transitioned := TRUE;
                        v_goto := 10;
                        v_Retained := FALSE;
                        v_PreStarted := FALSE;
                        v_PreSeen := FALSE;
                        v_PreGood := FALSE;
                        v_PreCleared := FALSE;
                        v_PreReturned := FALSE;
                        v_SleeveLoaded := FALSE;
                        v_Inserted := FALSE;
                        v_PullStarted := FALSE;
                        v_RecordSeen := FALSE;
                        v_PullGood := FALSE;
                        v_Unloaded := FALSE;
                        v_RecordCleared := FALSE;
                        v_ToolReturned := FALSE;
                        v_SleeveDisposed := FALSE;
                        v_PostStarted := FALSE;
                        v_PostSeen := FALSE;
                        v_PostGood := FALSE;
                        v_PostCleared := FALSE;
                        v_PostReturned := FALSE;
                        v_RejectLatched := FALSE;
                    END_IF;
                10:
                    IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                        v_transitioned := TRUE;
                        v_goto := 15;
                        v_Retained := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 110;
                    END_IF;
                15:
                    IF GaugeBusy THEN
                        v_transitioned := TRUE;
                        v_goto := 20;
                        v_PreStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 115;
                    END_IF;
                20:
                    IF GaugeDone AND NOT GaugeBusy AND (GaugeMinMm >= 8.0) AND (GaugeMaxMm <= 8.02) THEN
                        v_transitioned := TRUE;
                        v_goto := 25;
                        v_PreSeen := TRUE;
                        v_PreGood := TRUE;
                    ELSIF GaugeDone AND NOT GaugeBusy THEN
                        v_transitioned := TRUE;
                        v_goto := 25;
                        v_PreSeen := TRUE;
                        v_RejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 120;
                    END_IF;
                25:
                    IF GaugeReady AND NOT GaugeBusy AND NOT GaugeDone THEN
                        v_transitioned := TRUE;
                        v_goto := 30;
                        v_PreCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 125;
                    END_IF;
                30:
                    IF GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND v_RejectLatched THEN
                        v_transitioned := TRUE;
                        v_goto := 130;
                        v_PreReturned := TRUE;
                    ELSIF GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND v_PreGood AND NOT v_RejectLatched THEN
                        v_transitioned := TRUE;
                        v_goto := 35;
                        v_PreReturned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 130;
                    END_IF;
                35:
                    IF MandrelForward AND NOT MandrelRetracted AND SleeveOnMandrel AND NOT SleeveGone AND SleeveUnused AND SleeveCodeMatched AND DryFilmVerified THEN
                        v_transitioned := TRUE;
                        v_goto := 40;
                        v_SleeveLoaded := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 135;
                    END_IF;
                40:
                    IF NoseSeated AND NOT ToolHome AND AxisStopped AND SleeveInHole THEN
                        v_transitioned := TRUE;
                        v_goto := 45;
                        v_Inserted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 140;
                    END_IF;
                45:
                    IF UnitBusy THEN
                        v_transitioned := TRUE;
                        v_goto := 50;
                        v_PullStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 145;
                    END_IF;
                50:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted AND (PeakPullForceKN >= 10.0) AND (PeakPullForceKN <= 16.0) AND (PullStrokeMm >= 25.0) AND (PullStrokeMm <= 27.0) THEN
                        v_transitioned := TRUE;
                        v_goto := 55;
                        v_RecordSeen := TRUE;
                        v_PullGood := TRUE;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_transitioned := TRUE;
                        v_goto := 55;
                        v_RecordSeen := TRUE;
                        v_RejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 150;
                    END_IF;
                55:
                    IF MandrelRetracted AND NOT MandrelForward AND (LiveForceKN <= 0.1) AND (HydraulicMPa <= 0.1) AND AxisStopped THEN
                        v_transitioned := TRUE;
                        v_goto := 60;
                        v_Unloaded := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 155;
                    END_IF;
                60:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_transitioned := TRUE;
                        v_goto := 65;
                        v_RecordCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 160;
                    END_IF;
                65:
                    IF ToolHome AND NOT NoseSeated AND AxisStopped AND (LiveForceKN <= 0.1) AND (HydraulicMPa <= 0.1) THEN
                        v_transitioned := TRUE;
                        v_goto := 70;
                        v_ToolReturned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 165;
                    END_IF;
                70:
                    IF SleeveGone AND NOT SleeveOnMandrel AND NOT SleeveInHole AND DisposalVerified THEN
                        v_transitioned := TRUE;
                        v_goto := 75;
                        v_SleeveDisposed := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 170;
                    END_IF;
                75:
                    IF EjectorHome THEN
                        v_transitioned := TRUE;
                        v_goto := 80;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 175;
                    END_IF;
                80:
                    IF v_RejectLatched THEN
                        v_transitioned := TRUE;
                        v_goto := 130;
                    ELSIF v_PullGood AND NOT v_RejectLatched THEN
                        v_transitioned := TRUE;
                        v_goto := 110;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 180;
                    END_IF;
                110:
                    IF GaugeBusy THEN
                        v_transitioned := TRUE;
                        v_goto := 115;
                        v_PostStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 210;
                    END_IF;
                115:
                    IF GaugeDone AND NOT GaugeBusy AND (GaugeMinMm >= 8.04) AND (GaugeMaxMm <= 8.08) THEN
                        v_transitioned := TRUE;
                        v_goto := 120;
                        v_PostSeen := TRUE;
                        v_PostGood := TRUE;
                    ELSIF GaugeDone AND NOT GaugeBusy THEN
                        v_transitioned := TRUE;
                        v_goto := 120;
                        v_PostSeen := TRUE;
                        v_RejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 215;
                    END_IF;
                120:
                    IF GaugeReady AND NOT GaugeBusy AND NOT GaugeDone THEN
                        v_transitioned := TRUE;
                        v_goto := 125;
                        v_PostCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 220;
                    END_IF;
                125:
                    IF GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome THEN
                        v_transitioned := TRUE;
                        v_goto := 130;
                        v_PostReturned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 225;
                    END_IF;
                130:
                    IF ClampOpen AND NOT ClampClosed AND v_RejectLatched THEN
                        v_transitioned := TRUE;
                        v_goto := 91;
                        v_Retained := FALSE;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_PreGood AND v_PullGood AND v_PostGood AND NOT v_RejectLatched THEN
                        v_transitioned := TRUE;
                        v_goto := 90;
                        v_Retained := FALSE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitioned := TRUE;
                        v_goto := 999;
                        v_error := 230;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_transitioned := TRUE;
                        v_goto := 0;
                    END_IF;
                91:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_transitioned := TRUE;
                        v_goto := 0;
                    END_IF;
            END_CASE;

            IF v_transitioned THEN
                v_state := v_goto;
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 110) OR (v_state = 115) OR (v_state = 120) OR (v_state = 125)) OR ((v_state = 999) AND v_Retained AND NOT ClampOpen);
    ClampOpenCmd := (v_state = 130) AND ToolHome AND NOT NoseSeated AND AxisStopped AND (LiveForceKN <= 0.1) AND (HydraulicMPa <= 0.1) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND NOT SleeveOnMandrel AND NOT SleeveInHole AND SleeveGone AND EjectorHome AND HandlingPermission;
    MandrelExtendCmd := (v_state = 35) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ToolHome AND NOT NoseSeated AND AxisStopped AND (LiveForceKN <= 0.1) AND (HydraulicMPa <= 0.1) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND NOT SleeveInHole;
    SleeveLoadCmd := (v_state = 35) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ToolHome AND NOT NoseSeated AND AxisStopped AND (LiveForceKN <= 0.1) AND (HydraulicMPa <= 0.1) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND MandrelForward AND NOT MandrelRetracted AND NOT SleeveOnMandrel AND NOT SleeveInHole AND SleeveUnused AND SleeveCodeMatched AND DryFilmVerified;
    ToolInsertCmd := (v_state = 40) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankPrepared AND MaterialQualified AND FixtureQualified AND StackQualified AND MatchedTooling AND MandrelWearChecked AND NosecapQualified AND ProcedureQualified AND GuardLocked AND GaugeCalibrationValid AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND MandrelForward AND NOT MandrelRetracted AND SleeveOnMandrel AND SleeveUnused AND SleeveCodeMatched AND DryFilmVerified AND (LiveForceKN <= 0.1) AND (HydraulicMPa <= 0.1);
    ToolReturnCmd := (v_state = 65) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND MandrelRetracted AND NOT MandrelForward AND (LiveForceKN <= 0.1) AND (HydraulicMPa <= 0.1);
    UnitExecute := (v_state = 45) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankPrepared AND MaterialQualified AND FixtureQualified AND StackQualified AND MatchedTooling AND MandrelWearChecked AND NosecapQualified AND ProcedureQualified AND GuardLocked AND GaugeCalibrationValid AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND NoseSeated AND NOT ToolHome AND AxisStopped AND MandrelForward AND NOT MandrelRetracted AND SleeveOnMandrel AND SleeveInHole AND SleeveUnused AND SleeveCodeMatched AND DryFilmVerified AND (LiveForceKN <= 0.1) AND (HydraulicMPa <= 0.1);
    UnitAck := (v_state = 60) AND (LiveForceKN <= 0.1) AND (HydraulicMPa <= 0.1);
    UnitAbort := (v_state = 999);
    DepressurizeRequest := NOT ((v_state = 45) OR (v_state = 50));
    SleeveEjectCmd := (v_state = 70) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ToolHome AND NOT NoseSeated AND AxisStopped AND (LiveForceKN <= 0.1) AND (HydraulicMPa <= 0.1) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND MandrelRetracted AND NOT MandrelForward;
    EjectorReturnCmd := (v_state = 75) OR (v_state = 80) OR (v_state = 110) OR (v_state = 115) OR (v_state = 120) OR (v_state = 125) OR (v_state = 130) OR (v_state = 90) OR (v_state = 91);
    GaugeExecute := ((v_state = 15) OR (v_state = 110)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ToolHome AND NOT NoseSeated AND AxisStopped AND (LiveForceKN <= 0.1) AND (HydraulicMPa <= 0.1) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND NOT SleeveOnMandrel AND NOT SleeveInHole AND SleeveGone AND EjectorHome AND BoreCleanVerified AND GaugeCalibrationValid;
    GaugeAck := (v_state = 25) OR (v_state = 120);
    GaugeAbort := (v_state = 999);
    RequestedRecipe := 85;
    GaugeRequestedRecipe := 86;
    IF (v_state = 110) OR (v_state = 115) OR (v_state = 120) OR (v_state = 125) THEN
        GaugeRequestedFeature := 2;
    ELSE
        GaugeRequestedFeature := 1;
    END_IF;
    MotionAbort := (v_state = 999);
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := v_RejectLatched OR ((v_state = 999) AND v_PullStarted);
    UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND ToolHome AND NOT NoseSeated AND AxisStopped AND (LiveForceKN <= 0.1) AND (HydraulicMPa <= 0.1) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND NOT SleeveOnMandrel AND NOT SleeveInHole AND SleeveGone AND EjectorHome AND ClampOpen AND NOT ClampClosed AND HandlingPermission;
END_FUNCTION_BLOCK