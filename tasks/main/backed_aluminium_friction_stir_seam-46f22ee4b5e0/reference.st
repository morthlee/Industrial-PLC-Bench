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
		JointPrepared : BOOL;
		MaterialQualified : BOOL;
		ToolQualified : BOOL;
		ProcedureQualified : BOOL;
		BackingSupported : BOOL;
		LateralFixtureQualified : BOOL;
		RunonTabQualified : BOOL;
		RunoffTabQualified : BOOL;
		PathQualified : BOOL;
		GuardLocked : BOOL;
		DriveReady : BOOL;
		DriveAlarm : BOOL;
		ToolHome : BOOL;
		ToolAtStart : BOOL;
		ToolClear : BOOL;
		ToolInMaterial : BOOL;
		ShoulderContact : BOOL;
		AxisStopped : BOOL;
		SpindleStopped : BOOL;
		SpindleAtSpeed : BOOL;
		PathComplete : BOOL;
		OnRunoffTab : BOOL;
		ThermometryValid : BOOL;
		UnitReady : BOOL;
		UnitBusy : BOOL;
		UnitDone : BOOL;
		UnitAlarm : BOOL;
		RecordComplete : BOOL;
		SeamCoverageComplete : BOOL;
		DwellCoverageComplete : BOOL;
		RecordAccepted : BOOL;
		HandlingPermission : BOOL;
		SpindleRPM : REAL;
		AxialForceKN : REAL;
		ToolDepthMm : REAL;
		TravelMm : REAL;
		PartTempC : REAL;
		MinWeldForceKN : REAL;
		MaxWeldForceKN : REAL;
		MinWeldRPM : REAL;
		MaxWeldRPM : REAL;
		PeakRecordedTempC : REAL;
		ResultRecipe : DINT;
		DwellDurationMs : DINT;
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
		ApproachCmd : BOOL;
		SpindlePermit : BOOL;
		PlungePermit : BOOL;
		DwellPermit : BOOL;
		TraversePermit : BOOL;
		WithdrawPermit : BOOL;
		SpindleStopRequest : BOOL;
		MotionAbort : BOOL;
		UnitExecute : BOOL;
		UnitAck : BOOL;
		UnitAbort : BOOL;
		CoolingRequest : BOOL;
		QualityOK : BOOL;
		QualityNOK : BOOL;
		Quarantine : BOOL;
		UnloadPermit : BOOL;
		RequestedRecipe : DINT;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_startEdge : BOOL;
		v_retained : BOOL;
		v_positioned : BOOL;
		v_cycleStarted : BOOL;
		v_speedSeen : BOOL;
		v_plunged : BOOL;
		v_dwelled : BOOL;
		v_traversed : BOOL;
		v_withdrawn : BOOL;
		v_stoppedVerified : BOOL;
		v_recordSeen : BOOL;
		v_processGood : BOOL;
		v_rejectLatched : BOOL;
		v_recordCleared : BOOL;
		v_cooled : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_realValid : BOOL;
		fb_edge : User_RisingEdge;
	END_VAR

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	v_resetGuard := (SafetyOK AND DriveReady AND NOT DriveAlarm AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND ToolHome AND ToolClear AND NOT ToolInMaterial AND NOT ShoulderContact AND (AxialForceKN <= 0.1) AND AxisStopped AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND ThermometryValid AND (PartTempC <= 40.0)) AND (SpindleRPM = SpindleRPM) AND (SpindleRPM <= 3.4028234663852886e38) AND (SpindleRPM >= -3.4028234663852886e38) AND (AxialForceKN = AxialForceKN) AND (AxialForceKN <= 3.4028234663852886e38) AND (AxialForceKN >= -3.4028234663852886e38) AND (ToolDepthMm = ToolDepthMm) AND (ToolDepthMm <= 3.4028234663852886e38) AND (ToolDepthMm >= -3.4028234663852886e38) AND (TravelMm = TravelMm) AND (TravelMm <= 3.4028234663852886e38) AND (TravelMm >= -3.4028234663852886e38) AND (PartTempC = PartTempC) AND (PartTempC <= 3.4028234663852886e38) AND (PartTempC >= -3.4028234663852886e38) AND (MinWeldForceKN = MinWeldForceKN) AND (MinWeldForceKN <= 3.4028234663852886e38) AND (MinWeldForceKN >= -3.4028234663852886e38) AND (MaxWeldForceKN = MaxWeldForceKN) AND (MaxWeldForceKN <= 3.4028234663852886e38) AND (MaxWeldForceKN >= -3.4028234663852886e38) AND (MinWeldRPM = MinWeldRPM) AND (MinWeldRPM <= 3.4028234663852886e38) AND (MinWeldRPM >= -3.4028234663852886e38) AND (MaxWeldRPM = MaxWeldRPM) AND (MaxWeldRPM <= 3.4028234663852886e38) AND (MaxWeldRPM >= -3.4028234663852886e38) AND (PeakRecordedTempC = PeakRecordedTempC) AND (PeakRecordedTempC <= 3.4028234663852886e38) AND (PeakRecordedTempC >= -3.4028234663852886e38);

	v_realValid := (SpindleRPM = SpindleRPM) AND (SpindleRPM <= 3.4028234663852886e38) AND (SpindleRPM >= -3.4028234663852886e38) AND (AxialForceKN = AxialForceKN) AND (AxialForceKN <= 3.4028234663852886e38) AND (AxialForceKN >= -3.4028234663852886e38) AND (ToolDepthMm = ToolDepthMm) AND (ToolDepthMm <= 3.4028234663852886e38) AND (ToolDepthMm >= -3.4028234663852886e38) AND (TravelMm = TravelMm) AND (TravelMm <= 3.4028234663852886e38) AND (TravelMm >= -3.4028234663852886e38) AND (PartTempC = PartTempC) AND (PartTempC <= 3.4028234663852886e38) AND (PartTempC >= -3.4028234663852886e38) AND (MinWeldForceKN = MinWeldForceKN) AND (MinWeldForceKN <= 3.4028234663852886e38) AND (MinWeldForceKN >= -3.4028234663852886e38) AND (MaxWeldForceKN = MaxWeldForceKN) AND (MaxWeldForceKN <= 3.4028234663852886e38) AND (MaxWeldForceKN >= -3.4028234663852886e38) AND (MinWeldRPM = MinWeldRPM) AND (MinWeldRPM <= 3.4028234663852886e38) AND (MinWeldRPM >= -3.4028234663852886e38) AND (MaxWeldRPM = MaxWeldRPM) AND (MaxWeldRPM <= 3.4028234663852886e38) AND (MaxWeldRPM >= -3.4028234663852886e38) AND (PeakRecordedTempC = PeakRecordedTempC) AND (PeakRecordedTempC <= 3.4028234663852886e38) AND (PeakRecordedTempC >= -3.4028234663852886e38);

	IF v_state = 999 THEN
		IF ResetCmd AND v_resetGuard THEN
			v_retained := FALSE;
			v_positioned := FALSE;
			v_cycleStarted := FALSE;
			v_speedSeen := FALSE;
			v_plunged := FALSE;
			v_dwelled := FALSE;
			v_traversed := FALSE;
			v_withdrawn := FALSE;
			v_stoppedVerified := FALSE;
			v_recordSeen := FALSE;
			v_processGood := FALSE;
			v_rejectLatched := FALSE;
			v_recordCleared := FALSE;
			v_cooled := FALSE;
			v_retained := FALSE;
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
		ELSIF NOT ((SpindleRPM = SpindleRPM) AND (SpindleRPM <= 3.4028234663852886e38) AND (SpindleRPM >= -3.4028234663852886e38)) THEN
			v_state := 999;
			v_error := 900;
		ELSIF NOT ((AxialForceKN = AxialForceKN) AND (AxialForceKN <= 3.4028234663852886e38) AND (AxialForceKN >= -3.4028234663852886e38)) THEN
			v_state := 999;
			v_error := 901;
		ELSIF NOT ((ToolDepthMm = ToolDepthMm) AND (ToolDepthMm <= 3.4028234663852886e38) AND (ToolDepthMm >= -3.4028234663852886e38)) THEN
			v_state := 999;
			v_error := 902;
		ELSIF NOT ((TravelMm = TravelMm) AND (TravelMm <= 3.4028234663852886e38) AND (TravelMm >= -3.4028234663852886e38)) THEN
			v_state := 999;
			v_error := 903;
		ELSIF NOT ((PartTempC = PartTempC) AND (PartTempC <= 3.4028234663852886e38) AND (PartTempC >= -3.4028234663852886e38)) THEN
			v_state := 999;
			v_error := 904;
		ELSIF NOT ((MinWeldForceKN = MinWeldForceKN) AND (MinWeldForceKN <= 3.4028234663852886e38) AND (MinWeldForceKN >= -3.4028234663852886e38)) THEN
			v_state := 999;
			v_error := 905;
		ELSIF NOT ((MaxWeldForceKN = MaxWeldForceKN) AND (MaxWeldForceKN <= 3.4028234663852886e38) AND (MaxWeldForceKN >= -3.4028234663852886e38)) THEN
			v_state := 999;
			v_error := 906;
		ELSIF NOT ((MinWeldRPM = MinWeldRPM) AND (MinWeldRPM <= 3.4028234663852886e38) AND (MinWeldRPM >= -3.4028234663852886e38)) THEN
			v_state := 999;
			v_error := 907;
		ELSIF NOT ((MaxWeldRPM = MaxWeldRPM) AND (MaxWeldRPM <= 3.4028234663852886e38) AND (MaxWeldRPM >= -3.4028234663852886e38)) THEN
			v_state := 999;
			v_error := 908;
		ELSIF NOT ((PeakRecordedTempC = PeakRecordedTempC) AND (PeakRecordedTempC <= 3.4028234663852886e38) AND (PeakRecordedTempC >= -3.4028234663852886e38)) THEN
			v_state := 999;
			v_error := 909;
		ELSIF (NOT DriveReady) OR DriveAlarm OR UnitAlarm THEN
			v_state := 999;
			v_error := 5;
		ELSIF ((ClampOpen AND ClampClosed) OR (ToolClear AND (ToolInMaterial OR ShoulderContact)) OR (ToolHome AND NOT ToolClear) OR (SpindleStopped AND SpindleAtSpeed) OR (UnitBusy AND UnitDone)) THEN
			v_state := 999;
			v_error := 6;
		ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND (NOT WorkpiecePresent OR NOT (JointPrepared AND MaterialQualified AND ToolQualified AND ProcedureQualified AND BackingSupported AND LateralFixtureQualified AND RunonTabQualified AND RunoffTabQualified AND PathQualified AND GuardLocked)) THEN
			v_state := 999;
			v_error := 7;
		ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
			v_state := 999;
			v_error := 8;
		ELSIF ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45)) AND NOT (SpindleAtSpeed AND NOT SpindleStopped AND (SpindleRPM >= 1000.0) AND (SpindleRPM <= 1200.0)) THEN
			v_state := 999;
			v_error := 9;
		ELSIF ((v_state = 35) OR (v_state = 40)) AND NOT (ToolInMaterial AND NOT ToolClear AND ShoulderContact AND (ToolDepthMm >= 2.8) AND (ToolDepthMm <= 2.9) AND (AxialForceKN >= 3.0) AND (AxialForceKN <= 4.0)) THEN
			v_state := 999;
			v_error := 10;
		ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35)) AND NOT ToolAtStart THEN
			v_state := 999;
			v_error := 11;
		ELSIF (v_state = 45) AND (NOT OnRunoffTab OR NOT PathComplete) THEN
			v_state := 999;
			v_error := 12;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91)) AND NOT (SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0)) THEN
			v_state := 999;
			v_error := 13;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91)) AND NOT (ToolClear AND NOT ToolInMaterial AND NOT ShoulderContact AND (AxialForceKN <= 0.1)) THEN
			v_state := 999;
			v_error := 14;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 35) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91)) AND NOT AxisStopped THEN
			v_state := 999;
			v_error := 15;
		ELSIF UnitBusy AND ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 55)) THEN
			v_state := 999;
			v_error := 16;
		ELSIF UnitDone AND ((v_state <> 55) AND (v_state <> 60)) THEN
			v_state := 999;
			v_error := 17;
		ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT UnitBusy AND NOT UnitDone THEN
			v_state := 999;
			v_error := 18;
		ELSIF UnitDone AND (NOT RecordComplete OR NOT SeamCoverageComplete OR NOT DwellCoverageComplete OR (ResultRecipe <> 83) OR (MinWeldForceKN > MaxWeldForceKN) OR (MinWeldRPM > MaxWeldRPM)) THEN
			v_state := 999;
			v_error := 19;
		ELSIF ((v_state <> 20) AND (v_state <> 25) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 55) AND (v_state <> 60) AND (v_state <> 999)) AND NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone) THEN
			v_state := 999;
			v_error := 20;
		ELSIF NOT ThermometryValid THEN
			v_state := 999;
			v_error := 21;
		ELSIF (SpindleRPM < 0.0) OR (SpindleRPM > 1500.0) OR (AxialForceKN < 0.0) OR (AxialForceKN > 5.0) OR (ToolDepthMm < 0.0) OR (ToolDepthMm > 3.5) OR (TravelMm < 0.0) OR (TravelMm > 65.0) OR (PartTempC < 0.0) OR (PartTempC > 600.0) OR (MinWeldForceKN < 0.0) OR (MinWeldForceKN > 5.0) OR (MaxWeldForceKN < 0.0) OR (MaxWeldForceKN > 5.0) OR (MinWeldRPM < 0.0) OR (MinWeldRPM > 1500.0) OR (MaxWeldRPM < 0.0) OR (MaxWeldRPM > 1500.0) OR (PeakRecordedTempC < 0.0) OR (PeakRecordedTempC > 600.0) OR (DwellDurationMs < 0) OR (DwellDurationMs > 10000) THEN
			v_state := 999;
			v_error := 22;
		ELSE
			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND JointPrepared AND MaterialQualified AND ToolQualified AND ProcedureQualified AND BackingSupported AND LateralFixtureQualified AND RunonTabQualified AND RunoffTabQualified AND PathQualified AND GuardLocked AND ClampOpen AND NOT ClampClosed AND ToolHome AND ToolClear AND NOT ToolInMaterial AND NOT ShoulderContact AND (AxialForceKN <= 0.1) AND AxisStopped AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND ThermometryValid AND (PartTempC <= 40.0) THEN
						v_state := 10;
						v_retained := FALSE;
						v_positioned := FALSE;
						v_cycleStarted := FALSE;
						v_speedSeen := FALSE;
						v_plunged := FALSE;
						v_dwelled := FALSE;
						v_traversed := FALSE;
						v_withdrawn := FALSE;
						v_stoppedVerified := FALSE;
						v_recordSeen := FALSE;
						v_processGood := FALSE;
						v_rejectLatched := FALSE;
						v_recordCleared := FALSE;
						v_cooled := FALSE;
					END_IF;
				10:
					IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
						v_state := 15;
						v_retained := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 110;
					END_IF;
				15:
					IF ToolAtStart AND AxisStopped THEN
						v_state := 20;
						v_positioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 115;
					END_IF;
				20:
					IF UnitBusy THEN
						v_state := 25;
						v_cycleStarted := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 120;
					END_IF;
				25:
					IF SpindleAtSpeed AND NOT SpindleStopped AND (SpindleRPM >= 1000.0) AND (SpindleRPM <= 1200.0) THEN
						v_state := 30;
						v_speedSeen := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 125;
					END_IF;
				30:
					IF ToolInMaterial AND NOT ToolClear AND ShoulderContact AND (ToolDepthMm >= 2.8) AND (ToolDepthMm <= 2.9) AND (AxialForceKN >= 3.0) AND (AxialForceKN <= 4.0) AND AxisStopped THEN
						v_state := 35;
						v_plunged := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 130;
					END_IF;
				35:
					IF v_elapsedMs >= 1000 THEN
						v_state := 40;
						v_dwelled := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 135;
					END_IF;
				40:
					IF PathComplete AND OnRunoffTab AND (TravelMm >= 60.0) AND (TravelMm <= 60.5) AND AxisStopped THEN
						v_state := 45;
						v_traversed := TRUE;
					ELSIF v_elapsedMs >= 20000 THEN
						v_state := 999;
						v_error := 140;
					END_IF;
				45:
					IF ToolHome AND ToolClear AND NOT ToolInMaterial AND NOT ShoulderContact AND (AxialForceKN <= 0.1) AND AxisStopped THEN
						v_state := 50;
						v_withdrawn := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 145;
					END_IF;
				50:
					IF SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND AxisStopped THEN
						v_state := 55;
						v_stoppedVerified := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 150;
					END_IF;
				55:
					IF UnitDone AND NOT UnitBusy AND RecordAccepted AND (MinWeldForceKN >= 3.0) AND (MaxWeldForceKN <= 4.0) AND (MinWeldRPM >= 1000.0) AND (MaxWeldRPM <= 1200.0) AND (PeakRecordedTempC <= 520.0) AND (DwellDurationMs >= 1000) AND (DwellDurationMs <= 2000) THEN
						v_state := 60;
						v_recordSeen := TRUE;
						v_processGood := TRUE;
					ELSIF UnitDone AND NOT UnitBusy THEN
						v_state := 60;
						v_recordSeen := TRUE;
						v_rejectLatched := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 155;
					END_IF;
				60:
					IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
						v_state := 65;
						v_recordCleared := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 160;
					END_IF;
				65:
					IF ThermometryValid AND (PartTempC <= 40.0) THEN
						v_state := 70;
						v_cooled := TRUE;
					ELSIF v_elapsedMs >= 20000 THEN
						v_state := 999;
						v_error := 165;
					END_IF;
				70:
					IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
						v_state := 91;
						v_retained := FALSE;
					ELSIF ClampOpen AND NOT ClampClosed AND v_processGood AND NOT v_rejectLatched THEN
						v_state := 90;
						v_retained := FALSE;
					ELSIF v_elapsedMs >= 5000 THEN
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
	ClampCloseCmd := ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) OR ((v_state = 999) AND v_retained AND NOT ClampOpen);
	ClampOpenCmd := (v_state = 70) AND ToolHome AND ToolClear AND NOT ToolInMaterial AND NOT ShoulderContact AND (AxialForceKN <= 0.1) AND AxisStopped AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND ThermometryValid AND (PartTempC <= 40.0) AND HandlingPermission;
	ApproachCmd := (v_state = 15) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND JointPrepared AND MaterialQualified AND ToolQualified AND ProcedureQualified AND BackingSupported AND LateralFixtureQualified AND RunonTabQualified AND RunoffTabQualified AND PathQualified AND GuardLocked AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND ToolClear AND NOT ToolInMaterial AND NOT ShoulderContact AND (AxialForceKN <= 0.1) AND UnitReady AND NOT UnitBusy AND NOT UnitDone;
	SpindlePermit := ((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45)) AND UnitBusy AND NOT UnitDone AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND JointPrepared AND MaterialQualified AND ToolQualified AND ProcedureQualified AND BackingSupported AND LateralFixtureQualified AND RunonTabQualified AND RunoffTabQualified AND PathQualified AND GuardLocked;
	PlungePermit := (v_state = 30) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND JointPrepared AND MaterialQualified AND ToolQualified AND ProcedureQualified AND BackingSupported AND LateralFixtureQualified AND RunonTabQualified AND RunoffTabQualified AND PathQualified AND GuardLocked AND SpindleAtSpeed AND NOT SpindleStopped AND (SpindleRPM >= 1000.0) AND (SpindleRPM <= 1200.0) AND UnitBusy AND NOT UnitDone AND ToolAtStart;
	DwellPermit := (v_state = 35) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND JointPrepared AND MaterialQualified AND ToolQualified AND ProcedureQualified AND BackingSupported AND LateralFixtureQualified AND RunonTabQualified AND RunoffTabQualified AND PathQualified AND GuardLocked AND SpindleAtSpeed AND NOT SpindleStopped AND (SpindleRPM >= 1000.0) AND (SpindleRPM <= 1200.0) AND ToolInMaterial AND NOT ToolClear AND ShoulderContact AND (ToolDepthMm >= 2.8) AND (ToolDepthMm <= 2.9) AND (AxialForceKN >= 3.0) AND (AxialForceKN <= 4.0) AND AxisStopped AND UnitBusy AND NOT UnitDone;
	TraversePermit := (v_state = 40) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND JointPrepared AND MaterialQualified AND ToolQualified AND ProcedureQualified AND BackingSupported AND LateralFixtureQualified AND RunonTabQualified AND RunoffTabQualified AND PathQualified AND GuardLocked AND SpindleAtSpeed AND NOT SpindleStopped AND (SpindleRPM >= 1000.0) AND (SpindleRPM <= 1200.0) AND ToolInMaterial AND NOT ToolClear AND ShoulderContact AND (ToolDepthMm >= 2.8) AND (ToolDepthMm <= 2.9) AND (AxialForceKN >= 3.0) AND (AxialForceKN <= 4.0) AND UnitBusy AND NOT UnitDone;
	WithdrawPermit := (v_state = 45) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND JointPrepared AND MaterialQualified AND ToolQualified AND ProcedureQualified AND BackingSupported AND LateralFixtureQualified AND RunonTabQualified AND RunoffTabQualified AND PathQualified AND GuardLocked AND SpindleAtSpeed AND NOT SpindleStopped AND (SpindleRPM >= 1000.0) AND (SpindleRPM <= 1200.0) AND OnRunoffTab AND PathComplete AND UnitBusy AND NOT UnitDone;
	SpindleStopRequest := ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999));
	MotionAbort := (v_state = 999);
	UnitExecute := (v_state = 20) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND JointPrepared AND MaterialQualified AND ToolQualified AND ProcedureQualified AND BackingSupported AND LateralFixtureQualified AND RunonTabQualified AND RunoffTabQualified AND PathQualified AND GuardLocked AND ToolAtStart AND ToolClear AND NOT ToolInMaterial AND NOT ShoulderContact AND (AxialForceKN <= 0.1) AND AxisStopped AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND UnitReady AND NOT UnitBusy AND NOT UnitDone;
	UnitAck := (v_state = 60);
	UnitAbort := (v_state = 999);
	RequestedRecipe := 83;
	CoolingRequest := ((v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 90) OR (v_state = 91));
	QualityOK := (v_state = 90);
	QualityNOK := (v_state = 91);
	Quarantine := v_rejectLatched OR ((v_state = 999) AND v_cycleStarted);
	UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND ClampOpen AND NOT ClampClosed AND ToolHome AND ToolClear AND NOT ToolInMaterial AND NOT ShoulderContact AND (AxialForceKN <= 0.1) AND AxisStopped AND SpindleStopped AND NOT SpindleAtSpeed AND (SpindleRPM <= 1.0) AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND ThermometryValid AND (PartTempC <= 40.0) AND HandlingPermission;

END_FUNCTION_BLOCK