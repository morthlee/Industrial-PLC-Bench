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
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    BatchQualified : BOOL;
    MediaQualified : BOOL;
    ScreenQualified : BOOL;
    GuardLocked : BOOL;
    BinDocked : BOOL;
    BinIdentityOK : BOOL;
    FlapOpen : BOOL;
    FlapClosed : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    BowlStopped : BOOL;
    WaterReady : BOOL;
    CompoundValid : BOOL;
    UnitReady : BOOL;
    UnitBusy : BOOL;
    UnitDone : BOOL;
    UnitAlarm : BOOL;
    RecordComplete : BOOL;
    RecordAccepted : BOOL;
    CoverageComplete : BOOL;
    SepReady : BOOL;
    SepBusy : BOOL;
    SepDone : BOOL;
    SepAlarm : BOOL;
    SepRecordComplete : BOOL;
    BowlPartsAbsent : BOOL;
    ScreenEmpty : BOOL;
    MediaRetained : BOOL;
    HandlingPermission : BOOL;
    WaterLpm : REAL;
    CompoundPct : REAL;
    MotorRpm : REAL;
    AmplitudeMm : REAL;
    RecordDurationSec : REAL;
    RecordMinAmplitudeMm : REAL;
    RecordMaxAmplitudeMm : REAL;
    ResultRecipe : DINT;
    SepRecipe : DINT;
    BinCount : DINT;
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
    WaterDemand : BOOL;
    FinishRunPermit : BOOL;
    SepRunPermit : BOOL;
    MotorStopRequest : BOOL;
    UnitExecute : BOOL;
    UnitAck : BOOL;
    UnitAbort : BOOL;
    FlapOpenCmd : BOOL;
    FlapCloseCmd : BOOL;
    SepExecute : BOOL;
    SepAck : BOOL;
    SepAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    UnloadPermit : BOOL;
    RequestedRecipe : DINT;
    SepRequestedRecipe : DINT;
END_VAR
VAR
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_recovered : BOOL;
    v_faulted : BOOL;
    v_faultCode : DINT;
    v_transitioned : BOOL;
    v_newState : DINT;
    v_Retained : BOOL;
    v_LiquidEstablished : BOOL;
    v_Started : BOOL;
    v_VibrationSeen : BOOL;
    v_Finished : BOOL;
    v_StoppedSeen : BOOL;
    v_RecordSeen : BOOL;
    v_ProcessGood : BOOL;
    v_RecordCleared : BOOL;
    v_FlapOpened : BOOL;
    v_SeparationStarted : BOOL;
    v_SeparationMotion : BOOL;
    v_Accounted : BOOL;
    v_SeparationStopped : BOOL;
    v_SeparationCleared : BOOL;
    v_FlapShut : BOOL;
    v_RejectLatched : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

v_recovered := FALSE;
v_faulted := FALSE;
v_faultCode := 0;
v_transitioned := FALSE;
v_newState := v_state;

