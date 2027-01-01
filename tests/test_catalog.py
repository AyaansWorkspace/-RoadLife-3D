import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def test_upgrade_catalog_counts_ids_and_parent_links():
    data = json.loads((ROOT / "data/upgrade_catalog.json").read_text())
    assert data["schema_version"] == 2
    assert data["major_upgrade_count"] == 50
    assert data["minor_upgrade_count"] == 200
    majors = data["major_upgrades"]
    minors = data["minor_upgrades"]
    assert len(majors) == 50
    assert len(minors) == 200
    major_ids = [item["id"] for item in majors]
    minor_ids = [item["id"] for item in minors]
    assert len(set(major_ids)) == 50
    assert len(set(minor_ids)) == 200
    assert all(item["major_id"] in major_ids for item in minors)
    assert all(sum(1 for item in minors if item["major_id"] == major_id) == 4 for major_id in major_ids)
    assert all(item["status"] in {"foundation_in_progress", "planned"} for item in majors)


def test_project_entry_points_and_vehicle_resources():
    project = (ROOT / "project.godot").read_text()
    assert 'run/main_scene="res://scenes/main.tscn"' in project
    assert 'res://scripts/world_bootstrap.gd' in (ROOT / "scenes/main.tscn").read_text()
    assert 'res://data/vehicles/kitsune_gt.tres' in (ROOT / "scripts/world_bootstrap.gd").read_text()
    assert (ROOT / "scripts/vehicle_spec.gd").is_file()
    assert (ROOT / "data/vehicles/kitsune_gt.tres").is_file()
    assert (ROOT / "scripts/vehicle_roster.gd").is_file()
    roster = (ROOT / "scripts/vehicle_roster.gd").read_text()
    assert roster.count('"name":') == 30
    assert "RoadLifeVehicleRoster.build()" in (ROOT / "scripts/vehicle_collection.gd").read_text()


def test_integrated_scripts_are_referenced_and_present():
    root_script = (ROOT / "scripts/world_bootstrap.gd").read_text()
    for script in ["world_systems.gd", "garage_manager.gd", "audio_manager.gd", "settings_manager.gd", "vehicle_visual_factory.gd"]:
        assert f"res://scripts/{script}" in root_script or script == "world_systems.gd"
        assert (ROOT / "scripts" / script).is_file()
    assert (ROOT / "shaders/asphalt.gdshader").is_file()
    assert (ROOT / "shaders/terrain.gdshader").is_file()


def test_all_static_res_paths_resolve():
    source_files = list(ROOT.rglob("*.gd")) + list(ROOT.rglob("*.tscn")) + list(ROOT.rglob("*.tres"))
    missing = []
    for source_path in source_files:
        content = source_path.read_text(errors="replace")
        for resource_path in re.findall(r'res://[A-Za-z0-9_./-]+', content):
            if not (ROOT / resource_path.removeprefix("res://")).exists():
                missing.append((str(source_path.relative_to(ROOT)), resource_path))
    assert not missing, f"Missing res:// resources: {missing}"


def test_vehicle_controller_and_model_quality_hooks():
    controller = (ROOT / "scripts/vehicle_controller.gd").read_text()
    factory = (ROOT / "scripts/vehicle_visual_factory.gd").read_text()
    assert "vehicle_spec: RoadLifeVehicleSpec" in controller
    assert "lateral_speed" in controller
    assert "impact_speed_before" in controller
    assert "_update_indicators" in controller
    assert "SurfaceTool.new()" in factory
    assert "_station_points" in factory
    assert "range(8)" in factory or "pa.size()" in factory
    assert "wheel := Node3D.new()" in factory
    assert "spec.wheelbase_m" in factory
    assert "spec.track_width_m" in factory
    assert "spec.design_id" in factory
    assert "rim.rotation_degrees.x = 90" in factory
    assert "_rebuild_vehicle_visuals()" in controller
    assert "BodyShell" in factory and "GlazedCabin" in factory
    assert "AlloyRim" in factory and "Headlamp" in factory and "TailLamp" in factory


