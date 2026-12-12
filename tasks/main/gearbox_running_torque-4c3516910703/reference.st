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
    CouplingHome : BOOL;
    CouplingEngaged : BOOL;
    LubricationReady : BOOL;
    DriveReady : BOOL;
    DriveBusy : BOOL;
    DriveDone : BOOL;
    DriveStopped : BOOL;
    DriveAlarm : BOOL;
    WindowComplete : BOOL;
    ActiveProfile : DINT;
    MinTorqueNm : REAL;
    PeakTorqueNm : REAL;
    MeasuredAngleDeg : REAL;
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
    CouplingAdvanceCmd : BOOL;
    CouplingRetractCmd : BOOL;
    DriveExecute : BOOL;
    DriveAbort : BOOL;
    DriveAck : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    ProfileRequest : DINT;
END_VAR
VAR
    v_state : DINT;
    v_error : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_startEdge : BOOL;
    v_measured : BOOL;
    v_qualified : BOOL;
    v_rejectLatched : BOOL;
    v_oldState : DINT;
    fb_edge : User_RiseEdge;
END_VAR

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    IF v_state = 999 THEN
        IF ResetCmd THEN
            IF (SafetyOK AND AirOK AND CouplingHome AND NOT CouplingEngaged AND ClampOpen AND NOT ClampClosed AND DriveReady AND DriveStopped AND NOT DriveBusy AND NOT DriveDone AND NOT DriveAlarm) AND (NOT (MinTorqueNm <> MinTorqueNm) AND MinTorqueNm <= 3.4028234663852886e38 AND MinTorqueNm >= -3.4028234663852886e38) AND (NOT (PeakTorqueNm <> PeakTorqueNm) AND PeakTorqueNm <= 3.4028234663852886e38 AND PeakTorqueNm >= -3.4028234663852886e38) AND (NOT (MeasuredAngleDeg <> MeasuredAngleDeg) AND MeasuredAngleDeg <= 3.4028234663852886e38 AND MeasuredAngleDeg >= -3.4028234663852886e38) THEN
                v_measured := FALSE;
                v_qualified := FALSE;
                v_rejectLatched := FALSE;
                v_state := 0;
                v_error := 0;
            END_IF;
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
        ELSIF (MinTorqueNm <> MinTorqueNm) OR (MinTorqueNm > 3.4028234663852886e38) OR (MinTorqueNm < -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF (PeakTorqueNm <> PeakTorqueNm) OR (PeakTorqueNm > 3.4028234663852886e38) OR (PeakTorqueNm < -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF (MeasuredAngleDeg <> MeasuredAngleDeg) OR (MeasuredAngleDeg > 3.4028234663852886e38) OR (MeasuredAngleDeg < -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT AirOK THEN
            v_state := 999;
            v_error := 5;
        ELSIF ClampClosed AND ClampOpen THEN
            v_state := 999;
            v_error := 6;
        ELSIF CouplingHome AND CouplingEngaged THEN
            v_state := 999;
            v_error := 7;
        ELSIF DriveAlarm THEN
            v_state := 999;
            v_error := 8;
        ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 56) OR (v_state = 60)) AND NOT ClampClosed THEN
            v_state := 999;
            v_error := 9;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 56) OR (v_state = 60)) AND NOT WorkpiecePresent THEN
            v_state := 999;
            v_error := 10;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND NOT LubricationReady THEN
            v_state := 999;
            v_error := 11;
        ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 56)) AND NOT CouplingEngaged THEN
            v_state := 999;
            v_error := 12;
        ELSIF DriveBusy AND DriveDone THEN
            v_state := 999;
            v_error := 13;
        ELSIF ((v_state <> 30) AND (v_state <> 40) AND (v_state <> 50) AND (v_state <> 55) AND (v_state <> 999)) AND (DriveBusy OR NOT DriveStopped) THEN
            v_state := 999;
            v_error := 14;
        ELSIF ((v_state <> 30) AND (v_state <> 40) AND (v_state <> 50) AND (v_state <> 55) AND (v_state <> 999)) AND DriveDone THEN
            v_state := 999;
            v_error := 15;
        ELSIF (v_state = 30) AND DriveDone THEN
            v_state := 999;
            v_error := 16;
        ELSIF (v_state = 40) AND NOT DriveBusy AND NOT DriveDone THEN
            v_state := 999;
            v_error := 17;
        ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND (DriveBusy OR DriveDone) AND (ActiveProfile <> 1) THEN
            v_state := 999;
            v_error := 18;
        ELSIF (v_state = 50) AND NOT DriveDone THEN
            v_state := 999;
            v_error := 19;
        ELSIF (MinTorqueNm < 0.0) OR (PeakTorqueNm < 0.0) OR (MeasuredAngleDeg < 0.0) THEN
            v_state := 999;
            v_error := 20;
        ELSIF (v_state = 40) AND DriveDone AND (MinTorqueNm > PeakTorqueNm) THEN
            v_state := 999;
            v_error := 21;
        ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND (PeakTorqueNm > 6.0) THEN
            v_state := 999;
            v_error := 22;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND CouplingHome AND LubricationReady AND DriveReady AND DriveStopped AND NOT DriveBusy AND NOT DriveDone THEN
                        v_state := 10;
                        v_measured := FALSE;
                        v_qualified := FALSE;
                        v_rejectLatched := FALSE;
                    END_IF;
                10:
                    IF ClampClosed THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF CouplingEngaged THEN
                        v_state := 25;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                25:
                    IF DriveReady AND DriveStopped AND NOT DriveBusy AND NOT DriveDone THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 125;
                    END_IF;
                30:
                    IF DriveBusy THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF DriveDone AND NOT DriveBusy AND WindowComplete AND (MeasuredAngleDeg >= 450.0) AND (MeasuredAngleDeg <= 460.0) AND (MinTorqueNm >= 1.0) AND (PeakTorqueNm <= 4.0) THEN
                        v_state := 50;
                        v_measured := TRUE;
                        v_qualified := TRUE;
                    ELSIF DriveDone AND NOT DriveBusy THEN
                        v_state := 50;
                        v_measured := TRUE;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                50:
                    IF DriveStopped AND NOT DriveBusy THEN
                        v_state := 55;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                55:
                    IF DriveReady AND DriveStopped AND NOT DriveBusy AND NOT DriveDone THEN
                        v_state := 56;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 155;
                    END_IF;
                56:
                    IF DriveReady AND DriveStopped AND NOT DriveBusy AND NOT DriveDone THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 156;
                    END_IF;
                60:
                    IF CouplingHome AND DriveReady AND DriveStopped AND NOT DriveBusy AND NOT DriveDone THEN
                        v_state := 70;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                70:
                    IF ClampOpen AND v_measured AND v_qualified AND NOT v_rejectLatched THEN
                        v_state := 90;
                    ELSIF ClampOpen THEN
                        v_state := 91;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 170;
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 56) OR (v_state = 60));
    ClampOpenCmd := (v_state = 70) AND CouplingHome AND DriveStopped AND NOT DriveBusy;
    CouplingAdvanceCmd := (v_state = 20) AND DriveStopped AND NOT DriveBusy;
    CouplingRetractCmd := (v_state = 60) AND DriveReady AND DriveStopped AND NOT DriveBusy AND NOT DriveDone;
    DriveExecute := (v_state = 30);
    DriveAbort := (v_state = 999);
    DriveAck := (v_state = 55) AND DriveStopped AND NOT DriveBusy;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    IF (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) THEN
        ProfileRequest := 1;
    ELSE
        ProfileRequest := 0;
    END_IF;
END_FUNCTION_BLOCK