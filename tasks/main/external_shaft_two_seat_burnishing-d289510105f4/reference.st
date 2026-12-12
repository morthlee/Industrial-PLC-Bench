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
    CrossReliefCmd : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_error : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_startEdge : BOOL;
    v_forceEstablished : BOOL := FALSE;
    v_traverseComplete : BOOL := FALSE;
    v_forceRemoved : BOOL := FALSE;
    v_returnComplete : BOOL := FALSE;
    v_reliefCrossed : BOOL := FALSE;
    v_secondForceEstablished : BOOL := FALSE;
    v_secondTraverseComplete : BOOL := FALSE;
    v_secondForceRemoved : BOOL := FALSE;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_faultTriggered : BOOL;
    v_faultCode : DINT;
    v_transitionTarget : DINT;
    v_hasTransition : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_faultTriggered := FALSE;
v_faultCode := 0;
v_hasTransition := FALSE;
v_transitionTarget := 0;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND DriveReady AND NOT DriveFault AND LubeReady AND ToolQualified AND SurfacePrepared AND RollerClear AND ForceValid AND (RollingForceN <= 50.0) AND AxialHome AND AxisStopped AND (AxialPositionMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT LubeFlow)
    AND (NOT (RollingForceN <> RollingForceN) AND (RollingForceN <= 3.4028234663852886E38) AND (RollingForceN >= -3.4028234663852886E38))
    AND (NOT (AxialPositionMm <> AxialPositionMm) AND (AxialPositionMm <= 3.4028234663852886E38) AND (AxialPositionMm >= -3.4028234663852886E38))
    AND (NOT (SpindleRpm <> SpindleRpm) AND (SpindleRpm <= 3.4028234663852886E38) AND (SpindleRpm >= -3.4028234663852886E38));

    IF ResetCmd AND v_resetGuard THEN
        v_forceEstablished := FALSE;
        v_traverseComplete := FALSE;
        v_forceRemoved := FALSE;
        v_returnComplete := FALSE;
        v_reliefCrossed := FALSE;
        v_secondForceEstablished := FALSE;
        v_secondTraverseComplete := FALSE;
        v_secondForceRemoved := FALSE;
        v_state := 0;
        v_error := 0;
        v_hasTransition := TRUE;
        v_transitionTarget := 0;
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
    ELSIF (RollingForceN <> RollingForceN) OR (RollingForceN > 3.4028234663852886E38) OR (RollingForceN < -3.4028234663852886E38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 900;
    ELSIF (AxialPositionMm <> AxialPositionMm) OR (AxialPositionMm > 3.4028234663852886E38) OR (AxialPositionMm < -3.4028234663852886E38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 901;
    ELSIF (SpindleRpm <> SpindleRpm) OR (SpindleRpm > 3.4028234663852886E38) OR (SpindleRpm < -3.4028234663852886E38) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 902;
    ELSIF NOT AirOK THEN
        v_faultTriggered := TRUE;
        v_faultCode := 5;
    ELSIF ClampClosed AND ClampOpen THEN
        v_faultTriggered := TRUE;
        v_faultCode := 6;
    ELSIF (NOT DriveReady) OR DriveFault OR (NOT LubeReady) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 7;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND (NOT WorkpiecePresent) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 8;
    ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND (NOT ClampClosed) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 9;
    ELSIF NOT ForceValid THEN
        v_faultTriggered := TRUE;
        v_faultCode := 10;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30)) AND ((NOT ToolQualified) OR (NOT SurfacePrepared)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 11;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50)) AND (NOT LubeFlow) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 12;
    ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40)) AND (NOT (NOT SpindleStopped AND (SpindleRpm >= 450.0) AND (SpindleRpm <= 550.0))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 13;
    ELSIF (v_state = 30) AND (NOT (NOT RollerClear AND ForceValid AND (RollingForceN >= 900.0) AND (RollingForceN <= 1100.0))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 14;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 80) OR (v_state = 90)) AND (NOT (RollerClear AND ForceValid AND (RollingForceN <= 50.0))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 15;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 50) OR (v_state = 60) OR (v_state = 80) OR (v_state = 90)) AND (NOT (AxialHome AND AxisStopped AND (AxialPositionMm <= 0.05))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 16;
    ELSIF (v_state = 35) AND ((AxialPositionMm < 20.0) OR (NOT AxisStopped)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 17;
    ELSIF AxialHome AND (AxialPositionMm > 0.05) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 18;
    ELSIF SpindleStopped AND (SpindleRpm > 1.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 19;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 60) OR (v_state = 80) OR (v_state = 90)) AND (NOT SpindleStopped) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 20;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 80) OR (v_state = 90)) AND LubeFlow THEN
        v_faultTriggered := TRUE;
        v_faultCode := 21;
    ELSIF (RollingForceN < 0.0) OR (RollingForceN > 1200.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 22;
    ELSIF (AxialPositionMm < 0.0) OR (AxialPositionMm > 50.5) OR (SpindleRpm < 0.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 23;
    ELSIF ((v_state = 100) OR (v_state = 110) OR (v_state = 120) OR (v_state = 130)) AND (NOT (ClampClosed AND WorkpiecePresent AND LubeFlow AND NOT SpindleStopped AND (SpindleRpm >= 450.0) AND (SpindleRpm <= 550.0) AND ToolQualified AND SurfacePrepared)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 600;
    ELSIF (v_state = 100) AND (NOT (RollerClear AND ForceValid AND (RollingForceN <= 50.0))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 601;
    ELSIF (v_state = 120) AND (NOT (NOT RollerClear AND ForceValid AND (RollingForceN >= 900.0) AND (RollingForceN <= 1100.0))) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 602;
    ELSIF ((v_state = 30) OR (v_state = 35)) AND (AxialPositionMm > 20.5) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 603;
    ELSIF (v_state = 100) AND ((AxialPositionMm < 20.0) OR (AxialPositionMm > 30.5)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 604;
    ELSIF (v_state = 110) AND ((AxialPositionMm < 30.0) OR (AxialPositionMm > 30.5) OR (NOT AxisStopped)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 605;
    ELSIF (v_state = 120) AND (AxialPositionMm < 30.0) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 606;
    ELSIF (v_state = 130) AND ((AxialPositionMm < 50.0) OR (NOT AxisStopped)) THEN
        v_faultTriggered := TRUE;
        v_faultCode := 607;
    END_IF;

    IF v_faultTriggered THEN
        v_state := 999;
        v_error := v_faultCode;
        v_hasTransition := TRUE;
        v_transitionTarget := 999;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolQualified AND SurfacePrepared AND RollerClear AND ForceValid AND (RollingForceN <= 50.0) AND AxialHome AND AxisStopped AND (AxialPositionMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT LubeFlow THEN
                    v_state := 10;
                    v_forceEstablished := FALSE;
                    v_traverseComplete := FALSE;
                    v_forceRemoved := FALSE;
                    v_returnComplete := FALSE;
                    v_reliefCrossed := FALSE;
                    v_secondForceEstablished := FALSE;
                    v_secondTraverseComplete := FALSE;
                    v_secondForceRemoved := FALSE;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 10;
                END_IF;
            10:
                IF ClampClosed THEN
                    v_state := 15;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 15;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 110;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                END_IF;
            15:
                IF LubeFlow THEN
                    v_state := 20;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 20;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 115;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                END_IF;
            20:
                IF NOT SpindleStopped AND (SpindleRpm >= 450.0) AND (SpindleRpm <= 550.0) THEN
                    v_state := 25;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 25;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 120;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                END_IF;
            25:
                IF NOT RollerClear AND ForceValid AND (RollingForceN >= 900.0) AND (RollingForceN <= 1100.0) THEN
                    v_state := 30;
                    v_forceEstablished := TRUE;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 30;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 125;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                END_IF;
            30:
                IF (AxialPositionMm >= 20.0) AND AxisStopped THEN
                    v_state := 35;
                    v_traverseComplete := TRUE;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 35;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 130;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                END_IF;
            35:
                IF RollerClear AND ForceValid AND (RollingForceN <= 50.0) THEN
                    v_state := 100;
                    v_forceRemoved := TRUE;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 100;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 135;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                END_IF;
            40:
                IF AxialHome AND AxisStopped AND (AxialPositionMm <= 0.05) THEN
                    v_state := 50;
                    v_returnComplete := TRUE;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 50;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 140;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                END_IF;
            50:
                IF SpindleStopped AND (SpindleRpm <= 1.0) THEN
                    v_state := 60;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 60;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 150;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                END_IF;
            60:
                IF NOT LubeFlow THEN
                    v_state := 80;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 80;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 160;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                END_IF;
            80:
                IF ClampOpen AND RollerClear AND ForceValid AND (RollingForceN <= 50.0) AND AxialHome AND AxisStopped AND (AxialPositionMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT LubeFlow THEN
                    v_state := 90;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 90;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 180;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_state := 0;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 0;
                END_IF;
            100:
                IF (AxialPositionMm >= 30.0) AND AxisStopped THEN
                    v_state := 110;
                    v_reliefCrossed := TRUE;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 110;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 200;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                END_IF;
            110:
                IF NOT RollerClear AND ForceValid AND (RollingForceN >= 900.0) AND (RollingForceN <= 1100.0) THEN
                    v_state := 120;
                    v_secondForceEstablished := TRUE;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 120;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 210;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                END_IF;
            120:
                IF (AxialPositionMm >= 50.0) AND AxisStopped THEN
                    v_state := 130;
                    v_secondTraverseComplete := TRUE;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 130;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 220;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                END_IF;
            130:
                IF RollerClear AND ForceValid AND (RollingForceN <= 50.0) THEN
                    v_state := 40;
                    v_secondForceRemoved := TRUE;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 40;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 230;
                    v_hasTransition := TRUE;
                    v_transitionTarget := 999;
                END_IF;
        END_CASE;
    END_IF;
END_IF;

IF v_hasTransition THEN
    v_elapsedMs := 0;
    IF v_transitionTarget = 90 THEN
        v_goodCount := v_goodCount + 1;
    END_IF;
    IF v_transitionTarget = 91 THEN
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

ClampCloseCmd := ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) OR ((v_state = 100) OR (v_state = 110) OR (v_state = 120) OR (v_state = 130));
ClampOpenCmd := (v_state = 80) AND RollerClear AND ForceValid AND (RollingForceN <= 50.0) AND AxialHome AND AxisStopped AND (AxialPositionMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT LubeFlow;
LubeCmd := ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50)) OR ((v_state = 100) OR (v_state = 110) OR (v_state = 120) OR (v_state = 130));
SpindleRun := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40)) OR ((v_state = 100) OR (v_state = 110) OR (v_state = 120) OR (v_state = 130));
RollerLoad := (((v_state = 25) OR (v_state = 30)) AND ClampClosed AND WorkpiecePresent AND LubeFlow AND NOT SpindleStopped AND (SpindleRpm >= 450.0) AND (SpindleRpm <= 550.0)) OR (((v_state = 110) OR (v_state = 120)) AND ClampClosed AND WorkpiecePresent AND LubeFlow AND NOT SpindleStopped AND (SpindleRpm >= 450.0) AND (SpindleRpm <= 550.0));
RollerRetract := ((v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 80) OR (v_state = 90)) OR ((v_state = 100) OR (v_state = 130));
AxialFeed := ((v_state = 30) AND ClampClosed AND WorkpiecePresent AND LubeFlow AND NOT SpindleStopped AND (SpindleRpm >= 450.0) AND (SpindleRpm <= 550.0) AND NOT RollerClear AND ForceValid AND (RollingForceN >= 900.0) AND (RollingForceN <= 1100.0)) OR ((v_state = 120) AND ClampClosed AND WorkpiecePresent AND LubeFlow AND NOT SpindleStopped AND (SpindleRpm >= 450.0) AND (SpindleRpm <= 550.0) AND NOT RollerClear AND ForceValid AND (RollingForceN >= 900.0) AND (RollingForceN <= 1100.0));
AxialReturn := (v_state = 40) AND ClampClosed AND WorkpiecePresent AND LubeFlow AND NOT SpindleStopped AND (SpindleRpm >= 450.0) AND (SpindleRpm <= 550.0) AND RollerClear AND ForceValid AND (RollingForceN <= 50.0) AND v_secondTraverseComplete AND v_secondForceRemoved;
MotionAbort := (v_state = 999);
QualityOK := (v_state = 90);
ForceSetpointN := 1000.0;
SpeedSetpointRpm := 500.0;
IF v_state = 120 THEN
    EndPositionMm := 50.0;
ELSE
    EndPositionMm := 20.0;
END_IF;
CrossReliefCmd := (v_state = 100) AND v_forceRemoved AND ClampClosed AND WorkpiecePresent AND LubeFlow AND NOT SpindleStopped AND (SpindleRpm >= 450.0) AND (SpindleRpm <= 550.0) AND RollerClear AND ForceValid AND (RollingForceN <= 50.0);

END_FUNCTION_BLOCK