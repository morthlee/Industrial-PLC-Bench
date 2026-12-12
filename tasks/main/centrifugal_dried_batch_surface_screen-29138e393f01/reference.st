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
    LidClosed : BOOL;
    BasketLocated : BOOL;
    BasketQualified : BOOL;
    LoadBalanced : BOOL;
    PartsCompatible : BOOL;
    DrainOpenVerified : BOOL;
    ExhaustOK : BOOL;
    SafeUnlockPermission : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    FanReady : BOOL;
    HeaterReady : BOOL;
    HeaterOff : BOOL;
    RotorStopped : BOOL;
    UnitReady : BOOL;
    UnitBusy : BOOL;
    UnitDone : BOOL;
    UnitAlarm : BOOL;
    RecordComplete : BOOL;
    CoverageComplete : BOOL;
    RecordAccepted : BOOL;
    RotorRpm : REAL;
    AirM3s : REAL;
    PartTempC : REAL;
    RecordDurationSec : REAL;
    RecordMinTempC : REAL;
    RecordMaxTempC : REAL;
    RecordMinRpm : REAL;
    RecordMaxRpm : REAL;
    LoadCount : DINT;
    ResultRecipe : DINT;
    InspectReady : BOOL;
    InspectBusy : BOOL;
    InspectDone : BOOL;
    InspectAlarm : BOOL;
    InspectHandlerHome : BOOL;
    InspectMethodQualified : BOOL;
    InspectCalibrationValid : BOOL;
    LightingQualified : BOOL;
    ReferenceModelQualified : BOOL;
    FixtureAccessQualified : BOOL;
    InspectGuardLocked : BOOL;
    BasketAtDryer : BOOL;
    InspectRecordComplete : BOOL;
    BatchIdentityValid : BOOL;
    PerPartIdentityValid : BOOL;
    SurfaceCoverageComplete : BOOL;
    ScratchCoverageComplete : BOOL;
    DrySurfaceVerified : BOOL;
    PartPoseVerified : BOOL;
    InspectRecipe : DINT;
    MeasuredPartCount : DINT;
    UniquePartCount : DINT;
    ReturnedPartCount : DINT;
    MaxFlawAreaPct : REAL;
    MaxScratchWidthMm : REAL;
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
    FanRunRequest : BOOL;
    SpinPermit : BOOL;
    HeatPermit : BOOL;
    HeaterOffRequest : BOOL;
    RotorStopRequest : BOOL;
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
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_retained : BOOL := FALSE;
    v_airEstablished : BOOL := FALSE;
    v_started : BOOL := FALSE;
    v_spinSeen : BOOL := FALSE;
    v_heatSeen : BOOL := FALSE;
    v_finished : BOOL := FALSE;
    v_heaterOffSeen : BOOL := FALSE;
    v_coolStoppedSeen : BOOL := FALSE;
    v_recordSeen : BOOL := FALSE;
    v_processGood : BOOL := FALSE;
    v_recordCleared : BOOL := FALSE;
    v_fanStoppedSeen : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_inspectStarted : BOOL := FALSE;
    v_inspectSeen : BOOL := FALSE;
    v_inspectGood : BOOL := FALSE;
    v_inspectCleared : BOOL := FALSE;
    v_inspectReturned : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_faultTriggered : BOOL;
    v_faultCode : DINT;
    fb_edge : User_RisingEdge;
