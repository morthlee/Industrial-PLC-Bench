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
		HeadHome : BOOL;
		AtFace : BOOL;
		PilotReady : BOOL;
		ChamferReady : BOOL;
		HolderAligned : BOOL;
		TipWet : BOOL;
		HoleFluidPresent : BOOL;
		SpinTurning : BOOL;
		SlowAtSpeed : BOOL;
		CutAtSpeed : BOOL;
		SpinStopped : BOOL;
		DriveReady : BOOL;
		DriveAlarm : BOOL;
		DepthMm : REAL;
		ThrustN : REAL;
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
		TipLubeCmd : BOOL;
		SlowSpeedCmd : BOOL;
		CutSpeedCmd : BOOL;
		SpinStopCmd : BOOL;
		ApproachCmd : BOOL;
		BroachFeedCmd : BOOL;
		RapidRetractCmd : BOOL;
		AbortCmd : BOOL;
		QualityOK : BOOL;
		QualityNOK : BOOL;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_loaded : BOOL;
		v_reached : BOOL;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_depthValid : BOOL;
		v_thrustValid : BOOL;
	END_VAR
	VAR
		fb_edge : User_RiseEdge;
	END_VAR

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	v_depthValid := (DepthMm = DepthMm) AND (DepthMm <= 3.4028234663852886e38) AND (DepthMm >= -3.4028234663852886e38);
	v_thrustValid := (ThrustN = ThrustN) AND (ThrustN <= 3.4028234663852886e38) AND (ThrustN >= -3.4028234663852886e38);

	v_resetGuard := (SafetyOK AND DriveReady AND NOT DriveAlarm AND HeadHome AND NOT AtFace AND SpinStopped AND NOT SpinTurning AND NOT SlowAtSpeed AND NOT CutAtSpeed AND ClampOpen AND NOT ClampClosed AND NOT HoleFluidPresent) AND v_depthValid AND v_thrustValid;

	IF v_state = 999 THEN
		IF ResetCmd AND v_resetGuard THEN
			v_loaded := FALSE;
			v_reached := FALSE;
			v_error := 0;
			v_state := 0;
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
		ELSIF NOT v_depthValid THEN
			v_state := 999;
			v_error := 900;
		ELSIF NOT v_thrustValid THEN
			v_state := 999;
			v_error := 901;
		ELSIF (NOT DriveReady) OR DriveAlarm THEN
			v_state := 999;
			v_error := 5;
		ELSIF ClampOpen AND ClampClosed THEN
			v_state := 999;
			v_error := 10;
		ELSIF HeadHome AND AtFace THEN
			v_state := 999;
			v_error := 11;
		ELSIF ((SpinTurning AND SpinStopped) OR (SlowAtSpeed AND CutAtSpeed) OR ((SlowAtSpeed OR CutAtSpeed) AND NOT SpinTurning)) THEN
			v_state := 999;
			v_error := 12;
		ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80)) AND NOT ClampClosed THEN
			v_state := 999;
			v_error := 13;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND NOT WorkpiecePresent THEN
			v_state := 999;
			v_error := 14;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND (NOT PilotReady OR NOT ChamferReady OR NOT HolderAligned) THEN
			v_state := 999;
			v_error := 15;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND HoleFluidPresent THEN
			v_state := 999;
			v_error := 16;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND NOT SpinStopped THEN
			v_state := 999;
			v_error := 17;
		ELSIF ((v_state = 30) OR (v_state = 40)) AND (NOT SpinTurning OR NOT SlowAtSpeed) THEN
			v_state := 999;
			v_error := 18;
		ELSIF ((v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND NOT SpinTurning THEN
			v_state := 999;
			v_error := 19;
		ELSIF v_state = 60 AND NOT CutAtSpeed THEN
			v_state := 999;
			v_error := 20;
		ELSIF ((v_state = 25) OR (v_state = 30)) AND NOT TipWet THEN
			v_state := 999;
			v_error := 21;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25)) AND NOT HeadHome THEN
			v_state := 999;
			v_error := 22;
		ELSIF (DepthMm < 0.0) OR (DepthMm > 8.2) OR (ThrustN < 0.0) OR (ThrustN > 1200.0) THEN
			v_state := 999;
			v_error := 23;
		ELSE
			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND HeadHome AND SpinStopped AND PilotReady AND ChamferReady AND HolderAligned AND NOT HoleFluidPresent THEN
						v_loaded := FALSE;
						v_reached := FALSE;
						v_state := 10;
					END_IF;
				10:
					IF ClampClosed THEN
						v_state := 20;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 110;
					END_IF;
				20:
					IF v_elapsedMs >= 200 AND TipWet THEN
						v_state := 25;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 120;
					END_IF;
				25:
					IF SlowAtSpeed AND SpinTurning THEN
						v_state := 30;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 125;
					END_IF;
				30:
					IF AtFace THEN
						v_state := 40;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 130;
					END_IF;
				40:
					IF DepthMm >= 0.254 THEN
						v_state := 50;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 140;
					END_IF;
				50:
					IF CutAtSpeed THEN
						v_state := 60;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 150;
					END_IF;
				60:
					IF DepthMm >= 8.0 AND v_loaded THEN
						v_reached := TRUE;
						v_state := 70;
					ELSIF DepthMm >= 8.0 THEN
						v_state := 70;
					ELSIF (DepthMm >= 1.0) AND (DepthMm <= 7.0) AND (ThrustN >= 300.0) AND NOT v_loaded THEN
						v_loaded := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 160;
					END_IF;
				70:
					IF HeadHome THEN
						v_state := 80;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 170;
					END_IF;
				80:
					IF SpinStopped THEN
						v_state := 85;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 180;
					END_IF;
				85:
					IF ClampOpen AND v_reached AND v_loaded THEN
						v_state := 90;
					ELSIF ClampOpen THEN
						v_state := 91;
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
	ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80));
	ClampOpenCmd := (v_state = 85) AND HeadHome AND SpinStopped;
	TipLubeCmd := (v_state = 20) AND HeadHome AND SpinStopped AND ClampClosed;
	SlowSpeedCmd := ((v_state = 25) OR (v_state = 30) OR (v_state = 40)) AND ClampClosed AND WorkpiecePresent;
	CutSpeedCmd := ((v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND ClampClosed AND WorkpiecePresent;
	SpinStopCmd := ((v_state = 80) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999));
	ApproachCmd := (v_state = 30) AND SlowAtSpeed AND SpinTurning AND ClampClosed;
	BroachFeedCmd := ((v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND SpinTurning AND ClampClosed AND WorkpiecePresent AND NOT HoleFluidPresent;
	RapidRetractCmd := (v_state = 70) AND SpinTurning AND ClampClosed;
	AbortCmd := (v_state = 999);
	QualityOK := (v_state = 90);
	QualityNOK := (v_state = 91);

END_FUNCTION_BLOCK