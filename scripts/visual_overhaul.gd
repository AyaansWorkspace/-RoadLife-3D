class_name RoadLifeVisualOverhaul
extends RefCounted
## Mobile-budget visual pass: richer terrain silhouettes, layered foliage and authored roadside framing.

static func apply_chunk(chunk: Node3D, key: Vector2i) -> void:
	if chunk == null:
		return
	_add_distant_landforms(chunk, key)
	_add_layered_foliage(chunk, key)
	_add_road_surface_accents(chunk, key)

static func _add_distant_landforms(parent: Node3D, key: Vector2i) -> void:
	var mountain_zone := key.y > 1
	var coastal_zone := key.y < -2
	var base := Color(0.19, 0.25, 0.22) if coastal_zone else (Color(0.23, 0.27, 0.29) if mountain_zone else Color(0.20, 0.25, 0.22))
	for side in [-1.0, 1.0]:
		var ridge := MeshInstance3D.new()
		ridge.name = "DistantLandscapeRidge"
		var mesh := SphereMesh.new()
		mesh.radial_segments = 20
		mesh.rings = 10
		mesh.radius = 1.0
		mesh.height = 2.0
		ridge.mesh = mesh
		ridge.scale = Vector3(24.0, 5.0 if mountain_zone else 2.2, 72.0)
		ridge.position = Vector3(side * 66.0, 2.0 if mountain_zone else 0.4, 0.0)
		var material := StandardMaterial3D.new()
		material.albedo_color = base.darkened(0.10 if side < 0.0 else 0.0)
		material.roughness = 1.0
		ridge.material_override = material
		parent.add_child(ridge)

static func _add_layered_foliage(parent: Node3D, key: Vector2i) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(hash(key) ^ 0x2A91B73)
	var sakura := key.y < -2
	for i in range(5):
		var x := rng.randf_range(-55.0, 55.0)
		var z := rng.randf_range(-55.0, 55.0)
		if key.x == 0 and absf(x) < 15.0:
			continue
		var trunk := MeshInstance3D.new()
		trunk.name = "TaperedTreeTrunk"
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.10
		trunk_mesh.bottom_radius = 0.20
		trunk_mesh.height = 2.8
		trunk.mesh = trunk_mesh
		trunk.position = Vector3(x, 1.35, z)
		trunk.material_override = _mat(Color(0.20, 0.12, 0.075), 0.0, 1.0)
		parent.add_child(trunk)
		for cluster in range(4):
			var crown := MeshInstance3D.new()
			crown.name = "LayeredSakuraCrown" if sakura else "LayeredCanopyCrown"
			var crown_mesh := SphereMesh.new()
			crown_mesh.radial_segments = 16
			crown_mesh.rings = 10
			crown_mesh.radius = rng.randf_range(0.78, 1.18)
			crown_mesh.height = crown_mesh.radius * 1.65
			crown.mesh = crown_mesh
			crown.position = Vector3(x + rng.randf_range(-0.65, 0.65), 2.75 + rng.randf_range(-0.18, 0.5), z + rng.randf_range(-0.60, 0.60))
			crown.scale = Vector3(1.0, 0.88, 1.08)
			var leaf_color := Color(0.79, 0.48, 0.66) if sakura else Color(0.10, 0.25, 0.15)
			crown.material_override = _mat(leaf_color.lightened(rng.randf_range(-0.08, 0.12)), 0.0, 0.94)
			parent.add_child(crown)

static func _add_road_surface_accents(parent: Node3D, key: Vector2i) -> void:
	if key.x != 0:
		return
	for side in [-1.0, 1.0]:
		var rumble := MeshInstance3D.new()
		rumble.name = "HighwayRumbleStrip"
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.42, 0.035, 120.0)
		rumble.mesh = mesh
		rumble.position = Vector3(side * 8.05, 0.105, 0.0)
		rumble.material_override = _mat(Color(0.72, 0.70, 0.60), 0.0, 0.88)
		parent.add_child(rumble)
		for index in range(10):
			var marker := MeshInstance3D.new()
			marker.name = "HighwayReflectiveMarker"
			var marker_mesh := BoxMesh.new()
			marker_mesh.size = Vector3(0.13, 0.025, 0.45)
			marker.mesh = marker_mesh
			marker.position = Vector3(side * 8.05, 0.135, -54.0 + float(index) * 12.0)
			marker.material_override = _mat(Color(0.92, 0.78, 0.42), 0.1, 0.35)
			parent.add_child(marker)

static func _mat(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material
