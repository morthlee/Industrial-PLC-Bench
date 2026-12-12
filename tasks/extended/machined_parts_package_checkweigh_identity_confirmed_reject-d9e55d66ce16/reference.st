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
		ScaleHealthy : BOOL;
		PackagePresent : BOOL;
		ScaleReady : BOOL;
		ScaleBusy : BOOL;
		ScaleDone : BOOL;
		ScaleReportValid : BOOL;
		WeightStable : BOOL;
		PusherHome : BOOL;
		PusherOut : BOOL;
		AirOK : BOOL;
		RejectBinLocked : BOOL;
		RejectBinFull : BOOL;
		GoodExitPhoto : BOOL;
		RejectPhoto : BOOL;
		PackageId : DINT;
		ScaleReportId : DINT;
		WeightKg : REAL;
	END_VAR
	VAR_OUTPUT
		StateCode : DINT;
		Busy : BOOL;
		CycleDone : BOOL;
		Fault : BOOL;
		FaultCode : DINT;
		GoodCount : DINT;
		RejectCount : DINT;
		WeighRequest : BOOL;
		WeighAck : BOOL;
		WeighAbort : BOOL;
		GoodConveyorCmd : BOOL;
		RejectExtendCmd : BOOL;
		StopLineCmd : BOOL;
		PackageAccepted : BOOL;
		PackageRejected : BOOL;
		RequestedPackageId : DINT;
		DispositionPackageId : DINT;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_HeldId : DINT;
		v_BusySeen : BOOL;
		v_Measured : BOOL;
		v_WeightAccepted : BOOL;
		v_WeightRejected : BOOL;
		v_Pushed : BOOL;
		v_GoodPassSeen : BOOL;
		v_RejectPassSeen : BOOL;
		v_RouteConfirmed : BOOL;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_weightValid : BOOL;
		fb_edge : User_RiseEdge;
	END_VAR

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	v_weightValid := (WeightKg = WeightKg) AND (WeightKg <= 3.4028234663852886e38) AND (WeightKg >= -3.4028234663852886e38);

	IF v_state = 999 THEN
		v_resetGuard := SafetyOK AND RecipeQualified AND ScaleHealthy AND ScaleReady AND NOT ScaleBusy AND NOT ScaleDone AND PusherHome AND NOT PusherOut AND AirOK AND RejectBinLocked AND NOT RejectBinFull AND NOT PackagePresent AND NOT GoodExitPhoto AND NOT RejectPhoto AND v_weightValid;
		IF ResetCmd AND v_resetGuard THEN
			v_HeldId := 0;
			v_BusySeen := FALSE;
			v_Measured := FALSE;
			v_WeightAccepted := FALSE;
			v_WeightRejected := FALSE;
			v_Pushed := FALSE;
			v_GoodPassSeen := FALSE;
			v_RejectPassSeen := FALSE;
			v_RouteConfirmed := FALSE;
			v_error := 0;
			v_state := 0;
		END_IF;
	ELSE
		IF NOT SafetyOK THEN
			v_error := 1;
			v_state := 999;
		ELSIF StopCmd AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
			v_error := 2;
			v_state := 999;
		ELSIF NOT AutoMode AND ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91)) THEN
			v_error := 3;
			v_state := 999;
		ELSIF (CycleMs <= 0) OR (CycleMs > 100) THEN
			v_error := 4;
			v_state := 999;
		ELSIF NOT v_weightValid THEN
			v_error := 900;
			v_state := 999;
		ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND (NOT (RecipeQualified AND ScaleHealthy) OR (PackageId <> v_HeldId) OR NOT (AirOK AND RejectBinLocked AND NOT RejectBinFull)) THEN
			v_error := 5;
			v_state := 999;
		ELSIF PusherHome AND PusherOut THEN
			v_error := 6;
			v_state := 999;
		ELSIF ScaleBusy AND ScaleDone THEN
			v_error := 7;
			v_state := 999;
		ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 30) OR (v_state = 35)) AND NOT (PusherHome AND NOT PusherOut) THEN
			v_error := 8;
			v_state := 999;
		ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20)) AND (NOT PackagePresent OR GoodExitPhoto OR RejectPhoto) THEN
			v_error := 9;
			v_state := 999;
		ELSIF (v_state = 10) AND ScaleDone THEN
			v_error := 10;
			v_state := 999;
		ELSIF (v_state = 15) AND NOT ScaleBusy AND NOT ScaleDone THEN
			v_error := 11;
			v_state := 999;
		ELSIF (v_state = 15) AND ScaleDone AND (NOT ScaleReportValid OR NOT WeightStable OR (ScaleReportId <> v_HeldId)) THEN
			v_error := 12;
			v_state := 999;
		ELSIF ((v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND NOT (ScaleReady AND NOT ScaleBusy AND NOT ScaleDone) THEN
			v_error := 13;
			v_state := 999;
		ELSIF ((v_state = 30) OR (v_state = 35)) AND RejectPhoto THEN
			v_error := 14;
			v_state := 999;
		ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND GoodExitPhoto THEN
			v_error := 15;
			v_state := 999;
		ELSIF (v_state = 40) AND RejectPhoto THEN
			v_error := 16;
			v_state := 999;
		ELSIF (v_state = 45) AND (NOT PusherOut OR PusherHome) THEN
			v_error := 17;
			v_state := 999;
		ELSIF (WeightKg < 0.0) OR (WeightKg > 2.0) THEN
			v_error := 18;
			v_state := 999;
		ELSE
			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND PackagePresent AND (PackageId > 0) AND RecipeQualified AND ScaleHealthy AND ScaleReady AND NOT ScaleBusy AND NOT ScaleDone AND PusherHome AND NOT PusherOut AND AirOK AND RejectBinLocked AND NOT RejectBinFull AND NOT GoodExitPhoto AND NOT RejectPhoto THEN
						v_HeldId := PackageId;
						v_BusySeen := FALSE;
						v_Measured := FALSE;
						v_WeightAccepted := FALSE;
						v_WeightRejected := FALSE;
						v_Pushed := FALSE;
						v_GoodPassSeen := FALSE;
						v_RejectPassSeen := FALSE;
						v_RouteConfirmed := FALSE;
						v_state := 10;
					END_IF;
				10:
					IF ScaleBusy AND NOT ScaleDone THEN
						v_BusySeen := TRUE;
						v_state := 15;
					ELSIF v_elapsedMs >= 10000 THEN
						v_error := 110;
						v_state := 999;
					END_IF;
				15:
					IF ScaleDone AND NOT ScaleBusy AND ScaleReportValid AND WeightStable AND (ScaleReportId = v_HeldId) AND (WeightKg >= 0.95) AND (WeightKg <= 1.05) THEN
						v_Measured := TRUE;
						v_WeightAccepted := TRUE;
						v_state := 20;
					ELSIF ScaleDone AND NOT ScaleBusy AND ScaleReportValid AND WeightStable AND (ScaleReportId = v_HeldId) AND NOT ((WeightKg >= 0.95) AND (WeightKg <= 1.05)) THEN
						v_Measured := TRUE;
						v_WeightRejected := TRUE;
						v_state := 20;
					ELSIF v_elapsedMs >= 10000 THEN
						v_error := 115;
						v_state := 999;
					END_IF;
				20:
					IF ScaleReady AND NOT ScaleBusy AND NOT ScaleDone AND v_WeightAccepted THEN
						v_state := 30;
					ELSIF ScaleReady AND NOT ScaleBusy AND NOT ScaleDone AND v_WeightRejected THEN
						v_state := 40;
					ELSIF v_elapsedMs >= 10000 THEN
						v_error := 120;
						v_state := 999;
					END_IF;
				30:
					IF GoodExitPhoto AND NOT PackagePresent THEN
						v_GoodPassSeen := TRUE;
						v_state := 35;
					ELSIF v_elapsedMs >= 10000 THEN
						v_error := 130;
						v_state := 999;
					END_IF;
				35:
					IF NOT GoodExitPhoto AND NOT PackagePresent THEN
						v_RouteConfirmed := TRUE;
						v_state := 90;
					ELSIF v_elapsedMs >= 10000 THEN
						v_error := 135;
						v_state := 999;
					END_IF;
				40:
					IF PusherOut AND NOT PusherHome THEN
						v_Pushed := TRUE;
						v_state := 45;
					ELSIF v_elapsedMs >= 10000 THEN
						v_error := 140;
						v_state := 999;
					END_IF;
				45:
					IF RejectPhoto AND NOT PackagePresent THEN
						v_RejectPassSeen := TRUE;
						v_state := 50;
					ELSIF v_elapsedMs >= 10000 THEN
						v_error := 145;
						v_state := 999;
					END_IF;
				50:
					IF PusherHome AND NOT PusherOut AND NOT RejectPhoto AND NOT PackagePresent THEN
						v_RouteConfirmed := TRUE;
						v_state := 91;
					ELSIF v_elapsedMs >= 10000 THEN
						v_error := 150;
						v_state := 999;
					END_IF;
				90:
					IF CycleAck AND NOT WorkpiecePresent AND NOT PackagePresent THEN
						v_state := 0;
					END_IF;
				91:
					IF CycleAck AND NOT WorkpiecePresent AND NOT PackagePresent THEN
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
	IF v_state = 10 THEN
		WeighRequest := TRUE;
	ELSE
		WeighRequest := FALSE;
	END_IF;
	IF v_state = 20 THEN
		WeighAck := TRUE;
	ELSE
		WeighAck := FALSE;
	END_IF;
	IF v_state = 999 THEN
		WeighAbort := TRUE;
	ELSE
		WeighAbort := FALSE;
	END_IF;
	IF (v_state = 30) OR (v_state = 35) THEN
		GoodConveyorCmd := TRUE;
	ELSE
		GoodConveyorCmd := FALSE;
	END_IF;
	IF (v_state = 40) OR (v_state = 45) THEN
		RejectExtendCmd := TRUE;
	ELSE
		RejectExtendCmd := FALSE;
	END_IF;
	IF v_state = 999 THEN
		StopLineCmd := TRUE;
	ELSE
		StopLineCmd := FALSE;
	END_IF;
	IF v_state = 90 THEN
		PackageAccepted := TRUE;
	ELSE
		PackageAccepted := FALSE;
	END_IF;
	IF v_state = 91 THEN
		PackageRejected := TRUE;
	ELSE
		PackageRejected := FALSE;
	END_IF;
	IF (v_state = 10) OR (v_state = 15) OR (v_state = 20) THEN
		RequestedPackageId := v_HeldId;
	ELSE
		RequestedPackageId := 0;
	END_IF;
	IF (v_state = 90) OR (v_state = 91) THEN
		DispositionPackageId := v_HeldId;
	ELSE
		DispositionPackageId := 0;
	END_IF;
END_FUNCTION_BLOCK