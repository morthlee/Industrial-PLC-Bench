FUNCTION_BLOCK User_RiseEdge
VAR_INPUT
    x : BOOL;
END_VAR
VAR_OUTPUT
    q : BOOL;
END_VAR
VAR
    v_prev : BOOL;
END_VAR

q := x AND NOT v_prev;
v_prev := x;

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
    SpindleOriented : BOOL;
    ShiftClear : BOOL;
    ShiftCentered : BOOL;
    DriveAlarm : BOOL;
    DepthMm : REAL;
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
    SpindleOrientCmd : BOOL;
    InsertDown : BOOL;
    CutUp : BOOL;
    BackOffDown : BOOL;
    WithdrawUp : BOOL;
    ShiftOutCmd : BOOL;
    CenterBelowCmd : BOOL;
    CenterTopCmd : BOOL;
    InsertionDepthMm : REAL;
    CutDepthMm : REAL;
END_VAR
VAR
    v_state : DINT := 0;
    v_oldState : DINT;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_Machined : BOOL := FALSE;
    v_StartEdge : BOOL;
    fb_startEdge : User_RiseEdge;
END_VAR

v_oldState := v_state;

fb_startEdge(x := StartCmd, q => v_StartEdge);

v_elapsedMs := v_elapsedMs + CycleMs;

IF v_state = 999 THEN
    IF ResetCmd AND (SafetyOK AND AirOK AND NOT DriveAlarm AND HeadTop AND ShiftCentered AND NOT ShiftClear AND SpindleStopped AND NOT SpindleAtSpeed AND ClampOpen AND NOT ClampClosed) AND (DepthMm = DepthMm AND DepthMm <= 3.4028234663852886E38 AND DepthMm >= -3.4028234663852886E38) THEN
        v_Machined := FALSE;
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
    ELSIF NOT (DepthMm = DepthMm AND DepthMm <= 3.4028234663852886E38 AND DepthMm >= -3.4028234663852886E38) THEN
        v_state := 999;
        v_error := 900;
    ELSIF NOT AirOK THEN
        v_state := 999;
        v_error := 5;
    ELSIF ClampClosed AND ClampOpen THEN
        v_state := 999;
        v_error := 6;
    ELSIF DriveAlarm THEN
        v_state := 999;
        v_error := 10;
    ELSIF SpindleAtSpeed AND SpindleStopped THEN
        v_state := 999;
        v_error := 11;
    ELSIF ShiftClear AND ShiftCentered THEN
        v_state := 999;
        v_error := 12;
    ELSIF (DepthMm < -0.1) OR (DepthMm > 17.0) OR (HeadTop AND DepthMm > 0.1) THEN
        v_state := 999;
        v_error := 13;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 100) OR (v_state = 110) OR (v_state = 120) OR (v_state = 130) OR (v_state = 140)) AND NOT ClampClosed THEN
        v_state := 999;
        v_error := 14;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 100) OR (v_state = 110) OR (v_state = 120) OR (v_state = 130) OR (v_state = 140)) AND NOT WorkpiecePresent THEN
        v_state := 999;
        v_error := 15;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 110) OR (v_state = 120) OR (v_state = 130) OR (v_state = 140)) AND NOT SpindleStopped THEN
        v_state := 999;
        v_error := 16;
    ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 120) OR (v_state = 130)) AND NOT SpindleOriented THEN
        v_state := 999;
        v_error := 17;
    ELSIF ((v_state = 40) OR (v_state = 130)) AND NOT ShiftClear THEN
        v_state := 999;
        v_error := 18;
    ELSIF ((v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 100) OR (v_state = 110)) AND NOT ShiftCentered THEN
        v_state := 999;
        v_error := 19;
    ELSIF ((v_state = 70) OR (v_state = 80)) AND NOT SpindleAtSpeed THEN
        v_state := 999;
        v_error := 20;
    ELSIF ((v_state = 50) OR (v_state = 60) OR (v_state = 100) OR (v_state = 110) OR (v_state = 120)) AND DepthMm < 15.5 THEN
        v_state := 999;
        v_error := 21;
    ELSIF ((v_state = 70) OR (v_state = 80)) AND DepthMm < 11.5 THEN
        v_state := 999;
        v_error := 22;
    ELSIF ((v_state = 140) OR (v_state = 150)) AND NOT HeadTop THEN
        v_state := 999;
        v_error := 23;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_StartEdge AND WorkpiecePresent AND ClampOpen AND HeadTop AND ShiftCentered AND SpindleStopped THEN
                    v_Machined := FALSE;
                    v_state := 10;
                END_IF;
            10:
                IF ClampClosed THEN
                    v_state := 20;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 110;
                END_IF;
            20:
                IF SpindleOriented THEN
                    v_state := 30;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            30:
                IF ShiftClear THEN
                    v_state := 40;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            40:
                IF DepthMm >= 16.0 THEN
                    v_state := 50;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            50:
                IF ShiftCentered THEN
                    v_state := 60;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            60:
                IF SpindleAtSpeed THEN
                    v_state := 70;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            70:
                IF DepthMm <= 12.0 THEN
                    v_Machined := TRUE;
                    v_state := 80;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 170;
                END_IF;
            80:
                IF DepthMm >= 16.0 THEN
                    v_state := 100;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 180;
                END_IF;
            100:
                IF SpindleStopped THEN
                    v_state := 110;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 200;
                END_IF;
            110:
                IF SpindleOriented THEN
                    v_state := 120;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 210;
                END_IF;
            120:
                IF ShiftClear THEN
                    v_state := 130;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 220;
                END_IF;
            130:
                IF HeadTop THEN
                    v_state := 140;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 230;
                END_IF;
            140:
                IF ShiftCentered THEN
                    v_state := 150;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 240;
                END_IF;
            150:
                IF ClampOpen AND v_Machined THEN
                    v_state := 90;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 250;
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
ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 100) OR (v_state = 110) OR (v_state = 120) OR (v_state = 130) OR (v_state = 140));
ClampOpenCmd := (v_state = 150) AND HeadTop AND ShiftCentered AND SpindleStopped;
SpindleRun := ((v_state = 60) OR (v_state = 70) OR (v_state = 80));
SpindleOrientCmd := ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 110) OR (v_state = 120) OR (v_state = 130)) AND SpindleStopped;
InsertDown := (v_state = 40) AND ShiftClear AND SpindleOriented AND SpindleStopped;
CutUp := (v_state = 70);
BackOffDown := (v_state = 80);
WithdrawUp := (v_state = 130) AND ShiftClear AND SpindleOriented AND SpindleStopped;
ShiftOutCmd := ((v_state = 30) OR (v_state = 40) OR (v_state = 120) OR (v_state = 130)) AND SpindleStopped AND SpindleOriented;
CenterBelowCmd := (v_state = 50) AND DepthMm >= 16.0 AND SpindleStopped;
CenterTopCmd := (v_state = 140) AND HeadTop AND SpindleStopped;
InsertionDepthMm := 16.0;
CutDepthMm := 12.0;

END_FUNCTION_BLOCK