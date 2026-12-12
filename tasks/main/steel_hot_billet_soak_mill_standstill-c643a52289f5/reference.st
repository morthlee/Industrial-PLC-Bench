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
    BilletLocated : BOOL;
    RecipeQualified : BOOL;
    RecipeRevisionMatches : BOOL;
    TrackingValid : BOOL;
    MeasurementsValid : BOOL;
    ThermalEstimateQualified : BOOL;
    PyrometerQualified : BOOL;
    BMSReady : BOOL;
    BMSAlarm : BOOL;
    CombustionAirOK : BOOL;
    FurnacePressureOK : BOOL;
    CoolingAvailable : BOOL;
    HeatingPermitted : BOOL;
    ThermalHoldPermitted : BOOL;
    DoorsClosed : BOOL;
    RollingLineReady : BOOL;
    MillStandstill : BOOL;
    DischargeCmd : BOOL;
    TransferReady : BOOL;
    DischargeDoorPermit : BOOL;
    TransferComplete : BOOL;
    OutfeedOccupied : BOOL;
    TransferStopped : BOOL;
    QualityGatesOK : BOOL;
    Zone1C : REAL;
    Zone2C : REAL;
    SurfaceC : REAL;
    CoreEstimateC : REAL;
    DischargePyroC : REAL;
    BilletId : DINT;
    OutfeedBilletId : DINT;
    EstimateAgeMs : DINT;
    PyroAgeMs : DINT;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    HeatEnableRequest : BOOL;
    ThermalHoldRequest : BOOL;
    BMSTripRequest : BOOL;
    DischargePermit : BOOL;
    TransferRequest : BOOL;
    TransferStopRequest : BOOL;
    ReheatRequired : BOOL;
    SoakComplete : BOOL;
    ProductionHold : BOOL;
    BilletReleased : BOOL;
    Quarantine : BOOL;
    CoolingRetainRequest : BOOL;
    Zone1SetC : REAL;
    Zone2SetC : REAL;
    TrackedBilletId : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_started : BOOL := FALSE;
    v_heatWindowSeen : BOOL := FALSE;
    v_soakQualified : BOOL := FALSE;
    v_releaseAuthorized : BOOL := FALSE;
    v_transferSeen : BOOL := FALSE;
    v_selectedBillet : DINT := 0;
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    v_resetGuard : BOOL := FALSE;
    v_zone1Valid : BOOL := FALSE;
    v_zone2Valid : BOOL := FALSE;
    v_surfaceValid : BOOL := FALSE;
    v_coreValid : BOOL := FALSE;
    v_dischargeValid : BOOL := FALSE;
    v_tempDiff : REAL := 0.0;
    v_tempDiffOK : BOOL := FALSE;
    v_tempOK : BOOL := FALSE;
    v_ageOK : BOOL := FALSE;
    v_qualOK : BOOL := FALSE;
    v_bmsOK : BOOL := FALSE;
    fb_edge : User_RiseEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_zone1Valid := (Zone1C = Zone1C) AND (Zone1C <= 3.4028234663852886e38) AND (Zone1C >= -3.4028234663852886e38);
    v_zone2Valid := (Zone2C = Zone2C) AND (Zone2C <= 3.4028234663852886e38) AND (Zone2C >= -3.4028234663852886e38);
    v_surfaceValid := (SurfaceC = SurfaceC) AND (SurfaceC <= 3.4028234663852886e38) AND (SurfaceC >= -3.4028234663852886e38);
    v_coreValid := (CoreEstimateC = CoreEstimateC) AND (CoreEstimateC <= 3.4028234663852886e38) AND (CoreEstimateC >= -3.4028234663852886e38);
    v_dischargeValid := (DischargePyroC = DischargePyroC) AND (DischargePyroC <= 3.4028234663852886e38) AND (DischargePyroC >= -3.4028234663852886e38);

    v_tempDiff := SurfaceC - CoreEstimateC;
    v_tempDiffOK := (v_tempDiff >= -15.0) AND (v_tempDiff <= 30.0);
    v_tempOK := (Zone1C >= 1160.0) AND (Zone1C <= 1220.0) AND (Zone2C >= 1150.0) AND (Zone2C <= 1210.0) AND (SurfaceC >= 1160.0) AND (SurfaceC <= 1220.0) AND (CoreEstimateC >= 1150.0) AND (CoreEstimateC <= 1210.0) AND v_tempDiffOK;
    v_ageOK := (EstimateAgeMs >= 0) AND (EstimateAgeMs <= 1000) AND (PyroAgeMs >= 0) AND (PyroAgeMs <= 500);
    v_qualOK := RecipeQualified AND RecipeRevisionMatches AND TrackingValid AND MeasurementsValid AND ThermalEstimateQualified AND PyrometerQualified AND (BilletId > 0);
    v_bmsOK := BMSReady AND NOT BMSAlarm AND CombustionAirOK AND FurnacePressureOK AND CoolingAvailable;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND BMSReady AND NOT BMSAlarm AND CombustionAirOK AND FurnacePressureOK AND CoolingAvailable AND TransferStopped AND NOT WorkpiecePresent AND NOT BilletLocated) AND v_zone1Valid AND v_zone2Valid AND v_surfaceValid AND v_coreValid AND v_dischargeValid;
        IF ResetCmd AND v_resetGuard THEN
            v_started := FALSE;
            v_heatWindowSeen := FALSE;
            v_soakQualified := FALSE;
            v_releaseAuthorized := FALSE;
            v_transferSeen := FALSE;
            v_selectedBillet := 0;
            v_error := 0;
            v_state := 0;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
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
        ELSIF NOT v_zone1Valid THEN
            v_error := 900;
            v_state := 999;
        ELSIF NOT v_zone2Valid THEN
            v_error := 901;
            v_state := 999;
        ELSIF NOT v_surfaceValid THEN
            v_error := 902;
            v_state := 999;
        ELSIF NOT v_coreValid THEN
            v_error := 903;
            v_state := 999;
        ELSIF NOT v_dischargeValid THEN
            v_error := 904;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND ((NOT v_qualOK) OR (BilletId <> v_selectedBillet) OR (NOT v_ageOK)) THEN
            v_error := 5;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND (NOT v_bmsOK) THEN
            v_error := 6;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30)) AND (NOT DoorsClosed) THEN
            v_error := 7;
            v_state := 999;
        ELSIF (((v_state = 10) OR (v_state = 20)) AND (NOT HeatingPermitted)) OR ((v_state = 30) AND (NOT ThermalHoldPermitted)) THEN
            v_error := 8;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND ((Zone1C > 1250.0) OR (Zone2C > 1250.0) OR (SurfaceC > 1230.0) OR (CoreEstimateC > 1220.0)) THEN
            v_error := 9;
            v_state := 999;
        ELSIF (v_state = 20) AND (NOT v_tempOK) THEN
            v_error := 10;
            v_state := 999;
        ELSIF (v_state = 40) AND ((NOT (RollingLineReady AND NOT MillStandstill AND TransferReady AND DischargeDoorPermit)) OR (NOT (v_tempOK AND (DischargePyroC >= 1160.0) AND (DischargePyroC <= 1220.0) AND v_ageOK AND QualityGatesOK))) THEN
            v_error := 11;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30)) AND (NOT BilletLocated) THEN
            v_error := 12;
            v_state := 999;
        ELSIF (v_state = 40) AND TransferComplete AND ((NOT OutfeedOccupied) OR (OutfeedBilletId <> v_selectedBillet) OR BilletLocated OR (NOT TransferStopped)) THEN
            v_error := 13;
            v_state := 999;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND BilletLocated AND v_qualOK AND v_ageOK AND v_bmsOK AND HeatingPermitted AND ThermalHoldPermitted AND DoorsClosed AND TransferStopped AND NOT TransferComplete AND NOT OutfeedOccupied AND (SurfaceC >= 1050.0) AND (CoreEstimateC >= 1000.0) AND (Zone1C >= 1100.0) AND (Zone2C >= 1100.0) THEN
                        v_started := TRUE;
                        v_heatWindowSeen := FALSE;
                        v_soakQualified := FALSE;
                        v_releaseAuthorized := FALSE;
                        v_transferSeen := FALSE;
                        v_selectedBillet := BilletId;
                        v_state := 10;
                    END_IF;
                10:
                    IF v_tempOK THEN
                        v_heatWindowSeen := TRUE;
                        v_state := 20;
                    ELSIF v_elapsedMs >= 180000 THEN
                        v_error := 110;
                        v_state := 999;
                    END_IF;
                20:
                    IF v_elapsedMs >= 30000 THEN
                        v_soakQualified := TRUE;
                        v_state := 30;
                    ELSIF v_elapsedMs >= 31000 THEN
                        v_error := 120;
                        v_state := 999;
                    END_IF;
                30:
                    IF NOT v_tempOK THEN
                        v_heatWindowSeen := FALSE;
                        v_soakQualified := FALSE;
                        v_releaseAuthorized := FALSE;
                        v_state := 10;
                    ELSIF DischargeCmd AND RollingLineReady AND NOT MillStandstill AND TransferReady AND DischargeDoorPermit AND v_tempOK AND (DischargePyroC >= 1160.0) AND (DischargePyroC <= 1220.0) AND v_ageOK AND QualityGatesOK THEN
                        v_releaseAuthorized := TRUE;
                        v_state := 40;
                    END_IF;
                40:
                    IF TransferComplete AND TransferStopped AND OutfeedOccupied AND (OutfeedBilletId = v_selectedBillet) AND NOT BilletLocated THEN
                        v_transferSeen := TRUE;
                        v_state := 90;
                    ELSIF v_elapsedMs >= 15000 THEN
                        v_error := 140;
                        v_state := 999;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_state := 0;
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

    HeatEnableRequest := ((v_state = 10) OR (v_state = 20)) AND v_qualOK AND v_ageOK AND v_bmsOK AND HeatingPermitted AND DoorsClosed;

    ThermalHoldRequest := (v_state = 30) AND v_qualOK AND v_ageOK AND v_bmsOK AND ThermalHoldPermitted AND DoorsClosed;

    BMSTripRequest := (v_state = 999);

    IF (v_state = 10) OR (v_state = 20) THEN
        Zone1SetC := 1200.0;
        Zone2SetC := 1180.0;
    ELSE
        Zone1SetC := 1170.0;
        Zone2SetC := 1170.0;
    END_IF;

    TrackedBilletId := v_selectedBillet;

    DischargePermit := (v_state = 30) AND v_soakQualified AND v_qualOK AND v_ageOK AND v_bmsOK AND RollingLineReady AND NOT MillStandstill AND TransferReady AND DischargeDoorPermit AND v_tempOK AND (DischargePyroC >= 1160.0) AND (DischargePyroC <= 1220.0) AND QualityGatesOK;

    TransferRequest := (v_state = 40) AND v_releaseAuthorized AND v_qualOK AND v_ageOK AND v_bmsOK AND RollingLineReady AND NOT MillStandstill AND TransferReady AND DischargeDoorPermit AND v_tempOK AND (DischargePyroC >= 1160.0) AND (DischargePyroC <= 1220.0) AND QualityGatesOK AND NOT TransferComplete;

    TransferStopRequest := (v_state <> 40) OR (NOT (RollingLineReady AND NOT MillStandstill AND TransferReady AND DischargeDoorPermit)) OR (NOT (v_tempOK AND (DischargePyroC >= 1160.0) AND (DischargePyroC <= 1220.0) AND v_ageOK AND QualityGatesOK));

    ReheatRequired := (v_state = 10);

    SoakComplete := v_soakQualified AND ((v_state = 30) OR (v_state = 40) OR (v_state = 90));

    ProductionHold := NOT ((v_state = 30) AND v_soakQualified AND v_qualOK AND v_ageOK AND v_bmsOK AND RollingLineReady AND NOT MillStandstill AND TransferReady AND DischargeDoorPermit AND v_tempOK AND (DischargePyroC >= 1160.0) AND (DischargePyroC <= 1220.0) AND QualityGatesOK);

    BilletReleased := (v_state = 90) AND v_transferSeen;

    Quarantine := (v_state = 999) AND v_started;

    CoolingRetainRequest := v_started AND CoolingAvailable AND ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 999));

END_FUNCTION_BLOCK