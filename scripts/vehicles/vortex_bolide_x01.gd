@tool
class_name VortexBolideX01
extends Node3D
## Bespoke first-pass mesh for RoadLife 3D's Vortex Bolide X-01.
## Front of vehicle points toward -Z. Components remain separate for later rigging/customisation.

@export var body_color: Color = Color(0.025, 0.055, 0.085)
@export var accent_color: Color = Color(0.02, 0.42, 0.82)
@export var rebuild_on_ready: bool = true
@export_range(0, 3) var livery_style := 0

const BODY_STATIONS: Array[Dictionary] = [
	{"z": -2.28, "w": 0.78, "bottom": 0.34, "top": 0.70},
	{"z": -1.92, "w": 0.98, "bottom": 0.31, "top": 0.82},
	{"z": -1.28, "w": 1.04, "bottom": 0.30, "top": 0.91},
	{"z": -0.48, "w": 0.96, "bottom": 0.31, "top": 0.86},
	{"z": 0.72, "w": 0.99, "bottom": 0.31, "top": 0.84},
	{"z": 1.55, "w": 1.02, "bottom": 0.32, "top": 0.79},
	{"z": 2.18, "w": 0.86, "bottom": 0.36, "top": 0.68}
]

func _ready() -> void:
	if rebuild_on_ready and get_child_count() == 0:
		build_vehicle()

