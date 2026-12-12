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
    AirOK : BOOL;
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    TubePrepared : BOOL;
    TubeAtStop : BOOL;
    ToolingQualified : BOOL;
    StopIn : BOOL;
    StopClear : BOOL;
    RamHome : BOOL;
    FormEnd : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    LubeReady : BOOL;
    LubeBusy : BOOL;
    LubeDone : BOOL;
    LubeAlarm : BOOL;
    DoseComplete : BOOL;
    DoseAccepted : BOOL;
    RamPosMm : REAL;
    ForceKN : REAL;
    LubeRecipe : DINT;
    InspectReady : BOOL;
    InspectBusy : BOOL;
    InspectDone : BOOL;
    InspectAlarm : BOOL;
    InspectHeadHome : BOOL;
    InspectMethodQualified : BOOL;
    InspectAccessQualified : BOOL;
    InspectDatumStable : BOOL;
    InspectPartClean : BOOL;
    ProfileCoverageComplete : BOOL;
    NeckMinMm : REAL;
    NeckMaxMm : REAL;
    BeadMinMm : REAL;
    BeadMaxMm : REAL;
    WidthMinMm : REAL;
    WidthMaxMm : REAL;
    OffsetMinMm : REAL;
    OffsetMaxMm : REAL;
    InspectRecipe : DINT;
    GaugeReady : BOOL;
    GaugeBusy : BOOL;
    GaugeDone : BOOL;
    GaugeAlarm : BOOL;
    GaugeHome : BOOL;
    GaugeMethodQualified : BOOL;
    GaugeAccessQualified : BOOL;
    GaugeRecordComplete : BOOL;
    PassageClear : BOOL;
    GaugeRecipe : DINT;
    GaugeDepthMm : REAL;
    GaugePeakForceN : REAL;
END_VAR
VAR_OUTPUT
    StateCode : DINT;
    Busy : BOOL;
    CycleDone : BOOL;
    Fault : BOOL;
    FaultCode : DINT;
    GoodCount : DINT;
    RejectCount : DINT;
    StopExtendCmd : BOOL;
    StopRetractCmd : BOOL;
    ClampCloseCmd : BOOL;
    ClampOpenCmd : BOOL;
    LubeExecute : BOOL;
    LubeAck : BOOL;
    LubeAbort : BOOL;
    FormFeedCmd : BOOL;
    FormHoldCmd : BOOL;
    UnloadCmd : BOOL;
    RetractCmd : BOOL;
    RamAbort : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    Quarantine : BOOL;
    LubeRequest : DINT;
    InspectExecute : BOOL;
    InspectAck : BOOL;
    InspectAbort : BOOL;
    InspectRequest : DINT;
    GaugeExecute : BOOL;
    GaugeAck : BOOL;
    GaugeAbort : BOOL;
    GaugeRequest : DINT;
END_VAR
VAR
    v_state : DINT := 0;
    v_elapsedMs : DINT := 0;
    v_goodCount : DINT := 0;
    v_rejectCount : DINT := 0;
    v_error : DINT := 0;
    v_Located : BOOL := FALSE;
    v_LubeStarted : BOOL := FALSE;
    v_Lubed : BOOL := FALSE;
    v_NeckWindowSeen : BOOL := FALSE;
    v_EndReached : BOOL := FALSE;
    v_FormQualified : BOOL := FALSE;
    v_Unloaded : BOOL := FALSE;
    v_Returned : BOOL := FALSE;
    v_RejectLatched : BOOL := FALSE;
    v_InspectStarted : BOOL := FALSE;
    v_ProfileQualified : BOOL := FALSE;
    v_GaugeStarted : BOOL := FALSE;
    v_PassageQualified : BOOL := FALSE;
    v_startEdge : BOOL := FALSE;
    v_oldState : DINT := 0;
    v_resetGuard : BOOL := FALSE;
    v_faultFound : BOOL := FALSE;
    v_faultCode : DINT := 0;
    v_transitionFound : BOOL := FALSE;
    v_newState : DINT := 0;
    fb_edge : User_RisingEdge;
END_VAR

fb_edge(clk := StartCmd);
v_startEdge := fb_edge.q;

