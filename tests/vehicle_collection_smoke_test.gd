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
	var ids := {}
	for i in range(collection.size()):
		var spec: RoadLifeVehicleSpec = collection[i]
		assert(not spec.registry_id.is_empty(), "Every vehicle needs a stable registry ID")
		assert(not ids.has(spec.registry_id), "Duplicate vehicle registry ID: " + spec.registry_id)
		ids[spec.registry_id] = true
		assert(spec.design_id == i + 1, "Design IDs must be unique and sequential")
	for i in range(50):
		assert(collection[i].showroom_eligible, "First 50 vehicles must be showroom eligible")
	for i in range(50, 70):
		assert(not collection[i].showroom_eligible, "Special vehicles must not be generic showroom purchases")
	print("RoadLife collection smoke test passed: 30 + 20 + 20 = 70 unique vehicles.")
	quit(0)
