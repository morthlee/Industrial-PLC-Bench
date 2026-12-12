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
    ClampClosed : BOOL;
    ClampOpen : BOOL;
    HeadTop : BOOL;
    SpindleAtSpeed : BOOL;
    SpindleStopped : BOOL;
    CoolantFlowOK : BOOL;
    AxisReady : BOOL;
    AxisAlarm : BOOL;
    PositionMm : REAL;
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
    CoolantRun : BOOL;
    FeedDown : BOOL;
    ReliefUp : BOOL;
    ReturnHome : BOOL;
    TargetDepthMm : REAL;
    ReliefTargetMm : REAL;
    SegmentNumber : DINT;
END_VAR
VAR
    v_state : DINT;
    v_error : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_elapsedMs : DINT;
    v_segment : DINT;
    v_startEdge : BOOL;
    v_oldState : DINT;
    fb_edge : User_RiseEdge;
END_VAR

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    IF v_state = 999 THEN
        IF ResetCmd THEN
            IF (SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND HeadTop AND (PositionMm >= -0.1) AND (PositionMm <= 0.1) AND SpindleStopped AND NOT SpindleAtSpeed AND AxisReady AND NOT AxisAlarm) AND (PositionMm = PositionMm) AND (PositionMm <= 3.4028234663852886e38) AND (PositionMm >= -3.4028234663852886e38) THEN
                v_state := 0;
                v_error := 0;
                v_segment := 0;
            END_IF;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_state := 999;
            v_error := 1;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_state := 999;
            v_error := 2;
        ELSIF (NOT AutoMode) AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_state := 999;
            v_error := 3;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_state := 999;
            v_error := 4;
        ELSIF (NOT (PositionMm = PositionMm)) OR (NOT (PositionMm <= 3.4028234663852886e38)) OR (NOT (PositionMm >= -3.4028234663852886e38)) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT AirOK THEN
            v_state := 999;
            v_error := 5;
        ELSIF ClampClosed AND ClampOpen THEN
            v_state := 999;
            v_error := 6;
        ELSIF AxisAlarm OR (((v_state <> 0) AND (v_state <> 90) AND (v_state <> 999)) AND (NOT AxisReady)) THEN
            v_state := 999;
            v_error := 10;
        ELSIF SpindleAtSpeed AND SpindleStopped THEN
            v_state := 999;
            v_error := 11;
        ELSIF (PositionMm < -0.1) OR (PositionMm > 9.5) OR (HeadTop AND (PositionMm > 0.1)) THEN
            v_state := 999;
            v_error := 12;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70)) AND (NOT ClampClosed) THEN
            v_state := 999;
            v_error := 13;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70)) AND (NOT WorkpiecePresent) THEN
            v_state := 999;
            v_error := 14;
        ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND (NOT SpindleAtSpeed) THEN
            v_state := 999;
            v_error := 15;
        ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND (NOT CoolantFlowOK) THEN
            v_state := 999;
            v_error := 16;
        ELSIF ((v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND HeadTop THEN
            v_state := 999;
            v_error := 17;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND HeadTop AND SpindleStopped AND AxisReady AND NOT AxisAlarm THEN
                        v_state := 10;
                        v_segment := 0;
                    END_IF;
                10:
                    IF ClampClosed THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF SpindleAtSpeed THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF CoolantFlowOK THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF v_segment = 0 THEN
                        IF PositionMm >= 3.0 THEN
                            v_state := 45;
                        ELSIF v_elapsedMs >= 3000 THEN
                            v_state := 999;
                            v_error := 140;
                        END_IF;
                    ELSIF v_segment = 1 THEN
                        IF PositionMm >= 6.0 THEN
                            v_state := 45;
                        ELSIF v_elapsedMs >= 3000 THEN
                            v_state := 999;
                            v_error := 140;
                        END_IF;
                    ELSE
                        IF PositionMm >= 9.0 THEN
                            v_state := 45;
                        ELSIF v_elapsedMs >= 3000 THEN
                            v_state := 999;
                            v_error := 140;
                        END_IF;
                    END_IF;
                45:
                    IF v_elapsedMs >= 100 AND v_segment >= 2 THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 100 THEN
                        v_state := 50;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 145;
                    END_IF;
                50:
                    IF v_segment = 0 THEN
                        IF PositionMm <= 2.5 THEN
                            v_state := 55;
                        ELSIF v_elapsedMs >= 3000 THEN
                            v_state := 999;
                            v_error := 150;
                        END_IF;
                    ELSIF v_segment = 1 THEN
                        IF PositionMm <= 5.5 THEN
                            v_state := 55;
                        ELSIF v_elapsedMs >= 3000 THEN
                            v_state := 999;
                            v_error := 150;
                        END_IF;
                    ELSE
                        IF PositionMm <= 8.5 THEN
                            v_state := 55;
                        ELSIF v_elapsedMs >= 3000 THEN
                            v_state := 999;
                            v_error := 150;
                        END_IF;
                    END_IF;
                55:
                    IF v_elapsedMs >= 100 AND v_segment < 2 THEN
                        v_state := 40;
                        v_segment := v_segment + 1;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 155;
                    END_IF;
                60:
                    IF HeadTop THEN
                        v_state := 70;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                70:
                    IF SpindleStopped THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                80:
                    IF ClampOpen THEN
                        v_state := 90;
                    ELSIF v_elapsedMs >= 3000 THEN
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70));
    ClampOpenCmd := (v_state = 80) AND HeadTop AND SpindleStopped;
    SpindleRun := ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60));
    CoolantRun := ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60));
    FeedDown := (v_state = 40);
    ReliefUp := (v_state = 50);
    ReturnHome := (v_state = 60);
    IF v_segment = 0 THEN
        TargetDepthMm := 3.0;
        ReliefTargetMm := 2.5;
    ELSIF v_segment = 1 THEN
        TargetDepthMm := 6.0;
        ReliefTargetMm := 5.5;
    ELSE
        TargetDepthMm := 9.0;
        ReliefTargetMm := 8.5;
    END_IF;
    SegmentNumber := v_segment + 1;
END_FUNCTION_BLOCK