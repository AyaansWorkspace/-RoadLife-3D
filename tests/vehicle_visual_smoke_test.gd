extends SceneTree
## Verifies the bespoke Vortex Bolide scene builds its core visual and interaction nodes.

func _initialize() -> void:
	var packed := load("res://scenes/vehicles/vortex_bolide_x01.tscn") as PackedScene
	assert(packed != null, "Vortex Bolide scene must load")
	var vehicle := packed.instantiate()
	root.add_child(vehicle)
	await process_frame
	assert(vehicle.get_node_or_null("BodyShell") != null, "Bespoke body shell is missing")
	assert(vehicle.get_node_or_null("SteeringWheel") != null, "Cockpit steering wheel is missing")
	assert(vehicle.get_node_or_null("GearLeverPivot") != null, "Gear lever pivot is missing")
	assert(vehicle.get_node_or_null("DoorLeftPivot") != null, "Left opening panel pivot is missing")
	assert(vehicle.get_node_or_null("DoorRightPivot") != null, "Right opening panel pivot is missing")
	assert(vehicle.get_node_or_null("HoodPivot") != null, "Front clamshell pivot is missing")
	assert(vehicle.get_node_or_null("TrunkPivot") != null, "Rear engine cover pivot is missing")
	assert(vehicle.get_node_or_null("SunroofPivot") != null, "Canopy vent pivot is missing")
	for wheel_name in ["WheelFL", "WheelFR", "WheelRL", "WheelRR"]:
		var wheel := vehicle.get_node_or_null(wheel_name) as Node3D
		assert(wheel != null, "Missing wheel assembly: " + wheel_name)
		assert(wheel.get_node_or_null("Tyre") != null, "Missing tyre mesh: " + wheel_name)
		assert(wheel.get_node_or_null("VentilatedBrakeDisc") != null, "Missing brake disc: " + wheel_name)
	var x_lamps := vehicle.find_children("XHeadlightBarA", "MeshInstance3D", true, false)
	assert(x_lamps.size() == 2, "Both signature X-headlight assemblies must exist")
	var spokes := vehicle.find_children("ForgedAlloySpoke_*", "MeshInstance3D", true, false)
	assert(spokes.size() >= 20, "All four wheels must have detailed five-spoke rims")
	var brake_discs := vehicle.find_children("VentilatedBrakeDisc", "MeshInstance3D", true, false)
	assert(brake_discs.size() == 4, "All four wheels must have ventilated brake discs")
	var steering_spokes := vehicle.find_children("SteeringWheelSpoke_*", "MeshInstance3D", true, false)
	assert(steering_spokes.size() == 3, "Cockpit steering wheel must have three spokes")
	var cockpit_gauges := vehicle.find_children("CockpitGaugeRing", "MeshInstance3D", true, false)
	assert(cockpit_gauges.size() == 2, "Cockpit must have two instrument gauge rings")
	print("Vortex Bolide visual smoke test passed.")
	quit(0)
