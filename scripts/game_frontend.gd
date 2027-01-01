extends CanvasLayer
## Responsive title, pause, garage, settings and daily-check-in interface.
## Kept active while the simulation is paused.

var player: Node
var director: Node
var garage: Node
var settings: Node
var audio_manager: Node
var progression: Node
var world: Node
var acquisition: Node
var _root: Control
var _shade: ColorRect
var _panel: PanelContainer
var _body: VBoxContainer
var _screen := "main"
var _notice: Label

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func setup(vehicle: Node, game_director: Node, garage_manager: Node, settings_manager: Node, audio: Node, career: Node, world_systems: Node, acquisition_service: Node) -> void:
	player = vehicle
	director = game_director
	garage = garage_manager
	settings = settings_manager
	audio_manager = audio
	progression = career
	world = world_systems
	acquisition = acquisition_service
	_build()
	_show_main_menu()
	get_tree().paused = true
	if progression.has_signal("notification_requested"):
		progression.notification_requested.connect(_show_notice)
	if acquisition.has_signal("acquisition_notice"):
		acquisition.acquisition_notice.connect(_show_notice)
	if world.has_signal("event_completed"):
		world.event_completed.connect(_on_event_completed)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if _screen == "game":
			open_pause()
		elif _screen == "pause":
			resume_game()
		get_viewport().set_input_as_handled()

func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	_shade = ColorRect.new()
	_shade.color = Color(0.008, 0.015, 0.025, 0.70)
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_shade)
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(440, 420)
	_panel.size = Vector2(440, 420)
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.position = Vector2(-220, -210)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.025, 0.045, 0.065, 0.97)
	panel_style.border_color = Color(0.20, 0.58, 0.68, 0.95)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(18)
	panel_style.shadow_color = Color(0.0, 0.0, 0.0, 0.48)
	panel_style.shadow_size = 18
	panel_style.content_margin_left = 24.0
	panel_style.content_margin_right = 24.0
	panel_style.content_margin_top = 20.0
	panel_style.content_margin_bottom = 20.0
	_panel.add_theme_stylebox_override("panel", panel_style)
	_root.add_child(_panel)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_panel.add_child(scroll)
	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 12)
	scroll.add_child(_body)
	_notice = Label.new()
	_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice.add_theme_color_override("font_color", Color(0.5, 0.9, 1.0))
	_notice.visible = false
	_root.add_child(_notice)

func _clear_body() -> void:
	for child in _body.get_children():
		child.queue_free()

func _heading(text_value: String, subtitle: String = "") -> void:
	var title := Label.new()
	title.text = text_value
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	_body.add_child(title)
	if subtitle != "":
		var sub := Label.new()
		sub.text = subtitle
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_body.add_child(sub)

func _button(caption: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 50)
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color(0.88, 0.95, 0.98))
	button.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.055, 0.12, 0.15, 0.98)
	normal.border_color = Color(0.12, 0.36, 0.43)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(9)
	normal.content_margin_left = 14.0
	normal.content_margin_right = 14.0
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.08, 0.24, 0.29, 1.0)
	hover.border_color = Color(0.28, 0.76, 0.84)
	var pressed_style := normal.duplicate() as StyleBoxFlat
	pressed_style.bg_color = Color(0.035, 0.075, 0.10, 1.0)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed_style)
	button.pressed.connect(callback)
	_body.add_child(button)

func _show_main_menu() -> void:
	_screen = "main"
	_root.visible = true
	_panel.custom_minimum_size = Vector2(440, 500)
	_panel.size = Vector2(440, 500)
	_panel.position = Vector2(-220, -250)
	_clear_body()
	_heading("ROADLIFE", "THE OPEN ROAD IS YOURS")
	_button("PLAY", Callable(self, "resume_game"))
	_button("GARAGE", Callable(self, "_show_garage"))
	_button("70-VEHICLE REGISTRY", Callable(self, "_show_vehicle_registry"))
	_button("FAST TRAVEL & GPS", Callable(self, "_show_travel"))
	_button("SPECIAL COLLECTION & AUCTIONS", Callable(self, "_show_special_collection"))
	_button("DAILY CHECK-IN", Callable(self, "_claim_daily"))
	_button("EVENTS & CHALLENGES", Callable(self, "_show_events"))
	_button("CAREER & CONTRACTS", Callable(self, "_show_career"))
	_button("SETTINGS", Callable(self, "_show_settings"))
	_button("QUIT TO DESKTOP", Callable(self, "_quit_game"))

