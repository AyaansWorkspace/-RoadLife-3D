extends Node3D

signal event_completed(mode: String, score: int, won: bool)
const SAVE_PATH := "user://roadlife_world.cfg"
const SAVE_STORE := preload("res://scripts/save_store.gd")
## Integrated first-pass world, traffic, event, drift, navigation and replay services.
## Lightweight procedural systems intended for later art and gameplay replacement.

@export var chunk_size := 120.0
@export_range(1, 4) var load_radius := 1
@export var traffic_count := 7
@export var traffic_min_speed := 12.0
@export var traffic_max_speed := 25.0
@export var drift_speed_threshold := 9.0
@export var drift_angle_threshold := 0.16

var player: CharacterBody3D
var director: Node
var _chunks: Dictionary = {}
var _traffic: Array[Node3D] = []
var _checkpoint: MeshInstance3D
var _checkpoint_position := Vector3(0, 1.0, -95)
var _event_active := false
var _event_elapsed := 0.0
var _event_score := 0
var _event_mode := ""
var _event_best_speed := 0.0
var _sprint_rival: Node3D
var _sprint_rival_speed := 26.0
var _events_completed := 0
var _car_meets_completed := 0
var _drift_score := 0
var _replay_frames: Array[Transform3D] = []
var _replay_timer := 0.0
var _replay_playing := false
var _replay_index := 0
var _replay_playback_timer := 0.0
var _replay_ghost: Node3D
var _photo_mode := false
var _waypoint_label: Label
var _district_label: Label
var _last_district := ""
var _last_chunk_center := Vector2i(2147483647, 2147483647)
var _collectibles: Array[Node3D] = []
var _collectible_total := 0
var _collected_ids: Array[int] = []
var _car_meet_active := false
var _car_meet_elapsed := 0.0
var _car_meet_position := Vector3(245, 0.0, 30)
var _service_station_positions: Array[Vector3] = [Vector3(10, 0.0, 5), Vector3(260, 0.0, 40), Vector3(-105, 0.0, 355), Vector3(18, 0.0, -330)]
var _waypoint_active := true
var _drift_smoke: GPUParticles3D
var _skidmark_timer := 0.0
var _skidmarks: Array[MeshInstance3D] = []
var _skidmark_material: StandardMaterial3D
var _skidmark_mesh: BoxMesh
var _max_skidmarks := 320

func setup(vehicle: CharacterBody3D, game_director: Node, hud: CanvasLayer) -> void:
	player = vehicle
	director = game_director
	_waypoint_label = hud.get_node_or_null("WaypointLabel") as Label
	_district_label = hud.get_node_or_null("DistrictLabel") as Label
	_create_checkpoint()
	_create_collectibles()
	_create_service_stations()
	_create_car_meet_location()
	_create_traffic()
	_create_drift_effects()
	_update_chunks()

func _process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	_update_chunks()
	_update_traffic(delta)
	_update_district()
	_update_drift(delta)
	_update_drift_visuals(delta)
	_update_event(delta)
	_update_collectibles()
	_update_car_meet(delta)
	_record_replay(delta)
	_update_replay_playback(delta)
	if is_instance_valid(_waypoint_label):
		var distance := player.global_position.distance_to(_checkpoint_position)
		_waypoint_label.text = "NEXT CHECKPOINT  %dm" % int(distance)

func _update_chunks() -> void:
	var center := Vector2i(roundi(player.global_position.x / chunk_size), roundi(player.global_position.z / chunk_size))
	if center == _last_chunk_center:
		return
	_last_chunk_center = center
	var needed: Dictionary = {}
	for x in range(center.x - load_radius, center.x + load_radius + 1):
		for z in range(center.y - load_radius, center.y + load_radius + 1):
			var key := Vector2i(x, z)
			needed[key] = true
			if not _chunks.has(key):
				_chunks[key] = _build_chunk(key)
	var remove_keys: Array[Vector2i] = []
	for key in _chunks.keys():
		if not needed.has(key):
			remove_keys.append(key)
	for key in remove_keys:
		var node: Node3D = _chunks[key]
		_chunks.erase(key)
		if is_instance_valid(node):
			node.queue_free()

