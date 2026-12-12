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
    TubeLocated : BOOL;
    TubePrepared : BOOL;
    ToolingQualified : BOOL;
    WiperQualified : BOOL;
    LubeQualified : BOOL;
    MandrelIn : BOOL;
    MandrelOut : BOOL;
    MandrelReady : BOOL;
    MandrelAlarm : BOOL;
    ClampClosed : BOOL;
    ClampOpen : BOOL;
    PressureDieClosed : BOOL;
    PressureDieOpen : BOOL;
    ArmHome : BOOL;
    AxisStopped : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    BendReady : BOOL;
    BendBusy : BOOL;
    BendDone : BOOL;
    BendMoving : BOOL;
    BendAlarm : BOOL;
    CurveComplete : BOOL;
    CurveAccepted : BOOL;
    UnloadHome : BOOL;
    UnloadReady : BOOL;
    UnloadAlarm : BOOL;
    UnloadPathQualified : BOOL;
    GripClosed : BOOL;
    GripOpen : BOOL;
    TubeCaptured : BOOL;
    TubeClear : BOOL;
    AtDestination : BOOL;
    DestinationReady : BOOL;
    PartDeposited : BOOL;
    BendRecipe : DINT;
    ArmAngleDeg : REAL;
    PressureLoadKN : REAL;
    InspectReady : BOOL;
    InspectBusy : BOOL;
    InspectDone : BOOL;
    InspectAlarm : BOOL;
    InspectHeadHome : BOOL;
    InspectMethodQualified : BOOL;
    InspectAccessQualified : BOOL;
    NestSupportQualified : BOOL;
    NestOccupied : BOOL;
    NestStable : BOOL;
    TubeRelaxed : BOOL;
    AngleCoverageComplete : BOOL;
    SectionCoverageComplete : BOOL;
    RelaxedAngleDeg : REAL;
    MaxOvalityPct : REAL;
    InspectRecipe : DINT;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    MandrelInsertCmd : BOOL;
    MandrelExtractCmd : BOOL;
    ClampCloseCmd : BOOL;
    ClampOpenCmd : BOOL;
    PressureCloseCmd : BOOL;
    PressureOpenCmd : BOOL;
    BendExecute : BOOL;
    BendAck : BOOL;
    BendAbort : BOOL;
    AxisAbort : BOOL;
    GripCloseCmd : BOOL;
    GripOpenCmd : BOOL;
    UnloadLiftCmd : BOOL;
    UnloadPlaceCmd : BOOL;
    UnloadHomeCmd : BOOL;
    UnloadAbort : BOOL;
    ArmReturnCmd : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    BendRequest : DINT;
    InspectExecute : BOOL;
    InspectAck : BOOL;
    InspectAbort : BOOL;
    InspectRequest : DINT;
    ReleaseToDownstream : BOOL;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_startEdge : BOOL;
    v_MandrelInserted : BOOL := FALSE;
    v_TubeClamped : BOOL := FALSE;
    v_PressureEstablished : BOOL := FALSE;
    v_BendStarted : BOOL := FALSE;
    v_MotionSeen : BOOL := FALSE;
    v_BendQualified : BOOL := FALSE;
    v_MandrelRemoved : BOOL := FALSE;
    v_PartCaptured : BOOL := FALSE;
    v_ToolsCleared : BOOL := FALSE;
    v_ArmReturned : BOOL := FALSE;
    v_RejectLatched : BOOL := FALSE;
    v_InspectStarted : BOOL := FALSE;
    v_AngleQualified : BOOL := FALSE;
    v_SectionQualified : BOOL := FALSE;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_faultFound : BOOL;
    v_faultCode : DINT;
    v_transitionTaken : BOOL;
    v_gotoState : DINT;
    fb_edge : User_RiseEdge;
