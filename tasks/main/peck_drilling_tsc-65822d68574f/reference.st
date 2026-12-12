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
    HeadTop : BOOL;
    SpindleAtSpeed : BOOL;
    SpindleStopped : BOOL;
    CoolantFlowOK : BOOL;
    PositionMm : REAL;
    AxisReady : BOOL;
    AxisAlarm : BOOL;
    TscEnabled : BOOL;
    ThroughHoleTool : BOOL;
    TscPumpStopped : BOOL;
    PurgeStopped : BOOL;
    PurgeAirOK : BOOL;
    TscPressureBar : REAL;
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
    SpindleRun : BOOL;
    FeedDown : BOOL;
    FeedUp : BOOL;
    CoolantRun : BOOL;
    TargetDepthMm : REAL;
    PeckCount : DINT;
    TscPurgeCmd : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_depthTarget : REAL := 0.0;
    v_pecks : DINT := 0;
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    fb_edge : User_RisingEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    IF v_state = 999 THEN
        IF ResetCmd AND (
            SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND HeadTop AND SpindleStopped AND NOT SpindleAtSpeed AND AxisReady AND NOT AxisAlarm AND 
            PositionMm >= -0.1 AND PositionMm <= 0.1 AND TscEnabled AND ThroughHoleTool AND PurgeAirOK AND TscPressureBar >= 0.0 AND TscPumpStopped AND PurgeStopped AND TscPressureBar <= 0.2 AND 
            (PositionMm = PositionMm AND PositionMm <= 3.4028234663852886E38 AND PositionMm >= -3.4028234663852886E38) AND 
            (TscPressureBar = TscPressureBar AND TscPressureBar <= 3.4028234663852886E38 AND TscPressureBar >= -3.4028234663852886E38)
        ) THEN
            v_depthTarget := 0.0;
            v_pecks := 0;
            v_error := 0;
            v_state := 0;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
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
        ELSIF NOT (PositionMm = PositionMm AND PositionMm <= 3.4028234663852886E38 AND PositionMm >= -3.4028234663852886E38) THEN
            v_error := 900;
            v_state := 999;
        ELSIF NOT (TscPressureBar = TscPressureBar AND TscPressureBar <= 3.4028234663852886E38 AND TscPressureBar >= -3.4028234663852886E38) THEN
            v_error := 901;
            v_state := 999;
        ELSIF NOT AirOK THEN
            v_error := 5;
            v_state := 999;
        ELSIF ClampClosed AND ClampOpen THEN
            v_error := 6;
            v_state := 999;
        ELSIF AxisAlarm OR (((v_state <> 0) AND (v_state <> 90) AND (v_state <> 999)) AND NOT AxisReady) THEN
            v_error := 50;
            v_state := 999;
        ELSIF (PositionMm < -0.1) OR (PositionMm > 9.5) THEN
            v_error := 51;
            v_state := 999;
        ELSIF HeadTop AND (PositionMm > 0.1) THEN
            v_error := 52;
            v_state := 999;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70)) AND NOT ClampClosed THEN
            v_error := 58;
            v_state := 999;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70)) AND NOT WorkpiecePresent THEN
            v_error := 59;
            v_state := 999;
        ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT SpindleAtSpeed THEN
            v_error := 60;
            v_state := 999;
        ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND (v_state <> 30) AND NOT CoolantFlowOK THEN
            v_error := 61;
            v_state := 999;
        ELSIF SpindleAtSpeed AND SpindleStopped THEN
            v_error := 62;
            v_state := 999;
        ELSIF NOT TscEnabled OR NOT ThroughHoleTool THEN
            v_error := 500;
            v_state := 999;
        ELSIF NOT PurgeAirOK THEN
            v_error := 501;
            v_state := 999;
        ELSIF (TscPressureBar < 0.0) OR (TscPressureBar > 8.0) THEN
            v_error := 502;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177)) AND (NOT HeadTop OR NOT SpindleStopped) THEN
            v_error := 503;
            v_state := 999;
        ELSIF ((v_state = 15) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177)) AND (NOT ClampClosed OR NOT WorkpiecePresent) THEN
            v_error := 504;
            v_state := 999;
        ELSIF ((v_state = 20) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70)) AND (TscPressureBar < 2.0 OR NOT CoolantFlowOK OR TscPumpStopped) THEN
            v_error := 505;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 176) OR (v_state = 177) OR (v_state = 80)) AND (NOT TscPumpStopped OR TscPressureBar > 0.2) THEN
            v_error := 506;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70) OR (v_state = 80) OR (v_state = 175)) AND NOT PurgeStopped THEN
            v_error := 507;
            v_state := 999;
        ELSIF (v_state = 10) AND NOT WorkpiecePresent THEN
            v_error := 508;
            v_state := 999;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND HeadTop AND SpindleStopped AND AxisReady AND NOT AxisAlarm AND TscEnabled AND ThroughHoleTool AND PurgeAirOK AND TscPumpStopped AND PurgeStopped AND TscPressureBar <= 0.2 THEN
                        v_depthTarget := 3.0;
                        v_pecks := 0;
                        v_state := 10;
                    END_IF;
                10:
                    IF ClampClosed AND WorkpiecePresent AND HeadTop AND SpindleStopped THEN
                        v_state := 15;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 110;
                        v_state := 999;
                    END_IF;
                15:
                    IF TscPressureBar >= 2.0 AND CoolantFlowOK AND NOT TscPumpStopped THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 215;
                        v_state := 999;
                    END_IF;
                20:
                    IF SpindleAtSpeed THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 120;
                        v_state := 999;
                    END_IF;
                40:
                    IF PositionMm >= v_depthTarget THEN
                        v_pecks := v_pecks + 1;
                        v_state := 45;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 140;
                        v_state := 999;
                    END_IF;
                45:
                    IF v_elapsedMs >= 150 THEN
                        v_state := 50;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 145;
                        v_state := 999;
                    END_IF;
                50:
                    IF HeadTop THEN
                        v_state := 55;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 150;
                        v_state := 999;
                    END_IF;
                55:
                    IF (v_elapsedMs >= 100) AND (v_depthTarget >= 9.0) THEN
                        v_state := 70;
                    ELSIF v_elapsedMs >= 100 THEN
                        v_depthTarget := v_depthTarget + 3.0;
                        v_state := 40;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 155;
                        v_state := 999;
                    END_IF;
                70:
                    IF SpindleStopped THEN
                        v_state := 175;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 170;
                        v_state := 999;
                    END_IF;
                80:
                    IF ClampOpen THEN
                        v_state := 90;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 180;
                        v_state := 999;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_state := 0;
                    END_IF;
                175:
                    IF TscPumpStopped AND TscPressureBar <= 0.2 THEN
                        v_state := 176;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 275;
                        v_state := 999;
                    END_IF;
                176:
                    IF v_elapsedMs >= 500 THEN
                        v_state := 177;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 276;
                        v_state := 999;
                    END_IF;
                177:
                    IF PurgeStopped THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_error := 277;
                        v_state := 999;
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177));
    ClampOpenCmd := (v_state = 80) AND HeadTop AND SpindleStopped AND TscPumpStopped AND PurgeStopped AND TscPressureBar <= 0.2;
    SpindleRun := ((v_state = 20) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55));
    FeedDown := (v_state = 40);
    FeedUp := (v_state = 50);
    CoolantRun := ((v_state = 15) OR (v_state = 20) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70));
    TargetDepthMm := v_depthTarget;
    PeckCount := v_pecks;
    TscPurgeCmd := (v_state = 176);

END_FUNCTION_BLOCK