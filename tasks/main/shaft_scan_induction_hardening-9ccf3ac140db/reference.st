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
    ShaftLocated : BOOL;
    CentersQualified : BOOL;
    MaterialQualified : BOOL;
    RecipeQualified : BOOL;
    CoilQualified : BOOL;
    QuenchQualified : BOOL;
    CalibrationValid : BOOL;
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    UnitReady : BOOL;
    UnitBusy : BOOL;
    UnitDone : BOOL;
    UnitAlarm : BOOL;
    RecordComplete : BOOL;
    RecordAccepted : BOOL;
    CoverageComplete : BOOL;
    RFActive : BOOL;
    RFOffVerified : BOOL;
    CoilCoolingOK : BOOL;
    QuenchFlowOK : BOOL;
    QuenchOffVerified : BOOL;
    PartTempValid : BOOL;
    AtScanStart : BOOL;
    ScanHome : BOOL;
    ScanStopped : BOOL;
    RotationStopped : BOOL;
    ToolClear : BOOL;
    ContainmentOK : BOOL;
    HandlingPermission : BOOL;
    ResultStep : DINT;
    ResultRecipe : DINT;
    PartTempC : REAL;
    CoilFlowLpm : REAL;
    QuenchFlowLpm : REAL;
    RotationRpm : REAL;
    LiveScanSpeedMmS : REAL;
    RecordMinTempC : REAL;
    RecordMaxTempC : REAL;
    RecordScanLengthMm : REAL;
    RecordMinQuenchLpm : REAL;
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
    UnitExecute : BOOL;
    UnitAck : BOOL;
    UnitAbort : BOOL;
    RFPermit : BOOL;
    QuenchDemand : BOOL;
    ProcessOK : BOOL;
    ProcessNOK : BOOL;
    Quarantine : BOOL;
    UnloadPermit : BOOL;
    RequestedStep : DINT;
    RequestedRecipe : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_recovered : BOOL;
    v_faulted : BOOL;
    v_faultCode : DINT;
    v_newState : DINT;
    v_newRetained : BOOL;
    v_newPrepStarted : BOOL;
    v_newPrepSeen : BOOL;
    v_newPrepGood : BOOL;
    v_newPrepCleared : BOOL;
    v_newHeatStarted : BOOL;
    v_newHeatSeen : BOOL;
    v_newHeatGood : BOOL;
    v_newHeatCleared : BOOL;
    v_newReturnStarted : BOOL;
    v_newReturnSeen : BOOL;
    v_newReturnCleared : BOOL;
    v_newReleaseVerified : BOOL;
    v_newRejectLatched : BOOL;
    v_retained : BOOL;
    v_prepStarted : BOOL;
    v_prepSeen : BOOL;
    v_prepGood : BOOL;
    v_prepCleared : BOOL;
    v_heatStarted : BOOL;
    v_heatSeen : BOOL;
    v_heatGood : BOOL;
    v_heatCleared : BOOL;
    v_returnStarted : BOOL;
    v_returnSeen : BOOL;
    v_returnCleared : BOOL;
    v_releaseVerified : BOOL;
    v_rejectLatched : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

v_recovered := FALSE;
v_faulted := FALSE;
v_faultCode := 0;

