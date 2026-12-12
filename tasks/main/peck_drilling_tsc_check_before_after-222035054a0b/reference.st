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
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_depthTarget : REAL := 0.0;
    v_pecks : DINT := 0;
    v_machined : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_preChecked : BOOL := FALSE;
    v_postChecked : BOOL := FALSE;
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    v_resetGuard : BOOL := FALSE;
    v_faultFound : BOOL := FALSE;
    v_faultCode : DINT := 0;
    v_transitionFound : BOOL := FALSE;
    v_gotoState : DINT := 0;
    v_setDepthTarget : REAL := 0.0;
    v_setPecks : DINT := 0;
    v_setMachined : BOOL := FALSE;
    v_setRejectLatched : BOOL := FALSE;
    v_setPreChecked : BOOL := FALSE;
    v_setPostChecked : BOOL := FALSE;
    v_hasSetDepthTarget : BOOL := FALSE;
    v_hasSetPecks : BOOL := FALSE;
    v_hasSetMachined : BOOL := FALSE;
    v_hasSetRejectLatched : BOOL := FALSE;
    v_hasSetPreChecked : BOOL := FALSE;
    v_hasSetPostChecked : BOOL := FALSE;
    v_hasSetError : BOOL := FALSE;
    v_setError : DINT := 0;
    v_realMax : REAL := 3.4028234663852886e38;
    v_realMin : REAL := -3.4028234663852886e38;
    fb_edge : User_RisingEdge;
END_VAR

v_realMax := 3.4028234663852886e38;
v_realMin := -3.4028234663852886e38;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

