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
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    ConductiveStockQualified : BOOL;
    PathQualified : BOOL;
    StartHoleQualified : BOOL;
    WireQualified : BOOL;
    GuideQualified : BOOL;
    CoreSupportQualified : BOOL;
    DatumQualified : BOOL;
    GuardLocked : BOOL;
    GeneratorReady : BOOL;
    GeneratorAlarm : BOOL;
    PulseActive : BOOL;
    PulseOffVerified : BOOL;
    WireThreaded : BOOL;
    WireBroken : BOOL;
    WireMoving : BOOL;
    WireStopped : BOOL;
    WireCleared : BOOL;
    TensionReleased : BOOL;
    AxisStopped : BOOL;
    AxisParked : BOOL;
    NozzleHome : BOOL;
    TankLevelOK : BOOL;
    TankEmpty : BOOL;
    FlushingOK : BOOL;
    FilterReady : BOOL;
    ResinReady : BOOL;
    WaterTempValid : BOOL;
    UnitReady : BOOL;
    UnitBusy : BOOL;
    UnitDone : BOOL;
    UnitAlarm : BOOL;
    ContourComplete : BOOL;
    CoreCaptured : BOOL;
    RecordComplete : BOOL;
    RecordAccepted : BOOL;
    PathCoverageComplete : BOOL;
    DischargeCoverageComplete : BOOL;
    CoreRobotReady : BOOL;
    CoreRobotBusy : BOOL;
    CoreRobotDone : BOOL;
    CoreRobotAlarm : BOOL;
    CoreRobotHome : BOOL;
    CoreGripped : BOOL;
    CoreInTray : BOOL;
    CoreAbsent : BOOL;
    CoreVacuumOff : BOOL;
    CoreRecordComplete : BOOL;
    HandlingPermission : BOOL;
    ConductivityUS : REAL;
    WaterTempC : REAL;
    WireTensionN : REAL;
    WireSpeedMMin : REAL;
    FlushLpm : REAL;
    PathLengthMm : REAL;
    RecordMaxConductivityUS : REAL;
    RecordMinTensionN : REAL;
    ResultRecipe : DINT;
    CoreRecipe : DINT;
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
    DielectricDemand : BOOL;
    FlushDemand : BOOL;
    WireFeedPermit : BOOL;
    WireStopRequest : BOOL;
    PulsePermit : BOOL;
    PowerOffRequest : BOOL;
    ContourFeedPermit : BOOL;
    UnitExecute : BOOL;
    UnitAck : BOOL;
    UnitAbort : BOOL;
    WireClearParkRequest : BOOL;
    DrainRequest : BOOL;
    CoreExecute : BOOL;
    CoreAck : BOOL;
    CoreAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    UnloadPermit : BOOL;
    RequestedRecipe : DINT;
    CoreRequestedRecipe : DINT;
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
    v_retained : BOOL;
    v_filled : BOOL;
    v_wireEstablished : BOOL;
    v_cycleStarted : BOOL;
    v_sparkSeen : BOOL;
    v_cutSeen : BOOL;
    v_offSeen : BOOL;
    v_wireStoppedSeen : BOOL;
    v_recordSeen : BOOL;
    v_processGood : BOOL;
    v_recordCleared : BOOL;
    v_clearanceSeen : BOOL;
    v_drained : BOOL;
    v_coreStarted : BOOL;
    v_coreSeen : BOOL;
    v_coreCleared : BOOL;
    v_robotReturned : BOOL;
    v_rejectLatched : BOOL;
    fb_edge : User_RiseEdge;
