extends Node3D
func _ready() -> void:
	_build_environment()
	var player := _build_vehicle()
	var director := Node.new()
	director.name = "GameDirector"
	director.set_script(load("res://scripts/game_director.gd"))
	add_child(director)
	director.call("setup", (get_node("WorldEnvironment") as WorldEnvironment).environment, get_node("Sun") as DirectionalLight3D, player)
	var hud := CanvasLayer.new()
	hud.name = "MobileHUD"
	hud.set_script(load("res://scripts/mobile_hud.gd"))
	add_child(hud)
	hud.call("setup", player, director)
	var world_systems := Node3D.new()
	world_systems.name = "WorldSystems"
	world_systems.set_script(load("res://scripts/world_systems.gd"))
	add_child(world_systems)
	world_systems.call("setup", player, director, hud)
	var weather_effects := Node3D.new()
	weather_effects.name = "WeatherEffects"
	weather_effects.set_script(load("res://scripts/weather_effects.gd"))
	add_child(weather_effects)
	weather_effects.call("setup", player, director)
	var garage := Node.new()
	garage.name = "GarageManager"
	garage.set_script(load("res://scripts/garage_manager.gd"))
	add_child(garage)
	garage.call("setup", player, director, world_systems)
	var settings := Node.new()
	settings.name = "SettingsManager"
	settings.set_script(load("res://scripts/settings_manager.gd"))
	add_child(settings)
	settings.call("apply_quality", get_tree().root)
	var audio_manager := Node.new()
	audio_manager.name = "AudioManager"
	audio_manager.set_script(load("res://scripts/audio_manager.gd"))
	add_child(audio_manager)
	audio_manager.call("setup", self, player)
	hud.call("bind_systems", world_systems, garage, settings, audio_manager)

	var progression := Node.new()
	progression.name = "ProgressionManager"
	progression.set_script(load("res://scripts/progression_manager.gd"))
	add_child(progression)
	progression.call("setup", director, garage, world_systems, player)
	var acquisition := Node.new()
	acquisition.name = "AcquisitionManager"
	acquisition.set_script(load("res://scripts/acquisition_manager.gd"))
	add_child(acquisition)
	acquisition.call("setup", garage, director, world_systems, player, progression)
	var runtime_services := Node.new()
	runtime_services.name = "RuntimeServices"
	runtime_services.set_script(load("res://scripts/roadlife_runtime_services.gd"))
	add_child(runtime_services)
	runtime_services.call("setup", director, garage, world_systems, player)
	hud.call("bind_runtime_services", runtime_services)
	var frontend := CanvasLayer.new()
	frontend.name = "GameFrontend"
	frontend.set_script(load("res://scripts/game_frontend.gd"))
	add_child(frontend)
	frontend.call("setup", player, director, garage, settings, audio_manager, progression, world_systems, acquisition)

func _build_environment() -> void:
	var world_environment := WorldEnvironment.new()
	world_environment.name = "WorldEnvironment"
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.12, 0.27, 0.43)
	sky_material.sky_horizon_color = Color(0.63, 0.75, 0.83)
	sky_material.ground_bottom_color = Color(0.12, 0.15, 0.16)
	sky_material.ground_horizon_color = Color(0.48, 0.53, 0.53)
	sky_material.sun_angle_max = 18.0
	sky_material.sun_curve = 0.18
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_color = Color(0.66, 0.75, 0.86)
	environment.ambient_light_energy = 0.82
	environment.ambient_light_sky_contribution = 0.78
	environment.background_energy_multiplier = 1.0
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	environment.glow_enabled = true
	environment.glow_intensity = 0.12
	environment.glow_strength = 0.30
	environment.tonemap_exposure = 1.02
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.62, 0.72, 0.79)
	environment.fog_density = 0.00125
	world_environment.environment = environment
	add_child(world_environment)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-42, -28, 0)
	sun.light_color = Color(1.0, 0.91, 0.78)
	sun.light_energy = 1.28
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 125.0
	sun.shadow_bias = 0.035
	sun.shadow_blur = 1.1
	add_child(sun)

