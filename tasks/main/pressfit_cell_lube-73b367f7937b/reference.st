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
		v_loaded : BOOL;
		v_lubed : BOOL;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_posValid : BOOL;
		v_forceValid : BOOL;
		v_deliveredValid : BOOL;
		v_faultTriggered : BOOL;
		v_faultCode : DINT;
		v_transitionTarget : DINT;
		v_transitionFound : BOOL;
		v_setRejectLatched : BOOL;
		v_setLoaded : BOOL;
		v_setLubed : BOOL;
		v_setError : DINT;
		v_setErrorValid : BOOL;
		v_hasSetRejectLatched : BOOL;
		v_hasSetLoaded : BOOL;
		v_hasSetLubed : BOOL;
		v_hasSetError : BOOL;
	END_VAR
	VAR
		fb_edge : User_RiseEdge;
	END_VAR

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	v_faultTriggered := FALSE;
	v_faultCode := 0;

	IF NOT SafetyOK THEN
		v_faultTriggered := TRUE;
		v_faultCode := 1;
	ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 2;
	ELSIF (NOT AutoMode) AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 3;
	ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 4;
	ELSIF NOT (PositionMm = PositionMm AND PositionMm <= 3.4028234663852886e38 AND PositionMm >= -3.4028234663852886e38) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 900;
	ELSIF NOT (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 901;
	ELSIF NOT (DeliveredMl = DeliveredMl AND DeliveredMl <= 3.4028234663852886e38 AND DeliveredMl >= -3.4028234663852886e38) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 902;
	ELSIF NOT AirOK THEN
		v_faultTriggered := TRUE;
		v_faultCode := 5;
	ELSIF ClampClosed AND ClampOpen THEN
		v_faultTriggered := TRUE;
		v_faultCode := 6;
	ELSIF DriveAlarm THEN
		v_faultTriggered := TRUE;
		v_faultCode := 30;
	ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND (NOT ClampClosed) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 31;
	ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND (NOT WorkpiecePresent) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 32;
	ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND (ForceN > 1000.0) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 33;
	ELSIF (NOT LoaderReady) OR LoaderAlarm THEN
		v_faultTriggered := TRUE;
		v_faultCode := 70;
	ELSIF LoaderBusy AND LoaderDone THEN
		v_faultTriggered := TRUE;
		v_faultCode := 71;
	ELSIF (v_state = 17) AND (NOT LoaderBusy) AND (NOT LoaderDone) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 72;
	ELSIF (NOT TankOK) OR (NOT DoseReady) OR DoseAlarm THEN
		v_faultTriggered := TRUE;
		v_faultCode := 76;
	ELSIF (OilNozzleHome AND OilNozzleAtPart) OR (DoseBusy AND DoseDone) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 77;
	ELSIF ((v_state = 102) OR (v_state = 103) OR (v_state = 104)) AND (NOT OilNozzleAtPart) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 78;
	ELSIF ((v_state = 10) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 101) OR (v_state = 102)) AND DoseDone THEN
		v_faultTriggered := TRUE;
		v_faultCode := 79;
	ELSIF (v_state = 103) AND (NOT DoseBusy) AND (NOT DoseDone) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 80;
	ELSIF DoseBusy AND ((v_state <> 102) AND (v_state <> 103) AND (v_state <> 104)) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 94;
	ELSIF DeliveredMl < 0.0 THEN
		v_faultTriggered := TRUE;
		v_faultCode := 81;
	ELSIF ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105)) AND (NOT WorkpiecePresent) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 82;
	ELSIF ((v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105)) AND (NOT ClampClosed) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 83;
	ELSIF ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105)) AND (NOT RamTop) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 84;
	ELSIF ((v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105) OR (v_state = 10) OR (v_state = 16)) AND (NOT InsertStaged) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 85;
	ELSIF ((v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105) OR (v_state = 10) OR (v_state = 16)) AND LoaderDone THEN
		v_faultTriggered := TRUE;
		v_faultCode := 86;
	ELSIF ((v_state = 18) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND (NOT InsertAtPress) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 87;
	ELSIF ((v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105) OR (v_state = 10) OR (v_state = 18) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND ((NOT LoaderHome) OR LoaderBusy) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 88;
	ELSIF ((v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND (NOT OilNozzleHome) THEN
		v_faultTriggered := TRUE;
		v_faultCode := 92;
	END_IF;

	v_hasSetRejectLatched := FALSE;
	v_hasSetLoaded := FALSE;
	v_hasSetLubed := FALSE;
	v_hasSetError := FALSE;
	v_transitionFound := FALSE;
	v_transitionTarget := 0;

	IF v_state = 999 THEN
		v_resetGuard := (SafetyOK AND AirOK AND RamTop AND DriveReady AND (NOT DriveAlarm) AND ClampOpen AND (NOT ClampClosed) AND LoaderHome AND (NOT LoaderBusy) AND (NOT LoaderDone) AND (NOT LoaderAlarm) AND OilNozzleHome AND (NOT OilNozzleAtPart) AND DoseReady AND (NOT DoseBusy) AND (NOT DoseDone) AND (NOT DoseAlarm) AND TankOK) AND (PositionMm = PositionMm AND PositionMm <= 3.4028234663852886e38 AND PositionMm >= -3.4028234663852886e38) AND (ForceN = ForceN AND ForceN <= 3.4028234663852886e38 AND ForceN >= -3.4028234663852886e38) AND (DeliveredMl = DeliveredMl AND DeliveredMl <= 3.4028234663852886e38 AND DeliveredMl >= -3.4028234663852886e38);
		IF ResetCmd AND v_resetGuard THEN
			v_rejectLatched := FALSE;
			v_loaded := FALSE;
			v_lubed := FALSE;
			v_error := 0;
			v_state := 0;
		END_IF;
	ELSIF v_faultTriggered THEN
		v_state := 999;
		v_error := v_faultCode;
	ELSE
		CASE v_state OF
			0:
				IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND RamTop AND DriveReady AND (NOT DriveAlarm) AND InsertStaged AND (NOT InsertAtPress) AND LoaderReady AND LoaderHome AND (NOT LoaderBusy) AND (NOT LoaderDone) AND (NOT LoaderAlarm) AND OilNozzleHome AND (NOT OilNozzleAtPart) AND DoseReady AND (NOT DoseBusy) AND (NOT DoseDone) AND (NOT DoseAlarm) AND TankOK THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 10;
					v_hasSetRejectLatched := TRUE;
					v_setRejectLatched := FALSE;
					v_hasSetLoaded := TRUE;
					v_setLoaded := FALSE;
					v_hasSetLubed := TRUE;
					v_setLubed := FALSE;
				END_IF;
			10:
				IF ClampClosed THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 101;
				ELSIF v_elapsedMs >= 3000 THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 999;
					v_hasSetError := TRUE;
					v_setError := 110;
				END_IF;
			20:
				IF PositionMm >= 2.0 THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 30;
				ELSIF v_elapsedMs >= 3000 THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 999;
					v_hasSetError := TRUE;
					v_setError := 120;
				END_IF;
			30:
				IF PositionMm > 5.2 THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 50;
					v_hasSetRejectLatched := TRUE;
					v_setRejectLatched := TRUE;
				ELSIF (PositionMm >= 4.8) AND (ForceN >= 800.0) THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 40;
				ELSIF v_elapsedMs >= 3000 THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 999;
					v_hasSetError := TRUE;
					v_setError := 130;
				END_IF;
			40:
				IF (ForceN < 800.0) OR (PositionMm < 4.8) OR (PositionMm > 5.2) THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 50;
					v_hasSetRejectLatched := TRUE;
					v_setRejectLatched := TRUE;
				ELSIF v_elapsedMs >= 300 THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 50;
				ELSIF v_elapsedMs >= 3000 THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 999;
					v_hasSetError := TRUE;
					v_setError := 140;
				END_IF;
			50:
				IF RamTop THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 60;
				ELSIF v_elapsedMs >= 3000 THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 999;
					v_hasSetError := TRUE;
					v_setError := 150;
				END_IF;
			60:
				IF ClampOpen AND (NOT v_rejectLatched) THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 90;
				ELSIF ClampOpen AND v_rejectLatched THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 91;
				ELSIF v_elapsedMs >= 3000 THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 999;
					v_hasSetError := TRUE;
					v_setError := 160;
				END_IF;
			90:
				IF CycleAck AND (NOT WorkpiecePresent) THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 0;
				END_IF;
			91:
				IF CycleAck AND (NOT WorkpiecePresent) THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 0;
				END_IF;
			16:
				IF LoaderBusy THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 17;
				ELSIF v_elapsedMs >= 3000 THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 999;
					v_hasSetError := TRUE;
					v_setError := 116;
				END_IF;
			17:
				IF LoaderDone AND (NOT LoaderBusy) AND LoaderHome AND InsertAtPress THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 18;
					v_hasSetLoaded := TRUE;
					v_setLoaded := TRUE;
				ELSIF v_elapsedMs >= 3000 THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 999;
					v_hasSetError := TRUE;
					v_setError := 117;
				END_IF;
			18:
				IF (NOT LoaderDone) AND LoaderHome AND InsertAtPress THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 20;
				ELSIF v_elapsedMs >= 3000 THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 999;
					v_hasSetError := TRUE;
					v_setError := 118;
				END_IF;
			101:
				IF OilNozzleAtPart THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 102;
				ELSIF v_elapsedMs >= 3000 THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 999;
					v_hasSetError := TRUE;
					v_setError := 201;
				END_IF;
			102:
				IF DoseBusy THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 103;
				ELSIF v_elapsedMs >= 3000 THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 999;
					v_hasSetError := TRUE;
					v_setError := 202;
				END_IF;
			103:
				IF DoseDone AND (NOT DoseBusy) AND (DeliveredMl >= 0.08) AND (DeliveredMl <= 0.12) THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 104;
					v_hasSetLubed := TRUE;
					v_setLubed := TRUE;
				ELSIF DoseDone AND (NOT DoseBusy) THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 104;
					v_hasSetRejectLatched := TRUE;
					v_setRejectLatched := TRUE;
				ELSIF v_elapsedMs >= 3000 THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 999;
					v_hasSetError := TRUE;
					v_setError := 203;
				END_IF;
			104:
				IF (NOT DoseDone) AND (NOT DoseBusy) THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 105;
				ELSIF v_elapsedMs >= 3000 THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 999;
					v_hasSetError := TRUE;
					v_setError := 204;
				END_IF;
			105:
				IF OilNozzleHome AND v_rejectLatched THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 60;
				ELSIF OilNozzleHome AND v_lubed THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 16;
				ELSIF v_elapsedMs >= 3000 THEN
					v_transitionFound := TRUE;
					v_transitionTarget := 999;
					v_hasSetError := TRUE;
					v_setError := 205;
				END_IF;
		END_CASE;

		IF v_transitionFound THEN
			v_state := v_transitionTarget;
			IF v_hasSetRejectLatched THEN
				v_rejectLatched := v_setRejectLatched;
			END_IF;
			IF v_hasSetLoaded THEN
				v_loaded := v_setLoaded;
			END_IF;
			IF v_hasSetLubed THEN
				v_lubed := v_setLubed;
			END_IF;
			IF v_hasSetError THEN
				v_error := v_setError;
			END_IF;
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
	IF (v_state = 10) OR (v_state = 16) OR (v_state = 17) OR (v_state = 18) OR (v_state = 101) OR (v_state = 102) OR (v_state = 103) OR (v_state = 104) OR (v_state = 105) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) THEN
		ClampCloseCmd := TRUE;
	ELSE
		ClampCloseCmd := FALSE;
	END_IF;
	IF (v_state = 60) AND RamTop AND LoaderHome AND (NOT LoaderBusy) AND OilNozzleHome THEN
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
	IF (v_state = 105) AND (NOT DoseBusy) AND RamTop AND LoaderHome THEN
		OilNozzleRetractCmd := TRUE;
	ELSE
		OilNozzleRetractCmd := FALSE;
	END_IF;

END_FUNCTION_BLOCK