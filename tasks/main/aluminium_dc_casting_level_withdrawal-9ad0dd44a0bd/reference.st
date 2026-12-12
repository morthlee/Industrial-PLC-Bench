FUNCTION_BLOCK User_RiseEdge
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
    RecipeQualified : BOOL;
    AlloyMatched : BOOL;
    MoldQualified : BOOL;
    StarterLocated : BOOL;
    PitClear : BOOL;
    PitLevelOK : BOOL;
    LubricationOK : BOOL;
    MeasurementsValid : BOOL;
    ProtectionReady : BOOL;
    ProtectionTrip : BOOL;
    WaterCircuitPermitted : BOOL;
    WaterLeak : BOOL;
    BleedOut : BOOL;
    DriveReady : BOOL;
    MetalSupplyReady : BOOL;
    FeedClosed : BOOL;
    FeedStopped : BOOL;
    DriveStopped : BOOL;
    ShellEstablished : BOOL;
    EndCastCmd : BOOL;
    TailClear : BOOL;
    NoLiquidMetal : BOOL;
    CoolingReleasePermit : BOOL;
    RecordStored : BOOL;
    RecordAlarm : BOOL;
    MoldLevelMm : REAL;
    PrimaryLmin : REAL;
    SecondaryLmin : REAL;
    CastSpeedMmMin : REAL;
    CastLengthMm : REAL;
    MeltTempC : REAL;
    SurfaceC : REAL;
    FeedLmin : REAL;
    BatchId : DINT;
    RecordBatchId : DINT;
    MeasurementAgeMs : DINT;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    CoolingRequest : BOOL;
    FeedEnable : BOOL;
    FeedCloseRequest : BOOL;
    WithdrawRequest : BOOL;
    DriveStopRequest : BOOL;
    IndependentProtectionRequest : BOOL;
    EmergencyProfileRequest : BOOL;
    HotHold : BOOL;
    CastComplete : BOOL;
    Quarantine : BOOL;
    RecordRequest : BOOL;
    LevelSetMm : REAL;
    SpeedSetMmMin : REAL;
    TrackedBatchId : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_started : BOOL := FALSE;
    v_waterSeen : BOOL := FALSE;
    v_filled : BOOL := FALSE;
    v_shellSeen : BOOL := FALSE;
    v_runSeen : BOOL := FALSE;
    v_feedOffSeen : BOOL := FALSE;
    v_tailSeen : BOOL := FALSE;
    v_coldSeen : BOOL := FALSE;
    v_stoppedSeen : BOOL := FALSE;
    v_recordSeen : BOOL := FALSE;
    v_selectedBatch : DINT := 0;
    v_startEdge : BOOL;
    v_oldState : DINT;
    fb_edge : User_RiseEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

IF v_state = 999 THEN
    IF ResetCmd AND (
        SafetyOK AND ProtectionReady AND NOT ProtectionTrip AND NOT WaterLeak AND NOT BleedOut AND 
        FeedClosed AND FeedStopped AND FeedLmin <= 0.01 AND DriveStopped AND CastSpeedMmMin <= 0.1 AND 
        NoLiquidMetal AND SurfaceC <= 80.0 AND CoolingReleasePermit AND NOT WorkpiecePresent
    ) AND (
        (MoldLevelMm = MoldLevelMm) AND (MoldLevelMm <= 3.4028234663852886e38) AND (MoldLevelMm >= -3.4028234663852886e38)
    ) AND (
        (PrimaryLmin = PrimaryLmin) AND (PrimaryLmin <= 3.4028234663852886e38) AND (PrimaryLmin >= -3.4028234663852886e38)
    ) AND (
        (SecondaryLmin = SecondaryLmin) AND (SecondaryLmin <= 3.4028234663852886e38) AND (SecondaryLmin >= -3.4028234663852886e38)
    ) AND (
        (CastSpeedMmMin = CastSpeedMmMin) AND (CastSpeedMmMin <= 3.4028234663852886e38) AND (CastSpeedMmMin >= -3.4028234663852886e38)
    ) AND (
        (CastLengthMm = CastLengthMm) AND (CastLengthMm <= 3.4028234663852886e38) AND (CastLengthMm >= -3.4028234663852886e38)
    ) AND (
        (MeltTempC = MeltTempC) AND (MeltTempC <= 3.4028234663852886e38) AND (MeltTempC >= -3.4028234663852886e38)
    ) AND (
        (SurfaceC = SurfaceC) AND (SurfaceC <= 3.4028234663852886e38) AND (SurfaceC >= -3.4028234663852886e38)
    ) AND (
        (FeedLmin = FeedLmin) AND (FeedLmin <= 3.4028234663852886e38) AND (FeedLmin >= -3.4028234663852886e38)
    ) THEN
        v_started := FALSE;
        v_waterSeen := FALSE;
        v_filled := FALSE;
        v_shellSeen := FALSE;
        v_runSeen := FALSE;
        v_feedOffSeen := FALSE;
        v_tailSeen := FALSE;
        v_coldSeen := FALSE;
        v_stoppedSeen := FALSE;
        v_recordSeen := FALSE;
        v_selectedBatch := 0;
        v_error := 0;
        v_state := 0;
    END_IF;
