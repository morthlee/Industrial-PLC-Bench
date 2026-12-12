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
      AirQualityOK : BOOL;
      ClampClosed : BOOL;
      ClampOpen : BOOL;
      NozzleLocked : BOOL;
      CatcherLocked : BOOL;
      ConnectionsClear : BOOL;
      ContainmentClosed : BOOL;
      ProjectileLoaded : BOOL;
      OneProjectileOnly : BOOL;
      ProjectileMatched : BOOL;
      HoseQualified : BOOL;
      CatcherEmpty : BOOL;
      ProjectileCaught : BOOL;
      ResetReady : BOOL;
      ResetBusy : BOOL;
      ResetDone : BOOL;
      CounterValid : BOOL;
      LaunchValveClosed : BOOL;
      CapsReady : BOOL;
      CapsBusy : BOOL;
      CapsDone : BOOL;
      CapsAlarm : BOOL;
      LeftCapPresent : BOOL;
      RightCapPresent : BOOL;
      CapHeadClear : BOOL;
      ExitCount : DINT;
      ResetRecipe : DINT;
      CapsRecipe : DINT;
      SupplyPressureMPa : REAL;
      HosePressureMPa : REAL;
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
      CounterReset : BOOL;
      CounterAck : BOOL;
      ConnectCmd : BOOL;
      DisconnectCmd : BOOL;
      LaunchCmd : BOOL;
      VentCmd : BOOL;
      CapsExecute : BOOL;
      CapsAck : BOOL;
      AbortCmd : BOOL;
      Quarantine : BOOL;
      CleaningComplete : BOOL;
      ResetRequest : DINT;
      CapsRequest : DINT;
   END_VAR
   VAR
      fb_edge : User_RiseEdge;
      v_state : DINT;
      v_elapsedMs : DINT;
      v_goodCount : DINT;
      v_rejectCount : DINT;
      v_error : DINT;
      v_startEdge : BOOL;
      v_oldState : DINT;
      v_counterZeroed : BOOL;
      v_shotStarted : BOOL;
      v_pressureSeen : BOOL;
      v_departed : BOOL;
      v_captured : BOOL;
      v_depressurized : BOOL;
      v_capped : BOOL;
      v_resetGuard : BOOL;
   END_VAR

   fb_edge(clk := StartCmd);
   v_startEdge := fb_edge.q;

   v_oldState := v_state;
   v_elapsedMs := v_elapsedMs + CycleMs;

   v_resetGuard := (SafetyOK AND AirQualityOK AND CounterValid AND NOT CapsAlarm AND SupplyPressureMPa >= 0.55 AND SupplyPressureMPa <= 0.75 AND ClampOpen AND NOT ClampClosed AND NOT WorkpiecePresent AND ConnectionsClear AND NOT NozzleLocked AND NOT CatcherLocked AND LaunchValveClosed AND HosePressureMPa <= 0.02 AND ResetReady AND NOT ResetBusy AND NOT ResetDone AND CapsReady AND NOT CapsBusy AND NOT CapsDone AND CapHeadClear) AND (SupplyPressureMPa = SupplyPressureMPa AND SupplyPressureMPa <= 3.4028234663852886e38 AND SupplyPressureMPa >= -3.4028234663852886e38) AND (HosePressureMPa = HosePressureMPa AND HosePressureMPa <= 3.4028234663852886e38 AND HosePressureMPa >= -3.4028234663852886e38);

   IF v_state = 999 THEN
      IF ResetCmd AND v_resetGuard THEN
         v_counterZeroed := FALSE;
         v_shotStarted := FALSE;
         v_pressureSeen := FALSE;
         v_departed := FALSE;
         v_captured := FALSE;
         v_depressurized := FALSE;
         v_capped := FALSE;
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
      ELSIF NOT (SupplyPressureMPa = SupplyPressureMPa AND SupplyPressureMPa <= 3.4028234663852886e38 AND SupplyPressureMPa >= -3.4028234663852886e38) THEN
         v_state := 999;
         v_error := 900;
      ELSIF NOT (HosePressureMPa = HosePressureMPa AND HosePressureMPa <= 3.4028234663852886e38 AND HosePressureMPa >= -3.4028234663852886e38) THEN
         v_state := 999;
         v_error := 901;
      ELSIF (NOT AirQualityOK) OR (NOT CounterValid) OR CapsAlarm OR (SupplyPressureMPa < 0.55) OR (SupplyPressureMPa > 0.75) THEN
         v_state := 999;
         v_error := 5;
      ELSIF ClampClosed AND ClampOpen THEN
         v_state := 999;
         v_error := 6;
      ELSIF ConnectionsClear AND (NozzleLocked OR CatcherLocked) THEN
         v_state := 999;
         v_error := 7;
      ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 16) OR (v_state = 17) OR (v_state = 20) OR (v_state = 30) OR (v_state = 31) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62)) AND (NOT WorkpiecePresent) THEN
         v_state := 999;
         v_error := 8;
      ELSIF ((v_state = 15) OR (v_state = 16) OR (v_state = 17) OR (v_state = 20) OR (v_state = 30) OR (v_state = 31) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62)) AND (NOT ClampClosed) THEN
         v_state := 999;
         v_error := 9;
      ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 16) OR (v_state = 17) OR (v_state = 20) OR (v_state = 30) OR (v_state = 31) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62)) AND (NOT (ProjectileMatched AND HoseQualified AND OneProjectileOnly)) THEN
         v_state := 999;
         v_error := 10;
      ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 31) OR (v_state = 40) OR (v_state = 50)) AND (NOT ContainmentClosed) THEN
         v_state := 999;
         v_error := 11;
      ELSIF ((v_state = 30) OR (v_state = 31) OR (v_state = 40)) AND (NOT (NozzleLocked AND CatcherLocked AND NOT ConnectionsClear)) THEN
         v_state := 999;
         v_error := 12;
      ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 16) OR (v_state = 17) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 80) OR (v_state = 90)) AND (NOT (ConnectionsClear AND NOT NozzleLocked AND NOT CatcherLocked)) THEN
         v_state := 999;
         v_error := 13;
      ELSIF ((v_state <> 30) AND (v_state <> 31) AND (v_state <> 40) AND (v_state <> 999)) AND (NOT (LaunchValveClosed AND HosePressureMPa <= 0.02)) THEN
         v_state := 999;
         v_error := 14;
      ELSIF (HosePressureMPa < 0.0) OR (HosePressureMPa > 0.75) OR (ExitCount < 0) OR (ExitCount > 1) THEN
         v_state := 999;
         v_error := 15;
      ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 16) OR (v_state = 17) OR (v_state = 20)) AND (NOT ProjectileLoaded) THEN
         v_state := 999;
         v_error := 16;
      ELSIF ((v_state = 17) OR (v_state = 20) OR (v_state = 30)) AND ((ExitCount <> 0) OR ProjectileCaught OR (NOT CatcherEmpty)) THEN
         v_state := 999;
         v_error := 17;
      ELSIF (v_state = 30) AND (NOT ProjectileLoaded) AND (NOT v_pressureSeen) THEN
         v_state := 999;
         v_error := 18;
      ELSIF ((v_state = 31) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 80)) AND ProjectileLoaded THEN
         v_state := 999;
         v_error := 19;
      ELSIF ((v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 80)) AND ((ExitCount <> 1) OR (NOT ProjectileCaught) OR CatcherEmpty) THEN
         v_state := 999;
         v_error := 20;
      ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 16) OR (v_state = 17) OR (v_state = 20) OR (v_state = 30) OR (v_state = 31) OR (v_state = 40) OR (v_state = 50)) AND (LeftCapPresent OR RightCapPresent) THEN
         v_state := 999;
         v_error := 21;
      ELSIF ResetBusy AND ResetDone THEN
         v_state := 999;
         v_error := 22;
      ELSIF ResetBusy AND ((v_state <> 15) AND (v_state <> 16) AND (v_state <> 17)) THEN
         v_state := 999;
         v_error := 23;
      ELSIF ResetDone AND ((v_state <> 16) AND (v_state <> 17)) THEN
         v_state := 999;
         v_error := 24;
      ELSIF (v_state = 16) AND (NOT ResetBusy) AND (NOT ResetDone) THEN
         v_state := 999;
         v_error := 25;
      ELSIF ((v_state = 16) OR (v_state = 17)) AND ResetDone AND (ResetRecipe <> 9) THEN
         v_state := 999;
         v_error := 26;
      ELSIF ((v_state <> 15) AND (v_state <> 16) AND (v_state <> 17) AND (v_state <> 999)) AND (NOT (ResetReady AND NOT ResetBusy AND NOT ResetDone)) THEN
         v_state := 999;
         v_error := 27;
      ELSIF CapsBusy AND CapsDone THEN
         v_state := 999;
         v_error := 28;
      ELSIF CapsBusy AND ((v_state <> 60) AND (v_state <> 61) AND (v_state <> 62)) THEN
         v_state := 999;
         v_error := 29;
      ELSIF CapsDone AND ((v_state <> 61) AND (v_state <> 62)) THEN
         v_state := 999;
         v_error := 30;
      ELSIF (v_state = 61) AND (NOT CapsBusy) AND (NOT CapsDone) THEN
         v_state := 999;
         v_error := 31;
      ELSIF ((v_state = 61) OR (v_state = 62)) AND CapsDone AND (CapsRecipe <> 9) THEN
         v_state := 999;
         v_error := 32;
      ELSIF ((v_state <> 60) AND (v_state <> 61) AND (v_state <> 62) AND (v_state <> 999)) AND (NOT (CapsReady AND NOT CapsBusy AND NOT CapsDone AND CapHeadClear)) THEN
         v_state := 999;
         v_error := 33;
      ELSIF ((v_state = 62) OR (v_state = 80) OR (v_state = 90)) AND ((NOT LeftCapPresent) OR (NOT RightCapPresent)) THEN
         v_state := 999;
         v_error := 34;
      ELSE
         CASE v_state OF
            0:
               IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ProjectileLoaded AND CatcherEmpty AND (NOT ProjectileCaught) AND (NOT LeftCapPresent) AND (NOT RightCapPresent) AND ProjectileMatched AND HoseQualified AND OneProjectileOnly AND ConnectionsClear AND (NOT NozzleLocked) AND (NOT CatcherLocked) AND LaunchValveClosed AND (HosePressureMPa <= 0.02) AND ResetReady AND (NOT ResetBusy) AND (NOT ResetDone) AND CapsReady AND (NOT CapsBusy) AND (NOT CapsDone) AND CapHeadClear THEN
                  v_state := 10;
                  v_counterZeroed := FALSE;
                  v_shotStarted := FALSE;
                  v_pressureSeen := FALSE;
                  v_departed := FALSE;
                  v_captured := FALSE;
                  v_depressurized := FALSE;
                  v_capped := FALSE;
               END_IF;
            10:
               IF ClampClosed THEN
                  v_state := 15;
               ELSIF v_elapsedMs >= 4000 THEN
                  v_state := 999;
                  v_error := 110;
               END_IF;
            15:
               IF ResetBusy THEN
                  v_state := 16;
               ELSIF v_elapsedMs >= 4000 THEN
                  v_state := 999;
                  v_error := 115;
               END_IF;
            16:
               IF ResetDone AND (NOT ResetBusy) AND (ExitCount = 0) AND CatcherEmpty AND (NOT ProjectileCaught) THEN
                  v_state := 17;
                  v_counterZeroed := TRUE;
               ELSIF ResetDone AND (NOT ResetBusy) THEN
                  v_state := 999;
                  v_error := 216;
               ELSIF v_elapsedMs >= 4000 THEN
                  v_state := 999;
                  v_error := 116;
               END_IF;
            17:
               IF ResetReady AND (NOT ResetBusy) AND (NOT ResetDone) THEN
                  v_state := 20;
               ELSIF v_elapsedMs >= 4000 THEN
                  v_state := 999;
                  v_error := 117;
               END_IF;
            20:
               IF NozzleLocked AND CatcherLocked AND (NOT ConnectionsClear) THEN
                  v_state := 30;
                  v_shotStarted := TRUE;
               ELSIF v_elapsedMs >= 4000 THEN
                  v_state := 999;
                  v_error := 120;
               END_IF;
            30:
               IF (NOT ProjectileLoaded) AND v_pressureSeen THEN
                  v_state := 31;
                  v_departed := TRUE;
               ELSIF (HosePressureMPa >= 0.3) AND (NOT v_pressureSeen) THEN
                  v_pressureSeen := TRUE;
               ELSIF v_elapsedMs >= 4000 THEN
                  v_state := 999;
                  v_error := 130;
               END_IF;
            31:
               IF (ExitCount = 1) AND ProjectileCaught AND (NOT CatcherEmpty) THEN
                  v_state := 40;
                  v_captured := TRUE;
               ELSIF v_elapsedMs >= 4000 THEN
                  v_state := 999;
                  v_error := 131;
               END_IF;
            40:
               IF LaunchValveClosed AND (HosePressureMPa <= 0.02) THEN
                  v_state := 50;
                  v_depressurized := TRUE;
               ELSIF v_elapsedMs >= 4000 THEN
                  v_state := 999;
                  v_error := 140;
               END_IF;
            50:
               IF ConnectionsClear AND (NOT NozzleLocked) AND (NOT CatcherLocked) THEN
                  v_state := 60;
               ELSIF v_elapsedMs >= 4000 THEN
                  v_state := 999;
                  v_error := 150;
               END_IF;
            60:
               IF CapsBusy THEN
                  v_state := 61;
               ELSIF v_elapsedMs >= 4000 THEN
                  v_state := 999;
                  v_error := 160;
               END_IF;
            61:
               IF CapsDone AND (NOT CapsBusy) AND LeftCapPresent AND RightCapPresent THEN
                  v_state := 62;
                  v_capped := TRUE;
               ELSIF CapsDone AND (NOT CapsBusy) THEN
                  v_state := 999;
                  v_error := 261;
               ELSIF v_elapsedMs >= 4000 THEN
                  v_state := 999;
                  v_error := 161;
               END_IF;
            62:
               IF CapsReady AND (NOT CapsBusy) AND (NOT CapsDone) AND CapHeadClear THEN
                  v_state := 80;
               ELSIF v_elapsedMs >= 4000 THEN
                  v_state := 999;
                  v_error := 162;
               END_IF;
            80:
               IF ClampOpen THEN
                  v_state := 90;
               ELSIF v_elapsedMs >= 4000 THEN
                  v_state := 999;
                  v_error := 180;
               END_IF;
            90:
               IF CycleAck AND (NOT WorkpiecePresent) THEN
                  v_state := 0;
               END_IF;
         END_CASE;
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
   ClampCloseCmd := ((v_state = 10) OR (v_state = 15) OR (v_state = 16) OR (v_state = 17) OR (v_state = 20) OR (v_state = 30) OR (v_state = 31) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62));
   ClampOpenCmd := (v_state = 80) AND ConnectionsClear AND (NOT NozzleLocked) AND (NOT CatcherLocked) AND LaunchValveClosed AND (HosePressureMPa <= 0.02) AND CapsReady AND (NOT CapsBusy) AND (NOT CapsDone) AND CapHeadClear AND LeftCapPresent AND RightCapPresent;
   CounterReset := (v_state = 15) AND ClampClosed AND ConnectionsClear AND (NOT NozzleLocked) AND (NOT CatcherLocked) AND LaunchValveClosed AND (HosePressureMPa <= 0.02);
   CounterAck := (v_state = 17);
   ConnectCmd := (v_state = 20) AND ClampClosed AND WorkpiecePresent AND ProjectileLoaded AND v_counterZeroed AND LaunchValveClosed AND (HosePressureMPa <= 0.02) AND CapsReady AND (NOT CapsBusy) AND (NOT CapsDone) AND CapHeadClear;
   DisconnectCmd := (v_state = 50) AND v_depressurized AND v_captured AND ClampClosed AND LaunchValveClosed AND (HosePressureMPa <= 0.02) AND CapsReady AND (NOT CapsBusy) AND (NOT CapsDone) AND CapHeadClear;
   LaunchCmd := ((v_state = 30) OR (v_state = 31)) AND ClampClosed AND WorkpiecePresent AND ContainmentClosed AND NozzleLocked AND CatcherLocked AND (NOT ConnectionsClear) AND v_counterZeroed AND ProjectileMatched AND HoseQualified AND OneProjectileOnly AND ResetReady AND (NOT ResetBusy) AND (NOT ResetDone) AND CapsReady AND (NOT CapsBusy) AND (NOT CapsDone) AND CapHeadClear;
   VentCmd := ((v_state = 40) OR (v_state = 999));
   CapsExecute := (v_state = 60) AND v_captured AND v_depressurized AND ClampClosed AND WorkpiecePresent AND ConnectionsClear AND (NOT NozzleLocked) AND (NOT CatcherLocked) AND LaunchValveClosed AND (HosePressureMPa <= 0.02);
   CapsAck := (v_state = 62);
   AbortCmd := (v_state = 999);
   Quarantine := (v_state = 999) AND v_shotStarted;
   CleaningComplete := (v_state = 90);
   ResetRequest := 9;
   CapsRequest := 9;
END_FUNCTION_BLOCK