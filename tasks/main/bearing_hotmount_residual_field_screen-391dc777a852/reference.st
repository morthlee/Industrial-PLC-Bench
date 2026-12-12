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
    ShaftPrepared : BOOL;
    BearingMatched : BOOL;
    ToolingQualified : BOOL;
    HeaterReady : BOOL;
    HeaterBusy : BOOL;
    HeaterDone : BOOL;
    HeaterAlarm : BOOL;
    HeatingActive : BOOL;
    DemagComplete : BOOL;
    YokeClosed : BOOL;
    YokeOpen : BOOL;
    BearingOnHeater : BOOL;
    TransferReady : BOOL;
    TransferBusy : BOOL;
    TransferDone : BOOL;
    TransferAlarm : BOOL;
    TransferParked : BOOL;
    TransferAtShaft : BOOL;
    BearingHeld : BOOL;
    GripperOpen : BOOL;
    AxisHome : BOOL;
    AxisAtSeat : BOOL;
    AxisStopped : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    FitLocked : BOOL;
    BearingTempC : REAL;
    InsertionMm : REAL;
    ForceN : REAL;
    ShoulderGapMm : REAL;
    HeaterRecipe : DINT;
    FieldReady : BOOL;
    FieldBusy : BOOL;
    FieldDone : BOOL;
    FieldAlarm : BOOL;
    ProbeHome : BOOL;
    ShieldClosed : BOOL;
    ShieldOpen : BOOL;
    ShieldEnvironmentValid : BOOL;
    FieldReferenceValid : BOOL;
    FieldMethodQualified : BOOL;
    ScanCoverageComplete : BOOL;
    FieldRecipe : DINT;
    MinFieldAcm : REAL;
    MaxFieldAcm : REAL;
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
    HeatExecute : BOOL;
    HeaterAck : BOOL;
    YokeOpenCmd : BOOL;
    TransferExecute : BOOL;
    TransferAck : BOOL;
    InsertCmd : BOOL;
    AxialHoldCmd : BOOL;
    UnloadCmd : BOOL;
    GripperOpenCmd : BOOL;
    RetractCmd : BOOL;
    HeaterAbort : BOOL;
    TransferAbort : BOOL;
    AxisAbort : BOOL;
    Quarantine : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    HeatRequest : DINT;
    TransferTarget : DINT;
    ShieldCloseCmd : BOOL;
    ShieldOpenCmd : BOOL;
    FieldExecute : BOOL;
    FieldAck : BOOL;
    FieldAbort : BOOL;
    FieldRequest : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_startEdge : BOOL;
    v_heatStarted : BOOL := FALSE;
    v_heatingSeen : BOOL := FALSE;
    v_heatQualified : BOOL := FALSE;
    v_transferred : BOOL := FALSE;
    v_seated : BOOL := FALSE;
    v_seatQualified : BOOL := FALSE;
    v_heldCooled : BOOL := FALSE;
    v_unloaded : BOOL := FALSE;
    v_released : BOOL := FALSE;
    v_returned : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_screenStarted : BOOL := FALSE;
    v_fieldQualified : BOOL := FALSE;
    v_oldState : DINT;
    fb_edge : User_RiseEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

