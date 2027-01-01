extends Node
## Career progression, daily check-in, milestones and repeatable driving contracts.
signal notification_requested(message: String)
signal progression_changed()

const SAVE_PATH := "user://roadlife_progression.cfg"
const SAVE_STORE := preload("res://scripts/save_store.gd")
const DAILY_REWARDS := [500, 750, 1000, 1250, 1500, 2000, 3000]
const CONTRACTS := [
	{"id":"DISTANCE_5","title":"Open Road","description":"Drive 5 kilometres.","kind":"distance","target":5.0,"reward":1200},
	{"id":"DRIFT_1500","title":"Controlled Angle","description":"Earn 1,500 drift points.","kind":"drift","target":1500.0,"reward":900},
	{"id":"DISCOVER_3","title":"Explorer","description":"Discover three districts and roadside finds.","kind":"districts","target":3.0,"reward":1500},
	{"id":"EVENT_1","title":"First Start","description":"Complete a driving event.","kind":"events","target":1.0,"reward":1000},
	{"id":"HIDDEN_4","title":"Treasure Hunter","description":"Find four hidden collectibles.","kind":"collectibles","target":4.0,"reward":1800},
	{"id":"SPEED_300","title":"Velocity","description":"Record a speed of 300 km/h.","kind":"speed","target":300.0,"reward":2200},
	{"id":"SHOWROOM_10","title":"Growing Collection","description":"Own ten showroom vehicles.","kind":"showroom","target":10.0,"reward":2000},
	{"id":"MEET_1","title":"Meet the Community","description":"Attend a Harbor City car meet.","kind":"meets","target":1.0,"reward":1300}
]
var director: Node
var garage: Node
var world: Node
var player: Node
var daily_streak := 0
var last_daily_date := ""
var total_drift_points := 0
var total_contracts_completed := 0
var highest_speed_kmh := 0.0
var earned_title := ""
var title_reward_claimed := false
var claimed_achievements: Array[String] = []
var contract_progress: Dictionary = {}
var contract_claimed: Dictionary = {}
var _last_distance := 0.0
var _last_drift := 0
var _save_clock := 0.0
var _hidden_tunnel_awarded := false
var _hidden_garage_awarded := false
var _lighthouse_awarded := false

func setup(game_director: Node, garage_manager: Node, world_systems: Node, vehicle: Node) -> void:
	director = game_director
	garage = garage_manager
	world = world_systems
	player = vehicle
	_load()
	_last_distance = float(director.get("total_distance_km"))
	_last_drift = int(world.call("get_drift_score"))
	for contract in CONTRACTS:
		var key := str(contract.id)
		if not contract_progress.has(key):
			contract_progress[key] = 0.0
		if not contract_claimed.has(key):
			contract_claimed[key] = false
	if director.has_signal("district_discovered"):
		director.district_discovered.connect(_on_district_discovered)

func _process(delta: float) -> void:
	if not is_instance_valid(director) or not is_instance_valid(world):
		return
	var current_speed := absf(float(player.get("forward_speed"))) * 3.6
	highest_speed_kmh = maxf(highest_speed_kmh, current_speed)
	var distance := float(director.get("total_distance_km"))
	contract_progress["DISTANCE_5"] = maxf(float(contract_progress.get("DISTANCE_5", 0.0)), distance)
	var drift := int(world.call("get_drift_score"))
	total_drift_points += maxi(0, drift - _last_drift)
	_last_drift = drift
	contract_progress["DRIFT_1500"] = float(total_drift_points)
	contract_progress["DISCOVER_3"] = float((director.get("discovered_districts") as Array).size())
	contract_progress["EVENT_1"] = float(world.call("get_events_completed"))
	contract_progress["HIDDEN_4"] = float(world.call("get_collectible_count"))
	contract_progress["SPEED_300"] = highest_speed_kmh
	contract_progress["SHOWROOM_10"] = float(garage.call("get_owned_showroom_count"))
	contract_progress["MEET_1"] = float(world.call("get_car_meets_completed"))
	if int(world.call("get_collectible_count")) >= 1 and not _hidden_garage_awarded:
		_hidden_garage_awarded = true
		garage.call("acquire_special_vehicle", "LEG-01")
		notification_requested.emit("Hidden garage discovered: Kuro Skyline R34 unlocked.")
	if int(world.call("get_collectible_count")) >= 4 and not _lighthouse_awarded:
		_lighthouse_awarded = true
		garage.call("acquire_special_vehicle", "MYT-01")
		notification_requested.emit("Lighthouse vault discovered: Solstice McLaren F1 unlocked.")
	if int(world.call("get_collectible_count")) >= 8 and not _hidden_tunnel_awarded:
		_hidden_tunnel_awarded = true
		garage.call("acquire_special_vehicle", "LEG-07")
		notification_requested.emit("Hidden workshop discovered: Yamato NSX-R GT unlocked.")
	_check_achievements(distance)
	_save_clock += delta
	if _save_clock >= 30.0:
		_save_clock = 0.0
		_save()