v_faultFound := FALSE;
v_faultCode := 0;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND HeadTop AND SpindleStopped AND NOT SpindleAtSpeed AND AxisReady AND NOT AxisAlarm AND (PositionMm >= -0.1) AND (PositionMm <= 0.1) AND CheckEnabled AND NOT CheckAlarm AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND TscEnabled AND ThroughHoleTool AND PurgeAirOK AND (TscPressureBar >= 0.0) AND TscPumpStopped AND PurgeStopped AND (TscPressureBar <= 0.2)) AND (PositionMm = PositionMm AND (PositionMm <= v_realMax) AND (PositionMm >= v_realMin)) AND (ToolLengthMm = ToolLengthMm AND (ToolLengthMm <= v_realMax) AND (ToolLengthMm >= v_realMin)) AND (TscPressureBar = TscPressureBar AND (TscPressureBar <= v_realMax) AND (TscPressureBar >= v_realMin));
    IF ResetCmd AND v_resetGuard THEN
        v_depthTarget := 0.0;
        v_pecks := 0;
        v_machined := FALSE;
        v_rejectLatched := FALSE;
        v_preChecked := FALSE;
        v_postChecked := FALSE;
        v_error := 0;
        v_state := 0;
        v_elapsedMs := 0;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_faultFound := TRUE;
        v_faultCode := 1;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faultFound := TRUE;
        v_faultCode := 2;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faultFound := TRUE;
        v_faultCode := 3;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_faultFound := TRUE;
        v_faultCode := 4;
    ELSIF NOT (PositionMm = PositionMm AND (PositionMm <= v_realMax) AND (PositionMm >= v_realMin)) THEN
        v_faultFound := TRUE;
        v_faultCode := 900;
    ELSIF NOT (ToolLengthMm = ToolLengthMm AND (ToolLengthMm <= v_realMax) AND (ToolLengthMm >= v_realMin)) THEN
        v_faultFound := TRUE;
        v_faultCode := 901;
    ELSIF NOT (TscPressureBar = TscPressureBar AND (TscPressureBar <= v_realMax) AND (TscPressureBar >= v_realMin)) THEN
        v_faultFound := TRUE;
        v_faultCode := 902;
    ELSIF NOT AirOK THEN
        v_faultFound := TRUE;
        v_faultCode := 5;
    ELSIF ClampClosed AND ClampOpen THEN
        v_faultFound := TRUE;
        v_faultCode := 6;
    ELSIF AxisAlarm OR (((v_state <> 0) AND (v_state <> 90) AND (v_state <> 999)) AND NOT AxisReady) THEN
        v_faultFound := TRUE;
        v_faultCode := 50;
    ELSIF (PositionMm < -0.1) OR (PositionMm > 9.5) THEN
        v_faultFound := TRUE;
        v_faultCode := 51;
    ELSIF HeadTop AND (PositionMm > 0.1) THEN
        v_faultFound := TRUE;
        v_faultCode := 52;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70)) AND NOT ClampClosed THEN
        v_faultFound := TRUE;
        v_faultCode := 58;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70)) AND NOT WorkpiecePresent THEN
        v_faultFound := TRUE;
        v_faultCode := 59;
    ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT SpindleAtSpeed THEN
        v_faultFound := TRUE;
        v_faultCode := 60;
    ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND (v_state <> 30) AND NOT CoolantFlowOK THEN
        v_faultFound := TRUE;
        v_faultCode := 61;
    ELSIF SpindleAtSpeed AND SpindleStopped THEN
        v_faultFound := TRUE;
        v_faultCode := 62;
    ELSIF NOT CheckEnabled OR CheckAlarm THEN
        v_faultFound := TRUE;
        v_faultCode := 400;
    ELSIF CheckBusy AND CheckDone THEN
        v_faultFound := TRUE;
        v_faultCode := 401;
    ELSIF ((v_state = 201) OR (v_state = 211)) AND NOT CheckBusy AND NOT CheckDone THEN
        v_faultFound := TRUE;
        v_faultCode := 402;
    ELSIF CheckBusy AND NOT ((v_state = 200) OR (v_state = 210) OR (v_state = 201) OR (v_state = 211) OR (v_state = 202) OR (v_state = 212)) THEN
        v_faultFound := TRUE;
        v_faultCode := 403;
    ELSIF CheckDone AND NOT ((v_state = 201) OR (v_state = 211) OR (v_state = 202) OR (v_state = 212)) THEN
        v_faultFound := TRUE;
        v_faultCode := 404;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70) OR (v_state = 80) OR (v_state = 203) OR (v_state = 213)) AND (NOT CheckClear OR CheckBusy) THEN
        v_faultFound := TRUE;
        v_faultCode := 405;
    ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND (NOT HeadTop OR NOT SpindleStopped OR NOT ClampClosed OR NOT WorkpiecePresent) THEN
        v_faultFound := TRUE;
        v_faultCode := 406;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND NOT WorkpiecePresent THEN
        v_faultFound := TRUE;
        v_faultCode := 407;
    ELSIF ToolLengthMm < 0.0 THEN
        v_faultFound := TRUE;
        v_faultCode := 408;
    ELSIF NOT TscEnabled OR NOT ThroughHoleTool THEN
        v_faultFound := TRUE;
        v_faultCode := 500;
    ELSIF NOT PurgeAirOK THEN
        v_faultFound := TRUE;
        v_faultCode := 501;
    ELSIF (TscPressureBar < 0.0) OR (TscPressureBar > 8.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 502;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177)) AND (NOT HeadTop OR NOT SpindleStopped) THEN
        v_faultFound := TRUE;
        v_faultCode := 503;
    ELSIF ((v_state = 15) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177)) AND (NOT ClampClosed OR NOT WorkpiecePresent) THEN
        v_faultFound := TRUE;
        v_faultCode := 504;
    ELSIF ((v_state = 20) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70)) AND ((TscPressureBar < 2.0) OR NOT CoolantFlowOK OR TscPumpStopped) THEN
        v_faultFound := TRUE;
        v_faultCode := 505;
    ELSIF ((v_state = 10) OR (v_state = 176) OR (v_state = 177) OR (v_state = 80) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND (NOT TscPumpStopped OR TscPressureBar > 0.2) THEN
        v_faultFound := TRUE;
        v_faultCode := 506;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70) OR (v_state = 80) OR (v_state = 175) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND NOT PurgeStopped THEN
        v_faultFound := TRUE;
        v_faultCode := 507;
    ELSIF v_state = 10 AND NOT WorkpiecePresent THEN
        v_faultFound := TRUE;
        v_faultCode := 508;
    ELSIF ((v_state = 15) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177)) AND (NOT CheckClear OR CheckBusy OR CheckDone) THEN
        v_faultFound := TRUE;
        v_faultCode := 510;
    END_IF;

    IF v_faultFound THEN
        v_state := 999;
        v_error := v_faultCode;
    ELSE
        v_transitionFound := FALSE;
        v_gotoState := v_state;
        v_hasSetDepthTarget := FALSE;
        v_setDepthTarget := v_depthTarget;
        v_hasSetPecks := FALSE;
        v_setPecks := v_pecks;
        v_hasSetMachined := FALSE;
        v_setMachined := v_machined;
        v_hasSetRejectLatched := FALSE;
        v_setRejectLatched := v_rejectLatched;
        v_hasSetPreChecked := FALSE;
        v_setPreChecked := v_preChecked;
        v_hasSetPostChecked := FALSE;
        v_setPostChecked := v_postChecked;
        v_hasSetError := FALSE;
        v_setError := v_error;

        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND HeadTop AND SpindleStopped AND AxisReady AND NOT AxisAlarm AND CheckEnabled AND NOT CheckAlarm AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND TscEnabled AND ThroughHoleTool AND PurgeAirOK AND TscPumpStopped AND PurgeStopped AND TscPressureBar <= 0.2 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 10;
                    v_hasSetDepthTarget := TRUE;
                    v_setDepthTarget := 3.0;
                    v_hasSetPecks := TRUE;
                    v_setPecks := 0;
                    v_hasSetMachined := TRUE;
                    v_setMachined := FALSE;
                    v_hasSetRejectLatched := TRUE;
                    v_setRejectLatched := FALSE;
                    v_hasSetPreChecked := TRUE;
                    v_setPreChecked := FALSE;
                    v_hasSetPostChecked := TRUE;
                    v_setPostChecked := FALSE;
                END_IF;
            10:
                IF ClampClosed AND WorkpiecePresent AND WorkpiecePresent AND HeadTop AND SpindleStopped THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 200;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 999;
                    v_hasSetError := TRUE;
                    v_setError := 110;
                END_IF;
            20:
                IF SpindleAtSpeed THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 40;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 999;
                    v_hasSetError := TRUE;
                    v_setError := 120;
                END_IF;
            40:
                IF PositionMm >= v_depthTarget THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 45;
                    v_hasSetPecks := TRUE;
                    v_setPecks := v_pecks + 1;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 999;
                    v_hasSetError := TRUE;
                    v_setError := 140;
                END_IF;
            45:
                IF v_elapsedMs >= 150 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 50;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 999;
                    v_hasSetError := TRUE;
                    v_setError := 145;
                END_IF;
            50:
                IF HeadTop THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 55;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 999;
                    v_hasSetError := TRUE;
                    v_setError := 150;
                END_IF;
            55:
                IF v_elapsedMs >= 100 AND v_depthTarget >= 9.0 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 70;
                    v_hasSetMachined := TRUE;
                    v_setMachined := TRUE;
                ELSIF v_elapsedMs >= 100 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 40;
                    v_hasSetDepthTarget := TRUE;
                    v_setDepthTarget := v_depthTarget + 3.0;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 999;
                    v_hasSetError := TRUE;
                    v_setError := 155;
                END_IF;
            70:
                IF SpindleStopped THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 175;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 999;
                    v_hasSetError := TRUE;
                    v_setError := 170;
                END_IF;
            80:
                IF ClampOpen AND v_rejectLatched THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 91;
                ELSIF ClampOpen AND v_machined AND NOT v_rejectLatched THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 90;
                ELSIF ClampOpen AND NOT v_machined AND NOT v_rejectLatched THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 0;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 999;
                    v_hasSetError := TRUE;
                    v_setError := 180;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 0;
                END_IF;
            200:
                IF CheckBusy THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 201;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 999;
                    v_hasSetError := TRUE;
                    v_setError := 300;
                END_IF;
            201:
                IF CheckDone AND NOT CheckBusy AND ToolLengthMm >= 49.8 AND ToolLengthMm <= 50.2 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 202;
                    v_hasSetPreChecked := TRUE;
                    v_setPreChecked := TRUE;
                ELSIF CheckDone AND NOT CheckBusy THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 202;
                    v_hasSetRejectLatched := TRUE;
                    v_setRejectLatched := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 999;
                    v_hasSetError := TRUE;
                    v_setError := 301;
                END_IF;
            202:
                IF NOT CheckDone AND NOT CheckBusy AND CheckClear THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 203;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 999;
                    v_hasSetError := TRUE;
                    v_setError := 302;
                END_IF;
            203:
                IF v_rejectLatched THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 80;
                ELSIF v_preChecked THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 15;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 999;
                    v_hasSetError := TRUE;
                    v_setError := 303;
                END_IF;
            210:
                IF CheckBusy THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 211;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 999;
                    v_hasSetError := TRUE;
                    v_setError := 310;
                END_IF;
            211:
                IF CheckDone AND NOT CheckBusy AND ToolLengthMm >= 49.8 AND ToolLengthMm <= 50.2 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 212;
                    v_hasSetPostChecked := TRUE;
                    v_setPostChecked := TRUE;
                ELSIF CheckDone AND NOT CheckBusy THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 212;
                    v_hasSetRejectLatched := TRUE;
                    v_setRejectLatched := TRUE;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 999;
                    v_hasSetError := TRUE;
                    v_setError := 311;
                END_IF;
            212:
                IF NOT CheckDone AND NOT CheckBusy AND CheckClear THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 213;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 999;
                    v_hasSetError := TRUE;
                    v_setError := 312;
                END_IF;
            213:
                IF v_rejectLatched THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 80;
                ELSIF v_postChecked THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 80;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 999;
                    v_hasSetError := TRUE;
                    v_setError := 313;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 0;
                END_IF;
            15:
                IF TscPressureBar >= 2.0 AND CoolantFlowOK AND NOT TscPumpStopped THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 20;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 999;
                    v_hasSetError := TRUE;
                    v_setError := 215;
                END_IF;
            175:
                IF TscPumpStopped AND TscPressureBar <= 0.2 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 176;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 999;
                    v_hasSetError := TRUE;
                    v_setError := 275;
                END_IF;
            176:
                IF v_elapsedMs >= 500 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 177;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 999;
                    v_hasSetError := TRUE;
                    v_setError := 276;
                END_IF;
            177:
                IF PurgeStopped THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 210;
                ELSIF v_elapsedMs >= 3000 THEN
                    v_transitionFound := TRUE;
                    v_gotoState := 999;
                    v_hasSetError := TRUE;
                    v_setError := 277;
                END_IF;
        END_CASE;

        IF v_transitionFound THEN
            v_state := v_gotoState;
            IF v_hasSetDepthTarget THEN
                v_depthTarget := v_setDepthTarget;
            END_IF;
            IF v_hasSetPecks THEN
                v_pecks := v_setPecks;
            END_IF;
            IF v_hasSetMachined THEN
                v_machined := v_setMachined;
            END_IF;
            IF v_hasSetRejectLatched THEN
                v_rejectLatched := v_setRejectLatched;
            END_IF;
            IF v_hasSetPreChecked THEN
                v_preChecked := v_setPreChecked;
            END_IF;
            IF v_hasSetPostChecked THEN
                v_postChecked := v_setPostChecked;
            END_IF;
            IF v_hasSetError THEN
                v_error := v_setError;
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
ClampCloseCmd := ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213));
ClampOpenCmd := (v_state = 80) AND HeadTop AND SpindleStopped AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND TscPumpStopped AND PurgeStopped AND TscPressureBar <= 0.2;
SpindleRun := ((v_state = 20) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55));
FeedDown := (v_state = 40);
FeedUp := (v_state = 50);
CoolantRun := ((v_state = 15) OR (v_state = 20) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70));
TargetDepthMm := v_depthTarget;
PeckCount := v_pecks;
CheckExecute := ((v_state = 200) OR (v_state = 210)) AND HeadTop AND SpindleStopped AND ClampClosed AND WorkpiecePresent;
CheckAck := ((v_state = 202) OR (v_state = 212));
CheckAbort := (v_state = 999);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
TscPurgeCmd := (v_state = 176);

END_FUNCTION_BLOCK