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
		FixtureClean : BOOL;
		PlateLocated : BOOL;
		BothZonesCovered : BOOL;
		HoldingPlanQualified : BOOL;
		SealBoundaryQualified : BOOL;
		GeneratorReady : BOOL;
		SeparatorOK : BOOL;
		ValveAOpen : BOOL;
		ValveAClosed : BOOL;
		ValveBOpen : BOOL;
		ValveBClosed : BOOL;
		VentClosed : BOOL;
		CNCReady : BOOL;
		CNCBusy : BOOL;
		CNCDone : BOOL;
		CNCAlarm : BOOL;
		ToolHome : BOOL;
		SpindleStopped : BOOL;
		CuttingMotion : BOOL;
		RecordComplete : BOOL;
		PathComplete : BOOL;
		ProcessAccepted : BOOL;
		AmbientKpa : REAL;
		ZoneAKpa : REAL;
		ZoneBKpa : REAL;
		DepthMm : REAL;
		PeakLoadPct : REAL;
		CNCRecipe : DINT;
	END_VAR
	VAR_OUTPUT
		StateCode : DINT;
		Busy : BOOL;
		CycleDone : BOOL;
		Fault : BOOL;
		FaultCode : DINT;
		GoodCount : DINT;
		RejectCount : DINT;
		GeneratorCmd : BOOL;
		ValveAOpenCmd : BOOL;
		ValveACloseCmd : BOOL;
		ValveBOpenCmd : BOOL;
		ValveBCloseCmd : BOOL;
		VentCmd : BOOL;
		CNCExecute : BOOL;
		CNCPermit : BOOL;
		CNCAck : BOOL;
		CNCAbort : BOOL;
		QualityOK : BOOL;
		QualityNOK : BOOL;
		Quarantine : BOOL;
		CNCRequest : DINT;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_Evacuated : BOOL;
		v_AHeld : BOOL;
		v_ARestored : BOOL;
		v_BHeld : BOOL;
		v_BRestored : BOOL;
		v_CutStarted : BOOL;
		v_RecordSeen : BOOL;
		v_CutQualified : BOOL;
		v_ToolReturned : BOOL;
		v_SupplyIsolated : BOOL;
		v_RejectLatched : BOOL;
		fb_edge : User_RisingEdge;
	END_VAR

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	IF v_state = 999 THEN
		IF ResetCmd AND (SafetyOK AND NOT CNCAlarm AND NOT WorkpiecePresent AND GeneratorReady AND SeparatorOK AND ValveAClosed AND NOT ValveAOpen AND ValveBClosed AND NOT ValveBOpen AND VentClosed AND (AmbientKpa - ZoneAKpa) <= 2.0 AND (AmbientKpa - ZoneBKpa) <= 2.0 AND CNCReady AND NOT CNCBusy AND NOT CNCDone AND ToolHome AND SpindleStopped AND NOT CuttingMotion) AND (AmbientKpa = AmbientKpa AND AmbientKpa <= 3.4028234663852886e38 AND AmbientKpa >= -3.4028234663852886e38) AND (ZoneAKpa = ZoneAKpa AND ZoneAKpa <= 3.4028234663852886e38 AND ZoneAKpa >= -3.4028234663852886e38) AND (ZoneBKpa = ZoneBKpa AND ZoneBKpa <= 3.4028234663852886e38 AND ZoneBKpa >= -3.4028234663852886e38) AND (DepthMm = DepthMm AND DepthMm <= 3.4028234663852886e38 AND DepthMm >= -3.4028234663852886e38) AND (PeakLoadPct = PeakLoadPct AND PeakLoadPct <= 3.4028234663852886e38 AND PeakLoadPct >= -3.4028234663852886e38) THEN
			v_Evacuated := FALSE;
			v_AHeld := FALSE;
			v_ARestored := FALSE;
			v_BHeld := FALSE;
			v_BRestored := FALSE;
			v_CutStarted := FALSE;
			v_RecordSeen := FALSE;
			v_CutQualified := FALSE;
			v_ToolReturned := FALSE;
			v_SupplyIsolated := FALSE;
			v_RejectLatched := FALSE;
			v_error := 0;
			v_state := 0;
		END_IF;
	ELSIF NOT SafetyOK THEN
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
	ELSIF NOT (AmbientKpa = AmbientKpa AND AmbientKpa <= 3.4028234663852886e38 AND AmbientKpa >= -3.4028234663852886e38) THEN
		v_error := 900;
		v_state := 999;
	ELSIF NOT (ZoneAKpa = ZoneAKpa AND ZoneAKpa <= 3.4028234663852886e38 AND ZoneAKpa >= -3.4028234663852886e38) THEN
		v_error := 901;
		v_state := 999;
	ELSIF NOT (ZoneBKpa = ZoneBKpa AND ZoneBKpa <= 3.4028234663852886e38 AND ZoneBKpa >= -3.4028234663852886e38) THEN
		v_error := 902;
		v_state := 999;
	ELSIF NOT (DepthMm = DepthMm AND DepthMm <= 3.4028234663852886e38 AND DepthMm >= -3.4028234663852886e38) THEN
		v_error := 903;
		v_state := 999;
	ELSIF NOT (PeakLoadPct = PeakLoadPct AND PeakLoadPct <= 3.4028234663852886e38 AND PeakLoadPct >= -3.4028234663852886e38) THEN
		v_error := 904;
		v_state := 999;
	ELSIF CNCAlarm THEN
		v_error := 5;
		v_state := 999;
	ELSIF (ValveAOpen AND ValveAClosed) OR (ValveBOpen AND ValveBClosed) THEN
		v_error := 6;
		v_state := 999;
	ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND NOT (WorkpiecePresent AND FixtureClean AND PlateLocated AND BothZonesCovered AND HoldingPlanQualified AND SealBoundaryQualified) THEN
		v_error := 7;
		v_state := 999;
	ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND NOT (GeneratorReady AND SeparatorOK) THEN
		v_error := 8;
		v_state := 999;
	ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND NOT VentClosed THEN
		v_error := 9;
		v_state := 999;
	ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND NOT ((AmbientKpa - ZoneAKpa) >= 70.0 AND (AmbientKpa - ZoneBKpa) >= 70.0) THEN
		v_error := 10;
		v_state := 999;
	ELSIF v_state = 25 AND (NOT ValveAClosed OR ValveAOpen OR NOT ((AmbientKpa - ZoneAKpa) >= 75.0)) THEN
		v_error := 11;
		v_state := 999;
	ELSIF v_state = 45 AND (NOT ValveBClosed OR ValveBOpen OR NOT ((AmbientKpa - ZoneBKpa) >= 75.0)) THEN
		v_error := 12;
		v_state := 999;
	ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35)) AND (NOT ValveBOpen OR ValveBClosed) THEN
		v_error := 13;
		v_state := 999;
	ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND (NOT ValveAOpen OR ValveAClosed) THEN
		v_error := 14;
		v_state := 999;
	ELSIF ((v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND NOT (ValveAOpen AND NOT ValveAClosed AND ValveBOpen AND NOT ValveBClosed) THEN
		v_error := 15;
		v_state := 999;
	ELSIF v_state = 55 AND NOT ((AmbientKpa - ZoneAKpa) >= 75.0 AND (AmbientKpa - ZoneBKpa) >= 75.0) THEN
		v_error := 16;
		v_state := 999;
	ELSIF ((v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND NOT (ValveAClosed AND NOT ValveAOpen AND ValveBClosed AND NOT ValveBOpen) THEN
		v_error := 17;
		v_state := 999;
	ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND NOT (ToolHome AND SpindleStopped AND NOT CuttingMotion) THEN
		v_error := 18;
		v_state := 999;
	ELSIF CNCBusy AND CNCDone THEN
		v_error := 19;
		v_state := 999;
	ELSIF CNCBusy AND ((v_state <> 60) AND (v_state <> 65) AND (v_state <> 70)) THEN
		v_error := 20;
		v_state := 999;
	ELSIF CNCDone AND ((v_state <> 65) AND (v_state <> 70)) THEN
		v_error := 21;
		v_state := 999;
	ELSIF v_state = 65 AND NOT CNCBusy AND NOT CNCDone THEN
		v_error := 22;
		v_state := 999;
	ELSIF ((v_state = 65) OR (v_state = 70)) AND CNCDone AND (CNCRecipe <> 30 OR NOT RecordComplete) THEN
		v_error := 23;
		v_state := 999;
	ELSIF ((v_state <> 60) AND (v_state <> 65) AND (v_state <> 70) AND (v_state <> 999)) AND NOT (CNCReady AND NOT CNCBusy AND NOT CNCDone) THEN
		v_error := 24;
		v_state := 999;
	ELSIF (AmbientKpa < 80.0) OR (AmbientKpa > 110.0) OR (ZoneAKpa < 0.0) OR (ZoneBKpa < 0.0) OR (ZoneAKpa > 120.0) OR (ZoneBKpa > 120.0) THEN
		v_error := 25;
		v_state := 999;
	ELSIF (DepthMm < 0.0) OR (DepthMm > 2.5) OR (PeakLoadPct < 0.0) OR (PeakLoadPct > 95.0) THEN
		v_error := 26;
		v_state := 999;
	ELSE
		CASE v_state OF
			0:
				IF AutoMode AND v_startEdge AND WorkpiecePresent AND FixtureClean AND PlateLocated AND BothZonesCovered AND HoldingPlanQualified AND SealBoundaryQualified AND GeneratorReady AND SeparatorOK AND ValveAClosed AND NOT ValveAOpen AND ValveBClosed AND NOT ValveBOpen AND VentClosed AND (AmbientKpa - ZoneAKpa) <= 2.0 AND (AmbientKpa - ZoneBKpa) <= 2.0 AND CNCReady AND NOT CNCBusy AND NOT CNCDone AND ToolHome AND SpindleStopped AND NOT CuttingMotion THEN
					v_state := 10;
					v_Evacuated := FALSE;
					v_AHeld := FALSE;
					v_ARestored := FALSE;
					v_BHeld := FALSE;
					v_BRestored := FALSE;
					v_CutStarted := FALSE;
					v_RecordSeen := FALSE;
					v_CutQualified := FALSE;
					v_ToolReturned := FALSE;
					v_SupplyIsolated := FALSE;
					v_RejectLatched := FALSE;
				END_IF;
			10:
				IF ValveAOpen AND NOT ValveAClosed AND ValveBOpen AND NOT ValveBClosed AND VentClosed AND (AmbientKpa - ZoneAKpa) >= 80.0 AND (AmbientKpa - ZoneBKpa) >= 80.0 THEN
					v_state := 20;
					v_Evacuated := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 110;
				END_IF;
			20:
				IF ValveAClosed AND NOT ValveAOpen THEN
					v_state := 25;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 120;
				END_IF;
			25:
				IF v_elapsedMs >= 500 THEN
					v_state := 30;
					v_AHeld := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 125;
				END_IF;
			30:
				IF ValveAOpen AND NOT ValveAClosed AND (AmbientKpa - ZoneAKpa) >= 80.0 THEN
					v_state := 35;
					v_ARestored := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 130;
				END_IF;
			35:
				IF (AmbientKpa - ZoneAKpa) >= 80.0 AND (AmbientKpa - ZoneBKpa) >= 80.0 THEN
					v_state := 40;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 135;
				END_IF;
			40:
				IF ValveBClosed AND NOT ValveBOpen THEN
					v_state := 45;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 140;
				END_IF;
			45:
				IF v_elapsedMs >= 500 THEN
					v_state := 50;
					v_BHeld := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 145;
				END_IF;
			50:
				IF ValveAOpen AND NOT ValveAClosed AND ValveBOpen AND NOT ValveBClosed AND (AmbientKpa - ZoneAKpa) >= 75.0 AND (AmbientKpa - ZoneBKpa) >= 75.0 THEN
					v_state := 55;
					v_BRestored := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 150;
				END_IF;
			55:
				IF v_elapsedMs >= 200 THEN
					v_state := 60;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 155;
				END_IF;
			60:
				IF CNCBusy THEN
					v_state := 65;
					v_CutStarted := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 160;
				END_IF;
			65:
				IF CNCDone AND NOT CNCBusy AND PathComplete AND ProcessAccepted AND DepthMm >= 1.95 AND DepthMm <= 2.05 AND PeakLoadPct <= 70.0 THEN
					v_state := 70;
					v_RecordSeen := TRUE;
					v_CutQualified := TRUE;
				ELSIF CNCDone AND NOT CNCBusy THEN
					v_state := 70;
					v_RecordSeen := TRUE;
					v_RejectLatched := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 165;
				END_IF;
			70:
				IF CNCReady AND NOT CNCBusy AND NOT CNCDone THEN
					v_state := 75;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 170;
				END_IF;
			75:
				IF ToolHome AND SpindleStopped AND NOT CuttingMotion THEN
					v_state := 80;
					v_ToolReturned := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 175;
				END_IF;
			80:
				IF ValveAClosed AND NOT ValveAOpen AND ValveBClosed AND NOT ValveBOpen THEN
					v_state := 85;
					v_SupplyIsolated := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 180;
				END_IF;
			85:
				IF (AmbientKpa - ZoneAKpa) <= 2.0 AND (AmbientKpa - ZoneBKpa) <= 2.0 AND v_RejectLatched THEN
					v_state := 91;
				ELSIF (AmbientKpa - ZoneAKpa) <= 2.0 AND (AmbientKpa - ZoneBKpa) <= 2.0 AND v_CutQualified AND NOT v_RejectLatched THEN
					v_state := 90;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 185;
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

	IF v_state <> v_oldState THEN
		v_elapsedMs := 0;
		IF v_state = 90 THEN
			v_goodCount := v_goodCount + 1;
		ELSIF v_state = 91 THEN
			v_rejectCount := v_rejectCount + 1;
		END_IF;
	END_IF;

	StateCode := v_state;
	IF ((v_state = 0) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999)) THEN
		Busy := FALSE;
	ELSE
		Busy := TRUE;
	END_IF;
	IF (v_state = 90) OR (v_state = 91) THEN
		CycleDone := TRUE;
	ELSE
		CycleDone := FALSE;
	END_IF;
	IF v_state = 999 THEN
		Fault := TRUE;
	ELSE
		Fault := FALSE;
	END_IF;
	FaultCode := v_error;
	GoodCount := v_goodCount;
	RejectCount := v_rejectCount;
	IF ((v_state = 0) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) THEN
		GeneratorCmd := FALSE;
	ELSE
		GeneratorCmd := GeneratorReady AND SeparatorOK;
	END_IF;
	IF ((v_state = 10) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) OR (v_state = 999 AND GeneratorReady AND SeparatorOK) THEN
		ValveAOpenCmd := TRUE;
	ELSE
		ValveAOpenCmd := FALSE;
	END_IF;
	IF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) OR (v_state = 999 AND GeneratorReady AND SeparatorOK) THEN
		ValveBOpenCmd := TRUE;
	ELSE
		ValveBOpenCmd := FALSE;
	END_IF;
	IF ((v_state = 0) OR (v_state = 20) OR (v_state = 25) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) OR (v_state = 999 AND NOT (GeneratorReady AND SeparatorOK)) THEN
		ValveACloseCmd := TRUE;
	ELSE
		ValveACloseCmd := FALSE;
	END_IF;
	IF ((v_state = 0) OR (v_state = 40) OR (v_state = 45) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) OR (v_state = 999 AND NOT (GeneratorReady AND SeparatorOK)) THEN
		ValveBCloseCmd := TRUE;
	ELSE
		ValveBCloseCmd := FALSE;
	END_IF;
	IF v_state = 85 AND ValveAClosed AND NOT ValveAOpen AND ValveBClosed AND NOT ValveBOpen AND ToolHome AND SpindleStopped AND NOT CuttingMotion AND CNCReady AND NOT CNCBusy AND NOT CNCDone THEN
		VentCmd := TRUE;
	ELSE
		VentCmd := FALSE;
	END_IF;
	IF v_state = 60 AND WorkpiecePresent AND FixtureClean AND PlateLocated AND BothZonesCovered AND HoldingPlanQualified AND SealBoundaryQualified AND GeneratorReady AND SeparatorOK AND ValveAOpen AND NOT ValveAClosed AND ValveBOpen AND NOT ValveBClosed AND VentClosed AND (AmbientKpa - ZoneAKpa) >= 75.0 AND (AmbientKpa - ZoneBKpa) >= 75.0 AND ToolHome AND SpindleStopped AND NOT CuttingMotion THEN
		CNCExecute := TRUE;
	ELSE
		CNCExecute := FALSE;
	END_IF;
	IF ((v_state = 60) OR (v_state = 65)) AND WorkpiecePresent AND FixtureClean AND PlateLocated AND BothZonesCovered AND HoldingPlanQualified AND SealBoundaryQualified AND GeneratorReady AND SeparatorOK AND ValveAOpen AND NOT ValveAClosed AND ValveBOpen AND NOT ValveBClosed AND VentClosed AND (AmbientKpa - ZoneAKpa) >= 70.0 AND (AmbientKpa - ZoneBKpa) >= 70.0 THEN
		CNCPermit := TRUE;
	ELSE
		CNCPermit := FALSE;
	END_IF;
	IF v_state = 70 THEN
		CNCAck := TRUE;
	ELSE
		CNCAck := FALSE;
	END_IF;
	IF v_state = 999 THEN
		CNCAbort := TRUE;
	ELSE
		CNCAbort := FALSE;
	END_IF;
	CNCRequest := 30;
	IF v_state = 90 THEN
		QualityOK := TRUE;
	ELSE
		QualityOK := FALSE;
	END_IF;
	IF v_state = 91 THEN
		QualityNOK := TRUE;
	ELSE
		QualityNOK := FALSE;
	END_IF;
	IF v_RejectLatched OR (v_state = 999 AND v_CutStarted) THEN
		Quarantine := TRUE;
	ELSE
		Quarantine := FALSE;
	END_IF;
END_FUNCTION_BLOCK