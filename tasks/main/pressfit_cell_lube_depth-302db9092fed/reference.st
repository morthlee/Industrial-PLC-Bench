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
		ProbeHome : BOOL;
		ProbeContact : BOOL;
		ProbeDone : BOOL;
		FinalDepthMm : REAL;
		InsertStaged : BOOL;
		InsertAtPress : BOOL;
		LoaderHome : BOOL;
		LoaderReady : BOOL;
		LoaderBusy : BOOL;
		LoaderDone : BOOL;
		LoaderAlarm : BOOL;
		OilNozzleHome : BOOL;
		OilNozzleAtPart : BOOL;
		DoseReady : BOOL;
		DoseBusy : BOOL;
		DoseDone : BOOL;
		DoseAlarm : BOOL;
		TankOK : BOOL;
		DeliveredMl : REAL;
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
		LoadExecute : BOOL;
		LoadAck : BOOL;
		LoadAbort : BOOL;
		OilNozzleExtendCmd : BOOL;
		DoseExecute : BOOL;
		DoseAck : BOOL;
		OilNozzleRetractCmd : BOOL;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_rejectLatched : BOOL;
		v_postDepthOK : BOOL;
		v_loaded : BOOL;
		v_lubed : BOOL;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_posValid : BOOL;
		v_forceValid : BOOL;
		v_depthValid : BOOL;
		v_mlValid : BOOL;
	END_VAR
	VAR
		fb_edge : User_RiseEdge;
	END_VAR

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	v_posValid := (PositionMm = PositionMm) AND (PositionMm <= 3.4028234663852886e38) AND (PositionMm >= -3.4028234663852886e38);
	v_forceValid := (ForceN = ForceN) AND (ForceN <= 3.4028234663852886e38) AND (ForceN >= -3.4028234663852886e38);
	v_depthValid := (FinalDepthMm = FinalDepthMm) AND (FinalDepthMm <= 3.4028234663852886e38) AND (FinalDepthMm >= -3.4028234663852886e38);
	v_mlValid := (DeliveredMl = DeliveredMl) AND (DeliveredMl <= 3.4028234663852886e38) AND (DeliveredMl >= -3.4028234663852886e38);

	v_resetGuard := (SafetyOK AND AirOK AND RamTop AND DriveReady AND NOT DriveAlarm AND ClampOpen AND NOT ClampClosed AND ProbeHome AND NOT ProbeContact AND NOT ProbeDone AND LoaderHome AND NOT LoaderBusy AND NOT LoaderDone AND NOT LoaderAlarm AND OilNozzleHome AND NOT OilNozzleAtPart AND DoseReady AND NOT DoseBusy AND NOT DoseDone AND NOT DoseAlarm AND TankOK) AND v_posValid AND v_forceValid AND v_depthValid AND v_mlValid;

	IF v_state = 999 THEN
		IF ResetCmd AND v_resetGuard THEN
			v_rejectLatched := FALSE;
			v_postDepthOK := FALSE;
			v_loaded := FALSE;
			v_lubed := FALSE;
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
		ELSIF (NOT AutoMode) AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
			v_state := 999;
			v_error := 3;
		ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
			v_state := 999;
			v_error := 4;
		ELSIF NOT v_posValid THEN
			v_state := 999;
			v_error := 900;
		ELSIF NOT v_forceValid THEN
			v_state := 999;
			v_error := 901;
		ELSIF NOT v_depthValid THEN
			v_state := 999;
			v_error := 902;
		ELSIF NOT v_mlValid THEN
			v_state := 999;
			v_error := 903;
		ELSIF NOT AirOK THEN
			v_state := 999;
			v_error := 5;
		ELSIF ClampClosed AND ClampOpen THEN
			v_state := 999;
			v_error := 6;
		ELSIF DriveAlarm THEN
			v_state := 999;
			v_error := 30;
		ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND (NOT ClampClosed) THEN
			v_state := 999;
			v_error := 31;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND (NOT WorkpiecePresent) THEN
			v_state := 999;
			v_error := 32;
		ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND (ForceN > 1000.0) THEN
			v_state := 999;
			v_error := 33;
		ELSIF ProbeHome AND ProbeContact THEN
			v_state := 999;
			v_error := 60;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 52) OR (v_state = 60)) AND (NOT ProbeHome) THEN
			v_state := 999;
			v_error := 61;
		ELSIF ((v_state = 52) OR (v_state = 53) OR (v_state = 54) OR (v_state = 55) OR (v_state = 60)) AND (NOT RamTop) THEN
			v_state := 999;
			v_error := 62;
		ELSIF ((v_state = 52) OR (v_state = 53) OR (v_state = 54) OR (v_state = 55)) AND ((NOT ClampClosed) OR (NOT WorkpiecePresent)) THEN
			v_state := 999;
			v_error := 63;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 52) OR (v_state = 53)) AND ProbeDone THEN
			v_state := 999;
			v_error := 64;
		ELSIF (v_state = 54) AND (NOT ProbeContact) THEN
			v_state := 999;
			v_error := 65;
		ELSIF FinalDepthMm < 0.0 THEN
			v_state := 999;
			v_error := 66;
		ELSIF (NOT LoaderReady) OR LoaderAlarm THEN
			v_state := 999;
			v_error := 70;
		ELSIF LoaderBusy AND LoaderDone THEN
			v_state := 999;
			v_error := 71;
		ELSIF (v_state = 17) AND (NOT LoaderBusy) AND (NOT LoaderDone) THEN
			v_state := 999;
			v_error := 72;
		ELSIF (NOT TankOK) OR (NOT DoseReady) OR DoseAlarm THEN
			v_state := 999;
			v_error := 76;
		ELSIF (OilNozzleHome AND OilNozzleAtPart) OR (DoseBusy AND DoseDone) THEN
			v_state := 999;
			v_error := 77;
		ELSIF ((v_state = 102) OR (v_state = 103) OR (v_state = 104)) AND (NOT OilNozzleAtPart) THEN
			v_state := 999;
			v_error := 78;
		ELSIF ((v_state = 10) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 101) OR (v_state = 102)) AND DoseDone THEN
			v_state := 999;
			v_error := 79;
		ELSIF (v_state = 103) AND (NOT DoseBusy) AND (NOT DoseDone) THEN
			v_state := 999;
			v_error := 80;
		ELSIF DoseBusy AND ((v_state <> 102) AND (v_state <> 103) AND (v_state <> 104)) THEN
			v_state := 999;
			v_error := 94;
		ELSIF DeliveredMl < 0.0 THEN
			v_state := 999;
			v_error := 81;
		ELSIF ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105)) AND (NOT WorkpiecePresent) THEN
			v_state := 999;
			v_error := 82;
		ELSIF ((v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105)) AND (NOT ClampClosed) THEN
			v_state := 999;
			v_error := 83;
		ELSIF ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105)) AND (NOT RamTop) THEN
			v_state := 999;
			v_error := 84;
		ELSIF ((v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105) OR (v_state = 10) OR (v_state = 16)) AND (NOT InsertStaged) THEN
			v_state := 999;
			v_error := 85;
		ELSIF ((v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105) OR (v_state = 10) OR (v_state = 16)) AND LoaderDone THEN
			v_state := 999;
			v_error := 86;
		ELSIF ((v_state = 18) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 52) OR (v_state = 53) OR (v_state = 54) OR (v_state = 55)) AND (NOT InsertAtPress) THEN
			v_state := 999;
			v_error := 87;
		ELSIF ((v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105) OR (v_state = 10) OR (v_state = 18) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 52) OR (v_state = 53) OR (v_state = 54) OR (v_state = 55) OR (v_state = 60)) AND ((NOT LoaderHome) OR LoaderBusy) THEN
			v_state := 999;
			v_error := 88;
		ELSIF ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 52) OR (v_state = 53) OR (v_state = 54) OR (v_state = 55) OR (v_state = 60)) AND (NOT OilNozzleHome) THEN
			v_state := 999;
			v_error := 92;
		ELSIF ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105)) AND ((NOT ProbeHome) OR ProbeDone) THEN
			v_state := 999;
			v_error := 93;
		ELSE
			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND RamTop AND DriveReady AND NOT DriveAlarm AND ProbeHome AND NOT ProbeContact AND NOT ProbeDone AND InsertStaged AND NOT InsertAtPress AND LoaderReady AND LoaderHome AND NOT LoaderBusy AND NOT LoaderDone AND NOT LoaderAlarm AND OilNozzleHome AND NOT OilNozzleAtPart AND DoseReady AND NOT DoseBusy AND NOT DoseDone AND NOT DoseAlarm AND TankOK THEN
						v_state := 10;
						v_rejectLatched := FALSE;
						v_postDepthOK := FALSE;
						v_loaded := FALSE;
						v_lubed := FALSE;
					END_IF;
				10:
					IF ClampClosed THEN
						v_state := 101;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 110;
					END_IF;
				20:
					IF PositionMm >= 2.0 THEN
						v_state := 30;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 120;
					END_IF;
				30:
					IF PositionMm > 5.2 THEN
						v_state := 50;
						v_rejectLatched := TRUE;
					ELSIF (PositionMm >= 4.8) AND (ForceN >= 800.0) THEN
						v_state := 40;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 130;
					END_IF;
				40:
					IF (ForceN < 800.0) OR (PositionMm < 4.8) OR (PositionMm > 5.2) THEN
						v_state := 50;
						v_rejectLatched := TRUE;
					ELSIF v_elapsedMs >= 300 THEN
						v_state := 50;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 140;
					END_IF;
				50:
					IF RamTop AND v_rejectLatched THEN
						v_state := 60;
					ELSIF RamTop THEN
						v_state := 52;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 150;
					END_IF;
				60:
					IF ClampOpen AND v_postDepthOK AND NOT v_rejectLatched THEN
						v_state := 90;
					ELSIF ClampOpen AND v_rejectLatched THEN
						v_state := 91;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 160;
					END_IF;
				90:
					IF CycleAck AND NOT WorkpiecePresent THEN
						v_state := 0;
					END_IF;
				91:
					IF CycleAck AND NOT WorkpiecePresent THEN
						v_state := 0;
					END_IF;
				52:
					IF v_elapsedMs >= 200 THEN
						v_state := 53;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 152;
					END_IF;
				53:
					IF ProbeContact AND NOT ProbeDone THEN
						v_state := 54;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 153;
					END_IF;
				54:
					IF ProbeDone AND (FinalDepthMm >= 4.8) AND (FinalDepthMm <= 5.2) THEN
						v_state := 55;
						v_postDepthOK := TRUE;
					ELSIF ProbeDone THEN
						v_state := 55;
						v_rejectLatched := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 154;
					END_IF;
				55:
					IF ProbeHome AND NOT ProbeDone THEN
						v_state := 60;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 155;
					END_IF;
				16:
					IF LoaderBusy THEN
						v_state := 17;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 116;
					END_IF;
				17:
					IF LoaderDone AND NOT LoaderBusy AND LoaderHome AND InsertAtPress THEN
						v_state := 18;
						v_loaded := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 117;
					END_IF;
				18:
					IF NOT LoaderDone AND LoaderHome AND InsertAtPress THEN
						v_state := 20;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 118;
					END_IF;
				101:
					IF OilNozzleAtPart THEN
						v_state := 102;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 201;
					END_IF;
				102:
					IF DoseBusy THEN
						v_state := 103;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 202;
					END_IF;
				103:
					IF DoseDone AND NOT DoseBusy AND (DeliveredMl >= 0.08) AND (DeliveredMl <= 0.12) THEN
						v_state := 104;
						v_lubed := TRUE;
					ELSIF DoseDone AND NOT DoseBusy THEN
						v_state := 104;
						v_rejectLatched := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 203;
					END_IF;
				104:
					IF NOT DoseDone AND NOT DoseBusy THEN
						v_state := 105;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 204;
					END_IF;
				105:
					IF OilNozzleHome AND v_rejectLatched THEN
						v_state := 60;
					ELSIF OilNozzleHome AND v_lubed THEN
						v_state := 16;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 205;
					END_IF;
			END_CASE;
		END_IF;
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

	IF (v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 52) OR (v_state = 53) OR (v_state = 54) OR (v_state = 55) THEN
		ClampCloseCmd := TRUE;
	ELSE
		ClampCloseCmd := FALSE;
	END_IF;

	IF (v_state = 60) AND RamTop AND ProbeHome AND LoaderHome AND NOT LoaderBusy AND OilNozzleHome THEN
		ClampOpenCmd := TRUE;
	ELSE
		ClampOpenCmd := FALSE;
	END_IF;

	IF v_state = 20 THEN
		ApproachCmd := TRUE;
	ELSE
		ApproachCmd := FALSE;
	END_IF;

	IF (v_state = 30) OR (v_state = 40) THEN
		ForceModeCmd := TRUE;
	ELSE
		ForceModeCmd := FALSE;
	END_IF;

	IF v_state = 50 THEN
		RetractCmd := TRUE;
	ELSE
		RetractCmd := FALSE;
	END_IF;

	IF (v_state = 30) OR (v_state = 40) THEN
		ForceSetpointN := 900.0;
	ELSE
		ForceSetpointN := 0.0;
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

	IF (v_state = 53) AND RamTop AND ClampClosed AND WorkpiecePresent THEN
		ProbeDownCmd := TRUE;
	ELSE
		ProbeDownCmd := FALSE;
	END_IF;

	IF (v_state = 54) AND RamTop AND ProbeContact AND ClampClosed THEN
		MeasureCmd := TRUE;
	ELSE
		MeasureCmd := FALSE;
	END_IF;

	IF (v_state = 55) AND RamTop THEN
		ProbeUpCmd := TRUE;
	ELSE
		ProbeUpCmd := FALSE;
	END_IF;

	IF (v_state = 16) AND OilNozzleHome AND RamTop AND ClampClosed AND InsertStaged THEN
		LoadExecute := TRUE;
	ELSE
		LoadExecute := FALSE;
	END_IF;

	IF v_state = 18 THEN
		LoadAck := TRUE;
	ELSE
		LoadAck := FALSE;
	END_IF;

	IF v_state = 999 THEN
		LoadAbort := TRUE;
	ELSE
		LoadAbort := FALSE;
	END_IF;

	IF (v_state = 101) AND RamTop AND ClampClosed AND InsertStaged AND LoaderHome THEN
		OilNozzleExtendCmd := TRUE;
	ELSE
		OilNozzleExtendCmd := FALSE;
	END_IF;

	IF (v_state = 102) AND OilNozzleAtPart AND InsertStaged THEN
		DoseExecute := TRUE;
	ELSE
		DoseExecute := FALSE;
	END_IF;

	IF v_state = 104 THEN
		DoseAck := TRUE;
	ELSE
		DoseAck := FALSE;
	END_IF;

	IF (v_state = 105) AND NOT DoseBusy AND RamTop AND LoaderHome THEN
		OilNozzleRetractCmd := TRUE;
	ELSE
		OilNozzleRetractCmd := FALSE;
	END_IF;

END_FUNCTION_BLOCK