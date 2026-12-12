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
		SheetLocated : BOOL;
		MaterialQualified : BOOL;
		ToolingQualified : BOOL;
		PunchDieAligned : BOOL;
		StripperQualified : BOOL;
		GuardLocked : BOOL;
		BinDocked : BOOL;
		BinIdentityOK : BOOL;
		CollectorReady : BOOL;
		CollectorAlarm : BOOL;
		DriveReady : BOOL;
		DriveAlarm : BOOL;
		PunchHome : BOOL;
		PunchStopped : BOOL;
		PunchAtBottom : BOOL;
		PunchTipClear : BOOL;
		BreakthroughVerified : BOOL;
		StripperUp : BOOL;
		StripperDown : BOOL;
		StripperLoadValid : BOOL;
		ChuteClear : BOOL;
		HandlingPermission : BOOL;
		UnitReady : BOOL;
		UnitBusy : BOOL;
		UnitDone : BOOL;
		UnitAlarm : BOOL;
		RecordComplete : BOOL;
		RecordAccepted : BOOL;
		StrokeCoverageComplete : BOOL;
		StripCoverageComplete : BOOL;
		ThicknessMm : REAL;
		TotalDieClearanceMm : REAL;
		PunchPositionMm : REAL;
		PunchForceKN : REAL;
		ExtractionM3min : REAL;
		RecordPeakForceKN : REAL;
		RecordBottomMm : REAL;
		SlugCount : DINT;
		RecordStrokeCount : DINT;
		ResultRecipe : DINT;
		InspectReady : BOOL;
		InspectBusy : BOOL;
		InspectDone : BOOL;
		InspectAlarm : BOOL;
		InspectHandlerHome : BOOL;
		InspectMethodQualified : BOOL;
		InspectCalibrationValid : BOOL;
		InspectGuardLocked : BOOL;
		PartAtTransferNest : BOOL;
		InspectFixtureClamped : BOOL;
		InspectRecordComplete : BOOL;
		SamePartVerified : BOOL;
		SheetClean : BOOL;
		DatumFrameValid : BOOL;
		HoleContourComplete : BOOL;
		ExitBurrCoverageComplete : BOOL;
		ExitFaceVerified : BOOL;
		InspectRecipe : DINT;
		MeasuredSides : DINT;
		UniqueSides : DINT;
		HoleMinMm : REAL;
		HoleMaxMm : REAL;
		DatumXErrorMm : REAL;
		DatumYErrorMm : REAL;
		MaxExitBurrMm : REAL;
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
		StripperDownCmd : BOOL;
		StripperUpCmd : BOOL;
		CollectorRun : BOOL;
		PunchDownPermit : BOOL;
		PunchReturnPermit : BOOL;
		PunchStopRequest : BOOL;
		UnitExecute : BOOL;
		UnitAck : BOOL;
		UnitAbort : BOOL;
		QualityOK : BOOL;
		QualityNOK : BOOL;
		Quarantine : BOOL;
		UnloadPermit : BOOL;
		RequestedRecipe : DINT;
		InspectExecute : BOOL;
		InspectAck : BOOL;
		InspectAbort : BOOL;
		InspectRequestedRecipe : DINT;
	END_VAR
	VAR
		v_state : DINT := 0;
		v_elapsedMs : DINT := 0;
		v_goodCount : DINT := 0;
		v_rejectCount : DINT := 0;
		v_error : DINT := 0;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_inspectIdle : BOOL;
		v_realMax : REAL := 3.4028234663852886e38;
		v_realMin : REAL := -3.4028234663852886e38;
		v_retained : BOOL := FALSE;
		v_stripped : BOOL := FALSE;
		v_extractionSeen : BOOL := FALSE;
		v_started : BOOL := FALSE;
		v_pierced : BOOL := FALSE;
		v_returned : BOOL := FALSE;
		v_slugAccounted : BOOL := FALSE;
		v_recordSeen : BOOL := FALSE;
		v_processGood : BOOL := FALSE;
		v_recordCleared : BOOL := FALSE;
		v_stripperReleased : BOOL := FALSE;
		v_extractionStopped : BOOL := FALSE;
		v_rejectLatched : BOOL := FALSE;
		v_inspectStarted : BOOL := FALSE;
		v_inspectSeen : BOOL := FALSE;
		v_inspectGood : BOOL := FALSE;
		v_inspectCleared : BOOL := FALSE;
		v_inspectReturned : BOOL := FALSE;
		fb_edge : User_RisingEdge;
	END_VAR

	v_realMax := 3.4028234663852886e38;
	v_realMin := -3.4028234663852886e38;

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	v_resetGuard := (SafetyOK AND DriveReady AND NOT DriveAlarm AND CollectorReady AND NOT CollectorAlarm AND NOT UnitAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND PunchHome AND PunchStopped AND NOT PunchAtBottom AND PunchTipClear AND PunchPositionMm <= 0.01 AND PunchForceKN <= 0.5 AND StripperUp AND NOT StripperDown AND ExtractionM3min <= 0.005 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHandlerHome AND PartAtTransferNest AND NOT InspectFixtureClamped AND NOT InspectAlarm)
		AND (ThicknessMm = ThicknessMm AND ThicknessMm <= v_realMax AND ThicknessMm >= v_realMin)
		AND (TotalDieClearanceMm = TotalDieClearanceMm AND TotalDieClearanceMm <= v_realMax AND TotalDieClearanceMm >= v_realMin)
		AND (PunchPositionMm = PunchPositionMm AND PunchPositionMm <= v_realMax AND PunchPositionMm >= v_realMin)
		AND (PunchForceKN = PunchForceKN AND PunchForceKN <= v_realMax AND PunchForceKN >= v_realMin)
		AND (ExtractionM3min = ExtractionM3min AND ExtractionM3min <= v_realMax AND ExtractionM3min >= v_realMin)
		AND (RecordPeakForceKN = RecordPeakForceKN AND RecordPeakForceKN <= v_realMax AND RecordPeakForceKN >= v_realMin)
		AND (RecordBottomMm = RecordBottomMm AND RecordBottomMm <= v_realMax AND RecordBottomMm >= v_realMin)
		AND (HoleMinMm = HoleMinMm AND HoleMinMm <= v_realMax AND HoleMinMm >= v_realMin)
		AND (HoleMaxMm = HoleMaxMm AND HoleMaxMm <= v_realMax AND HoleMaxMm >= v_realMin)
		AND (DatumXErrorMm = DatumXErrorMm AND DatumXErrorMm <= v_realMax AND DatumXErrorMm >= v_realMin)
		AND (DatumYErrorMm = DatumYErrorMm AND DatumYErrorMm <= v_realMax AND DatumYErrorMm >= v_realMin)
		AND (MaxExitBurrMm = MaxExitBurrMm AND MaxExitBurrMm <= v_realMax AND MaxExitBurrMm >= v_realMin);

	v_inspectIdle := InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHandlerHome AND PartAtTransferNest AND NOT InspectFixtureClamped;

	IF v_state = 999 THEN
		IF ResetCmd AND v_resetGuard THEN
			v_retained := FALSE;
			v_stripped := FALSE;
			v_extractionSeen := FALSE;
			v_started := FALSE;
			v_pierced := FALSE;
			v_returned := FALSE;
			v_slugAccounted := FALSE;
			v_recordSeen := FALSE;
			v_processGood := FALSE;
			v_recordCleared := FALSE;
			v_stripperReleased := FALSE;
			v_extractionStopped := FALSE;
			v_rejectLatched := FALSE;
			v_inspectStarted := FALSE;
			v_inspectSeen := FALSE;
			v_inspectGood := FALSE;
			v_inspectCleared := FALSE;
			v_inspectReturned := FALSE;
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
	ELSIF NOT (ThicknessMm = ThicknessMm AND ThicknessMm <= v_realMax AND ThicknessMm >= v_realMin) THEN
		v_state := 999;
		v_error := 900;
	ELSIF NOT (TotalDieClearanceMm = TotalDieClearanceMm AND TotalDieClearanceMm <= v_realMax AND TotalDieClearanceMm >= v_realMin) THEN
		v_state := 999;
		v_error := 901;
	ELSIF NOT (PunchPositionMm = PunchPositionMm AND PunchPositionMm <= v_realMax AND PunchPositionMm >= v_realMin) THEN
		v_state := 999;
		v_error := 902;
	ELSIF NOT (PunchForceKN = PunchForceKN AND PunchForceKN <= v_realMax AND PunchForceKN >= v_realMin) THEN
		v_state := 999;
		v_error := 903;
	ELSIF NOT (ExtractionM3min = ExtractionM3min AND ExtractionM3min <= v_realMax AND ExtractionM3min >= v_realMin) THEN
		v_state := 999;
		v_error := 904;
	ELSIF NOT (RecordPeakForceKN = RecordPeakForceKN AND RecordPeakForceKN <= v_realMax AND RecordPeakForceKN >= v_realMin) THEN
		v_state := 999;
		v_error := 905;
	ELSIF NOT (RecordBottomMm = RecordBottomMm AND RecordBottomMm <= v_realMax AND RecordBottomMm >= v_realMin) THEN
		v_state := 999;
		v_error := 906;
	ELSIF NOT (HoleMinMm = HoleMinMm AND HoleMinMm <= v_realMax AND HoleMinMm >= v_realMin) THEN
		v_state := 999;
		v_error := 907;
	ELSIF NOT (HoleMaxMm = HoleMaxMm AND HoleMaxMm <= v_realMax AND HoleMaxMm >= v_realMin) THEN
		v_state := 999;
		v_error := 908;
	ELSIF NOT (DatumXErrorMm = DatumXErrorMm AND DatumXErrorMm <= v_realMax AND DatumXErrorMm >= v_realMin) THEN
		v_state := 999;
		v_error := 909;
	ELSIF NOT (DatumYErrorMm = DatumYErrorMm AND DatumYErrorMm <= v_realMax AND DatumYErrorMm >= v_realMin) THEN
		v_state := 999;
		v_error := 910;
	ELSIF NOT (MaxExitBurrMm = MaxExitBurrMm AND MaxExitBurrMm <= v_realMax AND MaxExitBurrMm >= v_realMin) THEN
		v_state := 999;
		v_error := 911;
	ELSIF (NOT DriveReady) OR DriveAlarm OR (NOT CollectorReady) OR CollectorAlarm OR UnitAlarm THEN
		v_state := 999;
		v_error := 5;
	ELSIF (ClampOpen AND ClampClosed) OR (StripperUp AND StripperDown) OR (PunchHome AND PunchAtBottom) OR (UnitBusy AND UnitDone) THEN
		v_state := 999;
		v_error := 6;
	ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND (NOT WorkpiecePresent OR NOT (SheetLocated AND MaterialQualified AND ToolingQualified AND PunchDieAligned AND StripperQualified AND GuardLocked AND BinDocked AND BinIdentityOK)) THEN
		v_state := 999;
		v_error := 7;
	ELSIF ((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60)) AND NOT (WorkpiecePresent AND ClampClosed AND NOT ClampOpen) THEN
		v_state := 999;
		v_error := 8;
	ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) AND NOT (StripperDown AND NOT StripperUp AND StripperLoadValid) THEN
		v_state := 999;
		v_error := 9;
	ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND NOT (ExtractionM3min >= 0.1 AND ExtractionM3min <= 0.2) THEN
		v_state := 999;
		v_error := 10;
	ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT (PunchHome AND PunchStopped AND NOT PunchAtBottom AND PunchTipClear AND PunchPositionMm <= 0.01 AND PunchForceKN <= 0.5) THEN
		v_state := 999;
		v_error := 11;
	ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25)) AND UnitDone THEN
		v_state := 999;
		v_error := 12;
	ELSIF (v_state = 30) AND NOT (UnitBusy OR UnitDone) THEN
		v_state := 999;
		v_error := 13;
	ELSIF ((v_state = 35) OR (v_state = 40) OR (v_state = 45)) AND (NOT UnitDone OR UnitBusy) THEN
		v_state := 999;
		v_error := 14;
	ELSIF (v_state = 45) AND (NOT RecordComplete OR NOT StrokeCoverageComplete OR NOT StripCoverageComplete OR RecordStrokeCount <> 1 OR ResultRecipe <> 99) THEN
		v_state := 999;
		v_error := 15;
	ELSIF ((v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 65)) AND NOT (SlugCount = 1 AND ChuteClear) THEN
		v_state := 999;
		v_error := 16;
	ELSIF ((v_state = 60) OR (v_state = 65)) AND NOT (StripperUp AND NOT StripperDown) THEN
		v_state := 999;
		v_error := 17;
	ELSIF (PunchForceKN > 30.0) OR (PunchPositionMm > 7.0) OR (SlugCount > 1) THEN
		v_state := 999;
		v_error := 18;
	ELSIF (ThicknessMm < 0.0) OR (ThicknessMm > 10.0) OR (TotalDieClearanceMm < 0.0) OR (TotalDieClearanceMm > 2.0) OR (PunchPositionMm < 0.0) OR (PunchForceKN < 0.0) OR (ExtractionM3min < 0.0) OR (ExtractionM3min > 1.0) OR (RecordPeakForceKN < 0.0) OR (RecordPeakForceKN > 100.0) OR (RecordBottomMm < 0.0) OR (RecordBottomMm > 20.0) OR (SlugCount < 0) OR (RecordStrokeCount < 0) OR (RecordStrokeCount > 10) THEN
		v_state := 999;
		v_error := 19;
	ELSIF InspectAlarm THEN
		v_state := 999;
		v_error := 801;
	ELSIF InspectBusy AND InspectDone THEN
		v_state := 999;
		v_error := 802;
	ELSIF InspectDone AND ((v_state <> 205) AND (v_state <> 210)) THEN
		v_state := 999;
		v_error := 803;
	ELSIF (v_state = 205) AND (NOT (InspectBusy OR InspectDone) OR NOT InspectFixtureClamped) THEN
		v_state := 999;
		v_error := 804;
	ELSIF InspectDone AND (NOT InspectRecordComplete OR InspectRecipe <> 100 OR NOT SamePartVerified OR MeasuredSides <> 2 OR UniqueSides <> 2) THEN
		v_state := 999;
		v_error := 805;
	ELSIF InspectDone AND (NOT HoleContourComplete OR NOT ExitBurrCoverageComplete OR NOT ExitFaceVerified) THEN
		v_state := 999;
		v_error := 806;
	ELSIF ((v_state = 200) OR (v_state = 205) OR (v_state = 210) OR (v_state = 220)) AND (NOT WorkpiecePresent OR NOT (ClampOpen AND NOT ClampClosed AND PunchHome AND PunchStopped AND NOT PunchAtBottom AND PunchTipClear AND PunchPositionMm <= 0.01 AND PunchForceKN <= 0.5 AND StripperUp AND NOT StripperDown AND ExtractionM3min <= 0.005 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SlugCount = 1 AND ChuteClear) OR NOT (InspectMethodQualified AND InspectCalibrationValid AND InspectGuardLocked AND SheetClean AND DatumFrameValid)) THEN
		v_state := 999;
		v_error := 807;
	ELSIF ((v_state <> 200) AND (v_state <> 205) AND (v_state <> 210) AND (v_state <> 220) AND (v_state <> 999)) AND NOT v_inspectIdle THEN
		v_state := 999;
		v_error := 808;
	ELSIF ((HoleMinMm < 0.0) OR (HoleMaxMm > 30.0) OR (HoleMinMm > HoleMaxMm) OR (DatumXErrorMm < -5.0) OR (DatumXErrorMm > 5.0) OR (DatumYErrorMm < -5.0) OR (DatumYErrorMm > 5.0) OR (MaxExitBurrMm < 0.0) OR (MaxExitBurrMm > 5.0)) OR (MeasuredSides < 0) OR (MeasuredSides > 4) OR (UniqueSides < 0) OR (UniqueSides > 4) THEN
		v_state := 999;
		v_error := 809;
	ELSE
		CASE v_state OF
			0:
				IF AutoMode AND v_startEdge AND WorkpiecePresent AND SheetLocated AND MaterialQualified AND ToolingQualified AND PunchDieAligned AND StripperQualified AND GuardLocked AND BinDocked AND BinIdentityOK AND ThicknessMm >= 1.9 AND ThicknessMm <= 2.1 AND TotalDieClearanceMm >= 0.24 AND TotalDieClearanceMm <= 0.36 AND ClampOpen AND NOT ClampClosed AND PunchHome AND PunchStopped AND NOT PunchAtBottom AND PunchTipClear AND PunchPositionMm <= 0.01 AND PunchForceKN <= 0.5 AND StripperUp AND NOT StripperDown AND ExtractionM3min <= 0.005 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SlugCount = 0 AND ChuteClear AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHandlerHome AND PartAtTransferNest AND NOT InspectFixtureClamped AND InspectMethodQualified AND InspectCalibrationValid AND InspectGuardLocked AND SheetClean AND DatumFrameValid THEN
					v_state := 10;
					v_retained := FALSE;
					v_stripped := FALSE;
					v_extractionSeen := FALSE;
					v_started := FALSE;
					v_pierced := FALSE;
					v_returned := FALSE;
					v_slugAccounted := FALSE;
					v_recordSeen := FALSE;
					v_processGood := FALSE;
					v_recordCleared := FALSE;
					v_stripperReleased := FALSE;
					v_extractionStopped := FALSE;
					v_rejectLatched := FALSE;
					v_inspectStarted := FALSE;
					v_inspectSeen := FALSE;
					v_inspectGood := FALSE;
					v_inspectCleared := FALSE;
					v_inspectReturned := FALSE;
				END_IF;
			10:
				IF WorkpiecePresent AND ClampClosed AND NOT ClampOpen THEN
					v_state := 15;
					v_retained := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 110;
				END_IF;
			15:
				IF StripperDown AND NOT StripperUp AND StripperLoadValid THEN
					v_state := 20;
					v_stripped := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 115;
				END_IF;
			20:
				IF ExtractionM3min >= 0.1 AND ExtractionM3min <= 0.2 THEN
					v_state := 25;
					v_extractionSeen := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 120;
				END_IF;
			25:
				IF UnitBusy THEN
					v_state := 30;
					v_started := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 125;
				END_IF;
			30:
				IF UnitDone AND NOT UnitBusy AND PunchAtBottom AND PunchStopped AND NOT PunchHome AND NOT PunchTipClear AND BreakthroughVerified AND PunchPositionMm >= 6.0 AND PunchPositionMm <= 6.5 THEN
					v_state := 35;
					v_pierced := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 130;
				END_IF;
			35:
				IF PunchHome AND PunchStopped AND NOT PunchAtBottom AND PunchTipClear AND PunchPositionMm <= 0.01 AND PunchForceKN <= 0.5 THEN
					v_state := 40;
					v_returned := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 135;
				END_IF;
			40:
				IF SlugCount = 1 AND ChuteClear THEN
					v_state := 45;
					v_slugAccounted := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 140;
				END_IF;
			45:
				IF RecordAccepted AND RecordPeakForceKN >= 15.0 AND RecordPeakForceKN <= 25.0 AND RecordBottomMm >= 6.0 AND RecordBottomMm <= 6.5 THEN
					v_state := 50;
					v_recordSeen := TRUE;
					v_processGood := TRUE;
				ELSIF TRUE THEN
					v_state := 50;
					v_recordSeen := TRUE;
					v_rejectLatched := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 145;
				END_IF;
			50:
				IF UnitReady AND NOT UnitBusy AND NOT UnitDone THEN
					v_state := 55;
					v_recordCleared := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 150;
				END_IF;
			55:
				IF StripperUp AND NOT StripperDown THEN
					v_state := 60;
					v_stripperReleased := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 155;
				END_IF;
			60:
				IF ExtractionM3min <= 0.005 THEN
					v_state := 65;
					v_extractionStopped := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 160;
				END_IF;
			65:
				IF ClampOpen AND NOT ClampClosed AND v_rejectLatched THEN
					v_state := 91;
					v_retained := FALSE;
				ELSIF ClampOpen AND NOT ClampClosed AND v_processGood AND NOT v_rejectLatched THEN
					v_state := 200;
					v_retained := FALSE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 165;
				END_IF;
			90:
				IF CycleAck AND NOT WorkpiecePresent THEN
					v_state := 0;
				END_IF;
			91:
				IF CycleAck AND NOT WorkpiecePresent THEN
					v_state := 0;
				END_IF;
			200:
				IF InspectBusy AND InspectFixtureClamped THEN
					v_state := 205;
					v_inspectStarted := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 300;
				END_IF;
			205:
				IF InspectDone AND NOT InspectBusy AND HoleMinMm >= 9.95 AND HoleMaxMm <= 10.05 AND DatumXErrorMm >= -0.1 AND DatumXErrorMm <= 0.1 AND DatumYErrorMm >= -0.1 AND DatumYErrorMm <= 0.1 AND MaxExitBurrMm <= 0.05 THEN
					v_state := 210;
					v_inspectSeen := TRUE;
					v_inspectGood := TRUE;
				ELSIF InspectDone AND NOT InspectBusy THEN
					v_state := 210;
					v_inspectSeen := TRUE;
					v_rejectLatched := TRUE;
				ELSIF v_elapsedMs >= 10000 THEN
					v_state := 999;
					v_error := 305;
				END_IF;
			210:
				IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
					v_state := 220;
					v_inspectCleared := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 310;
				END_IF;
			220:
				IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHandlerHome AND PartAtTransferNest AND NOT InspectFixtureClamped AND v_rejectLatched THEN
					v_state := 91;
					v_inspectReturned := TRUE;
				ELSIF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHandlerHome AND PartAtTransferNest AND NOT InspectFixtureClamped AND v_inspectGood AND NOT v_rejectLatched THEN
					v_state := 90;
					v_inspectReturned := TRUE;
				ELSIF v_elapsedMs >= 5000 THEN
					v_state := 999;
					v_error := 320;
				END_IF;
		END_CASE;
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
	ClampCloseCmd := (((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55) OR (v_state = 60) OR (v_state = 10)) OR ((v_state = 999) AND v_retained AND NOT ClampOpen)) AND v_inspectIdle;
	ClampOpenCmd := ((v_state = 65) AND PunchHome AND PunchStopped AND NOT PunchAtBottom AND PunchTipClear AND PunchPositionMm <= 0.01 AND PunchForceKN <= 0.5 AND StripperUp AND NOT StripperDown AND ExtractionM3min <= 0.005 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SlugCount = 1 AND ChuteClear AND HandlingPermission) AND v_inspectIdle;
	StripperDownCmd := (((v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50)) OR ((v_state = 999) AND v_retained AND StripperDown AND NOT PunchTipClear)) AND v_inspectIdle;
	StripperUpCmd := ((v_state = 55) AND PunchHome AND PunchStopped AND NOT PunchAtBottom AND PunchTipClear AND PunchPositionMm <= 0.01 AND PunchForceKN <= 0.5 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SlugCount = 1 AND ChuteClear) AND v_inspectIdle;
	CollectorRun := ((v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 35) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 55)) AND v_inspectIdle;
	PunchDownPermit := ((v_state = 30) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND StripperDown AND NOT StripperUp AND StripperLoadValid AND SheetLocated AND MaterialQualified AND ToolingQualified AND PunchDieAligned AND StripperQualified AND GuardLocked AND BinDocked AND BinIdentityOK AND ExtractionM3min >= 0.1 AND ExtractionM3min <= 0.2 AND UnitBusy AND NOT UnitDone) AND v_inspectIdle;
	PunchReturnPermit := ((v_state = 35) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND StripperDown AND NOT StripperUp AND StripperLoadValid AND SheetLocated AND MaterialQualified AND ToolingQualified AND PunchDieAligned AND StripperQualified AND GuardLocked AND BinDocked AND BinIdentityOK AND ExtractionM3min >= 0.1 AND ExtractionM3min <= 0.2 AND UnitDone AND NOT UnitBusy) AND v_inspectIdle;
	PunchStopRequest := ((v_state <> 30) AND (v_state <> 35));
	UnitExecute := ((v_state = 25) AND WorkpiecePresent AND ClampClosed AND NOT ClampOpen AND StripperDown AND NOT StripperUp AND StripperLoadValid AND SheetLocated AND MaterialQualified AND ToolingQualified AND PunchDieAligned AND StripperQualified AND GuardLocked AND BinDocked AND BinIdentityOK AND ThicknessMm >= 1.9 AND ThicknessMm <= 2.1 AND TotalDieClearanceMm >= 0.24 AND TotalDieClearanceMm <= 0.36 AND PunchHome AND PunchStopped AND NOT PunchAtBottom AND PunchTipClear AND PunchPositionMm <= 0.01 AND PunchForceKN <= 0.5 AND ExtractionM3min >= 0.1 AND ExtractionM3min <= 0.2 AND UnitReady AND NOT UnitBusy AND NOT UnitDone) AND v_inspectIdle;
	UnitAck := (v_state = 50);
	UnitAbort := (v_state = 999);
	RequestedRecipe := 99;
	QualityOK := (v_state = 90);
	QualityNOK := (v_state = 91);
	Quarantine := v_rejectLatched OR ((v_state = 999) AND v_started);
	UnloadPermit := (((v_state = 90) OR (v_state = 91)) AND ClampOpen AND NOT ClampClosed AND PunchHome AND PunchStopped AND NOT PunchAtBottom AND PunchTipClear AND PunchPositionMm <= 0.01 AND PunchForceKN <= 0.5 AND StripperUp AND NOT StripperDown AND ExtractionM3min <= 0.005 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SlugCount = 1 AND ChuteClear AND HandlingPermission) AND v_inspectIdle;
	InspectExecute := (v_state = 200) AND v_processGood AND NOT v_rejectLatched AND ClampOpen AND NOT ClampClosed AND PunchHome AND PunchStopped AND NOT PunchAtBottom AND PunchTipClear AND PunchPositionMm <= 0.01 AND PunchForceKN <= 0.5 AND StripperUp AND NOT StripperDown AND ExtractionM3min <= 0.005 AND UnitReady AND NOT UnitBusy AND NOT UnitDone AND SlugCount = 1 AND ChuteClear AND InspectMethodQualified AND InspectCalibrationValid AND InspectGuardLocked AND SheetClean AND DatumFrameValid AND v_inspectIdle;
	InspectAck := (v_state = 210);
	InspectAbort := (v_state = 999);
	InspectRequestedRecipe := 100;

END_FUNCTION_BLOCK