def test_world_and_gameplay_features_are_connected():
    world = (ROOT / "scripts/world_systems.gd").read_text()
    for feature in ["_update_chunks", "_create_traffic", "_update_drift", "start_checkpoint_event", "toggle_photo_mode", "_record_replay", "asphalt.gdshader", "terrain.gdshader"]:
        assert feature in world
    garage = (ROOT / "scripts/garage_manager.gd").read_text()
    for feature in ["purchase_next_vehicle", "purchase_performance_upgrade", "service_repair", "service_refuel"]:
        assert feature in garage
    assert "owned[0] = true" in garage
    assert "for level in range(upgrade_level)" in garage
    bootstrap = (ROOT / "scripts/world_bootstrap.gd").read_text()
    assert "vehicle_visual_factory.gd" in bootstrap
    assert "glow_enabled" in bootstrap


def test_smoke_test_covers_integrated_scene_nodes():
    smoke = (ROOT / "tests/smoke_test.gd").read_text()
    for node in ["PlayerVehicle", "GameDirector", "MobileHUD", "WorldSystems", "GarageManager", "SettingsManager", "AudioManager"]:
        assert node in smoke


def test_validation_workflow_runs_python_and_godot():
    workflow = (ROOT / ".github/workflows/validation.yml").read_text()
    assert "python -m pytest -q" in workflow
    assert "godot --headless --path . --editor --quit" in workflow
    assert "godot --headless --path . --script res://tests/smoke_test.gd" in workflow
    assert "cancel-in-progress: true" in workflow
    assert "Download exact source snapshot" in workflow
    assert "tarball/${GITHUB_SHA}" in workflow
    assert "actions/checkout@v4" not in workflow


def test_gdscript_brackets_are_balanced():
    pairs = {")": "(", "]": "[", "}": "{"}
    for path in (ROOT / "scripts").glob("*.gd"):
        source = path.read_text()
        stack = []
        quote = None
        escaped = False
        in_comment = False
        for line_number, char in enumerate(source):
            if in_comment:
                if char == "\n":
                    in_comment = False
                continue
            if quote:
                if escaped:
                    escaped = False
                elif char == "\\":
                    escaped = True
                elif char == quote:
                    quote = None
                continue
            if char == "#":
                in_comment = True
            elif char in ('"', "'"):
                quote = char
            elif char in "([{":
                stack.append(char)
            elif char in ")]}":
                assert stack and stack[-1] == pairs[char], f"Unbalanced delimiter in {path}"
                stack.pop()
        assert not stack, f"Unclosed delimiter in {path}"


def test_cockpit_is_the_default_camera_and_models_have_variants():
    bootstrap = (ROOT / "scripts/world_bootstrap.gd").read_text()
    controller = (ROOT / "scripts/vehicle_controller.gd").read_text()
    factory = (ROOT / "scripts/vehicle_visual_factory.gd").read_text()
    assert "pivot.position = Vector3.ZERO" in bootstrap
    assert "camera.position = Vector3(0, 1.05, 0)" in bootstrap
    assert "var camera_mode := 0" in controller
    for feature in ["RallyRoofScoop", "RearWingBlade", "FrontCanard", "IndicatorFront", "BodyShell", "GlazedCabin"]:
        assert feature in factory


def test_world_streaming_uses_mobile_safe_radius():
    world = (ROOT / "scripts/world_systems.gd").read_text()
    assert "@export_range(1, 4) var load_radius := 1" in world
    assert "if center == _last_chunk_center:" in world
    assert "StreetLightPole" in world
    assert "BuildingWindow" in world
    assert "window_material" not in world


def test_vehicle_visual_factory_has_distinct_class_identity_families():
    factory = (ROOT / "scripts/vehicle_visual_factory.gd").read_text()
    for feature in [
        "WheelArchCladding", "WagonRearRoofExtension", "MuscleHoodScoop",
        "AerodynamicSideIntake", "RallyMudFlapFront", "ClassicHeadlampBezel",
        "EVFrontLightBar", "LuxuryBeltlineTrim", "RoadsterRollHoop",
    ]:
        assert feature in factory


def test_streamed_world_chunks_have_regional_landmark_sets():
    world = (ROOT / "scripts/world_systems.gd").read_text()
    for feature in [
        "_build_regional_landmark", "CoastalWater", "CoastalShore",
        "MountainRockFace", "MountainGuardWall", "IndustrialServiceYard",
        "WarehouseLoadingDock",
    ]:
        assert feature in world


