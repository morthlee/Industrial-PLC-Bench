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
    RecipeQualified : BOOL;
    PathQualified : BOOL;
    GuardClosed : BOOL;
    GuardLocked : BOOL;
    FixtureClamped : BOOL;
    FixtureReleased : BOOL;
    PumpReady : BOOL;
    PumpStopped : BOOL;
    PumpTrip : BOOL;
    WaterSupplyOK : BOOL;
    BleedOpen : BOOL;
    JetClosed : BOOL;
    JetFlowOK : BOOL;
    AbrasiveGateClosed : BOOL;
    AbrasiveFlowOK : BOOL;
    HeadAtStart : BOOL;
    HeadParked : BOOL;
    AxisStopped : BOOL;
    CncReady : BOOL;
    CncBusy : BOOL;
    CncDone : BOOL;
    CncValid : BOOL;
    CncAlarm : BOOL;
    PathComplete : BOOL;
    RecoveredSafe : BOOL;
    PressureBar : REAL;
    AbrasiveGps : REAL;
    JobId : DINT;
    CompletedJobId : DINT;
    SegmentsDone : DINT;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    GuardLockRequest : BOOL;
    FixtureClampRequest : BOOL;
    PumpRun : BOOL;
    JetOpenRequest : BOOL;
    AbrasiveFeed : BOOL;
    PathStart : BOOL;
    PathAck : BOOL;
    BleedRequest : BOOL;
    HeadParkRequest : BOOL;
    FixtureReleaseRequest : BOOL;
    Abort : BOOL;
    Quarantine : BOOL;
    PlateHandover : BOOL;