func _build_chunk(key: Vector2i) -> Node3D:
	var chunk := Node3D.new()
	chunk.name = "WorldChunk_%d_%d" % [key.x, key.y]
	chunk.position = Vector3(float(key.x) * chunk_size, 0, float(key.y) * chunk_size)
	add_child(chunk)
	var ground_color := _region_ground_color(key)
	_add_box(chunk, "Terrain", Vector3(chunk_size, 0.8, chunk_size), Vector3(0, -0.48, 0), ground_color, true)
	_build_regional_landmark(chunk, key)
	if key.x == 0:
		_add_box(chunk, "Highway", Vector3(16, 0.12, chunk_size), Vector3(0, 0.06, 0), Color(0.055, 0.06, 0.07), true)
		for dash in range(5):
			_add_box(chunk, "LaneDash", Vector3(0.16, 0.025, 5), Vector3(0, 0.14, -48.0 + float(dash) * 24.0), Color(0.88, 0.84, 0.72), false)
		for side in [-1.0, 1.0]:
			_add_box(chunk, "LaneEdgeLine", Vector3(0.14, 0.028, chunk_size), Vector3(side * 7.35, 0.145, 0), Color(0.94, 0.91, 0.82), false)
			for dash in range(10):
				_add_box(chunk, "LaneDividerDash", Vector3(0.11, 0.028, 7.0), Vector3(side * 3.0, 0.145, -54.0 + float(dash) * 12.0), Color(0.88, 0.86, 0.78), false)
			_add_box(chunk, "SafetyBarrier", Vector3(0.22, 0.92, chunk_size), Vector3(side * 10.55, 0.50, 0), Color(0.49, 0.54, 0.57), true)
			_add_box(chunk, "RoadShoulder", Vector3(2.2, 0.09, chunk_size), Vector3(side * 9.0, 0.015, 0), Color(0.32, 0.30, 0.26), false)
			_add_box(chunk, "AsphaltRumbleStrip", Vector3(0.42, 0.035, chunk_size), Vector3(side * 8.05, 0.105, 0), Color(0.66, 0.64, 0.56), false)
	elif posmod(key.x, 3) == 0:
		_add_box(chunk, "CrossRoad", Vector3(chunk_size, 0.1, 10), Vector3(0, 0.02, 0), Color(0.07, 0.075, 0.08), false)
	if key.x == 0:
		for side in [-1.0, 1.0]:
			for lamp_index in range(4):
				var lamp_z := -48.0 + float(lamp_index) * 32.0
				_add_box(chunk, "StreetLightPole", Vector3(0.12, 5.2, 0.12), Vector3(side * 11.8, 2.6, lamp_z), Color(0.24, 0.27, 0.29), false)
				_add_box(chunk, "StreetLightArm", Vector3(1.1, 0.10, 0.12), Vector3(side * 11.35, 5.1, lamp_z), Color(0.24, 0.27, 0.29), false)
				_add_box(chunk, "StreetLightHead", Vector3(0.48, 0.13, 0.30), Vector3(side * 10.9, 5.05, lamp_z), Color(0.86, 0.78, 0.56), false)
	_build_region_props(chunk, key)
	RoadLifeWorldDetailPass.apply(chunk, key)
	RoadLifeVisualOverhaul.apply_chunk(chunk, key)
	return chunk

func _build_regional_landmark(chunk: Node3D, key: Vector2i) -> void:
	## Low-cost regional silhouettes give streamed chunks a stronger sense of place.
	if key.y < -2:
		_add_box(chunk, "CoastalWater", Vector3(46, 0.10, chunk_size), Vector3(-39, -0.12, 0), Color(0.035, 0.22, 0.31), false)
		_add_box(chunk, "CoastalShore", Vector3(9, 0.12, chunk_size), Vector3(-12, -0.08, 0), Color(0.62, 0.53, 0.36), false)
		for marker in range(3):
			_add_box(chunk, "CoastalBreakwater", Vector3(1.2, 0.65, 8.0), Vector3(-19.0 - float(marker) * 2.2, 0.18, -38.0 + float(marker) * 38.0), Color(0.35, 0.38, 0.39), false)
	elif key.y > 2:
		for side in [-1.0, 1.0]:
			_add_box(chunk, "MountainGuardWall", Vector3(0.45, 1.0, chunk_size * 0.72), Vector3(side * 19.0, 0.45, 0), Color(0.36, 0.39, 0.39), false)
			_add_box(chunk, "MountainRockFace", Vector3(8.0, 10.0, chunk_size * 0.55), Vector3(side * 43.0, 4.5, 0), Color(0.29, 0.32, 0.33), false)
	elif key.x > 1:
		_add_box(chunk, "IndustrialServiceYard", Vector3(28, 0.08, 24), Vector3(-24, -0.02, 18), Color(0.12, 0.13, 0.14), false)
		_add_box(chunk, "WarehouseLoadingDock", Vector3(12, 1.4, 1.0), Vector3(24, 0.7, -18), Color(0.39, 0.42, 0.43), false)

func _region_ground_color(key: Vector2i) -> Color:
	if key.y < -2:
		return Color(0.16, 0.25, 0.19)
	if key.x > 1:
		return Color(0.25, 0.27, 0.25)
	if key.y > 2:
		return Color(0.22, 0.28, 0.18)
	return Color(0.18, 0.29, 0.20)

