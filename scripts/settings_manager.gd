extends Node
## Central mobile graphics, audio and control settings with validated persistence.

const SAVE_PATH := "user://roadlife_settings.cfg"
const SAVE_STORE := preload("res://scripts/save_store.gd")
const QUALITY_PRESETS := ["Performance", "Balanced", "High", "Ultra"]

var quality_preset := "Balanced"
var master_volume := 0.8
var music_volume := 0.65
var effects_volume := 0.85
var hud_scale := 1.0
var hud_opacity := 0.82
var steering_sensitivity := 1.0
var show_fps := false
var units := "kmh"

func _ready() -> void:
	load_settings()
	apply_audio()
	call_deferred("_apply_saved_quality")

func _apply_saved_quality() -> void:
	apply_quality(get_tree().root)

func apply_quality(root: Node) -> void:
	if not is_instance_valid(root):
		return
	var viewport := root.get_viewport()
	match quality_preset:
		"Performance":
			viewport.msaa_3d = Viewport.MSAA_DISABLED
			viewport.scaling_3d_scale = 0.78
		"High":
			viewport.msaa_3d = Viewport.MSAA_2X
			viewport.scaling_3d_scale = 0.96
		"Ultra":
			viewport.msaa_3d = Viewport.MSAA_4X
			viewport.scaling_3d_scale = 1.0
		_:
			viewport.msaa_3d = Viewport.MSAA_DISABLED
			viewport.scaling_3d_scale = 0.90
	var world := root.find_child("WorldSystems", true, false)
	if is_instance_valid(world) and world.has_method("set_traffic_density"):
		var traffic_count := 4 if quality_preset == "Performance" else (9 if quality_preset == "High" else (11 if quality_preset == "Ultra" else 7))
		world.call("set_traffic_density", traffic_count)
	if is_instance_valid(world) and world.has_method("set_quality"):
		world.call("set_quality", quality_preset)
	var weather := root.find_child("WeatherEffects", true, false)
	if is_instance_valid(weather) and weather.has_method("set_quality"):
		weather.call("set_quality", quality_preset)

func apply_audio() -> void:
	var master_bus := AudioServer.get_bus_index("Master")
	if master_bus >= 0:
		AudioServer.set_bus_volume_db(master_bus, linear_to_db(maxf(master_volume, 0.001)))
	var music_bus := AudioServer.get_bus_index("Music")
	if music_bus >= 0:
		AudioServer.set_bus_volume_db(music_bus, linear_to_db(maxf(music_volume, 0.001)))
	var effects_bus := AudioServer.get_bus_index("SFX")
	if effects_bus >= 0:
		AudioServer.set_bus_volume_db(effects_bus, linear_to_db(maxf(effects_volume, 0.001)))

func cycle_units() -> void:
	units = "mph" if units == "kmh" else "kmh"
	save_settings()

func toggle_fps() -> void:
	show_fps = not show_fps
	save_settings()

func adjust_master_volume(step: float) -> void:
	master_volume = clampf(master_volume + step, 0.0, 1.0)
	apply_audio()
	save_settings()

func set_hud_scale(value: float) -> void:
	hud_scale = clampf(value, 0.7, 1.4)
	save_settings()

func set_hud_opacity(value: float) -> void:
	hud_opacity = clampf(value, 0.25, 1.0)
	save_settings()

func set_quality(preset: String, root: Node) -> void:
	quality_preset = preset if QUALITY_PRESETS.has(preset) else "Balanced"
	apply_quality(root)
	save_settings()

func cycle_quality(root: Node) -> void:
	var current_index := QUALITY_PRESETS.find(quality_preset)
	if current_index < 0:
		current_index = 1
	quality_preset = QUALITY_PRESETS[(current_index + 1) % QUALITY_PRESETS.size()]
	apply_quality(root)
	save_settings()

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("settings", "quality", quality_preset)
	cfg.set_value("settings", "master_volume", master_volume)
	cfg.set_value("settings", "music_volume", music_volume)
	cfg.set_value("settings", "effects_volume", effects_volume)
	cfg.set_value("settings", "hud_scale", hud_scale)
	cfg.set_value("settings", "hud_opacity", hud_opacity)
	cfg.set_value("settings", "steering_sensitivity", steering_sensitivity)
	cfg.set_value("settings", "show_fps", show_fps)
	cfg.set_value("settings", "units", units)
	SAVE_STORE.save_config(cfg, SAVE_PATH)

func load_settings() -> void:
	var cfg: ConfigFile = SAVE_STORE.load_config(SAVE_PATH)
	if not bool(cfg.get_value("_save_store", "loaded", false)):
		return
	var saved_quality := str(cfg.get_value("settings", "quality", quality_preset))
	quality_preset = saved_quality if QUALITY_PRESETS.has(saved_quality) else "Balanced"
	master_volume = clampf(float(cfg.get_value("settings", "master_volume", master_volume)), 0.0, 1.0)
	music_volume = clampf(float(cfg.get_value("settings", "music_volume", music_volume)), 0.0, 1.0)
	effects_volume = clampf(float(cfg.get_value("settings", "effects_volume", effects_volume)), 0.0, 1.0)
	hud_scale = clampf(float(cfg.get_value("settings", "hud_scale", hud_scale)), 0.7, 1.4)
	hud_opacity = clampf(float(cfg.get_value("settings", "hud_opacity", hud_opacity)), 0.25, 1.0)
	steering_sensitivity = clampf(float(cfg.get_value("settings", "steering_sensitivity", steering_sensitivity)), 0.5, 1.8)
	show_fps = bool(cfg.get_value("settings", "show_fps", show_fps))
	var saved_units := str(cfg.get_value("settings", "units", units))
	units = saved_units if saved_units in ["kmh", "mph"] else "kmh"
