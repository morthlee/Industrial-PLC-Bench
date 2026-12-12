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
		FixtureClosed : BOOL;
		FixtureOpen : BOOL;
		DoorClosed : BOOL;
		DoorLocked : BOOL;
		DoorOpen : BOOL;
		PressureEqualized : BOOL;
		VacuumReady : BOOL;
		MaterialReady : BOOL;
		MaterialInLife : BOOL;
		MaterialVaporSafe : BOOL;
		MixHeadPrimed : BOOL;
		CoilPrepared : BOOL;
		ContactsMasked : BOOL;
		RecipeQualified : BOOL;
		MeterReady : BOOL;
		MeterBusy : BOOL;
		MeterDone : BOOL;
		MeterAlarm : BOOL;
		ValveClosed : BOOL;
		FlowStopped : BOOL;
		HeadClear : BOOL;
		PressureKPa : REAL;
		DeliveredMl : REAL;
		MixRatio : REAL;
		MeterRecipe : DINT;
	END_VAR
	VAR_OUTPUT
		StateCode : DINT;
		Busy : BOOL;
		CycleDone : BOOL;
		Fault : BOOL;
		FaultCode : DINT;
		GoodCount : DINT;
		RejectCount : DINT;
		FixtureCloseCmd : BOOL;
		FixtureOpenCmd : BOOL;
		DoorCloseCmd : BOOL;
		DoorOpenCmd : BOOL;
		VacuumEnable : BOOL;
		VentEnable : BOOL;
		InitialFillExecute : BOOL;
		CoverFillExecute : BOOL;
		MeterAck : BOOL;
		MeterAbort : BOOL;
		Quarantine : BOOL;
		PottingComplete : BOOL;
		QualityNOK : BOOL;
		MeterRequest : DINT;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_evacuated : BOOL;
		v_firstStarted : BOOL;
		v_firstAccepted : BOOL;
		v_repressurized : BOOL;
		v_secondStarted : BOOL;
		v_secondAccepted : BOOL;
		v_rejectLatched : BOOL;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_faultTriggered : BOOL;
		v_faultCode : DINT;
		v_transitioned : BOOL;
		v_newState : DINT;
		v_setEvacuated : BOOL;
		v_setFirstStarted : BOOL;
		v_setFirstAccepted : BOOL;
		v_setRepressurized : BOOL;
		v_setSecondStarted : BOOL;
		v_setSecondAccepted : BOOL;
		v_setRejectLatched : BOOL;
		v_hasSetEvacuated : BOOL;
		v_hasSetFirstStarted : BOOL;
		v_hasSetFirstAccepted : BOOL;
		v_hasSetRepressurized : BOOL;
		v_hasSetSecondStarted : BOOL;
		v_hasSetSecondAccepted : BOOL;
		v_hasSetRejectLatched : BOOL;
		fb_edge : User_RisingEdge;
	END_VAR

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_faultTriggered := FALSE;
	v_faultCode := 0;

	IF v_state = 999 THEN
		v_resetGuard := (SafetyOK AND AirOK AND VacuumReady AND NOT MeterAlarm AND FixtureOpen AND NOT FixtureClosed AND DoorOpen AND NOT DoorClosed AND NOT DoorLocked AND NOT WorkpiecePresent AND PressureEqualized AND (PressureKPa >= 95.0) AND (PressureKPa <= 105.0) AND ValveClosed AND FlowStopped AND HeadClear AND MeterReady AND NOT MeterBusy AND NOT MeterDone) AND (PressureKPa = PressureKPa) AND (PressureKPa <= 3.4028234663852886e38) AND (PressureKPa >= -3.4028234663852886e38) AND (DeliveredMl = DeliveredMl) AND (DeliveredMl <= 3.4028234663852886e38) AND (DeliveredMl >= -3.4028234663852886e38) AND (MixRatio = MixRatio) AND (MixRatio <= 3.4028234663852886e38) AND (MixRatio >= -3.4028234663852886e38);
		IF ResetCmd AND v_resetGuard THEN
			v_state := 0;
			v_error := 0;
			v_evacuated := FALSE;
			v_firstStarted := FALSE;
			v_firstAccepted := FALSE;
			v_repressurized := FALSE;
			v_secondStarted := FALSE;
			v_secondAccepted := FALSE;
			v_rejectLatched := FALSE;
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
		ELSIF NOT (PressureKPa = PressureKPa) OR NOT (PressureKPa <= 3.4028234663852886e38) OR NOT (PressureKPa >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 900;
		ELSIF NOT (DeliveredMl = DeliveredMl) OR NOT (DeliveredMl <= 3.4028234663852886e38) OR NOT (DeliveredMl >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 901;
		ELSIF NOT (MixRatio = MixRatio) OR NOT (MixRatio <= 3.4028234663852886e38) OR NOT (MixRatio >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 902;
		ELSIF (NOT AirOK) OR (NOT VacuumReady) OR MeterAlarm THEN
			v_faultTriggered := TRUE;
			v_faultCode := 5;
		ELSIF (FixtureClosed AND FixtureOpen) OR (DoorClosed AND DoorOpen) OR (DoorLocked AND DoorOpen) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 6;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 31) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 51) OR (v_state = 60) OR (v_state = 61) OR (v_state = 70) OR (v_state = 71) OR (v_state = 72) OR (v_state = 80) OR (v_state = 85)) AND (NOT WorkpiecePresent) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 7;
		ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 31) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 51) OR (v_state = 60) OR (v_state = 61) OR (v_state = 70) OR (v_state = 71) OR (v_state = 72) OR (v_state = 80)) AND (NOT FixtureClosed) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 8;
		ELSIF ((v_state = 30) OR (v_state = 31) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 51) OR (v_state = 60) OR (v_state = 61) OR (v_state = 70) OR (v_state = 71) OR (v_state = 72) OR (v_state = 80)) AND ((NOT DoorClosed) OR (NOT DoorLocked)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 9;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 31) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 51) OR (v_state = 60) OR (v_state = 61) OR (v_state = 70) OR (v_state = 71) OR (v_state = 72) OR (v_state = 80) OR (v_state = 85)) AND (NOT (MaterialReady AND MaterialInLife AND MaterialVaporSafe AND MixHeadPrimed AND CoilPrepared AND ContactsMasked AND RecipeQualified)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 10;
		ELSIF ((v_state = 31) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 61) OR (v_state = 70) OR (v_state = 71) OR (v_state = 72)) AND (NOT ((PressureKPa >= 4.5) AND (PressureKPa <= 5.5))) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 11;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 51) OR (v_state = 85) OR (v_state = 90) OR (v_state = 91)) AND (NOT (PressureEqualized AND (PressureKPa >= 95.0) AND (PressureKPa <= 105.0))) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 12;
		ELSIF ((v_state <> 40) AND (v_state <> 41) AND (v_state <> 42) AND (v_state <> 70) AND (v_state <> 71) AND (v_state <> 72) AND (v_state <> 999)) AND (NOT (ValveClosed AND FlowStopped AND HeadClear)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 13;
		ELSIF (PressureKPa < 3.0) OR (PressureKPa > 105.0) OR (DeliveredMl < 0.0) OR (DeliveredMl > 40.0) OR (MixRatio <= 0.0) OR (MixRatio > 5.0) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 14;
		ELSIF MeterBusy AND MeterDone THEN
			v_faultTriggered := TRUE;
			v_faultCode := 15;
		ELSIF MeterBusy AND ((v_state <> 40) AND (v_state <> 41) AND (v_state <> 42) AND (v_state <> 70) AND (v_state <> 71) AND (v_state <> 72)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 16;
		ELSIF MeterDone AND ((v_state <> 41) AND (v_state <> 42) AND (v_state <> 71) AND (v_state <> 72)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 17;
		ELSIF ((v_state = 41) OR (v_state = 71)) AND (NOT MeterBusy) AND (NOT MeterDone) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 18;
		ELSIF ((v_state = 41) OR (v_state = 42)) AND MeterDone AND (MeterRecipe <> 1) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 19;
		ELSIF ((v_state = 71) OR (v_state = 72)) AND MeterDone AND (MeterRecipe <> 2) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 20;
		ELSIF ((v_state <> 40) AND (v_state <> 41) AND (v_state <> 42) AND (v_state <> 70) AND (v_state <> 71) AND (v_state <> 72) AND (v_state <> 999)) AND (NOT (MeterReady AND NOT MeterBusy AND NOT MeterDone)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 21;
		END_IF;

		IF v_faultTriggered THEN
			v_state := 999;
			v_error := v_faultCode;
		ELSE
			v_transitioned := FALSE;
			v_newState := v_state;
			v_hasSetEvacuated := FALSE;
			v_hasSetFirstStarted := FALSE;
			v_hasSetFirstAccepted := FALSE;
			v_hasSetRepressurized := FALSE;
			v_hasSetSecondStarted := FALSE;
			v_hasSetSecondAccepted := FALSE;
			v_hasSetRejectLatched := FALSE;

			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND FixtureOpen AND DoorOpen AND NOT DoorClosed AND NOT DoorLocked AND PressureEqualized AND (PressureKPa >= 95.0) AND (PressureKPa <= 105.0) AND MeterReady AND NOT MeterBusy AND NOT MeterDone AND ValveClosed AND FlowStopped AND HeadClear AND MaterialReady AND MaterialInLife AND MaterialVaporSafe AND MixHeadPrimed AND CoilPrepared AND ContactsMasked AND RecipeQualified THEN
						v_newState := 10;
						v_transitioned := TRUE;
						v_hasSetEvacuated := TRUE; v_setEvacuated := FALSE;
						v_hasSetFirstStarted := TRUE; v_setFirstStarted := FALSE;
						v_hasSetFirstAccepted := TRUE; v_setFirstAccepted := FALSE;
						v_hasSetRepressurized := TRUE; v_setRepressurized := FALSE;
						v_hasSetSecondStarted := TRUE; v_setSecondStarted := FALSE;
						v_hasSetSecondAccepted := TRUE; v_setSecondAccepted := FALSE;
						v_hasSetRejectLatched := TRUE; v_setRejectLatched := FALSE;
					END_IF;
				10:
					IF FixtureClosed THEN
						v_newState := 20;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 110;
						v_transitioned := TRUE;
					END_IF;
				20:
					IF DoorClosed AND DoorLocked THEN
						v_newState := 30;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 120;
						v_transitioned := TRUE;
					END_IF;
				30:
					IF (PressureKPa >= 4.5) AND (PressureKPa <= 5.5) THEN
						v_newState := 31;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 130;
						v_transitioned := TRUE;
					END_IF;
				31:
					IF v_elapsedMs >= 300 THEN
						v_newState := 40;
						v_transitioned := TRUE;
						v_hasSetEvacuated := TRUE; v_setEvacuated := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 131;
						v_transitioned := TRUE;
					END_IF;
				40:
					IF MeterBusy THEN
						v_newState := 41;
						v_transitioned := TRUE;
						v_hasSetFirstStarted := TRUE; v_setFirstStarted := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 140;
						v_transitioned := TRUE;
					END_IF;
				41:
					IF MeterDone AND NOT MeterBusy AND (DeliveredMl >= 29.5) AND (DeliveredMl <= 30.5) AND (MixRatio >= 1.95) AND (MixRatio <= 2.05) THEN
						v_newState := 42;
						v_transitioned := TRUE;
						v_hasSetFirstAccepted := TRUE; v_setFirstAccepted := TRUE;
					ELSIF MeterDone AND NOT MeterBusy THEN
						v_newState := 42;
						v_transitioned := TRUE;
						v_hasSetRejectLatched := TRUE; v_setRejectLatched := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 141;
						v_transitioned := TRUE;
					END_IF;
				42:
					IF MeterReady AND NOT MeterBusy AND NOT MeterDone AND ValveClosed AND FlowStopped AND HeadClear THEN
						v_newState := 50;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 142;
						v_transitioned := TRUE;
					END_IF;
				50:
					IF PressureEqualized AND (PressureKPa >= 95.0) AND (PressureKPa <= 105.0) THEN
						v_newState := 51;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 150;
						v_transitioned := TRUE;
					END_IF;
				51:
					IF v_elapsedMs >= 200 AND v_rejectLatched THEN
						v_newState := 80;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 200 AND v_firstAccepted AND NOT v_rejectLatched THEN
						v_newState := 60;
						v_transitioned := TRUE;
						v_hasSetRepressurized := TRUE; v_setRepressurized := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 151;
						v_transitioned := TRUE;
					END_IF;
				60:
					IF (PressureKPa >= 4.5) AND (PressureKPa <= 5.5) THEN
						v_newState := 61;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 160;
						v_transitioned := TRUE;
					END_IF;
				61:
					IF v_elapsedMs >= 300 THEN
						v_newState := 70;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 161;
						v_transitioned := TRUE;
					END_IF;
				70:
					IF MeterBusy THEN
						v_newState := 71;
						v_transitioned := TRUE;
						v_hasSetSecondStarted := TRUE; v_setSecondStarted := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 170;
						v_transitioned := TRUE;
					END_IF;
				71:
					IF MeterDone AND NOT MeterBusy AND (DeliveredMl >= 9.5) AND (DeliveredMl <= 10.5) AND (MixRatio >= 1.95) AND (MixRatio <= 2.05) THEN
						v_newState := 72;
						v_transitioned := TRUE;
						v_hasSetSecondAccepted := TRUE; v_setSecondAccepted := TRUE;
					ELSIF MeterDone AND NOT MeterBusy THEN
						v_newState := 72;
						v_transitioned := TRUE;
						v_hasSetRejectLatched := TRUE; v_setRejectLatched := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 171;
						v_transitioned := TRUE;
					END_IF;
				72:
					IF MeterReady AND NOT MeterBusy AND NOT MeterDone AND ValveClosed AND FlowStopped AND HeadClear THEN
						v_newState := 80;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 172;
						v_transitioned := TRUE;
					END_IF;
				80:
					IF PressureEqualized AND (PressureKPa >= 95.0) AND (PressureKPa <= 105.0) THEN
						v_newState := 85;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 180;
						v_transitioned := TRUE;
					END_IF;
				85:
					IF DoorOpen AND NOT DoorLocked AND FixtureOpen AND v_rejectLatched THEN
						v_newState := 91;
						v_transitioned := TRUE;
					ELSIF DoorOpen AND NOT DoorLocked AND FixtureOpen AND v_secondAccepted AND NOT v_rejectLatched THEN
						v_newState := 90;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 185;
						v_transitioned := TRUE;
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

			IF v_transitioned THEN
				v_state := v_newState;
				IF v_hasSetEvacuated THEN v_evacuated := v_setEvacuated; END_IF;
				IF v_hasSetFirstStarted THEN v_firstStarted := v_setFirstStarted; END_IF;
				IF v_hasSetFirstAccepted THEN v_firstAccepted := v_setFirstAccepted; END_IF;
				IF v_hasSetRepressurized THEN v_repressurized := v_setRepressurized; END_IF;
				IF v_hasSetSecondStarted THEN v_secondStarted := v_setSecondStarted; END_IF;
				IF v_hasSetSecondAccepted THEN v_secondAccepted := v_setSecondAccepted; END_IF;
				IF v_hasSetRejectLatched THEN v_rejectLatched := v_setRejectLatched; END_IF;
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
	Busy := ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999));
	CycleDone := ((v_state = 90) OR (v_state = 91));
	Fault := (v_state = 999);
	FaultCode := v_error;
	GoodCount := v_goodCount;
	RejectCount := v_rejectCount;
	FixtureCloseCmd := ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 31) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 51) OR (v_state = 60) OR (v_state = 61) OR (v_state = 70) OR (v_state = 71) OR (v_state = 72) OR (v_state = 80));
	FixtureOpenCmd := (v_state = 85) AND DoorOpen AND NOT DoorLocked AND PressureEqualized AND (PressureKPa >= 95.0) AND (PressureKPa <= 105.0) AND ValveClosed AND FlowStopped AND HeadClear AND MeterReady AND NOT MeterBusy AND NOT MeterDone;
	DoorCloseCmd := ((v_state = 20) OR (v_state = 30) OR (v_state = 31) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 51) OR (v_state = 60) OR (v_state = 61) OR (v_state = 70) OR (v_state = 71) OR (v_state = 72) OR (v_state = 80));
	DoorOpenCmd := (v_state = 85) AND PressureEqualized AND (PressureKPa >= 95.0) AND (PressureKPa <= 105.0) AND ValveClosed AND FlowStopped AND HeadClear AND MeterReady AND NOT MeterBusy AND NOT MeterDone;
	VacuumEnable := (((v_state = 30) OR (v_state = 31) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 60) OR (v_state = 61) OR (v_state = 70) OR (v_state = 71) OR (v_state = 72)) AND FixtureClosed AND WorkpiecePresent AND DoorClosed AND DoorLocked);
	VentEnable := (((v_state = 50) OR (v_state = 51) OR (v_state = 80)) AND FixtureClosed AND WorkpiecePresent AND DoorClosed AND DoorLocked AND ValveClosed AND FlowStopped AND HeadClear AND MeterReady AND NOT MeterBusy AND NOT MeterDone);
	InitialFillExecute := (v_state = 40) AND FixtureClosed AND WorkpiecePresent AND DoorClosed AND DoorLocked AND (PressureKPa >= 4.5) AND (PressureKPa <= 5.5) AND MaterialReady AND MaterialInLife AND MaterialVaporSafe AND MixHeadPrimed AND CoilPrepared AND ContactsMasked AND RecipeQualified;
	CoverFillExecute := (v_state = 70) AND v_firstAccepted AND v_repressurized AND FixtureClosed AND WorkpiecePresent AND DoorClosed AND DoorLocked AND (PressureKPa >= 4.5) AND (PressureKPa <= 5.5) AND MaterialReady AND MaterialInLife AND MaterialVaporSafe AND MixHeadPrimed AND CoilPrepared AND ContactsMasked AND RecipeQualified;
	MeterAck := ((v_state = 42) OR (v_state = 72));
	MeterAbort := (v_state = 999);
	IF (v_state = 70) OR (v_state = 71) OR (v_state = 72) THEN
		MeterRequest := 2;
	ELSE
		MeterRequest := 1;
	END_IF;
	Quarantine := v_rejectLatched OR ((v_state = 999) AND v_firstStarted);
	PottingComplete := (v_state = 90);
	QualityNOK := (v_state = 91);

END_FUNCTION_BLOCK