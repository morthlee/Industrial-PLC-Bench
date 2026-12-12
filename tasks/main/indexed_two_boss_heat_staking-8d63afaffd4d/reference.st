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
		ToolHome : BOOL;
		ToolContact : BOOL;
		FormEnd : BOOL;
		AxisStopped : BOOL;
		DriveReady : BOOL;
		DriveAlarm : BOOL;
		TemperatureValid : BOOL;
		HeatingActive : BOOL;
		CoolFlow : BOOL;
		PartSolidified : BOOL;
		MaterialQualified : BOOL;
		StackSeated : BOOL;
		ToolTempC : REAL;
		ForceN : REAL;
		FormTravelMm : REAL;
		IndexReady : BOOL;
		IndexBusy : BOOL;
		IndexDone : BOOL;
		IndexAlarm : BOOL;
		IndexLocked : BOOL;
		IndexAtA : BOOL;
		IndexAtB : BOOL;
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
		HeatEnable : BOOL;
		ApproachCmd : BOOL;
		FormAdvanceCmd : BOOL;
		ForceHoldCmd : BOOL;
		CoolAirCmd : BOOL;
		ToolReturnCmd : BOOL;
		AbortCmd : BOOL;
		Quarantine : BOOL;
		QualityOK : BOOL;
		QualityNOK : BOOL;
		IndexExecute : BOOL;
		IndexAck : BOOL;
		IndexAbort : BOOL;
		IndexTarget : DINT;
		BossRequest : DINT;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_heatStarted : BOOL;
		v_formed : BOOL;
		v_dwelled : BOOL;
		v_cooled : BOOL;
		v_unloaded : BOOL;
		v_stakeQualified : BOOL;
		v_rejectLatched : BOOL;
		v_secondBoss : BOOL;
		v_firstStakeQualified : BOOL;
		v_secondStakeQualified : BOOL;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		fb_edge : User_RiseEdge;
	END_VAR

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	IF v_state = 999 THEN
		v_resetGuard := (SafetyOK AND AirOK AND DriveReady AND NOT DriveAlarm AND TemperatureValid AND (ToolTempC >= 0.0) AND (ToolTempC <= 70.0) AND NOT HeatingActive AND NOT CoolFlow AND ToolHome AND AxisStopped AND (ForceN <= 5.0) AND ClampOpen AND NOT ClampClosed AND NOT WorkpiecePresent AND NOT IndexAlarm AND IndexReady AND IndexLocked AND NOT IndexBusy AND NOT IndexDone AND IndexAtA AND NOT IndexAtB) AND (ToolTempC = ToolTempC) AND (ToolTempC <= 3.4028234663852886e38) AND (ToolTempC >= -3.4028234663852886e38) AND (ForceN = ForceN) AND (ForceN <= 3.4028234663852886e38) AND (ForceN >= -3.4028234663852886e38) AND (FormTravelMm = FormTravelMm) AND (FormTravelMm <= 3.4028234663852886e38) AND (FormTravelMm >= -3.4028234663852886e38);
		IF ResetCmd AND v_resetGuard THEN
			v_heatStarted := FALSE;
			v_formed := FALSE;
			v_dwelled := FALSE;
			v_cooled := FALSE;
			v_unloaded := FALSE;
			v_stakeQualified := FALSE;
			v_rejectLatched := FALSE;
			v_secondBoss := FALSE;
			v_firstStakeQualified := FALSE;
			v_secondStakeQualified := FALSE;
			v_error := 0;
			v_state := 0;
		END_IF;
	ELSIF NOT SafetyOK THEN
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
	ELSIF NOT (ToolTempC = ToolTempC) OR NOT (ToolTempC <= 3.4028234663852886e38) OR NOT (ToolTempC >= -3.4028234663852886e38) THEN
		v_state := 999;
		v_error := 900;
	ELSIF NOT (ForceN = ForceN) OR NOT (ForceN <= 3.4028234663852886e38) OR NOT (ForceN >= -3.4028234663852886e38) THEN
		v_state := 999;
		v_error := 901;
	ELSIF NOT (FormTravelMm = FormTravelMm) OR NOT (FormTravelMm <= 3.4028234663852886e38) OR NOT (FormTravelMm >= -3.4028234663852886e38) THEN
		v_state := 999;
		v_error := 902;
	ELSIF NOT AirOK OR NOT DriveReady OR DriveAlarm THEN
		v_state := 999;
		v_error := 5;
	ELSIF ClampClosed AND ClampOpen THEN
		v_state := 999;
		v_error := 6;
	ELSIF ToolHome AND (ToolContact OR FormEnd) THEN
		v_state := 999;
		v_error := 7;
	ELSIF NOT TemperatureValid OR (ToolTempC < 0.0) OR (ToolTempC > 250.0) THEN
		v_state := 999;
		v_error := 8;
	ELSIF (ForceN < 0.0) OR (ForceN > 150.0) OR (FormTravelMm < 0.0) OR (FormTravelMm > 2.5) THEN
		v_state := 999;
		v_error := 9;
	ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75)) AND (NOT WorkpiecePresent OR NOT StackSeated) THEN
		v_state := 999;
		v_error := 10;
	ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75)) AND NOT ClampClosed THEN
		v_state := 999;
		v_error := 11;
	ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35)) AND NOT MaterialQualified THEN
		v_state := 999;
		v_error := 12;
	ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 75) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND NOT ToolHome THEN
		v_state := 999;
		v_error := 13;
	ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 35)) AND NOT (TemperatureValid AND (ToolTempC >= 200.0) AND (ToolTempC <= 220.0)) THEN
		v_state := 999;
		v_error := 14;
	ELSIF ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND NOT ToolContact THEN
		v_state := 999;
		v_error := 15;
	ELSIF ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50)) AND NOT ((ForceN >= 80.0) AND (ForceN <= 120.0)) THEN
		v_state := 999;
		v_error := 16;
	ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND (NOT FormEnd OR NOT AxisStopped) THEN
		v_state := 999;
		v_error := 17;
	ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND HeatingActive THEN
		v_state := 999;
		v_error := 18;
	ELSIF ((v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND NOT CoolFlow THEN
		v_state := 999;
		v_error := 19;
	ELSIF ((v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND NOT ((ToolTempC <= 70.0) AND PartSolidified AND NOT HeatingActive) THEN
		v_state := 999;
		v_error := 20;
	ELSIF ((v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (ForceN > 5.0) THEN
		v_state := 999;
		v_error := 21;
	ELSIF IndexAlarm THEN
		v_state := 999;
		v_error := 600;
	ELSIF IndexAtA AND IndexAtB THEN
		v_state := 999;
		v_error := 601;
	ELSIF IndexBusy AND IndexDone THEN
		v_state := 999;
		v_error := 602;
	ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 200)) AND (NOT (IndexReady AND IndexLocked AND NOT IndexBusy AND NOT IndexDone) OR (v_secondBoss AND NOT IndexAtB) OR (NOT v_secondBoss AND NOT IndexAtA)) THEN
		v_state := 999;
		v_error := 603;
	ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND (NOT ClampClosed OR NOT WorkpiecePresent OR NOT StackSeated OR NOT (ToolHome AND AxisStopped AND (ForceN <= 5.0) AND (ToolTempC <= 70.0) AND PartSolidified AND NOT HeatingActive AND NOT CoolFlow)) THEN
		v_state := 999;
		v_error := 604;
	ELSIF IndexBusy AND ((v_state <> 201) AND (v_state <> 202) AND (v_state <> 203)) THEN
		v_state := 999;
		v_error := 605;
	ELSIF IndexDone AND ((v_state <> 202) AND (v_state <> 203)) THEN
		v_state := 999;
		v_error := 606;
	ELSIF (v_state = 202) AND NOT IndexBusy AND NOT IndexDone THEN
		v_state := 999;
		v_error := 607;
	ELSIF (v_state = 202) AND IndexDone AND (NOT IndexLocked OR NOT ((v_secondBoss AND IndexAtA AND NOT IndexAtB) OR (NOT v_secondBoss AND IndexAtB AND NOT IndexAtA))) THEN
		v_state := 999;
		v_error := 608;
	ELSIF ((v_state = 0) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT (IndexReady AND IndexLocked AND NOT IndexBusy AND NOT IndexDone) OR NOT IndexAtA OR IndexAtB) THEN
		v_state := 999;
		v_error := 609;
	ELSE
		CASE v_state OF
			0:
				IF AutoMode AND v_startEdge AND WorkpiecePresent AND StackSeated AND MaterialQualified AND ClampOpen AND ToolHome AND AxisStopped AND NOT HeatingActive AND NOT CoolFlow AND IndexReady AND IndexLocked AND NOT IndexBusy AND NOT IndexDone AND IndexAtA AND NOT IndexAtB THEN
					v_state := 10;
					v_heatStarted := FALSE;
					v_formed := FALSE;
					v_dwelled := FALSE;
					v_cooled := FALSE;
					v_unloaded := FALSE;
					v_stakeQualified := FALSE;
					v_rejectLatched := FALSE;
					v_secondBoss := FALSE;
					v_firstStakeQualified := FALSE;
					v_secondStakeQualified := FALSE;
				END_IF;
			10:
				IF ClampClosed THEN
					v_state := 20;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 110;
				END_IF;
			20:
				IF TemperatureValid AND (ToolTempC >= 200.0) AND (ToolTempC <= 220.0) AND HeatingActive THEN
					v_state := 25;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 120;
				END_IF;
			25:
				IF ToolContact AND (ForceN >= 80.0) AND (ForceN <= 120.0) THEN
					v_state := 30;
					v_heatStarted := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 125;
				END_IF;
			30:
				IF FormEnd AND AxisStopped AND (FormTravelMm >= 1.8) AND (FormTravelMm <= 2.2) THEN
					v_state := 35;
					v_formed := TRUE;
					v_stakeQualified := TRUE;
				ELSIF FormEnd AND AxisStopped THEN
					v_state := 35;
					v_formed := TRUE;
					v_rejectLatched := TRUE;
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
				IF NOT HeatingActive AND CoolFlow THEN
					v_state := 50;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 140;
				END_IF;
			50:
				IF v_elapsedMs >= 500 AND (ToolTempC <= 70.0) AND PartSolidified AND NOT HeatingActive THEN
					v_state := 60;
					v_cooled := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 150;
				END_IF;
			60:
				IF ForceN <= 5.0 THEN
					v_state := 70;
					v_unloaded := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 160;
				END_IF;
			70:
				IF ToolHome AND AxisStopped THEN
					v_state := 75;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 170;
				END_IF;
			75:
				IF NOT CoolFlow THEN
					v_state := 200;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 175;
				END_IF;
			80:
				IF ClampOpen AND v_rejectLatched THEN
					v_state := 91;
				ELSIF ClampOpen AND v_stakeQualified AND NOT v_rejectLatched AND v_firstStakeQualified AND v_secondStakeQualified THEN
					v_state := 90;
				ELSIF v_elapsedMs >= 5000 THEN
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
			200:
				IF NOT v_secondBoss AND v_rejectLatched AND v_heatStarted AND v_formed AND v_dwelled AND v_cooled AND v_unloaded THEN
					v_state := 80;
				ELSIF NOT v_secondBoss AND v_stakeQualified AND NOT v_rejectLatched AND v_heatStarted AND v_formed AND v_dwelled AND v_cooled AND v_unloaded THEN
					v_state := 201;
					v_firstStakeQualified := TRUE;
				ELSIF v_secondBoss AND v_stakeQualified AND NOT v_rejectLatched AND v_heatStarted AND v_formed AND v_dwelled AND v_cooled AND v_unloaded THEN
					v_state := 201;
					v_secondStakeQualified := TRUE;
				ELSIF v_secondBoss AND v_rejectLatched AND v_heatStarted AND v_formed AND v_dwelled AND v_cooled AND v_unloaded THEN
					v_state := 201;
				ELSIF v_elapsedMs >= 4000 THEN
					v_state := 999;
					v_error := 300;
				END_IF;
			201:
				IF IndexBusy THEN
					v_state := 202;
				ELSIF v_elapsedMs >= 4000 THEN
					v_state := 999;
					v_error := 301;
				END_IF;
			202:
				IF IndexDone AND NOT IndexBusy AND IndexLocked AND ((v_secondBoss AND IndexAtA AND NOT IndexAtB) OR (NOT v_secondBoss AND IndexAtB AND NOT IndexAtA)) THEN
					v_state := 203;
				ELSIF v_elapsedMs >= 4000 THEN
					v_state := 999;
					v_error := 302;
				END_IF;
			203:
				IF IndexReady AND IndexLocked AND NOT IndexBusy AND NOT IndexDone AND v_secondBoss AND IndexAtA AND NOT IndexAtB THEN
					v_state := 80;
				ELSIF IndexReady AND IndexLocked AND NOT IndexBusy AND NOT IndexDone AND NOT v_secondBoss AND IndexAtB AND NOT IndexAtA THEN
					v_state := 20;
					v_secondBoss := TRUE;
					v_heatStarted := FALSE;
					v_formed := FALSE;
					v_dwelled := FALSE;
					v_cooled := FALSE;
					v_unloaded := FALSE;
					v_stakeQualified := FALSE;
					v_rejectLatched := FALSE;
				ELSIF v_elapsedMs >= 4000 THEN
					v_state := 999;
					v_error := 303;
				END_IF;
		END_CASE;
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
	ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203));
	ClampOpenCmd := (v_state = 80) AND ToolHome AND AxisStopped AND (ForceN <= 5.0) AND NOT HeatingActive AND NOT CoolFlow AND (ToolTempC <= 70.0) AND PartSolidified AND NOT HeatingActive AND IndexReady AND IndexLocked AND NOT IndexBusy AND NOT IndexDone AND IndexAtA AND NOT IndexAtB;
	HeatEnable := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35));
	ApproachCmd := (v_state = 25) AND TemperatureValid AND (ToolTempC >= 200.0) AND (ToolTempC <= 220.0) AND ClampClosed AND WorkpiecePresent AND StackSeated;
	FormAdvanceCmd := (v_state = 30) AND ToolContact AND TemperatureValid AND (ToolTempC >= 200.0) AND (ToolTempC <= 220.0) AND ClampClosed AND WorkpiecePresent AND StackSeated;
	ForceHoldCmd := ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50));
	CoolAirCmd := ((v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) OR ((v_state = 999) AND v_heatStarted);
	ToolReturnCmd := (v_state = 70) AND v_cooled AND v_unloaded AND (ForceN <= 5.0) AND (ToolTempC <= 70.0) AND PartSolidified AND NOT HeatingActive;
	AbortCmd := (v_state = 999);
	Quarantine := v_rejectLatched OR ((v_state = 999) AND v_heatStarted);
	QualityOK := (v_state = 90);
	QualityNOK := (v_state = 91);
	IndexExecute := (v_state = 201) AND ToolHome AND AxisStopped AND (ForceN <= 5.0) AND (ToolTempC <= 70.0) AND PartSolidified AND NOT HeatingActive AND NOT CoolFlow AND ClampClosed AND WorkpiecePresent AND StackSeated;
	IndexAck := (v_state = 203);
	IndexAbort := (v_state = 999);
	IF v_secondBoss THEN
		IndexTarget := 1;
	ELSE
		IndexTarget := 2;
	END_IF;
	IF v_secondBoss THEN
		BossRequest := 2;
	ELSE
		BossRequest := 1;
	END_IF;
END_FUNCTION_BLOCK