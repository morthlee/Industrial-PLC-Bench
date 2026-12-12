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
		InstrumentsHealthy : BOOL;
		ConveyorRunning : BOOL;
		ConveyorStopped : BOOL;
		MaterialPresent : BOOL;
		CutZoneReady : BOOL;
		CutterParked : BOOL;
		CutterRunning : BOOL;
		CutterStopped : BOOL;
		InCutZone : BOOL;
		AfterCutZone : BOOL;
		RevolutionDone : BOOL;
		CanPresent : BOOL;
		CanLocked : BOOL;
		CanSealed : BOOL;
		GateOpen : BOOL;
		GateClosed : BOOL;
		HopperEmpty : BOOL;
		WeightStable : BOOL;
		ZeroDone : BOOL;
		ChuteClear : BOOL;
		BeltMps : REAL;
		CutterTipMps : REAL;
		HopperKg : REAL;
		CanId : DINT;
	END_VAR
	VAR_OUTPUT
		StateCode : DINT;
		Busy : BOOL;
		CycleDone : BOOL;
		Fault : BOOL;
		FaultCode : DINT;
		GoodCount : DINT;
		RejectCount : DINT;
		CanLockCmd : BOOL;
		ZeroCmd : BOOL;
		CutterCycleRequest : BOOL;
		CutterAbort : BOOL;
		ConveyorStopRequest : BOOL;
		DischargeCmd : BOOL;
		SealCanCmd : BOOL;
		SampleAccepted : BOOL;
		SampleRejected : BOOL;
		SampleCanId : DINT;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_startEdge : BOOL;
		v_zeroed : BOOL;
		v_departed : BOOL;
		v_entered : BOOL;
		v_passed : BOOL;
		v_returned : BOOL;
		v_braked : BOOL;
		v_weighed : BOOL;
		v_weightOK : BOOL;
		v_drained : BOOL;
		v_heldCanId : DINT;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_faultCode : DINT;
		v_faultActive : BOOL;
		fb_edge : User_RisingEdge;
	END_VAR

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

v_resetGuard := (SafetyOK AND InstrumentsHealthy AND CutterParked AND CutterStopped AND (NOT CutterRunning) AND (NOT InCutZone) AND GateClosed AND (NOT GateOpen) AND ConveyorStopped AND (NOT ConveyorRunning)) AND (BeltMps = BeltMps AND BeltMps <= 3.4028234663852886e38 AND BeltMps >= -3.4028234663852886e38) AND (CutterTipMps = CutterTipMps AND CutterTipMps <= 3.4028234663852886e38 AND CutterTipMps >= -3.4028234663852886e38) AND (HopperKg = HopperKg AND HopperKg <= 3.4028234663852886e38 AND HopperKg >= -3.4028234663852886e38);

	IF v_state = 999 THEN
		IF ResetCmd AND v_resetGuard THEN
			v_zeroed := FALSE;
			v_departed := FALSE;
			v_entered := FALSE;
			v_passed := FALSE;
			v_returned := FALSE;
			v_braked := FALSE;
			v_weighed := FALSE;
			v_weightOK := FALSE;
			v_drained := FALSE;
			v_heldCanId := 0;
			v_error := 0;
			v_state := 0;
		END_IF;
	ELSE
v_faultActive := FALSE;
IF NOT SafetyOK THEN
    v_faultActive := TRUE;
    v_faultCode := 1;
ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
    v_faultActive := TRUE;
    v_faultCode := 2;
ELSIF (NOT AutoMode) AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
    v_faultActive := TRUE;
    v_faultCode := 3;
ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
    v_faultActive := TRUE;
    v_faultCode := 4;
ELSIF NOT (BeltMps = BeltMps AND BeltMps <= 3.4028234663852886e38 AND BeltMps >= -3.4028234663852886e38) THEN
    v_faultActive := TRUE;
    v_faultCode := 900;
ELSIF NOT (CutterTipMps = CutterTipMps AND CutterTipMps <= 3.4028234663852886e38 AND CutterTipMps >= -3.4028234663852886e38) THEN
    v_faultActive := TRUE;
    v_faultCode := 901;
ELSIF NOT (HopperKg = HopperKg AND HopperKg <= 3.4028234663852886e38 AND HopperKg >= -3.4028234663852886e38) THEN
    v_faultActive := TRUE;
    v_faultCode := 902;
ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND ((NOT (RecipeQualified AND InstrumentsHealthy AND CanPresent AND ChuteClear)) OR (CanId <> v_heldCanId)) THEN
    v_faultActive := TRUE;
    v_faultCode := 5;
ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND (NOT CanLocked) THEN
    v_faultActive := TRUE;
    v_faultCode := 6;
ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50)) AND (NOT (ConveyorRunning AND (NOT ConveyorStopped) AND MaterialPresent AND CutZoneReady AND BeltMps >= 0.8 AND BeltMps <= 1.0)) THEN
    v_faultActive := TRUE;
    v_faultCode := 7;
