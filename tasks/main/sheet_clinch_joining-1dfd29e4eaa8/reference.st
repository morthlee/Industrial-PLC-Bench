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
    NestOpen : BOOL;
    NestClosed : BOOL;
    StackOK : BOOL;
    HolderUp : BOOL;
    HolderDown : BOOL;
    PunchHome : BOOL;
    AtContact : BOOL;
    GaugeHome : BOOL;
    GaugeSeated : BOOL;
    GaugeDone : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    PunchDepthMm : REAL;
    ForceKN : REAL;
    ResidualBottomMm : REAL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    LockNestCmd : BOOL;
    UnlockNestCmd : BOOL;
    HolderDownCmd : BOOL;
    HolderUpCmd : BOOL;
    ApproachCmd : BOOL;
    DrawCmd : BOOL;
    UpsetCmd : BOOL;
    UnloadCmd : BOOL;
    PunchRetractCmd : BOOL;
    GaugeInsertCmd : BOOL;
    GaugeMeasureCmd : BOOL;
    GaugeRetractCmd : BOOL;
    AbortCmd : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_drawSeen : BOOL := FALSE;
    v_formed : BOOL := FALSE;
    v_qualified : BOOL := FALSE;
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

IF v_state = 999 THEN
    IF ResetCmd AND (SafetyOK AND DriveReady AND NOT DriveAlarm AND NestOpen AND NOT NestClosed AND HolderUp AND NOT HolderDown AND PunchHome AND NOT AtContact AND GaugeHome AND NOT GaugeSeated AND NOT GaugeDone AND ForceKN <= 1.0) AND (PunchDepthMm = PunchDepthMm AND PunchDepthMm <= 3.4028234663852886e38 AND PunchDepthMm >= -3.4028234663852886e38) AND (ForceKN = ForceKN AND ForceKN <= 3.4028234663852886e38 AND ForceKN >= -3.4028234663852886e38) AND (ResidualBottomMm = ResidualBottomMm AND ResidualBottomMm <= 3.4028234663852886e38 AND ResidualBottomMm >= -3.4028234663852886e38) THEN
        v_drawSeen := FALSE;
        v_formed := FALSE;
        v_qualified := FALSE;
        v_error := 0;
        v_state := 0;
    END_IF;
ELSIF (NOT SafetyOK) THEN
    v_error := 1;
    v_state := 999;
ELSIF (StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91))) THEN
    v_error := 2;
    v_state := 999;
ELSIF ((NOT AutoMode) AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91))) THEN
    v_error := 3;
    v_state := 999;
ELSIF ((CycleMs <= 0) OR (CycleMs > 100)) THEN
    v_error := 4;
    v_state := 999;
ELSIF (NOT (PunchDepthMm = PunchDepthMm AND PunchDepthMm <= 3.4028234663852886e38 AND PunchDepthMm >= -3.4028234663852886e38)) THEN
    v_error := 900;
    v_state := 999;
ELSIF (NOT (ForceKN = ForceKN AND ForceKN <= 3.4028234663852886e38 AND ForceKN >= -3.4028234663852886e38)) THEN
    v_error := 901;
    v_state := 999;
ELSIF (NOT (ResidualBottomMm = ResidualBottomMm AND ResidualBottomMm <= 3.4028234663852886e38 AND ResidualBottomMm >= -3.4028234663852886e38)) THEN
    v_error := 902;
    v_state := 999;
ELSIF ((NOT DriveReady) OR DriveAlarm) THEN
    v_error := 5;
    v_state := 999;
ELSIF ((NestOpen AND NestClosed) OR (HolderUp AND HolderDown) OR (PunchHome AND AtContact) OR (GaugeHome AND GaugeSeated)) THEN
    v_error := 10;
    v_state := 999;