IF v_state = 999 THEN
    IF ResetCmd AND (SafetyOK AND AirOK AND DriveReady AND NOT DriveAlarm AND NOT HeaterAlarm AND NOT TransferAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND TransferParked AND GripperOpen AND NOT BearingHeld AND BearingTempC <= 40.0 AND AxisHome AND NOT AxisAtSeat AND AxisStopped AND ForceN <= 5.0 AND HeaterReady AND NOT HeaterBusy AND NOT HeaterDone AND NOT HeatingActive AND TransferReady AND NOT TransferBusy AND NOT TransferDone AND FieldReady AND NOT FieldBusy AND NOT FieldDone AND ProbeHome AND ShieldOpen AND NOT ShieldClosed AND FieldReferenceValid AND FieldMethodQualified AND NOT FieldAlarm) AND (BearingTempC = BearingTempC AND BearingTempC <= 3.4028234663852886e38 AND BearingTempC >= -3.4028234663852886e38) AND (InsertionMm = InsertionMm AND InsertionMm <= 3.4028234663852886e38 AND InsertionMm >= -3.4028234663852886e38) AND (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38) AND (ShoulderGapMm = ShoulderGapMm AND ShoulderGapMm <= 3.4028234663852886e38 AND ShoulderGapMm >= -3.4028234663852886e38) AND (MinFieldAcm = MinFieldAcm AND MinFieldAcm <= 3.4028234663852886e38 AND MinFieldAcm >= -3.4028234663852886e38) AND (MaxFieldAcm = MaxFieldAcm AND MaxFieldAcm <= 3.4028234663852886e38 AND MaxFieldAcm >= -3.4028234663852886e38) THEN
        v_heatStarted := FALSE;
        v_heatingSeen := FALSE;
        v_heatQualified := FALSE;
        v_transferred := FALSE;
        v_seated := FALSE;
        v_seatQualified := FALSE;
        v_heldCooled := FALSE;
        v_unloaded := FALSE;
        v_released := FALSE;
        v_returned := FALSE;
        v_rejectLatched := FALSE;
        v_screenStarted := FALSE;
        v_fieldQualified := FALSE;
        v_error := 0;
        v_state := 0;
    END_IF;
ELSIF NOT SafetyOK THEN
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
ELSIF NOT (BearingTempC = BearingTempC AND BearingTempC <= 3.4028234663852886e38 AND BearingTempC >= -3.4028234663852886e38) THEN
    v_error := 900;
    v_state := 999;
ELSIF NOT (InsertionMm = InsertionMm AND InsertionMm <= 3.4028234663852886e38 AND InsertionMm >= -3.4028234663852886e38) THEN
    v_error := 901;
    v_state := 999;
ELSIF NOT (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38) THEN
    v_error := 902;
    v_state := 999;
ELSIF NOT (ShoulderGapMm = ShoulderGapMm AND ShoulderGapMm <= 3.4028234663852886e38 AND ShoulderGapMm >= -3.4028234663852886e38) THEN
    v_error := 903;
    v_state := 999;
ELSIF NOT (MinFieldAcm = MinFieldAcm AND MinFieldAcm <= 3.4028234663852886e38 AND MinFieldAcm >= -3.4028234663852886e38) THEN
    v_error := 904;
    v_state := 999;
ELSIF NOT (MaxFieldAcm = MaxFieldAcm AND MaxFieldAcm <= 3.4028234663852886e38 AND MaxFieldAcm >= -3.4028234663852886e38) THEN
    v_error := 905;
    v_state := 999;
ELSIF (NOT AirOK) OR (NOT DriveReady) OR DriveAlarm OR HeaterAlarm OR TransferAlarm THEN
    v_error := 5;
    v_state := 999;
ELSIF (ClampClosed AND ClampOpen) OR (AxisHome AND AxisAtSeat) OR (YokeClosed AND YokeOpen) OR (TransferParked AND TransferAtShaft) OR (BearingHeld AND GripperOpen) THEN
    v_error := 6;
    v_state := 999;
ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 76) OR (v_state = 77) OR (v_state = 80)) AND ((NOT WorkpiecePresent) OR (NOT (ShaftPrepared AND BearingMatched AND ToolingQualified))) THEN
    v_error := 7;
    v_state := 999;
ELSIF ((v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 76) OR (v_state = 77)) AND (NOT ClampClosed) THEN
    v_error := 8;
    v_state := 999;
ELSIF (BearingTempC < 0.0) OR (BearingTempC > 115.0) OR (InsertionMm < 0.0) OR (InsertionMm > 21.0) OR (ForceN < 0.0) OR (ForceN > 150.0) OR (ShoulderGapMm < 0.0) OR (ShoulderGapMm > 1.0) THEN
    v_error := 9;
    v_state := 999;
ELSIF HeatingActive AND ((v_state <> 20) AND (v_state <> 21)) THEN
    v_error := 10;
    v_state := 999;