func _build_region_props(chunk: Node3D, key: Vector2i) -> void:
	# City blocks keep authored building silhouettes. Natural districts use batched
	# vegetation/rock instances from RoadLifeVisualOverhaul instead of hundreds of nodes.
	if key.x <= 1:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = int(hash(key) ^ 0x6C8E9CF5)
	for i in range(7):
		var x := rng.randf_range(-52.0, 52.0)
		var z := rng.randf_range(-52.0, 52.0)
		_make_building(chunk, x, z, rng)

func _make_tree(parent: Node3D, x: float, z: float, sakura: bool, rng: RandomNumberGenerator) -> void:
	var trunk_color := Color(0.25, 0.16, 0.10)
	_add_box(parent, "TreeTrunk", Vector3(0.32, 2.4, 0.32), Vector3(x, 1.2, z), trunk_color, false)
	var crown_color := Color(0.78, 0.52, 0.66) if sakura else Color(0.13, 0.32, 0.18)
	for cluster in range(3):
		var crown := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = rng.randf_range(0.9, 1.35)
		sphere.height = sphere.radius * 1.8
		crown.mesh = sphere
		crown.position = Vector3(x + rng.randf_range(-0.7, 0.7), 2.85 + rng.randf_range(-0.25, 0.4), z + rng.randf_range(-0.65, 0.65))
		crown.scale = Vector3(1.0, 0.8, 1.0)
		var material := StandardMaterial3D.new()
		material.albedo_color = crown_color
		material.roughness = 0.9
		crown.material_override = material
		parent.add_child(crown)

func _make_building(parent: Node3D, x: float, z: float, rng: RandomNumberGenerator) -> void:
	var height := rng.randf_range(5.0, 18.0)
	var width := rng.randf_range(7.0, 13.0)
	var depth := rng.randf_range(7.0, 12.0)
	var facade_palette := [Color(0.31, 0.34, 0.35), Color(0.39, 0.37, 0.33), Color(0.27, 0.31, 0.34), Color(0.43, 0.42, 0.38)]
	var facade := facade_palette[rng.randi_range(0, facade_palette.size() - 1)]
	_add_box(parent, "IndustrialBuilding", Vector3(width, height, depth), Vector3(x, height * 0.5, z), facade, false)
	_add_box(parent, "BuildingRoof", Vector3(width + 0.35, 0.22, depth + 0.35), Vector3(x, height + 0.1, z), Color(0.15, 0.18, 0.20), false)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.035, 0.085, 0.12)
	glass.metallic = 0.42
	glass.roughness = 0.16
	glass.emission_enabled = true
	glass.emission = Color(0.025, 0.045, 0.055)
	glass.emission_energy_multiplier = 0.32
	var frame_color := Color(0.57, 0.59, 0.58)
	var floors := maxi(1, int(height / 3.0))
	for floor_index in range(floors):
		var wy := 1.65 + float(floor_index) * 2.7
		_add_box(parent, "FacadeFloorBand", Vector3(width + 0.10, 0.10, 0.08), Vector3(x, wy - 0.78, z - depth * 0.505), Color(0.19, 0.22, 0.24), false)
		for column in range(3):
			var wx := x - width * 0.31 + float(column) * width * 0.31
			_add_material_box(parent, "BuildingWindow", Vector3(width * 0.19, 1.20, 0.045), Vector3(wx, wy, z - depth * 0.505), glass)
			_add_box(parent, "WindowSill", Vector3(width * 0.22, 0.075, 0.09), Vector3(wx, wy - 0.64, z - depth * 0.51), frame_color, false)
			_add_box(parent, "WindowHeader", Vector3(width * 0.22, 0.065, 0.09), Vector3(wx, wy + 0.64, z - depth * 0.51), frame_color, false)
		# Side-facing windows break up the repeated blank cube silhouette.
		for side_column in range(2):
			var side_z := z - depth * 0.25 + float(side_column) * depth * 0.50
			_add_material_box(parent, "SideBuildingWindow", Vector3(0.045, 1.12, depth * 0.20), Vector3(x + width * 0.505, wy, side_z), glass)
		_add_box(parent, "FacadeVerticalPier", Vector3(0.12, 2.55, 0.11), Vector3(x - width * 0.48, wy, z - depth * 0.51), frame_color, false)
	# A parapet, rooftop plant and service housings create a more believable roofline.
	_add_box(parent, "RoofParapetFront", Vector3(width + 0.12, 0.48, 0.16), Vector3(x, height + 0.34, z - depth * 0.48), facade.lightened(0.10), false)
	_add_box(parent, "RoofParapetSide", Vector3(0.16, 0.48, depth), Vector3(x + width * 0.48, height + 0.34, z), facade.lightened(0.06), false)
	for unit in range(2):
		var unit_x := x - width * 0.22 + float(unit) * width * 0.44
		_add_box(parent, "RooftopHVAC", Vector3(1.25, 0.62, 0.95), Vector3(unit_x, height + 0.52, z + depth * 0.12), Color(0.25, 0.29, 0.31), false)

