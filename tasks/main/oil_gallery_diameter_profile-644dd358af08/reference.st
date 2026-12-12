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
    fb_edge : User_RiseEdge;
    v_startEdge : BOOL;
    v_state : DINT;
    v_oldState : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_retained : BOOL;
    v_guidedSeen : BOOL;
    v_coolantSeen : BOOL;
    v_cycleStarted : BOOL;
    v_speedSeen : BOOL;
    v_recordSeen : BOOL;
    v_processGood : BOOL;
    v_rejectLatched : BOOL;
    v_stoppedVerified : BOOL;
    v_pressureCleared : BOOL;
    v_recordCleared : BOOL;
    v_toolReturned : BOOL;
    v_diameterStarted : BOOL;
    v_diameterSeen : BOOL;
    v_diameterGood : BOOL;
    v_diameterCleared : BOOL;
    v_diameterReturned : BOOL;
    v_opticalStarted : BOOL;
    v_opticalSeen : BOOL;
    v_opticalGood : BOOL;
    v_opticalCleared : BOOL;
    v_opticalReturned : BOOL;
    v_inspectFeatureExpected : DINT;
END_VAR

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    IF v_state = 999 THEN
        IF ResetCmd AND (SafetyOK AND DriveReady AND NOT DriveAlarm AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT ToolGuided AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome AND NOT InspectAlarm) AND (SpindleRPM = SpindleRPM AND SpindleRPM <= 3.4028234663852886e38 AND SpindleRPM >= -3.4028234663852886e38) AND (CoolantMPa = CoolantMPa AND CoolantMPa <= 3.4028234663852886e38 AND CoolantMPa >= -3.4028234663852886e38) AND (CoolantLpm = CoolantLpm AND CoolantLpm <= 3.4028234663852886e38 AND CoolantLpm >= -3.4028234663852886e38) AND (EndDepthMm = EndDepthMm AND EndDepthMm <= 3.4028234663852886e38 AND EndDepthMm >= -3.4028234663852886e38) AND (PeakTorqueNm = PeakTorqueNm AND PeakTorqueNm <= 3.4028234663852886e38 AND PeakTorqueNm >= -3.4028234663852886e38) AND (MinDiameterMm = MinDiameterMm AND MinDiameterMm <= 3.4028234663852886e38 AND MinDiameterMm >= -3.4028234663852886e38) AND (MaxDiameterMm = MaxDiameterMm AND MaxDiameterMm <= 3.4028234663852886e38 AND MaxDiameterMm >= -3.4028234663852886e38) AND (MaxSectionSpreadMm = MaxSectionSpreadMm AND MaxSectionSpreadMm <= 3.4028234663852886e38 AND MaxSectionSpreadMm >= -3.4028234663852886e38) AND (BoreTempC = BoreTempC AND BoreTempC <= 3.4028234663852886e38 AND BoreTempC >= -3.4028234663852886e38) AND (MaxScratchWidthMm = MaxScratchWidthMm AND MaxScratchWidthMm <= 3.4028234663852886e38 AND MaxScratchWidthMm >= -3.4028234663852886e38) AND (MaxPitAreaMm2 = MaxPitAreaMm2 AND MaxPitAreaMm2 <= 3.4028234663852886e38 AND MaxPitAreaMm2 >= -3.4028234663852886e38) THEN
            v_retained := FALSE;
            v_guidedSeen := FALSE;
            v_coolantSeen := FALSE;
            v_cycleStarted := FALSE;
            v_speedSeen := FALSE;
            v_recordSeen := FALSE;
            v_processGood := FALSE;
            v_rejectLatched := FALSE;
            v_stoppedVerified := FALSE;
            v_pressureCleared := FALSE;
            v_recordCleared := FALSE;
            v_toolReturned := FALSE;
            v_diameterStarted := FALSE;
            v_diameterSeen := FALSE;
            v_diameterGood := FALSE;
            v_diameterCleared := FALSE;
            v_diameterReturned := FALSE;
            v_opticalStarted := FALSE;
            v_opticalSeen := FALSE;
            v_opticalGood := FALSE;
            v_opticalCleared := FALSE;
            v_opticalReturned := FALSE;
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
        ELSIF NOT (SpindleRPM = SpindleRPM AND SpindleRPM <= 3.4028234663852886e38 AND SpindleRPM >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (CoolantMPa = CoolantMPa AND CoolantMPa <= 3.4028234663852886e38 AND CoolantMPa >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (CoolantLpm = CoolantLpm AND CoolantLpm <= 3.4028234663852886e38 AND CoolantLpm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT (EndDepthMm = EndDepthMm AND EndDepthMm <= 3.4028234663852886e38 AND EndDepthMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 903;
        ELSIF NOT (PeakTorqueNm = PeakTorqueNm AND PeakTorqueNm <= 3.4028234663852886e38 AND PeakTorqueNm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 904;
        ELSIF NOT (MinDiameterMm = MinDiameterMm AND MinDiameterMm <= 3.4028234663852886e38 AND MinDiameterMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 905;
        ELSIF NOT (MaxDiameterMm = MaxDiameterMm AND MaxDiameterMm <= 3.4028234663852886e38 AND MaxDiameterMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 906;
        ELSIF NOT (MaxSectionSpreadMm = MaxSectionSpreadMm AND MaxSectionSpreadMm <= 3.4028234663852886e38 AND MaxSectionSpreadMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 907;
        ELSIF NOT (BoreTempC = BoreTempC AND BoreTempC <= 3.4028234663852886e38 AND BoreTempC >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 908;
        ELSIF NOT (MaxScratchWidthMm = MaxScratchWidthMm AND MaxScratchWidthMm <= 3.4028234663852886e38 AND MaxScratchWidthMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 909;
        ELSIF NOT (MaxPitAreaMm2 = MaxPitAreaMm2 AND MaxPitAreaMm2 <= 3.4028234663852886e38 AND MaxPitAreaMm2 >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 910;
        ELSIF (NOT DriveReady) OR DriveAlarm OR UnitAlarm THEN
            v_state := 999;
            v_error := 5;
        ELSIF (ClampOpen AND ClampClosed) OR (ToolHome AND ToolGuided) OR (SpindleStopped AND SpindleAtSpeed) OR (UnitBusy AND UnitDone) THEN
            v_state := 999;
            v_error := 6;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND (NOT WorkpiecePresent OR NOT (BlankQualified AND MaterialQualified AND ToolQualified AND PilotQualified AND SupportQualified AND FixtureQualified AND CoolantQualified AND FilterReady AND ChipReturnClear AND GuardLocked)) THEN
            v_state := 999;
            v_error := 7;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
            v_state := 999;
            v_error := 8;
        ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND NOT (ToolGuided AND NOT ToolHome) THEN
            v_state := 999;
            v_error := 9;
        ELSIF ((v_state = 30) OR (v_state = 32) OR (v_state = 35)) AND NOT (CoolantFlow AND CoolantMPa >= 4.0 AND CoolantMPa <= 6.0 AND CoolantLpm >= 6.0 AND CoolantLpm <= 10.0) THEN
            v_state := 999;
            v_error := 10;
        ELSIF (v_state = 35) AND UnitBusy AND NOT (SpindleAtSpeed AND NOT SpindleStopped AND SpindleRPM >= 7500.0 AND SpindleRPM <= 8500.0) THEN
            v_state := 999;
            v_error := 11;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 90) OR (v_state = 91)) AND NOT (SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0) THEN
            v_state := 999;
            v_error := 12;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 55) OR (v_state = 60) OR (v_state = 90) OR (v_state = 91)) AND NOT (NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased) THEN
            v_state := 999;
            v_error := 13;
        ELSIF UnitBusy AND ((v_state <> 30) AND (v_state <> 32) AND (v_state <> 35)) THEN
            v_state := 999;
            v_error := 14;
        ELSIF UnitDone AND ((v_state <> 35) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50)) THEN
            v_state := 999;
            v_error := 15;
        ELSIF ((v_state = 32) OR (v_state = 35)) AND NOT UnitBusy AND NOT UnitDone THEN
            v_state := 999;
            v_error := 16;
        ELSIF UnitDone AND (NOT RecordComplete OR NOT DepthCoverageComplete OR ResultRecipe <> 81) THEN
            v_state := 999;
            v_error := 17;
        ELSIF ((v_state <> 30) AND (v_state <> 32) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
            v_state := 999;
            v_error := 18;
        ELSIF (SpindleRPM < 0.0) OR (SpindleRPM > 9000.0) OR (CoolantMPa < 0.0) OR (CoolantMPa > 8.0) OR (CoolantLpm < 0.0) OR (CoolantLpm > 15.0) OR (EndDepthMm < 0.0) OR (EndDepthMm > 100.0) OR (PeakTorqueNm < 0.0) OR (PeakTorqueNm > 5.0) OR (CuttingMs < 0) OR (CuttingMs > 60000) THEN
            v_state := 999;
            v_error := 19;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 90) OR (v_state = 91)) AND NOT AxisStopped THEN
            v_state := 999;
            v_error := 20;
        ELSIF InspectAlarm THEN
            v_state := 999;
            v_error := 801;
        ELSIF InspectBusy AND InspectDone THEN
            v_state := 999;
            v_error := 802;
        ELSIF InspectDone AND ((v_state <> 205) AND (v_state <> 210)) THEN
            v_state := 999;
            v_error := 803;
        ELSIF (v_state = 205) AND NOT InspectBusy AND NOT InspectDone THEN
            v_state := 999;
            v_error := 804;
        ELSE
            IF (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250) THEN
                v_inspectFeatureExpected := 2;
            ELSE
                v_inspectFeatureExpected := 1;
            END_IF;
            IF InspectDone AND (NOT InspectRecordComplete OR InspectRecipe <> 82 OR InspectFeature <> v_inspectFeatureExpected) THEN
                v_state := 999;
                v_error := 805;
            ELSIF InspectDone AND (((v_state = 205) OR (v_state = 210)) AND (NOT DiameterCoverageComplete OR GaugeSections <> 3 OR MinDiameterMm > MaxDiameterMm)) THEN
                v_state := 999;
                v_error := 806;
            ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220)) AND (NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) OR NOT (GuardLocked AND ToolHome AND NOT ToolGuided AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased) OR NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) OR NOT (DiameterMethodQualified AND DiameterMasterValid AND GaugeAirQualified AND GaugeSurfaceQualified AND BoreAccessQualified AND BoreDatumQualified) OR NOT (BoreCleanDryVerified AND BoreTempC >= 15.0 AND BoreTempC <= 30.0)) THEN
                v_state := 999;
                v_error := 807;
            ELSIF ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 220) AND (v_state <> 999)) AND NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome) THEN
                v_state := 999;
                v_error := 808;
            ELSIF (MinDiameterMm < 7.5) OR (MinDiameterMm > 8.5) OR (MaxDiameterMm < 7.5) OR (MaxDiameterMm > 8.5) OR (MaxSectionSpreadMm < 0.0) OR (MaxSectionSpreadMm > 0.2) OR (BoreTempC < 0.0) OR (BoreTempC > 80.0) OR (MaxScratchWidthMm < 0.0) OR (MaxScratchWidthMm > 10.0) OR (MaxPitAreaMm2 < 0.0) OR (MaxPitAreaMm2 > 10.0) OR (GaugeSections < 0) OR (GaugeSections > 20) THEN
                v_state := 999;
                v_error := 809;
            ELSE
                CASE v_state OF
                    0:
                        IF AutoMode AND v_startEdge AND WorkpiecePresent AND BlankQualified AND MaterialQualified AND ToolQualified AND PilotQualified AND SupportQualified AND FixtureQualified AND CoolantQualified AND FilterReady AND ChipReturnClear AND GuardLocked AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT ToolGuided AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome AND DiameterMethodQualified AND DiameterMasterValid AND GaugeAirQualified AND GaugeSurfaceQualified AND BoreAccessQualified AND BoreDatumQualified THEN
                            v_state := 10;
                            v_retained := FALSE;
                            v_guidedSeen := FALSE;
                            v_coolantSeen := FALSE;
                            v_cycleStarted := FALSE;
                            v_speedSeen := FALSE;
                            v_recordSeen := FALSE;
                            v_processGood := FALSE;
                            v_rejectLatched := FALSE;
                            v_stoppedVerified := FALSE;
                            v_pressureCleared := FALSE;
                            v_recordCleared := FALSE;
                            v_toolReturned := FALSE;
                            v_diameterStarted := FALSE;
                            v_diameterSeen := FALSE;
                            v_diameterGood := FALSE;
                            v_diameterCleared := FALSE;
                            v_diameterReturned := FALSE;
                            v_opticalStarted := FALSE;
                            v_opticalSeen := FALSE;
                            v_opticalGood := FALSE;
                            v_opticalCleared := FALSE;
                            v_opticalReturned := FALSE;
                        END_IF;
                    10:
                        IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                            v_state := 20;
                            v_retained := TRUE;
                        ELSIF v_elapsedMs >= 6000 THEN
                            v_state := 999;
                            v_error := 110;
                        END_IF;
                    20:
                        IF ToolGuided AND NOT ToolHome AND AxisStopped THEN
                            v_state := 25;
                            v_guidedSeen := TRUE;
                        ELSIF v_elapsedMs >= 6000 THEN
                            v_state := 999;
                            v_error := 120;
                        END_IF;
                    25:
                        IF CoolantFlow AND CoolantMPa >= 4.0 AND CoolantMPa <= 6.0 AND CoolantLpm >= 6.0 AND CoolantLpm <= 10.0 THEN
                            v_state := 30;
                            v_coolantSeen := TRUE;
                        ELSIF v_elapsedMs >= 6000 THEN
                            v_state := 999;
                            v_error := 125;
                        END_IF;
                    30:
                        IF UnitBusy THEN
                            v_state := 32;
                            v_cycleStarted := TRUE;
                        ELSIF v_elapsedMs >= 6000 THEN
                            v_state := 999;
                            v_error := 130;
                        END_IF;
                    32:
                        IF SpindleAtSpeed AND NOT SpindleStopped AND SpindleRPM >= 7500.0 AND SpindleRPM <= 8500.0 THEN
                            v_state := 35;
                            v_speedSeen := TRUE;
                        ELSIF v_elapsedMs >= 6000 THEN
                            v_state := 999;
                            v_error := 132;
                        END_IF;
                    35:
                        IF UnitDone AND NOT UnitBusy AND RecordAccepted AND EndDepthMm >= 80.0 AND EndDepthMm <= 80.1 AND PeakTorqueNm >= 1.0 AND PeakTorqueNm <= 3.0 AND CuttingMs >= 12000 AND CuttingMs <= 20000 THEN
                            v_state := 40;
                            v_recordSeen := TRUE;
                            v_processGood := TRUE;
                        ELSIF UnitDone AND NOT UnitBusy THEN
                            v_state := 40;
                            v_recordSeen := TRUE;
                            v_rejectLatched := TRUE;
                        ELSIF v_elapsedMs >= 30000 THEN
                            v_state := 999;
                            v_error := 135;
                        END_IF;
                    40:
                        IF SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped THEN
                            v_state := 45;
                            v_stoppedVerified := TRUE;
                        ELSIF v_elapsedMs >= 6000 THEN
                            v_state := 999;
                            v_error := 140;
                        END_IF;
                    45:
                        IF NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased THEN
                            v_state := 50;
                            v_pressureCleared := TRUE;
                        ELSIF v_elapsedMs >= 6000 THEN
                            v_state := 999;
                            v_error := 145;
                        END_IF;
                    50:
                        IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                            v_state := 55;
                            v_recordCleared := TRUE;
                        ELSIF v_elapsedMs >= 6000 THEN
                            v_state := 999;
                            v_error := 150;
                        END_IF;
                    55:
                        IF ToolHome AND NOT ToolGuided AND AxisStopped AND v_rejectLatched THEN
                            v_state := 60;
                            v_toolReturned := TRUE;
                        ELSIF ToolHome AND NOT ToolGuided AND AxisStopped AND v_processGood AND NOT v_rejectLatched THEN
                            v_state := 200;
                            v_toolReturned := TRUE;
                        ELSIF v_elapsedMs >= 6000 THEN
                            v_state := 999;
                            v_error := 155;
                        END_IF;
                    60:
                        IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
                            v_state := 91;
                            v_retained := FALSE;
                        ELSIF ClampOpen AND NOT ClampClosed AND v_processGood AND NOT v_rejectLatched AND v_diameterGood THEN
                            v_state := 90;
                            v_retained := FALSE;
                        ELSIF v_elapsedMs >= 6000 THEN
                            v_state := 999;
                            v_error := 160;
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
                            v_state := 205;
                            v_diameterStarted := TRUE;
                        ELSIF v_elapsedMs >= 5000 THEN
                            v_state := 999;
                            v_error := 300;
                        END_IF;
                    205:
                        IF InspectDone AND NOT InspectBusy AND MinDiameterMm >= 8.0 AND MaxDiameterMm <= 8.03 AND MaxSectionSpreadMm <= 0.02 THEN
                            v_state := 210;
                            v_diameterSeen := TRUE;
                            v_diameterGood := TRUE;
                        ELSIF InspectDone AND NOT InspectBusy THEN
                            v_state := 210;
                            v_diameterSeen := TRUE;
                            v_rejectLatched := TRUE;
                        ELSIF v_elapsedMs >= 5000 THEN
                            v_state := 999;
                            v_error := 305;
                        END_IF;
                    210:
                        IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                            v_state := 220;
                            v_diameterCleared := TRUE;
                        ELSIF v_elapsedMs >= 5000 THEN
                            v_state := 999;
                            v_error := 310;
                        END_IF;
                    220:
                        IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome THEN
                            v_state := 60;
                            v_diameterReturned := TRUE;
                        ELSIF v_elapsedMs >= 5000 THEN
                            v_state := 999;
                            v_error := 320;
                        END_IF;
                END_CASE;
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
    ClampCloseCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) OR ((v_state = 999) AND v_retained AND NOT ClampOpen)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220));
    ClampOpenCmd := ((v_state = 60) AND ToolHome AND NOT ToolGuided AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND HandlingPermission) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    PilotInsertCmd := ((v_state = 20) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND ToolQualified AND PilotQualified AND SupportQualified AND FixtureQualified AND CoolantQualified AND FilterReady AND ChipReturnClear AND GuardLocked AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    RetractToolCmd := ((v_state = 55) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    CoolantCmd := ((v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40)) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    DepressurizeRequest := ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220));
    SpindlePermit := ((v_state = 32) OR (v_state = 35)) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND ToolQualified AND PilotQualified AND SupportQualified AND FixtureQualified AND CoolantQualified AND FilterReady AND ChipReturnClear AND GuardLocked AND ToolGuided AND NOT ToolHome AND CoolantFlow AND CoolantMPa >= 4.0 AND CoolantMPa <= 6.0 AND CoolantLpm >= 6.0 AND CoolantLpm <= 10.0 AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    FeedPermit := (v_state = 35) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND ToolQualified AND PilotQualified AND SupportQualified AND FixtureQualified AND CoolantQualified AND FilterReady AND ChipReturnClear AND GuardLocked AND ToolGuided AND NOT ToolHome AND CoolantFlow AND CoolantMPa >= 4.0 AND CoolantMPa <= 6.0 AND CoolantLpm >= 6.0 AND CoolantLpm <= 10.0 AND SpindleAtSpeed AND NOT SpindleStopped AND SpindleRPM >= 7500.0 AND SpindleRPM <= 8500.0 AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    StopMotionRequest := ((v_state <> 20) AND (v_state <> 32) AND (v_state <> 35) AND (v_state <> 55)) OR ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220));
    UnitExecute := (v_state = 30) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND MaterialQualified AND ToolQualified AND PilotQualified AND SupportQualified AND FixtureQualified AND CoolantQualified AND FilterReady AND ChipReturnClear AND GuardLocked AND ToolGuided AND NOT ToolHome AND CoolantFlow AND CoolantMPa >= 4.0 AND CoolantMPa <= 6.0 AND CoolantLpm >= 6.0 AND CoolantLpm <= 10.0 AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    UnitAck := (v_state = 50);
    UnitAbort := (v_state = 999);
    RequestedRecipe := 81;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := v_rejectLatched OR ((v_state = 999) AND v_cycleStarted);
    UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND ClampOpen AND NOT ClampClosed AND ToolHome AND NOT ToolGuided AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND HandlingPermission AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome;
    InspectExecute := (v_state = 200) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND GuardLocked AND ToolHome AND NOT ToolGuided AND SpindleStopped AND NOT SpindleAtSpeed AND SpindleRPM <= 1.0 AND AxisStopped AND NOT CoolantFlow AND CoolantMPa <= 0.1 AND CoolantLpm <= 0.1 AND PressureReleased AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadsHome AND DiameterMethodQualified AND DiameterMasterValid AND GaugeAirQualified AND GaugeSurfaceQualified AND BoreAccessQualified AND BoreDatumQualified AND BoreCleanDryVerified AND BoreTempC >= 15.0 AND BoreTempC <= 30.0;
    InspectAck := (v_state = 210);
    InspectAbort := (v_state = 999);
    InspectRequestedRecipe := 82;
    IF (v_state = 230) OR (v_state = 235) OR (v_state = 240) OR (v_state = 250) THEN
        InspectRequestedFeature := 2;
    ELSE
        InspectRequestedFeature := 1;
    END_IF;
END_FUNCTION_BLOCK