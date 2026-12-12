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
    TargetDepthMm : REAL;
    PeckCount : DINT;
    CheckExecute : BOOL;
    CheckAck : BOOL;
    CheckAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    TscPurgeCmd : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_error : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_depthTarget : REAL := 0.0;
    v_pecks : DINT := 0;
    v_machined : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_preChecked : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_posValid : BOOL;
    v_toolValid : BOOL;
    v_tscValid : BOOL;
    v_fault : BOOL;
    v_faultCode : DINT;
    v_goto : DINT;
    v_setDepthTarget : BOOL;
    v_setPecks : BOOL;
    v_setMachined : BOOL;
    v_setRejectLatched : BOOL;
    v_setPreChecked : BOOL;
    v_setError : BOOL;
    v_pendingDepthTarget : REAL;
    v_pendingPecks : DINT;
    v_pendingMachined : BOOL;
    v_pendingRejectLatched : BOOL;
    v_pendingPreChecked : BOOL;
    v_pendingError : DINT;
    fb_edge : User_RisingEdge;
END_VAR

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_posValid := (PositionMm = PositionMm) AND (PositionMm <= 3.4028234663852886e38) AND (PositionMm >= -3.4028234663852886e38);
v_toolValid := (ToolLengthMm = ToolLengthMm) AND (ToolLengthMm <= 3.4028234663852886e38) AND (ToolLengthMm >= -3.4028234663852886e38);
v_tscValid := (TscPressureBar = TscPressureBar) AND (TscPressureBar <= 3.4028234663852886e38) AND (TscPressureBar >= -3.4028234663852886e38);

v_resetGuard := (SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND HeadTop AND SpindleStopped AND NOT SpindleAtSpeed AND AxisReady AND NOT AxisAlarm AND (PositionMm >= -0.1) AND (PositionMm <= 0.1) AND CheckEnabled AND NOT CheckAlarm AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND TscEnabled AND ThroughHoleTool AND PurgeAirOK AND (TscPressureBar >= 0.0) AND TscPumpStopped AND PurgeStopped AND (TscPressureBar <= 0.2)) AND v_posValid AND v_toolValid AND v_tscValid;

v_fault := FALSE;
v_faultCode := 0;