func open_pause() -> void:
	if _screen != "game":
		return
	get_tree().paused = true
	_screen = "pause"
	_root.visible = true
	_panel.custom_minimum_size = Vector2(420, 420)
	_panel.size = Vector2(420, 420)
	_panel.position = Vector2(-210, -210)
	_clear_body()
	_heading("PAUSED", "Take a moment before the next drive.")
	_button("RESUME", Callable(self, "resume_game"))
	_button("GARAGE", Callable(self, "_show_garage"))
	_button("70-VEHICLE REGISTRY", Callable(self, "_show_vehicle_registry"))
	_button("FAST TRAVEL & GPS", Callable(self, "_show_travel"))
	_button("SPECIAL COLLECTION & AUCTIONS", Callable(self, "_show_special_collection"))
	_button("EVENTS & CHALLENGES", Callable(self, "_show_events"))
	_button("CAREER & CONTRACTS", Callable(self, "_show_career"))
	_button("SETTINGS", Callable(self, "_show_settings"))
	_button("MAIN MENU", Callable(self, "_show_main_menu"))

func resume_game() -> void:
	_screen = "game"
	_root.visible = false
	get_tree().paused = false


func _show_vehicle_registry() -> void:
	_screen = "registry"
	_root.visible = true
	_panel.custom_minimum_size = Vector2(600, 580)
	_panel.size = Vector2(600, 580)
	_panel.position = Vector2(-300, -290)
	_clear_body()
	_heading("VEHICLE REGISTRY", "%d owned of %d vehicles" % [int(garage.call("get_owned_count")), int(garage.call("get_vehicle_count"))])
	var specs: Array = garage.get("vehicle_specs")
	var owned: Array = garage.get("owned")
	for index in range(specs.size()):
		var spec: RoadLifeVehicleSpec = specs[index]
		var status := "OWNED" if bool(owned[index]) else "LOCKED"
		var row := Label.new()
		row.text = "%02d  %s  [%s]\n%s | %s | %s" % [index + 1, spec.display_name, status, spec.vehicle_class, spec.rarity, spec.acquisition_method]
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_body.add_child(row)
	_button("BACK", Callable(self, "_show_pause_or_main"))

func _show_garage() -> void:
	_screen = "garage"
	_root.visible = true
	_clear_body()
	var stats: Dictionary = player.call("get_vehicle_stats")
	_heading("GARAGE", "%s | %s" % [str(stats.get("name", "Vehicle")), str(stats.get("drivetrain", "RWD"))])
	var info := Label.new()
	info.text = "%d HP  •  %d Nm  •  %d km/h\nOwned: %d / %d" % [int(stats.get("horsepower", 0)), int(stats.get("torque_nm", 0)), int(stats.get("max_speed_kmh", 0)), int(garage.call("get_owned_count")), int(garage.call("get_vehicle_count"))]
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.add_child(info)
	_button("NEXT OWNED VEHICLE", func(): garage.call("next_vehicle"); _show_garage())
	_button("BUY NEXT SHOWROOM VEHICLE", func(): _show_notice("Purchase successful." if garage.call("purchase_next_vehicle") else "Not enough credits or showroom complete."); _show_garage())
	_button("PERFORMANCE UPGRADE", func(): _show_notice("Upgrade installed." if garage.call("purchase_performance_upgrade") else "Upgrade unavailable."); _show_garage())
	_button("CHANGE PAINT — 2,500 CR", func(): _show_notice("Paint applied." if garage.call("cycle_selected_paint") else "Not enough credits."); _show_garage())
	_button("CHANGE LIVERY — 3,500 CR", func(): _show_notice("Livery applied." if garage.call("cycle_selected_livery") else "Not enough credits."); _show_garage())
	_button("REPAIR VEHICLE", func(): _show_notice("Repair complete." if garage.call("service_repair") else "Visit a service station and have credits available."); _show_garage())
	_button("REFUEL", func(): _show_notice("Refuelled." if garage.call("service_refuel") else "Visit a service station and have credits available."); _show_garage())
	_button("BACK", Callable(self, "_show_pause_or_main"))



