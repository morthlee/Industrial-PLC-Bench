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
    FixtureLocated : BOOL;
    MediaQualified : BOOL;
    RecipeQualified : BOOL;
    DoorClosed : BOOL;
    DoorOpen : BOOL;
    DoorLocked : BOOL;
    ExtractionReady : BOOL;
    ExtractionFlowOK : BOOL;
    AirValveClosed : BOOL;
    MediaValveClosed : BOOL;
    DriveStopped : BOOL;
    RotationProgramDone : BOOL;
    HoseHealthy : BOOL;
    IndependentUnlockPermit : BOOL;
    RecoveredEmpty : BOOL;
    PressureMPa : REAL;
    MediaKgMin : REAL;
    RotationRPM : REAL;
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
    ExtractCmd : BOOL;
    RotateCmd : BOOL;
    AirCmd : BOOL;
    MediaCmd : BOOL;
    CoverageEnable : BOOL;
    UnlockCmd : BOOL;
    ContainmentHold : BOOL;
    AbortRequest : BOOL;
    ProcessRecordReady : BOOL;
    Quarantine : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_rotationSeen : BOOL := FALSE;
    v_mediaSeen : BOOL := FALSE;
    v_exposureDone : BOOL := FALSE;
    v_mediaStopped : BOOL := FALSE;
    v_purgeDone : BOOL := FALSE;
    v_isolatedSeen : BOOL := FALSE;
    v_released : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_pressureValid : BOOL;
    v_mediaValid : BOOL;
    v_rotationValid : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_pressureValid := (PressureMPa = PressureMPa) AND (PressureMPa <= 3.4028234663852886e38) AND (PressureMPa >= -3.4028234663852886e38);
v_mediaValid := (MediaKgMin = MediaKgMin) AND (MediaKgMin <= 3.4028234663852886e38) AND (MediaKgMin >= -3.4028234663852886e38);
v_rotationValid := (RotationRPM = RotationRPM) AND (RotationRPM <= 3.4028234663852886e38) AND (RotationRPM >= -3.4028234663852886e38);

v_resetGuard := SafetyOK AND RecoveredEmpty AND NOT WorkpiecePresent AND DoorOpen AND NOT DoorLocked AND HoseHealthy AND MediaValveClosed AND (MediaKgMin <= 0.01) AND AirValveClosed AND (PressureMPa <= 0.05) AND DriveStopped AND (RotationRPM <= 0.1) AND v_pressureValid AND v_mediaValid AND v_rotationValid;

