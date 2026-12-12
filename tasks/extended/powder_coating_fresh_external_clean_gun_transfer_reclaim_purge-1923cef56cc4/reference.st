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
    RecipeQualified : BOOL;
    GroundingOK : BOOL;
    ExtractionOK : BOOL;
    DoorLocked : BOOL;
    WasteReceiverReady : BOOL;
    HVOff : BOOL;
    PowderPumpsStopped : BOOL;
    LanceRaised : BOOL;
    OldPowderRemoved : BOOL;
    GunsAtPurge : BOOL;
    ExternalReady : BOOL;
    ExternalBusy : BOOL;
    ExternalDone : BOOL;
    ExternalValid : BOOL;
    GunFlow : BOOL;
    GunClosed : BOOL;
    TransferFlow : BOOL;
    TransferClosed : BOOL;
    ReclaimFlow : BOOL;
    ReclaimClosed : BOOL;
    EquipmentAlarm : BOOL;
    RecoveredSafe : BOOL;
    CleaningJobId : DINT;
    ExternalJobId : DINT;
    AirBar : REAL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    HVDisableRequest : BOOL;
    PowderStopRequest : BOOL;
    LanceRaiseRequest : BOOL;
    ExternalCleanStart : BOOL;
    ExternalCleanAck : BOOL;
    GunPurgeOpen : BOOL;
    TransferPurgeOpen : BOOL;
    ReclaimPurgeOpen : BOOL;
    ReadyForNewPowder : BOOL;
    Abort : BOOL;
    Quarantine : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    
    v_isolated : BOOL := FALSE;
    v_externalSeen : BOOL := FALSE;
    v_externalCleaned : BOOL := FALSE;
    v_externalCleared : BOOL := FALSE;
    v_gunFlowSeen : BOOL := FALSE;
    v_gunPurged : BOOL := FALSE;
    v_gunIsolated : BOOL := FALSE;
    v_transferFlowSeen : BOOL := FALSE;
    v_transferPurged : BOOL := FALSE;
    v_transferIsolated : BOOL := FALSE;
    v_reclaimFlowSeen : BOOL := FALSE;
    v_reclaimPurged : BOOL := FALSE;
    v_allClosed : BOOL := FALSE;
    v_heldJob : DINT := 0;
    
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_airBarValid : BOOL;
    v_airBarRange : BOOL;
    v_permValid : BOOL;
    v_faultTriggered : BOOL;
    v_faultCode : DINT;
    v_transitioned : BOOL;
    v_gotoState : DINT;
    
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_airBarValid := (AirBar = AirBar) AND (AirBar <= 3.4028234663852886e38) AND (AirBar >= -3.4028234663852886e38);
v_airBarRange := (AirBar >= 5.0) AND (AirBar <= 7.0);
v_permValid := RecipeQualified AND GroundingOK AND ExtractionOK AND DoorLocked AND WasteReceiverReady AND v_airBarRange;

v_faultTriggered := FALSE;
v_faultCode := 0;

