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
		InspectReady : BOOL;
		InspectBusy : BOOL;
		InspectDone : BOOL;
		InspectAlarm : BOOL;
		ReferenceValid : BOOL;
		HeadCoverageComplete : BOOL;
		HeadCrackVisible : BOOL;
		InspectRecipe : DINT;
		HeadHeightMm : REAL;
		MinHeadDiameterMm : REAL;
		MaxHeadDiameterMm : REAL;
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
		InspectExecute : BOOL;
		InspectAck : BOOL;
		InspectAbort : BOOL;
		InspectRequest : DINT;
	END_VAR
	VAR
		v_state : DINT := 0;
		v_oldState : DINT;
		v_elapsedMs : DINT := 0;
		v_goodCount : DINT := 0;
		v_rejectCount : DINT := 0;
		v_error : DINT := 0;
		v_startEdge : BOOL;
		v_heatStarted : BOOL := FALSE;
		v_formed : BOOL := FALSE;
		v_dwelled : BOOL := FALSE;
		v_cooled : BOOL := FALSE;
		v_unloaded : BOOL := FALSE;
		v_stakeQualified : BOOL := FALSE;
		v_rejectLatched : BOOL := FALSE;
		v_headQualified : BOOL := FALSE;
		v_resetGuard : BOOL;
		v_toolTempValid : BOOL;
		v_forceValid : BOOL;
		v_formTravelValid : BOOL;
		v_headHeightValid : BOOL;
		v_minDiameterValid : BOOL;
		v_maxDiameterValid : BOOL;
		fb_edge : User_RisingEdge;
	END_VAR

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_toolTempValid := (ToolTempC = ToolTempC) AND (ToolTempC <= 3.4028234663852886e38) AND (ToolTempC >= -3.4028234663852886e38);
	v_forceValid := (ForceN = ForceN) AND (ForceN <= 3.4028234663852886e38) AND (ForceN >= -3.4028234663852886e38);
	v_formTravelValid := (FormTravelMm = FormTravelMm) AND (FormTravelMm <= 3.4028234663852886e38) AND (FormTravelMm >= -3.4028234663852886e38);
	v_headHeightValid := (HeadHeightMm = HeadHeightMm) AND (HeadHeightMm <= 3.4028234663852886e38) AND (HeadHeightMm >= -3.4028234663852886e38);
	v_minDiameterValid := (MinHeadDiameterMm = MinHeadDiameterMm) AND (MinHeadDiameterMm <= 3.4028234663852886e38) AND (MinHeadDiameterMm >= -3.4028234663852886e38);
	v_maxDiameterValid := (MaxHeadDiameterMm = MaxHeadDiameterMm) AND (MaxHeadDiameterMm <= 3.4028234663852886e38) AND (MaxHeadDiameterMm >= -3.4028234663852886e38);

	v_resetGuard := (SafetyOK AND AirOK AND DriveReady AND NOT DriveAlarm AND TemperatureValid AND (ToolTempC >= 0.0) AND (ToolTempC <= 70.0) AND NOT HeatingActive AND NOT CoolFlow AND ToolHome AND AxisStopped AND (ForceN <= 5.0) AND ClampOpen AND NOT ClampClosed AND NOT WorkpiecePresent AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND ReferenceValid AND NOT InspectAlarm) AND v_toolTempValid AND v_forceValid AND v_formTravelValid AND v_headHeightValid AND v_minDiameterValid AND v_maxDiameterValid;

	IF v_state = 999 THEN
		IF ResetCmd AND v_resetGuard THEN
			v_heatStarted := FALSE;
			v_formed := FALSE;
			v_dwelled := FALSE;
			v_cooled := FALSE;
			v_unloaded := FALSE;
			v_stakeQualified := FALSE;
			v_rejectLatched := FALSE;
			v_headQualified := FALSE;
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
		ELSIF NOT v_toolTempValid THEN
			v_state := 999;
			v_error := 900;
		ELSIF NOT v_forceValid THEN
			v_state := 999;
			v_error := 901;
		ELSIF NOT v_formTravelValid THEN
			v_state := 999;
			v_error := 902;
		ELSIF NOT v_headHeightValid THEN
			v_state := 999;
			v_error := 903;
		ELSIF NOT v_minDiameterValid THEN
			v_state := 999;
			v_error := 904;
		ELSIF NOT v_maxDiameterValid THEN
			v_state := 999;
			v_error := 905;
		ELSIF (NOT AirOK) OR (NOT DriveReady) OR DriveAlarm THEN
			v_state := 999;
			v_error := 5;
		ELSIF ClampClosed AND ClampOpen THEN
			v_state := 999;
			v_error := 6;
		ELSIF ToolHome AND (ToolContact OR FormEnd) THEN
			v_state := 999;
			v_error := 7;
		ELSIF (NOT TemperatureValid) OR (ToolTempC < 0.0) OR (ToolTempC > 250.0) THEN
			v_state := 999;
			v_error := 8;
		ELSIF (ForceN < 0.0) OR (ForceN > 150.0) OR (FormTravelMm < 0.0) OR (FormTravelMm > 2.5) THEN
			v_state := 999;
			v_error := 9;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75)) AND ((NOT WorkpiecePresent) OR (NOT StackSeated)) THEN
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
		ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND ((NOT FormEnd) OR (NOT AxisStopped)) THEN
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
		ELSIF InspectAlarm OR NOT ReferenceValid THEN
			v_state := 999;
			v_error := 700;
		ELSIF InspectBusy AND InspectDone THEN
			v_state := 999;
			v_error := 701;
		ELSIF InspectBusy AND ((v_state <> 200) AND (v_state <> 201) AND (v_state <> 202)) THEN
			v_state := 999;
			v_error := 702;
		ELSIF InspectDone AND ((v_state <> 201) AND (v_state <> 202)) THEN
			v_state := 999;
			v_error := 703;
		ELSIF (v_state = 201) AND NOT InspectBusy AND NOT InspectDone THEN
			v_state := 999;
			v_error := 704;
		ELSIF ((v_state = 201) OR (v_state = 202)) AND InspectDone AND ((InspectRecipe <> 3) OR (NOT HeadCoverageComplete)) THEN
			v_state := 999;
			v_error := 705;
		ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202)) AND ((NOT (ClampClosed AND WorkpiecePresent AND StackSeated)) OR NOT (ToolHome AND AxisStopped AND (ForceN <= 5.0) AND (ToolTempC <= 70.0) AND PartSolidified AND NOT HeatingActive AND NOT CoolFlow)) THEN
			v_state := 999;
			v_error := 706;
		ELSIF ((v_state <> 200) AND (v_state <> 201) AND (v_state <> 202) AND (v_state <> 999)) AND NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone) THEN
			v_state := 999;
			v_error := 707;
		ELSIF (HeadHeightMm < 0.0) OR (MinHeadDiameterMm < 0.0) OR (MaxHeadDiameterMm < MinHeadDiameterMm) THEN
			v_state := 999;
			v_error := 708;
		ELSE
			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND StackSeated AND MaterialQualified AND ClampOpen AND ToolHome AND AxisStopped AND NOT HeatingActive AND NOT CoolFlow AND InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
						v_state := 10;
						v_heatStarted := FALSE;
						v_formed := FALSE;
						v_dwelled := FALSE;
						v_cooled := FALSE;
						v_unloaded := FALSE;
						v_stakeQualified := FALSE;
						v_rejectLatched := FALSE;
						v_headQualified := FALSE;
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
					IF NOT CoolFlow AND v_rejectLatched THEN
						v_state := 80;
					ELSIF NOT CoolFlow AND v_stakeQualified AND NOT v_rejectLatched THEN
						v_state := 200;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 175;
					END_IF;
				80:
					IF ClampOpen AND v_rejectLatched THEN
						v_state := 91;
					ELSIF ClampOpen AND v_stakeQualified AND NOT v_rejectLatched AND v_headQualified THEN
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
					IF InspectBusy THEN
						v_state := 201;
					ELSIF v_elapsedMs >= 4000 THEN
						v_state := 999;
						v_error := 300;
					END_IF;
				201:
					IF InspectDone AND NOT InspectBusy AND (HeadHeightMm >= 0.9) AND (HeadHeightMm <= 1.1) AND (MinHeadDiameterMm >= 3.8) AND (MaxHeadDiameterMm <= 4.2) AND NOT HeadCrackVisible THEN
						v_state := 202;
						v_headQualified := TRUE;
					ELSIF InspectDone AND NOT InspectBusy THEN
						v_state := 202;
						v_rejectLatched := TRUE;
					ELSIF v_elapsedMs >= 4000 THEN
						v_state := 999;
						v_error := 301;
					END_IF;
				202:
					IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
						v_state := 80;
					ELSIF v_elapsedMs >= 4000 THEN
						v_state := 999;
						v_error := 302;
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
	ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202));
	ClampOpenCmd := (v_state = 80) AND ToolHome AND AxisStopped AND (ForceN <= 5.0) AND NOT HeatingActive AND NOT CoolFlow AND (ToolTempC <= 70.0) AND PartSolidified AND NOT HeatingActive AND InspectReady AND NOT InspectBusy AND NOT InspectDone;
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
	InspectExecute := (v_state = 200) AND ClampClosed AND WorkpiecePresent AND StackSeated AND ToolHome AND AxisStopped AND (ForceN <= 5.0) AND (ToolTempC <= 70.0) AND PartSolidified AND NOT HeatingActive AND NOT CoolFlow AND ReferenceValid AND NOT InspectAlarm;
	InspectAck := (v_state = 202);
	InspectAbort := (v_state = 999);
	InspectRequest := 3;

END_FUNCTION_BLOCK