func claim_daily_checkin() -> int:
	var today := _today_key()
	if today == last_daily_date:
		notification_requested.emit("Daily check-in already claimed today.")
		return 0
	var date := Time.get_date_dict_from_system()
	if last_daily_date != "":
		var previous := _date_key_to_dict(last_daily_date)
		var previous_unix := Time.get_unix_time_from_datetime_dict(previous)
		var today_unix := Time.get_unix_time_from_datetime_dict(date)
		if int((today_unix - previous_unix) / 86400.0) == 1:
			daily_streak = mini(daily_streak + 1, DAILY_REWARDS.size())
		else:
			daily_streak = 1
	else:
		daily_streak = 1
	last_daily_date = today
	var reward: int = int(DAILY_REWARDS[daily_streak - 1])
	director.call("award_credits", reward)
	_save()
	notification_requested.emit("Daily reward claimed: %d credits." % reward)
	progression_changed.emit()
	return reward

func claim_contract(contract_id: String) -> bool:
	for contract in CONTRACTS:
		if str(contract.id) != contract_id:
			continue
		if bool(contract_claimed.get(contract_id, false)):
			return false
		if float(contract_progress.get(contract_id, 0.0)) < float(contract.target):
			return false
		contract_claimed[contract_id] = true
		total_contracts_completed += 1
		director.call("award_credits", int(contract.reward))
		_save()
		notification_requested.emit("Contract completed: %s" % str(contract.title))
		progression_changed.emit()
		return true
	return false

func get_contracts() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for contract in CONTRACTS:
		var row: Dictionary = contract.duplicate(true)
		row["progress"] = float(contract_progress.get(str(contract.id), 0.0))
		row["claimed"] = bool(contract_claimed.get(str(contract.id), false))
		result.append(row)
	return result

func get_daily_reward_preview() -> int:
	return DAILY_REWARDS[clampi(daily_streak, 0, DAILY_REWARDS.size() - 1)]

func _on_district_discovered(district_name: String) -> void:
	notification_requested.emit("District discovered: %s" % district_name)
	if district_name == "Sakura Coast":
		garage.call("acquire_special_vehicle", "LEG-02")

func _check_achievements(distance: float) -> void:
	if distance >= 10.0:
		_unlock_achievement("ROAD_TRIP_10", "10 km Road Trip")
	if total_drift_points >= 5000:
		_unlock_achievement("DRIFT_MASTER", "Drift Specialist")
	if is_instance_valid(garage) and int(garage.call("get_owned_count")) >= 50:
		_unlock_achievement("COLLECTOR_50", "Showroom Collector")
	if is_instance_valid(garage) and int(garage.call("get_owned_count")) >= 70 and not title_reward_claimed:
		title_reward_claimed = true
		earned_title = "The Eternal Automotive Legend"
		director.call("award_credits", 10000000)
		notification_requested.emit("THE ETERNAL AUTOMOTIVE LEGEND — 100% COLLECTION COMPLETE. +10,000,000 CR")
		_save()

func _unlock_achievement(key: String, title: String) -> void:
	if claimed_achievements.has(key):
		return
	claimed_achievements.append(key)
	director.call("award_credits", 2500)
	notification_requested.emit("Achievement unlocked: %s (+2,500 CR)" % title)
	_save()

func _today_key() -> String:
	var date := Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [int(date.year), int(date.month), int(date.day)]

func _date_key_to_dict(key: String) -> Dictionary:
	var parts := key.split("-")
	return {"year": int(parts[0]), "month": int(parts[1]), "day": int(parts[2]), "hour": 12, "minute": 0, "second": 0}

func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("career", "daily_streak", daily_streak)
	cfg.set_value("career", "last_daily_date", last_daily_date)
	cfg.set_value("career", "total_drift_points", total_drift_points)
	cfg.set_value("career", "total_contracts_completed", total_contracts_completed)
	cfg.set_value("career", "highest_speed_kmh", highest_speed_kmh)
	cfg.set_value("career", "earned_title", earned_title)
	cfg.set_value("career", "title_reward_claimed", title_reward_claimed)
	cfg.set_value("career", "claimed_achievements", claimed_achievements)
	cfg.set_value("career", "contract_progress", contract_progress)
	cfg.set_value("career", "contract_claimed", contract_claimed)
	SAVE_STORE.save_config(cfg, SAVE_PATH)

func _load() -> void:
	var cfg: ConfigFile = SAVE_STORE.load_config(SAVE_PATH)
	if not bool(cfg.get_value("_save_store", "loaded", false)):
		return
	daily_streak = clampi(int(cfg.get_value("career", "daily_streak", 0)), 0, DAILY_REWARDS.size())
	last_daily_date = str(cfg.get_value("career", "last_daily_date", ""))
	total_drift_points = maxi(0, int(cfg.get_value("career", "total_drift_points", 0)))
	total_contracts_completed = maxi(0, int(cfg.get_value("career", "total_contracts_completed", 0)))
	highest_speed_kmh = maxf(0.0, float(cfg.get_value("career", "highest_speed_kmh", 0.0)))
	earned_title = str(cfg.get_value("career", "earned_title", ""))
	title_reward_claimed = bool(cfg.get_value("career", "title_reward_claimed", false))
	claimed_achievements.assign(cfg.get_value("career", "claimed_achievements", []))
	contract_progress = cfg.get_value("career", "contract_progress", {})
	contract_claimed = cfg.get_value("career", "contract_claimed", {})