func _make_rock(parent: Node3D, x: float, z: float, rng: RandomNumberGenerator) -> void:
	var size := rng.randf_range(2.0, 7.0)
	var rock := MeshInstance3D.new()
	rock.name = "MountainRock"
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	rock.mesh = sphere
	rock.scale = Vector3(size * 0.72, size * 0.48, size)
	rock.position = Vector3(x, size * 0.32, z)
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.34, 0.37, 0.38)
	stone.roughness = 0.94
	rock.material_override = stone
	parent.add_child(rock)

func _add_box(parent: Node3D, node_name: String, size: Vector3, at: Vector3, color: Color, collision: bool) -> void:
	var visual := MeshInstance3D.new()
	visual.name = node_name
	if node_name == "Terrain":
		var terrain_mesh := PlaneMesh.new()
		terrain_mesh.size = Vector2(size.x, size.z)
		terrain_mesh.subdivide_width = 32
		terrain_mesh.subdivide_depth = 32
		visual.mesh = terrain_mesh
		visual.position = Vector3(at.x, at.y + size.y * 0.5, at.z)
	else:
		var mesh := BoxMesh.new()
		mesh.size = size
		visual.mesh = mesh
		visual.position = at
	if node_name == "Highway" or node_name == "CrossRoad":
		var asphalt := ShaderMaterial.new()
		asphalt.shader = load("res://shaders/asphalt.gdshader")
		asphalt.set_shader_parameter("asphalt_base", color)
		visual.material_override = asphalt
	elif node_name == "Terrain":
		var terrain := ShaderMaterial.new()
		terrain.shader = load("res://shaders/terrain.gdshader")
		terrain.set_shader_parameter("ground_base", color)
		visual.material_override = terrain
	else:
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 0.86
		visual.material_override = material
	parent.add_child(visual)
	if collision:
		var body := StaticBody3D.new()
		body.name = node_name + "Collision"
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		shape_node.shape = shape
		body.position = at
		body.add_child(shape_node)
		parent.add_child(body)