func _show_special_collection() -> void:
	_screen = "special"
	_root.visible = true
	_clear_body()
	_panel.custom_minimum_size = Vector2(560, 560)
	_panel.size = Vector2(560, 560)
	_panel.position = Vector2(-280, -280)
	_heading("SPECIAL COLLECTION", "Hidden discoveries, fixed-price auctions and mastery challenges")
	for row in acquisition.call("get_board"):
		if bool(row.owned):
			continue
		var item := Label.new()
		item.text = "%s  •  %s\n%s" % [str(row.name), str(row.rarity), str(row.requirement)]
		item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_body.add_child(item)
		var vehicle_id := str(row.id)
		var action := Button.new()
		action.text = "ACQUIRE — %d CR" % int(row.price) if int(row.price) > 0 else ("UNLOCK" if bool(row.eligible) else "CHALLENGE LOCKED")
		action.disabled = not bool(row.eligible)
		action.custom_minimum_size = Vector2(0, 42)
		action.pressed.connect(func(): acquisition.call("attempt_acquire", vehicle_id); _show_special_collection())
		_body.add_child(action)
	_button("BACK", Callable(self, "_show_pause_or_main"))

func _show_travel() -> void:
	_screen = "travel"
	_root.visible = true
	_clear_body()
	_heading("WORLD MAP", "Choose a discovered destination for fast travel.")
	var destinations := [
		["Sakura Coast", "sakura_coast"],
		["Harbor City", "harbor_city"],
		["Mountain Pass", "mountain_pass"],
		["Industrial District", "industrial_district"],
		["Coastal Highway", "coastal_highway"]
	]
	for destination in destinations:
		var destination_name := str(destination[0])
		var destination_id := str(destination[1])
		_button(destination_name, func():
			if world.call("fast_travel_to", destination_id):
				_show_notice("Travelled to " + destination_name)
				resume_game()
			else:
				_show_notice("Destination unavailable.")
		)
	_button("SET GPS TO NEXT CHECKPOINT", func(): world.call("set_waypoint", player.global_position + Vector3(0, 0, -180)); _show_notice("GPS waypoint updated."))
	_button("CAR MEET", func(): _show_notice("Car meet started." if world.call("start_car_meet") else "Drive closer to the Harbor City meet location."))
	_button("BACK", Callable(self, "_show_pause_or_main"))

func _show_settings() -> void:
	_screen = "settings"
	_root.visible = true
	_clear_body()
	_heading("SETTINGS", "Mobile performance and driving preferences")
	_button("GRAPHICS: " + str(settings.get("quality_preset")), func(): settings.call("cycle_quality", get_tree().root); _show_settings())
	_button("AUDIO: " + ("ON" if bool(audio_manager.get("_enabled")) else "OFF"), func(): audio_manager.call("toggle_audio"); _show_settings())
	_button("STEERING SENSITIVITY: %.1f" % float(settings.get("steering_sensitivity")), func(): settings.set("steering_sensitivity", clampf(float(settings.get("steering_sensitivity")) + 0.1, 0.5, 1.8)); settings.call("save_settings"); _show_settings())
	_button("HUD SCALE: %.1f" % float(settings.get("hud_scale")), func(): settings.call("set_hud_scale", 0.7 if float(settings.get("hud_scale")) > 1.2 else float(settings.get("hud_scale")) + 0.1); _show_settings())
	_button("HUD OPACITY: %.2f" % float(settings.get("hud_opacity")), func(): settings.call("set_hud_opacity", 0.35 if float(settings.get("hud_opacity")) > 0.95 else float(settings.get("hud_opacity")) + 0.15); _show_settings())
	_button("SPEED UNITS: " + str(settings.get("units")).to_upper(), func(): settings.call("cycle_units"); _show_settings())
	_button("FPS COUNTER: " + ("ON" if bool(settings.get("show_fps")) else "OFF"), func(): settings.call("toggle_fps"); _show_settings())
	_button("MASTER VOLUME +", func(): settings.call("adjust_master_volume", 0.1); _show_settings())
	_button("MASTER VOLUME -", func(): settings.call("adjust_master_volume", -0.1); _show_settings())
	_button("BACK", Callable(self, "_show_pause_or_main"))


