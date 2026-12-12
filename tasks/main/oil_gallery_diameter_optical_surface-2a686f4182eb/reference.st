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
    MaterialQualified : BOOL;
    ToolQualified : BOOL;
    PilotQualified : BOOL;
    SupportQualified : BOOL;
    FixtureQualified : BOOL;
    CoolantQualified : BOOL;
    FilterReady : BOOL;
    ChipReturnClear : BOOL;
    GuardLocked : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    ToolHome : BOOL;
    ToolGuided : BOOL;
    AxisStopped : BOOL;
    SpindleStopped : BOOL;
    SpindleAtSpeed : BOOL;
    CoolantFlow : BOOL;
    PressureReleased : BOOL;
    UnitReady : BOOL;
    UnitBusy : BOOL;
    UnitDone : BOOL;
    UnitAlarm : BOOL;
    RecordComplete : BOOL;
    RecordAccepted : BOOL;
    DepthCoverageComplete : BOOL;
    HandlingPermission : BOOL;
    SpindleRPM : REAL;
    CoolantMPa : REAL;
    CoolantLpm : REAL;
    EndDepthMm : REAL;
    PeakTorqueNm : REAL;
    ResultRecipe : DINT;
    CuttingMs : DINT;
    InspectReady : BOOL;
    InspectBusy : BOOL;
    InspectDone : BOOL;
    InspectAlarm : BOOL;
    InspectHeadsHome : BOOL;
    DiameterMethodQualified : BOOL;
    DiameterMasterValid : BOOL;
    GaugeAirQualified : BOOL;
    GaugeSurfaceQualified : BOOL;
    BoreAccessQualified : BOOL;
    BoreDatumQualified : BOOL;
    BoreCleanDryVerified : BOOL;
    InspectRecordComplete : BOOL;
    DiameterCoverageComplete : BOOL;
    OpticalCoverageComplete : BOOL;
    OpticalAccepted : BOOL;
    OpticalMethodQualified : BOOL;
    OpticalCalibrationValid : BOOL;
    WindowCleanVerified : BOOL;
    LightingVerified : BOOL;
    InspectRecipe : DINT;
    InspectFeature : DINT;
    GaugeSections : DINT;
    MinDiameterMm : REAL;
    MaxDiameterMm : REAL;
    MaxSectionSpreadMm : REAL;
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
    PilotInsertCmd : BOOL;
    RetractToolCmd : BOOL;
    CoolantCmd : BOOL;
    DepressurizeRequest : BOOL;
    SpindlePermit : BOOL;
    FeedPermit : BOOL;
    StopMotionRequest : BOOL;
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
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_resetCmd : BOOL;
    v_resetCmdPrev : BOOL;
    v_resetEdge : BOOL;
    v_faultFound : BOOL;
    v_faultCode : DINT;
    v_transition : BOOL;
    v_goto : DINT;
    v_Retained : BOOL;
    v_GuidedSeen : BOOL;
    v_CoolantSeen : BOOL;
    v_CycleStarted : BOOL;
    v_SpeedSeen : BOOL;
    v_RecordSeen : BOOL;
    v_ProcessGood : BOOL;
    v_RejectLatched : BOOL;
    v_StoppedVerified : BOOL;
    v_PressureCleared : BOOL;
    v_RecordCleared : BOOL;
    v_ToolReturned : BOOL;
    v_DiameterStarted : BOOL;
    v_DiameterSeen : BOOL;
    v_DiameterGood : BOOL;
    v_DiameterCleared : BOOL;
    v_DiameterReturned : BOOL;
    v_OpticalStarted : BOOL;
    v_OpticalSeen : BOOL;
    v_OpticalGood : BOOL;
    v_OpticalCleared : BOOL;
    v_OpticalReturned : BOOL;
    fb_edge : User_RiseEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;


    v_resetGuard := SafetyOK AND DriveReady AND NOT DriveAlarm AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT ToolGuided AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome AND NOT InspectAlarm;
    v_resetGuard := v_resetGuard AND (SpindleRPM = SpindleRPM AND SpindleRPM <= 3.4028234663852886e38 AND SpindleRPM >= -3.4028234663852886e38);
    v_resetGuard := v_resetGuard AND (CoolantMPa = CoolantMPa AND CoolantMPa <= 3.4028234663852886e38 AND CoolantMPa >= -3.4028234663852886e38);
    v_resetGuard := v_resetGuard AND (CoolantLpm = CoolantLpm AND CoolantLpm <= 3.4028234663852886e38 AND CoolantLpm >= -3.4028234663852886e38);
    v_resetGuard := v_resetGuard AND (EndDepthMm = EndDepthMm AND EndDepthMm <= 3.4028234663852886e38 AND EndDepthMm >= -3.4028234663852886e38);
    v_resetGuard := v_resetGuard AND (PeakTorqueNm = PeakTorqueNm AND PeakTorqueNm <= 3.4028234663852886e38 AND PeakTorqueNm >= -3.4028234663852886e38);
    v_resetGuard := v_resetGuard AND (MinDiameterMm = MinDiameterMm AND MinDiameterMm <= 3.4028234663852886e38 AND MinDiameterMm >= -3.4028234663852886e38);
    v_resetGuard := v_resetGuard AND (MaxDiameterMm = MaxDiameterMm AND MaxDiameterMm <= 3.4028234663852886e38 AND MaxDiameterMm >= -3.4028234663852886e38);
    v_resetGuard := v_resetGuard AND (MaxSectionSpreadMm = MaxSectionSpreadMm AND MaxSectionSpreadMm <= 3.4028234663852886e38 AND MaxSectionSpreadMm >= -3.4028234663852886e38);
    v_resetGuard := v_resetGuard AND (BoreTempC = BoreTempC AND BoreTempC <= 3.4028234663852886e38 AND BoreTempC >= -3.4028234663852886e38);
    v_resetGuard := v_resetGuard AND (MaxScratchWidthMm = MaxScratchWidthMm AND MaxScratchWidthMm <= 3.4028234663852886e38 AND MaxScratchWidthMm >= -3.4028234663852886e38);
    v_resetGuard := v_resetGuard AND (MaxPitAreaMm2 = MaxPitAreaMm2 AND MaxPitAreaMm2 <= 3.4028234663852886e38 AND MaxPitAreaMm2 >= -3.4028234663852886e38);

    v_faultFound := FALSE;
    v_faultCode := 0;
    v_transition := FALSE;
    v_goto := v_state;

    IF v_state = 999 THEN
        IF ResetCmd AND v_resetGuard THEN
            v_Retained := FALSE;
            v_GuidedSeen := FALSE;
            v_CoolantSeen := FALSE;
            v_CycleStarted := FALSE;
            v_SpeedSeen := FALSE;
            v_RecordSeen := FALSE;
            v_ProcessGood := FALSE;
            v_RejectLatched := FALSE;
            v_StoppedVerified := FALSE;
            v_PressureCleared := FALSE;
            v_RecordCleared := FALSE;
            v_ToolReturned := FALSE;
            v_DiameterStarted := FALSE;
            v_DiameterSeen := FALSE;
            v_DiameterGood := FALSE;
            v_DiameterCleared := FALSE;
            v_DiameterReturned := FALSE;
            v_OpticalStarted := FALSE;
            v_OpticalSeen := FALSE;
            v_OpticalGood := FALSE;
            v_OpticalCleared := FALSE;
            v_OpticalReturned := FALSE;
            v_error := 0;
            v_state := 0;
            v_transition := TRUE;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_faultFound := TRUE;
            v_faultCode := 1;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultFound := TRUE;
            v_faultCode := 2;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultFound := TRUE;
            v_faultCode := 3;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_faultFound := TRUE;
            v_faultCode := 4;
        ELSIF NOT (SpindleRPM = SpindleRPM AND SpindleRPM <= 3.4028234663852886e38 AND SpindleRPM >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 900;
        ELSIF NOT (CoolantMPa = CoolantMPa AND CoolantMPa <= 3.4028234663852886e38 AND CoolantMPa >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 901;
        ELSIF NOT (CoolantLpm = CoolantLpm AND CoolantLpm <= 3.4028234663852886e38 AND CoolantLpm >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 902;
        ELSIF NOT (EndDepthMm = EndDepthMm AND EndDepthMm <= 3.4028234663852886e38 AND EndDepthMm >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 903;
        ELSIF NOT (PeakTorqueNm = PeakTorqueNm AND PeakTorqueNm <= 3.4028234663852886e38 AND PeakTorqueNm >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 904;
        ELSIF NOT (MinDiameterMm = MinDiameterMm AND MinDiameterMm <= 3.4028234663852886e38 AND MinDiameterMm >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 905;
        ELSIF NOT (MaxDiameterMm = MaxDiameterMm AND MaxDiameterMm <= 3.4028234663852886e38 AND MaxDiameterMm >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 906;
        ELSIF NOT (MaxSectionSpreadMm = MaxSectionSpreadMm AND MaxSectionSpreadMm <= 3.4028234663852886e38 AND MaxSectionSpreadMm >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 907;
        ELSIF NOT (BoreTempC = BoreTempC AND BoreTempC <= 3.4028234663852886e38 AND BoreTempC >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 908;
        ELSIF NOT (MaxScratchWidthMm = MaxScratchWidthMm AND MaxScratchWidthMm <= 3.4028234663852886e38 AND MaxScratchWidthMm >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 909;
        ELSIF NOT (MaxPitAreaMm2 = MaxPitAreaMm2 AND MaxPitAreaMm2 <= 3.4028234663852886e38 AND MaxPitAreaMm2 >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 910;
        ELSIF (NOT DriveReady) OR DriveAlarm OR UnitAlarm THEN
            v_faultFound := TRUE;
            v_faultCode := 5;
        ELSIF ((ClampOpen AND ClampClosed) OR (ToolHome AND ToolGuided) OR (SpindleStopped AND SpindleAtSpeed) OR (UnitBusy AND UnitDone)) THEN
            v_faultFound := TRUE;
            v_faultCode := 6;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND (NOT WorkpiecePresent OR NOT (BlankQualified AND MaterialQualified AND ToolQualified AND PilotQualified AND SupportQualified AND FixtureQualified AND CoolantQualified AND FilterReady AND ChipReturnClear AND GuardLocked)) THEN
            v_faultFound := TRUE;
            v_faultCode := 7;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
            v_faultFound := TRUE;
            v_faultCode := 8;
        ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND NOT (ToolGuided AND NOT ToolHome) THEN
            v_faultFound := TRUE;
            v_faultCode := 9;
        ELSIF ((v_state = 30) OR (v_state = 32) OR (v_state = 35)) AND NOT (CoolantFlow AND CoolantMPa >= 4.0 AND CoolantMPa <= 6.0 AND CoolantLpm >= 6.0 AND CoolantLpm <= 10.0) THEN
            v_faultFound := TRUE;
            v_faultCode := 10;
        ELSIF (v_state = 35) AND UnitBusy AND NOT (SpindleAtSpeed AND NOT SpindleStopped AND SpindleRPM >= 7500.0 AND SpindleRPM <= 8500.0) THEN
            v_faultFound := TRUE;
            v_faultCode := 11;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 90) OR (v_state = 91)) AND NOT (SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0) THEN
            v_faultFound := TRUE;
            v_faultCode := 12;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 55) OR (v_state = 60) OR (v_state = 90) OR (v_state = 91)) AND NOT (NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased) THEN
            v_faultFound := TRUE;
            v_faultCode := 13;
        ELSIF UnitBusy AND ((v_state <> 30) AND (v_state <> 32) AND (v_state <> 35)) THEN
            v_faultFound := TRUE;
            v_faultCode := 14;
        ELSIF UnitDone AND ((v_state <> 35) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50)) THEN
            v_faultFound := TRUE;
            v_faultCode := 15;
        ELSIF ((v_state = 32) OR (v_state = 35)) AND NOT UnitBusy AND NOT UnitDone THEN
            v_faultFound := TRUE;
            v_faultCode := 16;
        ELSIF UnitDone AND (NOT RecordComplete OR NOT DepthCoverageComplete OR ResultRecipe <> 81) THEN
            v_faultFound := TRUE;
            v_faultCode := 17;
        ELSIF ((v_state <> 30) AND (v_state <> 32) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
            v_faultFound := TRUE;
            v_faultCode := 18;
        ELSIF (SpindleRPM < 0.0) OR (SpindleRPM > 9000.0) OR (CoolantMPa < 0.0) OR (CoolantMPa > 8.0) OR (CoolantLpm < 0.0) OR (CoolantLpm > 15.0) OR (EndDepthMm < 0.0) OR (EndDepthMm > 100.0) OR (PeakTorqueNm < 0.0) OR (PeakTorqueNm > 5.0) OR (CuttingMs < 0) OR (CuttingMs > 60000) THEN
            v_faultFound := TRUE;
            v_faultCode := 19;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 90) OR (v_state = 91)) AND NOT AxisStopped THEN
            v_faultFound := TRUE;
            v_faultCode := 20;
        ELSIF InspectAlarm THEN
            v_faultFound := TRUE;
            v_faultCode := 801;
        ELSIF InspectBusy AND InspectDone THEN
            v_faultFound := TRUE;
            v_faultCode := 802;
        ELSIF InspectDone AND ((v_state <> 205) AND (v_state <> 210) AND (v_state <> 235) AND (v_state <> 240)) THEN
            v_faultFound := TRUE;
            v_faultCode := 803;
        ELSIF ((v_state = 205) OR (v_state = 235)) AND NOT InspectBusy AND NOT InspectDone THEN
            v_faultFound := TRUE;
            v_faultCode := 804;
        ELSIF InspectDone AND (NOT InspectRecordComplete OR InspectRecipe <> 82 OR (InspectFeature <> 2 AND ((v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250))) OR (InspectFeature <> 1 AND NOT ((v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)))) THEN
            v_faultFound := TRUE;
            v_faultCode := 805;
        ELSIF InspectDone AND ((((v_state = 205) OR (v_state = 210)) AND (NOT DiameterCoverageComplete OR GaugeSections <> 3 OR MinDiameterMm > MaxDiameterMm)) OR (((v_state = 235) OR (v_state = 240)) AND NOT OpticalCoverageComplete)) THEN
            v_faultFound := TRUE;
            v_faultCode := 806;
        ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) AND (NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) OR NOT (GuardLocked AND ToolHome AND NOT ToolGuided AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased) OR NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) OR NOT (DiameterMethodQualified AND DiameterMasterValid AND GaugeAirQualified AND GaugeSurfaceQualified AND BoreAccessQualified AND BoreDatumQualified) OR NOT (BoreCleanDryVerified AND BoreTempC >= 15.0 AND BoreTempC <= 30.0)) THEN
            v_faultFound := TRUE;
            v_faultCode := 807;
        ELSIF ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 220) AND (v_state <> 230) AND (v_state <> 235) AND (v_state <> 240) AND (v_state <> 250) AND (v_state <> 999)) AND NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome) THEN
            v_faultFound := TRUE;
            v_faultCode := 808;
        ELSIF (MinDiameterMm < 7.5) OR (MinDiameterMm > 8.5) OR (MaxDiameterMm < 7.5) OR (MaxDiameterMm > 8.5) OR (MaxSectionSpreadMm < 0.0) OR (MaxSectionSpreadMm > 0.2) OR (BoreTempC < 0.0) OR (BoreTempC > 80.0) OR (MaxScratchWidthMm < 0.0) OR (MaxScratchWidthMm > 10.0) OR (MaxPitAreaMm2 < 0.0) OR (MaxPitAreaMm2 > 10.0) OR (GaugeSections < 0) OR (GaugeSections > 20) THEN
            v_faultFound := TRUE;
            v_faultCode := 809;
        ELSIF ((v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)) AND NOT (OpticalMethodQualified AND OpticalCalibrationValid AND WindowCleanVerified AND LightingVerified) THEN
            v_faultFound := TRUE;
            v_faultCode := 810;
        END_IF;

        IF v_faultFound THEN
            v_error := v_faultCode;
            v_state := 999;
            v_transition := TRUE;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND BlankQualified AND MaterialQualified AND ToolQualified AND PilotQualified AND SupportQualified AND FixtureQualified AND CoolantQualified AND FilterReady AND ChipReturnClear AND GuardLocked AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT ToolGuided AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome AND DiameterMethodQualified AND DiameterMasterValid AND GaugeAirQualified AND GaugeSurfaceQualified AND BoreAccessQualified AND BoreDatumQualified AND OpticalMethodQualified AND OpticalCalibrationValid AND WindowCleanVerified AND LightingVerified THEN
                        v_Retained := FALSE;
                        v_GuidedSeen := FALSE;
                        v_CoolantSeen := FALSE;
                        v_CycleStarted := FALSE;
                        v_SpeedSeen := FALSE;
                        v_RecordSeen := FALSE;
                        v_ProcessGood := FALSE;
                        v_RejectLatched := FALSE;
                        v_StoppedVerified := FALSE;
                        v_PressureCleared := FALSE;
                        v_RecordCleared := FALSE;
                        v_ToolReturned := FALSE;
                        v_DiameterStarted := FALSE;
                        v_DiameterSeen := FALSE;
                        v_DiameterGood := FALSE;
                        v_DiameterCleared := FALSE;
                        v_DiameterReturned := FALSE;
                        v_OpticalStarted := FALSE;
                        v_OpticalSeen := FALSE;
                        v_OpticalGood := FALSE;
                        v_OpticalCleared := FALSE;
                        v_OpticalReturned := FALSE;
                        v_state := 10;
                        v_transition := TRUE;
                    END_IF;
                10:
                    IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                        v_Retained := TRUE;
                        v_state := 20;
                        v_transition := TRUE;
                    ELSIF v_elapsedMs >= 6000 THEN
                        v_error := 110;
                        v_state := 999;
                        v_transition := TRUE;
                    END_IF;
                20:
                    IF ToolGuided AND NOT ToolHome AND AxisStopped THEN
                        v_GuidedSeen := TRUE;
                        v_state := 25;
                        v_transition := TRUE;
                    ELSIF v_elapsedMs >= 6000 THEN
                        v_error := 120;
                        v_state := 999;
                        v_transition := TRUE;
                    END_IF;
                25:
                    IF CoolantFlow AND CoolantMPa >= 4.0 AND CoolantMPa <= 6.0 AND CoolantLpm >= 6.0 AND CoolantLpm <= 10.0 THEN
                        v_CoolantSeen := TRUE;
                        v_state := 30;
                        v_transition := TRUE;
                    ELSIF v_elapsedMs >= 6000 THEN
                        v_error := 125;
                        v_state := 999;
                        v_transition := TRUE;
                    END_IF;
                30:
                    IF UnitBusy THEN
                        v_CycleStarted := TRUE;
                        v_state := 32;
                        v_transition := TRUE;
                    ELSIF v_elapsedMs >= 6000 THEN
                        v_error := 130;
                        v_state := 999;
                        v_transition := TRUE;
                    END_IF;
                32:
                    IF SpindleAtSpeed AND NOT SpindleStopped AND SpindleRPM >= 7500.0 AND SpindleRPM <= 8500.0 THEN
                        v_SpeedSeen := TRUE;
                        v_state := 35;
                        v_transition := TRUE;
                    ELSIF v_elapsedMs >= 6000 THEN
                        v_error := 132;
                        v_state := 999;
                        v_transition := TRUE;
                    END_IF;
                35:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted AND EndDepthMm >= 80.0 AND EndDepthMm <= 80.1 AND PeakTorqueNm >= 1.0 AND PeakTorqueNm <= 3.0 AND CuttingMs >= 12000 AND CuttingMs <= 20000 THEN
                        v_RecordSeen := TRUE;
                        v_ProcessGood := TRUE;
                        v_state := 40;
                        v_transition := TRUE;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_RecordSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_state := 40;
                        v_transition := TRUE;
                    ELSIF v_elapsedMs >= 30000 THEN
                        v_error := 135;
                        v_state := 999;
                        v_transition := TRUE;
                    END_IF;
                40:
                    IF SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped THEN
                        v_StoppedVerified := TRUE;
                        v_state := 45;
                        v_transition := TRUE;
                    ELSIF v_elapsedMs >= 6000 THEN
                        v_error := 140;
                        v_state := 999;
                        v_transition := TRUE;
                    END_IF;
                45:
                    IF NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased THEN
                        v_PressureCleared := TRUE;
                        v_state := 50;
                        v_transition := TRUE;
                    ELSIF v_elapsedMs >= 6000 THEN
                        v_error := 145;
                        v_state := 999;
                        v_transition := TRUE;
                    END_IF;
                50:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_RecordCleared := TRUE;
                        v_state := 55;
                        v_transition := TRUE;
                    ELSIF v_elapsedMs >= 6000 THEN
                        v_error := 150;
                        v_state := 999;
                        v_transition := TRUE;
                    END_IF;
                55:
                    IF ToolHome AND NOT ToolGuided AND AxisStopped AND v_RejectLatched THEN
                        v_ToolReturned := TRUE;
                        v_state := 60;
                        v_transition := TRUE;
                    ELSIF ToolHome AND NOT ToolGuided AND AxisStopped AND v_ProcessGood AND NOT v_RejectLatched THEN
                        v_ToolReturned := TRUE;
                        v_state := 200;
                        v_transition := TRUE;
                    ELSIF v_elapsedMs >= 6000 THEN
                        v_error := 155;
                        v_state := 999;
                        v_transition := TRUE;
                    END_IF;
                60:
                    IF ClampOpen AND NOT ClampClosed AND v_RejectLatched THEN
                        v_Retained := FALSE;
                        v_state := 91;
                        v_transition := TRUE;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_ProcessGood AND NOT v_RejectLatched AND v_DiameterGood AND v_OpticalGood THEN
                        v_Retained := FALSE;
                        v_state := 90;
                        v_transition := TRUE;
                    ELSIF v_elapsedMs >= 6000 THEN
                        v_error := 160;
                        v_state := 999;
                        v_transition := TRUE;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_state := 0;
                        v_transition := TRUE;
                    END_IF;
                91:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_state := 0;
                        v_transition := TRUE;
                    END_IF;
                200:
                    IF InspectBusy THEN
                        v_DiameterStarted := TRUE;
                        v_state := 205;
                        v_transition := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 300;
                        v_state := 999;
                        v_transition := TRUE;
                    END_IF;
                205:
                    IF InspectDone AND NOT InspectBusy AND MinDiameterMm >= 8.0 AND MaxDiameterMm <= 8.03 AND MaxSectionSpreadMm <= 0.02 THEN
                        v_DiameterSeen := TRUE;
                        v_DiameterGood := TRUE;
                        v_state := 210;
                        v_transition := TRUE;
                    ELSIF InspectDone AND NOT InspectBusy THEN
                        v_DiameterSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_state := 210;
                        v_transition := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 305;
                        v_state := 999;
                        v_transition := TRUE;
                    END_IF;
                210:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                        v_DiameterCleared := TRUE;
                        v_state := 220;
                        v_transition := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 310;
                        v_state := 999;
                        v_transition := TRUE;
                    END_IF;
                220:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome AND v_RejectLatched THEN
                        v_DiameterReturned := TRUE;
                        v_state := 60;
                        v_transition := TRUE;
                    ELSIF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome AND v_DiameterGood AND NOT v_RejectLatched THEN
                        v_DiameterReturned := TRUE;
                        v_state := 230;
                        v_transition := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 320;
                        v_state := 999;
                        v_transition := TRUE;
                    END_IF;
                230:
                    IF InspectBusy THEN
                        v_OpticalStarted := TRUE;
                        v_state := 235;
                        v_transition := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 330;
                        v_state := 999;
                        v_transition := TRUE;
                    END_IF;
                235:
                    IF InspectDone AND NOT InspectBusy AND OpticalAccepted AND MaxScratchWidthMm <= 0.2 AND MaxPitAreaMm2 <= 0.05 THEN
                        v_OpticalSeen := TRUE;
                        v_OpticalGood := TRUE;
                        v_state := 240;
                        v_transition := TRUE;
                    ELSIF InspectDone AND NOT InspectBusy THEN
                        v_OpticalSeen := TRUE;
                        v_RejectLatched := TRUE;
                        v_state := 240;
                        v_transition := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 335;
                        v_state := 999;
                        v_transition := TRUE;
                    END_IF;
                240:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                        v_OpticalCleared := TRUE;
                        v_state := 250;
                        v_transition := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 340;
                        v_state := 999;
                        v_transition := TRUE;
                    END_IF;
                250:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome THEN
                        v_OpticalReturned := TRUE;
                        v_state := 60;
                        v_transition := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_error := 350;
                        v_state := 999;
                        v_transition := TRUE;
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

    ClampCloseCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) OR ((v_state = 999) AND v_Retained AND NOT ClampOpen)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250));
    ClampOpenCmd := (v_state = 60) AND ToolHome AND NOT ToolGuided AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND HandlingPermission AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    PilotInsertCmd := (v_state = 20) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND ToolQualified AND PilotQualified AND SupportQualified AND FixtureQualified AND CoolantQualified AND FilterReady AND ChipReturnClear AND GuardLocked AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    RetractToolCmd := (v_state = 55) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    CoolantCmd := ((v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40)) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    DepressurizeRequest := ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250));
    SpindlePermit := ((v_state = 32) OR (v_state = 35)) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND ToolQualified AND PilotQualified AND SupportQualified AND FixtureQualified AND CoolantQualified AND FilterReady AND ChipReturnClear AND GuardLocked AND ToolGuided AND NOT ToolHome AND CoolantFlow AND CoolantMPa >= 4.0 AND CoolantMPa <= 6.0 AND CoolantLpm >= 6.0 AND CoolantLpm <= 10.0 AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    FeedPermit := (v_state = 35) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND ToolQualified AND PilotQualified AND SupportQualified AND FixtureQualified AND CoolantQualified AND FilterReady AND ChipReturnClear AND GuardLocked AND ToolGuided AND NOT ToolHome AND CoolantFlow AND CoolantMPa >= 4.0 AND CoolantMPa <= 6.0 AND CoolantLpm >= 6.0 AND CoolantLpm <= 10.0 AND SpindleAtSpeed AND NOT SpindleStopped AND SpindleRPM >= 7500.0 AND SpindleRPM <= 8500.0 AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    StopMotionRequest := (((v_state <> 20) AND (v_state <> 32) AND (v_state <> 35) AND (v_state <> 55)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220) OR (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250)));
    UnitExecute := (v_state = 30) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND ToolQualified AND PilotQualified AND SupportQualified AND FixtureQualified AND CoolantQualified AND FilterReady AND ChipReturnClear AND GuardLocked AND ToolGuided AND NOT ToolHome AND CoolantFlow AND CoolantMPa >= 4.0 AND CoolantMPa <= 6.0 AND CoolantLpm >= 6.0 AND CoolantLpm <= 10.0 AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    UnitAck := (v_state = 50);
    UnitAbort := (v_state = 999);
    RequestedRecipe := 81;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := v_RejectLatched OR ((v_state = 999) AND v_CycleStarted);
    UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT ToolGuided AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND HandlingPermission AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    InspectExecute := ((v_state = 200) OR (v_state = 230)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND GuardLocked AND ToolHome AND NOT ToolGuided AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome AND DiameterMethodQualified AND DiameterMasterValid AND GaugeAirQualified AND GaugeSurfaceQualified AND BoreAccessQualified AND BoreDatumQualified AND BoreCleanDryVerified AND BoreTempC >= 15.0 AND BoreTempC <= 30.0 AND ((v_state <> 230) OR (OpticalMethodQualified AND OpticalCalibrationValid AND WindowCleanVerified AND LightingVerified));
    InspectAck := ((v_state = 210) OR (v_state = 240));
    InspectAbort := (v_state = 999);
    InspectRequestedRecipe := 82;
    IF (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250) THEN
        InspectRequestedFeature := 2;
    ELSE
        InspectRequestedFeature := 1;
    END_IF;

END_FUNCTION_BLOCK