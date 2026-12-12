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
    LowerClamped : BOOL;
    LowerOpen : BOOL;
    UpperHeld : BOOL;
    UpperReleased : BOOL;
    UpperPartPresent : BOOL;
    PartsOpen : BOOL;
    HeatContact : BOOL;
    JoinContact : BOOL;
    PlatenParked : BOOL;
    PlatenInPosition : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    TemperatureValid : BOOL;
    MaterialPairQualified : BOOL;
    FacesPrepared : BOOL;
    PlatenTempC : REAL;
    ForceN : REAL;
    CollapseMm : REAL;
    LeakReady : BOOL;
    LeakBusy : BOOL;
    LeakDone : BOOL;
    LeakAlarm : BOOL;
    ConnectorClear : BOOL;
    LeakReferenceValid : BOOL;
    PartTestReady : BOOL;
    LeakRecipe : DINT;
    ResidualPressureKPa : REAL;
    TestPressureKPa : REAL;
    LeakDropPa : REAL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    LowerClampCmd : BOOL;
    LowerReleaseCmd : BOOL;
    UpperGripCmd : BOOL;
    UpperReleaseCmd : BOOL;
    PlatenInCmd : BOOL;
    PlatenOutCmd : BOOL;
    HeatApproachCmd : BOOL;
    HeatHoldCmd : BOOL;
    PartsOpenCmd : BOOL;
    JoinCmd : BOOL;
    ForceHoldCmd : BOOL;
    HeaterEnable : BOOL;
    MotionAbort : BOOL;
    Quarantine : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    LeakExecute : BOOL;
    LeakAck : BOOL;
    LeakAbort : BOOL;
    LeakRequest : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_error : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_startEdge : BOOL := FALSE;
    v_heatStarted : BOOL := FALSE;
    v_melted : BOOL := FALSE;
    v_separated : BOOL := FALSE;
    v_plateCleared : BOOL := FALSE;
    v_joined : BOOL := FALSE;
    v_held : BOOL := FALSE;
    v_weldQualified : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_leakQualified : BOOL := FALSE;
    v_oldState : DINT := 0;
    fb_edge : User_RisingEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    IF v_state = 999 THEN
        IF ResetCmd AND (SafetyOK AND AirOK AND DriveReady AND NOT DriveAlarm AND TemperatureValid AND (PlatenTempC >= 0.0) AND (PlatenTempC <= 280.0) AND LowerOpen AND NOT LowerClamped AND UpperReleased AND NOT UpperHeld AND NOT WorkpiecePresent AND NOT UpperPartPresent AND PartsOpen AND NOT HeatContact AND NOT JoinContact AND PlatenParked AND NOT PlatenInPosition AND LeakReady AND ConnectorClear AND NOT LeakBusy AND NOT LeakDone AND (ResidualPressureKPa <= 5.0) AND LeakReferenceValid AND NOT LeakAlarm) AND (PlatenTempC = PlatenTempC) AND (PlatenTempC <= 3.4028234663852886e38) AND (PlatenTempC >= -3.4028234663852886e38) AND (ForceN = ForceN) AND (ForceN <= 3.4028234663852886e38) AND (ForceN >= -3.4028234663852886e38) AND (CollapseMm = CollapseMm) AND (CollapseMm <= 3.4028234663852886e38) AND (CollapseMm >= -3.4028234663852886e38) AND (ResidualPressureKPa = ResidualPressureKPa) AND (ResidualPressureKPa <= 3.4028234663852886e38) AND (ResidualPressureKPa >= -3.4028234663852886e38) AND (TestPressureKPa = TestPressureKPa) AND (TestPressureKPa <= 3.4028234663852886e38) AND (TestPressureKPa >= -3.4028234663852886e38) AND (LeakDropPa = LeakDropPa) AND (LeakDropPa <= 3.4028234663852886e38) AND (LeakDropPa >= -3.4028234663852886e38) THEN
            v_state := 0;
            v_error := 0;
            v_heatStarted := FALSE;
            v_melted := FALSE;
            v_separated := FALSE;
            v_plateCleared := FALSE;
            v_joined := FALSE;
            v_held := FALSE;
            v_weldQualified := FALSE;
            v_rejectLatched := FALSE;
            v_leakQualified := FALSE;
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
        ELSIF NOT (PlatenTempC = PlatenTempC AND PlatenTempC <= 3.4028234663852886e38 AND PlatenTempC >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (CollapseMm = CollapseMm AND CollapseMm <= 3.4028234663852886e38 AND CollapseMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT (ResidualPressureKPa = ResidualPressureKPa AND ResidualPressureKPa <= 3.4028234663852886e38 AND ResidualPressureKPa >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 903;
        ELSIF NOT (TestPressureKPa = TestPressureKPa AND TestPressureKPa <= 3.4028234663852886e38 AND TestPressureKPa >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 904;
        ELSIF NOT (LeakDropPa = LeakDropPa AND LeakDropPa <= 3.4028234663852886e38 AND LeakDropPa >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 905;
        ELSIF (NOT AirOK) OR (NOT DriveReady) OR DriveAlarm THEN
            v_state := 999;
            v_error := 5;
        ELSIF LowerClamped AND LowerOpen THEN
            v_state := 999;
            v_error := 6;
        ELSIF UpperHeld AND UpperReleased THEN
            v_state := 999;
            v_error := 7;
        ELSIF PlatenParked AND PlatenInPosition THEN
            v_state := 999;
            v_error := 8;
        ELSIF (PartsOpen AND (HeatContact OR JoinContact)) OR (HeatContact AND JoinContact) THEN
            v_state := 999;
            v_error := 9;
        ELSIF (NOT TemperatureValid) OR (PlatenTempC < 0.0) OR (PlatenTempC > 280.0) THEN
            v_state := 999;
            v_error := 10;
        ELSIF (ForceN < 0.0) OR (ForceN > 500.0) OR (CollapseMm < 0.0) OR (CollapseMm > 1.0) THEN
            v_state := 999;
            v_error := 11;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65)) AND NOT WorkpiecePresent THEN
            v_state := 999;
            v_error := 12;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65)) AND NOT LowerClamped THEN
            v_state := 999;
            v_error := 13;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50)) AND (NOT UpperHeld OR NOT UpperPartPresent) THEN
            v_state := 999;
            v_error := 14;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35)) AND (NOT MaterialPairQualified OR NOT FacesPrepared) THEN
            v_state := 999;
            v_error := 15;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND NOT (PlatenParked AND NOT PlatenInPosition) THEN
            v_state := 999;
            v_error := 16;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND NOT PartsOpen THEN
            v_state := 999;
            v_error := 17;
        ELSIF ((v_state = 30) OR (v_state = 35)) AND (NOT PlatenInPosition OR NOT (TemperatureValid AND (PlatenTempC >= 230.0) AND (PlatenTempC <= 250.0))) THEN
            v_state := 999;
            v_error := 18;
        ELSIF (v_state = 35) AND (NOT HeatContact OR NOT ((ForceN >= 80.0) AND (ForceN <= 120.0))) THEN
            v_state := 999;
            v_error := 19;
        ELSIF (v_state = 40) AND NOT v_separated AND NOT PlatenInPosition THEN
            v_state := 999;
            v_error := 20;
        ELSIF (v_state = 40) AND v_separated AND NOT v_plateCleared AND NOT PartsOpen THEN
            v_state := 999;
            v_error := 21;
        ELSIF (v_state = 40) AND v_plateCleared AND NOT (PlatenParked AND NOT PlatenInPosition) THEN
            v_state := 999;
            v_error := 22;
        ELSIF ((v_state = 50) OR (v_state = 60)) AND (NOT JoinContact OR NOT ((ForceN >= 350.0) AND (ForceN <= 450.0))) THEN
            v_state := 999;
            v_error := 23;
        ELSIF ((v_state = 65) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT UpperReleased OR UpperHeld) THEN
            v_state := 999;
            v_error := 24;
        ELSIF LeakAlarm OR NOT LeakReferenceValid THEN
            v_state := 999;
            v_error := 700;
        ELSIF (ResidualPressureKPa < -1.0) OR (ResidualPressureKPa > 40.0) THEN
            v_state := 999;
            v_error := 701;
        ELSIF LeakBusy AND LeakDone THEN
            v_state := 999;
            v_error := 702;
        ELSIF LeakBusy AND ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212)) THEN
            v_state := 999;
            v_error := 703;
        ELSIF LeakDone AND ((v_state <> 211) AND (v_state <> 212)) THEN
            v_state := 999;
            v_error := 704;
        ELSIF (v_state = 211) AND NOT LeakBusy AND NOT LeakDone THEN
            v_state := 999;
            v_error := 705;
        ELSIF ((v_state = 211) OR (v_state = 212)) AND LeakDone AND (LeakRecipe <> 7) THEN
            v_state := 999;
            v_error := 706;
        ELSIF ((v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND NOT (LowerClamped AND WorkpiecePresent AND UpperReleased AND NOT UpperHeld AND PartsOpen AND NOT HeatContact AND NOT JoinContact AND PlatenParked AND NOT PlatenInPosition) THEN
            v_state := 999;
            v_error := 707;
        ELSIF ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212) AND (v_state <> 999)) AND NOT (LeakReady AND ConnectorClear AND NOT LeakBusy AND NOT LeakDone AND (ResidualPressureKPa <= 5.0)) THEN
            v_state := 999;
            v_error := 708;
        ELSIF ((v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND NOT PartTestReady THEN
            v_state := 999;
            v_error := 709;
        ELSIF (TestPressureKPa < 0.0) OR (TestPressureKPa > 40.0) OR (LeakDropPa < -10.0) THEN
            v_state := 999;
            v_error := 710;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND UpperPartPresent AND MaterialPairQualified AND FacesPrepared AND LowerOpen AND UpperReleased AND PartsOpen AND NOT HeatContact AND NOT JoinContact AND PlatenParked AND NOT PlatenInPosition AND TemperatureValid AND (PlatenTempC >= 230.0) AND (PlatenTempC <= 250.0) AND LeakReady AND ConnectorClear AND NOT LeakBusy AND NOT LeakDone AND (ResidualPressureKPa <= 5.0) THEN
                        v_state := 10;
                        v_heatStarted := FALSE;
                        v_melted := FALSE;
                        v_separated := FALSE;
                        v_plateCleared := FALSE;
                        v_joined := FALSE;
                        v_held := FALSE;
                        v_weldQualified := FALSE;
                        v_rejectLatched := FALSE;
                        v_leakQualified := FALSE;
                    END_IF;
                10:
                    IF LowerClamped AND UpperHeld THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF PlatenInPosition THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF HeatContact AND (ForceN >= 80.0) AND (ForceN <= 120.0) THEN
                        v_state := 35;
                        v_heatStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                35:
                    IF v_elapsedMs >= 2000 THEN
                        v_state := 40;
                        v_melted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 135;
                    END_IF;
                40:
                    IF v_elapsedMs >= 1000 THEN
                        v_state := 999;
                        v_error := 140;
                    ELSIF v_separated AND v_plateCleared AND JoinContact AND (ForceN >= 350.0) AND (ForceN <= 450.0) THEN
                        v_state := 50;
                        v_joined := TRUE;
                    ELSIF v_separated AND NOT v_plateCleared AND PlatenParked AND NOT PlatenInPosition THEN
                        v_plateCleared := TRUE;
                    ELSIF NOT v_separated AND PartsOpen THEN
                        v_separated := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                50:
                    IF (v_elapsedMs >= 3000) AND (CollapseMm >= 0.4) AND (CollapseMm <= 0.7) THEN
                        v_state := 60;
                        v_held := TRUE;
                        v_weldQualified := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 60;
                        v_held := TRUE;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                60:
                    IF UpperReleased AND NOT UpperHeld THEN
                        v_state := 65;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                65:
                    IF PartsOpen AND NOT JoinContact AND v_weldQualified AND NOT v_rejectLatched THEN
                        v_state := 210;
                    ELSIF PartsOpen AND NOT JoinContact THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 165;
                    END_IF;
                80:
                    IF LowerOpen AND v_rejectLatched THEN
                        v_state := 91;
                    ELSIF LowerOpen AND v_weldQualified AND v_held AND NOT v_rejectLatched AND v_leakQualified THEN
                        v_state := 90;
                    ELSIF v_elapsedMs >= 5000 THEN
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
                210:
                    IF LeakBusy THEN
                        v_state := 211;
                    ELSIF v_elapsedMs >= 8000 THEN
                        v_state := 999;
                        v_error := 310;
                    END_IF;
                211:
                    IF LeakDone AND NOT LeakBusy AND (TestPressureKPa >= 28.0) AND (TestPressureKPa <= 32.0) AND (LeakDropPa >= -10.0) AND (LeakDropPa <= 100.0) THEN
                        v_state := 212;
                        v_leakQualified := TRUE;
                    ELSIF LeakDone AND NOT LeakBusy THEN
                        v_state := 212;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 8000 THEN
                        v_state := 999;
                        v_error := 311;
                    END_IF;
                212:
                    IF LeakReady AND ConnectorClear AND NOT LeakBusy AND NOT LeakDone AND (ResidualPressureKPa <= 5.0) THEN
                        v_state := 213;
                    ELSIF v_elapsedMs >= 8000 THEN
                        v_state := 999;
                        v_error := 312;
                    END_IF;
                213:
                    IF v_leakQualified OR v_rejectLatched THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 8000 THEN
                        v_state := 999;
                        v_error := 313;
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
    LowerClampCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65)) OR ((v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213));
    LowerReleaseCmd := (v_state = 80) AND PartsOpen AND NOT HeatContact AND NOT JoinContact AND PlatenParked AND NOT PlatenInPosition AND UpperReleased AND NOT UpperHeld AND LeakReady AND ConnectorClear AND NOT LeakBusy AND NOT LeakDone AND (ResidualPressureKPa <= 5.0);
    UpperGripCmd := (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50);
    UpperReleaseCmd := (v_state = 60) AND v_held AND PlatenParked AND NOT PlatenInPosition;
    PlatenInCmd := (v_state = 20) AND PartsOpen AND LowerClamped AND UpperHeld AND WorkpiecePresent AND UpperPartPresent;
    PlatenOutCmd := (v_state = 40) AND v_separated AND NOT v_plateCleared AND PartsOpen AND LowerClamped AND UpperHeld AND WorkpiecePresent AND UpperPartPresent;
    HeatApproachCmd := (v_state = 30) AND PlatenInPosition AND LowerClamped AND UpperHeld AND WorkpiecePresent AND UpperPartPresent AND TemperatureValid AND (PlatenTempC >= 230.0) AND (PlatenTempC <= 250.0);
    HeatHoldCmd := (v_state = 35);
    PartsOpenCmd := ((v_state = 40) AND NOT v_separated AND PlatenInPosition AND LowerClamped AND UpperHeld AND WorkpiecePresent AND UpperPartPresent) OR ((v_state = 65) AND UpperReleased AND NOT UpperHeld AND PlatenParked AND NOT PlatenInPosition);
    JoinCmd := (v_state = 40) AND v_separated AND v_plateCleared AND PlatenParked AND NOT PlatenInPosition AND LowerClamped AND UpperHeld AND WorkpiecePresent AND UpperPartPresent;
    ForceHoldCmd := (v_state = 50) OR (v_state = 60);
    HeaterEnable := (v_state <> 999);
    MotionAbort := (v_state = 999);
    Quarantine := v_rejectLatched OR ((v_state = 999) AND v_heatStarted);
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    LeakExecute := (v_state = 210) AND LowerClamped AND WorkpiecePresent AND UpperReleased AND NOT UpperHeld AND PartsOpen AND NOT HeatContact AND NOT JoinContact AND PlatenParked AND NOT PlatenInPosition AND PartTestReady AND LeakReferenceValid AND NOT LeakAlarm;
    LeakAck := (v_state = 212);
    LeakAbort := (v_state = 999);
    LeakRequest := 7;
END_FUNCTION_BLOCK