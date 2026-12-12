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
    ClampOpen : BOOL;
    ClampClosed : BOOL;
    MandrelHome : BOOL;
    MandrelDocked : BOOL;
    MandrelToolingOK : BOOL;
    FeederHome : BOOL;
    FeederOut : BOOL;
    PusherHome : BOOL;
    RingOnMandrel : BOOL;
    SingleRing : BOOL;
    RingSeated : BOOL;
    GaugeHome : BOOL;
    GaugeSeated : BOOL;
    GaugeDone : BOOL;
    DriveReady : BOOL;
    DriveAlarm : BOOL;
    PushMm : REAL;
    ForceN : REAL;
    SeatedGapMm : REAL;
    ProofMethodQualified : BOOL;
    ReactionQualified : BOOL;
    RetainedPartPresent : BOOL;
    ProofReady : BOOL;
    ProofBusy : BOOL;
    ProofDone : BOOL;
    ProofAlarm : BOOL;
    ProofHome : BOOL;
    ProofRecordComplete : BOOL;
    ProofTrialComplete : BOOL;
    ProofAlignmentValid : BOOL;
    ProofRecipe : DINT;
    ProofHoldMs : DINT;
    ProofForceN : REAL;
    ProofMinHoldN : REAL;
    ProofPeakN : REAL;
    ProofMaxTravelMm : REAL;
    PostGaugeQualified : BOOL;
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
    DockMandrelCmd : BOOL;
    WithdrawMandrelCmd : BOOL;
    FeedRingCmd : BOOL;
    RetractFeederCmd : BOOL;
    PushRingCmd : BOOL;
    RetractPusherCmd : BOOL;
    GaugeInsertCmd : BOOL;
    GaugeMeasureCmd : BOOL;
    GaugeRetractCmd : BOOL;
    AbortCmd : BOOL;
    QualityOK : BOOL;
    QualityNOK : BOOL;
    ProofExecute : BOOL;
    ProofHoldCmd : BOOL;
    ProofAck : BOOL;
    ProofUnloadCmd : BOOL;
    ProofRetractCmd : BOOL;
    ProofAbort : BOOL;
    Quarantine : BOOL;
    ProofRequest : DINT;
END_VAR
VAR
    v_state : DINT;
    v_error : DINT;
    v_elapsedMs : DINT;
    v_goodCount : DINT;
    v_rejectCount : DINT;
    v_startEdge : BOOL;
    v_oldState : DINT;
    v_resetGuard : BOOL;
    v_realMax : REAL;
    v_realMin : REAL;
    v_realValid : BOOL;
    v_pushMmValid : BOOL;
    v_forceNValid : BOOL;
    v_seatedGapMmValid : BOOL;
    v_proofForceNValid : BOOL;
    v_proofMinHoldNValid : BOOL;
    v_proofPeakNValid : BOOL;
    v_proofMaxTravelMmValid : BOOL;
    v_expanded : BOOL;
    v_transferred : BOOL;
    v_qualified : BOOL;
    v_proofStarted : BOOL;
    v_proofQualified : BOOL;
    v_proofUnloaded : BOOL;
    v_proofReturned : BOOL;
    v_rejectLatched : BOOL;
    v_postGapQualified : BOOL;
    fb_edge : User_RisingEdge;
