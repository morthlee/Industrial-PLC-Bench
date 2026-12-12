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
		EnclosureClosed : BOOL;
		ToolingQualified : BOOL;
		LengthPositioned : BOOL;
		StockSupported : BOOL;
		PartSupported : BOOL;
		StockClampClosed : BOOL;
		StockClampOpen : BOOL;
		PartClampClosed : BOOL;
		PartClampOpen : BOOL;
		SawHome : BOOL;
		SawAtEnd : BOOL;
		AxisStopped : BOOL;
		BladeAtSpeed : BOOL;
		BladeStopped : BOOL;
		BladeAlarm : BOOL;
		ExtractionReady : BOOL;
		ExtractionFlowOK : BOOL;
		ExtractionStopped : BOOL;
		LubricationOK : BOOL;
		CutThrough : BOOL;
		SawTravelMm : REAL;
		BladeSpeedRpm : REAL;
		CutPowerKW : REAL;
		StockReliefMm : REAL;
		PartReliefMm : REAL;
		GaugeAtCut : BOOL;
		GaugeAtInspect : BOOL;
		GaugeStopped : BOOL;
		InspectReady : BOOL;
		InspectBusy : BOOL;
		InspectDone : BOOL;
		InspectAlarm : BOOL;
		InspectClear : BOOL;
		ReferenceValid : BOOL;
		MeasurementStable : BOOL;
		EndCoverageComplete : BOOL;
		GaugePositionMm : REAL;
		FinishedLengthMm : REAL;
		InspectRecipe : DINT;
		CutAngleDeg : REAL;
		FaceCoverageComplete : BOOL;
	END_VAR
	VAR_OUTPUT
		StateCode : DINT;
		Busy : BOOL;
		CycleDone : BOOL;
		Fault : BOOL;
		FaultCode : DINT;
		GoodCount : DINT;
		RejectCount : DINT;
		StockClampCloseCmd : BOOL;
		PartClampCloseCmd : BOOL;
		StockClampOpenCmd : BOOL;
		PartClampOpenCmd : BOOL;
		BladeRun : BOOL;
		ExtractionCmd : BOOL;
		LubricationCmd : BOOL;
		SawCutCmd : BOOL;
		SawReturnCmd : BOOL;
		StockRelieveCmd : BOOL;
		PartRelieveCmd : BOOL;
		RestoreKerfCmd : BOOL;
		AbortCmd : BOOL;
		QualityOK : BOOL;
		QualityNOK : BOOL;
		Quarantine : BOOL;
		GaugeAdvanceCmd : BOOL;
		GaugeReturnCmd : BOOL;
		InspectExecute : BOOL;
		InspectAck : BOOL;
		InspectAbort : BOOL;
		InspectRequest : DINT;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_startEdge : BOOL;
		v_CuttingObserved : BOOL;
		v_Separated : BOOL;
		v_CutQualified : BOOL;
		v_RejectLatched : BOOL;
		v_KerfOpened : BOOL;
		v_Retracted : BOOL;
		v_Inspected : BOOL;
		v_DimensionsQualified : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_finiteSawTravel : BOOL;
		v_finiteBladeSpeed : BOOL;
		v_finiteCutPower : BOOL;
		v_finiteStockRelief : BOOL;
		v_finitePartRelief : BOOL;
		v_finiteGaugePos : BOOL;
		v_finiteFinishedLen : BOOL;
		v_finiteCutAngle : BOOL;
		fb_edge : User_RiseEdge;
	END_VAR

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_finiteSawTravel := (SawTravelMm = SawTravelMm) AND (SawTravelMm <= 3.4028234663852886e38) AND (SawTravelMm >= -3.4028234663852886e38);
	v_finiteBladeSpeed := (BladeSpeedRpm = BladeSpeedRpm) AND (BladeSpeedRpm <= 3.4028234663852886e38) AND (BladeSpeedRpm >= -3.4028234663852886e38);
	v_finiteCutPower := (CutPowerKW = CutPowerKW) AND (CutPowerKW <= 3.4028234663852886e38) AND (CutPowerKW >= -3.4028234663852886e38);
	v_finiteStockRelief := (StockReliefMm = StockReliefMm) AND (StockReliefMm <= 3.4028234663852886e38) AND (StockReliefMm >= -3.4028234663852886e38);
	v_finitePartRelief := (PartReliefMm = PartReliefMm) AND (PartReliefMm <= 3.4028234663852886e38) AND (PartReliefMm >= -3.4028234663852886e38);
	v_finiteGaugePos := (GaugePositionMm = GaugePositionMm) AND (GaugePositionMm <= 3.4028234663852886e38) AND (GaugePositionMm >= -3.4028234663852886e38);
	v_finiteFinishedLen := (FinishedLengthMm = FinishedLengthMm) AND (FinishedLengthMm <= 3.4028234663852886e38) AND (FinishedLengthMm >= -3.4028234663852886e38);
	v_finiteCutAngle := (CutAngleDeg = CutAngleDeg) AND (CutAngleDeg <= 3.4028234663852886e38) AND (CutAngleDeg >= -3.4028234663852886e38);

	v_resetGuard := (SafetyOK AND AirOK AND EnclosureClosed AND ToolingQualified AND NOT BladeAlarm AND ExtractionReady AND ExtractionStopped AND StockClampOpen AND PartClampOpen AND NOT StockClampClosed AND NOT PartClampClosed AND NOT WorkpiecePresent AND NOT CutThrough AND SawHome AND NOT SawAtEnd AND SawTravelMm <= 0.05 AND AxisStopped AND StockReliefMm <= 0.05 AND PartReliefMm <= 0.05 AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0 AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectClear AND GaugeAtCut AND NOT GaugeAtInspect AND GaugeStopped AND GaugePositionMm <= 0.05 AND ReferenceValid AND NOT InspectAlarm) AND v_finiteSawTravel AND v_finiteBladeSpeed AND v_finiteCutPower AND v_finiteStockRelief AND v_finitePartRelief AND v_finiteGaugePos AND v_finiteFinishedLen AND v_finiteCutAngle;

	IF v_state = 999 THEN
		IF ResetCmd AND v_resetGuard THEN
			v_CuttingObserved := FALSE;
			v_Separated := FALSE;
			v_CutQualified := FALSE;
			v_RejectLatched := FALSE;
			v_KerfOpened := FALSE;
			v_Retracted := FALSE;
			v_Inspected := FALSE;
			v_DimensionsQualified := FALSE;
			v_error := 0;
			v_state := 0;
		END_IF;
	ELSE
		IF NOT SafetyOK THEN
			v_error := 1;
			v_state := 999;
		ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
			v_error := 2;
			v_state := 999;
		ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
			v_error := 3;
			v_state := 999;
		ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
			v_error := 4;
			v_state := 999;
		ELSIF NOT v_finiteSawTravel THEN
			v_error := 900;
			v_state := 999;
		ELSIF NOT v_finiteBladeSpeed THEN
			v_error := 901;
			v_state := 999;
		ELSIF NOT v_finiteCutPower THEN
			v_error := 902;
			v_state := 999;
		ELSIF NOT v_finiteStockRelief THEN
			v_error := 903;
			v_state := 999;
		ELSIF NOT v_finitePartRelief THEN
			v_error := 904;
			v_state := 999;
		ELSIF NOT v_finiteGaugePos THEN
			v_error := 905;
			v_state := 999;
		ELSIF NOT v_finiteFinishedLen THEN
			v_error := 906;
			v_state := 999;
		ELSIF NOT v_finiteCutAngle THEN
			v_error := 907;
			v_state := 999;
		ELSIF (NOT AirOK) OR (NOT EnclosureClosed) OR BladeAlarm OR (NOT ExtractionReady) THEN
			v_error := 5;
			v_state := 999;
		ELSIF NOT ToolingQualified THEN
			v_error := 6;
			v_state := 999;
		ELSIF ((StockClampClosed AND StockClampOpen) OR (PartClampClosed AND PartClampOpen) OR (SawHome AND SawAtEnd) OR (BladeAtSpeed AND BladeStopped)) THEN
			v_error := 10;
			v_state := 999;
		ELSIF (BladeStopped AND (BladeSpeedRpm > 1.0)) THEN
			v_error := 11;
			v_state := 999;
		ELSIF (SawTravelMm < 0.0) OR (SawTravelMm > 40.5) OR (BladeSpeedRpm < 0.0) OR (BladeSpeedRpm > 2500.0) OR (CutPowerKW < 0.0) OR (CutPowerKW > 1.5) OR (StockReliefMm < 0.0) OR (StockReliefMm > 1.0) OR (PartReliefMm < 0.0) OR (PartReliefMm > 1.0) THEN
			v_error := 12;
			v_state := 999;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85)) AND ((NOT WorkpiecePresent) OR (NOT StockSupported) OR (NOT PartSupported)) THEN
			v_error := 13;
			v_state := 999;
		ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80)) AND NOT (StockClampClosed AND NOT StockClampOpen AND PartClampClosed AND NOT PartClampOpen AND WorkpiecePresent AND StockSupported AND PartSupported) THEN
			v_error := 14;
			v_state := 999;
		ELSIF (v_state = 30) AND NOT (BladeAtSpeed AND NOT BladeStopped AND BladeSpeedRpm >= 1800.0 AND BladeSpeedRpm <= 2200.0 AND ExtractionFlowOK AND LubricationOK) THEN
			v_error := 15;
			v_state := 999;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND NOT (StockReliefMm <= 0.05 AND PartReliefMm <= 0.05) THEN
			v_error := 16;
			v_state := 999;
		ELSIF ((v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND NOT (BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0) THEN
			v_error := 17;
			v_state := 999;
		ELSIF ((v_state = 40) OR (v_state = 50)) AND ((NOT SawAtEnd) OR (NOT AxisStopped) OR (NOT CutThrough)) THEN
			v_error := 18;
			v_state := 999;
		ELSIF (v_state = 60) AND NOT (StockReliefMm >= 0.5 AND PartReliefMm >= 0.5) THEN
			v_error := 19;
			v_state := 999;
		ELSIF ((v_state = 70) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND NOT (SawHome AND NOT SawAtEnd AND SawTravelMm <= 0.05 AND AxisStopped) THEN
			v_error := 20;
			v_state := 999;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20)) AND ((NOT SawHome) OR CutThrough) THEN
			v_error := 21;
			v_state := 999;
		ELSIF (v_state = 30) AND CutThrough AND (SawTravelMm < 40.0) THEN
			v_error := 22;
			v_state := 999;
		ELSIF ((v_state = 20) OR (v_state = 30)) AND NOT LengthPositioned THEN
			v_error := 23;
			v_state := 999;
		ELSIF InspectAlarm OR NOT ReferenceValid THEN
			v_error := 700;
			v_state := 999;
		ELSIF (GaugeAtCut AND GaugeAtInspect) THEN
			v_error := 701;
			v_state := 999;
		ELSIF (InspectBusy AND InspectDone) THEN
			v_error := 702;
			v_state := 999;
		ELSIF InspectBusy AND ((v_state <> 201) AND (v_state <> 202) AND (v_state <> 203)) THEN
			v_error := 703;
			v_state := 999;
		ELSIF InspectDone AND ((v_state <> 202) AND (v_state <> 203)) THEN
			v_error := 704;
			v_state := 999;
		ELSIF (v_state = 202) AND NOT InspectBusy AND NOT InspectDone THEN
			v_error := 705;
			v_state := 999;
		ELSIF ((v_state = 202) OR (v_state = 203)) AND InspectDone AND ((InspectRecipe <> 22) OR (NOT EndCoverageComplete) OR (NOT FaceCoverageComplete)) THEN
			v_error := 706;
			v_state := 999;
		ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204)) AND ((NOT (StockClampClosed AND NOT StockClampOpen AND PartClampClosed AND NOT PartClampOpen AND StockSupported AND PartSupported AND WorkpiecePresent)) OR NOT (SawHome AND NOT SawAtEnd AND AxisStopped AND SawTravelMm <= 0.05 AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0 AND ExtractionStopped AND StockReliefMm <= 0.05 AND PartReliefMm <= 0.05)) THEN
			v_error := 707;
			v_state := 999;
		ELSIF ((v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND ((NOT (GaugeAtInspect AND NOT GaugeAtCut AND GaugeStopped AND GaugePositionMm >= 24.9 AND GaugePositionMm <= 25.1)) OR (NOT MeasurementStable)) THEN
			v_error := 708;
			v_state := 999;
		ELSIF ((v_state <> 201) AND (v_state <> 202) AND (v_state <> 203) AND (v_state <> 999)) AND NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectClear) THEN
			v_error := 709;
			v_state := 999;
		ELSIF ((v_state <> 200) AND (v_state <> 201) AND (v_state <> 202) AND (v_state <> 203) AND (v_state <> 204) AND (v_state <> 999)) AND NOT (GaugeAtCut AND NOT GaugeAtInspect AND GaugeStopped AND GaugePositionMm <= 0.05) THEN
			v_error := 710;
			v_state := 999;
		ELSIF (GaugePositionMm < 0.0) OR (GaugePositionMm > 25.5) OR (FinishedLengthMm < 0.0) OR (FinishedLengthMm > 1000.0) OR (CutAngleDeg < 0.0) OR (CutAngleDeg > 180.0) THEN
			v_error := 711;
			v_state := 999;
		ELSE
			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND LengthPositioned AND ToolingQualified AND StockSupported AND PartSupported AND StockClampOpen AND PartClampOpen AND SawHome AND NOT SawAtEnd AND SawTravelMm <= 0.05 AND AxisStopped AND StockReliefMm <= 0.05 AND PartReliefMm <= 0.05 AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0 AND ExtractionStopped AND NOT CutThrough AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectClear AND GaugeAtCut AND NOT GaugeAtInspect AND GaugeStopped AND GaugePositionMm <= 0.05 THEN
						v_CuttingObserved := FALSE;
						v_Separated := FALSE;
						v_CutQualified := FALSE;
						v_RejectLatched := FALSE;
						v_KerfOpened := FALSE;
						v_Retracted := FALSE;
						v_Inspected := FALSE;
						v_DimensionsQualified := FALSE;
						v_state := 10;
					END_IF;
				10:
					IF StockClampClosed AND NOT StockClampOpen AND PartClampClosed AND NOT PartClampOpen AND WorkpiecePresent AND StockSupported AND PartSupported THEN
						v_state := 20;
					ELSIF v_elapsedMs >= 4000 THEN
						v_error := 110;
						v_state := 999;
					END_IF;
				20:
					IF BladeAtSpeed AND NOT BladeStopped AND BladeSpeedRpm >= 1800.0 AND BladeSpeedRpm <= 2200.0 AND ExtractionFlowOK AND LubricationOK THEN
						v_state := 30;
					ELSIF v_elapsedMs >= 4000 THEN
						v_error := 120;
						v_state := 999;
					END_IF;
				30:
					IF SawAtEnd AND SawTravelMm >= 40.0 AND AxisStopped AND CutThrough AND v_CuttingObserved THEN
						v_Separated := TRUE;
						v_CutQualified := TRUE;
						v_state := 40;
					ELSIF SawAtEnd AND SawTravelMm >= 40.0 AND AxisStopped AND CutThrough THEN
						v_Separated := TRUE;
						v_RejectLatched := TRUE;
						v_state := 40;
					ELSIF SawTravelMm >= 10.0 AND SawTravelMm <= 20.0 AND CutPowerKW >= 0.3 AND CutPowerKW <= 1.2 AND NOT v_CuttingObserved THEN
						v_CuttingObserved := TRUE;
					ELSIF v_elapsedMs >= 15000 THEN
						v_error := 130;
						v_state := 999;
					END_IF;
				40:
					IF BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0 THEN
						v_state := 50;
					ELSIF v_elapsedMs >= 4000 THEN
						v_error := 140;
						v_state := 999;
					END_IF;
				50:
					IF StockReliefMm >= 0.5 AND PartReliefMm >= 0.5 THEN
						v_KerfOpened := TRUE;
						v_state := 60;
					ELSIF v_elapsedMs >= 4000 THEN
						v_error := 150;
						v_state := 999;
					END_IF;
				60:
					IF SawHome AND NOT SawAtEnd AND SawTravelMm <= 0.05 AND AxisStopped THEN
						v_Retracted := TRUE;
						v_state := 70;
					ELSIF v_elapsedMs >= 4000 THEN
						v_error := 160;
						v_state := 999;
					END_IF;
				70:
					IF StockReliefMm <= 0.05 AND PartReliefMm <= 0.05 THEN
						v_state := 80;
					ELSIF v_elapsedMs >= 4000 THEN
						v_error := 170;
						v_state := 999;
					END_IF;
				80:
					IF ExtractionStopped AND BladeStopped AND BladeSpeedRpm <= 1.0 AND v_RejectLatched THEN
						v_state := 85;
					ELSIF ExtractionStopped AND BladeStopped AND BladeSpeedRpm <= 1.0 AND v_CutQualified AND NOT v_RejectLatched THEN
						v_state := 200;
					ELSIF v_elapsedMs >= 4000 THEN
						v_error := 180;
						v_state := 999;
					END_IF;
				85:
					IF StockClampOpen AND PartClampOpen AND v_RejectLatched THEN
						v_state := 91;
					ELSIF StockClampOpen AND PartClampOpen AND v_CutQualified AND v_Retracted AND NOT v_RejectLatched AND v_DimensionsQualified THEN
						v_state := 90;
					ELSIF v_elapsedMs >= 4000 THEN
						v_error := 185;
						v_state := 999;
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
					IF GaugeAtInspect AND NOT GaugeAtCut AND GaugeStopped AND GaugePositionMm >= 24.9 AND GaugePositionMm <= 25.1 AND MeasurementStable THEN
						v_state := 201;
					ELSIF v_elapsedMs >= 4000 THEN
						v_error := 300;
						v_state := 999;
					END_IF;
				201:
					IF InspectBusy THEN
						v_Inspected := TRUE;
						v_state := 202;
					ELSIF v_elapsedMs >= 4000 THEN
						v_error := 301;
						v_state := 999;
					END_IF;
				202:
					IF InspectDone AND NOT InspectBusy AND FinishedLengthMm >= 99.8 AND FinishedLengthMm <= 100.2 AND CutAngleDeg >= 89.8 AND CutAngleDeg <= 90.2 THEN
						v_DimensionsQualified := TRUE;
						v_state := 203;
					ELSIF InspectDone AND NOT InspectBusy THEN
						v_RejectLatched := TRUE;
						v_state := 203;
					ELSIF v_elapsedMs >= 4000 THEN
						v_error := 302;
						v_state := 999;
					END_IF;
				203:
					IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectClear THEN
						v_state := 204;
					ELSIF v_elapsedMs >= 4000 THEN
						v_error := 303;
						v_state := 999;
					END_IF;
				204:
					IF GaugeAtCut AND NOT GaugeAtInspect AND GaugeStopped AND GaugePositionMm <= 0.05 THEN
						v_state := 85;
					ELSIF v_elapsedMs >= 4000 THEN
						v_error := 304;
						v_state := 999;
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
	StockClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204));
	PartClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203) OR (v_state = 204));
	StockClampOpenCmd := (v_state = 85) AND SawHome AND NOT SawAtEnd AND SawTravelMm <= 0.05 AND AxisStopped AND StockReliefMm <= 0.05 AND PartReliefMm <= 0.05 AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0 AND ExtractionStopped AND StockSupported AND PartSupported AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectClear AND GaugeAtCut AND NOT GaugeAtInspect AND GaugeStopped AND GaugePositionMm <= 0.05;
	PartClampOpenCmd := (v_state = 85) AND SawHome AND NOT SawAtEnd AND SawTravelMm <= 0.05 AND AxisStopped AND StockReliefMm <= 0.05 AND PartReliefMm <= 0.05 AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0 AND ExtractionStopped AND StockSupported AND PartSupported AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectClear AND GaugeAtCut AND NOT GaugeAtInspect AND GaugeStopped AND GaugePositionMm <= 0.05;
	BladeRun := ((v_state = 20) OR (v_state = 30)) AND StockClampClosed AND NOT StockClampOpen AND PartClampClosed AND NOT PartClampOpen AND WorkpiecePresent AND StockSupported AND PartSupported AND EnclosureClosed AND StockReliefMm <= 0.05 AND PartReliefMm <= 0.05;
	ExtractionCmd := ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70));
	LubricationCmd := ((v_state = 20) OR (v_state = 30));
	SawCutCmd := (v_state = 30) AND StockClampClosed AND NOT StockClampOpen AND PartClampClosed AND NOT PartClampOpen AND WorkpiecePresent AND StockSupported AND PartSupported AND BladeAtSpeed AND NOT BladeStopped AND BladeSpeedRpm >= 1800.0 AND BladeSpeedRpm <= 2200.0 AND ExtractionFlowOK AND LubricationOK AND StockReliefMm <= 0.05 AND PartReliefMm <= 0.05 AND SawTravelMm < 40.0;
	StockRelieveCmd := (v_state = 50) AND StockClampClosed AND NOT StockClampOpen AND PartClampClosed AND NOT PartClampOpen AND WorkpiecePresent AND StockSupported AND PartSupported AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0 AND SawAtEnd AND AxisStopped AND v_Separated;
	PartRelieveCmd := (v_state = 50) AND StockClampClosed AND NOT StockClampOpen AND PartClampClosed AND NOT PartClampOpen AND WorkpiecePresent AND StockSupported AND PartSupported AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0 AND SawAtEnd AND AxisStopped AND v_Separated;
	SawReturnCmd := (v_state = 60) AND StockClampClosed AND NOT StockClampOpen AND PartClampClosed AND NOT PartClampOpen AND WorkpiecePresent AND StockSupported AND PartSupported AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0 AND StockReliefMm >= 0.5 AND PartReliefMm >= 0.5 AND v_Separated;
	RestoreKerfCmd := (v_state = 70) AND StockClampClosed AND NOT StockClampOpen AND PartClampClosed AND NOT PartClampOpen AND WorkpiecePresent AND StockSupported AND PartSupported AND SawHome AND NOT SawAtEnd AND SawTravelMm <= 0.05 AND AxisStopped AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0;
	AbortCmd := (v_state = 999);
	QualityOK := (v_state = 90);
	QualityNOK := (v_state = 91);
	Quarantine := v_RejectLatched OR ((v_state = 999) AND (v_CuttingObserved OR v_Separated));
	GaugeAdvanceCmd := (v_state = 200) AND StockClampClosed AND NOT StockClampOpen AND PartClampClosed AND NOT PartClampOpen AND StockSupported AND PartSupported AND WorkpiecePresent AND SawHome AND NOT SawAtEnd AND AxisStopped AND SawTravelMm <= 0.05 AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0 AND ExtractionStopped AND StockReliefMm <= 0.05 AND PartReliefMm <= 0.05 AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectClear AND GaugePositionMm < 25.0;
	GaugeReturnCmd := (v_state = 204) AND StockClampClosed AND NOT StockClampOpen AND PartClampClosed AND NOT PartClampOpen AND StockSupported AND PartSupported AND WorkpiecePresent AND SawHome AND NOT SawAtEnd AND AxisStopped AND SawTravelMm <= 0.05 AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0 AND ExtractionStopped AND StockReliefMm <= 0.05 AND PartReliefMm <= 0.05 AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectClear AND GaugePositionMm > 0.05;
	InspectExecute := (v_state = 201) AND StockClampClosed AND NOT StockClampOpen AND PartClampClosed AND NOT PartClampOpen AND StockSupported AND PartSupported AND WorkpiecePresent AND SawHome AND NOT SawAtEnd AND AxisStopped AND SawTravelMm <= 0.05 AND BladeStopped AND NOT BladeAtSpeed AND BladeSpeedRpm <= 1.0 AND ExtractionStopped AND StockReliefMm <= 0.05 AND PartReliefMm <= 0.05 AND GaugeAtInspect AND NOT GaugeAtCut AND GaugeStopped AND GaugePositionMm >= 24.9 AND GaugePositionMm <= 25.1 AND MeasurementStable AND ReferenceValid AND NOT InspectAlarm;
	InspectAck := (v_state = 203);
	InspectAbort := (v_state = 999);
	InspectRequest := 22;
END_FUNCTION_BLOCK