FUNCTION_BLOCK User_RisingEdge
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
    HeatMatched : BOOL;
    SteelGradeQualified : BOOL;
    CoolingTableQualified : BOOL;
    EmergencyRecipeQualified : BOOL;
    SpeedValid : BOOL;
    FlowMetersValid : BOOL;
    PressureValid : BOOL;
    PumpReady : BOOL;
    PumpRunning : BOOL;
    PumpAlarm : BOOL;
    FilterReady : BOOL;
    EndCast : BOOL;
    CastActive : BOOL;
    HotMetalPresent : BOOL;
    TailClearVerified : BOOL;
    IndependentReleaseVerified : BOOL;
    CastSpeedMMin : REAL;
    HeaderBar : REAL;
    Zone1LMin : REAL;
    Zone2LMin : REAL;
    Zone3LMin : REAL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    CoolingPumpCmd : BOOL;
    CasterRunPermit : BOOL;
    CasterHoldRequest : BOOL;
    EmergencyCoolingDemand : BOOL;
    ResidualCooling : BOOL;
    CampaignComplete : BOOL;
    Zone1SetLMin : REAL;
    Zone2SetLMin : REAL;
    Zone3SetLMin : REAL;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_coolingRequired : BOOL := FALSE;
    v_waterReady : BOOL := FALSE;
    v_flowSettled : BOOL := FALSE;
    v_endSeen : BOOL := FALSE;
    v_tailCleared : BOOL := FALSE;
    v_shutdownVerified : BOOL := FALSE;
    v_band : DINT := 1;
    v_calcBand : DINT;
    v_oldState : DINT := 0;
    v_startEdge : BOOL;
    v_resetGuard : BOOL;
    v_emergencyCondition : BOOL;
    v_flowMatch : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

IF CastSpeedMMin < 0.8 THEN
    v_calcBand := 0;
ELSIF CastSpeedMMin <= 1.2 THEN
    v_calcBand := 1;
ELSE
    v_calcBand := 2;
