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
    RegenRecipeQualified : BOOL;
    OnlineTowerSupplying : BOOL;
    InstrumentHealthy : BOOL;
    InletClosed : BOOL;
    OutletClosed : BOOL;
    VentOpen : BOOL;
    VentClosed : BOOL;
    PurgeOpen : BOOL;
    PurgeClosed : BOOL;
    EqualizeOpen : BOOL;
    EqualizeClosed : BOOL;
    MeterZeroAck : BOOL;
    SampleValid : BOOL;
    EquipmentAlarm : BOOL;
    TowerBar : REAL;
    ServiceBar : REAL;
    PurgeNlMin : REAL;
    PurgeTotalNl : REAL;
    PurgeDewPointC : REAL;
    TowerDewPointC : REAL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    VentCmd : BOOL;
    PurgeCmd : BOOL;
    EqualizeCmd : BOOL;
    ResetMeterCmd : BOOL;
    ClearSampleCmd : BOOL;
    TakeSampleCmd : BOOL;
    StandbyReady : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_started : BOOL := FALSE;
    v_isolated : BOOL := FALSE;
    v_depressurized : BOOL := FALSE;
    v_purged : BOOL := FALSE;
    v_repressurized : BOOL := FALSE;
    v_leakChecked : BOOL := FALSE;
    v_sampleCleared : BOOL := FALSE;
    v_dryProven : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_faultCode : DINT;
    v_faultFound : BOOL;
    v_transitioned : BOOL;
    v_newState : DINT;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_faultFound := FALSE;
