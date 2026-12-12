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
    SpindleStopped : BOOL;
    ToolClamped : BOOL;
    ProbeHealthy : BOOL;
    ProbeTriggered : BOOL;
    HeadHome : BOOL;
    MotionAlarm : BOOL;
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
    CleanAirCmd : BOOL;
    ApproachCmd : BOOL;
    CoarseProbeCmd : BOOL;
    FineProbeCmd : BOOL;
    RetractCmd : BOOL;
    ToolAccepted : BOOL;
    ToolRejected : BOOL;
    FirstTouchMm : REAL;
    SecondTouchMm : REAL;
END_VAR
VAR
    v_state : DINT := 0;
    v_oldState : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_firstTouch : REAL := 0.0;
    v_secondTouch : REAL := 0.0;
    v_firstSeen : BOOL := FALSE;
    v_secondSeen : BOOL := FALSE;
    v_qualityPass : BOOL := FALSE;
    v_startEdge : BOOL := FALSE;
    fb_edge : User_RiseEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

IF v_state = 999 THEN
    IF ResetCmd AND (SafetyOK AND ProbeHealthy AND NOT MotionAlarm AND SpindleStopped AND ToolClamped AND HeadHome AND NOT ProbeTriggered) AND (PositionMm = PositionMm AND PositionMm <= 3.4028234663852886e38 AND PositionMm >= -3.4028234663852886e38) THEN
        v_firstTouch := 0.0;
        v_secondTouch := 0.0;
        v_firstSeen := FALSE;
        v_secondSeen := FALSE;
        v_qualityPass := FALSE;
        v_error := 0;
        v_state := 0;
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
    ELSIF NOT (PositionMm = PositionMm AND PositionMm <= 3.4028234663852886e38 AND PositionMm >= -3.4028234663852886e38) THEN
        v_state := 999;
        v_error := 900;
    ELSIF NOT ProbeHealthy THEN
        v_state := 999;
        v_error := 5;
    ELSIF MotionAlarm THEN
        v_state := 999;
        v_error := 6;
    ELSIF ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999)) AND (NOT SpindleStopped OR NOT ToolClamped) THEN
        v_state := 999;
        v_error := 10;
    ELSIF (PositionMm < 0.0) OR (PositionMm > 11.2) THEN
        v_state := 999;
        v_error := 11;
    ELSIF ((v_state = 10) OR (v_state = 20)) AND ProbeTriggered THEN
        v_state := 999;
        v_error := 12;
    ELSIF v_state = 10 AND NOT HeadHome THEN
        v_state := 999;
        v_error := 13;
    ELSIF v_state = 40 AND (PositionMm <= 8.0) AND ProbeTriggered THEN
        v_state := 999;
        v_error := 14;
    ELSIF ((v_state = 90) OR (v_state = 91)) AND (NOT HeadHome OR ProbeTriggered) THEN
        v_state := 999;
        v_error := 15;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND HeadHome AND SpindleStopped AND ToolClamped AND NOT ProbeTriggered THEN
                    v_firstTouch := 0.0;
                    v_secondTouch := 0.0;
                    v_firstSeen := FALSE;
                    v_secondSeen := FALSE;
                    v_qualityPass := FALSE;
                    v_state := 10;
                END_IF;
            10:
                IF v_elapsedMs >= 200 THEN
                    v_state := 20;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 110;
                END_IF;
            20:
                IF PositionMm >= 8.0 THEN
                    v_state := 30;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            30:
                IF ProbeTriggered THEN
                    v_firstTouch := PositionMm;
                    v_firstSeen := TRUE;
                    v_state := 40;
                ELSIF PositionMm >= 11.0 THEN
                    v_state := 70;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            40:
                IF (PositionMm <= 8.0) AND NOT ProbeTriggered THEN
                    v_state := 50;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            50:
                IF ProbeTriggered THEN
                    v_secondTouch := PositionMm;
                    v_secondSeen := TRUE;
                    v_qualityPass := (v_firstTouch >= 9.8 AND v_firstTouch <= 10.2 AND PositionMm >= 9.8 AND PositionMm <= 10.2);
                    v_state := 60;
                ELSIF PositionMm >= 11.0 THEN
                    v_state := 70;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            60:
                IF v_elapsedMs >= 100 THEN
                    v_state := 70;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            70:
                IF HeadHome AND NOT ProbeTriggered AND v_qualityPass THEN
                    v_state := 90;
                ELSIF HeadHome AND NOT ProbeTriggered AND NOT v_qualityPass THEN
                    v_state := 91;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 170;
                END_IF;
            90:
                IF CycleAck THEN
                    v_state := 0;
                END_IF;
            91:
                IF CycleAck THEN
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
CleanAirCmd := (v_state = 10 AND HeadHome AND SpindleStopped);
ApproachCmd := (v_state = 20 AND SpindleStopped AND ToolClamped AND NOT ProbeTriggered);
CoarseProbeCmd := (v_state = 30 AND SpindleStopped AND ToolClamped AND NOT ProbeTriggered);
FineProbeCmd := (v_state = 50 AND SpindleStopped AND ToolClamped AND NOT ProbeTriggered);
RetractCmd := ((v_state = 40) OR (v_state = 70)) AND SpindleStopped AND ToolClamped;
ToolAccepted := (v_state = 90);
ToolRejected := (v_state = 91);
FirstTouchMm := v_firstTouch;
SecondTouchMm := v_secondTouch;

END_FUNCTION_BLOCK