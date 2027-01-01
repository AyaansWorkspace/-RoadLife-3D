
extends CharacterBody3D

signal indicator_state_changed(direction: int, illuminated: bool)

@export_group("Vehicle data")
@export var vehicle_spec: RoadLifeVehicleSpec
@export_group("Fallback tuning")
@export var acceleration := 8.5
@export var braking := 12.0
@export var max_speed := 66.67
@export var reverse_speed := 9.0
@export var engine_drag := 2.0
@export var fuel_capacity := 60.0
@export_group("Handling")
@export var steering_rate := 1.25
@export var grip := 10.0
@export var handbrake_grip := 2.4
@export var gravity_strength := 22.0

var forward_speed := 0.0
var steering_input := 0.0
var fuel := 60.0
var damage := 0.0
var gear := 1
var rpm := 850.0
var headlights_on := false
var high_beams_on := false
var hazard_lights_on := false
var parking_brake_engaged := false
var handbrake_button_held := false
var camera_mode := 0
var engine_on := true
var speed_unit := "kmh"
var manual_shift_mode := false
var traction_control_enabled := true
var abs_enabled := true
var launch_control_enabled := false
var panels_open := false
var paint_color := Color(0.58, 0.055, 0.035)
var custom_paint_enabled := false
var livery_style := 0
var final_drive_ratio := 3.35
var gear_ratios := [3.15, 2.18, 1.62, 1.28, 1.02, 0.82]
var drift_active := false
var drift_angle_degrees := 0.0
var drift_score := 0.0
var drift_combo := 1.0
var _drift_idle_time := 0.0
var _drift_peak_angle := 0.0
var indicator_mode := 0
var _photo_mode := false
var _camera: Camera3D
var _headlights: Array[SpotLight3D] = []
var _wheels: Array[Node3D] = []
var _speed_label: Label
var _gear_label: Label
var _rpm_label: Label
var _fuel_label: Label
var _indicator_lights: Array[MeshInstance3D] = []
var _indicator_timer := 0.0
var _indicator_lit := false
var _body_visual: MeshInstance3D
var _steering_wheel: MeshInstance3D
var _gear_lever: Node3D
var _driver_right_arm: Node3D
var _last_gear := 1
var _gear_animation_timer := 0.0
var _previous_velocity := Vector3.ZERO
var g_force := 0.0

func _ready() -> void:
	if vehicle_spec != null:
		acceleration = vehicle_spec.acceleration_mps2
		braking = vehicle_spec.braking_mps2
		max_speed = vehicle_spec.max_speed_kmh / 3.6
		steering_rate = vehicle_spec.steering_response
		grip = vehicle_spec.lateral_grip
		handbrake_grip = vehicle_spec.handbrake_grip
		fuel_capacity = vehicle_spec.fuel_capacity_l
		gear_ratios = vehicle_spec.gear_ratios.duplicate()
		final_drive_ratio = vehicle_spec.final_drive_ratio
	fuel = clampf(fuel, 0.0, fuel_capacity)
	_camera = get_node_or_null("CameraPivot/ChaseCamera") as Camera3D
	_body_visual = get_node_or_null("BodyShell") as MeshInstance3D
	_steering_wheel = get_node_or_null("SteeringWheel") as MeshInstance3D
	for node in find_children("Headlight*", "SpotLight3D", true, false):
		_headlights.append(node as SpotLight3D)
	_cache_vehicle_visuals()
	for node in find_children("Headlight*", "SpotLight3D", true, false):
		if not _headlights.has(node):
			_headlights.append(node as SpotLight3D)

func _cache_vehicle_visuals() -> void:
	_wheels.clear()
	_indicator_lights.clear()
	for node in find_children("Wheel*", "Node3D", true, false):
		_wheels.append(node as Node3D)
	for node in find_children("Indicator*", "MeshInstance3D", true, false):
		_indicator_lights.append(node as MeshInstance3D)
	_body_visual = find_child("BodyShell", true, false) as MeshInstance3D
	_steering_wheel = find_child("SteeringWheel", true, false) as MeshInstance3D
	_gear_lever = find_child("GearLeverPivot", true, false) as Node3D
	_driver_right_arm = find_child("DriverRightArmPivot", true, false) as Node3D

