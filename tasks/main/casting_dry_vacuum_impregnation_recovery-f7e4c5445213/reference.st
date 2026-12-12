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
    PartsCleanDry : BOOL;
    BasketLocated : BOOL;
    SealantQualified : BOOL;
    VaporCompatible : BOOL;
    TankCapacityOK : BOOL;
    DoorClosed : BOOL;
    DoorOpen : BOOL;
    DoorLocked : BOOL;
    VacuumReady : BOOL;
    VacuumStopped : BOOL;
    PressureEqualized : BOOL;
    ResinFull : BOOL;
    ResinEmpty : BOOL;
    FillValveClosed : BOOL;
    DrainValveClosed : BOOL;
    FlowStopped : BOOL;
    IndependentUnlockPermit : BOOL;
    RecoveredEmpty : BOOL;
    PressureKPa : REAL;
    ResinTempC : REAL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    LockCmd : BOOL;
    VacuumEnable : BOOL;
    FillSealantCmd : BOOL;
    VentEnable : BOOL;
    RecoverSealantCmd : BOOL;
    UnlockCmd : BOOL;
    ContainmentHold : BOOL;
    AbortRequest : BOOL;
    WashCureHandover : BOOL;
    Quarantine : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_dryVacuumDone : BOOL := FALSE;
    v_wetted : BOOL := FALSE;
    v_equalizedSeen : BOOL := FALSE;
    v_soakDone : BOOL := FALSE;
    v_recovered : BOOL := FALSE;
    v_valvesSafe : BOOL := FALSE;
    v_released : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    fb_edge : User_RiseEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND RecoveredEmpty AND NOT WorkpiecePresent AND DoorOpen AND NOT DoorLocked AND ResinEmpty AND NOT ResinFull AND VacuumStopped AND (ResinTempC >= 15.0) AND (ResinTempC <= 30.0) AND PressureEqualized AND (PressureKPa >= 95.0) AND (PressureKPa <= 105.0) AND FillValveClosed AND DrainValveClosed AND FlowStopped) AND (PressureKPa = PressureKPa AND PressureKPa <= 3.4028234663852886E38 AND PressureKPa >= -3.4028234663852886E38) AND (ResinTempC = ResinTempC AND ResinTempC <= 3.4028234663852886E38 AND ResinTempC >= -3.4028234663852886E38);
    IF ResetCmd AND v_resetGuard THEN
        v_dryVacuumDone := FALSE;
        v_wetted := FALSE;
        v_equalizedSeen := FALSE;
        v_soakDone := FALSE;
        v_recovered := FALSE;
        v_valvesSafe := FALSE;
        v_released := FALSE;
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
    ELSIF NOT (PressureKPa = PressureKPa AND PressureKPa <= 3.4028234663852886E38 AND PressureKPa >= -3.4028234663852886E38) THEN
        v_state := 999;
        v_error := 900;
    ELSIF NOT (ResinTempC = ResinTempC AND ResinTempC <= 3.4028234663852886E38 AND ResinTempC >= -3.4028234663852886E38) THEN
        v_state := 999;
        v_error := 901;
    ELSIF (PressureKPa < 0.0) OR (PressureKPa > 110.0) THEN
        v_state := 999;
        v_error := 5;
    ELSIF (ResinTempC < 15.0) OR (ResinTempC > 30.0) THEN
        v_state := 999;
        v_error := 6;
    ELSIF DoorOpen AND DoorClosed THEN
        v_state := 999;
        v_error := 7;
    ELSIF ResinFull AND ResinEmpty THEN
        v_state := 999;
        v_error := 8;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND (NOT WorkpiecePresent OR NOT BasketLocated) THEN
        v_state := 999;
        v_error := 9;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (DoorClosed AND DoorLocked AND NOT DoorOpen) THEN
        v_state := 999;
        v_error := 10;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45)) AND (NOT SealantQualified OR NOT VaporCompatible) THEN
        v_state := 999;
        v_error := 11;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35)) AND NOT VacuumReady THEN
        v_state := 999;
        v_error := 12;
    ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 35)) AND NOT ((PressureKPa >= 5.0) AND (PressureKPa <= 10.0)) THEN
        v_state := 999;
        v_error := 13;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25)) AND (NOT ResinEmpty OR NOT FillValveClosed OR NOT DrainValveClosed) THEN
        v_state := 999;
        v_error := 14;
    ELSIF ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45)) AND NOT DrainValveClosed THEN
        v_state := 999;
        v_error := 15;
    ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45)) AND (NOT ResinFull OR ResinEmpty) THEN
        v_state := 999;
        v_error := 16;
    ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 80) OR (v_state = 90)) AND NOT FillValveClosed THEN
        v_state := 999;
        v_error := 17;
    ELSIF ((v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 80) OR (v_state = 90)) AND (NOT (PressureEqualized AND (PressureKPa >= 95.0) AND (PressureKPa <= 105.0)) OR NOT VacuumStopped) THEN
        v_state := 999;
        v_error := 18;
    ELSIF v_state = 50 AND NOT TankCapacityOK THEN
        v_state := 999;
        v_error := 19;
    ELSIF ((v_state = 55) OR (v_state = 60) OR (v_state = 80) OR (v_state = 90)) AND (NOT ResinEmpty OR ResinFull) THEN
        v_state := 999;
        v_error := 20;
    ELSIF ((v_state = 60) OR (v_state = 80) OR (v_state = 90)) AND NOT (FillValveClosed AND DrainValveClosed AND FlowStopped) THEN
        v_state := 999;
        v_error := 21;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND PartsCleanDry AND BasketLocated AND SealantQualified AND VaporCompatible AND TankCapacityOK AND DoorOpen AND NOT DoorLocked AND ResinEmpty AND NOT ResinFull AND VacuumReady AND VacuumStopped AND PressureEqualized AND (PressureKPa >= 95.0) AND (PressureKPa <= 105.0) AND FillValveClosed AND DrainValveClosed AND FlowStopped THEN
                    v_state := 10;
                    v_dryVacuumDone := FALSE;
                    v_wetted := FALSE;
                    v_equalizedSeen := FALSE;
                    v_soakDone := FALSE;
                    v_recovered := FALSE;
                    v_valvesSafe := FALSE;
                    v_released := FALSE;
                END_IF;
            10:
                IF DoorClosed AND DoorLocked AND NOT DoorOpen THEN
                    v_state := 20;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 110;
                END_IF;
            20:
                IF (PressureKPa >= 5.0) AND (PressureKPa <= 10.0) THEN
                    v_state := 25;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            25:
                IF v_elapsedMs >= 30000 THEN
                    v_state := 30;
                    v_dryVacuumDone := TRUE;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 125;
                END_IF;
            30:
                IF ResinFull AND NOT ResinEmpty THEN
                    v_state := 35;
                    v_wetted := TRUE;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            35:
                IF FillValveClosed AND FlowStopped THEN
                    v_state := 40;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 135;
                END_IF;
            40:
                IF PressureEqualized AND (PressureKPa >= 95.0) AND (PressureKPa <= 105.0) AND VacuumStopped THEN
                    v_state := 45;
                    v_equalizedSeen := TRUE;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            45:
                IF v_elapsedMs >= 30000 THEN
                    v_state := 50;
                    v_soakDone := TRUE;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 145;
                END_IF;
            50:
                IF ResinEmpty AND NOT ResinFull THEN
                    v_state := 55;
                    v_recovered := TRUE;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            55:
                IF FillValveClosed AND DrainValveClosed AND FlowStopped THEN
                    v_state := 60;
                    v_valvesSafe := TRUE;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 155;
                END_IF;
            60:
                IF DoorOpen AND NOT DoorLocked THEN
                    v_state := 80;
                    v_released := TRUE;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            80:
                IF NOT WorkpiecePresent THEN
                    v_state := 90;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 180;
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
LockCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55));
VacuumEnable := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35)) AND DoorClosed AND DoorLocked AND NOT DoorOpen;
FillSealantCmd := (v_state = 30) AND v_dryVacuumDone AND DoorClosed AND DoorLocked AND NOT DoorOpen AND (PressureKPa >= 5.0) AND (PressureKPa <= 10.0) AND DrainValveClosed;
VentEnable := ((v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND DoorClosed AND DoorLocked AND NOT DoorOpen AND FillValveClosed;
RecoverSealantCmd := (v_state = 50) AND v_soakDone AND TankCapacityOK AND DoorClosed AND DoorLocked AND NOT DoorOpen AND PressureEqualized AND (PressureKPa >= 95.0) AND (PressureKPa <= 105.0) AND VacuumStopped AND FillValveClosed;
UnlockCmd := (v_state = 60) AND v_recovered AND v_valvesSafe AND ResinEmpty AND NOT ResinFull AND VacuumStopped AND PressureEqualized AND (PressureKPa >= 95.0) AND (PressureKPa <= 105.0) AND FillValveClosed AND DrainValveClosed AND FlowStopped AND IndependentUnlockPermit;
ContainmentHold := (v_state = 999);
AbortRequest := (v_state = 999);
WashCureHandover := (v_state = 90);
Quarantine := (v_state = 999) AND v_wetted;

END_FUNCTION_BLOCK