END_IF;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND HeatMatched AND SteelGradeQualified AND CoolingTableQualified AND EmergencyRecipeQualified AND SpeedValid AND FlowMetersValid AND PressureValid AND NOT CastActive AND NOT HotMetalPresent AND TailClearVerified AND IndependentReleaseVerified AND NOT WorkpiecePresent)
        AND (CastSpeedMMin = CastSpeedMMin AND CastSpeedMMin <= 3.4028234663852886e38 AND CastSpeedMMin >= -3.4028234663852886e38)
        AND (HeaderBar = HeaderBar AND HeaderBar <= 3.4028234663852886e38 AND HeaderBar >= -3.4028234663852886e38)
        AND (Zone1LMin = Zone1LMin AND Zone1LMin <= 3.4028234663852886e38 AND Zone1LMin >= -3.4028234663852886e38)
        AND (Zone2LMin = Zone2LMin AND Zone2LMin <= 3.4028234663852886e38 AND Zone2LMin >= -3.4028234663852886e38)
        AND (Zone3LMin = Zone3LMin AND Zone3LMin <= 3.4028234663852886e38 AND Zone3LMin >= -3.4028234663852886e38);

    IF ResetCmd AND v_resetGuard THEN
        v_coolingRequired := FALSE;
        v_waterReady := FALSE;
        v_flowSettled := FALSE;
        v_endSeen := FALSE;
        v_tailCleared := FALSE;
        v_shutdownVerified := FALSE;
        v_band := 1;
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
    ELSIF NOT (CastSpeedMMin = CastSpeedMMin AND CastSpeedMMin <= 3.4028234663852886e38 AND CastSpeedMMin >= -3.4028234663852886e38) THEN
        v_error := 900;
        v_state := 999;
    ELSIF NOT (HeaderBar = HeaderBar AND HeaderBar <= 3.4028234663852886e38 AND HeaderBar >= -3.4028234663852886e38) THEN
        v_error := 901;
        v_state := 999;
    ELSIF NOT (Zone1LMin = Zone1LMin AND Zone1LMin <= 3.4028234663852886e38 AND Zone1LMin >= -3.4028234663852886e38) THEN
        v_error := 902;
        v_state := 999;
    ELSIF NOT (Zone2LMin = Zone2LMin AND Zone2LMin <= 3.4028234663852886e38 AND Zone2LMin >= -3.4028234663852886e38) THEN
        v_error := 903;
        v_state := 999;
    ELSIF NOT (Zone3LMin = Zone3LMin AND Zone3LMin <= 3.4028234663852886e38 AND Zone3LMin >= -3.4028234663852886e38) THEN
        v_error := 904;
        v_state := 999;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND ((NOT (HeatMatched AND SteelGradeQualified AND CoolingTableQualified AND EmergencyRecipeQualified AND SpeedValid AND FlowMetersValid AND PressureValid)) OR PumpAlarm OR NOT PumpReady OR NOT FilterReady) THEN
        v_error := 5;
        v_state := 999;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND NOT (PumpReady AND NOT PumpAlarm AND FilterReady AND PumpRunning AND HeaderBar >= 2.0 AND HeaderBar <= 6.0) THEN
        v_error := 6;
        v_state := 999;
    ELSIF (v_state = 30) AND NOT EndCast AND (v_band = v_calcBand) AND NOT (((v_band = 0 AND Zone1LMin >= 54.0 AND Zone1LMin <= 66.0 AND Zone2LMin >= 36.0 AND Zone2LMin <= 44.0 AND Zone3LMin >= 18.0 AND Zone3LMin <= 22.0) OR (v_band = 1 AND Zone1LMin >= 81.0 AND Zone1LMin <= 99.0 AND Zone2LMin >= 54.0 AND Zone2LMin <= 66.0 AND Zone3LMin >= 27.0 AND Zone3LMin <= 33.0) OR (v_band = 2 AND Zone1LMin >= 108.0 AND Zone1LMin <= 132.0 AND Zone2LMin >= 72.0 AND Zone2LMin <= 88.0 AND Zone3LMin >= 36.0 AND Zone3LMin <= 44.0))) THEN
        v_error := 7;
        v_state := 999;
    ELSIF (v_state = 50) AND NOT (NOT CastActive AND NOT HotMetalPresent AND TailClearVerified AND IndependentReleaseVerified) THEN
        v_error := 8;
        v_state := 999;
    ELSIF (CastSpeedMMin < 0.0) OR (CastSpeedMMin > 2.0) OR (HeaderBar < 0.0) OR (HeaderBar > 10.0) OR (Zone1LMin < 0.0) OR (Zone1LMin > 200.0) OR (Zone2LMin < 0.0) OR (Zone2LMin > 200.0) OR (Zone3LMin < 0.0) OR (Zone3LMin > 200.0) THEN
        v_error := 9;
        v_state := 999;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND HeatMatched AND SteelGradeQualified AND CoolingTableQualified AND EmergencyRecipeQualified AND SpeedValid AND FlowMetersValid AND PressureValid AND PumpReady AND FilterReady AND NOT PumpAlarm AND NOT CastActive AND NOT HotMetalPresent AND TailClearVerified AND IndependentReleaseVerified AND NOT PumpRunning AND Zone1LMin <= 0.1 AND Zone2LMin <= 0.1 AND Zone3LMin <= 0.1 THEN
                    v_coolingRequired := FALSE;
                    v_waterReady := FALSE;
                    v_flowSettled := FALSE;
                    v_endSeen := FALSE;
                    v_tailCleared := FALSE;
                    v_shutdownVerified := FALSE;
                    IF CastSpeedMMin < 0.8 THEN
                        v_band := 0;
                    ELSIF CastSpeedMMin <= 1.2 THEN
                        v_band := 1;
                    ELSE
                        v_band := 2;
                    END_IF;
                    v_state := 10;
                END_IF;
            10:
                IF PumpReady AND NOT PumpAlarm AND FilterReady AND PumpRunning AND HeaderBar >= 2.0 AND HeaderBar <= 6.0 THEN
                    v_waterReady := TRUE;
                    v_coolingRequired := TRUE;
                    v_state := 20;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 110;
                    v_state := 999;
                END_IF;
            20:
                IF ((v_band = 0 AND Zone1LMin >= 54.0 AND Zone1LMin <= 66.0 AND Zone2LMin >= 36.0 AND Zone2LMin <= 44.0 AND Zone3LMin >= 18.0 AND Zone3LMin <= 22.0) OR (v_band = 1 AND Zone1LMin >= 81.0 AND Zone1LMin <= 99.0 AND Zone2LMin >= 54.0 AND Zone2LMin <= 66.0 AND Zone3LMin >= 27.0 AND Zone3LMin <= 33.0) OR (v_band = 2 AND Zone1LMin >= 108.0 AND Zone1LMin <= 132.0 AND Zone2LMin >= 72.0 AND Zone2LMin <= 88.0 AND Zone3LMin >= 36.0 AND Zone3LMin <= 44.0)) THEN
                    v_flowSettled := TRUE;
                    v_state := 30;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 120;
                    v_state := 999;
                END_IF;
            30:
                IF EndCast THEN
                    v_endSeen := TRUE;
                    v_state := 40;
                ELSIF v_band <> v_calcBand THEN
                    IF CastSpeedMMin < 0.8 THEN
                        v_band := 0;
                    ELSIF CastSpeedMMin <= 1.2 THEN
                        v_band := 1;
                    ELSE
                        v_band := 2;
                    END_IF;
                    v_flowSettled := FALSE;
                    v_state := 20;
                END_IF;
            40:
                IF NOT CastActive AND NOT HotMetalPresent AND TailClearVerified AND IndependentReleaseVerified THEN
                    v_tailCleared := TRUE;
                    v_coolingRequired := FALSE;
                    v_state := 50;
                END_IF;
            50:
                IF NOT PumpRunning AND Zone1LMin <= 0.1 AND Zone2LMin <= 0.1 AND Zone3LMin <= 0.1 THEN
                    v_shutdownVerified := TRUE;
                    v_state := 90;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 150;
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

