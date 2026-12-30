import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def test_upgrade_catalog_counts_and_ids():
	data = json.loads((ROOT / "data/upgrade_catalog.json").read_text())
	assert data["major_upgrade_count"] == 25
	assert data["minor_upgrade_count"] == 150
	assert len(data["major_upgrades"]) == 25
	assert len(data["minor_upgrades"]) == 150
	major_ids = [item["id"] for item in data["major_upgrades"]]
	minor_ids = [item["id"] for item in data["minor_upgrades"]]
	assert len(set(major_ids)) == 25
	assert len(set(minor_ids)) == 150
	assert all(item["major_id"] in major_ids for item in data["minor_upgrades"])

def test_project_entry_points_and_vehicle_resource():
	project = (ROOT / "project.godot").read_text()
	assert 'run/main_scene="res://scenes/main.tscn"' in project
	assert 'res://scripts/world_bootstrap.gd' in (ROOT / "scenes/main.tscn").read_text()
	assert 'res://data/vehicles/kitsune_gt.tres' in (ROOT / "scripts/world_bootstrap.gd").read_text()
	assert (ROOT / "scripts/vehicle_spec.gd").is_file()
	assert (ROOT / "data/vehicles/kitsune_gt.tres").is_file()

def test_vehicle_controller_has_integrated_features():
	source = (ROOT / "scripts/vehicle_controller.gd").read_text()
	assert "vehicle_spec: RoadLifeVehicleSpec" in source
	assert "lateral_speed" in source
	assert "_update_wheel_visuals" in source
	assert "get_vehicle_stats" in source
	assert "impact_speed_before" in source


def test_integrated_gameplay_systems_are_connected():
	root_script = (ROOT / "scripts/world_bootstrap.gd").read_text()
	for script in ["world_systems.gd", "garage_manager.gd", "audio_manager.gd", "settings_manager.gd"]:
		assert f"res://scripts/{script}" in root_script
	systems = (ROOT / "scripts/world_systems.gd").read_text()
	for feature in ["_update_chunks", "_create_traffic", "_update_drift", "start_checkpoint_event", "toggle_photo_mode", "_record_replay"]:
		assert feature in systems
	garage = (ROOT / "scripts/garage_manager.gd").read_text()
	for feature in ["purchase_next_vehicle", "purchase_performance_upgrade", "service_repair", "service_refuel"]:
		assert feature in garage
	controller = (ROOT / "scripts/vehicle_controller.gd").read_text()
	assert "apply_vehicle_spec" in controller
	assert "% 6" in controller
	assert "set_photo_mode" in controller

def test_vehicle_roster_resources_exist():
	for vehicle in ["kitsune_gt.tres", "komori_sport.tres", "akari_rally.tres", "harbor_touring.tres", "tsukiyo_hyper.tres"]:
		assert (ROOT / "data/vehicles" / vehicle).is_file()
