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
    BasketLocated : BOOL;
    LoadQualified : BOOL;
    ChemistryQualified : BOOL;
    DrainPathQualified : BOOL;
    AirQualityOK : BOOL;
    DoorClosed : BOOL;
    DoorLocked : BOOL;
    UnitReady : BOOL;
    UnitBusy : BOOL;
    UnitDone : BOOL;
    UnitAlarm : BOOL;
    RecordComplete : BOOL;
    ProfileAccepted : BOOL;
    WashBathQualified : BOOL;
    RinseBathQualified : BOOL;
    FilterReady : BOOL;
    LiquidDrained : BOOL;
    PumpsStopped : BOOL;
    HeaterOff : BOOL;
    BasketStopped : BOOL;
    AtmosphereEqualized : BOOL;
    SafeUnloadPermission : BOOL;
    Operation : DINT;
    WashMinTempC : REAL;
    WashMaxTempC : REAL;
    RinseConductivityUs : REAL;
    ChamberGaugeKPa : REAL;
    PartTempC : REAL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    DoorLockCmd : BOOL;
    DoorUnlockCmd : BOOL;
    UnitExecute : BOOL;
    UnitAck : BOOL;
    UnitAbort : BOOL;
    UnloadPermit : BOOL;
    ProcessOK : BOOL;
    ProcessNOK : BOOL;
    Quarantine : BOOL;
    OperationRequest : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_startEdge : BOOL;
    v_doorSecured : BOOL := FALSE;
    v_washStarted : BOOL := FALSE;
    v_washSeen : BOOL := FALSE;
    v_washQualified : BOOL := FALSE;
    v_washDrained : BOOL := FALSE;
    v_rinseStarted : BOOL := FALSE;
    v_rinseSeen : BOOL := FALSE;
    v_rinseQualified : BOOL := FALSE;
    v_rinseDrained : BOOL := FALSE;
    v_dryStarted : BOOL := FALSE;
    v_drySeen : BOOL := FALSE;
    v_dryQualified : BOOL := FALSE;
    v_conditionStarted : BOOL := FALSE;
    v_conditionSeen : BOOL := FALSE;
    v_safeVerified : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_realMax : REAL;
    v_realMin : REAL;
    fb_edge : User_RisingEdge;
END_VAR

v_realMax := 3.4028234663852886E38;
v_realMin := -3.4028234663852886E38;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND NOT UnitAlarm AND NOT WorkpiecePresent AND NOT DoorLocked AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND LiquidDrained AND PumpsStopped AND BasketStopped AND HeaterOff AND AtmosphereEqualized AND (ChamberGaugeKPa >= -1.0) AND (ChamberGaugeKPa <= 1.0) AND (PartTempC <= 45.0) AND SafeUnloadPermission)
    AND (WashMinTempC = WashMinTempC AND WashMinTempC <= v_realMax AND WashMinTempC >= v_realMin)
    AND (WashMaxTempC = WashMaxTempC AND WashMaxTempC <= v_realMax AND WashMaxTempC >= v_realMin)
    AND (RinseConductivityUs = RinseConductivityUs AND RinseConductivityUs <= v_realMax AND RinseConductivityUs >= v_realMin)
    AND (ChamberGaugeKPa = ChamberGaugeKPa AND ChamberGaugeKPa <= v_realMax AND ChamberGaugeKPa >= v_realMin)
    AND (PartTempC = PartTempC AND PartTempC <= v_realMax AND PartTempC >= v_realMin);

    IF ResetCmd AND v_resetGuard THEN
        v_doorSecured := FALSE;
        v_washStarted := FALSE;
        v_washSeen := FALSE;
        v_washQualified := FALSE;
        v_washDrained := FALSE;
        v_rinseStarted := FALSE;
        v_rinseSeen := FALSE;
        v_rinseQualified := FALSE;
        v_rinseDrained := FALSE;
        v_dryStarted := FALSE;
        v_drySeen := FALSE;
        v_dryQualified := FALSE;
        v_conditionStarted := FALSE;
        v_conditionSeen := FALSE;
        v_safeVerified := FALSE;
        v_rejectLatched := FALSE;
        v_error := 0;
        v_state := 0;
    END_IF;
ELSIF NOT SafetyOK THEN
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
ELSIF NOT (WashMinTempC = WashMinTempC AND WashMinTempC <= v_realMax AND WashMinTempC >= v_realMin) THEN
    v_error := 900;
    v_state := 999;