ELSIF ((v_state = 20) OR (v_state = 21) OR (v_state = 22)) AND ((NOT YokeClosed) OR (NOT BearingOnHeater) OR (NOT TransferParked) OR (NOT (AxisHome AND NOT AxisAtSeat AND AxisStopped AND ForceN <= 5.0))) THEN
    v_error := 11;
    v_state := 999;
ELSIF HeaterBusy AND HeaterDone THEN
    v_error := 12;
    v_state := 999;
ELSIF HeaterBusy AND ((v_state <> 20) AND (v_state <> 21) AND (v_state <> 22)) THEN
    v_error := 13;
    v_state := 999;
ELSIF HeaterDone AND ((v_state <> 21) AND (v_state <> 22)) THEN
    v_error := 14;
    v_state := 999;
ELSIF (v_state = 21) AND (NOT HeaterBusy) AND (NOT HeaterDone) THEN
    v_error := 15;
    v_state := 999;
ELSIF ((v_state = 21) OR (v_state = 22)) AND HeaterDone AND (HeaterRecipe <> 9) THEN
    v_error := 16;
    v_state := 999;
ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 40)) AND ((NOT DemagComplete) OR (BearingTempC < 80.0) OR (NOT (HeaterReady AND NOT HeaterBusy AND NOT HeaterDone AND NOT HeatingActive))) THEN
    v_error := 17;
    v_state := 999;
ELSIF ((v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 76) OR (v_state = 77) OR (v_state = 80)) AND (NOT YokeOpen) THEN
    v_error := 18;
    v_state := 999;
ELSIF TransferBusy AND TransferDone THEN
    v_error := 19;
    v_state := 999;
ELSIF TransferBusy AND ((v_state <> 30) AND (v_state <> 31) AND (v_state <> 32) AND (v_state <> 75) AND (v_state <> 76) AND (v_state <> 77)) THEN
    v_error := 20;
    v_state := 999;
ELSIF TransferDone AND ((v_state <> 31) AND (v_state <> 32) AND (v_state <> 76) AND (v_state <> 77)) THEN
    v_error := 21;
    v_state := 999;
ELSIF ((v_state = 31) OR (v_state = 76)) AND (NOT TransferBusy) AND (NOT TransferDone) THEN
    v_error := 22;
    v_state := 999;
