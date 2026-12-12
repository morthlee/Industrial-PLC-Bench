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
    HeadBottom : BOOL;
    SpindleAtSpeed : BOOL;
    SpindleStopped : BOOL;
    CoolantFlowOK : BOOL;
    CoolantSelected : BOOL;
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
    v_startEdge : BOOL;
    v_useCoolant : BOOL := FALSE;
    v_machined : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_postChecked : BOOL := FALSE;
    v_oldState : DINT;
    fb_edge : User_RiseEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    IF v_state = 999 THEN
        IF ResetCmd AND (SafetyOK AND AirOK AND HeadTop AND NOT HeadBottom AND SpindleStopped AND NOT SpindleAtSpeed AND NOT (ClampClosed AND ClampOpen) AND CheckEnabled AND NOT CheckAlarm AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND TscEnabled AND ThroughHoleTool AND PurgeAirOK AND (TscPressureBar >= 0.0) AND TscPumpStopped AND PurgeStopped AND (TscPressureBar <= 0.2) AND (ToolLengthMm = ToolLengthMm) AND (ToolLengthMm <= 3.4028234663852886e38) AND (ToolLengthMm >= -3.4028234663852886e38) AND (TscPressureBar = TscPressureBar) AND (TscPressureBar <= 3.4028234663852886e38) AND (TscPressureBar >= -3.4028234663852886e38)) THEN
            v_useCoolant := FALSE;
            v_machined := FALSE;
            v_rejectLatched := FALSE;
            v_postChecked := FALSE;
            v_machined := FALSE;
            v_useCoolant := FALSE;
            v_state := 80;
            v_error := 0;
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
            v_error := 10;
        ELSIF SpindleAtSpeed AND SpindleStopped THEN
            v_state := 999;
            v_error := 11;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND (NOT ClampClosed) THEN
            v_state := 999;
            v_error := 12;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND (NOT WorkpiecePresent) THEN
            v_state := 999;
            v_error := 13;
        ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND (NOT SpindleAtSpeed) THEN
            v_state := 999;
            v_error := 14;
        ELSIF ((v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND v_useCoolant AND (NOT CoolantFlowOK) THEN
            v_state := 999;
            v_error := 15;
        ELSIF (NOT CheckEnabled) OR CheckAlarm THEN
            v_state := 999;
            v_error := 60;
        ELSIF CheckBusy AND CheckDone THEN
            v_state := 999;
            v_error := 61;
        ELSIF (v_state = 72) AND (NOT CheckBusy) AND (NOT CheckDone) THEN
            v_state := 999;
            v_error := 62;
        ELSIF CheckBusy AND NOT ((v_state = 71) OR (v_state = 72) OR (v_state = 73)) THEN
            v_state := 999;
            v_error := 63;
        ELSIF CheckDone AND NOT ((v_state = 72) OR (v_state = 73)) THEN
            v_state := 999;
            v_error := 64;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 74)) AND ((NOT CheckClear) OR CheckBusy) THEN
            v_state := 999;
            v_error := 65;
        ELSIF ((v_state = 71) OR (v_state = 72) OR (v_state = 73) OR (v_state = 74)) AND ((NOT HeadTop) OR (NOT SpindleStopped) OR (NOT ClampClosed) OR (NOT WorkpiecePresent)) THEN
            v_state := 999;
            v_error := 66;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 71) OR (v_state = 72) OR (v_state = 73) OR (v_state = 74)) AND (NOT WorkpiecePresent) THEN
            v_state := 999;
            v_error := 67;
        ELSIF ToolLengthMm < 0.0 THEN
            v_state := 999;
            v_error := 68;
        ELSIF (NOT TscEnabled) OR (NOT ThroughHoleTool) THEN
            v_state := 999;
            v_error := 500;
        ELSIF NOT PurgeAirOK THEN
            v_state := 999;
            v_error := 501;
        ELSIF (TscPressureBar < 0.0) OR (TscPressureBar > 8.0) THEN
            v_state := 999;
            v_error := 502;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177)) AND ((NOT HeadTop) OR (NOT SpindleStopped)) THEN
            v_state := 999;
            v_error := 503;
        ELSIF ((v_state = 15) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177)) AND ((NOT ClampClosed) OR (NOT WorkpiecePresent)) THEN
            v_state := 999;
            v_error := 504;
        ELSIF ((v_state = 20) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND ((TscPressureBar < 2.0) OR (NOT CoolantFlowOK) OR TscPumpStopped) THEN
            v_state := 999;
            v_error := 505;
        ELSIF ((v_state = 176) OR (v_state = 177) OR (v_state = 80)) AND ((NOT TscPumpStopped) OR (TscPressureBar > 0.2)) THEN
            v_state := 999;
            v_error := 506;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 175) OR (v_state = 80)) AND (NOT PurgeStopped) THEN
            v_state := 999;
            v_error := 507;
        ELSIF (v_state = 10) AND (NOT WorkpiecePresent) THEN
            v_state := 999;
            v_error := 508;
        ELSIF (v_state = 10) AND (NOT (TscPumpStopped AND PurgeStopped AND (TscPressureBar <= 0.2))) THEN
            v_state := 999;
            v_error := 511;
        ELSIF ((v_state = 15) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177)) AND ((NOT CheckClear) OR CheckBusy OR CheckDone) THEN
            v_state := 999;
            v_error := 509;
        ELSIF ((v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 14) OR (v_state = 71) OR (v_state = 72) OR (v_state = 73) OR (v_state = 74)) AND (NOT (TscPumpStopped AND PurgeStopped AND (TscPressureBar <= 0.2))) THEN
            v_state := 999;
            v_error := 510;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND HeadTop AND SpindleStopped AND ClampOpen AND CheckEnabled AND (NOT CheckAlarm) AND CheckClear AND (NOT CheckBusy) AND (NOT CheckDone) AND TscEnabled AND ThroughHoleTool AND PurgeAirOK AND TscPumpStopped AND PurgeStopped AND (TscPressureBar <= 0.2) THEN
                        v_state := 10;
                        v_useCoolant := TRUE;
                        v_machined := FALSE;
                        v_rejectLatched := FALSE;
                        v_postChecked := FALSE;
                    END_IF;
                10:
                    IF ClampClosed AND WorkpiecePresent AND WorkpiecePresent AND HeadTop AND SpindleStopped THEN
                        v_state := 15;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                15:
                    IF (TscPressureBar >= 2.0) AND CoolantFlowOK AND (NOT TscPumpStopped) THEN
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
                    IF v_elapsedMs >= 500 THEN
                        v_state := 60;
                        v_machined := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 150;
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
                        v_state := 175;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                71:
                    IF CheckBusy THEN
                        v_state := 72;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 171;
                    END_IF;
                72:
                    IF CheckDone AND (NOT CheckBusy) AND (ToolLengthMm >= 49.8) AND (ToolLengthMm <= 50.2) THEN
                        v_state := 73;
                        v_postChecked := TRUE;
                    ELSIF CheckDone AND (NOT CheckBusy) THEN
                        v_state := 73;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 172;
                    END_IF;
                73:
                    IF (NOT CheckDone) AND (NOT CheckBusy) AND CheckClear THEN
                        v_state := 74;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 173;
                    END_IF;
                74:
                    IF v_rejectLatched THEN
                        v_state := 80;
                    ELSIF v_postChecked THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 174;
                    END_IF;
                80:
                    IF ClampOpen AND v_rejectLatched THEN
                        v_state := 91;
                    ELSIF ClampOpen AND v_machined AND (NOT v_rejectLatched) THEN
                        v_state := 90;
                    ELSIF ClampOpen AND (NOT v_machined) AND (NOT v_rejectLatched) THEN
                        v_state := 0;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 180;
                    END_IF;
                90:
                    IF CycleAck AND (NOT WorkpiecePresent) THEN
                        v_state := 0;
                    END_IF;
                91:
                    IF CycleAck AND (NOT WorkpiecePresent) THEN
                        v_state := 0;
                    END_IF;
                175:
                    IF TscPumpStopped AND (TscPressureBar <= 0.2) THEN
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
                        v_state := 71;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 277;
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 71) OR (v_state = 72) OR (v_state = 73) OR (v_state = 74) OR (v_state = 15) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177));
    ClampOpenCmd := (v_state = 80) AND HeadTop AND SpindleStopped AND CheckClear AND (NOT CheckBusy) AND (NOT CheckDone) AND TscPumpStopped AND PurgeStopped AND (TscPressureBar <= 0.2);
    SpindleRun := ((v_state = 20) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60));
    FeedDown := (v_state = 40);
    FeedUp := (v_state = 60);
    CoolantRun := ((v_state = 15) OR (v_state = 20) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70));
    CheckExecute := (v_state = 71) AND HeadTop AND SpindleStopped AND ClampClosed AND WorkpiecePresent;
    CheckAck := (v_state = 73);
    CheckAbort := (v_state = 999);
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    TscPurgeCmd := (v_state = 176);
END_FUNCTION_BLOCK