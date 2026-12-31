extends Node
## Persistent contracts, achievements, fuel use and live telemetry.
signal contract_completed(contract_id: String, reward: int)
signal achievement_unlocked(achievement_id: String, reward: int)
signal telemetry_updated(data: Dictionary)
const SAVE_PATH := "user://roadlife_runtime.cfg"
const TEMP_PATH := "user://roadlife_runtime.tmp"
const BACKUP_PATH := "user://roadlife_runtime.bak"
const CONTRACTS := [
	{"id":"DISTANCE_5K","name":"Open Road","target":5000.0,"reward":2500,"metric":"distance_m"},
	{"id":"DRIFT_1000","name":"Controlled Chaos","target":1000.0,"reward":1800,"metric":"drift_score"},
	{"id":"EXPLORE_3","name":"Hidden Japan","target":3.0,"reward":2200,"metric":"collectibles"},
	{"id":"EVENTS_3","name":"Proving Ground","target":3.0,"reward":3000,"metric":"events"},
	{"id":"SPEED_200","name":"Two Hundred Club","target":200.0,"reward":2000,"metric":"top_speed"}
]
const ACHIEVEMENTS := [
	{"id":"FIRST_KM","name":"First Kilometre","metric":"distance_m","target":1000.0,"reward":500},
	{"id":"DRIFT_INITIATE","name":"Drift Initiate","metric":"drift_score","target":500.0,"reward":750},
	{"id":"COLLECTOR_8","name":"Roadside Collector","metric":"collectibles","target":8.0,"reward":1500},
	{"id":"EVENT_DRIVER","name":"Event Driver","metric":"events","target":1.0,"reward":700},
	{"id":"NIGHT_OWL","name":"Night Runner","metric":"night_km","target":2.0,"reward":900}
]
var director: Node
var world: Node
var player: CharacterBody3D
var metrics: Dictionary = {}
var completed_contracts: Dictionary = {}
var unlocked_achievements: Dictionary = {}
var _last_position := Vector3.ZERO
var _last_events := 0
var _last_collectibles := 0
var _last_drift := 0
var _top_speed := 0.0
var _save_clock := 0.0
var _telemetry_clock := 0.0

func setup(game_director: Node, garage_manager: Node, world_systems: Node, vehicle: CharacterBody3D) -> void:
	director = game_director
	world = world_systems
	player = vehicle
	_last_position = player.global_position
	_load()
	_last_events = int(world.call("get_events_completed"))
	_last_collectibles = int(world.call("get_collectible_count"))
	_last_drift = int(world.call("get_drift_score"))

func _process(delta: float) -> void:
	if not is_instance_valid(player) or not is_instance_valid(world):
		return
	var travelled := player.global_position.distance_to(_last_position)
	_last_position = player.global_position
	if travelled > 0.0 and travelled < 100.0:
		metrics["distance_m"] = float(metrics.get("distance_m", 0.0)) + travelled
		if float(director.get("clock_hours")) >= 20.0 or float(director.get("clock_hours")) < 5.0:
			metrics["night_km"] = float(metrics.get("night_km", 0.0)) + travelled / 1000.0
		director.call("add_distance", travelled)
		_consume_fuel(travelled)
	var speed := absf(float(player.get("forward_speed"))) * 3.6
	_top_speed = maxf(_top_speed, speed)
	metrics["top_speed"] = _top_speed
	var drift_now := int(world.call("get_drift_score"))
	metrics["drift_score"] = float(metrics.get("drift_score", 0.0)) + maxi(0, drift_now - _last_drift)
	_last_drift = drift_now
	var events_now := int(world.call("get_events_completed"))
	metrics["events"] = float(metrics.get("events", 0.0)) + maxi(0, events_now - _last_events)
	_last_events = events_now
	var finds_now := int(world.call("get_collectible_count"))
	metrics["collectibles"] = float(metrics.get("collectibles", 0.0)) + maxi(0, finds_now - _last_collectibles)
	_last_collectibles = finds_now
	_evaluate()
	_save_clock += delta
	if _save_clock >= 30.0:
		_save_clock = 0.0
		save()
	_telemetry_clock += delta
	if _telemetry_clock >= 0.25:
		_telemetry_clock = 0.0
		telemetry_updated.emit(get_telemetry())