ELSIF NOT (WashMaxTempC = WashMaxTempC AND WashMaxTempC <= v_realMax AND WashMaxTempC >= v_realMin) THEN
    v_error := 901;
    v_state := 999;
ELSIF NOT (RinseConductivityUs = RinseConductivityUs AND RinseConductivityUs <= v_realMax AND RinseConductivityUs >= v_realMin) THEN
    v_error := 902;
    v_state := 999;
ELSIF NOT (ChamberGaugeKPa = ChamberGaugeKPa AND ChamberGaugeKPa <= v_realMax AND ChamberGaugeKPa >= v_realMin) THEN
    v_error := 903;
    v_state := 999;
ELSIF NOT (PartTempC = PartTempC AND PartTempC <= v_realMax AND PartTempC >= v_realMin) THEN
    v_error := 904;
    v_state := 999;
ELSIF UnitAlarm THEN
    v_error := 5;
    v_state := 999;
ELSIF (UnitBusy AND UnitDone) OR (DoorLocked AND NOT DoorClosed) THEN
    v_error := 6;
    v_state := 999;
ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) OR (v_state = 89)) AND NOT (WorkpiecePresent AND BasketLocated AND LoadQualified AND ChemistryQualified AND DrainPathQualified AND AirQualityOK) THEN
    v_error := 7;
    v_state := 999;
ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88)) AND NOT (DoorClosed AND DoorLocked) THEN
    v_error := 8;
    v_state := 999;
ELSIF UnitBusy AND NOT ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) THEN
    v_error := 9;
    v_state := 999;
ELSIF UnitDone AND NOT ((v_state = 25) OR (v_state = 30) OR (v_state = 45) OR (v_state = 50) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85)) THEN
    v_error := 10;
    v_state := 999;
ELSIF ((v_state = 25) OR (v_state = 45) OR (v_state = 65) OR (v_state = 80)) AND NOT UnitBusy AND NOT UnitDone THEN
    v_error := 11;
    v_state := 999;
ELSIF NOT ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
    v_error := 12;
    v_state := 999;
ELSIF ((v_state = 25) OR (v_state = 30)) AND UnitDone AND (Operation <> 41 OR NOT RecordComplete) THEN
    v_error := 13;
    v_state := 999;
ELSIF ((v_state = 45) OR (v_state = 50)) AND UnitDone AND (Operation <> 42 OR NOT RecordComplete) THEN
    v_error := 14;
    v_state := 999;
ELSIF ((v_state = 65) OR (v_state = 70)) AND UnitDone AND (Operation <> 43 OR NOT RecordComplete) THEN
    v_error := 15;
    v_state := 999;
ELSIF ((v_state = 80) OR (v_state = 85)) AND UnitDone AND (Operation <> 44 OR NOT RecordComplete OR NOT ProfileAccepted) THEN
    v_error := 16;
    v_state := 999;
