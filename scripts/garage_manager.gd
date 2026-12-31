extends Node
## Local garage, vehicle selection and simple non-pay-to-win tuning.
signal vehicle_changed(vehicle_name: String)
const SAVE_PATH := "user://roadlife_garage.cfg"
const SAVE_STORE := preload("res://scripts/save_store.gd")
var vehicle_specs: Array[RoadLifeVehicleSpec] = []
var selected_index := 0
var owned: Array[bool] = []
var upgrade_level := 0
var upgrade_levels: Dictionary = {}
var vehicle_customizations: Dictionary = {}
var player: CharacterBody3D
var director: Node
var world_systems: Node

func setup(vehicle: CharacterBody3D, game_director: Node, world: Node = null) -> void:
	player = vehicle
	director = game_director
	world_systems = world
	vehicle_specs = RoadLifeVehicleCollection.build_all()
	owned.resize(vehicle_specs.size())
	owned.fill(false)
	owned[0] = true
	var cfg: ConfigFile = SAVE_STORE.load_config(SAVE_PATH)
	if bool(cfg.get_value("_save_store", "loaded", false)):
		selected_index = clampi(int(cfg.get_value("garage", "selected", 0)), 0, vehicle_specs.size() - 1)
		var loaded_owned: Array = cfg.get_value("garage", "owned", owned)
		for i in range(mini(owned.size(), loaded_owned.size())):
			owned[i] = bool(loaded_owned[i])
		owned[0] = true
		if not owned[selected_index]:
			selected_index = 0
		upgrade_level = clampi(int(cfg.get_value("garage", "upgrade_level", 0)), 0, 5)
		upgrade_levels = cfg.get_value("garage", "upgrade_levels", {})
		vehicle_customizations = cfg.get_value("garage", "vehicle_customizations", {})
	_apply_selected()

func next_vehicle() -> void:
	for step in range(1, vehicle_specs.size() + 1):
		var candidate := (selected_index + step) % vehicle_specs.size()
		if owned[candidate]:
			selected_index = candidate
			_apply_selected()
			return

func purchase_next_vehicle() -> bool:
	for i in range(mini(RoadLifeVehicleCollection.showroom_count(), vehicle_specs.size())):
		if not owned[i] and vehicle_specs[i].showroom_eligible:
			var price := 1800 + i * 1200
			if int(director.get("credits")) < price:
				return false
			director.call("spend_credits", price)
			owned[i] = true
			selected_index = i
			_apply_selected()
			return true
	return false


func acquire_special_vehicle(registry_id: String) -> bool:
	for i in range(vehicle_specs.size()):
		if vehicle_specs[i].registry_id == registry_id and not owned[i]:
			owned[i] = true
			selected_index = i
			_apply_selected()
			return true
	return false

func get_collection_count() -> int:
	return vehicle_specs.size()

func get_locked_special_count() -> int:
	var count := 0
	for i in range(vehicle_specs.size()):
		if not vehicle_specs[i].showroom_eligible and not owned[i]:
			count += 1
	return count

func get_selected_name() -> String:
	return vehicle_specs[selected_index].display_name if not vehicle_specs.is_empty() else "Unknown vehicle"

func get_vehicle_count() -> int:
	return vehicle_specs.size()

func get_owned_count() -> int:
	var count := 0
	for is_owned in owned:
		if is_owned:
			count += 1
	return count

func get_owned_showroom_count() -> int:
	var count := 0
	for i in range(mini(vehicle_specs.size(), owned.size())):
		if vehicle_specs[i].showroom_eligible and owned[i]:
			count += 1
	return count

func get_vehicle_class() -> String:
	return vehicle_specs[selected_index].vehicle_class if not vehicle_specs.is_empty() else "Unknown"

func service_repair() -> bool:
	if not is_instance_valid(world_systems) or not bool(world_systems.call("is_near_service_station")):
		return false
	if float(player.get("damage")) <= 0.0 or not director.call("spend_credits", 150):
		return false
	player.call("repair")
	return true