ELSIF NOT SafetyOK THEN
    v_error := 1;
    v_state := 999;
ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90)) THEN
    v_error := 2;
    v_state := 999;
ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90)) THEN
    v_error := 3;
    v_state := 999;
ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
    v_error := 4;
    v_state := 999;
ELSIF NOT ((MoldLevelMm = MoldLevelMm) AND (MoldLevelMm <= 3.4028234663852886e38) AND (MoldLevelMm >= -3.4028234663852886e38)) THEN
    v_error := 900;
    v_state := 999;
ELSIF NOT ((PrimaryLmin = PrimaryLmin) AND (PrimaryLmin <= 3.4028234663852886e38) AND (PrimaryLmin >= -3.4028234663852886e38)) THEN
    v_error := 901;
    v_state := 999;
ELSIF NOT ((SecondaryLmin = SecondaryLmin) AND (SecondaryLmin <= 3.4028234663852886e38) AND (SecondaryLmin >= -3.4028234663852886e38)) THEN
    v_error := 902;
    v_state := 999;
ELSIF NOT ((CastSpeedMmMin = CastSpeedMmMin) AND (CastSpeedMmMin <= 3.4028234663852886e38) AND (CastSpeedMmMin >= -3.4028234663852886e38)) THEN
    v_error := 903;
    v_state := 999;
ELSIF NOT ((CastLengthMm = CastLengthMm) AND (CastLengthMm <= 3.4028234663852886e38) AND (CastLengthMm >= -3.4028234663852886e38)) THEN
    v_error := 904;
    v_state := 999;
ELSIF NOT ((MeltTempC = MeltTempC) AND (MeltTempC <= 3.4028234663852886e38) AND (MeltTempC >= -3.4028234663852886e38)) THEN
    v_error := 905;
    v_state := 999;
ELSIF NOT ((SurfaceC = SurfaceC) AND (SurfaceC <= 3.4028234663852886e38) AND (SurfaceC >= -3.4028234663852886e38)) THEN
    v_error := 906;
    v_state := 999;
ELSIF NOT ((FeedLmin = FeedLmin) AND (FeedLmin <= 3.4028234663852886e38) AND (FeedLmin >= -3.4028234663852886e38)) THEN
    v_error := 907;
    v_state := 999;
ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70)) AND (
    NOT (RecipeQualified AND AlloyMatched AND MoldQualified AND PitClear AND PitLevelOK AND LubricationOK AND MeasurementsValid AND (MeasurementAgeMs >= 0) AND (MeasurementAgeMs <= 500) AND (BatchId > 0)) OR (BatchId <> v_selectedBatch)
) THEN
    v_error := 5;
    v_state := 999;
ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70)) AND NOT (
    ProtectionReady AND NOT ProtectionTrip AND WaterCircuitPermitted AND NOT WaterLeak AND NOT BleedOut AND DriveReady
) THEN
    v_error := 6;
    v_state := 999;
ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT (
    (PrimaryLmin >= 50.0) AND (PrimaryLmin <= 80.0) AND (SecondaryLmin >= 100.0) AND (SecondaryLmin <= 140.0)
) THEN
    v_error := 7;
    v_state := 999;
ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND (NOT MetalSupplyReady OR NOT ((MeltTempC >= 690.0) AND (MeltTempC <= 730.0))) THEN
    v_error := 8;
    v_state := 999;
ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND (MoldLevelMm > 75.0) THEN
    v_error := 9;
    v_state := 999;
