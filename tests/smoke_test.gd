extends SceneTree
func _initialize() -> void:
	call_deferred("_run_smoke")
func _run_smoke() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("Main scene failed to load")
		quit(1)
		return
	var instance := packed.instantiate()
	root.add_child(instance)
	await process_frame
	var failures := 0
	if instance.get_node_or_null("PlayerVehicle") == null: failures += 1
	if instance.get_node_or_null("GameDirector") == null: failures += 1
	if instance.get_node_or_null("MobileHUD") == null: failures += 1
	if instance.get_node_or_null("WorldSystems") == null: failures += 1
	if instance.get_node_or_null("GarageManager") == null: failures += 1
	if instance.get_node_or_null("SettingsManager") == null: failures += 1
	if instance.get_node_or_null("AudioManager") == null: failures += 1
	if failures > 0:
		push_error("RoadLife smoke test failed: %d missing nodes" % failures)
		quit(1)
	else:
		print("RoadLife smoke test passed")
		quit(0)
