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
    PartLocated : BOOL;
    MaterialQualified : BOOL;
    PulseMethodQualified : BOOL;
    CarrierQualified : BOOL;
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    PulseReady : BOOL;
    PulseBusy : BOOL;
    PulseDone : BOOL;
    PulseAlarm : BOOL;
    PulseAccepted : BOOL;
    AmplitudeReached : BOOL;
    DecayComplete : BOOL;
    CoilEnergized : BOOL;
    CoilCurrentZero : BOOL;
    CoilThermalReady : BOOL;
    FieldSettled : BOOL;
    TransferReady : BOOL;
    TransferBusy : BOOL;
    TransferDone : BOOL;
    TransferAlarm : BOOL;
    TransferAtCoil : BOOL;
    TransferAtMeasure : BOOL;
    TransferHeld : BOOL;
    TransferPathQualified : BOOL;
    MeasureReady : BOOL;
    MeasureBusy : BOOL;
    MeasureDone : BOOL;
    MeasureAlarm : BOOL;
    ProbeHome : BOOL;
    MethodQualified : BOOL;
    BackgroundQualified : BOOL;
    ProbeCalibrated : BOOL;
    CoverageComplete : BOOL;
    StandoffQualified : BOOL;
    PulseRecipe : DINT;
    MeasureRecipe : DINT;
    CoilTempC : REAL;
    PeakSurfaceMt : REAL;
    ProbeGapMm : REAL;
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
    PulseExecute : BOOL;
    PulseAck : BOOL;
    PulseSafeStop : BOOL;
    TransferExecute : BOOL;
    TransferAck : BOOL;
    TransferAbort : BOOL;
    MeasureExecute : BOOL;
    MeasureAck : BOOL;
    MeasureAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    TransferTarget : DINT;
    PulseRequest : DINT;
    MeasureRequest : DINT;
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
    v_transitioned : BOOL;
    v_newState : DINT;
    v_Retained : BOOL := FALSE;
    v_PulseStarted : BOOL := FALSE;
    v_PulseVerified : BOOL := FALSE;
    v_FieldCleared : BOOL := FALSE;
    v_AtMeasurement : BOOL := FALSE;
    v_MeasurementStarted : BOOL := FALSE;
    v_MeasurementSeen : BOOL := FALSE;
    v_SurfaceQualified : BOOL := FALSE;
    v_ProbeReturned : BOOL := FALSE;
    v_ReturnStarted : BOOL := FALSE;
    v_BackAtCoil : BOOL := FALSE;
    v_RejectLatched : BOOL := FALSE;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

