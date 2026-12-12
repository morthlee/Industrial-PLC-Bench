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
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    HeadHome : BOOL;
    StrokeTop : BOOL;
    StrokeBottom : BOOL;
    SpinAtSpeed : BOOL;
    SpinStopped : BOOL;
    CompoundFlow : BOOL;
    GaugeHome : BOOL;
    GaugeSeated : BOOL;
    GaugeReady : BOOL;
    GaugeDone : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    BoreDiameterMm : REAL;
    LapTorqueNm : REAL;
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
    CompoundCmd : BOOL;
    SpinRunCmd : BOOL;
    SpinStopCmd : BOOL;
    InsertLapCmd : BOOL;
    StrokeDownCmd : BOOL;
    StrokeUpCmd : BOOL;
    RetractLapCmd : BOOL;
    GaugeInsertCmd : BOOL;
    GaugeMeasureCmd : BOOL;
    GaugeRetractCmd : BOOL;
    AbortCmd : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_error : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_secondPass : BOOL := FALSE;
    v_qualified : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    fb_edge : User_RiseEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND DriveReady AND NOT DriveAlarm AND GaugeReady AND HeadHome AND NOT StrokeTop AND NOT StrokeBottom AND GaugeHome AND NOT GaugeSeated AND NOT GaugeDone AND SpinStopped AND NOT SpinAtSpeed AND ClampOpen AND NOT ClampClosed)
                   AND (BoreDiameterMm = BoreDiameterMm AND BoreDiameterMm <= 3.4028234663852886e38 AND BoreDiameterMm >= -3.4028234663852886e38)
                   AND (LapTorqueNm = LapTorqueNm AND LapTorqueNm <= 3.4028234663852886e38 AND LapTorqueNm >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_secondPass := FALSE;
        v_qualified := FALSE;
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
    ELSIF NOT (BoreDiameterMm = BoreDiameterMm AND BoreDiameterMm <= 3.4028234663852886e38 AND BoreDiameterMm >= -3.4028234663852886e38) THEN
        v_state := 999;
        v_error := 900;
    ELSIF NOT (LapTorqueNm = LapTorqueNm AND LapTorqueNm <= 3.4028234663852886e38 AND LapTorqueNm >= -3.4028234663852886e38) THEN
        v_state := 999;
        v_error := 901;
    ELSIF (NOT DriveReady) OR DriveAlarm OR (NOT GaugeReady) THEN
        v_state := 999;
        v_error := 5;
    ELSIF ClampOpen AND ClampClosed THEN
        v_state := 999;
        v_error := 10;
    ELSIF (HeadHome AND (StrokeTop OR StrokeBottom)) OR (StrokeTop AND StrokeBottom) THEN
        v_state := 999;
        v_error := 11;
    ELSIF (GaugeHome AND GaugeSeated) OR (SpinAtSpeed AND SpinStopped) THEN
        v_state := 999;
        v_error := 12;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND NOT ClampClosed THEN
        v_state := 999;
        v_error := 13;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND NOT WorkpiecePresent THEN
        v_state := 999;
        v_error := 14;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT GaugeHome THEN
        v_state := 999;
        v_error := 15;
    ELSIF ((v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT HeadHome OR NOT SpinStopped) THEN
        v_state := 999;
        v_error := 16;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20)) AND NOT SpinStopped THEN
        v_state := 999;
        v_error := 17;
    ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND (NOT SpinAtSpeed OR NOT CompoundFlow) THEN
        v_state := 999;
        v_error := 18;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25)) AND NOT HeadHome THEN
        v_state := 999;
        v_error := 19;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND GaugeDone THEN
        v_state := 999;
        v_error := 20;
    ELSIF (BoreDiameterMm < 0.0) OR (LapTorqueNm < 0.0) OR (LapTorqueNm > 5.0) THEN
        v_state := 999;
        v_error := 21;
    ELSIF (v_state = 65) AND NOT GaugeSeated THEN
        v_state := 999;
        v_error := 22;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND HeadHome AND GaugeHome AND SpinStopped AND NOT GaugeDone THEN
                    v_secondPass := FALSE;
                    v_qualified := FALSE;
                    v_state := 10;
                END_IF;
            10:
                IF ClampClosed THEN
                    v_state := 20;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 110;
                END_IF;
            20:
                IF CompoundFlow THEN
                    v_state := 25;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            25:
                IF SpinAtSpeed THEN
                    v_state := 30;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 125;
                END_IF;
            30:
                IF StrokeTop THEN
                    v_state := 40;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            40:
                IF StrokeBottom THEN
                    v_state := 45;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            45:
                IF StrokeTop THEN
                    v_state := 50;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 145;
                END_IF;
            50:
                IF HeadHome THEN
                    v_state := 55;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            55:
                IF SpinStopped THEN
                    v_state := 60;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 155;
                END_IF;
            60:
                IF GaugeSeated AND NOT GaugeDone THEN
                    v_state := 65;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            65:
                IF GaugeDone AND (BoreDiameterMm >= 18.0) AND (BoreDiameterMm <= 18.01) THEN
                    v_qualified := TRUE;
                    v_state := 70;
                ELSIF GaugeDone AND (BoreDiameterMm < 18.0) AND NOT v_secondPass THEN
                    v_secondPass := TRUE;
                    v_state := 75;
                ELSIF GaugeDone THEN
                    v_state := 70;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 165;
                END_IF;
            70:
                IF GaugeHome AND NOT GaugeDone THEN
                    v_state := 80;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 170;
                END_IF;
            75:
                IF GaugeHome AND NOT GaugeDone THEN
                    v_state := 20;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 175;
                END_IF;
            80:
                IF ClampOpen AND v_qualified THEN
                    v_state := 90;
                ELSIF ClampOpen THEN
                    v_state := 91;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_state := 999;
                    v_error := 180;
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

ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75));
ClampOpenCmd := (v_state = 80) AND HeadHome AND GaugeHome AND SpinStopped;
CompoundCmd := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50));
SpinRunCmd := ((v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND ClampClosed AND GaugeHome;
SpinStopCmd := ((v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999));
InsertLapCmd := (v_state = 30) AND SpinAtSpeed AND CompoundFlow AND GaugeHome AND ClampClosed;
StrokeDownCmd := (v_state = 40) AND SpinAtSpeed AND CompoundFlow AND ClampClosed AND GaugeHome;
StrokeUpCmd := (v_state = 45) AND SpinAtSpeed AND CompoundFlow AND ClampClosed AND GaugeHome;
RetractLapCmd := (v_state = 50) AND SpinAtSpeed AND GaugeHome;
GaugeInsertCmd := (v_state = 60) AND HeadHome AND SpinStopped AND ClampClosed;
GaugeMeasureCmd := (v_state = 65) AND GaugeSeated AND HeadHome AND SpinStopped;
GaugeRetractCmd := ((v_state = 70) OR (v_state = 75)) AND HeadHome AND SpinStopped;
AbortCmd := (v_state = 999);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);

END_FUNCTION_BLOCK