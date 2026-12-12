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
    EnclosureClosed : BOOL;
    ToolingQualified : BOOL;
    LengthPositioned : BOOL;
    StockSupported : BOOL;
    PartSupported : BOOL;
    StockClampClosed : BOOL;
    StockClampOpen : BOOL;
    PartClampClosed : BOOL;
    PartClampOpen : BOOL;
    SawHome : BOOL;
    SawAtEnd : BOOL;
    AxisStopped : BOOL;
    BladeAtSpeed : BOOL;
    BladeStopped : BOOL;
    BladeAlarm : BOOL;
    ExtractionReady : BOOL;
    ExtractionFlowOK : BOOL;
    ExtractionStopped : BOOL;
    LubricationOK : BOOL;
    CutThrough : BOOL;
    SawTravelMm : REAL;
    BladeSpeedRpm : REAL;
    CutPowerKW : REAL;
    StockReliefMm : REAL;
    PartReliefMm : REAL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    StockClampCloseCmd : BOOL;
    PartClampCloseCmd : BOOL;
    StockClampOpenCmd : BOOL;
    PartClampOpenCmd : BOOL;
    BladeRun : BOOL;
    ExtractionCmd : BOOL;
    LubricationCmd : BOOL;
    SawCutCmd : BOOL;
    SawReturnCmd : BOOL;
    StockRelieveCmd : BOOL;
    PartRelieveCmd : BOOL;
    RestoreKerfCmd : BOOL;
    AbortCmd : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