func build_vehicle() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

	var paint := _make_material(body_color, 0.72, 0.23)
	paint.clearcoat_enabled = true
	paint.clearcoat = 0.85
	paint.clearcoat_roughness = 0.12
	var carbon := _make_material(Color(0.012, 0.018, 0.026), 0.22, 0.48)
	var glass := _make_material(Color(0.018, 0.055, 0.075), 0.32, 0.14)
	var alloy := _make_material(Color(0.55, 0.66, 0.76), 0.88, 0.2)
	var rubber := _make_material(Color(0.012, 0.014, 0.018), 0.0, 0.9)
	var blue := _make_material(accent_color, 0.62, 0.22)
	var led := _make_material(Color(0.72, 0.91, 1.0), 0.18, 0.12)
	led.emission_enabled = true
	led.emission = Color(0.12, 0.55, 1.0)
	led.emission_energy_multiplier = 2.2
	var red_led := _make_material(Color(0.9, 0.025, 0.018), 0.15, 0.18)
	red_led.emission_enabled = true
	red_led.emission = Color(1.0, 0.015, 0.008)
	red_led.emission_energy_multiplier = 1.4

	_add_section_mesh("BodyShell", BODY_STATIONS, paint)
	_add_box("FrontSplitter", Vector3(2.12, 0.065, 0.48), Vector3(0, 0.285, -2.18), carbon)
	_add_box("SplitterAccent", Vector3(1.55, 0.025, 0.34), Vector3(0, 0.326, -2.12), blue)
	_add_box("FrontBumperLower", Vector3(1.68, 0.19, 0.18), Vector3(0, 0.405, -2.18), carbon)
	_add_box("RearDiffuser", Vector3(1.62, 0.11, 0.48), Vector3(0, 0.30, 2.06), carbon)
	_add_box("RearBumper", Vector3(1.72, 0.18, 0.18), Vector3(0, 0.43, 2.17), carbon)

	# Low, teardrop cockpit canopy with separate glazing and roof spine.
	var canopy_sections: Array[Dictionary] = [
		{"z": -1.13, "w": 0.68, "bottom": 0.79, "top": 1.10},
		{"z": -0.66, "w": 0.67, "bottom": 0.82, "top": 1.43},
		{"z": 0.35, "w": 0.66, "bottom": 0.81, "top": 1.40},
		{"z": 0.94, "w": 0.59, "bottom": 0.77, "top": 1.12}
	]
	_add_section_mesh("CockpitGlass", canopy_sections, glass)
	_add_box("RoofSpine", Vector3(0.13, 0.045, 1.35), Vector3(0, 1.425, -0.02), paint)
	for side in [-1.0, 1.0]:
		_add_box("AeroCanard", Vector3(0.48, 0.055, 0.26), Vector3(side * 0.82, 0.34, -2.00), carbon)
		_add_box("SideIntake", Vector3(0.10, 0.31, 0.62), Vector3(side * 0.965, 0.66, 0.70), carbon)
		_add_box("SideBladeAccent", Vector3(0.045, 0.24, 0.48), Vector3(side * 1.012, 0.68, 0.72), blue)
		_add_box("MirrorStem", Vector3(0.08, 0.12, 0.14), Vector3(side * 0.78, 1.00, -0.78), carbon)
		_add_box("MirrorShell", Vector3(0.22, 0.13, 0.26), Vector3(side * 0.90, 1.04, -0.78), paint)

	# Signature crossed LED bars: two independent emissive bars form a clear X on each side.
	for side in [-1.0, 1.0]:
		var lamp_center := Vector3(side * 0.57, 0.705, -2.295)
		_add_box("HeadlightHousing", Vector3(0.48, 0.25, 0.045), lamp_center, carbon)
		_add_rotated_box("XHeadlightBarA", Vector3(0.34, 0.042, 0.028), lamp_center + Vector3(0, 0, -0.028), led, 42.0)
		_add_rotated_box("XHeadlightBarB", Vector3(0.34, 0.042, 0.028), lamp_center + Vector3(0, 0, -0.032), led, -42.0)
		_add_box("TailLight", Vector3(0.62, 0.075, 0.035), Vector3(side * 0.54, 0.69, 2.205), red_led)
		_add_wheel_arch("FrontWheelArch", side, -1.34, carbon, blue)
		_add_wheel_arch("RearWheelArch", side, 1.38, carbon, blue)
		_add_box("SideSkirt", Vector3(0.09, 0.13, 2.45), Vector3(side * 0.98, 0.39, 0.02), carbon)

	_add_box("RearWingBlade", Vector3(2.02, 0.10, 0.43), Vector3(0, 1.35, 1.88), paint)
	_add_box("RearWingCarbonEdge", Vector3(2.04, 0.025, 0.07), Vector3(0, 1.32, 2.10), carbon)
	for side in [-1.0, 1.0]:
		_add_box("RearWingPylon", Vector3(0.075, 0.39, 0.12), Vector3(side * 0.58, 1.15, 1.80), carbon)
		_add_box("WingEndplate", Vector3(0.055, 0.29, 0.42), Vector3(side * 0.99, 1.36, 1.88), blue)
	_add_box("RearCenterBrakeLight", Vector3(0.42, 0.045, 0.025), Vector3(0, 0.77, 2.205), red_led)
	if livery_style == 1:
		for side in [-1.0, 1.0]:
			_add_box("BolideDualHoodStripe", Vector3(0.055, 0.025, 0.82), Vector3(side * 0.13, 0.925, -1.48), blue)
			_add_box("BolideDualRoofStripe", Vector3(0.055, 0.025, 1.05), Vector3(side * 0.13, 1.455, -0.02), blue)
	elif livery_style == 2:
		for side in [-1.0, 1.0]:
			_add_box("BolideSideLivery", Vector3(0.035, 0.055, 1.75), Vector3(side * 1.015, 0.77, 0.35), blue)
	elif livery_style == 3:
		_add_box("BolideCenterLiveryPanel", Vector3(0.42, 0.025, 0.82), Vector3(0, 0.925, -1.48), blue)
	# Dedicated openable panels; pivots match the controller panel animation contract.
	for side in [-1.0, 1.0]:
		var door_pivot := Node3D.new()
		door_pivot.name = "DoorLeftPivot" if side < 0.0 else "DoorRightPivot"
		door_pivot.position = Vector3(side * 0.70, 0.78, 0.02)
		add_child(door_pivot)
		_add_box_to(door_pivot, "ScissorDoorPanel", Vector3(0.075, 0.43, 1.08), Vector3(side * 0.035, 0.0, 0.0), paint)
		_add_box_to(door_pivot, "ScissorDoorCarbonLower", Vector3(0.085, 0.12, 0.98), Vector3(side * 0.04, -0.16, 0.0), carbon)
	var hood_pivot := Node3D.new()
	hood_pivot.name = "HoodPivot"
	hood_pivot.position = Vector3(0, 0.79, -1.45)
	add_child(hood_pivot)
	_add_box_to(hood_pivot, "FrontClamshellPanel", Vector3(1.50, 0.055, 0.90), Vector3(0, 0.02, -0.18), paint)
	var trunk_pivot := Node3D.new()
	trunk_pivot.name = "TrunkPivot"
	trunk_pivot.position = Vector3(0, 0.78, 1.48)
	add_child(trunk_pivot)
	_add_box_to(trunk_pivot, "RearEngineCoverPanel", Vector3(1.42, 0.055, 0.72), Vector3(0, 0.02, 0.20), paint)
	var sunroof_pivot := Node3D.new()
	sunroof_pivot.name = "SunroofPivot"
	sunroof_pivot.position = Vector3(0, 1.40, 0.02)
	add_child(sunroof_pivot)
	_add_box_to(sunroof_pivot, "CanopyVentPanel", Vector3(0.62, 0.035, 0.58), Vector3(0, 0.02, 0.0), carbon)

	# Four independent wheel assemblies with a simple forged multi-spoke visual.
	for axle in ["Front", "Rear"]:
		var z_pos := -1.34 if axle == "Front" else 1.38
		for side in [-1.0, 1.0]:
			var wheel_root := Node3D.new()
			var wheel_code := "FL" if axle == "Front" and side < 0.0 else "FR" if axle == "Front" else "RL" if side < 0.0 else "RR"
			wheel_root.name = "Wheel" + wheel_code
			wheel_root.position = Vector3(side * 1.01, 0.43, z_pos)
			add_child(wheel_root)
			var tyre_mesh := CylinderMesh.new()
			tyre_mesh.top_radius = 0.40
			tyre_mesh.bottom_radius = 0.40
			tyre_mesh.height = 0.27
			_add_mesh_to(wheel_root, "Tyre", tyre_mesh, rubber, Vector3.ZERO, Vector3(0, 0, 90))
			var rim_mesh := TorusMesh.new()
			rim_mesh.inner_radius = 0.235
			rim_mesh.outer_radius = 0.285
			_add_mesh_to(wheel_root, "ForgedRim", rim_mesh, alloy, Vector3(side * 0.145, 0, 0), Vector3(90, 0, 0))
			for spoke in range(10):
				var angle := TAU * float(spoke) / 10.0
				var spoke_node := _add_box_to(wheel_root, "RimSpoke", Vector3(0.035, 0.31, 0.035), Vector3(side * 0.151, sin(angle) * 0.145, cos(angle) * 0.145), alloy)
				spoke_node.rotation.x = angle
			_add_mesh_to(wheel_root, "CenterLock", SphereMesh.new(), blue, Vector3(side * 0.16, 0, 0), Vector3.ZERO, Vector3(0.10, 0.10, 0.10))
			var brake_disc := CylinderMesh.new()
			brake_disc.top_radius = 0.255
			brake_disc.bottom_radius = 0.255
			brake_disc.height = 0.045
			_add_mesh_to(wheel_root, "VentilatedBrakeDisc", brake_disc, alloy, Vector3(side * 0.12, 0, 0), Vector3(0, 0, 90))
			_add_box_to(wheel_root, "PerformanceBrakeCaliper", Vector3(0.10, 0.20, 0.13), Vector3(side * 0.145, 0.18, 0.04), blue)

	# Minimal cockpit blockout: seats, dash, steering wheel and console.
	var interior := _make_material(Color(0.025, 0.03, 0.04), 0.12, 0.62)
	_add_box("Dashboard", Vector3(1.28, 0.16, 0.35), Vector3(0, 0.99, -0.80), interior)
	_add_box("CenterConsole", Vector3(0.25, 0.15, 0.76), Vector3(0, 0.79, 0.05), carbon)
	_add_box("DriverSeatBase", Vector3(0.43, 0.15, 0.52), Vector3(-0.36, 0.66, 0.40), interior)
	_add_box("DriverSeatBack", Vector3(0.43, 0.56, 0.17), Vector3(-0.36, 0.96, 0.63), interior)
	_add_box("PassengerSeatBase", Vector3(0.43, 0.15, 0.52), Vector3(0.36, 0.66, 0.40), interior)
	_add_box("PassengerSeatBack", Vector3(0.43, 0.56, 0.17), Vector3(0.36, 0.96, 0.63), interior)
	_add_box("InstrumentDisplay", Vector3(0.46, 0.12, 0.055), Vector3(-0.30, 1.105, -0.94), blue)
	var steering_ring := TorusMesh.new()
	steering_ring.inner_radius = 0.19
	steering_ring.outer_radius = 0.225
	_add_mesh_to(self, "SteeringWheel", steering_ring, alloy, Vector3(-0.36, 1.015, -0.49), Vector3(72, 0, 0))
	_add_box("SteeringWheelHub", Vector3(0.11, 0.075, 0.07), Vector3(-0.36, 1.015, -0.49), carbon)
	var gear_lever := Node3D.new()
	gear_lever.name = "GearLeverPivot"
	gear_lever.position = Vector3(0.18, 0.80, 0.10)
	add_child(gear_lever)
	_add_box_to(gear_lever, "GearLeverStem", Vector3(0.035, 0.22, 0.035), Vector3(0, 0.11, 0), alloy)
	_add_box_to(gear_lever, "GearLeverKnob", Vector3(0.11, 0.075, 0.09), Vector3(0, 0.24, 0), blue)
	var driver_arm := Node3D.new()
	driver_arm.name = "DriverRightArmPivot"
	driver_arm.position = Vector3(0.30, 0.88, -0.34)
	add_child(driver_arm)
	_add_box_to(driver_arm, "DriverRightForearm", Vector3(0.13, 0.13, 0.42), Vector3(-0.04, 0.02, -0.10), interior)
	# Track-specific cooling exits and diffuser strakes add readable silhouette detail.
	for side in [-1.0, 1.0]:
		_add_box("FrontBonnetVent", Vector3(0.22, 0.035, 0.34), Vector3(side * 0.48, 0.715, -1.72), carbon)
		_add_box("RearCoolingLouvre", Vector3(0.16, 0.035, 0.62), Vector3(side * 0.38, 0.865, 1.30), carbon)
	for fin in range(5):
		_add_box("DiffuserVerticalFin", Vector3(0.035, 0.13, 0.42), Vector3(-0.62 + float(fin) * 0.31, 0.32, 2.04), carbon)