func service_refuel() -> bool:
	if not is_instance_valid(world_systems) or not bool(world_systems.call("is_near_service_station")):
		return false
	var cost := int(ceil(maxf(0.0, float(player.get("fuel_capacity")) - float(player.get("fuel"))) * 3.0))
	if cost <= 0 or not director.call("spend_credits", cost):
		return false
	player.call("refuel")
	return true


func cycle_selected_paint() -> bool:
	if vehicle_specs.is_empty():
		return false
	var colors := [
		Color(0.82, 0.035, 0.025),
		Color(0.025, 0.13, 0.48),
		Color(0.68, 0.70, 0.72),
		Color(0.025, 0.03, 0.04),
		Color(0.72, 0.48, 0.12),
		Color(0.92, 0.91, 0.84),
		Color(0.035, 0.34, 0.22)
	]
	var key := vehicle_specs[selected_index].registry_id
	var data: Dictionary = vehicle_customizations.get(key, {})
	var next_index := (int(data.get("paint_index", -1)) + 1) % colors.size()
	if not director.call("spend_credits", 2500):
		return false
	data["paint_index"] = next_index
	data["paint"] = colors[next_index]
	data["livery"] = int(data.get("livery", 0))
	vehicle_customizations[key] = data
	player.call("set_vehicle_customization", colors[next_index], int(data["livery"]), true)
	_save()
	return true

func cycle_selected_livery() -> bool:
	if vehicle_specs.is_empty():
		return false
	var key := vehicle_specs[selected_index].registry_id
	var data: Dictionary = vehicle_customizations.get(key, {})
	var next_style := (int(data.get("livery", 0)) + 1) % 4
	if not director.call("spend_credits", 3500):
		return false
	data["paint_index"] = int(data.get("paint_index", -1))
	data["paint"] = data.get("paint", Color(0.58, 0.055, 0.035))
	data["livery"] = next_style
	vehicle_customizations[key] = data
	player.call("set_vehicle_customization", data["paint"], next_style, bool(data.has("paint_index") and int(data["paint_index"]) >= 0))
	_save()
	return true

func purchase_performance_upgrade() -> bool:
	if vehicle_specs.is_empty() or not RoadLifeSpecialVehicleRegistry.can_be_upgraded(vehicle_specs[selected_index].registry_id) and not vehicle_specs[selected_index].showroom_eligible:
		return false
	var vehicle_key := vehicle_specs[selected_index].registry_id
	upgrade_level = clampi(int(upgrade_levels.get(vehicle_key, 0)), 0, 5)
	if upgrade_level >= 5:
		return false
	var price := 900 + upgrade_level * 700
	if int(director.get("credits")) < price:
		return false
	director.call("spend_credits", price)
	upgrade_level += 1
	upgrade_levels[vehicle_key] = upgrade_level
	_apply_selected()
	return true

func _apply_selected() -> void:
	if not is_instance_valid(player) or vehicle_specs.is_empty():
		return
	var spec := vehicle_specs[selected_index]
	player.call("apply_vehicle_spec", spec)
	var customization: Dictionary = vehicle_customizations.get(spec.registry_id, {})
	var saved_paint: Color = customization.get("paint", Color(0.58, 0.055, 0.035))
	player.call("set_vehicle_customization", saved_paint, int(customization.get("livery", 0)), bool(customization.has("paint_index") and int(customization.get("paint_index", -1)) >= 0))
	upgrade_level = clampi(int(upgrade_levels.get(spec.registry_id, 0)), 0, 5)
	for level in range(upgrade_level):
		player.set("acceleration", float(player.get("acceleration")) * 1.06)
		player.set("max_speed", float(player.get("max_speed")) * 1.025)
	vehicle_changed.emit(spec.display_name)
	_save()

func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("garage", "selected", selected_index)
	cfg.set_value("garage", "owned", owned)
	cfg.set_value("garage", "upgrade_level", upgrade_level)
	cfg.set_value("garage", "upgrade_levels", upgrade_levels)
	cfg.set_value("garage", "vehicle_customizations", vehicle_customizations)
	SAVE_STORE.save_config(cfg, SAVE_PATH)
