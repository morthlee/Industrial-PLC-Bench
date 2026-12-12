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
    InstrumentsHealthy : BOOL;
    SamplePresent : BOOL;
    ClampClosed : BOOL;
    ClampOpen : BOOL;
    MillDone : BOOL;
    MillHome : BOOL;
    SpindleStopped : BOOL;
    SurfaceFlatVerified : BOOL;
    SampleAtStand : BOOL;
    StandClosed : BOOL;
    StandOpen : BOOL;
    ArgonFlowOK : BOOL;
    ArgonClosed : BOOL;
    AnalysisBusy : BOOL;
    ResultReady : BOOL;
    ReportValid : BOOL;
    InstrumentSafe : BOOL;
    SampleId : DINT;
    ReportId : DINT;
    SampleTempC : REAL;
    MgPct : REAL;
    SiPct : REAL;
    FePct : REAL;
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
    MillRequest : BOOL;
    TransferRequest : BOOL;
    StandCloseCmd : BOOL;
    StandOpenCmd : BOOL;
    ArgonCmd : BOOL;
    AnalysisRequest : BOOL;
    AbortCellCmd : BOOL;
    SampleAccepted : BOOL;
    SampleRejected : BOOL;
    AnalysisSampleId : DINT;
    DispositionSampleId : DINT;
END_VAR
VAR
    v_state : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_elapsedMs : DINT;
    v_error : DINT;
    v_prepared : BOOL;
    v_transferred : BOOL;
    v_purged : BOOL;
    v_busySeen : BOOL;
    v_measured : BOOL;
    v_accepted : BOOL;
    v_heldId : DINT;
    v_startEdge : BOOL;
    v_oldState : DINT;
    fb_edge : User_RiseEdge;
