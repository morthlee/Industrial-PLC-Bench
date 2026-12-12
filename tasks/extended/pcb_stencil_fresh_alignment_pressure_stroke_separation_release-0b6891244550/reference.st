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
    RecipeQualified : BOOL;
    StencilVerified : BOOL;
    PasteQualified : BOOL;
    GuardLocked : BOOL;
    SupportUp : BOOL;
    ClampClosed : BOOL;
    ClampOpen : BOOL;
    VisionReady : BOOL;
    VisionBusy : BOOL;
    VisionDone : BOOL;
    VisionValid : BOOL;
    FiducialsOK : BOOL;
    BoardAtStencil : BOOL;
    BoardSeparated : BOOL;
    SqueegeeUp : BOOL;
    StrokeHome : BOOL;
    StrokeMoving : BOOL;
    StrokeComplete : BOOL;
    AxisStopped : BOOL;
    ReceiverReady : BOOL;
    AxisAlarm : BOOL;
    RecoveredSafe : BOOL;
    BoardId : DINT;
    VisionBoardId : DINT;
    ForceN : REAL;
    SpeedMmS : REAL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    SupportRequest : BOOL;
    ClampRequest : BOOL;
    VisionStart : BOOL;
    VisionAck : BOOL;
    ContactRequest : BOOL;
    PrintRequest : BOOL;
    SeparateRequest : BOOL;
    UnclampRequest : BOOL;
    ReleaseBoard : BOOL;
    Abort : BOOL;
    Quarantine : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_supported : BOOL := FALSE;
    v_alignSeen : BOOL := FALSE;
    v_aligned : BOOL := FALSE;
    v_alignCleared : BOOL := FALSE;
    v_contacted : BOOL := FALSE;
    v_strokeStarted : BOOL := FALSE;
    v_printed : BOOL := FALSE;
    v_separated : BOOL := FALSE;
    v_released : BOOL := FALSE;
    v_heldBoard : DINT := 0;
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    v_faultCode : DINT := 0;
    v_resetGuard : BOOL := FALSE;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

IF v_state = 999 THEN
    v_resetGuard := (SafetyOK AND RecoveredSafe AND BoardSeparated AND NOT BoardAtStencil AND SqueegeeUp AND AxisStopped AND NOT StrokeMoving AND ClampOpen AND NOT ClampClosed AND VisionReady AND NOT VisionBusy AND NOT VisionDone AND NOT AxisAlarm)
                    AND (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38)
                    AND (SpeedMmS = SpeedMmS AND SpeedMmS <= 3.4028234663852886e38 AND SpeedMmS >= -3.4028234663852886e38);
    IF ResetCmd AND v_resetGuard THEN
        v_supported := FALSE;
        v_alignSeen := FALSE;
        v_aligned := FALSE;
        v_alignCleared := FALSE;
        v_contacted := FALSE;
        v_strokeStarted := FALSE;
        v_printed := FALSE;
        v_separated := FALSE;
        v_released := FALSE;
        v_heldBoard := 0;
        v_state := 0;
        v_error := 0;
    END_IF;
