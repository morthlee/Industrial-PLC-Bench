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
    SlurryReady : BOOL;
    ClothAligned : BOOL;
    MembraneHealthy : BOOL;
    PackOpen : BOOL;
    PackClosed : BOOL;
    PackClamped : BOOL;
    TrayOpen : BOOL;
    TrayClosed : BOOL;
    FiltratePathOpen : BOOL;
    FeedValveClosed : BOOL;
    MembraneSupplyClosed : BOOL;
    AirValveClosed : BOOL;
    AirFlowOK : BOOL;
    ZeroEnergyPermit : BOOL;
    ConveyorReady : BOOL;
    ConveyorClear : BOOL;
    ShifterHome : BOOL;
    ShifterMoving : BOOL;
    CakeDischargeDone : BOOL;
    RecoveredEmpty : BOOL;
    ChamberBar : REAL;
    MembraneBar : REAL;
    FiltrateLpm : REAL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    ClosePackCmd : BOOL;
    ClampHoldCmd : BOOL;
    FiltrateOpenCmd : BOOL;
    FeedCmd : BOOL;
    SqueezeCmd : BOOL;
    BlowCmd : BOOL;
    DepressurizeCmd : BOOL;
    TrayCloseCmd : BOOL;
    TrayOpenCmd : BOOL;
    OpenPackCmd : BOOL;
    DischargeCmd : BOOL;
    ContainmentHold : BOOL;
    AbortRequest : BOOL;
    BatchRecordReady : BOOL;
    Quarantine : BOOL;