func _show_events() -> void:
	_screen = "events"
	_root.visible = true
	_clear_body()
	_heading("EVENTS", "Choose a driving challenge.")
	_button("CHECKPOINT RUN", func(): world.call("start_checkpoint_event"); resume_game())
	_button("SPRINT", func(): world.call("start_sprint_event"); resume_game())
	_button("DRIFT CHALLENGE", func(): world.call("start_drift_event"); resume_game())
	_button("SPEED TRAP", func(): world.call("start_speed_trap_event"); resume_game())
	_button("BACK", Callable(self, "_show_pause_or_main"))

func _show_career() -> void:
	_screen = "career"
	_root.visible = true
	_clear_body()
	_heading("CAREER", "Daily rewards and driving contracts")
	var daily := Label.new()
	daily.text = "Daily streak: %d | Next reward: %d CR" % [int(progression.get("daily_streak")), int(progression.call("get_daily_reward_preview"))]
	daily.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.add_child(daily)
	_button("CLAIM DAILY CHECK-IN", Callable(self, "_claim_daily"))
	var career_summary := Label.new()
	career_summary.text = "Achievements: %d | Contracts completed: %d | Lifetime drift: %d\nTitle: %s" % [(progression.get("claimed_achievements") as Array).size(), int(progression.get("total_contracts_completed")), int(progression.get("total_drift_points")), str(progression.get("earned_title")) if str(progression.get("earned_title")) != "" else "Not yet earned"]
	career_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.add_child(career_summary)
	for contract in progression.call("get_contracts"):
		var progress_text := "%s\n%s\nProgress %.0f / %.0f | Reward %d CR" % [str(contract.title), str(contract.description), float(contract.progress), float(contract.target), int(contract.reward)]
		var label := Label.new()
		label.text = progress_text
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_body.add_child(label)
		var contract_id := str(contract.id)
		var claim := Button.new()
		claim.text = "CLAIM" if float(contract.progress) >= float(contract.target) and not bool(contract.claimed) else ("COMPLETED" if bool(contract.claimed) else "IN PROGRESS")
		claim.disabled = bool(contract.claimed) or float(contract.progress) < float(contract.target)
		claim.pressed.connect(func(): progression.call("claim_contract", contract_id); _show_career())
		_body.add_child(claim)
	_button("BACK", Callable(self, "_show_pause_or_main"))

func _claim_daily() -> void:
	var reward := int(progression.call("claim_daily_checkin"))
	_show_notice("Daily check-in: +%d CR" % reward if reward > 0 else "Daily check-in already claimed.")
	if _screen == "career":
		_show_career()

func _show_pause_or_main() -> void:
	if get_tree().paused:
		_show_main_menu() if director.get("total_distance_km") == 0.0 else open_pause()
	else:
		resume_game()


func _on_event_completed(event_name: String, score: int, won: bool) -> void:
	_show_notice("%s %s | Score %d" % [event_name.to_upper(), "WON" if won else "FINISHED", score])

func _show_notice(message: String) -> void:
	_notice.text = message
	_notice.visible = true
	_notice.position = Vector2(0, 20)
	_notice.size = Vector2(800, 40)
	_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _quit_game() -> void:
	get_tree().quit()
