extends SceneTree
func _initialize() -> void:
	call_deferred("_run_smoke")
func _run_smoke() -> void:
	print("RoadLife smoke: loading main scene")
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("Main scene failed to load")
		quit(1)
		return
	print("RoadLife smoke: instantiating main scene")
	var instance := packed.instantiate()
	print("RoadLife smoke: adding scene to tree")
	root.add_child(instance)
	print("RoadLife smoke: scene ready; checking services")
	var main_menu_paused := paused
	paused = false # Let the smoke test advance even though the front end opens its menu paused.
	var failures := 0
	if instance.get_node_or_null("PlayerVehicle") == null: failures += 1
	var camera := instance.get_node_or_null("PlayerVehicle/CameraPivot/ChaseCamera") as Camera3D
	if camera == null or not camera.current or camera.position.z < 3.0: failures += 1
	if instance.get_node_or_null("GameDirector") == null: failures += 1
	if instance.get_node_or_null("MobileHUD") == null: failures += 1
	var world := instance.get_node_or_null("WorldSystems")
	if world == null: failures += 1
	elif world.get_child_count() < 10: failures += 1
	if world != null and world.find_child("Highway", true, false) == null: failures += 1
	if world != null:
		var canopy_batches := world.find_children("BatchedTreeCanopies", "MultiMeshInstance3D", true, false)
		var ground_batches := world.find_children("BatchedGroundCover", "MultiMeshInstance3D", true, false)
		if canopy_batches.is_empty(): failures += 1
		if ground_batches.is_empty(): failures += 1
		if not world.has_method("set_quality"): failures += 1
		var terrain_visual := world.find_child("Terrain", true, false) as MeshInstance3D
		if terrain_visual == null or not (terrain_visual.mesh is PlaneMesh): failures += 1
	if instance.get_node_or_null("GarageManager") == null: failures += 1
	if instance.get_node_or_null("SettingsManager") == null: failures += 1
	if instance.get_node_or_null("AudioManager") == null: failures += 1
	if instance.get_node_or_null("WeatherEffects") == null: failures += 1
	if instance.get_node_or_null("ProgressionManager") == null: failures += 1
	if instance.get_node_or_null("AcquisitionManager") == null: failures += 1
	if instance.get_node_or_null("GameFrontend") == null: failures += 1
	var runtime := instance.get_node_or_null("RuntimeServices")
	if runtime == null: failures += 1
	elif (runtime.call("get_contracts") as Array).size() != 5: failures += 1
	elif (runtime.call("get_telemetry") as Dictionary).is_empty(): failures += 1
	if instance.get_node_or_null("GameFrontend") != null and not main_menu_paused: failures += 1
	if instance.get_node_or_null("GameFrontend") != null and (instance.get_node("GameFrontend").find_children("*", "Button", true, false).size() < 6): failures += 1
	var frontend := instance.get_node_or_null("GameFrontend")
	if frontend != null:
		frontend.call("resume_game")
		if paused: failures += 1
		frontend.call("open_pause")
		if not paused: failures += 1
	var hud := instance.get_node_or_null("MobileHUD")
	if hud != null:
		var touch_buttons := hud.find_children("*", "Button", true, false)
		if touch_buttons.size() < 20: failures += 1
	var player_vehicle := instance.get_node_or_null("PlayerVehicle")
	if player_vehicle != null:
		if not player_vehicle.has_signal("indicator_state_changed"): failures += 1
		if not player_vehicle.has_method("set_indicator"): failures += 1
		player_vehicle.call("set_indicator", -1)
		if int(player_vehicle.get("indicator_mode")) != -1: failures += 1
		player_vehicle.call("set_indicator", 1)
		if int(player_vehicle.get("indicator_mode")) != 1: failures += 1
		player_vehicle.call("set_indicator", 1)
		if int(player_vehicle.get("indicator_mode")) != 0: failures += 1
	var audio_service := instance.get_node_or_null("AudioManager")
	if audio_service == null or not audio_service.has_method("_on_indicator_state_changed"): failures += 1
	var indicator_status := hud.find_child("IndicatorStatus", true, false) if hud != null else null
	if indicator_status == null: failures += 1
	for action in ["accelerate", "brake", "steer_left", "steer_right", "handbrake", "toggle_camera", "toggle_lights", "recover_vehicle", "toggle_engine", "indicator_left", "indicator_right"]:
		if not InputMap.has_action(action): failures += 1
	var garage := instance.get_node_or_null("GarageManager")
	if garage != null and int(garage.call("get_vehicle_count")) != 70: failures += 1
	if world != null and int(world.call("get_traffic_count")) < 5: failures += 1
	if world != null and int(world.call("get_collectible_total")) != 8: failures += 1
	var acquisition := instance.get_node_or_null("AcquisitionManager")
	if acquisition != null and (acquisition.call("get_board") as Array).size() != 20: failures += 1
	print("RoadLife smoke: assertions complete; failures=%d" % failures)
	if failures > 0:
		push_error("RoadLife smoke test failed: %d missing nodes" % failures)
		quit(1)
	else:
		print("RoadLife smoke test passed")
		quit(0)
