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
		CathodesQualified : BOOL;
		AnodesQualified : BOOL;
		SpacingQualified : BOOL;
		RecipeQualified : BOOL;
		MeasurementsValid : BOOL;
		ChemistryQualified : BOOL;
		AcidMistCaptureOK : BOOL;
		PumpReady : BOOL;
		PumpRunning : BOOL;
		PumpAlarm : BOOL;
		RecirculationPermitted : BOOL;
		ContainmentOK : BOOL;
		RectifierReady : BOOL;
		RectifierCoolingOK : BOOL;
		RampConfigured : BOOL;
		RectifierAlarm : BOOL;
		GroundProtectionOK : BOOL;
		ShortCircuitAlarm : BOOL;
		RectifierOff : BOOL;
		DCIsolated : BOOL;
		IndependentNoEnergy : BOOL;
		EndCampaign : BOOL;
		PostCirculationRelease : BOOL;
		FlowLMin : REAL;
		LevelMm : REAL;
		TemperatureC : REAL;
		CopperGL : REAL;
		AcidGL : REAL;
		CurrentA : REAL;
		CellVoltageV : REAL;
		CampaignId : DINT;
	END_VAR
	VAR_OUTPUT
		StateCode : DINT;
		Busy : BOOL;
		CycleDone : BOOL;
		Fault : BOOL;
		FaultCode : DINT;
		GoodCount : DINT;
		RejectCount : DINT;
		CirculationCmd : BOOL;
		RectifierEnable : BOOL;
		RectifierTripRequest : BOOL;
		ProductionPermit : BOOL;
		ProductionHold : BOOL;
		PostCirculation : BOOL;
		ShutdownVerified : BOOL;
		CampaignComplete : BOOL;
		Quarantine : BOOL;
		CurrentSetA : REAL;
		RampSetAperS : REAL;
		RequestedCampaignId : DINT;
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
		v_started : BOOL;
		v_flowEstablished : BOOL;
		v_lowCurrentSeen : BOOL;
		v_midCurrentSeen : BOOL;
		v_operatingSeen : BOOL;
		v_endSeen : BOOL;
		v_zeroSeen : BOOL;
		v_isolationSeen : BOOL;
		v_releaseSeen : BOOL;
		v_pumpStopped : BOOL;
		v_selectedCampaign : DINT;
		fb_edge : User_RiseEdge;
	END_VAR

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	IF v_state = 999 THEN
		v_resetGuard := (SafetyOK AND CathodesQualified AND AnodesQualified AND SpacingQualified AND RecipeQualified AND MeasurementsValid AND ChemistryQualified AND AcidMistCaptureOK AND ContainmentOK AND (CampaignId > 0) AND RectifierReady AND RectifierCoolingOK AND RampConfigured AND GroundProtectionOK AND NOT RectifierAlarm AND NOT ShortCircuitAlarm AND (CurrentA <= 1.0) AND RectifierOff AND DCIsolated AND IndependentNoEnergy AND (CellVoltageV <= 0.1) AND NOT WorkpiecePresent) AND (FlowLMin = FlowLMin AND (FlowLMin <= 3.4028234663852886E38) AND (FlowLMin >= -3.4028234663852886E38)) AND (LevelMm = LevelMm AND (LevelMm <= 3.4028234663852886E38) AND (LevelMm >= -3.4028234663852886E38)) AND (TemperatureC = TemperatureC AND (TemperatureC <= 3.4028234663852886E38) AND (TemperatureC >= -3.4028234663852886E38)) AND (CopperGL = CopperGL AND (CopperGL <= 3.4028234663852886E38) AND (CopperGL >= -3.4028234663852886E38)) AND (AcidGL = AcidGL AND (AcidGL <= 3.4028234663852886E38) AND (AcidGL >= -3.4028234663852886E38)) AND (CurrentA = CurrentA AND (CurrentA <= 3.4028234663852886E38) AND (CurrentA >= -3.4028234663852886E38)) AND (CellVoltageV = CellVoltageV AND (CellVoltageV <= 3.4028234663852886E38) AND (CellVoltageV >= -3.4028234663852886E38));
		IF ResetCmd AND v_resetGuard THEN
			v_started := FALSE;
			v_flowEstablished := FALSE;
			v_lowCurrentSeen := FALSE;
			v_midCurrentSeen := FALSE;
			v_operatingSeen := FALSE;
			v_endSeen := FALSE;
			v_zeroSeen := FALSE;
			v_isolationSeen := FALSE;
			v_releaseSeen := FALSE;
			v_pumpStopped := FALSE;
			v_selectedCampaign := 0;
			v_error := 0;
			v_state := 0;
		END_IF;
	ELSIF NOT SafetyOK THEN
		v_error := 1;
		v_state := 999;
	ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90)) THEN
		v_error := 2;
		v_state := 999;
	ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90)) THEN
		v_error := 3;
		v_state := 999;
	ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
		v_error := 4;
		v_state := 999;
	ELSIF NOT (FlowLMin = FlowLMin AND (FlowLMin <= 3.4028234663852886E38) AND (FlowLMin >= -3.4028234663852886E38)) THEN
		v_error := 900;
		v_state := 999;
	ELSIF NOT (LevelMm = LevelMm AND (LevelMm <= 3.4028234663852886E38) AND (LevelMm >= -3.4028234663852886E38)) THEN
		v_error := 901;
		v_state := 999;
	ELSIF NOT (TemperatureC = TemperatureC AND (TemperatureC <= 3.4028234663852886E38) AND (TemperatureC >= -3.4028234663852886E38)) THEN
		v_error := 902;
		v_state := 999;
	ELSIF NOT (CopperGL = CopperGL AND (CopperGL <= 3.4028234663852886E38) AND (CopperGL >= -3.4028234663852886E38)) THEN
		v_error := 903;
		v_state := 999;
	ELSIF NOT (AcidGL = AcidGL AND (AcidGL <= 3.4028234663852886E38) AND (AcidGL >= -3.4028234663852886E38)) THEN
		v_error := 904;
		v_state := 999;
	ELSIF NOT (CurrentA = CurrentA AND (CurrentA <= 3.4028234663852886E38) AND (CurrentA >= -3.4028234663852886E38)) THEN
		v_error := 905;
		v_state := 999;
	ELSIF NOT (CellVoltageV = CellVoltageV AND (CellVoltageV <= 3.4028234663852886E38) AND (CellVoltageV >= -3.4028234663852886E38)) THEN
		v_error := 906;
		v_state := 999;
	ELSIF RectifierAlarm OR ShortCircuitAlarm OR NOT GroundProtectionOK THEN
		v_error := 5;
		v_state := 999;
	ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70)) AND ((NOT (CathodesQualified AND AnodesQualified AND SpacingQualified AND RecipeQualified AND MeasurementsValid AND ChemistryQualified AND AcidMistCaptureOK AND ContainmentOK AND (CampaignId > 0))) OR (CampaignId <> v_selectedCampaign)) THEN
		v_error := 6;
		v_state := 999;
	ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND (NOT PumpReady OR PumpAlarm OR NOT RecirculationPermitted) THEN
		v_error := 7;
		v_state := 999;
	ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT (PumpReady AND NOT PumpAlarm AND RecirculationPermitted AND PumpRunning AND (FlowLMin >= 40.0) AND (FlowLMin <= 60.0)) THEN
		v_error := 8;
		v_state := 999;
	ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND ((NOT ((LevelMm >= 800.0) AND (LevelMm <= 1100.0) AND (TemperatureC >= 45.0) AND (TemperatureC <= 55.0) AND (CopperGL >= 35.0) AND (CopperGL <= 50.0) AND (AcidGL >= 140.0) AND (AcidGL <= 200.0))) OR NOT (RectifierReady AND RectifierCoolingOK AND RampConfigured AND GroundProtectionOK AND NOT RectifierAlarm AND NOT ShortCircuitAlarm)) THEN
		v_error := 9;
		v_state := 999;
	ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30)) AND EndCampaign THEN
		v_error := 10;
		v_state := 999;
	ELSIF (v_state = 40) AND NOT EndCampaign AND NOT ((CurrentA >= 950.0) AND (CurrentA <= 1050.0) AND (CellVoltageV >= 1.5) AND (CellVoltageV <= 3.5) AND NOT RectifierOff AND NOT DCIsolated) THEN
		v_error := 11;
		v_state := 999;
	ELSIF ((v_state = 60) OR (v_state = 70)) AND NOT ((CurrentA <= 1.0) AND RectifierOff AND DCIsolated AND IndependentNoEnergy AND (CellVoltageV <= 0.1)) THEN
		v_error := 12;
		v_state := 999;
	ELSIF (RectifierOff AND (CurrentA > 1.0)) OR (DCIsolated AND (CurrentA > 1.0)) OR (IndependentNoEnergy AND ((CurrentA > 1.0) OR (CellVoltageV > 0.1))) THEN
		v_error := 13;
		v_state := 999;
	ELSIF (FlowLMin < 0.0) OR (FlowLMin > 100.0) OR (LevelMm < 0.0) OR (LevelMm > 1200.0) OR (TemperatureC < 0.0) OR (TemperatureC > 100.0) OR (CopperGL < 0.0) OR (CopperGL > 100.0) OR (AcidGL < 0.0) OR (AcidGL > 300.0) OR (CurrentA < 0.0) OR (CurrentA > 1200.0) OR (CellVoltageV < 0.0) OR (CellVoltageV > 5.0) OR (CampaignId < 0) THEN
		v_error := 14;
		v_state := 999;
	ELSE
		CASE v_state OF
			0:
				IF AutoMode AND v_startEdge AND WorkpiecePresent AND CathodesQualified AND AnodesQualified AND SpacingQualified AND RecipeQualified AND MeasurementsValid AND ChemistryQualified AND AcidMistCaptureOK AND ContainmentOK AND (CampaignId > 0) AND (LevelMm >= 800.0) AND (LevelMm <= 1100.0) AND (TemperatureC >= 45.0) AND (TemperatureC <= 55.0) AND (CopperGL >= 35.0) AND (CopperGL <= 50.0) AND (AcidGL >= 140.0) AND (AcidGL <= 200.0) AND RectifierReady AND RectifierCoolingOK AND RampConfigured AND GroundProtectionOK AND NOT RectifierAlarm AND NOT ShortCircuitAlarm AND (CurrentA <= 1.0) AND RectifierOff AND DCIsolated AND IndependentNoEnergy AND (CellVoltageV <= 0.1) AND PumpReady AND RecirculationPermitted AND NOT PumpAlarm AND NOT PumpRunning AND (FlowLMin <= 0.1) AND NOT EndCampaign THEN
					v_state := 10;
					v_started := TRUE;
					v_flowEstablished := FALSE;
					v_lowCurrentSeen := FALSE;
					v_midCurrentSeen := FALSE;
					v_operatingSeen := FALSE;
					v_endSeen := FALSE;
					v_zeroSeen := FALSE;
					v_isolationSeen := FALSE;
					v_releaseSeen := FALSE;
					v_pumpStopped := FALSE;
					v_selectedCampaign := CampaignId;
				END_IF;
			10:
				IF PumpReady AND NOT PumpAlarm AND RecirculationPermitted AND PumpRunning AND (FlowLMin >= 40.0) AND (FlowLMin <= 60.0) THEN
					v_state := 20;
					v_flowEstablished := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 110;
				END_IF;
			20:
				IF (CurrentA >= 190.0) AND (CurrentA <= 210.0) AND NOT RectifierOff AND NOT DCIsolated THEN
					v_state := 25;
					v_lowCurrentSeen := TRUE;
				ELSIF v_elapsedMs >= 15000 THEN
					v_state := 999;
					v_error := 120;
				END_IF;
			25:
				IF (CurrentA >= 570.0) AND (CurrentA <= 630.0) AND NOT RectifierOff AND NOT DCIsolated THEN
					v_state := 30;
					v_midCurrentSeen := TRUE;
				ELSIF v_elapsedMs >= 15000 THEN
					v_state := 999;
					v_error := 125;
				END_IF;
			30:
				IF (CurrentA >= 950.0) AND (CurrentA <= 1050.0) AND (CellVoltageV >= 1.5) AND (CellVoltageV <= 3.5) AND NOT RectifierOff AND NOT DCIsolated THEN
					v_state := 40;
					v_operatingSeen := TRUE;
				ELSIF v_elapsedMs >= 15000 THEN
					v_state := 999;
					v_error := 130;
				END_IF;
			40:
				IF EndCampaign THEN
					v_state := 50;
					v_endSeen := TRUE;
				END_IF;
			50:
				IF CurrentA <= 1.0 THEN
					v_state := 55;
					v_zeroSeen := TRUE;
				ELSIF v_elapsedMs >= 30000 THEN
					v_state := 999;
					v_error := 150;
				END_IF;
			55:
				IF (CurrentA <= 1.0) AND RectifierOff AND DCIsolated AND IndependentNoEnergy AND (CellVoltageV <= 0.1) THEN
					v_state := 60;
					v_isolationSeen := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 155;
				END_IF;
			60:
				IF PostCirculationRelease AND (TemperatureC <= 52.0) THEN
					v_state := 70;
					v_releaseSeen := TRUE;
				END_IF;
			70:
				IF NOT PumpRunning AND (FlowLMin <= 0.1) THEN
					v_state := 90;
					v_pumpStopped := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 170;
				END_IF;
			90:
				IF CycleAck AND NOT WorkpiecePresent THEN
					v_state := 0;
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
	IF (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70) THEN
		Busy := TRUE;
	ELSE
		Busy := FALSE;
	END_IF;
	IF (v_state = 90) OR (v_state = 91) THEN
		CycleDone := TRUE;
	ELSE
		CycleDone := FALSE;
	END_IF;
	Fault := (v_state = 999);
	FaultCode := v_error;
	GoodCount := v_goodCount;
	RejectCount := v_rejectCount;
	IF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) OR ((v_state = 999) AND v_started AND RecirculationPermitted AND ContainmentOK AND MeasurementsValid AND (LevelMm >= 800.0) AND (LevelMm <= 1100.0) AND PumpReady AND NOT PumpAlarm) THEN
		CirculationCmd := TRUE;
	ELSE
		CirculationCmd := FALSE;
	END_IF;
	IF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND CathodesQualified AND AnodesQualified AND SpacingQualified AND RecipeQualified AND MeasurementsValid AND ChemistryQualified AND AcidMistCaptureOK AND ContainmentOK AND (CampaignId > 0) AND (LevelMm >= 800.0) AND (LevelMm <= 1100.0) AND (TemperatureC >= 45.0) AND (TemperatureC <= 55.0) AND (CopperGL >= 35.0) AND (CopperGL <= 50.0) AND (AcidGL >= 140.0) AND (AcidGL <= 200.0) AND PumpReady AND NOT PumpAlarm AND RecirculationPermitted AND PumpRunning AND (FlowLMin >= 40.0) AND (FlowLMin <= 60.0) AND RectifierReady AND RectifierCoolingOK AND RampConfigured AND GroundProtectionOK AND NOT RectifierAlarm AND NOT ShortCircuitAlarm THEN
		RectifierEnable := TRUE;
	ELSE
		RectifierEnable := FALSE;
	END_IF;
	RectifierTripRequest := (v_state = 999);
	IF v_state = 20 THEN
		CurrentSetA := 200.0;
	ELSIF v_state = 25 THEN
		CurrentSetA := 600.0;
	ELSIF (v_state = 30) OR (v_state = 40) THEN
		CurrentSetA := 1000.0;
	ELSE
		CurrentSetA := 0.0;
	END_IF;
	RampSetAperS := 50.0;
	RequestedCampaignId := v_selectedCampaign;
	IF (v_state = 40) AND CathodesQualified AND AnodesQualified AND SpacingQualified AND RecipeQualified AND MeasurementsValid AND ChemistryQualified AND AcidMistCaptureOK AND ContainmentOK AND (CampaignId > 0) AND (LevelMm >= 800.0) AND (LevelMm <= 1100.0) AND (TemperatureC >= 45.0) AND (TemperatureC <= 55.0) AND (CopperGL >= 35.0) AND (CopperGL <= 50.0) AND (AcidGL >= 140.0) AND (AcidGL <= 200.0) AND PumpReady AND NOT PumpAlarm AND RecirculationPermitted AND PumpRunning AND (FlowLMin >= 40.0) AND (FlowLMin <= 60.0) AND RectifierReady AND RectifierCoolingOK AND RampConfigured AND GroundProtectionOK AND NOT RectifierAlarm AND NOT ShortCircuitAlarm AND (CurrentA >= 950.0) AND (CurrentA <= 1050.0) AND (CellVoltageV >= 1.5) AND (CellVoltageV <= 3.5) AND NOT RectifierOff AND NOT DCIsolated AND NOT EndCampaign THEN
		ProductionPermit := TRUE;
	ELSE
		ProductionPermit := FALSE;
	END_IF;
	IF (v_state <> 40) OR NOT (CathodesQualified AND AnodesQualified AND SpacingQualified AND RecipeQualified AND MeasurementsValid AND ChemistryQualified AND AcidMistCaptureOK AND ContainmentOK AND (CampaignId > 0)) OR NOT ((LevelMm >= 800.0) AND (LevelMm <= 1100.0) AND (TemperatureC >= 45.0) AND (TemperatureC <= 55.0) AND (CopperGL >= 35.0) AND (CopperGL <= 50.0) AND (AcidGL >= 140.0) AND (AcidGL <= 200.0)) OR NOT (PumpReady AND NOT PumpAlarm AND RecirculationPermitted AND PumpRunning AND (FlowLMin >= 40.0) AND (FlowLMin <= 60.0)) OR NOT (RectifierReady AND RectifierCoolingOK AND RampConfigured AND GroundProtectionOK AND NOT RectifierAlarm AND NOT ShortCircuitAlarm) OR NOT ((CurrentA >= 950.0) AND (CurrentA <= 1050.0) AND (CellVoltageV >= 1.5) AND (CellVoltageV <= 3.5) AND NOT RectifierOff AND NOT DCIsolated) OR EndCampaign THEN
		ProductionHold := TRUE;
	ELSE
		ProductionHold := FALSE;
	END_IF;
	PostCirculation := (v_state = 60);
	IF (v_state = 90) AND (CurrentA <= 1.0) AND RectifierOff AND DCIsolated AND IndependentNoEnergy AND (CellVoltageV <= 0.1) AND NOT PumpRunning AND (FlowLMin <= 0.1) THEN
		ShutdownVerified := TRUE;
	ELSE
		ShutdownVerified := FALSE;
	END_IF;
	CampaignComplete := (v_state = 90);
	Quarantine := (v_state = 999) AND v_started;
END_FUNCTION_BLOCK