ELSIF ((v_state = 32) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND (NOT (TransferAtShaft AND NOT TransferParked AND TransferReady AND NOT TransferBusy AND NOT TransferDone)) AND (v_state <> 32) AND (v_state <> 75) THEN
    v_error := 23;
    v_state := 999;
ELSIF ((v_state = 32) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND ((NOT BearingHeld) OR GripperOpen) THEN
    v_error := 24;
    v_state := 999;
ELSIF (v_state = 50) AND ((NOT AxisAtSeat) OR (ForceN < 20.0)) THEN
    v_error := 25;
    v_state := 999;
ELSIF ((v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 76) OR (v_state = 77) OR (v_state = 80)) AND ((NOT FitLocked) OR (BearingTempC > 45.0)) THEN
    v_error := 26;
    v_state := 999;
ELSIF ((v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 76) OR (v_state = 77) OR (v_state = 80)) AND (ForceN > 5.0) THEN
    v_error := 27;
    v_state := 999;
ELSIF ((v_state = 75) OR (v_state = 76) OR (v_state = 77) OR (v_state = 80)) AND ((NOT (AxisHome AND NOT AxisAtSeat AND AxisStopped AND ForceN <= 5.0)) OR (NOT GripperOpen) OR BearingHeld) THEN
    v_error := 28;
    v_state := 999;
ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND ((NOT TransferParked) OR (NOT (TransferReady AND NOT TransferBusy AND NOT TransferDone)) OR (NOT (AxisHome AND NOT AxisAtSeat AND AxisStopped AND ForceN <= 5.0))) THEN
    v_error := 29;
    v_state := 999;
ELSIF ((v_state <> 20) AND (v_state <> 21) AND (v_state <> 22) AND (v_state <> 999)) AND (NOT (HeaterReady AND NOT HeaterBusy AND NOT HeaterDone AND NOT HeatingActive)) THEN
    v_error := 30;
    v_state := 999;
ELSIF FieldAlarm OR (NOT FieldReferenceValid) THEN
    v_error := 700;
    v_state := 999;
ELSIF ShieldClosed AND ShieldOpen THEN
    v_error := 701;
    v_state := 999;
ELSIF FieldBusy AND FieldDone THEN
    v_error := 702;
    v_state := 999;
ELSIF FieldBusy AND ((v_state <> 201) AND (v_state <> 202) AND (v_state <> 203)) THEN
    v_error := 703;
    v_state := 999;
ELSIF FieldDone AND ((v_state <> 202) AND (v_state <> 203)) THEN
    v_error := 704;
    v_state := 999;
ELSIF (v_state = 202) AND (NOT FieldBusy) AND (NOT FieldDone) THEN
    v_error := 705;
    v_state := 999;
ELSIF ((v_state = 202) OR (v_state = 203)) AND FieldDone AND ((FieldRecipe <> 7) OR (NOT ScanCoverageComplete)) THEN
    v_error := 706;
    v_state := 999;
ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204)) AND ((NOT (ClampClosed AND WorkpiecePresent AND ShaftPrepared AND BearingMatched AND ToolingQualified)) OR (NOT (AxisHome AND NOT AxisAtSeat AND AxisStopped AND ForceN <= 5.0 AND GripperOpen AND NOT BearingHeld AND TransferParked AND NOT TransferAtShaft AND TransferReady AND NOT TransferBusy AND NOT TransferDone AND HeaterReady AND NOT HeaterBusy AND NOT HeaterDone AND NOT HeatingActive AND YokeOpen AND FitLocked AND BearingTempC <= 45.0)) OR (NOT FieldMethodQualified)) THEN
    v_error := 707;
    v_state := 999;