IF v_state = 999 THEN
    v_resetGuard := SafetyOK AND DriveReady AND NOT DriveAlarm AND NOT UnitAlarm AND NOT SepAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND BowlStopped AND (MotorRpm <= 1.0) AND (WaterLpm <= 0.1) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SepReady AND NOT SepBusy AND NOT SepDone AND FlapClosed AND NOT FlapOpen;
    v_resetGuard := v_resetGuard AND (WaterLpm = WaterLpm) AND (WaterLpm <= 3.4028234663852886e38) AND (WaterLpm >= -3.4028234663852886e38);
    v_resetGuard := v_resetGuard AND (CompoundPct = CompoundPct) AND (CompoundPct <= 3.4028234663852886e38) AND (CompoundPct >= -3.4028234663852886e38);
    v_resetGuard := v_resetGuard AND (MotorRpm = MotorRpm) AND (MotorRpm <= 3.4028234663852886e38) AND (MotorRpm >= -3.4028234663852886e38);
    v_resetGuard := v_resetGuard AND (AmplitudeMm = AmplitudeMm) AND (AmplitudeMm <= 3.4028234663852886e38) AND (AmplitudeMm >= -3.4028234663852886e38);
    v_resetGuard := v_resetGuard AND (RecordDurationSec = RecordDurationSec) AND (RecordDurationSec <= 3.4028234663852886e38) AND (RecordDurationSec >= -3.4028234663852886e38);
    v_resetGuard := v_resetGuard AND (RecordMinAmplitudeMm = RecordMinAmplitudeMm) AND (RecordMinAmplitudeMm <= 3.4028234663852886e38) AND (RecordMinAmplitudeMm >= -3.4028234663852886e38);
    v_resetGuard := v_resetGuard AND (RecordMaxAmplitudeMm = RecordMaxAmplitudeMm) AND (RecordMaxAmplitudeMm <= 3.4028234663852886e38) AND (RecordMaxAmplitudeMm >= -3.4028234663852886e38);

    IF ResetCmd AND v_resetGuard THEN
        v_Retained := FALSE;
        v_LiquidEstablished := FALSE;
        v_Started := FALSE;
        v_VibrationSeen := FALSE;
        v_Finished := FALSE;
        v_StoppedSeen := FALSE;
        v_RecordSeen := FALSE;
        v_ProcessGood := FALSE;
        v_RecordCleared := FALSE;
        v_FlapOpened := FALSE;
        v_SeparationStarted := FALSE;
        v_SeparationMotion := FALSE;
        v_Accounted := FALSE;
        v_SeparationStopped := FALSE;
        v_SeparationCleared := FALSE;
        v_FlapShut := FALSE;
        v_RejectLatched := FALSE;
        v_error := 0;
        v_newState := 0;
        v_recovered := TRUE;
        v_transitioned := TRUE;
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
    ELSIF NOT ((WaterLpm = WaterLpm) AND (WaterLpm <= 3.4028234663852886e38) AND (WaterLpm >= -3.4028234663852886e38)) THEN
        v_faulted := TRUE;
        v_faultCode := 900;
    ELSIF NOT ((CompoundPct = CompoundPct) AND (CompoundPct <= 3.4028234663852886e38) AND (CompoundPct >= -3.4028234663852886e38)) THEN
        v_faulted := TRUE;
        v_faultCode := 901;
    ELSIF NOT ((MotorRpm = MotorRpm) AND (MotorRpm <= 3.4028234663852886e38) AND (MotorRpm >= -3.4028234663852886e38)) THEN
        v_faulted := TRUE;
        v_faultCode := 902;
    ELSIF NOT ((AmplitudeMm = AmplitudeMm) AND (AmplitudeMm <= 3.4028234663852886e38) AND (AmplitudeMm >= -3.4028234663852886e38)) THEN
        v_faulted := TRUE;
        v_faultCode := 903;
    ELSIF NOT ((RecordDurationSec = RecordDurationSec) AND (RecordDurationSec <= 3.4028234663852886e38) AND (RecordDurationSec >= -3.4028234663852886e38)) THEN
        v_faulted := TRUE;
        v_faultCode := 904;
    ELSIF NOT ((RecordMinAmplitudeMm = RecordMinAmplitudeMm) AND (RecordMinAmplitudeMm <= 3.4028234663852886e38) AND (RecordMinAmplitudeMm >= -3.4028234663852886e38)) THEN
        v_faulted := TRUE;
        v_faultCode := 905;
    ELSIF NOT ((RecordMaxAmplitudeMm = RecordMaxAmplitudeMm) AND (RecordMaxAmplitudeMm <= 3.4028234663852886e38) AND (RecordMaxAmplitudeMm >= -3.4028234663852886e38)) THEN
        v_faulted := TRUE;
        v_faultCode := 906;
    ELSIF (NOT DriveReady) OR DriveAlarm OR UnitAlarm OR SepAlarm THEN
        v_faulted := TRUE;
        v_faultCode := 5;
    ELSIF (ClampOpen AND ClampClosed) OR (FlapOpen AND FlapClosed) OR (UnitBusy AND UnitDone) OR (SepBusy AND SepDone) THEN
        v_faulted := TRUE;
        v_faultCode := 6;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 58) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND (NOT WorkpiecePresent OR NOT (BatchQualified AND MediaQualified AND ScreenQualified AND GuardLocked AND BinDocked AND BinIdentityOK)) THEN
        v_faulted := TRUE;
        v_faultCode := 7;
    ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 58) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
        v_faulted := TRUE;
        v_faultCode := 8;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30)) AND NOT (WaterReady AND CompoundValid AND (WaterLpm >= 0.4) AND (WaterLpm <= 0.8) AND (CompoundPct >= 2.0) AND (CompoundPct <= 4.0)) THEN
        v_faulted := TRUE;
        v_faultCode := 9;
    ELSIF (v_state = 30) AND NOT (NOT BowlStopped AND (MotorRpm >= 1200.0) AND (MotorRpm <= 1500.0) AND (AmplitudeMm >= 2.0) AND (AmplitudeMm <= 4.0)) THEN
        v_faulted := TRUE;
        v_faultCode := 10;
    ELSIF (v_state = 60) AND NOT (NOT BowlStopped AND (MotorRpm >= 800.0) AND (MotorRpm <= 1000.0)) THEN
        v_faulted := TRUE;
        v_faultCode := 11;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 80)) AND NOT (FlapClosed AND NOT FlapOpen) THEN
        v_faulted := TRUE;
        v_faultCode := 12;
    ELSIF ((v_state = 55) OR (v_state = 58) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND NOT (FlapOpen AND NOT FlapClosed) THEN
        v_faulted := TRUE;
        v_faultCode := 13;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND NOT (BowlStopped AND (MotorRpm <= 1.0)) THEN
        v_faulted := TRUE;
        v_faultCode := 14;
    ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 58) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND NOT (WaterLpm <= 0.1) THEN
        v_faulted := TRUE;
        v_faultCode := 15;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20)) AND UnitDone THEN
        v_faulted := TRUE;
        v_faultCode := 16;
    ELSIF ((v_state = 25) OR (v_state = 30)) AND NOT (UnitBusy OR UnitDone) THEN
        v_faulted := TRUE;
        v_faultCode := 17;
    ELSIF ((v_state = 35) OR (v_state = 40)) AND (NOT UnitDone OR UnitBusy) THEN
        v_faulted := TRUE;
        v_faultCode := 18;
    ELSIF (v_state = 40) AND (NOT RecordComplete OR NOT CoverageComplete OR (ResultRecipe <> 92) OR (RecordMinAmplitudeMm > RecordMaxAmplitudeMm)) THEN
        v_faulted := TRUE;
        v_faultCode := 19;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND SepDone THEN
        v_faulted := TRUE;
        v_faultCode := 20;
    ELSIF ((v_state = 58) OR (v_state = 60)) AND NOT (SepBusy OR SepDone) THEN
        v_faulted := TRUE;
        v_faultCode := 21;
    ELSIF ((v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND SepDone AND (NOT SepRecordComplete OR (SepRecipe <> 93) OR NOT (BowlPartsAbsent AND ScreenEmpty AND MediaRetained AND (BinCount = 10))) THEN
        v_faulted := TRUE;
        v_faultCode := 22;
    ELSIF ((v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND NOT (BowlPartsAbsent AND ScreenEmpty AND MediaRetained AND (BinCount = 10)) THEN
        v_faulted := TRUE;
        v_faultCode := 23;
    ELSIF (WaterLpm < 0.0) OR (WaterLpm > 2.0) OR (CompoundPct < 0.0) OR (CompoundPct > 10.0) OR (MotorRpm < 0.0) OR (MotorRpm > 2000.0) OR (AmplitudeMm < 0.0) OR (AmplitudeMm > 10.0) OR (RecordDurationSec < 0.0) OR (RecordDurationSec > 1000.0) OR (RecordMinAmplitudeMm < 0.0) OR (RecordMinAmplitudeMm > 10.0) OR (RecordMaxAmplitudeMm < 0.0) OR (RecordMaxAmplitudeMm > 10.0) OR (BinCount < 0) OR (BinCount > 20) THEN
        v_faulted := TRUE;
        v_faultCode := 24;
    END_IF;

    IF v_faulted THEN
        v_newState := 999;
        v_error := v_faultCode;
        v_transitioned := TRUE;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND BatchQualified AND MediaQualified AND ScreenQualified AND GuardLocked AND BinDocked AND BinIdentityOK AND ClampOpen AND NOT ClampClosed AND FlapClosed AND NOT FlapOpen AND BowlStopped AND (MotorRpm <= 1.0) AND (WaterLpm <= 0.1) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SepReady AND NOT SepBusy AND NOT SepDone AND NOT BowlPartsAbsent AND (BinCount = 0) THEN
                    v_newState := 10;
                    v_Retained := FALSE;
                    v_LiquidEstablished := FALSE;
                    v_Started := FALSE;
                    v_VibrationSeen := FALSE;
                    v_Finished := FALSE;
                    v_StoppedSeen := FALSE;
                    v_RecordSeen := FALSE;
                    v_ProcessGood := FALSE;
                    v_RecordCleared := FALSE;
                    v_FlapOpened := FALSE;
                    v_SeparationStarted := FALSE;
                    v_SeparationMotion := FALSE;
                    v_Accounted := FALSE;
                    v_SeparationStopped := FALSE;
                    v_SeparationCleared := FALSE;
                    v_FlapShut := FALSE;
                    v_RejectLatched := FALSE;
                    v_transitioned := TRUE;
                END_IF;
            10:
                IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                    v_newState := 15;
                    v_Retained := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 110;
                    v_transitioned := TRUE;
                END_IF;
            15:
                IF WaterReady AND CompoundValid AND (WaterLpm >= 0.4) AND (WaterLpm <= 0.8) AND (CompoundPct >= 2.0) AND (CompoundPct <= 4.0) THEN
                    v_newState := 20;
                    v_LiquidEstablished := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 115;
                    v_transitioned := TRUE;
                END_IF;
            20:
                IF UnitBusy THEN
                    v_newState := 25;
                    v_Started := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 120;
                    v_transitioned := TRUE;
                END_IF;
            25:
                IF NOT BowlStopped AND (MotorRpm >= 1200.0) AND (MotorRpm <= 1500.0) AND (AmplitudeMm >= 2.0) AND (AmplitudeMm <= 4.0) THEN
                    v_newState := 30;
                    v_VibrationSeen := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 125;
                    v_transitioned := TRUE;
                END_IF;
            30:
                IF UnitDone AND NOT UnitBusy THEN
                    v_newState := 35;
                    v_Finished := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 130000 THEN
                    v_newState := 999;
                    v_error := 130;
                    v_transitioned := TRUE;
                END_IF;
            35:
                IF BowlStopped AND (MotorRpm <= 1.0) AND (WaterLpm <= 0.1) THEN
                    v_newState := 40;
                    v_StoppedSeen := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 135;
                    v_transitioned := TRUE;
                END_IF;
            40:
                IF RecordAccepted AND (RecordDurationSec >= 120.0) AND (RecordDurationSec <= 130.0) AND (RecordMinAmplitudeMm >= 2.0) AND (RecordMaxAmplitudeMm <= 4.0) THEN
                    v_newState := 45;
                    v_RecordSeen := TRUE;
                    v_ProcessGood := TRUE;
                    v_transitioned := TRUE;
                ELSIF TRUE THEN
                    v_newState := 45;
                    v_RecordSeen := TRUE;
                    v_RejectLatched := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 140;
                    v_transitioned := TRUE;
                END_IF;
            45:
                IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                    v_newState := 50;
                    v_RecordCleared := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 145;
                    v_transitioned := TRUE;
                END_IF;
            50:
                IF FlapOpen AND NOT FlapClosed THEN
                    v_newState := 55;
                    v_FlapOpened := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 150;
                    v_transitioned := TRUE;
                END_IF;
            55:
                IF SepBusy THEN
                    v_newState := 58;
                    v_SeparationStarted := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 155;
                    v_transitioned := TRUE;
                END_IF;
            58:
                IF NOT BowlStopped AND (MotorRpm >= 800.0) AND (MotorRpm <= 1000.0) THEN
                    v_newState := 60;
                    v_SeparationMotion := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 158;
                    v_transitioned := TRUE;
                END_IF;
            60:
                IF SepDone AND NOT SepBusy AND BowlPartsAbsent AND ScreenEmpty AND MediaRetained AND (BinCount = 10) THEN
                    v_newState := 65;
                    v_Accounted := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 15000 THEN
                    v_newState := 999;
                    v_error := 160;
                    v_transitioned := TRUE;
                END_IF;
            65:
                IF BowlStopped AND (MotorRpm <= 1.0) THEN
                    v_newState := 70;
                    v_SeparationStopped := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 165;
                    v_transitioned := TRUE;
                END_IF;
            70:
                IF SepReady AND NOT SepBusy AND NOT SepDone THEN
                    v_newState := 75;
                    v_SeparationCleared := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 170;
                    v_transitioned := TRUE;
                END_IF;
            75:
                IF FlapClosed AND NOT FlapOpen THEN
                    v_newState := 80;
                    v_FlapShut := TRUE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 175;
                    v_transitioned := TRUE;
                END_IF;
            80:
                IF ClampOpen AND NOT ClampClosed AND v_RejectLatched THEN
                    v_newState := 91;
                    v_Retained := FALSE;
                    v_transitioned := TRUE;
                ELSIF ClampOpen AND NOT ClampClosed AND v_ProcessGood AND NOT v_RejectLatched THEN
                    v_newState := 90;
                    v_Retained := FALSE;
                    v_transitioned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_newState := 999;
                    v_error := 180;
                    v_transitioned := TRUE;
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

ClampCloseCmd := ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 58) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 10)) OR ((v_state = 999) AND v_Retained AND NOT ClampOpen);

ClampOpenCmd := (v_state = 80) AND BowlStopped AND (MotorRpm <= 1.0) AND (WaterLpm <= 0.1) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SepReady AND NOT SepBusy AND NOT SepDone AND FlapClosed AND NOT FlapOpen AND BowlPartsAbsent AND ScreenEmpty AND MediaRetained AND (BinCount = 10) AND HandlingPermission;

WaterDemand := ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30));

