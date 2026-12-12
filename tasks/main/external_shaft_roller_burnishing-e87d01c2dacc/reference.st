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
    AirOK : BOOL;
    ClampClosed : BOOL;
    ClampOpen : BOOL;
    RollerClear : BOOL;
    AxialHome : BOOL;
    AxisStopped : BOOL;
    SpindleStopped : BOOL;
    DriveReady : BOOL;
    DriveFault : BOOL;
    ToolQualified : BOOL;
    SurfacePrepared : BOOL;
    ForceValid : BOOL;
    LubeReady : BOOL;
    LubeFlow : BOOL;
    RollingForceN : REAL;
    AxialPositionMm : REAL;
    SpindleRpm : REAL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    ClampCloseCmd : BOOL;
    ClampOpenCmd : BOOL;
    LubeCmd : BOOL;
    SpindleRun : BOOL;
    RollerLoad : BOOL;
    RollerRetract : BOOL;
    AxialFeed : BOOL;
    AxialReturn : BOOL;
    MotionAbort : BOOL;
    QualityOK : BOOL;
    ForceSetpointN : REAL;
    SpeedSetpointRpm : REAL;
    EndPositionMm : REAL;
END_VAR
VAR
    v_state : DINT := 0;
    v_error : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_forceEstablished : BOOL := FALSE;
    v_traverseComplete : BOOL := FALSE;
    v_forceRemoved : BOOL := FALSE;
    v_returnComplete : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_faultCode : DINT;
    v_faultTriggered : BOOL;
    v_realMax : REAL;
    v_realMin : REAL;
    fb_edge : User_RisingEdge;
END_VAR

v_realMax := 3.4028234663852886e38;
v_realMin := -3.4028234663852886e38;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND DriveReady AND NOT DriveFault AND LubeReady AND ToolQualified AND SurfacePrepared AND RollerClear AND ForceValid AND RollingForceN <= 50.0 AND AxialHome AND AxisStopped AND AxialPositionMm <= 0.05 AND SpindleStopped AND SpindleRpm <= 1.0 AND NOT LubeFlow) AND (RollingForceN = RollingForceN AND RollingForceN <= v_realMax AND RollingForceN >= v_realMin) AND (AxialPositionMm = AxialPositionMm AND AxialPositionMm <= v_realMax AND AxialPositionMm >= v_realMin) AND (SpindleRpm = SpindleRpm AND SpindleRpm <= v_realMax AND SpindleRpm >= v_realMin);
    IF ResetCmd AND v_resetGuard THEN
        v_forceEstablished := FALSE;
        v_traverseComplete := FALSE;
        v_forceRemoved := FALSE;
        v_returnComplete := FALSE;
        v_state := 0;
        v_error := 0;
    END_IF;
