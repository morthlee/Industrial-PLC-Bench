FUNCTION_BLOCK User_RiseEdge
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
    RecipeQualified : BOOL;
    InstrumentHealthy : BOOL;
    ReceiverCapacityOK : BOOL;
    ProductSupplyClosed : BOOL;
    LauncherLocked : BOOL;
    ReceiverLocked : BOOL;
    ReceiverOpen : BOOL;
    AirOpen : BOOL;
    AirClosed : BOOL;
    VentOpen : BOOL;
    VentClosed : BOOL;
    RouteOpen : BOOL;
    RouteClosed : BOOL;
    PigHome : BOOL;
    PigReceived : BOOL;
    PigRemoved : BOOL;
    LineBar : REAL;
    ReceiverBar : REAL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    RecoveryRouteCmd : BOOL;
    AirCmd : BOOL;
    VentCmd : BOOL;
    ReceiverUnlockPermit : BOOL;
    RecoveryComplete : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_departed : BOOL := FALSE;
    v_arrived : BOOL := FALSE;
    v_vented : BOOL := FALSE;
    v_removed : BOOL := FALSE;
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    fb_edge : User_RiseEdge;
END_VAR

v_oldState := v_state;

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_elapsedMs := v_elapsedMs + CycleMs;

IF v_state = 999 THEN
    IF ResetCmd THEN
        IF (SafetyOK AND InstrumentHealthy AND ProductSupplyClosed AND LauncherLocked AND ReceiverLocked AND NOT ReceiverOpen AND AirClosed AND NOT AirOpen AND VentOpen AND NOT VentClosed AND LineBar <= 0.1 AND ReceiverBar <= 0.1 AND RouteClosed AND NOT RouteOpen) AND (LineBar = LineBar AND LineBar <= 3.4028234663852886e38 AND LineBar >= -3.4028234663852886e38) AND (ReceiverBar = ReceiverBar AND ReceiverBar <= 3.4028234663852886e38 AND ReceiverBar >= -3.4028234663852886e38) THEN
            v_departed := FALSE;
            v_arrived := FALSE;
            v_vented := FALSE;
            v_removed := FALSE;
            v_error := 0;
            v_state := 0;
        END_IF;
    END_IF;
