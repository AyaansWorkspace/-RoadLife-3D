extends Node3D

func _ready() -> void:
	_build_environment()
	_build_world()
	_build_vehicle()

func _build_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.sky.sky_material = ProceduralSkyMaterial.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.79, 0.9)
	environment.ambient_light_energy = 0.65
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.environment = environment
	add_child(world_environment)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _build_world() -> void:
	add_child(_make_box("Ground", Vector3(180.0, 1.0, 180.0), Vector3(0.0, -0.6, 0.0), Color(0.22, 0.34, 0.24)))
	add_child(_make_box("TestRoad", Vector3(14.0, 0.12, 150.0), Vector3.ZERO, Color(0.075, 0.08, 0.09)))
	for side in [-1.0, 1.0]:
		for i in range(12):
			add_child(_make_box("TreeBlockout", Vector3(1.2, 5.0, 1.2), Vector3(side * 12.0, 2.0, -65.0 + i * 12.0), Color(0.18, 0.32, 0.2)))

func _build_vehicle() -> void:
	var car := CharacterBody3D.new()
	car.name = "PlayerVehicle"
	car.position = Vector3(0.0, 1.0, 18.0)
	car.set_script(load("res://scripts/vehicle_controller.gd"))
	add_child(car)
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(2.0, 0.65, 4.1)
	body.mesh = body_mesh
	body.position.y = 0.55
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.72, 0.12, 0.09)
	paint.metallic = 0.72
	paint.roughness = 0.26
	body.material_override = paint
	car.add_child(body)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.65, 0.55, 1.9)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0.0, 1.12, -0.15)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.07, 0.12, 0.16)
	glass.metallic = 0.35
	glass.roughness = 0.18
	cabin.material_override = glass
	car.add_child(cabin)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 1.2, 4.1)
	collision.shape = shape
	collision.position.y = 0.6
	car.add_child(collision)
	var camera_pivot := Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position = Vector3(0.0, 2.2, 6.8)
	car.add_child(camera_pivot)
	var camera := Camera3D.new()
	camera.name = "ChaseCamera"
	camera.current = true
	camera.position = Vector3(0.0, 1.0, 0.0)
	camera.rotation_degrees.x = -9.0
	camera_pivot.add_child(camera)
	var hud := Label.new()
	hud.name = "SpeedReadout"
	hud.text = "ROADLIFE 3D  |  0 km/h"
	hud.position = Vector2(24.0, 22.0)
	hud.add_theme_font_size_override("font_size", 22)
	hud.add_theme_color_override("font_color", Color.WHITE)
	var canvas := CanvasLayer.new()
	canvas.add_child(hud)
	add_child(canvas)
	car.set_meta("speed_label_path", car.get_path_to(hud))

func _make_box(node_name: String, size: Vector3, at: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = at
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	return body
