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
    v_faultTriggered : BOOL;
    v_faultCode : DINT;
    v_transitioned : BOOL;
    v_Retained : BOOL := FALSE;
    v_InsertStarted : BOOL := FALSE;
    v_InsertSeen : BOOL := FALSE;
    v_InsertCleared : BOOL := FALSE;
    v_SeatedVerified : BOOL := FALSE;
    v_RollStarted : BOOL := FALSE;
    v_RollSeen : BOOL := FALSE;
    v_RollGood : BOOL := FALSE;
    v_RollCleared : BOOL := FALSE;
    v_StoppedVerified : BOOL := FALSE;
    v_ReverseStarted : BOOL := FALSE;
    v_ReverseSeen : BOOL := FALSE;
    v_ReverseCleared : BOOL := FALSE;
    v_Returned : BOOL := FALSE;
    v_GaugeStarted : BOOL := FALSE;
    v_GaugeSeen : BOOL := FALSE;
    v_GaugeGood : BOOL := FALSE;
    v_GaugeCleared : BOOL := FALSE;
    v_GaugeReturned : BOOL := FALSE;
    v_ReleaseVerified : BOOL := FALSE;
    v_RejectLatched : BOOL := FALSE;
    fb_edge : User_RisingEdge;
END_VAR

    v_oldState := v_state;
    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;
    v_elapsedMs := v_elapsedMs + CycleMs;
    v_faultTriggered := FALSE;
    v_faultCode := 0;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND DriveReady AND NOT DriveAlarm AND NOT UnitAlarm AND NOT GaugeAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT CollarSeated AND MandrelReleased AND RollersCollapsed AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND SpeedRPM <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND NOT LubricantFlow) AND (InsertionDepthMm = InsertionDepthMm AND InsertionDepthMm <= 3.4028234663852886e38 AND InsertionDepthMm >= -3.4028234663852886e38) AND (SpeedRPM = SpeedRPM AND SpeedRPM <= 3.4028234663852886e38 AND SpeedRPM >= -3.4028234663852886e38) AND (LiveTorqueNm = LiveTorqueNm AND LiveTorqueNm <= 3.4028234663852886e38 AND LiveTorqueNm >= -3.4028234663852886e38) AND (PeakTorqueNm = PeakTorqueNm AND PeakTorqueNm <= 3.4028234663852886e38 AND PeakTorqueNm >= -3.4028234663852886e38) AND (MandrelTravelMm = MandrelTravelMm AND MandrelTravelMm <= 3.4028234663852886e38 AND MandrelTravelMm >= -3.4028234663852886e38) AND (GaugeMinIDMm = GaugeMinIDMm AND GaugeMinIDMm <= 3.4028234663852886e38 AND GaugeMinIDMm >= -3.4028234663852886e38) AND (GaugeMaxIDMm = GaugeMaxIDMm AND GaugeMaxIDMm <= 3.4028234663852886e38 AND GaugeMaxIDMm >= -3.4028234663852886e38);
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
            v_state := 0;
            v_error := 0;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_faultTriggered := TRUE;
            v_faultCode := 1;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 2;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 3;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 4;
        ELSIF NOT (InsertionDepthMm = InsertionDepthMm AND InsertionDepthMm <= 3.4028234663852886e38 AND InsertionDepthMm >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 900;
        ELSIF NOT (SpeedRPM = SpeedRPM AND SpeedRPM <= 3.4028234663852886e38 AND SpeedRPM >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 901;
        ELSIF NOT (LiveTorqueNm = LiveTorqueNm AND LiveTorqueNm <= 3.4028234663852886e38 AND LiveTorqueNm >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 902;
        ELSIF NOT (PeakTorqueNm = PeakTorqueNm AND PeakTorqueNm <= 3.4028234663852886e38 AND PeakTorqueNm >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 903;
        ELSIF NOT (MandrelTravelMm = MandrelTravelMm AND MandrelTravelMm <= 3.4028234663852886e38 AND MandrelTravelMm >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 904;
        ELSIF NOT (GaugeMinIDMm = GaugeMinIDMm AND GaugeMinIDMm <= 3.4028234663852886e38 AND GaugeMinIDMm >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 905;
        ELSIF NOT (GaugeMaxIDMm = GaugeMaxIDMm AND GaugeMaxIDMm <= 3.4028234663852886e38 AND GaugeMaxIDMm >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 906;
        ELSIF (NOT DriveReady) OR DriveAlarm OR UnitAlarm OR GaugeAlarm THEN
            v_faultTriggered := TRUE;
            v_faultCode := 5;
        ELSIF (ClampOpen AND ClampClosed) OR (UnitBusy AND UnitDone) OR (GaugeBusy AND GaugeDone) OR (ToolHome AND CollarSeated) OR (ForwardRunning AND ReverseRunning) OR (SpindleStopped AND ((ForwardRunning OR ReverseRunning) OR (SpeedRPM > 1.0))) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 6;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 38) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 73) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) OR (v_state = 95)) AND (NOT WorkpiecePresent OR NOT (TubePrepared AND SheetPrepared AND ExpanderQualified AND DepthStopQualified AND CouponQualified AND CalibrationValid AND GaugeCalibrationValid)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 7;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 38) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 73) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND AntiRotationVerified) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 8;
        ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 38) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) AND NOT LubricantFlow THEN
            v_faultTriggered := TRUE;
            v_faultCode := 9;
        ELSIF UnitBusy AND NOT ((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 10;
        ELSIF UnitDone AND NOT ((v_state = 30) OR (v_state = 35) OR (v_state = 45) OR (v_state = 50) OR (v_state = 65) OR (v_state = 70)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 11;
        ELSIF ((v_state = 30) OR (v_state = 45) OR (v_state = 65)) AND NOT UnitBusy AND NOT UnitDone THEN
            v_faultTriggered := TRUE;
            v_faultCode := 12;
        ELSIF UnitDone AND (NOT RecordComplete OR ResultRecipe <> 70) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 13;
        ELSIF UnitDone AND (((v_state = 30) OR (v_state = 35)) AND (ResultStep <> 1)) OR (UnitDone AND ((v_state = 45) OR (v_state = 50)) AND (ResultStep <> 2)) OR (UnitDone AND ((v_state = 65) OR (v_state = 70)) AND (ResultStep <> 3)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 14;
        ELSIF ((v_state = 30) OR (v_state = 35) OR (v_state = 65) OR (v_state = 70)) AND UnitDone AND NOT RecordAccepted THEN
            v_faultTriggered := TRUE;
            v_faultCode := 15;
        ELSIF NOT ((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 16;
        ELSIF (ForwardRunning AND NOT ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 999))) OR (ReverseRunning AND NOT ((v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 999))) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 17;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 38) OR (v_state = 55) OR (v_state = 73) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) OR (v_state = 95) OR (v_state = 90) OR (v_state = 91)) AND NOT (SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND SpeedRPM <= 1.0) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 18;
        ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (CollarSeated AND NOT ToolHome AND InsertionDepthMm >= 20.0 AND InsertionDepthMm <= 20.2) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 19;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 73) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) OR (v_state = 95) OR (v_state = 90) OR (v_state = 91)) AND NOT (ToolHome AND NOT CollarSeated AND MandrelReleased AND RollersCollapsed AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND SpeedRPM <= 1.0) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 20;
        ELSIF (GaugeBusy AND NOT ((v_state = 75) OR (v_state = 80) OR (v_state = 85))) OR (GaugeDone AND NOT ((v_state = 80) OR (v_state = 85))) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 21;
        ELSIF (v_state = 80) AND NOT GaugeBusy AND NOT GaugeDone THEN
            v_faultTriggered := TRUE;
            v_faultCode := 22;
        ELSIF GaugeDone AND (NOT GaugeRecordComplete OR NOT GaugeCoverageComplete OR GaugeRecipe <> 71) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 23;
        ELSIF NOT ((v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) OR (v_state = 999)) AND NOT (GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 24;
        ELSIF ((v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88)) AND (NOT BoreCleanVerified OR LubricantFlow) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 25;
        ELSIF (InsertionDepthMm < 0.0) OR (InsertionDepthMm > 21.0) OR (SpeedRPM < 0.0) OR (SpeedRPM > 1000.0) OR (LiveTorqueNm < 0.0) OR (LiveTorqueNm > 16.0) OR (PeakTorqueNm < 0.0) OR (PeakTorqueNm > 16.0) OR (MandrelTravelMm < 0.0) OR (MandrelTravelMm > 9.0) OR (GaugeMinIDMm < 15.0) OR (GaugeMaxIDMm > 17.0) OR (GaugeMinIDMm > GaugeMaxIDMm) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 26;
        END_IF;

        IF v_faultTriggered THEN
            v_state := 999;
            v_error := v_faultCode;
        ELSE
            v_transitioned := FALSE;
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND TubePrepared AND SheetPrepared AND ExpanderQualified AND DepthStopQualified AND CouponQualified AND CalibrationValid AND GaugeCalibrationValid AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND ToolHome AND NOT CollarSeated AND MandrelReleased AND RollersCollapsed AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND SpeedRPM <= 1.0 AND NOT LubricantFlow THEN
                        v_state := 10;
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
                        v_transitioned := TRUE;
                    END_IF;
                10:
                    IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND AntiRotationVerified THEN
                        v_state := 20;
                        v_Retained := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 110;
                        v_transitioned := TRUE;
                    END_IF;
                20:
                    IF LubricantFlow THEN
                        v_state := 25;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 120;
                        v_transitioned := TRUE;
                    END_IF;
                25:
                    IF UnitBusy THEN
                        v_state := 30;
                        v_InsertStarted := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 125;
                        v_transitioned := TRUE;
                    END_IF;
                30:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted THEN
                        v_state := 35;
                        v_InsertSeen := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 130;
                        v_transitioned := TRUE;
                    END_IF;
                35:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_state := 38;
                        v_InsertCleared := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 135;
                        v_transitioned := TRUE;
                    END_IF;
                38:
                    IF CollarSeated AND NOT ToolHome AND InsertionDepthMm >= 20.0 AND InsertionDepthMm <= 20.2 AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND SpeedRPM <= 1.0 THEN
                        v_state := 40;
                        v_SeatedVerified := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 138;
                        v_transitioned := TRUE;
                    END_IF;
                40:
                    IF UnitBusy THEN
                        v_state := 45;
                        v_RollStarted := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 140;
                        v_transitioned := TRUE;
                    END_IF;
                45:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted AND TorqueCutoffReached AND PeakTorqueNm >= 8.0 AND PeakTorqueNm <= 10.0 AND MandrelTravelMm >= 5.0 AND MandrelTravelMm <= 7.0 THEN
                        v_state := 50;
                        v_RollSeen := TRUE;
                        v_RollGood := TRUE;
                        v_transitioned := TRUE;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_state := 50;
                        v_RollSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 145;
                        v_transitioned := TRUE;
                    END_IF;
                50:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND SpeedRPM <= 1.0 THEN
                        v_state := 55;
                        v_RollCleared := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 150;
                        v_transitioned := TRUE;
                    END_IF;
                55:
                    IF SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND SpeedRPM <= 1.0 THEN
                        v_state := 60;
                        v_StoppedVerified := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 155;
                        v_transitioned := TRUE;
                    END_IF;
                60:
                    IF UnitBusy THEN
                        v_state := 65;
                        v_ReverseStarted := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 160;
                        v_transitioned := TRUE;
                    END_IF;
                65:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted THEN
                        v_state := 70;
                        v_ReverseSeen := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 165;
                        v_transitioned := TRUE;
                    END_IF;
                70:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_state := 72;
                        v_ReverseCleared := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 170;
                        v_transitioned := TRUE;
                    END_IF;
                72:
                    IF ToolHome AND NOT CollarSeated AND MandrelReleased AND RollersCollapsed AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND SpeedRPM <= 1.0 THEN
                        v_state := 73;
                        v_Returned := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 172;
                        v_transitioned := TRUE;
                    END_IF;
                73:
                    IF NOT LubricantFlow AND v_RejectLatched THEN
                        v_state := 95;
                        v_ReleaseVerified := TRUE;
                        v_transitioned := TRUE;
                    ELSIF NOT LubricantFlow AND v_RollGood AND NOT v_RejectLatched THEN
                        v_state := 75;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 173;
                        v_transitioned := TRUE;
                    END_IF;
                75:
                    IF GaugeBusy THEN
                        v_state := 80;
                        v_GaugeStarted := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 175;
                        v_transitioned := TRUE;
                    END_IF;
                80:
                    IF GaugeDone AND NOT GaugeBusy AND GaugeMinIDMm >= 16.04 AND GaugeMaxIDMm <= 16.08 THEN
                        v_state := 85;
                        v_GaugeSeen := TRUE;
                        v_GaugeGood := TRUE;
                        v_transitioned := TRUE;
                    ELSIF GaugeDone AND NOT GaugeBusy THEN
                        v_state := 85;
                        v_GaugeSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 180;
                        v_transitioned := TRUE;
                    END_IF;
                85:
                    IF GaugeReady AND NOT GaugeBusy AND NOT GaugeDone THEN
                        v_state := 88;
                        v_GaugeCleared := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 185;
                        v_transitioned := TRUE;
                    END_IF;
                88:
                    IF GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome THEN
                        v_state := 95;
                        v_GaugeReturned := TRUE;
                        v_ReleaseVerified := TRUE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 188;
                        v_transitioned := TRUE;
                    END_IF;
                95:
                    IF ClampOpen AND NOT ClampClosed AND v_RejectLatched THEN
                        v_state := 91;
                        v_Retained := FALSE;
                        v_transitioned := TRUE;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_RollGood AND v_GaugeGood AND NOT v_RejectLatched THEN
                        v_state := 90;
                        v_Retained := FALSE;
                        v_transitioned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 195;
                        v_transitioned := TRUE;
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 38) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 73) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88)) OR ((v_state = 999) AND v_Retained AND NOT ClampOpen);
    ClampOpenCmd := (v_state = 95) AND ToolHome AND NOT CollarSeated AND MandrelReleased AND RollersCollapsed AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND SpeedRPM <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND NOT LubricantFlow AND HandlingPermission;
    LubricantCmd := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 38) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72));
    UnitExecute := ((v_state = 25) OR (v_state = 40) OR (v_state = 60)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND AntiRotationVerified AND TubePrepared AND SheetPrepared AND ExpanderQualified AND DepthStopQualified AND CouponQualified AND CalibrationValid AND GaugeCalibrationValid AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND LubricantFlow AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND SpeedRPM <= 1.0 AND ((v_state <> 25) OR (ToolHome AND NOT CollarSeated AND MandrelReleased AND RollersCollapsed AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND SpeedRPM <= 1.0)) AND ((v_state <> 40) OR (CollarSeated AND NOT ToolHome AND InsertionDepthMm >= 20.0 AND InsertionDepthMm <= 20.2));
    UnitAck := ((v_state = 35) OR (v_state = 70)) OR ((v_state = 50) AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND SpeedRPM <= 1.0);
    UnitAbort := (v_state = 999);
    StopDriveCmd := ((v_state = 50) OR (v_state = 55) OR (v_state = 72) OR (v_state = 73) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) OR (v_state = 95) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999));
    GaugeExecute := (v_state = 75) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND AntiRotationVerified AND ToolHome AND NOT CollarSeated AND MandrelReleased AND RollersCollapsed AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND SpeedRPM <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND BoreCleanVerified AND NOT LubricantFlow;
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
    UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND ToolHome AND NOT CollarSeated AND MandrelReleased AND RollersCollapsed AND SpindleStopped AND NOT ForwardRunning AND NOT ReverseRunning AND SpeedRPM <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND ClampOpen AND NOT ClampClosed AND NOT LubricantFlow AND HandlingPermission;
END_FUNCTION_BLOCK