v_oldState := v_state;
v_elapsedMs := v_elapsedMs + CycleMs;

v_resetGuard := (SafetyOK AND AirOK AND DriveReady AND NOT DriveAlarm AND NOT LubeAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND RamHome AND NOT FormEnd AND RamPosMm <= 0.1 AND ForceKN <= 0.5 AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectAccessQualified AND NOT InspectAlarm AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND GaugeMethodQualified AND GaugeAccessQualified AND NOT GaugeAlarm) AND (RamPosMm = RamPosMm AND RamPosMm <= 3.4028234663852886e38 AND RamPosMm >= -3.4028234663852886e38) AND (ForceKN = ForceKN AND ForceKN <= 3.4028234663852886e38 AND ForceKN >= -3.4028234663852886e38) AND (NeckMinMm = NeckMinMm AND NeckMinMm <= 3.4028234663852886e38 AND NeckMinMm >= -3.4028234663852886e38) AND (NeckMaxMm = NeckMaxMm AND NeckMaxMm <= 3.4028234663852886e38 AND NeckMaxMm >= -3.4028234663852886e38) AND (BeadMinMm = BeadMinMm AND BeadMinMm <= 3.4028234663852886e38 AND BeadMinMm >= -3.4028234663852886e38) AND (BeadMaxMm = BeadMaxMm AND BeadMaxMm <= 3.4028234663852886e38 AND BeadMaxMm >= -3.4028234663852886e38) AND (WidthMinMm = WidthMinMm AND WidthMinMm <= 3.4028234663852886e38 AND WidthMinMm >= -3.4028234663852886e38) AND (WidthMaxMm = WidthMaxMm AND WidthMaxMm <= 3.4028234663852886e38 AND WidthMaxMm >= -3.4028234663852886e38) AND (OffsetMinMm = OffsetMinMm AND OffsetMinMm <= 3.4028234663852886e38 AND OffsetMinMm >= -3.4028234663852886e38) AND (OffsetMaxMm = OffsetMaxMm AND OffsetMaxMm <= 3.4028234663852886e38 AND OffsetMaxMm >= -3.4028234663852886e38) AND (GaugeDepthMm = GaugeDepthMm AND GaugeDepthMm <= 3.4028234663852886e38 AND GaugeDepthMm >= -3.4028234663852886e38) AND (GaugePeakForceN = GaugePeakForceN AND GaugePeakForceN <= 3.4028234663852886e38 AND GaugePeakForceN >= -3.4028234663852886e38);

IF v_state = 999 THEN
    IF ResetCmd AND v_resetGuard THEN
        v_Located := FALSE;
        v_LubeStarted := FALSE;
        v_Lubed := FALSE;
        v_NeckWindowSeen := FALSE;
        v_EndReached := FALSE;
        v_FormQualified := FALSE;
        v_Unloaded := FALSE;
        v_Returned := FALSE;
        v_RejectLatched := FALSE;
        v_InspectStarted := FALSE;
        v_ProfileQualified := FALSE;
        v_GaugeStarted := FALSE;
        v_PassageQualified := FALSE;
        v_error := 0;
        v_state := 0;
    END_IF;