func _consume_fuel(distance_m: float) -> void:
	var fuel_now := float(player.get("fuel"))
	if fuel_now <= 0.0:
		return
	var spec: Resource = player.get("vehicle_spec")
	var power_factor := 1.0
	if spec != null:
		power_factor = clampf(float(spec.get("horsepower")) / 300.0, 0.55, 3.0)
	var litres := distance_m * (0.000055 + Input.get_action_strength("accelerate") * 0.00012 * power_factor)
	player.set("fuel", maxf(0.0, fuel_now - litres))
	if fuel_now > 0.0 and float(player.get("fuel")) <= 0.0:
		player.set("engine_on", false)

func _evaluate() -> void:
	for row in CONTRACTS:
		var id := str(row.id)
		if completed_contracts.has(id):
			continue
		if float(metrics.get(str(row.metric), 0.0)) >= float(row.target):
			completed_contracts[id] = true
			director.call("award_credits", int(row.reward))
			contract_completed.emit(id, int(row.reward))
	for row in ACHIEVEMENTS:
		var id := str(row.id)
		if unlocked_achievements.has(id):
			continue
		if float(metrics.get(str(row.metric), 0.0)) >= float(row.target):
			unlocked_achievements[id] = true
			director.call("award_credits", int(row.reward))
			achievement_unlocked.emit(id, int(row.reward))

func get_telemetry() -> Dictionary:
	return {"speed_kmh":absf(float(player.get("forward_speed"))) * 3.6 if is_instance_valid(player) else 0.0,"top_speed_kmh":_top_speed,"fuel_l":float(player.get("fuel")) if is_instance_valid(player) else 0.0,"fuel_capacity_l":float(player.get("fuel_capacity")) if is_instance_valid(player) else 0.0,"drift_score":int(metrics.get("drift_score",0.0)),"distance_km":float(metrics.get("distance_m",0.0))/1000.0,"events_completed":int(metrics.get("events",0.0)),"collectibles":int(metrics.get("collectibles",0.0))}

func get_contracts() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for row in CONTRACTS:
		var item: Dictionary = row.duplicate()
		item["progress"] = minf(float(row.target), float(metrics.get(str(row.metric), 0.0)))
		item["completed"] = completed_contracts.has(str(row.id))
		result.append(item)
	return result

func get_achievement_count() -> int:
	return unlocked_achievements.size()

func save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("runtime","schema",1)
	cfg.set_value("runtime","metrics",metrics)
	cfg.set_value("runtime","contracts",completed_contracts)
	cfg.set_value("runtime","achievements",unlocked_achievements)
	cfg.set_value("runtime","top_speed",_top_speed)
	if cfg.save(TEMP_PATH) != OK:
		push_warning("RoadLife runtime temporary save failed")
		return
	var temp_abs := ProjectSettings.globalize_path(TEMP_PATH)
	var save_abs := ProjectSettings.globalize_path(SAVE_PATH)
	var backup_abs := ProjectSettings.globalize_path(BACKUP_PATH)
	if FileAccess.file_exists(SAVE_PATH):
		if FileAccess.file_exists(BACKUP_PATH):
			DirAccess.remove_absolute(backup_abs)
		DirAccess.rename_absolute(save_abs, backup_abs)
	var err := DirAccess.rename_absolute(temp_abs, save_abs)
	if err != OK:
		push_warning("RoadLife runtime save commit failed: %s" % error_string(err))
		if FileAccess.file_exists(BACKUP_PATH) and not FileAccess.file_exists(SAVE_PATH):
			DirAccess.rename_absolute(backup_abs, save_abs)

func _load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK and cfg.load(BACKUP_PATH) != OK:
		return
	metrics = cfg.get_value("runtime","metrics",{})
	completed_contracts = cfg.get_value("runtime","contracts",{})
	unlocked_achievements = cfg.get_value("runtime","achievements",{})
	_top_speed = maxf(0.0,float(cfg.get_value("runtime","top_speed",0.0)))

func _exit_tree() -> void:
	save()