END_VAR
VAR
    fb_edge : User_RisingEdge;
    v_state : DINT := 0;
    v_oldState : DINT;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_startEdge : BOOL;
    v_cuttingObserved : BOOL := FALSE;
    v_separated : BOOL := FALSE;
    v_cutQualified : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_kerfOpened : BOOL := FALSE;
    v_retracted : BOOL := FALSE;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;
    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    IF v_state = 999 THEN
        IF ResetCmd AND (SafetyOK AND AirOK AND EnclosureClosed AND ToolingQualified AND NOT BladeAlarm AND ExtractionReady AND ExtractionStopped AND StockClampOpen AND PartClampOpen AND NOT StockClampClosed AND NOT PartClampClosed AND NOT WorkpiecePresent AND NOT CutThrough AND SawHome AND NOT SawAtEnd AND SawTravelMm <= 0.05 AND AxisStopped AND StockReliefMm <= 0.05 AND PartReliefMm <= 0.05 AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0) AND (SawTravelMm = SawTravelMm AND SawTravelMm <= 3.4028234663852886e38 AND SawTravelMm >= -3.4028234663852886e38) AND (BladeSpeedRpm = BladeSpeedRpm AND BladeSpeedRpm <= 3.4028234663852886e38 AND BladeSpeedRpm >= -3.4028234663852886e38) AND (CutPowerKW = CutPowerKW AND CutPowerKW <= 3.4028234663852886e38 AND CutPowerKW >= -3.4028234663852886e38) AND (StockReliefMm = StockReliefMm AND StockReliefMm <= 3.4028234663852886e38 AND StockReliefMm >= -3.4028234663852886e38) AND (PartReliefMm = PartReliefMm AND PartReliefMm <= 3.4028234663852886e38 AND PartReliefMm >= -3.4028234663852886e38) THEN
            v_cuttingObserved := FALSE;
            v_separated := FALSE;
            v_cutQualified := FALSE;
            v_rejectLatched := FALSE;
            v_kerfOpened := FALSE;
            v_retracted := FALSE;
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
        ELSIF NOT (SawTravelMm = SawTravelMm AND SawTravelMm <= 3.4028234663852886e38 AND SawTravelMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (BladeSpeedRpm = BladeSpeedRpm AND BladeSpeedRpm <= 3.4028234663852886e38 AND BladeSpeedRpm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (CutPowerKW = CutPowerKW AND CutPowerKW <= 3.4028234663852886e38 AND CutPowerKW >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT (StockReliefMm = StockReliefMm AND StockReliefMm <= 3.4028234663852886e38 AND StockReliefMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 903;
        ELSIF NOT (PartReliefMm = PartReliefMm AND PartReliefMm <= 3.4028234663852886e38 AND PartReliefMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 904;
        ELSIF (NOT AirOK) OR (NOT EnclosureClosed) OR BladeAlarm OR (NOT ExtractionReady) THEN
            v_state := 999;
            v_error := 5;
        ELSIF NOT ToolingQualified THEN
            v_state := 999;
            v_error := 6;
        ELSIF (StockClampClosed AND StockClampOpen) OR (PartClampClosed AND PartClampOpen) OR (SawHome AND SawAtEnd) OR (BladeAtSpeed AND BladeStopped) THEN
            v_state := 999;
            v_error := 10;
        ELSIF BladeStopped AND BladeSpeedRpm > 1.0 THEN
            v_state := 999;
            v_error := 11;
        ELSIF (SawTravelMm < 0.0) OR (SawTravelMm > 40.5) OR (BladeSpeedRpm < 0.0) OR (BladeSpeedRpm > 2500.0) OR (CutPowerKW < 0.0) OR (CutPowerKW > 1.5) OR (StockReliefMm < 0.0) OR (StockReliefMm > 1.0) OR (PartReliefMm < 0.0) OR (PartReliefMm > 1.0) THEN
            v_state := 999;
            v_error := 12;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85)) AND ((NOT WorkpiecePresent) OR (NOT StockSupported) OR (NOT PartSupported)) THEN
            v_state := 999;
            v_error := 13;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80)) AND NOT (StockClampClosed AND NOT StockClampOpen AND PartClampClosed AND NOT PartClampOpen AND WorkpiecePresent AND StockSupported AND PartSupported) THEN
            v_state := 999;
            v_error := 14;
        ELSIF v_state = 30 AND NOT (BladeAtSpeed AND NOT BladeStopped AND BladeSpeedRpm >= 1800.0 AND BladeSpeedRpm <= 2200.0 AND ExtractionFlowOK AND LubricationOK) THEN
            v_state := 999;
            v_error := 15;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND NOT (StockReliefMm <= 0.05 AND PartReliefMm <= 0.05) THEN
            v_state := 999;
            v_error := 16;
        ELSIF ((v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND NOT (BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0) THEN
            v_state := 999;
            v_error := 17;
        ELSIF ((v_state = 40) OR (v_state = 50)) AND ((NOT SawAtEnd) OR (NOT AxisStopped) OR (NOT CutThrough)) THEN
            v_state := 999;
            v_error := 18;
        ELSIF v_state = 60 AND NOT (StockReliefMm >= 0.5 AND PartReliefMm >= 0.5) THEN
            v_state := 999;
            v_error := 19;
        ELSIF ((v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND NOT (SawHome AND NOT SawAtEnd AND SawTravelMm <= 0.05 AND AxisStopped) THEN
            v_state := 999;
            v_error := 20;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20)) AND ((NOT SawHome) OR CutThrough) THEN
            v_state := 999;
            v_error := 21;
        ELSIF v_state = 30 AND CutThrough AND SawTravelMm < 40.0 THEN
            v_state := 999;
            v_error := 22;
        ELSIF ((v_state = 20) OR (v_state = 30)) AND NOT LengthPositioned THEN
            v_state := 999;
            v_error := 23;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND LengthPositioned AND ToolingQualified AND StockSupported AND PartSupported AND StockClampOpen AND PartClampOpen AND SawHome AND NOT SawAtEnd AND SawTravelMm <= 0.05 AND AxisStopped AND StockReliefMm <= 0.05 AND PartReliefMm <= 0.05 AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0 AND ExtractionStopped AND NOT CutThrough THEN
                        v_state := 10;
                        v_cuttingObserved := FALSE;
                        v_separated := FALSE;
                        v_cutQualified := FALSE;
                        v_rejectLatched := FALSE;
                        v_kerfOpened := FALSE;
                        v_retracted := FALSE;
                    END_IF;
                10:
                    IF StockClampClosed AND NOT StockClampOpen AND PartClampClosed AND NOT PartClampOpen AND WorkpiecePresent AND StockSupported AND PartSupported THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF BladeAtSpeed AND NOT BladeStopped AND BladeSpeedRpm >= 1800.0 AND BladeSpeedRpm <= 2200.0 AND ExtractionFlowOK AND LubricationOK THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF SawAtEnd AND SawTravelMm >= 40.0 AND AxisStopped AND CutThrough AND v_cuttingObserved THEN
                        v_state := 40;
                        v_separated := TRUE;
                        v_cutQualified := TRUE;
                    ELSIF SawAtEnd AND SawTravelMm >= 40.0 AND AxisStopped AND CutThrough THEN
                        v_state := 40;
                        v_separated := TRUE;
                        v_rejectLatched := TRUE;
                    ELSIF SawTravelMm >= 10.0 AND SawTravelMm <= 20.0 AND CutPowerKW >= 0.3 AND CutPowerKW <= 1.2 AND NOT v_cuttingObserved THEN
                        v_cuttingObserved := TRUE;
                    ELSIF v_elapsedMs >= 15000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0 THEN
                        v_state := 50;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                50:
                    IF StockReliefMm >= 0.5 AND PartReliefMm >= 0.5 THEN
                        v_state := 60;
                        v_kerfOpened := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                60:
                    IF SawHome AND NOT SawAtEnd AND SawTravelMm <= 0.05 AND AxisStopped THEN
                        v_state := 70;
                        v_retracted := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                70:
                    IF StockReliefMm <= 0.05 AND PartReliefMm <= 0.05 THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                80:
                    IF ExtractionStopped AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0 THEN
                        v_state := 85;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 180;
                    END_IF;
                85:
                    IF StockClampOpen AND PartClampOpen AND v_rejectLatched THEN
                        v_state := 91;
                    ELSIF StockClampOpen AND PartClampOpen AND v_cutQualified AND v_retracted AND NOT v_rejectLatched THEN
                        v_state := 90;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 185;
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
    StockClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80));
    PartClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80));
    StockClampOpenCmd := (v_state = 85) AND SawHome AND NOT SawAtEnd AND SawTravelMm <= 0.05 AND AxisStopped AND StockReliefMm <= 0.05 AND PartReliefMm <= 0.05 AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0 AND ExtractionStopped AND StockSupported AND PartSupported;
    PartClampOpenCmd := (v_state = 85) AND SawHome AND NOT SawAtEnd AND SawTravelMm <= 0.05 AND AxisStopped AND StockReliefMm <= 0.05 AND PartReliefMm <= 0.05 AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0 AND ExtractionStopped AND StockSupported AND PartSupported;
    BladeRun := ((v_state = 20) OR (v_state = 30)) AND StockClampClosed AND NOT StockClampOpen AND PartClampClosed AND NOT PartClampOpen AND WorkpiecePresent AND StockSupported AND PartSupported AND EnclosureClosed AND StockReliefMm <= 0.05 AND PartReliefMm <= 0.05;
    ExtractionCmd := ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70));
    LubricationCmd := ((v_state = 20) OR (v_state = 30));
    SawCutCmd := (v_state = 30) AND StockClampClosed AND NOT StockClampOpen AND PartClampClosed AND NOT PartClampOpen AND WorkpiecePresent AND StockSupported AND PartSupported AND BladeAtSpeed AND NOT BladeStopped AND BladeSpeedRpm >= 1800.0 AND BladeSpeedRpm <= 2200.0 AND ExtractionFlowOK AND LubricationOK AND StockReliefMm <= 0.05 AND PartReliefMm <= 0.05 AND SawTravelMm < 40.0;
    StockRelieveCmd := (v_state = 50) AND StockClampClosed AND NOT StockClampOpen AND PartClampClosed AND NOT PartClampOpen AND WorkpiecePresent AND StockSupported AND PartSupported AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0 AND SawAtEnd AND AxisStopped AND v_separated;
    PartRelieveCmd := (v_state = 50) AND StockClampClosed AND NOT StockClampOpen AND PartClampClosed AND NOT PartClampOpen AND WorkpiecePresent AND StockSupported AND PartSupported AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0 AND SawAtEnd AND AxisStopped AND v_separated;
    SawReturnCmd := (v_state = 60) AND StockClampClosed AND NOT StockClampOpen AND PartClampClosed AND NOT PartClampOpen AND WorkpiecePresent AND StockSupported AND PartSupported AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0 AND StockReliefMm >= 0.5 AND PartReliefMm >= 0.5 AND v_separated;
    RestoreKerfCmd := (v_state = 70) AND StockClampClosed AND NOT StockClampOpen AND PartClampClosed AND NOT PartClampOpen AND WorkpiecePresent AND StockSupported AND PartSupported AND SawHome AND NOT SawAtEnd AND SawTravelMm <= 0.05 AND AxisStopped AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0;
    AbortCmd := (v_state = 999);
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := v_rejectLatched OR ((v_state = 999) AND (v_cuttingObserved OR v_separated));
END_FUNCTION_BLOCK