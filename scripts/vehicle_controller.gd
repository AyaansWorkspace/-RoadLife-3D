extends CharacterBody3D

@export var acceleration := 18.0
@export var braking := 28.0
@export var max_speed := 42.0
@export var reverse_speed := 10.0
@export var steering_rate := 1.65
@export var grip := 7.0

var forward_speed := 0.0
var steering_input := 0.0
var speed_label: Label

func _ready() -> void:
	var label_path: NodePath = get_meta("speed_label_path", NodePath())
	if not label_path.is_empty():
		speed_label = get_node_or_null(label_path) as Label

func _physics_process(delta: float) -> void:
	_read_controls(delta)
	_apply_motion(delta)
	_update_hud()

func _read_controls(delta: float) -> void:
	var throttle := Input.get_action_strength("accelerate")
	var brake_input := Input.get_action_strength("brake")
	steering_input = Input.get_axis("steer_left", "steer_right")
	if throttle > 0.0:
		forward_speed = move_toward(forward_speed, max_speed, acceleration * throttle * delta)
	elif brake_input > 0.0:
		if forward_speed > 0.5:
			forward_speed = move_toward(forward_speed, 0.0, braking * brake_input * delta)
		else:
			forward_speed = move_toward(forward_speed, -reverse_speed, acceleration * brake_input * delta)
	else:
		forward_speed = move_toward(forward_speed, 0.0, 4.0 * delta)
	if Input.is_action_pressed("handbrake"):
		forward_speed = move_toward(forward_speed, 0.0, 8.0 * delta)

func _apply_motion(delta: float) -> void:
	var speed_factor := clampf(absf(forward_speed) / 8.0, 0.0, 1.0)
	var direction_sign := signf(forward_speed) if absf(forward_speed) > 0.1 else 1.0
	rotate_y(-steering_input * steering_rate * speed_factor * delta * direction_sign)
	var target_velocity := -global_transform.basis.z * forward_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, grip * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, grip * delta)
	velocity.y -= 22.0 * delta
	move_and_slide()

func _update_hud() -> void:
	if is_instance_valid(speed_label):
		speed_label.text = "ROADLIFE 3D  |  %03d km/h" % int(absf(forward_speed) * 3.6)
