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
		HeadTop : BOOL;
		HeadBottom : BOOL;
		SpindleAtSpeed : BOOL;
		SpindleStopped : BOOL;
		CoolantFlowOK : BOOL;
		CoolantSelected : BOOL;
		CheckEnabled : BOOL;
		CheckBusy : BOOL;
		CheckDone : BOOL;
		CheckClear : BOOL;
		CheckAlarm : BOOL;
		ToolLengthMm : REAL;
		TscEnabled : BOOL;
		ThroughHoleTool : BOOL;
		TscPumpStopped : BOOL;
		PurgeStopped : BOOL;
		PurgeAirOK : BOOL;
		TscPressureBar : REAL;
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
		SpindleRun : BOOL;
		FeedDown : BOOL;
		FeedUp : BOOL;
		CoolantRun : BOOL;
		CheckExecute : BOOL;
		CheckAck : BOOL;
		CheckAbort : BOOL;
		QualityOK : BOOL;
		QualityNOK : BOOL;
		TscPurgeCmd : BOOL;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_startEdge : BOOL;
		v_useCoolant : BOOL;
		v_machined : BOOL;
		v_rejectLatched : BOOL;
		v_preChecked : BOOL;
		v_postChecked : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_faultTriggered : BOOL;
		v_faultCode : DINT;
		v_transitionTarget : DINT;
		v_transitionSet : BOOL;
		v_setUseCoolant : BOOL;
		v_setMachined : BOOL;
		v_setRejectLatched : BOOL;
		v_setPreChecked : BOOL;
		v_setPostChecked : BOOL;
		v_setError : BOOL;
		v_errorValue : DINT;
		fb_edge : User_RisingEdge;
	END_VAR

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_resetGuard := (SafetyOK AND AirOK AND HeadTop AND NOT HeadBottom AND SpindleStopped AND NOT SpindleAtSpeed AND NOT (ClampClosed AND ClampOpen) AND CheckEnabled AND NOT CheckAlarm AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND TscEnabled AND ThroughHoleTool AND PurgeAirOK AND (TscPressureBar >= 0.0) AND TscPumpStopped AND PurgeStopped AND (TscPressureBar <= 0.2)) AND (ToolLengthMm = ToolLengthMm AND ToolLengthMm <= 3.4028234663852886e38 AND ToolLengthMm >= -3.4028234663852886e38) AND (TscPressureBar = TscPressureBar AND TscPressureBar <= 3.4028234663852886e38 AND TscPressureBar >= -3.4028234663852886e38);

	v_faultTriggered := FALSE;
	v_faultCode := 0;
	v_transitionTarget := v_state;
	v_transitionSet := FALSE;
	v_setUseCoolant := v_useCoolant;
	v_setMachined := v_machined;
	v_setRejectLatched := v_rejectLatched;
	v_setPreChecked := v_preChecked;
	v_setPostChecked := v_postChecked;
	v_setError := FALSE;
	v_errorValue := 0;

	IF v_state = 999 THEN
		IF ResetCmd AND v_resetGuard THEN
			v_useCoolant := FALSE;
			v_machined := FALSE;
			v_rejectLatched := FALSE;
			v_preChecked := FALSE;
			v_postChecked := FALSE;
			v_error := 0;
			v_state := 80;
			v_elapsedMs := 0;
		END_IF;
	ELSE
		IF NOT SafetyOK THEN
			v_faultTriggered := TRUE;
			v_faultCode := 1;
		ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 2;
		ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 3;
		ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 4;
		ELSIF NOT (ToolLengthMm = ToolLengthMm AND ToolLengthMm <= 3.4028234663852886e38 AND ToolLengthMm >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 900;
		ELSIF NOT (TscPressureBar = TscPressureBar AND TscPressureBar <= 3.4028234663852886e38 AND TscPressureBar >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 901;
		ELSIF NOT AirOK THEN
			v_faultTriggered := TRUE;
			v_faultCode := 5;
		ELSIF ClampClosed AND ClampOpen THEN
			v_faultTriggered := TRUE;
			v_faultCode := 6;
		ELSIF HeadTop AND HeadBottom THEN
			v_faultTriggered := TRUE;
			v_faultCode := 10;
		ELSIF SpindleAtSpeed AND SpindleStopped THEN
			v_faultTriggered := TRUE;
			v_faultCode := 11;
		ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND NOT ClampClosed THEN
			v_faultTriggered := TRUE;
			v_faultCode := 12;
		ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND NOT WorkpiecePresent THEN
			v_faultTriggered := TRUE;
			v_faultCode := 13;
		ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND NOT SpindleAtSpeed THEN
			v_faultTriggered := TRUE;
			v_faultCode := 14;
		ELSIF ((v_state = 40) OR (v_state = 50) OR (v_state = 60)) AND v_useCoolant AND NOT CoolantFlowOK THEN
			v_faultTriggered := TRUE;
			v_faultCode := 15;
		ELSIF NOT CheckEnabled OR CheckAlarm THEN
			v_faultTriggered := TRUE;
			v_faultCode := 60;
		ELSIF CheckBusy AND CheckDone THEN
			v_faultTriggered := TRUE;
			v_faultCode := 61;
		ELSIF ((v_state = 12) OR (v_state = 72)) AND NOT CheckBusy AND NOT CheckDone THEN
			v_faultTriggered := TRUE;
			v_faultCode := 62;
		ELSIF CheckBusy AND NOT ((v_state = 11) OR (v_state = 71) OR (v_state = 12) OR (v_state = 72) OR (v_state = 13) OR (v_state = 73)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 63;
		ELSIF CheckDone AND NOT ((v_state = 12) OR (v_state = 72) OR (v_state = 13) OR (v_state = 73)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 64;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 14) OR (v_state = 74)) AND (NOT CheckClear OR CheckBusy) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 65;
		ELSIF ((v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 14) OR (v_state = 71) OR (v_state = 72) OR (v_state = 73) OR (v_state = 74)) AND (NOT HeadTop OR NOT SpindleStopped OR NOT ClampClosed OR NOT WorkpiecePresent) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 66;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 14) OR (v_state = 71) OR (v_state = 72) OR (v_state = 73) OR (v_state = 74)) AND NOT WorkpiecePresent THEN
			v_faultTriggered := TRUE;
			v_faultCode := 67;
		ELSIF ToolLengthMm < 0.0 THEN
			v_faultTriggered := TRUE;
			v_faultCode := 68;
		ELSIF NOT TscEnabled OR NOT ThroughHoleTool THEN
			v_faultTriggered := TRUE;
			v_faultCode := 500;
		ELSIF NOT PurgeAirOK THEN
			v_faultTriggered := TRUE;
			v_faultCode := 501;
		ELSIF (TscPressureBar < 0.0) OR (TscPressureBar > 8.0) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 502;
		ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177)) AND (NOT HeadTop OR NOT SpindleStopped) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 503;
		ELSIF ((v_state = 15) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177)) AND (NOT ClampClosed OR NOT WorkpiecePresent) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 504;
		ELSIF ((v_state = 20) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND (TscPressureBar < 2.0 OR NOT CoolantFlowOK OR TscPumpStopped) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 505;
		ELSIF ((v_state = 176) OR (v_state = 177) OR (v_state = 80)) AND (NOT TscPumpStopped OR TscPressureBar > 0.2) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 506;
		ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 175) OR (v_state = 80)) AND NOT PurgeStopped THEN
			v_faultTriggered := TRUE;
			v_faultCode := 507;
		ELSIF v_state = 10 AND NOT WorkpiecePresent THEN
			v_faultTriggered := TRUE;
			v_faultCode := 508;
		ELSIF v_state = 10 AND NOT (TscPumpStopped AND PurgeStopped AND TscPressureBar <= 0.2) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 511;
		ELSIF ((v_state = 15) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177)) AND (NOT CheckClear OR CheckBusy OR CheckDone) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 509;
		ELSIF ((v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 14) OR (v_state = 71) OR (v_state = 72) OR (v_state = 73) OR (v_state = 74)) AND NOT (TscPumpStopped AND PurgeStopped AND TscPressureBar <= 0.2) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 510;
		END_IF;

		IF v_faultTriggered THEN
			v_state := 999;
			v_error := v_faultCode;
		ELSE
			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND HeadTop AND SpindleStopped AND ClampOpen AND CheckEnabled AND NOT CheckAlarm AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND TscEnabled AND ThroughHoleTool AND PurgeAirOK AND TscPumpStopped AND PurgeStopped AND TscPressureBar <= 0.2 THEN
						v_transitionTarget := 10;
						v_transitionSet := TRUE;
						v_setUseCoolant := TRUE;
						v_setMachined := FALSE;
						v_setRejectLatched := FALSE;
						v_setPreChecked := FALSE;
						v_setPostChecked := FALSE;
					END_IF;
				10:
					IF ClampClosed AND WorkpiecePresent AND HeadTop AND SpindleStopped THEN
						v_transitionTarget := 11;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_setError := TRUE;
						v_errorValue := 110;
					END_IF;
				20:
					IF SpindleAtSpeed THEN
						v_transitionTarget := 40;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_setError := TRUE;
						v_errorValue := 120;
					END_IF;
				40:
					IF HeadBottom THEN
						v_transitionTarget := 50;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_setError := TRUE;
						v_errorValue := 140;
					END_IF;
				50:
					IF v_elapsedMs >= 500 THEN
						v_transitionTarget := 60;
						v_transitionSet := TRUE;
						v_setMachined := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_setError := TRUE;
						v_errorValue := 150;
					END_IF;
				60:
					IF HeadTop THEN
						v_transitionTarget := 70;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_setError := TRUE;
						v_errorValue := 160;
					END_IF;
				70:
					IF SpindleStopped THEN
						v_transitionTarget := 175;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_setError := TRUE;
						v_errorValue := 170;
					END_IF;
				80:
					IF ClampOpen AND v_rejectLatched THEN
						v_transitionTarget := 91;
						v_transitionSet := TRUE;
					ELSIF ClampOpen AND v_machined AND NOT v_rejectLatched THEN
						v_transitionTarget := 90;
						v_transitionSet := TRUE;
					ELSIF ClampOpen AND NOT v_machined AND NOT v_rejectLatched THEN
						v_transitionTarget := 0;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_setError := TRUE;
						v_errorValue := 180;
					END_IF;
				90:
					IF CycleAck AND NOT WorkpiecePresent THEN
						v_transitionTarget := 0;
						v_transitionSet := TRUE;
					END_IF;
				11:
					IF CheckBusy THEN
						v_transitionTarget := 12;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_setError := TRUE;
						v_errorValue := 111;
					END_IF;
				12:
					IF CheckDone AND NOT CheckBusy AND ToolLengthMm >= 49.8 AND ToolLengthMm <= 50.2 THEN
						v_transitionTarget := 13;
						v_transitionSet := TRUE;
						v_setPreChecked := TRUE;
					ELSIF CheckDone AND NOT CheckBusy THEN
						v_transitionTarget := 13;
						v_transitionSet := TRUE;
						v_setRejectLatched := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_setError := TRUE;
						v_errorValue := 112;
					END_IF;
				13:
					IF NOT CheckDone AND NOT CheckBusy AND CheckClear THEN
						v_transitionTarget := 14;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_setError := TRUE;
						v_errorValue := 113;
					END_IF;
				14:
					IF v_rejectLatched THEN
						v_transitionTarget := 80;
						v_transitionSet := TRUE;
					ELSIF v_preChecked THEN
						v_transitionTarget := 15;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_setError := TRUE;
						v_errorValue := 114;
					END_IF;
				71:
					IF CheckBusy THEN
						v_transitionTarget := 72;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_setError := TRUE;
						v_errorValue := 171;
					END_IF;
				72:
					IF CheckDone AND NOT CheckBusy AND ToolLengthMm >= 49.8 AND ToolLengthMm <= 50.2 THEN
						v_transitionTarget := 73;
						v_transitionSet := TRUE;
						v_setPostChecked := TRUE;
					ELSIF CheckDone AND NOT CheckBusy THEN
						v_transitionTarget := 73;
						v_transitionSet := TRUE;
						v_setRejectLatched := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_setError := TRUE;
						v_errorValue := 172;
					END_IF;
				73:
					IF NOT CheckDone AND NOT CheckBusy AND CheckClear THEN
						v_transitionTarget := 74;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_setError := TRUE;
						v_errorValue := 173;
					END_IF;
				74:
					IF v_rejectLatched THEN
						v_transitionTarget := 80;
						v_transitionSet := TRUE;
					ELSIF v_postChecked THEN
						v_transitionTarget := 80;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_setError := TRUE;
						v_errorValue := 174;
					END_IF;
				91:
					IF CycleAck AND NOT WorkpiecePresent THEN
						v_transitionTarget := 0;
						v_transitionSet := TRUE;
					END_IF;
				15:
					IF TscPressureBar >= 2.0 AND CoolantFlowOK AND NOT TscPumpStopped THEN
						v_transitionTarget := 20;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_setError := TRUE;
						v_errorValue := 215;
					END_IF;
				175:
					IF TscPumpStopped AND TscPressureBar <= 0.2 THEN
						v_transitionTarget := 176;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_setError := TRUE;
						v_errorValue := 275;
					END_IF;
				176:
					IF v_elapsedMs >= 500 THEN
						v_transitionTarget := 177;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_setError := TRUE;
						v_errorValue := 276;
					END_IF;
				177:
					IF PurgeStopped THEN
						v_transitionTarget := 71;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_transitionTarget := 999;
						v_transitionSet := TRUE;
						v_setError := TRUE;
						v_errorValue := 277;
					END_IF;
			END_CASE;

			IF v_transitionSet THEN
				v_state := v_transitionTarget;
				v_useCoolant := v_setUseCoolant;
				v_machined := v_setMachined;
				v_rejectLatched := v_setRejectLatched;
				v_preChecked := v_setPreChecked;
				v_postChecked := v_setPostChecked;
				IF v_setError THEN
					v_error := v_errorValue;
				END_IF;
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
	ClampCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 11) OR (v_state = 12) OR (v_state = 13) OR (v_state = 14) OR (v_state = 71) OR (v_state = 72) OR (v_state = 73) OR (v_state = 74)) OR ((v_state = 15) OR (v_state = 175) OR (v_state = 176) OR (v_state = 177));
	ClampOpenCmd := (v_state = 80) AND HeadTop AND SpindleStopped AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND TscPumpStopped AND PurgeStopped AND TscPressureBar <= 0.2;
	SpindleRun := ((v_state = 20) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60));
	FeedDown := (v_state = 40);
	FeedUp := (v_state = 60);
	CoolantRun := ((v_state = 15) OR (v_state = 20) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70));
	CheckExecute := ((v_state = 11) OR (v_state = 71)) AND HeadTop AND SpindleStopped AND ClampClosed AND WorkpiecePresent;
	CheckAck := ((v_state = 13) OR (v_state = 73));
	CheckAbort := (v_state = 999);
	QualityOK := (v_state = 90);
	QualityNOK := (v_state = 91);
	TscPurgeCmd := (v_state = 176);
END_FUNCTION_BLOCK