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
		AirOK : BOOL;
		ClampClosed : BOOL;
		ClampOpen : BOOL;
		ShaftPrepared : BOOL;
		BearingMatched : BOOL;
		ToolingQualified : BOOL;
		HeaterReady : BOOL;
		HeaterBusy : BOOL;
		HeaterDone : BOOL;
		HeaterAlarm : BOOL;
		HeatingActive : BOOL;
		DemagComplete : BOOL;
		YokeClosed : BOOL;
		YokeOpen : BOOL;
		BearingOnHeater : BOOL;
		TransferReady : BOOL;
		TransferBusy : BOOL;
		TransferDone : BOOL;
		TransferAlarm : BOOL;
		TransferParked : BOOL;
		TransferAtShaft : BOOL;
		BearingHeld : BOOL;
		GripperOpen : BOOL;
		AxisHome : BOOL;
		AxisAtSeat : BOOL;
		AxisStopped : BOOL;
		DriveReady : BOOL;
		DriveAlarm : BOOL;
		FitLocked : BOOL;
		BearingTempC : REAL;
		InsertionMm : REAL;
		ForceN : REAL;
		ShoulderGapMm : REAL;
		HeaterRecipe : DINT;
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
		HeatExecute : BOOL;
		HeaterAck : BOOL;
		YokeOpenCmd : BOOL;
		TransferExecute : BOOL;
		TransferAck : BOOL;
		InsertCmd : BOOL;
		AxialHoldCmd : BOOL;
		UnloadCmd : BOOL;
		GripperOpenCmd : BOOL;
		RetractCmd : BOOL;
		HeaterAbort : BOOL;
		TransferAbort : BOOL;
		AxisAbort : BOOL;
		Quarantine : BOOL;
		QualityOK : BOOL;
		QualityNOK : BOOL;
		HeatRequest : DINT;
		TransferTarget : DINT;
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
		v_faultCode : DINT;
		v_faultActive : BOOL;
		v_heatStarted : BOOL;
		v_heatingSeen : BOOL;
		v_heatQualified : BOOL;
		v_transferred : BOOL;
		v_seated : BOOL;
		v_seatQualified : BOOL;
		v_heldCooled : BOOL;
		v_unloaded : BOOL;
		v_released : BOOL;
		v_returned : BOOL;
		v_rejectLatched : BOOL;
		fb_edge : User_RisingEdge;
	END_VAR

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_faultActive := FALSE;
	v_faultCode := 0;

	IF v_state = 999 THEN
		v_resetGuard := (SafetyOK AND AirOK AND DriveReady AND NOT DriveAlarm AND NOT HeaterAlarm AND NOT TransferAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND TransferParked AND GripperOpen AND NOT BearingHeld AND (BearingTempC <= 40.0) AND AxisHome AND NOT AxisAtSeat AND AxisStopped AND (ForceN <= 5.0) AND HeaterReady AND NOT HeaterBusy AND NOT HeaterDone AND NOT HeatingActive AND TransferReady AND NOT TransferBusy AND NOT TransferDone) AND (NOT (NOT (BearingTempC = BearingTempC) OR (BearingTempC > 3.4028234663852886E38) OR (BearingTempC < -3.4028234663852886E38))) AND (NOT (NOT (InsertionMm = InsertionMm) OR (InsertionMm > 3.4028234663852886E38) OR (InsertionMm < -3.4028234663852886E38))) AND (NOT (NOT (ForceN = ForceN) OR (ForceN > 3.4028234663852886E38) OR (ForceN < -3.4028234663852886E38))) AND (NOT (NOT (ShoulderGapMm = ShoulderGapMm) OR (ShoulderGapMm > 3.4028234663852886E38) OR (ShoulderGapMm < -3.4028234663852886E38)));
		IF ResetCmd AND v_resetGuard THEN
			v_heatStarted := FALSE;
			v_heatingSeen := FALSE;
			v_heatQualified := FALSE;
			v_transferred := FALSE;
			v_seated := FALSE;
			v_seatQualified := FALSE;
			v_heldCooled := FALSE;
			v_unloaded := FALSE;
			v_released := FALSE;
			v_returned := FALSE;
			v_rejectLatched := FALSE;
			v_state := 0;
			v_error := 0;
		END_IF;
	ELSE
		IF NOT SafetyOK THEN
			v_faultCode := 1;
			v_faultActive := TRUE;
		ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
			v_faultCode := 2;
			v_faultActive := TRUE;
		ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
			v_faultCode := 3;
			v_faultActive := TRUE;
		ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
			v_faultCode := 4;
			v_faultActive := TRUE;
		ELSIF NOT (BearingTempC = BearingTempC) OR (BearingTempC > 3.4028234663852886E38) OR (BearingTempC < -3.4028234663852886E38) THEN
			v_faultCode := 900;
			v_faultActive := TRUE;
		ELSIF NOT (InsertionMm = InsertionMm) OR (InsertionMm > 3.4028234663852886E38) OR (InsertionMm < -3.4028234663852886E38) THEN
			v_faultCode := 901;
			v_faultActive := TRUE;
		ELSIF NOT (ForceN = ForceN) OR (ForceN > 3.4028234663852886E38) OR (ForceN < -3.4028234663852886E38) THEN
			v_faultCode := 902;
			v_faultActive := TRUE;
		ELSIF NOT (ShoulderGapMm = ShoulderGapMm) OR (ShoulderGapMm > 3.4028234663852886E38) OR (ShoulderGapMm < -3.4028234663852886E38) THEN
			v_faultCode := 903;
			v_faultActive := TRUE;
		ELSIF (NOT AirOK) OR (NOT DriveReady) OR DriveAlarm OR HeaterAlarm OR TransferAlarm THEN
			v_faultCode := 5;
			v_faultActive := TRUE;
		ELSIF (ClampClosed AND ClampOpen) OR (AxisHome AND AxisAtSeat) OR (YokeClosed AND YokeOpen) OR (TransferParked AND TransferAtShaft) OR (BearingHeld AND GripperOpen) THEN
			v_faultCode := 6;
			v_faultActive := TRUE;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 76) OR (v_state = 77) OR (v_state = 80)) AND ((NOT WorkpiecePresent) OR (NOT (ShaftPrepared AND BearingMatched AND ToolingQualified))) THEN
			v_faultCode := 7;
			v_faultActive := TRUE;
		ELSIF ((v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 76) OR (v_state = 77)) AND (NOT ClampClosed) THEN
			v_faultCode := 8;
			v_faultActive := TRUE;
		ELSIF (BearingTempC < 0.0) OR (BearingTempC > 115.0) OR (InsertionMm < 0.0) OR (InsertionMm > 21.0) OR (ForceN < 0.0) OR (ForceN > 150.0) OR (ShoulderGapMm < 0.0) OR (ShoulderGapMm > 1.0) THEN
			v_faultCode := 9;
			v_faultActive := TRUE;
		ELSIF HeatingActive AND ((v_state <> 20) AND (v_state <> 21)) THEN
			v_faultCode := 10;
			v_faultActive := TRUE;
		ELSIF ((v_state = 20) OR (v_state = 21) OR (v_state = 22)) AND ((NOT YokeClosed) OR (NOT BearingOnHeater) OR (NOT TransferParked) OR (NOT (AxisHome AND NOT AxisAtSeat AND AxisStopped AND (ForceN <= 5.0)))) THEN
			v_faultCode := 11;
			v_faultActive := TRUE;
		ELSIF HeaterBusy AND HeaterDone THEN
			v_faultCode := 12;
			v_faultActive := TRUE;
		ELSIF HeaterBusy AND ((v_state <> 20) AND (v_state <> 21) AND (v_state <> 22)) THEN
			v_faultCode := 13;
			v_faultActive := TRUE;
		ELSIF HeaterDone AND ((v_state <> 21) AND (v_state <> 22)) THEN
			v_faultCode := 14;
			v_faultActive := TRUE;
		ELSIF (v_state = 21) AND (NOT HeaterBusy) AND (NOT HeaterDone) THEN
			v_faultCode := 15;
			v_faultActive := TRUE;
		ELSIF ((v_state = 21) OR (v_state = 22)) AND HeaterDone AND (HeaterRecipe <> 9) THEN
			v_faultCode := 16;
			v_faultActive := TRUE;
		ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 40)) AND ((NOT DemagComplete) OR (BearingTempC < 80.0) OR (NOT (HeaterReady AND NOT HeaterBusy AND NOT HeaterDone AND NOT HeatingActive))) THEN
			v_faultCode := 17;
			v_faultActive := TRUE;
		ELSIF ((v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 76) OR (v_state = 77) OR (v_state = 80)) AND (NOT YokeOpen) THEN
			v_faultCode := 18;
			v_faultActive := TRUE;
		ELSIF TransferBusy AND TransferDone THEN
			v_faultCode := 19;
			v_faultActive := TRUE;
		ELSIF TransferBusy AND ((v_state <> 30) AND (v_state <> 31) AND (v_state <> 32) AND (v_state <> 75) AND (v_state <> 76) AND (v_state <> 77)) THEN
			v_faultCode := 20;
			v_faultActive := TRUE;
		ELSIF TransferDone AND ((v_state <> 31) AND (v_state <> 32) AND (v_state <> 76) AND (v_state <> 77)) THEN
			v_faultCode := 21;
			v_faultActive := TRUE;
		ELSIF ((v_state = 31) OR (v_state = 76)) AND (NOT TransferBusy) AND (NOT TransferDone) THEN
			v_faultCode := 22;
			v_faultActive := TRUE;
		ELSIF ((v_state = 32) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND (NOT (TransferAtShaft AND NOT TransferParked AND TransferReady AND NOT TransferBusy AND NOT TransferDone)) AND (v_state <> 32) AND (v_state <> 75) THEN
			v_faultCode := 23;
			v_faultActive := TRUE;
		ELSIF ((v_state = 32) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND ((NOT BearingHeld) OR GripperOpen) THEN
			v_faultCode := 24;
			v_faultActive := TRUE;
		ELSIF (v_state = 50) AND ((NOT AxisAtSeat) OR (ForceN < 20.0)) THEN
			v_faultCode := 25;
			v_faultActive := TRUE;
		ELSIF ((v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 76) OR (v_state = 77) OR (v_state = 80)) AND ((NOT FitLocked) OR (BearingTempC > 45.0)) THEN
			v_faultCode := 26;
			v_faultActive := TRUE;
		ELSIF ((v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 76) OR (v_state = 77) OR (v_state = 80)) AND (ForceN > 5.0) THEN
			v_faultCode := 27;
			v_faultActive := TRUE;
		ELSIF ((v_state = 75) OR (v_state = 76) OR (v_state = 77) OR (v_state = 80)) AND ((NOT (AxisHome AND NOT AxisAtSeat AND AxisStopped AND (ForceN <= 5.0))) OR (NOT GripperOpen) OR BearingHeld) THEN
			v_faultCode := 28;
			v_faultActive := TRUE;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND ((NOT TransferParked) OR (NOT (TransferReady AND NOT TransferBusy AND NOT TransferDone)) OR (NOT (AxisHome AND NOT AxisAtSeat AND AxisStopped AND (ForceN <= 5.0)))) THEN
			v_faultCode := 29;
			v_faultActive := TRUE;
		ELSIF ((v_state <> 20) AND (v_state <> 21) AND (v_state <> 22) AND (v_state <> 999)) AND (NOT (HeaterReady AND NOT HeaterBusy AND NOT HeaterDone AND NOT HeatingActive)) THEN
			v_faultCode := 30;
			v_faultActive := TRUE;
		END_IF;

		IF v_faultActive THEN
			v_state := 999;
			v_error := v_faultCode;
		ELSE
			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND BearingOnHeater AND YokeClosed AND NOT YokeOpen AND TransferParked AND GripperOpen AND NOT BearingHeld AND (BearingTempC <= 40.0) AND HeaterReady AND NOT HeaterBusy AND NOT HeaterDone AND NOT HeatingActive AND TransferReady AND NOT TransferBusy AND NOT TransferDone AND AxisHome AND NOT AxisAtSeat AND AxisStopped AND (ForceN <= 5.0) AND ShaftPrepared AND BearingMatched AND ToolingQualified THEN
						v_state := 10;
						v_heatStarted := FALSE;
						v_heatingSeen := FALSE;
						v_heatQualified := FALSE;
						v_transferred := FALSE;
						v_seated := FALSE;
						v_seatQualified := FALSE;
						v_heldCooled := FALSE;
						v_unloaded := FALSE;
						v_released := FALSE;
						v_returned := FALSE;
						v_rejectLatched := FALSE;
					END_IF;
				10:
					IF ClampClosed THEN
						v_state := 20;
					ELSIF v_elapsedMs >= 8000 THEN
						v_state := 999;
						v_error := 110;
					END_IF;
				20:
					IF HeaterBusy THEN
						v_state := 21;
						v_heatStarted := TRUE;
					ELSIF v_elapsedMs >= 8000 THEN
						v_state := 999;
						v_error := 120;
					END_IF;
				21:
					IF HeatingActive AND NOT v_heatingSeen THEN
						v_heatingSeen := TRUE;
					ELSIF HeaterDone AND NOT HeaterBusy AND NOT HeatingActive AND DemagComplete AND v_heatingSeen AND (BearingTempC >= 90.0) AND (BearingTempC <= 110.0) THEN
						v_state := 22;
						v_heatQualified := TRUE;
					ELSIF v_elapsedMs >= 8000 THEN
						v_state := 999;
						v_error := 121;
					END_IF;
				22:
					IF HeaterReady AND NOT HeaterBusy AND NOT HeaterDone AND NOT HeatingActive AND DemagComplete THEN
						v_state := 25;
					ELSIF v_elapsedMs >= 8000 THEN
						v_state := 999;
						v_error := 122;
					END_IF;
				25:
					IF YokeOpen AND NOT YokeClosed THEN
						v_state := 30;
					ELSIF v_elapsedMs >= 8000 THEN
						v_state := 999;
						v_error := 125;
					END_IF;
				30:
					IF TransferBusy THEN
						v_state := 31;
					ELSIF v_elapsedMs >= 8000 THEN
						v_state := 999;
						v_error := 130;
					END_IF;
				31:
					IF TransferDone AND NOT TransferBusy AND TransferAtShaft AND NOT TransferParked AND BearingHeld AND NOT GripperOpen THEN
						v_state := 32;
						v_transferred := TRUE;
					ELSIF v_elapsedMs >= 8000 THEN
						v_state := 999;
						v_error := 131;
					END_IF;
				32:
					IF TransferReady AND NOT TransferBusy AND NOT TransferDone THEN
						v_state := 40;
					ELSIF v_elapsedMs >= 8000 THEN
						v_state := 999;
						v_error := 132;
					END_IF;
				40:
					IF AxisAtSeat AND AxisStopped AND (InsertionMm >= 19.8) AND (InsertionMm <= 20.2) AND (ShoulderGapMm <= 0.03) AND (ForceN >= 20.0) AND (ForceN <= 120.0) THEN
						v_state := 50;
						v_seated := TRUE;
						v_seatQualified := TRUE;
					ELSIF AxisAtSeat AND AxisStopped THEN
						v_state := 50;
						v_seated := TRUE;
						v_rejectLatched := TRUE;
					ELSIF v_elapsedMs >= 8000 THEN
						v_state := 999;
						v_error := 140;
					END_IF;
				50:
					IF v_elapsedMs >= 5000 AND (BearingTempC <= 45.0) AND FitLocked THEN
						v_state := 60;
						v_heldCooled := TRUE;
					ELSIF v_elapsedMs >= 8000 THEN
						v_state := 999;
						v_error := 150;
					END_IF;
				60:
					IF ForceN <= 5.0 THEN
						v_state := 65;
						v_unloaded := TRUE;
					ELSIF v_elapsedMs >= 8000 THEN
						v_state := 999;
						v_error := 160;
					END_IF;
				65:
					IF GripperOpen AND NOT BearingHeld THEN
						v_state := 70;
						v_released := TRUE;
					ELSIF v_elapsedMs >= 8000 THEN
						v_state := 999;
						v_error := 165;
					END_IF;
				70:
					IF AxisHome AND NOT AxisAtSeat AND AxisStopped AND (ForceN <= 5.0) THEN
						v_state := 75;
					ELSIF v_elapsedMs >= 8000 THEN
						v_state := 999;
						v_error := 170;
					END_IF;
				75:
					IF TransferBusy THEN
						v_state := 76;
					ELSIF v_elapsedMs >= 8000 THEN
						v_state := 999;
						v_error := 175;
					END_IF;
				76:
					IF TransferDone AND NOT TransferBusy AND TransferParked AND NOT TransferAtShaft THEN
						v_state := 77;
						v_returned := TRUE;
					ELSIF v_elapsedMs >= 8000 THEN
						v_state := 999;
						v_error := 176;
					END_IF;
				77:
					IF TransferReady AND NOT TransferBusy AND NOT TransferDone THEN
						v_state := 80;
					ELSIF v_elapsedMs >= 8000 THEN
						v_state := 999;
						v_error := 177;
					END_IF;
				80:
					IF ClampOpen AND v_rejectLatched THEN
						v_state := 91;
					ELSIF ClampOpen AND v_seatQualified AND NOT v_rejectLatched THEN
						v_state := 90;
					ELSIF v_elapsedMs >= 8000 THEN
						v_state := 999;
						v_error := 180;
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
	ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 21) OR (v_state = 22) OR (v_state = 25) OR (v_state = 30) OR (v_state = 31) OR (v_state = 32) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 76) OR (v_state = 77));
	ClampOpenCmd := (v_state = 80) AND v_returned AND TransferParked AND AxisHome AND NOT AxisAtSeat AND AxisStopped AND (ForceN <= 5.0) AND HeaterReady AND NOT HeaterBusy AND NOT HeaterDone AND NOT HeatingActive AND TransferReady AND NOT TransferBusy AND NOT TransferDone AND (BearingTempC <= 45.0) AND FitLocked;
	HeatExecute := (v_state = 20) AND ClampClosed AND BearingOnHeater AND YokeClosed AND NOT YokeOpen AND TransferParked AND AxisHome AND NOT AxisAtSeat AND AxisStopped AND (ForceN <= 5.0);
	HeaterAck := (v_state = 22) AND NOT HeatingActive AND DemagComplete;
	YokeOpenCmd := (v_state = 25) AND HeaterReady AND NOT HeaterBusy AND NOT HeaterDone AND NOT HeatingActive AND DemagComplete;
	TransferExecute := ((v_state = 30) OR (v_state = 75)) AND AxisHome AND NOT AxisAtSeat AND AxisStopped AND (ForceN <= 5.0) AND ClampClosed AND WorkpiecePresent AND YokeOpen AND HeaterReady AND NOT HeaterBusy AND NOT HeaterDone AND NOT HeatingActive AND ((v_state = 75) OR (DemagComplete AND (BearingTempC >= 80.0)));
	TransferAck := ((v_state = 32) OR (v_state = 77));
	InsertCmd := (v_state = 40) AND TransferAtShaft AND NOT TransferParked AND TransferReady AND NOT TransferBusy AND NOT TransferDone AND BearingHeld AND NOT GripperOpen AND (BearingTempC >= 80.0) AND DemagComplete;
	AxialHoldCmd := (v_state = 50);
	UnloadCmd := (v_state = 60) AND FitLocked AND (BearingTempC <= 45.0);
	GripperOpenCmd := ((v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 76) OR (v_state = 77) OR (v_state = 80)) AND v_heldCooled AND v_unloaded AND FitLocked;
	RetractCmd := (v_state = 70) AND GripperOpen AND NOT BearingHeld AND (ForceN <= 5.0);
	HeaterAbort := (v_state = 999);
	TransferAbort := (v_state = 999);
	AxisAbort := (v_state = 999);
	Quarantine := v_rejectLatched OR ((v_state = 999) AND v_heatStarted);
	QualityOK := (v_state = 90);
	QualityNOK := (v_state = 91);
	HeatRequest := 9;
	IF (v_state = 75) OR (v_state = 76) OR (v_state = 77) THEN
		TransferTarget := 1;
	ELSE
		TransferTarget := 2;
	END_IF;
END_FUNCTION_BLOCK