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
		HeadHome : BOOL;
		AtWaste : BOOL;
		WasteCupPresent : BOOL;
		WasteCupFull : BOOL;
		ValveClosed : BOOL;
		UnitReady : BOOL;
		UnitBusy : BOOL;
		UnitDone : BOOL;
		UnitAlarm : BOOL;
		RatioOK : BOOL;
		MaterialInLife : BOOL;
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
		MoveToWasteCmd : BOOL;
		MoveHomeCmd : BOOL;
		BasePurgeExecute : BOOL;
		PrimeExecute : BOOL;
		UnitAck : BOOL;
		UnitAbort : BOOL;
		ProductionReady : BOOL;
		BasePurgeMl : REAL;
		PrimeMl : REAL;
	END_VAR
	VAR
		v_state : DINT := 0;
		v_error : DINT := 0;
		v_elapsedMs : DINT := 0;
		v_goodCount : DINT := 0;
		v_rejectCount : DINT := 0;
		v_purged : BOOL := FALSE;
		v_primed : BOOL := FALSE;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_deliveredValid : BOOL;
		fb_edge : User_RiseEdge;
	END_VAR

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_deliveredValid := (DeliveredMl = DeliveredMl) AND (DeliveredMl <= 3.4028234663852886e38) AND (DeliveredMl >= -3.4028234663852886e38);
	v_resetGuard := (SafetyOK AND NOT UnitAlarm AND HeadHome AND NOT AtWaste AND ValveClosed AND NOT UnitBusy AND NOT UnitDone) AND v_deliveredValid;

	IF v_state = 999 THEN
		IF ResetCmd AND v_resetGuard THEN
			v_purged := FALSE;
			v_primed := FALSE;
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
		ELSIF NOT v_deliveredValid THEN
			v_state := 999;
			v_error := 900;
		ELSIF UnitAlarm THEN
			v_state := 999;
			v_error := 5;
		ELSIF HeadHome AND AtWaste THEN
			v_state := 999;
			v_error := 10;
		ELSIF (DeliveredMl < 0.0) OR (DeliveredMl > 15.0) THEN
			v_state := 999;
			v_error := 11;
		ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND (NOT AtWaste OR NOT WasteCupPresent OR WasteCupFull) THEN
			v_state := 999;
			v_error := 12;
		ELSIF ((v_state = 10) OR (v_state = 80) OR (v_state = 90)) AND NOT ValveClosed THEN
			v_state := 999;
			v_error := 13;
		ELSIF NOT ((v_state = 20) OR (v_state = 30) OR (v_state = 50) OR (v_state = 60) OR (v_state = 999)) AND UnitBusy THEN
			v_state := 999;
			v_error := 14;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 50)) AND UnitDone AND NOT UnitBusy THEN
			v_state := 999;
			v_error := 15;
		ELSIF ((v_state = 30) OR (v_state = 60)) AND NOT UnitBusy AND NOT UnitDone THEN
			v_state := 999;
			v_error := 16;
		ELSIF ((v_state = 70) OR (v_state = 80) OR (v_state = 90)) AND (NOT RatioOK OR NOT MaterialInLife) THEN
			v_state := 999;
			v_error := 17;
		ELSE
			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND HeadHome AND ValveClosed AND UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
						v_purged := FALSE;
						v_primed := FALSE;
						v_state := 10;
					END_IF;
				10:
					IF AtWaste AND WasteCupPresent AND NOT WasteCupFull THEN
						v_state := 20;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 110;
					END_IF;
				20:
					IF UnitBusy THEN
						v_state := 30;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 120;
					END_IF;
				30:
					IF UnitDone AND NOT UnitBusy AND (DeliveredMl >= 10.0) THEN
						v_purged := TRUE;
						v_state := 40;
					ELSIF UnitDone AND NOT UnitBusy THEN
						v_state := 999;
						v_error := 20;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 130;
					END_IF;
				40:
					IF ValveClosed AND NOT UnitBusy AND NOT UnitDone THEN
						v_state := 50;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 140;
					END_IF;
				50:
					IF UnitBusy THEN
						v_state := 60;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 150;
					END_IF;
				60:
					IF UnitDone AND NOT UnitBusy AND (DeliveredMl >= 5.0) AND RatioOK AND MaterialInLife THEN
						v_primed := TRUE;
						v_state := 70;
					ELSIF UnitDone AND NOT UnitBusy THEN
						v_state := 999;
						v_error := 21;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 160;
					END_IF;
				70:
					IF ValveClosed AND NOT UnitBusy AND NOT UnitDone THEN
						v_state := 80;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 170;
					END_IF;
				80:
					IF HeadHome AND v_purged AND v_primed THEN
						v_state := 90;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 180;
					END_IF;
				90:
					IF CycleAck THEN
						v_state := 0;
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
	Busy := ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999));
	CycleDone := ((v_state = 90) OR (v_state = 91));
	Fault := (v_state = 999);
	FaultCode := v_error;
	GoodCount := v_goodCount;
	RejectCount := v_rejectCount;
	MoveToWasteCmd := (v_state = 10) AND ValveClosed AND NOT UnitBusy;
	MoveHomeCmd := (v_state = 80) AND ValveClosed AND NOT UnitBusy;
	BasePurgeExecute := (v_state = 20) AND AtWaste AND WasteCupPresent AND NOT WasteCupFull;
	PrimeExecute := (v_state = 50) AND v_purged AND AtWaste AND WasteCupPresent AND NOT WasteCupFull;
	UnitAck := ((v_state = 40) OR (v_state = 70)) OR (CycleAck AND ((v_state = 0) OR (v_state = 90)));
	UnitAbort := (v_state = 999);
	ProductionReady := (v_state = 90) AND v_primed AND RatioOK AND MaterialInLife AND HeadHome AND ValveClosed AND NOT UnitBusy;
	BasePurgeMl := 10.0;
	PrimeMl := 5.0;

END_FUNCTION_BLOCK