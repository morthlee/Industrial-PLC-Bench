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
		RecipeQualified : BOOL;
		ReceiverReady : BOOL;
		SourceLevelOK : BOOL;
		InstrumentHealthy : BOOL;
		BypassAvailable : BOOL;
		SuctionOpen : BOOL;
		SuctionClosed : BOOL;
		PrimeOpen : BOOL;
		PrimeClosed : BOOL;
		VentOpen : BOOL;
		VentClosed : BOOL;
		CasingWet : BOOL;
		VentLiquid : BOOL;
		MeterZeroAck : BOOL;
		MotorAtSpeed : BOOL;
		MotorStopped : BOOL;
		DriveAlarm : BOOL;
		DischargePositionPct : REAL;
		RecircLMin : REAL;
		TransferLMin : REAL;
		DeliveredL : REAL;
		DischargeBar : REAL;
	END_VAR
	VAR_OUTPUT
		StateCode : DINT;
		Busy : BOOL;
		CycleDone : BOOL;
		Fault : BOOL;
		FaultCode : DINT;
		GoodCount : DINT;
		RejectCount : DINT;
		SuctionCmd : BOOL;
		PrimeCmd : BOOL;
		VentCmd : BOOL;
		ResetMeterCmd : BOOL;
		MotorRun : BOOL;
		BatchVerified : BOOL;
		DischargePctCmd : REAL;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_started : BOOL;
		v_zeroed : BOOL;
		v_primed : BOOL;
		v_sealed : BOOL;
		v_speedProven : BOOL;
		v_flowProven : BOOL;
		v_delivered : BOOL;
		v_outletShut : BOOL;
		v_stopped : BOOL;
		fb_edge : User_RiseEdge;
	END_VAR

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	IF v_state = 999 THEN
		IF ResetCmd AND (SafetyOK AND InstrumentHealthy AND MotorStopped AND NOT MotorAtSpeed AND PrimeClosed AND NOT PrimeOpen AND VentClosed AND NOT VentOpen AND DischargePositionPct <= 0.1) AND (DischargePositionPct = DischargePositionPct AND DischargePositionPct <= 3.4028234663852886e38 AND DischargePositionPct >= -3.4028234663852886e38) AND (RecircLMin = RecircLMin AND RecircLMin <= 3.4028234663852886e38 AND RecircLMin >= -3.4028234663852886e38) AND (TransferLMin = TransferLMin AND TransferLMin <= 3.4028234663852886e38 AND TransferLMin >= -3.4028234663852886e38) AND (DeliveredL = DeliveredL AND DeliveredL <= 3.4028234663852886e38 AND DeliveredL >= -3.4028234663852886e38) AND (DischargeBar = DischargeBar AND DischargeBar <= 3.4028234663852886e38 AND DischargeBar >= -3.4028234663852886e38) THEN
			v_started := FALSE;
			v_zeroed := FALSE;
			v_primed := FALSE;
			v_sealed := FALSE;
			v_speedProven := FALSE;
			v_flowProven := FALSE;
			v_delivered := FALSE;
			v_outletShut := FALSE;
			v_stopped := FALSE;
			v_error := 0;
			v_state := 0;
		END_IF;
	ELSE
		IF NOT SafetyOK THEN
			v_state := 999;
			v_error := 1;
		ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90)) THEN
			v_state := 999;
			v_error := 2;
		ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90)) THEN
			v_state := 999;
			v_error := 3;
		ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
			v_state := 999;
			v_error := 4;
		ELSIF NOT (DischargePositionPct = DischargePositionPct AND DischargePositionPct <= 3.4028234663852886e38 AND DischargePositionPct >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 900;
		ELSIF NOT (RecircLMin = RecircLMin AND RecircLMin <= 3.4028234663852886e38 AND RecircLMin >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 901;
		ELSIF NOT (TransferLMin = TransferLMin AND TransferLMin <= 3.4028234663852886e38 AND TransferLMin >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 902;
		ELSIF NOT (DeliveredL = DeliveredL AND DeliveredL <= 3.4028234663852886e38 AND DeliveredL >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 903;
		ELSIF NOT (DischargeBar = DischargeBar AND DischargeBar <= 3.4028234663852886e38 AND DischargeBar >= -3.4028234663852886e38) THEN
			v_state := 999;
			v_error := 904;
		ELSIF ((v_state <> 0) AND (v_state <> 90)) AND NOT (RecipeQualified AND ReceiverReady AND SourceLevelOK AND InstrumentHealthy AND BypassAvailable AND NOT DriveAlarm) THEN
			v_state := 999;
			v_error := 5;
		ELSIF (SuctionOpen AND SuctionClosed) OR (PrimeOpen AND PrimeClosed) OR (VentOpen AND VentClosed) OR (MotorAtSpeed AND MotorStopped) THEN
			v_state := 999;
			v_error := 6;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30)) AND NOT MotorStopped THEN
			v_state := 999;
			v_error := 7;
		ELSIF ((v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND NOT (SuctionOpen AND NOT SuctionClosed AND CasingWet AND PrimeClosed AND NOT PrimeOpen AND VentClosed AND NOT VentOpen) THEN
			v_state := 999;
			v_error := 8;
		ELSIF ((v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND NOT (MotorAtSpeed AND NOT MotorStopped AND RecircLMin >= 9.0 AND RecircLMin <= 15.0) THEN
			v_state := 999;
			v_error := 9;
		ELSIF (v_state = 60) AND NOT (TransferLMin >= 54.0 AND TransferLMin <= 66.0 AND DischargeBar >= 1.5 AND DischargeBar <= 3.0 AND DischargePositionPct >= 99.0) THEN
			v_state := 999;
			v_error := 10;
		ELSIF ((v_state = 85) OR (v_state = 90)) AND (NOT MotorStopped OR MotorAtSpeed) THEN
			v_state := 999;
			v_error := 11;
		ELSIF (v_state = 90) AND (NOT SuctionClosed OR SuctionOpen OR NOT (DischargePositionPct <= 0.1)) THEN
			v_state := 999;
			v_error := 12;
		ELSIF (DischargePositionPct < 0.0) OR (DischargePositionPct > 100.0) OR (RecircLMin < 0.0) OR (RecircLMin > 100.0) OR (TransferLMin < 0.0) OR (TransferLMin > 100.0) OR (DeliveredL < 0.0) OR (DeliveredL > 20.0) OR (DischargeBar < 0.0) OR (DischargeBar > 4.0) THEN
			v_state := 999;
			v_error := 13;
		ELSE
			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND RecipeQualified AND ReceiverReady AND SourceLevelOK AND InstrumentHealthy AND BypassAvailable AND NOT DriveAlarm AND MotorStopped AND NOT MotorAtSpeed AND SuctionClosed AND NOT SuctionOpen AND PrimeClosed AND NOT PrimeOpen AND VentClosed AND NOT VentOpen AND DischargePositionPct <= 0.1 THEN
						v_state := 10;
						v_started := TRUE;
						v_zeroed := FALSE;
						v_primed := FALSE;
						v_sealed := FALSE;
						v_speedProven := FALSE;
						v_flowProven := FALSE;
						v_delivered := FALSE;
						v_outletShut := FALSE;
						v_stopped := FALSE;
					END_IF;
				10:
					IF MeterZeroAck AND DeliveredL <= 0.001 AND MotorStopped AND DischargePositionPct <= 0.1 THEN
						v_state := 20;
						v_zeroed := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 110;
					END_IF;
				20:
					IF SuctionOpen AND NOT SuctionClosed AND PrimeOpen AND NOT PrimeClosed AND VentOpen AND NOT VentClosed AND CasingWet AND VentLiquid THEN
						v_state := 30;
						v_primed := TRUE;
					ELSIF v_elapsedMs >= 6000 THEN
						v_state := 999;
						v_error := 120;
					END_IF;
				30:
					IF SuctionOpen AND NOT SuctionClosed AND CasingWet AND PrimeClosed AND NOT PrimeOpen AND VentClosed AND NOT VentOpen AND DischargePositionPct <= 0.1 AND MotorStopped THEN
						v_state := 40;
						v_sealed := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 130;
					END_IF;
				40:
					IF MotorAtSpeed AND NOT MotorStopped AND RecircLMin >= 9.0 AND RecircLMin <= 15.0 AND SuctionOpen AND NOT SuctionClosed AND CasingWet AND PrimeClosed AND NOT PrimeOpen AND VentClosed AND NOT VentOpen THEN
						v_state := 50;
						v_speedProven := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 140;
					END_IF;
				50:
					IF DischargePositionPct >= 99.0 AND TransferLMin >= 54.0 AND TransferLMin <= 66.0 AND DischargeBar >= 1.5 AND DischargeBar <= 3.0 THEN
						v_state := 60;
						v_flowProven := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 150;
					END_IF;
				60:
					IF DeliveredL >= 5.0 AND TransferLMin >= 54.0 AND TransferLMin <= 66.0 AND DischargeBar >= 1.5 AND DischargeBar <= 3.0 THEN
						v_state := 70;
						v_delivered := TRUE;
					ELSIF v_elapsedMs >= 10000 THEN
						v_state := 999;
						v_error := 160;
					END_IF;
				70:
					IF DischargePositionPct <= 0.1 AND TransferLMin <= 0.1 THEN
						v_state := 80;
						v_outletShut := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 170;
					END_IF;
				80:
					IF MotorStopped AND NOT MotorAtSpeed AND RecircLMin <= 0.1 THEN
						v_state := 85;
						v_stopped := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 180;
					END_IF;
				85:
					IF SuctionClosed AND NOT SuctionOpen AND DischargePositionPct <= 0.1 AND MotorStopped THEN
						v_state := 90;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 185;
					END_IF;
				90:
					IF CycleAck AND NOT WorkpiecePresent THEN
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
	IF ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999)) THEN
		Busy := TRUE;
	ELSE
		Busy := FALSE;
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
	IF (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80) THEN
		SuctionCmd := TRUE;
	ELSE
		SuctionCmd := FALSE;
	END_IF;
	IF v_state = 20 THEN
		PrimeCmd := TRUE;
	ELSE
		PrimeCmd := FALSE;
	END_IF;
	IF v_state = 20 THEN
		VentCmd := TRUE;
	ELSE
		VentCmd := FALSE;
	END_IF;
	IF v_state = 10 THEN
		ResetMeterCmd := TRUE;
	ELSE
		ResetMeterCmd := FALSE;
	END_IF;
	IF (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) THEN
		MotorRun := TRUE;
	ELSE
		MotorRun := FALSE;
	END_IF;
	IF (v_state = 50) OR (v_state = 60) THEN
		DischargePctCmd := 100.0;
	ELSE
		DischargePctCmd := 0.0;
	END_IF;
	IF (v_state = 90) AND v_delivered AND v_stopped AND SuctionClosed AND NOT SuctionOpen AND MotorStopped AND NOT MotorAtSpeed AND DischargePositionPct <= 0.1 THEN
		BatchVerified := TRUE;
	ELSE
		BatchVerified := FALSE;
	END_IF;
END_FUNCTION_BLOCK