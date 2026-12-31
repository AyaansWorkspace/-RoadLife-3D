extends Node3D
## Mobile-scaled local precipitation and Sakura petal effects.
var player: Node3D
var director: Node
var rain: GPUParticles3D
var petals: GPUParticles3D

func setup(follow_target: Node3D, game_director: Node) -> void:
	player = follow_target
	director = game_director
	_build_particles()
	if director.has_signal("weather_changed"):
		director.weather_changed.connect(_on_weather_changed)
	_on_weather_changed(str(director.get("weather")))

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return
	global_position = player.global_position + Vector3(0, 7.0, 0)
	var in_sakura := player.global_position.z < -180.0
	petals.emitting = in_sakura and str(director.get("weather")) != "Rain"

func _build_particles() -> void:
	rain = GPUParticles3D.new()
	rain.name = "LocalRain"
	rain.amount = 260
	rain.lifetime = 1.25
	rain.explosiveness = 0.0
	rain.emitting = false
	var rain_process := ParticleProcessMaterial.new()
	rain_process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	rain_process.emission_box_extents = Vector3(26, 10, 26)
	rain_process.direction = Vector3(0, -1, 0)
	rain_process.spread = 4.0
	rain_process.initial_velocity_min = 19.0
	rain_process.initial_velocity_max = 27.0
	rain_process.gravity = Vector3(0, -22, 0)
	rain.process_material = rain_process
	var rain_mesh := QuadMesh.new()
	rain_mesh.size = Vector2(0.018, 0.24)
	var rain_material := StandardMaterial3D.new()
	rain_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rain_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_material.albedo_color = Color(0.55, 0.72, 0.88, 0.62)
	rain_mesh.material = rain_material
	rain.draw_pass_1 = rain_mesh
	add_child(rain)
	petals = GPUParticles3D.new()
	petals.name = "SakuraPetals"
	petals.amount = 55
	petals.lifetime = 5.5
	petals.emitting = false
	var petal_process := ParticleProcessMaterial.new()
	petal_process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	petal_process.emission_box_extents = Vector3(25, 7, 25)
	petal_process.direction = Vector3(0.8, -0.25, 0.15)
	petal_process.spread = 38.0
	petal_process.initial_velocity_min = 0.6
	petal_process.initial_velocity_max = 2.0
	petal_process.gravity = Vector3(0, -0.25, 0)
	petal_process.angular_velocity_min = -90.0
	petal_process.angular_velocity_max = 90.0
	petals.process_material = petal_process
	var petal_mesh := QuadMesh.new()
	petal_mesh.size = Vector2(0.11, 0.07)
	var petal_material := StandardMaterial3D.new()
	petal_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	petal_material.albedo_color = Color(0.95, 0.58, 0.72, 0.9)
	petal_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	petal_mesh.material = petal_material
	petals.draw_pass_1 = petal_mesh
	add_child(petals)

func _on_weather_changed(weather_name: String) -> void:
	if is_instance_valid(rain):
		rain.emitting = weather_name == "Rain"

func set_quality(preset: String) -> void:
	if not is_instance_valid(rain) or not is_instance_valid(petals):
		return
	match preset:
		"Performance":
			rain.amount = 100
			petals.amount = 24
		"High":
			rain.amount = 420
			petals.amount = 100
		"Ultra":
			rain.amount = 520
			petals.amount = 135
		_:
			rain.amount = 260
			petals.amount = 55

