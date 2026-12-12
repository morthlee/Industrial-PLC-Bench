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
    FilterInstalled : BOOL;
    FilterSeated : BOOL;
    BoxDryQualified : BOOL;
    PreheatQualified : BOOL;
    AlloyMatched : BOOL;
    RecipeQualified : BOOL;
    MeasurementsValid : BOOL;
    ContainmentReady : BOOL;
    BypassOpen : BOOL;
    EquipmentAlarm : BOOL;
    FeedClosed : BOOL;
    OutletClosed : BOOL;
    DrainsClosed : BOOL;
    MetalPresent : BOOL;
    NoMetalVerified : BOOL;
    EndCampaign : BOOL;
    CasterHold : BOOL;
    DrainPermit : BOOL;
    ReceiverDryQualified : BOOL;
    ReceiverCapacityOK : BOOL;
    ReceiverRouteVerified : BOOL;
    ThermalHoldPermitted : BOOL;
    UpstreamMm : REAL;
    DownstreamMm : REAL;
    ThroughLMin : REAL;
    InletLMin : REAL;
    OutletLMin : REAL;
    MeltTempC : REAL;
    BatchId : DINT;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    FeedEnable : BOOL;
    OutletEnable : BOOL;
    FeedCloseRequest : BOOL;
    OutletCloseRequest : BOOL;
    DrainOpenRequest : BOOL;
    ThermalHoldRequest : BOOL;
    DownstreamRunPermit : BOOL;
    CasterHoldRequest : BOOL;
    CampaignComplete : BOOL;
    Quarantine : BOOL;
    FeedSetLMin : REAL;
    OutletSetLMin : REAL;
    RequestedBatchId : DINT;
