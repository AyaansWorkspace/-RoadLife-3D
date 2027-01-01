class_name RoadLifeWorldDetailPass
extends RefCounted
## Adds deterministic authored-feeling dressing to streamed world chunks.
## Geometry is batched conceptually by chunk lifetime and stays within mobile budgets.

static func apply(chunk: Node3D, key: Vector2i) -> void:
	if chunk == null:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = int(hash(key) ^ 0x51A7C0DE)
	_add_terrain_ridges(chunk, key, rng)
	_add_vegetation_clusters(chunk, key, rng)
	_add_roadside_furniture(chunk, key)
	if key.x > 1:
		_add_industrial_facade_pass(chunk, rng)
	elif key.y < -2:
		_add_coastal_detail(chunk, rng)
	elif key.y > 2:
		_add_mountain_detail(chunk, rng)

static func _add_terrain_ridges(parent: Node3D, key: Vector2i, rng: RandomNumberGenerator) -> void:
	var ridge_material := _mat(Color(0.12, 0.19, 0.15) if key.y < -2 else Color(0.24, 0.27, 0.25), 0.0, 0.96)
	for i in range(7):
		var x := rng.randf_range(-54.0, 54.0)
		var z := rng.randf_range(-54.0, 54.0)
		if key.x == 0 and absf(x) < 13.0:
			continue
		var ridge := MeshInstance3D.new()
		ridge.name = "TerrainShoulderRidge"
		var mesh := SphereMesh.new()
		mesh.radius = rng.randf_range(3.0, 7.0)
		mesh.height = mesh.radius * rng.randf_range(0.18, 0.42)
		ridge.mesh = mesh
		ridge.scale = Vector3(rng.randf_range(1.2, 2.6), 1.0, rng.randf_range(1.5, 3.4))
		ridge.position = Vector3(x, -0.10, z)
		ridge.material_override = ridge_material
		parent.add_child(ridge)

static func _add_vegetation_clusters(parent: Node3D, key: Vector2i, rng: RandomNumberGenerator) -> void:
	for i in range(12):
		var x := rng.randf_range(-56.0, 56.0)
		var z := rng.randf_range(-56.0, 56.0)
		if key.x == 0 and absf(x) < 14.0:
			continue
		var shrub := MeshInstance3D.new()
		shrub.name = "LayeredRoadsideShrub"
		var mesh := SphereMesh.new()
		mesh.radius = rng.randf_range(0.34, 0.72)
		mesh.height = mesh.radius * 1.35
		shrub.mesh = mesh
		shrub.scale = Vector3(rng.randf_range(1.1, 1.8), rng.randf_range(0.65, 1.0), rng.randf_range(1.0, 1.6))
		shrub.position = Vector3(x, 0.18, z)
		shrub.material_override = _mat(Color(0.10, 0.22, 0.13) if key.y > -2 else Color(0.34, 0.20, 0.26), 0.0, 0.94)
		parent.add_child(shrub)
		for blade in range(3):
			var leaf := MeshInstance3D.new()
			var leaf_mesh := SphereMesh.new()
			leaf_mesh.radius = 0.23
			leaf_mesh.height = 0.62
			leaf.mesh = leaf_mesh
			leaf.scale = Vector3(0.52, 1.0, 0.32)
			leaf.position = shrub.position + Vector3(rng.randf_range(-0.30, 0.30), 0.18 + float(blade) * 0.08, rng.randf_range(-0.24, 0.24))
			leaf.rotation.z = rng.randf_range(-0.8, 0.8)
			leaf.material_override = shrub.material_override
			parent.add_child(leaf)

static func _add_roadside_furniture(parent: Node3D, key: Vector2i) -> void:
	if key.x != 0:
		return
	for side in [-1.0, 1.0]:
		for i in range(4):
			var z := -45.0 + float(i) * 30.0
			var pole := _box("ReflectorPost", Vector3(0.09, 0.82, 0.09), Vector3(side * 11.25, 0.43, z), Color(0.72, 0.76, 0.76))
			parent.add_child(pole)
			var reflector := _box("RoadReflector", Vector3(0.035, 0.13, 0.14), Vector3(side * 11.30, 0.63, z), Color(0.94, 0.70, 0.22))
			parent.add_child(reflector)

static func _add_industrial_facade_pass(parent: Node3D, rng: RandomNumberGenerator) -> void:
	for node in parent.get_children():
		if not node.name.begins_with("IndustrialBuilding"):
			continue
		var building := node as MeshInstance3D
		if building == null:
			continue
		var size := (building.mesh as BoxMesh).size
		var x := building.position.x
		var z := building.position.z
		var h := size.y
		for floor_index in range(maxi(1, int(h / 3.0))):
			var y := 1.3 + float(floor_index) * 2.7
			var strip := _box("FacadeBand", Vector3(size.x * 0.92, 0.11, 0.06), Vector3(x, y, z - size.z * 0.51), Color(0.19, 0.23, 0.26))
			parent.add_child(strip)
			for column in range(4):
				var wx := x - size.x * 0.34 + float(column) * size.x * 0.22
				var frame := _box("WindowFrame", Vector3(1.12, 1.36, 0.075), Vector3(wx, y + 0.78, z - size.z * 0.52), Color(0.43, 0.48, 0.51))
				parent.add_child(frame)
		var corner := _box("BuildingCornerTrim", Vector3(0.14, h, 0.14), Vector3(x - size.x * 0.49, h * 0.5, z - size.z * 0.51), Color(0.48, 0.52, 0.54))
		parent.add_child(corner)

static func _add_coastal_detail(parent: Node3D, rng: RandomNumberGenerator) -> void:
	var foam := _mat(Color(0.52, 0.70, 0.72, 0.55), 0.0, 0.28)
	foam.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for i in range(8):
		var wave := MeshInstance3D.new()
		wave.name = "CoastalFoamShelf"
		var mesh := SphereMesh.new()
		mesh.radius = rng.randf_range(2.0, 4.0)
		mesh.height = 0.06
		wave.mesh = mesh
		wave.scale = Vector3(2.0, 1.0, 0.45)
		wave.position = Vector3(-17.0 - rng.randf_range(0.0, 6.0), -0.035, rng.randf_range(-55.0, 55.0))
		wave.material_override = foam
		parent.add_child(wave)

static func _add_mountain_detail(parent: Node3D, rng: RandomNumberGenerator) -> void:
	for i in range(8):
		var x := rng.randf_range(-50.0, 50.0)
		var z := rng.randf_range(-52.0, 52.0)
		var boulder := MeshInstance3D.new()
		boulder.name = "AngularMountainBoulder"
		var mesh := SphereMesh.new()
		mesh.radius = rng.randf_range(1.0, 2.8)
		mesh.height = mesh.radius * 1.2
		boulder.mesh = mesh
		boulder.scale = Vector3(1.3, 0.75, 1.6)
		boulder.position = Vector3(x, 0.35, z)
		boulder.rotation = Vector3(rng.randf_range(-0.3, 0.3), rng.randf_range(0, TAU), rng.randf_range(-0.25, 0.25))
		boulder.material_override = _mat(Color(0.30, 0.33, 0.34), 0.0, 0.98)
		parent.add_child(boulder)

static func _box(node_name: String, size: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.position = at
	node.material_override = _mat(color, 0.12, 0.76)
	return node

static func _mat(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material