ELSE
    v_faultFound := FALSE;
    IF NOT SafetyOK THEN
        v_faultFound := TRUE;
        v_faultCode := 1;
    ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faultFound := TRUE;
        v_faultCode := 2;
    ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
        v_faultFound := TRUE;
        v_faultCode := 3;
    ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
        v_faultFound := TRUE;
        v_faultCode := 4;
    ELSIF NOT (RamPosMm = RamPosMm AND RamPosMm <= 3.4028234663852886e38 AND RamPosMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 900;
    ELSIF NOT (ForceKN = ForceKN AND ForceKN <= 3.4028234663852886e38 AND ForceKN >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 901;
    ELSIF NOT (NeckMinMm = NeckMinMm AND NeckMinMm <= 3.4028234663852886e38 AND NeckMinMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 902;
    ELSIF NOT (NeckMaxMm = NeckMaxMm AND NeckMaxMm <= 3.4028234663852886e38 AND NeckMaxMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 903;
    ELSIF NOT (BeadMinMm = BeadMinMm AND BeadMinMm <= 3.4028234663852886e38 AND BeadMinMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 904;
    ELSIF NOT (BeadMaxMm = BeadMaxMm AND BeadMaxMm <= 3.4028234663852886e38 AND BeadMaxMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 905;
    ELSIF NOT (WidthMinMm = WidthMinMm AND WidthMinMm <= 3.4028234663852886e38 AND WidthMinMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 906;
    ELSIF NOT (WidthMaxMm = WidthMaxMm AND WidthMaxMm <= 3.4028234663852886e38 AND WidthMaxMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 907;
    ELSIF NOT (OffsetMinMm = OffsetMinMm AND OffsetMinMm <= 3.4028234663852886e38 AND OffsetMinMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 908;
    ELSIF NOT (OffsetMaxMm = OffsetMaxMm AND OffsetMaxMm <= 3.4028234663852886e38 AND OffsetMaxMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 909;
    ELSIF NOT (GaugeDepthMm = GaugeDepthMm AND GaugeDepthMm <= 3.4028234663852886e38 AND GaugeDepthMm >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 910;
    ELSIF NOT (GaugePeakForceN = GaugePeakForceN AND GaugePeakForceN <= 3.4028234663852886e38 AND GaugePeakForceN >= -3.4028234663852886e38) THEN
        v_faultFound := TRUE;
        v_faultCode := 911;
    ELSIF (NOT AirOK) OR (NOT DriveReady) OR DriveAlarm OR LubeAlarm THEN
        v_faultFound := TRUE;
        v_faultCode := 5;
    ELSIF (ClampOpen AND ClampClosed) OR (StopIn AND StopClear) OR (RamHome AND FormEnd) THEN
        v_faultFound := TRUE;
        v_faultCode := 6;
    ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 27) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND ((NOT WorkpiecePresent) OR (NOT TubePrepared) OR (NOT ToolingQualified)) THEN
        v_faultFound := TRUE;
        v_faultCode := 7;
    ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 27) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60)) AND (NOT ClampClosed) THEN
        v_faultFound := TRUE;
        v_faultCode := 8;
    ELSIF ((v_state = 25) OR (v_state = 26) OR (v_state = 27) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND (NOT (StopClear AND NOT StopIn)) THEN
        v_faultFound := TRUE;
        v_faultCode := 9;
    ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 27) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91)) AND (NOT (RamHome AND NOT FormEnd AND RamPosMm <= 0.1 AND ForceKN <= 0.5)) THEN
        v_faultFound := TRUE;
        v_faultCode := 10;
    ELSIF (v_state = 15) AND ((NOT StopIn) OR StopClear) THEN
        v_faultFound := TRUE;
        v_faultCode := 11;
    ELSIF LubeBusy AND LubeDone THEN
        v_faultFound := TRUE;
        v_faultCode := 12;
    ELSIF LubeBusy AND ((v_state <> 25) AND (v_state <> 26) AND (v_state <> 27)) THEN
        v_faultFound := TRUE;
        v_faultCode := 13;
    ELSIF LubeDone AND ((v_state <> 26) AND (v_state <> 27)) THEN
        v_faultFound := TRUE;
        v_faultCode := 14;
    ELSIF (v_state = 26) AND (NOT LubeBusy) AND (NOT LubeDone) THEN
        v_faultFound := TRUE;
        v_faultCode := 15;
    ELSIF ((v_state = 26) OR (v_state = 27)) AND LubeDone AND ((LubeRecipe <> 18) OR (NOT DoseComplete) OR (NOT DoseAccepted)) THEN
        v_faultFound := TRUE;
        v_faultCode := 16;
    ELSIF ((v_state <> 25) AND (v_state <> 26) AND (v_state <> 27) AND (v_state <> 999)) AND (NOT (LubeReady AND NOT LubeBusy AND NOT LubeDone)) THEN
        v_faultFound := TRUE;
        v_faultCode := 17;
    ELSIF (v_state = 40) AND (RamPosMm >= 2.0) AND (RamPosMm <= 3.5) AND ((ForceKN < 5.0) OR (ForceKN > 9.0)) THEN
        v_faultFound := TRUE;
        v_faultCode := 18;
    ELSIF ((v_state = 40) OR (v_state = 45)) AND FormEnd AND ((RamPosMm < 5.9) OR (RamPosMm > 6.1)) THEN
        v_faultFound := TRUE;
        v_faultCode := 19;
    ELSIF (v_state = 45) AND ((NOT (FormEnd AND RamPosMm >= 5.9 AND RamPosMm <= 6.1)) OR (NOT (ForceKN >= 12.0 AND ForceKN <= 18.0))) THEN
        v_faultFound := TRUE;
        v_faultCode := 20;
    ELSIF (v_state = 60) AND (ForceKN > 0.5) THEN
        v_faultFound := TRUE;
        v_faultCode := 21;
    ELSIF (ForceKN < 0.0) OR (ForceKN > 25.0) OR (RamPosMm < 0.0) OR (RamPosMm > 6.5) THEN
        v_faultFound := TRUE;
        v_faultCode := 22;
    ELSIF InspectAlarm THEN
        v_faultFound := TRUE;
        v_faultCode := 700;
    ELSIF InspectBusy AND InspectDone THEN
        v_faultFound := TRUE;
        v_faultCode := 701;
    ELSIF InspectBusy AND ((v_state <> 200) AND (v_state <> 201) AND (v_state <> 202)) THEN
        v_faultFound := TRUE;
        v_faultCode := 702;
    ELSIF InspectDone AND ((v_state <> 201) AND (v_state <> 202)) THEN
        v_faultFound := TRUE;
        v_faultCode := 703;
    ELSIF (v_state = 201) AND (NOT InspectBusy) AND (NOT InspectDone) THEN
        v_faultFound := TRUE;
        v_faultCode := 704;
    ELSIF ((v_state = 201) OR (v_state = 202)) AND InspectDone AND ((InspectRecipe <> 22) OR (NOT ProfileCoverageComplete)) THEN
        v_faultFound := TRUE;
        v_faultCode := 705;
    ELSIF ((v_state = 201) OR (v_state = 202)) AND ((NOT InspectDatumStable) OR (NOT InspectPartClean)) THEN
        v_faultFound := TRUE;
        v_faultCode := 706;
    ELSIF ((v_state <> 200) AND (v_state <> 201) AND (v_state <> 202) AND (v_state <> 203) AND (v_state <> 999)) AND (NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome)) THEN
        v_faultFound := TRUE;
        v_faultCode := 707;
    ELSIF (NeckMinMm < 0.0) OR (NeckMaxMm > 100.0) OR (NeckMinMm > NeckMaxMm) THEN
        v_faultFound := TRUE;
        v_faultCode := 720;
    ELSIF (BeadMinMm < 0.0) OR (BeadMaxMm > 100.0) OR (BeadMinMm > BeadMaxMm) THEN
        v_faultFound := TRUE;
        v_faultCode := 721;
    ELSIF (WidthMinMm < 0.0) OR (WidthMaxMm > 100.0) OR (WidthMinMm > WidthMaxMm) THEN
        v_faultFound := TRUE;
        v_faultCode := 722;
    ELSIF (OffsetMinMm < 0.0) OR (OffsetMaxMm > 100.0) OR (OffsetMinMm > OffsetMaxMm) THEN
        v_faultFound := TRUE;
        v_faultCode := 723;
    ELSIF GaugeAlarm THEN
        v_faultFound := TRUE;
        v_faultCode := 750;
    ELSIF GaugeBusy AND GaugeDone THEN
        v_faultFound := TRUE;
        v_faultCode := 751;
    ELSIF GaugeBusy AND ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212)) THEN
        v_faultFound := TRUE;
        v_faultCode := 752;
    ELSIF GaugeDone AND ((v_state <> 211) AND (v_state <> 212)) THEN
        v_faultFound := TRUE;
        v_faultCode := 753;
    ELSIF (v_state = 211) AND (NOT GaugeBusy) AND (NOT GaugeDone) THEN
        v_faultFound := TRUE;
        v_faultCode := 754;
    ELSIF ((v_state = 211) OR (v_state = 212)) AND GaugeDone AND ((GaugeRecipe <> 23) OR (NOT GaugeRecordComplete)) THEN
        v_faultFound := TRUE;
        v_faultCode := 755;
    ELSIF ((v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND ((NOT (GaugeMethodQualified AND GaugeAccessQualified)) OR (NOT InspectDatumStable) OR (NOT InspectPartClean)) THEN
        v_faultFound := TRUE;
        v_faultCode := 756;
    ELSIF ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212) AND (v_state <> 213) AND (v_state <> 999)) AND (NOT (GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome)) THEN
        v_faultFound := TRUE;
        v_faultCode := 757;
    ELSIF (GaugeDepthMm < 0.0) OR (GaugeDepthMm > 12.0) OR (GaugePeakForceN < 0.0) OR (GaugePeakForceN > 30.0) THEN
        v_faultFound := TRUE;
        v_faultCode := 758;
    ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND ((NOT (ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND ToolingQualified)) OR (NOT (RamHome AND NOT FormEnd AND RamPosMm <= 0.1 AND ForceKN <= 0.5 AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone)) OR (NOT (InspectMethodQualified AND InspectAccessQualified))) THEN
        v_faultFound := TRUE;
        v_faultCode := 708;
    END_IF;

    IF v_faultFound THEN
        v_error := v_faultCode;
        v_state := 999;
    ELSE
        v_transitionFound := FALSE;
        CASE v_state OF
            0:
                IF AutoMode AND v_startEdge AND WorkpiecePresent AND TubePrepared AND ToolingQualified AND ClampOpen AND RamHome AND NOT FormEnd AND RamPosMm <= 0.1 AND ForceKN <= 0.5 AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectAccessQualified AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome AND GaugeMethodQualified AND GaugeAccessQualified THEN
                    v_transitionFound := TRUE;
                    v_newState := 10;
                    v_Located := FALSE;
                    v_LubeStarted := FALSE;
                    v_Lubed := FALSE;
                    v_NeckWindowSeen := FALSE;
                    v_EndReached := FALSE;
                    v_FormQualified := FALSE;
                    v_Unloaded := FALSE;
                    v_Returned := FALSE;
                    v_RejectLatched := FALSE;
                    v_InspectStarted := FALSE;
                    v_ProfileQualified := FALSE;
                    v_GaugeStarted := FALSE;
                    v_PassageQualified := FALSE;
                END_IF;
            10:
                IF StopIn AND NOT StopClear THEN
                    v_transitionFound := TRUE;
                    v_newState := 15;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionFound := TRUE;
                    v_newState := 999;
                    v_error := 110;
                END_IF;
            15:
                IF TubeAtStop AND ClampClosed THEN
                    v_transitionFound := TRUE;
                    v_newState := 20;
                    v_Located := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionFound := TRUE;
                    v_newState := 999;
                    v_error := 115;
                END_IF;
            20:
                IF StopClear AND NOT StopIn THEN
                    v_transitionFound := TRUE;
                    v_newState := 25;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionFound := TRUE;
                    v_newState := 999;
                    v_error := 120;
                END_IF;
            25:
                IF LubeBusy THEN
                    v_transitionFound := TRUE;
                    v_newState := 26;
                    v_LubeStarted := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionFound := TRUE;
                    v_newState := 999;
                    v_error := 125;
                END_IF;
            26:
                IF LubeDone AND NOT LubeBusy THEN
                    v_transitionFound := TRUE;
                    v_newState := 27;
                    v_Lubed := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionFound := TRUE;
                    v_newState := 999;
                    v_error := 126;
                END_IF;
            27:
                IF LubeReady AND NOT LubeBusy AND NOT LubeDone THEN
                    v_transitionFound := TRUE;
                    v_newState := 40;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionFound := TRUE;
                    v_newState := 999;
                    v_error := 127;
                END_IF;
            40:
                IF FormEnd AND RamPosMm >= 5.9 AND RamPosMm <= 6.1 AND ForceKN >= 12.0 AND ForceKN <= 18.0 AND v_NeckWindowSeen THEN
                    v_transitionFound := TRUE;
                    v_newState := 45;
                    v_EndReached := TRUE;
                ELSIF FormEnd AND RamPosMm >= 5.9 AND RamPosMm <= 6.1 THEN
                    v_transitionFound := TRUE;
                    v_newState := 50;
                    v_EndReached := TRUE;
                    v_RejectLatched := TRUE;
                ELSIF RamPosMm >= 2.0 AND RamPosMm <= 3.5 AND ForceKN >= 5.0 AND ForceKN <= 9.0 AND NOT v_NeckWindowSeen THEN
                    v_transitionFound := TRUE;
                    v_newState := 40;
                    v_NeckWindowSeen := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionFound := TRUE;
                    v_newState := 999;
                    v_error := 140;
                END_IF;
            45:
                IF v_elapsedMs >= 200 THEN
                    v_transitionFound := TRUE;
                    v_newState := 50;
                    v_FormQualified := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionFound := TRUE;
                    v_newState := 999;
                    v_error := 145;
                END_IF;
            50:
                IF ForceKN <= 0.5 THEN
                    v_transitionFound := TRUE;
                    v_newState := 60;
                    v_Unloaded := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionFound := TRUE;
                    v_newState := 999;
                    v_error := 150;
                END_IF;
            60:
                IF RamHome AND NOT FormEnd AND RamPosMm <= 0.1 AND ForceKN <= 0.5 AND v_RejectLatched THEN
                    v_transitionFound := TRUE;
                    v_newState := 70;
                    v_Returned := TRUE;
                ELSIF RamHome AND NOT FormEnd AND RamPosMm <= 0.1 AND ForceKN <= 0.5 AND v_FormQualified AND NOT v_RejectLatched THEN
                    v_transitionFound := TRUE;
                    v_newState := 200;
                    v_Returned := TRUE;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionFound := TRUE;
                    v_newState := 999;
                    v_error := 160;
                END_IF;
            70:
                IF ClampOpen AND v_RejectLatched THEN
                    v_transitionFound := TRUE;
                    v_newState := 91;
                ELSIF ClampOpen AND v_FormQualified AND NOT v_RejectLatched AND v_ProfileQualified AND v_PassageQualified THEN
                    v_transitionFound := TRUE;
                    v_newState := 90;
                ELSIF v_elapsedMs >= 5000 THEN
                    v_transitionFound := TRUE;
                    v_newState := 999;
                    v_error := 170;
                END_IF;
            90:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_transitionFound := TRUE;
                    v_newState := 0;
                END_IF;
            91:
                IF CycleAck AND NOT WorkpiecePresent THEN
                    v_transitionFound := TRUE;
                    v_newState := 0;
                END_IF;
            200:
                IF InspectBusy THEN
                    v_transitionFound := TRUE;
                    v_newState := 201;
                    v_InspectStarted := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transitionFound := TRUE;
                    v_newState := 999;
                    v_error := 300;
                END_IF;
            201:
                IF InspectDone AND NOT InspectBusy AND NeckMinMm >= 17.9 AND NeckMaxMm <= 18.1 AND BeadMinMm >= 21.8 AND BeadMaxMm <= 22.2 AND WidthMinMm >= 2.8 AND WidthMaxMm <= 3.2 AND OffsetMinMm >= 5.8 AND OffsetMaxMm <= 6.2 THEN
                    v_transitionFound := TRUE;
                    v_newState := 202;
                    v_ProfileQualified := TRUE;
                ELSIF InspectDone AND NOT InspectBusy THEN
                    v_transitionFound := TRUE;
                    v_newState := 202;
                    v_RejectLatched := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transitionFound := TRUE;
                    v_newState := 999;
                    v_error := 301;
                END_IF;
            202:
                IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
                    v_transitionFound := TRUE;
                    v_newState := 203;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transitionFound := TRUE;
                    v_newState := 999;
                    v_error := 302;
                END_IF;
            203:
                IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND v_RejectLatched THEN
                    v_transitionFound := TRUE;
                    v_newState := 70;
                ELSIF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND v_ProfileQualified AND NOT v_RejectLatched THEN
                    v_transitionFound := TRUE;
                    v_newState := 210;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transitionFound := TRUE;
                    v_newState := 999;
                    v_error := 303;
                END_IF;
            210:
                IF GaugeBusy THEN
                    v_transitionFound := TRUE;
                    v_newState := 211;
                    v_GaugeStarted := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transitionFound := TRUE;
                    v_newState := 999;
                    v_error := 310;
                END_IF;
            211:
                IF GaugeDone AND NOT GaugeBusy AND PassageClear AND GaugeDepthMm >= 10.0 AND GaugeDepthMm <= 10.2 AND GaugePeakForceN <= 12.0 THEN
                    v_transitionFound := TRUE;
                    v_newState := 212;
                    v_PassageQualified := TRUE;
                ELSIF GaugeDone AND NOT GaugeBusy THEN
                    v_transitionFound := TRUE;
                    v_newState := 212;
                    v_RejectLatched := TRUE;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transitionFound := TRUE;
                    v_newState := 999;
                    v_error := 311;
                END_IF;
            212:
                IF GaugeReady AND NOT GaugeBusy AND NOT GaugeDone THEN
                    v_transitionFound := TRUE;
                    v_newState := 213;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transitionFound := TRUE;
                    v_newState := 999;
                    v_error := 312;
                END_IF;
            213:
                IF GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome THEN
                    v_transitionFound := TRUE;
                    v_newState := 70;
                ELSIF v_elapsedMs >= 4000 THEN
                    v_transitionFound := TRUE;
                    v_newState := 999;
                    v_error := 313;
                END_IF;
        END_CASE;

        IF v_transitionFound THEN
            v_state := v_newState;
        END_IF;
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
StopExtendCmd := ((v_state = 10) OR (v_state = 15)) AND RamHome AND NOT FormEnd AND RamPosMm <= 0.1 AND ForceKN <= 0.5;
StopRetractCmd := ((v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 27) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) OR ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213));
ClampCloseCmd := (((v_state = 15) AND TubeAtStop) OR ((v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 27) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60))) OR ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213));
ClampOpenCmd := (v_state = 70) AND RamHome AND NOT FormEnd AND RamPosMm <= 0.1 AND ForceKN <= 0.5 AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome;
LubeExecute := (v_state = 25) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND ToolingQualified AND StopClear AND NOT StopIn AND RamHome AND NOT FormEnd AND RamPosMm <= 0.1 AND ForceKN <= 0.5;
LubeAck := (v_state = 27);
LubeAbort := (v_state = 999);
LubeRequest := 18;
FormFeedCmd := (v_state = 40) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND ToolingQualified AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone;
FormHoldCmd := (v_state = 45) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND ToolingQualified AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone;
UnloadCmd := (v_state = 50) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND ToolingQualified AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone;
RetractCmd := (v_state = 60) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND ToolingQualified AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND ForceKN <= 0.5;
RamAbort := (v_state = 999);
QualityOK := (v_state = 90);
QualityNOK := (v_state = 91);
Quarantine := v_RejectLatched OR ((v_state = 999) AND (v_NeckWindowSeen OR RamPosMm > 0.1));
InspectExecute := (v_state = 200) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND ToolingQualified AND RamHome AND NOT FormEnd AND RamPosMm <= 0.1 AND ForceKN <= 0.5 AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND InspectMethodQualified AND InspectAccessQualified AND InspectDatumStable AND InspectPartClean AND InspectHeadHome AND GaugeReady AND NOT GaugeBusy AND NOT GaugeDone AND GaugeHome;
InspectAck := (v_state = 202);
InspectAbort := (v_state = 999);
InspectRequest := 22;
GaugeExecute := (v_state = 210) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND ToolingQualified AND RamHome AND NOT FormEnd AND RamPosMm <= 0.1 AND ForceKN <= 0.5 AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND GaugeMethodQualified AND GaugeAccessQualified AND InspectDatumStable AND InspectPartClean AND GaugeHome;
GaugeAck := (v_state = 212);
GaugeAbort := (v_state = 999);
GaugeRequest := 23;

END_FUNCTION_BLOCK