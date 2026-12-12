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
		HoleAligned : BOOL;
		ToolHome : BOOL;
		ToolAtWork : BOOL;
		NoseClosed : BOOL;
		RivetPresent : BOOL;
		FeedReady : BOOL;
		FeedBusy : BOOL;
		FeedDone : BOOL;
		FeedAlarm : BOOL;
		RivetStock : BOOL;
		SetReady : BOOL;
		SetBusy : BOOL;
		SetDone : BOOL;
		SetAlarm : BOOL;
		PullHome : BOOL;
		MandrelBroken : BOOL;
		CurveOK : BOOL;
		VacuumReady : BOOL;
		VacuumFlow : BOOL;
		TubeClear : BOOL;
		BinFull : BOOL;
		SpentSeen : BOOL;
		ActiveProfile : DINT;
		ContactForceN : REAL;
		PeakForceN : REAL;
		SetStrokeMm : REAL;
		MeasureEnabled : BOOL;
		MeasureReady : BOOL;
		MeasureBusy : BOOL;
		MeasureDone : BOOL;
		MeasureAlarm : BOOL;
		ReferenceValid : BOOL;
		HeadPresent : BOOL;
		MeasureJob : DINT;
		StackThicknessMm : REAL;
		HeadHeightMm : REAL;
		HeadTiltDeg : REAL;
		IndexEnabled : BOOL;
		IndexReady : BOOL;
		IndexBusy : BOOL;
		IndexDone : BOOL;
		IndexAlarm : BOOL;
		IndexLocked : BOOL;
		IndexAtA : BOOL;
		IndexAtB : BOOL;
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
		ToolAdvanceCmd : BOOL;
		ToolRetractCmd : BOOL;
		FeedCmd : BOOL;
		FeedAck : BOOL;
		SetExecute : BOOL;
		SetAbort : BOOL;
		SetAck : BOOL;
		VacuumCmd : BOOL;
		QualityOK : BOOL;
		QualityNOK : BOOL;
		ProfileRequest : DINT;
		MeasureExecute : BOOL;
		MeasureAck : BOOL;
		MeasureAbort : BOOL;
		MeasureRequest : DINT;
		IndexExecute : BOOL;
		IndexAck : BOOL;
		IndexAbort : BOOL;
		IndexTarget : DINT;
		JointRequest : DINT;
	END_VAR
	VAR
		v_state : DINT := 0;
		v_elapsedMs : DINT := 0;
		v_goodCount : DINT := 0;
		v_rejectCount : DINT := 0;
		v_error : DINT := 0;
		v_loaded : BOOL := FALSE;
		v_qualified : BOOL := FALSE;
		v_rejectLatched : BOOL := FALSE;
		v_mandrelCollected : BOOL := FALSE;
		v_headQualified : BOOL := FALSE;
		v_secondJoint : BOOL := FALSE;
		v_firstJointQualified : BOOL := FALSE;
		v_secondJointQualified : BOOL := FALSE;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_faultTriggered : BOOL;
		v_faultCode : DINT;
		v_newState : DINT;
		v_transitionSet : BOOL;
		fb_edge : User_RisingEdge;
	END_VAR

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_resetGuard := (SafetyOK AND AirOK AND ToolHome AND NOT ToolAtWork AND ClampOpen AND NOT ClampClosed AND PullHome AND NOT SetBusy AND NOT SetAlarm AND NOT FeedBusy AND NOT FeedAlarm AND TubeClear AND NOT BinFull AND VacuumReady AND MeasureEnabled AND NOT MeasureAlarm AND MeasureReady AND NOT MeasureBusy AND NOT MeasureDone AND IndexEnabled AND NOT IndexAlarm AND IndexAtA AND NOT IndexAtB AND IndexReady AND NOT IndexBusy AND NOT IndexDone AND IndexLocked)
		AND (ContactForceN = ContactForceN AND ContactForceN <= 3.4028234663852886e38 AND ContactForceN >= -3.4028234663852886e38)
		AND (PeakForceN = PeakForceN AND PeakForceN <= 3.4028234663852886e38 AND PeakForceN >= -3.4028234663852886e38)
		AND (SetStrokeMm = SetStrokeMm AND SetStrokeMm <= 3.4028234663852886e38 AND SetStrokeMm >= -3.4028234663852886e38)
		AND (StackThicknessMm = StackThicknessMm AND StackThicknessMm <= 3.4028234663852886e38 AND StackThicknessMm >= -3.4028234663852886e38)
		AND (HeadHeightMm = HeadHeightMm AND HeadHeightMm <= 3.4028234663852886e38 AND HeadHeightMm >= -3.4028234663852886e38)
		AND (HeadTiltDeg = HeadTiltDeg AND HeadTiltDeg <= 3.4028234663852886e38 AND HeadTiltDeg >= -3.4028234663852886e38);

	v_faultTriggered := FALSE;
	v_faultCode := 0;

	IF v_state = 999 THEN
		IF ResetCmd AND v_resetGuard THEN
			v_loaded := FALSE;
			v_qualified := FALSE;
			v_rejectLatched := FALSE;
			v_mandrelCollected := FALSE;
			v_headQualified := FALSE;
			v_secondJoint := FALSE;
			v_firstJointQualified := FALSE;
			v_secondJointQualified := FALSE;
			v_error := 0;
			v_state := 0;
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
		ELSIF NOT (ContactForceN = ContactForceN AND ContactForceN <= 3.4028234663852886e38 AND ContactForceN >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 900;
		ELSIF NOT (PeakForceN = PeakForceN AND PeakForceN <= 3.4028234663852886e38 AND PeakForceN >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 901;
		ELSIF NOT (SetStrokeMm = SetStrokeMm AND SetStrokeMm <= 3.4028234663852886e38 AND SetStrokeMm >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 902;
		ELSIF NOT (StackThicknessMm = StackThicknessMm AND StackThicknessMm <= 3.4028234663852886e38 AND StackThicknessMm >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 903;
		ELSIF NOT (HeadHeightMm = HeadHeightMm AND HeadHeightMm <= 3.4028234663852886e38 AND HeadHeightMm >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 904;
		ELSIF NOT (HeadTiltDeg = HeadTiltDeg AND HeadTiltDeg <= 3.4028234663852886e38 AND HeadTiltDeg >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 905;
		ELSIF NOT AirOK THEN
			v_faultTriggered := TRUE;
			v_faultCode := 5;
		ELSIF ClampClosed AND ClampOpen THEN
			v_faultTriggered := TRUE;
			v_faultCode := 6;
		ELSIF ToolHome AND ToolAtWork THEN
			v_faultTriggered := TRUE;
			v_faultCode := 7;
		ELSIF FeedAlarm OR SetAlarm THEN
			v_faultTriggered := TRUE;
			v_faultCode := 8;
		ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT ClampClosed THEN
			v_faultTriggered := TRUE;
			v_faultCode := 9;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT WorkpiecePresent THEN
			v_faultTriggered := TRUE;
			v_faultCode := 10;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45)) AND NOT HoleAligned THEN
			v_faultTriggered := TRUE;
			v_faultCode := 11;
		ELSIF ((v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45)) AND (NOT RivetPresent OR NOT NoseClosed) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 12;
		ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 26)) AND NOT ToolHome THEN
			v_faultTriggered := TRUE;
			v_faultCode := 13;
		ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT ToolAtWork THEN
			v_faultTriggered := TRUE;
			v_faultCode := 14;
		ELSIF ((v_state = 45) OR (v_state = 50)) AND NOT (ContactForceN >= 80.0 AND ContactForceN <= 120.0) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 15;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND (NOT VacuumReady OR BinFull OR NOT TubeClear) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 16;
		ELSIF ((v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT VacuumFlow THEN
			v_faultTriggered := TRUE;
			v_faultCode := 17;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45)) AND SpentSeen THEN
			v_faultTriggered := TRUE;
			v_faultCode := 18;
		ELSIF (v_state = 20) AND FeedDone THEN
			v_faultTriggered := TRUE;
			v_faultCode := 19;
		ELSIF (v_state = 25) AND NOT FeedBusy AND NOT FeedDone THEN
			v_faultTriggered := TRUE;
			v_faultCode := 20;
		ELSIF (v_state = 45) AND (SetDone OR MandrelBroken) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 21;
		ELSIF (v_state = 50) AND NOT SetBusy AND NOT SetDone THEN
			v_faultTriggered := TRUE;
			v_faultCode := 22;
		ELSIF ((v_state = 45) OR (v_state = 50)) AND (SetBusy OR SetDone) AND ActiveProfile <> 1 THEN
			v_faultTriggered := TRUE;
			v_faultCode := 23;
		ELSIF ((v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND SpentSeen AND NOT MandrelBroken THEN
			v_faultTriggered := TRUE;
			v_faultCode := 24;
		ELSIF ContactForceN < 0.0 OR PeakForceN < 0.0 OR SetStrokeMm < 0.0 THEN
			v_faultTriggered := TRUE;
			v_faultCode := 25;
		ELSIF PeakForceN > 6000.0 OR SetStrokeMm > 8.0 THEN
			v_faultTriggered := TRUE;
			v_faultCode := 26;
		ELSIF (v_state = 50) AND SetDone AND NOT SetBusy AND NOT MandrelBroken THEN
			v_faultTriggered := TRUE;
			v_faultCode := 27;
		ELSIF ((v_state = 120) OR (v_state = 121) OR (v_state = 122)) AND (MeasureBusy OR MeasureDone) AND MeasureJob <> 2 THEN
			v_faultTriggered := TRUE;
			v_faultCode := 82;
		ELSIF (v_state = 120) AND MeasureDone THEN
			v_faultTriggered := TRUE;
			v_faultCode := 84;
		ELSIF (v_state = 121) AND NOT MeasureBusy AND NOT MeasureDone THEN
			v_faultTriggered := TRUE;
			v_faultCode := 86;
		ELSIF NOT MeasureEnabled OR MeasureAlarm THEN
			v_faultTriggered := TRUE;
			v_faultCode := 90;
		ELSIF MeasureBusy AND MeasureDone THEN
			v_faultTriggered := TRUE;
			v_faultCode := 91;
		ELSIF ((v_state = 120) OR (v_state = 121) OR (v_state = 122) OR (v_state = 123)) AND (NOT ToolHome OR ToolAtWork OR NOT PullHome OR SetBusy OR FeedBusy) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 92;
		ELSIF ((v_state = 120) OR (v_state = 121) OR (v_state = 122) OR (v_state = 123)) AND (NOT ClampClosed OR NOT WorkpiecePresent) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 93;
		ELSIF MeasureBusy AND NOT ((v_state = 120) OR (v_state = 121) OR (v_state = 122)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 94;
		ELSIF MeasureDone AND NOT ((v_state = 121) OR (v_state = 122)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 95;
		ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 70)) AND NOT (MeasureReady AND NOT MeasureBusy AND NOT MeasureDone) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 96;
		ELSIF StackThicknessMm < 0.0 OR HeadHeightMm < 0.0 OR HeadTiltDeg < 0.0 THEN
			v_faultTriggered := TRUE;
			v_faultCode := 97;
		ELSIF NOT IndexEnabled OR IndexAlarm THEN
			v_faultTriggered := TRUE;
			v_faultCode := 600;
		ELSIF IndexAtA AND IndexAtB THEN
			v_faultTriggered := TRUE;
			v_faultCode := 601;
		ELSIF IndexBusy AND IndexDone THEN
			v_faultTriggered := TRUE;
			v_faultCode := 602;
		ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65) OR (v_state = 66) OR (v_state = 110) OR (v_state = 111) OR (v_state = 112) OR (v_state = 113) OR (v_state = 120) OR (v_state = 121) OR (v_state = 122) OR (v_state = 123)) AND (NOT IndexLocked OR IndexBusy OR (v_secondJoint AND NOT IndexAtB) OR (NOT v_secondJoint AND NOT IndexAtA)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 603;
		ELSIF ((v_state = 67) OR (v_state = 68) OR (v_state = 69) OR (v_state = 71) OR (v_state = 72) OR (v_state = 73) OR (v_state = 74) OR (v_state = 75)) AND NOT (ToolHome AND NOT ToolAtWork AND PullHome AND NOT SetBusy AND NOT FeedBusy) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 604;
		ELSIF ((v_state = 66) OR (v_state = 67) OR (v_state = 68) OR (v_state = 69) OR (v_state = 71)) AND (NOT ClampClosed OR NOT WorkpiecePresent) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 605;
		ELSIF ((v_state = 72) OR (v_state = 73) OR (v_state = 74) OR (v_state = 75)) AND (WorkpiecePresent OR NOT ClampOpen OR ClampClosed) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 606;
		ELSIF IndexBusy AND NOT ((v_state = 68) OR (v_state = 69) OR (v_state = 71) OR (v_state = 73) OR (v_state = 74) OR (v_state = 75)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 607;
		ELSIF IndexDone AND NOT ((v_state = 69) OR (v_state = 71) OR (v_state = 74) OR (v_state = 75)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 608;
		ELSIF ((v_state = 69) OR (v_state = 74)) AND NOT IndexBusy AND NOT IndexDone THEN
			v_faultTriggered := TRUE;
			v_faultCode := 609;
		ELSIF ((v_state = 68) OR (v_state = 69) OR (v_state = 71) OR (v_state = 73) OR (v_state = 74) OR (v_state = 75)) AND NOT (SetReady AND NOT SetBusy AND NOT SetDone AND PullHome AND NOT MandrelBroken AND NOT SpentSeen AND FeedReady AND NOT FeedBusy AND NOT FeedDone AND NOT RivetPresent AND MeasureReady AND NOT MeasureBusy AND NOT MeasureDone) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 610;
		ELSIF (v_state = 69) AND IndexDone AND (NOT IndexAtB OR IndexAtA OR NOT IndexLocked) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 611;
		ELSIF (v_state = 74) AND IndexDone AND (NOT IndexAtA OR IndexAtB OR NOT IndexLocked) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 612;
		END_IF;

		IF v_faultTriggered THEN
			v_error := v_faultCode;
			v_state := 999;
		ELSE
			v_transitionSet := FALSE;
			v_newState := v_state;

			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND ClampOpen AND ToolHome AND HoleAligned AND FeedReady AND NOT FeedBusy AND NOT FeedDone AND RivetStock AND NOT RivetPresent AND VacuumReady AND TubeClear AND NOT BinFull AND SetReady AND NOT SetBusy AND NOT SetDone AND PullHome AND NOT MandrelBroken AND NOT SpentSeen AND MeasureEnabled AND NOT MeasureAlarm AND MeasureReady AND NOT MeasureBusy AND NOT MeasureDone AND IndexEnabled AND NOT IndexAlarm AND IndexAtA AND NOT IndexAtB AND IndexReady AND NOT IndexBusy AND NOT IndexDone AND IndexLocked THEN
						v_newState := 10;
						v_loaded := FALSE;
						v_qualified := FALSE;
						v_rejectLatched := FALSE;
						v_mandrelCollected := FALSE;
						v_headQualified := FALSE;
						v_secondJoint := FALSE;
						v_firstJointQualified := FALSE;
						v_secondJointQualified := FALSE;
						v_transitionSet := TRUE;
					END_IF;
				10:
					IF ClampClosed THEN
						v_newState := 20;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 110;
						v_transitionSet := TRUE;
					END_IF;
				20:
					IF FeedBusy THEN
						v_newState := 25;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 120;
						v_transitionSet := TRUE;
					END_IF;
				25:
					IF FeedDone AND NOT FeedBusy AND RivetPresent AND NoseClosed THEN
						v_newState := 26;
						v_loaded := TRUE;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 125;
						v_transitionSet := TRUE;
					END_IF;
				26:
					IF FeedReady AND NOT FeedBusy AND NOT FeedDone THEN
						v_newState := 30;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 126;
						v_transitionSet := TRUE;
					END_IF;
				30:
					IF ToolAtWork THEN
						v_newState := 40;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 130;
						v_transitionSet := TRUE;
					END_IF;
				40:
					IF ContactForceN >= 80.0 AND ContactForceN <= 120.0 AND SetReady AND NOT SetBusy AND NOT SetDone AND PullHome AND NOT MandrelBroken AND NOT SpentSeen THEN
						v_newState := 45;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 140;
						v_transitionSet := TRUE;
					END_IF;
				45:
					IF SetBusy THEN
						v_newState := 50;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 145;
						v_transitionSet := TRUE;
					END_IF;
				50:
					IF SpentSeen AND MandrelBroken AND NOT v_mandrelCollected THEN
						v_mandrelCollected := TRUE;
					ELSIF SetDone AND NOT SetBusy AND MandrelBroken AND CurveOK AND PeakForceN >= 3000.0 AND PeakForceN <= 5000.0 AND SetStrokeMm >= 3.0 AND SetStrokeMm <= 5.0 THEN
						v_newState := 55;
						v_qualified := TRUE;
						v_transitionSet := TRUE;
					ELSIF SetDone AND NOT SetBusy AND MandrelBroken THEN
						v_newState := 55;
						v_rejectLatched := TRUE;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 150;
						v_transitionSet := TRUE;
					END_IF;
				55:
					IF SpentSeen AND MandrelBroken AND NOT v_mandrelCollected THEN
						v_mandrelCollected := TRUE;
					ELSIF PullHome AND NOT SetBusy THEN
						v_newState := 60;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 155;
						v_transitionSet := TRUE;
					END_IF;
				60:
					IF SpentSeen AND MandrelBroken AND NOT v_mandrelCollected THEN
						v_mandrelCollected := TRUE;
					ELSIF v_mandrelCollected AND PullHome AND NOT SetBusy THEN
						v_newState := 65;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 160;
						v_transitionSet := TRUE;
					END_IF;
				65:
					IF ToolHome THEN
						v_newState := 120;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 165;
						v_transitionSet := TRUE;
					END_IF;
				70:
					IF ClampOpen AND v_loaded AND v_qualified AND v_mandrelCollected AND NOT v_rejectLatched AND v_headQualified AND v_firstJointQualified AND v_secondJointQualified THEN
						v_newState := 90;
						v_transitionSet := TRUE;
					ELSIF ClampOpen THEN
						v_newState := 91;
						v_rejectLatched := TRUE;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 170;
						v_transitionSet := TRUE;
					END_IF;
				90:
					IF CycleAck AND NOT WorkpiecePresent THEN
						v_newState := 72;
						v_transitionSet := TRUE;
					END_IF;
				91:
					IF CycleAck AND NOT WorkpiecePresent THEN
						v_newState := 72;
						v_transitionSet := TRUE;
					END_IF;
				120:
					IF MeasureBusy THEN
						v_newState := 121;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 220;
						v_transitionSet := TRUE;
					END_IF;
				121:
					IF MeasureDone AND NOT MeasureBusy AND ReferenceValid AND HeadPresent AND HeadHeightMm >= 1.2 AND HeadHeightMm <= 1.6 AND HeadTiltDeg >= 0.0 AND HeadTiltDeg <= 1.0 THEN
						v_newState := 122;
						v_headQualified := TRUE;
						v_transitionSet := TRUE;
					ELSIF MeasureDone AND NOT MeasureBusy THEN
						v_newState := 122;
						v_rejectLatched := TRUE;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 221;
						v_transitionSet := TRUE;
					END_IF;
				122:
					IF MeasureReady AND NOT MeasureBusy AND NOT MeasureDone THEN
						v_newState := 123;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 222;
						v_transitionSet := TRUE;
					END_IF;
				123:
					IF v_rejectLatched THEN
						v_newState := 66;
						v_transitionSet := TRUE;
					ELSIF v_headQualified THEN
						v_newState := 66;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 223;
						v_transitionSet := TRUE;
					END_IF;
				66:
					IF v_rejectLatched THEN
						v_newState := 70;
						v_transitionSet := TRUE;
					ELSIF NOT v_secondJoint AND v_qualified AND NOT v_rejectLatched AND v_headQualified THEN
						v_newState := 67;
						v_firstJointQualified := TRUE;
						v_transitionSet := TRUE;
					ELSIF v_secondJoint AND v_qualified AND NOT v_rejectLatched AND v_headQualified THEN
						v_newState := 70;
						v_secondJointQualified := TRUE;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 166;
						v_transitionSet := TRUE;
					END_IF;
				67:
					IF SetReady AND NOT SetBusy AND NOT SetDone AND PullHome AND NOT MandrelBroken AND NOT SpentSeen AND FeedReady AND NOT FeedBusy AND NOT FeedDone AND NOT RivetPresent AND MeasureReady AND NOT MeasureBusy AND NOT MeasureDone THEN
						v_newState := 68;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 167;
						v_transitionSet := TRUE;
					END_IF;
				68:
					IF IndexBusy THEN
						v_newState := 69;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 168;
						v_transitionSet := TRUE;
					END_IF;
				69:
					IF IndexDone AND NOT IndexBusy AND IndexAtB AND NOT IndexAtA AND IndexLocked THEN
						v_newState := 71;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 169;
						v_transitionSet := TRUE;
					END_IF;
				71:
					IF IndexReady AND NOT IndexBusy AND NOT IndexDone AND IndexLocked AND IndexAtB AND NOT IndexAtA THEN
						v_newState := 20;
						v_secondJoint := TRUE;
						v_loaded := FALSE;
						v_qualified := FALSE;
						v_mandrelCollected := FALSE;
						v_headQualified := FALSE;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 171;
						v_transitionSet := TRUE;
					END_IF;
				72:
					IF SetReady AND NOT SetBusy AND NOT SetDone AND PullHome AND NOT MandrelBroken AND NOT SpentSeen AND FeedReady AND NOT FeedBusy AND NOT FeedDone AND NOT RivetPresent AND MeasureReady AND NOT MeasureBusy AND NOT MeasureDone THEN
						v_newState := 73;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 172;
						v_transitionSet := TRUE;
					END_IF;
				73:
					IF IndexBusy THEN
						v_newState := 74;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 173;
						v_transitionSet := TRUE;
					END_IF;
				74:
					IF IndexDone AND NOT IndexBusy AND IndexAtA AND NOT IndexAtB AND IndexLocked THEN
						v_newState := 75;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 174;
						v_transitionSet := TRUE;
					END_IF;
				75:
					IF IndexReady AND NOT IndexBusy AND NOT IndexDone AND IndexLocked AND IndexAtA AND NOT IndexAtB THEN
						v_newState := 0;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 3000 THEN
						v_newState := 999;
						v_error := 175;
						v_transitionSet := TRUE;
					END_IF;
			END_CASE;

			IF v_transitionSet THEN
				v_state := v_newState;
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
	ClampCloseCmd := (((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) OR ((v_state = 120) OR (v_state = 121) OR (v_state = 122) OR (v_state = 123))) OR ((v_state = 66) OR (v_state = 67) OR (v_state = 68) OR (v_state = 69) OR (v_state = 71));
	ClampOpenCmd := (v_state = 70) AND ToolHome AND PullHome AND NOT SetBusy AND v_mandrelCollected;
	ToolAdvanceCmd := (v_state = 30);
	ToolRetractCmd := (v_state = 65) AND PullHome AND NOT SetBusy AND v_mandrelCollected;
	FeedCmd := (v_state = 20) AND ToolHome AND PullHome;
	FeedAck := (v_state = 26) OR (CycleAck AND ((v_state = 0) OR (v_state = 90) OR (v_state = 91)));
	SetExecute := (v_state = 45);
	SetAbort := (v_state = 999);
	SetAck := (CycleAck AND ((v_state = 0) OR (v_state = 90) OR (v_state = 91)) AND PullHome AND NOT SetBusy) OR (((v_state = 67) OR (v_state = 72)) AND PullHome AND NOT SetBusy);
	VacuumCmd := (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 999);
	QualityOK := (v_state = 90);
	QualityNOK := (v_state = 91);
	IF (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) THEN
		ProfileRequest := 1;
	ELSE
		ProfileRequest := 0;
	END_IF;
	MeasureExecute := (v_state = 120) AND ToolHome AND PullHome AND NOT SetBusy AND NOT FeedBusy AND ClampClosed;
	MeasureAck := (v_state = 122);
	MeasureAbort := (v_state = 999);
	IF (v_state = 110) OR (v_state = 111) OR (v_state = 112) OR (v_state = 113) THEN
		MeasureRequest := 1;
	ELSIF (v_state = 120) OR (v_state = 121) OR (v_state = 122) OR (v_state = 123) THEN
		MeasureRequest := 2;
	ELSE
		MeasureRequest := 0;
	END_IF;
	IndexExecute := ((v_state = 68) OR (v_state = 73)) AND ToolHome AND NOT ToolAtWork AND PullHome AND NOT SetBusy AND NOT FeedBusy AND SetReady AND NOT SetBusy AND NOT SetDone AND PullHome AND NOT MandrelBroken AND NOT SpentSeen AND FeedReady AND NOT FeedBusy AND NOT FeedDone AND NOT RivetPresent AND MeasureReady AND NOT MeasureBusy AND NOT MeasureDone;
	IndexAck := (v_state = 71) OR (v_state = 75);
	IndexAbort := (v_state = 999);
	IF (v_state = 68) OR (v_state = 69) OR (v_state = 71) THEN
		IndexTarget := 2;
	ELSIF (v_state = 73) OR (v_state = 74) OR (v_state = 75) THEN
		IndexTarget := 1;
	ELSE
		IndexTarget := 0;
	END_IF;
	IF v_secondJoint THEN
		JointRequest := 2;
	ELSE
		JointRequest := 1;
	END_IF;
END_FUNCTION_BLOCK