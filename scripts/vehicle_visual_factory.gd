class_name RoadLifeVehicleVisualFactory
extends RefCounted
## Procedural production-style vehicle blockout replacement.
## Builds a shaped body shell, glazed cabin, trim, lamps, interior and detailed wheel assemblies.

static func build(car: Node3D, spec: RoadLifeVehicleSpec = null, paint_color: Color = Color(0.58, 0.055, 0.035), use_exact_paint: bool = false, livery_style: int = 0) -> void:
	var paint := _material(paint_color, 0.78, 0.22)
	paint.clearcoat_enabled = true
	paint.clearcoat = 0.8
	paint.clearcoat_roughness = 0.12
	if spec != null and not use_exact_paint:
		var palette := [Color(0.58, 0.055, 0.035), Color(0.06, 0.22, 0.42), Color(0.72, 0.72, 0.68), Color(0.12, 0.20, 0.16), Color(0.34, 0.08, 0.38)]
		paint.albedo_color = palette[spec.display_name.length() % palette.size()]
	var glass := _material(Color(0.025, 0.055, 0.075, 0.72), 0.48, 0.12)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	var rubber := _material(Color(0.018, 0.02, 0.023), 0.0, 0.92)
	var alloy := _material(Color(0.58, 0.62, 0.66), 0.82, 0.24)
	var dark_trim := _material(Color(0.025, 0.03, 0.035), 0.18, 0.48)
	var headlamp := _material(Color(0.82, 0.91, 1.0), 0.2, 0.12)
	headlamp.emission_enabled = true
	headlamp.emission = Color(0.58, 0.78, 1.0)
	headlamp.emission_energy_multiplier = 0.8
	var tail_lamp := _material(Color(0.72, 0.018, 0.012), 0.15, 0.2)
	var indicator_material := _material(Color(1.0, 0.42, 0.025), 0.1, 0.22)
	indicator_material.emission_enabled = true
	indicator_material.emission = Color(1.0, 0.24, 0.01)
	indicator_material.emission_energy_multiplier = 0.6
	tail_lamp.emission_enabled = true
	tail_lamp.emission = Color(0.8, 0.015, 0.008)
	tail_lamp.emission_energy_multiplier = 0.65

	var body_stations: Array[Dictionary] = [
		{"z": -2.12, "w": 0.78, "lo": 0.34, "hi": 0.67},
		{"z": -1.72, "w": 0.94, "lo": 0.31, "hi": 0.79},
		{"z": -1.15, "w": 0.98, "lo": 0.31, "hi": 0.84},
		{"z": -0.55, "w": 0.94, "lo": 0.31, "hi": 0.81},
		{"z": 0.65, "w": 0.96, "lo": 0.31, "hi": 0.82},
		{"z": 1.45, "w": 0.98, "lo": 0.31, "hi": 0.78},
		{"z": 2.12, "w": 0.82, "lo": 0.35, "hi": 0.66}
	]
	var design_id := spec.design_id if spec != null else 0
	var length_scale := spec.body_length_m / 4.24 if spec != null else 1.0
	var width_scale := spec.body_width_m / 1.88 if spec != null else 1.0
	var height_scale := spec.body_height_m / 1.34 if spec != null else 1.0
	for i in range(body_stations.size()):
		var station: Dictionary = body_stations[i]
		var phase := float(design_id) * 0.71 + float(i) * 1.17
		station["z"] = float(station.z) * length_scale
		station["w"] = float(station.w) * width_scale * (1.0 + sin(phase) * 0.035)
		station["lo"] = 0.31 + (float(station.lo) - 0.31) * height_scale
		station["hi"] = 0.31 + (float(station.hi) - 0.31) * height_scale
	body_stations[0]["hi"] = float(body_stations[0].hi) * (0.94 + float(design_id % 5) * 0.025)
	body_stations[body_stations.size() - 1]["hi"] = float(body_stations[body_stations.size() - 1].hi) * (0.94 + float((design_id + 2) % 5) * 0.025)
	_add_shell(car, "BodyShell", body_stations, paint)
	_add_box(car, "FrontBumper", Vector3(1.78, 0.20, 0.22), Vector3(0, 0.39, -2.08), dark_trim)
	_add_box(car, "RearBumper", Vector3(1.78, 0.20, 0.22), Vector3(0, 0.40, 2.08), dark_trim)
	_add_box(car, "FrontSplitter", Vector3(1.9, 0.055, 0.34), Vector3(0, 0.29, -2.04), dark_trim)
	_add_box(car, "RearDiffuser", Vector3(1.45, 0.08, 0.28), Vector3(0, 0.29, 2.02), dark_trim)
	_add_box(car, "FrontGrille", Vector3(0.74, 0.17, 0.035), Vector3(0, 0.49, -2.205), dark_trim)
	_add_box(car, "RearPlate", Vector3(0.46, 0.16, 0.035), Vector3(0, 0.53, 2.145), alloy)

	var vehicle_class := spec.vehicle_class.to_lower() if spec != null else "traffic"
	var cabin_stations: Array[Dictionary] = [
		{"z": -1.05, "w": 0.77, "lo": 0.77, "hi": 1.23},
		{"z": -0.55, "w": 0.73, "lo": 0.80, "hi": 1.47},
		{"z": 0.48, "w": 0.73, "lo": 0.80, "hi": 1.47},
		{"z": 1.02, "w": 0.77, "lo": 0.77, "hi": 1.18}
	]
	if vehicle_class == "rally":
		for station in cabin_stations:
			station["hi"] = float(station["hi"]) + 0.08
	elif vehicle_class == "hyper":
		for station in cabin_stations:
			station["hi"] = float(station["hi"]) - 0.08
			station["w"] = float(station["w"]) * 0.96
	var cabin_length_scale := spec.cabin_length_m / 2.07 if spec != null else 1.0
	var cabin_height_scale := spec.cabin_height_m / 1.43 if spec != null else 1.0
	for i in range(cabin_stations.size()):
		var station: Dictionary = cabin_stations[i]
		station["z"] = float(station.z) * cabin_length_scale * length_scale
		station["w"] = float(station.w) * width_scale * (0.96 + float(design_id % 4) * 0.018)
		station["lo"] = 0.77 + (float(station.lo) - 0.77) * cabin_height_scale
		station["hi"] = 0.77 + (float(station.hi) - 0.77) * cabin_height_scale
	_add_shell(car, "GlazedCabin", cabin_stations, glass)
	_add_box(car, "RoofPanel", Vector3(1.30, 0.105, 1.0), Vector3(0, 1.45, -0.02), paint)
	_add_box(car, "RoofRearSpoiler", Vector3(1.25, 0.08, 0.25), Vector3(0, 1.04, 1.83), paint)
	if vehicle_class == "rally":
		_add_box(car, "RallyRoofScoop", Vector3(0.42, 0.16, 0.62), Vector3(0, 1.58, 0.05), dark_trim)
		for side in [-1.0, 1.0]:
			_add_box(car, "RallyFenderFlare", Vector3(0.12, 0.22, 0.82), Vector3(side * 1.0, 0.49, -1.34), paint)
	elif vehicle_class == "touring" or vehicle_class == "hyper":
		_add_box(car, "RearWingBlade", Vector3(1.72, 0.085, 0.38), Vector3(0, 1.30, 1.86), paint)
		for side in [-1.0, 1.0]:
			_add_box(car, "RearWingSupport", Vector3(0.07, 0.34, 0.10), Vector3(side * 0.55, 1.13, 1.79), alloy)
	if vehicle_class == "hyper":
		for side in [-1.0, 1.0]:
			_add_box(car, "FrontCanard", Vector3(0.38, 0.07, 0.26), Vector3(side * 0.78, 0.34, -1.96), dark_trim)
	for side in [-1.0, 1.0]:
		_add_box(car, "A_Pillar", Vector3(0.075, 0.65, 0.10), Vector3(side * 0.70, 1.12, -0.72), paint)
		_add_box(car, "B_Pillar", Vector3(0.075, 0.62, 0.10), Vector3(side * 0.72, 1.12, 0.22), paint)
		_add_box(car, "C_Pillar", Vector3(0.075, 0.54, 0.10), Vector3(side * 0.70, 1.08, 0.86), paint)
		_add_box(car, "SideSkirt", Vector3(0.10, 0.16, 2.25), Vector3(side * 0.96, 0.39, 0.05), dark_trim)
		_add_box(car, "MirrorStem", Vector3(0.08, 0.12, 0.12), Vector3(side * 0.91, 1.08, -0.62), dark_trim)
		_add_box(car, "SideMirror", Vector3(0.24, 0.15, 0.28), Vector3(side * 1.02, 1.13, -0.62), paint)
		_add_box(car, "DoorHandle", Vector3(0.035, 0.045, 0.22), Vector3(side * 0.975, 0.76, 0.36), alloy)

	for side in [-1.0, 1.0]:
		_add_box(car, "Headlamp", Vector3(0.48, 0.16, 0.045), Vector3(side * 0.61, 0.68, -2.17), headlamp)
		_add_box(car, "TailLamp", Vector3(0.53, 0.15, 0.045), Vector3(side * 0.59, 0.70, 2.15), tail_lamp)
		var side_name := "Left" if side < 0.0 else "Right"
		var front_indicator := _add_box(car, "IndicatorFront" + side_name, Vector3(0.14, 0.075, 0.04), Vector3(side * 0.82, 0.66, -2.17), indicator_material)
		front_indicator.visible = false
		var rear_indicator := _add_box(car, "IndicatorRear" + side_name, Vector3(0.14, 0.075, 0.04), Vector3(side * 0.82, 0.66, 2.17), indicator_material)
		rear_indicator.visible = false
		_add_cylinder(car, "ExhaustTip", 0.075, 0.18, Vector3(side * 0.57, 0.34, 2.18), alloy, true)

	_add_box(car, "Dashboard", Vector3(1.52, 0.17, 0.42), Vector3(0, 0.96, -0.80), dark_trim)
	_add_box(car, "CenterConsole", Vector3(0.28, 0.16, 0.76), Vector3(0, 0.76, 0.02), dark_trim)
	var steering_wheel := _add_torus(car, "SteeringWheel", 0.158, 0.192, Vector3(0, 1.035, -0.50), dark_trim, Vector3(72, 0, 0))
	var steering_hub := MeshInstance3D.new()
	steering_hub.name = "SteeringWheelHub"
	var steering_hub_mesh := SphereMesh.new()
	steering_hub_mesh.radius = 0.075
	steering_hub_mesh.height = 0.07
	steering_hub.mesh = steering_hub_mesh
	steering_hub.material_override = alloy
	steering_wheel.add_child(steering_hub)
	for spoke_index in range(3):
		var spoke := MeshInstance3D.new()
		spoke.name = "SteeringWheelSpoke_%d" % spoke_index
		var spoke_mesh := BoxMesh.new()
		spoke_mesh.size = Vector3(0.035, 0.16, 0.035)
		spoke.mesh = spoke_mesh
		spoke.rotation.z = float(spoke_index) * TAU / 3.0
		spoke.material_override = alloy
		steering_wheel.add_child(spoke)
	for seat_x in [-0.40, 0.40]:
		_add_box(car, "SeatBase", Vector3(0.48, 0.16, 0.55), Vector3(seat_x, 0.65, 0.43), dark_trim)
		_add_box(car, "SeatBack", Vector3(0.46, 0.62, 0.18), Vector3(seat_x, 0.96, 0.66), dark_trim)
		_add_box(car, "HeadRest", Vector3(0.25, 0.20, 0.16), Vector3(seat_x, 1.34, 0.69), dark_trim)
	_add_box(car, "InstrumentCluster", Vector3(0.72, 0.15, 0.22), Vector3(0, 1.075, -0.99), dark_trim)
	var gauge_material := _material(Color(0.035, 0.12, 0.15), 0.25, 0.18)
	gauge_material.emission_enabled = true
	gauge_material.emission = Color(0.04, 0.34, 0.46)
	gauge_material.emission_energy_multiplier = 0.32
	for gauge_x in [-0.19, 0.19]:
		_add_torus(car, "CockpitGaugeRing", 0.075, 0.092, Vector3(gauge_x, 1.10, -1.105), alloy, Vector3(90, 0, 0))
		_add_box(car, "CockpitGaugeScreen", Vector3(0.13, 0.075, 0.018), Vector3(gauge_x, 1.10, -1.11), gauge_material)

	var gear_lever := Node3D.new()
	gear_lever.name = "GearLeverPivot"
	gear_lever.position = Vector3(0.18, 0.79, 0.10)
	car.add_child(gear_lever)
	_add_cylinder(gear_lever, "GearLeverStem", 0.025, 0.22, Vector3(0, 0.12, 0), alloy)
	var gear_knob := MeshInstance3D.new()
	gear_knob.name = "GearLeverKnob"
	var knob_mesh := SphereMesh.new()
	knob_mesh.radius = 0.065
	knob_mesh.height = 0.13
	gear_knob.mesh = knob_mesh
	gear_knob.position = Vector3(0, 0.25, 0)
	gear_knob.material_override = dark_trim
	gear_lever.add_child(gear_knob)
	var driver_left_arm := Node3D.new()
	driver_left_arm.name = "DriverLeftArmPivot"
	driver_left_arm.position = Vector3(-0.30, 0.88, -0.35)
	car.add_child(driver_left_arm)
	_add_box(driver_left_arm, "DriverLeftForearm", Vector3(0.13, 0.13, 0.46), Vector3(0.04, 0.02, -0.10), dark_trim)
	var driver_right_arm := Node3D.new()
	driver_right_arm.name = "DriverRightArmPivot"
	driver_right_arm.position = Vector3(0.30, 0.88, -0.35)
	car.add_child(driver_right_arm)
	_add_box(driver_right_arm, "DriverRightForearm", Vector3(0.13, 0.13, 0.46), Vector3(-0.04, 0.02, -0.10), dark_trim)

	var wheelbase := spec.wheelbase_m if spec != null else 2.72
	var track := spec.track_width_m if spec != null else 1.92
	var tyre_radius := spec.wheel_radius_m if spec != null else 0.38
	var wheel_layout: Array[Dictionary] = [
		{"name": "WheelFL", "x": -track * 0.5, "z": -wheelbase * 0.5},
		{"name": "WheelFR", "x": track * 0.5, "z": -wheelbase * 0.5},
		{"name": "WheelRL", "x": -track * 0.5, "z": wheelbase * 0.5},
		{"name": "WheelRR", "x": track * 0.5, "z": wheelbase * 0.5}
	]
	for wheel_data in wheel_layout:
		var wheel := Node3D.new()
		wheel.name = str(wheel_data.name)
		wheel.position = Vector3(float(wheel_data.x), tyre_radius, float(wheel_data.z))
		car.add_child(wheel)
		var tyre := MeshInstance3D.new()
		tyre.name = "Tyre"
		var tyre_mesh := CylinderMesh.new()
		tyre_mesh.top_radius = tyre_radius
		tyre_mesh.bottom_radius = tyre_radius
		tyre_mesh.height = 0.27
		tyre.mesh = tyre_mesh
		tyre.rotation_degrees.z = 90
		tyre.material_override = rubber
		wheel.add_child(tyre)
		var rim := MeshInstance3D.new()
		rim.name = "AlloyRim"
		var rim_mesh := TorusMesh.new()
		rim_mesh.inner_radius = tyre_radius * 0.61
		rim_mesh.outer_radius = tyre_radius * 0.74
		rim.mesh = rim_mesh
		rim.rotation_degrees.x = 90
		rim.material_override = alloy
		tyre.add_child(rim)
		var hub := MeshInstance3D.new()
		var hub_mesh := SphereMesh.new()
		hub_mesh.radius = tyre_radius * 0.22
		hub_mesh.height = tyre_radius * 0.28
		hub.mesh = hub_mesh
		hub.scale = Vector3(1.0, 1.0, 0.55)
		hub.material_override = dark_trim
		tyre.add_child(hub)
		var outward := -1.0 if float(wheel_data.x) < 0.0 else 1.0
		for spoke_index in range(5):
			var spoke := MeshInstance3D.new()
			spoke.name = "ForgedAlloySpoke_%02d" % spoke_index
			var spoke_mesh := BoxMesh.new()
			spoke_mesh.size = Vector3(0.055, tyre_radius * 0.68, 0.052)
			spoke.mesh = spoke_mesh
			spoke.position = Vector3(outward * 0.155, 0.0, 0.0)
			spoke.rotation.x = float(spoke_index) * TAU / 5.0
			spoke.material_override = alloy
			wheel.add_child(spoke)
		var brake_disc := MeshInstance3D.new()
		brake_disc.name = "VentilatedBrakeDisc"
		var disc_mesh := CylinderMesh.new()
		disc_mesh.top_radius = tyre_radius * 0.53
		disc_mesh.bottom_radius = tyre_radius * 0.53
		disc_mesh.height = 0.035
		disc_mesh.radial_segments = 24
		brake_disc.mesh = disc_mesh
		brake_disc.rotation.z = PI * 0.5
		brake_disc.material_override = _material(Color(0.22, 0.25, 0.28), 0.72, 0.42)
		wheel.add_child(brake_disc)
		var caliper := MeshInstance3D.new()
		caliper.name = "PerformanceBrakeCaliper"
		var caliper_mesh := BoxMesh.new()
		caliper_mesh.size = Vector3(0.11, tyre_radius * 0.46, 0.12)
		caliper.mesh = caliper_mesh
		caliper.position = Vector3(outward * 0.19, tyre_radius * 0.30, tyre_radius * 0.18)
		caliper.material_override = _material(Color(0.66, 0.075, 0.025), 0.32, 0.38)
		wheel.add_child(caliper)
	_add_vehicle_identity_details(car, vehicle_class, spec, paint, dark_trim, alloy, headlamp, tail_lamp)
	_add_surface_detail_pass(car, spec, paint, dark_trim, alloy, headlamp, tail_lamp)

	_add_openable_panels(car, spec, paint, dark_trim, alloy)
	_add_livery_details(car, spec, livery_style, alloy)
	RoadLifeVehicleEnhancement.apply(car, spec, paint_color if use_exact_paint else paint.albedo_color)



