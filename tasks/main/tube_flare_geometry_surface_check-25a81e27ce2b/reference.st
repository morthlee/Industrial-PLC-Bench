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
		ClampOpen : BOOL;
		ClampClosed : BOOL;
		TubePrepared : BOOL;
		FlangePreloaded : BOOL;
		ToolingQualified : BOOL;
		StopIn : BOOL;
		StopClear : BOOL;
		TubeAtStop : BOOL;
		HeadHome : BOOL;
		FormEnd : BOOL;
		DriveReady : BOOL;
		DriveAlarm : BOOL;
		LubeReady : BOOL;
		LubeBusy : BOOL;
		LubeDone : BOOL;
		LubeAlarm : BOOL;
		DoseComplete : BOOL;
		DoseAccepted : BOOL;
		LubeRecipe : DINT;
		SpeedRPM : REAL;
		ForceKN : REAL;
		InspectReady : BOOL;
		InspectBusy : BOOL;
		InspectDone : BOOL;
		InspectAlarm : BOOL;
		InspectHeadHome : BOOL;
		InspectMethodQualified : BOOL;
		InspectAccessQualified : BOOL;
		InspectDatumStable : BOOL;
		InspectPartClean : BOOL;
		GeometryCoverageComplete : BOOL;
		SurfaceCoverageComplete : BOOL;
		SealingSurfaceAccepted : BOOL;
		FlareDiameterMm : REAL;
		FlareAngleDeg : REAL;
		InspectRecipe : DINT;
	END_VAR
	VAR_OUTPUT
		StateCode : DINT;
		Busy : BOOL;
		CycleDone : BOOL;
		Fault : BOOL;
		FaultCode : DINT;
		GoodCount : DINT;
		RejectCount : DINT;
		StopExtendCmd : BOOL;
		StopRetractCmd : BOOL;
		ClampCloseCmd : BOOL;
		ClampOpenCmd : BOOL;
		LubeExecute : BOOL;
		LubeAck : BOOL;
		SpinRunCmd : BOOL;
		SpinStopCmd : BOOL;
		FormFeedCmd : BOOL;
		FormHoldCmd : BOOL;
		UnloadCmd : BOOL;
		RetractCmd : BOOL;
		LubeAbort : BOOL;
		AxisAbort : BOOL;
		QualityOK : BOOL;
		QualityNOK : BOOL;
		Quarantine : BOOL;
		LubeRequest : DINT;
		InspectExecute : BOOL;
		InspectAck : BOOL;
		InspectAbort : BOOL;
		InspectRequest : DINT;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_error : DINT;
		v_Located : BOOL;
		v_LubeStarted : BOOL;
		v_Lubed : BOOL;
		v_RotationSeen : BOOL;
		v_EndReached : BOOL;
		v_FormQualified : BOOL;
		v_Unloaded : BOOL;
		v_Returned : BOOL;
		v_RejectLatched : BOOL;
		v_InspectStarted : BOOL;
		v_GeometryQualified : BOOL;
		v_SurfaceQualified : BOOL;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_speedValid : BOOL;
		v_forceValid : BOOL;
		v_diamValid : BOOL;
		v_angleValid : BOOL;
		fb_edge : User_RiseEdge;
	END_VAR

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;
	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	IF v_state = 999 THEN
		v_resetGuard := SafetyOK AND AirOK AND DriveReady AND NOT DriveAlarm AND NOT LubeAlarm AND NOT WorkpiecePresent AND ClampOpen AND NOT ClampClosed AND HeadHome AND NOT FormEnd AND (ForceKN <= 0.5) AND (SpeedRPM <= 1.0) AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectAccessQualified AND NOT InspectAlarm;
		v_speedValid := (SpeedRPM = SpeedRPM) AND (SpeedRPM <= 3.4028234663852886e38) AND (SpeedRPM >= -3.4028234663852886e38);
		v_forceValid := (ForceKN = ForceKN) AND (ForceKN <= 3.4028234663852886e38) AND (ForceKN >= -3.4028234663852886e38);
		v_diamValid := (FlareDiameterMm = FlareDiameterMm) AND (FlareDiameterMm <= 3.4028234663852886e38) AND (FlareDiameterMm >= -3.4028234663852886e38);
		v_angleValid := (FlareAngleDeg = FlareAngleDeg) AND (FlareAngleDeg <= 3.4028234663852886e38) AND (FlareAngleDeg >= -3.4028234663852886e38);
		IF ResetCmd AND v_resetGuard AND v_speedValid AND v_forceValid AND v_diamValid AND v_angleValid THEN
			v_Located := FALSE;
			v_LubeStarted := FALSE;
			v_Lubed := FALSE;
			v_RotationSeen := FALSE;
			v_EndReached := FALSE;
			v_FormQualified := FALSE;
			v_Unloaded := FALSE;
			v_Returned := FALSE;
			v_RejectLatched := FALSE;
			v_InspectStarted := FALSE;
			v_GeometryQualified := FALSE;
			v_SurfaceQualified := FALSE;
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
		ELSIF NOT ((SpeedRPM = SpeedRPM) AND (SpeedRPM <= 3.4028234663852886e38) AND (SpeedRPM >= -3.4028234663852886e38)) THEN
			v_state := 999;
			v_error := 900;
		ELSIF NOT ((ForceKN = ForceKN) AND (ForceKN <= 3.4028234663852886e38) AND (ForceKN >= -3.4028234663852886e38)) THEN
			v_state := 999;
			v_error := 901;
		ELSIF NOT ((FlareDiameterMm = FlareDiameterMm) AND (FlareDiameterMm <= 3.4028234663852886e38) AND (FlareDiameterMm >= -3.4028234663852886e38)) THEN
			v_state := 999;
			v_error := 902;
		ELSIF NOT ((FlareAngleDeg = FlareAngleDeg) AND (FlareAngleDeg <= 3.4028234663852886e38) AND (FlareAngleDeg >= -3.4028234663852886e38)) THEN
			v_state := 999;
			v_error := 903;
		ELSIF (NOT AirOK) OR (NOT DriveReady) OR DriveAlarm OR LubeAlarm THEN
			v_state := 999;
			v_error := 5;
		ELSIF ((ClampOpen AND ClampClosed) OR (StopIn AND StopClear) OR (HeadHome AND FormEnd)) THEN
			v_state := 999;
			v_error := 6;
		ELSIF ((v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 27) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80)) AND ((NOT WorkpiecePresent) OR (NOT TubePrepared) OR (NOT FlangePreloaded) OR (NOT ToolingQualified)) THEN
			v_state := 999;
			v_error := 7;
		ELSIF ((v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 27) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70)) AND (NOT ClampClosed) THEN
			v_state := 999;
			v_error := 8;
		ELSIF ((v_state = 25) OR (v_state = 26) OR (v_state = 27) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80)) AND (NOT (StopClear AND NOT StopIn)) THEN
			v_state := 999;
			v_error := 9;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 27) OR (v_state = 30) OR (v_state = 70) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT (HeadHome AND NOT FormEnd AND (ForceKN <= 0.5))) THEN
			v_state := 999;
			v_error := 10;
		ELSIF ((v_state = 0) OR (v_state = 10) OR (v_state = 15) OR (v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 27) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91)) AND (NOT (SpeedRPM <= 1.0)) THEN
			v_state := 999;
			v_error := 11;
		ELSIF ((v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60)) AND (NOT ((SpeedRPM >= 180.0) AND (SpeedRPM <= 220.0))) THEN
			v_state := 999;
			v_error := 12;
		ELSIF (v_state = 15) AND ((NOT StopIn) OR StopClear) THEN
			v_state := 999;
			v_error := 13;
		ELSIF LubeBusy AND LubeDone THEN
			v_state := 999;
			v_error := 14;
		ELSIF LubeBusy AND ((v_state <> 25) AND (v_state <> 26) AND (v_state <> 27)) THEN
			v_state := 999;
			v_error := 15;
		ELSIF LubeDone AND ((v_state <> 26) AND (v_state <> 27)) THEN
			v_state := 999;
			v_error := 16;
		ELSIF (v_state = 26) AND (NOT LubeBusy) AND (NOT LubeDone) THEN
			v_state := 999;
			v_error := 17;
		ELSIF ((v_state = 26) OR (v_state = 27)) AND LubeDone AND ((LubeRecipe <> 12) OR (NOT DoseComplete) OR (NOT DoseAccepted)) THEN
			v_state := 999;
			v_error := 18;
		ELSIF ((v_state <> 25) AND (v_state <> 26) AND (v_state <> 27) AND (v_state <> 999)) AND (NOT (LubeReady AND NOT LubeBusy AND NOT LubeDone)) THEN
			v_state := 999;
			v_error := 19;
		ELSIF (v_state = 45) AND ((NOT FormEnd) OR (ForceKN < 6.0) OR (ForceKN > 10.0)) THEN
			v_state := 999;
			v_error := 20;
		ELSIF (v_state = 60) AND (ForceKN > 0.5) THEN
			v_state := 999;
			v_error := 21;
		ELSIF (ForceKN < 0.0) OR (ForceKN > 20.0) OR (SpeedRPM < 0.0) OR (SpeedRPM > 250.0) THEN
			v_state := 999;
			v_error := 22;
		ELSIF InspectAlarm THEN
			v_state := 999;
			v_error := 700;
		ELSIF InspectBusy AND InspectDone THEN
			v_state := 999;
			v_error := 701;
		ELSIF InspectBusy AND ((v_state <> 200) AND (v_state <> 201) AND (v_state <> 202)) THEN
			v_state := 999;
			v_error := 702;
		ELSIF InspectDone AND ((v_state <> 201) AND (v_state <> 202)) THEN
			v_state := 999;
			v_error := 703;
		ELSIF (v_state = 201) AND (NOT InspectBusy) AND (NOT InspectDone) THEN
			v_state := 999;
			v_error := 704;
		ELSIF ((v_state = 201) OR (v_state = 202)) AND InspectDone AND ((InspectRecipe <> 14) OR (NOT GeometryCoverageComplete) OR (NOT SurfaceCoverageComplete)) THEN
			v_state := 999;
			v_error := 705;
		ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND ((NOT (ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND FlangePreloaded AND ToolingQualified)) OR (NOT (HeadHome AND NOT FormEnd AND (ForceKN <= 0.5) AND (SpeedRPM <= 1.0) AND StopClear AND NOT StopIn)) OR (NOT (LubeReady AND NOT LubeBusy AND NOT LubeDone))) THEN
			v_state := 999;
			v_error := 706;
		ELSIF ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203)) AND (NOT (InspectMethodQualified AND InspectAccessQualified)) THEN
			v_state := 999;
			v_error := 707;
		ELSIF ((v_state = 201) OR (v_state = 202)) AND ((NOT InspectDatumStable) OR (NOT InspectPartClean)) THEN
			v_state := 999;
			v_error := 708;
		ELSIF ((v_state <> 200) AND (v_state <> 201) AND (v_state <> 202) AND (v_state <> 203) AND (v_state <> 999)) AND (NOT (InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome)) THEN
			v_state := 999;
			v_error := 709;
		ELSIF (FlareDiameterMm < 0.0) OR (FlareDiameterMm > 100.0) OR (FlareAngleDeg < 0.0) OR (FlareAngleDeg > 90.0) THEN
			v_state := 999;
			v_error := 710;
		ELSE
			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND TubePrepared AND FlangePreloaded AND ToolingQualified AND ClampOpen AND HeadHome AND NOT FormEnd AND (ForceKN <= 0.5) AND (SpeedRPM <= 1.0) AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome AND InspectMethodQualified AND InspectAccessQualified THEN
						v_state := 10;
						v_Located := FALSE;
						v_LubeStarted := FALSE;
						v_Lubed := FALSE;
						v_RotationSeen := FALSE;
						v_EndReached := FALSE;
						v_FormQualified := FALSE;
						v_Unloaded := FALSE;
						v_Returned := FALSE;
						v_RejectLatched := FALSE;
						v_InspectStarted := FALSE;
						v_GeometryQualified := FALSE;
						v_SurfaceQualified := FALSE;
					END_IF;
				10:
					IF StopIn AND NOT StopClear THEN
						v_state := 15;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 110;
					END_IF;
				15:
					IF TubeAtStop AND ClampClosed THEN
						v_state := 20;
						v_Located := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 115;
					END_IF;
				20:
					IF StopClear AND NOT StopIn THEN
						v_state := 25;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 120;
					END_IF;
				25:
					IF LubeBusy THEN
						v_state := 26;
						v_LubeStarted := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 125;
					END_IF;
				26:
					IF LubeDone AND NOT LubeBusy THEN
						v_state := 27;
						v_Lubed := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 126;
					END_IF;
				27:
					IF LubeReady AND NOT LubeBusy AND NOT LubeDone THEN
						v_state := 30;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 127;
					END_IF;
				30:
					IF (SpeedRPM >= 180.0) AND (SpeedRPM <= 220.0) THEN
						v_state := 40;
						v_RotationSeen := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 130;
					END_IF;
				40:
					IF FormEnd AND (ForceKN >= 6.0) AND (ForceKN <= 10.0) THEN
						v_state := 45;
						v_EndReached := TRUE;
					ELSIF FormEnd THEN
						v_state := 50;
						v_EndReached := TRUE;
						v_RejectLatched := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 140;
					END_IF;
				45:
					IF v_elapsedMs >= 200 THEN
						v_state := 50;
						v_FormQualified := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 145;
					END_IF;
				50:
					IF ForceKN <= 0.5 THEN
						v_state := 60;
						v_Unloaded := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 150;
					END_IF;
				60:
					IF HeadHome AND NOT FormEnd AND (ForceKN <= 0.5) THEN
						v_state := 70;
						v_Returned := TRUE;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 160;
					END_IF;
				70:
					IF (SpeedRPM <= 1.0) AND v_RejectLatched THEN
						v_state := 80;
					ELSIF (SpeedRPM <= 1.0) AND v_FormQualified AND NOT v_RejectLatched THEN
						v_state := 200;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 170;
					END_IF;
				80:
					IF ClampOpen AND v_RejectLatched THEN
						v_state := 91;
					ELSIF ClampOpen AND v_FormQualified AND NOT v_RejectLatched AND v_GeometryQualified AND v_SurfaceQualified THEN
						v_state := 90;
					ELSIF v_elapsedMs >= 5000 THEN
						v_state := 999;
						v_error := 180;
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
					IF InspectBusy THEN
						v_state := 201;
						v_InspectStarted := TRUE;
					ELSIF v_elapsedMs >= 4000 THEN
						v_state := 999;
						v_error := 300;
					END_IF;
				201:
					IF InspectDone AND NOT InspectBusy AND (FlareDiameterMm >= 19.8) AND (FlareDiameterMm <= 20.2) AND (FlareAngleDeg >= 36.5) AND (FlareAngleDeg <= 37.5) AND SealingSurfaceAccepted THEN
						v_state := 202;
						v_GeometryQualified := TRUE;
						v_SurfaceQualified := TRUE;
					ELSIF InspectDone AND NOT InspectBusy THEN
						v_state := 202;
						v_RejectLatched := TRUE;
					ELSIF v_elapsedMs >= 4000 THEN
						v_state := 999;
						v_error := 301;
					END_IF;
				202:
					IF InspectReady AND NOT InspectBusy AND NOT InspectDone THEN
						v_state := 203;
					ELSIF v_elapsedMs >= 4000 THEN
						v_state := 999;
						v_error := 302;
					END_IF;
				203:
					IF InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome THEN
						v_state := 80;
					ELSIF v_elapsedMs >= 4000 THEN
						v_state := 999;
						v_error := 303;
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
	Busy := ((v_state <> 0) AND (v_state <> 90) AND (v_state <> 91) AND (v_state <> 999));
	CycleDone := ((v_state = 90) OR (v_state = 91));
	Fault := (v_state = 999);
	FaultCode := v_error;
	GoodCount := v_goodCount;
	RejectCount := v_rejectCount;
	StopExtendCmd := ((v_state = 10) OR (v_state = 15)) AND HeadHome AND NOT FormEnd AND (ForceKN <= 0.5) AND (SpeedRPM <= 1.0);
	StopRetractCmd := ((v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 27) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 80)) OR ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203));
	ClampCloseCmd := (((v_state = 15) AND TubeAtStop) OR ((v_state = 20) OR (v_state = 25) OR (v_state = 26) OR (v_state = 27) OR (v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70))) OR ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203));
	ClampOpenCmd := (v_state = 80) AND HeadHome AND NOT FormEnd AND (ForceKN <= 0.5) AND (SpeedRPM <= 1.0) AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND InspectReady AND NOT InspectBusy AND NOT InspectDone AND InspectHeadHome;
	LubeExecute := (v_state = 25) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND FlangePreloaded AND ToolingQualified AND StopClear AND NOT StopIn AND HeadHome AND NOT FormEnd AND (ForceKN <= 0.5) AND (SpeedRPM <= 1.0);
	LubeAck := (v_state = 27);
	SpinRunCmd := ((v_state = 30) OR (v_state = 40) OR (v_state = 45) OR (v_state = 50) OR (v_state = 60)) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND FlangePreloaded AND ToolingQualified AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone;
	SpinStopCmd := ((v_state = 70) OR (v_state = 80) OR (v_state = 90) OR (v_state = 91) OR (v_state = 999)) OR ((v_state = 200) OR (v_state = 201) OR (v_state = 202) OR (v_state = 203));
	FormFeedCmd := (v_state = 40) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND FlangePreloaded AND ToolingQualified AND StopClear AND NOT StopIn AND (SpeedRPM >= 180.0) AND (SpeedRPM <= 220.0) AND LubeReady AND NOT LubeBusy AND NOT LubeDone;
	FormHoldCmd := (v_state = 45) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND FlangePreloaded AND ToolingQualified AND StopClear AND NOT StopIn AND (SpeedRPM >= 180.0) AND (SpeedRPM <= 220.0) AND LubeReady AND NOT LubeBusy AND NOT LubeDone;
	UnloadCmd := (v_state = 50) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND FlangePreloaded AND ToolingQualified AND StopClear AND NOT StopIn AND (SpeedRPM >= 180.0) AND (SpeedRPM <= 220.0);
	RetractCmd := (v_state = 60) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND FlangePreloaded AND ToolingQualified AND StopClear AND NOT StopIn AND (SpeedRPM >= 180.0) AND (SpeedRPM <= 220.0) AND (ForceKN <= 0.5);
	LubeAbort := (v_state = 999);
	AxisAbort := (v_state = 999);
	QualityOK := (v_state = 90);
	QualityNOK := (v_state = 91);
	Quarantine := v_RejectLatched OR ((v_state = 999) AND v_RotationSeen);
	LubeRequest := 12;
	InspectExecute := (v_state = 200) AND ClampClosed AND NOT ClampOpen AND WorkpiecePresent AND TubePrepared AND FlangePreloaded AND ToolingQualified AND HeadHome AND NOT FormEnd AND (ForceKN <= 0.5) AND (SpeedRPM <= 1.0) AND StopClear AND NOT StopIn AND LubeReady AND NOT LubeBusy AND NOT LubeDone AND InspectMethodQualified AND InspectAccessQualified AND InspectDatumStable AND InspectPartClean AND InspectHeadHome;
	InspectAck := (v_state = 202);
	InspectAbort := (v_state = 999);
	InspectRequest := 14;
END_FUNCTION_BLOCK