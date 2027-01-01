class_name RoadLifeVehicleEnhancement
extends RefCounted
## Shared geometry pass for every catalogue vehicle built by VehicleVisualFactory.
## Adds curved wheel openings, layered aero edges and readable panel separation.

static func apply(car: Node3D, spec: RoadLifeVehicleSpec, paint_color: Color) -> void:
	if car == null:
		return
	var width := spec.body_width_m if spec != null else 1.88
	var wheelbase := spec.wheelbase_m if spec != null else 2.72
	var radius := spec.wheel_radius_m if spec != null else 0.36
	var track := spec.track_width_m if spec != null else 1.92
	var body_length := spec.body_length_m if spec != null else 4.24
	var arch_outer := _mat(Color(0.018, 0.023, 0.029), 0.34, 0.38)
	var arch_edge := _mat(Color(0.24, 0.29, 0.33), 0.78, 0.24)
	var panel_dark := _mat(Color(0.012, 0.016, 0.021), 0.12, 0.56)
	var paint_edge := _mat(paint_color.lightened(0.12), 0.72, 0.24)
	for side in [-1.0, 1.0]:
		for axle in [-1.0, 1.0]:
			var arch := _make_arch(radius * 1.24, radius * 1.06, 22, arch_outer, arch_edge)
			arch.name = "CurvedFenderArch_%s_%s" % ["L" if side < 0.0 else "R", "F" if axle < 0.0 else "R"]
			arch.position = Vector3(side * track * 0.5, radius + 0.02, axle * wheelbase * 0.5)
			arch.rotation.y = PI * 0.5
			car.add_child(arch)
		_add_box(car, "LowerDoorShadowLine", Vector3(0.025, 0.035, body_length * 0.36), Vector3(side * width * 0.498, 0.675, 0.05), panel_dark)
		_add_box(car, "LowerSillHighlight", Vector3(0.045, 0.055, body_length * 0.43), Vector3(side * width * 0.505, 0.43, 0.04), paint_edge)
		_add_box(car, "FrontWheelVent", Vector3(0.035, 0.19, 0.30), Vector3(side * width * 0.502, 0.68, -wheelbase * 0.5 + 0.43), arch_edge)
		_add_box(car, "RearWheelVent", Vector3(0.035, 0.15, 0.25), Vector3(side * width * 0.502, 0.67, wheelbase * 0.5 - 0.36), panel_dark)
		_add_box(car, "MirrorGlass", Vector3(0.025, 0.095, 0.16), Vector3(side * (width * 0.54), 1.135, -0.61), _mat(Color(0.045, 0.085, 0.11), 0.82, 0.12))
	_add_box(car, "FrontSplitterUpper", Vector3(width * 1.02, 0.045, 0.30), Vector3(0, 0.285, -body_length * 0.485), arch_edge)
	_add_box(car, "FrontSplitterLower", Vector3(width * 1.08, 0.035, 0.38), Vector3(0, 0.245, -body_length * 0.49), panel_dark)
	_add_box(car, "RearDiffuserUpper", Vector3(width * 0.78, 0.045, 0.22), Vector3(0, 0.285, body_length * 0.465), arch_edge)
	_add_box(car, "RearDiffuserLower", Vector3(width * 0.84, 0.035, 0.28), Vector3(0, 0.245, body_length * 0.48), panel_dark)
	for index in range(5):
		var z := -body_length * 0.34 + float(index) * body_length * 0.17
		_add_box(car, "UnderbodyVentFin", Vector3(0.035, 0.10, 0.24), Vector3(-width * 0.22 + float(index % 2) * width * 0.44, 0.26, z), panel_dark)

static func _make_arch(outer_radius: float, inner_radius: float, segments: int, outer_material: Material, edge_material: Material) -> Node3D:
	var root := Node3D.new()
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var start := 0.0
	var finish := PI
	for i in range(segments):
		var a0 := lerpf(start, finish, float(i) / float(segments))
		var a1 := lerpf(start, finish, float(i + 1) / float(segments))
		var p0 := Vector3(cos(a0) * outer_radius, sin(a0) * outer_radius, 0)
		var p1 := Vector3(cos(a1) * outer_radius, sin(a1) * outer_radius, 0)
		var q0 := Vector3(cos(a0) * inner_radius, sin(a0) * inner_radius, 0)
		var q1 := Vector3(cos(a1) * inner_radius, sin(a1) * inner_radius, 0)
		tool.add_vertex(p0); tool.add_vertex(p1); tool.add_vertex(q1)
		tool.add_vertex(p0); tool.add_vertex(q1); tool.add_vertex(q0)
	tool.generate_normals()
	var shell := MeshInstance3D.new()
	shell.name = "FenderArchShell"
	shell.mesh = tool.commit()
	shell.material_override = outer_material
	root.add_child(shell)
	var edge_tool := SurfaceTool.new()
	edge_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(segments):
		var a0 := lerpf(start, finish, float(i) / float(segments))
		var a1 := lerpf(start, finish, float(i + 1) / float(segments))
		var p0 := Vector3(cos(a0) * (outer_radius + 0.012), sin(a0) * (outer_radius + 0.012), 0.012)
		var p1 := Vector3(cos(a1) * (outer_radius + 0.012), sin(a1) * (outer_radius + 0.012), 0.012)
		var q0 := Vector3(cos(a0) * (outer_radius - 0.028), sin(a0) * (outer_radius - 0.028), 0.012)
		var q1 := Vector3(cos(a1) * (outer_radius - 0.028), sin(a1) * (outer_radius - 0.028), 0.012)
		edge_tool.add_vertex(p0); edge_tool.add_vertex(p1); edge_tool.add_vertex(q1)
		edge_tool.add_vertex(p0); edge_tool.add_vertex(q1); edge_tool.add_vertex(q0)
	edge_tool.generate_normals()
	var edge := MeshInstance3D.new()
	edge.name = "FenderArchHighlight"
	edge.mesh = edge_tool.commit()
	edge.material_override = edge_material
	root.add_child(edge)
	return root

static func _add_box(parent: Node3D, node_name: String, size: Vector3, at: Vector3, material: Material) -> void:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.position = at
	instance.material_override = material
	parent.add_child(instance)

static func _mat(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material
