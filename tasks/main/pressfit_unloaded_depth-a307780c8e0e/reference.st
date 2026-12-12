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
		RamTop : BOOL;
		DriveReady : BOOL;
		DriveAlarm : BOOL;
		PositionMm : REAL;
		ForceN : REAL;
		ProbeHome : BOOL;
		ProbeContact : BOOL;
		ProbeDone : BOOL;
		FinalDepthMm : REAL;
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
		ProbeDownCmd : BOOL;
		MeasureCmd : BOOL;
		ProbeUpCmd : BOOL;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_rejectLatched : BOOL;
		v_postDepthOK : BOOL;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_posValid : BOOL;
		v_forceValid : BOOL;
		v_depthValid : BOOL;
		fb_edge : User_RisingEdge;
	END_VAR

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_posValid := (PositionMm = PositionMm) AND (PositionMm <= 3.4028234663852886e38) AND (PositionMm >= -3.4028234663852886e38);
	v_forceValid := (ForceN = ForceN) AND (ForceN <= 3.4028234663852886e38) AND (ForceN >= -3.4028234663852886e38);
	v_depthValid := (FinalDepthMm = FinalDepthMm) AND (FinalDepthMm <= 3.4028234663852886e38) AND (FinalDepthMm >= -3.4028234663852886e38);

	v_resetGuard := (SafetyOK AND AirOK AND RamTop AND DriveReady AND NOT DriveAlarm AND ClampOpen AND NOT ClampClosed AND ProbeHome AND NOT ProbeContact AND NOT ProbeDone) AND v_posValid AND v_forceValid AND v_depthValid;

	IF v_state = 999 THEN
		IF ResetCmd AND v_resetGuard THEN
			v_rejectLatched := FALSE;
			v_postDepthOK := FALSE;
			v_error := 0;
			v_state := 0;
		END_IF;
	ELSIF (NOT SafetyOK) THEN
		v_error := 1;
		v_state := 999;
	ELSIF (StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91))) THEN
		v_error := 2;
		v_state := 999;
	ELSIF ((NOT AutoMode) AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91))) THEN
		v_error := 3;
		v_state := 999;
	ELSIF ((CycleMs <= 0) OR (CycleMs > 100)) THEN
		v_error := 4;
		v_state := 999;
	ELSIF (NOT v_posValid) THEN
		v_error := 900;
		v_state := 999;
	ELSIF (NOT v_forceValid) THEN
		v_error := 901;
		v_state := 999;
	ELSIF (NOT v_depthValid) THEN
		v_error := 902;
		v_state := 999;
	ELSIF (NOT AirOK) THEN
		v_error := 5;
		v_state := 999;
	ELSIF (ClampClosed AND ClampOpen) THEN
		v_error := 6;
		v_state := 999;
	ELSIF (DriveAlarm) THEN
		v_error := 30;
		v_state := 999;
	ELSIF (((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND (NOT ClampClosed)) THEN
		v_error := 31;
		v_state := 999;
	ELSIF (((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND (NOT WorkpiecePresent)) THEN
		v_error := 32;
		v_state := 999;
	ELSIF (((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND (ForceN > 1000.0)) THEN
		v_error := 33;
		v_state := 999;
	ELSIF (ProbeHome AND ProbeContact) THEN
		v_error := 60;
		v_state := 999;
	ELSIF (((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 52) OR (v_state = 60)) AND (NOT ProbeHome)) THEN
		v_error := 61;
		v_state := 999;
	ELSIF (((v_state = 52) OR (v_state = 53) OR (v_state = 54) OR (v_state = 55) OR (v_state = 60)) AND (NOT RamTop)) THEN
		v_error := 62;
		v_state := 999;
	ELSIF (((v_state = 52) OR (v_state = 53) OR (v_state = 54) OR (v_state = 55)) AND ((NOT ClampClosed) OR (NOT WorkpiecePresent))) THEN
		v_error := 63;
		v_state := 999;
	ELSIF (((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 52) OR (v_state = 53)) AND (ProbeDone)) THEN
		v_error := 64;
		v_state := 999;
	ELSIF ((v_state = 54) AND (NOT ProbeContact)) THEN
		v_error := 65;
		v_state := 999;
	ELSIF (FinalDepthMm < 0.0) THEN
		v_error := 66;
		v_state := 999;
	ELSE
		CASE v_state OF
			0:
				IF (AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND RamTop AND DriveReady AND NOT DriveAlarm AND ProbeHome AND NOT ProbeContact AND NOT ProbeDone) THEN
					v_rejectLatched := FALSE;
					v_postDepthOK := FALSE;
					v_state := 10;
				END_IF;
			10:
				IF (ClampClosed) THEN
					v_state := 20;
				ELSIF (v_elapsedMs >= 3000) THEN
					v_error := 110;
					v_state := 999;
				END_IF;
			20:
				IF (PositionMm >= 2.0) THEN
					v_state := 30;
				ELSIF (v_elapsedMs >= 3000) THEN
					v_error := 120;
					v_state := 999;
				END_IF;
			30:
				IF (PositionMm > 5.2) THEN
					v_rejectLatched := TRUE;
					v_state := 50;
				ELSIF ((PositionMm >= 4.8) AND (ForceN >= 800.0)) THEN
					v_state := 40;
				ELSIF (v_elapsedMs >= 3000) THEN
					v_error := 130;
					v_state := 999;
				END_IF;
			40:
				IF ((ForceN < 800.0) OR (PositionMm < 4.8) OR (PositionMm > 5.2)) THEN
					v_rejectLatched := TRUE;
					v_state := 50;
				ELSIF (v_elapsedMs >= 300) THEN
					v_state := 50;
				ELSIF (v_elapsedMs >= 3000) THEN
					v_error := 140;
					v_state := 999;
				END_IF;
			50:
				IF (RamTop AND v_rejectLatched) THEN
					v_state := 60;
				ELSIF (RamTop) THEN
					v_state := 52;
				ELSIF (v_elapsedMs >= 3000) THEN
					v_error := 150;
					v_state := 999;
				END_IF;
			60:
				IF (ClampOpen AND v_postDepthOK AND NOT v_rejectLatched) THEN
					v_state := 90;
				ELSIF (ClampOpen AND v_rejectLatched) THEN
					v_state := 91;
				ELSIF (v_elapsedMs >= 3000) THEN
					v_error := 160;
					v_state := 999;
				END_IF;
			90:
				IF (CycleAck AND NOT WorkpiecePresent) THEN
					v_state := 0;
				END_IF;
			91:
				IF (CycleAck AND NOT WorkpiecePresent) THEN
					v_state := 0;
				END_IF;
			52:
				IF (v_elapsedMs >= 200) THEN
					v_state := 53;
				ELSIF (v_elapsedMs >= 3000) THEN
					v_error := 152;
					v_state := 999;
				END_IF;
			53:
				IF (ProbeContact AND NOT ProbeDone) THEN
					v_state := 54;
				ELSIF (v_elapsedMs >= 3000) THEN
					v_error := 153;
					v_state := 999;
				END_IF;
			54:
				IF (ProbeDone AND (FinalDepthMm >= 4.8) AND (FinalDepthMm <= 5.2)) THEN
					v_postDepthOK := TRUE;
					v_state := 55;
				ELSIF (ProbeDone) THEN
					v_rejectLatched := TRUE;
					v_state := 55;
				ELSIF (v_elapsedMs >= 3000) THEN
					v_error := 154;
					v_state := 999;
				END_IF;
			55:
				IF (ProbeHome AND NOT ProbeDone) THEN
					v_state := 60;
				ELSIF (v_elapsedMs >= 3000) THEN
					v_error := 155;
					v_state := 999;
				END_IF;
		END_CASE;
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
	IF ((v_state = 0) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999)) THEN
		Busy := FALSE;
	ELSE
		Busy := TRUE;
	END_IF;
	IF ((v_state = 90) OR (v_state = 91)) THEN
		CycleDone := TRUE;
	ELSE
		CycleDone := FALSE;
	END_IF;
	IF (v_state = 999) THEN
		Fault := TRUE;
	ELSE
		Fault := FALSE;
	END_IF;
	FaultCode := v_error;
	GoodCount := v_goodCount;
	RejectCount := v_rejectCount;
	IF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 52) OR (v_state = 53) OR (v_state = 54) OR (v_state = 55)) THEN
		ClampCloseCmd := TRUE;
	ELSE
		ClampCloseCmd := FALSE;
	END_IF;
	IF ((v_state = 60) AND RamTop AND ProbeHome) THEN
		ClampOpenCmd := TRUE;
	ELSE
		ClampOpenCmd := FALSE;
	END_IF;
	IF (v_state = 20) THEN
		ApproachCmd := TRUE;
	ELSE
		ApproachCmd := FALSE;
	END_IF;
	IF ((v_state = 30) OR (v_state = 40)) THEN
		ForceModeCmd := TRUE;
	ELSE
		ForceModeCmd := FALSE;
	END_IF;
	IF (v_state = 50) THEN
		RetractCmd := TRUE;
	ELSE
		RetractCmd := FALSE;
	END_IF;
	IF ((v_state = 30) OR (v_state = 40)) THEN
		ForceSetpointN := 900.0;
	ELSE
		ForceSetpointN := 0.0;
	END_IF;
	IF (v_state = 90) THEN
		QualityOK := TRUE;
	ELSE
		QualityOK := FALSE;
	END_IF;
	IF (v_state = 91) THEN
		QualityNOK := TRUE;
	ELSE
		QualityNOK := FALSE;
	END_IF;
	IF ((v_state = 53) AND RamTop AND ClampClosed AND WorkpiecePresent) THEN
		ProbeDownCmd := TRUE;
	ELSE
		ProbeDownCmd := FALSE;
	END_IF;
	IF ((v_state = 54) AND RamTop AND ProbeContact AND ClampClosed) THEN
		MeasureCmd := TRUE;
	ELSE
		MeasureCmd := FALSE;
	END_IF;
	IF ((v_state = 55) AND RamTop) THEN
		ProbeUpCmd := TRUE;
	ELSE
		ProbeUpCmd := FALSE;
	END_IF;
END_FUNCTION_BLOCK