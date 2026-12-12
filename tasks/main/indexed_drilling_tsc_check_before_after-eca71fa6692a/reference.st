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
    AirOK : BOOL;
    ClampClosed : BOOL;
    ClampOpen : BOOL;
    HeadTop : BOOL;
    HeadBottom : BOOL;
    SpindleAtSpeed : BOOL;
    SpindleStopped : BOOL;
    CoolantFlowOK : BOOL;
    IndexLocked : BOOL;
    IndexReleased : BOOL;
    IndexBusy : BOOL;
    IndexPosition : DINT;
    IndexAlarm : BOOL;
    CheckEnabled : BOOL;
    CheckBusy : BOOL;
    CheckDone : BOOL;
    CheckClear : BOOL;
    CheckAlarm : BOOL;
    ToolLengthMm : REAL;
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
    IndexUnlockCmd : BOOL;
    IndexLockCmd : BOOL;
    IndexExecute : BOOL;
    IndexTarget : DINT;
    HolesDone : DINT;
    CheckExecute : BOOL;
    CheckAck : BOOL;
    CheckAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    TscPurgeCmd : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_error : DINT := 0;
    v_holes : DINT := 0;
    v_machined : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_preChecked : BOOL := FALSE;
    v_postChecked : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    fb_edge : User_RiseEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