IF v_state = 999 THEN
    IF ResetCmd AND v_resetGuard THEN
        v_state := 0;
        v_error := 0;
        v_rotationSeen := FALSE;
        v_mediaSeen := FALSE;
        v_exposureDone := FALSE;
        v_mediaStopped := FALSE;
        v_purgeDone := FALSE;
        v_isolatedSeen := FALSE;
        v_released := FALSE;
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
    ELSIF NOT v_pressureValid THEN
        v_state := 999;
        v_error := 900;
    ELSIF NOT v_mediaValid THEN
        v_state := 999;
        v_error := 901;
    ELSIF NOT v_rotationValid THEN
        v_state := 999;
        v_error := 902;
    ELSIF (PressureMPa < 0.0) OR (PressureMPa > 0.8) THEN
        v_state := 999;
        v_error := 5;
    ELSIF (MediaKgMin < 0.0) OR (MediaKgMin > 5.0) THEN
        v_state := 999;
        v_error := 6;
    ELSIF (RotationRPM < 0.0) OR (RotationRPM > 20.0) THEN
        v_state := 999;
        v_error := 7;
    ELSIF DoorOpen AND DoorClosed THEN
        v_state := 999;
        v_error := 8;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND (NOT WorkpiecePresent OR NOT FixtureLocated) THEN
        v_state := 999;
        v_error := 9;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT (DoorClosed AND DoorLocked AND NOT DoorOpen) THEN
        v_state := 999;
        v_error := 10;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55)) AND (NOT MediaQualified OR NOT RecipeQualified OR NOT HoseHealthy OR NOT ExtractionReady) THEN
        v_state := 999;
        v_error := 11;
    ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55)) AND (NOT ExtractionFlowOK OR NOT (RotationRPM >= 5.0 AND RotationRPM <= 15.0 AND NOT DriveStopped)) THEN
        v_state := 999;
        v_error := 12;
    ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55)) AND NOT (PressureMPa >= 0.4 AND PressureMPa <= 0.6) THEN
        v_state := 999;
        v_error := 13;
    ELSIF (v_state = 40) AND NOT (MediaKgMin >= 1.0 AND MediaKgMin <= 3.0) THEN
        v_state := 999;
        v_error := 14;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25)) AND NOT (MediaValveClosed AND MediaKgMin <= 0.01) THEN
        v_state := 999;
        v_error := 15;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30)) AND RotationProgramDone THEN
        v_state := 999;
        v_error := 16;
    ELSIF ((v_state = 55) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 90)) AND NOT (MediaValveClosed AND MediaKgMin <= 0.01) THEN
        v_state := 999;
        v_error := 17;
    ELSIF ((v_state = 70) OR (v_state = 80) OR (v_state = 90)) AND NOT (MediaValveClosed AND MediaKgMin <= 0.01 AND AirValveClosed AND PressureMPa <= 0.05 AND DriveStopped AND RotationRPM <= 0.1) THEN
        v_state := 999;
        v_error := 18;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND FixtureLocated AND MediaQualified AND RecipeQualified AND HoseHealthy AND ExtractionReady AND DoorOpen AND NOT DoorLocked AND NOT RotationProgramDone AND MediaValveClosed AND (MediaKgMin <= 0.01) AND AirValveClosed AND (PressureMPa <= 0.05) AND DriveStopped AND (RotationRPM <= 0.1) THEN
                    v_state := 10;
                    v_rotationSeen := FALSE;
                    v_mediaSeen := FALSE;
                    v_exposureDone := FALSE;
                    v_mediaStopped := FALSE;
                    v_purgeDone := FALSE;
                    v_isolatedSeen := FALSE;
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
                IF ExtractionFlowOK AND (RotationRPM >= 5.0) AND (RotationRPM <= 15.0) AND NOT DriveStopped THEN
                    v_state := 25;
                    v_rotationSeen := TRUE;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            25:
                IF (PressureMPa >= 0.4) AND (PressureMPa <= 0.6) THEN
                    v_state := 30;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 125;
                END_IF;
            30:
                IF (MediaKgMin >= 1.0) AND (MediaKgMin <= 3.0) THEN
                    v_state := 40;
                    v_mediaSeen := TRUE;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            40:
                IF (v_elapsedMs >= 30000) AND RotationProgramDone THEN
                    v_state := 50;
                    v_exposureDone := TRUE;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            50:
                IF MediaValveClosed AND (MediaKgMin <= 0.01) THEN
                    v_state := 55;
                    v_mediaStopped := TRUE;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            55:
                IF v_elapsedMs >= 5000 THEN
                    v_state := 60;
                    v_purgeDone := TRUE;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 155;
                END_IF;
            60:
                IF MediaValveClosed AND (MediaKgMin <= 0.01) AND AirValveClosed AND (PressureMPa <= 0.05) AND DriveStopped AND (RotationRPM <= 0.1) THEN
                    v_state := 70;
                    v_isolatedSeen := TRUE;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            70:
                IF DoorOpen AND NOT DoorLocked THEN
                    v_state := 80;
                    v_released := TRUE;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 170;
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
LockCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60));
ExtractCmd := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 999));
RotateCmd := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55)) AND DoorClosed AND DoorLocked AND NOT DoorOpen;
AirCmd := ((v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55)) AND ExtractionFlowOK AND DoorClosed AND DoorLocked AND NOT DoorOpen AND (RotationRPM >= 5.0) AND (RotationRPM <= 15.0) AND NOT DriveStopped;
MediaCmd := ((v_state = 30) OR (v_state = 40)) AND v_rotationSeen AND MediaQualified AND RecipeQualified AND HoseHealthy AND ExtractionFlowOK AND DoorClosed AND DoorLocked AND NOT DoorOpen AND (PressureMPa >= 0.4) AND (PressureMPa <= 0.6) AND (RotationRPM >= 5.0) AND (RotationRPM <= 15.0) AND NOT DriveStopped;
CoverageEnable := (v_state = 40) AND v_mediaSeen AND DoorClosed AND DoorLocked AND NOT DoorOpen AND (PressureMPa >= 0.4) AND (PressureMPa <= 0.6) AND (RotationRPM >= 5.0) AND (RotationRPM <= 15.0) AND NOT DriveStopped AND (MediaKgMin >= 1.0) AND (MediaKgMin <= 3.0);
UnlockCmd := (v_state = 70) AND v_exposureDone AND v_mediaStopped AND v_purgeDone AND v_isolatedSeen AND IndependentUnlockPermit AND MediaValveClosed AND (MediaKgMin <= 0.01) AND AirValveClosed AND (PressureMPa <= 0.05) AND DriveStopped AND (RotationRPM <= 0.1);
ContainmentHold := (v_state = 999);
AbortRequest := (v_state = 999);
ProcessRecordReady := (v_state = 90);
Quarantine := (v_state = 999) AND v_mediaSeen;

END_FUNCTION_BLOCK