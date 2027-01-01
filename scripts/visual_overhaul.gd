class_name RoadLifeVisualOverhaul
extends RefCounted
## Batched procedural dressing for streamed chunks. Repeated meshes use MultiMesh to
## keep draw-call and node overhead controlled on mobile hardware.

static func apply_chunk(chunk: Node3D, key: Vector2i) -> void:
	if chunk == null:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = int(hash(key) ^ 0x2A91B73)
	_add_batched_trees(chunk, key, rng)
	_add_batched_ground_cover(chunk, key, rng)
	_add_terrain_landforms(chunk, key, rng)
	if key.x == 0:
		_add_batched_road_furniture(chunk, rng)

static func _add_batched_trees(parent: Node3D, key: Vector2i, rng: RandomNumberGenerator) -> void:
	var trunk_transforms: Array[Transform3D] = []
	var canopy_transforms: Array[Transform3D] = []
	var sakura := key.y < -2
	var count := 9 if key.x == 0 else 16
	for i in range(count):
		var x := rng.randf_range(-56.0, 56.0)
		var z := rng.randf_range(-56.0, 56.0)
		if key.x == 0 and absf(x) < 15.0:
			continue
		if key.x > 1:
			continue
		var height := rng.randf_range(2.6, 3.8)
		var trunk_scale := Vector3(rng.randf_range(0.10, 0.16), height * 0.5, rng.randf_range(0.10, 0.16))
		trunk_transforms.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(trunk_scale), Vector3(x, height * 0.5, z)))
		for cluster in range(3):
			var radius := rng.randf_range(0.72, 1.18)
			var crown_scale := Vector3(radius * rng.randf_range(0.95, 1.35), radius * rng.randf_range(0.72, 1.05), radius * rng.randf_range(0.95, 1.25))
			var crown_pos := Vector3(x + rng.randf_range(-0.55, 0.55), height + rng.randf_range(-0.05, 0.72), z + rng.randf_range(-0.55, 0.55))
			canopy_transforms.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(crown_scale), crown_pos))
	if not trunk_transforms.is_empty():
		_add_multimesh(parent, "BatchedTreeTrunks", _cylinder_mesh(0.18, 1.0), _mat(Color(0.22, 0.13, 0.075), 0.0, 0.98), trunk_transforms)
		var canopy_color := Color(0.78, 0.48, 0.65) if sakura else (Color(0.16, 0.30, 0.17) if key.y > 2 else Color(0.12, 0.27, 0.16))
		var canopy := SphereMesh.new()
		canopy.radial_segments = 20
		canopy.rings = 12
		canopy.radius = 1.0
		canopy.height = 2.0
		_add_multimesh(parent, "BatchedTreeCanopies", canopy, _mat(canopy_color, 0.0, 0.94), canopy_transforms)

static func _add_batched_ground_cover(parent: Node3D, key: Vector2i, rng: RandomNumberGenerator) -> void:
	var shrub_transforms: Array[Transform3D] = []
	var stone_transforms: Array[Transform3D] = []
	for i in range(28):
		var x := rng.randf_range(-57.0, 57.0)
		var z := rng.randf_range(-57.0, 57.0)
		if key.x == 0 and absf(x) < 13.0:
			continue
		var scale := Vector3(rng.randf_range(0.30, 0.85), rng.randf_range(0.18, 0.42), rng.randf_range(0.30, 0.80))
		shrub_transforms.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(scale), Vector3(x, 0.16, z)))
		if key.y > 2:
			var rock_size := rng.randf_range(0.45, 1.45)
			stone_transforms.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(rock_size * 1.3, rock_size * 0.7, rock_size)), Vector3(x, rock_size * 0.35, z)))
	if not shrub_transforms.is_empty():
		var shrub_mesh := SphereMesh.new()
		shrub_mesh.radial_segments = 16
		shrub_mesh.rings = 10
		shrub_mesh.radius = 1.0
		shrub_mesh.height = 1.4
		var shrub_color := Color(0.30, 0.19, 0.25) if key.y < -2 else Color(0.09, 0.22, 0.12)
		_add_multimesh(parent, "BatchedGroundCover", shrub_mesh, _mat(shrub_color, 0.0, 1.0), shrub_transforms)
	if not stone_transforms.is_empty():
		var rock_mesh := SphereMesh.new()
		rock_mesh.radial_segments = 14
		rock_mesh.rings = 9
		_add_multimesh(parent, "BatchedMountainStones", rock_mesh, _mat(Color(0.31, 0.34, 0.35), 0.0, 1.0), stone_transforms)

static func _add_terrain_landforms(parent: Node3D, key: Vector2i, rng: RandomNumberGenerator) -> void:
	if key.y <= 2:
		return
	var ridge_transforms: Array[Transform3D] = []
	for side in [-1.0, 1.0]:
		var scale := Vector3(rng.randf_range(18.0, 27.0), rng.randf_range(3.5, 7.0), 72.0)
		ridge_transforms.append(Transform3D(Basis(Vector3.UP, 0.0).scaled(scale), Vector3(side * 67.0, 1.2, 0.0)))
	var ridge_mesh := SphereMesh.new()
	ridge_mesh.radial_segments = 24
	ridge_mesh.rings = 14
	_add_multimesh(parent, "DistantMountainRidges", ridge_mesh, _mat(Color(0.22, 0.27, 0.28), 0.0, 1.0), ridge_transforms)

static func _add_batched_road_furniture(parent: Node3D, rng: RandomNumberGenerator) -> void:
	var post_transforms: Array[Transform3D] = []
	var cap_transforms: Array[Transform3D] = []
	for side in [-1.0, 1.0]:
		for i in range(8):
			var z := -54.0 + float(i) * 15.4
			post_transforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(0.075, 0.42, 0.075)), Vector3(side * 11.25, 0.42, z)))
			cap_transforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(0.055, 0.10, 0.11)), Vector3(side * 11.30, 0.67, z)))
	_add_multimesh(parent, "BatchedReflectorPosts", BoxMesh.new(), _mat(Color(0.70, 0.74, 0.75), 0.12, 0.55), post_transforms)
	_add_multimesh(parent, "BatchedRoadReflectors", BoxMesh.new(), _mat(Color(1.0, 0.68, 0.20), 0.05, 0.3), cap_transforms)

static func _add_multimesh(parent: Node3D, node_name: String, mesh: Mesh, material: Material, transforms: Array[Transform3D]) -> void:
	if transforms.is_empty():
		return
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = transforms.size()
	for i in range(transforms.size()):
		batch.set_instance_transform(i, transforms[i])
	var instance := MultiMeshInstance3D.new()
	instance.name = node_name
	instance.multimesh = batch
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(instance)

static func _cylinder_mesh(radius: float, height: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.72
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	mesh.rings = 2
	return mesh

static func _mat(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material