static func build_traffic_lod(car: Node3D, paint_color: Color) -> void:
	var paint := _material(paint_color, 0.58, 0.32)
	var glass := _material(Color(0.025, 0.055, 0.075), 0.25, 0.22)
	var rubber := _material(Color(0.018, 0.02, 0.023), 0.0, 0.94)
	var alloy := _material(Color(0.52, 0.56, 0.60), 0.75, 0.3)
	var lamp := _material(Color(0.75, 0.88, 1.0), 0.1, 0.15)
	_add_box(car, "TrafficBody", Vector3(1.82, 0.58, 4.05), Vector3(0, 0.62, 0), paint)
	_add_box(car, "TrafficCabin", Vector3(1.42, 0.58, 1.95), Vector3(0, 1.18, 0.05), glass)
	_add_box(car, "TrafficFrontGlass", Vector3(1.30, 0.035, 0.62), Vector3(0, 1.34, -0.82), glass)
	_add_box(car, "TrafficRearGlass", Vector3(1.28, 0.035, 0.48), Vector3(0, 1.34, 0.92), glass)
	for side in [-1.0, 1.0]:
		for z in [-1.28, 1.28]:
			var wheel := MeshInstance3D.new()
			wheel.name = "TrafficWheel"
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.34
			wheel_mesh.bottom_radius = 0.34
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.position = Vector3(side * 0.91, 0.35, z)
			wheel.rotation_degrees.z = 90
			wheel.material_override = rubber
			car.add_child(wheel)
		_add_box(car, "TrafficHeadlamp", Vector3(0.28, 0.10, 0.035), Vector3(side * 0.62, 0.72, -2.04), lamp)
		_add_box(car, "TrafficTailLamp", Vector3(0.28, 0.10, 0.035), Vector3(side * 0.62, 0.72, 2.04), _material(Color(0.72, 0.02, 0.01), 0.1, 0.2))

