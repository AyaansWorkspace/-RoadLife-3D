import json
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]

def test_upgrade_catalog_counts_and_ids():
    data = json.loads((ROOT / "data/upgrade_catalog.json").read_text())
    assert data["major_upgrade_count"] == 25
    assert data["minor_upgrade_count"] == 150
    assert len(data["major_upgrades"]) == 25
    assert len(data["minor_upgrades"]) == 150
    majors = [x["id"] for x in data["major_upgrades"]]
    minors = [x["id"] for x in data["minor_upgrades"]]
    assert len(set(majors)) == 25
    assert len(set(minors)) == 150
    assert all(x["major_id"] in majors for x in data["minor_upgrades"])

def test_project_references_existing_entry_points():
    project = (ROOT / "project.godot").read_text()
    assert 'run/main_scene="res://scenes/main.tscn"' in project
    for path in ["scripts/world_bootstrap.gd", "scripts/vehicle_controller.gd", "scripts/game_director.gd", "scripts/mobile_hud.gd"]:
        assert (ROOT / path).is_file()
    assert "res://scripts/world_bootstrap.gd" in (ROOT / "scenes/main.tscn").read_text()