func _add_material_box(parent: Node3D, node_name: String, size: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var visual := MeshInstance3D.new()
	visual.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	visual.mesh = mesh
	visual.position = at
	visual.material_override = material
	parent.add_child(visual)
	return visual

func _create_car_meet_location() -> void:
	var venue := Node3D.new()
	venue.name = "HarborCarMeet"
	venue.position = _car_meet_position
	_add_box(venue, "MeetDisplayPad", Vector3(38, 0.16, 26), Vector3(0, 0.08, 0), Color(0.075, 0.085, 0.10), false)
	_add_box(venue, "MeetNeonSign", Vector3(10, 0.35, 0.22), Vector3(0, 4.2, -12), Color(0.04, 0.55, 0.72), false)
	for i in range(3):
		var display_car := Node3D.new()
		display_car.name = "MeetDisplayCar_%02d" % i
		display_car.position = Vector3(-11.0 + float(i) * 11.0, 0.2, 2.5)
		display_car.rotation.y = PI
		var factory: Script = load("res://scripts/vehicle_visual_factory.gd")
		factory.build(display_car, null, [Color(0.68, 0.07, 0.035), Color(0.04, 0.24, 0.44), Color(0.66, 0.67, 0.68)][i])
		venue.add_child(display_car)
	add_child(venue)

func _create_service_stations() -> void:
	for index in range(_service_station_positions.size()):
		var station := Node3D.new()
		station.name = "ServiceStation_%02d" % index
		station.position = _service_station_positions[index]
		_add_box(station, "ServiceCanopy", Vector3(12, 0.35, 8), Vector3(0, 4.0, 0), Color(0.16, 0.22, 0.28), false)
		_add_box(station, "ServiceBuilding", Vector3(8, 3.2, 5), Vector3(0, 1.6, -7), Color(0.38, 0.42, 0.44), false)
		for pump_x in [-3.5, 0.0, 3.5]:
			_add_box(station, "FuelPump", Vector3(0.8, 1.8, 0.8), Vector3(pump_x, 0.9, 1.0), Color(0.76, 0.78, 0.78), false)
			_add_box(station, "FuelPumpScreen", Vector3(0.48, 0.35, 0.04), Vector3(pump_x, 1.25, 0.58), Color(0.04, 0.10, 0.12), false)
		add_child(station)

func is_near_service_station() -> bool:
	if not is_instance_valid(player):
		return false
	for station_position in _service_station_positions:
		if player.global_position.distance_to(station_position) <= 22.0:
			return true
	return false

func _create_traffic() -> void:
	for i in range(traffic_count):
		var car := Node3D.new()
		car.name = "TrafficVehicle_%02d" % i
		var lane := -4.3 if i % 2 == 0 else 4.3
		car.set_meta("lane", lane)
		var personality := i % 3 # 0 cautious, 1 steady, 2 assertive
		var personality_speed: float = [0.78, 1.0, 1.18][personality]
		car.set_meta("personality", personality)
		var cruise_speed: float = lerpf(traffic_min_speed, traffic_max_speed, float(i) / maxf(1.0, float(traffic_count - 1))) * personality_speed
		car.set_meta("cruise_speed", cruise_speed)
		car.set_meta("speed", cruise_speed)
		car.set_meta("offset", float(i) * 38.0 + 35.0)
		var traffic_factory: Script = load("res://scripts/vehicle_visual_factory.gd")
		traffic_factory.build_traffic_lod(car, [Color(0.15, 0.32, 0.62), Color(0.65, 0.65, 0.68), Color(0.62, 0.18, 0.10), Color(0.12, 0.14, 0.16)][i % 4])
		add_child(car)
		_traffic.append(car)


func set_traffic_density(count: int) -> void:
	var target := clampi(count, 3, 12)
	if target == traffic_count and _traffic.size() == target:
		return
	for car in _traffic:
		if is_instance_valid(car):
			car.queue_free()
	_traffic.clear()
	traffic_count = target
	_create_traffic()

func set_quality(preset: String) -> void:
	var desired_radius := 1
	if preset == "High" or preset == "Ultra":
		desired_radius = 2
	if load_radius != desired_radius:
		load_radius = desired_radius
		_last_chunk_center = Vector2i(2147483647, 2147483647)
		_update_chunks()
	if is_instance_valid(_drift_smoke):
		match preset:
			"Performance":
				_drift_smoke.amount = 20
				_max_skidmarks = 120
			"High":
				_drift_smoke.amount = 64
				_max_skidmarks = 420
			"Ultra":
				_drift_smoke.amount = 72
				_max_skidmarks = 520
			_:
				_drift_smoke.amount = 40
				_max_skidmarks = 240
	while _skidmarks.size() > _max_skidmarks:
		var oldest: MeshInstance3D = _skidmarks.pop_front()
		if is_instance_valid(oldest):
			oldest.queue_free()

func _update_traffic(delta: float) -> void:
	for car in _traffic:
		if not is_instance_valid(car):
			continue
		var lane := float(car.get_meta("lane"))
		var speed := float(car.get_meta("speed"))
		var direction := -1.0 if lane < 0.0 else 1.0
		var target_speed := float(car.get_meta("cruise_speed"))
		for other in _traffic:
			if other == car or not is_instance_valid(other):
				continue
			if absf(float(other.get_meta("lane")) - lane) < 0.5:
				var gap := fposmod((other.global_position.z - car.global_position.z) * direction, 440.0)
				if gap > 0.5 and gap < 18.0:
					target_speed = minf(target_speed, float(other.get_meta("speed")) * 0.82)
		speed = move_toward(speed, target_speed, delta * 3.0)
		car.set_meta("speed", speed)
		var offset := float(car.get_meta("offset")) + speed * delta * direction
		if offset > 220.0:
			offset -= 440.0
		elif offset < -220.0:
			offset += 440.0
		car.set_meta("offset", offset)
		car.global_position = Vector3(lane, 0.15, player.global_position.z + offset)
		car.rotation.y = 0.0 if lane < 0.0 else PI

func _update_district() -> void:
	var z := player.global_position.z
	var district := "Sakura Coast" if z < -180.0 else ("Harbor City" if player.global_position.x > 120.0 else ("Mountain Pass" if z > 240.0 else "Coastal Highway"))
	if district != _last_district:
		_last_district = district
		if is_instance_valid(_district_label):
			_district_label.text = district.to_upper()
		if is_instance_valid(director) and director.has_method("discover_district"):
			director.call("discover_district", district)


func _create_collectibles() -> void:
	var cfg: ConfigFile = SAVE_STORE.load_config(SAVE_PATH)
	if bool(cfg.get_value("_save_store", "loaded", false)):
		_events_completed = maxi(0, int(cfg.get_value("world", "events_completed", 0)))
		_car_meets_completed = maxi(0, int(cfg.get_value("world", "car_meets_completed", 0)))
		var saved_ids: Array = cfg.get_value("world", "collected_ids", [])
		for saved_id in saved_ids:
			_collected_ids.append(int(saved_id))
	_collectible_total = _collected_ids.size()
	var positions := [
		Vector3(-18, 1.2, -255), Vector3(28, 1.2, -390),
		Vector3(-34, 1.2, 285), Vector3(156, 1.2, 72),
		Vector3(276, 1.2, 245), Vector3(-145, 1.2, 405),
		Vector3(410, 1.2, -135), Vector3(-260, 1.2, -310)
	]
	for index in range(positions.size()):
		var pickup := Node3D.new()
		pickup.name = "RoadLifeCollectible_%02d" % index
		pickup.position = positions[index]
		pickup.set_meta("collectible_id", index)
		pickup.visible = not _collected_ids.has(index)
		var ring_node := MeshInstance3D.new()
		var ring := TorusMesh.new()
		ring.inner_radius = 0.48
		ring.outer_radius = 0.62
		ring_node.mesh = ring
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.95, 0.67, 0.16)
		material.emission_enabled = true
		material.emission = Color(0.9, 0.35, 0.04)
		ring_node.material_override = material
		pickup.add_child(ring_node)
		add_child(pickup)
		_collectibles.append(pickup)