END_VAR

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    v_resetGuard := (SafetyOK AND DriveReady AND NOT DriveAlarm AND FanReady AND HeaterReady AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND HeaterOff AND PartTempC <= 40.0 AND RotorStopped AND RotorRpm <= 1.0 AND AirM3s <= 0.005 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHandlerHome AND BasketAtDryer AND ReturnedPartCount = 10 AND NOT InspectAlarm) AND (RotorRpm = RotorRpm AND RotorRpm <= 3.4028234663852886e38 AND RotorRpm >= -3.4028234663852886e38) AND (AirM3s = AirM3s AND AirM3s <= 3.4028234663852886e38 AND AirM3s >= -3.4028234663852886e38) AND (PartTempC = PartTempC AND PartTempC <= 3.4028234663852886e38 AND PartTempC >= -3.4028234663852886e38) AND (RecordDurationSec = RecordDurationSec AND RecordDurationSec <= 3.4028234663852886e38 AND RecordDurationSec >= -3.4028234663852886e38) AND (RecordMinTempC = RecordMinTempC AND RecordMinTempC <= 3.4028234663852886e38 AND RecordMinTempC >= -3.4028234663852886e38) AND (RecordMaxTempC = RecordMaxTempC AND RecordMaxTempC <= 3.4028234663852886e38 AND RecordMaxTempC >= -3.4028234663852886e38) AND (RecordMinRpm = RecordMinRpm AND RecordMinRpm <= 3.4028234663852886e38 AND RecordMinRpm >= -3.4028234663852886e38) AND (RecordMaxRpm = RecordMaxRpm AND RecordMaxRpm <= 3.4028234663852886e38 AND RecordMaxRpm >= -3.4028234663852886e38) AND (MaxFlawAreaPct = MaxFlawAreaPct AND MaxFlawAreaPct <= 3.4028234663852886e38 AND MaxFlawAreaPct >= -3.4028234663852886e38) AND (MaxScratchWidthMm = MaxScratchWidthMm AND MaxScratchWidthMm <= 3.4028234663852886e38 AND MaxScratchWidthMm >= -3.4028234663852886e38);

    v_faultTriggered := FALSE;
    v_faultCode := 0;

    IF v_state = 999 THEN
        IF ResetCmd AND v_resetGuard THEN
            v_retained := FALSE;
            v_airEstablished := FALSE;
            v_started := FALSE;
            v_spinSeen := FALSE;
            v_heatSeen := FALSE;
            v_finished := FALSE;
            v_heaterOffSeen := FALSE;
            v_coolStoppedSeen := FALSE;
            v_recordSeen := FALSE;
            v_processGood := FALSE;
            v_recordCleared := FALSE;
            v_fanStoppedSeen := FALSE;
            v_rejectLatched := FALSE;
            v_inspectStarted := FALSE;
            v_inspectSeen := FALSE;
            v_inspectGood := FALSE;
            v_inspectCleared := FALSE;
            v_inspectReturned := FALSE;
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
        ELSIF NOT (RotorRpm = RotorRpm AND RotorRpm <= 3.4028234663852886e38 AND RotorRpm >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 900;
        ELSIF NOT (AirM3s = AirM3s AND AirM3s <= 3.4028234663852886e38 AND AirM3s >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 901;
        ELSIF NOT (PartTempC = PartTempC AND PartTempC <= 3.4028234663852886e38 AND PartTempC >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 902;
        ELSIF NOT (RecordDurationSec = RecordDurationSec AND RecordDurationSec <= 3.4028234663852886e38 AND RecordDurationSec >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 903;
        ELSIF NOT (RecordMinTempC = RecordMinTempC AND RecordMinTempC <= 3.4028234663852886e38 AND RecordMinTempC >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 904;
        ELSIF NOT (RecordMaxTempC = RecordMaxTempC AND RecordMaxTempC <= 3.4028234663852886e38 AND RecordMaxTempC >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 905;
        ELSIF NOT (RecordMinRpm = RecordMinRpm AND RecordMinRpm <= 3.4028234663852886e38 AND RecordMinRpm >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 906;
        ELSIF NOT (RecordMaxRpm = RecordMaxRpm AND RecordMaxRpm <= 3.4028234663852886e38 AND RecordMaxRpm >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 907;
        ELSIF NOT (MaxFlawAreaPct = MaxFlawAreaPct AND MaxFlawAreaPct <= 3.4028234663852886e38 AND MaxFlawAreaPct >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 908;
        ELSIF NOT (MaxScratchWidthMm = MaxScratchWidthMm AND MaxScratchWidthMm <= 3.4028234663852886e38 AND MaxScratchWidthMm >= -3.4028234663852886e38) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 909;
        ELSIF (NOT DriveReady) OR DriveAlarm OR (NOT FanReady) OR (NOT HeaterReady) OR UnitAlarm THEN
            v_faultTriggered := TRUE;
            v_faultCode := 5;
        ELSIF (ClampOpen AND ClampClosed) OR (UnitBusy AND UnitDone) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 6;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND (NOT WorkpiecePresent OR NOT (LidClosed AND BasketLocated AND BasketQualified AND LoadBalanced AND PartsCompatible AND DrainOpenVerified AND ExhaustOK AND LoadCount = 10)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 7;
        ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 8;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND NOT (AirM3s >= 0.08 AND AirM3s <= 0.12) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 9;
        ELSIF ((v_state = 28) OR (v_state = 30)) AND NOT (NOT RotorStopped AND RotorRpm >= 800.0 AND RotorRpm <= 1000.0) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 10;
        ELSIF (v_state = 30) AND NOT (NOT HeaterOff AND PartTempC >= 80.0 AND PartTempC <= 90.0) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 11;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT (RotorStopped AND RotorRpm <= 1.0) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 12;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT HeaterOff THEN
            v_faultTriggered := TRUE;
            v_faultCode := 13;
        ELSIF ((v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND PartTempC > 40.0 THEN
            v_faultTriggered := TRUE;
            v_faultCode := 14;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20)) AND UnitDone THEN
            v_faultTriggered := TRUE;
            v_faultCode := 15;
        ELSIF ((v_state = 25) OR (v_state = 28) OR (v_state = 30)) AND NOT (UnitBusy OR UnitDone) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 16;
        ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45)) AND (NOT UnitDone OR UnitBusy) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 17;
        ELSIF (v_state = 45) AND (NOT RecordComplete OR NOT CoverageComplete OR ResultRecipe <> 95 OR RecordMinTempC > RecordMaxTempC OR RecordMinRpm > RecordMaxRpm) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 18;
        ELSIF (RotorRpm > 1100.0) OR (PartTempC > 95.0) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 19;
        ELSIF (RotorRpm < 0.0) OR (AirM3s < 0.0) OR (AirM3s > 0.2) OR (PartTempC < 0.0) OR (RecordDurationSec < 0.0) OR (RecordDurationSec > 1000.0) OR (RecordMinTempC < 0.0) OR (RecordMaxTempC > 150.0) OR (RecordMinRpm < 0.0) OR (RecordMaxRpm > 2000.0) OR (LoadCount < 0) OR (LoadCount > 20) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 20;
        ELSIF InspectAlarm THEN
            v_faultTriggered := TRUE;
            v_faultCode := 801;
        ELSIF InspectBusy AND InspectDone THEN
            v_faultTriggered := TRUE;
            v_faultCode := 802;
        ELSIF InspectDone AND ((v_state <> 205) AND (v_state <> 210)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 803;
        ELSIF (v_state = 205) AND NOT (InspectBusy OR InspectDone) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 804;
        ELSIF InspectDone AND (NOT InspectRecordComplete OR InspectRecipe <> 97 OR NOT BatchIdentityValid OR NOT PerPartIdentityValid OR MeasuredPartCount <> 10 OR UniquePartCount <> 10) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 805;
        ELSIF InspectDone AND (NOT SurfaceCoverageComplete OR NOT ScratchCoverageComplete OR NOT DrySurfaceVerified OR NOT PartPoseVerified) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 806;
        ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220)) AND (NOT WorkpiecePresent OR NOT (ClampOpen AND NOT ClampClosed AND HeaterOff AND PartTempC <= 40.0 AND RotorStopped AND RotorRpm <= 1.0 AND AirM3s <= 0.005 AND UnitReady AND NOT UnitBusy AND NOT UnitDone) OR NOT (InspectMethodQualified AND InspectCalibrationValid AND LightingQualified AND ReferenceModelQualified AND FixtureAccessQualified AND InspectGuardLocked)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 807;
        ELSIF ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 220) AND (v_state <> 999)) AND NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHandlerHome AND BasketAtDryer AND ReturnedPartCount = 10) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 808;
        ELSIF (MaxFlawAreaPct < 0.0) OR (MaxFlawAreaPct > 100.0) OR (MaxScratchWidthMm < 0.0) OR (MaxScratchWidthMm > 10.0) OR (MeasuredPartCount < 0) OR (MeasuredPartCount > 20) OR (UniquePartCount < 0) OR (UniquePartCount > 20) OR (ReturnedPartCount < 0) OR (ReturnedPartCount > 20) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 809;
        END_IF;

        IF v_faultTriggered THEN
            v_state := 999;
            v_error := v_faultCode;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND LidClosed AND BasketLocated AND BasketQualified AND LoadBalanced AND PartsCompatible AND DrainOpenVerified AND ExhaustOK AND LoadCount = 10 AND HeaterOff AND PartTempC <= 40.0 AND RotorStopped AND RotorRpm <= 1.0 AND AirM3s <= 0.005 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHandlerHome AND BasketAtDryer AND ReturnedPartCount = 10 AND InspectMethodQualified AND InspectCalibrationValid AND LightingQualified AND ReferenceModelQualified AND FixtureAccessQualified AND InspectGuardLocked THEN
                        v_state := 10;
                        v_retained := FALSE;
                        v_airEstablished := FALSE;
                        v_started := FALSE;
                        v_spinSeen := FALSE;
                        v_heatSeen := FALSE;
                        v_finished := FALSE;
                        v_heaterOffSeen := FALSE;
                        v_coolStoppedSeen := FALSE;
                        v_recordSeen := FALSE;
                        v_processGood := FALSE;
                        v_recordCleared := FALSE;
                        v_fanStoppedSeen := FALSE;
                        v_rejectLatched := FALSE;
                        v_inspectStarted := FALSE;
                        v_inspectSeen := FALSE;
                        v_inspectGood := FALSE;
                        v_inspectCleared := FALSE;
                        v_inspectReturned := FALSE;
                    END_IF;
                10:
                    IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                        v_state := 15;
                        v_retained := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                15:
                    IF AirM3s >= 0.08 AND AirM3s <= 0.12 THEN
                        v_state := 20;
                        v_airEstablished := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 115;
                    END_IF;
                20:
                    IF UnitBusy THEN
                        v_state := 25;
                        v_started := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                25:
                    IF NOT RotorStopped AND RotorRpm >= 800.0 AND RotorRpm <= 1000.0 THEN
                        v_state := 28;
                        v_spinSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 125;
                    END_IF;
                28:
                    IF NOT HeaterOff AND PartTempC >= 80.0 AND PartTempC <= 90.0 THEN
                        v_state := 30;
                        v_heatSeen := TRUE;
                    ELSIF v_elapsedMs >= 15000 THEN
                        v_state := 999;
                        v_error := 128;
                    END_IF;
                30:
                    IF UnitDone AND NOT UnitBusy THEN
                        v_state := 35;
                        v_finished := TRUE;
                    ELSIF v_elapsedMs >= 70000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                35:
                    IF HeaterOff THEN
                        v_state := 40;
                        v_heaterOffSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 135;
                    END_IF;
                40:
                    IF HeaterOff AND PartTempC <= 40.0 AND RotorStopped AND RotorRpm <= 1.0 THEN
                        v_state := 45;
                        v_coolStoppedSeen := TRUE;
                    ELSIF v_elapsedMs >= 15000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                45:
                    IF RecordAccepted AND RecordDurationSec >= 60.0 AND RecordDurationSec <= 70.0 AND RecordMinTempC >= 80.0 AND RecordMaxTempC <= 90.0 AND RecordMinRpm >= 800.0 AND RecordMaxRpm <= 1000.0 THEN
                        v_state := 50;
                        v_recordSeen := TRUE;
                        v_processGood := TRUE;
                    ELSIF TRUE THEN
                        v_state := 50;
                        v_recordSeen := TRUE;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 145;
                    END_IF;
                50:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_state := 55;
                        v_recordCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                55:
                    IF AirM3s <= 0.005 THEN
                        v_state := 60;
                        v_fanStoppedSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 155;
                    END_IF;
                60:
                    IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
                        v_state := 91;
                        v_retained := FALSE;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_processGood AND NOT v_rejectLatched THEN
                        v_state := 200;
                        v_retained := FALSE;
                    ELSIF v_elapsedMs >= 5000 THEN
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
                        v_inspectStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 300;
                    END_IF;
                205:
                    IF InspectDone AND NOT InspectBusy AND MaxFlawAreaPct <= 0.5 AND MaxScratchWidthMm <= 0.05 THEN
                        v_state := 210;
                        v_inspectSeen := TRUE;
                        v_inspectGood := TRUE;
                    ELSIF InspectDone AND NOT InspectBusy THEN
                        v_state := 210;
                        v_inspectSeen := TRUE;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 15000 THEN
                        v_state := 999;
                        v_error := 305;
                    END_IF;
                210:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                        v_state := 220;
                        v_inspectCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 310;
                    END_IF;
                220:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHandlerHome AND BasketAtDryer AND ReturnedPartCount = 10 AND v_rejectLatched THEN
                        v_state := 91;
                        v_inspectReturned := TRUE;
                    ELSIF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHandlerHome AND BasketAtDryer AND ReturnedPartCount = 10 AND v_inspectGood AND NOT v_rejectLatched THEN
                        v_state := 90;
                        v_inspectReturned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 320;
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
    ClampCloseCmd := (((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 10)) OR ((v_state = 999) AND v_retained AND NOT ClampOpen)) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHandlerHome AND BasketAtDryer AND ReturnedPartCount = 10;
    ClampOpenCmd := ((v_state = 60) AND HeaterOff AND PartTempC <= 40.0 AND RotorStopped AND RotorRpm <= 1.0 AND AirM3s <= 0.005 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND LidClosed AND BasketLocated AND BasketQualified AND LoadBalanced AND PartsCompatible AND DrainOpenVerified AND ExhaustOK AND LoadCount = 10 AND SafeUnlockPermission) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHandlerHome AND BasketAtDryer AND ReturnedPartCount = 10;
    FanRunRequest := ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHandlerHome AND BasketAtDryer AND ReturnedPartCount = 10;
    SpinPermit := (((v_state = 25) OR (v_state = 28) OR (v_state = 30)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND LidClosed AND BasketLocated AND BasketQualified AND LoadBalanced AND PartsCompatible AND DrainOpenVerified AND ExhaustOK AND LoadCount = 10 AND AirM3s >= 0.08 AND AirM3s <= 0.12) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHandlerHome AND BasketAtDryer AND ReturnedPartCount = 10;
    HeatPermit := (((v_state = 28) OR (v_state = 30)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND LidClosed AND BasketLocated AND BasketQualified AND LoadBalanced AND PartsCompatible AND DrainOpenVerified AND ExhaustOK AND LoadCount = 10 AND AirM3s >= 0.08 AND AirM3s <= 0.12 AND NOT RotorStopped AND RotorRpm >= 800.0 AND RotorRpm <= 1000.0 AND PartTempC <= 90.0) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHandlerHome AND BasketAtDryer AND ReturnedPartCount = 10;
    HeaterOffRequest := ((v_state <> 28) AND (v_state <> 30));
    RotorStopRequest := ((v_state <> 25) AND (v_state <> 28) AND (v_state <> 30));
    UnitExecute := ((v_state = 20) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND LidClosed AND BasketLocated AND BasketQualified AND LoadBalanced AND PartsCompatible AND DrainOpenVerified AND ExhaustOK AND LoadCount = 10 AND AirM3s >= 0.08 AND AirM3s <= 0.12 AND HeaterOff AND PartTempC <= 40.0 AND RotorStopped AND RotorRpm <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHandlerHome AND BasketAtDryer AND ReturnedPartCount = 10;
    UnitAck := (v_state = 50);
    UnitAbort := (v_state = 999);
    RequestedRecipe := 95;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := v_rejectLatched OR ((v_state = 999) AND v_started);
    UnloadPermit := (((v_state = 90) OR (v_state = 91)) AND ClampOpen AND NOT ClampClosed AND HeaterOff AND PartTempC <= 40.0 AND RotorStopped AND RotorRpm <= 1.0 AND AirM3s <= 0.005 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SafeUnlockPermission) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHandlerHome AND BasketAtDryer AND ReturnedPartCount = 10;
    InspectExecute := (v_state = 200) AND v_processGood AND NOT v_rejectLatched AND ClampOpen AND NOT ClampClosed AND HeaterOff AND PartTempC <= 40.0 AND RotorStopped AND RotorRpm <= 1.0 AND AirM3s <= 0.005 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectMethodQualified AND InspectCalibrationValid AND LightingQualified AND ReferenceModelQualified AND FixtureAccessQualified AND InspectGuardLocked AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHandlerHome AND BasketAtDryer AND ReturnedPartCount = 10;
    InspectAck := (v_state = 210);
    InspectAbort := (v_state = 999);
    InspectRequestedRecipe := 97;

END_FUNCTION_BLOCK