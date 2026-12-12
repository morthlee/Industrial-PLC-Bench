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
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    SplicePrepared : BOOL;
    SleevePositioned : BOOL;
    ThermalRecipeQualified : BOOL;
    HeatReady : BOOL;
    HeatBusy : BOOL;
    HeatDone : BOOL;
    HeatAlarm : BOOL;
    HeatHeadParked : BOOL;
    HeaterEnergized : BOOL;
    HeatRecordComplete : BOOL;
    HeatProfileAccepted : BOOL;
    AirflowOK : BOOL;
    ExtractionOK : BOOL;
    CoolingFlowOK : BOOL;
    InspectReady : BOOL;
    InspectBusy : BOOL;
    InspectDone : BOOL;
    InspectAlarm : BOOL;
    InspectHeadHome : BOOL;
    InspectionQualified : BOOL;
    CoverageComplete : BOOL;
    FullyRecovered : BOOL;
    AdhesiveLeftSeen : BOOL;
    AdhesiveRightSeen : BOOL;
    NoVisibleDamage : BOOL;
    PartTempC : REAL;
    MinSoakTempC : REAL;
    PeakPartTempC : REAL;
    LeftOverlapMm : REAL;
    RightOverlapMm : REAL;
    HeatRecipe : DINT;
    SoakMs : DINT;
    InspectRecipe : DINT;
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
    BlowerCmd : BOOL;
    ExtractionCmd : BOOL;
    HeatExecute : BOOL;
    HeatPermit : BOOL;
    HeatAck : BOOL;
    HeatAbort : BOOL;
    CoolingCmd : BOOL;
    InspectExecute : BOOL;
    InspectAck : BOOL;
    InspectAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    HeatRequest : DINT;
    InspectRequest : DINT;
END_VAR
VAR
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_clamped : BOOL;
    v_heatStarted : BOOL;
    v_thermalQualified : BOOL;
    v_headReturned : BOOL;
    v_cooled : BOOL;
    v_inspectStarted : BOOL;
    v_appearanceQualified : BOOL;
    v_rejectLatched : BOOL;
    v_startEdge : BOOL;
    v_oldState : DINT;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

