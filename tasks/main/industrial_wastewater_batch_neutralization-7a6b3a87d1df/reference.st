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
		BatchAvailable : BOOL;
		TankIntegrityOK : BOOL;
		VentOK : BOOL;
		InletClosed : BOOL;
		OutletClosed : BOOL;
		AcidValveClosed : BOOL;
		BaseValveClosed : BOOL;
		AcidAvailable : BOOL;
		BaseAvailable : BOOL;
		MixerReady : BOOL;
		MixerRunning : BOOL;
		ProbeHealthy : BOOL;
		TransferPermit : BOOL;
		ReceiverReady : BOOL;
		SampleBusy : BOOL;
		SampleDone : BOOL;
		SampleValid : BOOL;
		RecoveredEmpty : BOOL;
		LevelPct : REAL;
		TankPH : REAL;
		OutletPH : REAL;
		TemperatureC : REAL;
		SamplePH : REAL;
	END_VAR
	VAR_OUTPUT
		StateCode : DINT;
		Busy : BOOL;
		CycleDone : BOOL;
		Fault : BOOL;
		FaultCode : DINT;
		GoodCount : DINT;
		RejectCount : DINT;
		FillCmd : BOOL;
		MixerCmd : BOOL;
		AcidDoseCmd : BOOL;
		BaseDoseCmd : BOOL;
		SampleRequest : BOOL;
		SampleAck : BOOL;
		TransferCmd : BOOL;
		BatchRecordReady : BOOL;
		ContainmentHold : BOOL;
		Quarantine : BOOL;
		AbortRequest : BOOL;
	END_VAR
	VAR
		v_state : DINT;
		v_elapsedMs : DINT;
		v_goodCount : DINT;
		v_rejectCount : DINT;
		v_Filled : BOOL;
		v_Mixed : BOOL;
		v_Adjusted : BOOL;
		v_Stabilized : BOOL;
		v_SamplePassed : BOOL;
		v_Drained : BOOL;
		v_Error : DINT;
		v_startEdge : BOOL;
		v_oldState : DINT;
		v_resetGuard : BOOL;
		v_faultTriggered : BOOL;
		v_faultCode : DINT;
		v_transitionGoto : DINT;
		v_transitionSet : BOOL;
		v_p_Filled : BOOL;
		v_p_Mixed : BOOL;
		v_p_Adjusted : BOOL;
		v_p_Stabilized : BOOL;
		v_p_SamplePassed : BOOL;
		v_p_Drained : BOOL;
		v_p_Error : DINT;
		fb_edge : User_RiseEdge;
	END_VAR

	v_oldState := v_state;
	v_elapsedMs := v_elapsedMs + CycleMs;

	fb_edge(clk := StartCmd);
	v_startEdge := fb_edge.q;

	v_faultTriggered := FALSE;
	v_faultCode := 0;

	IF v_state = 999 THEN
		v_resetGuard := (SafetyOK AND RecoveredEmpty AND NOT WorkpiecePresent AND (LevelPct <= 5.0) AND InletClosed AND OutletClosed AND AcidValveClosed AND BaseValveClosed AND TankIntegrityOK AND VentOK AND ProbeHealthy AND NOT MixerRunning AND NOT SampleBusy AND NOT SampleDone) AND (LevelPct = LevelPct) AND (LevelPct <= 3.4028234663852886e38) AND (LevelPct >= -3.4028234663852886e38) AND (TankPH = TankPH) AND (TankPH <= 3.4028234663852886e38) AND (TankPH >= -3.4028234663852886e38) AND (OutletPH = OutletPH) AND (OutletPH <= 3.4028234663852886e38) AND (OutletPH >= -3.4028234663852886e38) AND (TemperatureC = TemperatureC) AND (TemperatureC <= 3.4028234663852886e38) AND (TemperatureC >= -3.4028234663852886e38) AND (SamplePH = SamplePH) AND (SamplePH <= 3.4028234663852886e38) AND (SamplePH >= -3.4028234663852886e38);
		IF ResetCmd AND v_resetGuard THEN
			v_Filled := FALSE;
			v_Mixed := FALSE;
			v_Adjusted := FALSE;
			v_Stabilized := FALSE;
			v_SamplePassed := FALSE;
			v_Drained := FALSE;
			v_state := 0;
			v_Error := 0;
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
		ELSIF NOT (LevelPct = LevelPct) OR NOT (LevelPct <= 3.4028234663852886e38) OR NOT (LevelPct >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 900;
		ELSIF NOT (TankPH = TankPH) OR NOT (TankPH <= 3.4028234663852886e38) OR NOT (TankPH >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 901;
		ELSIF NOT (OutletPH = OutletPH) OR NOT (OutletPH <= 3.4028234663852886e38) OR NOT (OutletPH >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 902;
		ELSIF NOT (TemperatureC = TemperatureC) OR NOT (TemperatureC <= 3.4028234663852886e38) OR NOT (TemperatureC >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 903;
		ELSIF NOT (SamplePH = SamplePH) OR NOT (SamplePH <= 3.4028234663852886e38) OR NOT (SamplePH >= -3.4028234663852886e38) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 904;
		ELSIF (LevelPct < 0.0) OR (LevelPct > 80.0) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 5;
		ELSIF (TankPH < 0.0) OR (TankPH > 14.0) OR (OutletPH < 0.0) OR (OutletPH > 14.0) OR (SamplePH < 0.0) OR (SamplePH > 14.0) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 6;
		ELSIF (TemperatureC < 5.0) OR (TemperatureC > 45.0) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 7;
		ELSIF NOT (TankIntegrityOK AND VentOK AND ProbeHealthy) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 8;
		ELSIF ((v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 77) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90)) AND NOT InletClosed THEN
			v_faultTriggered := TRUE;
			v_faultCode := 9;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 77)) AND NOT OutletClosed THEN
			v_faultTriggered := TRUE;
			v_faultCode := 10;
		ELSIF ((v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 77)) AND NOT (MixerRunning AND (LevelPct >= 60.0) AND (LevelPct <= 80.0)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 11;
		ELSIF ((v_state = 10) OR (v_state = 20) OR (v_state = 25) OR (v_state = 30) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 77) OR (v_state = 80) OR (v_state = 85) OR (v_state = 90)) AND (NOT AcidValveClosed OR NOT BaseValveClosed) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 12;
		ELSIF ((v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 77) OR (v_state = 80)) AND NOT ((TankPH >= 6.5) AND (TankPH <= 8.5)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 13;
		ELSIF (v_state = 80) AND (NOT TransferPermit OR NOT ReceiverReady OR (OutletPH < 6.5) OR (OutletPH > 8.5)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 14;
		ELSIF SampleBusy AND SampleDone THEN
			v_faultTriggered := TRUE;
			v_faultCode := 15;
		ELSIF SampleBusy AND ((v_state <> 70) AND (v_state <> 75) AND (v_state <> 77)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 16;
		ELSIF SampleDone AND ((v_state <> 75) AND (v_state <> 77)) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 17;
		ELSIF (v_state = 75) AND NOT SampleBusy AND NOT SampleDone THEN
			v_faultTriggered := TRUE;
			v_faultCode := 18;
		ELSIF (v_state = 40) AND (NOT AcidAvailable OR NOT BaseAvailable) THEN
			v_faultTriggered := TRUE;
			v_faultCode := 19;
		END_IF;

		IF v_faultTriggered THEN
			v_state := 999;
			v_Error := v_faultCode;
		ELSE
			v_transitionGoto := -1;
			v_transitionSet := FALSE;
			v_p_Filled := v_Filled;
			v_p_Mixed := v_Mixed;
			v_p_Adjusted := v_Adjusted;
			v_p_Stabilized := v_Stabilized;
			v_p_SamplePassed := v_SamplePassed;
			v_p_Drained := v_Drained;
			v_p_Error := v_Error;

			CASE v_state OF
				0:
					IF AutoMode AND v_startEdge AND WorkpiecePresent AND BatchAvailable AND TankIntegrityOK AND VentOK AND ProbeHealthy AND InletClosed AND OutletClosed AND AcidValveClosed AND BaseValveClosed AND (LevelPct <= 5.0) AND MixerReady AND NOT MixerRunning AND AcidAvailable AND BaseAvailable AND NOT SampleBusy AND NOT SampleDone THEN
						v_transitionGoto := 10;
						v_transitionSet := TRUE;
						v_p_Filled := FALSE;
						v_p_Mixed := FALSE;
						v_p_Adjusted := FALSE;
						v_p_Stabilized := FALSE;
						v_p_SamplePassed := FALSE;
						v_p_Drained := FALSE;
					END_IF;
				10:
					IF (LevelPct >= 70.0) THEN
						v_transitionGoto := 20;
						v_transitionSet := TRUE;
						v_p_Filled := TRUE;
					ELSIF v_elapsedMs >= 120000 THEN
						v_transitionGoto := 999;
						v_transitionSet := TRUE;
						v_p_Error := 210;
					END_IF;
				20:
					IF InletClosed THEN
						v_transitionGoto := 25;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 120000 THEN
						v_transitionGoto := 999;
						v_transitionSet := TRUE;
						v_p_Error := 220;
					END_IF;
				25:
					IF MixerRunning AND (LevelPct >= 60.0) AND (LevelPct <= 80.0) THEN
						v_transitionGoto := 30;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 120000 THEN
						v_transitionGoto := 999;
						v_transitionSet := TRUE;
						v_p_Error := 225;
					END_IF;
				30:
					IF (v_elapsedMs >= 30000) AND MixerRunning AND (LevelPct >= 60.0) AND (LevelPct <= 80.0) THEN
						v_transitionGoto := 40;
						v_transitionSet := TRUE;
						v_p_Mixed := TRUE;
					ELSIF v_elapsedMs >= 120000 THEN
						v_transitionGoto := 999;
						v_transitionSet := TRUE;
						v_p_Error := 230;
					END_IF;
				40:
					IF (TankPH >= 6.8) AND (TankPH <= 8.2) THEN
						v_transitionGoto := 50;
						v_transitionSet := TRUE;
						v_p_Adjusted := TRUE;
					ELSIF v_elapsedMs >= 120000 THEN
						v_transitionGoto := 999;
						v_transitionSet := TRUE;
						v_p_Error := 240;
					END_IF;
				50:
					IF AcidValveClosed AND BaseValveClosed THEN
						v_transitionGoto := 60;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 120000 THEN
						v_transitionGoto := 999;
						v_transitionSet := TRUE;
						v_p_Error := 250;
					END_IF;
				60:
					IF v_elapsedMs >= 30000 THEN
						v_transitionGoto := 70;
						v_transitionSet := TRUE;
						v_p_Stabilized := TRUE;
					ELSIF v_elapsedMs >= 120000 THEN
						v_transitionGoto := 999;
						v_transitionSet := TRUE;
						v_p_Error := 260;
					END_IF;
				70:
					IF SampleBusy AND NOT SampleDone THEN
						v_transitionGoto := 75;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 120000 THEN
						v_transitionGoto := 999;
						v_transitionSet := TRUE;
						v_p_Error := 270;
					END_IF;
				75:
					IF SampleDone AND NOT SampleBusy AND SampleValid AND (SamplePH >= 6.5) AND (SamplePH <= 8.5) THEN
						v_transitionGoto := 77;
						v_transitionSet := TRUE;
						v_p_SamplePassed := TRUE;
					ELSIF SampleDone AND NOT SampleBusy THEN
						v_transitionGoto := 999;
						v_transitionSet := TRUE;
						v_p_Error := 175;
					ELSIF v_elapsedMs >= 120000 THEN
						v_transitionGoto := 999;
						v_transitionSet := TRUE;
						v_p_Error := 275;
					END_IF;
				77:
					IF NOT SampleBusy AND NOT SampleDone AND TransferPermit AND ReceiverReady THEN
						v_transitionGoto := 80;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 120000 THEN
						v_transitionGoto := 999;
						v_transitionSet := TRUE;
						v_p_Error := 277;
					END_IF;
				80:
					IF (LevelPct <= 5.0) THEN
						v_transitionGoto := 85;
						v_transitionSet := TRUE;
						v_p_Drained := TRUE;
					ELSIF v_elapsedMs >= 120000 THEN
						v_transitionGoto := 999;
						v_transitionSet := TRUE;
						v_p_Error := 280;
					END_IF;
				85:
					IF OutletClosed AND (LevelPct <= 5.0) THEN
						v_transitionGoto := 90;
						v_transitionSet := TRUE;
					ELSIF v_elapsedMs >= 120000 THEN
						v_transitionGoto := 999;
						v_transitionSet := TRUE;
						v_p_Error := 285;
					END_IF;
				90:
					IF CycleAck AND NOT WorkpiecePresent THEN
						v_transitionGoto := 0;
						v_transitionSet := TRUE;
					END_IF;
			END_CASE;

			IF v_transitionSet THEN
				v_state := v_transitionGoto;
				v_Filled := v_p_Filled;
				v_Mixed := v_p_Mixed;
				v_Adjusted := v_p_Adjusted;
				v_Stabilized := v_p_Stabilized;
				v_SamplePassed := v_p_SamplePassed;
				v_Drained := v_p_Drained;
				v_Error := v_p_Error;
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
	FaultCode := v_Error;
	GoodCount := v_goodCount;
	RejectCount := v_rejectCount;
	FillCmd := (v_state = 10) AND OutletClosed AND AcidValveClosed AND BaseValveClosed AND (LevelPct < 80.0) AND TankIntegrityOK AND VentOK AND ProbeHealthy;
	MixerCmd := ((v_state = 25) OR (v_state = 30) OR (v_state = 40) OR (v_state = 50) OR (v_state = 60) OR (v_state = 70) OR (v_state = 75) OR (v_state = 77) OR (v_state = 80)) AND (LevelPct >= 10.0) AND TankIntegrityOK AND VentOK AND ProbeHealthy;
	AcidDoseCmd := (v_state = 40) AND v_Mixed AND (TankPH > 8.2) AND BaseValveClosed AND InletClosed AND OutletClosed AND AcidAvailable AND MixerRunning AND (LevelPct >= 60.0) AND (LevelPct <= 80.0) AND TankIntegrityOK AND VentOK AND ProbeHealthy;
	BaseDoseCmd := (v_state = 40) AND v_Mixed AND (TankPH < 6.8) AND AcidValveClosed AND InletClosed AND OutletClosed AND BaseAvailable AND MixerRunning AND (LevelPct >= 60.0) AND (LevelPct <= 80.0) AND TankIntegrityOK AND VentOK AND ProbeHealthy;
	SampleRequest := (v_state = 70) AND v_Stabilized AND InletClosed AND OutletClosed AND AcidValveClosed AND BaseValveClosed AND (TankPH >= 6.5) AND (TankPH <= 8.5);
	SampleAck := (v_state = 77);
	TransferCmd := (v_state = 80) AND v_SamplePassed AND v_Stabilized AND TransferPermit AND ReceiverReady AND InletClosed AND AcidValveClosed AND BaseValveClosed AND (TankPH >= 6.5) AND (TankPH <= 8.5) AND (OutletPH >= 6.5) AND (OutletPH <= 8.5) AND TankIntegrityOK AND VentOK AND ProbeHealthy;
	BatchRecordReady := (v_state = 90);
	ContainmentHold := (v_state = 999);
	AbortRequest := (v_state = 999);
	Quarantine := (v_state = 999) AND v_Filled;
END_FUNCTION_BLOCK