v_newState := v_state;
v_newRetained := v_retained;
v_newPrepStarted := v_prepStarted;
v_newPrepSeen := v_prepSeen;
v_newPrepGood := v_prepGood;
v_newPrepCleared := v_prepCleared;
v_newHeatStarted := v_heatStarted;
v_newHeatSeen := v_heatSeen;
v_newHeatGood := v_heatGood;
v_newHeatCleared := v_heatCleared;
v_newReturnStarted := v_returnStarted;
v_newReturnSeen := v_returnSeen;
v_newReturnCleared := v_returnCleared;
v_newReleaseVerified := v_releaseVerified;
v_newRejectLatched := v_rejectLatched;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND RFOffVerified AND NOT RFActive AND PartTempValid AND PartTempC >= -40.0 AND PartTempC <= 60.0 AND ScanHome AND ScanStopped AND RotationStopped AND RotationRpm = 0.0 AND LiveScanSpeedMmS = 0.0 AND ToolClear AND QuenchOffVerified AND QuenchFlowLpm = 0.0) AND (PartTempC = PartTempC AND PartTempC <= 3.4028234663852886e38 AND PartTempC >= -3.4028234663852886e38) AND (CoilFlowLpm = CoilFlowLpm AND CoilFlowLpm <= 3.4028234663852886e38 AND CoilFlowLpm >= -3.4028234663852886e38) AND (QuenchFlowLpm = QuenchFlowLpm AND QuenchFlowLpm <= 3.4028234663852886e38 AND QuenchFlowLpm >= -3.4028234663852886e38) AND (RotationRpm = RotationRpm AND RotationRpm <= 3.4028234663852886e38 AND RotationRpm >= -3.4028234663852886e38) AND (LiveScanSpeedMmS = LiveScanSpeedMmS AND LiveScanSpeedMmS <= 3.4028234663852886e38 AND LiveScanSpeedMmS >= -3.4028234663852886e38) AND (RecordMinTempC = RecordMinTempC AND RecordMinTempC <= 3.4028234663852886e38 AND RecordMinTempC >= -3.4028234663852886e38) AND (RecordMaxTempC = RecordMaxTempC AND RecordMaxTempC <= 3.4028234663852886e38 AND RecordMaxTempC >= -3.4028234663852886e38) AND (RecordScanLengthMm = RecordScanLengthMm AND RecordScanLengthMm <= 3.4028234663852886e38 AND RecordScanLengthMm >= -3.4028234663852886e38) AND (RecordMinQuenchLpm = RecordMinQuenchLpm AND RecordMinQuenchLpm <= 3.4028234663852886e38 AND RecordMinQuenchLpm >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_recovered := TRUE;
        v_newState := 0;
        v_newRetained := FALSE;
        v_newPrepStarted := FALSE;
        v_newPrepSeen := FALSE;
        v_newPrepGood := FALSE;
        v_newPrepCleared := FALSE;
        v_newHeatStarted := FALSE;
        v_newHeatSeen := FALSE;
        v_newHeatGood := FALSE;
        v_newHeatCleared := FALSE;
        v_newReturnStarted := FALSE;
        v_newReturnSeen := FALSE;
        v_newReturnCleared := FALSE;
        v_newReleaseVerified := FALSE;
        v_newRejectLatched := FALSE;
        v_error := 0;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_faulted := TRUE;
        v_faultCode := 1;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faulted := TRUE;
        v_faultCode := 2;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faulted := TRUE;
        v_faultCode := 3;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_faulted := TRUE;
        v_faultCode := 4;
    ELSIF NOT (PartTempC = PartTempC AND PartTempC <= 3.4028234663852886e38 AND PartTempC >= -3.4028234663852886e38) THEN
        v_faulted := TRUE;
        v_faultCode := 900;
    ELSIF NOT (CoilFlowLpm = CoilFlowLpm AND CoilFlowLpm <= 3.4028234663852886e38 AND CoilFlowLpm >= -3.4028234663852886e38) THEN
        v_faulted := TRUE;
        v_faultCode := 901;
    ELSIF NOT (QuenchFlowLpm = QuenchFlowLpm AND QuenchFlowLpm <= 3.4028234663852886e38 AND QuenchFlowLpm >= -3.4028234663852886e38) THEN
        v_faulted := TRUE;
        v_faultCode := 902;
    ELSIF NOT (RotationRpm = RotationRpm AND RotationRpm <= 3.4028234663852886e38 AND RotationRpm >= -3.4028234663852886e38) THEN
        v_faulted := TRUE;
        v_faultCode := 903;
    ELSIF NOT (LiveScanSpeedMmS = LiveScanSpeedMmS AND LiveScanSpeedMmS <= 3.4028234663852886e38 AND LiveScanSpeedMmS >= -3.4028234663852886e38) THEN
        v_faulted := TRUE;
        v_faultCode := 904;
    ELSIF NOT (RecordMinTempC = RecordMinTempC AND RecordMinTempC <= 3.4028234663852886e38 AND RecordMinTempC >= -3.4028234663852886e38) THEN
        v_faulted := TRUE;
        v_faultCode := 905;
    ELSIF NOT (RecordMaxTempC = RecordMaxTempC AND RecordMaxTempC <= 3.4028234663852886e38 AND RecordMaxTempC >= -3.4028234663852886e38) THEN
        v_faulted := TRUE;
        v_faultCode := 906;
    ELSIF NOT (RecordScanLengthMm = RecordScanLengthMm AND RecordScanLengthMm <= 3.4028234663852886e38 AND RecordScanLengthMm >= -3.4028234663852886e38) THEN
        v_faulted := TRUE;
        v_faultCode := 907;
    ELSIF NOT (RecordMinQuenchLpm = RecordMinQuenchLpm AND RecordMinQuenchLpm <= 3.4028234663852886e38 AND RecordMinQuenchLpm >= -3.4028234663852886e38) THEN
        v_faulted := TRUE;
        v_faultCode := 908;
    ELSIF UnitAlarm THEN
        v_faulted := TRUE;
        v_faultCode := 5;
    ELSIF ((ClampOpen AND ClampClosed) OR (UnitBusy AND UnitDone) OR (RFActive AND RFOffVerified)) THEN
        v_faulted := TRUE;
        v_faultCode := 6;
    ELSIF (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75)) AND (NOT WorkpiecePresent OR NOT (ShaftLocated AND CentersQualified AND MaterialQualified AND RecipeQualified AND CoilQualified AND QuenchQualified AND CalibrationValid AND ContainmentOK))) THEN
        v_faulted := TRUE;
        v_faultCode := 7;
    ELSIF (((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen)) THEN
        v_faulted := TRUE;
        v_faultCode := 8;
    ELSIF UnitBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70)) THEN
        v_faulted := TRUE;
        v_faultCode := 9;
    ELSIF UnitDone AND ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 65) AND (v_state <> 70)) THEN
        v_faulted := TRUE;
        v_faultCode := 10;
    ELSIF ((v_state = 25) OR (v_state = 45) OR (v_state = 65)) AND NOT UnitBusy AND NOT UnitDone THEN
        v_faulted := TRUE;
        v_faultCode := 11;
    ELSIF UnitDone AND (NOT RecordComplete OR ResultRecipe <> 65) THEN
        v_faulted := TRUE;
        v_faultCode := 12;
    ELSIF UnitDone AND ((((v_state = 25) OR (v_state = 30)) AND ResultStep <> 1) OR (((v_state = 45) OR (v_state = 50)) AND ResultStep <> 2) OR (((v_state = 65) OR (v_state = 70)) AND ResultStep <> 3)) THEN
        v_faulted := TRUE;
        v_faultCode := 13;
    ELSIF ((v_state = 45) OR (v_state = 50)) AND UnitDone AND NOT CoverageComplete THEN
        v_faulted := TRUE;
        v_faultCode := 14;
    ELSIF ((v_state = 65) OR (v_state = 70)) AND UnitDone AND NOT RecordAccepted THEN
        v_faulted := TRUE;
        v_faultCode := 15;
    ELSIF ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
        v_faulted := TRUE;
        v_faultCode := 16;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND NOT (RFOffVerified AND NOT RFActive AND PartTempValid AND PartTempC >= -40.0 AND PartTempC <= 60.0 AND ScanHome AND ScanStopped AND RotationStopped AND RotationRpm = 0.0 AND LiveScanSpeedMmS = 0.0 AND ToolClear AND QuenchOffVerified AND QuenchFlowLpm = 0.0) THEN
        v_faulted := TRUE;
        v_faultCode := 17;
    ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT v_rejectLatched AND (NOT (CoilCoolingOK AND CoilFlowLpm >= 6.0) OR NOT (QuenchFlowOK AND QuenchFlowLpm >= 10.0) OR NOT (NOT RotationStopped AND RotationRpm >= 190.0 AND RotationRpm <= 210.0)) THEN
        v_faulted := TRUE;
        v_faultCode := 18;
    ELSIF (v_state = 40) AND NOT UnitBusy AND NOT AtScanStart THEN
        v_faulted := TRUE;
        v_faultCode := 19;
    ELSIF (v_state = 45) AND UnitBusy AND RFActive AND (LiveScanSpeedMmS < 18.0 OR LiveScanSpeedMmS > 22.0) THEN
        v_faulted := TRUE;
        v_faultCode := 20;
    ELSIF RFActive AND ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 55) AND (v_state <> 999)) THEN
        v_faulted := TRUE;
        v_faultCode := 21;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75)) AND (NOT PartTempValid OR NOT (CoilCoolingOK AND CoilFlowLpm >= 6.0)) THEN
        v_faulted := TRUE;
        v_faultCode := 22;
    ELSIF ((v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) AND PartTempC > 60.0 AND NOT (QuenchFlowOK AND QuenchFlowLpm >= 10.0) THEN
        v_faulted := TRUE;
        v_faultCode := 23;
    ELSIF (PartTempC < -40.0 OR PartTempC > 950.0 OR CoilFlowLpm < 0.0 OR CoilFlowLpm > 100.0 OR QuenchFlowLpm < 0.0 OR QuenchFlowLpm > 100.0 OR RotationRpm < 0.0 OR RotationRpm > 300.0 OR LiveScanSpeedMmS < -30.0 OR LiveScanSpeedMmS > 30.0) THEN
        v_faulted := TRUE;
        v_faultCode := 24;
    ELSIF (RecordMinTempC < -40.0 OR RecordMaxTempC > 950.0 OR RecordMinTempC > RecordMaxTempC OR RecordScanLengthMm < 0.0 OR RecordScanLengthMm > 100.0 OR RecordMinQuenchLpm < 0.0 OR RecordMinQuenchLpm > 100.0) THEN
        v_faulted := TRUE;
        v_faultCode := 25;
    END_IF;

    IF v_faulted THEN
        v_newState := 999;
        v_error := v_faultCode;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND ShaftLocated AND CentersQualified AND MaterialQualified AND RecipeQualified AND CoilQualified AND QuenchQualified AND CalibrationValid AND ContainmentOK AND ClampOpen AND NOT ClampClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND RFOffVerified AND NOT RFActive AND PartTempValid AND PartTempC >= -40.0 AND PartTempC <= 60.0 AND ScanHome AND ScanStopped AND RotationStopped AND RotationRpm = 0.0 AND LiveScanSpeedMmS = 0.0 AND ToolClear AND QuenchOffVerified AND QuenchFlowLpm = 0.0 AND CoilCoolingOK AND CoilFlowLpm >= 6.0 THEN
                    v_newState := 10;
                    v_newRetained := FALSE;
                    v_newPrepStarted := FALSE;
                    v_newPrepSeen := FALSE;
                    v_newPrepGood := FALSE;
                    v_newPrepCleared := FALSE;
                    v_newHeatStarted := FALSE;
                    v_newHeatSeen := FALSE;
                    v_newHeatGood := FALSE;
                    v_newHeatCleared := FALSE;
                    v_newReturnStarted := FALSE;
                    v_newReturnSeen := FALSE;
                    v_newReturnCleared := FALSE;
                    v_newReleaseVerified := FALSE;
                    v_newRejectLatched := FALSE;
                END_IF;
            10:
                IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                    v_newState := 20;
                    v_newRetained := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 110;
                END_IF;
            20:
                IF UnitBusy THEN
                    v_newState := 25;
                    v_newPrepStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 120;
                END_IF;
            25:
                IF UnitDone AND NOT UnitBusy AND RecordAccepted THEN
                    v_newState := 30;
                    v_newPrepSeen := TRUE;
                    v_newPrepGood := TRUE;
                ELSIF UnitDone AND NOT UnitBusy THEN
                    v_newState := 30;
                    v_newPrepSeen := TRUE;
                    v_newRejectLatched := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 125;
                END_IF;
            30:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_newState := 35;
                    v_newPrepCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 130;
                END_IF;
            35:
                IF RFOffVerified AND NOT RFActive AND v_rejectLatched THEN
                    v_newState := 60;
                ELSIF AtScanStart AND ScanStopped AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ShaftLocated AND CentersQualified AND MaterialQualified AND RecipeQualified AND CoilQualified AND QuenchQualified AND CalibrationValid AND ContainmentOK AND CoilCoolingOK AND CoilFlowLpm >= 6.0 AND QuenchFlowOK AND QuenchFlowLpm >= 10.0 AND NOT RotationStopped AND RotationRpm >= 190.0 AND RotationRpm <= 210.0 AND PartTempValid AND PartTempC <= 950.0 AND RFOffVerified AND NOT RFActive AND v_prepGood AND NOT v_rejectLatched THEN
                    v_newState := 40;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 135;
                END_IF;
            40:
                IF UnitBusy THEN
                    v_newState := 45;
                    v_newHeatStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 140;
                END_IF;
            45:
                IF UnitDone AND NOT UnitBusy AND RecordAccepted AND RecordMinTempC >= 800.0 AND RecordMaxTempC <= 900.0 AND RecordMinTempC <= RecordMaxTempC AND RecordScanLengthMm >= 19.9 AND RecordScanLengthMm <= 20.1 AND RecordMinQuenchLpm >= 10.0 THEN
                    v_newState := 50;
                    v_newHeatSeen := TRUE;
                    v_newHeatGood := TRUE;
                ELSIF UnitDone AND NOT UnitBusy THEN
                    v_newState := 50;
                    v_newHeatSeen := TRUE;
                    v_newRejectLatched := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 145;
                END_IF;
            50:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_newState := 55;
                    v_newHeatCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 150;
                END_IF;
            55:
                IF RFOffVerified AND NOT RFActive THEN
                    v_newState := 60;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 155;
                END_IF;
            60:
                IF UnitBusy THEN
                    v_newState := 65;
                    v_newReturnStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 160;
                END_IF;
            65:
                IF UnitDone AND NOT UnitBusy AND RecordAccepted THEN
                    v_newState := 70;
                    v_newReturnSeen := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 165;
                END_IF;
            70:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_newState := 72;
                    v_newReturnCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 170;
                END_IF;
            72:
                IF RFOffVerified AND NOT RFActive AND PartTempValid AND PartTempC >= -40.0 AND PartTempC <= 60.0 AND ScanHome AND ScanStopped AND RotationStopped AND RotationRpm = 0.0 AND LiveScanSpeedMmS = 0.0 AND ToolClear AND QuenchOffVerified AND QuenchFlowLpm = 0.0 THEN
                    v_newState := 75;
                    v_newReleaseVerified := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 172;
                END_IF;
            75:
                IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
                    v_newState := 91;
                    v_newRetained := FALSE;
                ELSIF ClampOpen AND NOT ClampClosed AND v_heatGood AND NOT v_rejectLatched THEN
                    v_newState := 90;
                    v_newRetained := FALSE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 175;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_newState := 0;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_newState := 0;
                END_IF;
        END_CASE;
    END_IF;
END_IF;

v_state := v_newState;
v_retained := v_newRetained;
v_prepStarted := v_newPrepStarted;
v_prepSeen := v_newPrepSeen;
v_prepGood := v_newPrepGood;
v_prepCleared := v_newPrepCleared;
v_heatStarted := v_newHeatStarted;
v_heatSeen := v_newHeatSeen;
v_heatGood := v_newHeatGood;
v_heatCleared := v_newHeatCleared;
v_returnStarted := v_newReturnStarted;
v_returnSeen := v_newReturnSeen;
v_returnCleared := v_newReturnCleared;
v_releaseVerified := v_newReleaseVerified;
v_rejectLatched := v_newRejectLatched;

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
ClampCloseCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72)) OR ((v_state = 999) AND v_retained AND NOT ClampOpen));
ClampOpenCmd := (v_state = 75) AND RFOffVerified AND NOT RFActive AND PartTempValid AND PartTempC >= -40.0 AND PartTempC <= 60.0 AND ScanHome AND ScanStopped AND RotationStopped AND RotationRpm = 0.0 AND LiveScanSpeedMmS = 0.0 AND ToolClear AND QuenchOffVerified AND QuenchFlowLpm = 0.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND HandlingPermission;
UnitExecute := (((v_state = 20) OR (v_state = 40) OR (v_state = 60)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ShaftLocated AND CentersQualified AND MaterialQualified AND RecipeQualified AND CoilQualified AND QuenchQualified AND CalibrationValid AND ContainmentOK AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND RFOffVerified AND NOT RFActive AND ((v_state <> 20) OR (RFOffVerified AND NOT RFActive AND PartTempValid AND PartTempC >= -40.0 AND PartTempC <= 60.0 AND ScanHome AND ScanStopped AND RotationStopped AND RotationRpm = 0.0 AND LiveScanSpeedMmS = 0.0 AND ToolClear AND QuenchOffVerified AND QuenchFlowLpm = 0.0)) AND ((v_state <> 40) OR (AtScanStart AND ScanStopped AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ShaftLocated AND CentersQualified AND MaterialQualified AND RecipeQualified AND CoilQualified AND QuenchQualified AND CalibrationValid AND ContainmentOK AND CoilCoolingOK AND CoilFlowLpm >= 6.0 AND QuenchFlowOK AND QuenchFlowLpm >= 10.0 AND NOT RotationStopped AND RotationRpm >= 190.0 AND RotationRpm <= 210.0 AND PartTempValid AND PartTempC <= 950.0)));
UnitAck := ((v_state = 30) OR (v_state = 50) OR (v_state = 70));
UnitAbort := (v_state = 999);
RFPermit := (v_state = 45) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ShaftLocated AND CentersQualified AND MaterialQualified AND RecipeQualified AND CoilQualified AND QuenchQualified AND CalibrationValid AND ContainmentOK AND CoilCoolingOK AND CoilFlowLpm >= 6.0 AND QuenchFlowOK AND QuenchFlowLpm >= 10.0 AND NOT RotationStopped AND RotationRpm >= 190.0 AND RotationRpm <= 210.0 AND PartTempValid AND PartTempC <= 950.0;
QuenchDemand := v_retained AND ContainmentOK AND (((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) OR NOT (PartTempValid AND PartTempC >= -40.0 AND PartTempC <= 60.0));
ProcessOK := (v_state = 90);
ProcessNOK := (v_state = 91);
Quarantine := v_rejectLatched OR ((v_state = 999) AND v_heatStarted);
UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND RFOffVerified AND NOT RFActive AND PartTempValid AND PartTempC >= -40.0 AND PartTempC <= 60.0 AND ScanHome AND ScanStopped AND RotationStopped AND RotationRpm = 0.0 AND LiveScanSpeedMmS = 0.0 AND ToolClear AND QuenchOffVerified AND QuenchFlowLpm = 0.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND ClampOpen AND NOT ClampClosed AND HandlingPermission;
IF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35)) THEN
    RequestedStep := 1;
ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) THEN
    RequestedStep := 2;
ELSIF ((v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 72) OR (v_state = 75)) THEN
    RequestedStep := 3;
ELSE
    RequestedStep := 0;
END_IF;
RequestedRecipe := 65;
END_FUNCTION_BLOCK