func _update_collectibles() -> void:
	for pickup in _collectibles:
		if not is_instance_valid(pickup) or not pickup.visible:
			continue
		if player.global_position.distance_to(pickup.global_position) < 5.0:
			pickup.visible = false
			var collectible_id := int(pickup.get_meta("collectible_id", -1))
			if collectible_id >= 0 and not _collected_ids.has(collectible_id):
				_collected_ids.append(collectible_id)
			_collectible_total = _collected_ids.size()
			_save_collected_items()
			if is_instance_valid(director):
				director.call("award_credits", 350)
				if director.has_method("discover_district"):
					director.call("discover_district", "Hidden Roadside Find %02d" % _collectible_total)


func _save_collected_items() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("world", "collected_ids", _collected_ids)
	cfg.set_value("world", "events_completed", _events_completed)
	cfg.set_value("world", "car_meets_completed", _car_meets_completed)
	SAVE_STORE.save_config(cfg, SAVE_PATH)

func set_waypoint(target: Vector3) -> void:
	_checkpoint_position = target
	_checkpoint.global_position = target
	_checkpoint.visible = true
	_waypoint_active = true

func fast_travel_to(destination_id: String) -> bool:
	var destinations := {
		"sakura_coast": Vector3(0, 1.0, -330),
		"harbor_city": Vector3(245, 1.0, 30),
		"mountain_pass": Vector3(-115, 1.0, 360),
		"industrial_district": Vector3(330, 1.0, 250),
		"coastal_highway": Vector3(0, 1.0, 0)
	}
	if not destinations.has(destination_id):
		return false
	player.global_position = destinations[destination_id]
	player.velocity = Vector3.ZERO
	player.set("forward_speed", 0.0)
	_update_chunks()
	return true

func start_car_meet() -> bool:
	if player.global_position.distance_to(_car_meet_position) > 45.0:
		return false
	_car_meet_active = true
	_car_meet_elapsed = 0.0
	return true

func _update_car_meet(delta: float) -> void:
	if not _car_meet_active:
		return
	if player.global_position.distance_to(_car_meet_position) > 45.0:
		_car_meet_active = false
		return
	_car_meet_elapsed += delta
	if _car_meet_elapsed >= 25.0:
		_car_meet_active = false
		_car_meets_completed += 1
		_save_collected_items()
		if is_instance_valid(director):
			director.call("award_credits", 650)
			if director.has_method("discover_district"):
				director.call("discover_district", "Harbor Car Meet")

func get_collectible_count() -> int:
	return _collectible_total

func get_collectible_total() -> int:
	return _collectibles.size()

func get_events_completed() -> int:
	return _events_completed

func get_car_meets_completed() -> int:
	return _car_meets_completed

func get_car_meet_distance() -> int:
	return int(player.global_position.distance_to(_car_meet_position)) if is_instance_valid(player) else 0

func _create_checkpoint() -> void:
	_checkpoint = MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 3.0
	ring.outer_radius = 3.35
	_checkpoint.mesh = ring
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.2, 0.85, 1.0)
	material.emission_enabled = true
	material.emission = Color(0.05, 0.4, 0.9)
	_checkpoint.material_override = material
	_checkpoint_position = Vector3(0, 1.4, -95)
	_checkpoint.position = _checkpoint_position
	add_child(_checkpoint)

