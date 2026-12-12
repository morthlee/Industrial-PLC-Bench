FUNCTION_BLOCK User_RiseEdge
	VAR_INPUT
		clk : BOOL;
	END_VAR
	VAR_OUTPUT
		q : BOOL;
	END_VAR
	VAR
		v_prev : BOOL := FALSE;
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
		AtPick : BOOL;
		AtReceiver : BOOL;
		ZTop : BOOL;
		ZBottom : BOOL;
		ScrewAtPick : BOOL;
		ScrewOnNozzle : BOOL;
		ReceiverOpen : BOOL;
		ReceiverClosed : BOOL;
		ScrewAtReceiver : BOOL;
		PresenterAlarm : BOOL;
		VacuumKPa : REAL;
	END_VAR
	VAR_OUTPUT
		StateCode : DINT;
		Busy : BOOL;
		CycleDone : BOOL;
		Fault : BOOL;
		FaultCode : DINT;
		GoodCount : DINT;
		RejectCount : DINT;
		PresenterEnable : BOOL;
		LowerCmd : BOOL;
		RaiseCmd : BOOL;
		ToReceiverCmd : BOOL;
		ToPickCmd : BOOL;
		VacuumCmd : BOOL;
		ReceiverCloseCmd : BOOL;
		ScrewReady : BOOL;
	END_VAR
	VAR
		v_state : DINT := 0;
		v_elapsedMs : DINT := 0;
		v_goodCount : DINT := 0;
		v_rejectCount : DINT := 0;
		v_error : DINT := 0;
		v_holding : BOOL := FALSE;
		v_handedOver : BOOL := FALSE;
		v_startEdge : BOOL;
		v_oldState : DINT;
		fb_edge : User_RiseEdge;
	END_VAR

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	IF v_state = 999 THEN
		IF ResetCmd AND (SafetyOK AND AirOK AND NOT PresenterAlarm AND AtPick AND NOT AtReceiver AND ZTop AND NOT ZBottom AND NOT ScrewOnNozzle AND ReceiverOpen AND NOT ReceiverClosed AND NOT ScrewAtReceiver) AND (VacuumKPa = VacuumKPa AND VacuumKPa <= 3.4028234663852886e38 AND VacuumKPa >= -3.4028234663852886e38) THEN
			v_holding := FALSE;
			v_handedOver := FALSE;
			v_state := 0;
			v_error := 0;
		END_IF;
	ELSIF NOT SafetyOK THEN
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
	ELSIF NOT (VacuumKPa = VacuumKPa AND VacuumKPa <= 3.4028234663852886e38 AND VacuumKPa >= -3.4028234663852886e38) THEN
		v_state := 999;
		v_error := 900;
	ELSIF (NOT AirOK) OR PresenterAlarm THEN
		v_state := 999;
		v_error := 5;
	ELSIF ((AtPick AND AtReceiver) OR (ZTop AND ZBottom) OR (ReceiverOpen AND ReceiverClosed)) THEN
		v_state := 999;
		v_error := 10;
	ELSIF (VacuumKPa < -100.0) OR (VacuumKPa > 5.0) THEN
		v_state := 999;
		v_error := 11;
	ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND NOT AtPick THEN
		v_state := 999;
		v_error := 12;
	ELSIF ((v_state = 60) OR (v_state = 70) OR (v_state = 80) OR (v_state = 100)) AND NOT AtReceiver THEN
		v_state := 999;
		v_error := 13;
	ELSIF ((v_state = 50) OR (v_state = 110)) AND NOT ZTop THEN
		v_state := 999;
		v_error := 14;
	ELSIF ((v_state = 30) OR (v_state = 70) OR (v_state = 80)) AND NOT ZBottom THEN
		v_state := 999;
		v_error := 15;
	ELSIF ((v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND ((NOT ScrewOnNozzle) OR (VacuumKPa > -50.0)) THEN
		v_state := 999;
		v_error := 16;
	ELSIF ((v_state = 50) OR (v_state = 60)) AND NOT ReceiverOpen THEN
		v_state := 999;
		v_error := 17;
	ELSIF ((v_state = 80) OR (v_state = 100) OR (v_state = 110) OR (v_state = 90)) AND ((NOT ReceiverClosed) OR (NOT ScrewAtReceiver)) THEN
		v_state := 999;
		v_error := 18;
	ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND NOT WorkpiecePresent THEN
		v_state := 999;
		v_error := 19;
	ELSIF (v_state = 20) AND NOT ScrewAtPick THEN
		v_state := 999;
		v_error := 20;
	ELSE
		CASE v_state OF
			0:
				IF AutoMode AND v_startEdge AND WorkpiecePresent AND AtPick AND ZTop AND NOT ScrewOnNozzle AND ReceiverOpen AND NOT ScrewAtReceiver THEN
					v_state := 10;
					v_holding := FALSE;
					v_handedOver := FALSE;
				END_IF;
			10:
				IF ScrewAtPick THEN
					v_state := 20;
				ELSIF v_elapsedMs >= 3000 THEN
					v_state := 999;
					v_error := 110;
				END_IF;
			20:
				IF ZBottom THEN
					v_state := 30;
				ELSIF v_elapsedMs >= 3000 THEN
					v_state := 999;
					v_error := 120;
				END_IF;
			30:
				IF (VacuumKPa <= -50.0) AND ScrewOnNozzle THEN
					v_state := 40;
					v_holding := TRUE;
				ELSIF v_elapsedMs >= 3000 THEN
					v_state := 999;
					v_error := 130;
				END_IF;
			40:
				IF ZTop AND NOT ScrewAtPick THEN
					v_state := 50;
				ELSIF v_elapsedMs >= 3000 THEN
					v_state := 999;
					v_error := 140;
				END_IF;
			50:
				IF AtReceiver THEN
					v_state := 60;
				ELSIF v_elapsedMs >= 3000 THEN
					v_state := 999;
					v_error := 150;
				END_IF;
			60:
				IF ZBottom AND ScrewAtReceiver THEN
					v_state := 70;
				ELSIF v_elapsedMs >= 3000 THEN
					v_state := 999;
					v_error := 160;
				END_IF;
			70:
				IF ReceiverClosed AND ScrewAtReceiver THEN
					v_state := 80;
					v_holding := FALSE;
					v_handedOver := TRUE;
				ELSIF v_elapsedMs >= 3000 THEN
					v_state := 999;
					v_error := 170;
				END_IF;
			80:
				IF (NOT ScrewOnNozzle) AND (VacuumKPa > -10.0) THEN
					v_state := 100;
				ELSIF v_elapsedMs >= 3000 THEN
					v_state := 999;
					v_error := 180;
				END_IF;
			100:
				IF ZTop THEN
					v_state := 110;
				ELSIF v_elapsedMs >= 3000 THEN
					v_state := 999;
					v_error := 200;
				END_IF;
			110:
				IF AtPick AND v_handedOver THEN
					v_state := 90;
				ELSIF v_elapsedMs >= 3000 THEN
					v_state := 999;
					v_error := 210;
				END_IF;
			90:
				IF CycleAck THEN
					v_state := 0;
				END_IF;
		END_CASE;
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
	PresenterEnable := (v_state = 10) AND AtPick AND ZTop AND NOT ScrewOnNozzle;
	LowerCmd := ((v_state = 20) OR (v_state = 60)) AND (AtPick OR AtReceiver);
	RaiseCmd := (v_state = 40) OR (v_state = 100);
	ToReceiverCmd := (v_state = 50) AND ZTop;
	ToPickCmd := (v_state = 110) AND ZTop;
	VacuumCmd := v_holding OR (v_state = 30);
	ReceiverCloseCmd := (v_state = 70) OR (v_state = 80) OR (v_state = 100) OR (v_state = 110) OR (v_state = 90);
	ScrewReady := (v_state = 90);

END_FUNCTION_BLOCK