extends Node
## Local garage, vehicle selection and simple non-pay-to-win tuning.
signal vehicle_changed(vehicle_name: String)
var player: CharacterBody3D
var director: Node
var vehicle_paths := [
	"res://data/vehicles/kitsune_gt.tres",
	"res://data/vehicles/komori_sport.tres",
	"res://data/vehicles/akari_rally.tres",
	"res://data/vehicles/harbor_touring.tres",
	"res://data/vehicles/tsukiyo_hyper.tres"
]
var selected_index := 0
var owned := [true, false, false, false, false]
var upgrade_level := 0

func setup(vehicle: CharacterBody3D, game_director: Node) -> void:
	player = vehicle
	director = game_director
	var cfg := ConfigFile.new()
	if cfg.load("user://roadlife_garage.cfg") == OK:
		selected_index = clampi(int(cfg.get_value("garage", "selected", 0)), 0, vehicle_paths.size() - 1)
		var loaded_owned: Array = cfg.get_value("garage", "owned", owned)
		owned = [true, false, false, false, false]
		for i in range(mini(owned.size(), loaded_owned.size())):
			owned[i] = bool(loaded_owned[i])
		owned[0] = true
		if not owned[selected_index]:
			selected_index = 0
		upgrade_level = clampi(int(cfg.get_value("garage", "upgrade_level", 0)), 0, 5)
	_apply_selected()

func next_vehicle() -> void:
	for step in range(1, vehicle_paths.size() + 1):
		var candidate := (selected_index + step) % vehicle_paths.size()
		if owned[candidate]:
			selected_index = candidate
			_apply_selected()
			return

func purchase_next_vehicle() -> bool:
	for i in range(vehicle_paths.size()):
		if not owned[i]:
			var price := 1800 + i * 2400
			if int(director.get("credits")) < price:
				return false
			director.call("spend_credits", price)
			owned[i] = true
			selected_index = i
			_apply_selected()
			return true
	return false

func get_selected_name() -> String:
	var spec := load(vehicle_paths[selected_index]) as RoadLifeVehicleSpec
	return spec.display_name if spec != null else "Unknown vehicle"

func service_repair() -> bool:
	var damage_value := float(player.get("damage"))
	if damage_value <= 0.0:
		return false
	if not director.call("spend_credits", 150):
		return false
	player.call("repair")
	return true

func service_refuel() -> bool:
	var current_fuel := float(player.get("fuel"))
	var capacity := float(player.get("fuel_capacity"))
	var cost := int(ceil(maxf(0.0, capacity - current_fuel) * 3.0))
	if cost <= 0 or not director.call("spend_credits", cost):
		return false
	player.call("refuel")
	return true

func purchase_performance_upgrade() -> bool:
	if upgrade_level >= 5:
		return false
	var price := 900 + upgrade_level * 700
	if int(director.get("credits")) < price:
		return false
	director.call("spend_credits", price)
	upgrade_level += 1
	_apply_selected()
	return true

func _apply_selected() -> void:
	var spec := load(vehicle_paths[selected_index]) as RoadLifeVehicleSpec
	if is_instance_valid(player) and spec != null:
		player.call("apply_vehicle_spec", spec)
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
	cfg.save("user://roadlife_garage.cfg")