ELSIF ((v_state = 30) OR (v_state = 40)) AND ((MoldLevelMm < 45.0) OR NOT ShellEstablished) THEN
    v_error := 10;
    v_state := 999;
ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND (CastSpeedMmMin > 100.0) THEN
    v_error := 11;
    v_state := 999;
ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND (CastLengthMm > 220.0) THEN
    v_error := 12;
    v_state := 999;
ELSIF (v_state = 50) AND (v_elapsedMs >= 1000) AND (NOT FeedClosed OR NOT FeedStopped OR (FeedLmin > 0.01)) THEN
    v_error := 13;
    v_state := 999;
ELSIF (v_state = 60) AND NOT (FeedClosed AND FeedStopped AND (FeedLmin <= 0.01) AND DriveStopped AND (CastSpeedMmMin <= 0.1)) THEN
    v_error := 14;
    v_state := 999;
ELSIF ((v_state = 55) OR (v_state = 60)) AND (NOT TailClear OR NOT NoLiquidMetal) THEN
    v_error := 17;
    v_state := 999;
ELSIF (v_state = 70) AND (
    NOT (FeedClosed AND FeedStopped AND (FeedLmin <= 0.01) AND DriveStopped AND (CastSpeedMmMin <= 0.1)) OR NOT TailClear OR NOT NoLiquidMetal OR (SurfaceC > 80.0) OR NOT CoolingReleasePermit
) THEN
    v_error := 15;
    v_state := 999;
ELSIF (v_state = 70) AND (RecordAlarm OR (RecordStored AND (RecordBatchId <> v_selectedBatch))) THEN
    v_error := 16;
    v_state := 999;