IF v_state = 999 THEN
    IF ResetCmd AND v_resetGuard THEN
        v_state := 0;
        v_error := 0;
        v_depthTarget := 0.0;
        v_pecks := 0;
        v_machined := FALSE;
        v_rejectLatched := FALSE;
        v_preChecked := FALSE;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_fault := TRUE;
        v_faultCode := 1;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_fault := TRUE;
        v_faultCode := 2;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_fault := TRUE;
        v_faultCode := 3;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_fault := TRUE;
        v_faultCode := 4;
    ELSIF NOT v_posValid THEN
        v_fault := TRUE;
        v_faultCode := 900;
    ELSIF NOT v_toolValid THEN
        v_fault := TRUE;
        v_faultCode := 901;
    ELSIF NOT v_tscValid THEN
        v_fault := TRUE;
        v_faultCode := 902;
    ELSIF NOT AirOK THEN
        v_fault := TRUE;
        v_faultCode := 5;
    ELSIF ClampClosed AND ClampOpen THEN
        v_fault := TRUE;
        v_faultCode := 6;
    ELSIF AxisAlarm OR (((v_state <> 0) AND (v_state <> 90) AND (v_state <> 999)) AND NOT AxisReady) THEN
        v_fault := TRUE;
        v_faultCode := 50;
    ELSIF (PositionMm < -0.1) OR (PositionMm > 9.5) THEN
        v_fault := TRUE;
        v_faultCode := 51;
    ELSIF HeadTop AND (PositionMm > 0.1) THEN
        v_fault := TRUE;
        v_faultCode := 52;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70)) AND NOT ClampClosed THEN
        v_fault := TRUE;
        v_faultCode := 58;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70)) AND NOT WorkpiecePresent THEN
        v_fault := TRUE;
        v_faultCode := 59;
    ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT SpindleAtSpeed THEN
        v_fault := TRUE;
        v_faultCode := 60;
    ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND (v_state <> 30) AND NOT CoolantFlowOK THEN
        v_fault := TRUE;
        v_faultCode := 61;
    ELSIF SpindleAtSpeed AND SpindleStopped THEN
        v_fault := TRUE;
        v_faultCode := 62;
    ELSIF NOT CheckEnabled OR CheckAlarm THEN
        v_fault := TRUE;
        v_faultCode := 400;
    ELSIF CheckBusy AND CheckDone THEN
        v_fault := TRUE;
        v_faultCode := 401;
    ELSIF (v_state = 201) AND NOT CheckBusy AND NOT CheckDone THEN
        v_fault := TRUE;
        v_faultCode := 402;
    ELSIF CheckBusy AND NOT ((v_state = 200) OR (v_state = 201) OR (v_state = 202)) THEN
        v_fault := TRUE;
        v_faultCode := 403;
    ELSIF CheckDone AND NOT ((v_state = 201) OR (v_state = 202)) THEN
        v_fault := TRUE;
        v_faultCode := 404;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70) OR (v_state = 80) OR (v_state = 203)) AND (NOT CheckClear OR CheckBusy) THEN
        v_fault := TRUE;
        v_faultCode := 405;
    ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND (NOT HeadTop OR NOT SpindleStopped OR NOT ClampClosed OR NOT WorkpiecePresent) THEN
        v_fault := TRUE;
        v_faultCode := 406;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND NOT WorkpiecePresent THEN
        v_fault := TRUE;
        v_faultCode := 407;
    ELSIF ToolLengthMm < 0.0 THEN
        v_fault := TRUE;
        v_faultCode := 408;
    ELSIF NOT TscEnabled OR NOT ThroughHoleTool THEN
        v_fault := TRUE;
        v_faultCode := 500;
    ELSIF NOT PurgeAirOK THEN
        v_fault := TRUE;
        v_faultCode := 501;
    ELSIF (TscPressureBar < 0.0) OR (TscPressureBar > 8.0) THEN
        v_fault := TRUE;
        v_faultCode := 502;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177)) AND (NOT HeadTop OR NOT SpindleStopped) THEN
        v_fault := TRUE;
        v_faultCode := 503;
    ELSIF ((v_state = 15) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177)) AND (NOT ClampClosed OR NOT WorkpiecePresent) THEN
        v_fault := TRUE;
        v_faultCode := 504;
    ELSIF ((v_state = 20) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70)) AND ((TscPressureBar < 2.0) OR NOT CoolantFlowOK OR TscPumpStopped) THEN
        v_fault := TRUE;
        v_faultCode := 505;
    ELSIF ((v_state = 10) OR (v_state = 176) OR (v_state = 177) OR (v_state = 80) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND (NOT TscPumpStopped OR TscPressureBar > 0.2) THEN
        v_fault := TRUE;
        v_faultCode := 506;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70) OR (v_state = 80) OR (v_state = 175) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND NOT PurgeStopped THEN
        v_fault := TRUE;
        v_faultCode := 507;
    ELSIF (v_state = 10) AND NOT WorkpiecePresent THEN
        v_fault := TRUE;
        v_faultCode := 508;
    ELSIF ((v_state = 15) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177)) AND (NOT CheckClear OR CheckBusy OR CheckDone) THEN
        v_fault := TRUE;
        v_faultCode := 510;
    END_IF;

    IF v_fault THEN
        v_state := 999;
        v_error := v_faultCode;
    ELSE
        v_goto := v_state;
        v_setDepthTarget := FALSE;
        v_setPecks := FALSE;
        v_setMachined := FALSE;
        v_setRejectLatched := FALSE;
        v_setPreChecked := FALSE;
        v_setError := FALSE;

        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND HeadTop AND SpindleStopped AND AxisReady AND NOT AxisAlarm AND CheckEnabled AND NOT CheckAlarm AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND TscEnabled AND ThroughHoleTool AND PurgeAirOK AND TscPumpStopped AND PurgeStopped AND TscPressureBar <= 0.2 THEN
                    v_goto := 10;
                    v_setDepthTarget := TRUE;
                    v_pendingDepthTarget := 3.0;
                    v_setPecks := TRUE;
                    v_pendingPecks := 0;
                    v_setMachined := TRUE;
                    v_pendingMachined := FALSE;
                    v_setRejectLatched := TRUE;
                    v_pendingRejectLatched := FALSE;
                    v_setPreChecked := TRUE;
                    v_pendingPreChecked := FALSE;
                END_IF;
            10:
                IF ClampClosed AND WorkpiecePresent AND HeadTop AND SpindleStopped THEN
                    v_goto := 200;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_goto := 999;
                    v_setError := TRUE;
                    v_pendingError := 110;
                END_IF;
            20:
                IF SpindleAtSpeed THEN
                    v_goto := 40;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_goto := 999;
                    v_setError := TRUE;
                    v_pendingError := 120;
                END_IF;
            40:
                IF PositionMm >= v_depthTarget THEN
                    v_goto := 45;
                    v_setPecks := TRUE;
                    v_pendingPecks := v_pecks + 1;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_goto := 999;
                    v_setError := TRUE;
                    v_pendingError := 140;
                END_IF;
            45:
                IF v_elapsedMs >= 150 THEN
                    v_goto := 50;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_goto := 999;
                    v_setError := TRUE;
                    v_pendingError := 145;
                END_IF;
            50:
                IF HeadTop THEN
                    v_goto := 55;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_goto := 999;
                    v_setError := TRUE;
                    v_pendingError := 150;
                END_IF;
            55:
                IF (v_elapsedMs >= 100) AND (v_depthTarget >= 9.0) THEN
                    v_goto := 70;
                    v_setMachined := TRUE;
                    v_pendingMachined := TRUE;
                ELSIF v_elapsedMs >= 100 THEN
                    v_goto := 40;
                    v_setDepthTarget := TRUE;
                    v_pendingDepthTarget := v_depthTarget + 3.0;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_goto := 999;
                    v_setError := TRUE;
                    v_pendingError := 155;
                END_IF;
            70:
                IF SpindleStopped THEN
                    v_goto := 175;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_goto := 999;
                    v_setError := TRUE;
                    v_pendingError := 170;
                END_IF;
            80:
                IF ClampOpen AND v_rejectLatched THEN
                    v_goto := 91;
                ELSIF ClampOpen AND v_machined AND NOT v_rejectLatched THEN
                    v_goto := 90;
                ELSIF ClampOpen AND NOT v_machined AND NOT v_rejectLatched THEN
                    v_goto := 0;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_goto := 999;
                    v_setError := TRUE;
                    v_pendingError := 180;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_goto := 0;
                END_IF;
            200:
                IF CheckBusy THEN
                    v_goto := 201;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_goto := 999;
                    v_setError := TRUE;
                    v_pendingError := 300;
                END_IF;
            201:
                IF CheckDone AND NOT CheckBusy AND (ToolLengthMm >= 49.8) AND (ToolLengthMm <= 50.2) THEN
                    v_goto := 202;
                    v_setPreChecked := TRUE;
                    v_pendingPreChecked := TRUE;
                ELSIF CheckDone AND NOT CheckBusy THEN
                    v_goto := 202;
                    v_setRejectLatched := TRUE;
                    v_pendingRejectLatched := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_goto := 999;
                    v_setError := TRUE;
                    v_pendingError := 301;
                END_IF;
            202:
                IF NOT CheckDone AND NOT CheckBusy AND CheckClear THEN
                    v_goto := 203;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_goto := 999;
                    v_setError := TRUE;
                    v_pendingError := 302;
                END_IF;
            203:
                IF v_rejectLatched THEN
                    v_goto := 80;
                ELSIF v_preChecked THEN
                    v_goto := 15;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_goto := 999;
                    v_setError := TRUE;
                    v_pendingError := 303;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_goto := 0;
                END_IF;
            15:
                IF (TscPressureBar >= 2.0) AND CoolantFlowOK AND NOT TscPumpStopped THEN
                    v_goto := 20;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_goto := 999;
                    v_setError := TRUE;
                    v_pendingError := 215;
                END_IF;
            175:
                IF TscPumpStopped AND TscPressureBar <= 0.2 THEN
                    v_goto := 176;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_goto := 999;
                    v_setError := TRUE;
                    v_pendingError := 275;
                END_IF;
            176:
                IF v_elapsedMs >= 500 THEN
                    v_goto := 177;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_goto := 999;
                    v_setError := TRUE;
                    v_pendingError := 276;
                END_IF;
            177:
                IF PurgeStopped THEN
                    v_goto := 80;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_goto := 999;
                    v_setError := TRUE;
                    v_pendingError := 277;
                END_IF;
        END_CASE;

        IF v_goto <> v_state THEN
            v_state := v_goto;
            v_elapsedMs := 0;
            IF v_setDepthTarget THEN
                v_depthTarget := v_pendingDepthTarget;
            END_IF;
            IF v_setPecks THEN
                v_pecks := v_pendingPecks;
            END_IF;
            IF v_setMachined THEN
                v_machined := v_pendingMachined;
            END_IF;
            IF v_setRejectLatched THEN
                v_rejectLatched := v_pendingRejectLatched;
            END_IF;
            IF v_setPreChecked THEN
                v_preChecked := v_pendingPreChecked;
            END_IF;
            IF v_setError THEN
                v_error := v_pendingError;
            END_IF;
        END_IF;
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
ClampCloseCmd := ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203));
ClampOpenCmd := (v_state = 80) AND HeadTop AND SpindleStopped AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND TscPumpStopped AND PurgeStopped AND TscPressureBar <= 0.2;
SpindleRun := ((v_state = 20) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55));
FeedDown := (v_state = 40);
FeedUp := (v_state = 50);
CoolantRun := ((v_state = 15) OR (v_state = 20) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70));
TargetDepthMm := v_depthTarget;
PeckCount := v_pecks;
CheckExecute := (v_state = 200) AND HeadTop AND SpindleStopped AND ClampClosed AND WorkpiecePresent;
CheckAck := (v_state = 202);
CheckAbort := (v_state = 999);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
TscPurgeCmd := (v_state = 176);

END_FUNCTION_BLOCK