END_VAR
VAR
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_startEdge : BOOL;
    v_flowSeen : BOOL;
    v_filled : BOOL;
    v_squeezed : BOOL;
    v_dried : BOOL;
    v_depressurized : BOOL;
    v_discharged : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_faultTriggered : BOOL;
    v_faultCode : DINT;
    v_transitionDone : BOOL;
    fb_edge : User_RiseEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_faultTriggered := FALSE;
    v_faultCode := 0;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND RecoveredEmpty AND NOT WorkpiecePresent AND MembraneHealthy AND ClothAligned AND PackOpen AND NOT PackClosed AND NOT PackClamped AND ShifterHome AND NOT ShifterMoving AND ZeroEnergyPermit AND FeedValveClosed AND MembraneSupplyClosed AND AirValveClosed AND (ChamberBar <= 0.1) AND (MembraneBar <= 0.1)) AND (NOT (NOT (ChamberBar = ChamberBar) OR (ChamberBar > 3.4028234663852886E38) OR (ChamberBar < -3.4028234663852886E38))) AND (NOT (NOT (MembraneBar = MembraneBar) OR (MembraneBar > 3.4028234663852886E38) OR (MembraneBar < -3.4028234663852886E38))) AND (NOT (NOT (FiltrateLpm = FiltrateLpm) OR (FiltrateLpm > 3.4028234663852886E38) OR (FiltrateLpm < -3.4028234663852886E38)));
        IF ResetCmd AND v_resetGuard THEN
            v_flowSeen := FALSE;
            v_filled := FALSE;
            v_squeezed := FALSE;
            v_dried := FALSE;
            v_depressurized := FALSE;
            v_discharged := FALSE;
            v_error := 0;
            v_state := 0;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_faultTriggered := TRUE;
            v_faultCode := 1;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 2;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 3;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 4;
        ELSIF NOT (NOT (NOT (ChamberBar = ChamberBar) OR (ChamberBar > 3.4028234663852886E38) OR (ChamberBar < -3.4028234663852886E38))) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 900;
        ELSIF NOT (NOT (NOT (MembraneBar = MembraneBar) OR (MembraneBar > 3.4028234663852886E38) OR (MembraneBar < -3.4028234663852886E38))) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 901;
        ELSIF NOT (NOT (NOT (FiltrateLpm = FiltrateLpm) OR (FiltrateLpm > 3.4028234663852886E38) OR (FiltrateLpm < -3.4028234663852886E38))) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 902;
        ELSIF (ChamberBar < 0.0) OR (ChamberBar > 7.0) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 5;
        ELSIF (MembraneBar < 0.0) OR (MembraneBar > 10.0) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 6;
        ELSIF (FiltrateLpm < 0.0) OR (FiltrateLpm > 8.0) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 7;
        ELSIF ((PackOpen AND PackClosed) OR (TrayOpen AND TrayClosed)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 8;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND NOT (PackClosed AND PackClamped AND NOT PackOpen) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 9;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT (TrayClosed AND NOT TrayOpen) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 10;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND (NOT ClothAligned OR NOT MembraneHealthy) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 11;
        ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT FiltratePathOpen THEN
            v_faultTriggered := TRUE;
            v_faultCode := 12;
        ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90)) AND NOT FeedValveClosed THEN
            v_faultTriggered := TRUE;
            v_faultCode := 13;
        ELSIF ((v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND (MembraneBar < 8.0) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 14;
        ELSIF ((v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90)) AND NOT MembraneSupplyClosed THEN
            v_faultTriggered := TRUE;
            v_faultCode := 15;
        ELSIF (v_state = 60) AND (NOT AirFlowOK OR (ChamberBar < 2.0)) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 16;
        ELSIF ((v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90)) AND (NOT ZeroEnergyPermit OR NOT (FeedValveClosed AND MembraneSupplyClosed AND AirValveClosed AND (ChamberBar <= 0.1) AND (MembraneBar <= 0.1))) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 17;
        ELSIF ((v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND (NOT TrayOpen OR TrayClosed) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 18;
        ELSIF ((v_state = 80) OR (v_state = 85)) AND (NOT PackOpen OR PackClosed OR PackClamped OR NOT ConveyorReady) THEN
            v_faultTriggered := TRUE;
            v_faultCode := 19;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND CakeDischargeDone THEN
            v_faultTriggered := TRUE;
            v_faultCode := 20;
        END_IF;

        IF v_faultTriggered THEN
            v_state := 999;
            v_error := v_faultCode;
        ELSE
            v_transitionDone := FALSE;
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND SlurryReady AND ClothAligned AND MembraneHealthy AND PackOpen AND NOT PackClosed AND NOT PackClamped AND ShifterHome AND NOT ShifterMoving AND ConveyorReady AND NOT CakeDischargeDone AND FeedValveClosed AND MembraneSupplyClosed AND AirValveClosed AND (ChamberBar <= 0.1) AND (MembraneBar <= 0.1) THEN
                        v_flowSeen := FALSE;
                        v_filled := FALSE;
                        v_squeezed := FALSE;
                        v_dried := FALSE;
                        v_depressurized := FALSE;
                        v_discharged := FALSE;
                        v_state := 10;
                        v_transitionDone := TRUE;
                    END_IF;
                10:
                    IF PackClosed AND PackClamped AND NOT PackOpen AND TrayClosed AND NOT TrayOpen THEN
                        v_state := 20;
                        v_transitionDone := TRUE;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_state := 999;
                        v_error := 110;
                        v_transitionDone := TRUE;
                    END_IF;
                20:
                    IF FiltratePathOpen AND (ChamberBar >= 1.0) AND (FiltrateLpm >= 1.0) THEN
                        v_flowSeen := TRUE;
                        v_state := 25;
                        v_transitionDone := TRUE;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_state := 999;
                        v_error := 120;
                        v_transitionDone := TRUE;
                    END_IF;
                25:
                    IF (v_elapsedMs >= 30000) AND (ChamberBar >= 6.0) AND (FiltrateLpm <= 0.5) THEN
                        v_filled := TRUE;
                        v_state := 30;
                        v_transitionDone := TRUE;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_state := 999;
                        v_error := 125;
                        v_transitionDone := TRUE;
                    END_IF;
                30:
                    IF FeedValveClosed THEN
                        v_state := 40;
                        v_transitionDone := TRUE;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_state := 999;
                        v_error := 130;
                        v_transitionDone := TRUE;
                    END_IF;
                40:
                    IF MembraneBar >= 8.0 THEN
                        v_state := 45;
                        v_transitionDone := TRUE;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_state := 999;
                        v_error := 140;
                        v_transitionDone := TRUE;
                    END_IF;
                45:
                    IF (v_elapsedMs >= 20000) AND (FiltrateLpm <= 0.2) THEN
                        v_squeezed := TRUE;
                        v_state := 50;
                        v_transitionDone := TRUE;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_state := 999;
                        v_error := 145;
                        v_transitionDone := TRUE;
                    END_IF;
                50:
                    IF MembraneSupplyClosed THEN
                        v_state := 55;
                        v_transitionDone := TRUE;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_state := 999;
                        v_error := 150;
                        v_transitionDone := TRUE;
                    END_IF;
                55:
                    IF AirFlowOK AND (ChamberBar >= 2.0) THEN
                        v_state := 60;
                        v_transitionDone := TRUE;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_state := 999;
                        v_error := 155;
                        v_transitionDone := TRUE;
                    END_IF;
                60:
                    IF v_elapsedMs >= 10000 THEN
                        v_dried := TRUE;
                        v_state := 65;
                        v_transitionDone := TRUE;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_state := 999;
                        v_error := 160;
                        v_transitionDone := TRUE;
                    END_IF;
                65:
                    IF FeedValveClosed AND MembraneSupplyClosed AND AirValveClosed AND (ChamberBar <= 0.1) AND (MembraneBar <= 0.1) AND ZeroEnergyPermit THEN
                        v_depressurized := TRUE;
                        v_state := 70;
                        v_transitionDone := TRUE;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_state := 999;
                        v_error := 165;
                        v_transitionDone := TRUE;
                    END_IF;
                70:
                    IF TrayOpen AND NOT TrayClosed THEN
                        v_state := 75;
                        v_transitionDone := TRUE;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_state := 999;
                        v_error := 170;
                        v_transitionDone := TRUE;
                    END_IF;
                75:
                    IF PackOpen AND NOT PackClosed AND NOT PackClamped THEN
                        v_state := 80;
                        v_transitionDone := TRUE;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_state := 999;
                        v_error := 175;
                        v_transitionDone := TRUE;
                    END_IF;
                80:
                    IF CakeDischargeDone THEN
                        v_discharged := TRUE;
                        v_state := 85;
                        v_transitionDone := TRUE;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_state := 999;
                        v_error := 180;
                        v_transitionDone := TRUE;
                    END_IF;
                85:
                    IF ShifterHome AND NOT ShifterMoving AND ConveyorClear THEN
                        v_state := 90;
                        v_transitionDone := TRUE;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_state := 999;
                        v_error := 185;
                        v_transitionDone := TRUE;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent THEN
                        v_state := 0;
                        v_transitionDone := TRUE;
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
    ClosePackCmd := (v_state = 10);
    ClampHoldCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 999));
    FiltrateOpenCmd := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 999));
    FeedCmd := (((v_state = 20) OR (v_state = 25)) AND PackClosed AND PackClamped AND NOT PackOpen AND TrayClosed AND NOT TrayOpen AND FiltratePathOpen AND MembraneHealthy);
    SqueezeCmd := (((v_state = 40) OR (v_state = 45)) AND v_filled AND FeedValveClosed AND PackClosed AND PackClamped AND NOT PackOpen AND TrayClosed AND NOT TrayOpen AND FiltratePathOpen AND MembraneHealthy);
    BlowCmd := (((v_state = 55) OR (v_state = 60)) AND v_squeezed AND FeedValveClosed AND MembraneSupplyClosed AND PackClosed AND PackClamped AND NOT PackOpen AND TrayClosed AND NOT TrayOpen AND FiltratePathOpen AND (MembraneBar >= 8.0));
    DepressurizeCmd := ((v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 999));
    TrayCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65));
    TrayOpenCmd := (((v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND v_depressurized AND ZeroEnergyPermit AND FeedValveClosed AND MembraneSupplyClosed AND AirValveClosed AND (ChamberBar <= 0.1) AND (MembraneBar <= 0.1));
    OpenPackCmd := (((v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND v_depressurized AND ZeroEnergyPermit AND TrayOpen AND NOT TrayClosed AND FeedValveClosed AND MembraneSupplyClosed AND AirValveClosed AND (ChamberBar <= 0.1) AND (MembraneBar <= 0.1));
    DischargeCmd := ((v_state = 80) AND v_depressurized AND v_dried AND ZeroEnergyPermit AND ConveyorReady AND PackOpen AND NOT PackClosed AND NOT PackClamped AND TrayOpen AND NOT TrayClosed AND FeedValveClosed AND MembraneSupplyClosed AND AirValveClosed AND (ChamberBar <= 0.1) AND (MembraneBar <= 0.1));
    ContainmentHold := (v_state = 999);
    AbortRequest := (v_state = 999);
    BatchRecordReady := (v_state = 90);
    Quarantine := ((v_state = 999) AND v_flowSeen);
END_FUNCTION_BLOCK