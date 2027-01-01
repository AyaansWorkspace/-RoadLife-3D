extends Node
## Lightweight profile-aware procedural engine audio.
## Authored vehicle recordings can replace these synthesized layers without changing the API.

var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var _phase := 0.0
var _speed := 0.0
var _enabled := true
var _vehicle: Node
var _last_gear := 1
var _shift_envelope := 0.0
var _sample_rate := 22050.0
var _audio_profile := "sport_engine"
var _engine_character := "balanced_sport"
var _indicator_click_envelope := 0.0
var _indicator_click_phase := 0.0

func setup(parent: Node, vehicle: Node) -> void:
	_ensure_audio_buses()
	_player = AudioStreamPlayer.new()
	_player.name = "ProceduralEngineAudio"
	_player.bus = "SFX"
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = _sample_rate
	generator.buffer_length = 0.18
	_player.stream = generator
	_player.volume_db = -17.0
	parent.add_child(_player)
	_player.play()
	_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback
	var settings_node := get_tree().root.find_child("SettingsManager", true, false)
	if is_instance_valid(settings_node) and settings_node.has_method("apply_audio"):
		settings_node.call("apply_audio")
	set_process(true)
	_vehicle = vehicle
	if _vehicle.has_signal("indicator_state_changed"):
		_vehicle.indicator_state_changed.connect(_on_indicator_state_changed)

func _ensure_audio_buses() -> void:
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) >= 0:
			continue
		var new_index := AudioServer.bus_count
		AudioServer.add_bus(new_index)
		AudioServer.set_bus_name(new_index, bus_name)

func _process(delta: float) -> void:
	if not _enabled or not is_instance_valid(_playback):
		return
	var engine_rpm := 850.0
	var throttle := 0.0
	var engine_on := true
	var handbrake := false
	if is_instance_valid(_vehicle):
		_speed = absf(float(_vehicle.get("forward_speed")))
		engine_rpm = float(_vehicle.get("rpm"))
		engine_on = bool(_vehicle.get("engine_on"))
		handbrake = Input.is_action_pressed("handbrake")
		throttle = Input.get_action_strength("accelerate") if engine_on else 0.0
		var current_gear := int(_vehicle.get("gear"))
		if current_gear != _last_gear:
			_last_gear = current_gear
			_shift_envelope = 0.18
		var spec := _vehicle.get("vehicle_spec") as RoadLifeVehicleSpec
		if spec != null:
			_audio_profile = spec.audio_profile
			_engine_character = spec.engine_character
	_shift_envelope = maxf(0.0, _shift_envelope - delta)
	var frequency := clampf(engine_rpm / 60.0 * 2.0, 24.0, 320.0)
	if _audio_profile == "electric_motor":
		frequency = clampf(engine_rpm / 60.0 * 3.1, 32.0, 620.0)
	frequency *= 0.94 + throttle * 0.14
	var engine_gain := (0.009 + throttle * 0.052) if engine_on else 0.0
	var second_harmonic := 0.30
	var third_harmonic := 0.12
	var fourth_harmonic := 0.045
	var subharmonic := 0.0
	match _audio_profile:
		"w16_quad_turbo":
			second_harmonic = 0.48
			third_harmonic = 0.22
			fourth_harmonic = 0.12
			subharmonic = 0.10
		"v12_naturally_aspirated", "refined_v12":
			second_harmonic = 0.38
			third_harmonic = 0.26
			fourth_harmonic = 0.11
		"flat_plane_v8":
			second_harmonic = 0.20
			third_harmonic = 0.34
			fourth_harmonic = 0.16
		"cross_plane_v8", "v8_offroad":
			second_harmonic = 0.52
			third_harmonic = 0.24
			fourth_harmonic = 0.08
			subharmonic = 0.12
		"race_engine":
			second_harmonic = 0.32
			third_harmonic = 0.30
			fourth_harmonic = 0.19
		"electric_motor":
			second_harmonic = 0.06
			third_harmonic = 0.015
			fourth_harmonic = 0.0
	var character_gain := 1.0
	if _engine_character.contains("high_revving") or _engine_character.contains("sharp_high"):
		character_gain = 1.08
	elif _engine_character.contains("low_rpm") or _engine_character.contains("torque"):
		character_gain = 0.92
	engine_gain *= character_gain
	var frames := _playback.get_frames_available()
	for i in range(frames):
		_phase += TAU * maxf(frequency, 1.0) / _sample_rate
		if _phase > TAU:
			_phase = fposmod(_phase, TAU)
		var fundamental := sin(_phase) * engine_gain
		var harmonic := sin(_phase * 2.0) * engine_gain * second_harmonic
		var exhaust := sin(_phase * 3.0) * engine_gain * third_harmonic
		var upper_harmonic := sin(_phase * 4.0) * engine_gain * fourth_harmonic
		var low_pulse := sin(_phase * 0.5) * engine_gain * subharmonic
		var road_noise := sin(_phase * 17.0) * clampf(_speed / 70.0, 0.0, 1.0) * 0.002
		var tyre_noise := sin(_phase * 31.0) * 0.008 if handbrake and _speed > 8.0 else 0.0
		var shift_pop := sin(_phase * 5.0) * _shift_envelope * 0.035
		var indicator_click := 0.0
		if _indicator_click_envelope > 0.0:
			_indicator_click_phase += TAU * 1450.0 / _sample_rate
			indicator_click = sin(_indicator_click_phase) * _indicator_click_envelope * 0.055
			_indicator_click_envelope = maxf(0.0, _indicator_click_envelope - 1.0 / (_sample_rate * 0.055))
		var sample := fundamental + harmonic + exhaust + upper_harmonic + low_pulse + road_noise + tyre_noise + shift_pop + indicator_click
		_playback.push_frame(Vector2(sample, sample))

func toggle_audio() -> void:
	set_audio_enabled(not _enabled)

func set_audio_enabled(enabled: bool) -> void:
	_enabled = enabled
	if is_instance_valid(_player):
		_player.stream_paused = not enabled


func _on_indicator_state_changed(direction: int, illuminated: bool) -> void:
	if direction != 0 and illuminated:
		_indicator_click_envelope = 1.0
		_indicator_click_phase = 0.0
