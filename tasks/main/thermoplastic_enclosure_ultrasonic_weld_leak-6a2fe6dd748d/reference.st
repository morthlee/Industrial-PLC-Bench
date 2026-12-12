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
		HornHome : BOOL;
		HornContact : BOOL;
		AxisStopped : BOOL;
		DriveReady : BOOL;
		DriveAlarm : BOOL;
		AcousticGuardClosed : BOOL;
		PartsSeated : BOOL;
		MaterialMatched : BOOL;
		EnergyDirectorPresent : BOOL;
		ToolingQualified : BOOL;
		GeneratorReady : BOOL;
		GeneratorBusy : BOOL;
		GeneratorDone : BOOL;
		GeneratorAlarm : BOOL;
		SonicsActive : BOOL;
		JointSolidified : BOOL;
		ForceN : REAL;
		WeldEnergyJ : REAL;
		CollapseMm : REAL;
		WeldTimeMs : DINT;
		GeneratorRecipe : DINT;
		LeakReady : BOOL;
		LeakBusy : BOOL;
		LeakDone : BOOL;
		LeakAlarm : BOOL;
		ConnectorClear : BOOL;
		LeakReferenceValid : BOOL;
		PartTestReady : BOOL;
		LeakRecipe : DINT;
		ResidualPressureKPa : REAL;
		TestPressureKPa : REAL;
		LeakDropPa : REAL;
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
		ForceHoldCmd : BOOL;
		UnloadCmd : BOOL;
		RetractCmd : BOOL;
		WeldExecute : BOOL;
		GeneratorAck : BOOL;
		GeneratorAbort : BOOL;
		AxisAbort : BOOL;
		Quarantine : BOOL;
		QualityOK : BOOL;
		QualityNOK : BOOL;
		WeldRequest : DINT;
		LeakExecute : BOOL;
		LeakAck : BOOL;
		LeakAbort : BOOL;
		LeakRequest : DINT;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_triggerReached : BOOL;
		v_weldStarted : BOOL;
		v_sonicsSeen : BOOL;
		v_weldQualified : BOOL;
		v_held : BOOL;
		v_unloaded : BOOL;
		v_rejectLatched : BOOL;
		v_leakQualified : BOOL;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_faultTriggered : BOOL;
		v_faultCode : DINT;
		v_transitionTarget : DINT;
		v_transitionSet : BOOL;
		v_setTriggerReached : BOOL;
		v_setWeldStarted : BOOL;
		v_setSonicsSeen : BOOL;
		v_setWeldQualified : BOOL;
		v_setHeld : BOOL;
		v_setUnloaded : BOOL;
		v_setRejectLatched : BOOL;
		v_setLeakQualified : BOOL;
		fb_edge : User_RisingEdge;
	END_VAR

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	v_resetGuard := (SafetyOK AND AirOK AND DriveReady AND NOT DriveAlarm AND NOT GeneratorAlarm AND ClampOpen AND NOT ClampClosed AND NOT WorkpiecePresent AND HornHome AND NOT HornContact AND AxisStopped AND (ForceN <= 5.0) AND GeneratorReady AND NOT GeneratorBusy AND NOT GeneratorDone AND NOT SonicsActive AND LeakReady AND ConnectorClear AND NOT LeakBusy AND NOT LeakDone AND (ResidualPressureKPa <= 5.0) AND LeakReferenceValid AND NOT LeakAlarm) AND (ForceN = ForceN) AND (ForceN <= 3.4028234663852886e38) AND (ForceN >= -3.4028234663852886e38) AND (WeldEnergyJ = WeldEnergyJ) AND (WeldEnergyJ <= 3.4028234663852886e38) AND (WeldEnergyJ >= -3.4028234663852886e38) AND (CollapseMm = CollapseMm) AND (CollapseMm <= 3.4028234663852886e38) AND (CollapseMm >= -3.4028234663852886e38) AND (ResidualPressureKPa = ResidualPressureKPa) AND (ResidualPressureKPa <= 3.4028234663852886e38) AND (ResidualPressureKPa >= -3.4028234663852886e38) AND (TestPressureKPa = TestPressureKPa) AND (TestPressureKPa <= 3.4028234663852886e38) AND (TestPressureKPa >= -3.4028234663852886e38) AND (LeakDropPa = LeakDropPa) AND (LeakDropPa <= 3.4028234663852886e38) AND (LeakDropPa >= -3.4028234663852886e38);

	v_faultTriggered := FALSE;
	v_faultCode := 0;

	IF v_state = 999 THEN
		IF ResetCmd AND v_resetGuard THEN
			v_state := 0;
			v_error := 0;
			v_triggerReached := FALSE;
			v_weldStarted := FALSE;
			v_sonicsSeen := FALSE;
			v_weldQualified := FALSE;
			v_held := FALSE;
			v_unloaded := FALSE;
			v_rejectLatched := FALSE;
			v_leakQualified := FALSE;
		END_IF;
	ELSE
		IF NOT SafetyOK THEN
			v_faultTriggered := TRUE;
			v_faultCode := 1;
		ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 2;
		ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 3;
		ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 4;
		ELSIF NOT (ForceN = ForceN) OR NOT (ForceN <= 3.4028234663852886e38) OR NOT (ForceN >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 900;
		ELSIF NOT (WeldEnergyJ = WeldEnergyJ) OR NOT (WeldEnergyJ <= 3.4028234663852886e38) OR NOT (WeldEnergyJ >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 901;
		ELSIF NOT (CollapseMm = CollapseMm) OR NOT (CollapseMm <= 3.4028234663852886e38) OR NOT (CollapseMm >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 902;
		ELSIF NOT (ResidualPressureKPa = ResidualPressureKPa) OR NOT (ResidualPressureKPa <= 3.4028234663852886e38) OR NOT (ResidualPressureKPa >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 903;
		ELSIF NOT (TestPressureKPa = TestPressureKPa) OR NOT (TestPressureKPa <= 3.4028234663852886e38) OR NOT (TestPressureKPa >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 904;
		ELSIF NOT (LeakDropPa = LeakDropPa) OR NOT (LeakDropPa <= 3.4028234663852886e38) OR NOT (LeakDropPa >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 905;
		ELSIF (NOT AirOK) OR (NOT DriveReady) OR DriveAlarm OR GeneratorAlarm THEN
			v_faultTriggered := TRUE;
			v_faultCode := 5;
		ELSIF ((ClampClosed AND ClampOpen) OR (HornHome AND HornContact)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 6;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80)) AND ((NOT WorkpiecePresent) OR (NOT PartsSeated) OR (NOT AcousticGuardClosed) OR (NOT (MaterialMatched AND EnergyDirectorPresent AND ToolingQualified))) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 7;
		ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND (NOT ClampClosed) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 8;
		ELSIF ((v_state = 25) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50)) AND (NOT (HornContact AND (NOT HornHome) AND (ForceN >= 80.0))) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 9;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT (HornHome AND (NOT HornContact) AND AxisStopped AND (ForceN <= 5.0))) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 10;
		ELSIF ((v_state <> 40) AND (v_state <> 41) AND (v_state <> 999)) AND SonicsActive THEN
			v_faultTriggered := TRUE;
			v_faultCode := 11;
		ELSIF ((v_state = 60) OR (v_state = 70) OR (v_state = 80)) AND (NOT JointSolidified) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 12;
		ELSIF (v_state = 70) AND (ForceN > 5.0) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 13;
		ELSIF (ForceN < 0.0) OR (ForceN > 250.0) OR (WeldEnergyJ < 0.0) OR (WeldEnergyJ > 300.0) OR (CollapseMm < 0.0) OR (CollapseMm > 0.8) OR (WeldTimeMs < 0) OR (WeldTimeMs > 2000) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 14;
		ELSIF GeneratorBusy AND GeneratorDone THEN
			v_faultTriggered := TRUE;
			v_faultCode := 15;
		ELSIF GeneratorBusy AND ((v_state <> 40) AND (v_state <> 41) AND (v_state <> 42)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 16;
		ELSIF GeneratorDone AND ((v_state <> 41) AND (v_state <> 42)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 17;
		ELSIF (v_state = 41) AND (NOT GeneratorBusy) AND (NOT GeneratorDone) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 18;
		ELSIF ((v_state = 41) OR (v_state = 42)) AND GeneratorDone AND (GeneratorRecipe <> 4) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 19;
		ELSIF ((v_state <> 40) AND (v_state <> 41) AND (v_state <> 42) AND (v_state <> 999)) AND (NOT (GeneratorReady AND (NOT GeneratorBusy) AND (NOT GeneratorDone) AND (NOT SonicsActive))) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 20;
		ELSIF LeakAlarm OR (NOT LeakReferenceValid) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 700;
		ELSIF (ResidualPressureKPa < -1.0) OR (ResidualPressureKPa > 40.0) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 701;
		ELSIF LeakBusy AND LeakDone THEN
			v_faultTriggered := TRUE;
			v_faultCode := 702;
		ELSIF LeakBusy AND ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 703;
		ELSIF LeakDone AND ((v_state <> 211) AND (v_state <> 212)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 704;
		ELSIF (v_state = 211) AND (NOT LeakBusy) AND (NOT LeakDone) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 705;
		ELSIF ((v_state = 211) OR (v_state = 212)) AND LeakDone AND (LeakRecipe <> 7) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 706;
		ELSIF ((v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND (NOT (ClampClosed AND (NOT ClampOpen) AND WorkpiecePresent AND PartsSeated AND AcousticGuardClosed AND JointSolidified AND HornHome AND (NOT HornContact) AND AxisStopped AND (ForceN <= 5.0))) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 707;
		ELSIF ((v_state <> 210) AND (v_state <> 211) AND (v_state <> 212) AND (v_state <> 999)) AND (NOT (LeakReady AND ConnectorClear AND (NOT LeakBusy) AND (NOT LeakDone) AND (ResidualPressureKPa <= 5.0))) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 708;
		ELSIF ((v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND (NOT PartTestReady) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 709;
		ELSIF (TestPressureKPa < 0.0) OR (TestPressureKPa > 40.0) OR (LeakDropPa < -10.0) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 710;
		END_IF;

		IF v_faultTriggered THEN
			v_state := 999;
			v_error := v_faultCode;
		ELSE
			v_transitionTarget := v_state;
			v_transitionSet := FALSE;
			v_setTriggerReached := v_triggerReached;
			v_setWeldStarted := v_weldStarted;
			v_setSonicsSeen := v_sonicsSeen;
			v_setWeldQualified := v_weldQualified;
			v_setHeld := v_held;
			v_setUnloaded := v_unloaded;
			v_setRejectLatched := v_rejectLatched;
			v_setLeakQualified := v_leakQualified;

			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND PartsSeated AND ClampOpen AND AcousticGuardClosed AND HornHome AND (NOT HornContact) AND AxisStopped AND (ForceN <= 5.0) AND GeneratorReady AND (NOT GeneratorBusy) AND (NOT GeneratorDone) AND (NOT SonicsActive) AND MaterialMatched AND EnergyDirectorPresent AND ToolingQualified AND LeakReady AND ConnectorClear AND (NOT LeakBusy) AND (NOT LeakDone) AND (ResidualPressureKPa <= 5.0) THEN
						v_transitionTarget := 10;
						v_transitionSet := TRUE;
						v_setTriggerReached := FALSE;
						v_setWeldStarted := FALSE;
						v_setSonicsSeen := FALSE;
						v_setWeldQualified := FALSE;
						v_setHeld := FALSE;
						v_setUnloaded := FALSE;
						v_setRejectLatched := FALSE;
						v_setLeakQualified := FALSE;
					END_IF;
				10:
					IF ClampClosed THEN
						v_transitionTarget := 20;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 4000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_error := 110;
					END_IF;
				20:
					IF HornContact AND (ForceN >= 100.0) THEN
						v_transitionTarget := 25;
						v_transitionSet := TRUE;
						v_setTriggerReached := TRUE;
					ELSIF v_elapsedMs >= 4000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_error := 120;
					END_IF;
				25:
					IF GeneratorReady AND (NOT GeneratorBusy) AND (NOT GeneratorDone) AND (NOT SonicsActive) THEN
						v_transitionTarget := 40;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 4000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_error := 125;
					END_IF;
				40:
					IF GeneratorBusy THEN
						v_transitionTarget := 41;
						v_transitionSet := TRUE;
						v_setWeldStarted := TRUE;
					ELSIF v_elapsedMs >= 4000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_error := 140;
					END_IF;
				41:
					IF SonicsActive AND (NOT v_sonicsSeen) THEN
						v_transitionTarget := 41;
						v_transitionSet := TRUE;
						v_setSonicsSeen := TRUE;
					ELSIF GeneratorDone AND (NOT GeneratorBusy) AND (NOT SonicsActive) AND v_sonicsSeen AND (WeldEnergyJ >= 190.0) AND (WeldEnergyJ <= 210.0) AND (CollapseMm >= 0.2) AND (CollapseMm <= 0.4) AND (WeldTimeMs >= 200) AND (WeldTimeMs <= 1000) THEN
						v_transitionTarget := 42;
						v_transitionSet := TRUE;
						v_setWeldQualified := TRUE;
					ELSIF GeneratorDone AND (NOT GeneratorBusy) AND (NOT SonicsActive) THEN
						v_transitionTarget := 42;
						v_transitionSet := TRUE;
						v_setRejectLatched := TRUE;
					ELSIF v_elapsedMs >= 4000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_error := 141;
					END_IF;
				42:
					IF GeneratorReady AND (NOT GeneratorBusy) AND (NOT GeneratorDone) AND (NOT SonicsActive) THEN
						v_transitionTarget := 50;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 4000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_error := 142;
					END_IF;
				50:
					IF v_elapsedMs >= 400 AND JointSolidified THEN
						v_transitionTarget := 60;
						v_transitionSet := TRUE;
						v_setHeld := TRUE;
					ELSIF v_elapsedMs >= 4000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_error := 150;
					END_IF;
				60:
					IF ForceN <= 5.0 THEN
						v_transitionTarget := 70;
						v_transitionSet := TRUE;
						v_setUnloaded := TRUE;
					ELSIF v_elapsedMs >= 4000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_error := 160;
					END_IF;
				70:
					IF HornHome AND (NOT HornContact) AND AxisStopped AND (ForceN <= 5.0) AND v_weldQualified AND (NOT v_rejectLatched) THEN
						v_transitionTarget := 210;
						v_transitionSet := TRUE;
					ELSIF HornHome AND (NOT HornContact) AND AxisStopped AND (ForceN <= 5.0) THEN
						v_transitionTarget := 80;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 4000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_error := 170;
					END_IF;
				80:
					IF ClampOpen AND v_rejectLatched THEN
						v_transitionTarget := 91;
						v_transitionSet := TRUE;
					ELSIF ClampOpen AND v_weldQualified AND (NOT v_rejectLatched) AND v_leakQualified THEN
						v_transitionTarget := 90;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 4000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_error := 180;
					END_IF;
				90:
					IF CycleAck AND (NOT WorkpiecePresent) THEN
						v_transitionTarget := 0;
						v_transitionSet := TRUE;
					END_IF;
				91:
					IF CycleAck AND (NOT WorkpiecePresent) THEN
						v_transitionTarget := 0;
						v_transitionSet := TRUE;
					END_IF;
				210:
					IF LeakBusy THEN
						v_transitionTarget := 211;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 8000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_error := 310;
					END_IF;
				211:
					IF LeakDone AND (NOT LeakBusy) AND (TestPressureKPa >= 28.0) AND (TestPressureKPa <= 32.0) AND (LeakDropPa >= -10.0) AND (LeakDropPa <= 100.0) THEN
						v_transitionTarget := 212;
						v_transitionSet := TRUE;
						v_setLeakQualified := TRUE;
					ELSIF LeakDone AND (NOT LeakBusy) THEN
						v_transitionTarget := 212;
						v_transitionSet := TRUE;
						v_setRejectLatched := TRUE;
					ELSIF v_elapsedMs >= 8000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_error := 311;
					END_IF;
				212:
					IF LeakReady AND ConnectorClear AND (NOT LeakBusy) AND (NOT LeakDone) AND (ResidualPressureKPa <= 5.0) THEN
						v_transitionTarget := 213;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 8000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_error := 312;
					END_IF;
				213:
					IF v_leakQualified OR v_rejectLatched THEN
						v_transitionTarget := 80;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 8000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_error := 313;
					END_IF;
			END_CASE;

			IF v_transitionSet THEN
				v_state := v_transitionTarget;
				v_triggerReached := v_setTriggerReached;
				v_weldStarted := v_setWeldStarted;
				v_sonicsSeen := v_setSonicsSeen;
				v_weldQualified := v_setWeldQualified;
				v_held := v_setHeld;
				v_unloaded := v_setUnloaded;
				v_rejectLatched := v_setRejectLatched;
				v_leakQualified := v_setLeakQualified;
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
	ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213));
	ClampOpenCmd := (v_state = 80) AND HornHome AND (NOT HornContact) AND AxisStopped AND (ForceN <= 5.0) AND GeneratorReady AND (NOT GeneratorBusy) AND (NOT GeneratorDone) AND (NOT SonicsActive) AND LeakReady AND ConnectorClear AND (NOT LeakBusy) AND (NOT LeakDone) AND (ResidualPressureKPa <= 5.0);
	ApproachCmd := (v_state = 20) AND ClampClosed AND WorkpiecePresent AND PartsSeated AND GeneratorReady AND (NOT GeneratorBusy) AND (NOT GeneratorDone) AND (NOT SonicsActive);
	ForceHoldCmd := ((v_state = 25) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50));
	UnloadCmd := (v_state = 60) AND GeneratorReady AND (NOT GeneratorBusy) AND (NOT GeneratorDone) AND (NOT SonicsActive) AND JointSolidified;
	RetractCmd := (v_state = 70) AND (ForceN <= 5.0) AND GeneratorReady AND (NOT GeneratorBusy) AND (NOT GeneratorDone) AND (NOT SonicsActive);
	WeldExecute := (v_state = 40) AND ClampClosed AND WorkpiecePresent AND PartsSeated AND HornContact AND (NOT HornHome) AND (ForceN >= 80.0) AND MaterialMatched AND EnergyDirectorPresent AND ToolingQualified AND AcousticGuardClosed;
	GeneratorAck := (v_state = 42) AND (NOT SonicsActive);
	GeneratorAbort := (v_state = 999);
	AxisAbort := (v_state = 999);
	Quarantine := v_rejectLatched OR ((v_state = 999) AND v_weldStarted);
	QualityOK := (v_state = 90);
	QualityNOK := (v_state = 91);
	WeldRequest := 4;
	LeakExecute := (v_state = 210) AND ClampClosed AND (NOT ClampOpen) AND WorkpiecePresent AND PartsSeated AND AcousticGuardClosed AND JointSolidified AND HornHome AND (NOT HornContact) AND AxisStopped AND (ForceN <= 5.0) AND PartTestReady AND LeakReferenceValid AND (NOT LeakAlarm);
	LeakAck := (v_state = 212);
	LeakAbort := (v_state = 999);
	LeakRequest := 7;

END_FUNCTION_BLOCK