func _rebuild_vehicle_visuals() -> void:
	for child in get_children():
		var child_name := str(child.name)
		if child is MeshInstance3D or child_name.begins_with("Wheel") or child_name in ["BespokeVehicleModel", "DoorLeftPivot", "DoorRightPivot", "HoodPivot", "TrunkPivot", "SunroofPivot", "GearLeverPivot", "DriverLeftArmPivot", "DriverRightArmPivot"]:
			child.free()
	if vehicle_spec != null and vehicle_spec.registry_id == "OOO-01":
		var bespoke_scene := load("res://scenes/vehicles/vortex_bolide_x01.tscn") as PackedScene
		if bespoke_scene != null:
			var bespoke_model := bespoke_scene.instantiate()
			bespoke_model.name = "BespokeVehicleModel"
			bespoke_model.set("body_color", paint_color if custom_paint_enabled else Color(0.025, 0.055, 0.085))
			bespoke_model.set("livery_style", livery_style)
			add_child(bespoke_model)
			_cache_vehicle_visuals()
			return
	var factory: Script = load("res://scripts/vehicle_visual_factory.gd")
	factory.build(self, vehicle_spec, paint_color, custom_paint_enabled, livery_style)
	_cache_vehicle_visuals()

func bind_hud(speed: Label, gear_text: Label, rpm_text: Label, fuel_text: Label) -> void:
	_speed_label = speed
	_gear_label = gear_text
	_rpm_label = rpm_text
	_fuel_label = fuel_text

func _physics_process(delta: float) -> void:
	_read_controls(delta)
	_apply_motion(delta)
	_update_powertrain(delta)
	_update_wheel_visuals(delta)
	_update_hud()
	_update_indicators(delta)
	g_force = (velocity - _previous_velocity).length() / 9.81 / maxf(delta, 0.001)
	_previous_velocity = velocity
	if Input.is_action_just_pressed("toggle_camera"):
		toggle_camera()
	if Input.is_action_just_pressed("toggle_lights"):
		toggle_lights()
	if Input.is_action_just_pressed("recover_vehicle"):
		recover_vehicle()
	if Input.is_action_just_pressed("toggle_engine"):
		toggle_engine()
	if Input.is_action_just_pressed("indicator_left"):
		set_indicator(-1)
	if Input.is_action_just_pressed("indicator_right"):
		set_indicator(1)

