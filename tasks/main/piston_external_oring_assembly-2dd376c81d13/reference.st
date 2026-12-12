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
    CarrierHome : BOOL;
    AtInstall : BOOL;
    AxisStopped : BOOL;
    StripperHome : BOOL;
    StripperEnd : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    RingAtFront : BOOL;
    OneRingOnly : BOOL;
    ToolingQualified : BOOL;
    SealMaterialMatched : BOOL;
    LubeCompatible : BOOL;
    LubeReady : BOOL;
    LubeBusy : BOOL;
    LubeDone : BOOL;
    LubeAlarm : BOOL;
    VisionReady : BOOL;
    VisionBusy : BOOL;
    VisionDone : BOOL;
    VisionAlarm : BOOL;
    VisionReferenceValid : BOOL;
    CoverageComplete : BOOL;
    SealPresent : BOOL;
    VisibleDamage : BOOL;
    LubeRecipe : DINT;
    VisionRecipe : DINT;
    DoseMl : REAL;
    StripTravelMm : REAL;
    StripForceN : REAL;
    AxialOffsetMm : REAL;
    MinProtrusionMm : REAL;
    MaxProtrusionMm : REAL;
    GapMm : REAL;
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
    LubeExecute : BOOL;
    LubeAck : BOOL;
    CarrierAdvance : BOOL;
    StripAdvance : BOOL;
    StripUnload : BOOL;
    StripReturn : BOOL;
    CarrierReturn : BOOL;
    VisionExecute : BOOL;
    VisionAck : BOOL;
    AbortCmd : BOOL;
    Quarantine : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    LubeRequest : DINT;
    VisionRequest : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_lubricated : BOOL := FALSE;
    v_stripStarted : BOOL := FALSE;
    v_loadSeen : BOOL := FALSE;
    v_transferred : BOOL := FALSE;
    v_relaxed : BOOL := FALSE;
    v_visionQualified : BOOL := FALSE;
    v_rejectLatched : BOOL := FALSE;
    v_startEdge : BOOL;
    v_oldState : DINT;
    fb_edge : User_RiseEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    IF v_state = 999 THEN
        IF ResetCmd AND (SafetyOK AND AirOK AND DriveReady AND NOT DriveAlarm AND NOT LubeAlarm AND NOT VisionAlarm AND VisionReferenceValid AND ClampOpen AND NOT ClampClosed AND NOT WorkpiecePresent AND CarrierHome AND NOT AtInstall AND AxisStopped AND StripperHome AND StripForceN <= 2.0 AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND VisionReady AND NOT VisionBusy AND NOT VisionDone) AND (DoseMl = DoseMl AND DoseMl <= 3.4028234663852886e38 AND DoseMl >= -3.4028234663852886e38) AND (StripTravelMm = StripTravelMm AND StripTravelMm <= 3.4028234663852886e38 AND StripTravelMm >= -3.4028234663852886e38) AND (StripForceN = StripForceN AND StripForceN <= 3.4028234663852886e38 AND StripForceN >= -3.4028234663852886e38) AND (AxialOffsetMm = AxialOffsetMm AND AxialOffsetMm <= 3.4028234663852886e38 AND AxialOffsetMm >= -3.4028234663852886e38) AND (MinProtrusionMm = MinProtrusionMm AND MinProtrusionMm <= 3.4028234663852886e38 AND MinProtrusionMm >= -3.4028234663852886e38) AND (MaxProtrusionMm = MaxProtrusionMm AND MaxProtrusionMm <= 3.4028234663852886e38 AND MaxProtrusionMm >= -3.4028234663852886e38) AND (GapMm = GapMm AND GapMm <= 3.4028234663852886e38 AND GapMm >= -3.4028234663852886e38) THEN
            v_lubricated := FALSE;
            v_stripStarted := FALSE;
            v_loadSeen := FALSE;
            v_transferred := FALSE;
            v_relaxed := FALSE;
            v_visionQualified := FALSE;
            v_rejectLatched := FALSE;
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
        ELSIF NOT (DoseMl = DoseMl AND DoseMl <= 3.4028234663852886e38 AND DoseMl >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (StripTravelMm = StripTravelMm AND StripTravelMm <= 3.4028234663852886e38 AND StripTravelMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (StripForceN = StripForceN AND StripForceN <= 3.4028234663852886e38 AND StripForceN >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT (AxialOffsetMm = AxialOffsetMm AND AxialOffsetMm <= 3.4028234663852886e38 AND AxialOffsetMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 903;
        ELSIF NOT (MinProtrusionMm = MinProtrusionMm AND MinProtrusionMm <= 3.4028234663852886e38 AND MinProtrusionMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 904;
        ELSIF NOT (MaxProtrusionMm = MaxProtrusionMm AND MaxProtrusionMm <= 3.4028234663852886e38 AND MaxProtrusionMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 905;
        ELSIF NOT (GapMm = GapMm AND GapMm <= 3.4028234663852886e38 AND GapMm >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 906;
        ELSIF (NOT AirOK) OR (NOT DriveReady) OR DriveAlarm OR LubeAlarm OR VisionAlarm OR (NOT VisionReferenceValid) THEN
            v_state := 999;
            v_error := 5;
        ELSIF (ClampClosed AND ClampOpen) OR (CarrierHome AND AtInstall) OR (StripperHome AND StripperEnd) THEN
            v_state := 999;
            v_error := 6;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 46) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 71) OR (v_state = 72)) AND (NOT WorkpiecePresent) THEN
            v_state := 999;
            v_error := 7;
        ELSIF ((v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 46) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 71) OR (v_state = 72)) AND (NOT ClampClosed) THEN
            v_state := 999;
            v_error := 8;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 46) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 71) OR (v_state = 72)) AND (NOT (ToolingQualified AND SealMaterialMatched AND LubeCompatible)) THEN
            v_state := 999;
            v_error := 9;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 30)) AND ((NOT RingAtFront) OR (NOT OneRingOnly)) THEN
            v_state := 999;
            v_error := 10;
        ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 46)) AND (NOT (AtInstall AND NOT CarrierHome AND AxisStopped)) THEN
            v_state := 999;
            v_error := 11;
        ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 60) OR (v_state = 70) OR (v_state = 71) OR (v_state = 72) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT (CarrierHome AND NOT AtInstall AND AxisStopped)) THEN
            v_state := 999;
            v_error := 12;
        ELSIF ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 46) AND (v_state <> 999)) AND (NOT StripperHome) THEN
            v_state := 999;
            v_error := 13;
        ELSIF (StripTravelMm < 0.0) OR (StripTravelMm > 3.5) OR (StripForceN < 0.0) OR (StripForceN > 60.0) OR (DoseMl < 0.0) THEN
            v_state := 999;
            v_error := 14;
        ELSIF (v_state = 40) AND (StripTravelMm >= 0.5) AND (StripTravelMm <= 2.5) AND ((StripForceN < 5.0) OR (StripForceN > 30.0)) THEN
            v_state := 999;
            v_error := 15;
        ELSIF (v_state = 40) AND StripperEnd AND (RingAtFront OR (NOT v_loadSeen)) THEN
            v_state := 999;
            v_error := 16;
        ELSIF (v_state = 40) AND (NOT RingAtFront) AND (NOT StripperEnd) THEN
            v_state := 999;
            v_error := 17;
        ELSIF ((v_state = 45) OR (v_state = 46) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 71) OR (v_state = 72) OR (v_state = 80)) AND RingAtFront THEN
            v_state := 999;
            v_error := 18;
        ELSIF ((v_state = 46) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 71) OR (v_state = 72) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (StripForceN > 2.0) THEN
            v_state := 999;
            v_error := 19;
        ELSIF LubeBusy AND LubeDone THEN
            v_state := 999;
            v_error := 20;
        ELSIF LubeBusy AND ((v_state <> 20) AND (v_state <> 21) AND (v_state <> 22)) THEN
            v_state := 999;
            v_error := 21;
        ELSIF LubeDone AND ((v_state <> 21) AND (v_state <> 22)) THEN
            v_state := 999;
            v_error := 22;
        ELSIF (v_state = 21) AND (NOT LubeBusy) AND (NOT LubeDone) THEN
            v_state := 999;
            v_error := 23;
        ELSIF ((v_state = 21) OR (v_state = 22)) AND LubeDone AND (LubeRecipe <> 5) THEN
            v_state := 999;
            v_error := 24;
        ELSIF ((v_state <> 20) AND (v_state <> 21) AND (v_state <> 22) AND (v_state <> 999)) AND (NOT (LubeReady AND NOT LubeBusy AND NOT LubeDone)) THEN
            v_state := 999;
            v_error := 25;
        ELSIF VisionBusy AND VisionDone THEN
            v_state := 999;
            v_error := 26;
        ELSIF VisionBusy AND ((v_state <> 70) AND (v_state <> 71) AND (v_state <> 72)) THEN
            v_state := 999;
            v_error := 27;
        ELSIF VisionDone AND ((v_state <> 71) AND (v_state <> 72)) THEN
            v_state := 999;
            v_error := 28;
        ELSIF (v_state = 71) AND (NOT VisionBusy) AND (NOT VisionDone) THEN
            v_state := 999;
            v_error := 29;
        ELSIF ((v_state = 71) OR (v_state = 72)) AND VisionDone AND ((VisionRecipe <> 5) OR (NOT CoverageComplete)) THEN
            v_state := 999;
            v_error := 30;
        ELSIF ((v_state <> 70) AND (v_state <> 71) AND (v_state <> 72) AND (v_state <> 999)) AND (NOT (VisionReady AND NOT VisionBusy AND NOT VisionDone)) THEN
            v_state := 999;
            v_error := 31;
        ELSIF (MinProtrusionMm < 0.0) OR (MaxProtrusionMm < MinProtrusionMm) OR (GapMm < 0.0) THEN
            v_state := 999;
            v_error := 32;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND CarrierHome AND NOT AtInstall AND AxisStopped AND StripperHome AND RingAtFront AND OneRingOnly AND ToolingQualified AND SealMaterialMatched AND LubeCompatible AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND VisionReady AND NOT VisionBusy AND NOT VisionDone THEN
                        v_state := 10;
                        v_lubricated := FALSE;
                        v_stripStarted := FALSE;
                        v_loadSeen := FALSE;
                        v_transferred := FALSE;
                        v_relaxed := FALSE;
                        v_visionQualified := FALSE;
                        v_rejectLatched := FALSE;
                    END_IF;
                10:
                    IF ClampClosed THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF LubeBusy THEN
                        v_state := 21;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                21:
                    IF LubeDone AND NOT LubeBusy AND DoseMl >= 0.02 AND DoseMl <= 0.04 THEN
                        v_state := 22;
                        v_lubricated := TRUE;
                    ELSIF LubeDone AND NOT LubeBusy THEN
                        v_state := 999;
                        v_error := 221;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 121;
                    END_IF;
                22:
                    IF LubeReady AND NOT LubeBusy AND NOT LubeDone THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 122;
                    END_IF;
                30:
                    IF AtInstall AND NOT CarrierHome AND AxisStopped THEN
                        v_state := 40;
                        v_stripStarted := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF StripperEnd AND NOT RingAtFront AND v_loadSeen THEN
                        v_state := 45;
                        v_transferred := TRUE;
                    ELSIF StripTravelMm >= 0.5 AND StripTravelMm <= 2.5 AND NOT v_loadSeen THEN
                        v_state := 40;
                        v_loadSeen := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                45:
                    IF StripForceN <= 2.0 THEN
                        v_state := 46;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 145;
                    END_IF;
                46:
                    IF StripperHome THEN
                        v_state := 50;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 146;
                    END_IF;
                50:
                    IF CarrierHome AND NOT AtInstall AND AxisStopped THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                60:
                    IF v_elapsedMs >= 500 THEN
                        v_state := 70;
                        v_relaxed := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                70:
                    IF VisionBusy THEN
                        v_state := 71;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                71:
                    IF VisionDone AND NOT VisionBusy AND SealPresent AND NOT VisibleDamage AND AxialOffsetMm >= -0.15 AND AxialOffsetMm <= 0.15 AND MinProtrusionMm >= 1.7 AND MaxProtrusionMm <= 2.3 AND GapMm <= 0.1 THEN
                        v_state := 72;
                        v_visionQualified := TRUE;
                    ELSIF VisionDone AND NOT VisionBusy THEN
                        v_state := 72;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 171;
                    END_IF;
                72:
                    IF VisionReady AND NOT VisionBusy AND NOT VisionDone THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 5000 THEN
                        v_state := 999;
                        v_error := 172;
                    END_IF;
                80:
                    IF ClampOpen AND v_rejectLatched THEN
                        v_state := 91;
                    ELSIF ClampOpen AND v_visionQualified AND NOT v_rejectLatched THEN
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 46) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 71) OR (v_state = 72));
    ClampOpenCmd := (v_state = 80) AND CarrierHome AND NOT AtInstall AND AxisStopped AND StripperHome AND StripForceN <= 2.0 AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND VisionReady AND NOT VisionBusy AND NOT VisionDone;
    LubeExecute := (v_state = 20) AND ClampClosed AND WorkpiecePresent AND RingAtFront AND OneRingOnly AND CarrierHome AND NOT AtInstall AND AxisStopped AND StripperHome AND ToolingQualified AND SealMaterialMatched AND LubeCompatible;
    LubeAck := (v_state = 22);
    CarrierAdvance := (v_state = 30) AND v_lubricated AND RingAtFront AND OneRingOnly AND ClampClosed AND StripperHome AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND VisionReady AND NOT VisionBusy AND NOT VisionDone;
    StripAdvance := (v_state = 40) AND AtInstall AND NOT CarrierHome AND AxisStopped AND ClampClosed AND WorkpiecePresent AND v_lubricated AND ToolingQualified AND SealMaterialMatched AND LubeCompatible;
    StripUnload := (v_state = 45);
    StripReturn := (v_state = 46) AND AtInstall AND NOT CarrierHome AND AxisStopped AND ClampClosed AND StripForceN <= 2.0;
    CarrierReturn := (v_state = 50) AND ClampClosed AND StripperHome AND StripForceN <= 2.0 AND v_transferred;
    VisionExecute := (v_state = 70) AND CarrierHome AND NOT AtInstall AND AxisStopped AND StripperHome AND ClampClosed AND WorkpiecePresent AND v_transferred AND v_relaxed;
    VisionAck := (v_state = 72);
    AbortCmd := (v_state = 999);
    Quarantine := v_rejectLatched OR ((v_state = 999) AND v_stripStarted);
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    LubeRequest := 5;
    VisionRequest := 5;

END_FUNCTION_BLOCK