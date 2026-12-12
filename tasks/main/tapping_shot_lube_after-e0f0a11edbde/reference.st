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
		AirOK : BOOL;
		ClampClosed : BOOL;
		ClampOpen : BOOL;
		TapReady : BOOL;
		TapBusy : BOOL;
		TapDone : BOOL;
		ToolHome : BOOL;
		TapAlarm : BOOL;
		TorqueNm : REAL;
		TapStopped : BOOL;
		CheckEnabled : BOOL;
		CheckBusy : BOOL;
		CheckDone : BOOL;
		CheckClear : BOOL;
		CheckAlarm : BOOL;
		ToolLengthMm : REAL;
		OilNozzleHome : BOOL;
		OilNozzleAtTap : BOOL;
		DoseEnabled : BOOL;
		DoseBusy : BOOL;
		DoseDone : BOOL;
		DoseAlarm : BOOL;
		TankOK : BOOL;
		SprayStopped : BOOL;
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
		ClampCloseCmd : BOOL;
		ClampOpenCmd : BOOL;
		TapExecute : BOOL;
		TapAbort : BOOL;
		PitchMmCmd : REAL;
		SpeedRpmCmd : REAL;
		FeedMmMinCmd : REAL;
		TapAck : BOOL;
		CheckExecute : BOOL;
		CheckAck : BOOL;
		CheckAbort : BOOL;
		QualityOK : BOOL;
		QualityNOK : BOOL;
		OilNozzleExtendCmd : BOOL;
		OilNozzleRetractCmd : BOOL;
		DoseExecute : BOOL;
		DoseAck : BOOL;
		DoseAbort : BOOL;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_startEdge : BOOL;
		v_machined : BOOL;
		v_rejectLatched : BOOL;
		v_postChecked : BOOL;
		v_lubed : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_torqueValid : BOOL;
		v_toolLenValid : BOOL;
		v_deliveredValid : BOOL;
		fb_edge : User_RiseEdge;
	END_VAR

	v_startEdge := FALSE;
	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	IF v_state = 999 THEN
		v_resetGuard := SafetyOK AND AirOK AND ToolHome AND NOT TapBusy AND NOT TapAlarm AND ClampOpen AND NOT ClampClosed AND NOT TapDone AND TapReady AND TapStopped AND CheckEnabled AND NOT CheckAlarm AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND OilNozzleHome AND NOT OilNozzleAtTap AND NOT DoseBusy AND NOT DoseDone AND SprayStopped AND DoseEnabled AND NOT DoseAlarm AND TankOK;
		v_torqueValid := (TorqueNm = TorqueNm) AND (TorqueNm <= 3.4028234663852886e38) AND (TorqueNm >= -3.4028234663852886e38);
		v_toolLenValid := (ToolLengthMm = ToolLengthMm) AND (ToolLengthMm <= 3.4028234663852886e38) AND (ToolLengthMm >= -3.4028234663852886e38);
		v_deliveredValid := (DeliveredMl = DeliveredMl) AND (DeliveredMl <= 3.4028234663852886e38) AND (DeliveredMl >= -3.4028234663852886e38);
		v_resetGuard := v_resetGuard AND v_torqueValid AND v_toolLenValid AND v_deliveredValid;

		IF ResetCmd AND v_resetGuard THEN
			v_machined := FALSE;
			v_rejectLatched := FALSE;
			v_postChecked := FALSE;
			v_lubed := FALSE;
			v_state := 0;
			v_error := 0;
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
		ELSIF NOT ((TorqueNm = TorqueNm) AND (TorqueNm <= 3.4028234663852886e38) AND (TorqueNm >= -3.4028234663852886e38)) THEN
			v_state := 999;
			v_error := 900;
		ELSIF NOT ((ToolLengthMm = ToolLengthMm) AND (ToolLengthMm <= 3.4028234663852886e38) AND (ToolLengthMm >= -3.4028234663852886e38)) THEN
			v_state := 999;
			v_error := 901;
		ELSIF NOT ((DeliveredMl = DeliveredMl) AND (DeliveredMl <= 3.4028234663852886e38) AND (DeliveredMl >= -3.4028234663852886e38)) THEN
			v_state := 999;
			v_error := 902;
		ELSIF NOT AirOK THEN
			v_state := 999;
			v_error := 5;
		ELSIF ClampClosed AND ClampOpen THEN
			v_state := 999;
			v_error := 6;
		ELSIF TapAlarm THEN
			v_state := 999;
			v_error := 20;
		ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND NOT ClampClosed THEN
			v_state := 999;
			v_error := 21;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND NOT WorkpiecePresent THEN
			v_state := 999;
			v_error := 22;
		ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40)) AND (TorqueNm > 8.0) THEN
			v_state := 999;
			v_error := 23;
		ELSIF (v_state = 20) AND TapDone AND NOT TapBusy THEN
			v_state := 999;
			v_error := 24;
		ELSIF (v_state = 30) AND NOT TapBusy AND NOT TapDone THEN
			v_state := 999;
			v_error := 25;
		ELSIF NOT CheckEnabled OR CheckAlarm THEN
			v_state := 999;
			v_error := 400;
		ELSIF CheckBusy AND CheckDone THEN
			v_state := 999;
			v_error := 401;
		ELSIF (v_state = 211) AND NOT CheckBusy AND NOT CheckDone THEN
			v_state := 999;
			v_error := 402;
		ELSIF CheckBusy AND NOT ((v_state = 210) OR (v_state = 211) OR (v_state = 212)) THEN
			v_state := 999;
			v_error := 403;
		ELSIF CheckDone AND NOT ((v_state = 211) OR (v_state = 212)) THEN
			v_state := 999;
			v_error := 404;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 90) OR (v_state = 91) OR (v_state = 213)) AND (NOT CheckClear OR CheckBusy) THEN
			v_state := 999;
			v_error := 405;
		ELSIF ((v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213) OR (v_state = 10) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50)) AND (NOT ToolHome OR NOT TapStopped OR TapBusy) THEN
			v_state := 999;
			v_error := 406;
		ELSIF ((v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND NOT ClampClosed THEN
			v_state := 999;
			v_error := 407;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213)) AND NOT WorkpiecePresent THEN
			v_state := 999;
			v_error := 408;
		ELSIF ToolLengthMm < 0.0 THEN
			v_state := 999;
			v_error := 409;
		ELSIF TapBusy AND TapDone THEN
			v_state := 999;
			v_error := 410;
		ELSIF TapBusy AND NOT ((v_state = 20) OR (v_state = 30)) THEN
			v_state := 999;
			v_error := 411;
		ELSIF TapDone AND NOT ((v_state = 30) OR (v_state = 40) OR (v_state = 41)) THEN
			v_state := 999;
			v_error := 412;
		ELSIF NOT DoseEnabled OR DoseAlarm OR NOT TankOK THEN
			v_state := 999;
			v_error := 430;
		ELSIF (OilNozzleHome AND OilNozzleAtTap) OR (DoseBusy AND DoseDone) THEN
			v_state := 999;
			v_error := 431;
		ELSIF ((v_state = 220) OR (v_state = 221) OR (v_state = 222) OR (v_state = 223) OR (v_state = 224) OR (v_state = 225)) AND (NOT ToolHome OR NOT TapStopped OR TapBusy OR TapDone OR NOT ClampClosed OR NOT WorkpiecePresent OR NOT CheckClear OR CheckBusy OR CheckDone) THEN
			v_state := 999;
			v_error := 432;
		ELSIF ((v_state = 221) OR (v_state = 222) OR (v_state = 223)) AND NOT OilNozzleAtTap THEN
			v_state := 999;
			v_error := 433;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 50) OR (v_state = 90) OR (v_state = 91) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213) OR (v_state = 225)) AND NOT (OilNozzleHome AND NOT OilNozzleAtTap AND NOT DoseBusy AND NOT DoseDone AND SprayStopped) THEN
			v_state := 999;
			v_error := 434;
		ELSIF DoseBusy AND NOT ((v_state = 221) OR (v_state = 222) OR (v_state = 223)) THEN
			v_state := 999;
			v_error := 435;
		ELSIF DoseDone AND NOT ((v_state = 222) OR (v_state = 223)) THEN
			v_state := 999;
			v_error := 436;
		ELSIF (v_state = 222) AND NOT DoseBusy AND NOT DoseDone THEN
			v_state := 999;
			v_error := 437;
		ELSIF DeliveredMl < 0.0 THEN
			v_state := 999;
			v_error := 438;
		ELSE
			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolHome AND TapReady AND NOT TapBusy AND NOT TapDone AND NOT TapAlarm AND TapStopped AND CheckEnabled AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND NOT CheckAlarm AND OilNozzleHome AND NOT OilNozzleAtTap AND NOT DoseBusy AND NOT DoseDone AND SprayStopped AND DoseEnabled AND NOT DoseAlarm AND TankOK THEN
						v_state := 10;
						v_machined := FALSE;
						v_rejectLatched := FALSE;
						v_postChecked := FALSE;
						v_lubed := FALSE;
					END_IF;
				10:
					IF ClampClosed AND WorkpiecePresent THEN
						v_state := 220;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 110;
					END_IF;
				20:
					IF TapBusy THEN
						v_state := 30;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 120;
					END_IF;
				30:
					IF TapDone AND NOT TapBusy THEN
						v_state := 40;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 130;
					END_IF;
				40:
					IF ToolHome AND TapStopped THEN
						v_state := 41;
						v_machined := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 140;
					END_IF;
				50:
					IF ClampOpen AND v_rejectLatched THEN
						v_state := 91;
					ELSIF ClampOpen AND v_machined AND NOT v_rejectLatched THEN
						v_state := 90;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 150;
					END_IF;
				90:
					IF CycleAck AND NOT WorkpiecePresent THEN
						v_state := 0;
					END_IF;
				210:
					IF CheckBusy THEN
						v_state := 211;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 310;
					END_IF;
				211:
					IF CheckDone AND NOT CheckBusy AND (ToolLengthMm >= 59.8) AND (ToolLengthMm <= 60.2) THEN
						v_state := 212;
						v_postChecked := TRUE;
					ELSIF CheckDone AND NOT CheckBusy THEN
						v_state := 212;
						v_rejectLatched := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 311;
					END_IF;
				212:
					IF NOT CheckDone AND NOT CheckBusy AND CheckClear THEN
						v_state := 213;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 312;
					END_IF;
				213:
					IF v_rejectLatched THEN
						v_state := 50;
					ELSIF v_postChecked THEN
						v_state := 50;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 313;
					END_IF;
				41:
					IF NOT TapBusy AND NOT TapDone AND TapReady THEN
						v_state := 42;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 141;
					END_IF;
				42:
					IF v_machined THEN
						v_state := 210;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 142;
					END_IF;
				91:
					IF CycleAck AND NOT WorkpiecePresent THEN
						v_state := 0;
					END_IF;
				220:
					IF OilNozzleAtTap THEN
						v_state := 221;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 320;
					END_IF;
				221:
					IF DoseBusy THEN
						v_state := 222;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 321;
					END_IF;
				222:
					IF DoseDone AND NOT DoseBusy AND (DeliveredMl >= 0.02) AND (DeliveredMl <= 0.03) THEN
						v_state := 223;
						v_lubed := TRUE;
					ELSIF DoseDone AND NOT DoseBusy THEN
						v_state := 223;
						v_rejectLatched := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 322;
					END_IF;
				223:
					IF NOT DoseBusy AND NOT DoseDone AND SprayStopped THEN
						v_state := 224;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 323;
					END_IF;
				224:
					IF OilNozzleHome AND NOT OilNozzleAtTap THEN
						v_state := 225;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 324;
					END_IF;
				225:
					IF v_rejectLatched THEN
						v_state := 50;
					ELSIF v_lubed THEN
						v_state := 20;
					ELSIF v_elapsedMs >= 3000 THEN
						v_state := 999;
						v_error := 325;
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
	IF ((v_state = 10) OR (v_state = 20) OR (v_state = 30) OR (v_state = 40) OR (v_state = 41) OR (v_state = 42) OR (v_state = 210) OR (v_state = 211) OR (v_state = 212) OR (v_state = 213) OR (v_state = 220) OR (v_state = 221) OR (v_state = 222) OR (v_state = 223) OR (v_state = 224) OR (v_state = 225)) THEN
		ClampCloseCmd := TRUE;
	ELSE
		ClampCloseCmd := FALSE;
	END_IF;
	IF (v_state = 50) AND ToolHome AND TapStopped AND NOT TapBusy AND NOT TapDone AND CheckClear AND NOT CheckBusy AND NOT CheckDone AND OilNozzleHome AND NOT OilNozzleAtTap AND NOT DoseBusy AND NOT DoseDone AND SprayStopped THEN
		ClampOpenCmd := TRUE;
	ELSE
		ClampOpenCmd := FALSE;
	END_IF;
	IF v_state = 20 THEN
		TapExecute := TRUE;
	ELSE
		TapExecute := FALSE;
	END_IF;
	IF v_state = 999 THEN
		TapAbort := TRUE;
	ELSE
		TapAbort := FALSE;
	END_IF;
	PitchMmCmd := 1.0;
	IF (v_state = 20) OR (v_state = 30) OR (v_state = 40) THEN
		SpeedRpmCmd := 300.0;
	ELSE
		SpeedRpmCmd := 0.0;
	END_IF;
	IF (v_state = 20) OR (v_state = 30) OR (v_state = 40) THEN
		FeedMmMinCmd := 300.0;
	ELSE
		FeedMmMinCmd := 0.0;
	END_IF;
	IF v_state = 41 THEN
		TapAck := TRUE;
	ELSE
		TapAck := FALSE;
	END_IF;
	IF (v_state = 210) AND ToolHome AND TapStopped AND NOT TapBusy AND NOT TapDone AND ClampClosed AND WorkpiecePresent AND OilNozzleHome AND NOT OilNozzleAtTap AND NOT DoseBusy AND NOT DoseDone AND SprayStopped THEN
		CheckExecute := TRUE;
	ELSE
		CheckExecute := FALSE;
	END_IF;
	IF v_state = 212 THEN
		CheckAck := TRUE;
	ELSE
		CheckAck := FALSE;
	END_IF;
	IF v_state = 999 THEN
		CheckAbort := TRUE;
	ELSE
		CheckAbort := FALSE;
	END_IF;
	IF v_state = 90 THEN
		QualityOK := TRUE;
	ELSE
		QualityOK := FALSE;
	END_IF;
	IF v_state = 91 THEN
		QualityNOK := TRUE;
	ELSE
		QualityNOK := FALSE;
	END_IF;
	IF (v_state = 220) AND ToolHome AND TapStopped AND NOT TapBusy AND NOT TapDone AND ClampClosed AND WorkpiecePresent AND CheckClear AND NOT CheckBusy AND NOT CheckDone THEN
		OilNozzleExtendCmd := TRUE;
	ELSE
		OilNozzleExtendCmd := FALSE;
	END_IF;
	IF (v_state = 221) AND OilNozzleAtTap AND ToolHome AND TapStopped AND NOT TapBusy AND NOT TapDone AND ClampClosed AND WorkpiecePresent AND CheckClear AND NOT CheckBusy AND NOT CheckDone THEN
		DoseExecute := TRUE;
	ELSE
		DoseExecute := FALSE;
	END_IF;
	IF v_state = 223 THEN
		DoseAck := TRUE;
	ELSE
		DoseAck := FALSE;
	END_IF;
	IF v_state = 999 THEN
		DoseAbort := TRUE;
	ELSE
		DoseAbort := FALSE;
	END_IF;
	IF (v_state = 224) AND NOT DoseBusy AND NOT DoseDone AND SprayStopped AND ToolHome AND TapStopped AND NOT TapBusy AND NOT TapDone AND ClampClosed AND WorkpiecePresent AND CheckClear AND NOT CheckBusy AND NOT CheckDone THEN
		OilNozzleRetractCmd := TRUE;
	ELSE
		OilNozzleRetractCmd := FALSE;
	END_IF;
END_FUNCTION_BLOCK