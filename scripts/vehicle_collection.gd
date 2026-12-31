class_name RoadLifeVehicleCollection
extends RefCounted
## Builds the complete 70-vehicle catalogue: 50 showroom, 19 special exclusives,
## and one final completion-reward vehicle.

static func build_all() -> Array[RoadLifeVehicleSpec]:
	var result: Array[RoadLifeVehicleSpec] = []
	var showroom := RoadLifeVehicleRoster.build()
	var expansion := RoadLifeVehicleExpansionRoster.build()
	for i in range(showroom.size()):
		var spec := showroom[i]
		spec.registry_id = "SHOW-%02d" % (i + 1)
		spec.rarity = "Showroom"
		spec.acquisition_method = "ShowroomPurchase"
		spec.showroom_eligible = true
		result.append(spec)
	for i in range(expansion.size()):
		var spec := expansion[i]
		spec.registry_id = "SHOW-%02d" % (showroom.size() + i + 1)
		spec.rarity = "Showroom"
		spec.acquisition_method = "ShowroomPurchase"
		spec.showroom_eligible = true
		result.append(spec)
	var special := RoadLifeSpecialVehicleRegistry.all_vehicles()
	for i in range(special.size()):
		result.append(_special_to_spec(special[i], 51 + i))
	return result

static func _special_to_spec(row: Dictionary, design_id: int) -> RoadLifeVehicleSpec:
	var spec := RoadLifeVehicleSpec.new()
	spec.display_name = str(row.get("name", "Unknown Special"))
	spec.vehicle_class = str(row.get("class", "Special"))
	spec.registry_id = str(row.get("id", ""))
	spec.rarity = str(row.get("rarity", "Special"))
	spec.acquisition_method = str(row.get("acquisition", "SpecialChallenge"))
	spec.showroom_eligible = false
	var cls := spec.vehicle_class.to_lower()
	var hp := 720.0
	var torque := 760.0
	var mass := 1480.0
	var top := 345.0
	var length := 4.65
	var width := 2.02
	var height := 1.22
	var wheelbase := 2.78
	var track := 1.74
	var radius := 0.36
	var drive := "AWD"
	var trans := "Dual Clutch"
	if cls.contains("off-road") or cls.contains("6x6"):
		hp = 560.0
		torque = 900.0
		mass = 2860.0
		top = 205.0
		length = 5.35
		width = 2.08
		height = 1.92
		wheelbase = 3.45
		track = 1.82
		radius = 0.49
		drive = "AWD"
		trans = "Automatic"
	elif cls.contains("roadster"):
		hp = 600.0
		torque = 720.0
		mass = 1780.0
		top = 320.0
		length = 5.05
		width = 2.02
		height = 1.22
		wheelbase = 3.05
		track = 1.76
		radius = 0.38
		drive = "RWD"
		trans = "Dual Clutch"
	elif cls.contains("classic"):
		hp = 420.0
		torque = 480.0
		mass = 1240.0
		top = 295.0
		length = 4.38
		width = 1.86
		height = 1.25
		wheelbase = 2.55
		track = 1.62
		radius = 0.35
		drive = "RWD"
		trans = "Manual"
	# Distinctive special-car profiles prevent the exclusive collection from sharing one generic tune.
	match spec.registry_id:
		"OOO-01":
			hp = 1578.0
			torque = 1600.0
			mass = 1240.0
			top = 500.0
			length = 4.76
			width = 2.02
			height = 1.18
			wheelbase = 2.75
			track = 1.80
			drive = "AWD"
			trans = "Dual Clutch"
			spec.engine_redline_rpm = 8500.0
			spec.engine_character = "quad_turbo_w16"
			spec.audio_profile = "w16_quad_turbo"
			spec.aerodynamic_downforce = 2.35
		"LEG-06":
			hp = 770.0
			torque = 720.0
			mass = 1525.0
			top = 350.0
			length = 4.94
			width = 2.10
			height = 1.14
			wheelbase = 2.70
			track = 1.78
			drive = "AWD"
			trans = "Dual Clutch"
			spec.engine_redline_rpm = 8500.0
			spec.engine_character = "high_revving_v12"
			spec.audio_profile = "v12_naturally_aspirated"
			spec.aerodynamic_downforce = 1.65
		"OOO-02":
			hp = 585.0
			torque = 850.0
			mass = 4100.0
			top = 210.0
			length = 5.88
			width = 2.10
			height = 2.05
			wheelbase = 3.90
			track = 1.88
			radius = 0.52
			drive = "AWD"
			trans = "Automatic"
			spec.engine_character = "torque_v8"
			spec.audio_profile = "v8_offroad"
		"OOO-03":
			hp = 1600.0
			torque = 1500.0
			mass = 1390.0
			top = 500.0
			length = 4.85
			width = 2.03
			height = 1.20
			wheelbase = 2.70
			track = 1.75
			drive = "RWD"
			trans = "Dual Clutch"
			spec.engine_redline_rpm = 8500.0
			spec.engine_character = "twin_turbo_v8"
			spec.audio_profile = "flat_plane_v8"
			spec.aerodynamic_downforce = 1.35
		"OOO-04":
			hp = 600.0
			torque = 840.0
			mass = 2800.0
			top = 250.0
			length = 5.30
			width = 2.00
			height = 1.42
			wheelbase = 3.20
			track = 1.72
			drive = "RWD"
			trans = "Automatic"
			spec.engine_character = "luxury_twin_turbo_v12"
			spec.audio_profile = "refined_v12"
		"OOO-05":
			hp = 1600.0
			torque = 1600.0
			mass = 1977.0
			top = 380.0
			length = 4.54
			width = 2.04
			height = 1.21
			wheelbase = 2.71
			track = 1.74
			drive = "AWD"
			trans = "Dual Clutch"
			spec.engine_character = "quad_turbo_w16"
			spec.audio_profile = "w16_quad_turbo"
			spec.aerodynamic_downforce = 1.55
		"OOO-06":
			hp = 760.0
			torque = 780.0
			mass = 1250.0
			top = 350.0
			length = 4.44
			width = 2.02
			height = 1.13
			wheelbase = 2.65
			track = 1.74
			drive = "RWD"
			trans = "Manual"
			spec.engine_redline_rpm = 7800.0
			spec.engine_character = "high_revving_v12"
			spec.audio_profile = "v12_naturally_aspirated"
			spec.aerodynamic_downforce = 1.25
	spec.horsepower = hp
	spec.torque_nm = torque
	spec.mass_kg = mass
	spec.max_speed_kmh = top
	spec.acceleration_mps2 = 6.8 + hp / 150.0
	spec.braking_mps2 = 13.0
	spec.steering_response = 1.2
	spec.lateral_grip = 10.0
	spec.handbrake_grip = 2.35 if drive == "RWD" else 2.0
	spec.fuel_capacity_l = 72.0
	spec.drivetrain = drive
	spec.transmission = trans
	spec.design_id = design_id
	spec.body_length_m = length
	spec.body_width_m = width
	spec.body_height_m = height
	spec.wheelbase_m = wheelbase
	spec.track_width_m = track
	spec.wheel_radius_m = radius
	spec.cabin_length_m = 2.0
	spec.cabin_height_m = 1.34
	spec.front_design = cls
	spec.rear_design = cls
	spec.drift_grip_multiplier = 0.44 if drive == "RWD" else 0.58
	spec.final_drive_ratio = 3.65 if cls.contains("track") or cls.contains("racing") else 3.35
	if spec.engine_character == "balanced":
		spec.engine_character = "high_torque" if hp / maxf(mass, 1.0) < 0.36 else "high_output"
	if spec.audio_profile == "sport_v6":
		spec.audio_profile = "v8_turbo" if hp > 900.0 else ("v12" if hp > 650.0 else "sport_v6")
	spec.vehicle_identity_tag = spec.registry_id.to_lower()
	return spec

static func showroom_count() -> int:
	return 50

static func total_count() -> int:
	return build_all().size()