static func _add_livery_details(car: Node3D, spec: RoadLifeVehicleSpec, style: int, accent_material: Material) -> void:
	if style <= 0:
		return
	var length := spec.body_length_m if spec != null else 4.24
	var width := spec.body_width_m if spec != null else 1.88
	if style == 1:
		for side in [-1.0, 1.0]:
			_add_box(car, "LiveryHoodStripe", Vector3(0.055, 0.025, length * 0.24), Vector3(side * 0.11, 0.885, -length * 0.29), accent_material)
			_add_box(car, "LiveryRoofStripe", Vector3(0.055, 0.025, length * 0.20), Vector3(side * 0.11, 1.52, 0.0), accent_material)
	elif style == 2:
		for side in [-1.0, 1.0]:
			_add_box(car, "LiverySideStripe", Vector3(0.035, 0.065, length * 0.48), Vector3(side * width * 0.49, 0.73, 0.02), accent_material)
	elif style == 3:
		_add_box(car, "LiveryCenterHoodPanel", Vector3(width * 0.48, 0.025, length * 0.25), Vector3(0, 0.89, -length * 0.27), accent_material)
		_add_box(car, "LiveryRearPanel", Vector3(width * 0.42, 0.025, length * 0.12), Vector3(0, 0.84, length * 0.35), accent_material)