func start_checkpoint_event() -> void:
	if is_instance_valid(_sprint_rival):
		_sprint_rival.queue_free()
		_sprint_rival = null
	_event_active = true
	_event_elapsed = 0.0
	_event_score = 0
	_event_mode = "checkpoint"
	_checkpoint_position = player.global_position + Vector3(0, 0, -180)
	_checkpoint.global_position = _checkpoint_position
	_checkpoint.visible = true


func start_speed_trap_event() -> void:
	if is_instance_valid(_sprint_rival):
		_sprint_rival.queue_free()
		_sprint_rival = null
	_event_active = true
	_event_elapsed = 30.0
	_event_score = 0
	_event_best_speed = 0.0
	_event_mode = "speed_trap"
	_checkpoint.visible = false

func start_sprint_event() -> void:
	start_checkpoint_event()
	_event_mode = "sprint"
	_event_elapsed = 0.0
	if is_instance_valid(_sprint_rival):
		_sprint_rival.queue_free()
	_sprint_rival = Node3D.new()
	_sprint_rival.name = "SprintRival"
	var factory: Script = load("res://scripts/vehicle_visual_factory.gd")
	factory.build_traffic_lod(_sprint_rival, Color(0.06, 0.28, 0.78))
	_sprint_rival.global_position = player.global_position + Vector3(4.0, 0.15, 8.0)
	add_child(_sprint_rival)

func start_drift_event() -> void:
	if is_instance_valid(_sprint_rival):
		_sprint_rival.queue_free()
		_sprint_rival = null
	_event_active = true
	_event_elapsed = 60.0
	_event_score = 0
	_event_mode = "drift"
	_checkpoint.visible = false

func _update_event(delta: float) -> void:
	if not _event_active:
		return
	if _event_mode == "checkpoint":
		_event_elapsed += delta
		if player.global_position.distance_to(_checkpoint_position) < 9.0:
			_complete_event(true)
		elif _event_elapsed >= 90.0:
			_complete_event(false)
	elif _event_mode == "sprint":
		_event_elapsed += delta
		if is_instance_valid(_sprint_rival):
			var rival_direction := (_checkpoint_position - _sprint_rival.global_position).normalized()
			_sprint_rival.global_position += rival_direction * _sprint_rival_speed * delta
			if rival_direction.length() > 0.01:
				_sprint_rival.look_at(_sprint_rival.global_position + rival_direction, Vector3.UP)
		if player.global_position.distance_to(_checkpoint_position) < 9.0:
			_complete_event(true)
		elif is_instance_valid(_sprint_rival) and _sprint_rival.global_position.distance_to(_checkpoint_position) < 9.0:
			_complete_event(false)
		elif _event_elapsed >= 90.0:
			_complete_event(false)
	elif _event_mode == "drift":
		_event_elapsed -= delta
		if _event_elapsed <= 0.0:
			_complete_event(_event_score >= 1200)
	elif _event_mode == "speed_trap":
		_event_elapsed -= delta
		_event_best_speed = maxf(_event_best_speed, absf(float(player.get("forward_speed"))) * 3.6)
		_event_score = int(_event_best_speed * 8.0)
		if _event_elapsed <= 0.0:
			_complete_event(_event_best_speed >= 140.0)

func _create_drift_effects() -> void:
	_drift_smoke = GPUParticles3D.new()
	_drift_smoke.name = "RearTyreSmoke"
	_drift_smoke.amount = 48
	_drift_smoke.lifetime = 0.85
	_drift_smoke.explosiveness = 0.0
	_drift_smoke.emitting = false
	var process_material := ParticleProcessMaterial.new()
	process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	process_material.emission_sphere_radius = 0.8
	process_material.direction = Vector3(0.0, 0.8, 0.0)
	process_material.spread = 42.0
	process_material.initial_velocity_min = 0.8
	process_material.initial_velocity_max = 2.8
	process_material.gravity = Vector3(0.0, 1.1, 0.0)
	process_material.scale_min = 0.55
	process_material.scale_max = 1.35
	_drift_smoke.process_material = process_material
	var smoke_mesh := QuadMesh.new()
	smoke_mesh.size = Vector2(0.42, 0.42)
	var smoke_material := StandardMaterial3D.new()
	smoke_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smoke_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smoke_material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	smoke_material.albedo_color = Color(0.58, 0.59, 0.61, 0.28)
	smoke_mesh.material = smoke_material
	_drift_smoke.draw_pass_1 = smoke_mesh
	add_child(_drift_smoke)
	_skidmark_material = StandardMaterial3D.new()
	_skidmark_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_skidmark_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_skidmark_material.albedo_color = Color(0.018, 0.019, 0.021, 0.62)
	_skidmark_mesh = BoxMesh.new()
	_skidmark_mesh.size = Vector3(0.13, 0.012, 0.62)

