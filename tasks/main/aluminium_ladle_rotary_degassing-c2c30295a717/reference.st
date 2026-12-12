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
    LadleLocated : BOOL;
    LadleQualified : BOOL;
    AlloyMatched : BOOL;
    RecipeQualified : BOOL;
    RotorDryPreheated : BOOL;
    BaffleInstalled : BOOL;
    ExhaustOK : BOOL;
    GasReady : BOOL;
    GasIdentityOK : BOOL;
    EmergencyPurgePermitted : BOOL;
    LiftReady : BOOL;
    DriveReady : BOOL;
    EquipmentAlarm : BOOL;
    MeasurementsValid : BOOL;
    RotorUp : BOOL;
    RotorStopped : BOOL;
    RecordBusy : BOOL;
    RecordStored : BOOL;
    RecordAlarm : BOOL;
    DepthMm : REAL;
    RotorRpm : REAL;
    GasLMin : REAL;
    MeltTempC : REAL;
    BatchId : DINT;
    RecordBatchId : DINT;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    LowerCmd : BOOL;
    RaiseCmd : BOOL;
    SpinPermit : BOOL;
    RotorStopRequest : BOOL;
    LiftHoldRequest : BOOL;
    GasEnable : BOOL;
    EmergencyPurgeRequest : BOOL;
    RecordRequest : BOOL;
    RecordAck : BOOL;
    ProcessComplete : BOOL;
    TransferPermit : BOOL;
    Quarantine : BOOL;
    GasSetLMin : REAL;
    SpeedSetRpm : REAL;
    RecordExposureMs : DINT;
    RequestedBatchId : DINT;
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
    v_purgeCond : BOOL;
    v_gasEnableCond : BOOL;
    v_spinPermitCond : BOOL;
    v_lowerCmdCond : BOOL;
    v_raiseCmdCond : BOOL;
    v_transferPermitCond : BOOL;
    v_batchValid : BOOL;
    v_gasValid : BOOL;
    v_depthValid : BOOL;
    v_rpmValid : BOOL;
    v_tempValid : BOOL;
    v_gasFlowValid : BOOL;
    v_depthImmersionValid : BOOL;
    v_tempTreatmentValid : BOOL;
    v_speedValid : BOOL;
    v_rotorStoppedValid : BOOL;
    v_rotorUpValid : BOOL;
    v_recordClear : BOOL;
    v_batchMatch : BOOL;
    v_qualifiedInstall : BOOL;
    v_started : BOOL;
    v_gasEstablished : BOOL;
    v_immersedSeen : BOOL;
    v_speedEstablished : BOOL;
    v_treated : BOOL;
    v_stoppedSeen : BOOL;
    v_raisedSeen : BOOL;
    v_gasOffSeen : BOOL;
    v_recordStarted : BOOL;
    v_recordSeen : BOOL;
    v_recordCleared : BOOL;
    v_selectedBatch : DINT;
    v_exposureMs : DINT;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND LiftReady AND DriveReady AND NOT EquipmentAlarm AND NOT RecordAlarm AND NOT WorkpiecePresent AND RotorUp AND (DepthMm <= 5.0) AND RotorStopped AND (RotorRpm <= 1.0) AND (GasLMin <= 0.1) AND NOT RecordBusy AND NOT RecordStored) AND (DepthMm = DepthMm) AND (DepthMm <= 3.4028234663852886e38) AND (DepthMm >= -3.4028234663852886e38) AND (RotorRpm = RotorRpm) AND (RotorRpm <= 3.4028234663852886e38) AND (RotorRpm >= -3.4028234663852886e38) AND (GasLMin = GasLMin) AND (GasLMin <= 3.4028234663852886e38) AND (GasLMin >= -3.4028234663852886e38) AND (MeltTempC = MeltTempC) AND (MeltTempC <= 3.4028234663852886e38) AND (MeltTempC >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_state := 0;
        v_error := 0;
        v_started := FALSE;
        v_gasEstablished := FALSE;
        v_immersedSeen := FALSE;
        v_speedEstablished := FALSE;
        v_treated := FALSE;
        v_stoppedSeen := FALSE;
        v_raisedSeen := FALSE;
        v_gasOffSeen := FALSE;
        v_recordStarted := FALSE;
        v_recordSeen := FALSE;
        v_recordCleared := FALSE;
        v_selectedBatch := 0;
        v_exposureMs := 0;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_state := 999;
        v_error := 1;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90)) THEN
        v_state := 999;
        v_error := 2;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90)) THEN
        v_state := 999;
        v_error := 3;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_state := 999;
        v_error := 4;
    ELSIF NOT (DepthMm = DepthMm) OR NOT (DepthMm <= 3.4028234663852886e38) OR NOT (DepthMm >= -3.4028234663852886e38) THEN
        v_state := 999;
        v_error := 900;
    ELSIF NOT (RotorRpm = RotorRpm) OR NOT (RotorRpm <= 3.4028234663852886e38) OR NOT (RotorRpm >= -3.4028234663852886e38) THEN
        v_state := 999;
        v_error := 901;
    ELSIF NOT (GasLMin = GasLMin) OR NOT (GasLMin <= 3.4028234663852886e38) OR NOT (GasLMin >= -3.4028234663852886e38) THEN
        v_state := 999;
        v_error := 902;
    ELSIF NOT (MeltTempC = MeltTempC) OR NOT (MeltTempC <= 3.4028234663852886e38) OR NOT (MeltTempC >= -3.4028234663852886e38) THEN
        v_state := 999;
        v_error := 903;
    ELSIF (NOT LiftReady) OR (NOT DriveReady) OR EquipmentAlarm OR RecordAlarm THEN
        v_state := 999;
        v_error := 5;
    ELSIF (RotorUp AND (DepthMm > 5.0)) OR (RotorStopped AND (RotorRpm > 1.0)) OR (RecordBusy AND RecordStored) THEN
        v_state := 999;
        v_error := 6;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 87)) AND ((NOT (WorkpiecePresent AND LadleLocated AND LadleQualified AND AlloyMatched AND RecipeQualified AND RotorDryPreheated AND BaffleInstalled AND ExhaustOK AND GasReady AND GasIdentityOK AND MeasurementsValid AND (BatchId > 0))) OR (BatchId <> v_selectedBatch)) THEN
        v_state := 999;
        v_error := 7;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND NOT ((GasLMin >= 8.0) AND (GasLMin <= 12.0)) THEN
        v_state := 999;
        v_error := 8;
    ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND NOT ((NOT RotorUp) AND (DepthMm >= 240.0) AND (DepthMm <= 260.0)) THEN
        v_state := 999;
        v_error := 9;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND NOT ((MeltTempC >= 700.0) AND (MeltTempC <= 740.0)) THEN
        v_state := 999;
        v_error := 10;
    ELSIF (v_state = 40) AND NOT ((NOT RotorStopped) AND (RotorRpm >= 450.0) AND (RotorRpm <= 550.0)) THEN
        v_state := 999;
        v_error := 11;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 87)) AND NOT (RotorStopped AND (RotorRpm <= 1.0)) THEN
        v_state := 999;
        v_error := 12;
    ELSIF ((v_state = 10) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 87)) AND NOT (RotorUp AND (DepthMm <= 5.0)) THEN
        v_state := 999;
        v_error := 13;
    ELSIF ((v_state = 80) OR (v_state = 85) OR (v_state = 87)) AND (GasLMin > 0.1) THEN
        v_state := 999;
        v_error := 14;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND NOT ((NOT RecordBusy) AND (NOT RecordStored)) THEN
        v_state := 999;
        v_error := 15;
    ELSIF (v_state = 80) AND RecordStored THEN
        v_state := 999;
        v_error := 16;
    ELSIF (v_state = 85) AND ((NOT (RecordBusy OR RecordStored)) OR (RecordStored AND (RecordBatchId <> v_selectedBatch))) THEN
        v_state := 999;
        v_error := 17;
    ELSIF (DepthMm < 0.0) OR (DepthMm > 300.0) OR (RotorRpm < 0.0) OR (RotorRpm > 650.0) OR (GasLMin < 0.0) OR (GasLMin > 20.0) OR (MeltTempC < 600.0) OR (MeltTempC > 800.0) OR (BatchId < 0) OR (RecordBatchId < 0) THEN
        v_state := 999;
        v_error := 18;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND LadleLocated AND LadleQualified AND AlloyMatched AND RecipeQualified AND RotorDryPreheated AND BaffleInstalled AND ExhaustOK AND GasReady AND GasIdentityOK AND MeasurementsValid AND (BatchId > 0) AND RotorUp AND (DepthMm <= 5.0) AND RotorStopped AND (RotorRpm <= 1.0) AND (GasLMin <= 0.1) AND (MeltTempC >= 700.0) AND (MeltTempC <= 740.0) AND NOT RecordBusy AND NOT RecordStored THEN
                    v_state := 10;
                    v_started := TRUE;
                    v_gasEstablished := FALSE;
                    v_immersedSeen := FALSE;
                    v_speedEstablished := FALSE;
                    v_treated := FALSE;
                    v_stoppedSeen := FALSE;
                    v_raisedSeen := FALSE;
                    v_gasOffSeen := FALSE;
                    v_recordStarted := FALSE;
                    v_recordSeen := FALSE;
                    v_recordCleared := FALSE;
                    v_selectedBatch := BatchId;
                    v_exposureMs := 0;
                END_IF;
            10:
                IF (GasLMin >= 8.0) AND (GasLMin <= 12.0) THEN
                    v_state := 20;
                    v_gasEstablished := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 110;
                END_IF;
            20:
                IF (NOT RotorUp) AND (DepthMm >= 240.0) AND (DepthMm <= 260.0) THEN
                    v_state := 30;
                    v_immersedSeen := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            30:
                IF (NOT RotorStopped) AND (RotorRpm >= 450.0) AND (RotorRpm <= 550.0) THEN
                    v_state := 40;
                    v_speedEstablished := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            40:
                IF v_elapsedMs >= 600000 THEN
                    v_state := 50;
                    v_treated := TRUE;
                    v_exposureMs := v_elapsedMs;
                ELSIF v_elapsedMs >= 605000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            50:
                IF RotorStopped AND (RotorRpm <= 1.0) THEN
                    v_state := 60;
                    v_stoppedSeen := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            60:
                IF RotorUp AND (DepthMm <= 5.0) THEN
                    v_state := 70;
                    v_raisedSeen := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            70:
                IF GasLMin <= 0.1 THEN
                    v_state := 80;
                    v_gasOffSeen := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 170;
                END_IF;
            80:
                IF RecordBusy AND NOT RecordStored THEN
                    v_state := 85;
                    v_recordStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 180;
                END_IF;
            85:
                IF RecordStored AND NOT RecordBusy AND (RecordBatchId = v_selectedBatch) THEN
                    v_state := 87;
                    v_recordSeen := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 185;
                END_IF;
            87:
                IF NOT RecordBusy AND NOT RecordStored THEN
                    v_state := 90;
                    v_recordCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 187;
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