v_emergencyCondition := ((v_state = 999) AND (v_coolingRequired OR HotMetalPresent OR CastActive)) OR (((v_state = 0) OR (v_state = 90)) AND (HotMetalPresent OR CastActive));
CoolingPumpCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) OR v_emergencyCondition;

v_flowMatch := ((v_band = 0 AND Zone1LMin >= 54.0 AND Zone1LMin <= 66.0 AND Zone2LMin >= 36.0 AND Zone2LMin <= 44.0 AND Zone3LMin >= 18.0 AND Zone3LMin <= 22.0) OR (v_band = 1 AND Zone1LMin >= 81.0 AND Zone1LMin <= 99.0 AND Zone2LMin >= 54.0 AND Zone2LMin <= 66.0 AND Zone3LMin >= 27.0 AND Zone3LMin <= 33.0) OR (v_band = 2 AND Zone1LMin >= 108.0 AND Zone1LMin <= 132.0 AND Zone2LMin >= 72.0 AND Zone2LMin <= 88.0 AND Zone3LMin >= 36.0 AND Zone3LMin <= 44.0));
CasterRunPermit := (v_state = 30) AND HeatMatched AND SteelGradeQualified AND CoolingTableQualified AND EmergencyRecipeQualified AND SpeedValid AND FlowMetersValid AND PressureValid AND PumpReady AND NOT PumpAlarm AND FilterReady AND PumpRunning AND HeaderBar >= 2.0 AND HeaderBar <= 6.0 AND v_flowMatch AND NOT EndCast;

CasterHoldRequest := (v_state <> 30) OR EndCast OR NOT (HeatMatched AND SteelGradeQualified AND CoolingTableQualified AND EmergencyRecipeQualified AND SpeedValid AND FlowMetersValid AND PressureValid) OR NOT (PumpReady AND NOT PumpAlarm AND FilterReady AND PumpRunning AND HeaderBar >= 2.0 AND HeaderBar <= 6.0) OR NOT v_flowMatch;

EmergencyCoolingDemand := v_emergencyCondition;
ResidualCooling := (v_state = 40);
CampaignComplete := (v_state = 90);

IF (v_state = 40) OR v_emergencyCondition THEN
    Zone1SetLMin := 30.0;
    Zone2SetLMin := 20.0;
    Zone3SetLMin := 10.0;
ELSIF (v_state = 10) OR (v_state = 20) OR (v_state = 30) THEN
    IF v_band = 0 THEN
        Zone1SetLMin := 60.0;
        Zone2SetLMin := 40.0;
        Zone3SetLMin := 20.0;
    ELSIF v_band = 1 THEN
        Zone1SetLMin := 90.0;
        Zone2SetLMin := 60.0;
        Zone3SetLMin := 30.0;
    ELSE
        Zone1SetLMin := 120.0;
        Zone2SetLMin := 80.0;
        Zone3SetLMin := 40.0;
    END_IF;
ELSE
    Zone1SetLMin := 0.0;
    Zone2SetLMin := 0.0;
    Zone3SetLMin := 0.0;
END_IF;

END_FUNCTION_BLOCK