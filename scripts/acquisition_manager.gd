extends Node
## Deterministic special-vehicle acquisition board: hidden finds, auctions,
## manufacturer challenges, One-of-One mastery and final collection completion.
signal acquisition_notice(message: String)
var garage: Node
var director: Node
var world: Node
var player: Node
var progression: Node
const AUCTION_PRICES := {
	"LEG-03": 85000,
	"MYT-02": 120000,
	"MYT-03": 160000,
	"MYT-06": 105000
}
const CONTRACT_IDS := ["LEG-04", "MYT-04", "LEG-05", "MYT-05", "LEG-06"]
const ONE_OF_ONE_IDS := ["OOO-01", "OOO-02", "OOO-03", "OOO-04", "OOO-05", "OOO-06"]

func setup(garage_manager: Node, game_director: Node, world_systems: Node, vehicle: Node, career: Node) -> void:
	garage = garage_manager
	director = game_director
	world = world_systems
	player = vehicle
	progression = career

func get_board() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for row in RoadLifeSpecialVehicleRegistry.all_vehicles():
		var id := str(row.id)
		rows.append({
			"id": id,
			"name": str(row.name),
			"rarity": str(row.rarity),
			"method": str(row.acquisition),
			"owned": _is_owned(id),
			"eligible": _is_eligible(row),
			"price": int(AUCTION_PRICES.get(id, 0)),
			"requirement": _requirement_text(id)
		})
	return rows

func attempt_acquire(vehicle_id: String) -> bool:
	var row := RoadLifeSpecialVehicleRegistry.find_by_id(vehicle_id)
	if row.is_empty() or _is_owned(vehicle_id):
		return false
	if not _is_eligible(row):
		acquisition_notice.emit("Requirement not completed: " + _requirement_text(vehicle_id))
		return false
	if AUCTION_PRICES.has(vehicle_id):
		var price := int(AUCTION_PRICES[vehicle_id])
		if not director.call("spend_credits", price):
			acquisition_notice.emit("Insufficient credits for this auction.")
			return false
	if garage.call("acquire_special_vehicle", vehicle_id):
		acquisition_notice.emit("Acquired: " + str(row.name))
		return true
	return false

func _is_owned(vehicle_id: String) -> bool:
	var specs: Array = garage.get("vehicle_specs")
	var owned: Array = garage.get("owned")
	for i in range(mini(specs.size(), owned.size())):
		if str(specs[i].registry_id) == vehicle_id:
			return bool(owned[i])
	return false

func _is_eligible(row: Dictionary) -> bool:
	var id := str(row.id)
	var distance := float(director.get("total_distance_km"))
	var districts := (director.get("discovered_districts") as Array).size()
	var drift := int(progression.get("total_drift_points"))
	var collectibles := int(world.call("get_collectible_count"))
	var speed := float(progression.get("highest_speed_kmh"))
	var owned_count := int(garage.call("get_owned_count"))
	var showroom_owned := int(garage.call("get_owned_showroom_count"))
	if AUCTION_PRICES.has(id):
		match id:
			"LEG-03": return distance >= 15.0 and districts >= 2 and showroom_owned >= 8
			"MYT-02": return distance >= 35.0 and drift >= 2500 and showroom_owned >= 15
			"MYT-03": return speed >= 250.0 and collectibles >= 4 and showroom_owned >= 25
			"MYT-06": return distance >= 50.0 and drift >= 5000 and districts >= 4 and showroom_owned >= 35
		return false
	match id:
		"LEG-01", "LEG-02", "LEG-07":
			return false # Hidden discoveries are granted by their world triggers.
		"LEG-04": return distance >= 20.0
		"MYT-04": return drift >= 3000
		"LEG-05": return districts >= 3
		"MYT-05": return districts >= 4
		"LEG-06": return distance >= 30.0 and drift >= 2500
		"OOO-01": return distance >= 100.0 and drift >= 10000
		"OOO-02": return collectibles >= 3 and distance >= 25.0
		"OOO-03": return speed >= 300.0
		"OOO-04": return showroom_owned >= 50
		"OOO-05": return collectibles >= 8
		"OOO-06": return drift >= 20000
		"FIN-01": return owned_count >= 69 and distance >= 100.0 and drift >= 20000
	return false

func _requirement_text(id: String) -> String:
	if AUCTION_PRICES.has(id):
		var auction_requirement := "Auction listing — fixed bid: %d CR. " % int(AUCTION_PRICES[id])
		match id:
			"LEG-03": return auction_requirement + "Drive 15 km, discover 2 districts and own 8 showroom cars."
			"MYT-02": return auction_requirement + "Drive 35 km, earn 2,500 drift points and own 15 showroom cars."
			"MYT-03": return auction_requirement + "Reach 250 km/h, find 4 collectibles and own 25 showroom cars."
			"MYT-06": return auction_requirement + "Drive 50 km, earn 5,000 drift points, discover 4 districts and own 35 showroom cars."
		return auction_requirement + "Complete the auction entry requirements."
	match id:
		"LEG-01": return "Discover the hidden Sakura Coast garage."
		"LEG-02": return "Discover the Sakura Coast district."
		"MYT-01": return "Find the hidden lighthouse vault."
		"LEG-07": return "Find the hidden coastal tunnel workshop."
		"LEG-04": return "Drive 20 km."
		"MYT-04": return "Earn 3,000 drift points."
		"LEG-05": return "Discover 3 districts."
		"MYT-05": return "Discover 4 districts."
		"LEG-06": return "Drive 30 km and earn 2,500 drift points."
		"OOO-01": return "Drive 100 km and earn 10,000 drift points."
		"OOO-02": return "Collect 3 hidden tokens and drive 25 km."
		"OOO-03": return "Reach 300 km/h."
		"OOO-04": return "Own 50 showroom vehicles."
		"OOO-05": return "Collect all 8 hidden tokens."
		"OOO-06": return "Earn 20,000 drift points."
		"FIN-01": return "Own the other 69 vehicles, drive 100 km and earn 20,000 drift points."
	return "Complete its dedicated challenge."