v_batchValid := (BatchId > 0);
v_gasValid := (GasLMin >= 8.0) AND (GasLMin <= 12.0);
v_depthValid := (DepthMm <= 5.0);
v_rpmValid := (RotorRpm <= 1.0);
v_tempValid := (MeltTempC >= 700.0) AND (MeltTempC <= 740.0);
v_gasFlowValid := (GasLMin >= 8.0) AND (GasLMin <= 12.0);
v_depthImmersionValid := (DepthMm >= 240.0) AND (DepthMm <= 260.0);
v_tempTreatmentValid := (MeltTempC >= 700.0) AND (MeltTempC <= 740.0);
v_speedValid := (RotorRpm >= 450.0) AND (RotorRpm <= 550.0);
v_rotorStoppedValid := RotorStopped AND (RotorRpm <= 1.0);
v_rotorUpValid := RotorUp AND (DepthMm <= 5.0);
v_recordClear := (NOT RecordBusy) AND (NOT RecordStored);
v_batchMatch := (BatchId = v_selectedBatch);
v_qualifiedInstall := WorkpiecePresent AND LadleLocated AND LadleQualified AND AlloyMatched AND RecipeQualified AND RotorDryPreheated AND BaffleInstalled AND ExhaustOK AND GasReady AND GasIdentityOK AND MeasurementsValid;