static func _add_openable_panels(car: Node3D, spec: RoadLifeVehicleSpec, paint: Material, dark_trim: Material, alloy: Material) -> void:
	var length := spec.body_length_m if spec != null else 4.24
	var width := spec.body_width_m if spec != null else 1.88
	var cabin_height := spec.cabin_height_m if spec != null else 1.43
	for side in [-1.0, 1.0]:
		var door_pivot := Node3D.new()
		door_pivot.name = "DoorLeftPivot" if side < 0.0 else "DoorRightPivot"
		door_pivot.position = Vector3(side * width * 0.47, 0.72, 0.08)
		car.add_child(door_pivot)
		_add_box(door_pivot, "DoorPanel", Vector3(0.075, 0.39, length * 0.23), Vector3(0, 0, length * 0.075), paint)
		_add_box(door_pivot, "DoorLowerTrim", Vector3(0.08, 0.055, length * 0.21), Vector3(side * 0.005, -0.14, length * 0.075), dark_trim)
		_add_box(door_pivot, "DoorHandleDetail", Vector3(0.025, 0.045, 0.18), Vector3(side * 0.045, 0.12, length * 0.075), alloy)
	var hood_pivot := Node3D.new()
	hood_pivot.name = "HoodPivot"
	hood_pivot.position = Vector3(0, 0.82, -length * 0.30)
	car.add_child(hood_pivot)
	_add_box(hood_pivot, "HoodPanel", Vector3(width * 0.72, 0.055, length * 0.29), Vector3(0, 0, -length * 0.13), paint)
	var trunk_pivot := Node3D.new()
	trunk_pivot.name = "TrunkPivot"
	trunk_pivot.position = Vector3(0, 0.78, length * 0.35)
	car.add_child(trunk_pivot)
	_add_box(trunk_pivot, "TrunkPanel", Vector3(width * 0.68, 0.055, length * 0.20), Vector3(0, 0, length * 0.09), paint)
	var sunroof_pivot := Node3D.new()
	sunroof_pivot.name = "SunroofPivot"
	sunroof_pivot.position = Vector3(0, cabin_height + 0.015, 0.0)
	car.add_child(sunroof_pivot)
	_add_box(sunroof_pivot, "SunroofPanel", Vector3(width * 0.34, 0.045, length * 0.16), Vector3(0, 0, 0), dark_trim)