def test_vehicle_identity_drift_and_bespoke_model_integration():
    spec = (ROOT / "scripts/vehicle_spec.gd").read_text()
    controller = (ROOT / "scripts/vehicle_controller.gd").read_text()
    collection = (ROOT / "scripts/vehicle_collection.gd").read_text()
    vortex = (ROOT / "scripts/vehicles/vortex_bolide_x01.gd").read_text()
    assert "engine_redline_rpm" in spec
    assert "gear_ratios" in spec
    assert "drift_grip_multiplier" in spec
    assert "drift_score" in controller
    assert "drift_angle_degrees" in controller
    assert 'vehicle_spec.registry_id == "OOO-01"' in controller
    assert "vortex_bolide_x01.tscn" in controller
    assert '"OOO-01"' in collection and '"LEG-06"' in collection
    for part in ["XHeadlightBarA", "VentilatedBrakeDisc", "SteeringWheel", "DoorLeftPivot", "HoodPivot", "TrunkPivot"]:
        assert part in vortex


def test_mobile_quality_presets_and_visual_smoke_are_wired():
    settings = (ROOT / "scripts/settings_manager.gd").read_text()
    workflow = (ROOT / ".github/workflows/validation.yml").read_text()
    assert '["Performance", "Balanced", "High", "Ultra"]' in settings
    assert "Viewport.MSAA_4X" in settings
    assert "vehicle_visual_smoke_test.gd" in workflow
    assert (ROOT / "tests/vehicle_visual_smoke_test.gd").is_file()


def test_vehicle_audio_profiles_are_used_by_runtime_audio():
    audio = (ROOT / "scripts/audio_manager.gd").read_text()
    assert "vehicle_spec" in audio
    assert "_audio_profile" in audio
    assert '"w16_quad_turbo"' in (ROOT / "scripts/vehicle_collection.gd").read_text()
    assert '"electric_motor"' in audio
    assert 'AudioServer.get_bus_index("SFX")' in (ROOT / "scripts/settings_manager.gd").read_text()



def test_runtime_services_are_integrated_and_smoke_covered():
    runtime = (ROOT / "scripts/roadlife_runtime_services.gd").read_text()
    bootstrap = (ROOT / "scripts/world_bootstrap.gd").read_text()
    smoke = (ROOT / "tests/smoke_test.gd").read_text()
    for feature in ["_evaluate", "get_telemetry", "get_contracts", "SAVE_PATH"]:
        assert feature in runtime
    assert "_consume_fuel" not in runtime
    assert "Fuel is owned by vehicle_controller" in runtime
    assert 'res://scripts/roadlife_runtime_services.gd' in bootstrap
    assert 'runtime_services.name = "RuntimeServices"' in bootstrap
    assert 'get_node_or_null("RuntimeServices")' in smoke



def test_shared_save_store_protects_all_major_profiles():
    store = (ROOT / "scripts/save_store.gd").read_text()
    assert "static func save_config" in store
    assert "static func load_config" in store
    assert 'path + ".tmp"' in store
    assert 'path + ".bak"' in store
    assert "DirAccess.rename_absolute" in store
    for path in [
        "scripts/game_director.gd",
        "scripts/settings_manager.gd",
        "scripts/garage_manager.gd",
        "scripts/progression_manager.gd",
        "scripts/world_systems.gd",
    ]:
        source = (ROOT / path).read_text()
        assert 'preload("res://scripts/save_store.gd")' in source
        assert "SAVE_STORE.save_config" in source
        assert "SAVE_STORE.load_config" in source


def test_runtime_service_does_not_double_consume_vehicle_fuel():
    runtime = (ROOT / "scripts/roadlife_runtime_services.gd").read_text()
    vehicle = (ROOT / "scripts/vehicle_controller.gd").read_text()
    assert "_consume_fuel" not in runtime
    assert "fuel = maxf(0.0, fuel -" in vehicle



def test_timed_events_cannot_be_won_without_meeting_objectives():
    world = (ROOT / "scripts/world_systems.gd").read_text()
    assert "_complete_event(_event_score >= 1200)" in world
    assert "_complete_event(_event_best_speed >= 140.0)" in world
    assert "elif _event_elapsed >= 90.0:" in world