END_VAR

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    IF v_state = 999 THEN
        IF ResetCmd THEN
            IF (SafetyOK AND InstrumentsHealthy AND InstrumentSafe AND NOT AnalysisBusy AND ArgonClosed AND MillHome AND SpindleStopped) AND 
               (SampleTempC = SampleTempC AND SampleTempC <= 3.4028234663852886e38 AND SampleTempC >= -3.4028234663852886e38) AND 
               (MgPct = MgPct AND MgPct <= 3.4028234663852886e38 AND MgPct >= -3.4028234663852886e38) AND 
               (SiPct = SiPct AND SiPct <= 3.4028234663852886e38 AND SiPct >= -3.4028234663852886e38) AND 
               (FePct = FePct AND FePct <= 3.4028234663852886e38 AND FePct >= -3.4028234663852886e38) THEN
                v_prepared := FALSE;
                v_transferred := FALSE;
                v_purged := FALSE;
                v_busySeen := FALSE;
                v_measured := FALSE;
                v_accepted := FALSE;
                v_heldId := 0;
                v_error := 0;
                v_state := 0;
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
        ELSIF (CycleMs <= 0 OR CycleMs > 100) THEN
            v_state := 999;
            v_error := 4;
        ELSIF NOT (SampleTempC = SampleTempC AND SampleTempC <= 3.4028234663852886e38 AND SampleTempC >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT (MgPct = MgPct AND MgPct <= 3.4028234663852886e38 AND MgPct >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT (SiPct = SiPct AND SiPct <= 3.4028234663852886e38 AND SiPct >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT (FePct = FePct AND FePct <= 3.4028234663852886e38 AND FePct >= -3.4028234663852886e38) THEN
            v_state := 999;
            v_error := 903;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85)) AND 
              ((NOT (RecipeQualified AND InstrumentsHealthy AND SamplePresent)) OR (SampleId <> v_heldId) OR (SampleTempC > 40.0)) THEN
            v_state := 999;
            v_error := 5;
        ELSIF ((ClampClosed AND ClampOpen) OR (StandClosed AND StandOpen)) THEN
            v_state := 999;
            v_error := 6;
        ELSIF (v_state = 20) AND NOT (ClampClosed AND NOT ClampOpen) THEN
            v_state := 999;
            v_error := 7;
        ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85)) AND NOT (MillHome AND SpindleStopped) THEN
            v_state := 999;
            v_error := 8;
        ELSIF ((v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80)) AND (NOT SampleAtStand OR NOT (StandClosed AND NOT StandOpen)) THEN
            v_state := 999;
            v_error := 9;
        ELSIF ((v_state = 60) OR (v_state = 70)) AND NOT ArgonFlowOK THEN
            v_state := 999;
            v_error := 10;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND ResultReady THEN
            v_state := 999;
            v_error := 11;
        ELSIF (v_state = 70) AND ResultReady AND (NOT ReportValid OR ReportId <> v_heldId) THEN
            v_state := 999;
            v_error := 12;
        ELSIF ((v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND (NOT InstrumentSafe OR AnalysisBusy OR NOT ArgonClosed) THEN
            v_state := 999;
            v_error := 13;
        ELSIF (SampleTempC < 0.0 OR SampleTempC > 150.0 OR MgPct < 0.0 OR MgPct > 100.0 OR SiPct < 0.0 OR SiPct > 100.0 OR FePct < 0.0 OR FePct > 100.0) THEN
            v_state := 999;
            v_error := 14;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND RecipeQualified AND InstrumentsHealthy AND SamplePresent AND (SampleId > 0) AND (SampleTempC <= 40.0) AND ClampOpen AND NOT ClampClosed AND StandOpen AND NOT StandClosed AND NOT SampleAtStand AND MillHome AND SpindleStopped AND InstrumentSafe AND NOT MillDone AND NOT AnalysisBusy AND NOT ResultReady THEN
                        v_state := 10;
                        v_heldId := SampleId;
                        v_prepared := FALSE;
                        v_transferred := FALSE;
                        v_purged := FALSE;
                        v_busySeen := FALSE;
                        v_measured := FALSE;
                        v_accepted := FALSE;
                    END_IF;
                10:
                    IF ClampClosed AND NOT ClampOpen THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 30000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF MillDone AND SurfaceFlatVerified AND MillHome AND SpindleStopped THEN
                        v_state := 30;
                        v_prepared := TRUE;
                    ELSIF v_elapsedMs >= 30000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF ClampOpen AND NOT ClampClosed AND MillHome AND SpindleStopped THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 30000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                40:
                    IF SampleAtStand AND StandClosed AND NOT StandOpen THEN
                        v_state := 50;
                        v_transferred := TRUE;
                    ELSIF v_elapsedMs >= 30000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                50:
                    IF ArgonFlowOK AND v_elapsedMs >= 1000 THEN
                        v_state := 60;
                        v_purged := TRUE;
                    ELSIF v_elapsedMs >= 30000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                60:
                    IF AnalysisBusy AND NOT ResultReady THEN
                        v_state := 70;
                        v_busySeen := TRUE;
                    ELSIF v_elapsedMs >= 30000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                70:
                    IF ResultReady AND NOT AnalysisBusy AND ReportValid AND (ReportId = v_heldId) AND (MgPct >= 0.25) AND (MgPct <= 0.45) AND (SiPct >= 6.5) AND (SiPct <= 7.5) AND (FePct <= 0.2) THEN
                        v_state := 80;
                        v_measured := TRUE;
                        v_accepted := TRUE;
                    ELSIF ResultReady AND NOT AnalysisBusy AND ReportValid AND (ReportId = v_heldId) AND NOT ((MgPct >= 0.25) AND (MgPct <= 0.45) AND (SiPct >= 6.5) AND (SiPct <= 7.5) AND (FePct <= 0.2)) THEN
                        v_state := 80;
                        v_measured := TRUE;
                        v_accepted := FALSE;
                    ELSIF v_elapsedMs >= 30000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                80:
                    IF InstrumentSafe AND NOT AnalysisBusy AND ArgonClosed THEN
                        v_state := 85;
                    ELSIF v_elapsedMs >= 30000 THEN
                        v_state := 999;
                        v_error := 180;
                    END_IF;
                85:
                    IF StandOpen AND NOT StandClosed AND v_accepted THEN
                        v_state := 90;
                    ELSIF StandOpen AND NOT StandClosed AND NOT v_accepted THEN
                        v_state := 91;
                    ELSIF v_elapsedMs >= 30000 THEN
                        v_state := 999;
                        v_error := 185;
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20)) OR ((v_state = 999) AND NOT SpindleStopped);
    ClampOpenCmd := (v_state = 30);
    MillRequest := (v_state = 20);
    TransferRequest := (v_state = 40);
    StandCloseCmd := ((v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80)) OR ((v_state = 999) AND NOT InstrumentSafe);
    StandOpenCmd := (v_state = 85);
    ArgonCmd := ((v_state = 50) OR (v_state = 60) OR (v_state = 70));
    AnalysisRequest := (v_state = 60);
    AbortCellCmd := (v_state = 999);
    SampleAccepted := (v_state = 90);
    SampleRejected := (v_state = 91);
    IF (v_state = 60) OR (v_state = 70) THEN
        AnalysisSampleId := v_heldId;
    ELSE
        AnalysisSampleId := 0;
    END_IF;
    IF (v_state = 90) OR (v_state = 91) THEN
        DispositionSampleId := v_heldId;
    ELSE
        DispositionSampleId := 0;
    END_IF;

END_FUNCTION_BLOCK