func _read_controls(delta: float) -> void:
	var throttle := Input.get_action_strength("accelerate") if engine_on else 0.0
	var brake_input := Input.get_action_strength("brake")
	var handbrake_pressed := Input.is_action_pressed("handbrake") or handbrake_button_held
	if parking_brake_engaged:
		throttle = 0.0
		brake_input = 1.0
	steering_input = Input.get_axis("steer_left", "steer_right")
	var damage_factor := 1.0 - clampf(damage * 0.25, 0.0, 0.25)
	var gear_factor := 1.0
	var engine_acceleration := acceleration
	var mass_factor := 1.0
	if vehicle_spec != null:
		mass_factor = clampf(1420.0 / maxf(vehicle_spec.mass_kg, 500.0), 0.72, 1.3)
	if vehicle_spec != null:
		var gear_ratio := 1.0
		if vehicle_spec.transmission != "Single Speed" and not gear_ratios.is_empty():
			gear_ratio = float(gear_ratios[clampi(gear - 1, 0, gear_ratios.size() - 1)])
			gear_factor = gear_ratio / maxf(float(gear_ratios[0]), 0.1)
		var torque_multiplier := _torque_curve_multiplier()
		engine_acceleration = acceleration * torque_multiplier * gear_factor * mass_factor
		var power_watts := vehicle_spec.horsepower * 745.7
		var power_limited_acceleration := power_watts * 0.88 / (maxf(absf(forward_speed), 5.0) * maxf(vehicle_spec.mass_kg, 500.0))
		engine_acceleration = minf(engine_acceleration, power_limited_acceleration)
	if traction_control_enabled:
		var lateral_slip := absf(velocity.dot(global_transform.basis.x))
		if lateral_slip > 2.2:
			throttle *= clampf(1.0 - (lateral_slip - 2.2) * 0.12, 0.42, 1.0)
	if throttle > 0.0 and fuel > 0.0:
		forward_speed = move_toward(forward_speed, max_speed * damage_factor, engine_acceleration * damage_factor * throttle * delta)
	elif brake_input > 0.0:
		if absf(forward_speed) > 0.35:
			var abs_factor := 0.88 if abs_enabled and absf(velocity.dot(global_transform.basis.x)) > 3.5 else 1.0
			forward_speed = move_toward(forward_speed, 0.0, braking * brake_input * abs_factor * delta)
		elif not parking_brake_engaged:
			forward_speed = move_toward(forward_speed, -reverse_speed, acceleration * brake_input * delta)
	else:
		forward_speed = move_toward(forward_speed, 0.0, engine_drag * delta)
	if handbrake_pressed and not parking_brake_engaged:
		throttle = 0.0
		forward_speed = move_toward(forward_speed, 0.0, braking * 0.85 * delta)

func _apply_motion(delta: float) -> void:
	var speed_factor := clampf(absf(forward_speed) / 12.0, 0.0, 1.0)
	var direction_sign := -1.0 if forward_speed < -0.15 else 1.0
	var handbrake_active := Input.is_action_pressed("handbrake") or handbrake_button_held or parking_brake_engaged
	var steering_scale := lerpf(1.0, 0.62, speed_factor)
	rotate_y(-steering_input * steering_rate * steering_scale * speed_factor * delta * direction_sign)
	var forward := -global_transform.basis.z
	var right := global_transform.basis.x
	var lateral_speed := velocity.dot(right)
	var target_lateral := -steering_input * minf(absf(forward_speed) * 0.42, 12.0) * direction_sign
	if absf(forward_speed) < 2.0:
		target_lateral = 0.0
	var grip_multiplier := 0.72
	if vehicle_spec != null:
		grip_multiplier = vehicle_spec.drift_grip_multiplier
	var downforce_factor := 1.0
	var steering_bias := 1.0
	if vehicle_spec != null:
		downforce_factor += clampf(speed_factor * speed_factor * vehicle_spec.aerodynamic_downforce * 0.12, 0.0, 0.28)
		steering_bias += (0.52 - vehicle_spec.front_weight_bias) * 0.18
	var handbrake_grip_factor := clampf(handbrake_grip / maxf(grip, 0.1), 0.16, 0.62)
	var active_grip := grip * downforce_factor * (handbrake_grip_factor if handbrake_active else grip_multiplier)
	lateral_speed = move_toward(lateral_speed, target_lateral, active_grip * steering_bias * delta * 2.5)
	velocity.x = forward.x * forward_speed + right.x * lateral_speed
	velocity.z = forward.z * forward_speed + right.z * lateral_speed
	if not is_on_floor():
		velocity.y -= gravity_strength * delta
	else:
		velocity.y = -0.5
	var slip_ratio := absf(lateral_speed) / maxf(absf(forward_speed), 0.1)
	drift_angle_degrees = rad_to_deg(atan(slip_ratio))
	drift_active = absf(forward_speed) > 8.0 and drift_angle_degrees >= 11.0 and absf(steering_input) > 0.08
	if drift_active:
		_drift_idle_time = 0.0
		_drift_peak_angle = maxf(_drift_peak_angle, drift_angle_degrees)
		var angle_quality := clampf(1.0 - absf(drift_angle_degrees - 28.0) / 38.0, 0.15, 1.0)
		var speed_quality := clampf(absf(forward_speed) / 24.0, 0.35, 1.5)
		drift_combo = minf(5.0, drift_combo + delta * 0.28)
		drift_score += absf(forward_speed) * angle_quality * speed_quality * drift_combo * delta * 1.8
	else:
		_drift_idle_time += delta
		if _drift_idle_time > 0.7:
			drift_combo = maxf(1.0, drift_combo - delta * 1.8)
		if _drift_idle_time > 1.6:
			_drift_peak_angle = 0.0
	var impact_speed_before := Vector2(velocity.x, velocity.z).length()
	move_and_slide()
	if get_slide_collision_count() > 0:
		var impact_speed_after := Vector2(velocity.x, velocity.z).length()
		var lost_speed := maxf(0.0, impact_speed_before - impact_speed_after)
		if lost_speed > 1.0:
			forward_speed = minf(forward_speed, impact_speed_after)
		if impact_speed_before > 8.0 and lost_speed > 2.5:
			damage = clampf(damage + minf(lost_speed * 0.0015, 0.08), 0.0, 1.0)
			_spawn_impact_sparks(get_slide_collision(0))