def test_distance_rewards_have_one_runtime_owner_and_hud_uses_telemetry():
    runtime = (ROOT / "scripts/roadlife_runtime_services.gd").read_text()
    hud = (ROOT / "scripts/mobile_hud.gd").read_text()
    bootstrap = (ROOT / "scripts/world_bootstrap.gd").read_text()
    assert 'director.call("add_distance", travelled)' in runtime
    assert 'director.call("add_distance", distance)' not in hud
    assert 'hud.call("bind_runtime_services", runtime_services)' in bootstrap
    assert 'runtime_services.call("get_telemetry")' in hud



def test_vehicle_acceleration_uses_rpm_torque_curve_and_power_limit():
    vehicle = (ROOT / "scripts/vehicle_controller.gd").read_text()
    assert "func _torque_curve_multiplier()" in vehicle
    assert "vehicle_spec.horsepower * 745.7" in vehicle
    assert "power_limited_acceleration" in vehicle
    assert "vehicle_spec.mass_kg" in vehicle



def test_drift_effects_are_mobile_budgeted_and_quality_scaled():
    world = (ROOT / "scripts/world_systems.gd").read_text()
    settings = (ROOT / "scripts/settings_manager.gd").read_text()
    assert "_create_drift_effects()" in world
    assert 'name = "RearTyreSmoke"' in world
    assert 'name = "DriftSkidMark"' in world
    assert "_max_skidmarks" in world
    assert 'world.call("set_quality", quality_preset)' in settings



def test_skidmarks_follow_actual_road_or_terrain_surface():
    world = (ROOT / "scripts/world_systems.gd").read_text()
    assert "PhysicsRayQueryParameters3D.create" in world
    assert "direct_space_state.intersect_ray" in world
    assert "mark.position.y = _surface_height_at(mark.position)" in world



def test_high_impact_collision_spawns_directional_sparks():
    vehicle = (ROOT / "scripts/vehicle_controller.gd").read_text()
    assert "_spawn_impact_sparks(get_slide_collision(0))" in vehicle
    assert "func _spawn_impact_sparks(collision: KinematicCollision3D)" in vehicle
    assert "collision.get_normal()" in vehicle
    assert "sparks.one_shot = true" in vehicle



def test_auction_exclusives_have_distinct_progression_gates():
    acquisition = (ROOT / "scripts/acquisition_manager.gd").read_text()
    for requirement in [
        '"LEG-03": return distance >= 15.0 and districts >= 2 and showroom_owned >= 8',
        '"MYT-02": return distance >= 35.0 and drift >= 2500 and showroom_owned >= 15',
        '"MYT-03": return speed >= 250.0 and collectibles >= 4 and showroom_owned >= 25',
        '"MYT-06": return distance >= 50.0 and drift >= 5000 and districts >= 4 and showroom_owned >= 35',
    ]:
        assert requirement in acquisition


def test_all_catalogue_vehicles_receive_curved_fender_and_aero_detail_pass():
    factory = (ROOT / "scripts/vehicle_visual_factory.gd").read_text()
    enhancement = (ROOT / "scripts/vehicle_visual_enhancement.gd").read_text()
    assert "RoadLifeVehicleEnhancement.apply(car, spec" in factory
    assert "func _make_arch(" in enhancement
    assert "FenderArchShell" in enhancement
    assert "FenderArchHighlight" in enhancement
    assert "FrontSplitterLower" in enhancement
    assert "RearDiffuserLower" in enhancement


def test_streamed_world_chunks_receive_regional_detail_dressing():
    world = (ROOT / "scripts/world_systems.gd").read_text()
    detail = (ROOT / "scripts/world_detail_pass.gd").read_text()
    assert "RoadLifeWorldDetailPass.apply(chunk, key)" in world
    assert "_add_vegetation_clusters(chunk, key, rng)" in detail
    assert "_add_industrial_facade_pass(chunk, rng)" in detail
    assert "_add_coastal_detail(chunk, rng)" in detail
    assert "_add_mountain_detail(chunk, rng)" in detail