FinishRunPermit := ((v_state = 25) OR (v_state = 30)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BatchQualified AND MediaQualified AND ScreenQualified AND GuardLocked AND BinDocked AND BinIdentityOK AND FlapClosed AND NOT FlapOpen AND WaterReady AND CompoundValid AND (WaterLpm >= 0.4) AND (WaterLpm <= 0.8) AND (CompoundPct >= 2.0) AND (CompoundPct <= 4.0);

SepRunPermit := ((v_state = 58) OR (v_state = 60)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BatchQualified AND MediaQualified AND ScreenQualified AND GuardLocked AND BinDocked AND BinIdentityOK AND FlapOpen AND NOT FlapClosed AND (WaterLpm <= 0.1) AND UnitReady AND NOT UnitBusy AND NOT UnitDone;

MotorStopRequest := ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 58) AND (v_state <> 60));

UnitExecute := (v_state = 20) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BatchQualified AND MediaQualified AND ScreenQualified AND GuardLocked AND BinDocked AND BinIdentityOK AND BowlStopped AND (MotorRpm <= 1.0) AND FlapClosed AND NOT FlapOpen AND WaterReady AND CompoundValid AND (WaterLpm >= 0.4) AND (WaterLpm <= 0.8) AND (CompoundPct >= 2.0) AND (CompoundPct <= 4.0) AND SepReady AND NOT SepBusy AND NOT SepDone;

