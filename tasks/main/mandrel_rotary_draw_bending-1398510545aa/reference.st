FUNCTION_BLOCK User_RiseEdge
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
    AirOK : BOOL;
    TubeLocated : BOOL;
    TubePrepared : BOOL;
    ToolingQualified : BOOL;
    WiperQualified : BOOL;
    LubeQualified : BOOL;
    MandrelIn : BOOL;
    MandrelOut : BOOL;
    MandrelReady : BOOL;
    MandrelAlarm : BOOL;
    ClampClosed : BOOL;
    ClampOpen : BOOL;
    PressureDieClosed : BOOL;
    PressureDieOpen : BOOL;
    ArmHome : BOOL;
    AxisStopped : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    BendReady : BOOL;
    BendBusy : BOOL;
    BendDone : BOOL;
    BendMoving : BOOL;
    BendAlarm : BOOL;
    CurveComplete : BOOL;
    CurveAccepted : BOOL;
    UnloadHome : BOOL;
    UnloadReady : BOOL;
    UnloadAlarm : BOOL;
    UnloadPathQualified : BOOL;
    GripClosed : BOOL;
    GripOpen : BOOL;
    TubeCaptured : BOOL;
    TubeClear : BOOL;
    AtDestination : BOOL;
    DestinationReady : BOOL;
    PartDeposited : BOOL;
    BendRecipe : DINT;
    ArmAngleDeg : REAL;
    PressureLoadKN : REAL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    MandrelInsertCmd : BOOL;
    MandrelExtractCmd : BOOL;
    ClampCloseCmd : BOOL;
    ClampOpenCmd : BOOL;
    PressureCloseCmd : BOOL;
    PressureOpenCmd : BOOL;
    BendExecute : BOOL;
    BendAck : BOOL;
    BendAbort : BOOL;
    AxisAbort : BOOL;
    GripCloseCmd : BOOL;
    GripOpenCmd : BOOL;
    UnloadLiftCmd : BOOL;
    UnloadPlaceCmd : BOOL;
    UnloadHomeCmd : BOOL;
    UnloadAbort : BOOL;
    ArmReturnCmd : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    BendRequest : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    v_resetGuard : BOOL := FALSE;
    v_armAngleValid : BOOL := FALSE;
    v_pressureValid : BOOL := FALSE;
    v_faultTriggered : BOOL := FALSE;
    v_faultCode : DINT := 0;
    v_newState : DINT := 0;
    v_MandrelInserted : BOOL := FALSE;
    v_TubeClamped : BOOL := FALSE;
    v_PressureEstablished : BOOL := FALSE;
    v_BendStarted : BOOL := FALSE;
    v_MotionSeen : BOOL := FALSE;
    v_BendQualified : BOOL := FALSE;
    v_MandrelRemoved : BOOL := FALSE;
    v_PartCaptured : BOOL := FALSE;
    v_ToolsCleared : BOOL := FALSE;
    v_ArmReturned : BOOL := FALSE;
    v_RejectLatched : BOOL := FALSE;
    fb_edge : User_RiseEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

v_armAngleValid := (ArmAngleDeg = ArmAngleDeg) AND (ArmAngleDeg <= 3.4028234663852886e38) AND (ArmAngleDeg >= -3.4028234663852886e38);
v_pressureValid := (PressureLoadKN = PressureLoadKN) AND (PressureLoadKN <= 3.4028234663852886e38) AND (PressureLoadKN >= -3.4028234663852886e38);

v_resetGuard := (SafetyOK AND AirOK AND DriveReady AND NOT DriveAlarm AND MandrelReady AND NOT MandrelAlarm AND NOT BendAlarm AND UnloadReady AND NOT UnloadAlarm AND UnloadPathQualified AND NOT WorkpiecePresent AND ArmHome AND (ArmAngleDeg <= 0.2) AND AxisStopped AND ClampOpen AND NOT ClampClosed AND PressureDieOpen AND NOT PressureDieClosed AND (PressureLoadKN <= 0.2) AND MandrelOut AND NOT MandrelIn AND BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND AxisStopped AND UnloadHome AND GripOpen AND NOT GripClosed AND NOT TubeCaptured) AND v_armAngleValid AND v_pressureValid;