v_faulted := FALSE;
v_faultCode := 0;
v_recovered := FALSE;
v_transitioned := FALSE;
v_newState := v_state;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND NOT PulseAlarm AND NOT TransferAlarm AND NOT MeasureAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND NOT CoilEnergized AND CoilCurrentZero AND PulseReady AND NOT PulseBusy AND NOT PulseDone AND TransferReady AND NOT TransferBusy AND NOT TransferDone AND TransferHeld AND TransferAtCoil AND NOT TransferAtMeasure AND MeasureReady AND NOT MeasureBusy AND NOT MeasureDone AND ProbeHome) AND (CoilTempC = CoilTempC AND CoilTempC <= 3.4028234663852886e38 AND CoilTempC >= -3.4028234663852886e38) AND (PeakSurfaceMt = PeakSurfaceMt AND PeakSurfaceMt <= 3.4028234663852886e38 AND PeakSurfaceMt >= -3.4028234663852886e38) AND (ProbeGapMm = ProbeGapMm AND ProbeGapMm <= 3.4028234663852886e38 AND ProbeGapMm >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_recovered := TRUE;
        v_newState := 0;
        v_error := 0;
        v_Retained := FALSE;
        v_PulseStarted := FALSE;
        v_PulseVerified := FALSE;
        v_FieldCleared := FALSE;
        v_AtMeasurement := FALSE;
        v_MeasurementStarted := FALSE;
        v_MeasurementSeen := FALSE;
        v_SurfaceQualified := FALSE;
        v_ProbeReturned := FALSE;
        v_ReturnStarted := FALSE;
        v_BackAtCoil := FALSE;
        v_RejectLatched := FALSE;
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
    ELSIF NOT (CoilTempC = CoilTempC AND CoilTempC <= 3.4028234663852886e38 AND CoilTempC >= -3.4028234663852886e38) THEN
        v_faulted := TRUE;
        v_faultCode := 900;
    ELSIF NOT (PeakSurfaceMt = PeakSurfaceMt AND PeakSurfaceMt <= 3.4028234663852886e38 AND PeakSurfaceMt >= -3.4028234663852886e38) THEN
        v_faulted := TRUE;
        v_faultCode := 901;
    ELSIF NOT (ProbeGapMm = ProbeGapMm AND ProbeGapMm <= 3.4028234663852886e38 AND ProbeGapMm >= -3.4028234663852886e38) THEN
        v_faulted := TRUE;
        v_faultCode := 902;
    ELSIF PulseAlarm OR TransferAlarm OR MeasureAlarm THEN
        v_faulted := TRUE;
        v_faultCode := 5;
    ELSIF (ClampOpen AND ClampClosed) OR (TransferAtCoil AND TransferAtMeasure) OR (PulseBusy AND PulseDone) OR (TransferBusy AND TransferDone) OR (MeasureBusy AND MeasureDone) THEN
        v_faulted := TRUE;
        v_faultCode := 6;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88)) AND (NOT WorkpiecePresent OR NOT PartLocated OR NOT (MaterialQualified AND PulseMethodQualified AND CarrierQualified AND TransferPathQualified AND MethodQualified AND ProbeCalibrated)) THEN
        v_faulted := TRUE;
        v_faultCode := 7;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND NOT (WorkpiecePresent AND PartLocated AND ClampClosed AND NOT ClampOpen) THEN
        v_faulted := TRUE;
        v_faultCode := 8;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 85) OR (v_state = 88) OR (v_state = 90) OR (v_state = 91)) AND (NOT TransferHeld OR NOT (TransferAtCoil AND NOT TransferAtMeasure)) THEN
        v_faulted := TRUE;
        v_faultCode := 9;
    ELSIF ((v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND (NOT TransferHeld OR NOT (TransferAtMeasure AND NOT TransferAtCoil)) THEN
        v_faulted := TRUE;
        v_faultCode := 10;
    ELSIF CoilEnergized AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 999)) THEN
        v_faulted := TRUE;
        v_faultCode := 11;
    ELSIF ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 999)) AND NOT (NOT CoilEnergized AND CoilCurrentZero) THEN
        v_faulted := TRUE;
        v_faultCode := 12;
    ELSIF PulseBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30)) THEN
        v_faulted := TRUE;
        v_faultCode := 13;
    ELSIF PulseDone AND ((v_state <> 25) AND (v_state <> 30)) THEN
        v_faulted := TRUE;
        v_faultCode := 14;
    ELSIF (v_state = 25) AND NOT PulseBusy AND NOT PulseDone THEN
        v_faulted := TRUE;
        v_faultCode := 15;
    ELSIF ((v_state = 25) OR (v_state = 30)) AND PulseDone AND (PulseRecipe <> 38 OR NOT PulseAccepted OR NOT AmplitudeReached OR NOT DecayComplete) THEN
        v_faulted := TRUE;
        v_faultCode := 16;
    ELSIF ((v_state = 25) OR (v_state = 30)) AND NOT CoilThermalReady THEN
        v_faulted := TRUE;
        v_faultCode := 17;
    ELSIF ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 999)) AND NOT (PulseReady AND NOT PulseBusy AND NOT PulseDone) THEN
        v_faulted := TRUE;
        v_faultCode := 18;
    ELSIF TransferBusy AND ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 75) AND (v_state <> 80) AND (v_state <> 85)) THEN
        v_faulted := TRUE;
        v_faultCode := 19;
    ELSIF TransferDone AND ((v_state <> 45) AND (v_state <> 50) AND (v_state <> 80) AND (v_state <> 85)) THEN
        v_faulted := TRUE;
        v_faultCode := 20;
    ELSIF ((v_state = 45) OR (v_state = 80)) AND NOT TransferBusy AND NOT TransferDone THEN
        v_faulted := TRUE;
        v_faultCode := 21;
    ELSIF (v_state = 45) AND TransferDone AND (NOT TransferHeld OR NOT (TransferAtMeasure AND NOT TransferAtCoil)) THEN
        v_faulted := TRUE;
        v_faultCode := 22;
    ELSIF (v_state = 80) AND TransferDone AND (NOT TransferHeld OR NOT (TransferAtCoil AND NOT TransferAtMeasure)) THEN
        v_faulted := TRUE;
        v_faultCode := 23;
    ELSIF ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 75) AND (v_state <> 80) AND (v_state <> 85) AND (v_state <> 999)) AND NOT (TransferReady AND NOT TransferBusy AND NOT TransferDone AND TransferHeld) THEN
        v_faulted := TRUE;
        v_faultCode := 24;
    ELSIF MeasureBusy AND ((v_state <> 55) AND (v_state <> 60) AND (v_state <> 65)) THEN
        v_faulted := TRUE;
        v_faultCode := 25;
    ELSIF MeasureDone AND ((v_state <> 60) AND (v_state <> 65)) THEN
        v_faulted := TRUE;
        v_faultCode := 26;
    ELSIF (v_state = 60) AND NOT MeasureBusy AND NOT MeasureDone THEN
        v_faulted := TRUE;
        v_faultCode := 27;
    ELSIF ((v_state = 60) OR (v_state = 65)) AND MeasureDone AND (MeasureRecipe <> 38 OR NOT CoverageComplete) THEN
        v_faulted := TRUE;
        v_faultCode := 28;
    ELSIF ((v_state = 60) OR (v_state = 65)) AND NOT (BackgroundQualified AND StandoffQualified AND ProbeGapMm >= 0.4 AND ProbeGapMm <= 0.6) THEN
        v_faulted := TRUE;
        v_faultCode := 29;
    ELSIF ((v_state <> 55) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 999)) AND (NOT (MeasureReady AND NOT MeasureBusy AND NOT MeasureDone) OR NOT ProbeHome) THEN
        v_faulted := TRUE;
        v_faultCode := 30;
    ELSIF (CoilTempC < -10.0) OR (CoilTempC > 60.0) OR (PeakSurfaceMt < 0.0) OR (PeakSurfaceMt > 20.0) OR (ProbeGapMm < 0.0) OR (ProbeGapMm > 5.0) THEN
        v_faulted := TRUE;
        v_faultCode := 31;
    ELSIF (v_state = 40) AND NOT TransferBusy AND (NOT TransferHeld OR NOT (TransferAtCoil AND NOT TransferAtMeasure)) THEN
        v_faulted := TRUE;
        v_faultCode := 32;
    ELSIF (v_state = 75) AND NOT TransferBusy AND (NOT TransferHeld OR NOT (TransferAtMeasure AND NOT TransferAtCoil)) THEN
        v_faulted := TRUE;
        v_faultCode := 33;
    END_IF;

    IF v_faulted THEN
        v_newState := 999;
        v_error := v_faultCode;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND PartLocated AND MaterialQualified AND PulseMethodQualified AND CarrierQualified AND TransferPathQualified AND MethodQualified AND ProbeCalibrated AND ClampOpen AND NOT ClampClosed AND TransferReady AND NOT TransferBusy AND NOT TransferDone AND TransferHeld AND TransferAtCoil AND NOT TransferAtMeasure AND PulseReady AND NOT PulseBusy AND NOT PulseDone AND NOT CoilEnergized AND CoilCurrentZero AND CoilThermalReady AND MeasureReady AND NOT MeasureBusy AND NOT MeasureDone AND ProbeHome THEN
                    v_newState := 10;
                    v_transitioned := TRUE;
                    v_Retained := FALSE;
                    v_PulseStarted := FALSE;
                    v_PulseVerified := FALSE;
                    v_FieldCleared := FALSE;
                    v_AtMeasurement := FALSE;
                    v_MeasurementStarted := FALSE;
                    v_MeasurementSeen := FALSE;
                    v_SurfaceQualified := FALSE;
                    v_ProbeReturned := FALSE;
                    v_ReturnStarted := FALSE;
                    v_BackAtCoil := FALSE;
                    v_RejectLatched := FALSE;
                END_IF;
            10:
                IF WorkpiecePresent AND PartLocated AND ClampClosed AND NOT ClampOpen THEN
                    v_newState := 20;
                    v_transitioned := TRUE;
                    v_Retained := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 110;
                END_IF;
            20:
                IF PulseBusy THEN
                    v_newState := 25;
                    v_transitioned := TRUE;
                    v_PulseStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 120;
                END_IF;
            25:
                IF PulseDone AND NOT PulseBusy THEN
                    v_newState := 30;
                    v_transitioned := TRUE;
                    v_PulseVerified := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 125;
                END_IF;
            30:
                IF PulseReady AND NOT PulseBusy AND NOT PulseDone THEN
                    v_newState := 35;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 130;
                END_IF;
            35:
                IF NOT CoilEnergized AND CoilCurrentZero AND FieldSettled AND v_elapsedMs >= 200 THEN
                    v_newState := 40;
                    v_transitioned := TRUE;
                    v_FieldCleared := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 135;
                END_IF;
            40:
                IF TransferBusy THEN
                    v_newState := 45;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 140;
                END_IF;
            45:
                IF TransferDone AND NOT TransferBusy AND TransferHeld AND TransferAtMeasure AND NOT TransferAtCoil THEN
                    v_newState := 50;
                    v_transitioned := TRUE;
                    v_AtMeasurement := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 145;
                END_IF;
            50:
                IF TransferReady AND NOT TransferBusy AND NOT TransferDone AND TransferHeld THEN
                    v_newState := 55;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 150;
                END_IF;
            55:
                IF MeasureBusy THEN
                    v_newState := 60;
                    v_transitioned := TRUE;
                    v_MeasurementStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 155;
                END_IF;
            60:
                IF MeasureDone AND NOT MeasureBusy AND PeakSurfaceMt <= 0.5 THEN
                    v_newState := 65;
                    v_transitioned := TRUE;
                    v_MeasurementSeen := TRUE;
                    v_SurfaceQualified := TRUE;
                ELSIF MeasureDone AND NOT MeasureBusy THEN
                    v_newState := 65;
                    v_transitioned := TRUE;
                    v_MeasurementSeen := TRUE;
                    v_RejectLatched := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 160;
                END_IF;
            65:
                IF MeasureReady AND NOT MeasureBusy AND NOT MeasureDone THEN
                    v_newState := 70;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 165;
                END_IF;
            70:
                IF ProbeHome THEN
                    v_newState := 75;
                    v_transitioned := TRUE;
                    v_ProbeReturned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 170;
                END_IF;
            75:
                IF TransferBusy THEN
                    v_newState := 80;
                    v_transitioned := TRUE;
                    v_ReturnStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 175;
                END_IF;
            80:
                IF TransferDone AND NOT TransferBusy AND TransferHeld AND TransferAtCoil AND NOT TransferAtMeasure THEN
                    v_newState := 85;
                    v_transitioned := TRUE;
                    v_BackAtCoil := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 180;
                END_IF;
            85:
                IF TransferReady AND NOT TransferBusy AND NOT TransferDone AND TransferHeld THEN
                    v_newState := 88;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 185;
                END_IF;
            88:
                IF ClampOpen AND NOT ClampClosed AND v_RejectLatched THEN
                    v_newState := 91;
                    v_transitioned := TRUE;
                ELSIF ClampOpen AND NOT ClampClosed AND v_SurfaceQualified AND NOT v_RejectLatched THEN
                    v_newState := 90;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_transitioned := TRUE;
                    v_error := 188;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_newState := 0;
                    v_transitioned := TRUE;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_newState := 0;
                    v_transitioned := TRUE;
                END_IF;
        END_CASE;
    END_IF;