ELSE
    v_faultCode := 0;
    v_faultTriggered := FALSE;
    IF NOT SafetyOK THEN
        v_faultCode := 1;
        v_faultTriggered := TRUE;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90)) THEN
        v_faultCode := 2;
        v_faultTriggered := TRUE;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90)) THEN
        v_faultCode := 3;
        v_faultTriggered := TRUE;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_faultCode := 4;
        v_faultTriggered := TRUE;
    ELSIF NOT (RollingForceN = RollingForceN AND RollingForceN <= v_realMax AND RollingForceN >= v_realMin) THEN
        v_faultCode := 900;
        v_faultTriggered := TRUE;
    ELSIF NOT (AxialPositionMm = AxialPositionMm AND AxialPositionMm <= v_realMax AND AxialPositionMm >= v_realMin) THEN
        v_faultCode := 901;
        v_faultTriggered := TRUE;
    ELSIF NOT (SpindleRpm = SpindleRpm AND SpindleRpm <= v_realMax AND SpindleRpm >= v_realMin) THEN
        v_faultCode := 902;
        v_faultTriggered := TRUE;
    ELSIF NOT AirOK THEN
        v_faultCode := 5;
        v_faultTriggered := TRUE;
    ELSIF ClampClosed AND ClampOpen THEN
        v_faultCode := 6;
        v_faultTriggered := TRUE;
    ELSIF (NOT DriveReady) OR DriveFault OR (NOT LubeReady) THEN
        v_faultCode := 7;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND (NOT WorkpiecePresent) THEN
        v_faultCode := 8;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND (NOT ClampClosed) THEN
        v_faultCode := 9;
        v_faultTriggered := TRUE;
    ELSIF NOT ForceValid THEN
        v_faultCode := 10;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30)) AND ((NOT ToolQualified) OR (NOT SurfacePrepared)) THEN
        v_faultCode := 11;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50)) AND (NOT LubeFlow) THEN
        v_faultCode := 12;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40)) AND (NOT (NOT SpindleStopped AND SpindleRpm >= 450.0 AND SpindleRpm <= 550.0)) THEN
        v_faultCode := 13;
        v_faultTriggered := TRUE;
    ELSIF v_state = 30 AND (NOT (NOT RollerClear AND ForceValid AND RollingForceN >= 900.0 AND RollingForceN <= 1100.0)) THEN
        v_faultCode := 14;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 80) OR (v_state = 90)) AND (NOT (RollerClear AND ForceValid AND RollingForceN <= 50.0)) THEN
        v_faultCode := 15;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 50) OR (v_state = 60) OR (v_state = 80) OR (v_state = 90)) AND (NOT (AxialHome AND AxisStopped AND AxialPositionMm <= 0.05)) THEN
        v_faultCode := 16;
        v_faultTriggered := TRUE;
    ELSIF v_state = 35 AND ((AxialPositionMm < 20.0) OR (NOT AxisStopped)) THEN
        v_faultCode := 17;
        v_faultTriggered := TRUE;
    ELSIF AxialHome AND (AxialPositionMm > 0.05) THEN
        v_faultCode := 18;
        v_faultTriggered := TRUE;
    ELSIF SpindleStopped AND (SpindleRpm > 1.0) THEN
        v_faultCode := 19;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 60) OR (v_state = 80) OR (v_state = 90)) AND (NOT SpindleStopped) THEN
        v_faultCode := 20;
        v_faultTriggered := TRUE;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 80) OR (v_state = 90)) AND LubeFlow THEN
        v_faultCode := 21;
        v_faultTriggered := TRUE;
    ELSIF (RollingForceN < 0.0) OR (RollingForceN > 1200.0) THEN
        v_faultCode := 22;
        v_faultTriggered := TRUE;
    ELSIF (AxialPositionMm < 0.0) OR (AxialPositionMm > 20.5) OR (SpindleRpm < 0.0) THEN
        v_faultCode := 23;
        v_faultTriggered := TRUE;
    END_IF;

    IF v_faultTriggered THEN
        v_state := 999;
        v_error := v_faultCode;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolQualified AND SurfacePrepared AND RollerClear AND ForceValid AND RollingForceN <= 50.0 AND AxialHome AND AxisStopped AND AxialPositionMm <= 0.05 AND SpindleStopped AND SpindleRpm <= 1.0 AND NOT LubeFlow THEN
                    v_state := 10;
                    v_forceEstablished := FALSE;
                    v_traverseComplete := FALSE;
                    v_forceRemoved := FALSE;
                    v_returnComplete := FALSE;
                END_IF;
            10:
                IF ClampClosed THEN
                    v_state := 15;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 110;
                END_IF;
            15:
                IF LubeFlow THEN
                    v_state := 20;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 115;
                END_IF;
            20:
                IF NOT SpindleStopped AND SpindleRpm >= 450.0 AND SpindleRpm <= 550.0 THEN
                    v_state := 25;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            25:
                IF NOT RollerClear AND ForceValid AND RollingForceN >= 900.0 AND RollingForceN <= 1100.0 THEN
                    v_state := 30;
                    v_forceEstablished := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 125;
                END_IF;
            30:
                IF AxialPositionMm >= 20.0 AND AxisStopped THEN
                    v_state := 35;
                    v_traverseComplete := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            35:
                IF RollerClear AND ForceValid AND RollingForceN <= 50.0 THEN
                    v_state := 40;
                    v_forceRemoved := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 135;
                END_IF;
            40:
                IF AxialHome AND AxisStopped AND AxialPositionMm <= 0.05 THEN
                    v_state := 50;
                    v_returnComplete := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            50:
                IF SpindleStopped AND SpindleRpm <= 1.0 THEN
                    v_state := 60;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            60:
                IF NOT LubeFlow THEN
                    v_state := 80;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            80:
                IF ClampOpen AND RollerClear AND ForceValid AND RollingForceN <= 50.0 AND AxialHome AND AxisStopped AND AxialPositionMm <= 0.05 AND SpindleStopped AND SpindleRpm <= 1.0 AND NOT LubeFlow THEN
                    v_state := 90;
                ELSIF v_elapsedMs >= 4000 THEN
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
ClampCloseCmd := ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60));
ClampOpenCmd := (v_state = 80) AND RollerClear AND ForceValid AND RollingForceN <= 50.0 AND AxialHome AND AxisStopped AND AxialPositionMm <= 0.05 AND SpindleStopped AND SpindleRpm <= 1.0 AND NOT LubeFlow;
LubeCmd := ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50));
SpindleRun := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40));
RollerLoad := ((v_state = 25) OR (v_state = 30)) AND ClampClosed AND WorkpiecePresent AND LubeFlow AND NOT SpindleStopped AND SpindleRpm >= 450.0 AND SpindleRpm <= 550.0;
RollerRetract := ((v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 80) OR (v_state = 90));
AxialFeed := (v_state = 30) AND ClampClosed AND WorkpiecePresent AND LubeFlow AND NOT SpindleStopped AND SpindleRpm >= 450.0 AND SpindleRpm <= 550.0 AND NOT RollerClear AND ForceValid AND RollingForceN >= 900.0 AND RollingForceN <= 1100.0;
AxialReturn := (v_state = 40) AND ClampClosed AND WorkpiecePresent AND LubeFlow AND NOT SpindleStopped AND SpindleRpm >= 450.0 AND SpindleRpm <= 550.0 AND RollerClear AND ForceValid AND RollingForceN <= 50.0;
MotionAbort := (v_state = 999);
QualityOK := (v_state = 90);
ForceSetpointN := 1000.0;
SpeedSetpointRpm := 500.0;
EndPositionMm := 20.0;

END_FUNCTION_BLOCK