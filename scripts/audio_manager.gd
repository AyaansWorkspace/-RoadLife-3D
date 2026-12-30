extends Node
## Lightweight procedural engine tone. Replace with authored recordings when available.
var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var _phase := 0.0
var _speed := 0.0
var _enabled := true
var _vehicle: Node
var _last_gear := 1
var _shift_envelope := 0.0
var _sample_rate := 22050.0

func setup(parent: Node, vehicle: Node) -> void:
	_player = AudioStreamPlayer.new()
	_player.name = "ProceduralEngineAudio"
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = _sample_rate
	generator.buffer_length = 0.18
	_player.stream = generator
	_player.volume_db = -19.0
	parent.add_child(_player)
	_player.play()
	_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback
	set_process(true)
	_vehicle = vehicle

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
	_shift_envelope = maxf(0.0, _shift_envelope - delta)
	var frequency := clampf(engine_rpm / 60.0 * 2.0, 24.0, 260.0) if engine_on else 0.0
	var engine_gain := 0.012 + throttle * 0.052 if engine_on else 0.0
	var frames := _playback.get_frames_available()
	for i in range(frames):
		_phase += TAU * maxf(frequency, 1.0) / _sample_rate
		if _phase > TAU:
			_phase = fposmod(_phase, TAU)
		var fundamental := sin(_phase) * engine_gain
		var harmonic := sin(_phase * 2.0) * engine_gain * 0.32
		var exhaust := sin(_phase * 3.0) * engine_gain * 0.12
		var road_noise := sin(_phase * 17.0) * clampf(_speed / 70.0, 0.0, 1.0) * 0.002
		var tyre_noise := sin(_phase * 31.0) * 0.008 if handbrake and _speed > 8.0 else 0.0
		var shift_pop := sin(_phase * 5.0) * _shift_envelope * 0.035
		var sample := fundamental + harmonic + exhaust + road_noise + tyre_noise + shift_pop
		_playback.push_frame(Vector2(sample, sample))

func toggle_audio() -> void:
	set_audio_enabled(not _enabled)

func set_audio_enabled(enabled: bool) -> void:
	_enabled = enabled
	if is_instance_valid(_player):
		_player.stream_paused = not enabled
