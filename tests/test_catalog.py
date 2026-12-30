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