ELSE
    CASE v_state OF
        0:
            IF AutoMode AND v_startEdge AND WorkpiecePresent AND StarterLocated AND RecipeQualified AND AlloyMatched AND MoldQualified AND PitClear AND PitLevelOK AND LubricationOK AND MeasurementsValid AND (MeasurementAgeMs >= 0) AND (MeasurementAgeMs <= 500) AND (BatchId > 0) AND ProtectionReady AND NOT ProtectionTrip AND WaterCircuitPermitted AND NOT WaterLeak AND NOT BleedOut AND DriveReady AND (MeltTempC >= 690.0) AND (MeltTempC <= 730.0) AND MetalSupplyReady AND FeedClosed AND FeedStopped AND (FeedLmin <= 0.01) AND DriveStopped AND (CastSpeedMmMin <= 0.1) AND (MoldLevelMm <= 1.0) AND (CastLengthMm <= 1.0) AND NOT RecordStored AND NOT RecordAlarm THEN
                v_state := 10;
                v_started := TRUE;
                v_waterSeen := FALSE;
                v_filled := FALSE;
                v_shellSeen := FALSE;
                v_runSeen := FALSE;
                v_feedOffSeen := FALSE;
                v_tailSeen := FALSE;
                v_coldSeen := FALSE;
                v_stoppedSeen := FALSE;
                v_recordSeen := FALSE;
                v_selectedBatch := BatchId;
            END_IF;
        10:
            IF (PrimaryLmin >= 50.0) AND (PrimaryLmin <= 80.0) AND (SecondaryLmin >= 100.0) AND (SecondaryLmin <= 140.0) THEN
                v_state := 20;
                v_waterSeen := TRUE;
            ELSIF v_elapsedMs >= 10000 THEN
                v_state := 999;
                v_error := 110;
            END_IF;
        20:
            IF (MoldLevelMm >= 58.0) AND (MoldLevelMm <= 65.0) AND ShellEstablished THEN
                v_state := 30;
                v_filled := TRUE;
                v_shellSeen := TRUE;
            ELSIF v_elapsedMs >= 40000 THEN
                v_state := 999;
                v_error := 120;
            END_IF;
        30:
            IF (CastLengthMm >= 20.0) AND (CastSpeedMmMin >= 55.0) AND (CastSpeedMmMin <= 65.0) AND (MoldLevelMm >= 45.0) AND (MoldLevelMm <= 75.0) THEN
                v_state := 40;
                v_runSeen := TRUE;
            ELSIF v_elapsedMs >= 40000 THEN
                v_state := 999;
                v_error := 130;
            END_IF;
        40:
            IF (CastLengthMm >= 120.0) OR EndCastCmd THEN
                v_state := 50;
            ELSIF v_elapsedMs >= 150000 THEN
                v_state := 999;
                v_error := 140;
            END_IF;
        50:
            IF FeedClosed AND FeedStopped AND (FeedLmin <= 0.01) AND TailClear AND NoLiquidMetal AND (MoldLevelMm <= 10.0) THEN
                v_state := 55;
                v_feedOffSeen := TRUE;
                v_tailSeen := TRUE;
            ELSIF v_elapsedMs >= 90000 THEN
                v_state := 999;
                v_error := 150;
            END_IF;
        55:
            IF FeedClosed AND FeedStopped AND (FeedLmin <= 0.01) AND DriveStopped AND (CastSpeedMmMin <= 0.1) THEN
                v_state := 60;
            ELSIF v_elapsedMs >= 1000 THEN
                v_state := 999;
                v_error := 155;
            END_IF;
        60:
            IF FeedClosed AND FeedStopped AND (FeedLmin <= 0.01) AND DriveStopped AND (CastSpeedMmMin <= 0.1) AND TailClear AND NoLiquidMetal AND (SurfaceC <= 80.0) AND CoolingReleasePermit THEN
                v_state := 70;
                v_coldSeen := TRUE;
                v_stoppedSeen := TRUE;
            END_IF;
        70:
            IF (PrimaryLmin <= 0.1) AND (SecondaryLmin <= 0.1) AND RecordStored AND (RecordBatchId = v_selectedBatch) THEN
                v_state := 90;
                v_recordSeen := TRUE;
            ELSIF v_elapsedMs >= 15000 THEN
                v_state := 999;
                v_error := 170;
            END_IF;
        90:
            IF CycleAck AND NOT WorkpiecePresent THEN
                v_state := 0;
            END_IF;
    END_CASE;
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
IF ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999)) THEN
    Busy := TRUE;
ELSE
    Busy := FALSE;
END_IF;
IF ((v_state = 90) OR (v_state = 91)) THEN
    CycleDone := TRUE;
ELSE
    CycleDone := FALSE;
END_IF;
IF v_state = 999 THEN
    Fault := TRUE;
ELSE
    Fault := FALSE;
END_IF;
FaultCode := v_error;
GoodCount := v_goodCount;
RejectCount := v_rejectCount;
IF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND WaterCircuitPermitted AND NOT WaterLeak AND NOT BleedOut THEN
    CoolingRequest := TRUE;
ELSE
    CoolingRequest := FALSE;
END_IF;
IF ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND v_waterSeen AND RecipeQualified AND AlloyMatched AND MoldQualified AND PitClear AND PitLevelOK AND LubricationOK AND MeasurementsValid AND (MeasurementAgeMs >= 0) AND (MeasurementAgeMs <= 500) AND (BatchId > 0) AND ProtectionReady AND NOT ProtectionTrip AND WaterCircuitPermitted AND NOT WaterLeak AND NOT BleedOut AND DriveReady AND (PrimaryLmin >= 50.0) AND (PrimaryLmin <= 80.0) AND (SecondaryLmin >= 100.0) AND (SecondaryLmin <= 140.0) AND (MeltTempC >= 690.0) AND (MeltTempC <= 730.0) AND MetalSupplyReady THEN
    FeedEnable := TRUE;
