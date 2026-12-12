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
      MachineStopped : BOOL;
      TransferAbove : BOOL;
      TransferAtSeat : BOOL;
      TransferClear : BOOL;
      ArmGripping : BOOL;
      ModuleLocked : BOOL;
      ModuleUnlocked : BOOL;
      PalletOnModule : BOOL;
      RobotAlarm : BOOL;
      SeatGapMm : REAL;
      OpenPressureBar : REAL;
      LockPressureBar : REAL;
   END_VAR
   VAR_OUTPUT
      StateCode : DINT;
      Busy : BOOL;
      CycleDone : BOOL;
      Fault : BOOL;
      FaultCode : DINT;
      GoodCount : DINT;
      RejectCount : DINT;
      UnlockCmd : BOOL;
      CleanAirCmd : BOOL;
      LowerPalletCmd : BOOL;
      ReleasePalletCmd : BOOL;
      RetractRobotCmd : BOOL;
      MachiningPermit : BOOL;
   END_VAR
   VAR
      v_state : DINT;
      v_error : DINT;
      v_elapsedMs : DINT;
      v_goodCount : DINT;
      v_rejectCount : DINT;
      v_cleaned : BOOL;
      v_seated : BOOL;
      v_secured : BOOL;
      v_startEdge : BOOL;
      v_oldState : DINT;
      fb_edge : User_RiseEdge;
   END_VAR

   v_oldState := v_state;
   v_elapsedMs := v_elapsedMs + CycleMs;

   fb_edge(clk := StartCmd);
   v_startEdge := fb_edge.q;

   IF v_state = 999 THEN
      IF ResetCmd AND (SafetyOK AND AirOK AND NOT RobotAlarm AND MachineStopped AND TransferAbove AND NOT TransferAtSeat AND ArmGripping AND NOT PalletOnModule) AND (SeatGapMm = SeatGapMm AND SeatGapMm <= 3.4028234663852886e38 AND SeatGapMm >= -3.4028234663852886e38) AND (OpenPressureBar = OpenPressureBar AND OpenPressureBar <= 3.4028234663852886e38 AND OpenPressureBar >= -3.4028234663852886e38) AND (LockPressureBar = LockPressureBar AND LockPressureBar <= 3.4028234663852886e38 AND LockPressureBar >= -3.4028234663852886e38) THEN
         v_cleaned := FALSE;
         v_seated := FALSE;
         v_secured := FALSE;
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
      ELSIF NOT (SeatGapMm = SeatGapMm AND SeatGapMm <= 3.4028234663852886e38 AND SeatGapMm >= -3.4028234663852886e38) THEN
         v_state := 999;
         v_error := 900;
      ELSIF NOT (OpenPressureBar = OpenPressureBar AND OpenPressureBar <= 3.4028234663852886e38 AND OpenPressureBar >= -3.4028234663852886e38) THEN
         v_state := 999;
         v_error := 901;
      ELSIF NOT (LockPressureBar = LockPressureBar AND LockPressureBar <= 3.4028234663852886e38 AND LockPressureBar >= -3.4028234663852886e38) THEN
         v_state := 999;
         v_error := 902;
      ELSIF NOT AirOK THEN
         v_state := 999;
         v_error := 5;
      ELSIF RobotAlarm THEN
         v_state := 999;
         v_error := 6;
      ELSIF ((ModuleLocked AND ModuleUnlocked) OR (TransferAbove AND TransferAtSeat) OR (TransferClear AND TransferAtSeat)) THEN
         v_state := 999;
         v_error := 10;
      ELSIF (SeatGapMm < 0.0) OR (SeatGapMm > 2.0) OR (OpenPressureBar < 0.0) OR (OpenPressureBar > 3.0) OR (LockPressureBar < 0.0) OR (LockPressureBar > 3.0) THEN
         v_state := 999;
         v_error := 11;
      ELSIF ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 999)) AND NOT MachineStopped THEN
         v_state := 999;
         v_error := 12;
      ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND NOT ArmGripping THEN
         v_state := 999;
         v_error := 13;
      ELSIF ((v_state = 10) OR (v_state = 20)) AND NOT TransferAbove THEN
         v_state := 999;
         v_error := 14;
      ELSIF (v_state = 20) AND PalletOnModule THEN
         v_state := 999;
         v_error := 15;
      ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND (NOT ModuleUnlocked OR OpenPressureBar < 1.5) THEN
         v_state := 999;
         v_error := 16;
      ELSIF ((v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND NOT TransferAtSeat THEN
         v_state := 999;
         v_error := 17;
      ELSIF ((v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 90)) AND NOT PalletOnModule THEN
         v_state := 999;
         v_error := 18;
      ELSIF ((v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 90)) AND SeatGapMm > 0.05 THEN
         v_state := 999;
         v_error := 19;
      ELSIF ((v_state = 60) OR (v_state = 70) OR (v_state = 90)) AND (NOT ModuleLocked OR LockPressureBar < 1.5) THEN
         v_state := 999;
         v_error := 20;
      ELSIF ((v_state = 70) OR (v_state = 90)) AND ArmGripping THEN
         v_state := 999;
         v_error := 21;
      ELSIF (v_state = 90) AND NOT TransferClear THEN
         v_state := 999;
         v_error := 22;
      ELSE
         CASE v_state OF
            0:
               IF AutoMode AND v_startEdge AND WorkpiecePresent AND MachineStopped AND TransferAbove AND ArmGripping AND NOT PalletOnModule THEN
                  v_state := 10;
                  v_cleaned := FALSE;
                  v_seated := FALSE;
                  v_secured := FALSE;
               END_IF;
            10:
               IF ModuleUnlocked AND OpenPressureBar >= 1.5 THEN
                  v_state := 20;
               ELSIF v_elapsedMs >= 3000 THEN
                  v_state := 999;
                  v_error := 110;
               END_IF;
            20:
               IF v_elapsedMs >= 300 THEN
                  v_state := 30;
                  v_cleaned := TRUE;
               ELSIF v_elapsedMs >= 3000 THEN
                  v_state := 999;
                  v_error := 120;
               END_IF;
            30:
               IF TransferAtSeat AND PalletOnModule THEN
                  v_state := 40;
               ELSIF v_elapsedMs >= 3000 THEN
                  v_state := 999;
                  v_error := 130;
               END_IF;
            40:
               IF v_elapsedMs >= 200 AND SeatGapMm <= 0.05 THEN
                  v_state := 50;
                  v_seated := TRUE;
               ELSIF v_elapsedMs >= 3000 THEN
                  v_state := 999;
                  v_error := 140;
               END_IF;
            50:
               IF ModuleLocked AND LockPressureBar >= 1.5 THEN
                  v_state := 60;
                  v_secured := TRUE;
               ELSIF v_elapsedMs >= 3000 THEN
                  v_state := 999;
                  v_error := 150;
               END_IF;
            60:
               IF NOT ArmGripping THEN
                  v_state := 70;
               ELSIF v_elapsedMs >= 3000 THEN
                  v_state := 999;
                  v_error := 160;
               END_IF;
            70:
               IF TransferClear THEN
                  v_state := 90;
               ELSIF v_elapsedMs >= 3000 THEN
                  v_state := 999;
                  v_error := 170;
               END_IF;
            90:
               IF CycleAck THEN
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
   UnlockCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND MachineStopped AND ArmGripping);
   CleanAirCmd := (v_state = 20) AND TransferAbove AND NOT PalletOnModule AND ModuleUnlocked;
   LowerPalletCmd := (v_state = 30) AND ModuleUnlocked AND OpenPressureBar >= 1.5 AND ArmGripping AND MachineStopped;
   ReleasePalletCmd := (v_state = 60) AND ModuleLocked AND LockPressureBar >= 1.5 AND SeatGapMm <= 0.05 AND PalletOnModule AND MachineStopped;
   RetractRobotCmd := (v_state = 70) AND NOT ArmGripping AND ModuleLocked AND PalletOnModule AND MachineStopped;
   MachiningPermit := (v_state = 90) AND ModuleLocked AND NOT ModuleUnlocked AND LockPressureBar >= 1.5 AND SeatGapMm <= 0.05 AND PalletOnModule AND TransferClear AND NOT ArmGripping;
END_FUNCTION_BLOCK