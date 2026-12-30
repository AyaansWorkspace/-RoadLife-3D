class_name RoadLifeSpecialVehicleRegistry
extends RefCounted
## Approved special-vehicle acquisition registry for the bespoke Legendary, Mythical,
## and One-of-One collection. This registry is separate from the 30-car starter roster.
## Includes 19 rarity-based exclusives and one final completion-reward vehicle.

const VEHICLES: Array[Dictionary] = [
	# Legendary — hidden discoveries
	{"id":"LEG-01","name":"Kuro Skyline R34","rarity":"Legendary","difficulty":8,"acquisition":"HiddenLocation","inspiration":"Nissan Skyline GT-R R34","class":"JDM","exclusive":true},
	{"id":"LEG-02","name":"Frostbite Delta Integrale","rarity":"Legendary","difficulty":9,"acquisition":"HiddenLocation","inspiration":"Lancia Delta HF Integrale","class":"Rally","exclusive":true},
	# Mythical — hidden discovery
	{"id":"MYT-01","name":"Solstice McLaren F1","rarity":"Mythical","difficulty":10,"acquisition":"HiddenLocation","inspiration":"McLaren F1","class":"Hypercar","exclusive":true},
	{"id":"LEG-07","name":"Yamato NSX-R GT","rarity":"Legendary","difficulty":9,"acquisition":"HiddenLocation","inspiration":"Honda NSX-R GT","class":"JDM Supercar","exclusive":true},
	# Legendary / Mythical — limited auctions
	{"id":"LEG-03","name":"Aether LFA Nür","rarity":"Legendary","difficulty":8,"acquisition":"LimitedAuction","inspiration":"Lexus LFA Nürburgring Package","class":"Supercar","exclusive":true},
	{"id":"MYT-02","name":"Valiant CLK GTR","rarity":"Mythical","difficulty":9,"acquisition":"LimitedAuction","inspiration":"Mercedes-Benz CLK GTR","class":"Homologation GT","exclusive":true},
	{"id":"MYT-03","name":"Rosso 250 GTO","rarity":"Mythical","difficulty":10,"acquisition":"LimitedAuction","inspiration":"Ferrari 250 GTO","class":"Classic GT","exclusive":true},
	{"id":"MYT-06","name":"Vesper F40 Competizione","rarity":"Mythical","difficulty":10,"acquisition":"LimitedAuction","inspiration":"Ferrari F40","class":"Classic Supercar","exclusive":true},
	# Legendary / Mythical — manufacturer contracts
	{"id":"LEG-04","name":"Silhouette Speedtail","rarity":"Legendary","difficulty":9,"acquisition":"ManufacturerContract","inspiration":"McLaren Speedtail","class":"Hyper GT","exclusive":true},
	{"id":"MYT-04","name":"Carbon Sesto Elemento","rarity":"Mythical","difficulty":10,"acquisition":"ManufacturerContract","inspiration":"Lamborghini Sesto Elemento","class":"Track Hypercar","exclusive":true},
	{"id":"LEG-05","name":"Monarch One-77","rarity":"Legendary","difficulty":9,"acquisition":"ManufacturerContract","inspiration":"Aston Martin One-77","class":"Luxury Supercar","exclusive":true},
	{"id":"MYT-05","name":"Shogun 2000GT","rarity":"Mythical","difficulty":10,"acquisition":"ManufacturerContract","inspiration":"Toyota 2000GT","class":"Classic GT","exclusive":true},
	# Additional approved Legendary dream car
	{"id":"LEG-06","name":"Hayate SVJ 63","rarity":"Legendary","difficulty":9,"acquisition":"SpecialCollectionChallenge","inspiration":"Lamborghini Aventador SVJ 63","class":"V12 Supercar","exclusive":true},
	# One-of-One — never purchasable, auctionable, upgradeable or randomly awarded
	{"id":"OOO-01","name":"Vortex Bolide X-01","rarity":"One-of-One","difficulty":10,"acquisition":"UltimateTrackTrial","inspiration":"Bugatti Bolide","class":"Track Hypercar","exclusive":true,"one_of_one":true},
	{"id":"OOO-02","name":"Apex G63 6x6 Terra","rarity":"One-of-One","difficulty":9,"acquisition":"ExpeditionMastery","inspiration":"Mercedes-AMG G 63 6x6","class":"6x6 Off-road","exclusive":true,"one_of_one":true},
	{"id":"OOO-03","name":"Phantom Jesko RS","rarity":"One-of-One","difficulty":10,"acquisition":"SpeedRecordTrials","inspiration":"Koenigsegg Jesko Absolut","class":"Low-drag Hypercar","exclusive":true,"one_of_one":true},
	{"id":"OOO-04","name":"Imperial Droptail Nocturne","rarity":"One-of-One","difficulty":10,"acquisition":"LuxuryCraftsmanshipSeries","inspiration":"Rolls-Royce Droptail","class":"Coachbuilt Roadster","exclusive":true,"one_of_one":true},
	{"id":"OOO-05","name":"Obsidian Centodieci","rarity":"One-of-One","difficulty":10,"acquisition":"CollectorLegacyChallenge","inspiration":"Bugatti Centodieci","class":"Limited Hypercar","exclusive":true,"one_of_one":true},
	{"id":"OOO-06","name":"Aurelion Zonda One","rarity":"One-of-One","difficulty":10,"acquisition":"PrecisionDrivingMastery","inspiration":"Pagani Zonda","class":"V12 Hypercar","exclusive":true,"one_of_one":true},
	{"id":"FIN-01","name":"Eternal Crown X","rarity":"Completion Reward","difficulty":10,"acquisition":"TheEternalAutomotiveLegend","inspiration":"Original RoadLife ultimate hypercar","class":"Ultimate Hypercar","exclusive":true,"completion_reward":true}
]

static func all_vehicles() -> Array[Dictionary]:
	return VEHICLES.duplicate(true)

static func by_rarity(rarity_name: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for vehicle in VEHICLES:
		if str(vehicle.get("rarity", "")) == rarity_name:
			result.append(vehicle.duplicate(true))
	return result

static func find_by_id(vehicle_id: String) -> Dictionary:
	for vehicle in VEHICLES:
		if str(vehicle.get("id", "")) == vehicle_id:
			return vehicle.duplicate(true)
	return {}

static func can_be_purchased(vehicle_id: String) -> bool:
	var vehicle := find_by_id(vehicle_id)
	return not vehicle.is_empty() and not bool(vehicle.get("one_of_one", false))

static func can_be_auctioned(vehicle_id: String) -> bool:
	var vehicle := find_by_id(vehicle_id)
	return not vehicle.is_empty() and str(vehicle.get("acquisition", "")) == "LimitedAuction"

static func can_be_upgraded(vehicle_id: String) -> bool:
	var vehicle := find_by_id(vehicle_id)
	return not vehicle.is_empty() and not bool(vehicle.get("one_of_one", false))