ELSIF ((v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND ((NOT ShieldClosed) OR ShieldOpen OR (NOT ShieldEnvironmentValid)) THEN
    v_error := 708;
    v_state := 999;
ELSIF ((v_state <> 201) AND (v_state <> 202) AND (v_state <> 203) AND (v_state <> 999)) AND (NOT (FieldReady AND NOT FieldBusy AND NOT FieldDone AND ProbeHome)) THEN
    v_error := 709;
    v_state := 999;
ELSIF ((v_state <> 200) AND (v_state <> 201) AND (v_state <> 202) AND (v_state <> 203) AND (v_state <> 204) AND (v_state <> 999)) AND ((NOT ShieldOpen) OR ShieldClosed) THEN
    v_error := 710;
    v_state := 999;
ELSIF (MinFieldAcm < -1000.0) OR (MaxFieldAcm > 1000.0) OR (MinFieldAcm > MaxFieldAcm) THEN
    v_error := 711;
    v_state := 999;
ELSE
    CASE v_state OF
        0:
            IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND BearingOnHeater AND YokeClosed AND NOT YokeOpen AND TransferParked AND GripperOpen AND NOT BearingHeld AND BearingTempC <= 40.0 AND HeaterReady AND NOT HeaterBusy AND NOT HeaterDone AND NOT HeatingActive AND TransferReady AND NOT TransferBusy AND NOT TransferDone AND AxisHome AND NOT AxisAtSeat AND AxisStopped AND ForceN <= 5.0 AND ShaftPrepared AND BearingMatched AND ToolingQualified AND FieldReady AND NOT FieldBusy AND NOT FieldDone AND ProbeHome AND ShieldOpen AND NOT ShieldClosed AND FieldReferenceValid AND FieldMethodQualified AND NOT FieldAlarm THEN
                v_state := 10;
                v_heatStarted := FALSE;
                v_heatingSeen := FALSE;
                v_heatQualified := FALSE;
                v_transferred := FALSE;
                v_seated := FALSE;
                v_seatQualified := FALSE;
                v_heldCooled := FALSE;
                v_unloaded := FALSE;
                v_released := FALSE;
                v_returned := FALSE;
                v_rejectLatched := FALSE;
                v_screenStarted := FALSE;
                v_fieldQualified := FALSE;
            END_IF;
        10:
            IF ClampClosed THEN
                v_state := 20;
            ELSIF v_elapsedMs >= 8000 THEN
                v_state := 999;
                v_error := 110;
            END_IF;
        20:
            IF HeaterBusy THEN
                v_state := 21;
                v_heatStarted := TRUE;
            ELSIF v_elapsedMs >= 8000 THEN
                v_state := 999;
                v_error := 120;
            END_IF;
        21:
            IF HeatingActive AND NOT v_heatingSeen THEN
                v_heatingSeen := TRUE;
            ELSIF HeaterDone AND NOT HeaterBusy AND NOT HeatingActive AND DemagComplete AND v_heatingSeen AND BearingTempC >= 90.0 AND BearingTempC <= 110.0 THEN
                v_state := 22;
                v_heatQualified := TRUE;
            ELSIF v_elapsedMs >= 8000 THEN
                v_state := 999;
                v_error := 121;
            END_IF;
        22:
            IF HeaterReady AND NOT HeaterBusy AND NOT HeaterDone AND NOT HeatingActive AND DemagComplete THEN
                v_state := 25;
            ELSIF v_elapsedMs >= 8000 THEN
                v_state := 999;
                v_error := 122;
            END_IF;
        25:
            IF YokeOpen AND NOT YokeClosed THEN
                v_state := 30;
            ELSIF v_elapsedMs >= 8000 THEN
                v_state := 999;
                v_error := 125;
            END_IF;
        30:
            IF TransferBusy THEN
                v_state := 31;
            ELSIF v_elapsedMs >= 8000 THEN
                v_state := 999;
                v_error := 130;
            END_IF;
        31:
            IF TransferDone AND NOT TransferBusy AND TransferAtShaft AND NOT TransferParked AND BearingHeld AND NOT GripperOpen THEN
                v_state := 32;
                v_transferred := TRUE;
            ELSIF v_elapsedMs >= 8000 THEN
                v_state := 999;
                v_error := 131;
            END_IF;
        32:
            IF TransferReady AND NOT TransferBusy AND NOT TransferDone THEN
                v_state := 40;
            ELSIF v_elapsedMs >= 8000 THEN
                v_state := 999;
                v_error := 132;
            END_IF;
        40:
            IF AxisAtSeat AND AxisStopped AND InsertionMm >= 19.8 AND InsertionMm <= 20.2 AND ShoulderGapMm <= 0.03 AND ForceN >= 20.0 AND ForceN <= 120.0 THEN
                v_state := 50;
                v_seated := TRUE;
                v_seatQualified := TRUE;
            ELSIF AxisAtSeat AND AxisStopped THEN
                v_state := 50;
                v_seated := TRUE;
                v_rejectLatched := TRUE;
            ELSIF v_elapsedMs >= 8000 THEN
                v_state := 999;
                v_error := 140;
            END_IF;
        50:
            IF v_elapsedMs >= 5000 AND BearingTempC <= 45.0 AND FitLocked THEN
                v_state := 60;
                v_heldCooled := TRUE;
            ELSIF v_elapsedMs >= 8000 THEN
                v_state := 999;
                v_error := 150;
            END_IF;
        60:
            IF ForceN <= 5.0 THEN
                v_state := 65;
                v_unloaded := TRUE;
            ELSIF v_elapsedMs >= 8000 THEN
                v_state := 999;
                v_error := 160;
            END_IF;
        65:
            IF GripperOpen AND NOT BearingHeld THEN
                v_state := 70;
                v_released := TRUE;
            ELSIF v_elapsedMs >= 8000 THEN
                v_state := 999;
                v_error := 165;
            END_IF;
        70:
            IF AxisHome AND NOT AxisAtSeat AND AxisStopped AND ForceN <= 5.0 THEN
                v_state := 75;
            ELSIF v_elapsedMs >= 8000 THEN
                v_state := 999;
                v_error := 170;
            END_IF;
        75:
            IF TransferBusy THEN
                v_state := 76;
            ELSIF v_elapsedMs >= 8000 THEN
                v_state := 999;
                v_error := 175;
            END_IF;
        76:
            IF TransferDone AND NOT TransferBusy AND TransferParked AND NOT TransferAtShaft THEN
                v_state := 77;
                v_returned := TRUE;
            ELSIF v_elapsedMs >= 8000 THEN
                v_state := 999;
                v_error := 176;
            END_IF;
        77:
            IF TransferReady AND NOT TransferBusy AND NOT TransferDone AND v_rejectLatched THEN
                v_state := 80;
            ELSIF TransferReady AND NOT TransferBusy AND NOT TransferDone AND v_seatQualified AND NOT v_rejectLatched THEN
                v_state := 200;
            ELSIF v_elapsedMs >= 8000 THEN
                v_state := 999;
                v_error := 177;
            END_IF;
        80:
            IF ClampOpen AND v_rejectLatched THEN
                v_state := 91;
            ELSIF ClampOpen AND v_seatQualified AND NOT v_rejectLatched AND v_fieldQualified THEN
                v_state := 90;
            ELSIF v_elapsedMs >= 8000 THEN
                v_state := 999;
                v_error := 180;
            END_IF;
        90:
            IF CycleAck AND NOT WorkpiecePresent THEN
                v_state := 0;
            END_IF;
        91:
            IF CycleAck AND NOT WorkpiecePresent THEN
                v_state := 0;
            END_IF;
        200:
            IF ShieldClosed AND NOT ShieldOpen THEN
                v_state := 201;
            ELSIF v_elapsedMs >= 4000 THEN
                v_state := 999;
                v_error := 300;
            END_IF;
        201:
            IF FieldBusy THEN
                v_state := 202;
                v_screenStarted := TRUE;
            ELSIF v_elapsedMs >= 4000 THEN
                v_state := 999;
                v_error := 301;
            END_IF;
        202:
            IF FieldDone AND NOT FieldBusy AND MinFieldAcm >= -2.0 AND MaxFieldAcm <= 2.0 THEN
                v_state := 203;
                v_fieldQualified := TRUE;
            ELSIF FieldDone AND NOT FieldBusy THEN
                v_state := 203;
                v_rejectLatched := TRUE;
            ELSIF v_elapsedMs >= 4000 THEN
                v_state := 999;
                v_error := 302;
            END_IF;
        203:
            IF FieldReady AND NOT FieldBusy AND NOT FieldDone AND ProbeHome THEN
                v_state := 204;
            ELSIF v_elapsedMs >= 4000 THEN
                v_state := 999;
                v_error := 303;
            END_IF;
        204:
            IF ShieldOpen AND NOT ShieldClosed THEN
                v_state := 80;
            ELSIF v_elapsedMs >= 4000 THEN
                v_state := 999;
                v_error := 304;
            END_IF;
    END_CASE;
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
ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 76) OR (v_state = 77) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204));
ClampOpenCmd := (v_state = 80) AND v_returned AND TransferParked AND AxisHome AND NOT AxisAtSeat AND AxisStopped AND ForceN <= 5.0 AND HeaterReady AND NOT HeaterBusy AND NOT HeaterDone AND NOT HeatingActive AND TransferReady AND NOT TransferBusy AND NOT TransferDone AND BearingTempC <= 45.0 AND FitLocked AND FieldReady AND NOT FieldBusy AND NOT FieldDone AND ProbeHome AND ShieldOpen AND NOT ShieldClosed;
HeatExecute := (v_state = 20) AND ClampClosed AND BearingOnHeater AND YokeClosed AND NOT YokeOpen AND TransferParked AND AxisHome AND NOT AxisAtSeat AND AxisStopped AND ForceN <= 5.0;
HeaterAck := (v_state = 22) AND NOT HeatingActive AND DemagComplete;
YokeOpenCmd := (v_state = 25) AND HeaterReady AND NOT HeaterBusy AND NOT HeaterDone AND NOT HeatingActive AND DemagComplete;
TransferExecute := ((v_state = 30) OR (v_state = 75)) AND AxisHome AND NOT AxisAtSeat AND AxisStopped AND ForceN <= 5.0 AND ClampClosed AND WorkpiecePresent AND YokeOpen AND HeaterReady AND NOT HeaterBusy AND NOT HeaterDone AND NOT HeatingActive AND ((v_state = 75) OR (DemagComplete AND BearingTempC >= 80.0));
TransferAck := ((v_state = 32) OR (v_state = 77));
InsertCmd := (v_state = 40) AND TransferAtShaft AND NOT TransferParked AND TransferReady AND NOT TransferBusy AND NOT TransferDone AND BearingHeld AND NOT GripperOpen AND BearingTempC >= 80.0 AND DemagComplete;
AxialHoldCmd := (v_state = 50);
UnloadCmd := (v_state = 60) AND FitLocked AND BearingTempC <= 45.0;
GripperOpenCmd := (((v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 76) OR (v_state = 77) OR (v_state = 80) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204)) AND v_heldCooled AND v_unloaded AND FitLocked);
RetractCmd := (v_state = 70) AND GripperOpen AND NOT BearingHeld AND ForceN <= 5.0;
HeaterAbort := (v_state = 999);
TransferAbort := (v_state = 999);
AxisAbort := (v_state = 999);
Quarantine := v_rejectLatched OR ((v_state = 999) AND v_heatStarted);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
HeatRequest := 9;
IF (v_state = 75) OR (v_state = 76) OR (v_state = 77) THEN
    TransferTarget := 1;