IF v_state = 999 THEN
    IF ResetCmd AND (SafetyOK AND AirOK AND NOT HeatAlarm AND NOT InspectAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND HeatReady AND NOT HeatBusy AND NOT HeatDone AND HeatHeadParked AND NOT HeaterEnergized AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND PartTempC <= 45.0) AND (PartTempC = PartTempC AND PartTempC <= 3.4028234663852886e38 AND PartTempC >= -3.4028234663852886e38) AND (MinSoakTempC = MinSoakTempC AND MinSoakTempC <= 3.4028234663852886e38 AND MinSoakTempC >= -3.4028234663852886e38) AND (PeakPartTempC = PeakPartTempC AND PeakPartTempC <= 3.4028234663852886e38 AND PeakPartTempC >= -3.4028234663852886e38) AND (LeftOverlapMm = LeftOverlapMm AND LeftOverlapMm <= 3.4028234663852886e38 AND LeftOverlapMm >= -3.4028234663852886e38) AND (RightOverlapMm = RightOverlapMm AND RightOverlapMm <= 3.4028234663852886e38 AND RightOverlapMm >= -3.4028234663852886e38) THEN
        v_clamped := FALSE;
        v_heatStarted := FALSE;
        v_thermalQualified := FALSE;
        v_headReturned := FALSE;
        v_cooled := FALSE;
        v_inspectStarted := FALSE;
        v_appearanceQualified := FALSE;
        v_rejectLatched := FALSE;
        v_error := 0;
        v_state := 0;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_error := 1;
        v_state := 999;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_error := 2;
        v_state := 999;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_error := 3;
        v_state := 999;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_error := 4;
        v_state := 999;
    ELSIF NOT (PartTempC = PartTempC AND PartTempC <= 3.4028234663852886e38 AND PartTempC >= -3.4028234663852886e38) THEN
        v_error := 900;
        v_state := 999;
    ELSIF NOT (MinSoakTempC = MinSoakTempC AND MinSoakTempC <= 3.4028234663852886e38 AND MinSoakTempC >= -3.4028234663852886e38) THEN
        v_error := 901;
        v_state := 999;
    ELSIF NOT (PeakPartTempC = PeakPartTempC AND PeakPartTempC <= 3.4028234663852886e38 AND PeakPartTempC >= -3.4028234663852886e38) THEN
        v_error := 902;
        v_state := 999;
    ELSIF NOT (LeftOverlapMm = LeftOverlapMm AND LeftOverlapMm <= 3.4028234663852886e38 AND LeftOverlapMm >= -3.4028234663852886e38) THEN
        v_error := 903;
        v_state := 999;
    ELSIF NOT (RightOverlapMm = RightOverlapMm AND RightOverlapMm <= 3.4028234663852886e38 AND RightOverlapMm >= -3.4028234663852886e38) THEN
        v_error := 904;
        v_state := 999;
    ELSIF (NOT AirOK) OR HeatAlarm OR InspectAlarm THEN
        v_error := 5;
        v_state := 999;
    ELSIF ClampOpen AND ClampClosed THEN
        v_error := 6;
        v_state := 999;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 66) OR (v_state = 67) OR (v_state = 68) OR (v_state = 70)) AND (NOT WorkpiecePresent OR NOT SplicePrepared OR NOT SleevePositioned OR NOT ThermalRecipeQualified OR NOT InspectionQualified) THEN
        v_error := 7;
        v_state := 999;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 66) OR (v_state = 67) OR (v_state = 68)) AND NOT ClampClosed THEN
        v_error := 8;
        v_state := 999;
    ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND (NOT AirflowOK OR NOT ExtractionOK) THEN
        v_error := 9;
        v_state := 999;
    ELSIF HeaterEnergized AND ((v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 999)) THEN
        v_error := 10;
        v_state := 999;
    ELSIF NOT HeatHeadParked AND ((v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 999)) THEN
        v_error := 11;
        v_state := 999;
    ELSIF HeatBusy AND HeatDone THEN
        v_error := 12;
        v_state := 999;
    ELSIF HeatBusy AND ((v_state <> 30) AND (v_state <> 40) AND (v_state <> 45)) THEN
        v_error := 13;
        v_state := 999;
    ELSIF HeatDone AND ((v_state <> 40) AND (v_state <> 45)) THEN
        v_error := 14;
        v_state := 999;
    ELSIF (v_state = 40) AND NOT HeatBusy AND NOT HeatDone THEN
        v_error := 15;
        v_state := 999;
    ELSIF ((v_state = 40) OR (v_state = 45)) AND HeatDone AND (HeatRecipe <> 24 OR NOT HeatRecordComplete) THEN
        v_error := 16;
        v_state := 999;
    ELSIF ((v_state <> 30) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 999)) AND NOT (HeatReady AND NOT HeatBusy AND NOT HeatDone) THEN
        v_error := 17;
        v_state := 999;
    ELSIF InspectBusy AND InspectDone THEN
        v_error := 18;
        v_state := 999;
    ELSIF InspectBusy AND ((v_state <> 65) AND (v_state <> 66) AND (v_state <> 67)) THEN
        v_error := 19;
        v_state := 999;
    ELSIF InspectDone AND ((v_state <> 66) AND (v_state <> 67)) THEN
        v_error := 20;
        v_state := 999;
    ELSIF (v_state = 66) AND NOT InspectBusy AND NOT InspectDone THEN
        v_error := 21;
        v_state := 999;
    ELSIF ((v_state = 66) OR (v_state = 67)) AND InspectDone AND (InspectRecipe <> 25 OR NOT CoverageComplete) THEN
        v_error := 22;
        v_state := 999;
    ELSIF ((v_state <> 65) AND (v_state <> 66) AND (v_state <> 67) AND (v_state <> 68) AND (v_state <> 999)) AND NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome) THEN
        v_error := 23;
        v_state := 999;
    ELSIF ((v_state = 65) OR (v_state = 66) OR (v_state = 67) OR (v_state = 68) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91)) AND NOT (PartTempC <= 45.0) THEN
        v_error := 24;
        v_state := 999;
    ELSIF ((v_state = 65) OR (v_state = 66) OR (v_state = 67) OR (v_state = 68)) AND NOT CoolingFlowOK THEN
        v_error := 25;
        v_state := 999;
    ELSIF (PartTempC < -20.0) OR (PartTempC > 180.0) OR (MinSoakTempC < -20.0) OR (PeakPartTempC > 180.0) OR (MinSoakTempC > PeakPartTempC) OR (SoakMs < 0) OR (SoakMs > 10000) THEN
        v_error := 26;
        v_state := 999;
    ELSIF (LeftOverlapMm < 0.0) OR (RightOverlapMm < 0.0) OR (LeftOverlapMm > 100.0) OR (RightOverlapMm > 100.0) THEN
        v_error := 27;
        v_state := 999;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND SplicePrepared AND SleevePositioned AND ThermalRecipeQualified AND InspectionQualified AND ClampOpen AND HeatReady AND NOT HeatBusy AND NOT HeatDone AND HeatHeadParked AND NOT HeaterEnergized AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND PartTempC <= 45.0 THEN
                    v_clamped := FALSE;
                    v_heatStarted := FALSE;
                    v_thermalQualified := FALSE;
                    v_headReturned := FALSE;
                    v_cooled := FALSE;
                    v_inspectStarted := FALSE;
                    v_appearanceQualified := FALSE;
                    v_rejectLatched := FALSE;
                    v_state := 10;
                END_IF;
            10:
                IF ClampClosed AND NOT ClampOpen THEN
                    v_clamped := TRUE;
                    v_state := 20;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 110;
                    v_state := 999;
                END_IF;
            20:
                IF AirflowOK AND ExtractionOK THEN
                    v_state := 30;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 120;
                    v_state := 999;
                END_IF;
            30:
                IF HeatBusy THEN
                    v_heatStarted := TRUE;
                    v_state := 40;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 130;
                    v_state := 999;
                END_IF;
            40:
                IF HeatDone AND NOT HeatBusy AND HeatProfileAccepted AND MinSoakTempC >= 120.0 AND PeakPartTempC <= 160.0 AND SoakMs >= 2000 THEN
                    v_thermalQualified := TRUE;
                    v_state := 45;
                ELSIF HeatDone AND NOT HeatBusy THEN
                    v_rejectLatched := TRUE;
                    v_state := 45;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 140;
                    v_state := 999;
                END_IF;
            45:
                IF HeatReady AND NOT HeatBusy AND NOT HeatDone THEN
                    v_state := 50;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 145;
                    v_state := 999;
                END_IF;
            50:
                IF HeatHeadParked AND NOT HeaterEnergized THEN
                    v_headReturned := TRUE;
                    v_state := 60;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 150;
                    v_state := 999;
                END_IF;
            60:
                IF PartTempC <= 45.0 AND v_elapsedMs >= 500 AND v_rejectLatched THEN
                    v_cooled := TRUE;
                    v_state := 70;
                ELSIF PartTempC <= 45.0 AND v_elapsedMs >= 500 AND v_thermalQualified AND NOT v_rejectLatched THEN
                    v_cooled := TRUE;
                    v_state := 65;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 160;
                    v_state := 999;
                END_IF;
            65:
                IF InspectBusy THEN
                    v_inspectStarted := TRUE;
                    v_state := 66;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 165;
                    v_state := 999;
                END_IF;
            66:
                IF InspectDone AND NOT InspectBusy AND FullyRecovered AND AdhesiveLeftSeen AND AdhesiveRightSeen AND NoVisibleDamage AND LeftOverlapMm >= 8.0 AND RightOverlapMm >= 8.0 THEN
                    v_appearanceQualified := TRUE;
                    v_state := 67;
                ELSIF InspectDone AND NOT InspectBusy THEN
                    v_rejectLatched := TRUE;
                    v_state := 67;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 166;
                    v_state := 999;
                END_IF;
            67:
                IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                    v_state := 68;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 167;
                    v_state := 999;
                END_IF;
            68:
                IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome THEN
                    v_state := 70;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 168;
                    v_state := 999;
                END_IF;
            70:
                IF ClampOpen AND v_rejectLatched THEN
                    v_state := 91;
                ELSIF ClampOpen AND v_thermalQualified AND v_appearanceQualified AND NOT v_rejectLatched THEN
                    v_state := 90;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_error := 170;
                    v_state := 999;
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
ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 66) OR (v_state = 67) OR (v_state = 68));
ClampOpenCmd := (v_state = 70) AND HeatHeadParked AND NOT HeaterEnergized AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND HeatReady AND NOT HeatBusy AND NOT HeatDone AND PartTempC <= 45.0;
BlowerCmd := ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 66) OR (v_state = 67) OR (v_state = 68) OR (v_state = 70) OR (v_state = 999));
ExtractionCmd := ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 66) OR (v_state = 67) OR (v_state = 68) OR (v_state = 70) OR (v_state = 999));
HeatExecute := (v_state = 30) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND SplicePrepared AND SleevePositioned AND ThermalRecipeQualified AND HeatHeadParked AND NOT HeaterEnergized AND AirflowOK AND ExtractionOK AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
HeatPermit := ((v_state = 30) OR (v_state = 40)) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND SplicePrepared AND SleevePositioned AND ThermalRecipeQualified AND AirflowOK AND ExtractionOK AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
HeatAck := (v_state = 45);
HeatAbort := (v_state = 999);
HeatRequest := 24;
CoolingCmd := ((v_state = 60) OR (v_state = 65) OR (v_state = 66) OR (v_state = 67) OR (v_state = 68) OR (v_state = 70)) AND HeatHeadParked AND NOT HeaterEnergized;
InspectExecute := (v_state = 65) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND SplicePrepared AND SleevePositioned AND ThermalRecipeQualified AND HeatHeadParked AND NOT HeaterEnergized AND HeatReady AND NOT HeatBusy AND NOT HeatDone AND PartTempC <= 45.0 AND InspectionQualified AND InspectHeadHome;
InspectAck := (v_state = 67);
InspectAbort := (v_state = 999);
InspectRequest := 25;
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
Quarantine := v_rejectLatched OR ((v_state = 999) AND v_heatStarted);

END_FUNCTION_BLOCK