ELSE
    FeedEnable := FALSE;
END_IF;
IF NOT (((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND v_waterSeen AND RecipeQualified AND AlloyMatched AND MoldQualified AND PitClear AND PitLevelOK AND LubricationOK AND MeasurementsValid AND (MeasurementAgeMs >= 0) AND (MeasurementAgeMs <= 500) AND (BatchId > 0) AND ProtectionReady AND NOT ProtectionTrip AND WaterCircuitPermitted AND NOT WaterLeak AND NOT BleedOut AND DriveReady AND (PrimaryLmin >= 50.0) AND (PrimaryLmin <= 80.0) AND (SecondaryLmin >= 100.0) AND (SecondaryLmin <= 140.0) AND (MeltTempC >= 690.0) AND (MeltTempC <= 730.0) AND MetalSupplyReady) THEN
    FeedCloseRequest := TRUE;
ELSE
    FeedCloseRequest := FALSE;
END_IF;
IF ((v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND v_filled AND v_shellSeen AND RecipeQualified AND AlloyMatched AND MoldQualified AND PitClear AND PitLevelOK AND LubricationOK AND MeasurementsValid AND (MeasurementAgeMs >= 0) AND (MeasurementAgeMs <= 500) AND (BatchId > 0) AND ProtectionReady AND NOT ProtectionTrip AND WaterCircuitPermitted AND NOT WaterLeak AND NOT BleedOut AND DriveReady AND (PrimaryLmin >= 50.0) AND (PrimaryLmin <= 80.0) AND (SecondaryLmin >= 100.0) AND (SecondaryLmin <= 140.0) AND ShellEstablished THEN
    WithdrawRequest := TRUE;
ELSE
    WithdrawRequest := FALSE;
END_IF;
IF NOT (((v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND v_filled AND v_shellSeen AND RecipeQualified AND AlloyMatched AND MoldQualified AND PitClear AND PitLevelOK AND LubricationOK AND MeasurementsValid AND (MeasurementAgeMs >= 0) AND (MeasurementAgeMs <= 500) AND (BatchId > 0) AND ProtectionReady AND NOT ProtectionTrip AND WaterCircuitPermitted AND NOT WaterLeak AND NOT BleedOut AND DriveReady AND (PrimaryLmin >= 50.0) AND (PrimaryLmin <= 80.0) AND (SecondaryLmin >= 100.0) AND (SecondaryLmin <= 140.0) AND ShellEstablished) THEN
    DriveStopRequest := TRUE;
ELSE
    DriveStopRequest := FALSE;
END_IF;
IF v_state = 999 THEN
    IndependentProtectionRequest := TRUE;
ELSE
    IndependentProtectionRequest := FALSE;
END_IF;
IF (v_state = 999) AND v_started THEN
    EmergencyProfileRequest := TRUE;
ELSE
    EmergencyProfileRequest := FALSE;
END_IF;
IF v_state = 60 THEN
    HotHold := TRUE;
ELSE
    HotHold := FALSE;
END_IF;
IF (v_state = 90) AND v_recordSeen THEN
    CastComplete := TRUE;
ELSE
    CastComplete := FALSE;
END_IF;
IF (v_state = 999) AND v_started THEN
    Quarantine := TRUE;
ELSE
    Quarantine := FALSE;
END_IF;
IF (v_state = 70) AND v_coldSeen AND v_stoppedSeen THEN
    RecordRequest := TRUE;
ELSE
    RecordRequest := FALSE;
END_IF;
LevelSetMm := 60.0;
IF v_state = 40 THEN
    SpeedSetMmMin := 90.0;
ELSE
    SpeedSetMmMin := 60.0;
END_IF;
TrackedBatchId := v_selectedBatch;

END_FUNCTION_BLOCK