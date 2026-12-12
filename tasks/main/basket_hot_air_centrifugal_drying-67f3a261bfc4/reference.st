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
		ClampOpen : BOOL;
		ClampClosed : BOOL;
		LidClosed : BOOL;
		BasketLocated : BOOL;
		BasketQualified : BOOL;
		LoadBalanced : BOOL;
		PartsCompatible : BOOL;
		DrainOpenVerified : BOOL;
		ExhaustOK : BOOL;
		SafeUnlockPermission : BOOL;
		DriveReady : BOOL;
		DriveAlarm : BOOL;
		FanReady : BOOL;
		HeaterReady : BOOL;
		HeaterOff : BOOL;
		RotorStopped : BOOL;
		UnitReady : BOOL;
		UnitBusy : BOOL;
		UnitDone : BOOL;
		UnitAlarm : BOOL;
		RecordComplete : BOOL;
		CoverageComplete : BOOL;
		RecordAccepted : BOOL;
		RotorRpm : REAL;
		AirM3s : REAL;
		PartTempC : REAL;
		RecordDurationSec : REAL;
		RecordMinTempC : REAL;
		RecordMaxTempC : REAL;
		RecordMinRpm : REAL;
		RecordMaxRpm : REAL;
		LoadCount : DINT;
		ResultRecipe : DINT;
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
		FanRunRequest : BOOL;
		SpinPermit : BOOL;
		HeatPermit : BOOL;
		HeaterOffRequest : BOOL;
		RotorStopRequest : BOOL;
		UnitExecute : BOOL;
		UnitAck : BOOL;
		UnitAbort : BOOL;
		QualityOK : BOOL;
		QualityNOK : BOOL;
		Quarantine : BOOL;
		UnloadPermit : BOOL;
		RequestedRecipe : DINT;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_retained : BOOL;
		v_airEstablished : BOOL;
		v_started : BOOL;
		v_spinSeen : BOOL;
		v_heatSeen : BOOL;
		v_finished : BOOL;
		v_heaterOffSeen : BOOL;
		v_coolStoppedSeen : BOOL;
		v_recordSeen : BOOL;
		v_processGood : BOOL;
		v_recordCleared : BOOL;
		v_fanStoppedSeen : BOOL;
		v_rejectLatched : BOOL;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_faultFound : BOOL;
		v_faultCode : DINT;
		v_transitioned : BOOL;
		v_newState : DINT;
		fb_edge : User_RisingEdge;
	END_VAR

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_faultFound := FALSE;
	v_faultCode := 0;

	IF v_state = 999 THEN
		v_resetGuard := (SafetyOK AND DriveReady AND NOT DriveAlarm AND FanReady AND HeaterReady AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND HeaterOff AND PartTempC <= 40.0 AND RotorStopped AND RotorRpm <= 1.0 AND AirM3s <= 0.005 AND UnitReady AND NOT UnitBusy AND NOT UnitDone) AND (RotorRpm = RotorRpm AND RotorRpm <= 3.4028234663852886e38 AND RotorRpm >= -3.4028234663852886e38) AND (AirM3s = AirM3s AND AirM3s <= 3.4028234663852886e38 AND AirM3s >= -3.4028234663852886e38) AND (PartTempC = PartTempC AND PartTempC <= 3.4028234663852886e38 AND PartTempC >= -3.4028234663852886e38) AND (RecordDurationSec = RecordDurationSec AND RecordDurationSec <= 3.4028234663852886e38 AND RecordDurationSec >= -3.4028234663852886e38) AND (RecordMinTempC = RecordMinTempC AND RecordMinTempC <= 3.4028234663852886e38 AND RecordMinTempC >= -3.4028234663852886e38) AND (RecordMaxTempC = RecordMaxTempC AND RecordMaxTempC <= 3.4028234663852886e38 AND RecordMaxTempC >= -3.4028234663852886e38) AND (RecordMinRpm = RecordMinRpm AND RecordMinRpm <= 3.4028234663852886e38 AND RecordMinRpm >= -3.4028234663852886e38) AND (RecordMaxRpm = RecordMaxRpm AND RecordMaxRpm <= 3.4028234663852886e38 AND RecordMaxRpm >= -3.4028234663852886e38);
		IF ResetCmd AND v_resetGuard THEN
			v_retained := FALSE;
			v_airEstablished := FALSE;
			v_started := FALSE;
			v_spinSeen := FALSE;
			v_heatSeen := FALSE;
			v_finished := FALSE;
			v_heaterOffSeen := FALSE;
			v_coolStoppedSeen := FALSE;
			v_recordSeen := FALSE;
			v_processGood := FALSE;
			v_recordCleared := FALSE;
			v_fanStoppedSeen := FALSE;
			v_rejectLatched := FALSE;
			v_error := 0;
			v_state := 0;
			v_transitioned := TRUE;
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
		ELSIF NOT (RotorRpm = RotorRpm AND RotorRpm <= 3.4028234663852886e38 AND RotorRpm >= -3.4028234663852886e38) THEN
			v_faultFound := TRUE;
			v_faultCode := 900;
		ELSIF NOT (AirM3s = AirM3s AND AirM3s <= 3.4028234663852886e38 AND AirM3s >= -3.4028234663852886e38) THEN
			v_faultFound := TRUE;
			v_faultCode := 901;
		ELSIF NOT (PartTempC = PartTempC AND PartTempC <= 3.4028234663852886e38 AND PartTempC >= -3.4028234663852886e38) THEN
			v_faultFound := TRUE;
			v_faultCode := 902;
		ELSIF NOT (RecordDurationSec = RecordDurationSec AND RecordDurationSec <= 3.4028234663852886e38 AND RecordDurationSec >= -3.4028234663852886e38) THEN
			v_faultFound := TRUE;
			v_faultCode := 903;
		ELSIF NOT (RecordMinTempC = RecordMinTempC AND RecordMinTempC <= 3.4028234663852886e38 AND RecordMinTempC >= -3.4028234663852886e38) THEN
			v_faultFound := TRUE;
			v_faultCode := 904;
		ELSIF NOT (RecordMaxTempC = RecordMaxTempC AND RecordMaxTempC <= 3.4028234663852886e38 AND RecordMaxTempC >= -3.4028234663852886e38) THEN
			v_faultFound := TRUE;
			v_faultCode := 905;
		ELSIF NOT (RecordMinRpm = RecordMinRpm AND RecordMinRpm <= 3.4028234663852886e38 AND RecordMinRpm >= -3.4028234663852886e38) THEN
			v_faultFound := TRUE;
			v_faultCode := 906;
		ELSIF NOT (RecordMaxRpm = RecordMaxRpm AND RecordMaxRpm <= 3.4028234663852886e38 AND RecordMaxRpm >= -3.4028234663852886e38) THEN
			v_faultFound := TRUE;
			v_faultCode := 907;
		ELSIF (NOT DriveReady) OR DriveAlarm OR (NOT FanReady) OR (NOT HeaterReady) OR UnitAlarm THEN
			v_faultFound := TRUE;
			v_faultCode := 5;
		ELSIF (ClampOpen AND ClampClosed) OR (UnitBusy AND UnitDone) THEN
			v_faultFound := TRUE;
			v_faultCode := 6;
		ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND (NOT WorkpiecePresent OR NOT (LidClosed AND BasketLocated AND BasketQualified AND LoadBalanced AND PartsCompatible AND DrainOpenVerified AND ExhaustOK AND LoadCount = 10)) THEN
			v_faultFound := TRUE;
			v_faultCode := 7;
		ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
			v_faultFound := TRUE;
			v_faultCode := 8;
		ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND NOT (AirM3s >= 0.08 AND AirM3s <= 0.12) THEN
			v_faultFound := TRUE;
			v_faultCode := 9;
		ELSIF ((v_state = 28) OR (v_state = 30)) AND NOT (NOT RotorStopped AND RotorRpm >= 800.0 AND RotorRpm <= 1000.0) THEN
			v_faultFound := TRUE;
			v_faultCode := 10;
		ELSIF (v_state = 30) AND NOT (NOT HeaterOff AND PartTempC >= 80.0 AND PartTempC <= 90.0) THEN
			v_faultFound := TRUE;
			v_faultCode := 11;
		ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT (RotorStopped AND RotorRpm <= 1.0) THEN
			v_faultFound := TRUE;
			v_faultCode := 12;
		ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT HeaterOff THEN
			v_faultFound := TRUE;
			v_faultCode := 13;
		ELSIF ((v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND PartTempC > 40.0 THEN
			v_faultFound := TRUE;
			v_faultCode := 14;
		ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20)) AND UnitDone THEN
			v_faultFound := TRUE;
			v_faultCode := 15;
		ELSIF ((v_state = 25) OR (v_state = 28) OR (v_state = 30)) AND NOT (UnitBusy OR UnitDone) THEN
			v_faultFound := TRUE;
			v_faultCode := 16;
		ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45)) AND (NOT UnitDone OR UnitBusy) THEN
			v_faultFound := TRUE;
			v_faultCode := 17;
		ELSIF (v_state = 45) AND (NOT RecordComplete OR NOT CoverageComplete OR ResultRecipe <> 95 OR RecordMinTempC > RecordMaxTempC OR RecordMinRpm > RecordMaxRpm) THEN
			v_faultFound := TRUE;
			v_faultCode := 18;
		ELSIF (RotorRpm > 1100.0) OR (PartTempC > 95.0) THEN
			v_faultFound := TRUE;
			v_faultCode := 19;
		ELSIF (RotorRpm < 0.0) OR (AirM3s < 0.0) OR (AirM3s > 0.2) OR (PartTempC < 0.0) OR (RecordDurationSec < 0.0) OR (RecordDurationSec > 1000.0) OR (RecordMinTempC < 0.0) OR (RecordMaxTempC > 150.0) OR (RecordMinRpm < 0.0) OR (RecordMaxRpm > 2000.0) OR (LoadCount < 0) OR (LoadCount > 20) THEN
			v_faultFound := TRUE;
			v_faultCode := 20;
		END_IF;

		IF v_faultFound THEN
			v_error := v_faultCode;
			v_state := 999;
			v_transitioned := TRUE;
		ELSE
			v_transitioned := FALSE;
			v_newState := v_state;
			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND LidClosed AND BasketLocated AND BasketQualified AND LoadBalanced AND PartsCompatible AND DrainOpenVerified AND ExhaustOK AND LoadCount = 10 AND HeaterOff AND PartTempC <= 40.0 AND RotorStopped AND RotorRpm <= 1.0 AND AirM3s <= 0.005 AND UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
						v_newState := 10;
						v_retained := FALSE;
						v_airEstablished := FALSE;
						v_started := FALSE;
						v_spinSeen := FALSE;
						v_heatSeen := FALSE;
						v_finished := FALSE;
						v_heaterOffSeen := FALSE;
						v_coolStoppedSeen := FALSE;
						v_recordSeen := FALSE;
						v_processGood := FALSE;
						v_recordCleared := FALSE;
						v_fanStoppedSeen := FALSE;
						v_rejectLatched := FALSE;
						v_transitioned := TRUE;
					END_IF;
				10:
					IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
						v_newState := 15;
						v_retained := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 110;
						v_transitioned := TRUE;
					END_IF;
				15:
					IF AirM3s >= 0.08 AND AirM3s <= 0.12 THEN
						v_newState := 20;
						v_airEstablished := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 115;
						v_transitioned := TRUE;
					END_IF;
				20:
					IF UnitBusy THEN
						v_newState := 25;
						v_started := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 120;
						v_transitioned := TRUE;
					END_IF;
				25:
					IF NOT RotorStopped AND RotorRpm >= 800.0 AND RotorRpm <= 1000.0 THEN
						v_newState := 28;
						v_spinSeen := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 125;
						v_transitioned := TRUE;
					END_IF;
				28:
					IF NOT HeaterOff AND PartTempC >= 80.0 AND PartTempC <= 90.0 THEN
						v_newState := 30;
						v_heatSeen := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 15000 THEN
						v_newState := 999;
						v_error := 128;
						v_transitioned := TRUE;
					END_IF;
				30:
					IF UnitDone AND NOT UnitBusy THEN
						v_newState := 35;
						v_finished := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 70000 THEN
						v_newState := 999;
						v_error := 130;
						v_transitioned := TRUE;
					END_IF;
				35:
					IF HeaterOff THEN
						v_newState := 40;
						v_heaterOffSeen := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 135;
						v_transitioned := TRUE;
					END_IF;
				40:
					IF HeaterOff AND PartTempC <= 40.0 AND RotorStopped AND RotorRpm <= 1.0 THEN
						v_newState := 45;
						v_coolStoppedSeen := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 15000 THEN
						v_newState := 999;
						v_error := 140;
						v_transitioned := TRUE;
					END_IF;
				45:
					IF RecordAccepted AND RecordDurationSec >= 60.0 AND RecordDurationSec <= 70.0 AND RecordMinTempC >= 80.0 AND RecordMaxTempC <= 90.0 AND RecordMinRpm >= 800.0 AND RecordMaxRpm <= 1000.0 THEN
						v_newState := 50;
						v_recordSeen := TRUE;
						v_processGood := TRUE;
						v_transitioned := TRUE;
					ELSIF TRUE THEN
						v_newState := 50;
						v_recordSeen := TRUE;
						v_rejectLatched := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 145;
						v_transitioned := TRUE;
					END_IF;
				50:
					IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
						v_newState := 55;
						v_recordCleared := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 150;
						v_transitioned := TRUE;
					END_IF;
				55:
					IF AirM3s <= 0.005 THEN
						v_newState := 60;
						v_fanStoppedSeen := TRUE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 155;
						v_transitioned := TRUE;
					END_IF;
				60:
					IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
						v_newState := 91;
						v_retained := FALSE;
						v_transitioned := TRUE;
					ELSIF ClampOpen AND NOT ClampClosed AND v_processGood AND NOT v_rejectLatched THEN
						v_newState := 90;
						v_retained := FALSE;
						v_transitioned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_newState := 999;
						v_error := 160;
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
	ClampCloseCmd := ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 10)) OR ((v_state = 999) AND v_retained AND NOT ClampOpen);
	ClampOpenCmd := (v_state = 60) AND HeaterOff AND PartTempC <= 40.0 AND RotorStopped AND RotorRpm <= 1.0 AND AirM3s <= 0.005 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND LidClosed AND BasketLocated AND BasketQualified AND LoadBalanced AND PartsCompatible AND DrainOpenVerified AND ExhaustOK AND LoadCount = 10 AND SafeUnlockPermission;
	FanRunRequest := (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 28) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50);
	SpinPermit := ((v_state = 25) OR (v_state = 28) OR (v_state = 30)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND LidClosed AND BasketLocated AND BasketQualified AND LoadBalanced AND PartsCompatible AND DrainOpenVerified AND ExhaustOK AND LoadCount = 10 AND AirM3s >= 0.08 AND AirM3s <= 0.12;
	HeatPermit := ((v_state = 28) OR (v_state = 30)) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND LidClosed AND BasketLocated AND BasketQualified AND LoadBalanced AND PartsCompatible AND DrainOpenVerified AND ExhaustOK AND LoadCount = 10 AND AirM3s >= 0.08 AND AirM3s <= 0.12 AND NOT RotorStopped AND RotorRpm >= 800.0 AND RotorRpm <= 1000.0 AND PartTempC <= 90.0;
	HeaterOffRequest := ((v_state <> 28) AND (v_state <> 30));
	RotorStopRequest := ((v_state <> 25) AND (v_state <> 28) AND (v_state <> 30));
	UnitExecute := (v_state = 20) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND LidClosed AND BasketLocated AND BasketQualified AND LoadBalanced AND PartsCompatible AND DrainOpenVerified AND ExhaustOK AND LoadCount = 10 AND AirM3s >= 0.08 AND AirM3s <= 0.12 AND HeaterOff AND PartTempC <= 40.0 AND RotorStopped AND RotorRpm <= 1.0 AND UnitReady AND NOT UnitBusy AND NOT UnitDone;
	UnitAck := (v_state = 50);
	UnitAbort := (v_state = 999);
	RequestedRecipe := 95;
	QualityOK := (v_state = 90);
	QualityNOK := (v_state = 91);
	Quarantine := v_rejectLatched OR ((v_state = 999) AND v_started);
	UnloadPermit := ((v_state = 90) OR (v_state = 91)) AND ClampOpen AND NOT ClampClosed AND HeaterOff AND PartTempC <= 40.0 AND RotorStopped AND RotorRpm <= 1.0 AND AirM3s <= 0.005 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SafeUnlockPermission;

END_FUNCTION_BLOCK