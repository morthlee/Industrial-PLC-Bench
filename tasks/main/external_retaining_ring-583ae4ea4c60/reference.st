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
   END_VAR
   VAR
      v_state : DINT := 0;
      v_oldState : DINT;
      v_elapsedMs : DINT := 0;
      v_goodCount : DINT := 0;
      v_rejectCount : DINT := 0;
      v_error : DINT := 0;
      v_startEdge : BOOL;
      v_expanded : BOOL := FALSE;
      v_transferred : BOOL := FALSE;
      v_qualified : BOOL := FALSE;
      fb_edge : User_RiseEdge;
   END_VAR

   v_oldState := v_state;
   v_elapsedMs := v_elapsedMs + CycleMs;

   fb_edge(clk := StartCmd);
   v_startEdge := fb_edge.q;

   IF v_state = 999 THEN
      IF ResetCmd AND (SafetyOK AND DriveReady AND NOT DriveAlarm AND MandrelToolingOK AND ClampOpen AND NOT ClampClosed AND MandrelHome AND NOT MandrelDocked AND FeederHome AND NOT FeederOut AND PusherHome AND GaugeHome AND NOT GaugeSeated AND NOT GaugeDone AND NOT RingOnMandrel) AND (PushMm = PushMm AND PushMm <= 3.4028234663852886e38 AND PushMm >= -3.4028234663852886e38) AND (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38) AND (SeatedGapMm = SeatedGapMm AND SeatedGapMm <= 3.4028234663852886e38 AND SeatedGapMm >= -3.4028234663852886e38) THEN
         v_expanded := FALSE;
         v_transferred := FALSE;
         v_qualified := FALSE;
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
      ELSIF NOT (PushMm = PushMm AND PushMm <= 3.4028234663852886e38 AND PushMm >= -3.4028234663852886e38) THEN
         v_state := 999;
         v_error := 900;
      ELSIF NOT (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38) THEN
         v_state := 999;
         v_error := 901;
      ELSIF NOT (SeatedGapMm = SeatedGapMm AND SeatedGapMm <= 3.4028234663852886e38 AND SeatedGapMm >= -3.4028234663852886e38) THEN
         v_state := 999;
         v_error := 902;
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
      ELSE
         CASE v_state OF
            0:
               IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND MandrelHome AND PusherHome AND FeederHome AND GaugeHome AND NOT GaugeDone AND NOT RingOnMandrel THEN
                  v_state := 10;
                  v_expanded := FALSE;
                  v_transferred := FALSE;
                  v_qualified := FALSE;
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
                  v_state := 40;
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
               IF GaugeHome AND NOT GaugeDone THEN
                  v_state := 85;
               ELSIF v_elapsedMs >= 3000 THEN
                  v_state := 999;
                  v_error := 180;
               END_IF;
            85:
               IF ClampOpen AND v_qualified THEN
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
   ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80));
   ClampOpenCmd := (v_state = 85) AND MandrelHome AND PusherHome AND FeederHome AND GaugeHome;
   DockMandrelCmd := (v_state = 20) AND ClampClosed AND PusherHome AND FeederHome AND GaugeHome;
   WithdrawMandrelCmd := (v_state = 60) AND PusherHome AND FeederHome AND GaugeHome;
   FeedRingCmd := (v_state = 30) AND MandrelDocked AND PusherHome AND GaugeHome;
   RetractFeederCmd := (v_state = 35) AND PusherHome;
   PushRingCmd := (v_state = 40) AND MandrelDocked AND FeederHome AND ClampClosed AND GaugeHome;
   RetractPusherCmd := (v_state = 50) AND MandrelDocked AND FeederHome;
   GaugeInsertCmd := (v_state = 70) AND MandrelHome AND PusherHome AND FeederHome AND ClampClosed;
   GaugeMeasureCmd := (v_state = 75) AND GaugeSeated AND MandrelHome AND PusherHome;
   GaugeRetractCmd := (v_state = 80) AND MandrelHome AND PusherHome;
   AbortCmd := (v_state = 999);
   QualityOK := (v_state = 90);
   QualityNOK := (v_state = 91);
END_FUNCTION_BLOCK