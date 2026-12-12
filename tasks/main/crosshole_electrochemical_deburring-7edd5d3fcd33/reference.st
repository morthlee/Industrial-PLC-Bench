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
		PartLocated : BOOL;
		MaterialQualified : BOOL;
		CathodeQualified : BOOL;
		InsulationVerified : BOOL;
		FixtureQualified : BOOL;
		RecipeQualified : BOOL;
		CorrosionCompatible : BOOL;
		AnodeConnected : BOOL;
		GuardLocked : BOOL;
		ExtractionOK : BOOL;
		FilterReady : BOOL;
		ElectrolyteQualified : BOOL;
		CalibrationValid : BOOL;
		ToolHome : BOOL;
		ToolInPosition : BOOL;
		AxisStopped : BOOL;
		GapVerified : BOOL;
		PowerReady : BOOL;
		PowerAlarm : BOOL;
		ShortCircuitTrip : BOOL;
		CurrentOffVerified : BOOL;
		PowerIsolated : BOOL;
		DrainVerified : BOOL;
		UnitReady : BOOL;
		UnitBusy : BOOL;
		UnitDone : BOOL;
		UnitAlarm : BOOL;
		RecordComplete : BOOL;
		RecordAccepted : BOOL;
		WashReady : BOOL;
		WashBusy : BOOL;
		WashDone : BOOL;
		WashAlarm : BOOL;
		WashRecordComplete : BOOL;
		WashAccepted : BOOL;
		RinseCoverageComplete : BOOL;
		WashFluidOn : BOOL;
		DryVerified : BOOL;
		HandlingPermission : BOOL;
		GapMm : REAL;
		FlowLpm : REAL;
		PressureBar : REAL;
		ConductivityMsCm : REAL;
		TemperatureC : REAL;
		CurrentA : REAL;
		VoltageV : REAL;
		ChargeC : REAL;
		PeakCurrentA : REAL;
		RecordVoltageV : REAL;
		WashPressureBar : REAL;
		EndConductivityUS : REAL;
		ResultRecipe : DINT;
		PulseCount : DINT;
		EnergizedMs : DINT;
		WashRecipe : DINT;
		WashStep : DINT;
		WashDurationMs : DINT;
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
		InsertCathodeCmd : BOOL;
		RetractCathodeCmd : BOOL;
		MotionAbort : BOOL;
		ElectrolytePumpCmd : BOOL;
		DrainCmd : BOOL;
		UnitExecute : BOOL;
		UnitAck : BOOL;
		UnitAbort : BOOL;
		CurrentPermit : BOOL;
		IsolateRequest : BOOL;
		WashExecute : BOOL;
		WashAck : BOOL;
		WashAbort : BOOL;
		ProcessOK : BOOL;
		ProcessNOK : BOOL;
		Quarantine : BOOL;
		UnloadPermit : BOOL;
		RequestedRecipe : DINT;
		WashRequestedRecipe : DINT;
		WashRequestedStep : DINT;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_retained : BOOL;
		v_positionVerified : BOOL;
		v_flowEstablished : BOOL;
		v_processStarted : BOOL;
		v_processSeen : BOOL;
		v_processGood : BOOL;
		v_processCleared : BOOL;
		v_currentCleared : BOOL;
		v_flushed : BOOL;
		v_depressurized : BOOL;
		v_cathodeReturned : BOOL;
		v_rinseStarted : BOOL;
		v_rinseSeen : BOOL;
		v_rinseGood : BOOL;
		v_rinseCleared : BOOL;
		v_dryStarted : BOOL;
		v_drySeen : BOOL;
		v_dryGood : BOOL;
		v_dryCleared : BOOL;
		v_releaseVerified : BOOL;
		v_rejectLatched : BOOL;
		fb_edge : User_RisingEdge;
	END_VAR

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	IF v_state = 999 THEN
		IF ResetCmd THEN
			v_resetGuard := (SafetyOK AND PowerReady AND NOT PowerAlarm AND NOT ShortCircuitTrip AND NOT UnitAlarm AND NOT WashAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND CurrentOffVerified AND PowerIsolated AND (CurrentA <= 0.1) AND (VoltageV <= 1.0) AND ToolHome AND NOT ToolInPosition AND AxisStopped AND DrainVerified AND (FlowLpm <= 0.1) AND (PressureBar <= 0.2) AND NOT WashFluidOn AND (WashPressureBar <= 0.2) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND WashReady AND NOT WashBusy AND NOT WashDone)
			AND (GapMm = GapMm AND GapMm <= 3.4028234663852886e38 AND GapMm >= -3.4028234663852886e38)
			AND (FlowLpm = FlowLpm AND FlowLpm <= 3.4028234663852886e38 AND FlowLpm >= -3.4028234663852886e38)
			AND (PressureBar = PressureBar AND PressureBar <= 3.4028234663852886e38 AND PressureBar >= -3.4028234663852886e38)
			AND (ConductivityMsCm = ConductivityMsCm AND ConductivityMsCm <= 3.4028234663852886e38 AND ConductivityMsCm >= -3.4028234663852886e38)
			AND (TemperatureC = TemperatureC AND TemperatureC <= 3.4028234663852886e38 AND TemperatureC >= -3.4028234663852886e38)
			AND (CurrentA = CurrentA AND CurrentA <= 3.4028234663852886e38 AND CurrentA >= -3.4028234663852886e38)
			AND (VoltageV = VoltageV AND VoltageV <= 3.4028234663852886e38 AND VoltageV >= -3.4028234663852886e38)
			AND (ChargeC = ChargeC AND ChargeC <= 3.4028234663852886e38 AND ChargeC >= -3.4028234663852886e38)
			AND (PeakCurrentA = PeakCurrentA AND PeakCurrentA <= 3.4028234663852886e38 AND PeakCurrentA >= -3.4028234663852886e38)
			AND (RecordVoltageV = RecordVoltageV AND RecordVoltageV <= 3.4028234663852886e38 AND RecordVoltageV >= -3.4028234663852886e38)
			AND (WashPressureBar = WashPressureBar AND WashPressureBar <= 3.4028234663852886e38 AND WashPressureBar >= -3.4028234663852886e38)
			AND (EndConductivityUS = EndConductivityUS AND EndConductivityUS <= 3.4028234663852886e38 AND EndConductivityUS >= -3.4028234663852886e38);
			IF v_resetGuard THEN
				v_retained := FALSE;
				v_positionVerified := FALSE;
				v_flowEstablished := FALSE;
				v_processStarted := FALSE;
				v_processSeen := FALSE;
				v_processGood := FALSE;
				v_processCleared := FALSE;
				v_currentCleared := FALSE;
				v_flushed := FALSE;
				v_depressurized := FALSE;
				v_cathodeReturned := FALSE;
				v_rinseStarted := FALSE;
				v_rinseSeen := FALSE;
				v_rinseGood := FALSE;
				v_rinseCleared := FALSE;
				v_dryStarted := FALSE;
				v_drySeen := FALSE;
				v_dryGood := FALSE;
				v_dryCleared := FALSE;
				v_releaseVerified := FALSE;
				v_rejectLatched := FALSE;
				v_retained := FALSE;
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
		ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
			v_state := 999;
			v_error := 4;
		ELSIF NOT (GapMm = GapMm AND GapMm <= 3.4028234663852886e38 AND GapMm >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 900;
		ELSIF NOT (FlowLpm = FlowLpm AND FlowLpm <= 3.4028234663852886e38 AND FlowLpm >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 901;
		ELSIF NOT (PressureBar = PressureBar AND PressureBar <= 3.4028234663852886e38 AND PressureBar >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 902;
		ELSIF NOT (ConductivityMsCm = ConductivityMsCm AND ConductivityMsCm <= 3.4028234663852886e38 AND ConductivityMsCm >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 903;
		ELSIF NOT (TemperatureC = TemperatureC AND TemperatureC <= 3.4028234663852886e38 AND TemperatureC >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 904;
		ELSIF NOT (CurrentA = CurrentA AND CurrentA <= 3.4028234663852886e38 AND CurrentA >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 905;
		ELSIF NOT (VoltageV = VoltageV AND VoltageV <= 3.4028234663852886e38 AND VoltageV >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 906;
		ELSIF NOT (ChargeC = ChargeC AND ChargeC <= 3.4028234663852886e38 AND ChargeC >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 907;
		ELSIF NOT (PeakCurrentA = PeakCurrentA AND PeakCurrentA <= 3.4028234663852886e38 AND PeakCurrentA >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 908;
		ELSIF NOT (RecordVoltageV = RecordVoltageV AND RecordVoltageV <= 3.4028234663852886e38 AND RecordVoltageV >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 909;
		ELSIF NOT (WashPressureBar = WashPressureBar AND WashPressureBar <= 3.4028234663852886e38 AND WashPressureBar >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 910;
		ELSIF NOT (EndConductivityUS = EndConductivityUS AND EndConductivityUS <= 3.4028234663852886e38 AND EndConductivityUS >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 911;
		ELSIF (NOT PowerReady) OR PowerAlarm OR ShortCircuitTrip OR UnitAlarm OR WashAlarm THEN
			v_state := 999;
			v_error := 5;
		ELSIF (ClampOpen AND ClampClosed) OR (ToolHome AND ToolInPosition) OR (UnitBusy AND UnitDone) OR (WashBusy AND WashDone) THEN
			v_state := 999;
			v_error := 6;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) OR (v_state = 95)) AND (NOT WorkpiecePresent OR NOT (PartLocated AND MaterialQualified AND CathodeQualified AND InsulationVerified AND FixtureQualified AND RecipeQualified AND CorrosionCompatible AND AnodeConnected AND GuardLocked AND ExtractionOK AND FilterReady AND ElectrolyteQualified AND CalibrationValid)) THEN
			v_state := 999;
			v_error := 7;
		ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
			v_state := 999;
			v_error := 8;
		ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND NOT (ToolInPosition AND NOT ToolHome AND AxisStopped AND GapVerified AND (GapMm >= 0.2) AND (GapMm <= 0.4)) THEN
			v_state := 999;
			v_error := 9;
		ELSIF ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45)) AND NOT ((FlowLpm >= 7.0) AND (FlowLpm <= 9.0) AND (PressureBar >= 1.5) AND (PressureBar <= 2.5) AND (ConductivityMsCm >= 80.0) AND (ConductivityMsCm <= 150.0) AND (TemperatureC >= 20.0) AND (TemperatureC <= 30.0)) THEN
			v_state := 999;
			v_error := 10;
		ELSIF NOT ((v_state = 35) OR (v_state = 40) OR (v_state = 999)) AND NOT (CurrentOffVerified AND PowerIsolated AND (CurrentA <= 0.1) AND (VoltageV <= 1.0)) THEN
			v_state := 999;
			v_error := 11;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) OR (v_state = 95) OR (v_state = 90) OR (v_state = 91)) AND NOT (ToolHome AND NOT ToolInPosition AND AxisStopped) THEN
			v_state := 999;
			v_error := 12;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) OR (v_state = 95) OR (v_state = 90) OR (v_state = 91)) AND NOT (DrainVerified AND (FlowLpm <= 0.1) AND (PressureBar <= 0.2)) THEN
			v_state := 999;
			v_error := 13;
		ELSIF (UnitBusy AND NOT ((v_state = 30) OR (v_state = 35) OR (v_state = 40))) OR (UnitDone AND NOT ((v_state = 35) OR (v_state = 40))) THEN
			v_state := 999;
			v_error := 14;
		ELSIF (v_state = 35) AND NOT UnitBusy AND NOT UnitDone THEN
			v_state := 999;
			v_error := 15;
		ELSIF UnitDone AND (NOT RecordComplete OR ResultRecipe <> 75) THEN
			v_state := 999;
			v_error := 16;
		ELSIF NOT ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
			v_state := 999;
			v_error := 17;
		ELSIF (WashBusy AND NOT ((v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85))) OR (WashDone AND NOT ((v_state = 65) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85))) THEN
			v_state := 999;
			v_error := 18;
		ELSIF ((v_state = 65) OR (v_state = 80)) AND NOT WashBusy AND NOT WashDone THEN
			v_state := 999;
			v_error := 19;
		ELSIF WashDone AND (NOT WashRecordComplete OR WashRecipe <> 75 OR (((v_state = 65) OR (v_state = 70)) AND (WashStep <> 1 OR NOT RinseCoverageComplete OR WashDurationMs < 1000)) OR (((v_state = 80) OR (v_state = 85)) AND (WashStep <> 2 OR WashDurationMs < 700))) THEN
			v_state := 999;
			v_error := 20;
		ELSIF NOT ((v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 999)) AND NOT (WashReady AND NOT WashBusy AND NOT WashDone) THEN
			v_state := 999;
			v_error := 21;
		ELSIF NOT ((v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) OR (v_state = 999)) AND NOT (NOT WashFluidOn AND (WashPressureBar <= 0.2)) THEN
			v_state := 999;
			v_error := 22;
		ELSIF ((v_state = 95) OR (v_state = 90) OR (v_state = 91)) AND NOT DryVerified THEN
			v_state := 999;
			v_error := 23;
		ELSIF (GapMm < 0.0) OR (GapMm > 2.0) OR (FlowLpm < 0.0) OR (FlowLpm > 12.0) OR (PressureBar < 0.0) OR (PressureBar > 4.0) OR (ConductivityMsCm < 0.0) OR (ConductivityMsCm > 200.0) OR (TemperatureC < 5.0) OR (TemperatureC > 45.0) OR (CurrentA < 0.0) OR (CurrentA > 60.0) OR (VoltageV < 0.0) OR (VoltageV > 16.0) OR (ChargeC < 0.0) OR (ChargeC > 200.0) OR (PeakCurrentA < 0.0) OR (PeakCurrentA > 60.0) OR (RecordVoltageV < 0.0) OR (RecordVoltageV > 16.0) OR (WashPressureBar < 0.0) OR (WashPressureBar > 6.0) OR (EndConductivityUS < 0.0) OR (EndConductivityUS > 500.0) OR (PulseCount < 0) OR (PulseCount > 3) OR (EnergizedMs < 0) OR (EnergizedMs > 5000) OR (WashDurationMs < 0) OR (WashDurationMs > 5000) THEN
			v_state := 999;
			v_error := 24;
		ELSE
			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND PartLocated AND MaterialQualified AND CathodeQualified AND InsulationVerified AND FixtureQualified AND RecipeQualified AND CorrosionCompatible AND AnodeConnected AND GuardLocked AND ExtractionOK AND FilterReady AND ElectrolyteQualified AND CalibrationValid AND ClampOpen AND NOT ClampClosed AND CurrentOffVerified AND PowerIsolated AND (CurrentA <= 0.1) AND (VoltageV <= 1.0) AND ToolHome AND NOT ToolInPosition AND AxisStopped AND DrainVerified AND (FlowLpm <= 0.1) AND (PressureBar <= 0.2) AND NOT WashFluidOn AND (WashPressureBar <= 0.2) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND WashReady AND NOT WashBusy AND NOT WashDone THEN
						v_state := 10;
						v_retained := FALSE;
						v_positionVerified := FALSE;
						v_flowEstablished := FALSE;
						v_processStarted := FALSE;
						v_processSeen := FALSE;
						v_processGood := FALSE;
						v_processCleared := FALSE;
						v_currentCleared := FALSE;
						v_flushed := FALSE;
						v_depressurized := FALSE;
						v_cathodeReturned := FALSE;
						v_rinseStarted := FALSE;
						v_rinseSeen := FALSE;
						v_rinseGood := FALSE;
						v_rinseCleared := FALSE;
						v_dryStarted := FALSE;
						v_drySeen := FALSE;
						v_dryGood := FALSE;
						v_dryCleared := FALSE;
						v_releaseVerified := FALSE;
						v_rejectLatched := FALSE;
					END_IF;
				10:
					IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
						v_state := 20;
						v_retained := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 110;
					END_IF;
				20:
					IF ToolInPosition AND NOT ToolHome AND AxisStopped AND GapVerified AND (GapMm >= 0.2) AND (GapMm <= 0.4) THEN
						v_state := 25;
						v_positionVerified := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 120;
					END_IF;
				25:
					IF (FlowLpm >= 7.0) AND (FlowLpm <= 9.0) AND (PressureBar >= 1.5) AND (PressureBar <= 2.5) AND (ConductivityMsCm >= 80.0) AND (ConductivityMsCm <= 150.0) AND (TemperatureC >= 20.0) AND (TemperatureC <= 30.0) THEN
						v_state := 30;
						v_flowEstablished := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 125;
					END_IF;
				30:
					IF UnitBusy THEN
						v_state := 35;
						v_processStarted := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 130;
					END_IF;
				35:
					IF UnitDone AND NOT UnitBusy AND RecordAccepted AND (PulseCount = 1) AND (ChargeC >= 90.0) AND (ChargeC <= 110.0) AND (PeakCurrentA >= 45.0) AND (PeakCurrentA <= 55.0) AND (RecordVoltageV >= 10.0) AND (RecordVoltageV <= 14.0) AND (EnergizedMs >= 1900) AND (EnergizedMs <= 2100) THEN
						v_state := 40;
						v_processSeen := TRUE;
						v_processGood := TRUE;
					ELSIF UnitDone AND NOT UnitBusy THEN
						v_state := 40;
						v_processSeen := TRUE;
						v_rejectLatched := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 135;
					END_IF;
				40:
					IF CurrentOffVerified AND PowerIsolated AND (CurrentA <= 0.1) AND (VoltageV <= 1.0) AND UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
						v_state := 45;
						v_processCleared := TRUE;
						v_currentCleared := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 140;
					END_IF;
				45:
					IF v_elapsedMs >= 1000 THEN
						v_state := 50;
						v_flushed := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 145;
					END_IF;
				50:
					IF DrainVerified AND (FlowLpm <= 0.1) AND (PressureBar <= 0.2) THEN
						v_state := 55;
						v_depressurized := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 150;
					END_IF;
				55:
					IF ToolHome AND NOT ToolInPosition AND AxisStopped THEN
						v_state := 60;
						v_cathodeReturned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 155;
					END_IF;
				60:
					IF WashBusy THEN
						v_state := 65;
						v_rinseStarted := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 160;
					END_IF;
				65:
					IF WashDone AND NOT WashBusy AND WashAccepted AND (EndConductivityUS <= 30.0) THEN
						v_state := 70;
						v_rinseSeen := TRUE;
						v_rinseGood := TRUE;
					ELSIF WashDone AND NOT WashBusy THEN
						v_state := 70;
						v_rinseSeen := TRUE;
						v_rejectLatched := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 165;
					END_IF;
				70:
					IF WashReady AND NOT WashBusy AND NOT WashDone AND NOT WashFluidOn AND (WashPressureBar <= 0.2) THEN
						v_state := 75;
						v_rinseCleared := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 170;
					END_IF;
				75:
					IF WashBusy THEN
						v_state := 80;
						v_dryStarted := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 175;
					END_IF;
				80:
					IF WashDone AND NOT WashBusy AND WashAccepted THEN
						v_state := 85;
						v_drySeen := TRUE;
						v_dryGood := TRUE;
					ELSIF WashDone AND NOT WashBusy THEN
						v_state := 85;
						v_drySeen := TRUE;
						v_rejectLatched := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 180;
					END_IF;
				85:
					IF WashReady AND NOT WashBusy AND NOT WashDone THEN
						v_state := 88;
						v_dryCleared := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 185;
					END_IF;
				88:
					IF CurrentOffVerified AND PowerIsolated AND (CurrentA <= 0.1) AND (VoltageV <= 1.0) AND ToolHome AND NOT ToolInPosition AND AxisStopped AND DrainVerified AND (FlowLpm <= 0.1) AND (PressureBar <= 0.2) AND NOT WashFluidOn AND (WashPressureBar <= 0.2) AND DryVerified THEN
						v_state := 95;
						v_releaseVerified := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 188;
					END_IF;
				95:
					IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
						v_state := 91;
						v_retained := FALSE;
					ELSIF ClampOpen AND NOT ClampClosed AND v_processGood AND v_rinseGood AND v_dryGood AND NOT v_rejectLatched THEN
						v_state := 90;
						v_retained := FALSE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 195;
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
	ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88)) OR ((v_state = 999) AND v_retained AND NOT ClampOpen);
	ClampOpenCmd := (v_state = 95) AND CurrentOffVerified AND PowerIsolated AND (CurrentA <= 0.1) AND (VoltageV <= 1.0) AND ToolHome AND NOT ToolInPosition AND AxisStopped AND DrainVerified AND (FlowLpm <= 0.1) AND (PressureBar <= 0.2) AND NOT WashFluidOn AND (WashPressureBar <= 0.2) AND DryVerified AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND WashReady AND NOT WashBusy AND NOT WashDone AND HandlingPermission;
	InsertCathodeCmd := (v_state = 20) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND PartLocated AND MaterialQualified AND CathodeQualified AND InsulationVerified AND FixtureQualified AND RecipeQualified AND CorrosionCompatible AND AnodeConnected AND GuardLocked AND ExtractionOK AND FilterReady AND ElectrolyteQualified AND CalibrationValid AND CurrentOffVerified AND PowerIsolated AND (CurrentA <= 0.1) AND (VoltageV <= 1.0) AND DrainVerified AND (FlowLpm <= 0.1) AND (PressureBar <= 0.2) AND WashReady AND NOT WashBusy AND NOT WashDone AND NOT WashFluidOn AND (WashPressureBar <= 0.2);
	RetractCathodeCmd := (v_state = 55) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND CurrentOffVerified AND PowerIsolated AND (CurrentA <= 0.1) AND (VoltageV <= 1.0) AND DrainVerified AND (FlowLpm <= 0.1) AND (PressureBar <= 0.2);
	MotionAbort := (v_state = 999);
	ElectrolytePumpCmd := ((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND PartLocated AND MaterialQualified AND CathodeQualified AND InsulationVerified AND FixtureQualified AND RecipeQualified AND CorrosionCompatible AND AnodeConnected AND GuardLocked AND ExtractionOK AND FilterReady AND ElectrolyteQualified AND CalibrationValid AND ToolInPosition AND NOT ToolHome AND AxisStopped AND GapVerified AND (GapMm >= 0.2) AND (GapMm <= 0.4);
	DrainCmd := (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) OR (v_state = 95) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999);
	UnitExecute := (v_state = 30) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND PartLocated AND MaterialQualified AND CathodeQualified AND InsulationVerified AND FixtureQualified AND RecipeQualified AND CorrosionCompatible AND AnodeConnected AND GuardLocked AND ExtractionOK AND FilterReady AND ElectrolyteQualified AND CalibrationValid AND ToolInPosition AND NOT ToolHome AND AxisStopped AND GapVerified AND (GapMm >= 0.2) AND (GapMm <= 0.4) AND (FlowLpm >= 7.0) AND (FlowLpm <= 9.0) AND (PressureBar >= 1.5) AND (PressureBar <= 2.5) AND (ConductivityMsCm >= 80.0) AND (ConductivityMsCm <= 150.0) AND (TemperatureC >= 20.0) AND (TemperatureC <= 30.0) AND CurrentOffVerified AND PowerIsolated AND (CurrentA <= 0.1) AND (VoltageV <= 1.0) AND UnitReady AND NOT UnitBusy AND NOT UnitDone;
	CurrentPermit := (v_state = 35) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND PartLocated AND MaterialQualified AND CathodeQualified AND InsulationVerified AND FixtureQualified AND RecipeQualified AND CorrosionCompatible AND AnodeConnected AND GuardLocked AND ExtractionOK AND FilterReady AND ElectrolyteQualified AND CalibrationValid AND ToolInPosition AND NOT ToolHome AND AxisStopped AND GapVerified AND (GapMm >= 0.2) AND (GapMm <= 0.4) AND (FlowLpm >= 7.0) AND (FlowLpm <= 9.0) AND (PressureBar >= 1.5) AND (PressureBar <= 2.5) AND (ConductivityMsCm >= 80.0) AND (ConductivityMsCm <= 150.0) AND (TemperatureC >= 20.0) AND (TemperatureC <= 30.0) AND PowerReady AND NOT PowerAlarm AND NOT ShortCircuitTrip;
	IsolateRequest := (v_state <> 35) OR (NOT UnitBusy) OR UnitDone;
	UnitAck := (v_state = 40) AND CurrentOffVerified AND PowerIsolated AND (CurrentA <= 0.1) AND (VoltageV <= 1.0);
	UnitAbort := (v_state = 999);
	WashExecute := ((v_state = 60) OR (v_state = 75)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND CurrentOffVerified AND PowerIsolated AND (CurrentA <= 0.1) AND (VoltageV <= 1.0) AND ToolHome AND NOT ToolInPosition AND AxisStopped AND DrainVerified AND (FlowLpm <= 0.1) AND (PressureBar <= 0.2) AND NOT WashFluidOn AND (WashPressureBar <= 0.2) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND WashReady AND NOT WashBusy AND NOT WashDone;
	WashAck := (v_state = 70) OR (v_state = 85);
	WashAbort := (v_state = 999);
	RequestedRecipe := 75;
	WashRequestedRecipe := 75;
	IF (v_state = 60) OR (v_state = 65) OR (v_state = 70) THEN
		WashRequestedStep := 1;
	ELSIF (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 88) THEN
		WashRequestedStep := 2;
	ELSE
		WashRequestedStep := 0;
	END_IF;
	ProcessOK := (v_state = 90);
	ProcessNOK := (v_state = 91);
	Quarantine := v_rejectLatched OR ((v_state = 999) AND v_processStarted);
	UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND CurrentOffVerified AND PowerIsolated AND (CurrentA <= 0.1) AND (VoltageV <= 1.0) AND ToolHome AND NOT ToolInPosition AND AxisStopped AND DrainVerified AND (FlowLpm <= 0.1) AND (PressureBar <= 0.2) AND NOT WashFluidOn AND (WashPressureBar <= 0.2) AND DryVerified AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND WashReady AND NOT WashBusy AND NOT WashDone AND ClampOpen AND NOT ClampClosed AND HandlingPermission;
END_FUNCTION_BLOCK