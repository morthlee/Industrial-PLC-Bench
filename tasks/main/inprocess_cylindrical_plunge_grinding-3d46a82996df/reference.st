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
		ClampOpen : BOOL;
		ClampClosed : BOOL;
		BlankQualified : BOOL;
		WheelQualified : BOOL;
		DressingQualified : BOOL;
		FixtureQualified : BOOL;
		GaugeMethodQualified : BOOL;
		CalibrationValid : BOOL;
		GuardLocked : BOOL;
		DriveReady : BOOL;
		DriveAlarm : BOOL;
		InfeedLimitOK : BOOL;
		CoolantFlow : BOOL;
		WheelAtSpeed : BOOL;
		WheelStopped : BOOL;
		WorkAtSpeed : BOOL;
		WorkStopped : BOOL;
		WheelClear : BOOL;
		WheelAtStart : BOOL;
		AxisStopped : BOOL;
		GaugeHome : BOOL;
		GaugeContact : BOOL;
		GaugeValid : BOOL;
		UnitReady : BOOL;
		UnitBusy : BOOL;
		UnitDone : BOOL;
		UnitAlarm : BOOL;
		RecordComplete : BOOL;
		FullRevolutionCovered : BOOL;
		HandlingPermission : BOOL;
		DiameterMm : REAL;
		WheelRPM : REAL;
		WorkRPM : REAL;
		PostMinDiameterMm : REAL;
		PostMaxDiameterMm : REAL;
		ReadingAgeMs : DINT;
		ResultRecipe : DINT;
		RecordWindowMs : DINT;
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
		WheelRunCmd : BOOL;
		WorkRunCmd : BOOL;
		SpindleStopCmd : BOOL;
		GaugeCloseCmd : BOOL;
		GaugeOpenCmd : BOOL;
		ApproachCmd : BOOL;
		RoughFeedCmd : BOOL;
		FineFeedCmd : BOOL;
		SparkoutCmd : BOOL;
		RetractWheelCmd : BOOL;
		MotionAbort : BOOL;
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
		v_prevStartCmd : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_recovered : BOOL;
		v_faulted : BOOL;
		v_faultCode : DINT;
		v_nextState : DINT;
		v_nextError : DINT;
		v_transitioned : BOOL;
		v_Retained : BOOL;
		v_CoolantSeen : BOOL;
		v_RotationSeen : BOOL;
		v_GaugeContactSeen : BOOL;
		v_BlankMeasured : BOOL;
		v_ApproachSeen : BOOL;
		v_RoughSeen : BOOL;
		v_FineSeen : BOOL;
		v_SparkCompleted : BOOL;
		v_WheelReturned : BOOL;
		v_PostStarted : BOOL;
		v_PostSeen : BOOL;
		v_PostGood : BOOL;
		v_PostCleared : BOOL;
		v_GaugeReturned : BOOL;
		v_StoppedVerified : BOOL;
		v_RejectLatched : BOOL;
		fb_edge : User_RiseEdge;
	END_VAR

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;
	v_prevStartCmd := StartCmd;

	v_recovered := FALSE;
	v_faulted := FALSE;
	v_faultCode := 0;
	v_transitioned := FALSE;

	IF v_state = 999 THEN
		v_resetGuard := (SafetyOK AND DriveReady AND NOT DriveAlarm AND NOT UnitAlarm AND InfeedLimitOK AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND WheelClear AND NOT WheelAtStart AND AxisStopped AND GaugeHome AND NOT GaugeContact AND WheelStopped AND NOT WheelAtSpeed AND WheelRPM <= 1.0 AND WorkStopped AND NOT WorkAtSpeed AND WorkRPM <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND NOT CoolantFlow) AND (DiameterMm = DiameterMm AND DiameterMm <= 3.4028234663852886e38 AND DiameterMm >= -3.4028234663852886e38) AND (WheelRPM = WheelRPM AND WheelRPM <= 3.4028234663852886e38 AND WheelRPM >= -3.4028234663852886e38) AND (WorkRPM = WorkRPM AND WorkRPM <= 3.4028234663852886e38 AND WorkRPM >= -3.4028234663852886e38) AND (PostMinDiameterMm = PostMinDiameterMm AND PostMinDiameterMm <= 3.4028234663852886e38 AND PostMinDiameterMm >= -3.4028234663852886e38) AND (PostMaxDiameterMm = PostMaxDiameterMm AND PostMaxDiameterMm <= 3.4028234663852886e38 AND PostMaxDiameterMm >= -3.4028234663852886e38);
		IF ResetCmd AND v_resetGuard THEN
			v_Retained := FALSE;
			v_CoolantSeen := FALSE;
			v_RotationSeen := FALSE;
			v_GaugeContactSeen := FALSE;
			v_BlankMeasured := FALSE;
			v_ApproachSeen := FALSE;
			v_RoughSeen := FALSE;
			v_FineSeen := FALSE;
			v_SparkCompleted := FALSE;
			v_WheelReturned := FALSE;
			v_PostStarted := FALSE;
			v_PostSeen := FALSE;
			v_PostGood := FALSE;
			v_PostCleared := FALSE;
			v_GaugeReturned := FALSE;
			v_StoppedVerified := FALSE;
			v_RejectLatched := FALSE;
			v_error := 0;
			v_state := 0;
			v_recovered := TRUE;
		END_IF;
	ELSE
		IF NOT SafetyOK THEN
			v_faulted := TRUE;
			v_faultCode := 1;
		ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
			v_faulted := TRUE;
			v_faultCode := 2;
		ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
			v_faulted := TRUE;
			v_faultCode := 3;
		ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
			v_faulted := TRUE;
			v_faultCode := 4;
		ELSIF NOT (DiameterMm = DiameterMm AND DiameterMm <= 3.4028234663852886e38 AND DiameterMm >= -3.4028234663852886e38) THEN
			v_faulted := TRUE;
			v_faultCode := 900;
		ELSIF NOT (WheelRPM = WheelRPM AND WheelRPM <= 3.4028234663852886e38 AND WheelRPM >= -3.4028234663852886e38) THEN
			v_faulted := TRUE;
			v_faultCode := 901;
		ELSIF NOT (WorkRPM = WorkRPM AND WorkRPM <= 3.4028234663852886e38 AND WorkRPM >= -3.4028234663852886e38) THEN
			v_faulted := TRUE;
			v_faultCode := 902;
		ELSIF NOT (PostMinDiameterMm = PostMinDiameterMm AND PostMinDiameterMm <= 3.4028234663852886e38 AND PostMinDiameterMm >= -3.4028234663852886e38) THEN
			v_faulted := TRUE;
			v_faultCode := 903;
		ELSIF NOT (PostMaxDiameterMm = PostMaxDiameterMm AND PostMaxDiameterMm <= 3.4028234663852886e38 AND PostMaxDiameterMm >= -3.4028234663852886e38) THEN
			v_faulted := TRUE;
			v_faultCode := 904;
		ELSIF (NOT DriveReady) OR DriveAlarm OR UnitAlarm OR (NOT InfeedLimitOK) THEN
			v_faulted := TRUE;
			v_faultCode := 5;
		ELSIF (ClampOpen AND ClampClosed) OR (GaugeHome AND GaugeContact) OR (WheelAtSpeed AND WheelStopped) OR (WorkAtSpeed AND WorkStopped) OR (WheelClear AND WheelAtStart) OR (UnitBusy AND UnitDone) THEN
			v_faulted := TRUE;
			v_faultCode := 6;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75)) AND ((NOT WorkpiecePresent) OR (NOT (BlankQualified AND WheelQualified AND DressingQualified AND FixtureQualified AND GaugeMethodQualified AND CalibrationValid AND GuardLocked))) THEN
			v_faulted := TRUE;
			v_faultCode := 7;
		ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 65) OR (v_state = 70)) AND (NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen)) THEN
			v_faulted := TRUE;
			v_faultCode := 8;
		ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 65)) AND (NOT CoolantFlow) THEN
			v_faulted := TRUE;
			v_faultCode := 9;
		ELSIF ((v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 65)) AND (NOT (WheelAtSpeed AND NOT WheelStopped AND WheelRPM >= 2800.0 AND WheelRPM <= 3200.0 AND WorkAtSpeed AND NOT WorkStopped AND WorkRPM >= 80.0 AND WorkRPM <= 120.0)) THEN
			v_faulted := TRUE;
			v_faultCode := 10;
		ELSIF ((v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62)) AND (NOT (GaugeContact AND NOT GaugeHome AND GaugeValid AND ReadingAgeMs >= 0 AND ReadingAgeMs <= 100)) THEN
			v_faulted := TRUE;
			v_faultCode := 11;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND (NOT (WheelClear AND NOT WheelAtStart AND AxisStopped)) THEN
			v_faulted := TRUE;
			v_faultCode := 12;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 70) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND (NOT (GaugeHome AND NOT GaugeContact)) THEN
			v_faulted := TRUE;
			v_faultCode := 13;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91)) AND (NOT (WheelStopped AND NOT WheelAtSpeed AND WheelRPM <= 1.0 AND WorkStopped AND NOT WorkAtSpeed AND WorkRPM <= 1.0)) THEN
			v_faulted := TRUE;
			v_faultCode := 14;
		ELSIF (UnitBusy AND ((v_state <> 60) AND (v_state <> 61) AND (v_state <> 62))) OR (UnitDone AND ((v_state <> 61) AND (v_state <> 62))) THEN
			v_faulted := TRUE;
			v_faultCode := 15;
		ELSIF (v_state = 61) AND (NOT UnitBusy) AND (NOT UnitDone) THEN
			v_faulted := TRUE;
			v_faultCode := 16;
		ELSIF UnitDone AND ((NOT RecordComplete) OR (NOT FullRevolutionCovered) OR (ResultRecipe <> 74) OR (RecordWindowMs < 750)) THEN
			v_faulted := TRUE;
			v_faultCode := 17;
		ELSIF ((v_state <> 60) AND (v_state <> 61) AND (v_state <> 62) AND (v_state <> 999)) AND (NOT (UnitReady AND NOT UnitBusy AND NOT UnitDone)) THEN
			v_faulted := TRUE;
			v_faultCode := 18;
		ELSIF (DiameterMm < 24.8) OR (DiameterMm > 25.3) OR (WheelRPM < 0.0) OR (WheelRPM > 3300.0) OR (WorkRPM < 0.0) OR (WorkRPM > 130.0) OR (PostMinDiameterMm < 24.8) OR (PostMaxDiameterMm > 25.3) OR (PostMinDiameterMm > PostMaxDiameterMm) OR (ReadingAgeMs < 0) OR (ReadingAgeMs > 10000) OR (RecordWindowMs < 0) OR (RecordWindowMs > 5000) THEN
			v_faulted := TRUE;
			v_faultCode := 19;
		END_IF;

		IF v_faulted THEN
			v_state := 999;
			v_error := v_faultCode;
		ELSE
			v_nextState := v_state;
			v_nextError := v_error;
			v_transitioned := FALSE;
			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND BlankQualified AND WheelQualified AND DressingQualified AND FixtureQualified AND GaugeMethodQualified AND CalibrationValid AND GuardLocked AND ClampOpen AND NOT ClampClosed AND WheelClear AND NOT WheelAtStart AND AxisStopped AND GaugeHome AND NOT GaugeContact AND WheelStopped AND NOT WheelAtSpeed AND WheelRPM <= 1.0 AND WorkStopped AND NOT WorkAtSpeed AND WorkRPM <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND NOT CoolantFlow THEN
						v_nextState := 10;
						v_Retained := FALSE;
						v_CoolantSeen := FALSE;
						v_RotationSeen := FALSE;
						v_GaugeContactSeen := FALSE;
						v_BlankMeasured := FALSE;
						v_ApproachSeen := FALSE;
						v_RoughSeen := FALSE;
						v_FineSeen := FALSE;
						v_SparkCompleted := FALSE;
						v_WheelReturned := FALSE;
						v_PostStarted := FALSE;
						v_PostSeen := FALSE;
						v_PostGood := FALSE;
						v_PostCleared := FALSE;
						v_GaugeReturned := FALSE;
						v_StoppedVerified := FALSE;
						v_RejectLatched := FALSE;
						v_transitioned := TRUE;
					END_IF;
				10:
					IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
						v_nextState := 20;
						v_Retained := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_nextError := 110;
						v_transitioned := TRUE;
					END_IF;
				20:
					IF CoolantFlow THEN
						v_nextState := 25;
						v_CoolantSeen := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_nextError := 120;
						v_transitioned := TRUE;
					END_IF;
				25:
					IF WheelAtSpeed AND NOT WheelStopped AND WheelRPM >= 2800.0 AND WheelRPM <= 3200.0 AND WorkAtSpeed AND NOT WorkStopped AND WorkRPM >= 80.0 AND WorkRPM <= 120.0 THEN
						v_nextState := 30;
						v_RotationSeen := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_nextError := 125;
						v_transitioned := TRUE;
					END_IF;
				30:
					IF GaugeContact AND NOT GaugeHome AND GaugeValid AND ReadingAgeMs >= 0 AND ReadingAgeMs <= 100 THEN
						v_nextState := 32;
						v_GaugeContactSeen := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_nextError := 130;
						v_transitioned := TRUE;
					END_IF;
				32:
					IF DiameterMm >= 25.08 AND DiameterMm <= 25.12 THEN
						v_nextState := 35;
						v_BlankMeasured := TRUE;
						v_transitioned := TRUE;
					ELSIF TRUE THEN
						v_nextState := 999;
						v_nextError := 82;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_nextError := 132;
						v_transitioned := TRUE;
					END_IF;
				35:
					IF WheelAtStart AND NOT WheelClear AND AxisStopped THEN
						v_nextState := 40;
						v_ApproachSeen := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_nextError := 135;
						v_transitioned := TRUE;
					END_IF;
				40:
					IF DiameterMm < 24.995 THEN
						v_nextState := 55;
						v_RejectLatched := TRUE;
						v_transitioned := TRUE;
					ELSIF DiameterMm <= 25.03 THEN
						v_nextState := 45;
						v_RoughSeen := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_nextError := 140;
						v_transitioned := TRUE;
					END_IF;
				45:
					IF DiameterMm < 24.995 THEN
						v_nextState := 55;
						v_RejectLatched := TRUE;
						v_transitioned := TRUE;
					ELSIF DiameterMm <= 25.01 THEN
						v_nextState := 50;
						v_FineSeen := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_nextError := 145;
						v_transitioned := TRUE;
					END_IF;
				50:
					IF DiameterMm < 24.995 THEN
						v_nextState := 55;
						v_RejectLatched := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 1000 THEN
						v_nextState := 55;
						v_SparkCompleted := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_nextError := 150;
						v_transitioned := TRUE;
					END_IF;
				55:
					IF WheelClear AND NOT WheelAtStart AND AxisStopped AND v_RejectLatched THEN
						v_nextState := 65;
						v_WheelReturned := TRUE;
						v_transitioned := TRUE;
					ELSIF WheelClear AND NOT WheelAtStart AND AxisStopped AND NOT v_RejectLatched THEN
						v_nextState := 60;
						v_WheelReturned := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_nextError := 155;
						v_transitioned := TRUE;
					END_IF;
				60:
					IF UnitBusy THEN
						v_nextState := 61;
						v_PostStarted := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_nextError := 160;
						v_transitioned := TRUE;
					END_IF;
				61:
					IF UnitDone AND NOT UnitBusy AND PostMinDiameterMm >= 24.995 AND PostMaxDiameterMm <= 25.005 THEN
						v_nextState := 62;
						v_PostSeen := TRUE;
						v_PostGood := TRUE;
						v_transitioned := TRUE;
					ELSIF UnitDone AND NOT UnitBusy THEN
						v_nextState := 62;
						v_PostSeen := TRUE;
						v_RejectLatched := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_nextError := 161;
						v_transitioned := TRUE;
					END_IF;
				62:
					IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
						v_nextState := 65;
						v_PostCleared := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_nextError := 162;
						v_transitioned := TRUE;
					END_IF;
				65:
					IF GaugeHome AND NOT GaugeContact AND UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
						v_nextState := 70;
						v_GaugeReturned := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_nextError := 165;
						v_transitioned := TRUE;
					END_IF;
				70:
					IF WheelStopped AND NOT WheelAtSpeed AND WheelRPM <= 1.0 AND WorkStopped AND NOT WorkAtSpeed AND WorkRPM <= 1.0 AND NOT CoolantFlow THEN
						v_nextState := 75;
						v_StoppedVerified := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_nextError := 170;
						v_transitioned := TRUE;
					END_IF;
				75:
					IF ClampOpen AND NOT ClampClosed AND v_RejectLatched THEN
						v_nextState := 91;
						v_Retained := FALSE;
						v_transitioned := TRUE;
					ELSIF ClampOpen AND NOT ClampClosed AND v_PostGood AND NOT v_RejectLatched THEN
						v_nextState := 90;
						v_Retained := FALSE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_nextState := 999;
						v_nextError := 175;
						v_transitioned := TRUE;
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
				v_error := v_nextError;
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
	ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 65) OR (v_state = 70)) OR ((v_state = 999) AND v_Retained AND NOT ClampOpen);
	ClampOpenCmd := (v_state = 75) AND WheelClear AND NOT WheelAtStart AND AxisStopped AND GaugeHome AND NOT GaugeContact AND WheelStopped AND NOT WheelAtSpeed AND WheelRPM <= 1.0 AND WorkStopped AND NOT WorkAtSpeed AND WorkRPM <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND NOT CoolantFlow AND HandlingPermission;
	CoolantCmd := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 65)) OR ((v_state = 999) AND NOT WheelClear);
	WheelRunCmd := ((v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 65)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen;
	WorkRunCmd := ((v_state = 25) OR (v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62) OR (v_state = 65)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen;
	SpindleStopCmd := ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 70) OR (v_state = 75) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999));
	GaugeCloseCmd := ((v_state = 30) OR (v_state = 32) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 61) OR (v_state = 62)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND WheelAtSpeed AND NOT WheelStopped AND WheelRPM >= 2800.0 AND WheelRPM <= 3200.0 AND WorkAtSpeed AND NOT WorkStopped AND WorkRPM >= 80.0 AND WorkRPM <= 120.0;
	GaugeOpenCmd := (v_state = 65) AND WheelClear AND NOT WheelAtStart AND AxisStopped AND UnitReady AND NOT UnitBusy AND NOT UnitDone;
	ApproachCmd := (v_state = 35) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND WheelQualified AND DressingQualified AND FixtureQualified AND GaugeMethodQualified AND CalibrationValid AND GuardLocked AND WheelAtSpeed AND NOT WheelStopped AND WheelRPM >= 2800.0 AND WheelRPM <= 3200.0 AND WorkAtSpeed AND NOT WorkStopped AND WorkRPM >= 80.0 AND WorkRPM <= 120.0 AND GaugeContact AND NOT GaugeHome AND GaugeValid AND ReadingAgeMs >= 0 AND ReadingAgeMs <= 100 AND CoolantFlow AND InfeedLimitOK;
	RoughFeedCmd := (v_state = 40) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND WheelQualified AND DressingQualified AND FixtureQualified AND GaugeMethodQualified AND CalibrationValid AND GuardLocked AND WheelAtSpeed AND NOT WheelStopped AND WheelRPM >= 2800.0 AND WheelRPM <= 3200.0 AND WorkAtSpeed AND NOT WorkStopped AND WorkRPM >= 80.0 AND WorkRPM <= 120.0 AND GaugeContact AND NOT GaugeHome AND GaugeValid AND ReadingAgeMs >= 0 AND ReadingAgeMs <= 100 AND CoolantFlow AND InfeedLimitOK;
	FineFeedCmd := (v_state = 45) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND WheelQualified AND DressingQualified AND FixtureQualified AND GaugeMethodQualified AND CalibrationValid AND GuardLocked AND WheelAtSpeed AND NOT WheelStopped AND WheelRPM >= 2800.0 AND WheelRPM <= 3200.0 AND WorkAtSpeed AND NOT WorkStopped AND WorkRPM >= 80.0 AND WorkRPM <= 120.0 AND GaugeContact AND NOT GaugeHome AND GaugeValid AND ReadingAgeMs >= 0 AND ReadingAgeMs <= 100 AND CoolantFlow AND InfeedLimitOK;
	SparkoutCmd := (v_state = 50) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND BlankQualified AND WheelQualified AND DressingQualified AND FixtureQualified AND GaugeMethodQualified AND CalibrationValid AND GuardLocked AND WheelAtSpeed AND NOT WheelStopped AND WheelRPM >= 2800.0 AND WheelRPM <= 3200.0 AND WorkAtSpeed AND NOT WorkStopped AND WorkRPM >= 80.0 AND WorkRPM <= 120.0 AND GaugeContact AND NOT GaugeHome AND GaugeValid AND ReadingAgeMs >= 0 AND ReadingAgeMs <= 100 AND CoolantFlow AND InfeedLimitOK;
	RetractWheelCmd := (v_state = 55) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND WheelAtSpeed AND NOT WheelStopped AND WheelRPM >= 2800.0 AND WheelRPM <= 3200.0 AND WorkAtSpeed AND NOT WorkStopped AND WorkRPM >= 80.0 AND WorkRPM <= 120.0 AND CoolantFlow;
	MotionAbort := (v_state = 999);
	UnitExecute := (v_state = 60) AND WheelClear AND NOT WheelAtStart AND AxisStopped AND GaugeContact AND NOT GaugeHome AND GaugeValid AND ReadingAgeMs >= 0 AND ReadingAgeMs <= 100 AND WheelAtSpeed AND NOT WheelStopped AND WheelRPM >= 2800.0 AND WheelRPM <= 3200.0 AND WorkAtSpeed AND NOT WorkStopped AND WorkRPM >= 80.0 AND WorkRPM <= 120.0 AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND UnitReady AND NOT UnitBusy AND NOT UnitDone;
	UnitAck := (v_state = 62);
	UnitAbort := (v_state = 999);
	RequestedRecipe := 74;
	QualityOK := (v_state = 90);
	QualityNOK := (v_state = 91);
	Quarantine := v_RejectLatched OR ((v_state = 999) AND v_ApproachSeen);
	UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND WheelClear AND NOT WheelAtStart AND AxisStopped AND GaugeHome AND NOT GaugeContact AND WheelStopped AND NOT WheelAtSpeed AND WheelRPM <= 1.0 AND WorkStopped AND NOT WorkAtSpeed AND WorkRPM <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND ClampOpen AND NOT ClampClosed AND NOT CoolantFlow AND HandlingPermission;
END_FUNCTION_BLOCK