END_VAR
VAR
    v_state : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_error : DINT;
    v_started : BOOL;
    v_primed : BOOL;
    v_flowEstablished : BOOL;
    v_endSeen : BOOL;
    v_isolatedSeen : BOOL;
    v_drainStarted : BOOL;
    v_emptied : BOOL;
    v_closedSeen : BOOL;
    v_selectedBatch : DINT;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_feedEnableCond : BOOL;
    v_outletEnableCond : BOOL;
    v_downstreamPermitCond : BOOL;
    v_casterHoldCond : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_resetGuard := (SafetyOK AND FilterInstalled AND FilterSeated AND BoxDryQualified AND PreheatQualified AND AlloyMatched AND RecipeQualified AND MeasurementsValid AND ContainmentReady AND NOT BypassOpen AND NOT EquipmentAlarm AND (BatchId > 0) AND (UpstreamMm <= 2.0) AND (DownstreamMm <= 2.0) AND NOT MetalPresent AND NoMetalVerified AND FeedClosed AND OutletClosed AND (InletLMin <= 0.1) AND (OutletLMin <= 0.1) AND DrainsClosed AND NOT WorkpiecePresent) AND (UpstreamMm = UpstreamMm) AND (UpstreamMm <= 3.4028234663852886e38) AND (UpstreamMm >= -3.4028234663852886e38) AND (DownstreamMm = DownstreamMm) AND (DownstreamMm <= 3.4028234663852886e38) AND (DownstreamMm >= -3.4028234663852886e38) AND (ThroughLMin = ThroughLMin) AND (ThroughLMin <= 3.4028234663852886e38) AND (ThroughLMin >= -3.4028234663852886e38) AND (InletLMin = InletLMin) AND (InletLMin <= 3.4028234663852886e38) AND (InletLMin >= -3.4028234663852886e38) AND (OutletLMin = OutletLMin) AND (OutletLMin <= 3.4028234663852886e38) AND (OutletLMin >= -3.4028234663852886e38) AND (MeltTempC = MeltTempC) AND (MeltTempC <= 3.4028234663852886e38) AND (MeltTempC >= -3.4028234663852886e38);

    IF v_state = 999 THEN
        IF ResetCmd AND v_resetGuard THEN
            v_started := FALSE;
            v_primed := FALSE;
            v_flowEstablished := FALSE;
            v_endSeen := FALSE;
            v_isolatedSeen := FALSE;
            v_drainStarted := FALSE;
            v_emptied := FALSE;
            v_closedSeen := FALSE;
            v_selectedBatch := 0;
            v_error := 0;
            v_state := 0;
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
        ELSIF NOT (UpstreamMm = UpstreamMm) OR NOT (UpstreamMm <= 3.4028234663852886e38) OR NOT (UpstreamMm >= -3.4028234663852886e38) THEN
            v_error := 900;
            v_state := 999;
        ELSIF NOT (DownstreamMm = DownstreamMm) OR NOT (DownstreamMm <= 3.4028234663852886e38) OR NOT (DownstreamMm >= -3.4028234663852886e38) THEN
            v_error := 901;
            v_state := 999;
        ELSIF NOT (ThroughLMin = ThroughLMin) OR NOT (ThroughLMin <= 3.4028234663852886e38) OR NOT (ThroughLMin >= -3.4028234663852886e38) THEN
            v_error := 902;
            v_state := 999;
        ELSIF NOT (InletLMin = InletLMin) OR NOT (InletLMin <= 3.4028234663852886e38) OR NOT (InletLMin >= -3.4028234663852886e38) THEN
            v_error := 903;
            v_state := 999;
        ELSIF NOT (OutletLMin = OutletLMin) OR NOT (OutletLMin <= 3.4028234663852886e38) OR NOT (OutletLMin >= -3.4028234663852886e38) THEN
            v_error := 904;
            v_state := 999;
        ELSIF NOT (MeltTempC = MeltTempC) OR NOT (MeltTempC <= 3.4028234663852886e38) OR NOT (MeltTempC >= -3.4028234663852886e38) THEN
            v_error := 905;
            v_state := 999;
        ELSIF EquipmentAlarm OR BypassOpen THEN
            v_error := 5;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60)) AND (NOT (FilterInstalled AND FilterSeated AND BoxDryQualified AND PreheatQualified AND AlloyMatched AND RecipeQualified AND MeasurementsValid AND ContainmentReady AND NOT BypassOpen AND NOT EquipmentAlarm AND (BatchId > 0)) OR (BatchId <> v_selectedBatch)) THEN
            v_error := 6;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 20)) AND (EndCampaign OR CasterHold) THEN
            v_error := 7;
            v_state := 999;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45)) AND NOT DrainsClosed THEN
            v_error := 8;
            v_state := 999;
        ELSIF ((v_state = 45) OR (v_state = 50) OR (v_state = 60)) AND NOT (FeedClosed AND OutletClosed AND (InletLMin <= 0.1) AND (OutletLMin <= 0.1)) THEN
            v_error := 9;
            v_state := 999;
        ELSIF (v_state = 50) AND NOT (DrainPermit AND ReceiverDryQualified AND ReceiverCapacityOK AND ReceiverRouteVerified) THEN
            v_error := 10;
            v_state := 999;
        ELSIF MetalPresent AND NOT ((MeltTempC >= 700.0) AND (MeltTempC <= 740.0)) THEN
            v_error := 11;
            v_state := 999;
        ELSIF (v_state = 30) AND NOT EndCampaign AND NOT CasterHold AND NOT ((ThroughLMin >= 20.0) AND (ThroughLMin <= 40.0) AND (InletLMin >= 20.0) AND (InletLMin <= 40.0) AND (OutletLMin >= 20.0) AND (OutletLMin <= 40.0) AND NOT FeedClosed AND NOT OutletClosed AND (DownstreamMm >= 40.0) AND (DownstreamMm <= 110.0) AND ((UpstreamMm - DownstreamMm) >= 20.0) AND ((UpstreamMm - DownstreamMm) <= 100.0)) THEN
            v_error := 12;
            v_state := 999;
        ELSIF (UpstreamMm > 220.0) OR (DownstreamMm > 180.0) OR ((UpstreamMm - DownstreamMm) > 150.0) THEN
            v_error := 13;
            v_state := 999;
        ELSIF NoMetalVerified AND (MetalPresent OR (UpstreamMm > 2.0) OR (DownstreamMm > 2.0)) THEN
            v_error := 14;
            v_state := 999;
        ELSIF (UpstreamMm < 0.0) OR (DownstreamMm < 0.0) OR (ThroughLMin < 0.0) OR (InletLMin < 0.0) OR (OutletLMin < 0.0) OR (ThroughLMin > 120.0) OR (InletLMin > 120.0) OR (OutletLMin > 120.0) OR (MeltTempC < 0.0) OR (MeltTempC > 900.0) OR (BatchId < 0) THEN
            v_error := 15;
            v_state := 999;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND FilterInstalled AND FilterSeated AND BoxDryQualified AND PreheatQualified AND AlloyMatched AND RecipeQualified AND MeasurementsValid AND ContainmentReady AND NOT BypassOpen AND NOT EquipmentAlarm AND (BatchId > 0) AND (UpstreamMm <= 2.0) AND (DownstreamMm <= 2.0) AND NOT MetalPresent AND NoMetalVerified AND FeedClosed AND OutletClosed AND (InletLMin <= 0.1) AND (OutletLMin <= 0.1) AND DrainsClosed AND NOT EndCampaign AND NOT CasterHold THEN
                        v_state := 10;
                        v_started := TRUE;
                        v_primed := FALSE;
                        v_flowEstablished := FALSE;
                        v_endSeen := FALSE;
                        v_isolatedSeen := FALSE;
                        v_drainStarted := FALSE;
                        v_emptied := FALSE;
                        v_closedSeen := FALSE;
                        v_selectedBatch := BatchId;
                    END_IF;
                10:
                    IF (ThroughLMin >= 5.0) AND MetalPresent THEN
                        v_state := 20;
                        v_primed := TRUE;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF (ThroughLMin >= 20.0) AND (ThroughLMin <= 40.0) AND (InletLMin >= 20.0) AND (InletLMin <= 40.0) AND (OutletLMin >= 20.0) AND (OutletLMin <= 40.0) AND NOT FeedClosed AND NOT OutletClosed AND (DownstreamMm >= 40.0) AND (DownstreamMm <= 110.0) AND ((UpstreamMm - DownstreamMm) >= 20.0) AND ((UpstreamMm - DownstreamMm) <= 100.0) THEN
                        v_state := 30;
                        v_flowEstablished := TRUE;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF EndCampaign OR CasterHold THEN
                        v_state := 40;
                        v_endSeen := TRUE;
                    END_IF;
                40:
                    IF FeedClosed AND OutletClosed AND (InletLMin <= 0.1) AND (OutletLMin <= 0.1) THEN
                        v_state := 45;
                        v_isolatedSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                45:
                    IF DrainPermit AND ReceiverDryQualified AND ReceiverCapacityOK AND ReceiverRouteVerified THEN
                        v_state := 50;
                        v_drainStarted := TRUE;
                    END_IF;
                50:
                    IF (UpstreamMm <= 2.0) AND (DownstreamMm <= 2.0) AND NOT MetalPresent AND NoMetalVerified THEN
                        v_state := 60;
                        v_emptied := TRUE;
                    ELSIF v_elapsedMs >= 60000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                60:
                    IF DrainsClosed AND (UpstreamMm <= 2.0) AND (DownstreamMm <= 2.0) AND NOT MetalPresent AND NoMetalVerified THEN
                        v_state := 90;
                        v_closedSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 160;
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

    v_feedEnableCond := ((v_state = 10) OR (v_state = 20) OR (v_state = 30)) AND FilterInstalled AND FilterSeated AND BoxDryQualified AND PreheatQualified AND AlloyMatched AND RecipeQualified AND MeasurementsValid AND ContainmentReady AND NOT BypassOpen AND NOT EquipmentAlarm AND (BatchId > 0) AND DrainsClosed AND NOT EndCampaign AND NOT CasterHold;
    v_outletEnableCond := ((v_state = 20) OR (v_state = 30)) AND FilterInstalled AND FilterSeated AND BoxDryQualified AND PreheatQualified AND AlloyMatched AND RecipeQualified AND MeasurementsValid AND ContainmentReady AND NOT BypassOpen AND NOT EquipmentAlarm AND (BatchId > 0) AND DrainsClosed AND NOT EndCampaign AND NOT CasterHold;
    v_downstreamPermitCond := (v_state = 30) AND FilterInstalled AND FilterSeated AND BoxDryQualified AND PreheatQualified AND AlloyMatched AND RecipeQualified AND MeasurementsValid AND ContainmentReady AND NOT BypassOpen AND NOT EquipmentAlarm AND (BatchId > 0) AND (ThroughLMin >= 20.0) AND (ThroughLMin <= 40.0) AND (InletLMin >= 20.0) AND (InletLMin <= 40.0) AND (OutletLMin >= 20.0) AND (OutletLMin <= 40.0) AND NOT FeedClosed AND NOT OutletClosed AND (DownstreamMm >= 40.0) AND (DownstreamMm <= 110.0) AND ((UpstreamMm - DownstreamMm) >= 20.0) AND ((UpstreamMm - DownstreamMm) <= 100.0) AND (MeltTempC >= 700.0) AND (MeltTempC <= 740.0) AND NOT EndCampaign AND NOT CasterHold;
    v_casterHoldCond := (v_state <> 30) OR NOT (FilterInstalled AND FilterSeated AND BoxDryQualified AND PreheatQualified AND AlloyMatched AND RecipeQualified AND MeasurementsValid AND ContainmentReady AND NOT BypassOpen AND NOT EquipmentAlarm AND (BatchId > 0)) OR NOT ((ThroughLMin >= 20.0) AND (ThroughLMin <= 40.0) AND (InletLMin >= 20.0) AND (InletLMin <= 40.0) AND (OutletLMin >= 20.0) AND (OutletLMin <= 40.0) AND NOT FeedClosed AND NOT OutletClosed AND (DownstreamMm >= 40.0) AND (DownstreamMm <= 110.0) AND ((UpstreamMm - DownstreamMm) >= 20.0) AND ((UpstreamMm - DownstreamMm) <= 100.0)) OR NOT ((MeltTempC >= 700.0) AND (MeltTempC <= 740.0)) OR EndCampaign OR CasterHold;

    StateCode := v_state;
    Busy := ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999));
    CycleDone := ((v_state = 90) OR (v_state = 91));
    Fault := (v_state = 999);
    FaultCode := v_error;
    GoodCount := v_goodCount;
    RejectCount := v_rejectCount;
    FeedEnable := v_feedEnableCond;
    OutletEnable := v_outletEnableCond;
    FeedCloseRequest := NOT v_feedEnableCond;
    OutletCloseRequest := NOT v_outletEnableCond;
    DrainOpenRequest := (v_state = 50) AND FeedClosed AND OutletClosed AND (InletLMin <= 0.1) AND (OutletLMin <= 0.1) AND DrainPermit AND ReceiverDryQualified AND ReceiverCapacityOK AND ReceiverRouteVerified;
    ThermalHoldRequest := MetalPresent AND ThermalHoldPermitted AND ContainmentReady;
    DownstreamRunPermit := v_downstreamPermitCond;
    CasterHoldRequest := v_casterHoldCond;
    CampaignComplete := (v_state = 90);
    Quarantine := (v_state = 999) AND v_started;
    IF v_feedEnableCond THEN
        FeedSetLMin := 30.0;
    ELSE
        FeedSetLMin := 0.0;
    END_IF;
    IF v_outletEnableCond THEN
        OutletSetLMin := 30.0;
    ELSE
        OutletSetLMin := 0.0;
    END_IF;
    RequestedBatchId := v_selectedBatch;
END_FUNCTION_BLOCK