ELSIF (((v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND (NOT NestClosed)) THEN
    v_error := 11;
    v_state := 999;
ELSIF (((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND (NOT WorkpiecePresent)) THEN
    v_error := 12;
    v_state := 999;
ELSIF (((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND (NOT StackOK)) THEN
    v_error := 13;
    v_state := 999;
ELSIF (((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND (NOT HolderDown)) THEN
    v_error := 14;
    v_state := 999;
ELSIF (((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND (NOT GaugeHome)) THEN
    v_error := 15;
    v_state := 999;
ELSIF (((v_state = 10) OR (v_state = 15) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT PunchHome)) THEN
    v_error := 16;
    v_state := 999;
ELSIF (((v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT HolderUp)) THEN
    v_error := 17;
    v_state := 999;
ELSIF (((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND GaugeDone) THEN
    v_error := 18;
    v_state := 999;
ELSIF ((v_state = 65) AND (NOT GaugeSeated)) THEN
    v_error := 19;
    v_state := 999;
ELSIF ((PunchDepthMm < 0.0) OR (PunchDepthMm > 3.7) OR (ForceKN < 0.0) OR (ForceKN > 50.0) OR (ResidualBottomMm < 0.0)) THEN
    v_error := 20;
    v_state := 999;
ELSIF ((v_state = 30) AND (PunchDepthMm >= 1.0) AND (PunchDepthMm <= 2.0) AND ((ForceKN < 3.0) OR (ForceKN > 12.0))) THEN
    v_error := 21;
    v_state := 999;
ELSIF (((v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80)) AND (ForceKN > 1.0)) THEN
    v_error := 22;
    v_state := 999;
ELSE
    CASE v_state OF
        0:
            IF AutoMode AND v_startEdge AND WorkpiecePresent AND StackOK AND NestOpen AND HolderUp AND PunchHome AND GaugeHome AND (NOT GaugeDone) THEN
                v_drawSeen := FALSE;
                v_formed := FALSE;
                v_qualified := FALSE;
                v_state := 10;
            END_IF;
        10:
            IF NestClosed THEN
                v_state := 15;
            ELSIF v_elapsedMs >= 5000 THEN
                v_error := 110;
                v_state := 999;
            END_IF;
        15:
            IF HolderDown THEN
                v_state := 20;
            ELSIF v_elapsedMs >= 5000 THEN
                v_error := 115;
                v_state := 999;
            END_IF;
        20:
            IF AtContact THEN
                v_state := 30;
            ELSIF v_elapsedMs >= 5000 THEN
                v_error := 120;
                v_state := 999;
            END_IF;
        30:
            IF PunchDepthMm >= 2.5 THEN
                v_state := 40;
            ELSIF (PunchDepthMm >= 1.0) AND (PunchDepthMm <= 2.0) AND (NOT v_drawSeen) THEN
                v_drawSeen := TRUE;
            ELSIF v_elapsedMs >= 5000 THEN
                v_error := 130;
                v_state := 999;
            END_IF;
        40:
            IF (PunchDepthMm >= 3.5) AND v_drawSeen AND (ForceKN >= 20.0) AND (ForceKN <= 40.0) THEN
                v_formed := TRUE;
                v_state := 45;
            ELSIF PunchDepthMm >= 3.5 THEN
                v_state := 45;
            ELSIF v_elapsedMs >= 5000 THEN
                v_error := 140;
                v_state := 999;
            END_IF;
        45:
            IF ForceKN <= 1.0 THEN
                v_state := 50;
            ELSIF v_elapsedMs >= 5000 THEN
                v_error := 145;
                v_state := 999;
            END_IF;
        50:
            IF PunchHome THEN
                v_state := 55;
            ELSIF v_elapsedMs >= 5000 THEN
                v_error := 150;
                v_state := 999;
            END_IF;
        55:
            IF HolderUp THEN
                v_state := 60;
            ELSIF v_elapsedMs >= 5000 THEN
                v_error := 155;
                v_state := 999;
            END_IF;
        60:
            IF GaugeSeated AND (NOT GaugeDone) THEN
                v_state := 65;
            ELSIF v_elapsedMs >= 5000 THEN
                v_error := 160;
                v_state := 999;
            END_IF;
        65:
            IF GaugeDone AND (ResidualBottomMm >= 0.45) AND (ResidualBottomMm <= 0.55) AND v_formed AND v_drawSeen THEN
                v_qualified := TRUE;
                v_state := 70;
            ELSIF GaugeDone THEN
                v_state := 70;
            ELSIF v_elapsedMs >= 5000 THEN
                v_error := 165;
                v_state := 999;
            END_IF;
        70:
            IF GaugeHome AND (NOT GaugeDone) THEN
                v_state := 80;
            ELSIF v_elapsedMs >= 5000 THEN
                v_error := 170;
                v_state := 999;
            END_IF;
        80:
            IF NestOpen AND v_qualified THEN
                v_state := 90;
            ELSIF NestOpen THEN
                v_state := 91;
            ELSIF v_elapsedMs >= 5000 THEN
                v_error := 180;
                v_state := 999;
            END_IF;
        90:
            IF CycleAck AND (NOT WorkpiecePresent) THEN
                v_state := 0;
            END_IF;
        91:
            IF CycleAck AND (NOT WorkpiecePresent) THEN
                v_state := 0;
            END_IF;
    END_CASE;
END_IF;

IF v_state <> v_oldState THEN
    v_elapsedMs := 0;
    IF v_state = 90 THEN
        v_goodCount := v_goodCount + 1;
    ELSIF v_state = 91 THEN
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
LockNestCmd := ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70));
UnlockNestCmd := (v_state = 80) AND PunchHome AND HolderUp AND GaugeHome;
HolderDownCmd := ((v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50));
HolderUpCmd := (v_state = 55) AND PunchHome AND (ForceKN <= 1.0);
ApproachCmd := (v_state = 20) AND NestClosed AND HolderDown AND GaugeHome;
DrawCmd := (v_state = 30) AND NestClosed AND HolderDown AND GaugeHome AND StackOK;
UpsetCmd := (v_state = 40) AND NestClosed AND HolderDown AND GaugeHome AND StackOK;
UnloadCmd := (v_state = 45) AND HolderDown;
PunchRetractCmd := (v_state = 50) AND (ForceKN <= 1.0) AND HolderDown AND GaugeHome;
GaugeInsertCmd := (v_state = 60) AND PunchHome AND HolderUp AND NestClosed;
GaugeMeasureCmd := (v_state = 65) AND GaugeSeated AND PunchHome AND HolderUp;
GaugeRetractCmd := (v_state = 70) AND PunchHome AND HolderUp;
AbortCmd := (v_state = 999);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
END_FUNCTION_BLOCK