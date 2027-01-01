extends CanvasLayer
var player: CharacterBody3D
var director: Node
var speed_label: Label
var gear_label: Label
var rpm_label: Label
var fuel_label: Label
var status_label: Label
var garage_label: Label
var waypoint_label: Label
var district_label: Label
var fps_label: Label
var telemetry_label: Label
var indicator_label: Label
var _hud_panel: ColorRect
var world_systems: Node
var garage: Node
var settings: Node
var audio_manager: Node
var runtime_services: Node

func setup(vehicle: CharacterBody3D, game_director: Node) -> void:
	player = vehicle
	director = game_director
	_build_hud()
	player.call("bind_hud", speed_label, gear_label, rpm_label, fuel_label)

func bind_systems(world: Node, garage_service: Node, settings_service: Node, audio_service: Node) -> void:
	world_systems = world
	garage = garage_service
	settings = settings_service
	audio_manager = audio_service

func bind_runtime_services(service: Node) -> void:
	runtime_services = service

func _process(_delta: float) -> void:
	if not is_instance_valid(player): return
	status_label.text = "%s | %02d:%02d | CR %d" % [str(director.get("weather")), int(director.get("clock_hours")), int(fposmod(float(director.get("clock_hours")) * 60.0, 60.0)), int(director.get("credits"))]
	if is_instance_valid(settings):
		player.set("speed_unit", str(settings.get("units")))
		var current_spec: RoadLifeVehicleSpec = player.get("vehicle_spec")
		if current_spec != null:
			player.set("steering_rate", current_spec.steering_response * float(settings.get("steering_sensitivity")))
		var hud_scale := float(settings.get("hud_scale"))
		for child in get_children():
			if child is Control:
				child.scale = Vector2(hud_scale, hud_scale)
		if is_instance_valid(_hud_panel):
			var panel_color := _hud_panel.color
			panel_color.a = float(settings.get("hud_opacity"))
			_hud_panel.color = panel_color
		if is_instance_valid(fps_label):
			fps_label.visible = bool(settings.get("show_fps"))
			fps_label.text = "FPS %d" % Engine.get_frames_per_second()
	if is_instance_valid(indicator_label):
		var signal_mode := int(player.get("indicator_mode"))
		var signal_lit := signal_mode != 0 and float(player.get("_indicator_timer")) < 0.22
		indicator_label.text = "◀ LEFT" if signal_mode < 0 else ("RIGHT ▶" if signal_mode > 0 else "SIGNALS OFF")
		indicator_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.16) if signal_lit else Color(0.52, 0.59, 0.65))
	if is_instance_valid(garage):
		var stats: Dictionary = player.call("get_vehicle_stats")
		garage_label.text = "%s | %d HP | %d Nm | %d km/h" % [str(stats.get("name", "Vehicle")), int(stats.get("horsepower", 0)), int(stats.get("torque_nm", 0)), int(stats.get("max_speed_kmh", 0))]
		var telemetry: Dictionary = runtime_services.call("get_telemetry") if is_instance_valid(runtime_services) else {}
		var distance_km := float(telemetry.get("distance_km", director.get("total_distance_km")))
		telemetry_label.text = "G %.2f | DMG %d%% | DRIFT %d | FUEL %d%% | %.1f KM" % [float(stats.get("g_force", 0.0)), int(float(stats.get("damage", 0.0)) * 100.0), int(telemetry.get("drift_score", 0)), int(float(stats.get("fuel_percent", 0.0))), distance_km]