IF v_state = 999 THEN
    IF ResetCmd AND (
        SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND HeadTop AND SpindleStopped AND NOT SpindleAtSpeed AND NOT HeadBottom AND IndexLocked AND NOT IndexReleased AND NOT IndexBusy AND NOT IndexAlarm AND CheckEnabled AND NOT CheckAlarm AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND TscEnabled AND ThroughHoleTool AND PurgeAirOK AND TscPressureBar >= 0.0 AND TscPumpStopped AND PurgeStopped AND TscPressureBar <= 0.2
    ) AND (
        ToolLengthMm = ToolLengthMm AND ToolLengthMm <= 3.4028234663852886e38 AND ToolLengthMm >= -3.4028234663852886e38
    ) AND (
        TscPressureBar = TscPressureBar AND TscPressureBar <= 3.4028234663852886e38 AND TscPressureBar >= -3.4028234663852886e38
    ) THEN
        v_holes := 0;
        v_machined := FALSE;
        v_rejectLatched := FALSE;
        v_preChecked := FALSE;
        v_postChecked := FALSE;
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
    ELSIF NOT (ToolLengthMm = ToolLengthMm AND ToolLengthMm <= 3.4028234663852886e38 AND ToolLengthMm >= -3.4028234663852886e38) THEN
        v_state := 999;
        v_error := 900;
    ELSIF NOT (TscPressureBar = TscPressureBar AND TscPressureBar <= 3.4028234663852886e38 AND TscPressureBar >= -3.4028234663852886e38) THEN
        v_state := 999;
        v_error := 901;
    ELSIF NOT AirOK THEN
        v_state := 999;
        v_error := 5;
    ELSIF ClampClosed AND ClampOpen THEN
        v_state := 999;
        v_error := 6;
    ELSIF HeadTop AND HeadBottom THEN
        v_state := 999;
        v_error := 53;
    ELSIF IndexAlarm OR (IndexLocked AND IndexReleased) THEN
        v_state := 999;
        v_error := 54;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65)) AND (NOT IndexLocked OR IndexBusy) THEN
        v_state := 999;
        v_error := 55;
    ELSIF ((v_state = 100) OR (v_state = 110) OR (v_state = 120) OR (v_state = 130)) AND (NOT HeadTop OR NOT SpindleStopped) THEN
        v_state := 999;
        v_error := 56;
    ELSIF ((v_state = 110) OR (v_state = 120)) AND NOT IndexReleased THEN
        v_state := 999;
        v_error := 57;
    ELSIF ((v_state <> 0) AND (v_state <> 10) AND (v_state <> 80) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999)) AND NOT ClampClosed THEN
        v_state := 999;
        v_error := 58;
    ELSIF ((v_state <> 0) AND (v_state <> 10) AND (v_state <> 80) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999)) AND NOT WorkpiecePresent THEN
        v_state := 999;
        v_error := 59;
    ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND NOT SpindleAtSpeed THEN
        v_state := 999;
        v_error := 60;
    ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND (v_state <> 30) AND NOT CoolantFlowOK THEN
        v_state := 999;
        v_error := 61;
    ELSIF SpindleAtSpeed AND SpindleStopped THEN
        v_state := 999;
        v_error := 62;
    ELSIF NOT CheckEnabled OR CheckAlarm THEN
        v_state := 999;
        v_error := 400;
    ELSIF CheckBusy AND CheckDone THEN
        v_state := 999;
        v_error := 401;
    ELSIF ((v_state = 201) OR (v_state = 211)) AND NOT CheckBusy AND NOT CheckDone THEN
        v_state := 999;
        v_error := 402;
    ELSIF CheckBusy AND NOT ((v_state = 200) OR (v_state = 210) OR (v_state = 201) OR (v_state = 211) OR (v_state = 202) OR (v_state = 212)) THEN
        v_state := 999;
        v_error := 403;
    ELSIF CheckDone AND NOT ((v_state = 201) OR (v_state = 211) OR (v_state = 202) OR (v_state = 212)) THEN
        v_state := 999;
        v_error := 404;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 80) OR (v_state = 100) OR (v_state = 110) OR (v_state = 120) OR (v_state = 130) OR (v_state = 203) OR (v_state = 213)) AND (NOT CheckClear OR CheckBusy) THEN
        v_state := 999;
        v_error := 405;
    ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND (NOT HeadTop OR NOT SpindleStopped OR NOT ClampClosed OR NOT WorkpiecePresent) THEN
        v_state := 999;
        v_error := 406;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 100) OR (v_state = 110) OR (v_state = 120) OR (v_state = 130) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND NOT WorkpiecePresent THEN
        v_state := 999;
        v_error := 407;
    ELSIF ToolLengthMm < 0.0 THEN
        v_state := 999;
        v_error := 408;
    ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND (NOT IndexLocked OR IndexBusy) THEN
        v_state := 999;
        v_error := 409;
    ELSIF NOT TscEnabled OR NOT ThroughHoleTool THEN
        v_state := 999;
        v_error := 500;
    ELSIF NOT PurgeAirOK THEN
        v_state := 999;
        v_error := 501;
    ELSIF (TscPressureBar < 0.0) OR (TscPressureBar > 8.0) THEN
        v_state := 999;
        v_error := 502;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177)) AND (NOT HeadTop OR NOT SpindleStopped) THEN
        v_state := 999;
        v_error := 503;
    ELSIF ((v_state = 15) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177)) AND (NOT ClampClosed OR NOT WorkpiecePresent) THEN
        v_state := 999;
        v_error := 504;
    ELSIF ((v_state = 20) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65)) AND (TscPressureBar < 2.0 OR NOT CoolantFlowOK OR TscPumpStopped) THEN
        v_state := 999;
        v_error := 505;
    ELSIF ((v_state = 10) OR (v_state = 176) OR (v_state = 177) OR (v_state = 80) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213) OR (v_state = 100) OR (v_state = 110) OR (v_state = 120) OR (v_state = 130)) AND (NOT TscPumpStopped OR TscPressureBar > 0.2) THEN
        v_state := 999;
        v_error := 506;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 80) OR (v_state = 100) OR (v_state = 110) OR (v_state = 120) OR (v_state = 130) OR (v_state = 175) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND NOT PurgeStopped THEN
        v_state := 999;
        v_error := 507;
    ELSIF (v_state = 10) AND NOT WorkpiecePresent THEN
        v_state := 999;
        v_error := 508;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177)) AND (NOT IndexLocked OR IndexBusy) THEN
        v_state := 999;
        v_error := 509;
    ELSIF ((v_state = 15) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177)) AND (NOT CheckClear OR CheckBusy OR CheckDone) THEN
        v_state := 999;
        v_error := 510;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND HeadTop AND SpindleStopped AND IndexLocked AND NOT IndexBusy AND IndexPosition = 0 AND NOT IndexAlarm AND CheckEnabled AND NOT CheckAlarm AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND TscEnabled AND ThroughHoleTool AND PurgeAirOK AND TscPumpStopped AND PurgeStopped AND TscPressureBar <= 0.2 THEN
                    v_state := 10;
                    v_holes := 0;
                    v_machined := FALSE;
                    v_rejectLatched := FALSE;
                    v_preChecked := FALSE;
                    v_postChecked := FALSE;
                END_IF;
            10:
                IF ClampClosed AND WorkpiecePresent AND HeadTop AND SpindleStopped AND IndexLocked AND NOT IndexBusy THEN
                    v_state := 200;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 110;
                END_IF;
            15:
                IF TscPressureBar >= 2.0 AND CoolantFlowOK AND NOT TscPumpStopped THEN
                    v_state := 20;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 215;
                END_IF;
            20:
                IF SpindleAtSpeed THEN
                    v_state := 40;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            40:
                IF HeadBottom THEN
                    v_state := 50;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            50:
                IF v_elapsedMs >= 150 THEN
                    v_state := 60;
                    v_holes := v_holes + 1;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            60:
                IF HeadTop THEN
                    v_state := 65;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            65:
                IF SpindleStopped THEN
                    v_state := 175;
                    v_postChecked := FALSE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 165;
                END_IF;
            80:
                IF ClampOpen AND v_rejectLatched THEN
                    v_state := 91;
                ELSIF ClampOpen AND v_machined AND NOT v_rejectLatched THEN
                    v_state := 90;
                ELSIF ClampOpen AND NOT v_machined AND NOT v_rejectLatched THEN
                    v_state := 0;
                ELSIF v_elapsedMs >= 3000 THEN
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
            100:
                IF IndexReleased THEN
                    v_state := 110;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 200;
                END_IF;
            110:
                IF IndexBusy THEN
                    v_state := 120;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 210;
                END_IF;
            120:
                IF NOT IndexBusy AND IndexPosition = 1 THEN
                    v_state := 130;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 220;
                END_IF;
            130:
                IF IndexLocked AND NOT IndexBusy THEN
                    v_state := 15;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 230;
                END_IF;
            175:
                IF TscPumpStopped AND TscPressureBar <= 0.2 THEN
                    v_state := 176;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 275;
                END_IF;
            176:
                IF v_elapsedMs >= 500 THEN
                    v_state := 177;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 276;
                END_IF;
            177:
                IF PurgeStopped THEN
                    v_state := 210;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 277;
                END_IF;
            200:
                IF CheckBusy THEN
                    v_state := 201;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 300;
                END_IF;
            201:
                IF CheckDone AND NOT CheckBusy AND ToolLengthMm >= 49.8 AND ToolLengthMm <= 50.2 THEN
                    v_state := 202;
                    v_preChecked := TRUE;
                ELSIF CheckDone AND NOT CheckBusy THEN
                    v_state := 202;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 301;
                END_IF;
            202:
                IF NOT CheckDone AND NOT CheckBusy AND CheckClear THEN
                    v_state := 203;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 302;
                END_IF;
            203:
                IF v_rejectLatched THEN
                    v_state := 80;
                ELSIF v_preChecked THEN
                    v_state := 15;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 303;
                END_IF;
            210:
                IF CheckBusy THEN
                    v_state := 211;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 310;
                END_IF;
            211:
                IF CheckDone AND NOT CheckBusy AND ToolLengthMm >= 49.8 AND ToolLengthMm <= 50.2 THEN
                    v_state := 212;
                    v_postChecked := TRUE;
                ELSIF CheckDone AND NOT CheckBusy THEN
                    v_state := 212;
                    v_rejectLatched := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 311;
                END_IF;
            212:
                IF NOT CheckDone AND NOT CheckBusy AND CheckClear THEN
                    v_state := 213;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 312;
                END_IF;
            213:
                IF v_rejectLatched THEN
                    v_state := 80;
                ELSIF v_postChecked AND v_holes >= 2 THEN
                    v_state := 80;
                    v_machined := TRUE;
                ELSIF v_postChecked THEN
                    v_state := 100;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_state := 999;
                    v_error := 313;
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
ClampCloseCmd := ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 100) OR (v_state = 110) OR (v_state = 120) OR (v_state = 130) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213));
ClampOpenCmd := (v_state = 80) AND HeadTop AND SpindleStopped AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND TscPumpStopped AND PurgeStopped AND TscPressureBar <= 0.2;
SpindleRun := ((v_state = 20) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60));
FeedDown := (v_state = 40);
FeedUp := (v_state = 60);
CoolantRun := ((v_state = 15) OR (v_state = 20) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65));
IndexUnlockCmd := ((v_state = 100) OR (v_state = 110) OR (v_state = 120)) AND TscPumpStopped AND PurgeStopped AND TscPressureBar <= 0.2;
IndexLockCmd := (v_state = 130);
IndexExecute := (v_state = 110) AND TscPumpStopped AND PurgeStopped AND TscPressureBar <= 0.2;
IndexTarget := 1;
HolesDone := v_holes;
CheckExecute := ((v_state = 200) OR (v_state = 210)) AND HeadTop AND SpindleStopped AND ClampClosed AND WorkpiecePresent AND IndexLocked AND NOT IndexBusy;
CheckAck := ((v_state = 202) OR (v_state = 212));
CheckAbort := (v_state = 999);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
TscPurgeCmd := (v_state = 176);

END_FUNCTION_BLOCK