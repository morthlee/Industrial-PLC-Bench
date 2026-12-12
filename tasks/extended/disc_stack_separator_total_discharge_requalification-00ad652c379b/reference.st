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
		ControllerHealthy : BOOL;
		RotorAtSpeed : BOOL;
		ReceiverReady : BOOL;
		WaterAvailable : BOOL;
		FeedClosed : BOOL;
		WaterClosed : BOOL;
		MeterResetAck : BOOL;
		DischargeBusy : BOOL;
		DischargeDone : BOOL;
		DischargeOK : BOOL;
		BowlClosed : BOOL;
		SealProof : BOOL;
		ReturnAck : BOOL;
		FeedFlowLMin : REAL;
		WaterTotalL : REAL;
	END_VAR
	VAR_OUTPUT
		StateCode : DINT;
		Busy : BOOL;
		CycleDone : BOOL;
		Fault : BOOL;
		FaultCode : DINT;
		GoodCount : DINT;
		RejectCount : DINT;
		ResetWaterMeter : BOOL;
		WaterCmd : BOOL;
		RecoveryRouteCmd : BOOL;
		DischargeRequest : BOOL;
		ReturnRequest : BOOL;
		ProductionPermit : BOOL;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_displaced : BOOL;
		v_discharged : BOOL;
		v_refilled : BOOL;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_feedValid : BOOL;
		v_waterValid : BOOL;
		v_faultActive : BOOL;
		v_faultCode : DINT;
		v_transitionActive : BOOL;
		v_gotoState : DINT;
		v_setDisplaced : BOOL;
		v_setDischarged : BOOL;
		v_setRefilled : BOOL;
		v_hasSetDisplaced : BOOL;
		v_hasSetDischarged : BOOL;
		v_hasSetRefilled : BOOL;
		v_hasSetError : BOOL;
		v_setError : DINT;
		fb_edge : User_RisingEdge;
	END_VAR

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_feedValid := (FeedFlowLMin = FeedFlowLMin) AND (FeedFlowLMin <= 3.4028234663852886e38) AND (FeedFlowLMin >= -3.4028234663852886e38);
	v_waterValid := (WaterTotalL = WaterTotalL) AND (WaterTotalL <= 3.4028234663852886e38) AND (WaterTotalL >= -3.4028234663852886e38);

	v_resetGuard := (SafetyOK AND ControllerHealthy AND FeedClosed AND (FeedFlowLMin <= 0.1) AND WaterClosed AND NOT DischargeBusy AND NOT DischargeDone) AND v_feedValid AND v_waterValid;

	v_faultActive := FALSE;
	v_faultCode := 0;

	IF v_state = 999 THEN
		IF ResetCmd AND v_resetGuard THEN
			v_displaced := FALSE;
			v_discharged := FALSE;
			v_refilled := FALSE;
			v_error := 0;
			v_state := 0;
			v_elapsedMs := 0;
		END_IF;
	ELSE
		IF NOT SafetyOK THEN
			v_faultActive := TRUE;
			v_faultCode := 1;
		ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90)) THEN
			v_faultActive := TRUE;
			v_faultCode := 2;
		ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90)) THEN
			v_faultActive := TRUE;
			v_faultCode := 3;
		ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
			v_faultActive := TRUE;
			v_faultCode := 4;
		ELSIF NOT v_feedValid THEN
			v_faultActive := TRUE;
			v_faultCode := 900;
		ELSIF NOT v_waterValid THEN
			v_faultActive := TRUE;
			v_faultCode := 901;
		ELSIF (v_state <> 0) AND NOT (RecipeQualified AND ControllerHealthy AND RotorAtSpeed AND ReceiverReady AND WaterAvailable) THEN
			v_faultActive := TRUE;
			v_faultCode := 5;
		ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85)) AND NOT (FeedClosed AND (FeedFlowLMin <= 0.1)) THEN
			v_faultActive := TRUE;
			v_faultCode := 6;
		ELSIF DischargeBusy AND DischargeDone THEN
			v_faultActive := TRUE;
			v_faultCode := 7;
		ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 65) OR (v_state = 70) OR (v_state = 75) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90)) AND NOT BowlClosed THEN
			v_faultActive := TRUE;
			v_faultCode := 8;
		ELSIF ((v_state = 40) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90)) AND NOT WaterClosed THEN
			v_faultActive := TRUE;
			v_faultCode := 9;
		ELSIF ((v_state = 85) OR (v_state = 90)) AND NOT SealProof THEN
			v_faultActive := TRUE;
			v_faultCode := 10;
		ELSIF (FeedFlowLMin < 0.0) OR (FeedFlowLMin > 100.0) OR (WaterTotalL < 0.0) OR (WaterTotalL > 20.0) THEN
			v_faultActive := TRUE;
			v_faultCode := 11;
		END_IF;

		IF v_faultActive THEN
			v_error := v_faultCode;
			v_state := 999;
			v_elapsedMs := 0;
		ELSE
			v_transitionActive := FALSE;
			v_gotoState := v_state;
			v_hasSetDisplaced := FALSE;
			v_hasSetDischarged := FALSE;
			v_hasSetRefilled := FALSE;
			v_hasSetError := FALSE;
			v_setDisplaced := v_displaced;
			v_setDischarged := v_discharged;
			v_setRefilled := v_refilled;
			v_setError := v_error;

			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND RecipeQualified AND ControllerHealthy AND RotorAtSpeed AND ReceiverReady AND WaterAvailable THEN
						v_transitionActive := TRUE;
						v_gotoState := 10;
						v_hasSetDisplaced := TRUE;
						v_setDisplaced := FALSE;
						v_hasSetDischarged := TRUE;
						v_setDischarged := FALSE;
						v_hasSetRefilled := TRUE;
						v_setRefilled := FALSE;
					END_IF;
				10:
					IF FeedClosed AND (FeedFlowLMin <= 0.1) AND NOT MeterResetAck AND WaterClosed THEN
						v_transitionActive := TRUE;
						v_gotoState := 15;
					ELSIF v_elapsedMs >= 5000 THEN
						v_transitionActive := TRUE;
						v_gotoState := 999;
						v_hasSetError := TRUE;
						v_setError := 110;
					END_IF;
				15:
					IF MeterResetAck AND (WaterTotalL <= 0.001) AND WaterClosed THEN
						v_transitionActive := TRUE;
						v_gotoState := 20;
					ELSIF v_elapsedMs >= 5000 THEN
						v_transitionActive := TRUE;
						v_gotoState := 999;
						v_hasSetError := TRUE;
						v_setError := 115;
					END_IF;
				20:
					IF WaterTotalL >= 2.0 THEN
						v_transitionActive := TRUE;
						v_gotoState := 30;
						v_hasSetDisplaced := TRUE;
						v_setDisplaced := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_transitionActive := TRUE;
						v_gotoState := 999;
						v_hasSetError := TRUE;
						v_setError := 120;
					END_IF;
				30:
					IF WaterClosed THEN
						v_transitionActive := TRUE;
						v_gotoState := 40;
					ELSIF v_elapsedMs >= 5000 THEN
						v_transitionActive := TRUE;
						v_gotoState := 999;
						v_hasSetError := TRUE;
						v_setError := 130;
					END_IF;
				40:
					IF NOT DischargeBusy AND NOT DischargeDone THEN
						v_transitionActive := TRUE;
						v_gotoState := 50;
					ELSIF v_elapsedMs >= 5000 THEN
						v_transitionActive := TRUE;
						v_gotoState := 999;
						v_hasSetError := TRUE;
						v_setError := 140;
					END_IF;
				50:
					IF DischargeBusy AND NOT DischargeDone THEN
						v_transitionActive := TRUE;
						v_gotoState := 55;
					ELSIF v_elapsedMs >= 5000 THEN
						v_transitionActive := TRUE;
						v_gotoState := 999;
						v_hasSetError := TRUE;
						v_setError := 150;
					END_IF;
				55:
					IF DischargeDone AND NOT DischargeBusy AND DischargeOK THEN
						v_transitionActive := TRUE;
						v_gotoState := 60;
						v_hasSetDischarged := TRUE;
						v_setDischarged := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_transitionActive := TRUE;
						v_gotoState := 999;
						v_hasSetError := TRUE;
						v_setError := 155;
					END_IF;
				60:
					IF BowlClosed AND WaterClosed AND NOT MeterResetAck THEN
						v_transitionActive := TRUE;
						v_gotoState := 65;
					ELSIF v_elapsedMs >= 5000 THEN
						v_transitionActive := TRUE;
						v_gotoState := 999;
						v_hasSetError := TRUE;
						v_setError := 160;
					END_IF;
				65:
					IF MeterResetAck AND (WaterTotalL <= 0.001) AND BowlClosed AND WaterClosed THEN
						v_transitionActive := TRUE;
						v_gotoState := 70;
					ELSIF v_elapsedMs >= 5000 THEN
						v_transitionActive := TRUE;
						v_gotoState := 999;
						v_hasSetError := TRUE;
						v_setError := 165;
					END_IF;
				70:
					IF WaterTotalL >= 1.0 THEN
						v_transitionActive := TRUE;
						v_gotoState := 75;
						v_hasSetRefilled := TRUE;
						v_setRefilled := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_transitionActive := TRUE;
						v_gotoState := 999;
						v_hasSetError := TRUE;
						v_setError := 170;
					END_IF;
				75:
					IF WaterClosed THEN
						v_transitionActive := TRUE;
						v_gotoState := 80;
					ELSIF v_elapsedMs >= 5000 THEN
						v_transitionActive := TRUE;
						v_gotoState := 999;
						v_hasSetError := TRUE;
						v_setError := 175;
					END_IF;
				80:
					IF SealProof AND BowlClosed AND NOT ReturnAck THEN
						v_transitionActive := TRUE;
						v_gotoState := 85;
					ELSIF v_elapsedMs >= 5000 THEN
						v_transitionActive := TRUE;
						v_gotoState := 999;
						v_hasSetError := TRUE;
						v_setError := 180;
					END_IF;
				85:
					IF ReturnAck AND SealProof AND BowlClosed THEN
						v_transitionActive := TRUE;
						v_gotoState := 90;
					ELSIF v_elapsedMs >= 5000 THEN
						v_transitionActive := TRUE;
						v_gotoState := 999;
						v_hasSetError := TRUE;
						v_setError := 185;
					END_IF;
				90:
					IF CycleAck AND NOT WorkpiecePresent THEN
						v_transitionActive := TRUE;
						v_gotoState := 0;
					END_IF;
			END_CASE;

			IF v_transitionActive THEN
				v_state := v_gotoState;
				v_elapsedMs := 0;
				IF v_hasSetDisplaced THEN
					v_displaced := v_setDisplaced;
				END_IF;
				IF v_hasSetDischarged THEN
					v_discharged := v_setDischarged;
				END_IF;
				IF v_hasSetRefilled THEN
					v_refilled := v_setRefilled;
				END_IF;
				IF v_hasSetError THEN
					v_error := v_setError;
				END_IF;
				IF v_state = 90 THEN
					v_goodCount := v_goodCount + 1;
				END_IF;
				IF v_state = 91 THEN
					v_rejectCount := v_rejectCount + 1;
				END_IF;
			END_IF;
		END_IF;
	END_IF;

	StateCode := v_state;
	Busy := ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999));
	CycleDone := ((v_state = 90) OR (v_state = 91));
	Fault := (v_state = 999);
	FaultCode := v_error;
	GoodCount := v_goodCount;
	RejectCount := v_rejectCount;
	ResetWaterMeter := ((v_state = 15) OR (v_state = 65));
	WaterCmd := ((v_state = 20) OR (v_state = 70));
	RecoveryRouteCmd := ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30));
	DischargeRequest := ((v_state = 50) OR (v_state = 55));
	ReturnRequest := (v_state = 85);
	ProductionPermit := (v_state = 90);
END_FUNCTION_BLOCK