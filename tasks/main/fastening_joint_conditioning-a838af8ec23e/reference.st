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
		ToolHome : BOOL;
		ToolEngaged : BOOL;
		BitPresent : BOOL;
		UnitReady : BOOL;
		UnitBusy : BOOL;
		UnitDone : BOOL;
		UnitStopped : BOOL;
		UnitAlarm : BOOL;
		TorqueNm : REAL;
		AngleDeg : REAL;
		ActiveJob : DINT;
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
		ToolDownCmd : BOOL;
		ToolUpCmd : BOOL;
		UnitExecute : BOOL;
		UnitAbort : BOOL;
		UnitAck : BOOL;
		QualityOK : BOOL;
		QualityNOK : BOOL;
		TargetTorqueNm : REAL;
		JobRequest : DINT;
		UnitForwardCmd : BOOL;
		UnitReverseCmd : BOOL;
		TargetAngleDeg : REAL;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_qualified : BOOL;
		v_rejectLatched : BOOL;
		v_firstPassed : BOOL;
		v_conditioned : BOOL;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_torqueValid : BOOL;
		v_angleValid : BOOL;
		fb_edge : User_RisingEdge;
	END_VAR

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_torqueValid := (TorqueNm = TorqueNm) AND (TorqueNm <= 3.4028234663852886e38) AND (TorqueNm >= -3.4028234663852886e38);
	v_angleValid := (AngleDeg = AngleDeg) AND (AngleDeg <= 3.4028234663852886e38) AND (AngleDeg >= -3.4028234663852886e38);

	IF v_state = 999 THEN
		v_resetGuard := (SafetyOK AND AirOK AND ToolHome AND NOT ToolEngaged AND UnitStopped AND NOT UnitBusy AND NOT UnitAlarm AND ClampOpen AND NOT ClampClosed AND (TorqueNm >= 0.0) AND (AngleDeg >= 0.0)) AND v_torqueValid AND v_angleValid;
		IF ResetCmd AND v_resetGuard THEN
			v_qualified := FALSE;
			v_rejectLatched := FALSE;
			v_firstPassed := FALSE;
			v_conditioned := FALSE;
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
		ELSIF (NOT AutoMode) AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
			v_error := 3;
			v_state := 999;
		ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
			v_error := 4;
			v_state := 999;
		ELSIF NOT v_torqueValid THEN
			v_error := 900;
			v_state := 999;
		ELSIF NOT v_angleValid THEN
			v_error := 901;
			v_state := 999;
		ELSIF NOT AirOK THEN
			v_error := 5;
			v_state := 999;
		ELSIF ClampClosed AND ClampOpen THEN
			v_error := 6;
			v_state := 999;
		ELSIF ToolHome AND ToolEngaged THEN
			v_error := 84;
			v_state := 999;
		ELSIF UnitAlarm THEN
			v_error := 85;
			v_state := 999;
		ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 42) OR (v_state = 44) OR (v_state = 46) OR (v_state = 48) OR (v_state = 49) OR (v_state = 52) OR (v_state = 50) OR (v_state = 60)) AND (NOT ClampClosed) THEN
			v_error := 86;
			v_state := 999;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 42) OR (v_state = 44) OR (v_state = 46) OR (v_state = 48) OR (v_state = 49) OR (v_state = 52) OR (v_state = 50)) AND (NOT WorkpiecePresent) THEN
			v_error := 87;
			v_state := 999;
		ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 42) OR (v_state = 44) OR (v_state = 46) OR (v_state = 48) OR (v_state = 49) OR (v_state = 52)) AND (NOT BitPresent) THEN
			v_error := 88;
			v_state := 999;
		ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 42) OR (v_state = 44) OR (v_state = 46) OR (v_state = 48) OR (v_state = 49) OR (v_state = 52)) AND (NOT ToolEngaged) THEN
			v_error := 89;
			v_state := 999;
		ELSIF TorqueNm > 15.0 THEN
			v_error := 92;
			v_state := 999;
		ELSIF ((v_state = 30) OR (v_state = 44) OR (v_state = 49)) AND UnitDone THEN
			v_error := 93;
			v_state := 999;
		ELSIF ((v_state = 40) OR (v_state = 46) OR (v_state = 52)) AND (NOT UnitBusy) AND (NOT UnitDone) THEN
			v_error := 94;
			v_state := 999;
		ELSIF (TorqueNm < 0.0) OR (AngleDeg < 0.0) THEN
			v_error := 95;
			v_state := 999;
		ELSIF ((v_state = 30) OR (v_state = 40)) AND (UnitBusy OR UnitDone) AND (ActiveJob <> 1) THEN
			v_error := 96;
			v_state := 999;
		ELSIF ((v_state = 44) OR (v_state = 46)) AND (UnitBusy OR UnitDone) AND (ActiveJob <> 2) THEN
			v_error := 97;
			v_state := 999;
		ELSIF ((v_state = 49) OR (v_state = 52)) AND (UnitBusy OR UnitDone) AND (ActiveJob <> 3) THEN
			v_error := 98;
			v_state := 999;
		ELSE
			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolHome AND BitPresent AND UnitReady AND (NOT UnitBusy) AND (NOT UnitDone) AND UnitStopped THEN
						v_qualified := FALSE;
						v_rejectLatched := FALSE;
						v_firstPassed := FALSE;
						v_conditioned := FALSE;
						v_state := 10;
					END_IF;
				10:
					IF ClampClosed THEN
						v_state := 20;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 110;
						v_state := 999;
					END_IF;
				20:
					IF ToolEngaged THEN
						v_state := 30;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 120;
						v_state := 999;
					END_IF;
				30:
					IF UnitBusy THEN
						v_state := 40;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 130;
						v_state := 999;
					END_IF;
				40:
					IF UnitDone AND (NOT UnitBusy) AND (TorqueNm >= 7.5) AND (TorqueNm <= 8.5) THEN
						v_firstPassed := TRUE;
						v_state := 42;
					ELSIF UnitDone AND (NOT UnitBusy) THEN
						v_rejectLatched := TRUE;
						v_state := 50;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 140;
						v_state := 999;
					END_IF;
				42:
					IF UnitReady AND (NOT UnitBusy) AND (NOT UnitDone) AND UnitStopped THEN
						v_state := 44;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 142;
						v_state := 999;
					END_IF;
				44:
					IF UnitBusy THEN
						v_state := 46;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 144;
						v_state := 999;
					END_IF;
				46:
					IF UnitDone AND (NOT UnitBusy) AND (AngleDeg >= 175.0) AND (AngleDeg <= 185.0) AND (TorqueNm <= 1.0) THEN
						v_conditioned := TRUE;
						v_state := 48;
					ELSIF UnitDone AND (NOT UnitBusy) THEN
						v_rejectLatched := TRUE;
						v_state := 50;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 146;
						v_state := 999;
					END_IF;
				48:
					IF UnitReady AND (NOT UnitBusy) AND (NOT UnitDone) AND UnitStopped THEN
						v_state := 49;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 148;
						v_state := 999;
					END_IF;
				49:
					IF UnitBusy THEN
						v_state := 52;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 149;
						v_state := 999;
					END_IF;
				52:
					IF UnitDone AND (NOT UnitBusy) AND (TorqueNm >= 11.0) AND (TorqueNm <= 13.0) AND (AngleDeg >= 180.0) AND (AngleDeg <= 360.0) THEN
						v_qualified := TRUE;
						v_state := 50;
					ELSIF UnitDone AND (NOT UnitBusy) THEN
						v_rejectLatched := TRUE;
						v_state := 50;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 152;
						v_state := 999;
					END_IF;
				50:
					IF UnitStopped THEN
						v_state := 60;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 150;
						v_state := 999;
					END_IF;
				60:
					IF ToolHome THEN
						v_state := 70;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 160;
						v_state := 999;
					END_IF;
				70:
					IF ClampOpen AND v_firstPassed AND v_conditioned AND v_qualified AND (NOT v_rejectLatched) THEN
						v_state := 90;
					ELSIF ClampOpen THEN
						v_rejectLatched := TRUE;
						v_state := 91;
					ELSIF v_elapsedMs >= 3000 THEN
						v_error := 170;
						v_state := 999;
					END_IF;
				90:
					IF CycleAck AND (NOT WorkpiecePresent) THEN
						v_state := 0;
					END_IF;
				91:
					IF CycleAck AND (NOT WorkpiecePresent) THEN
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
	IF (v_state = 0) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999) THEN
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
	IF (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 42) OR (v_state = 44) OR (v_state = 46) OR (v_state = 48) OR (v_state = 49) OR (v_state = 52) OR (v_state = 50) OR (v_state = 60) THEN
		ClampCloseCmd := TRUE;
	ELSE
		ClampCloseCmd := FALSE;
	END_IF;
	IF (v_state = 70) AND ToolHome AND UnitStopped THEN
		ClampOpenCmd := TRUE;
	ELSE
		ClampOpenCmd := FALSE;
	END_IF;
	IF v_state = 20 THEN
		ToolDownCmd := TRUE;
	ELSE
		ToolDownCmd := FALSE;
	END_IF;
	IF (v_state = 60) AND UnitStopped THEN
		ToolUpCmd := TRUE;
	ELSE
		ToolUpCmd := FALSE;
	END_IF;
	IF (v_state = 30) OR (v_state = 44) OR (v_state = 49) THEN
		UnitExecute := TRUE;
	ELSE
		UnitExecute := FALSE;
	END_IF;
	IF v_state = 999 THEN
		UnitAbort := TRUE;
	ELSE
		UnitAbort := FALSE;
	END_IF;
	IF UnitStopped AND (((v_state = 42) OR (v_state = 48)) OR (CycleAck AND ((v_state = 0) OR (v_state = 90) OR (v_state = 91)))) THEN
		UnitAck := TRUE;
	ELSE
		UnitAck := FALSE;
	END_IF;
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
	IF (v_state = 30) OR (v_state = 40) THEN
		TargetTorqueNm := 8.0;
	ELSIF (v_state = 49) OR (v_state = 52) THEN
		TargetTorqueNm := 12.0;
	ELSE
		TargetTorqueNm := 0.0;
	END_IF;
	IF (v_state = 30) OR (v_state = 40) OR (v_state = 42) THEN
		JobRequest := 1;
	ELSIF (v_state = 44) OR (v_state = 46) OR (v_state = 48) THEN
		JobRequest := 2;
	ELSIF (v_state = 49) OR (v_state = 52) THEN
		JobRequest := 3;
	ELSE
		JobRequest := 0;
	END_IF;
	IF (v_state = 30) OR (v_state = 49) THEN
		UnitForwardCmd := TRUE;
	ELSE
		UnitForwardCmd := FALSE;
	END_IF;
	IF v_state = 44 THEN
		UnitReverseCmd := TRUE;
	ELSE
		UnitReverseCmd := FALSE;
	END_IF;
	IF (v_state = 44) OR (v_state = 46) THEN
		TargetAngleDeg := 180.0;
	ELSE
		TargetAngleDeg := 0.0;
	END_IF;
END_FUNCTION_BLOCK