static func _add_vehicle_identity_details(car: Node3D, vehicle_class: String, spec: RoadLifeVehicleSpec, paint: Material, dark_trim: Material, alloy: Material, headlamp: Material, tail_lamp: Material) -> void:
	## Class-specific visual families; these are not bespoke production meshes.
	var length := spec.body_length_m if spec != null else 4.24
	var width := spec.body_width_m if spec != null else 1.88
	var roof_y := spec.cabin_height_m if spec != null else 1.43
	var wheelbase := spec.wheelbase_m if spec != null else 2.62
	var side_offset := width * 0.38
	if vehicle_class.contains("suv") or vehicle_class.contains("off-road"):
		for side in [-1.0, 1.0]:
			_add_box(car, "RoofRail", Vector3(0.075, 0.075, length * 0.38), Vector3(side * side_offset, roof_y + 0.12, 0.05), alloy)
			_add_box(car, "WheelArchCladding", Vector3(0.13, 0.22, 0.86), Vector3(side * width * 0.49, 0.48, -wheelbase * 0.5), dark_trim)
			_add_box(car, "RearWheelArchCladding", Vector3(0.13, 0.22, 0.86), Vector3(side * width * 0.49, 0.48, wheelbase * 0.5), dark_trim)
		_add_box(car, "FrontSkidPlate", Vector3(width * 0.72, 0.09, 0.30), Vector3(0, 0.28, -length * 0.47), alloy)
	elif vehicle_class.contains("wagon"):
		_add_box(car, "WagonRearRoofExtension", Vector3(width * 0.72, 0.10, length * 0.19), Vector3(0, roof_y + 0.025, length * 0.25), paint)
		for side in [-1.0, 1.0]:
			_add_box(car, "WagonRoofRail", Vector3(0.06, 0.07, length * 0.43), Vector3(side * side_offset, roof_y + 0.13, 0.08), alloy)
	elif vehicle_class.contains("muscle"):
		_add_box(car, "MuscleHoodScoop", Vector3(width * 0.24, 0.13, 0.62), Vector3(0, 0.88, -length * 0.28), dark_trim)
		for side in [-1.0, 1.0]:
			_add_box(car, "MuscleSideVent", Vector3(0.035, 0.14, 0.36), Vector3(side * width * 0.49, 0.67, -0.20), alloy)
	elif vehicle_class.contains("hyper") or vehicle_class.contains("supercar") or vehicle_class.contains("track"):
		for side in [-1.0, 1.0]:
			_add_box(car, "AerodynamicSideIntake", Vector3(0.07, 0.30, 0.66), Vector3(side * width * 0.48, 0.70, length * 0.13), dark_trim)
			_add_box(car, "FrontAeroCanard", Vector3(0.34, 0.055, 0.22), Vector3(side * width * 0.40, 0.34, -length * 0.46), dark_trim)
		_add_box(car, "TrackRearWing", Vector3(width * 0.78, 0.075, 0.30), Vector3(0, roof_y * 0.91, length * 0.43), paint)
		for side in [-1.0, 1.0]:
			_add_box(car, "TrackWingMount", Vector3(0.065, 0.28, 0.09), Vector3(side * width * 0.24, roof_y * 0.80, length * 0.40), alloy)
	elif vehicle_class.contains("rally"):
		_add_box(car, "RallyRoofScoop", Vector3(0.40, 0.15, 0.58), Vector3(0, roof_y + 0.08, -0.04), dark_trim)
		for side in [-1.0, 1.0]:
			_add_box(car, "RallyMudFlapFront", Vector3(0.28, 0.28, 0.055), Vector3(side * width * 0.43, 0.30, -wheelbase * 0.5 - 0.34), dark_trim)
			_add_box(car, "RallyMudFlapRear", Vector3(0.28, 0.28, 0.055), Vector3(side * width * 0.43, 0.30, wheelbase * 0.5 + 0.34), dark_trim)
	elif vehicle_class.contains("classic"):
		for side in [-1.0, 1.0]:
			_add_torus(car, "ClassicHeadlampBezel", 0.13, 0.17, Vector3(side * width * 0.31, 0.68, -length * 0.49), alloy, Vector3(90, 0, 0))
		_add_box(car, "ClassicChromeBumper", Vector3(width * 0.82, 0.075, 0.10), Vector3(0, 0.43, -length * 0.49), alloy)
	elif vehicle_class.contains("luxury") or vehicle_class.contains("sedan"):
		for side in [-1.0, 1.0]:
			_add_box(car, "LuxuryBeltlineTrim", Vector3(0.025, 0.035, length * 0.43), Vector3(side * width * 0.49, 0.78, 0.02), alloy)
		_add_box(car, "LuxuryGrilleBar", Vector3(width * 0.27, 0.035, 0.035), Vector3(0, 0.53, -length * 0.49), alloy)
	elif vehicle_class.contains("roadster"):
		for side in [-1.0, 1.0]:
			_add_box(car, "RoadsterRollHoop", Vector3(0.10, 0.34, 0.12), Vector3(side * width * 0.25, roof_y * 0.78, length * 0.18), alloy)
	else:
		_add_box(car, "HoodCenterCrease", Vector3(0.035, 0.025, length * 0.23), Vector3(0, 0.86, -length * 0.29), alloy)
	if vehicle_class.contains("electric"):
		_add_box(car, "EVFrontLightBar", Vector3(width * 0.70, 0.075, 0.045), Vector3(0, 0.72, -length * 0.49), headlamp)
		_add_box(car, "EVClosedFrontPanel", Vector3(width * 0.36, 0.24, 0.045), Vector3(0, 0.49, -length * 0.49), paint)
		_add_box(car, "ChargePort", Vector3(0.09, 0.13, 0.035), Vector3(width * 0.49, 0.78, 0.58), alloy)