def test_turn_signal_audio_and_hud_feedback_are_connected():
    vehicle = (ROOT / "scripts/vehicle_controller.gd").read_text()
    audio = (ROOT / "scripts/audio_manager.gd").read_text()
    hud = (ROOT / "scripts/mobile_hud.gd").read_text()
    assert "signal indicator_state_changed(direction: int, illuminated: bool)" in vehicle
    assert "indicator_state_changed.emit(indicator_mode, lit)" in vehicle
    assert "_on_indicator_state_changed" in audio
    assert "_indicator_click_envelope" in audio
    assert "IndicatorStatus" in hud
    assert 'player.call("set_indicator", -1)' in hud and 'player.call("set_indicator", 1)' in hud

 
def test_hud_buttons_call_existing_runtime_methods():
    hud = (ROOT / "scripts/mobile_hud.gd").read_text()
    targets = {
        "player": (ROOT / "scripts/vehicle_controller.gd").read_text(),
        "world_systems": (ROOT / "scripts/world_systems.gd").read_text(),
        "garage": (ROOT / "scripts/garage_manager.gd").read_text(),
        "settings": (ROOT / "scripts/settings_manager.gd").read_text(),
        "audio_manager": (ROOT / "scripts/audio_manager.gd").read_text(),
    }
    for target, method in re.findall(r'(player|world_systems|garage|settings|audio_manager)\.call\("([A-Za-z0-9_]+)"', hud):
        assert re.search(rf"func\s+{re.escape(method)}\s*\(", targets[target]), f"HUD calls missing {target}.{method}"


def test_indicator_lights_have_a_real_alternating_blink_phase():
    vehicle = (ROOT / "scripts/vehicle_controller.gd").read_text()
    assert "var _indicator_lit := false" in vehicle
    assert "_indicator_lit = not _indicator_lit" in vehicle
    assert "var lit := indicator_mode != 0 and _indicator_lit" in vehicle



def test_vehicle_panel_controls_and_status_are_wired():
    hud = (ROOT / "scripts/mobile_hud.gd").read_text()
    vehicle = (ROOT / "scripts/vehicle_controller.gd").read_text()
    for feature in ["IGNITION", "LIGHTS", "HIGH BEAMS", "ABS", "TRACTION", "GEAR MODE", "LAUNCH CTRL", "PARKING BRAKE", "HAZARD LIGHTS"]:
        assert feature in hud
    for method in ["toggle_high_beams", "toggle_gear_mode", "toggle_parking_brake", "toggle_hazard_lights", "get_vehicle_system_status"]:
        assert f"func {method}" in vehicle
    assert 'Vector2(174, 126)' in hud
    assert 'Vector2(132, 116)' in hud



def test_exterior_instrument_cluster_is_compact_and_camera_aware():
    hud = (ROOT / "scripts/mobile_hud.gd").read_text()
    cluster = (ROOT / "scripts/instrument_cluster.gd").read_text()
    assert 'name = "ExteriorInstrumentCluster"' in hud
    assert 'Vector2(430, 570)' in hud
    assert 'int(player.get("camera_mode")) != 0' in hud
    assert 'speed_label.visible = false' in hud
    assert 'rpm_label.visible = false' in hud
    assert "draw_arc(" in cluster
    assert "draw_line(center, needle_end" in cluster
    assert '"RPM" if is_rpm else speed_unit' in cluster
    assert "redline_value" in cluster


def test_handbrake_button_directly_controls_vehicle_and_applies_braking():
    hud = (ROOT / "scripts/mobile_hud.gd").read_text()
    vehicle = (ROOT / "scripts/vehicle_controller.gd").read_text()
    project = (ROOT / "project.godot").read_text()
    assert 'button_down.connect(func(): player.call("set_handbrake_input", true))' in hud
    assert 'button_up.connect(func(): player.call("set_handbrake_input", false))' in hud
    assert 'handbrake={"deadzone":0.2' in project
    assert "func set_handbrake_input(pressed: bool)" in vehicle
    assert "handbrake_pressed and not parking_brake_engaged" in vehicle
    assert "braking * 0.85 * delta" in vehicle
    assert "handbrake_grip_factor" in vehicle
    assert "elif not parking_brake_engaged:" in vehicle