v_faultCode := 0;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND InstrumentHealthy AND InletClosed AND OutletClosed AND VentClosed AND NOT VentOpen AND PurgeClosed AND NOT PurgeOpen AND EqualizeClosed AND NOT EqualizeOpen AND PurgeNlMin <= 0.1) AND (TowerBar = TowerBar AND TowerBar <= 3.4028234663852886e38 AND TowerBar >= -3.4028234663852886e38) AND (ServiceBar = ServiceBar AND ServiceBar <= 3.4028234663852886e38 AND ServiceBar >= -3.4028234663852886e38) AND (PurgeNlMin = PurgeNlMin AND PurgeNlMin <= 3.4028234663852886e38 AND PurgeNlMin >= -3.4028234663852886e38) AND (PurgeTotalNl = PurgeTotalNl AND PurgeTotalNl <= 3.4028234663852886e38 AND PurgeTotalNl >= -3.4028234663852886e38) AND (PurgeDewPointC = PurgeDewPointC AND PurgeDewPointC <= 3.4028234663852886e38 AND PurgeDewPointC >= -3.4028234663852886e38) AND (TowerDewPointC = TowerDewPointC AND TowerDewPointC <= 3.4028234663852886e38 AND TowerDewPointC >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_state := 0;
        v_error := 0;
        v_started := FALSE;
        v_isolated := FALSE;
        v_depressurized := FALSE;
        v_purged := FALSE;
        v_repressurized := FALSE;
        v_leakChecked := FALSE;
        v_sampleCleared := FALSE;
        v_dryProven := FALSE;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_faultFound := TRUE;
        v_faultCode := 1;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90)) THEN
        v_faultFound := TRUE;
        v_faultCode := 2;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90)) THEN
        v_faultFound := TRUE;
        v_faultCode := 3;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_faultFound := TRUE;
        v_faultCode := 4;
    ELSIF NOT (TowerBar = TowerBar AND TowerBar <= 3.4028234663852886e38 AND TowerBar >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 900;
    ELSIF NOT (ServiceBar = ServiceBar AND ServiceBar <= 3.4028234663852886e38 AND ServiceBar >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 901;
    ELSIF NOT (PurgeNlMin = PurgeNlMin AND PurgeNlMin <= 3.4028234663852886e38 AND PurgeNlMin >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 902;
    ELSIF NOT (PurgeTotalNl = PurgeTotalNl AND PurgeTotalNl <= 3.4028234663852886e38 AND PurgeTotalNl >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 903;
    ELSIF NOT (PurgeDewPointC = PurgeDewPointC AND PurgeDewPointC <= 3.4028234663852886e38 AND PurgeDewPointC >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 904;
    ELSIF NOT (TowerDewPointC = TowerDewPointC AND TowerDewPointC <= 3.4028234663852886e38 AND TowerDewPointC >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 905;
    ELSIF ((v_state <> 0) AND (v_state <> 90)) AND NOT (RegenRecipeQualified AND OnlineTowerSupplying AND InstrumentHealthy AND NOT EquipmentAlarm AND ServiceBar >= 6.95 AND ServiceBar <= 7.05 AND InletClosed AND OutletClosed) THEN
        v_faultFound := TRUE;
        v_faultCode := 5;
    ELSIF ((VentOpen AND VentClosed) OR (PurgeOpen AND PurgeClosed) OR (EqualizeOpen AND EqualizeClosed)) THEN
        v_faultFound := TRUE;
        v_faultCode := 6;
    ELSIF ((v_state = 25) OR (v_state = 30)) AND NOT (TowerBar >= 0.0 AND TowerBar <= 0.2) THEN
        v_faultFound := TRUE;
        v_faultCode := 7;
    ELSIF v_state = 30 AND NOT (VentOpen AND NOT VentClosed AND PurgeOpen AND NOT PurgeClosed AND PurgeNlMin >= 18.0 AND PurgeNlMin <= 22.0 AND PurgeDewPointC <= -40.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 8;
    ELSIF v_state = 50 AND (NOT VentClosed OR VentOpen OR NOT PurgeClosed OR PurgeOpen) THEN
        v_faultFound := TRUE;
        v_faultCode := 9;
    ELSIF ((v_state = 60) OR (v_state = 70) OR (v_state = 75)) AND NOT (TowerBar >= 6.9 AND TowerBar <= 7.1) THEN
        v_faultFound := TRUE;
        v_faultCode := 10;
    ELSIF v_state = 75 AND SampleValid AND TowerDewPointC > -40.0 THEN
        v_faultFound := TRUE;
        v_faultCode := 11;
    ELSIF v_state = 90 AND NOT (RegenRecipeQualified AND OnlineTowerSupplying AND InstrumentHealthy AND NOT EquipmentAlarm AND ServiceBar >= 6.95 AND ServiceBar <= 7.05 AND InletClosed AND OutletClosed AND VentClosed AND NOT VentOpen AND PurgeClosed AND NOT PurgeOpen AND EqualizeClosed AND NOT EqualizeOpen AND PurgeNlMin <= 0.1 AND TowerBar >= 6.9 AND TowerBar <= 7.1 AND SampleValid AND TowerDewPointC <= -40.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 12;
    ELSIF (TowerBar < 0.0 OR TowerBar > 10.0 OR ServiceBar < 0.0 OR ServiceBar > 10.0 OR PurgeNlMin < 0.0 OR PurgeNlMin > 30.0 OR PurgeTotalNl < 0.0 OR PurgeTotalNl > 100.0 OR PurgeDewPointC < -100.0 OR PurgeDewPointC > 60.0 OR TowerDewPointC < -100.0 OR TowerDewPointC > 60.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 13;
    END_IF;

    IF v_faultFound THEN
        v_state := 999;
        v_error := v_faultCode;
    ELSE
        v_transitioned := FALSE;
        v_newState := v_state;
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND RegenRecipeQualified AND OnlineTowerSupplying AND InstrumentHealthy AND NOT EquipmentAlarm AND ServiceBar >= 6.95 AND ServiceBar <= 7.05 AND InletClosed AND OutletClosed AND VentClosed AND NOT VentOpen AND PurgeClosed AND NOT PurgeOpen AND EqualizeClosed AND NOT EqualizeOpen AND PurgeNlMin <= 0.1 THEN
                    v_newState := 10;
                    v_started := TRUE;
                    v_isolated := FALSE;
                    v_depressurized := FALSE;
                    v_purged := FALSE;
                    v_repressurized := FALSE;
                    v_leakChecked := FALSE;
                    v_sampleCleared := FALSE;
                    v_dryProven := FALSE;
                    v_transitioned := TRUE;
                END_IF;
            10:
                IF InletClosed AND OutletClosed AND VentClosed AND NOT VentOpen AND PurgeClosed AND NOT PurgeOpen AND EqualizeClosed AND NOT EqualizeOpen AND PurgeNlMin <= 0.1 AND MeterZeroAck AND PurgeTotalNl <= 0.001 THEN
                    v_newState := 20;
                    v_isolated := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_newState := 999;
                    v_error := 110;
                    v_transitioned := TRUE;
                END_IF;
            20:
                IF VentOpen AND NOT VentClosed AND TowerBar >= 0.0 AND TowerBar <= 0.2 THEN
                    v_newState := 25;
                    v_depressurized := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_newState := 999;
                    v_error := 120;
                    v_transitioned := TRUE;
                END_IF;
            25:
                IF VentOpen AND NOT VentClosed AND PurgeOpen AND NOT PurgeClosed AND PurgeNlMin >= 18.0 AND PurgeNlMin <= 22.0 AND PurgeDewPointC <= -40.0 AND TowerBar >= 0.0 AND TowerBar <= 0.2 THEN
                    v_newState := 30;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_newState := 999;
                    v_error := 125;
                    v_transitioned := TRUE;
                END_IF;
            30:
                IF v_elapsedMs >= 120000 AND PurgeTotalNl >= 40.0 AND VentOpen AND NOT VentClosed AND PurgeOpen AND NOT PurgeClosed AND PurgeNlMin >= 18.0 AND PurgeNlMin <= 22.0 AND PurgeDewPointC <= -40.0 AND TowerBar >= 0.0 AND TowerBar <= 0.2 THEN
                    v_newState := 40;
                    v_purged := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 150000 THEN
                    v_newState := 999;
                    v_error := 130;
                    v_transitioned := TRUE;
                END_IF;
            40:
                IF VentClosed AND NOT VentOpen AND PurgeClosed AND NOT PurgeOpen AND EqualizeClosed AND NOT EqualizeOpen AND PurgeNlMin <= 0.1 THEN
                    v_newState := 50;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_newState := 999;
                    v_error := 140;
                    v_transitioned := TRUE;
                END_IF;
            50:
                IF EqualizeOpen AND NOT EqualizeClosed AND TowerBar >= 6.9 AND TowerBar <= 7.1 THEN
                    v_newState := 60;
                    v_repressurized := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_newState := 999;
                    v_error := 150;
                    v_transitioned := TRUE;
                END_IF;
            60:
                IF VentClosed AND NOT VentOpen AND PurgeClosed AND NOT PurgeOpen AND EqualizeClosed AND NOT EqualizeOpen AND PurgeNlMin <= 0.1 AND TowerBar >= 6.9 AND TowerBar <= 7.1 AND v_elapsedMs >= 1000 THEN
                    v_newState := 70;
                    v_leakChecked := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_newState := 999;
                    v_error := 160;
                    v_transitioned := TRUE;
                END_IF;
            70:
                IF VentClosed AND NOT VentOpen AND PurgeClosed AND NOT PurgeOpen AND EqualizeClosed AND NOT EqualizeOpen AND PurgeNlMin <= 0.1 AND NOT SampleValid THEN
                    v_newState := 75;
                    v_sampleCleared := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_newState := 999;
                    v_error := 170;
                    v_transitioned := TRUE;
                END_IF;
            75:
                IF VentClosed AND NOT VentOpen AND PurgeClosed AND NOT PurgeOpen AND EqualizeClosed AND NOT EqualizeOpen AND PurgeNlMin <= 0.1 AND SampleValid AND TowerDewPointC <= -40.0 THEN
                    v_newState := 90;
                    v_dryProven := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_newState := 999;
                    v_error := 175;
                    v_transitioned := TRUE;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_newState := 0;
                    v_transitioned := TRUE;
                END_IF;
        END_CASE;
        IF v_transitioned THEN
            v_state := v_newState;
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
VentCmd := ((v_state = 20) OR (v_state = 25) OR (v_state = 30));
PurgeCmd := ((v_state = 25) OR (v_state = 30));
EqualizeCmd := (v_state = 50);
ResetMeterCmd := (v_state = 10);
ClearSampleCmd := (v_state = 70);
TakeSampleCmd := (v_state = 75);
StandbyReady := (v_state = 90 AND RegenRecipeQualified AND OnlineTowerSupplying AND InstrumentHealthy AND NOT EquipmentAlarm AND ServiceBar >= 6.95 AND ServiceBar <= 7.05 AND InletClosed AND OutletClosed AND VentClosed AND NOT VentOpen AND PurgeClosed AND NOT PurgeOpen AND EqualizeClosed AND NOT EqualizeOpen AND PurgeNlMin <= 0.1 AND TowerBar >= 6.9 AND TowerBar <= 7.1 AND SampleValid AND TowerDewPointC <= -40.0);

END_FUNCTION_BLOCK