func _update_drift_visuals(delta: float) -> void:
	if not is_instance_valid(_drift_smoke):
		return
	var drifting := bool(player.get("drift_active")) and absf(float(player.get("forward_speed"))) > 12.0
	_drift_smoke.emitting = drifting
	_drift_smoke.global_position = player.global_position + player.global_transform.basis * Vector3(0.0, 0.55, 1.65)
	if not drifting:
		_skidmark_timer = 0.0
		return
	_skidmark_timer += delta
	if _skidmark_timer < 0.075:
		return
	_skidmark_timer = 0.0
	for side in [-0.72, 0.72]:
		var mark := MeshInstance3D.new()
		mark.name = "DriftSkidMark"
		mark.mesh = _skidmark_mesh
		mark.material_override = _skidmark_material
		mark.position = player.global_position + player.global_transform.basis * Vector3(side, -0.43, 1.45)
		mark.position.y = _surface_height_at(mark.position)
		mark.rotation.y = player.rotation.y
		add_child(mark)
		_skidmarks.append(mark)
	while _skidmarks.size() > _max_skidmarks:
		var oldest: MeshInstance3D = _skidmarks.pop_front()
		if is_instance_valid(oldest):
			oldest.queue_free()

func _surface_height_at(world_position: Vector3) -> float:
	var query := PhysicsRayQueryParameters3D.create(world_position + Vector3.UP * 1.5, world_position - Vector3.UP * 2.0)
	query.exclude = [player.get_rid()]
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	return float(hit.position.y) + 0.018 if not hit.is_empty() else 0.14

func _update_drift(delta: float) -> void:
	var speed := Vector2(player.velocity.x, player.velocity.z).length()
	if speed < drift_speed_threshold:
		return
	var forward := -player.global_transform.basis.z
	var travel := Vector3(player.velocity.x, 0, player.velocity.z).normalized()
	var angle := absf(atan2(forward.cross(travel).y, forward.dot(travel)))
	if angle >= drift_angle_threshold and Input.is_action_pressed("handbrake"):
		var gained := int(speed * angle * 8.0 * delta)
		_drift_score += gained
		if _event_active and _event_mode == "drift":
			_event_score += gained

func _complete_event(won: bool = true) -> void:
	var completed_mode := _event_mode
	_event_active = false
	_event_mode = ""
	_events_completed += 1
	_save_collected_items()
	_checkpoint.visible = true
	var reward := (300 + _event_score) if won else 100
	if is_instance_valid(director) and director.has_method("award_credits"):
		director.call("award_credits", reward)
	event_completed.emit(completed_mode, _event_score, won)
	if is_instance_valid(_sprint_rival):
		_sprint_rival.queue_free()
		_sprint_rival = null
	_checkpoint_position = player.global_position + Vector3(0, 0, -180)
	_checkpoint.global_position = _checkpoint_position

func _record_replay(delta: float) -> void:
	_replay_timer += delta
	if _replay_timer < 0.1:
		return
	_replay_timer = 0.0
	_replay_frames.append(player.global_transform)
	if _replay_frames.size() > 300:
		_replay_frames.pop_front()


func play_replay() -> bool:
	if _replay_frames.size() < 2 or _replay_playing:
		return false
	_replay_ghost = Node3D.new()
	_replay_ghost.name = "ReplayGhostVehicle"
	var factory: Script = load("res://scripts/vehicle_visual_factory.gd")
	factory.build(_replay_ghost, player.get("vehicle_spec"), Color(0.08, 0.72, 0.88))
	add_child(_replay_ghost)
	_replay_index = 0
	_replay_playback_timer = 0.0
	_replay_playing = true
	return true

func _update_replay_playback(delta: float) -> void:
	if not _replay_playing or not is_instance_valid(_replay_ghost):
		return
	_replay_playback_timer += delta
	if _replay_playback_timer < 0.1:
		return
	_replay_playback_timer = 0.0
	if _replay_index >= _replay_frames.size():
		_replay_playing = false
		_replay_ghost.queue_free()
		_replay_ghost = null
		return
	_replay_ghost.global_transform = _replay_frames[_replay_index]
	_replay_index += 1

func stop_replay() -> void:
	_replay_playing = false
	if is_instance_valid(_replay_ghost):
		_replay_ghost.queue_free()
	_replay_ghost = null

func toggle_photo_mode() -> void:
	_photo_mode = not _photo_mode
	if is_instance_valid(player):
		player.call("set_photo_mode", _photo_mode)

func replay_frame_count() -> int:
	return _replay_frames.size()

func get_drift_score() -> int:
	return _drift_score

func get_traffic_count() -> int:
	return _traffic.size()
