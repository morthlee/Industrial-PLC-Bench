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
		RamTop : BOOL;
		DriveReady : BOOL;
		DriveAlarm : BOOL;
		PositionMm : REAL;
		ForceN : REAL;
		InsertStaged : BOOL;
		InsertAtPress : BOOL;
		LoaderHome : BOOL;
		LoaderReady : BOOL;
		LoaderBusy : BOOL;
		LoaderDone : BOOL;
		LoaderAlarm : BOOL;
		PairGaugeHome : BOOL;
		PairGaugeSeated : BOOL;
		PairGaugeDone : BOOL;
		InterferenceMm : REAL;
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
		ForceModeCmd : BOOL;
		RetractCmd : BOOL;
		ForceSetpointN : REAL;
		QualityOK : BOOL;
		QualityNOK : BOOL;
		LoadExecute : BOOL;
		LoadAck : BOOL;
		LoadAbort : BOOL;
		PairGaugeInsertCmd : BOOL;
		PairGaugeMeasureCmd : BOOL;
		PairGaugeRetractCmd : BOOL;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_rejectLatched : BOOL;
		v_loaded : BOOL;
		v_pairOK : BOOL;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_posValid : BOOL;
		v_forceValid : BOOL;
		v_interValid : BOOL;
		fb_edge : User_RiseEdge;
	END_VAR

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_posValid := (PositionMm = PositionMm) AND (PositionMm <= 3.4028234663852886e38) AND (PositionMm >= -3.4028234663852886e38);
	v_forceValid := (ForceN = ForceN) AND (ForceN <= 3.4028234663852886e38) AND (ForceN >= -3.4028234663852886e38);
	v_interValid := (InterferenceMm = InterferenceMm) AND (InterferenceMm <= 3.4028234663852886e38) AND (InterferenceMm >= -3.4028234663852886e38);

	v_resetGuard := SafetyOK AND AirOK AND RamTop AND DriveReady AND NOT DriveAlarm AND ClampOpen AND NOT ClampClosed AND LoaderHome AND NOT LoaderBusy AND NOT LoaderDone AND NOT LoaderAlarm AND PairGaugeHome AND NOT PairGaugeSeated AND NOT PairGaugeDone AND v_posValid AND v_forceValid AND v_interValid;

	IF v_state = 999 THEN
		IF ResetCmd AND v_resetGuard THEN
			v_rejectLatched := FALSE;
			v_loaded := FALSE;
			v_pairOK := FALSE;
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
		ELSIF NOT v_posValid THEN
			v_error := 900;
			v_state := 999;
		ELSIF NOT v_forceValid THEN
			v_error := 901;
			v_state := 999;
		ELSIF NOT v_interValid THEN
			v_error := 902;
			v_state := 999;
		ELSIF NOT AirOK THEN
			v_error := 5;
			v_state := 999;
		ELSIF ClampClosed AND ClampOpen THEN
			v_error := 6;
			v_state := 999;
		ELSIF DriveAlarm THEN
			v_error := 30;
			v_state := 999;
		ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND NOT ClampClosed THEN
			v_error := 31;
			v_state := 999;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND NOT WorkpiecePresent THEN
			v_error := 32;
			v_state := 999;
		ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND (ForceN > 1000.0) THEN
			v_error := 33;
			v_state := 999;
		ELSIF NOT LoaderReady OR LoaderAlarm THEN
			v_error := 70;
			v_state := 999;
		ELSIF LoaderBusy AND LoaderDone THEN
			v_error := 71;
			v_state := 999;
		ELSIF v_state = 17 AND NOT LoaderBusy AND NOT LoaderDone THEN
			v_error := 72;
			v_state := 999;
		ELSIF PairGaugeHome AND PairGaugeSeated THEN
			v_error := 73;
			v_state := 999;
		ELSIF v_state = 12 AND NOT PairGaugeSeated THEN
			v_error := 74;
			v_state := 999;
		ELSIF ((v_state = 10) OR (v_state = 11)) AND PairGaugeDone THEN
			v_error := 75;
			v_state := 999;
		ELSIF ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13)) AND NOT WorkpiecePresent THEN
			v_error := 82;
			v_state := 999;
		ELSIF ((v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13)) AND NOT ClampClosed THEN
			v_error := 83;
			v_state := 999;
		ELSIF ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13)) AND NOT RamTop THEN
			v_error := 84;
			v_state := 999;
		ELSIF ((v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 10) OR (v_state = 16)) AND NOT InsertStaged THEN
			v_error := 85;
			v_state := 999;
		ELSIF ((v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 10) OR (v_state = 16)) AND LoaderDone THEN
			v_error := 86;
			v_state := 999;
		ELSIF ((v_state = 18) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND NOT InsertAtPress THEN
			v_error := 87;
			v_state := 999;
		ELSIF ((v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 10) OR (v_state = 18) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND (NOT LoaderHome OR LoaderBusy) THEN
			v_error := 88;
			v_state := 999;
		ELSIF ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND NOT PairGaugeHome THEN
			v_error := 89;
			v_state := 999;
		ELSE
			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND RamTop AND DriveReady AND NOT DriveAlarm AND InsertStaged AND NOT InsertAtPress AND LoaderReady AND LoaderHome AND NOT LoaderBusy AND NOT LoaderDone AND NOT LoaderAlarm AND PairGaugeHome AND NOT PairGaugeSeated AND NOT PairGaugeDone THEN
						v_rejectLatched := FALSE;
						v_loaded := FALSE;
						v_pairOK := FALSE;
						v_state := 10;
					END_IF;
				10:
					IF ClampClosed THEN
						v_state := 11;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 110;
						v_state := 999;
					END_IF;
				11:
					IF PairGaugeSeated AND NOT PairGaugeDone THEN
						v_state := 12;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 111;
						v_state := 999;
					END_IF;
				12:
					IF PairGaugeDone AND (InterferenceMm >= 0.015) AND (InterferenceMm <= 0.035) THEN
						v_pairOK := TRUE;
						v_state := 13;
					ELSIF PairGaugeDone THEN
						v_rejectLatched := TRUE;
						v_state := 13;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 112;
						v_state := 999;
					END_IF;
				13:
					IF PairGaugeHome AND NOT PairGaugeDone AND v_rejectLatched THEN
						v_state := 60;
					ELSIF PairGaugeHome AND NOT PairGaugeDone AND v_pairOK THEN
						v_state := 16;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 113;
						v_state := 999;
					END_IF;
				16:
					IF LoaderBusy THEN
						v_state := 17;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 116;
						v_state := 999;
					END_IF;
				17:
					IF LoaderDone AND NOT LoaderBusy AND LoaderHome AND InsertAtPress THEN
						v_loaded := TRUE;
						v_state := 18;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 117;
						v_state := 999;
					END_IF;
				18:
					IF NOT LoaderDone AND LoaderHome AND InsertAtPress THEN
						v_state := 20;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 118;
						v_state := 999;
					END_IF;
				20:
					IF PositionMm >= 2.0 THEN
						v_state := 30;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 120;
						v_state := 999;
					END_IF;
				30:
					IF PositionMm > 5.2 THEN
						v_rejectLatched := TRUE;
						v_state := 50;
					ELSIF (PositionMm >= 4.8) AND (ForceN >= 800.0) THEN
						v_state := 40;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 130;
						v_state := 999;
					END_IF;
				40:
					IF (ForceN < 800.0) OR (PositionMm < 4.8) OR (PositionMm > 5.2) THEN
						v_rejectLatched := TRUE;
						v_state := 50;
					ELSIF v_elapsedMs >= 300 THEN
						v_state := 50;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 140;
						v_state := 999;
					END_IF;
				50:
					IF RamTop THEN
						v_state := 60;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 150;
						v_state := 999;
					END_IF;
				60:
					IF ClampOpen AND NOT v_rejectLatched THEN
						v_state := 90;
					ELSIF ClampOpen AND v_rejectLatched THEN
						v_state := 91;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 160;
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
	ClampCloseCmd := ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50));
	ClampOpenCmd := (v_state = 60) AND RamTop AND LoaderHome AND NOT LoaderBusy AND PairGaugeHome;
	ApproachCmd := (v_state = 20);
	ForceModeCmd := ((v_state = 30) OR (v_state = 40));
	RetractCmd := (v_state = 50);
	IF (v_state = 30) OR (v_state = 40) THEN
		ForceSetpointN := 900.0;
	ELSE
		ForceSetpointN := 0.0;
	END_IF;
	QualityOK := (v_state = 90);
	QualityNOK := (v_state = 91);
	LoadExecute := (v_state = 16) AND PairGaugeHome AND RamTop AND ClampClosed AND InsertStaged;
	LoadAck := (v_state = 18);
	LoadAbort := (v_state = 999);
	PairGaugeInsertCmd := (v_state = 11) AND RamTop AND ClampClosed AND InsertStaged AND LoaderHome;
	PairGaugeMeasureCmd := (v_state = 12) AND PairGaugeSeated AND RamTop AND InsertStaged;
	PairGaugeRetractCmd := (v_state = 13) AND RamTop AND LoaderHome;

END_FUNCTION_BLOCK