UnitAck := (v_state = 45);
UnitAbort := (v_state = 999);

FlapOpenCmd := (v_state = 50) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BowlStopped AND (MotorRpm <= 1.0) AND (WaterLpm <= 0.1) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SepReady AND NOT SepBusy AND NOT SepDone;

FlapCloseCmd := (v_state = 75) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BowlStopped AND (MotorRpm <= 1.0) AND (WaterLpm <= 0.1) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SepReady AND NOT SepBusy AND NOT SepDone AND BowlPartsAbsent AND ScreenEmpty AND MediaRetained AND (BinCount = 10);

SepExecute := (v_state = 55) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BatchQualified AND MediaQualified AND ScreenQualified AND GuardLocked AND BinDocked AND BinIdentityOK AND BowlStopped AND (MotorRpm <= 1.0) AND (WaterLpm <= 0.1) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SepReady AND NOT SepBusy AND NOT SepDone AND FlapOpen AND NOT FlapClosed;

SepAck := (v_state = 70);
SepAbort := (v_state = 999);

QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
Quarantine := v_RejectLatched OR ((v_state = 999) AND v_Started);

UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND BowlStopped AND (MotorRpm <= 1.0) AND (WaterLpm <= 0.1) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SepReady AND NOT SepBusy AND NOT SepDone AND FlapClosed AND NOT FlapOpen AND BowlPartsAbsent AND ScreenEmpty AND MediaRetained AND (BinCount = 10) AND ClampOpen AND NOT ClampClosed AND HandlingPermission;

RequestedRecipe := 92;
SepRequestedRecipe := 93;

END_FUNCTION_BLOCK