func _add_wheel_arch(node_name: String, side: float, center_z: float, carbon: Material, accent: Material) -> void:
	# A curved, layered fender lip follows the tyre instead of using a rectangular trim block.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var center_y := 0.43
	var outer_radius := 0.53
	var inner_radius := 0.455
	var x_outer := side * 1.075
	var x_inner := side * 1.025
	var segments := 18
	for i in range(segments):
		var a0 := PI * float(i) / float(segments)
		var a1 := PI * float(i + 1) / float(segments)
		var outer_a := Vector3(x_outer, center_y + sin(a0) * outer_radius, center_z + cos(a0) * outer_radius)
		var outer_b := Vector3(x_outer, center_y + sin(a1) * outer_radius, center_z + cos(a1) * outer_radius)
		var inner_a := Vector3(x_inner, center_y + sin(a0) * inner_radius, center_z + cos(a0) * inner_radius)
		var inner_b := Vector3(x_inner, center_y + sin(a1) * inner_radius, center_z + cos(a1) * inner_radius)
		surface.add_vertex(outer_a)
		surface.add_vertex(inner_a)
		surface.add_vertex(outer_b)
		surface.add_vertex(outer_b)
		surface.add_vertex(inner_a)
		surface.add_vertex(inner_b)
	surface.generate_normals()
	var arch := MeshInstance3D.new()
	arch.name = node_name + ("Left" if side < 0.0 else "Right")
	arch.mesh = surface.commit()
	arch.material_override = carbon
	add_child(arch)
	# A fine painted edge catches light and makes the arch readable at a distance.
	var accent_surface := SurfaceTool.new()
	accent_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var accent_radius := 0.535
	var accent_x := side * 1.082
	for i in range(segments):
		var a0 := PI * float(i) / float(segments)
		var a1 := PI * float(i + 1) / float(segments)
		var p0 := Vector3(accent_x, center_y + sin(a0) * accent_radius, center_z + cos(a0) * accent_radius)
		var p1 := Vector3(accent_x, center_y + sin(a1) * accent_radius, center_z + cos(a1) * accent_radius)
		var q0 := p0 + Vector3(0, -0.018, 0)
		var q1 := p1 + Vector3(0, -0.018, 0)
		accent_surface.add_vertex(p0)
		accent_surface.add_vertex(q0)
		accent_surface.add_vertex(p1)
		accent_surface.add_vertex(p1)
		accent_surface.add_vertex(q0)
		accent_surface.add_vertex(q1)
	accent_surface.generate_normals()
	var accent_lip := MeshInstance3D.new()
	accent_lip.name = node_name + "Accent" + ("Left" if side < 0.0 else "Right")
	accent_lip.mesh = accent_surface.commit()
	accent_lip.material_override = accent
	add_child(accent_lip)