ELSE
    v_faultCode := 0;
    IF NOT SafetyOK THEN
        v_faultCode := 1;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90)) THEN
        v_faultCode := 2;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90)) THEN
        v_faultCode := 3;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_faultCode := 4;
    ELSIF NOT (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38) THEN
        v_faultCode := 900;
    ELSIF NOT (SpeedMmS = SpeedMmS AND SpeedMmS <= 3.4028234663852886e38 AND SpeedMmS >= -3.4028234663852886e38) THEN
        v_faultCode := 901;
    ELSIF AxisAlarm THEN
        v_faultCode := 5;
    ELSIF (ClampOpen AND ClampClosed) OR (BoardAtStencil AND BoardSeparated) OR (StrokeMoving AND AxisStopped) THEN
        v_faultCode := 6;
    ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80)) AND (NOT WorkpiecePresent OR (BoardId <> v_heldBoard) OR NOT (RecipeQualified AND StencilVerified AND PasteQualified AND GuardLocked)) THEN
        v_faultCode := 7;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND NOT (SupportUp AND ClampClosed AND NOT ClampOpen) THEN
        v_faultCode := 8;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30)) AND NOT (BoardSeparated AND NOT BoardAtStencil AND SqueegeeUp AND AxisStopped AND NOT StrokeMoving) THEN
        v_faultCode := 9;
    ELSIF (VisionBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 999))) OR (VisionDone AND ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 999))) THEN
        v_faultCode := 10;
    ELSIF (v_state = 25) AND NOT VisionBusy AND NOT VisionDone THEN
        v_faultCode := 11;
    ELSIF (v_state = 25) AND VisionDone AND (VisionBusy OR NOT VisionValid OR NOT FiducialsOK OR (VisionBoardId <> v_heldBoard)) THEN
        v_faultCode := 12;
    ELSIF ((v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 90)) AND NOT (VisionReady AND NOT VisionBusy AND NOT VisionDone) THEN
        v_faultCode := 13;
    ELSIF ((v_state = 50) OR (v_state = 60)) AND NOT (BoardAtStencil AND NOT BoardSeparated) THEN
        v_faultCode := 14;
    ELSIF ((v_state = 50) OR (v_state = 60)) AND StrokeMoving AND NOT (ForceN >= 35.0 AND ForceN <= 45.0 AND SpeedMmS >= 45.0 AND SpeedMmS <= 55.0 AND NOT SqueegeeUp) THEN
        v_faultCode := 15;
    ELSIF (v_state = 60) AND NOT StrokeComplete AND (NOT StrokeMoving OR AxisStopped) THEN
        v_faultCode := 16;
    ELSIF (v_state = 50) AND StrokeComplete THEN
        v_faultCode := 17;
    ELSIF ((v_state = 70) OR (v_state = 80) OR (v_state = 90)) AND (NOT AxisStopped OR StrokeMoving OR NOT StrokeComplete) THEN
        v_faultCode := 18;
    ELSIF ((v_state = 80) OR (v_state = 90)) AND NOT (BoardSeparated AND NOT BoardAtStencil AND SqueegeeUp AND AxisStopped AND NOT StrokeMoving) THEN
        v_faultCode := 19;
    ELSIF (v_state = 90) AND (NOT ClampOpen OR ClampClosed OR NOT ReceiverReady OR (BoardId <> v_heldBoard)) THEN
        v_faultCode := 20;
    ELSIF (ForceN < 0.0) OR (ForceN > 100.0) OR (SpeedMmS < 0.0) OR (SpeedMmS > 100.0) THEN
        v_faultCode := 21;
    END_IF;

    IF v_faultCode <> 0 THEN
        v_state := 999;
        v_error := v_faultCode;
    ELSE
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND (BoardId > 0) AND RecipeQualified AND StencilVerified AND PasteQualified AND GuardLocked AND VisionReady AND NOT VisionBusy AND NOT VisionDone AND BoardSeparated AND NOT BoardAtStencil AND SqueegeeUp AND AxisStopped AND NOT StrokeMoving AND ClampOpen AND NOT ClampClosed AND StrokeHome AND NOT StrokeComplete THEN
                    v_state := 10;
                    v_heldBoard := BoardId;
                    v_supported := FALSE;
                    v_alignSeen := FALSE;
                    v_aligned := FALSE;
                    v_alignCleared := FALSE;
                    v_contacted := FALSE;
                    v_strokeStarted := FALSE;
                    v_printed := FALSE;
                    v_separated := FALSE;
                    v_released := FALSE;
                END_IF;
            10:
                IF SupportUp AND ClampClosed AND NOT ClampOpen THEN
                    v_state := 20;
                    v_supported := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_state := 999;
                    v_error := 110;
                END_IF;
            20:
                IF VisionBusy AND NOT VisionDone THEN
                    v_state := 25;
                    v_alignSeen := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_state := 999;
                    v_error := 120;
                END_IF;
            25:
                IF VisionDone AND NOT VisionBusy AND VisionValid AND FiducialsOK AND (VisionBoardId = v_heldBoard) THEN
                    v_state := 30;
                    v_aligned := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_state := 999;
                    v_error := 125;
                END_IF;
            30:
                IF VisionReady AND NOT VisionBusy AND NOT VisionDone THEN
                    v_state := 40;
                    v_alignCleared := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_state := 999;
                    v_error := 130;
                END_IF;
            40:
                IF BoardAtStencil AND NOT BoardSeparated THEN
                    v_state := 50;
                    v_contacted := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_state := 999;
                    v_error := 140;
                END_IF;
            50:
                IF StrokeMoving AND NOT AxisStopped AND NOT StrokeHome AND NOT StrokeComplete AND (ForceN >= 35.0) AND (ForceN <= 45.0) AND (SpeedMmS >= 45.0) AND (SpeedMmS <= 55.0) AND NOT SqueegeeUp THEN
                    v_state := 60;
                    v_strokeStarted := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_state := 999;
                    v_error := 150;
                END_IF;
            60:
                IF StrokeComplete AND NOT StrokeMoving AND AxisStopped THEN
                    v_state := 70;
                    v_printed := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_state := 999;
                    v_error := 160;
                END_IF;
            70:
                IF BoardSeparated AND NOT BoardAtStencil AND SqueegeeUp AND AxisStopped AND NOT StrokeMoving THEN
                    v_state := 80;
                    v_separated := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_state := 999;
                    v_error := 170;
                END_IF;
            80:
                IF ClampOpen AND NOT ClampClosed AND ReceiverReady THEN
                    v_state := 90;
                    v_released := TRUE;
                ELSIF v_elapsedMs >= 10000 THEN
                    v_state := 999;
                    v_error := 180;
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
SupportRequest := ((v_state <> 0) AND (v_state <> 90));
ClampRequest := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70));
VisionStart := (v_state = 20) AND v_supported AND SupportUp AND ClampClosed AND NOT ClampOpen AND VisionReady AND NOT VisionBusy AND NOT VisionDone;
VisionAck := (v_state = 30);
ContactRequest := ((v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND v_alignCleared AND SupportUp AND ClampClosed AND NOT ClampOpen AND RecipeQualified AND StencilVerified AND PasteQualified AND GuardLocked;
PrintRequest := ((v_state = 50) OR (v_state = 60)) AND v_contacted AND v_alignCleared AND SupportUp AND ClampClosed AND NOT ClampOpen AND BoardAtStencil AND NOT BoardSeparated AND RecipeQualified AND StencilVerified AND PasteQualified AND GuardLocked;
SeparateRequest := (v_state = 70) AND v_printed AND AxisStopped AND NOT StrokeMoving AND SupportUp AND ClampClosed AND NOT ClampOpen;
UnclampRequest := (v_state = 80) AND v_separated AND v_printed AND BoardSeparated AND NOT BoardAtStencil AND SqueegeeUp AND AxisStopped AND NOT StrokeMoving;
ReleaseBoard := (v_state = 90) AND v_released AND v_printed AND v_separated AND BoardSeparated AND NOT BoardAtStencil AND SqueegeeUp AND AxisStopped AND NOT StrokeMoving AND ClampOpen AND NOT ClampClosed AND ReceiverReady AND (BoardId = v_heldBoard);
Abort := (v_state = 999);
Quarantine := (v_state = 999);

END_FUNCTION_BLOCK