ELSE
    TransferTarget := 2;
END_IF;
ShieldCloseCmd := ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND ClampClosed AND WorkpiecePresent AND ShaftPrepared AND BearingMatched AND ToolingQualified AND AxisHome AND NOT AxisAtSeat AND AxisStopped AND ForceN <= 5.0 AND GripperOpen AND NOT BearingHeld AND TransferParked AND NOT TransferAtShaft AND TransferReady AND NOT TransferBusy AND NOT TransferDone AND HeaterReady AND NOT HeaterBusy AND NOT HeaterDone AND NOT HeatingActive AND YokeOpen AND FitLocked AND BearingTempC <= 45.0;
ShieldOpenCmd := (v_state = 204) AND FieldReady AND NOT FieldBusy AND NOT FieldDone AND ProbeHome AND ClampClosed AND WorkpiecePresent AND ShaftPrepared AND BearingMatched AND ToolingQualified AND AxisHome AND NOT AxisAtSeat AND AxisStopped AND ForceN <= 5.0 AND GripperOpen AND NOT BearingHeld AND TransferParked AND NOT TransferAtShaft AND TransferReady AND NOT TransferBusy AND NOT TransferDone AND HeaterReady AND NOT HeaterBusy AND NOT HeaterDone AND NOT HeatingActive AND YokeOpen AND FitLocked AND BearingTempC <= 45.0;
FieldExecute := (v_state = 201) AND ShieldClosed AND NOT ShieldOpen AND ShieldEnvironmentValid AND FieldReferenceValid AND FieldMethodQualified AND NOT FieldAlarm AND ClampClosed AND WorkpiecePresent AND ShaftPrepared AND BearingMatched AND ToolingQualified AND AxisHome AND NOT AxisAtSeat AND AxisStopped AND ForceN <= 5.0 AND GripperOpen AND NOT BearingHeld AND TransferParked AND NOT TransferAtShaft AND TransferReady AND NOT TransferBusy AND NOT TransferDone AND HeaterReady AND NOT HeaterBusy AND NOT HeaterDone AND NOT HeatingActive AND YokeOpen AND FitLocked AND BearingTempC <= 45.0;
FieldAck := (v_state = 203);
FieldAbort := (v_state = 999);
FieldRequest := 7;

END_FUNCTION_BLOCK