func _spawn_impact_sparks(collision: KinematicCollision3D) -> void:
	if collision == null or get_tree().current_scene == null:
		return
	var sparks := GPUParticles3D.new()
	sparks.name = "VehicleImpactSparks"
	sparks.amount = 20
	sparks.lifetime = 0.42
	sparks.one_shot = true
	sparks.explosiveness = 1.0
	var process_material := ParticleProcessMaterial.new()
	process_material.direction = collision.get_normal()
	process_material.spread = 48.0
	process_material.initial_velocity_min = 5.0
	process_material.initial_velocity_max = 12.0
	process_material.gravity = Vector3(0.0, -9.8, 0.0)
	process_material.angular_velocity_min = -220.0
	process_material.angular_velocity_max = 220.0
	process_material.damping_min = 2.0
	process_material.damping_max = 5.0
	sparks.process_material = process_material
	var spark_mesh := QuadMesh.new()
	spark_mesh.size = Vector2(0.045, 0.045)
	var spark_material := StandardMaterial3D.new()
	spark_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spark_material.albedo_color = Color(1.0, 0.48, 0.12)
	spark_material.emission_enabled = true
	spark_material.emission = Color(1.0, 0.24, 0.035)
	spark_mesh.material = spark_material
	sparks.draw_pass_1 = spark_mesh
	get_tree().current_scene.add_child(sparks)
	sparks.global_position = collision.get_position()
	sparks.finished.connect(sparks.queue_free)
	sparks.emitting = true

func _torque_curve_multiplier() -> float:
	if vehicle_spec == null:
		return 1.0
	var redline := maxf(vehicle_spec.engine_redline_rpm, 1000.0)
	var rpm_fraction := clampf(rpm / redline, 0.0, 1.08)
	if rpm_fraction <= 0.48:
		return lerpf(0.66, 1.0, rpm_fraction / 0.48)
	return lerpf(1.0, 0.70, clampf((rpm_fraction - 0.48) / 0.60, 0.0, 1.0))