static func _add_surface_detail_pass(car: Node3D, spec: RoadLifeVehicleSpec, paint: Material, dark_trim: Material, alloy: Material, headlamp: Material, tail_lamp: Material) -> void:
	## Shared detail pass adds restrained, reusable geometry while keeping each vehicle's
	## class silhouette and dimensions driven by its own RoadLifeVehicleSpec.
	var length := spec.body_length_m if spec != null else 4.24
	var width := spec.body_width_m if spec != null else 1.88
	var wheelbase := spec.wheelbase_m if spec != null else 2.62
	var radius := spec.wheel_radius_m if spec != null else 0.36
	var design_id := spec.design_id if spec != null else 1
	var accent_color := Color(0.04, 0.28, 0.46) if design_id % 3 == 0 else Color(0.72, 0.30, 0.055) if design_id % 3 == 1 else Color(0.36, 0.39, 0.43)
	var accent := _material(accent_color, 0.72, 0.25)
	var brake := _material(Color(0.34, 0.045, 0.025), 0.62, 0.3)
	# Hood character lines and functional-looking heat extraction.
	for side in [-1.0, 1.0]:
		_add_box(car, "HoodCharacterLine", Vector3(0.025, 0.018, length * 0.22), Vector3(side * width * 0.22, 0.858, -length * 0.285), accent)
		_add_box(car, "HoodVent", Vector3(width * 0.075, 0.025, 0.25), Vector3(side * width * 0.29, 0.865, -length * 0.22), dark_trim)
		_add_box(car, "FrontCornerAero", Vector3(0.055, 0.11, 0.31), Vector3(side * width * 0.445, 0.39, -length * 0.445), accent)
		_add_box(car, "RearDiffuserFin", Vector3(0.045, 0.15, 0.32), Vector3(side * width * 0.23, 0.31, length * 0.465), alloy)
	# Front grille slats and rear lower valance create readable depth from a distance.
	for slat in range(4):
		_add_box(car, "FrontGrilleSlat", Vector3(width * 0.29, 0.018, 0.025), Vector3(0, 0.445 + float(slat) * 0.035, -length * 0.492), alloy)
	_add_box(car, "RearValanceAccent", Vector3(width * 0.42, 0.035, 0.035), Vector3(0, 0.48, length * 0.49), accent)
	# A subtle roof centre rib and rear deck strakes vary by design ID.
	if design_id % 4 != 0:
		_add_box(car, "RoofCenterRib", Vector3(0.035, 0.025, length * 0.16), Vector3(0, (spec.cabin_height_m if spec != null else 1.43) + 0.015, 0.02), accent)
	for side in [-1.0, 1.0]:
		_add_box(car, "RearDeckStrake", Vector3(0.035, 0.035, length * 0.10), Vector3(side * width * 0.29, 0.80, length * 0.34), dark_trim)
	# Add brake discs, calipers and restrained spoke bars to the four wheel pivots.
	for wheel_name in ["WheelFL", "WheelFR", "WheelRL", "WheelRR"]:
		var wheel := car.get_node_or_null(NodePath(wheel_name)) as Node3D
		if wheel == null:
			continue
		var disc := MeshInstance3D.new()
		disc.name = "VentilatedBrakeDisc"
		var disc_mesh := CylinderMesh.new()
		disc_mesh.top_radius = radius * 0.62
		disc_mesh.bottom_radius = radius * 0.62
		disc_mesh.height = 0.045
		disc.mesh = disc_mesh
		disc.rotation_degrees.z = 90
		disc.material_override = alloy
		wheel.add_child(disc)
		var caliper := _add_box(wheel, "BrakeCaliper", Vector3(0.10, radius * 0.42, 0.12), Vector3(0.075, radius * 0.18, 0), brake)
		caliper.rotation_degrees.x = 8.0
		for spoke in range(8):
			var angle := TAU * float(spoke) / 8.0
			var spoke_node := _add_box(wheel, "ForgedSpoke", Vector3(0.025, radius * 0.56, 0.025), Vector3(0.095, sin(angle) * radius * 0.30, cos(angle) * radius * 0.30), alloy)
			spoke_node.rotation.x = angle