IF v_state = 999 THEN
    v_resetGuard := SafetyOK AND RecoveredSafe AND HVOff AND PowderPumpsStopped AND LanceRaised AND OldPowderRemoved AND GunClosed AND NOT GunFlow AND TransferClosed AND NOT TransferFlow AND ReclaimClosed AND NOT ReclaimFlow AND ExternalReady AND NOT ExternalBusy AND NOT ExternalDone AND RecipeQualified AND GroundingOK AND ExtractionOK AND DoorLocked AND WasteReceiverReady AND v_airBarRange AND NOT EquipmentAlarm AND v_airBarValid;
    
    IF ResetCmd AND v_resetGuard THEN
        v_state := 0;
        v_error := 0;
        
        v_isolated := FALSE;
        v_externalSeen := FALSE;
        v_externalCleaned := FALSE;
        v_externalCleared := FALSE;
        v_gunFlowSeen := FALSE;
        v_gunPurged := FALSE;
        v_gunIsolated := FALSE;
        v_transferFlowSeen := FALSE;
        v_transferPurged := FALSE;
        v_transferIsolated := FALSE;
        v_reclaimFlowSeen := FALSE;
        v_reclaimPurged := FALSE;
        v_allClosed := FALSE;
        v_heldJob := 0;
        
        v_transitioned := TRUE;
    ELSE
        v_transitioned := FALSE;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_faultTriggered := TRUE;
        v_faultCode := 1;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 2;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 3;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 4;
    ELSIF NOT v_airBarValid THEN
        v_faultTriggered := TRUE;
        v_faultCode := 900;
    ELSIF EquipmentAlarm THEN
        v_faultTriggered := TRUE;
        v_faultCode := 5;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 87)) AND (NOT WorkpiecePresent OR (CleaningJobId <> v_heldJob) OR NOT v_permValid) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 6;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 87) OR (v_state = 90)) AND NOT (HVOff AND PowderPumpsStopped AND LanceRaised AND OldPowderRemoved) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 7;
    ELSIF (GunFlow AND GunClosed) OR (TransferFlow AND TransferClosed) OR (ReclaimFlow AND ReclaimClosed) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 8;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 87) OR (v_state = 90)) AND NOT (GunClosed AND NOT GunFlow) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 9;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 80) OR (v_state = 85) OR (v_state = 87) OR (v_state = 90)) AND NOT (TransferClosed AND NOT TransferFlow) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 10;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 90)) AND NOT (ReclaimClosed AND NOT ReclaimFlow) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 11;
    ELSIF v_state = 45 AND (NOT GunFlow OR GunClosed) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 12;
    ELSIF v_state = 65 AND (NOT TransferFlow OR TransferClosed) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 13;
    ELSIF v_state = 85 AND (NOT ReclaimFlow OR ReclaimClosed) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 14;
    ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 87) OR (v_state = 90)) AND NOT GunsAtPurge THEN
        v_faultTriggered := TRUE;
        v_faultCode := 15;
    ELSIF (ExternalBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 999))) OR (ExternalDone AND ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 999))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 16;
    ELSIF v_state = 25 AND NOT ExternalBusy AND NOT ExternalDone THEN
        v_faultTriggered := TRUE;
        v_faultCode := 17;
    ELSIF v_state = 25 AND ExternalDone AND (ExternalBusy OR NOT ExternalValid OR (ExternalJobId <> v_heldJob) OR NOT GunsAtPurge) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 18;
    ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 87) OR (v_state = 90)) AND NOT (ExternalReady AND NOT ExternalBusy AND NOT ExternalDone) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 19;
    ELSIF v_state = 90 AND ((CleaningJobId <> v_heldJob) OR NOT v_permValid) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 20;
    END_IF;

    IF v_faultTriggered THEN
        v_state := 999;
        v_error := v_faultCode;
        v_transitioned := TRUE;
    ELSE
        v_transitioned := FALSE;
        v_gotoState := v_state;
        
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND (CleaningJobId > 0) AND v_permValid AND ExternalReady AND NOT ExternalBusy AND NOT ExternalDone AND GunClosed AND NOT GunFlow AND TransferClosed AND NOT TransferFlow AND ReclaimClosed AND NOT ReclaimFlow THEN
                    v_gotoState := 10;
                    v_heldJob := CleaningJobId;
                    v_isolated := FALSE;
                    v_externalSeen := FALSE;
                    v_externalCleaned := FALSE;
                    v_externalCleared := FALSE;
                    v_gunFlowSeen := FALSE;
                    v_gunPurged := FALSE;
                    v_gunIsolated := FALSE;
                    v_transferFlowSeen := FALSE;
                    v_transferPurged := FALSE;
                    v_transferIsolated := FALSE;
                    v_reclaimFlowSeen := FALSE;
                    v_reclaimPurged := FALSE;
                    v_allClosed := FALSE;
                    v_transitioned := TRUE;
                END_IF;
            10:
                IF HVOff AND PowderPumpsStopped AND LanceRaised AND OldPowderRemoved THEN
                    v_gotoState := 20;
                    v_isolated := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_gotoState := 999;
                    v_error := 110;
                    v_transitioned := TRUE;
                END_IF;
            20:
                IF ExternalBusy AND NOT ExternalDone THEN
                    v_gotoState := 25;
                    v_externalSeen := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_gotoState := 999;
                    v_error := 120;
                    v_transitioned := TRUE;
                END_IF;
            25:
                IF ExternalDone AND NOT ExternalBusy AND ExternalValid AND (ExternalJobId = v_heldJob) AND GunsAtPurge THEN
                    v_gotoState := 30;
                    v_externalCleaned := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_gotoState := 999;
                    v_error := 125;
                    v_transitioned := TRUE;
                END_IF;
            30:
                IF ExternalReady AND NOT ExternalBusy AND NOT ExternalDone THEN
                    v_gotoState := 40;
                    v_externalCleared := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_gotoState := 999;
                    v_error := 130;
                    v_transitioned := TRUE;
                END_IF;
            40:
                IF GunFlow AND NOT GunClosed THEN
                    v_gotoState := 45;
                    v_gunFlowSeen := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_gotoState := 999;
                    v_error := 140;
                    v_transitioned := TRUE;
                END_IF;
            45:
                IF v_elapsedMs >= 10000 THEN
                    v_gotoState := 50;
                    v_gunPurged := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 15000 THEN
                    v_gotoState := 999;
                    v_error := 145;
                    v_transitioned := TRUE;
                END_IF;
            50:
                IF GunClosed AND NOT GunFlow THEN
                    v_gotoState := 60;
                    v_gunIsolated := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_gotoState := 999;
                    v_error := 150;
                    v_transitioned := TRUE;
                END_IF;
            60:
                IF TransferFlow AND NOT TransferClosed THEN
                    v_gotoState := 65;
                    v_transferFlowSeen := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_gotoState := 999;
                    v_error := 160;
                    v_transitioned := TRUE;
                END_IF;
            65:
                IF v_elapsedMs >= 5000 THEN
                    v_gotoState := 70;
                    v_transferPurged := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_gotoState := 999;
                    v_error := 165;
                    v_transitioned := TRUE;
                END_IF;
            70:
                IF TransferClosed AND NOT TransferFlow THEN
                    v_gotoState := 80;
                    v_transferIsolated := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_gotoState := 999;
                    v_error := 170;
                    v_transitioned := TRUE;
                END_IF;
            80:
                IF ReclaimFlow AND NOT ReclaimClosed THEN
                    v_gotoState := 85;
                    v_reclaimFlowSeen := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_gotoState := 999;
                    v_error := 180;
                    v_transitioned := TRUE;
                END_IF;
            85:
                IF v_elapsedMs >= 5000 THEN
                    v_gotoState := 87;
                    v_reclaimPurged := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_gotoState := 999;
                    v_error := 185;
                    v_transitioned := TRUE;
                END_IF;
            87:
                IF GunClosed AND NOT GunFlow AND TransferClosed AND NOT TransferFlow AND ReclaimClosed AND NOT ReclaimFlow THEN
                    v_gotoState := 90;
                    v_allClosed := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_gotoState := 999;
                    v_error := 187;
                    v_transitioned := TRUE;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_gotoState := 0;
                    v_transitioned := TRUE;
                END_IF;
        END_CASE;
        
        IF v_transitioned THEN
            v_state := v_gotoState;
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
HVDisableRequest := TRUE;
PowderStopRequest := TRUE;
LanceRaiseRequest := (v_state <> 0);
ExternalCleanStart := (v_state = 20) AND v_isolated AND HVOff AND PowderPumpsStopped AND LanceRaised AND OldPowderRemoved AND ExternalReady AND NOT ExternalBusy AND NOT ExternalDone AND v_permValid;
ExternalCleanAck := (v_state = 30);
GunPurgeOpen := ((v_state = 40) OR (v_state = 45)) AND v_externalCleared AND HVOff AND PowderPumpsStopped AND LanceRaised AND OldPowderRemoved AND GunsAtPurge AND TransferClosed AND NOT TransferFlow AND ReclaimClosed AND NOT ReclaimFlow AND v_permValid;
TransferPurgeOpen := ((v_state = 60) OR (v_state = 65)) AND v_gunIsolated AND v_gunPurged AND HVOff AND PowderPumpsStopped AND LanceRaised AND OldPowderRemoved AND GunsAtPurge AND GunClosed AND NOT GunFlow AND ReclaimClosed AND NOT ReclaimFlow AND v_permValid;
ReclaimPurgeOpen := ((v_state = 80) OR (v_state = 85)) AND v_transferIsolated AND v_transferPurged AND HVOff AND PowderPumpsStopped AND LanceRaised AND OldPowderRemoved AND GunsAtPurge AND GunClosed AND NOT GunFlow AND TransferClosed AND NOT TransferFlow AND v_permValid;
ReadyForNewPowder := (v_state = 90) AND v_allClosed AND v_reclaimPurged AND GunClosed AND NOT GunFlow AND TransferClosed AND NOT TransferFlow AND ReclaimClosed AND NOT ReclaimFlow AND HVOff AND PowderPumpsStopped AND LanceRaised AND OldPowderRemoved AND (CleaningJobId = v_heldJob) AND v_permValid;
Abort := (v_state = 999);
Quarantine := (v_state = 999);

END_FUNCTION_BLOCK