IF v_state = 999 THEN
    IF ResetCmd AND v_resetGuard THEN
        v_MandrelInserted := FALSE;
        v_TubeClamped := FALSE;
        v_PressureEstablished := FALSE;
        v_BendStarted := FALSE;
        v_MotionSeen := FALSE;
        v_BendQualified := FALSE;
        v_MandrelRemoved := FALSE;
        v_PartCaptured := FALSE;
        v_ToolsCleared := FALSE;
        v_ArmReturned := FALSE;
        v_RejectLatched := FALSE;
        v_error := 0;
        v_state := 0;
    END_IF;
ELSE
    v_faultTriggered := FALSE;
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
    ELSIF NOT v_armAngleValid THEN
        v_faultTriggered := TRUE;
        v_faultCode := 900;
    ELSIF NOT v_pressureValid THEN
        v_faultTriggered := TRUE;
        v_faultCode := 901;
    ELSIF (NOT AirOK) OR (NOT MandrelReady) OR MandrelAlarm OR (NOT DriveReady) OR DriveAlarm OR BendAlarm OR (NOT UnloadReady) OR UnloadAlarm THEN
        v_faultTriggered := TRUE;
        v_faultCode := 5;
    ELSIF ((MandrelIn AND MandrelOut) OR (ClampClosed AND ClampOpen) OR (PressureDieClosed AND PressureDieOpen) OR (GripClosed AND GripOpen)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 6;
    ELSIF (((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 86) OR (v_state = 87) OR (v_state = 88)) AND ((NOT TubePrepared) OR (NOT ToolingQualified) OR (NOT WiperQualified) OR (NOT LubeQualified) OR (NOT UnloadPathQualified))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 7;
    ELSIF (((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND (NOT WorkpiecePresent)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 8;
    ELSIF (((v_state = 10) OR (v_state = 20)) AND (NOT TubeLocated)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 9;
    ELSIF (((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42)) AND ((NOT MandrelIn) OR MandrelOut)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 10;
    ELSIF (((v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60)) AND ((NOT ClampClosed) OR ClampOpen)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 11;
    ELSIF (((v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60)) AND ((NOT PressureDieClosed) OR PressureDieOpen OR NOT ((PressureLoadKN >= 3.0) AND (PressureLoadKN <= 5.0)))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 12;
    ELSIF ((((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30)) OR ((v_state = 40) AND (NOT BendBusy))) AND NOT (ArmHome AND (ArmAngleDeg <= 0.2) AND AxisStopped)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 13;
    ELSIF (((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50)) AND ((NOT UnloadHome) OR (NOT GripOpen) OR GripClosed OR TubeCaptured)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 14;
    ELSIF (((v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 86) OR (v_state = 87) OR (v_state = 88)) AND NOT (MandrelOut AND NOT MandrelIn)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 15;
    ELSIF (((v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 86)) AND NOT (GripClosed AND NOT GripOpen AND TubeCaptured)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 16;
    ELSIF (((v_state = 80) OR (v_state = 85) OR (v_state = 86) OR (v_state = 87) OR (v_state = 88)) AND NOT (ClampOpen AND NOT ClampClosed AND PressureDieOpen AND NOT PressureDieClosed AND (PressureLoadKN <= 0.2))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 17;
    ELSIF (((v_state = 85) OR (v_state = 86) OR (v_state = 87) OR (v_state = 88)) AND ((NOT TubeClear) OR WorkpiecePresent)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 18;
    ELSIF (((v_state = 86) OR (v_state = 87) OR (v_state = 88) OR (v_state = 90) OR (v_state = 91)) AND NOT (ArmHome AND (ArmAngleDeg <= 0.2) AND AxisStopped)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 19;
    ELSIF (((v_state = 86) OR (v_state = 87)) AND (NOT DestinationReady)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 20;
    ELSIF (v_state = 87) AND (NOT AtDestination) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 21;
    ELSIF (v_state = 88) AND ((NOT GripOpen) OR GripClosed OR TubeCaptured OR (NOT PartDeposited)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 22;
    ELSIF (BendBusy AND BendDone) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 23;
    ELSIF BendBusy AND ((v_state <> 40) AND (v_state <> 41) AND (v_state <> 42)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 24;
    ELSIF BendDone AND ((v_state <> 41) AND (v_state <> 42)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 25;
    ELSIF (v_state = 41) AND (NOT BendBusy) AND (NOT BendDone) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 26;
    ELSIF (((v_state = 41) OR (v_state = 42)) AND BendDone AND ((BendRecipe <> 15) OR (NOT CurveComplete))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 27;
    ELSIF BendMoving AND ((v_state <> 40) AND (v_state <> 41)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 28;
    ELSIF ((v_state <> 40) AND (v_state <> 41) AND (v_state <> 42) AND (v_state <> 85) AND (v_state <> 999)) AND NOT (BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND AxisStopped) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 29;
    ELSIF (v_state = 85) AND ((NOT BendReady) OR BendBusy OR BendDone OR BendMoving) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 30;
    ELSIF (ArmAngleDeg < 0.0) OR (ArmAngleDeg > 100.0) OR (PressureLoadKN < 0.0) OR (PressureLoadKN > 8.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 31;
    END_IF;

    IF v_faultTriggered THEN
        v_error := v_faultCode;
        v_state := 999;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND TubeLocated AND TubePrepared AND ToolingQualified AND WiperQualified AND LubeQualified AND ArmHome AND (ArmAngleDeg <= 0.2) AND AxisStopped AND ClampOpen AND NOT ClampClosed AND PressureDieOpen AND NOT PressureDieClosed AND (PressureLoadKN <= 0.2) AND MandrelOut AND NOT MandrelIn AND BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND AxisStopped AND UnloadHome AND UnloadReady AND UnloadPathQualified AND GripOpen AND NOT GripClosed AND NOT TubeCaptured AND DestinationReady AND NOT PartDeposited THEN
                    v_MandrelInserted := FALSE;
                    v_TubeClamped := FALSE;
                    v_PressureEstablished := FALSE;
                    v_BendStarted := FALSE;
                    v_MotionSeen := FALSE;
                    v_BendQualified := FALSE;
                    v_MandrelRemoved := FALSE;
                    v_PartCaptured := FALSE;
                    v_ToolsCleared := FALSE;
                    v_ArmReturned := FALSE;
                    v_RejectLatched := FALSE;
                    v_state := 10;
                END_IF;
            10:
                IF MandrelIn AND NOT MandrelOut THEN
                    v_MandrelInserted := TRUE;
                    v_state := 20;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 110;
                    v_state := 999;
                END_IF;
            20:
                IF ClampClosed THEN
                    v_TubeClamped := TRUE;
                    v_state := 30;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 120;
                    v_state := 999;
                END_IF;
            30:
                IF PressureDieClosed AND (PressureLoadKN >= 3.0) AND (PressureLoadKN <= 5.0) THEN
                    v_PressureEstablished := TRUE;
                    v_state := 40;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 130;
                    v_state := 999;
                END_IF;
            40:
                IF BendBusy THEN
                    v_BendStarted := TRUE;
                    v_state := 41;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 140;
                    v_state := 999;
                END_IF;
            41:
                IF BendMoving AND NOT v_MotionSeen THEN
                    v_MotionSeen := TRUE;
                ELSIF BendDone AND NOT BendBusy AND NOT BendMoving AND AxisStopped AND v_MotionSeen AND CurveAccepted AND (ArmAngleDeg >= 91.5) AND (ArmAngleDeg <= 92.5) THEN
                    v_BendQualified := TRUE;
                    v_state := 42;
                ELSIF BendDone AND NOT BendBusy AND NOT BendMoving AND AxisStopped THEN
                    v_RejectLatched := TRUE;
                    v_state := 42;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 141;
                    v_state := 999;
                END_IF;
            42:
                IF BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND AxisStopped THEN
                    v_state := 50;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 142;
                    v_state := 999;
                END_IF;
            50:
                IF MandrelOut AND NOT MandrelIn THEN
                    v_MandrelRemoved := TRUE;
                    v_state := 60;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 150;
                    v_state := 999;
                END_IF;
            60:
                IF GripClosed AND NOT GripOpen AND TubeCaptured THEN
                    v_PartCaptured := TRUE;
                    v_state := 70;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 160;
                    v_state := 999;
                END_IF;
            70:
                IF ClampOpen AND NOT ClampClosed AND PressureDieOpen AND NOT PressureDieClosed AND (PressureLoadKN <= 0.2) THEN
                    v_state := 80;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 170;
                    v_state := 999;
                END_IF;
            80:
                IF TubeClear AND NOT WorkpiecePresent THEN
                    v_ToolsCleared := TRUE;
                    v_state := 85;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 180;
                    v_state := 999;
                END_IF;
            85:
                IF ArmHome AND (ArmAngleDeg <= 0.2) AND AxisStopped THEN
                    v_ArmReturned := TRUE;
                    v_state := 86;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 185;
                    v_state := 999;
                END_IF;
            86:
                IF AtDestination AND DestinationReady THEN
                    v_state := 87;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 186;
                    v_state := 999;
                END_IF;
            87:
                IF GripOpen AND NOT GripClosed AND PartDeposited AND NOT TubeCaptured THEN
                    v_state := 88;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 187;
                    v_state := 999;
                END_IF;
            88:
                IF UnloadHome AND v_RejectLatched THEN
                    v_state := 91;
                ELSIF UnloadHome AND v_BendQualified AND NOT v_RejectLatched THEN
                    v_state := 90;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 188;
                    v_state := 999;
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

MandrelInsertCmd := (v_state = 10) AND ArmHome AND (ArmAngleDeg <= 0.2) AND AxisStopped AND ClampOpen AND NOT ClampClosed AND PressureDieOpen AND NOT PressureDieClosed AND (PressureLoadKN <= 0.2) AND BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND AxisStopped AND WorkpiecePresent AND TubeLocated;
MandrelExtractCmd := (v_state = 50) AND ClampClosed AND NOT ClampOpen AND PressureDieClosed AND NOT PressureDieOpen AND WorkpiecePresent AND BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND AxisStopped AND (PressureLoadKN >= 3.0) AND (PressureLoadKN <= 5.0);
ClampCloseCmd := ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60));
PressureCloseCmd := ((v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60));
ClampOpenCmd := (v_state = 70) AND MandrelOut AND NOT MandrelIn AND BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND AxisStopped AND GripClosed AND NOT GripOpen AND TubeCaptured;
PressureOpenCmd := (v_state = 70) AND MandrelOut AND NOT MandrelIn AND BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND AxisStopped AND GripClosed AND NOT GripOpen AND TubeCaptured;
BendExecute := (v_state = 40) AND ClampClosed AND NOT ClampOpen AND PressureDieClosed AND NOT PressureDieOpen AND WorkpiecePresent AND (PressureLoadKN >= 3.0) AND (PressureLoadKN <= 5.0) AND MandrelIn AND NOT MandrelOut AND UnloadHome AND GripOpen;
BendAck := (v_state = 42) AND AxisStopped AND NOT BendMoving;
BendAbort := (v_state = 999);
AxisAbort := (v_state = 999);
GripCloseCmd := ((v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 86)) AND MandrelOut AND NOT MandrelIn AND BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND AxisStopped;
UnloadLiftCmd := (v_state = 80) AND GripClosed AND NOT GripOpen AND TubeCaptured AND ClampOpen AND NOT ClampClosed AND PressureDieOpen AND NOT PressureDieClosed AND (PressureLoadKN <= 0.2) AND MandrelOut AND NOT MandrelIn AND BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND AxisStopped;
ArmReturnCmd := (v_state = 85) AND v_ToolsCleared AND TubeClear AND NOT WorkpiecePresent AND GripClosed AND NOT GripOpen AND TubeCaptured AND ClampOpen AND NOT ClampClosed AND PressureDieOpen AND NOT PressureDieClosed AND (PressureLoadKN <= 0.2) AND MandrelOut AND NOT MandrelIn AND BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving;
UnloadPlaceCmd := (v_state = 86) AND ArmHome AND (ArmAngleDeg <= 0.2) AND AxisStopped AND GripClosed AND NOT GripOpen AND TubeCaptured AND TubeClear AND DestinationReady;
GripOpenCmd := (v_state = 87) AND AtDestination AND DestinationReady AND ArmHome AND (ArmAngleDeg <= 0.2) AND AxisStopped;
UnloadHomeCmd := (v_state = 88) AND GripOpen AND NOT GripClosed AND PartDeposited AND NOT TubeCaptured AND ArmHome AND (ArmAngleDeg <= 0.2) AND AxisStopped;
UnloadAbort := (v_state = 999);
BendRequest := 15;
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
Quarantine := v_RejectLatched OR ((v_state = 999) AND v_BendStarted);

END_FUNCTION_BLOCK