FUNCTION_BLOCK User_RiseEdge
	VAR_INPUT
		clk : BOOL;
	END_VAR
	VAR_OUTPUT
		q : BOOL;
	END_VAR
	VAR
		v_prev : BOOL := FALSE;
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
		ClampOpen : BOOL;
		ClampClosed : BOOL;
		BlankPrepared : BOOL;
		RollToolingQualified : BOOL;
		ShoulderClearanceQualified : BOOL;
		LubricantFlow : BOOL;
		SpindleStopped : BOOL;
		DriveReady : BOOL;
		DriveAlarm : BOOL;
		HeadHome : BOOL;
		HeadPreposition : BOOL;
		RollingContact : BOOL;
		RollEnd : BOOL;
		RollReady : BOOL;
		RollBusy : BOOL;
		RollDone : BOOL;
		RollAlarm : BOOL;
		RecordComplete : BOOL;
		ProcessAccepted : BOOL;
		FeedOverride100 : BOOL;
		SingleBlockOff : BOOL;
		SpeedRPM : REAL;
		CenterMarginMm : REAL;
		ContactRevolutions : REAL;
		RollRecipe : DINT;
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
		LubricantCmd : BOOL;
		SpinRunCmd : BOOL;
		SpinStopCmd : BOOL;
		ApproachCmd : BOOL;
		RollExecute : BOOL;
		RollAck : BOOL;
		RollAbort : BOOL;
		QualityOK : BOOL;
		QualityNOK : BOOL;
		Quarantine : BOOL;
		RollRequest : DINT;
	END_VAR
	VAR
		v_state : DINT := 0;
		v_elapsedMs : DINT := 0;
		v_goodCount : DINT := 0;
		v_rejectCount : DINT := 0;
		v_error : DINT := 0;
		v_clamped : BOOL := FALSE;
		v_prepositioned : BOOL := FALSE;
		v_rollingStarted : BOOL := FALSE;
		v_contactSeen : BOOL := FALSE;
		v_endSeen : BOOL := FALSE;
		v_rollQualified : BOOL := FALSE;
		v_returned : BOOL := FALSE;
		v_rejectLatched : BOOL := FALSE;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_fault : BOOL;
		v_faultCode : DINT;
		v_transitioned : BOOL;
		v_newState : DINT;
		fb_edge : User_RiseEdge;
	END_VAR

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	v_fault := FALSE;
	v_faultCode := 0;
	v_transitioned := FALSE;
	v_newState := v_state;

	v_resetGuard := (SafetyOK AND AirOK AND DriveReady AND NOT DriveAlarm AND NOT RollAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND HeadHome AND NOT HeadPreposition AND NOT RollingContact AND NOT RollEnd AND CenterMarginMm >= 7.9 AND SpindleStopped AND SpeedRPM <= 1.0 AND RollReady AND NOT RollBusy AND NOT RollDone AND NOT LubricantFlow) AND (SpeedRPM = SpeedRPM AND SpeedRPM <= 3.4028234663852886e38 AND SpeedRPM >= -3.4028234663852886e38) AND (CenterMarginMm = CenterMarginMm AND CenterMarginMm <= 3.4028234663852886e38 AND CenterMarginMm >= -3.4028234663852886e38) AND (ContactRevolutions = ContactRevolutions AND ContactRevolutions <= 3.4028234663852886e38 AND ContactRevolutions >= -3.4028234663852886e38);

	IF v_state = 999 THEN
		IF ResetCmd AND v_resetGuard THEN
			v_clamped := FALSE;
			v_prepositioned := FALSE;
			v_rollingStarted := FALSE;
			v_contactSeen := FALSE;
			v_endSeen := FALSE;
			v_rollQualified := FALSE;
			v_returned := FALSE;
			v_rejectLatched := FALSE;
			v_error := 0;
			v_newState := 0;
			v_transitioned := TRUE;
		END_IF;
	ELSE
		IF NOT SafetyOK THEN
			v_fault := TRUE;
			v_faultCode := 1;
		ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
			v_fault := TRUE;
			v_faultCode := 2;
		ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
			v_fault := TRUE;
			v_faultCode := 3;
		ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
			v_fault := TRUE;
			v_faultCode := 4;
		ELSIF NOT (SpeedRPM = SpeedRPM AND SpeedRPM <= 3.4028234663852886e38 AND SpeedRPM >= -3.4028234663852886e38) THEN
			v_fault := TRUE;
			v_faultCode := 900;
		ELSIF NOT (CenterMarginMm = CenterMarginMm AND CenterMarginMm <= 3.4028234663852886e38 AND CenterMarginMm >= -3.4028234663852886e38) THEN
			v_fault := TRUE;
			v_faultCode := 901;
		ELSIF NOT (ContactRevolutions = ContactRevolutions AND ContactRevolutions <= 3.4028234663852886e38 AND ContactRevolutions >= -3.4028234663852886e38) THEN
			v_fault := TRUE;
			v_faultCode := 902;
		ELSIF (NOT AirOK) OR (NOT DriveReady) OR DriveAlarm OR RollAlarm THEN
			v_fault := TRUE;
			v_faultCode := 5;
		ELSIF ((ClampOpen AND ClampClosed) OR (HeadHome AND HeadPreposition) OR (HeadHome AND (RollingContact OR RollEnd)) OR (SpindleStopped AND SpeedRPM > 1.0)) THEN
			v_fault := TRUE;
			v_faultCode := 6;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND ((NOT WorkpiecePresent) OR (NOT (BlankPrepared AND RollToolingQualified AND ShoulderClearanceQualified))) THEN
			v_fault := TRUE;
			v_faultCode := 7;
		ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75)) AND (NOT ClampClosed) THEN
			v_fault := TRUE;
			v_faultCode := 8;
		ELSIF ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND (NOT LubricantFlow) THEN
			v_fault := TRUE;
			v_faultCode := 9;
		ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND (NOT (SpeedRPM >= 580.0 AND SpeedRPM <= 620.0 AND NOT SpindleStopped)) THEN
			v_fault := TRUE;
			v_faultCode := 10;
		ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND ((NOT FeedOverride100) OR (NOT SingleBlockOff)) THEN
			v_fault := TRUE;
			v_faultCode := 11;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT (HeadHome AND NOT HeadPreposition AND NOT RollingContact AND NOT RollEnd AND CenterMarginMm >= 7.9)) THEN
			v_fault := TRUE;
			v_faultCode := 12;
		ELSIF (v_state = 35) AND RollingContact THEN
			v_fault := TRUE;
			v_faultCode := 13;
		ELSIF (v_state = 40) AND (NOT RollBusy) AND ((NOT HeadPreposition) OR RollingContact) THEN
			v_fault := TRUE;
			v_faultCode := 14;
		ELSIF RollBusy AND RollDone THEN
			v_fault := TRUE;
			v_faultCode := 15;
		ELSIF RollBusy AND ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 55)) THEN
			v_fault := TRUE;
			v_faultCode := 16;
		ELSIF RollDone AND ((v_state <> 45) AND (v_state <> 50) AND (v_state <> 55)) THEN
			v_fault := TRUE;
			v_faultCode := 17;
		ELSIF ((v_state = 45 AND NOT RollBusy AND NOT RollDone) OR (v_state = 50 AND NOT RollDone)) THEN
			v_fault := TRUE;
			v_faultCode := 18;
		ELSIF ((v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND RollDone AND ((RollRecipe <> 21) OR (NOT RecordComplete)) THEN
			v_fault := TRUE;
			v_faultCode := 19;
		ELSIF ((v_state <> 40) AND (v_state <> 45) AND (v_state <> 50) AND (v_state <> 55) AND (v_state <> 999)) AND (NOT (RollReady AND NOT RollBusy AND NOT RollDone)) THEN
			v_fault := TRUE;
			v_faultCode := 20;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT (SpindleStopped AND SpeedRPM <= 1.0)) THEN
			v_fault := TRUE;
			v_faultCode := 21;
		ELSIF (CenterMarginMm < 0.0) OR (CenterMarginMm > 8.1) OR (SpeedRPM < 0.0) OR (SpeedRPM > 650.0) OR (ContactRevolutions < 0.0) OR (ContactRevolutions >= 35.0) THEN
			v_fault := TRUE;
			v_faultCode := 22;
		END_IF;

		IF v_fault THEN
			v_newState := 999;
			v_error := v_faultCode;
			v_transitioned := TRUE;
		ELSE
			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND BlankPrepared AND RollToolingQualified AND ShoulderClearanceQualified AND ClampOpen AND HeadHome AND NOT HeadPreposition AND NOT RollingContact AND NOT RollEnd AND CenterMarginMm >= 7.9 AND SpindleStopped AND SpeedRPM <= 1.0 AND RollReady AND NOT RollBusy AND NOT RollDone AND NOT LubricantFlow THEN
						v_newState := 10;
						v_transitioned := TRUE;
						v_clamped := FALSE;
						v_prepositioned := FALSE;
						v_rollingStarted := FALSE;
						v_contactSeen := FALSE;
						v_endSeen := FALSE;
						v_rollQualified := FALSE;
						v_returned := FALSE;
						v_rejectLatched := FALSE;
					END_IF;
				10:
					IF ClampClosed AND NOT ClampOpen THEN
						v_newState := 20;
						v_transitioned := TRUE;
						v_clamped := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_error := 110;
					END_IF;
				20:
					IF LubricantFlow THEN
						v_newState := 30;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_error := 120;
					END_IF;
				30:
					IF SpeedRPM >= 580.0 AND SpeedRPM <= 620.0 AND NOT SpindleStopped THEN
						v_newState := 35;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_error := 130;
					END_IF;
				35:
					IF HeadPreposition AND NOT HeadHome AND NOT RollingContact AND CenterMarginMm >= 3.9 THEN
						v_newState := 40;
						v_transitioned := TRUE;
						v_prepositioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_error := 135;
					END_IF;
				40:
					IF RollBusy THEN
						v_newState := 45;
						v_transitioned := TRUE;
						v_rollingStarted := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_error := 140;
					END_IF;
				45:
					IF RollDone AND NOT RollBusy THEN
						v_newState := 50;
						v_transitioned := TRUE;
					ELSIF RollEnd AND v_contactSeen AND NOT v_endSeen THEN
						v_newState := 45;
						v_endSeen := TRUE;
					ELSIF RollingContact AND NOT v_contactSeen THEN
						v_newState := 45;
						v_contactSeen := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_error := 145;
					END_IF;
				50:
					IF ProcessAccepted AND v_contactSeen AND v_endSeen AND ContactRevolutions >= 18.0 AND ContactRevolutions <= 26.0 THEN
						v_newState := 55;
						v_transitioned := TRUE;
						v_rollQualified := TRUE;
					ELSIF TRUE THEN
						v_newState := 55;
						v_transitioned := TRUE;
						v_rejectLatched := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_error := 150;
					END_IF;
				55:
					IF RollReady AND NOT RollBusy AND NOT RollDone THEN
						v_newState := 60;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_error := 155;
					END_IF;
				60:
					IF HeadHome AND NOT HeadPreposition AND NOT RollingContact AND NOT RollEnd AND CenterMarginMm >= 7.9 THEN
						v_newState := 70;
						v_transitioned := TRUE;
						v_returned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_error := 160;
					END_IF;
				70:
					IF SpindleStopped AND SpeedRPM <= 1.0 THEN
						v_newState := 75;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_error := 170;
					END_IF;
				75:
					IF NOT LubricantFlow THEN
						v_newState := 80;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_error := 175;
					END_IF;
				80:
					IF ClampOpen AND v_rejectLatched THEN
						v_newState := 91;
						v_transitioned := TRUE;
					ELSIF ClampOpen AND v_rollQualified AND NOT v_rejectLatched THEN
						v_newState := 90;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_error := 180;
					END_IF;
				90:
					IF CycleAck AND NOT WorkpiecePresent THEN
						v_newState := 0;
						v_transitioned := TRUE;
					END_IF;
				91:
					IF CycleAck AND NOT WorkpiecePresent THEN
						v_newState := 0;
						v_transitioned := TRUE;
					END_IF;
			END_CASE;
		END_IF;
	END_IF;

	IF v_transitioned THEN
		v_state := v_newState;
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
	ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75));
	ClampOpenCmd := (v_state = 80) AND HeadHome AND NOT HeadPreposition AND NOT RollingContact AND NOT RollEnd AND CenterMarginMm >= 7.9 AND SpindleStopped AND SpeedRPM <= 1.0 AND RollReady AND NOT RollBusy AND NOT RollDone AND NOT LubricantFlow;
	LubricantCmd := ((v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 70));
	SpinRunCmd := ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND LubricantFlow;
	SpinStopCmd := ((v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 999));
	ApproachCmd := (v_state = 35) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND BlankPrepared AND RollToolingQualified AND ShoulderClearanceQualified AND LubricantFlow AND SpeedRPM >= 580.0 AND SpeedRPM <= 620.0 AND NOT SpindleStopped AND FeedOverride100 AND SingleBlockOff AND RollReady AND NOT RollBusy AND NOT RollDone AND NOT RollingContact;
	RollExecute := (v_state = 40) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND BlankPrepared AND RollToolingQualified AND ShoulderClearanceQualified AND LubricantFlow AND SpeedRPM >= 580.0 AND SpeedRPM <= 620.0 AND NOT SpindleStopped AND FeedOverride100 AND SingleBlockOff AND HeadPreposition AND NOT HeadHome AND NOT RollingContact;
	RollAck := (v_state = 55);
	RollAbort := (v_state = 999);
	RollRequest := 21;
	QualityOK := (v_state = 90);
	QualityNOK := (v_state = 91);
	Quarantine := v_rejectLatched OR ((v_state = 999) AND v_rollingStarted);
END_FUNCTION_BLOCK