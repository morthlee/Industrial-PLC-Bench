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
		BladeLocated : BOOL;
		BlankQualified : BOOL;
		MaterialQualified : BOOL;
		DiesQualified : BOOL;
		LeadMatched : BOOL;
		DiePhaseQualified : BOOL;
		AxialRetentionQualified : BOOL;
		GuardLocked : BOOL;
		DriveReady : BOOL;
		DriveAlarm : BOOL;
		PairStopped : BOOL;
		PairAtSpeed : BOOL;
		PairSynchronized : BOOL;
		DieHome : BOOL;
		SlideStopped : BOOL;
		DieInContact : BOOL;
		FullDepthVerified : BOOL;
		CoolantQualified : BOOL;
		CoolantFlow : BOOL;
		UnitReady : BOOL;
		UnitBusy : BOOL;
		UnitDone : BOOL;
		UnitAlarm : BOOL;
		RecordComplete : BOOL;
		RecordAccepted : BOOL;
		FormCoverageComplete : BOOL;
		HoldCoverageComplete : BOOL;
		NoAxialFeedVerified : BOOL;
		HandlingPermission : BOOL;
		BlankMinMm : REAL;
		BlankMaxMm : REAL;
		PairRpm : REAL;
		PhaseErrorDeg : REAL;
		AxialShiftMm : REAL;
		InfeedMm : REAL;
		ForceKN : REAL;
		CoolantLpm : REAL;
		ContactTurns : REAL;
		RecordPeakForceKN : REAL;
		RecordTurns : REAL;
		RecordMaxPhaseErrorDeg : REAL;
		RecordMaxAxialShiftMm : REAL;
		ResultRecipe : DINT;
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
		CoolantCmd : BOOL;
		PairRunPermit : BOOL;
		InfeedPermit : BOOL;
		HoldPermit : BOOL;
		RetractPermit : BOOL;
		PairStopRequest : BOOL;
		SlideAbort : BOOL;
		UnitExecute : BOOL;
		UnitAck : BOOL;
		UnitAbort : BOOL;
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
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_retained : BOOL;
		v_liquidSeen : BOOL;
		v_started : BOOL;
		v_speedSeen : BOOL;
		v_depthSeen : BOOL;
		v_formSeen : BOOL;
		v_returned : BOOL;
		v_stoppedSeen : BOOL;
		v_recordSeen : BOOL;
		v_processGood : BOOL;
		v_recordCleared : BOOL;
		v_drySeen : BOOL;
		v_rejectLatched : BOOL;
		fb_edge : User_RisingEdge;
	END_VAR

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	IF v_state = 999 THEN
		v_resetGuard := (SafetyOK AND DriveReady AND NOT DriveAlarm AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND DieHome AND SlideStopped AND NOT DieInContact AND InfeedMm <= 0.01 AND ForceKN <= 1.0 AND PairStopped AND NOT PairAtSpeed AND PairRpm <= 1.0 AND NOT CoolantFlow AND CoolantLpm <= 0.1 AND UnitReady AND NOT UnitBusy AND NOT UnitDone) AND (BlankMinMm = BlankMinMm AND BlankMinMm <= 3.4028234663852886e38 AND BlankMinMm >= -3.4028234663852886e38) AND (BlankMaxMm = BlankMaxMm AND BlankMaxMm <= 3.4028234663852886e38 AND BlankMaxMm >= -3.4028234663852886e38) AND (PairRpm = PairRpm AND PairRpm <= 3.4028234663852886e38 AND PairRpm >= -3.4028234663852886e38) AND (PhaseErrorDeg = PhaseErrorDeg AND PhaseErrorDeg <= 3.4028234663852886e38 AND PhaseErrorDeg >= -3.4028234663852886e38) AND (AxialShiftMm = AxialShiftMm AND AxialShiftMm <= 3.4028234663852886e38 AND AxialShiftMm >= -3.4028234663852886e38) AND (InfeedMm = InfeedMm AND InfeedMm <= 3.4028234663852886e38 AND InfeedMm >= -3.4028234663852886e38) AND (ForceKN = ForceKN AND ForceKN <= 3.4028234663852886e38 AND ForceKN >= -3.4028234663852886e38) AND (CoolantLpm = CoolantLpm AND CoolantLpm <= 3.4028234663852886e38 AND CoolantLpm >= -3.4028234663852886e38) AND (ContactTurns = ContactTurns AND ContactTurns <= 3.4028234663852886e38 AND ContactTurns >= -3.4028234663852886e38) AND (RecordPeakForceKN = RecordPeakForceKN AND RecordPeakForceKN <= 3.4028234663852886e38 AND RecordPeakForceKN >= -3.4028234663852886e38) AND (RecordTurns = RecordTurns AND RecordTurns <= 3.4028234663852886e38 AND RecordTurns >= -3.4028234663852886e38) AND (RecordMaxPhaseErrorDeg = RecordMaxPhaseErrorDeg AND RecordMaxPhaseErrorDeg <= 3.4028234663852886e38 AND RecordMaxPhaseErrorDeg >= -3.4028234663852886e38) AND (RecordMaxAxialShiftMm = RecordMaxAxialShiftMm AND RecordMaxAxialShiftMm <= 3.4028234663852886e38 AND RecordMaxAxialShiftMm >= -3.4028234663852886e38);
		IF ResetCmd AND v_resetGuard THEN
			v_retained := FALSE;
			v_liquidSeen := FALSE;
			v_started := FALSE;
			v_speedSeen := FALSE;
			v_depthSeen := FALSE;
			v_formSeen := FALSE;
			v_returned := FALSE;
			v_stoppedSeen := FALSE;
			v_recordSeen := FALSE;
			v_processGood := FALSE;
			v_recordCleared := FALSE;
			v_drySeen := FALSE;
			v_rejectLatched := FALSE;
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
		ELSIF NOT (BlankMinMm = BlankMinMm AND BlankMinMm <= 3.4028234663852886e38 AND BlankMinMm >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 900;
		ELSIF NOT (BlankMaxMm = BlankMaxMm AND BlankMaxMm <= 3.4028234663852886e38 AND BlankMaxMm >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 901;
		ELSIF NOT (PairRpm = PairRpm AND PairRpm <= 3.4028234663852886e38 AND PairRpm >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 902;
		ELSIF NOT (PhaseErrorDeg = PhaseErrorDeg AND PhaseErrorDeg <= 3.4028234663852886e38 AND PhaseErrorDeg >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 903;
		ELSIF NOT (AxialShiftMm = AxialShiftMm AND AxialShiftMm <= 3.4028234663852886e38 AND AxialShiftMm >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 904;
		ELSIF NOT (InfeedMm = InfeedMm AND InfeedMm <= 3.4028234663852886e38 AND InfeedMm >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 905;
		ELSIF NOT (ForceKN = ForceKN AND ForceKN <= 3.4028234663852886e38 AND ForceKN >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 906;
		ELSIF NOT (CoolantLpm = CoolantLpm AND CoolantLpm <= 3.4028234663852886e38 AND CoolantLpm >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 907;
		ELSIF NOT (ContactTurns = ContactTurns AND ContactTurns <= 3.4028234663852886e38 AND ContactTurns >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 908;
		ELSIF NOT (RecordPeakForceKN = RecordPeakForceKN AND RecordPeakForceKN <= 3.4028234663852886e38 AND RecordPeakForceKN >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 909;
		ELSIF NOT (RecordTurns = RecordTurns AND RecordTurns <= 3.4028234663852886e38 AND RecordTurns >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 910;
		ELSIF NOT (RecordMaxPhaseErrorDeg = RecordMaxPhaseErrorDeg AND RecordMaxPhaseErrorDeg <= 3.4028234663852886e38 AND RecordMaxPhaseErrorDeg >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 911;
		ELSIF NOT (RecordMaxAxialShiftMm = RecordMaxAxialShiftMm AND RecordMaxAxialShiftMm <= 3.4028234663852886e38 AND RecordMaxAxialShiftMm >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 912;
		ELSIF (NOT DriveReady) OR DriveAlarm OR UnitAlarm THEN
			v_state := 999;
			v_error := 5;
		ELSIF (ClampOpen AND ClampClosed) OR (PairStopped AND PairAtSpeed) OR (UnitBusy AND UnitDone) THEN
			v_state := 999;
			v_error := 6;
		ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND (NOT WorkpiecePresent OR NOT (BladeLocated AND BlankQualified AND MaterialQualified AND DiesQualified AND LeadMatched AND DiePhaseQualified AND AxialRetentionQualified AND GuardLocked AND CoolantQualified)) THEN
			v_state := 999;
			v_error := 7;
		ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
			v_state := 999;
			v_error := 8;
		ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (CoolantFlow AND CoolantLpm >= 2.0 AND CoolantLpm <= 4.0) THEN
			v_state := 999;
			v_error := 9;
		ELSIF ((v_state = 30) OR (v_state = 35) OR (v_state = 40)) AND NOT (NOT PairStopped AND PairAtSpeed AND PairSynchronized AND PairRpm >= 80.0 AND PairRpm <= 120.0 AND PhaseErrorDeg <= 1.0) THEN
			v_state := 999;
			v_error := 10;
		ELSIF (v_state = 35) AND NOT (FullDepthVerified AND SlideStopped AND DieInContact AND InfeedMm >= 0.35 AND InfeedMm <= 0.45 AND ForceKN >= 20.0 AND ForceKN <= 40.0) THEN
			v_state := 999;
			v_error := 11;
		ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT (DieHome AND SlideStopped AND NOT DieInContact AND InfeedMm <= 0.01 AND ForceKN <= 1.0) THEN
			v_state := 999;
			v_error := 12;
		ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT (PairStopped AND NOT PairAtSpeed AND PairRpm <= 1.0) THEN
			v_state := 999;
			v_error := 13;
		ELSIF ((v_state = 30) OR (v_state = 35) OR (v_state = 40)) AND (AxialShiftMm < -0.05 OR AxialShiftMm > 0.05) THEN
			v_state := 999;
			v_error := 14;
		ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20)) AND UnitDone THEN
			v_state := 999;
			v_error := 15;
		ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 35)) AND NOT (UnitBusy OR UnitDone) THEN
			v_state := 999;
			v_error := 16;
		ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND (NOT UnitDone OR UnitBusy) THEN
			v_state := 999;
			v_error := 17;
		ELSIF (v_state = 50) AND (NOT RecordComplete OR NOT FormCoverageComplete OR NOT HoldCoverageComplete OR NOT NoAxialFeedVerified OR ResultRecipe <> 96) THEN
			v_state := 999;
			v_error := 18;
		ELSIF (ForceKN > 45.0) OR (InfeedMm > 0.5) OR (PairRpm > 150.0) OR (ContactTurns > 12.0) THEN
			v_state := 999;
			v_error := 19;
		ELSIF (BlankMinMm < 0.0) OR (BlankMaxMm > 20.0) OR (PairRpm < 0.0) OR (PhaseErrorDeg < 0.0) OR (PhaseErrorDeg > 180.0) OR (AxialShiftMm < -2.0) OR (AxialShiftMm > 2.0) OR (InfeedMm < 0.0) OR (ForceKN < 0.0) OR (CoolantLpm < 0.0) OR (CoolantLpm > 10.0) OR (ContactTurns < 0.0) OR (RecordPeakForceKN < 0.0) OR (RecordPeakForceKN > 100.0) OR (RecordTurns < 0.0) OR (RecordTurns > 100.0) OR (RecordMaxPhaseErrorDeg < 0.0) OR (RecordMaxPhaseErrorDeg > 180.0) OR (RecordMaxAxialShiftMm < 0.0) OR (RecordMaxAxialShiftMm > 2.0) THEN
			v_state := 999;
			v_error := 20;
		ELSE
			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND BladeLocated AND BlankQualified AND MaterialQualified AND DiesQualified AND LeadMatched AND DiePhaseQualified AND AxialRetentionQualified AND GuardLocked AND CoolantQualified AND BlankMinMm >= 9.0 AND BlankMaxMm <= 9.05 AND BlankMinMm <= BlankMaxMm AND DieHome AND SlideStopped AND NOT DieInContact AND InfeedMm <= 0.01 AND ForceKN <= 1.0 AND PairStopped AND NOT PairAtSpeed AND PairRpm <= 1.0 AND NOT CoolantFlow AND CoolantLpm <= 0.1 AND UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
						v_state := 10;
						v_retained := FALSE;
						v_liquidSeen := FALSE;
						v_started := FALSE;
						v_speedSeen := FALSE;
						v_depthSeen := FALSE;
						v_formSeen := FALSE;
						v_returned := FALSE;
						v_stoppedSeen := FALSE;
						v_recordSeen := FALSE;
						v_processGood := FALSE;
						v_recordCleared := FALSE;
						v_drySeen := FALSE;
						v_rejectLatched := FALSE;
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
					IF CoolantFlow AND CoolantLpm >= 2.0 AND CoolantLpm <= 4.0 THEN
						v_state := 20;
						v_liquidSeen := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 115;
					END_IF;
				20:
					IF UnitBusy THEN
						v_state := 25;
						v_started := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 120;
					END_IF;
				25:
					IF NOT PairStopped AND PairAtSpeed AND PairSynchronized AND PairRpm >= 80.0 AND PairRpm <= 120.0 AND PhaseErrorDeg <= 1.0 THEN
						v_state := 30;
						v_speedSeen := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 125;
					END_IF;
				30:
					IF FullDepthVerified AND SlideStopped AND DieInContact AND InfeedMm >= 0.35 AND InfeedMm <= 0.45 AND ForceKN >= 20.0 AND ForceKN <= 40.0 THEN
						v_state := 35;
						v_depthSeen := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 130;
					END_IF;
				35:
					IF UnitDone AND NOT UnitBusy AND ContactTurns >= 8.0 AND ContactTurns <= 10.0 THEN
						v_state := 40;
						v_formSeen := TRUE;
					ELSIF v_elapsedMs >= 10000 THEN
						v_state := 999;
						v_error := 135;
					END_IF;
				40:
					IF DieHome AND SlideStopped AND NOT DieInContact AND InfeedMm <= 0.01 AND ForceKN <= 1.0 THEN
						v_state := 45;
						v_returned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 140;
					END_IF;
				45:
					IF PairStopped AND NOT PairAtSpeed AND PairRpm <= 1.0 THEN
						v_state := 50;
						v_stoppedSeen := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 145;
					END_IF;
				50:
					IF RecordAccepted AND RecordPeakForceKN >= 20.0 AND RecordPeakForceKN <= 40.0 AND RecordTurns >= 8.0 AND RecordTurns <= 10.0 AND RecordMaxPhaseErrorDeg <= 1.0 AND RecordMaxAxialShiftMm <= 0.05 THEN
						v_state := 55;
						v_recordSeen := TRUE;
						v_processGood := TRUE;
					ELSIF TRUE THEN
						v_state := 55;
						v_recordSeen := TRUE;
						v_rejectLatched := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 150;
					END_IF;
				55:
					IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
						v_state := 60;
						v_recordCleared := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 155;
					END_IF;
				60:
					IF NOT CoolantFlow AND CoolantLpm <= 0.1 THEN
						v_state := 65;
						v_drySeen := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 160;
					END_IF;
				65:
					IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
						v_state := 91;
						v_retained := FALSE;
					ELSIF ClampOpen AND NOT ClampClosed AND v_processGood AND NOT v_rejectLatched THEN
						v_state := 90;
						v_retained := FALSE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 165;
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
	ClampCloseCmd := ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 10)) OR ((v_state = 999) AND v_retained AND NOT ClampOpen);
	ClampOpenCmd := (v_state = 65) AND DieHome AND SlideStopped AND NOT DieInContact AND InfeedMm <= 0.01 AND ForceKN <= 1.0 AND PairStopped AND NOT PairAtSpeed AND PairRpm <= 1.0 AND NOT CoolantFlow AND CoolantLpm <= 0.1 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND HandlingPermission;
	CoolantCmd := (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55);
	PairRunPermit := ((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BladeLocated AND BlankQualified AND MaterialQualified AND DiesQualified AND LeadMatched AND DiePhaseQualified AND AxialRetentionQualified AND GuardLocked AND CoolantQualified AND CoolantFlow AND CoolantLpm >= 2.0 AND CoolantLpm <= 4.0;
	InfeedPermit := (v_state = 30) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BladeLocated AND BlankQualified AND MaterialQualified AND DiesQualified AND LeadMatched AND DiePhaseQualified AND AxialRetentionQualified AND GuardLocked AND CoolantQualified AND NOT PairStopped AND PairAtSpeed AND PairSynchronized AND PairRpm >= 80.0 AND PairRpm <= 120.0 AND PhaseErrorDeg <= 1.0 AND CoolantFlow AND CoolantLpm >= 2.0 AND CoolantLpm <= 4.0;
	HoldPermit := (v_state = 35) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BladeLocated AND BlankQualified AND MaterialQualified AND DiesQualified AND LeadMatched AND DiePhaseQualified AND AxialRetentionQualified AND GuardLocked AND CoolantQualified AND NOT PairStopped AND PairAtSpeed AND PairSynchronized AND PairRpm >= 80.0 AND PairRpm <= 120.0 AND PhaseErrorDeg <= 1.0 AND CoolantFlow AND CoolantLpm >= 2.0 AND CoolantLpm <= 4.0 AND FullDepthVerified AND SlideStopped AND DieInContact AND InfeedMm >= 0.35 AND InfeedMm <= 0.45 AND ForceKN >= 20.0 AND ForceKN <= 40.0;
	RetractPermit := (v_state = 40) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BladeLocated AND BlankQualified AND MaterialQualified AND DiesQualified AND LeadMatched AND DiePhaseQualified AND AxialRetentionQualified AND GuardLocked AND CoolantQualified AND NOT PairStopped AND PairAtSpeed AND PairSynchronized AND PairRpm >= 80.0 AND PairRpm <= 120.0 AND PhaseErrorDeg <= 1.0 AND CoolantFlow AND CoolantLpm >= 2.0 AND CoolantLpm <= 4.0;
	PairStopRequest := ((v_state <> 25) AND (v_state <> 30) AND (v_state <> 35) AND (v_state <> 40));
	SlideAbort := (v_state = 999);
	UnitExecute := (v_state = 20) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BladeLocated AND BlankQualified AND MaterialQualified AND DiesQualified AND LeadMatched AND DiePhaseQualified AND AxialRetentionQualified AND GuardLocked AND CoolantQualified AND BlankMinMm >= 9.0 AND BlankMaxMm <= 9.05 AND BlankMinMm <= BlankMaxMm AND DieHome AND SlideStopped AND NOT DieInContact AND InfeedMm <= 0.01 AND ForceKN <= 1.0 AND PairStopped AND NOT PairAtSpeed AND PairRpm <= 1.0 AND CoolantFlow AND CoolantLpm >= 2.0 AND CoolantLpm <= 4.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone;
	UnitAck := (v_state = 55);
	UnitAbort := (v_state = 999);
	RequestedRecipe := 96;
	QualityOK := (v_state = 90);
	QualityNOK := (v_state = 91);
	Quarantine := v_rejectLatched OR ((v_state = 999) AND v_started);
	UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND ClampOpen AND NOT ClampClosed AND DieHome AND SlideStopped AND NOT DieInContact AND InfeedMm <= 0.01 AND ForceKN <= 1.0 AND PairStopped AND NOT PairAtSpeed AND PairRpm <= 1.0 AND NOT CoolantFlow AND CoolantLpm <= 0.1 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND HandlingPermission;
END_FUNCTION_BLOCK