func _update_powertrain(delta: float) -> void:
	var speed_kmh := absf(forward_speed) * 3.6
	var single_speed := vehicle_spec != null and vehicle_spec.transmission == "Single Speed"
	var redline := vehicle_spec.engine_redline_rpm if vehicle_spec != null else 7600.0
	if not single_speed and not manual_shift_mode:
		if rpm > redline * 0.91 and gear < gear_ratios.size():
			gear += 1
		elif rpm < redline * 0.34 and gear > 1:
			gear -= 1
	var wheel_radius := vehicle_spec.wheel_radius_m if vehicle_spec != null else 0.36
	var ratio := 1.0 if single_speed else float(gear_ratios[clampi(gear - 1, 0, gear_ratios.size() - 1)])
	var wheel_revolutions := speed_kmh / 3.6 / maxf(TAU * wheel_radius, 0.1)
	var calculated_rpm := wheel_revolutions * ratio * final_drive_ratio * 60.0
	var idle_rpm := vehicle_spec.engine_idle_rpm if vehicle_spec != null else 850.0
	rpm = clampf(maxf(idle_rpm, calculated_rpm), idle_rpm, redline * 1.08) if engine_on else 0.0
	if forward_speed > 0.0 and fuel > 0.0 and engine_on:
		var load := Input.get_action_strength("accelerate")
		fuel = maxf(0.0, fuel - delta * (0.00028 + load * (0.00075 + rpm / 9000000.0)))
	if launch_control_enabled and absf(forward_speed) < 2.0 and Input.is_action_pressed("accelerate"):
		rpm = minf(redline * 0.58, 5200.0)

func shift_up() -> void:
	if manual_shift_mode and gear < gear_ratios.size():
		gear += 1

func shift_down() -> void:
	if manual_shift_mode and gear > 1:
		gear -= 1

func set_handbrake_input(pressed: bool) -> void:
	handbrake_button_held = pressed

func toggle_traction_control() -> void:
	traction_control_enabled = not traction_control_enabled

func toggle_abs() -> void:
	abs_enabled = not abs_enabled

func toggle_launch_control() -> void:
	launch_control_enabled = not launch_control_enabled

func _update_wheel_visuals(delta: float) -> void:
	var spin := forward_speed * delta / 0.38
	var speed_factor := clampf(absf(forward_speed) / 45.0, 0.0, 1.0)
	if is_instance_valid(_body_visual):
		_body_visual.rotation.z = lerpf(_body_visual.rotation.z, -steering_input * speed_factor * 0.035, delta * 4.0)
	if is_instance_valid(_steering_wheel):
		_steering_wheel.rotation.z = lerpf(_steering_wheel.rotation.z, -steering_input * 2.1, delta * 9.0)
	if gear != _last_gear:
		_last_gear = gear
		_gear_animation_timer = 0.28
	_gear_animation_timer = maxf(0.0, _gear_animation_timer - delta)
	if is_instance_valid(_gear_lever):
		_gear_lever.rotation.x = lerpf(_gear_lever.rotation.x, -0.35 if _gear_animation_timer > 0.0 else 0.0, delta * 12.0)
	if is_instance_valid(_driver_right_arm):
		_driver_right_arm.rotation.y = lerpf(_driver_right_arm.rotation.y, 0.35 if _gear_animation_timer > 0.0 else 0.0, delta * 8.0)
	for wheel in _wheels:
		if not is_instance_valid(wheel):
			continue
		var tyre := wheel.get_node_or_null("Tyre") as MeshInstance3D
		if is_instance_valid(tyre):
			tyre.rotate_object_local(Vector3.UP, spin)
		if wheel.name == "WheelFL" or wheel.name == "WheelFR":
			wheel.rotation.y = steering_input * 0.32

func _update_hud() -> void:
	if is_instance_valid(_speed_label):
		var displayed_speed := absf(forward_speed) * (2.236936 if speed_unit == "mph" else 3.6)
		_speed_label.text = "%03d %s" % [int(displayed_speed), "mph" if speed_unit == "mph" else "km/h"]
	if is_instance_valid(_gear_label):
		_gear_label.text = "R" if forward_speed < -0.2 else str(gear)
	if is_instance_valid(_rpm_label):
		_rpm_label.text = "%.0f RPM" % rpm
	if is_instance_valid(_fuel_label):
		_fuel_label.text = "FUEL %02d%%" % int((fuel / maxf(fuel_capacity, 0.1)) * 100.0)