static func _add_shell(parent: Node3D, node_name: String, stations: Array[Dictionary], material: Material) -> void:
	# Catmull-Rom interpolation adds longitudinal curvature instead of a seven-section angular shell.
	var smooth_stations: Array[Dictionary] = []
	for i in range(stations.size() - 1):
		var p0: Dictionary = stations[maxi(i - 1, 0)]
		var p1: Dictionary = stations[i]
		var p2: Dictionary = stations[i + 1]
		var p3: Dictionary = stations[mini(i + 2, stations.size() - 1)]
		for step in range(8):
			var t := float(step) / 8.0
			var station: Dictionary = {}
			for key in ["z", "w", "lo", "hi"]:
				station[key] = _catmull_rom(float(p0[key]), float(p1[key]), float(p2[key]), float(p3[key]), t)
			station["w"] = maxf(float(station["w"]), 0.05)
			smooth_stations.append(station)
	smooth_stations.append(stations[stations.size() - 1])
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(smooth_stations.size() - 1):
		var pa := _station_points(smooth_stations[i])
		var pb := _station_points(smooth_stations[i + 1])
		for side in range(pa.size()):
			var next := (side + 1) % pa.size()
			_add_quad(tool, pa[side], pb[side], pb[next], pa[next])
	var first: Dictionary = smooth_stations[0]
	var first_points := _station_points(first)
	var first_center := Vector3(0.0, (float(first.lo) + float(first.hi)) * 0.5, float(first.z))
	for i in range(first_points.size()):
		var next := (i + 1) % first_points.size()
		_add_triangle(tool, first_center, first_points[next], first_points[i])
	var last: Dictionary = smooth_stations[smooth_stations.size() - 1]
	var last_points := _station_points(last)
	var last_center := Vector3(0.0, (float(last.lo) + float(last.hi)) * 0.5, float(last.z))
	for i in range(last_points.size()):
		var next := (i + 1) % last_points.size()
		_add_triangle(tool, last_center, last_points[i], last_points[next])
	tool.generate_normals()
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = tool.commit()
	instance.material_override = material
	parent.add_child(instance)