END_VAR

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    v_faultFound := FALSE;
    v_faultCode := 0;

    IF v_state = 999 THEN
        v_resetGuard := (SafetyOK AND AirOK AND DriveReady AND NOT DriveAlarm AND MandrelReady AND NOT MandrelAlarm AND NOT BendAlarm AND UnloadReady AND NOT UnloadAlarm AND UnloadPathQualified AND NOT WorkpiecePresent AND ArmHome AND ArmAngleDeg <= 0.2 AND AxisStopped AND ClampOpen AND NOT ClampClosed AND PressureDieOpen AND NOT PressureDieClosed AND PressureLoadKN <= 0.2 AND MandrelOut AND NOT MandrelIn AND BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND AxisStopped AND UnloadHome AND GripOpen AND NOT GripClosed AND NOT TubeCaptured AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectAccessQualified AND NestSupportQualified AND NOT InspectAlarm AND NOT NestOccupied) AND (ArmAngleDeg = ArmAngleDeg AND ArmAngleDeg <= 3.4028234663852886e38 AND ArmAngleDeg >= -3.4028234663852886e38) AND (PressureLoadKN = PressureLoadKN AND PressureLoadKN <= 3.4028234663852886e38 AND PressureLoadKN >= -3.4028234663852886e38) AND (RelaxedAngleDeg = RelaxedAngleDeg AND RelaxedAngleDeg <= 3.4028234663852886e38 AND RelaxedAngleDeg >= -3.4028234663852886e38) AND (MaxOvalityPct = MaxOvalityPct AND MaxOvalityPct <= 3.4028234663852886e38 AND MaxOvalityPct >= -3.4028234663852886e38);
        IF ResetCmd AND v_resetGuard THEN
            v_MandrelInserted := FALSE;
            v_TubeClamped := FALSE;
            v_PressureEstablished := FALSE;
            v_BendStarted := FALSE;
            v_MotionSeen := FALSE;
            v_BendQualified := FALSE;
            v_MandrelRemoved := FALSE;
            v_PartCaptured := FALSE;
            v_ToolsCleared := FALSE;
            v_ArmReturned := FALSE;
            v_RejectLatched := FALSE;
            v_InspectStarted := FALSE;
            v_AngleQualified := FALSE;
            v_SectionQualified := FALSE;
            v_error := 0;
            v_state := 0;
        END_IF;
    ELSE
        IF NOT SafetyOK THEN
            v_faultFound := TRUE;
            v_faultCode := 1;
        ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultFound := TRUE;
            v_faultCode := 2;
        ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
            v_faultFound := TRUE;
            v_faultCode := 3;
        ELSIF (CycleMs <= 0 OR CycleMs > 100) THEN
            v_faultFound := TRUE;
            v_faultCode := 4;
        ELSIF NOT (ArmAngleDeg = ArmAngleDeg AND ArmAngleDeg <= 3.4028234663852886e38 AND ArmAngleDeg >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 900;
        ELSIF NOT (PressureLoadKN = PressureLoadKN AND PressureLoadKN <= 3.4028234663852886e38 AND PressureLoadKN >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 901;
        ELSIF NOT (RelaxedAngleDeg = RelaxedAngleDeg AND RelaxedAngleDeg <= 3.4028234663852886e38 AND RelaxedAngleDeg >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 902;
        ELSIF NOT (MaxOvalityPct = MaxOvalityPct AND MaxOvalityPct <= 3.4028234663852886e38 AND MaxOvalityPct >= -3.4028234663852886e38) THEN
            v_faultFound := TRUE;
            v_faultCode := 903;
        ELSIF (NOT AirOK OR NOT MandrelReady OR MandrelAlarm OR NOT DriveReady OR DriveAlarm OR BendAlarm OR NOT UnloadReady OR UnloadAlarm) THEN
            v_faultFound := TRUE;
            v_faultCode := 5;
        ELSIF ((MandrelIn AND MandrelOut) OR (ClampClosed AND ClampOpen) OR (PressureDieClosed AND PressureDieOpen) OR (GripClosed AND GripOpen)) THEN
            v_faultFound := TRUE;
            v_faultCode := 6;
        ELSIF (((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 86) OR (v_state = 87) OR (v_state = 88)) AND (NOT TubePrepared OR NOT ToolingQualified OR NOT WiperQualified OR NOT LubeQualified OR NOT UnloadPathQualified)) THEN
            v_faultFound := TRUE;
            v_faultCode := 7;
        ELSIF (((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND NOT WorkpiecePresent) THEN
            v_faultFound := TRUE;
            v_faultCode := 8;
        ELSIF (((v_state = 10) OR (v_state = 20)) AND NOT TubeLocated) THEN
            v_faultFound := TRUE;
            v_faultCode := 9;
        ELSIF (((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42)) AND (NOT MandrelIn OR MandrelOut)) THEN
            v_faultFound := TRUE;
            v_faultCode := 10;
        ELSIF (((v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60)) AND (NOT ClampClosed OR ClampOpen)) THEN
            v_faultFound := TRUE;
            v_faultCode := 11;
        ELSIF (((v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60)) AND (NOT PressureDieClosed OR PressureDieOpen OR NOT (PressureLoadKN >= 3.0 AND PressureLoadKN <= 5.0))) THEN
            v_faultFound := TRUE;
            v_faultCode := 12;
        ELSIF (((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40 AND NOT BendBusy)) AND NOT (ArmHome AND ArmAngleDeg <= 0.2 AND AxisStopped)) THEN
            v_faultFound := TRUE;
            v_faultCode := 13;
        ELSIF (((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50)) AND (NOT UnloadHome OR NOT GripOpen OR GripClosed OR TubeCaptured)) THEN
            v_faultFound := TRUE;
            v_faultCode := 14;
        ELSIF (((v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 86) OR (v_state = 87) OR (v_state = 88)) AND NOT (MandrelOut AND NOT MandrelIn)) THEN
            v_faultFound := TRUE;
            v_faultCode := 15;
        ELSIF (((v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 86)) AND NOT (GripClosed AND NOT GripOpen AND TubeCaptured)) THEN
            v_faultFound := TRUE;
            v_faultCode := 16;
        ELSIF (((v_state = 80) OR (v_state = 85) OR (v_state = 86) OR (v_state = 87) OR (v_state = 88)) AND NOT (ClampOpen AND NOT ClampClosed AND PressureDieOpen AND NOT PressureDieClosed AND PressureLoadKN <= 0.2)) THEN
            v_faultFound := TRUE;
            v_faultCode := 17;
        ELSIF (((v_state = 85) OR (v_state = 86) OR (v_state = 87) OR (v_state = 88)) AND (NOT TubeClear OR WorkpiecePresent)) THEN
            v_faultFound := TRUE;
            v_faultCode := 18;
        ELSIF (((v_state = 86) OR (v_state = 87) OR (v_state = 88) OR (v_state = 90) OR (v_state = 91)) AND NOT (ArmHome AND ArmAngleDeg <= 0.2 AND AxisStopped)) THEN
            v_faultFound := TRUE;
            v_faultCode := 19;
        ELSIF (((v_state = 86) OR (v_state = 87)) AND NOT DestinationReady) THEN
            v_faultFound := TRUE;
            v_faultCode := 20;
        ELSIF (v_state = 87 AND NOT AtDestination) THEN
            v_faultFound := TRUE;
            v_faultCode := 21;
        ELSIF (v_state = 88 AND (NOT GripOpen OR GripClosed OR TubeCaptured OR NOT PartDeposited)) THEN
            v_faultFound := TRUE;
            v_faultCode := 22;
        ELSIF (BendBusy AND BendDone) THEN
            v_faultFound := TRUE;
            v_faultCode := 23;
        ELSIF (BendBusy AND ((v_state <> 40) AND (v_state <> 41) AND (v_state <> 42))) THEN
            v_faultFound := TRUE;
            v_faultCode := 24;
        ELSIF (BendDone AND ((v_state <> 41) AND (v_state <> 42))) THEN
            v_faultFound := TRUE;
            v_faultCode := 25;
        ELSIF (v_state = 41 AND NOT BendBusy AND NOT BendDone) THEN
            v_faultFound := TRUE;
            v_faultCode := 26;
        ELSIF (((v_state = 41) OR (v_state = 42)) AND BendDone AND (BendRecipe <> 15 OR NOT CurveComplete)) THEN
            v_faultFound := TRUE;
            v_faultCode := 27;
        ELSIF (BendMoving AND ((v_state <> 40) AND (v_state <> 41))) THEN
            v_faultFound := TRUE;
            v_faultCode := 28;
        ELSIF (((v_state <> 40) AND (v_state <> 41) AND (v_state <> 42) AND (v_state <> 85) AND (v_state <> 999)) AND NOT (BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND AxisStopped)) THEN
            v_faultFound := TRUE;
            v_faultCode := 29;
        ELSIF (v_state = 85 AND (NOT BendReady OR BendBusy OR BendDone OR BendMoving)) THEN
            v_faultFound := TRUE;
            v_faultCode := 30;
        ELSIF (ArmAngleDeg < 0.0 OR ArmAngleDeg > 100.0 OR PressureLoadKN < 0.0 OR PressureLoadKN > 8.0) THEN
            v_faultFound := TRUE;
            v_faultCode := 31;
        ELSIF InspectAlarm THEN
            v_faultFound := TRUE;
            v_faultCode := 700;
        ELSIF (InspectBusy AND InspectDone) THEN
            v_faultFound := TRUE;
            v_faultCode := 701;
        ELSIF (InspectBusy AND ((v_state <> 201) AND (v_state <> 202) AND (v_state <> 203))) THEN
            v_faultFound := TRUE;
            v_faultCode := 702;
        ELSIF (InspectDone AND ((v_state <> 202) AND (v_state <> 203))) THEN
            v_faultFound := TRUE;
            v_faultCode := 703;
        ELSIF (v_state = 202 AND NOT InspectBusy AND NOT InspectDone) THEN
            v_faultFound := TRUE;
            v_faultCode := 704;
        ELSIF (((v_state = 202) OR (v_state = 203)) AND InspectDone AND (InspectRecipe <> 16 OR NOT AngleCoverageComplete)) THEN
            v_faultFound := TRUE;
            v_faultCode := 705;
        ELSIF (((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204)) AND (NOT (ArmHome AND AxisStopped AND ArmAngleDeg <= 0.2 AND MandrelOut AND NOT MandrelIn AND ClampOpen AND NOT ClampClosed AND PressureDieOpen AND NOT PressureDieClosed AND PressureLoadKN <= 0.2 AND BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND TubeClear AND NOT WorkpiecePresent) OR NOT (UnloadHome AND GripOpen AND NOT GripClosed AND NOT TubeCaptured) OR NOT (NestOccupied AND PartDeposited AND DestinationReady))) THEN
            v_faultFound := TRUE;
            v_faultCode := 706;
        ELSIF (((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204)) AND NOT (InspectMethodQualified AND InspectAccessQualified AND NestSupportQualified)) THEN
            v_faultFound := TRUE;
            v_faultCode := 707;
        ELSIF (((v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND (NOT NestStable OR NOT TubeRelaxed)) THEN
            v_faultFound := TRUE;
            v_faultCode := 708;
        ELSIF (((v_state <> 201) AND (v_state <> 202) AND (v_state <> 203) AND (v_state <> 204) AND (v_state <> 999)) AND NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome)) THEN
            v_faultFound := TRUE;
            v_faultCode := 709;
        ELSIF (RelaxedAngleDeg < 0.0 OR RelaxedAngleDeg > 180.0 OR MaxOvalityPct < 0.0 OR MaxOvalityPct > 100.0) THEN
            v_faultFound := TRUE;
            v_faultCode := 710;
        END_IF;

        IF v_faultFound THEN
            v_error := v_faultCode;
            v_state := 999;
        ELSE
            v_transitionTaken := FALSE;
            v_gotoState := v_state;
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND TubeLocated AND TubePrepared AND ToolingQualified AND WiperQualified AND LubeQualified AND ArmHome AND ArmAngleDeg <= 0.2 AND AxisStopped AND ClampOpen AND NOT ClampClosed AND PressureDieOpen AND NOT PressureDieClosed AND PressureLoadKN <= 0.2 AND MandrelOut AND NOT MandrelIn AND BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND AxisStopped AND UnloadHome AND UnloadReady AND UnloadPathQualified AND GripOpen AND NOT GripClosed AND NOT TubeCaptured AND DestinationReady AND NOT PartDeposited AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectAccessQualified AND NestSupportQualified AND NOT NestOccupied THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 10;
                        v_MandrelInserted := FALSE;
                        v_TubeClamped := FALSE;
                        v_PressureEstablished := FALSE;
                        v_BendStarted := FALSE;
                        v_MotionSeen := FALSE;
                        v_BendQualified := FALSE;
                        v_MandrelRemoved := FALSE;
                        v_PartCaptured := FALSE;
                        v_ToolsCleared := FALSE;
                        v_ArmReturned := FALSE;
                        v_RejectLatched := FALSE;
                        v_InspectStarted := FALSE;
                        v_AngleQualified := FALSE;
                        v_SectionQualified := FALSE;
                    END_IF;
                10:
                    IF MandrelIn AND NOT MandrelOut THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 20;
                        v_MandrelInserted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF ClampClosed THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 30;
                        v_TubeClamped := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF PressureDieClosed AND PressureLoadKN >= 3.0 AND PressureLoadKN <= 5.0 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 40;
                        v_PressureEstablished := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF BendBusy THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 41;
                        v_BendStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 999;
                        v_error := 140;
                    END_IF;
                41:
                    IF BendMoving AND NOT v_MotionSeen THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 41;
                        v_MotionSeen := TRUE;
                    ELSIF BendDone AND NOT BendBusy AND NOT BendMoving AND AxisStopped AND v_MotionSeen AND CurveAccepted AND ArmAngleDeg >= 91.5 AND ArmAngleDeg <= 92.5 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 42;
                        v_BendQualified := TRUE;
                    ELSIF BendDone AND NOT BendBusy AND NOT BendMoving AND AxisStopped THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 42;
                        v_RejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 999;
                        v_error := 141;
                    END_IF;
                42:
                    IF BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND AxisStopped THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 50;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 999;
                        v_error := 142;
                    END_IF;
                50:
                    IF MandrelOut AND NOT MandrelIn THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 60;
                        v_MandrelRemoved := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 999;
                        v_error := 150;
                    END_IF;
                60:
                    IF GripClosed AND NOT GripOpen AND TubeCaptured THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 70;
                        v_PartCaptured := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 999;
                        v_error := 160;
                    END_IF;
                70:
                    IF ClampOpen AND NOT ClampClosed AND PressureDieOpen AND NOT PressureDieClosed AND PressureLoadKN <= 0.2 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 80;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 999;
                        v_error := 170;
                    END_IF;
                80:
                    IF TubeClear AND NOT WorkpiecePresent THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 85;
                        v_ToolsCleared := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 999;
                        v_error := 180;
                    END_IF;
                85:
                    IF ArmHome AND ArmAngleDeg <= 0.2 AND AxisStopped THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 86;
                        v_ArmReturned := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 999;
                        v_error := 185;
                    END_IF;
                86:
                    IF AtDestination AND DestinationReady THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 87;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 999;
                        v_error := 186;
                    END_IF;
                87:
                    IF GripOpen AND NOT GripClosed AND PartDeposited AND NOT TubeCaptured THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 88;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 999;
                        v_error := 187;
                    END_IF;
                88:
                    IF UnloadHome AND v_RejectLatched THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 91;
                    ELSIF UnloadHome AND v_BendQualified AND NOT v_RejectLatched THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 200;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 999;
                        v_error := 188;
                    END_IF;
                90:
                    IF CycleAck AND NOT WorkpiecePresent AND NOT NestOccupied THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 0;
                    END_IF;
                91:
                    IF CycleAck AND NOT WorkpiecePresent AND NOT NestOccupied THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 0;
                    END_IF;
                200:
                    IF v_elapsedMs >= 300 AND NestStable AND TubeRelaxed AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 201;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 999;
                        v_error := 300;
                    END_IF;
                201:
                    IF InspectBusy THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 202;
                        v_InspectStarted := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 999;
                        v_error := 301;
                    END_IF;
                202:
                    IF InspectDone AND NOT InspectBusy AND RelaxedAngleDeg >= 89.5 AND RelaxedAngleDeg <= 90.5 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 203;
                        v_AngleQualified := TRUE;
                        v_SectionQualified := FALSE;
                    ELSIF InspectDone AND NOT InspectBusy THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 203;
                        v_RejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 999;
                        v_error := 302;
                    END_IF;
                203:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 204;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 999;
                        v_error := 303;
                    END_IF;
                204:
                    IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND v_RejectLatched THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 91;
                    ELSIF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND v_AngleQualified AND NOT v_RejectLatched THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 90;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_transitionTaken := TRUE;
                        v_gotoState := 999;
                        v_error := 304;
                    END_IF;
            END_CASE;
            IF v_transitionTaken THEN
                v_state := v_gotoState;
            END_IF;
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
    MandrelInsertCmd := (v_state = 10 AND ArmHome AND ArmAngleDeg <= 0.2 AND AxisStopped AND ClampOpen AND NOT ClampClosed AND PressureDieOpen AND NOT PressureDieClosed AND PressureLoadKN <= 0.2 AND BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND AxisStopped AND WorkpiecePresent AND TubeLocated);
    MandrelExtractCmd := (v_state = 50 AND ClampClosed AND NOT ClampOpen AND PressureDieClosed AND NOT PressureDieOpen AND WorkpiecePresent AND BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND AxisStopped AND PressureLoadKN >= 3.0 AND PressureLoadKN <= 5.0);
    ClampCloseCmd := ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60));
    PressureCloseCmd := ((v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60));
    ClampOpenCmd := (v_state = 70 AND MandrelOut AND NOT MandrelIn AND BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND AxisStopped AND GripClosed AND NOT GripOpen AND TubeCaptured);
    PressureOpenCmd := (v_state = 70 AND MandrelOut AND NOT MandrelIn AND BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND AxisStopped AND GripClosed AND NOT GripOpen AND TubeCaptured);
    BendExecute := (v_state = 40 AND ClampClosed AND NOT ClampOpen AND PressureDieClosed AND NOT PressureDieOpen AND WorkpiecePresent AND PressureLoadKN >= 3.0 AND PressureLoadKN <= 5.0 AND MandrelIn AND NOT MandrelOut AND UnloadHome AND GripOpen);
    BendAck := (v_state = 42 AND AxisStopped AND NOT BendMoving);
    BendAbort := (v_state = 999);
    AxisAbort := (v_state = 999);
    GripCloseCmd := (((v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 86)) AND MandrelOut AND NOT MandrelIn AND BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND AxisStopped);
    UnloadLiftCmd := (v_state = 80 AND GripClosed AND NOT GripOpen AND TubeCaptured AND ClampOpen AND NOT ClampClosed AND PressureDieOpen AND NOT PressureDieClosed AND PressureLoadKN <= 0.2 AND MandrelOut AND NOT MandrelIn AND BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND AxisStopped);
    ArmReturnCmd := (v_state = 85 AND v_ToolsCleared AND TubeClear AND NOT WorkpiecePresent AND GripClosed AND NOT GripOpen AND TubeCaptured AND ClampOpen AND NOT ClampClosed AND PressureDieOpen AND NOT PressureDieClosed AND PressureLoadKN <= 0.2 AND MandrelOut AND NOT MandrelIn AND BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving);
    UnloadPlaceCmd := (v_state = 86 AND ArmHome AND ArmAngleDeg <= 0.2 AND AxisStopped AND GripClosed AND NOT GripOpen AND TubeCaptured AND TubeClear AND DestinationReady);
    GripOpenCmd := (v_state = 87 AND AtDestination AND DestinationReady AND ArmHome AND ArmAngleDeg <= 0.2 AND AxisStopped);
    UnloadHomeCmd := (v_state = 88 AND GripOpen AND NOT GripClosed AND PartDeposited AND NOT TubeCaptured AND ArmHome AND ArmAngleDeg <= 0.2 AND AxisStopped);
    UnloadAbort := (v_state = 999);
    BendRequest := 15;
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    Quarantine := (v_RejectLatched OR (v_state = 999 AND v_BendStarted));
    InspectExecute := (v_state = 201 AND ArmHome AND AxisStopped AND ArmAngleDeg <= 0.2 AND MandrelOut AND NOT MandrelIn AND ClampOpen AND NOT ClampClosed AND PressureDieOpen AND NOT PressureDieClosed AND PressureLoadKN <= 0.2 AND BendReady AND NOT BendBusy AND NOT BendDone AND NOT BendMoving AND TubeClear AND NOT WorkpiecePresent AND UnloadHome AND GripOpen AND NOT GripClosed AND NOT TubeCaptured AND NestOccupied AND PartDeposited AND DestinationReady AND InspectMethodQualified AND InspectAccessQualified AND NestSupportQualified AND NestStable AND TubeRelaxed AND InspectHeadHome);
    InspectAck := (v_state = 203);
    InspectAbort := (v_state = 999);
    InspectRequest := 16;
    ReleaseToDownstream := (((v_state = 90) OR (v_state = 91)) AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND UnloadHome AND GripOpen AND NOT GripClosed AND NOT TubeCaptured);
END_FUNCTION_BLOCK