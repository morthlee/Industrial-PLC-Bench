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
		LowerClamped : BOOL;
		LowerOpen : BOOL;
		UpperHeld : BOOL;
		UpperReleased : BOOL;
		UpperPartPresent : BOOL;
		PartsOpen : BOOL;
		HeatContact : BOOL;
		JoinContact : BOOL;
		PlatenParked : BOOL;
		PlatenInPosition : BOOL;
		DriveReady : BOOL;
		DriveAlarm : BOOL;
		TemperatureValid : BOOL;
		MaterialPairQualified : BOOL;
		FacesPrepared : BOOL;
		PlatenTempC : REAL;
		ForceN : REAL;
		CollapseMm : REAL;
	END_VAR
	VAR_OUTPUT
		StateCode : DINT;
		Busy : BOOL;
		CycleDone : BOOL;
		Fault : BOOL;
		FaultCode : DINT;
		GoodCount : DINT;
		RejectCount : DINT;
		LowerClampCmd : BOOL;
		LowerReleaseCmd : BOOL;
		UpperGripCmd : BOOL;
		UpperReleaseCmd : BOOL;
		PlatenInCmd : BOOL;
		PlatenOutCmd : BOOL;
		HeatApproachCmd : BOOL;
		HeatHoldCmd : BOOL;
		PartsOpenCmd : BOOL;
		JoinCmd : BOOL;
		ForceHoldCmd : BOOL;
		HeaterEnable : BOOL;
		MotionAbort : BOOL;
		Quarantine : BOOL;
		QualityOK : BOOL;
		QualityNOK : BOOL;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_startEdge : BOOL;
		v_heatStarted : BOOL;
		v_melted : BOOL;
		v_separated : BOOL;
		v_plateCleared : BOOL;
		v_joined : BOOL;
		v_held : BOOL;
		v_weldQualified : BOOL;
		v_rejectLatched : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_faultCode : DINT;
		v_faultTriggered : BOOL;
		v_transitioned : BOOL;
		v_nextState : DINT;
		v_setHeatStarted : BOOL;
		v_setMelted : BOOL;
		v_setSeparated : BOOL;
		v_setPlateCleared : BOOL;
		v_setJoined : BOOL;
		v_setHeld : BOOL;
		v_setWeldQualified : BOOL;
		v_setRejectLatched : BOOL;
		v_hasSetHeatStarted : BOOL;
		v_hasSetMelted : BOOL;
		v_hasSetSeparated : BOOL;
		v_hasSetPlateCleared : BOOL;
		v_hasSetJoined : BOOL;
		v_hasSetHeld : BOOL;
		v_hasSetWeldQualified : BOOL;
		v_hasSetRejectLatched : BOOL;
		fb_edge : User_RiseEdge;
	END_VAR

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_faultTriggered := FALSE;
	v_faultCode := 0;

	IF v_state = 999 THEN
		v_resetGuard := (SafetyOK AND AirOK AND DriveReady AND NOT DriveAlarm AND TemperatureValid AND (PlatenTempC >= 0.0) AND (PlatenTempC <= 280.0) AND LowerOpen AND NOT LowerClamped AND UpperReleased AND NOT UpperHeld AND NOT WorkpiecePresent AND NOT UpperPartPresent AND PartsOpen AND NOT HeatContact AND NOT JoinContact AND PlatenParked AND NOT PlatenInPosition) AND (PlatenTempC = PlatenTempC) AND (PlatenTempC <= 3.4028234663852886E+38) AND (PlatenTempC >= -3.4028234663852886E+38) AND (ForceN = ForceN) AND (ForceN <= 3.4028234663852886E+38) AND (ForceN >= -3.4028234663852886E+38) AND (CollapseMm = CollapseMm) AND (CollapseMm <= 3.4028234663852886E+38) AND (CollapseMm >= -3.4028234663852886E+38);
		IF ResetCmd AND v_resetGuard THEN
			v_heatStarted := FALSE;
			v_melted := FALSE;
			v_separated := FALSE;
			v_plateCleared := FALSE;
			v_joined := FALSE;
			v_held := FALSE;
			v_weldQualified := FALSE;
			v_rejectLatched := FALSE;
			v_error := 0;
			v_state := 0;
		END_IF;
	ELSE
		IF NOT SafetyOK THEN
			v_faultCode := 1;
			v_faultTriggered := TRUE;
		ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
			v_faultCode := 2;
			v_faultTriggered := TRUE;
		ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
			v_faultCode := 3;
			v_faultTriggered := TRUE;
		ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
			v_faultCode := 4;
			v_faultTriggered := TRUE;
		ELSIF NOT (PlatenTempC = PlatenTempC) OR NOT (PlatenTempC <= 3.4028234663852886E+38) OR NOT (PlatenTempC >= -3.4028234663852886E+38) THEN
			v_faultCode := 900;
			v_faultTriggered := TRUE;
		ELSIF NOT (ForceN = ForceN) OR NOT (ForceN <= 3.4028234663852886E+38) OR NOT (ForceN >= -3.4028234663852886E+38) THEN
			v_faultCode := 901;
			v_faultTriggered := TRUE;
		ELSIF NOT (CollapseMm = CollapseMm) OR NOT (CollapseMm <= 3.4028234663852886E+38) OR NOT (CollapseMm >= -3.4028234663852886E+38) THEN
			v_faultCode := 902;
			v_faultTriggered := TRUE;
		ELSIF (NOT AirOK) OR (NOT DriveReady) OR DriveAlarm THEN
			v_faultCode := 5;
			v_faultTriggered := TRUE;
		ELSIF LowerClamped AND LowerOpen THEN
			v_faultCode := 6;
			v_faultTriggered := TRUE;
		ELSIF UpperHeld AND UpperReleased THEN
			v_faultCode := 7;
			v_faultTriggered := TRUE;
		ELSIF PlatenParked AND PlatenInPosition THEN
			v_faultCode := 8;
			v_faultTriggered := TRUE;
		ELSIF (PartsOpen AND (HeatContact OR JoinContact)) OR (HeatContact AND JoinContact) THEN
			v_faultCode := 9;
			v_faultTriggered := TRUE;
		ELSIF (NOT TemperatureValid) OR (PlatenTempC < 0.0) OR (PlatenTempC > 280.0) THEN
			v_faultCode := 10;
			v_faultTriggered := TRUE;
		ELSIF (ForceN < 0.0) OR (ForceN > 500.0) OR (CollapseMm < 0.0) OR (CollapseMm > 1.0) THEN
			v_faultCode := 11;
			v_faultTriggered := TRUE;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65)) AND NOT WorkpiecePresent THEN
			v_faultCode := 12;
			v_faultTriggered := TRUE;
		ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65)) AND NOT LowerClamped THEN
			v_faultCode := 13;
			v_faultTriggered := TRUE;
		ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50)) AND (NOT UpperHeld OR NOT UpperPartPresent) THEN
			v_faultCode := 14;
			v_faultTriggered := TRUE;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35)) AND (NOT MaterialPairQualified OR NOT FacesPrepared) THEN
			v_faultCode := 15;
			v_faultTriggered := TRUE;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND NOT (PlatenParked AND NOT PlatenInPosition) THEN
			v_faultCode := 16;
			v_faultTriggered := TRUE;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND NOT PartsOpen THEN
			v_faultCode := 17;
			v_faultTriggered := TRUE;
		ELSIF ((v_state = 30) OR (v_state = 35)) AND (NOT PlatenInPosition OR NOT (TemperatureValid AND (PlatenTempC >= 230.0) AND (PlatenTempC <= 250.0))) THEN
			v_faultCode := 18;
			v_faultTriggered := TRUE;
		ELSIF v_state = 35 AND (NOT HeatContact OR NOT ((ForceN >= 80.0) AND (ForceN <= 120.0))) THEN
			v_faultCode := 19;
			v_faultTriggered := TRUE;
		ELSIF v_state = 40 AND NOT v_separated AND NOT PlatenInPosition THEN
			v_faultCode := 20;
			v_faultTriggered := TRUE;
		ELSIF v_state = 40 AND v_separated AND NOT v_plateCleared AND NOT PartsOpen THEN
			v_faultCode := 21;
			v_faultTriggered := TRUE;
		ELSIF v_state = 40 AND v_plateCleared AND NOT (PlatenParked AND NOT PlatenInPosition) THEN
			v_faultCode := 22;
			v_faultTriggered := TRUE;
		ELSIF ((v_state = 50) OR (v_state = 60)) AND (NOT JoinContact OR NOT ((ForceN >= 350.0) AND (ForceN <= 450.0))) THEN
			v_faultCode := 23;
			v_faultTriggered := TRUE;
		ELSIF ((v_state = 65) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT UpperReleased OR UpperHeld) THEN
			v_faultCode := 24;
			v_faultTriggered := TRUE;
		END_IF;

		IF v_faultTriggered THEN
			v_error := v_faultCode;
			v_state := 999;
		ELSE
			v_transitioned := FALSE;
			v_nextState := v_state;
			v_hasSetHeatStarted := FALSE;
			v_hasSetMelted := FALSE;
			v_hasSetSeparated := FALSE;
			v_hasSetPlateCleared := FALSE;
			v_hasSetJoined := FALSE;
			v_hasSetHeld := FALSE;
			v_hasSetWeldQualified := FALSE;
			v_hasSetRejectLatched := FALSE;

			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND UpperPartPresent AND MaterialPairQualified AND FacesPrepared AND LowerOpen AND UpperReleased AND PartsOpen AND NOT HeatContact AND NOT JoinContact AND PlatenParked AND NOT PlatenInPosition AND TemperatureValid AND (PlatenTempC >= 230.0) AND (PlatenTempC <= 250.0) THEN
						v_nextState := 10;
						v_transitioned := TRUE;
						v_setHeatStarted := FALSE; v_hasSetHeatStarted := TRUE;
						v_setMelted := FALSE; v_hasSetMelted := TRUE;
						v_setSeparated := FALSE; v_hasSetSeparated := TRUE;
						v_setPlateCleared := FALSE; v_hasSetPlateCleared := TRUE;
						v_setJoined := FALSE; v_hasSetJoined := TRUE;
						v_setHeld := FALSE; v_hasSetHeld := TRUE;
						v_setWeldQualified := FALSE; v_hasSetWeldQualified := TRUE;
						v_setRejectLatched := FALSE; v_hasSetRejectLatched := TRUE;
					END_IF;
				10:
					IF LowerClamped AND UpperHeld THEN
						v_nextState := 20;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_transitioned := TRUE;
						v_error := 110;
					END_IF;
				20:
					IF PlatenInPosition THEN
						v_nextState := 30;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_transitioned := TRUE;
						v_error := 120;
					END_IF;
				30:
					IF HeatContact AND (ForceN >= 80.0) AND (ForceN <= 120.0) THEN
						v_nextState := 35;
						v_transitioned := TRUE;
						v_setHeatStarted := TRUE; v_hasSetHeatStarted := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_transitioned := TRUE;
						v_error := 130;
					END_IF;
				35:
					IF v_elapsedMs >= 2000 THEN
						v_nextState := 40;
						v_transitioned := TRUE;
						v_setMelted := TRUE; v_hasSetMelted := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_transitioned := TRUE;
						v_error := 135;
					END_IF;
				40:
					IF v_elapsedMs >= 1000 THEN
						v_nextState := 999;
						v_transitioned := TRUE;
						v_error := 140;
					ELSIF v_separated AND v_plateCleared AND JoinContact AND (ForceN >= 350.0) AND (ForceN <= 450.0) THEN
						v_nextState := 50;
						v_transitioned := TRUE;
						v_setJoined := TRUE; v_hasSetJoined := TRUE;
					ELSIF v_separated AND NOT v_plateCleared AND PlatenParked AND NOT PlatenInPosition THEN
						v_nextState := 40;
						v_transitioned := TRUE;
						v_setPlateCleared := TRUE; v_hasSetPlateCleared := TRUE;
					ELSIF NOT v_separated AND PartsOpen THEN
						v_nextState := 40;
						v_transitioned := TRUE;
						v_setSeparated := TRUE; v_hasSetSeparated := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_transitioned := TRUE;
						v_error := 140;
					END_IF;
				50:
					IF v_elapsedMs >= 3000 AND (CollapseMm >= 0.4) AND (CollapseMm <= 0.7) THEN
						v_nextState := 60;
						v_transitioned := TRUE;
						v_setHeld := TRUE; v_hasSetHeld := TRUE;
						v_setWeldQualified := TRUE; v_hasSetWeldQualified := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_nextState := 60;
						v_transitioned := TRUE;
						v_setHeld := TRUE; v_hasSetHeld := TRUE;
						v_setRejectLatched := TRUE; v_hasSetRejectLatched := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_transitioned := TRUE;
						v_error := 150;
					END_IF;
				60:
					IF UpperReleased AND NOT UpperHeld THEN
						v_nextState := 65;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_transitioned := TRUE;
						v_error := 160;
					END_IF;
				65:
					IF PartsOpen AND NOT JoinContact THEN
						v_nextState := 80;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_transitioned := TRUE;
						v_error := 165;
					END_IF;
				80:
					IF LowerOpen AND v_rejectLatched THEN
						v_nextState := 91;
						v_transitioned := TRUE;
					ELSIF LowerOpen AND v_weldQualified AND v_held AND NOT v_rejectLatched THEN
						v_nextState := 90;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_transitioned := TRUE;
						v_error := 180;
					END_IF;
				90:
					IF CycleAck AND NOT WorkpiecePresent THEN
						v_nextState := 0;
						v_transitioned := TRUE;
					END_IF;
				91:
					IF CycleAck AND NOT WorkpiecePresent THEN
						v_nextState := 0;
						v_transitioned := TRUE;
					END_IF;
			END_CASE;

			IF v_transitioned THEN
				v_state := v_nextState;
				IF v_hasSetHeatStarted THEN v_heatStarted := v_setHeatStarted; END_IF;
				IF v_hasSetMelted THEN v_melted := v_setMelted; END_IF;
				IF v_hasSetSeparated THEN v_separated := v_setSeparated; END_IF;
				IF v_hasSetPlateCleared THEN v_plateCleared := v_setPlateCleared; END_IF;
				IF v_hasSetJoined THEN v_joined := v_setJoined; END_IF;
				IF v_hasSetHeld THEN v_held := v_setHeld; END_IF;
				IF v_hasSetWeldQualified THEN v_weldQualified := v_setWeldQualified; END_IF;
				IF v_hasSetRejectLatched THEN v_rejectLatched := v_setRejectLatched; END_IF;
			END_IF;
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
	LowerClampCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65));
	LowerReleaseCmd := (v_state = 80) AND PartsOpen AND NOT HeatContact AND NOT JoinContact AND PlatenParked AND NOT PlatenInPosition AND UpperReleased AND NOT UpperHeld;
	UpperGripCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 50));
	UpperReleaseCmd := (v_state = 60) AND v_held AND PlatenParked AND NOT PlatenInPosition;
	PlatenInCmd := (v_state = 20) AND PartsOpen AND LowerClamped AND UpperHeld AND WorkpiecePresent AND UpperPartPresent;
	PlatenOutCmd := (v_state = 40) AND v_separated AND NOT v_plateCleared AND PartsOpen AND LowerClamped AND UpperHeld AND WorkpiecePresent AND UpperPartPresent;
	HeatApproachCmd := (v_state = 30) AND PlatenInPosition AND LowerClamped AND UpperHeld AND WorkpiecePresent AND UpperPartPresent AND TemperatureValid AND (PlatenTempC >= 230.0) AND (PlatenTempC <= 250.0);
	HeatHoldCmd := (v_state = 35);
	PartsOpenCmd := ((v_state = 40) AND NOT v_separated AND PlatenInPosition AND LowerClamped AND UpperHeld AND WorkpiecePresent AND UpperPartPresent) OR ((v_state = 65) AND UpperReleased AND NOT UpperHeld AND PlatenParked AND NOT PlatenInPosition);
	JoinCmd := (v_state = 40) AND v_separated AND v_plateCleared AND PlatenParked AND NOT PlatenInPosition AND LowerClamped AND UpperHeld AND WorkpiecePresent AND UpperPartPresent;
	ForceHoldCmd := ((v_state = 50) OR (v_state = 60));
	HeaterEnable := (v_state <> 999);
	MotionAbort := (v_state = 999);
	Quarantine := v_rejectLatched OR ((v_state = 999) AND v_heatStarted);
	QualityOK := (v_state = 90);
	QualityNOK := (v_state = 91);

END_FUNCTION_BLOCK