static func _catmull_rom(p0: float, p1: float, p2: float, p3: float, t: float) -> float:
	var t2 := t * t
	var t3 := t2 * t
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)

static func _station_points(station: Dictionary) -> Array[Vector3]:
	var width := float(station.w)
	var bottom := float(station.lo)
	var top := float(station.hi)
	var z := float(station.z)
	var bevel := minf(0.14, maxf(0.025, (top - bottom) * 0.18))
	var side_mid := bottom + (top - bottom) * 0.56
	var upper_side := top - bevel
	var points: Array[Vector3] = [
		Vector3(-width + bevel, bottom, z),
		Vector3(width - bevel, bottom, z),
		Vector3(width, bottom + bevel, z),
		Vector3(width, side_mid, z),
		Vector3(width * 0.96, upper_side, z),
		Vector3(width * 0.78, top, z),
		Vector3(-width * 0.78, top, z),
		Vector3(-width * 0.96, upper_side, z),
		Vector3(-width, side_mid, z),
		Vector3(-width, bottom + bevel, z)
	]
	return points

static func _add_triangle(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	tool.add_vertex(a)
	tool.add_vertex(b)
	tool.add_vertex(c)

static func _add_quad(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	tool.add_vertex(a)
	tool.add_vertex(c)
	tool.add_vertex(b)
	tool.add_vertex(a)
	tool.add_vertex(d)
	tool.add_vertex(c)

static func _add_box(parent: Node3D, node_name: String, size: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.position = at
	instance.material_override = material
	parent.add_child(instance)
	return instance

static func _add_cylinder(parent: Node3D, node_name: String, radius: float, length: float, at: Vector3, material: Material, rotate_to_x: bool = false) -> void:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = length
	instance.mesh = mesh
	instance.position = at
	if rotate_to_x:
		instance.rotation_degrees.z = 90
	instance.material_override = material
	parent.add_child(instance)

static func _add_torus(parent: Node3D, node_name: String, inner_radius: float, outer_radius: float, at: Vector3, material: Material, rotation_degrees: Vector3) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner_radius
	mesh.outer_radius = outer_radius
	instance.mesh = mesh
	instance.position = at
	instance.rotation_degrees = rotation_degrees
	instance.material_override = material
	parent.add_child(instance)
	return instance

static func _material(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material