func toggle_camera() -> void:
	if not is_instance_valid(_camera):
		return
	camera_mode = (camera_mode + 1) % 6
	# Mode 0 is a correctly framed cockpit view; mode 2 is the close bonnet camera.
	var positions := [Vector3(0.0, 1.38, 0.34), Vector3(0.0, 2.85, 6.4), Vector3(0.0, 0.94, -1.42), Vector3(0.0, 0.62, -2.48), Vector3(0.0, 1.48, 5.35), Vector3(4.5, 1.85, 0.0)]
	var pitches := [-4.0, -15.0, -5.0, -2.0, -5.0, -8.0]
	_camera.position = positions[camera_mode]
	_camera.rotation_degrees = Vector3(pitches[camera_mode], 0.0, 0.0)
	_camera.fov = 68.0 if camera_mode == 0 else (72.0 if camera_mode == 2 else 76.0)


func set_vehicle_customization(new_paint: Color, new_livery_style: int, use_custom_paint: bool = true) -> void:
	paint_color = new_paint
	livery_style = clampi(new_livery_style, 0, 3)
	custom_paint_enabled = use_custom_paint
	_rebuild_vehicle_visuals()

func toggle_vehicle_panels() -> void:
	panels_open = not panels_open
	var door_angle := 0.72 if panels_open else 0.0
	var hood_angle := -0.42 if panels_open else 0.0
	var trunk_angle := 0.48 if panels_open else 0.0
	var roof_angle := 0.35 if panels_open else 0.0
	var left_door := find_child("DoorLeftPivot", true, false) as Node3D
	var right_door := find_child("DoorRightPivot", true, false) as Node3D
	var hood := find_child("HoodPivot", true, false) as Node3D
	var trunk := find_child("TrunkPivot", true, false) as Node3D
	var sunroof := find_child("SunroofPivot", true, false) as Node3D
	if is_instance_valid(left_door): left_door.rotation.y = -door_angle
	if is_instance_valid(right_door): right_door.rotation.y = door_angle
	if is_instance_valid(hood): hood.rotation.x = hood_angle
	if is_instance_valid(trunk): trunk.rotation.x = trunk_angle
	if is_instance_valid(sunroof): sunroof.rotation.x = roof_angle

func apply_vehicle_spec(spec: RoadLifeVehicleSpec) -> void:
	if spec == null:
		return
	vehicle_spec = spec
	panels_open = false
	manual_shift_mode = spec.transmission == "Manual" or spec.transmission == "Sequential"
	gear_ratios = spec.gear_ratios.duplicate()
	final_drive_ratio = spec.final_drive_ratio
	gear = 1
	acceleration = spec.acceleration_mps2
	braking = spec.braking_mps2
	max_speed = spec.max_speed_kmh / 3.6
	steering_rate = spec.steering_response
	grip = spec.lateral_grip
	handbrake_grip = spec.handbrake_grip
	fuel_capacity = spec.fuel_capacity_l
	fuel = minf(fuel, fuel_capacity)
	_rebuild_vehicle_visuals()

func toggle_engine() -> void:
	engine_on = not engine_on
	if not engine_on:
		forward_speed = move_toward(forward_speed, 0.0, 3.0)

func set_indicator(direction: int) -> void:
	hazard_lights_on = false
	indicator_mode = 0 if indicator_mode == direction else direction
	_indicator_timer = 0.0
	_indicator_lit = indicator_mode != 0
	_update_indicator_visibility(true)

func _update_indicators(delta: float) -> void:
	if indicator_mode == 0:
		return
	_indicator_timer += delta
	if _indicator_timer >= 0.45:
		_indicator_timer -= 0.45
		_indicator_lit = not _indicator_lit
		_update_indicator_visibility(false)

func _update_indicator_visibility(force_on: bool) -> void:
	if force_on:
		_indicator_lit = indicator_mode != 0
	var lit := indicator_mode != 0 and _indicator_lit
	for lamp in _indicator_lights:
		if not is_instance_valid(lamp):
			continue
		var lamp_name := str(lamp.name).to_lower()
		var is_left := lamp_name.contains("left") or lamp_name.ends_with("_l")
		var is_right := lamp_name.contains("right") or lamp_name.ends_with("_r")
		lamp.visible = lit and ((indicator_mode == 2) or (indicator_mode < 0 and is_left) or (indicator_mode > 0 and is_right))
	indicator_state_changed.emit(indicator_mode, lit)