ELSIF (v_state = 40) AND (NOT (CutterRunning AND (NOT CutterStopped) AND CutterTipMps >= 2.0 AND CutterTipMps <= 2.5)) THEN
    v_faultActive := TRUE;
    v_faultCode := 8;
ELSIF (v_state = 30) AND InCutZone AND (NOT (CutterRunning AND (NOT CutterStopped) AND CutterTipMps >= 2.0 AND CutterTipMps <= 2.5)) THEN
    v_faultActive := TRUE;
    v_faultCode := 16;
ELSIF (v_state = 40) AND (NOT InCutZone) AND (NOT AfterCutZone) THEN
    v_faultActive := TRUE;
    v_faultCode := 17;
ELSIF ((v_state = 30) OR (v_state = 40)) AND CutterParked THEN
    v_faultActive := TRUE;
    v_faultCode := 9;
ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND RevolutionDone THEN
    v_faultActive := TRUE;
    v_faultCode := 10;
ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 85)) AND (NOT (GateClosed AND (NOT GateOpen))) THEN
    v_faultActive := TRUE;
    v_faultCode := 11;
ELSIF ((v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND (NOT (CutterParked AND CutterStopped AND (NOT CutterRunning) AND (NOT InCutZone))) THEN
    v_faultActive := TRUE;
    v_faultCode := 12;
ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80)) AND CanSealed THEN
    v_faultActive := TRUE;
    v_faultCode := 13;
ELSIF ((CutterRunning AND CutterStopped) OR (ConveyorRunning AND ConveyorStopped) OR (GateOpen AND GateClosed)) THEN
    v_faultActive := TRUE;
    v_faultCode := 14;
ELSIF (BeltMps < 0.0) OR (BeltMps > 3.0) OR (CutterTipMps < 0.0) OR (CutterTipMps > 5.0) OR (HopperKg < 0.0) OR (HopperKg > 5.0) THEN
    v_faultActive := TRUE;
    v_faultCode := 15;