END_VAR
VAR
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_clamped : BOOL;
    v_pressureSeen : BOOL;
    v_jetSeen : BOOL;
    v_abrasiveSeen : BOOL;
    v_pathSeen : BOOL;
    v_pathAccepted : BOOL;
    v_pathCleared : BOOL;
    v_abrasiveIsolated : BOOL;
    v_flushed : BOOL;
    v_depressurized : BOOL;
    v_parked : BOOL;
    v_released : BOOL;
    v_heldJob : DINT;
    v_startEdge : BOOL;
    v_oldState : DINT;
    fb_edge : User_RiseEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    IF v_state = 999 THEN
        IF ResetCmd AND (SafetyOK AND RecoveredSafe AND PumpStopped AND JetClosed AND BleedOpen AND (PressureBar = 0.0) AND CncReady AND NOT CncBusy AND NOT CncDone AND AbrasiveGateClosed AND NOT AbrasiveFlowOK AND (AbrasiveGps = 0.0) AND AxisStopped AND NOT PumpTrip AND NOT CncAlarm) AND (PressureBar = PressureBar AND PressureBar <= 3.4028234663852886E38 AND PressureBar >= -3.4028234663852886E38) AND (AbrasiveGps = AbrasiveGps AND AbrasiveGps <= 3.4028234663852886E38 AND AbrasiveGps >= -3.4028234663852886E38) THEN
            v_clamped := FALSE;
            v_pressureSeen := FALSE;
            v_jetSeen := FALSE;
            v_abrasiveSeen := FALSE;
            v_pathSeen := FALSE;
            v_pathAccepted := FALSE;
            v_pathCleared := FALSE;
            v_abrasiveIsolated := FALSE;
            v_flushed := FALSE;
            v_depressurized := FALSE;
            v_parked := FALSE;
            v_released := FALSE;
            v_heldJob := 0;
            v_state := 0;
            v_error := 0;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_state := 999;
            v_error := 1;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90)) THEN
            v_state := 999;
            v_error := 2;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90)) THEN
            v_state := 999;
            v_error := 3;
        ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
            v_state := 999;
            v_error := 4;
        ELSIF NOT (PressureBar = PressureBar AND PressureBar <= 3.4028234663852886E38 AND PressureBar >= -3.4028234663852886E38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (AbrasiveGps = AbrasiveGps AND AbrasiveGps <= 3.4028234663852886E38 AND AbrasiveGps >= -3.4028234663852886E38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85)) AND (NOT WorkpiecePresent OR (JobId <> v_heldJob) OR NOT (RecipeQualified AND PathQualified AND GuardClosed AND GuardLocked AND PumpReady AND WaterSupplyOK)) THEN
            v_state := 999;
            v_error := 5;
        ELSIF PumpTrip OR CncAlarm THEN
            v_state := 999;
            v_error := 6;
        ELSIF (PressureBar < 0.0) OR (PressureBar > 3500.0) OR (AbrasiveGps < 0.0) OR (AbrasiveGps > 20.0) OR (SegmentsDone < 0) OR (SegmentsDone > 4) THEN
            v_state := 999;
            v_error := 7;
        ELSIF (FixtureClamped AND FixtureReleased) OR (JetClosed AND JetFlowOK) OR (CncBusy AND CncDone) THEN
            v_state := 999;
            v_error := 8;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80)) AND (NOT FixtureClamped OR FixtureReleased) THEN
            v_state := 999;
            v_error := 9;
        ELSIF ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65)) AND NOT (NOT PumpStopped AND NOT BleedOpen AND PressureBar >= 2800.0 AND PressureBar <= 3200.0) THEN
            v_state := 999;
            v_error := 10;
        ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65)) AND (NOT JetFlowOK OR JetClosed) THEN
            v_state := 999;
            v_error := 11;
        ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND NOT (NOT AbrasiveGateClosed AND AbrasiveFlowOK AND AbrasiveGps >= 4.0 AND AbrasiveGps <= 6.0) THEN
            v_state := 999;
            v_error := 12;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90)) AND NOT (PumpStopped AND JetClosed AND BleedOpen AND (PressureBar = 0.0)) THEN
            v_state := 999;
            v_error := 13;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90)) AND NOT (AbrasiveGateClosed AND NOT AbrasiveFlowOK AND (AbrasiveGps = 0.0)) THEN
            v_state := 999;
            v_error := 14;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 85) OR (v_state = 90)) AND NOT AxisStopped THEN
            v_state := 999;
            v_error := 15;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35)) AND NOT HeadAtStart THEN
            v_state := 999;
            v_error := 16;
        ELSIF (CncBusy AND ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 999))) OR (CncDone AND ((v_state <> 45) AND (v_state <> 50) AND (v_state <> 999))) THEN
            v_state := 999;
            v_error := 17;
        ELSIF (v_state = 45) AND NOT CncBusy AND NOT CncDone THEN
            v_state := 999;
            v_error := 18;
        ELSIF (v_state = 45) AND CncDone AND NOT (CncDone AND NOT CncBusy AND CncValid AND (CompletedJobId = v_heldJob) AND PathComplete AND (SegmentsDone = 4) AND AxisStopped) THEN
            v_state := 999;
            v_error := 19;
        ELSIF ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 999)) AND NOT (CncReady AND NOT CncBusy AND NOT CncDone) THEN
            v_state := 999;
            v_error := 20;
        ELSIF ((v_state = 85) OR (v_state = 90)) AND (NOT HeadParked OR NOT AxisStopped) THEN
            v_state := 999;
            v_error := 21;
        ELSIF (v_state = 85) AND NOT (PumpStopped AND JetClosed AND BleedOpen AND (PressureBar = 0.0)) AND (FixtureReleased OR NOT FixtureClamped) THEN
            v_state := 999;
            v_error := 22;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND (JobId > 0) AND RecipeQualified AND PathQualified AND GuardClosed AND GuardLocked AND PumpReady AND WaterSupplyOK AND CncReady AND NOT CncBusy AND NOT CncDone AND PumpStopped AND JetClosed AND BleedOpen AND (PressureBar = 0.0) AND AbrasiveGateClosed AND NOT AbrasiveFlowOK AND (AbrasiveGps = 0.0) AND HeadAtStart AND AxisStopped AND FixtureReleased AND NOT FixtureClamped THEN
                        v_state := 10;
                        v_heldJob := JobId;
                        v_clamped := FALSE;
                        v_pressureSeen := FALSE;
                        v_jetSeen := FALSE;
                        v_abrasiveSeen := FALSE;
                        v_pathSeen := FALSE;
                        v_pathAccepted := FALSE;
                        v_pathCleared := FALSE;
                        v_abrasiveIsolated := FALSE;
                        v_flushed := FALSE;
                        v_depressurized := FALSE;
                        v_parked := FALSE;
                        v_released := FALSE;
                    END_IF;
                10:
                    IF FixtureClamped AND NOT FixtureReleased THEN
                        v_state := 20;
                        v_clamped := TRUE;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF NOT PumpStopped AND NOT BleedOpen AND PressureBar >= 2800.0 AND PressureBar <= 3200.0 AND JetClosed THEN
                        v_state := 30;
                        v_pressureSeen := TRUE;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF JetFlowOK AND NOT JetClosed THEN
                        v_state := 35;
                        v_jetSeen := TRUE;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                35:
                    IF NOT AbrasiveGateClosed AND AbrasiveFlowOK AND AbrasiveGps >= 4.0 AND AbrasiveGps <= 6.0 THEN
                        v_state := 40;
                        v_abrasiveSeen := TRUE;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 135;
                    END_IF;
                40:
                    IF CncBusy AND NOT CncDone AND (SegmentsDone = 0) THEN
                        v_state := 45;
                        v_pathSeen := TRUE;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                45:
                    IF CncDone AND NOT CncBusy AND CncValid AND (CompletedJobId = v_heldJob) AND PathComplete AND (SegmentsDone = 4) AND AxisStopped THEN
                        v_state := 50;
                        v_pathAccepted := TRUE;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_state := 999;
                        v_error := 145;
                    END_IF;
                50:
                    IF CncReady AND NOT CncBusy AND NOT CncDone AND AxisStopped THEN
                        v_state := 60;
                        v_pathCleared := TRUE;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                60:
                    IF AbrasiveGateClosed AND NOT AbrasiveFlowOK AND (AbrasiveGps = 0.0) THEN
                        v_state := 65;
                        v_abrasiveIsolated := TRUE;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                65:
                    IF v_elapsedMs >= 2000 THEN
                        v_state := 70;
                        v_flushed := TRUE;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 165;
                    END_IF;
                70:
                    IF PumpStopped AND JetClosed AND BleedOpen AND (PressureBar = 0.0) THEN
                        v_state := 80;
                        v_depressurized := TRUE;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                80:
                    IF HeadParked AND AxisStopped THEN
                        v_state := 85;
                        v_parked := TRUE;
                    ELSIF v_elapsedMs >= 10000 THEN
                        v_state := 999;
                        v_error := 180;
                    END_IF;
                85:
                    IF FixtureReleased AND NOT FixtureClamped THEN
                        v_state := 90;
                        v_released := TRUE;
                    ELSIF v_elapsedMs >= 10000 THEN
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
    GuardLockRequest := (v_state <> 0);
    FixtureClampRequest := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 80) OR (v_state = 999));
    PumpRun := (((v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65)) AND v_clamped AND FixtureClamped AND NOT FixtureReleased AND RecipeQualified AND PathQualified AND GuardClosed AND GuardLocked AND PumpReady AND WaterSupplyOK);
    JetOpenRequest := (((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65)) AND v_clamped AND v_pressureSeen AND FixtureClamped AND NOT FixtureReleased AND NOT PumpStopped AND NOT BleedOpen AND PressureBar >= 2800.0 AND PressureBar <= 3200.0);
    AbrasiveFeed := (((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND v_jetSeen AND JetFlowOK AND NOT JetClosed AND NOT PumpStopped AND NOT BleedOpen AND PressureBar >= 2800.0 AND PressureBar <= 3200.0);
    PathStart := ((v_state = 40) AND v_abrasiveSeen AND HeadAtStart AND CncReady AND NOT CncBusy AND NOT CncDone AND NOT PumpStopped AND NOT BleedOpen AND PressureBar >= 2800.0 AND PressureBar <= 3200.0 AND NOT AbrasiveGateClosed AND AbrasiveFlowOK AND AbrasiveGps >= 4.0 AND AbrasiveGps <= 6.0 AND JetFlowOK AND NOT JetClosed);
    PathAck := (v_state = 50);
    BleedRequest := ((v_state = 0) OR (v_state = 10) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 999));
    HeadParkRequest := ((v_state = 80) AND v_depressurized AND PumpStopped AND JetClosed AND BleedOpen AND (PressureBar = 0.0));
    FixtureReleaseRequest := ((v_state = 85) AND v_parked AND HeadParked AND AxisStopped AND PumpStopped AND JetClosed AND BleedOpen AND (PressureBar = 0.0));
    Abort := (v_state = 999);
    Quarantine := (v_state = 999);
    PlateHandover := ((v_state = 90) AND v_pathAccepted AND v_flushed AND v_depressurized AND v_parked AND v_released AND PumpStopped AND JetClosed AND BleedOpen AND (PressureBar = 0.0) AND HeadParked AND AxisStopped);

END_FUNCTION_BLOCK