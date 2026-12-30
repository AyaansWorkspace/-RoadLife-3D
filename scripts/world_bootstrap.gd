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

func _build_environment() -> void:
	var world_environment := WorldEnvironment.new()
	world_environment.name = "WorldEnvironment"
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.79, 0.9)
	environment.ambient_light_energy = 0.7
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.environment = environment
	add_child(world_environment)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.0
	sun.shadow_enabled = true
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
	pivot.position = Vector3(0, 2.2, 6.8)
	car.add_child(pivot)
	var camera := Camera3D.new()
	camera.name = "ChaseCamera"
	camera.current = true
	camera.position = Vector3(0, 1, 0)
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
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(2, 0.65, 4.1)
	body.mesh = body_mesh
	body.position.y = 0.55
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.68, 0.08, 0.06)
	paint.metallic = 0.72
	paint.roughness = 0.25
	body.material_override = paint
	car.add_child(body)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.65, 0.55, 1.9)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 1.12, -0.15)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.055, 0.09, 0.12, 0.34)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.metallic = 0.3
	glass.roughness = 0.18
	cabin.material_override = glass
	car.add_child(cabin)
	var wheel_index := 0
	for x in [-0.94, 0.94]:
		for z in [-1.35, 1.35]:
			var wheel := MeshInstance3D.new()
			wheel.name = ["WheelRL", "WheelFL", "WheelRR", "WheelFR"][wheel_index]
			wheel_index += 1
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.38
			wheel_mesh.bottom_radius = 0.38
			wheel_mesh.height = 0.24
			wheel.mesh = wheel_mesh
			wheel.position = Vector3(x, 0.2, z)
			wheel.rotation_degrees.z = 90
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color(0.025, 0.025, 0.03)
			wheel.material_override = rubber
			car.add_child(wheel)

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
