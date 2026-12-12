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
    GaugeReady : BOOL;
    GaugeBusy : BOOL;
    GaugeDone : BOOL;
    GaugeAlarm : BOOL;
    GaugeClear : BOOL;
    GaugeReferenceValid : BOOL;
    MeasurementSurfaceReady : BOOL;
    GaugeRecipe : DINT;
    DiameterMm : REAL;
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
    GaugeExecute : BOOL;
    GaugeAck : BOOL;
    GaugeAbort : BOOL;
    GaugeRequest : DINT;
    QualityNOK : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_oldState : DINT;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_startEdge : BOOL;
    v_forceEstablished : BOOL := FALSE;
    v_traverseComplete : BOOL := FALSE;
    v_forceRemoved : BOOL := FALSE;
    v_returnComplete : BOOL := FALSE;
    v_dimensionQualified : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_elapsedMs := v_elapsedMs + CycleMs;

IF v_state = 999 THEN
    IF ResetCmd THEN
        IF (SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND DriveReady AND NOT DriveFault AND LubeReady AND ToolQualified AND SurfacePrepared AND RollerClear AND ForceValid AND (RollingForceN <= 50.0) AND AxialHome AND AxisStopped AND (AxialPositionMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT LubeFlow AND GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone AND GaugeReferenceValid AND MeasurementSurfaceReady AND NOT GaugeAlarm) AND (RollingForceN = RollingForceN AND (RollingForceN <= 3.4028234663852886e38) AND (RollingForceN >= -3.4028234663852886e38)) AND (AxialPositionMm = AxialPositionMm AND (AxialPositionMm <= 3.4028234663852886e38) AND (AxialPositionMm >= -3.4028234663852886e38)) AND (SpindleRpm = SpindleRpm AND (SpindleRpm <= 3.4028234663852886e38) AND (SpindleRpm >= -3.4028234663852886e38)) AND (DiameterMm = DiameterMm AND (DiameterMm <= 3.4028234663852886e38) AND (DiameterMm >= -3.4028234663852886e38)) THEN
            v_forceEstablished := FALSE;
            v_traverseComplete := FALSE;
            v_forceRemoved := FALSE;
            v_returnComplete := FALSE;
            v_dimensionQualified := FALSE;
            v_rejectLatched := FALSE;
            v_state := 0;
            v_error := 0;
        END_IF;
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
    ELSIF NOT (RollingForceN = RollingForceN AND (RollingForceN <= 3.4028234663852886e38) AND (RollingForceN >= -3.4028234663852886e38)) THEN
        v_state := 999;
        v_error := 900;
    ELSIF NOT (AxialPositionMm = AxialPositionMm AND (AxialPositionMm <= 3.4028234663852886e38) AND (AxialPositionMm >= -3.4028234663852886e38)) THEN
        v_state := 999;
        v_error := 901;
    ELSIF NOT (SpindleRpm = SpindleRpm AND (SpindleRpm <= 3.4028234663852886e38) AND (SpindleRpm >= -3.4028234663852886e38)) THEN
        v_state := 999;
        v_error := 902;
    ELSIF NOT (DiameterMm = DiameterMm AND (DiameterMm <= 3.4028234663852886e38) AND (DiameterMm >= -3.4028234663852886e38)) THEN
        v_state := 999;
        v_error := 903;
    ELSIF NOT AirOK THEN
        v_state := 999;
        v_error := 5;
    ELSIF ClampClosed AND ClampOpen THEN
        v_state := 999;
        v_error := 6;
    ELSIF (NOT DriveReady) OR DriveFault OR (NOT LubeReady) THEN
        v_state := 999;
        v_error := 7;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND (NOT WorkpiecePresent) THEN
        v_state := 999;
        v_error := 8;
    ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND (NOT ClampClosed) THEN
        v_state := 999;
        v_error := 9;
    ELSIF NOT ForceValid THEN
        v_state := 999;
        v_error := 10;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30)) AND ((NOT ToolQualified) OR (NOT SurfacePrepared)) THEN
        v_state := 999;
        v_error := 11;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50)) AND (NOT LubeFlow) THEN
        v_state := 999;
        v_error := 12;
    ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40)) AND (NOT (NOT SpindleStopped AND (SpindleRpm >= 450.0) AND (SpindleRpm <= 550.0))) THEN
        v_state := 999;
        v_error := 13;
    ELSIF (v_state = 30) AND (NOT (NOT RollerClear AND ForceValid AND (RollingForceN >= 900.0) AND (RollingForceN <= 1100.0))) THEN
        v_state := 999;
        v_error := 14;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT (RollerClear AND ForceValid AND (RollingForceN <= 50.0))) THEN
        v_state := 999;
        v_error := 15;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 50) OR (v_state = 60) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT (AxialHome AND AxisStopped AND (AxialPositionMm <= 0.05))) THEN
        v_state := 999;
        v_error := 16;
    ELSIF (v_state = 35) AND ((AxialPositionMm < 20.0) OR (NOT AxisStopped)) THEN
        v_state := 999;
        v_error := 17;
    ELSIF AxialHome AND (AxialPositionMm > 0.05) THEN
        v_state := 999;
        v_error := 18;
    ELSIF SpindleStopped AND (SpindleRpm > 1.0) THEN
        v_state := 999;
        v_error := 19;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 60) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT SpindleStopped) THEN
        v_state := 999;
        v_error := 20;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND LubeFlow THEN
        v_state := 999;
        v_error := 21;
    ELSIF (RollingForceN < 0.0) OR (RollingForceN > 1200.0) THEN
        v_state := 999;
        v_error := 22;
    ELSIF (AxialPositionMm < 0.0) OR (AxialPositionMm > 20.5) OR (SpindleRpm < 0.0) THEN
        v_state := 999;
        v_error := 23;
    ELSIF GaugeAlarm OR (NOT GaugeReferenceValid) THEN
        v_state := 999;
        v_error := 600;
    ELSIF GaugeBusy AND GaugeDone THEN
        v_state := 999;
        v_error := 601;
    ELSIF GaugeBusy AND ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212)) THEN
        v_state := 999;
        v_error := 602;
    ELSIF GaugeDone AND ((v_state <> 211) AND (v_state <> 212)) THEN
        v_state := 999;
        v_error := 603;
    ELSIF (v_state = 211) AND (NOT GaugeBusy) AND (NOT GaugeDone) THEN
        v_state := 999;
        v_error := 604;
    ELSIF ((v_state = 211) OR (v_state = 212)) AND GaugeDone AND (GaugeRecipe <> 1) THEN
        v_state := 999;
        v_error := 605;
    ELSIF ((v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND (NOT (ClampClosed AND WorkpiecePresent AND RollerClear AND ForceValid AND (RollingForceN <= 50.0) AND AxialHome AND AxisStopped AND (AxialPositionMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT LubeFlow)) THEN
        v_state := 999;
        v_error := 606;
    ELSIF ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212) AND (v_state <> 999)) AND (NOT (GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone)) THEN
        v_state := 999;
        v_error := 607;
    ELSIF ((v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND (NOT MeasurementSurfaceReady) THEN
        v_state := 999;
        v_error := 608;
    ELSIF DiameterMm < 0.0 THEN
        v_state := 999;
        v_error := 609;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolQualified AND SurfacePrepared AND RollerClear AND ForceValid AND (RollingForceN <= 50.0) AND AxialHome AND AxisStopped AND (AxialPositionMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT LubeFlow AND GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone THEN
                    v_state := 10;
                    v_forceEstablished := FALSE;
                    v_traverseComplete := FALSE;
                    v_forceRemoved := FALSE;
                    v_returnComplete := FALSE;
                    v_dimensionQualified := FALSE;
                    v_rejectLatched := FALSE;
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
                IF (NOT SpindleStopped) AND (SpindleRpm >= 450.0) AND (SpindleRpm <= 550.0) THEN
                    v_state := 25;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            25:
                IF (NOT RollerClear) AND ForceValid AND (RollingForceN >= 900.0) AND (RollingForceN <= 1100.0) THEN
                    v_state := 30;
                    v_forceEstablished := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 125;
                END_IF;
            30:
                IF (AxialPositionMm >= 20.0) AND AxisStopped THEN
                    v_state := 35;
                    v_traverseComplete := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            35:
                IF RollerClear AND ForceValid AND (RollingForceN <= 50.0) THEN
                    v_state := 40;
                    v_forceRemoved := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 135;
                END_IF;
            40:
                IF AxialHome AND AxisStopped AND (AxialPositionMm <= 0.05) THEN
                    v_state := 50;
                    v_returnComplete := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            50:
                IF SpindleStopped AND (SpindleRpm <= 1.0) THEN
                    v_state := 60;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            60:
                IF NOT LubeFlow THEN
                    v_state := 210;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            80:
                IF ClampOpen AND RollerClear AND ForceValid AND (RollingForceN <= 50.0) AND AxialHome AND AxisStopped AND (AxialPositionMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT LubeFlow AND v_rejectLatched THEN
                    v_state := 91;
                ELSIF ClampOpen AND RollerClear AND ForceValid AND (RollingForceN <= 50.0) AND AxialHome AND AxisStopped AND (AxialPositionMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT LubeFlow AND v_dimensionQualified AND (NOT v_rejectLatched) THEN
                    v_state := 90;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 180;
                END_IF;
            90:
                IF CycleAck AND (NOT WorkpiecePresent) THEN
                    v_state := 0;
                END_IF;
            210:
                IF GaugeBusy THEN
                    v_state := 211;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 310;
                END_IF;
            211:
                IF GaugeDone AND (NOT GaugeBusy) AND (DiameterMm >= 29.99) AND (DiameterMm <= 30.01) THEN
                    v_state := 212;
                    v_dimensionQualified := TRUE;
                ELSIF GaugeDone AND (NOT GaugeBusy) THEN
                    v_state := 212;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 311;
                END_IF;
            212:
                IF GaugeReady AND GaugeClear AND (NOT GaugeBusy) AND (NOT GaugeDone) THEN
                    v_state := 213;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 312;
                END_IF;
            213:
                IF v_dimensionQualified OR v_rejectLatched THEN
                    v_state := 80;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_state := 999;
                    v_error := 313;
                END_IF;
            91:
                IF CycleAck AND (NOT WorkpiecePresent) THEN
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
ClampCloseCmd := ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) OR ((v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213));
ClampOpenCmd := (v_state = 80) AND RollerClear AND ForceValid AND (RollingForceN <= 50.0) AND AxialHome AND AxisStopped AND (AxialPositionMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT LubeFlow AND GaugeReady AND GaugeClear AND NOT GaugeBusy AND NOT GaugeDone;
LubeCmd := ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50));
SpindleRun := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40));
RollerLoad := ((v_state = 25) OR (v_state = 30)) AND ClampClosed AND WorkpiecePresent AND LubeFlow AND NOT SpindleStopped AND (SpindleRpm >= 450.0) AND (SpindleRpm <= 550.0);
RollerRetract := ((v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 80) OR (v_state = 90)) OR ((v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213) OR (v_state = 91));
AxialFeed := (v_state = 30) AND ClampClosed AND WorkpiecePresent AND LubeFlow AND NOT SpindleStopped AND (SpindleRpm >= 450.0) AND (SpindleRpm <= 550.0) AND NOT RollerClear AND ForceValid AND (RollingForceN >= 900.0) AND (RollingForceN <= 1100.0);
AxialReturn := (v_state = 40) AND ClampClosed AND WorkpiecePresent AND LubeFlow AND NOT SpindleStopped AND (SpindleRpm >= 450.0) AND (SpindleRpm <= 550.0) AND RollerClear AND ForceValid AND (RollingForceN <= 50.0);
MotionAbort := (v_state = 999);
QualityOK := (v_state = 90);
ForceSetpointN := 1000.0;
SpeedSetpointRpm := 500.0;
EndPositionMm := 20.0;
GaugeExecute := (v_state = 210) AND ClampClosed AND WorkpiecePresent AND RollerClear AND ForceValid AND (RollingForceN <= 50.0) AND AxialHome AND AxisStopped AND (AxialPositionMm <= 0.05) AND SpindleStopped AND (SpindleRpm <= 1.0) AND NOT LubeFlow AND GaugeReferenceValid AND MeasurementSurfaceReady AND NOT GaugeAlarm;
GaugeAck := (v_state = 212);
GaugeAbort := (v_state = 999);
GaugeRequest := 1;
QualityNOK := (v_state = 91);

END_FUNCTION_BLOCK