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
		RecipeQualified : BOOL;
		WaterReady : BOOL;
		FilterReady : BOOL;
		PumpReady : BOOL;
		PumpRunning : BOOL;
		PumpAlarm : BOOL;
		UnloaderOpen : BOOL;
		SprayValveOpen : BOOL;
		SprayValveClosed : BOOL;
		HoodClosed : BOOL;
		DrainReady : BOOL;
		RollReady : BOOL;
		RollStopped : BOOL;
		EntryBeam : BOOL;
		ExitBeam : BOOL;
		TailClearVerified : BOOL;
		DownstreamReady : BOOL;
		TransferAck : BOOL;
		RecoveredEmpty : BOOL;
		HeaderBar : REAL;
		WaterLMin : REAL;
		RollSpeedMPS : REAL;
	END_VAR
	VAR_OUTPUT
		StateCode : DINT;
		Busy : BOOL;
		CycleDone : BOOL;
		Fault : BOOL;
		FaultCode : DINT;
		GoodCount : DINT;
		RejectCount : DINT;
		PumpCmd : BOOL;
		UnloadCmd : BOOL;
		SprayCmd : BOOL;
		RollCmd : BOOL;
		DescalingActive : BOOL;
		TransferRequest : BOOL;
		ProcessRecordReady : BOOL;
		Quarantine : BOOL;
		AbortRequest : BOOL;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_pressureSeen : BOOL;
		v_waterSeen : BOOL;
		v_headSeen : BOOL;
		v_exitSeen : BOOL;
		v_tailPassed : BOOL;
		v_cutoffSeen : BOOL;
		v_depressurized : BOOL;
		v_resetGuard : BOOL;
		v_faultCode : DINT;
		v_faultFound : BOOL;
		v_transitioned : BOOL;
		v_newState : DINT;
		v_pPressureSeen : BOOL;
		v_pWaterSeen : BOOL;
		v_pHeadSeen : BOOL;
		v_pExitSeen : BOOL;
		v_pTailPassed : BOOL;
		v_pCutoffSeen : BOOL;
		v_pDepressurized : BOOL;
		v_hasPressureSeen : BOOL;
		v_hasWaterSeen : BOOL;
		v_hasHeadSeen : BOOL;
		v_hasExitSeen : BOOL;
		v_hasTailPassed : BOOL;
		v_hasCutoffSeen : BOOL;
		v_hasDepressurized : BOOL;
		v_hasError : BOOL;
		fb_edge : User_RisingEdge;
	END_VAR

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_faultFound := FALSE;
	v_faultCode := 0;

	IF v_state = 999 THEN
		v_resetGuard := (SafetyOK AND RecoveredEmpty AND NOT WorkpiecePresent AND NOT EntryBeam AND NOT ExitBeam AND TailClearVerified AND SprayValveClosed AND NOT SprayValveOpen AND WaterLMin <= 0.1 AND HeaderBar <= 5.0 AND NOT PumpRunning AND RollStopped) AND (HeaderBar = HeaderBar AND HeaderBar <= 3.4028234663852886e38 AND HeaderBar >= -3.4028234663852886e38) AND (WaterLMin = WaterLMin AND WaterLMin <= 3.4028234663852886e38 AND WaterLMin >= -3.4028234663852886e38) AND (RollSpeedMPS = RollSpeedMPS AND RollSpeedMPS <= 3.4028234663852886e38 AND RollSpeedMPS >= -3.4028234663852886e38);
		IF ResetCmd AND v_resetGuard THEN
			v_state := 0;
			v_error := 0;
			v_pressureSeen := FALSE;
			v_waterSeen := FALSE;
			v_headSeen := FALSE;
			v_exitSeen := FALSE;
			v_tailPassed := FALSE;
			v_cutoffSeen := FALSE;
			v_depressurized := FALSE;
		END_IF;
	ELSE
		IF NOT SafetyOK THEN
			v_faultFound := TRUE;
			v_faultCode := 1;
		ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
			v_faultFound := TRUE;
			v_faultCode := 2;
		ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
			v_faultFound := TRUE;
			v_faultCode := 3;
		ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
			v_faultFound := TRUE;
			v_faultCode := 4;
		ELSIF NOT (HeaderBar = HeaderBar AND HeaderBar <= 3.4028234663852886e38 AND HeaderBar >= -3.4028234663852886e38) THEN
			v_faultFound := TRUE;
			v_faultCode := 900;
		ELSIF NOT (WaterLMin = WaterLMin AND WaterLMin <= 3.4028234663852886e38 AND WaterLMin >= -3.4028234663852886e38) THEN
			v_faultFound := TRUE;
			v_faultCode := 901;
		ELSIF NOT (RollSpeedMPS = RollSpeedMPS AND RollSpeedMPS <= 3.4028234663852886e38 AND RollSpeedMPS >= -3.4028234663852886e38) THEN
			v_faultFound := TRUE;
			v_faultCode := 902;
		ELSIF (HeaderBar < 0.0) OR (HeaderBar > 250.0) THEN
			v_faultFound := TRUE;
			v_faultCode := 5;
		ELSIF (WaterLMin < 0.0) OR (WaterLMin > 1000.0) THEN
			v_faultFound := TRUE;
			v_faultCode := 6;
		ELSIF (RollSpeedMPS < 0.0) OR (RollSpeedMPS > 2.0) THEN
			v_faultFound := TRUE;
			v_faultCode := 7;
		ELSIF SprayValveOpen AND SprayValveClosed THEN
			v_faultFound := TRUE;
			v_faultCode := 8;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT (RecipeQualified AND WaterReady AND FilterReady AND PumpReady AND NOT PumpAlarm AND HoodClosed AND DrainReady AND RollReady) THEN
			v_faultFound := TRUE;
			v_faultCode := 9;
		ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT PumpRunning THEN
			v_faultFound := TRUE;
			v_faultCode := 10;
		ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55)) AND (UnloaderOpen OR NOT (HeaderBar >= 180.0 AND HeaderBar <= 220.0)) THEN
			v_faultFound := TRUE;
			v_faultCode := 11;
		ELSIF ((v_state = 40) OR (v_state = 50) OR (v_state = 55)) AND NOT (WaterLMin >= 150.0 AND WaterLMin <= 250.0 AND SprayValveOpen AND NOT SprayValveClosed) THEN
			v_faultFound := TRUE;
			v_faultCode := 12;
		ELSIF ((v_state = 50) OR (v_state = 55)) AND NOT (RollSpeedMPS >= 0.7 AND RollSpeedMPS <= 1.3 AND NOT RollStopped) THEN
			v_faultFound := TRUE;
			v_faultCode := 13;
		ELSIF ((v_state = 10) OR (v_state = 20)) AND (NOT SprayValveClosed OR SprayValveOpen OR WaterLMin > 0.1) THEN
			v_faultFound := TRUE;
			v_faultCode := 14;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30)) AND (EntryBeam OR ExitBeam) THEN
			v_faultFound := TRUE;
			v_faultCode := 15;
		ELSIF (v_state = 40) AND ExitBeam THEN
			v_faultFound := TRUE;
			v_faultCode := 16;
		ELSIF (v_state = 55) AND EntryBeam THEN
			v_faultFound := TRUE;
			v_faultCode := 17;
		ELSIF ((v_state = 70) OR (v_state = 80) OR (v_state = 90)) AND (NOT SprayValveClosed OR SprayValveOpen OR WaterLMin > 0.1) THEN
			v_faultFound := TRUE;
			v_faultCode := 18;
		ELSIF ((v_state = 80) OR (v_state = 90)) AND NOT (SprayValveClosed AND NOT SprayValveOpen AND WaterLMin <= 0.1 AND HeaderBar <= 5.0 AND NOT PumpRunning AND RollStopped) THEN
			v_faultFound := TRUE;
			v_faultCode := 19;
		END_IF;

		IF v_faultFound THEN
			v_state := 999;
			v_error := v_faultCode;
		ELSE
			v_transitioned := FALSE;
			v_newState := v_state;
			v_hasPressureSeen := FALSE;
			v_hasWaterSeen := FALSE;
			v_hasHeadSeen := FALSE;
			v_hasExitSeen := FALSE;
			v_hasTailPassed := FALSE;
			v_hasCutoffSeen := FALSE;
			v_hasDepressurized := FALSE;
			v_hasError := FALSE;

			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND RecipeQualified AND WaterReady AND FilterReady AND PumpReady AND NOT PumpAlarm AND HoodClosed AND DrainReady AND RollReady AND SprayValveClosed AND NOT SprayValveOpen AND WaterLMin <= 0.1 AND HeaderBar <= 5.0 AND NOT PumpRunning AND RollStopped AND UnloaderOpen AND NOT EntryBeam AND NOT ExitBeam AND TailClearVerified AND NOT TransferAck THEN
						v_newState := 10;
						v_transitioned := TRUE;
						v_hasPressureSeen := TRUE; v_pPressureSeen := FALSE;
						v_hasWaterSeen := TRUE; v_pWaterSeen := FALSE;
						v_hasHeadSeen := TRUE; v_pHeadSeen := FALSE;
						v_hasExitSeen := TRUE; v_pExitSeen := FALSE;
						v_hasTailPassed := TRUE; v_pTailPassed := FALSE;
						v_hasCutoffSeen := TRUE; v_pCutoffSeen := FALSE;
						v_hasDepressurized := TRUE; v_pDepressurized := FALSE;
					END_IF;
				10:
					IF PumpRunning AND UnloaderOpen THEN
						v_newState := 20;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_hasError := TRUE; v_error := 110;
					END_IF;
				20:
					IF NOT UnloaderOpen AND HeaderBar >= 180.0 AND HeaderBar <= 220.0 THEN
						v_newState := 30;
						v_transitioned := TRUE;
						v_hasPressureSeen := TRUE; v_pPressureSeen := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_hasError := TRUE; v_error := 120;
					END_IF;
				30:
					IF WaterLMin >= 150.0 AND WaterLMin <= 250.0 AND SprayValveOpen AND NOT SprayValveClosed THEN
						v_newState := 40;
						v_transitioned := TRUE;
						v_hasWaterSeen := TRUE; v_pWaterSeen := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_hasError := TRUE; v_error := 130;
					END_IF;
				40:
					IF EntryBeam AND RollSpeedMPS >= 0.7 AND RollSpeedMPS <= 1.3 AND NOT RollStopped THEN
						v_newState := 50;
						v_transitioned := TRUE;
						v_hasHeadSeen := TRUE; v_pHeadSeen := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_hasError := TRUE; v_error := 140;
					END_IF;
				50:
					IF ExitBeam AND NOT EntryBeam THEN
						v_newState := 55;
						v_transitioned := TRUE;
						v_hasExitSeen := TRUE; v_pExitSeen := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_hasError := TRUE; v_error := 150;
					END_IF;
				55:
					IF NOT EntryBeam AND NOT ExitBeam AND TailClearVerified THEN
						v_newState := 60;
						v_transitioned := TRUE;
						v_hasTailPassed := TRUE; v_pTailPassed := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_hasError := TRUE; v_error := 155;
					END_IF;
				60:
					IF SprayValveClosed AND NOT SprayValveOpen AND WaterLMin <= 0.1 THEN
						v_newState := 70;
						v_transitioned := TRUE;
						v_hasCutoffSeen := TRUE; v_pCutoffSeen := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_hasError := TRUE; v_error := 160;
					END_IF;
				70:
					IF SprayValveClosed AND NOT SprayValveOpen AND WaterLMin <= 0.1 AND HeaderBar <= 5.0 AND NOT PumpRunning AND RollStopped AND UnloaderOpen THEN
						v_newState := 80;
						v_transitioned := TRUE;
						v_hasDepressurized := TRUE; v_pDepressurized := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_hasError := TRUE; v_error := 170;
					END_IF;
				80:
					IF DownstreamReady AND TransferAck AND NOT WorkpiecePresent THEN
						v_newState := 90;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_transitioned := TRUE;
						v_hasError := TRUE; v_error := 180;
					END_IF;
				90:
					IF CycleAck AND NOT WorkpiecePresent THEN
						v_newState := 0;
						v_transitioned := TRUE;
					END_IF;
			END_CASE;

			IF v_transitioned THEN
				v_state := v_newState;
				IF v_hasPressureSeen THEN v_pressureSeen := v_pPressureSeen; END_IF;
				IF v_hasWaterSeen THEN v_waterSeen := v_pWaterSeen; END_IF;
				IF v_hasHeadSeen THEN v_headSeen := v_pHeadSeen; END_IF;
				IF v_hasExitSeen THEN v_exitSeen := v_pExitSeen; END_IF;
				IF v_hasTailPassed THEN v_tailPassed := v_pTailPassed; END_IF;
				IF v_hasCutoffSeen THEN v_cutoffSeen := v_pCutoffSeen; END_IF;
				IF v_hasDepressurized THEN v_depressurized := v_pDepressurized; END_IF;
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
	PumpCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60));
	UnloadCmd := ((v_state = 0) OR (v_state = 10) OR (v_state = 70) OR (v_state = 80) OR (v_state = 90) OR (v_state = 999));
	SprayCmd := ((v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55)) AND v_pressureSeen AND RecipeQualified AND WaterReady AND FilterReady AND PumpReady AND NOT PumpAlarm AND HoodClosed AND DrainReady AND RollReady AND HeaderBar >= 180.0 AND HeaderBar <= 220.0;
	RollCmd := ((v_state = 40) OR (v_state = 50) OR (v_state = 55)) AND v_waterSeen AND RecipeQualified AND WaterReady AND FilterReady AND PumpReady AND NOT PumpAlarm AND HoodClosed AND DrainReady AND RollReady AND HeaderBar >= 180.0 AND HeaderBar <= 220.0 AND WaterLMin >= 150.0 AND WaterLMin <= 250.0 AND SprayValveOpen AND NOT SprayValveClosed;
	DescalingActive := ((v_state = 50) OR (v_state = 55)) AND v_headSeen AND RecipeQualified AND WaterReady AND FilterReady AND PumpReady AND NOT PumpAlarm AND HoodClosed AND DrainReady AND RollReady AND HeaderBar >= 180.0 AND HeaderBar <= 220.0 AND WaterLMin >= 150.0 AND WaterLMin <= 250.0 AND SprayValveOpen AND NOT SprayValveClosed AND RollSpeedMPS >= 0.7 AND RollSpeedMPS <= 1.3 AND NOT RollStopped;
	TransferRequest := (v_state = 80) AND v_tailPassed AND v_cutoffSeen AND v_depressurized AND DownstreamReady AND SprayValveClosed AND NOT SprayValveOpen AND WaterLMin <= 0.1 AND HeaderBar <= 5.0 AND NOT PumpRunning AND RollStopped;
	ProcessRecordReady := (v_state = 90);
	Quarantine := (v_state = 999) AND v_headSeen;
	AbortRequest := (v_state = 999);

END_FUNCTION_BLOCK