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
      HornHome : BOOL;
      HornContact : BOOL;
      GeneratorReady : BOOL;
      SonicsActive : BOOL;
      GeneratorAlarm : BOOL;
      ForceN : REAL;
      EnergyJ : REAL;
      CollapseMm : REAL;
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
      HornDown : BOOL;
      HornUp : BOOL;
      ForceHold : BOOL;
      SonicsCmd : BOOL;
      EnergyReset : BOOL;
      QualityOK : BOOL;
      QualityNOK : BOOL;
      ForceSetpointN : REAL;
   END_VAR
   VAR
      v_state : DINT := 0;
      v_elapsedMs : DINT := 0;
      v_goodCount : DINT := 0;
      v_rejectCount : DINT := 0;
      v_error : DINT := 0;
      v_qualified : BOOL := FALSE;
      v_rejectLatched : BOOL := FALSE;
      v_startEdge : BOOL;
      v_oldState : DINT;
      v_resetGuard : BOOL;
      fb_startEdge : User_RiseEdge;
   END_VAR

   v_oldState := v_state;
   v_elapsedMs := v_elapsedMs + CycleMs;

   fb_startEdge(clk := StartCmd);
   v_startEdge := fb_startEdge.q;

   IF v_state = 999 THEN
      v_resetGuard := (SafetyOK AND AirOK AND ClampOpen AND NOT ClampClosed AND HornHome AND NOT HornContact AND GeneratorReady AND NOT SonicsActive AND NOT GeneratorAlarm)
                     AND (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38)
                     AND (EnergyJ = EnergyJ AND EnergyJ <= 3.4028234663852886e38 AND EnergyJ >= -3.4028234663852886e38)
                     AND (CollapseMm = CollapseMm AND CollapseMm <= 3.4028234663852886e38 AND CollapseMm >= -3.4028234663852886e38);
      IF ResetCmd AND v_resetGuard THEN
         v_qualified := FALSE;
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
      ELSIF NOT (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38) THEN
         v_state := 999;
         v_error := 900;
      ELSIF NOT (EnergyJ = EnergyJ AND EnergyJ <= 3.4028234663852886e38 AND EnergyJ >= -3.4028234663852886e38) THEN
         v_state := 999;
         v_error := 901;
      ELSIF NOT (CollapseMm = CollapseMm AND CollapseMm <= 3.4028234663852886e38 AND CollapseMm >= -3.4028234663852886e38) THEN
         v_state := 999;
         v_error := 902;
      ELSIF NOT AirOK THEN
         v_state := 999;
         v_error := 5;
      ELSIF ClampClosed AND ClampOpen THEN
         v_state := 999;
         v_error := 6;
      ELSIF HornHome AND HornContact THEN
         v_state := 999;
         v_error := 10;
      ELSIF GeneratorAlarm THEN
         v_state := 999;
         v_error := 11;
      ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60)) AND NOT ClampClosed THEN
         v_state := 999;
         v_error := 12;
      ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND NOT WorkpiecePresent THEN
         v_state := 999;
         v_error := 13;
      ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND NOT HornContact THEN
         v_state := 999;
         v_error := 14;
      ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND (ForceN < 150.0) THEN
         v_state := 999;
         v_error := 15;
      ELSIF (ForceN > 400.0) OR (CollapseMm > 0.8) THEN
         v_state := 999;
         v_error := 16;
      ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91)) AND SonicsActive THEN
         v_state := 999;
         v_error := 17;
      ELSIF ((v_state = 30) OR (v_state = 40)) AND NOT GeneratorReady THEN
         v_state := 999;
         v_error := 18;
      ELSIF (ForceN < 0.0) OR (EnergyJ < 0.0) OR (CollapseMm < 0.0) THEN
         v_state := 999;
         v_error := 19;
      ELSE
         CASE v_state OF
            0:
               IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND HornHome AND GeneratorReady AND NOT SonicsActive THEN
                  v_qualified := FALSE;
                  v_rejectLatched := FALSE;
                  v_state := 10;
               END_IF;
            10:
               IF ClampClosed THEN
                  v_state := 20;
               ELSIF v_elapsedMs >= 3000 THEN
                  v_state := 999;
                  v_error := 110;
               END_IF;
            20:
               IF HornContact THEN
                  v_state := 30;
               ELSIF v_elapsedMs >= 3000 THEN
                  v_state := 999;
                  v_error := 120;
               END_IF;
            30:
               IF (ForceN >= 200.0) AND (EnergyJ = 0.0) THEN
                  v_state := 40;
               ELSIF v_elapsedMs >= 3000 THEN
                  v_state := 999;
                  v_error := 130;
               END_IF;
            40:
               IF (EnergyJ >= 600.0) AND (CollapseMm >= 0.3) AND (CollapseMm <= 0.6) THEN
                  v_qualified := TRUE;
                  v_state := 45;
               ELSIF EnergyJ >= 600.0 THEN
                  v_rejectLatched := TRUE;
                  v_state := 45;
               ELSIF v_elapsedMs >= 1000 THEN
                  v_rejectLatched := TRUE;
                  v_state := 45;
               ELSIF v_elapsedMs >= 3000 THEN
                  v_state := 999;
                  v_error := 140;
               END_IF;
            45:
               IF NOT SonicsActive THEN
                  v_state := 50;
               ELSIF v_elapsedMs >= 3000 THEN
                  v_state := 999;
                  v_error := 145;
               END_IF;
            50:
               IF v_elapsedMs >= 500 THEN
                  v_state := 60;
               ELSIF v_elapsedMs >= 3000 THEN
                  v_state := 999;
                  v_error := 150;
               END_IF;
            60:
               IF HornHome THEN
                  v_state := 70;
               ELSIF v_elapsedMs >= 3000 THEN
                  v_state := 999;
                  v_error := 160;
               END_IF;
            70:
               IF ClampOpen AND v_qualified AND NOT v_rejectLatched THEN
                  v_state := 90;
               ELSIF ClampOpen THEN
                  v_rejectLatched := TRUE;
                  v_state := 91;
               ELSIF v_elapsedMs >= 3000 THEN
                  v_state := 999;
                  v_error := 170;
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
   ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60));
   ClampOpenCmd := (v_state = 70) AND HornHome AND NOT SonicsActive;
   HornDown := (v_state = 20);
   HornUp := (v_state = 60) AND NOT SonicsActive;
   ForceHold := ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50));
   IF ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) THEN
      ForceSetpointN := 250.0;
   ELSE
      ForceSetpointN := 0.0;
   END_IF;
   SonicsCmd := (v_state = 40);
   EnergyReset := (v_state = 30) AND NOT SonicsActive;
   QualityOK := (v_state = 90);
   QualityNOK := (v_state = 91);
END_FUNCTION_BLOCK