END_IF;

		IF v_faultActive THEN
			v_error := v_faultCode;
			v_state := 999;
		ELSE
			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND RecipeQualified AND InstrumentsHealthy AND CanPresent AND ChuteClear AND ConveyorRunning AND (NOT ConveyorStopped) AND MaterialPresent AND CutZoneReady AND BeltMps >= 0.8 AND BeltMps <= 1.0 AND CutterParked AND CutterStopped AND (NOT CutterRunning) AND (NOT InCutZone) AND GateClosed AND (NOT GateOpen) AND HopperEmpty AND WeightStable AND HopperKg <= 0.05 AND CanId > 0 AND (NOT CanSealed) AND (NOT ZeroDone) AND (NOT RevolutionDone) AND (NOT AfterCutZone) THEN
						v_heldCanId := CanId;
						v_zeroed := FALSE;
						v_departed := FALSE;
						v_entered := FALSE;
						v_passed := FALSE;
						v_returned := FALSE;
						v_braked := FALSE;
						v_weighed := FALSE;
						v_weightOK := FALSE;
						v_drained := FALSE;
						v_state := 10;
					END_IF;
				10:
					IF CanLocked THEN
						v_state := 15;
					ELSIF v_elapsedMs >= 10000 THEN
						v_error := 110;
						v_state := 999;
					END_IF;
				15:
					IF ZeroDone AND WeightStable AND HopperEmpty AND HopperKg <= 0.05 AND ConveyorRunning AND (NOT ConveyorStopped) AND MaterialPresent AND CutZoneReady AND BeltMps >= 0.8 AND BeltMps <= 1.0 THEN
						v_zeroed := TRUE;
						v_state := 20;
					ELSIF v_elapsedMs >= 10000 THEN
						v_error := 115;
						v_state := 999;
					END_IF;
				20:
					IF (NOT CutterParked) AND CutterRunning AND (NOT CutterStopped) AND (NOT InCutZone) AND (NOT AfterCutZone) THEN
						v_departed := TRUE;
						v_state := 30;
					ELSIF v_elapsedMs >= 10000 THEN
						v_error := 120;
						v_state := 999;
					END_IF;
				30:
					IF InCutZone AND (NOT AfterCutZone) AND CutterRunning AND (NOT CutterStopped) AND CutterTipMps >= 2.0 AND CutterTipMps <= 2.5 THEN
						v_entered := TRUE;
						v_state := 40;
					ELSIF v_elapsedMs >= 10000 THEN
						v_error := 130;
						v_state := 999;
					END_IF;
				40:
					IF (NOT InCutZone) AND AfterCutZone THEN
						v_passed := TRUE;
						v_state := 50;
					ELSIF v_elapsedMs >= 10000 THEN
						v_error := 140;
						v_state := 999;
					END_IF;
				50:
					IF CutterParked AND RevolutionDone AND (NOT InCutZone) THEN
						v_returned := TRUE;
						v_state := 60;
					ELSIF v_elapsedMs >= 10000 THEN
						v_error := 150;
						v_state := 999;
					END_IF;
				60:
					IF CutterParked AND CutterStopped AND (NOT CutterRunning) AND (NOT InCutZone) THEN
						v_braked := TRUE;
						v_state := 65;
					ELSIF v_elapsedMs >= 10000 THEN
						v_error := 160;
						v_state := 999;
					END_IF;
				65:
					IF v_elapsedMs >= 500 AND WeightStable AND HopperKg >= 1.0 AND HopperKg <= 3.0 THEN
						v_weighed := TRUE;
						v_weightOK := TRUE;
						v_state := 70;
					ELSIF v_elapsedMs >= 500 AND WeightStable AND ((HopperKg < 1.0) OR (HopperKg > 3.0)) THEN
						v_weighed := TRUE;
						v_weightOK := FALSE;
						v_state := 70;
					ELSIF v_elapsedMs >= 10000 THEN
						v_error := 165;
						v_state := 999;
					END_IF;
				70:
					IF GateOpen AND (NOT GateClosed) THEN
						v_state := 75;
					ELSIF v_elapsedMs >= 10000 THEN
						v_error := 170;
						v_state := 999;
					END_IF;
				75:
					IF HopperEmpty AND HopperKg <= 0.05 THEN
						v_drained := TRUE;
						v_state := 80;
					ELSIF v_elapsedMs >= 10000 THEN
						v_error := 175;
						v_state := 999;
					END_IF;
				80:
					IF GateClosed AND (NOT GateOpen) THEN
						v_state := 85;
					ELSIF v_elapsedMs >= 10000 THEN
						v_error := 180;
						v_state := 999;
					END_IF;
				85:
					IF CanSealed AND v_weightOK THEN
						v_state := 90;
					ELSIF CanSealed AND (NOT v_weightOK) THEN
						v_state := 91;
					ELSIF v_elapsedMs >= 10000 THEN
						v_error := 185;
						v_state := 999;
					END_IF;
				90:
					IF CycleAck AND (NOT WorkpiecePresent) AND (NOT CanPresent) THEN
						v_state := 0;
					END_IF;
				91:
					IF CycleAck AND (NOT WorkpiecePresent) AND (NOT CanPresent) THEN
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
	IF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) OR ((v_state = 999) AND (NOT GateClosed)) THEN
		CanLockCmd := TRUE;
	ELSE
		CanLockCmd := FALSE;
	END_IF;
	IF v_state = 15 THEN
		ZeroCmd := TRUE;
	ELSE
		ZeroCmd := FALSE;
	END_IF;
	IF (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) THEN
		CutterCycleRequest := TRUE;
	ELSE
		CutterCycleRequest := FALSE;
	END_IF;
	IF v_state = 999 THEN
		CutterAbort := TRUE;
	ELSE
		CutterAbort := FALSE;
	END_IF;
	IF v_state = 999 THEN
		ConveyorStopRequest := TRUE;
	ELSE
		ConveyorStopRequest := FALSE;
	END_IF;
	IF (v_state = 70) OR (v_state = 75) THEN
		DischargeCmd := TRUE;
	ELSE
		DischargeCmd := FALSE;
	END_IF;
	IF v_state = 85 THEN
		SealCanCmd := TRUE;
	ELSE
		SealCanCmd := FALSE;
	END_IF;
	IF v_state = 90 THEN
		SampleAccepted := TRUE;
	ELSE
		SampleAccepted := FALSE;
	END_IF;
	IF v_state = 91 THEN
		SampleRejected := TRUE;
	ELSE
		SampleRejected := FALSE;
	END_IF;
	IF (v_state = 90) OR (v_state = 91) THEN
		SampleCanId := v_heldCanId;
	ELSE
		SampleCanId := 0;
	END_IF;

END_FUNCTION_BLOCK