ELSIF (((v_state = 20) OR (v_state = 25) OR (v_state = 30)) AND NOT WashBathQualified) OR (((v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND NOT RinseBathQualified) THEN
    v_error := 17;
    v_state := 999;
ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND NOT FilterReady THEN
    v_error := 18;
    v_state := 999;
ELSIF ((v_state = 89) OR (v_state = 90) OR (v_state = 91)) AND NOT (LiquidDrained AND PumpsStopped AND BasketStopped AND HeaterOff AND AtmosphereEqualized AND (ChamberGaugeKPa >= -1.0) AND (ChamberGaugeKPa <= 1.0) AND (PartTempC <= 45.0) AND SafeUnloadPermission) THEN
    v_error := 19;
    v_state := 999;
ELSIF ((v_state = 40) OR (v_state = 60)) AND NOT UnitBusy AND NOT (LiquidDrained AND PumpsStopped AND BasketStopped) THEN
    v_error := 20;
    v_state := 999;
ELSIF (WashMinTempC < 0.0) OR (WashMaxTempC > 90.0) OR (WashMinTempC > WashMaxTempC) OR (RinseConductivityUs < 0.0) OR (RinseConductivityUs > 2000.0) OR (ChamberGaugeKPa < -110.0) OR (ChamberGaugeKPa > 20.0) OR (PartTempC < 0.0) OR (PartTempC > 100.0) THEN
    v_error := 21;
    v_state := 999;
ELSE
    CASE v_state OF
        0:
            IF AutoMode AND v_startEdge AND WorkpiecePresent AND BasketLocated AND LoadQualified AND ChemistryQualified AND DrainPathQualified AND AirQualityOK AND DoorClosed AND NOT DoorLocked AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND LiquidDrained AND PumpsStopped AND BasketStopped AND HeaterOff AND AtmosphereEqualized AND (ChamberGaugeKPa >= -1.0) AND (ChamberGaugeKPa <= 1.0) AND (PartTempC <= 45.0) AND SafeUnloadPermission AND WashBathQualified AND RinseBathQualified AND FilterReady THEN
                v_state := 10;
                v_doorSecured := FALSE;
                v_washStarted := FALSE;
                v_washSeen := FALSE;
                v_washQualified := FALSE;
                v_washDrained := FALSE;
                v_rinseStarted := FALSE;
                v_rinseSeen := FALSE;
                v_rinseQualified := FALSE;
                v_rinseDrained := FALSE;
                v_dryStarted := FALSE;
                v_drySeen := FALSE;
                v_dryQualified := FALSE;
                v_conditionStarted := FALSE;
                v_conditionSeen := FALSE;
                v_safeVerified := FALSE;
                v_rejectLatched := FALSE;
            END_IF;
        10:
            IF DoorClosed AND DoorLocked THEN
                v_state := 20;
                v_doorSecured := TRUE;
            ELSIF v_elapsedMs >= 5000 THEN
                v_state := 999;
                v_error := 110;
            END_IF;
        20:
            IF UnitBusy THEN
                v_state := 25;
                v_washStarted := TRUE;
            ELSIF v_elapsedMs >= 5000 THEN
                v_state := 999;
                v_error := 120;
            END_IF;
        25:
            IF UnitDone AND NOT UnitBusy AND ProfileAccepted AND (WashMinTempC >= 50.0) AND (WashMaxTempC <= 65.0) THEN
                v_state := 30;
                v_washSeen := TRUE;
                v_washQualified := TRUE;
            ELSIF UnitDone AND NOT UnitBusy THEN
                v_state := 30;
                v_washSeen := TRUE;
                v_rejectLatched := TRUE;
            ELSIF v_elapsedMs >= 120000 THEN
                v_state := 999;
                v_error := 125;
            END_IF;
        30:
            IF UnitReady AND NOT UnitBusy AND NOT UnitDone AND v_rejectLatched THEN
                v_state := 75;
            ELSIF UnitReady AND NOT UnitBusy AND NOT UnitDone AND v_washQualified AND NOT v_rejectLatched THEN
                v_state := 35;
            ELSIF v_elapsedMs >= 5000 THEN
                v_state := 999;
                v_error := 130;
            END_IF;
        35:
            IF LiquidDrained AND PumpsStopped AND BasketStopped THEN
                v_state := 40;
                v_washDrained := TRUE;
            ELSIF v_elapsedMs >= 5000 THEN
                v_state := 999;
                v_error := 135;
            END_IF;
        40:
            IF UnitBusy THEN
                v_state := 45;
                v_rinseStarted := TRUE;
            ELSIF v_elapsedMs >= 5000 THEN
                v_state := 999;
                v_error := 140;
            END_IF;
        45:
            IF UnitDone AND NOT UnitBusy AND ProfileAccepted AND (RinseConductivityUs <= 30.0) THEN
                v_state := 50;
                v_rinseSeen := TRUE;
                v_rinseQualified := TRUE;
            ELSIF UnitDone AND NOT UnitBusy THEN
                v_state := 50;
                v_rinseSeen := TRUE;
                v_rejectLatched := TRUE;
            ELSIF v_elapsedMs >= 120000 THEN
                v_state := 999;
                v_error := 145;
            END_IF;
        50:
            IF UnitReady AND NOT UnitBusy AND NOT UnitDone AND v_rejectLatched THEN
                v_state := 75;
            ELSIF UnitReady AND NOT UnitBusy AND NOT UnitDone AND v_rinseQualified AND NOT v_rejectLatched THEN
                v_state := 55;
            ELSIF v_elapsedMs >= 5000 THEN
                v_state := 999;
                v_error := 150;
            END_IF;
        55:
            IF LiquidDrained AND PumpsStopped AND BasketStopped THEN
                v_state := 60;
                v_rinseDrained := TRUE;
            ELSIF v_elapsedMs >= 5000 THEN
                v_state := 999;
                v_error := 155;
            END_IF;
        60:
            IF UnitBusy THEN
                v_state := 65;
                v_dryStarted := TRUE;
            ELSIF v_elapsedMs >= 5000 THEN
                v_state := 999;
                v_error := 160;
            END_IF;
        65:
            IF UnitDone AND NOT UnitBusy AND ProfileAccepted THEN
                v_state := 70;
                v_drySeen := TRUE;
                v_dryQualified := TRUE;
            ELSIF UnitDone AND NOT UnitBusy THEN
                v_state := 70;
                v_drySeen := TRUE;
                v_rejectLatched := TRUE;
            ELSIF v_elapsedMs >= 120000 THEN
                v_state := 999;
                v_error := 165;
            END_IF;
        70:
            IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                v_state := 75;
            ELSIF v_elapsedMs >= 5000 THEN
                v_state := 999;
                v_error := 170;
            END_IF;
        75:
            IF UnitBusy THEN
                v_state := 80;
                v_conditionStarted := TRUE;
            ELSIF v_elapsedMs >= 5000 THEN
                v_state := 999;
                v_error := 175;
            END_IF;
        80:
            IF UnitDone AND NOT UnitBusy THEN
                v_state := 85;
                v_conditionSeen := TRUE;
            ELSIF v_elapsedMs >= 120000 THEN
                v_state := 999;
                v_error := 180;
            END_IF;
        85:
            IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                v_state := 88;
            ELSIF v_elapsedMs >= 5000 THEN
                v_state := 999;
                v_error := 185;
            END_IF;
        88:
            IF LiquidDrained AND PumpsStopped AND BasketStopped AND HeaterOff AND AtmosphereEqualized AND (ChamberGaugeKPa >= -1.0) AND (ChamberGaugeKPa <= 1.0) AND (PartTempC <= 45.0) AND SafeUnloadPermission THEN
                v_state := 89;
                v_safeVerified := TRUE;
            ELSIF v_elapsedMs >= 5000 THEN
                v_state := 999;
                v_error := 188;
            END_IF;
        89:
            IF NOT DoorLocked AND v_rejectLatched THEN
                v_state := 91;
            ELSIF NOT DoorLocked AND v_washQualified AND v_rinseQualified AND v_dryQualified AND NOT v_rejectLatched THEN
                v_state := 90;
            ELSIF v_elapsedMs >= 5000 THEN
                v_state := 999;
                v_error := 189;
            END_IF;
        90:
            IF CycleAck AND NOT WorkpiecePresent THEN
                v_state := 0;
            END_IF;
        91:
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
Busy := ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999));
CycleDone := ((v_state = 90) OR (v_state = 91));
Fault := (v_state = 999);
FaultCode := v_error;
GoodCount := v_goodCount;
RejectCount := v_rejectCount;
DoorLockCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) OR (v_state = 999));
DoorUnlockCmd := (v_state = 89) AND LiquidDrained AND PumpsStopped AND BasketStopped AND HeaterOff AND AtmosphereEqualized AND (ChamberGaugeKPa >= -1.0) AND (ChamberGaugeKPa <= 1.0) AND (PartTempC <= 45.0) AND SafeUnloadPermission AND UnitReady AND NOT UnitBusy AND NOT UnitDone;
UnitExecute := (((v_state = 20) OR (v_state = 40) OR (v_state = 60) OR (v_state = 75)) AND DoorClosed AND DoorLocked AND WorkpiecePresent AND BasketLocated AND LoadQualified AND ChemistryQualified AND DrainPathQualified AND AirQualityOK AND (((v_state <> 20) AND (v_state <> 40)) OR FilterReady) AND ((v_state <> 20) OR WashBathQualified) AND ((v_state <> 40) OR RinseBathQualified));
UnitAck := ((v_state = 30) OR (v_state = 50) OR (v_state = 70) OR (v_state = 85));
UnitAbort := (v_state = 999);
IF (v_state = 20) OR (v_state = 25) OR (v_state = 30) THEN
    OperationRequest := 41;
ELSIF (v_state = 40) OR (v_state = 45) OR (v_state = 50) THEN
    OperationRequest := 42;
ELSIF (v_state = 60) OR (v_state = 65) OR (v_state = 70) THEN
    OperationRequest := 43;
ELSE
    OperationRequest := 44;
END_IF;
UnloadPermit := (((v_state = 90) OR (v_state = 91)) AND NOT DoorLocked AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND LiquidDrained AND PumpsStopped AND BasketStopped AND HeaterOff AND AtmosphereEqualized AND (ChamberGaugeKPa >= -1.0) AND (ChamberGaugeKPa <= 1.0) AND (PartTempC <= 45.0) AND SafeUnloadPermission);
ProcessOK := (v_state = 90);
ProcessNOK := (v_state = 91);
Quarantine := v_rejectLatched OR ((v_state = 999) AND v_washStarted);

END_FUNCTION_BLOCK