func _build_world() -> void:
	_add_static_box("Ground", Vector3(220, 1, 260), Vector3(0, -0.6, 0), Color(0.18, 0.29, 0.2))
	_add_static_box("MainRoad", Vector3(16, 0.14, 230), Vector3(0, 0.05, 0), Color(0.055, 0.06, 0.07))
	for lane_z in range(-108, 110, 12):
		_add_mesh_box("LaneDash", Vector3(0.16, 0.025, 5), Vector3(0, 0.14, float(lane_z)), Color(0.82, 0.82, 0.74))
	for side in [-1.0, 1.0]:
		_add_mesh_box("RoadEdge", Vector3(0.22, 0.035, 230), Vector3(side * 7.7, 0.15, 0), Color(0.88, 0.82, 0.63))
		for i in range(22): _add_tree(side * (12.0 + float(i % 3) * 1.8), -108.0 + float(i) * 10.0, i)
	_add_mesh_box("CoastLandmark", Vector3(7, 3, 3), Vector3(-19, 1.5, -48), Color(0.7, 0.42, 0.24))
	_add_mesh_box("MountainBlockout", Vector3(34, 18, 34), Vector3(33, 8.5, -86), Color(0.28, 0.32, 0.34))

func _build_vehicle() -> CharacterBody3D:
	var car := CharacterBody3D.new()
	car.name = "PlayerVehicle"
	car.position = Vector3(0, 1, 18)
	car.set_script(load("res://scripts/vehicle_controller.gd"))
	car.set("vehicle_spec", load("res://data/vehicles/kitsune_gt.tres"))
	_add_car_mesh(car)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2, 1.2, 4.1)
	collision.shape = shape
	collision.position.y = 0.6
	car.add_child(collision)
	var pivot := Node3D.new()
	pivot.name = "CameraPivot"
	pivot.position = Vector3.ZERO
	car.add_child(pivot)
	var camera := Camera3D.new()
	camera.name = "ChaseCamera"
	camera.current = true
	camera.fov = 76.0
	camera.near = 0.08
	camera.far = 1600.0
	camera.position = Vector3(0, 3.1, 7.5) # Clear rearward view over the vehicle on mobile
	camera.rotation_degrees.x = -12
	pivot.add_child(camera)
	for side in [-1.0, 1.0]:
		var light := SpotLight3D.new()
		light.name = "HeadlightLeft" if side < 0 else "HeadlightRight"
		light.position = Vector3(side * 0.65, 0.58, -2)
		light.rotation_degrees.x = -8
		light.light_energy = 1.5
		light.spot_range = 26
		light.visible = false
		car.add_child(light)
	add_child(car)
	return car

func _add_car_mesh(car: Node3D) -> void:
	var visual_factory: Script = load("res://scripts/vehicle_visual_factory.gd")
	visual_factory.build(car, car.get("vehicle_spec"))

func _add_tree(x: float, z: float, seed: int) -> void:
	var trunk := _make_mesh_box(Vector3(0.35, 2, 0.35), Color(0.25, 0.16, 0.1))
	trunk.position = Vector3(x, 1, z)
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 1.25 + float(seed % 3) * 0.18
	mesh.height = mesh.radius * 1.8
	crown.mesh = mesh
	crown.position = Vector3(x, 3, z)
	var foliage := StandardMaterial3D.new()
	foliage.albedo_color = Color(0.72, 0.48, 0.62) if seed % 4 == 0 else Color(0.16, 0.34, 0.22)
	crown.material_override = foliage
	add_child(crown)

func _add_static_box(node_name: String, size: Vector3, at: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = at
	body.add_child(_make_mesh_box(size, color))
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _add_mesh_box(node_name: String, size: Vector3, at: Vector3, color: Color) -> void:
	var mesh := _make_mesh_box(size, color)
	mesh.name = node_name
	mesh.position = at
	add_child(mesh)

func _make_mesh_box(size: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	instance.material_override = material
	return instance
