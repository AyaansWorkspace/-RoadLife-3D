extends Node
signal district_discovered(district_name: String)
signal weather_changed(weather_name: String)
const SAVE_STORE := preload("res://scripts/save_store.gd")
const PROFILE_PATH := "user://roadlife_profile.cfg"
var clock_hours := 10.0
var time_scale := 0.035
var weather := "Clear"
var credits := 2500
var total_distance_km := 0.0
var discovered_districts: Array[String] = []
var quality_preset := "Balanced"
var _environment: Environment
var _sun: DirectionalLight3D
var _player: CharacterBody3D
var _save_timer := 0.0
var _distance_reward_meter := 0.0
const SAVE_SCHEMA_VERSION := 2

func setup(environment: Environment, sun: DirectionalLight3D, player: CharacterBody3D) -> void:
	_environment = environment
	_sun = sun
	_player = player
	load_profile()
	_apply_weather()

func _process(delta: float) -> void:
	clock_hours = fposmod(clock_hours + delta * time_scale, 24.0)
	if is_instance_valid(_sun):
		_sun.rotation_degrees.x = -((clock_hours / 24.0) * 360.0 - 90.0)
		_sun.light_energy = 0.18 if clock_hours < 6.0 or clock_hours > 19.0 else 1.0
	if is_instance_valid(_player): _check_district()
	_save_timer += delta
	if _save_timer >= 45.0:
		_save_timer = 0.0
		save_profile()

func cycle_weather() -> void:
	var options := ["Clear", "Rain", "Fog"]
	weather = options[(options.find(weather) + 1) % options.size()]
	_apply_weather()
	weather_changed.emit(weather)

func _apply_weather() -> void:
	if not is_instance_valid(_environment):
		return
	_environment.ambient_light_energy = 0.52 if weather == "Rain" else (0.42 if weather == "Fog" else 0.7)
	_environment.fog_enabled = weather == "Fog"
	_environment.fog_density = 0.012 if weather == "Fog" else 0.0

func _check_district() -> void:
	var z := _player.global_position.z
	var district := "Sakura Coast" if z < -180.0 else ("Harbor City" if _player.global_position.x > 120.0 else ("Mountain Pass" if z > 240.0 else "Coastal Highway"))
	discover_district(district)

func discover_district(district_name: String) -> void:
	if discovered_districts.has(district_name):
		return
	discovered_districts.append(district_name)
	award_credits(250)
	district_discovered.emit(district_name)

func award_credits(amount: int) -> void:
	credits += maxi(0, amount)

func spend_credits(amount: int) -> bool:
	if amount < 0 or credits < amount:
		return false
	credits -= amount
	return true

func add_distance(distance_m: float) -> void:
	if distance_m <= 0.0:
		return
	total_distance_km += distance_m / 1000.0
	_distance_reward_meter += distance_m
	while _distance_reward_meter >= 1000.0:
		_distance_reward_meter -= 1000.0
		award_credits(10)

func save_profile() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("profile", "schema_version", SAVE_SCHEMA_VERSION)
	cfg.set_value("profile", "credits", credits)
	cfg.set_value("profile", "distance_km", total_distance_km)
	cfg.set_value("profile", "districts", discovered_districts)
	cfg.set_value("settings", "clock_hours", clock_hours)
	cfg.set_value("settings", "weather", weather)
	cfg.set_value("settings", "quality", quality_preset)
	SAVE_STORE.save_config(cfg, PROFILE_PATH)

func _exit_tree() -> void:
	save_profile()

func load_profile() -> void:
	var cfg: ConfigFile = SAVE_STORE.load_config(PROFILE_PATH)
	if not bool(cfg.get_value("_save_store", "loaded", false)): return
	var old_schema := int(cfg.get_value("profile", "schema_version", 1))
	credits = clampi(int(cfg.get_value("profile", "credits", credits)), 0, 2000000000)
	if old_schema < 2:
		_distance_reward_meter = 0.0
	total_distance_km = maxf(0.0, float(cfg.get_value("profile", "distance_km", 0.0)))
	var saved_districts: Array = cfg.get_value("profile", "districts", [])
	discovered_districts.clear()
	for district in saved_districts:
		discovered_districts.append(str(district))
	clock_hours = fposmod(float(cfg.get_value("settings", "clock_hours", clock_hours)), 24.0)
	var saved_weather := str(cfg.get_value("settings", "weather", weather))
	weather = saved_weather if saved_weather in ["Clear", "Rain", "Fog"] else "Clear"
	quality_preset = str(cfg.get_value("settings", "quality", quality_preset))