ELSE
    IF NOT SafetyOK THEN
        v_error := 1;
        v_state := 999;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90)) THEN
        v_error := 2;
        v_state := 999;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90)) THEN
        v_error := 3;
        v_state := 999;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_error := 4;
        v_state := 999;
    ELSIF NOT (LineBar = LineBar AND LineBar <= 3.4028234663852886e38 AND LineBar >= -3.4028234663852886e38) THEN
        v_error := 900;
        v_state := 999;
    ELSIF NOT (ReceiverBar = ReceiverBar AND ReceiverBar <= 3.4028234663852886e38 AND ReceiverBar >= -3.4028234663852886e38) THEN
        v_error := 901;
        v_state := 999;
    ELSIF (v_state <> 0) AND NOT (RecipeQualified AND InstrumentHealthy AND ReceiverCapacityOK AND ProductSupplyClosed AND LauncherLocked) THEN
        v_error := 5;
        v_state := 999;
    ELSIF (AirOpen AND AirClosed) OR (VentOpen AND VentClosed) OR (RouteOpen AND RouteClosed) OR (ReceiverOpen AND ReceiverLocked) OR (PigHome AND PigReceived) THEN
        v_error := 6;
        v_state := 999;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 90)) AND NOT (ReceiverLocked AND NOT ReceiverOpen) THEN
        v_error := 7;
        v_state := 999;
    ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND NOT (VentClosed AND NOT VentOpen AND RouteOpen AND NOT RouteClosed) THEN
        v_error := 8;
        v_state := 999;
    ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND NOT (RouteOpen AND NOT RouteClosed) THEN
        v_error := 9;
        v_state := 999;
    ELSIF ((v_state = 40) OR (v_state = 50)) AND (NOT AirOpen OR AirClosed OR LineBar < 2.0) THEN
        v_error := 10;
        v_state := 999;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND PigReceived THEN
        v_error := 11;
        v_state := 999;
    ELSIF ((v_state = 75) OR (v_state = 80) OR (v_state = 82) OR (v_state = 85) OR (v_state = 90)) AND NOT (AirClosed AND NOT AirOpen AND VentOpen AND NOT VentClosed AND LineBar <= 0.1 AND ReceiverBar <= 0.1) THEN
        v_error := 12;
        v_state := 999;
    ELSIF ((v_state = 80) OR (v_state = 82) OR (v_state = 85) OR (v_state = 90)) AND NOT (RouteClosed AND NOT RouteOpen) THEN
        v_error := 13;
        v_state := 999;
    ELSIF ((v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND PigRemoved THEN
        v_error := 14;
        v_state := 999;
    ELSIF (LineBar < 0.0) OR (LineBar > 4.5) OR (ReceiverBar < 0.0) OR (ReceiverBar > 4.5) THEN
        v_error := 15;
        v_state := 999;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND RecipeQualified AND InstrumentHealthy AND ReceiverCapacityOK AND ProductSupplyClosed AND LauncherLocked AND ReceiverLocked AND NOT ReceiverOpen AND AirClosed AND NOT AirOpen AND VentOpen AND NOT VentClosed AND LineBar <= 0.1 AND ReceiverBar <= 0.1 AND RouteClosed AND NOT RouteOpen AND PigHome AND NOT PigReceived AND NOT PigRemoved THEN
                    v_state := 10;
                    v_departed := FALSE;
                    v_arrived := FALSE;
                    v_vented := FALSE;
                    v_removed := FALSE;
                END_IF;
            10:
                IF RouteOpen AND NOT RouteClosed AND ReceiverLocked AND NOT ReceiverOpen AND AirClosed AND NOT AirOpen THEN
                    v_state := 20;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 110;
                END_IF;
            20:
                IF VentClosed AND NOT VentOpen AND RouteOpen AND NOT RouteClosed AND ReceiverLocked AND NOT ReceiverOpen AND AirClosed AND NOT AirOpen AND PigHome AND NOT PigReceived THEN
                    v_state := 30;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            30:
                IF AirOpen AND NOT AirClosed AND LineBar >= 2.0 AND LineBar <= 3.5 THEN
                    v_state := 40;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            40:
                IF NOT PigHome AND NOT PigReceived THEN
                    v_state := 50;
                    v_departed := TRUE;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            50:
                IF PigReceived AND NOT PigHome AND NOT PigRemoved THEN
                    v_state := 60;
                    v_arrived := TRUE;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            60:
                IF AirClosed AND NOT AirOpen THEN
                    v_state := 70;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            70:
                IF AirClosed AND NOT AirOpen AND VentOpen AND NOT VentClosed AND LineBar <= 0.1 AND ReceiverBar <= 0.1 AND PigReceived AND NOT PigRemoved THEN
                    v_state := 75;
                    v_vented := TRUE;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 170;
                END_IF;
            75:
                IF RouteClosed AND NOT RouteOpen AND AirClosed AND NOT AirOpen AND VentOpen AND NOT VentClosed AND LineBar <= 0.1 AND ReceiverBar <= 0.1 AND PigReceived AND NOT PigRemoved THEN
                    v_state := 80;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 175;
                END_IF;
            80:
                IF ReceiverOpen AND NOT ReceiverLocked AND NOT PigRemoved THEN
                    v_state := 82;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 180;
                END_IF;
            82:
                IF PigRemoved AND NOT PigReceived THEN
                    v_state := 85;
                    v_removed := TRUE;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 182;
                END_IF;
            85:
                IF ReceiverLocked AND NOT ReceiverOpen AND AirClosed AND NOT AirOpen AND VentOpen AND NOT VentClosed AND LineBar <= 0.1 AND ReceiverBar <= 0.1 AND RouteClosed AND NOT RouteOpen THEN
                    v_state := 90;
                ELSIF v_elapsedMs >= 60000 THEN
                    v_state := 999;
                    v_error := 185;
                END_IF;
            90:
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
RecoveryRouteCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70));
AirCmd := ((v_state = 30) OR (v_state = 40) OR (v_state = 50));
VentCmd := ((v_state = 0) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 82) OR (v_state = 85) OR (v_state = 90) OR (v_state = 999));
ReceiverUnlockPermit := ((v_state = 80) OR (v_state = 82));
RecoveryComplete := (v_state = 90);

END_FUNCTION_BLOCK