func _build_hud() -> void:
	_hud_panel = ColorRect.new()
	_hud_panel.color = Color(0.015, 0.025, 0.04, 0.68)
	_hud_panel.position = Vector2(18, 16)
	_hud_panel.size = Vector2(310, 132)
	add_child(_hud_panel)
	speed_label = _label("000 km/h", Vector2(32, 22), 30)
	gear_label = _label("1", Vector2(32, 64), 22)
	rpm_label = _label("850 RPM", Vector2(92, 68), 18)
	fuel_label = _label("FUEL 100%", Vector2(32, 101), 15)
	status_label = _label("Clear | 10:00", Vector2(350, 24), 17)
	district_label = _label("COASTAL HIGHWAY", Vector2(350, 52), 15)
	district_label.name = "DistrictLabel"
	waypoint_label = _label("NEXT CHECKPOINT", Vector2(350, 78), 14)
	waypoint_label.name = "WaypointLabel"
	garage_label = _label("Kitsune GT | RWD | 280 HP", Vector2(350, 104), 14)
	garage_label.name = "GarageLabel"
	fps_label = _label("FPS 60", Vector2(980, 22), 14)
	fps_label.visible = false
	telemetry_label = _label("G 0.00 | DAMAGE 0% | DRIFT 0", Vector2(350, 130), 14)
	indicator_label = _label("SIGNALS OFF", Vector2(350, 154), 14)
	indicator_label.name = "IndicatorStatus"
	_add_action_button("ACCEL", Vector2(1090, 570), Vector2(150, 90), "accelerate")
	_add_action_button("BRAKE / REV", Vector2(920, 570), Vector2(150, 90), "brake")
	_add_action_button("LEFT", Vector2(26, 570), Vector2(110, 90), "steer_left")
	_add_action_button("RIGHT", Vector2(146, 570), Vector2(110, 90), "steer_right")
	_add_action_button("HANDBRAKE", Vector2(760, 590), Vector2(145, 65), "handbrake")
	_add_button(Vector2(1080, 22), "CAM", func(): player.call("toggle_camera"))
	_add_button(Vector2(1160, 22), "LIGHTS", func(): player.call("toggle_lights"))
	_add_button(Vector2(1080, 72), "WEATHER", func(): director.call("cycle_weather"))
	_add_button(Vector2(1160, 72), "RECOVER", func(): player.call("recover_vehicle"))
	_add_button(Vector2(1080, 122), "ENGINE", func(): player.call("toggle_engine"))
	_add_button(Vector2(1160, 122), "EVENT", func(): world_systems.call("start_checkpoint_event") if is_instance_valid(world_systems) else null)
	_add_button(Vector2(1080, 172), "DRIFT", func(): world_systems.call("start_drift_event") if is_instance_valid(world_systems) else null)
	_add_button(Vector2(1160, 172), "PHOTO", func(): world_systems.call("toggle_photo_mode") if is_instance_valid(world_systems) else null)
	_add_button(Vector2(1080, 222), "GARAGE", func(): garage.call("next_vehicle") if is_instance_valid(garage) else null)
	_add_button(Vector2(1160, 222), "UPGRADE", func(): garage.call("purchase_performance_upgrade") if is_instance_valid(garage) else null)
	_add_button(Vector2(1080, 372), "BUY CAR", func(): garage.call("purchase_next_vehicle") if is_instance_valid(garage) else null)
	_add_button(Vector2(1160, 372), "DYNO", func(): _show_dyno())
	_add_button(Vector2(1080, 272), "QUALITY", func(): settings.call("cycle_quality", get_tree().root) if is_instance_valid(settings) else null)
	_add_button(Vector2(1160, 272), "REPAIR", func(): garage.call("service_repair") if is_instance_valid(garage) else null)
	_add_button(Vector2(1080, 322), "REFUEL", func(): garage.call("service_refuel") if is_instance_valid(garage) else null)
	_add_button(Vector2(1160, 322), "SOUND", func(): audio_manager.call("toggle_audio") if is_instance_valid(audio_manager) else null)
	_add_button(Vector2(1080, 422), "LEFT SIG", func(): player.call("set_indicator", -1))
	_add_button(Vector2(1160, 422), "RIGHT SIG", func(): player.call("set_indicator", 1))
	_add_button(Vector2(1080, 472), "REPLAY", func(): world_systems.call("play_replay") if is_instance_valid(world_systems) else null)
	_add_button(Vector2(760, 522), "SHIFT +", func(): player.call("shift_up"))
	_add_button(Vector2(840, 522), "SHIFT -", func(): player.call("shift_down"))
	_add_button(Vector2(920, 522), "TCS", func(): player.call("toggle_traction_control"))
	_add_button(Vector2(1000, 522), "ABS", func(): player.call("toggle_abs"))
	_add_button(Vector2(1080, 522), "PANELS", func(): player.call("toggle_vehicle_panels"))
	_add_button(Vector2(1160, 522), "LAUNCH", func(): player.call("toggle_launch_control"))
	_add_button(Vector2(1160, 472), "PAUSE", func():
		var frontend := get_parent().get_node_or_null("GameFrontend")
		if is_instance_valid(frontend): frontend.call("open_pause")
	)

func _show_dyno() -> void:
	var stats: Dictionary = player.call("get_vehicle_stats")
	garage_label.text = "%s | %s | %d HP | %d Nm | %d km/h" % [str(stats.get("name", "Vehicle")), str(stats.get("drivetrain", "RWD")), int(stats.get("horsepower", 0)), int(stats.get("torque_nm", 0)), int(stats.get("max_speed_kmh", 0))]

func _label(value: String, at: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.position = at
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
	add_child(label)
	return label

func _add_action_button(caption: String, at: Vector2, button_size: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.position = at
	button.size = button_size
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	add_child(button)

func _add_button(at: Vector2, caption: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.position = at
	button.size = Vector2(76, 40)
	button.pressed.connect(callback)
	add_child(button)
