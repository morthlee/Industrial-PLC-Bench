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
    AirOK : BOOL;
    SpindleStopped : BOOL;
    SpindleOriented : BOOL;
    ZAtChangeHeight : BOOL;
    ZClear : BOOL;
    ShuttleOut : BOOL;
    ShuttleAtSpindle : BOOL;
    SpindleClamped : BOOL;
    SpindleReleased : BOOL;
    SpindleToolPresent : BOOL;
    OldPocketLoaded : BOOL;
    NewPocketLoaded : BOOL;
    CarouselBusy : BOOL;
    MagazineAlarm : BOOL;
    CurrentPocket : DINT;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    OrientCmd : BOOL;
    ShuttleInCmd : BOOL;
    ShuttleOutCmd : BOOL;
    ToolReleaseCmd : BOOL;
    ToolClampCmd : BOOL;
    ZUpCmd : BOOL;
    ZDownCmd : BOOL;
    IndexExecute : BOOL;
    IndexAbort : BOOL;
    NewToolConfirmed : BOOL;
    TargetPocket : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_oldState : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_startEdge : BOOL := FALSE;
    v_error : DINT := 0;
    v_transferred : BOOL := FALSE;
    fb_edge : User_RiseEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    IF v_state = 999 THEN
        IF ResetCmd AND SafetyOK AND AirOK AND NOT MagazineAlarm AND SpindleStopped AND ZAtChangeHeight AND NOT ZClear AND ShuttleOut AND NOT ShuttleAtSpindle AND SpindleClamped AND NOT SpindleReleased AND SpindleToolPresent AND NOT CarouselBusy THEN
            v_transferred := FALSE;
            v_error := 0;
            v_state := 0;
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
        ELSIF NOT AirOK THEN
            v_state := 999;
            v_error := 5;
        ELSIF MagazineAlarm THEN
            v_state := 999;
            v_error := 6;
        ELSIF (ShuttleOut AND ShuttleAtSpindle) OR (ZAtChangeHeight AND ZClear) OR (SpindleClamped AND SpindleReleased) THEN
            v_state := 999;
            v_error := 10;
        ELSIF ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 999)) AND NOT SpindleStopped THEN
            v_state := 999;
            v_error := 11;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 100)) AND NOT SpindleOriented THEN
            v_state := 999;
            v_error := 12;
        ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80)) AND NOT ShuttleAtSpindle THEN
            v_state := 999;
            v_error := 13;
        ELSIF ((v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND NOT SpindleReleased THEN
            v_state := 999;
            v_error := 14;
        ELSIF ((v_state = 50) OR (v_state = 60)) AND (NOT ZClear OR SpindleToolPresent) THEN
            v_state := 999;
            v_error := 15;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 80) OR (v_state = 100)) AND NOT ZAtChangeHeight THEN
            v_state := 999;
            v_error := 16;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 80) OR (v_state = 100)) AND NOT SpindleToolPresent THEN
            v_state := 999;
            v_error := 17;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 100)) AND NOT SpindleClamped THEN
            v_state := 999;
            v_error := 18;
        ELSIF ((v_state = 70) OR (v_state = 80) OR (v_state = 100)) AND CurrentPocket <> 2 THEN
            v_state := 999;
            v_error := 19;
        ELSIF ((v_state = 60) OR (v_state = 70)) AND NOT NewPocketLoaded THEN
            v_state := 999;
            v_error := 20;
        ELSIF ((v_state <> 50) AND (v_state <> 60) AND (v_state <> 999)) AND CarouselBusy THEN
            v_state := 999;
            v_error := 21;
        ELSIF ((v_state = 50) OR (v_state = 60)) AND NOT OldPocketLoaded THEN
            v_state := 999;
            v_error := 22;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND SpindleStopped AND ZAtChangeHeight AND ShuttleOut AND SpindleClamped AND SpindleToolPresent AND CurrentPocket = 1 AND NOT OldPocketLoaded AND NewPocketLoaded AND NOT CarouselBusy THEN
                        v_transferred := FALSE;
                        v_state := 10;
                    END_IF;
                10:
                    IF SpindleOriented THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF ShuttleAtSpindle THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF SpindleReleased THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF ZClear AND NOT SpindleToolPresent AND OldPocketLoaded THEN
                        v_state := 50;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                50:
                    IF CarouselBusy THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                60:
                    IF NOT CarouselBusy AND CurrentPocket = 2 AND NewPocketLoaded THEN
                        v_state := 70;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                70:
                    IF ZAtChangeHeight AND SpindleToolPresent THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                80:
                    IF SpindleClamped THEN
                        v_transferred := TRUE;
                        v_state := 100;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 180;
                    END_IF;
                100:
                    IF ShuttleOut AND v_transferred THEN
                        v_state := 90;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 200;
                    END_IF;
                90:
                    IF CycleAck THEN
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
    OrientCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 100)) AND SpindleStopped);
    ShuttleInCmd := ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80));
    ShuttleOutCmd := (v_state = 100) AND ZAtChangeHeight AND SpindleClamped AND SpindleToolPresent AND NOT CarouselBusy;
    ToolReleaseCmd := (((v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND ShuttleAtSpindle AND SpindleStopped AND SpindleOriented);
    ToolClampCmd := (v_state = 80) AND ZAtChangeHeight AND SpindleToolPresent;
    ZUpCmd := (v_state = 40) AND ShuttleAtSpindle AND SpindleReleased AND NOT CarouselBusy;
    ZDownCmd := (v_state = 70) AND ShuttleAtSpindle AND SpindleReleased AND NOT CarouselBusy AND CurrentPocket = 2;
    IndexExecute := (v_state = 50) AND ZClear AND ShuttleAtSpindle AND SpindleReleased AND NOT SpindleToolPresent;
    IndexAbort := (v_state = 999);
    NewToolConfirmed := (v_state = 90);
    TargetPocket := 2;
END_FUNCTION_BLOCK