v_lowerCmdCond := (v_state = 20) AND v_qualifiedInstall AND v_batchValid AND RotorStopped AND v_rpmValid AND v_gasFlowValid;
LowerCmd := v_lowerCmdCond;

v_raiseCmdCond := (v_state = 60) AND v_qualifiedInstall AND v_batchValid AND RotorStopped AND v_rpmValid AND v_gasFlowValid;
RaiseCmd := v_raiseCmdCond;

v_spinPermitCond := ((v_state = 30) OR (v_state = 40)) AND v_qualifiedInstall AND v_batchValid AND v_gasFlowValid AND (NOT RotorUp) AND v_depthImmersionValid AND v_tempTreatmentValid;
SpinPermit := v_spinPermitCond;

RotorStopRequest := ((v_state <> 30) AND (v_state <> 40));

LiftHoldRequest := ((v_state <> 20) AND (v_state <> 60));

v_purgeCond := (v_state = 999) AND (DepthMm > 5.0) AND (NOT RotorUp) AND EmergencyPurgePermitted AND GasReady AND GasIdentityOK AND ExhaustOK;
v_gasEnableCond := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) OR v_purgeCond;
GasEnable := v_gasEnableCond;

EmergencyPurgeRequest := v_purgeCond;

IF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) THEN
    GasSetLMin := 10.0;
ELSIF v_purgeCond THEN
    GasSetLMin := 5.0;
ELSE
    GasSetLMin := 0.0;
END_IF;

IF ((v_state = 30) OR (v_state = 40)) THEN
    SpeedSetRpm := 500.0;
ELSE
    SpeedSetRpm := 0.0;
END_IF;

RecordRequest := (v_state = 80) AND (NOT RecordBusy) AND (NOT RecordStored);
RecordAck := (v_state = 87);
RequestedBatchId := v_selectedBatch;
RecordExposureMs := v_exposureMs;
ProcessComplete := (v_state = 90);

v_transferPermitCond := (v_state = 90) AND RotorUp AND (DepthMm <= 5.0) AND RotorStopped AND (RotorRpm <= 1.0) AND (GasLMin <= 0.1) AND (NOT RecordBusy) AND (NOT RecordStored);
TransferPermit := v_transferPermitCond;

Quarantine := (v_state = 999) AND v_started;

END_FUNCTION_BLOCK