END_VAR

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND GeneratorReady AND NOT GeneratorAlarm AND NOT UnitAlarm AND NOT CoreRobotAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND (FlushLpm <= 0.1) AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff) AND (ConductivityUS = ConductivityUS AND (ConductivityUS <= 3.4028234663852886e38) AND (ConductivityUS >= -3.4028234663852886e38)) AND (WaterTempC = WaterTempC AND (WaterTempC <= 3.4028234663852886e38) AND (WaterTempC >= -3.4028234663852886e38)) AND (WireTensionN = WireTensionN AND (WireTensionN <= 3.4028234663852886e38) AND (WireTensionN >= -3.4028234663852886e38)) AND (WireSpeedMMin = WireSpeedMMin AND (WireSpeedMMin <= 3.4028234663852886e38) AND (WireSpeedMMin >= -3.4028234663852886e38)) AND (FlushLpm = FlushLpm AND (FlushLpm <= 3.4028234663852886e38) AND (FlushLpm >= -3.4028234663852886e38)) AND (PathLengthMm = PathLengthMm AND (PathLengthMm <= 3.4028234663852886e38) AND (PathLengthMm >= -3.4028234663852886e38)) AND (RecordMaxConductivityUS = RecordMaxConductivityUS AND (RecordMaxConductivityUS <= 3.4028234663852886e38) AND (RecordMaxConductivityUS >= -3.4028234663852886e38)) AND (RecordMinTensionN = RecordMinTensionN AND (RecordMinTensionN <= 3.4028234663852886e38) AND (RecordMinTensionN >= -3.4028234663852886e38));
        IF ResetCmd AND v_resetGuard THEN
            v_retained := FALSE;
            v_filled := FALSE;
            v_wireEstablished := FALSE;
            v_cycleStarted := FALSE;
            v_sparkSeen := FALSE;
            v_cutSeen := FALSE;
            v_offSeen := FALSE;
            v_wireStoppedSeen := FALSE;
            v_recordSeen := FALSE;
            v_processGood := FALSE;
            v_recordCleared := FALSE;
            v_clearanceSeen := FALSE;
            v_drained := FALSE;
            v_coreStarted := FALSE;
            v_coreSeen := FALSE;
            v_coreCleared := FALSE;
            v_robotReturned := FALSE;
            v_rejectLatched := FALSE;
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
        ELSIF NOT (ConductivityUS = ConductivityUS AND (ConductivityUS <= 3.4028234663852886e38) AND (ConductivityUS >= -3.4028234663852886e38)) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (WaterTempC = WaterTempC AND (WaterTempC <= 3.4028234663852886e38) AND (WaterTempC >= -3.4028234663852886e38)) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (WireTensionN = WireTensionN AND (WireTensionN <= 3.4028234663852886e38) AND (WireTensionN >= -3.4028234663852886e38)) THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT (WireSpeedMMin = WireSpeedMMin AND (WireSpeedMMin <= 3.4028234663852886e38) AND (WireSpeedMMin >= -3.4028234663852886e38)) THEN
            v_state := 999;
            v_error := 903;
        ELSIF NOT (FlushLpm = FlushLpm AND (FlushLpm <= 3.4028234663852886e38) AND (FlushLpm >= -3.4028234663852886e38)) THEN
            v_state := 999;
            v_error := 904;
        ELSIF NOT (PathLengthMm = PathLengthMm AND (PathLengthMm <= 3.4028234663852886e38) AND (PathLengthMm >= -3.4028234663852886e38)) THEN
            v_state := 999;
            v_error := 905;
        ELSIF NOT (RecordMaxConductivityUS = RecordMaxConductivityUS AND (RecordMaxConductivityUS <= 3.4028234663852886e38) AND (RecordMaxConductivityUS >= -3.4028234663852886e38)) THEN
            v_state := 999;
            v_error := 906;
        ELSIF NOT (RecordMinTensionN = RecordMinTensionN AND (RecordMinTensionN <= 3.4028234663852886e38) AND (RecordMinTensionN >= -3.4028234663852886e38)) THEN
            v_state := 999;
            v_error := 907;
        ELSIF (NOT GeneratorReady) OR GeneratorAlarm OR UnitAlarm OR CoreRobotAlarm THEN
            v_state := 999;
            v_error := 5;
        ELSIF (ClampOpen AND ClampClosed) OR (PulseActive AND PulseOffVerified) OR (WireMoving AND WireStopped) OR (UnitBusy AND UnitDone) OR (CoreRobotBusy AND CoreRobotDone) OR (TankEmpty AND TankLevelOK) THEN
            v_state := 999;
            v_error := 6;
        ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND (NOT WorkpiecePresent OR NOT (ConductiveStockQualified AND PathQualified AND StartHoleQualified AND WireQualified AND GuideQualified AND CoreSupportQualified AND DatumQualified AND GuardLocked AND FilterReady AND ResinReady)) THEN
            v_state := 999;
            v_error := 7;
        ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
            v_state := 999;
            v_error := 8;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (TankLevelOK AND NOT TankEmpty AND (ConductivityUS >= 5.0) AND (ConductivityUS <= 15.0) AND WaterTempValid AND (WaterTempC >= 18.0) AND (WaterTempC <= 24.0)) THEN
            v_state := 999;
            v_error := 9;
        ELSIF ((v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35)) AND (NOT (WireThreaded AND NOT WireBroken AND WireMoving AND NOT WireStopped AND (WireSpeedMMin >= 4.0) AND (WireSpeedMMin <= 6.0) AND (WireTensionN >= 8.0) AND (WireTensionN <= 12.0)) OR NOT (FlushingOK AND (FlushLpm >= 2.0) AND (FlushLpm <= 4.0))) THEN
            v_state := 999;
            v_error := 10;
        ELSIF WireBroken AND ((v_state <> 0) AND (v_state <> 55) AND (v_state <> 60) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 75) AND (v_state <> 80) AND (v_state <> 85) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_state := 999;
            v_error := 11;
        ELSIF PulseActive AND ((v_state <> 28) AND (v_state <> 30) AND (v_state <> 35)) THEN
            v_state := 999;
            v_error := 12;
        ELSIF (v_state = 30) AND NOT PulseActive THEN
            v_state := 999;
            v_error := 13;
        ELSIF ContourComplete AND (v_state = 30) AND NOT CoreCaptured THEN
            v_state := 999;
            v_error := 14;
        ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT CoreCaptured THEN
            v_state := 999;
            v_error := 15;
        ELSIF (UnitBusy AND ((v_state <> 25) AND (v_state <> 28) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 45))) OR (UnitDone AND ((v_state <> 45) AND (v_state <> 50))) THEN
            v_state := 999;
            v_error := 16;
        ELSIF ((v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45)) AND NOT UnitBusy AND NOT UnitDone THEN
            v_state := 999;
            v_error := 17;
        ELSIF UnitDone AND (NOT RecordComplete OR NOT PathCoverageComplete OR NOT DischargeCoverageComplete OR ResultRecipe <> 90) THEN
            v_state := 999;
            v_error := 18;
        ELSIF ((v_state <> 25) AND (v_state <> 28) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
            v_state := 999;
            v_error := 19;
        ELSIF ((v_state <> 65) AND (v_state <> 70) AND (v_state <> 75) AND (v_state <> 80) AND (v_state <> 999)) AND NOT (CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff) THEN
            v_state := 999;
            v_error := 20;
        ELSIF (CoreRobotBusy AND ((v_state <> 65) AND (v_state <> 70))) OR (CoreRobotDone AND ((v_state <> 70) AND (v_state <> 75))) THEN
            v_state := 999;
            v_error := 21;
        ELSIF (v_state = 70) AND NOT CoreRobotBusy AND NOT CoreRobotDone THEN
            v_state := 999;
            v_error := 22;
        ELSIF CoreRobotDone AND (NOT CoreRecordComplete OR CoreRecipe <> 91 OR NOT CoreInTray OR NOT CoreAbsent) THEN
            v_state := 999;
            v_error := 23;
        ELSIF ((v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND (NOT (PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone) OR NOT (TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND (FlushLpm <= 0.1))) THEN
            v_state := 999;
            v_error := 24;
        ELSIF (v_state = 70) AND NOT CoreInTray AND NOT CoreGripped THEN
            v_state := 999;
            v_error := 25;
        ELSIF (ConductivityUS < 0.0) OR (ConductivityUS > 100.0) OR (WaterTempC < 0.0) OR (WaterTempC > 60.0) OR (WireTensionN < 0.0) OR (WireTensionN > 30.0) OR (WireSpeedMMin < 0.0) OR (WireSpeedMMin > 20.0) OR (FlushLpm < 0.0) OR (FlushLpm > 10.0) OR (PathLengthMm < 0.0) OR (PathLengthMm > 50.0) OR (RecordMaxConductivityUS < 0.0) OR (RecordMaxConductivityUS > 100.0) OR (RecordMinTensionN < 0.0) OR (RecordMinTensionN > 30.0) THEN
            v_state := 999;
            v_error := 26;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ConductiveStockQualified AND PathQualified AND StartHoleQualified AND WireQualified AND GuideQualified AND CoreSupportQualified AND DatumQualified AND GuardLocked AND FilterReady AND ResinReady AND ClampOpen AND NOT ClampClosed AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND WireThreaded AND NOT WireBroken AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND (FlushLpm <= 0.1) AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff THEN
                        v_state := 10;
                        v_retained := FALSE;
                        v_filled := FALSE;
                        v_wireEstablished := FALSE;
                        v_cycleStarted := FALSE;
                        v_sparkSeen := FALSE;
                        v_cutSeen := FALSE;
                        v_offSeen := FALSE;
                        v_wireStoppedSeen := FALSE;
                        v_recordSeen := FALSE;
                        v_processGood := FALSE;
                        v_recordCleared := FALSE;
                        v_clearanceSeen := FALSE;
                        v_drained := FALSE;
                        v_coreStarted := FALSE;
                        v_coreSeen := FALSE;
                        v_coreCleared := FALSE;
                        v_robotReturned := FALSE;
                        v_rejectLatched := FALSE;
                    END_IF;
                10:
                    IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
                        v_state := 15;
                        v_retained := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                15:
                    IF TankLevelOK AND NOT TankEmpty AND (ConductivityUS >= 5.0) AND (ConductivityUS <= 15.0) AND WaterTempValid AND (WaterTempC >= 18.0) AND (WaterTempC <= 24.0) THEN
                        v_state := 20;
                        v_filled := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 115;
                    END_IF;
                20:
                    IF WireThreaded AND NOT WireBroken AND WireMoving AND NOT WireStopped AND (WireSpeedMMin >= 4.0) AND (WireSpeedMMin <= 6.0) AND (WireTensionN >= 8.0) AND (WireTensionN <= 12.0) AND FlushingOK AND (FlushLpm >= 2.0) AND (FlushLpm <= 4.0) THEN
                        v_state := 25;
                        v_wireEstablished := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                25:
                    IF UnitBusy THEN
                        v_state := 28;
                        v_cycleStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 125;
                    END_IF;
                28:
                    IF PulseActive AND NOT PulseOffVerified THEN
                        v_state := 30;
                        v_sparkSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 128;
                    END_IF;
                30:
                    IF ContourComplete AND AxisStopped AND CoreCaptured THEN
                        v_state := 35;
                        v_cutSeen := TRUE;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                35:
                    IF PulseOffVerified AND NOT PulseActive THEN
                        v_state := 40;
                        v_offSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 135;
                    END_IF;
                40:
                    IF WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND TensionReleased THEN
                        v_state := 45;
                        v_wireStoppedSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                45:
                    IF UnitDone AND NOT UnitBusy AND RecordAccepted AND (PathLengthMm >= 19.9) AND (PathLengthMm <= 20.1) AND (RecordMaxConductivityUS <= 15.0) AND (RecordMinTensionN >= 8.0) THEN
                        v_state := 50;
                        v_recordSeen := TRUE;
                        v_processGood := TRUE;
                    ELSIF UnitDone AND NOT UnitBusy THEN
                        v_state := 50;
                        v_recordSeen := TRUE;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 145;
                    END_IF;
                50:
                    IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_state := 55;
                        v_recordCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                55:
                    IF PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
                        v_state := 60;
                        v_clearanceSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 155;
                    END_IF;
                60:
                    IF TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND (FlushLpm <= 0.1) THEN
                        v_state := 65;
                        v_drained := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                65:
                    IF CoreRobotBusy AND CoreGripped THEN
                        v_state := 70;
                        v_coreStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 165;
                    END_IF;
                70:
                    IF CoreRobotDone AND NOT CoreRobotBusy AND CoreInTray AND CoreAbsent THEN
                        v_state := 75;
                        v_coreSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                75:
                    IF CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone THEN
                        v_state := 80;
                        v_coreCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 175;
                    END_IF;
                80:
                    IF CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff THEN
                        v_state := 85;
                        v_robotReturned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 180;
                    END_IF;
                85:
                    IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
                        v_state := 91;
                        v_retained := FALSE;
                    ELSIF ClampOpen AND NOT ClampClosed AND v_processGood AND NOT v_rejectLatched THEN
                        v_state := 90;
                        v_retained := FALSE;
                    ELSIF v_elapsedMs >= 5000 THEN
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
    ClampCloseCmd := ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 10)) OR ((v_state = 999) AND v_retained AND NOT ClampOpen);
    ClampOpenCmd := (v_state = 85) AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND (FlushLpm <= 0.1) AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND CoreAbsent AND CoreInTray AND HandlingPermission;
    DielectricDemand := ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) OR NOT (PulseOffVerified AND NOT PulseActive);
    FlushDemand := ((v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35)) OR NOT (PulseOffVerified AND NOT PulseActive);
    WireFeedPermit := ((v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ConductiveStockQualified AND PathQualified AND StartHoleQualified AND WireQualified AND GuideQualified AND CoreSupportQualified AND DatumQualified AND GuardLocked AND FilterReady AND ResinReady AND TankLevelOK AND NOT TankEmpty AND (ConductivityUS >= 5.0) AND (ConductivityUS <= 15.0) AND WaterTempValid AND (WaterTempC >= 18.0) AND (WaterTempC <= 24.0) AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND NOT WireBroken;
    WireStopRequest := ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 28) AND (v_state <> 30) AND (v_state <> 35));
    PulsePermit := ((v_state = 28) OR (v_state = 30)) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ConductiveStockQualified AND PathQualified AND StartHoleQualified AND WireQualified AND GuideQualified AND CoreSupportQualified AND DatumQualified AND GuardLocked AND FilterReady AND ResinReady AND TankLevelOK AND NOT TankEmpty AND (ConductivityUS >= 5.0) AND (ConductivityUS <= 15.0) AND WaterTempValid AND (WaterTempC >= 18.0) AND (WaterTempC <= 24.0) AND FlushingOK AND (FlushLpm >= 2.0) AND (FlushLpm <= 4.0) AND WireThreaded AND NOT WireBroken AND WireMoving AND NOT WireStopped AND (WireSpeedMMin >= 4.0) AND (WireSpeedMMin <= 6.0) AND (WireTensionN >= 8.0) AND (WireTensionN <= 12.0) AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff;
    PowerOffRequest := ((v_state <> 28) AND (v_state <> 30));
    ContourFeedPermit := (v_state = 30) AND PulseActive AND NOT PulseOffVerified AND UnitBusy AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ConductiveStockQualified AND PathQualified AND StartHoleQualified AND WireQualified AND GuideQualified AND CoreSupportQualified AND DatumQualified AND GuardLocked AND FilterReady AND ResinReady AND TankLevelOK AND NOT TankEmpty AND (ConductivityUS >= 5.0) AND (ConductivityUS <= 15.0) AND WaterTempValid AND (WaterTempC >= 18.0) AND (WaterTempC <= 24.0) AND FlushingOK AND (FlushLpm >= 2.0) AND (FlushLpm <= 4.0) AND WireThreaded AND NOT WireBroken AND WireMoving AND NOT WireStopped AND (WireSpeedMMin >= 4.0) AND (WireSpeedMMin <= 6.0) AND (WireTensionN >= 8.0) AND (WireTensionN <= 12.0) AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff;
    UnitExecute := (v_state = 25) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND ConductiveStockQualified AND PathQualified AND StartHoleQualified AND WireQualified AND GuideQualified AND CoreSupportQualified AND DatumQualified AND GuardLocked AND FilterReady AND ResinReady AND TankLevelOK AND NOT TankEmpty AND (ConductivityUS >= 5.0) AND (ConductivityUS <= 15.0) AND WaterTempValid AND (WaterTempC >= 18.0) AND (WaterTempC <= 24.0) AND FlushingOK AND (FlushLpm >= 2.0) AND (FlushLpm <= 4.0) AND WireThreaded AND NOT WireBroken AND WireMoving AND NOT WireStopped AND (WireSpeedMMin >= 4.0) AND (WireSpeedMMin <= 6.0) AND (WireTensionN >= 8.0) AND (WireTensionN <= 12.0) AND PulseOffVerified AND NOT PulseActive AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff;
    UnitAck := (v_state = 50);
    UnitAbort := (v_state = 999);
    WireClearParkRequest := (v_state = 55) AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND TensionReleased AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff;
    DrainRequest := ((v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone;
    CoreExecute := (v_state = 65) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND (FlushLpm <= 0.1) AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND CoreCaptured;
    CoreAck := (v_state = 75);
    CoreAbort := (v_state = 999);
    RequestedRecipe := 90;
    CoreRequestedRecipe := 91;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := v_rejectLatched OR ((v_state = 999) AND v_cycleStarted);
    UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND PulseOffVerified AND NOT PulseActive AND WireStopped AND NOT WireMoving AND (WireSpeedMMin <= 0.1) AND WireCleared AND TensionReleased AND AxisStopped AND AxisParked AND NozzleHome AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND TankEmpty AND NOT TankLevelOK AND NOT FlushingOK AND (FlushLpm <= 0.1) AND CoreRobotReady AND NOT CoreRobotBusy AND NOT CoreRobotDone AND CoreRobotHome AND CoreVacuumOff AND ClampOpen AND NOT ClampClosed AND CoreAbsent AND HandlingPermission;

END_FUNCTION_BLOCK