END_VAR

    v_realMax := 3.4028234663852886e38;
    v_realMin := -3.4028234663852886e38;

    fb_edge(clk := StartCmd);
    v_startEdge := fb_edge.q;

    v_oldState := v_state;
    v_elapsedMs := v_elapsedMs + CycleMs;

    v_pushMmValid := NOT (PushMm <> PushMm) AND (PushMm <= v_realMax) AND (PushMm >= v_realMin);
    v_forceNValid := NOT (ForceN <> ForceN) AND (ForceN <= v_realMax) AND (ForceN >= v_realMin);
    v_seatedGapMmValid := NOT (SeatedGapMm <> SeatedGapMm) AND (SeatedGapMm <= v_realMax) AND (SeatedGapMm >= v_realMin);
    v_proofForceNValid := NOT (ProofForceN <> ProofForceN) AND (ProofForceN <= v_realMax) AND (ProofForceN >= v_realMin);
    v_proofMinHoldNValid := NOT (ProofMinHoldN <> ProofMinHoldN) AND (ProofMinHoldN <= v_realMax) AND (ProofMinHoldN >= v_realMin);
    v_proofPeakNValid := NOT (ProofPeakN <> ProofPeakN) AND (ProofPeakN <= v_realMax) AND (ProofPeakN >= v_realMin);
    v_proofMaxTravelMmValid := NOT (ProofMaxTravelMm <> ProofMaxTravelMm) AND (ProofMaxTravelMm <= v_realMax) AND (ProofMaxTravelMm >= v_realMin);

    v_resetGuard := (SafetyOK AND DriveReady AND NOT DriveAlarm AND MandrelToolingOK AND ClampOpen AND NOT ClampClosed AND MandrelHome AND NOT MandrelDocked AND FeederHome AND NOT FeederOut AND PusherHome AND GaugeHome AND NOT GaugeSeated AND NOT GaugeDone AND NOT RingOnMandrel AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND NOT ProofAlarm) AND v_pushMmValid AND v_forceNValid AND v_seatedGapMmValid AND v_proofForceNValid AND v_proofMinHoldNValid AND v_proofPeakNValid AND v_proofMaxTravelMmValid;

    IF v_state = 999 THEN
        IF ResetCmd AND v_resetGuard THEN
            v_expanded := FALSE;
            v_transferred := FALSE;
            v_qualified := FALSE;
            v_proofStarted := FALSE;
            v_proofQualified := FALSE;
            v_proofUnloaded := FALSE;
            v_proofReturned := FALSE;
            v_rejectLatched := FALSE;
            v_postGapQualified := FALSE;
            v_state := 0;
            v_error := 0;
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
        ELSIF NOT v_pushMmValid THEN
            v_state := 999;
            v_error := 900;
        ELSIF NOT v_forceNValid THEN
            v_state := 999;
            v_error := 901;
        ELSIF NOT v_seatedGapMmValid THEN
            v_state := 999;
            v_error := 902;
        ELSIF NOT v_proofForceNValid THEN
            v_state := 999;
            v_error := 903;
        ELSIF NOT v_proofMinHoldNValid THEN
            v_state := 999;
            v_error := 904;
        ELSIF NOT v_proofPeakNValid THEN
            v_state := 999;
            v_error := 905;
        ELSIF NOT v_proofMaxTravelMmValid THEN
            v_state := 999;
            v_error := 906;
        ELSIF (NOT DriveReady) OR DriveAlarm OR (NOT MandrelToolingOK) THEN
            v_state := 999;
            v_error := 5;
        ELSIF (ClampOpen AND ClampClosed) OR (MandrelHome AND MandrelDocked) OR (FeederHome AND FeederOut) OR (GaugeHome AND GaugeSeated) THEN
            v_state := 999;
            v_error := 10;
        ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND (NOT ClampClosed) THEN
            v_state := 999;
            v_error := 11;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND (NOT WorkpiecePresent) THEN
            v_state := 999;
            v_error := 12;
        ELSIF ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50)) AND (NOT MandrelDocked) THEN
            v_state := 999;
            v_error := 13;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND (NOT PusherHome) THEN
            v_state := 999;
            v_error := 14;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND (NOT FeederHome) THEN
            v_state := 999;
            v_error := 15;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND (NOT GaugeHome) THEN
            v_state := 999;
            v_error := 16;
        ELSIF ((v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND (NOT MandrelHome) THEN
            v_state := 999;
            v_error := 17;
        ELSIF (v_state = 35) AND ((NOT RingOnMandrel) OR (NOT SingleRing)) THEN
            v_state := 999;
            v_error := 18;
        ELSIF (v_state = 40) AND (PushMm < 12.0) AND (NOT RingOnMandrel) THEN
            v_state := 999;
            v_error := 19;
        ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND GaugeDone THEN
            v_state := 999;
            v_error := 20;
        ELSIF (v_state = 75) AND (NOT GaugeSeated) THEN
            v_state := 999;
            v_error := 21;
        ELSIF (PushMm < 0.0) OR (PushMm > 12.3) OR (ForceN < 0.0) OR (ForceN > 500.0) OR (SeatedGapMm < 0.0) THEN
            v_state := 999;
            v_error := 22;
        ELSIF (v_state = 40) AND (PushMm >= 3.0) AND (PushMm <= 6.0) AND ((ForceN < 80.0) OR (ForceN > 250.0)) THEN
            v_state := 999;
            v_error := 23;
        ELSIF ((v_state = 210) OR (v_state = 211) OR (v_state = 212)) AND (NOT PostGaugeQualified) THEN
            v_state := 999;
            v_error := 760;
        ELSIF (v_state = 210) AND GaugeDone THEN
            v_state := 999;
            v_error := 761;
        ELSIF (v_state = 211) AND (NOT GaugeSeated) THEN
            v_state := 999;
            v_error := 762;
        ELSIF ((v_state = 210) OR (v_state = 211) OR (v_state = 212)) AND (NOT (ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0))) THEN
            v_state := 999;
            v_error := 763;
        ELSIF ProofAlarm THEN
            v_state := 999;
            v_error := 700;
        ELSIF ProofBusy AND ProofDone THEN
            v_state := 999;
            v_error := 701;
        ELSIF ProofBusy AND ((v_state <> 200) AND (v_state <> 201) AND (v_state <> 202)) THEN
            v_state := 999;
            v_error := 702;
        ELSIF ProofDone AND ((v_state <> 201) AND (v_state <> 202)) THEN
            v_state := 999;
            v_error := 703;
        ELSIF (v_state = 201) AND (NOT ProofBusy) AND (NOT ProofDone) THEN
            v_state := 999;
            v_error := 704;
        ELSIF ((v_state = 201) OR (v_state = 202)) AND ProofDone AND ((ProofRecipe <> 29) OR (NOT ProofRecordComplete)) THEN
            v_state := 999;
            v_error := 705;
        ELSIF ((v_state <> 200) AND (v_state <> 201) AND (v_state <> 202) AND (v_state <> 203) AND (v_state <> 204) AND (v_state <> 999)) AND (NOT (ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0))) THEN
            v_state := 999;
            v_error := 706;
        ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212)) AND ((NOT (ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND RetainedPartPresent)) OR (NOT (MandrelHome AND NOT MandrelDocked AND PusherHome AND FeederHome AND NOT FeederOut))) THEN
            v_state := 999;
            v_error := 707;
        ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204)) AND ((NOT (ProofMethodQualified AND ReactionQualified AND ProofAlignmentValid)) OR (NOT GaugeHome) OR GaugeDone OR (NOT RingSeated)) THEN
            v_state := 999;
            v_error := 708;
        ELSIF (ProofForceN < 0.0) OR (ProofForceN > 200.0) OR (ProofMinHoldN < 0.0) OR (ProofPeakN < 0.0) OR (ProofPeakN > 200.0) OR (ProofMinHoldN > ProofPeakN) OR (ProofMaxTravelMm < 0.0) OR (ProofMaxTravelMm > 0.3) OR (ProofHoldMs < 0) OR (ProofHoldMs > 10000) THEN
            v_state := 999;
            v_error := 709;
        ELSE
            CASE v_state OF
                0:
                    IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND MandrelHome AND PusherHome AND FeederHome AND GaugeHome AND NOT GaugeDone AND NOT RingOnMandrel AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND ProofMethodQualified AND ReactionQualified AND ProofAlignmentValid AND RetainedPartPresent AND PostGaugeQualified THEN
                        v_state := 10;
                        v_expanded := FALSE;
                        v_transferred := FALSE;
                        v_qualified := FALSE;
                        v_proofStarted := FALSE;
                        v_proofQualified := FALSE;
                        v_proofUnloaded := FALSE;
                        v_proofReturned := FALSE;
                        v_rejectLatched := FALSE;
                        v_postGapQualified := FALSE;
                    END_IF;
                10:
                    IF ClampClosed THEN
                        v_state := 20;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 110;
                    END_IF;
                20:
                    IF MandrelDocked THEN
                        v_state := 30;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 120;
                    END_IF;
                30:
                    IF FeederOut AND RingOnMandrel AND SingleRing THEN
                        v_state := 35;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 130;
                    END_IF;
                35:
                    IF FeederHome THEN
                        v_state := 40;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 135;
                    END_IF;
                40:
                    IF (PushMm >= 12.0) AND v_expanded THEN
                        v_state := 50;
                        v_transferred := TRUE;
                    ELSIF PushMm >= 12.0 THEN
                        v_state := 50;
                    ELSIF (PushMm >= 3.0) AND (PushMm <= 6.0) AND (NOT v_expanded) THEN
                        v_expanded := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 140;
                    END_IF;
                50:
                    IF PusherHome THEN
                        v_state := 60;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 150;
                    END_IF;
                60:
                    IF MandrelHome THEN
                        v_state := 70;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 160;
                    END_IF;
                70:
                    IF GaugeSeated AND NOT GaugeDone THEN
                        v_state := 75;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 170;
                    END_IF;
                75:
                    IF GaugeDone AND RingSeated AND (SeatedGapMm <= 0.15) AND v_transferred AND v_expanded THEN
                        v_state := 80;
                        v_qualified := TRUE;
                    ELSIF GaugeDone THEN
                        v_state := 80;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 175;
                    END_IF;
                80:
                    IF GaugeHome AND NOT GaugeDone AND NOT v_qualified THEN
                        v_state := 85;
                    ELSIF GaugeHome AND NOT GaugeDone AND v_qualified THEN
                        v_state := 200;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 180;
                    END_IF;
                85:
                    IF ClampOpen AND v_qualified AND v_proofQualified AND v_proofReturned AND NOT v_rejectLatched AND v_postGapQualified THEN
                        v_state := 90;
                    ELSIF ClampOpen THEN
                        v_state := 91;
                    ELSIF v_elapsedMs >= 3000 THEN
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
                200:
                    IF ProofBusy THEN
                        v_state := 201;
                        v_proofStarted := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 300;
                    END_IF;
                201:
                    IF ProofDone AND NOT ProofBusy AND ProofTrialComplete AND (ProofMinHoldN >= 100.0) AND (ProofPeakN <= 130.0) AND (ProofHoldMs >= 300) AND (ProofMaxTravelMm <= 0.1) THEN
                        v_state := 202;
                        v_proofQualified := TRUE;
                    ELSIF ProofDone AND NOT ProofBusy THEN
                        v_state := 202;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 301;
                    END_IF;
                202:
                    IF ProofReady AND NOT ProofBusy AND NOT ProofDone THEN
                        v_state := 203;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 302;
                    END_IF;
                203:
                    IF ProofForceN <= 5.0 THEN
                        v_state := 204;
                        v_proofUnloaded := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 303;
                    END_IF;
                204:
                    IF ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND v_rejectLatched THEN
                        v_state := 85;
                        v_proofReturned := TRUE;
                    ELSIF ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0) AND v_proofQualified AND NOT v_rejectLatched THEN
                        v_state := 210;
                        v_proofReturned := TRUE;
                    ELSIF v_elapsedMs >= 4000 THEN
                        v_state := 999;
                        v_error := 304;
                    END_IF;
                210:
                    IF GaugeSeated AND NOT GaugeDone THEN
                        v_state := 211;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 310;
                    END_IF;
                211:
                    IF GaugeDone AND RingSeated AND (SeatedGapMm <= 0.15) THEN
                        v_state := 212;
                        v_postGapQualified := TRUE;
                    ELSIF GaugeDone THEN
                        v_state := 212;
                        v_rejectLatched := TRUE;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 311;
                    END_IF;
                212:
                    IF GaugeHome AND NOT GaugeDone THEN
                        v_state := 85;
                    ELSIF v_elapsedMs >= 3000 THEN
                        v_state := 999;
                        v_error := 312;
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
    ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212));
    ClampOpenCmd := (v_state = 85) AND MandrelHome AND PusherHome AND FeederHome AND GaugeHome AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0);
    DockMandrelCmd := (v_state = 20) AND ClampClosed AND PusherHome AND FeederHome AND GaugeHome;
    WithdrawMandrelCmd := (v_state = 60) AND PusherHome AND FeederHome AND GaugeHome;
    FeedRingCmd := (v_state = 30) AND MandrelDocked AND PusherHome AND GaugeHome;
    RetractFeederCmd := (v_state = 35) AND PusherHome;
    PushRingCmd := (v_state = 40) AND MandrelDocked AND FeederHome AND ClampClosed AND GaugeHome;
    RetractPusherCmd := (v_state = 50) AND MandrelDocked AND FeederHome;
    GaugeInsertCmd := ((v_state = 70) AND MandrelHome AND PusherHome AND FeederHome AND ClampClosed) OR ((v_state = 210) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND RetainedPartPresent AND MandrelHome AND NOT MandrelDocked AND PusherHome AND FeederHome AND NOT FeederOut AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0));
    GaugeMeasureCmd := ((v_state = 75) AND GaugeSeated AND MandrelHome AND PusherHome) OR ((v_state = 211) AND GaugeSeated AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND RetainedPartPresent AND MandrelHome AND NOT MandrelDocked AND PusherHome AND FeederHome AND NOT FeederOut AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0));
    GaugeRetractCmd := ((v_state = 80) AND MandrelHome AND PusherHome) OR ((v_state = 212) AND MandrelHome AND NOT MandrelDocked AND PusherHome AND FeederHome AND NOT FeederOut AND ProofReady AND NOT ProofBusy AND NOT ProofDone AND ProofHome AND (ProofForceN <= 5.0));
    AbortCmd := (v_state = 999);
    QualityOK := (v_state = 90);
    QualityNOK := (v_state = 91);
    ProofExecute := (v_state = 200) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND RetainedPartPresent AND MandrelHome AND NOT MandrelDocked AND PusherHome AND FeederHome AND NOT FeederOut AND GaugeHome AND NOT GaugeSeated AND NOT GaugeDone AND ProofMethodQualified AND ReactionQualified AND ProofAlignmentValid AND ProofHome AND (ProofForceN <= 5.0);
    ProofHoldCmd := ((v_state = 201) OR (v_state = 202)) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND RetainedPartPresent AND MandrelHome AND NOT MandrelDocked AND PusherHome AND FeederHome AND NOT FeederOut AND GaugeHome AND NOT GaugeSeated AND NOT GaugeDone AND ProofMethodQualified AND ReactionQualified AND ProofAlignmentValid;
    ProofAck := (v_state = 202);
    ProofUnloadCmd := (v_state = 203) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND RetainedPartPresent AND MandrelHome AND NOT MandrelDocked AND PusherHome AND FeederHome AND NOT FeederOut AND GaugeHome AND NOT GaugeSeated AND NOT GaugeDone;
    ProofRetractCmd := (v_state = 204) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND RetainedPartPresent AND MandrelHome AND NOT MandrelDocked AND PusherHome AND FeederHome AND NOT FeederOut AND GaugeHome AND NOT GaugeSeated AND NOT GaugeDone AND (ProofForceN <= 5.0);
    ProofAbort := (v_state = 999);
    Quarantine := v_rejectLatched OR ((v_state = 999) AND v_proofStarted);
    ProofRequest := 29;
END_FUNCTION_BLOCK