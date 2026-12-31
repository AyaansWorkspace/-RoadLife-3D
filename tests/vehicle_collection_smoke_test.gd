extends SceneTree
## Run with: godot --headless --path . --script res://tests/vehicle_collection_smoke_test.gd

func _initialize() -> void:
	var showroom := RoadLifeVehicleRoster.build()
	var expansion := RoadLifeVehicleExpansionRoster.build()
	var specials := RoadLifeSpecialVehicleRegistry.all_vehicles()
	var collection := RoadLifeVehicleCollection.build_all()
	assert(showroom.size() == 30, "Expected 30 original showroom vehicles")
	assert(expansion.size() == 20, "Expected 20 expansion showroom vehicles")
	assert(specials.size() == 20, "Expected 20 special/completion vehicles")
	assert(collection.size() == 70, "Expected exactly 70 total vehicles")

	var acquisition_counts := {}
	var rarity_counts := {}
	for row in specials:
		var method := str(row.get("acquisition", ""))
		var rarity := str(row.get("rarity", ""))
		acquisition_counts[method] = int(acquisition_counts.get(method, 0)) + 1
		rarity_counts[rarity] = int(rarity_counts.get(rarity, 0)) + 1
	assert(int(acquisition_counts.get("HiddenLocation", 0)) == 4, "Expected four hidden-location vehicles")
	assert(int(acquisition_counts.get("LimitedAuction", 0)) == 4, "Expected four auction-exclusive vehicles")
	assert(int(acquisition_counts.get("ManufacturerContract", 0)) == 4, "Expected four manufacturer-contract vehicles")
	assert(int(acquisition_counts.get("SpecialCollectionChallenge", 0)) == 1, "Expected Hayate SVJ 63 collection challenge")
	assert(int(rarity_counts.get("One-of-One", 0)) == 6, "Expected six One-of-One vehicles")
	assert(int(rarity_counts.get("Completion Reward", 0)) == 1, "Expected one final completion vehicle")

	var ids := {}
	for i in range(collection.size()):
		var spec: RoadLifeVehicleSpec = collection[i]
		assert(not spec.registry_id.is_empty(), "Every vehicle needs a stable registry ID")
		assert(not ids.has(spec.registry_id), "Duplicate vehicle registry ID: " + spec.registry_id)
		ids[spec.registry_id] = true
		assert(spec.design_id == i + 1, "Design IDs must be unique and sequential")
		assert(spec.horsepower > 0.0, "Vehicle horsepower must be positive: " + spec.registry_id)
		assert(spec.mass_kg > 0.0, "Vehicle mass must be positive: " + spec.registry_id)
		assert(spec.max_speed_kmh > 0.0, "Vehicle top speed must be positive: " + spec.registry_id)
		assert(not spec.engine_character.is_empty(), "Vehicle engine identity is missing: " + spec.registry_id)
		assert(not spec.audio_profile.is_empty(), "Vehicle audio identity is missing: " + spec.registry_id)
		assert(not spec.gear_ratios.is_empty(), "Vehicle gear ratios are missing: " + spec.registry_id)
		for ratio in spec.gear_ratios:
			assert(ratio > 0.0, "Gear ratios must be positive: " + spec.registry_id)

	for i in range(50):
		assert(collection[i].showroom_eligible, "First 50 vehicles must be showroom eligible")
	for i in range(50, 70):
		assert(not collection[i].showroom_eligible, "Special vehicles must not be generic showroom purchases")

	var bolide := RoadLifeSpecialVehicleRegistry.find_by_id("OOO-01")
	assert(not bolide.is_empty(), "Vortex Bolide X-01 must exist in the special registry")
	assert(RoadLifeSpecialVehicleRegistry.can_be_purchased("OOO-01") == false, "One-of-One vehicles must not be showroom purchasable")
	assert(RoadLifeSpecialVehicleRegistry.can_be_auctioned("OOO-01") == false, "One-of-One vehicles must not enter auctions")
	assert(RoadLifeSpecialVehicleRegistry.can_be_upgraded("OOO-01") == false, "One-of-One vehicles must not be upgradeable")

	print("RoadLife collection validation passed: 70 unique vehicles; 50 showroom; 4 hidden; 4 auctions; 5 manufacturer/collection challenges; 6 One-of-One; 1 completion reward.")
	quit(0)