func _add_section_mesh(node_name: String, sections: Array[Dictionary], material: Material) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(sections.size() - 1):
		var a := _section_points(sections[i])
		var b := _section_points(sections[i + 1])
		for j in range(a.size()):
			var n := (j + 1) % a.size()
			surface.add_vertex(a[j])
			surface.add_vertex(a[n])
			surface.add_vertex(b[j])
			surface.add_vertex(a[n])
			surface.add_vertex(b[n])
			surface.add_vertex(b[j])
	surface.generate_normals()
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	mesh_instance.mesh = surface.commit()
	mesh_instance.material_override = material
	add_child(mesh_instance)

func _section_points(section: Dictionary) -> Array[Vector3]:
	var w: float = section.w
	var lo: float = section.bottom
	var hi: float = section.top
	var z: float = section.z
	var bevel := 0.11
	return [
		Vector3(-w + bevel, lo, z), Vector3(w - bevel, lo, z),
		Vector3(w, lo + bevel, z), Vector3(w, hi - bevel, z),
		Vector3(w - bevel, hi, z), Vector3(-w + bevel, hi, z),
		Vector3(-w, hi - bevel, z), Vector3(-w, lo + bevel, z)
	]

func _add_box(node_name: String, size: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	return _add_box_to(self, node_name, size, at, material)

func _add_box_to(parent: Node3D, node_name: String, size: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _add_mesh_to(parent, node_name, mesh, material, at)

func _add_rotated_box(node_name: String, size: Vector3, at: Vector3, material: Material, angle: float) -> void:
	var instance := _add_box(node_name, size, at, material)
	instance.rotation.z = deg_to_rad(angle)

func _add_mesh_to(parent: Node3D, node_name: String, mesh: Mesh, material: Material, at: Vector3, rotation_deg: Vector3 = Vector3.ZERO, scale_value: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	instance.rotation_degrees = rotation_deg
	instance.scale = scale_value
	parent.add_child(instance)
	return instance

func _make_material(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material
