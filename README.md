# RoadLife 3D

Android-first Godot 4.8 driving-simulator foundation, targeting stable performance on mid-range mobile hardware.

## Initialized foundation
- Procedural test road, ground, roadside trees, landmark and mountain blockout.
- Drivable vehicle with acceleration, braking, reverse, speed-sensitive steering, handbrake grip, gear/RPM estimate, fuel use and a basic non-fatal damage scalar.
- Three camera positions, headlights, touch HUD and utility buttons.
- Clear/rain/fog state cycling, day/night clock, district discovery rewards and local profile persistence.
- Mobile GL Compatibility renderer.
- Exactly 25 major and 150 minor upgrade entries in data/upgrade_catalog.json.

## Upgrade status
The catalog distinguishes foundation-active systems, settings/hooks, and queued system contracts. Queued entries are initialized and linked to a major system; they are not claimed as completed gameplay.

## Open in Godot 4.8
1. Import project.godot.
2. Let the editor finish importing.
3. Run scenes/main.tscn.
4. Keyboard: W/Up accelerate, S/Down brake/reverse, A/D steer, Space handbrake, C camera, L lights, R recover.
5. Touch controls are built into the HUD.

## Tests
Run python -m pip install pytest, then python -m pytest -q.
With Godot 4.8 installed, run godot --headless --path . --editor --quit and godot --headless --path . --script res://tests/smoke_test.gd.

The GitHub workflow runs Python catalog/project checks. Engine import, scene runtime, Android export and real-device performance tests must still be run with Godot 4.8 and Android export templates.

## Scope
This is an expanded playable foundation, not a finished open-world release. Detailed vehicle art, fully simulated traffic, streamed regions, production cockpit instrumentation, garage progression, missions, replay capture and Android device optimization remain future implementation work.
