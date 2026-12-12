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
      PartLocated : BOOL;
      JointRecipeQualified : BOOL;
      PathQualified : BOOL;
      GasRecipeQualified : BOOL;
      ClampOpen : BOOL;
      ClampClosed : BOOL;
      LaserSafetyPermit : BOOL;
      CoolingWaterOK : BOOL;
      ExtractionOK : BOOL;
      LaserEmitting : BOOL;
      ShutterClosed : BOOL;
      HeadHome : BOOL;
      AxesStopped : BOOL;
      LocateReady : BOOL;
      LocateBusy : BOOL;
      LocateDone : BOOL;
      LocateAlarm : BOOL;
      LocateCoverageComplete : BOOL;
      WeldReady : BOOL;
      WeldBusy : BOOL;
      WeldDone : BOOL;
      WeldAlarm : BOOL;
      RecordComplete : BOOL;
      SeamCoverageComplete : BOOL;
      TrackingAccepted : BOOL;
      MonitorAccepted : BOOL;
      HandlingPermission : BOOL;
      LocateRecipe : DINT;
      WeldRecipe : DINT;
      GapMaxMm : REAL;
      OffsetAbsMm : REAL;
      GasFlowLMin : REAL;
      LineEnergyMinJMm : REAL;
      LineEnergyMaxJMm : REAL;
      PeakPowerW : REAL;
      PartTempC : REAL;
      InspectReady : BOOL;
      InspectBusy : BOOL;
      InspectDone : BOOL;
      InspectAlarm : BOOL;
      InspectHeadHome : BOOL;
      InspectMethodQualified : BOOL;
      InspectAccessQualified : BOOL;
      ReleasedSupportQualified : BOOL;
      PartStable : BOOL;
      ThermalReady : BOOL;
      PartClean : BOOL;
      ProfileCoverageComplete : BOOL;
      MountingPlaneCoverageComplete : BOOL;
      DatumEvaluationValid : BOOL;
      SurfaceContinuityAccepted : BOOL;
      InspectRecipe : DINT;
      SeamMinWidthMm : REAL;
      SeamMaxWidthMm : REAL;
      UndercutMaxMm : REAL;
      MountingFlatnessMm : REAL;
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
      LocateExecute : BOOL;
      LocateAck : BOOL;
      LocateAbort : BOOL;
      GasValveCmd : BOOL;
      WeldExecute : BOOL;
      WeldPermit : BOOL;
      WeldAck : BOOL;
      WeldAbort : BOOL;
      LaserInhibit : BOOL;
      ProcessOK : BOOL;
      ProcessNOK : BOOL;
      Quarantine : BOOL;
      LocateRequest : DINT;
      WeldRequest : DINT;
      InspectExecute : BOOL;
      InspectAck : BOOL;
      InspectAbort : BOOL;
      InspectRequest : DINT;
      UnloadPermit : BOOL;
   END_VAR
   VAR
      fb_edge : User_RiseEdge;
      v_startEdge : BOOL;
      v_state : DINT;
      v_elapsedMs : DINT;
      v_goodCount : DINT;
      v_rejectCount : DINT;
      v_error : DINT;
      v_retained : BOOL;
      v_locateStarted : BOOL;
      v_locateSeen : BOOL;
      v_locateQualified : BOOL;
      v_preflowVerified : BOOL;
      v_weldStarted : BOOL;
      v_weldSeen : BOOL;
      v_weldQualified : BOOL;
      v_emissionOff : BOOL;
      v_postflowVerified : BOOL;
      v_releaseVerified : BOOL;
      v_rejectLatched : BOOL;
      v_releasedForInspection : BOOL;
      v_inspectStarted : BOOL;
      v_profileQualified : BOOL;
      v_mountingQualified : BOOL;
      v_oldState : DINT;
      v_resetGuard : BOOL;
   END_VAR

   fb_edge(clk := StartCmd);
   v_startEdge := fb_edge.q;

   v_oldState := v_state;
   v_elapsedMs := v_elapsedMs + CycleMs;

   IF v_state = 999 THEN
      v_resetGuard := (SafetyOK AND AirOK AND LaserSafetyPermit AND CoolingWaterOK AND ExtractionOK AND NOT LocateAlarm AND NOT WeldAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND NOT LaserEmitting AND ShutterClosed AND HeadHome AND AxesStopped AND LocateReady AND NOT LocateBusy AND NOT LocateDone AND WeldReady AND NOT WeldBusy AND NOT WeldDone AND (GasFlowLMin <= 0.5) AND (PartTempC <= 45.0) AND HandlingPermission AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectAccessQualified AND ReleasedSupportQualified AND NOT InspectAlarm) AND (GapMaxMm = GapMaxMm AND (GapMaxMm <= 3.4028234663852886e38) AND (GapMaxMm >= -3.4028234663852886e38)) AND (OffsetAbsMm = OffsetAbsMm AND (OffsetAbsMm <= 3.4028234663852886e38) AND (OffsetAbsMm >= -3.4028234663852886e38)) AND (GasFlowLMin = GasFlowLMin AND (GasFlowLMin <= 3.4028234663852886e38) AND (GasFlowLMin >= -3.4028234663852886e38)) AND (LineEnergyMinJMm = LineEnergyMinJMm AND (LineEnergyMinJMm <= 3.4028234663852886e38) AND (LineEnergyMinJMm >= -3.4028234663852886e38)) AND (LineEnergyMaxJMm = LineEnergyMaxJMm AND (LineEnergyMaxJMm <= 3.4028234663852886e38) AND (LineEnergyMaxJMm >= -3.4028234663852886e38)) AND (PeakPowerW = PeakPowerW AND (PeakPowerW <= 3.4028234663852886e38) AND (PeakPowerW >= -3.4028234663852886e38)) AND (PartTempC = PartTempC AND (PartTempC <= 3.4028234663852886e38) AND (PartTempC >= -3.4028234663852886e38)) AND (SeamMinWidthMm = SeamMinWidthMm AND (SeamMinWidthMm <= 3.4028234663852886e38) AND (SeamMinWidthMm >= -3.4028234663852886e38)) AND (SeamMaxWidthMm = SeamMaxWidthMm AND (SeamMaxWidthMm <= 3.4028234663852886e38) AND (SeamMaxWidthMm >= -3.4028234663852886e38)) AND (UndercutMaxMm = UndercutMaxMm AND (UndercutMaxMm <= 3.4028234663852886e38) AND (UndercutMaxMm >= -3.4028234663852886e38)) AND (MountingFlatnessMm = MountingFlatnessMm AND (MountingFlatnessMm <= 3.4028234663852886e38) AND (MountingFlatnessMm >= -3.4028234663852886e38));
      IF ResetCmd AND v_resetGuard THEN
         v_retained := FALSE;
         v_locateStarted := FALSE;
         v_locateSeen := FALSE;
         v_locateQualified := FALSE;
         v_preflowVerified := FALSE;
         v_weldStarted := FALSE;
         v_weldSeen := FALSE;
         v_weldQualified := FALSE;
         v_emissionOff := FALSE;
         v_postflowVerified := FALSE;
         v_releaseVerified := FALSE;
         v_rejectLatched := FALSE;
         v_releasedForInspection := FALSE;
         v_inspectStarted := FALSE;
         v_profileQualified := FALSE;
         v_mountingQualified := FALSE;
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
      ELSIF (NOT AutoMode) AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
         v_state := 999;
         v_error := 3;
      ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
         v_state := 999;
         v_error := 4;
      ELSIF NOT (GapMaxMm = GapMaxMm AND (GapMaxMm <= 3.4028234663852886e38) AND (GapMaxMm >= -3.4028234663852886e38)) THEN
         v_state := 999;
         v_error := 900;
      ELSIF NOT (OffsetAbsMm = OffsetAbsMm AND (OffsetAbsMm <= 3.4028234663852886e38) AND (OffsetAbsMm >= -3.4028234663852886e38)) THEN
         v_state := 999;
         v_error := 901;
      ELSIF NOT (GasFlowLMin = GasFlowLMin AND (GasFlowLMin <= 3.4028234663852886e38) AND (GasFlowLMin >= -3.4028234663852886e38)) THEN
         v_state := 999;
         v_error := 902;
      ELSIF NOT (LineEnergyMinJMm = LineEnergyMinJMm AND (LineEnergyMinJMm <= 3.4028234663852886e38) AND (LineEnergyMinJMm >= -3.4028234663852886e38)) THEN
         v_state := 999;
         v_error := 903;
      ELSIF NOT (LineEnergyMaxJMm = LineEnergyMaxJMm AND (LineEnergyMaxJMm <= 3.4028234663852886e38) AND (LineEnergyMaxJMm >= -3.4028234663852886e38)) THEN
         v_state := 999;
         v_error := 904;
      ELSIF NOT (PeakPowerW = PeakPowerW AND (PeakPowerW <= 3.4028234663852886e38) AND (PeakPowerW >= -3.4028234663852886e38)) THEN
         v_state := 999;
         v_error := 905;
      ELSIF NOT (PartTempC = PartTempC AND (PartTempC <= 3.4028234663852886e38) AND (PartTempC >= -3.4028234663852886e38)) THEN
         v_state := 999;
         v_error := 906;
      ELSIF NOT (SeamMinWidthMm = SeamMinWidthMm AND (SeamMinWidthMm <= 3.4028234663852886e38) AND (SeamMinWidthMm >= -3.4028234663852886e38)) THEN
         v_state := 999;
         v_error := 907;
      ELSIF NOT (SeamMaxWidthMm = SeamMaxWidthMm AND (SeamMaxWidthMm <= 3.4028234663852886e38) AND (SeamMaxWidthMm >= -3.4028234663852886e38)) THEN
         v_state := 999;
         v_error := 908;
      ELSIF NOT (UndercutMaxMm = UndercutMaxMm AND (UndercutMaxMm <= 3.4028234663852886e38) AND (UndercutMaxMm >= -3.4028234663852886e38)) THEN
         v_state := 999;
         v_error := 909;
      ELSIF NOT (MountingFlatnessMm = MountingFlatnessMm AND (MountingFlatnessMm <= 3.4028234663852886e38) AND (MountingFlatnessMm >= -3.4028234663852886e38)) THEN
         v_state := 999;
         v_error := 910;
      ELSIF NOT AirOK THEN
         v_state := 999;
         v_error := 5;
      ELSIF (NOT LaserSafetyPermit) OR (NOT CoolingWaterOK) OR (NOT ExtractionOK) THEN
         v_state := 999;
         v_error := 6;
      ELSIF ClampOpen AND ClampClosed THEN
         v_state := 999;
         v_error := 7;
      ELSIF LocateAlarm OR WeldAlarm THEN
         v_state := 999;
         v_error := 8;
      ELSIF (LocateBusy AND LocateDone) OR (WeldBusy AND WeldDone) THEN
         v_state := 999;
         v_error := 9;
      ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND (NOT ClampClosed) THEN
         v_state := 999;
         v_error := 10;
      ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND (NOT (WorkpiecePresent AND PartLocated AND JointRecipeQualified AND PathQualified AND GasRecipeQualified)) THEN
         v_state := 999;
         v_error := 11;
      ELSIF LaserEmitting AND ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 50)) THEN
         v_state := 999;
         v_error := 12;
      ELSIF ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 999)) AND (NOT ShutterClosed) THEN
         v_state := 999;
         v_error := 13;
      ELSIF LocateBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30)) THEN
         v_state := 999;
         v_error := 14;
      ELSIF LocateDone AND ((v_state <> 25) AND (v_state <> 30)) THEN
         v_state := 999;
         v_error := 15;
      ELSIF (v_state = 25) AND (NOT LocateBusy) AND (NOT LocateDone) THEN
         v_state := 999;
         v_error := 16;
      ELSIF ((v_state = 25) OR (v_state = 30)) AND LocateDone AND ((LocateRecipe <> 45) OR (NOT LocateCoverageComplete)) THEN
         v_state := 999;
         v_error := 17;
      ELSIF WeldBusy AND ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 55) AND (v_state <> 60)) THEN
         v_state := 999;
         v_error := 18;
      ELSIF WeldDone AND ((v_state <> 45) AND (v_state <> 50) AND (v_state <> 55) AND (v_state <> 60)) THEN
         v_state := 999;
         v_error := 19;
      ELSIF (v_state = 45) AND (NOT WeldBusy) AND (NOT WeldDone) THEN
         v_state := 999;
         v_error := 20;
      ELSIF ((v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND WeldDone AND ((WeldRecipe <> 46) OR (NOT RecordComplete) OR (NOT SeamCoverageComplete)) THEN
         v_state := 999;
         v_error := 21;
      ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND (NOT ((GasFlowLMin >= 10.0) AND (GasFlowLMin <= 20.0))) THEN
         v_state := 999;
         v_error := 22;
      ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35)) AND ((NOT HeadHome) OR (NOT AxesStopped)) THEN
         v_state := 999;
         v_error := 23;
      ELSIF ((v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND (NOT ((NOT LaserEmitting) AND ShutterClosed)) THEN
         v_state := 999;
         v_error := 24;
      ELSIF (v_state = 75) AND (NOT ((NOT LaserEmitting) AND ShutterClosed AND HeadHome AND AxesStopped AND LocateReady AND (NOT LocateBusy) AND (NOT LocateDone) AND WeldReady AND (NOT WeldBusy) AND (NOT WeldDone) AND (GasFlowLMin <= 0.5) AND (PartTempC <= 45.0) AND HandlingPermission)) THEN
         v_state := 999;
         v_error := 25;
      ELSIF (GapMaxMm < 0.0) OR (GapMaxMm > 5.0) OR (OffsetAbsMm < 0.0) OR (OffsetAbsMm > 10.0) OR (GasFlowLMin < 0.0) OR (GasFlowLMin > 50.0) THEN
         v_state := 999;
         v_error := 26;
      ELSIF (LineEnergyMinJMm < 0.0) OR (LineEnergyMinJMm > LineEnergyMaxJMm) OR (LineEnergyMaxJMm > 1000.0) OR (PeakPowerW < 0.0) OR (PeakPowerW > 10000.0) OR (PartTempC < -20.0) OR (PartTempC > 1000.0) THEN
         v_state := 999;
         v_error := 27;
      ELSIF InspectAlarm THEN
         v_state := 999;
         v_error := 700;
      ELSIF InspectBusy AND InspectDone THEN
         v_state := 999;
         v_error := 701;
      ELSIF InspectBusy AND ((v_state <> 201) AND (v_state <> 202) AND (v_state <> 203)) THEN
         v_state := 999;
         v_error := 702;
      ELSIF InspectDone AND ((v_state <> 202) AND (v_state <> 203)) THEN
         v_state := 999;
         v_error := 703;
      ELSIF (v_state = 202) AND (NOT InspectBusy) AND (NOT InspectDone) THEN
         v_state := 999;
         v_error := 704;
      ELSIF ((v_state = 202) OR (v_state = 203)) AND InspectDone AND ((InspectRecipe <> 47) OR (NOT ProfileCoverageComplete)) THEN
         v_state := 999;
         v_error := 705;
      ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204)) AND ((NOT ((ClampOpen) AND (NOT ClampClosed) AND (NOT LaserEmitting) AND ShutterClosed AND HeadHome AND AxesStopped AND (GasFlowLMin <= 0.5) AND LocateReady AND (NOT LocateBusy) AND (NOT LocateDone) AND WeldReady AND (NOT WeldBusy) AND (NOT WeldDone))) OR (NOT WorkpiecePresent) OR (NOT PartLocated)) THEN
         v_state := 999;
         v_error := 706;
      ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204)) AND (NOT (InspectMethodQualified AND InspectAccessQualified AND ReleasedSupportQualified)) THEN
         v_state := 999;
         v_error := 707;
      ELSIF ((v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND (NOT (WorkpiecePresent AND PartLocated AND PartStable AND ThermalReady AND PartClean AND (PartTempC <= 45.0) AND HandlingPermission)) THEN
         v_state := 999;
         v_error := 708;
      ELSIF ((v_state <> 201) AND (v_state <> 202) AND (v_state <> 203) AND (v_state <> 204) AND (v_state <> 999)) AND (NOT (InspectReady AND (NOT InspectBusy) AND (NOT InspectDone) AND InspectHeadHome)) THEN
         v_state := 999;
         v_error := 709;
      ELSIF (SeamMinWidthMm < 0.0) OR (SeamMaxWidthMm > 10.0) OR (SeamMinWidthMm > SeamMaxWidthMm) OR (UndercutMaxMm < 0.0) OR (UndercutMaxMm > 3.0) OR (MountingFlatnessMm < 0.0) OR (MountingFlatnessMm > 10.0) THEN
         v_state := 999;
         v_error := 710;
      ELSE
         CASE v_state OF
            0:
               IF AutoMode AND v_startEdge AND WorkpiecePresent AND PartLocated AND JointRecipeQualified AND PathQualified AND GasRecipeQualified AND ClampOpen AND (NOT ClampClosed) AND (NOT LaserEmitting) AND ShutterClosed AND HeadHome AND AxesStopped AND LocateReady AND (NOT LocateBusy) AND (NOT LocateDone) AND WeldReady AND (NOT WeldBusy) AND (NOT WeldDone) AND (GasFlowLMin <= 0.5) AND (PartTempC <= 45.0) AND HandlingPermission AND InspectReady AND (NOT InspectBusy) AND (NOT InspectDone) AND InspectHeadHome AND InspectMethodQualified AND InspectAccessQualified AND ReleasedSupportQualified THEN
                  v_state := 10;
                  v_retained := FALSE;
                  v_locateStarted := FALSE;
                  v_locateSeen := FALSE;
                  v_locateQualified := FALSE;
                  v_preflowVerified := FALSE;
                  v_weldStarted := FALSE;
                  v_weldSeen := FALSE;
                  v_weldQualified := FALSE;
                  v_emissionOff := FALSE;
                  v_postflowVerified := FALSE;
                  v_releaseVerified := FALSE;
                  v_rejectLatched := FALSE;
                  v_releasedForInspection := FALSE;
                  v_inspectStarted := FALSE;
                  v_profileQualified := FALSE;
                  v_mountingQualified := FALSE;
               END_IF;
            10:
               IF ClampClosed THEN
                  v_state := 20;
                  v_retained := TRUE;
               ELSIF v_elapsedMs >= 5000 THEN
                  v_state := 999;
                  v_error := 110;
               END_IF;
            20:
               IF LocateBusy THEN
                  v_state := 25;
                  v_locateStarted := TRUE;
               ELSIF v_elapsedMs >= 5000 THEN
                  v_state := 999;
                  v_error := 120;
               END_IF;
            25:
               IF LocateDone AND (NOT LocateBusy) AND (GapMaxMm <= 0.15) AND (OffsetAbsMm <= 0.3) THEN
                  v_state := 30;
                  v_locateSeen := TRUE;
                  v_locateQualified := TRUE;
               ELSIF LocateDone AND (NOT LocateBusy) THEN
                  v_state := 30;
                  v_locateSeen := TRUE;
                  v_rejectLatched := TRUE;
               ELSIF v_elapsedMs >= 5000 THEN
                  v_state := 999;
                  v_error := 125;
               END_IF;
            30:
               IF LocateReady AND (NOT LocateBusy) AND (NOT LocateDone) AND v_rejectLatched THEN
                  v_state := 70;
               ELSIF LocateReady AND (NOT LocateBusy) AND (NOT LocateDone) AND v_locateQualified AND (NOT v_rejectLatched) THEN
                  v_state := 32;
               ELSIF v_elapsedMs >= 5000 THEN
                  v_state := 999;
                  v_error := 130;
               END_IF;
            32:
               IF (GasFlowLMin >= 10.0) AND (GasFlowLMin <= 20.0) THEN
                  v_state := 35;
               ELSIF v_elapsedMs >= 5000 THEN
                  v_state := 999;
                  v_error := 132;
               END_IF;
            35:
               IF v_elapsedMs >= 500 THEN
                  v_state := 40;
                  v_preflowVerified := TRUE;
               ELSIF v_elapsedMs >= 5000 THEN
                  v_state := 999;
                  v_error := 135;
               END_IF;
            40:
               IF WeldBusy THEN
                  v_state := 45;
                  v_weldStarted := TRUE;
               ELSIF v_elapsedMs >= 5000 THEN
                  v_state := 999;
                  v_error := 140;
               END_IF;
            45:
               IF WeldDone AND (NOT WeldBusy) AND MonitorAccepted AND TrackingAccepted AND (LineEnergyMinJMm >= 30.0) AND (LineEnergyMaxJMm <= 45.0) AND (PeakPowerW <= 1300.0) THEN
                  v_state := 50;
                  v_weldSeen := TRUE;
                  v_weldQualified := TRUE;
               ELSIF WeldDone AND (NOT WeldBusy) THEN
                  v_state := 50;
                  v_weldSeen := TRUE;
                  v_rejectLatched := TRUE;
               ELSIF v_elapsedMs >= 30000 THEN
                  v_state := 999;
                  v_error := 145;
               END_IF;
            50:
               IF (NOT LaserEmitting) AND ShutterClosed THEN
                  v_state := 55;
                  v_emissionOff := TRUE;
               ELSIF v_elapsedMs >= 5000 THEN
                  v_state := 999;
                  v_error := 150;
               END_IF;
            55:
               IF v_elapsedMs >= 500 THEN
                  v_state := 60;
                  v_postflowVerified := TRUE;
               ELSIF v_elapsedMs >= 5000 THEN
                  v_state := 999;
                  v_error := 155;
               END_IF;
            60:
               IF WeldReady AND (NOT WeldBusy) AND (NOT WeldDone) THEN
                  v_state := 65;
               ELSIF v_elapsedMs >= 5000 THEN
                  v_state := 999;
                  v_error := 160;
               END_IF;
            65:
               IF HeadHome AND AxesStopped AND (GasFlowLMin <= 0.5) THEN
                  v_state := 70;
               ELSIF v_elapsedMs >= 5000 THEN
                  v_state := 999;
                  v_error := 165;
               END_IF;
            70:
               IF (NOT LaserEmitting) AND ShutterClosed AND HeadHome AND AxesStopped AND LocateReady AND (NOT LocateBusy) AND (NOT LocateDone) AND WeldReady AND (NOT WeldBusy) AND (NOT WeldDone) AND (GasFlowLMin <= 0.5) AND (PartTempC <= 45.0) AND HandlingPermission THEN
                  v_state := 75;
                  v_releaseVerified := TRUE;
               ELSIF v_elapsedMs >= 30000 THEN
                  v_state := 999;
                  v_error := 170;
               END_IF;
            75:
               IF ClampOpen AND v_rejectLatched THEN
                  v_state := 91;
                  v_retained := FALSE;
               ELSIF ClampOpen AND v_weldQualified AND (NOT v_rejectLatched) THEN
                  v_state := 200;
                  v_retained := FALSE;
                  v_releasedForInspection := TRUE;
               ELSIF v_elapsedMs >= 5000 THEN
                  v_state := 999;
                  v_error := 175;
               END_IF;
            90:
               IF CycleAck AND (NOT WorkpiecePresent) THEN
                  v_state := 0;
               END_IF;
            91:
               IF CycleAck AND (NOT WorkpiecePresent) THEN
                  v_state := 0;
               END_IF;
            200:
               IF v_elapsedMs >= 300 AND WorkpiecePresent AND PartLocated AND PartStable AND ThermalReady AND PartClean AND (PartTempC <= 45.0) AND HandlingPermission AND InspectReady AND (NOT InspectBusy) AND (NOT InspectDone) AND InspectHeadHome THEN
                  v_state := 201;
               ELSIF v_elapsedMs >= 5000 THEN
                  v_state := 999;
                  v_error := 300;
               END_IF;
            201:
               IF InspectBusy THEN
                  v_state := 202;
                  v_inspectStarted := TRUE;
               ELSIF v_elapsedMs >= 5000 THEN
                  v_state := 999;
                  v_error := 301;
               END_IF;
            202:
               IF InspectDone AND (NOT InspectBusy) AND SurfaceContinuityAccepted AND (SeamMinWidthMm >= 0.8) AND (SeamMaxWidthMm <= 1.4) AND (UndercutMaxMm <= 0.1) THEN
                  v_state := 203;
                  v_profileQualified := TRUE;
                  v_mountingQualified := FALSE;
               ELSIF InspectDone AND (NOT InspectBusy) THEN
                  v_state := 203;
                  v_rejectLatched := TRUE;
               ELSIF v_elapsedMs >= 5000 THEN
                  v_state := 999;
                  v_error := 302;
               END_IF;
            203:
               IF InspectReady AND (NOT InspectBusy) AND (NOT InspectDone) THEN
                  v_state := 204;
               ELSIF v_elapsedMs >= 5000 THEN
                  v_state := 999;
                  v_error := 303;
               END_IF;
            204:
               IF InspectReady AND (NOT InspectBusy) AND (NOT InspectDone) AND InspectHeadHome AND v_rejectLatched THEN
                  v_state := 91;
               ELSIF InspectReady AND (NOT InspectBusy) AND (NOT InspectDone) AND InspectHeadHome AND v_profileQualified AND (NOT v_rejectLatched) THEN
                  v_state := 90;
               ELSIF v_elapsedMs >= 5000 THEN
                  v_state := 999;
                  v_error := 304;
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
   ClampCloseCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) OR ((v_state = 999) AND v_retained AND (NOT v_releasedForInspection) AND (NOT ClampOpen)));
   ClampOpenCmd := (v_state = 75) AND (NOT LaserEmitting) AND ShutterClosed AND HeadHome AND AxesStopped AND LocateReady AND (NOT LocateBusy) AND (NOT LocateDone) AND WeldReady AND (NOT WeldBusy) AND (NOT WeldDone) AND (GasFlowLMin <= 0.5) AND (PartTempC <= 45.0) AND HandlingPermission;
   LocateExecute := (v_state = 20) AND ClampClosed AND (NOT LaserEmitting) AND ShutterClosed AND HeadHome AND AxesStopped AND WorkpiecePresent AND PartLocated AND JointRecipeQualified AND PathQualified AND GasRecipeQualified;
   LocateAck := (v_state = 30);
   LocateAbort := (v_state = 999);
   GasValveCmd := ((v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55));
   WeldExecute := (v_state = 40) AND ClampClosed AND (GasFlowLMin >= 10.0) AND (GasFlowLMin <= 20.0) AND WorkpiecePresent AND PartLocated AND JointRecipeQualified AND PathQualified AND GasRecipeQualified AND LaserSafetyPermit;
   WeldPermit := (((v_state = 40) OR (v_state = 45)) AND ClampClosed AND (GasFlowLMin >= 10.0) AND (GasFlowLMin <= 20.0) AND WorkpiecePresent AND PartLocated AND JointRecipeQualified AND PathQualified AND GasRecipeQualified AND LaserSafetyPermit AND CoolingWaterOK AND ExtractionOK);
   WeldAck := (v_state = 60);
   WeldAbort := (v_state = 999);
   LaserInhibit := ((v_state <> 40) AND (v_state <> 45));
   ProcessOK := (v_state = 90);
   ProcessNOK := (v_state = 91);
   Quarantine := (v_state = 91);
   LocateRequest := 45;
   WeldRequest := 46;
   InspectExecute := (v_state = 201) AND ClampOpen AND (NOT ClampClosed) AND (NOT LaserEmitting) AND ShutterClosed AND HeadHome AND AxesStopped AND (GasFlowLMin <= 0.5) AND LocateReady AND (NOT LocateBusy) AND (NOT LocateDone) AND WeldReady AND (NOT WeldBusy) AND (NOT WeldDone) AND WorkpiecePresent AND PartLocated AND PartStable AND ThermalReady AND PartClean AND (PartTempC <= 45.0) AND HandlingPermission AND InspectMethodQualified AND InspectAccessQualified AND ReleasedSupportQualified AND InspectHeadHome;
   InspectAck := (v_state = 203);
   InspectAbort := (v_state = 999);
   InspectRequest := 47;
   UnloadPermit := (((v_state = 90) OR (v_state = 91)) AND ClampOpen AND (NOT ClampClosed) AND (NOT LaserEmitting) AND ShutterClosed AND HeadHome AND AxesStopped AND (GasFlowLMin <= 0.5) AND LocateReady AND (NOT LocateBusy) AND (NOT LocateDone) AND WeldReady AND (NOT WeldBusy) AND (NOT WeldDone) AND InspectReady AND (NOT InspectBusy) AND (NOT InspectDone) AND InspectHeadHome AND (PartTempC <= 45.0) AND HandlingPermission);
END_FUNCTION_BLOCK