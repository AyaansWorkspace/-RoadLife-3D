extends CharacterBody3D
@export_group("Powertrain")
@export var acceleration := 16.0
@export var braking := 30.0
@export var max_speed := 48.0
@export var reverse_speed := 9.0
@export var engine_drag := 2.4
@export var fuel_capacity := 60.0
@export_group("Handling")
@export var steering_rate := 1.45
@export var grip := 8.5
@export var handbrake_grip := 2.2
@export var gravity_strength := 22.0
var forward_speed := 0.0
var steering_input := 0.0
var fuel := 60.0
var damage := 0.0
var gear := 1
var rpm := 850.0
var headlights_on := false
var camera_mode := 0
var _camera: Camera3D
var _headlights: Array[SpotLight3D] = []
var _speed_label: Label
var _gear_label: Label
var _rpm_label: Label
var _fuel_label: Label

func _ready() -> void:
	fuel = fuel_capacity
	_camera = get_node_or_null("CameraPivot/ChaseCamera") as Camera3D
	for node in find_children("Headlight*", "SpotLight3D", true, false):
		_headlights.append(node as SpotLight3D)

func bind_hud(speed: Label, gear_text: Label, rpm_text: Label, fuel_text: Label) -> void:
	_speed_label = speed
	_gear_label = gear_text
	_rpm_label = rpm_text
	_fuel_label = fuel_text

func _physics_process(delta: float) -> void:
	_read_controls(delta)
	_apply_motion(delta)
	_update_powertrain(delta)
	_update_hud()
	if Input.is_action_just_pressed("toggle_camera"): toggle_camera()
	if Input.is_action_just_pressed("toggle_lights"): toggle_lights()
	if Input.is_action_just_pressed("recover_vehicle"): recover_vehicle()

func _read_controls(delta: float) -> void:
	var throttle := Input.get_action_strength("accelerate")
	var brake_input := Input.get_action_strength("brake")
	steering_input = Input.get_axis("steer_left", "steer_right")
	var damage_factor := 1.0 - clampf(damage * 0.35, 0.0, 0.35)
	if throttle > 0.0 and fuel > 0.0:
		forward_speed = move_toward(forward_speed, max_speed * damage_factor, acceleration * throttle * delta)
	elif brake_input > 0.0:
		if forward_speed > 0.35:
			forward_speed = move_toward(forward_speed, 0.0, braking * brake_input * delta)
		else:
			forward_speed = move_toward(forward_speed, -reverse_speed, acceleration * brake_input * delta)
	else:
		forward_speed = move_toward(forward_speed, 0.0, engine_drag * delta)
	if Input.is_action_pressed("handbrake"):
		forward_speed = move_toward(forward_speed, 0.0, 1.1 * delta)

func _apply_motion(delta: float) -> void:
	var speed_factor := clampf(absf(forward_speed) / 10.0, 0.0, 1.0)
	var direction_sign := signf(forward_speed) if absf(forward_speed) > 0.15 else 1.0
	var handbrake_active := Input.is_action_pressed("handbrake")
	var steering_scale := lerpf(1.0, 0.72, speed_factor)
	rotate_y(-steering_input * steering_rate * steering_scale * speed_factor * delta * direction_sign)
	var target_velocity := -global_transform.basis.z * forward_speed
	var active_grip := handbrake_grip if handbrake_active else grip
	velocity.x = move_toward(velocity.x, target_velocity.x, active_grip * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, active_grip * delta)
	velocity.y -= gravity_strength * delta
	move_and_slide()
	if get_slide_collision_count() > 0 and absf(forward_speed) > 8.0:
		damage = clampf(damage + 0.002, 0.0, 1.0)

func _update_powertrain(delta: float) -> void:
	var speed_kmh := absf(forward_speed) * 3.6
	gear = 1 if speed_kmh < 22.0 else (2 if speed_kmh < 48.0 else (3 if speed_kmh < 82.0 else (4 if speed_kmh < 125.0 else 5)))
	rpm = clampf(850.0 + speed_kmh * 52.0 / float(gear), 850.0, 7200.0)
	if forward_speed > 0.0 and fuel > 0.0:
		fuel = maxf(0.0, fuel - delta * (0.0007 + Input.get_action_strength("accelerate") * 0.0018))

func _update_hud() -> void:
	if is_instance_valid(_speed_label): _speed_label.text = "%03d km/h" % int(absf(forward_speed) * 3.6)
	if is_instance_valid(_gear_label): _gear_label.text = "R" if forward_speed < -0.2 else str(gear)
	if is_instance_valid(_rpm_label): _rpm_label.text = "%.0f RPM" % rpm
	if is_instance_valid(_fuel_label): _fuel_label.text = "FUEL %02d%%" % int((fuel / maxf(fuel_capacity, 0.1)) * 100.0)

func toggle_camera() -> void:
	if not is_instance_valid(_camera): return
	camera_mode = (camera_mode + 1) % 3
	_camera.position = [Vector3(0, 1.1, 0), Vector3(0, 1.55, 2), Vector3(0, 2.4, 7.2)][camera_mode]
	_camera.rotation_degrees.x = [-1.0, -2.0, -12.0][camera_mode]

func toggle_lights() -> void:
	headlights_on = not headlights_on
	for light in _headlights:
		if is_instance_valid(light): light.visible = headlights_on

func recover_vehicle() -> void:
	global_position = Vector3(0, 1.2, 18)
	rotation = Vector3.ZERO
	velocity = Vector3.ZERO
	forward_speed = 0.0
	damage = 0.0

func repair() -> void: damage = 0.0
func refuel() -> void: fuel = fuel_capacity