func set_photo_mode(enabled: bool) -> void:
	_photo_mode = enabled
	if is_instance_valid(_camera):
		_camera.fov = 92.0 if enabled else (82.0 if camera_mode == 3 else 75.0)

func toggle_lights() -> void:
	headlights_on = not headlights_on
	if not headlights_on:
		high_beams_on = false
	_apply_headlight_state()

func toggle_high_beams() -> void:
	if not headlights_on:
		headlights_on = true
	high_beams_on = not high_beams_on
	_apply_headlight_state()

func _apply_headlight_state() -> void:
	for light in _headlights:
		if is_instance_valid(light):
			light.visible = headlights_on
			light.light_energy = 2.8 if high_beams_on else 1.5
			light.spot_range = 42.0 if high_beams_on else 26.0

func toggle_hazard_lights() -> void:
	hazard_lights_on = not hazard_lights_on
	if hazard_lights_on:
		indicator_mode = 2
		_indicator_timer = 0.0
		_indicator_lit = true
		_update_indicator_visibility(true)
	elif indicator_mode == 2:
		indicator_mode = 0
		_indicator_lit = false
		_update_indicator_visibility(true)

func toggle_gear_mode() -> void:
	if vehicle_spec != null and vehicle_spec.transmission == "Single Speed":
		manual_shift_mode = false
	else:
		manual_shift_mode = not manual_shift_mode
		if not manual_shift_mode:
			gear = clampi(gear, 1, maxi(gear_ratios.size(), 1))

func toggle_parking_brake() -> void:
	if absf(forward_speed) < 2.0:
		parking_brake_engaged = not parking_brake_engaged
	else:
		parking_brake_engaged = false

func get_vehicle_system_status() -> Dictionary:
	return {
		"ignition": engine_on,
		"lights": headlights_on,
		"high_beams": high_beams_on,
		"abs": abs_enabled,
		"tcs": traction_control_enabled,
		"gear_mode": "MANUAL" if manual_shift_mode else "AUTOMATIC",
		"launch_control": launch_control_enabled,
		"parking_brake": parking_brake_engaged,
		"hazards": hazard_lights_on,
		"fuel_percent": fuel / maxf(fuel_capacity, 0.1) * 100.0
	}

func recover_vehicle() -> void:
	handbrake_button_held = false
	parking_brake_engaged = false
	global_position = Vector3(0, 1.2, 18)
	rotation = Vector3.ZERO
	velocity = Vector3.ZERO
	forward_speed = 0.0
	damage = 0.0

func repair() -> void:
	damage = 0.0

func refuel() -> void:
	fuel = fuel_capacity

func get_vehicle_stats() -> Dictionary:
	if vehicle_spec == null:
		return {"name": "Unnamed vehicle", "horsepower": 0.0, "torque_nm": 0.0, "mass_kg": 0.0, "max_speed_kmh": max_speed * 3.6}
	return {
		"name": vehicle_spec.display_name,
		"class": vehicle_spec.vehicle_class,
		"horsepower": vehicle_spec.horsepower,
		"torque_nm": vehicle_spec.torque_nm,
		"mass_kg": vehicle_spec.mass_kg,
		"max_speed_kmh": vehicle_spec.max_speed_kmh,
		"g_force": g_force,
		"damage": damage,
		"fuel_percent": fuel / maxf(fuel_capacity, 0.1) * 100.0,
		"drivetrain": vehicle_spec.drivetrain,
		"transmission": vehicle_spec.transmission,
		"drift_active": drift_active,
		"drift_angle_degrees": drift_angle_degrees,
		"drift_score": drift_score,
		"drift_combo": drift_combo,
		"engine_character": vehicle_spec.engine_character,
		"audio_profile": vehicle_spec.audio_profile
	}
