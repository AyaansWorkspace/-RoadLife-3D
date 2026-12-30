extends Node
## Lightweight procedural engine tone. Replace with authored recordings when available.
var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var _phase := 0.0
var _speed := 0.0
var _enabled := true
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
	set_meta("vehicle", vehicle)

func _process(delta: float) -> void:
	if not _enabled or not is_instance_valid(_playback):
		return
	var vehicle := get_meta("vehicle") as Node
	if is_instance_valid(vehicle):
		_speed = absf(float(vehicle.get("forward_speed")))
	var frequency := 48.0 + clampf(_speed, 0.0, 65.0) * 4.2
	var frames := _playback.get_frames_available()
	for i in range(frames):
		_phase += TAU * frequency / _sample_rate
		if _phase > TAU:
			_phase = fposmod(_phase, TAU)
		var fundamental := sin(_phase) * 0.055
		var harmonic := sin(_phase * 2.0) * 0.018
		var sample := fundamental + harmonic
		_playback.push_frame(Vector2(sample, sample))

func toggle_audio() -> void:
	set_audio_enabled(not _enabled)

func set_audio_enabled(enabled: bool) -> void:
	_enabled = enabled
	if is_instance_valid(_player):
		_player.stream_paused = not enabled