END_IF;

v_state := v_newState;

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
ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85));
ClampOpenCmd := (v_state = 88) AND NOT CoilEnergized AND CoilCurrentZero AND PulseReady AND NOT PulseBusy AND NOT PulseDone AND MeasureReady AND NOT MeasureBusy AND NOT MeasureDone AND ProbeHome AND TransferReady AND NOT TransferBusy AND NOT TransferDone AND TransferHeld AND TransferAtCoil AND NOT TransferAtMeasure;
PulseExecute := (v_state = 20) AND WorkpiecePresent AND PartLocated AND ClampClosed AND NOT ClampOpen AND MaterialQualified AND PulseMethodQualified AND CarrierQualified AND TransferPathQualified AND MethodQualified AND ProbeCalibrated AND TransferReady AND NOT TransferBusy AND NOT TransferDone AND TransferHeld AND TransferAtCoil AND NOT TransferAtMeasure AND MeasureReady AND NOT MeasureBusy AND NOT MeasureDone AND ProbeHome AND CoilThermalReady AND CoilTempC <= 40.0;
PulseAck := (v_state = 30);
PulseSafeStop := (v_state = 999);
PulseRequest := 38;
TransferExecute := ((v_state = 40) OR (v_state = 75)) AND WorkpiecePresent AND PartLocated AND ClampClosed AND NOT ClampOpen AND NOT CoilEnergized AND CoilCurrentZero AND PulseReady AND NOT PulseBusy AND NOT PulseDone AND MeasureReady AND NOT MeasureBusy AND NOT MeasureDone AND ProbeHome AND TransferPathQualified;
IF v_BackAtCoil OR v_ProbeReturned THEN
    TransferTarget := 1;
ELSE
    TransferTarget := 2;
END_IF;
TransferAck := ((v_state = 50) OR (v_state = 85));
TransferAbort := (v_state = 999);
MeasureExecute := (v_state = 55) AND WorkpiecePresent AND PartLocated AND ClampClosed AND NOT ClampOpen AND NOT CoilEnergized AND CoilCurrentZero AND PulseReady AND NOT PulseBusy AND NOT PulseDone AND TransferReady AND NOT TransferBusy AND NOT TransferDone AND TransferHeld AND TransferAtMeasure AND NOT TransferAtCoil AND BackgroundQualified AND StandoffQualified AND ProbeGapMm >= 0.4 AND ProbeGapMm <= 0.6 AND MethodQualified AND ProbeCalibrated AND ProbeHome;
MeasureAck := (v_state = 65);
MeasureAbort := (v_state = 999);
MeasureRequest := 38;
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
Quarantine := v_RejectLatched OR ((v_state = 999) AND v_PulseStarted);

END_FUNCTION_BLOCK