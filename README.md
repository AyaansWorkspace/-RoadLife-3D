# RoadLife 3D

Godot 4.8 Android-first driving-simulator prototype. This repository is an evolving foundation, not a completed open-world release.

## Current implemented foundation
- Runtime-built test environment, road, roadside trees and simple landmarks.
- One drivable prototype vehicle with acceleration, braking, reverse, speed-sensitive steering, lateral slip damping and a handbrake grip mode.
- Vehicle-specific tuning loaded from a reusable Resource in data/vehicles/kitsune_gt.tres.
- Basic wheel spin and front-wheel visual steering.
- Speed, gear, RPM and fuel HUD values.
- Three camera positions, headlights, touch driving controls and recovery.
- Clear/rain/fog state cycling, day/night clock, district discovery rewards and local profile saving.
- Exactly 25 major and 150 minor upgrade entries in data/upgrade_catalog.json.

## Known limitations
- The current vehicle is still a blockout mesh with a single box collision shape. This is not suspension or tyre-contact simulation.
- The cockpit camera position is only a camera viewpoint; a production cockpit, animated steering wheel, mirrors and driver animations are not yet implemented.
- The world is a small procedural test strip, not a streamed open world.
- Traffic, racing AI, missions, garage, customisation, dyno, full event progression and Android device performance validation remain unimplemented.
- Weather states are environment switches; there is no full wet-road tyre model or rain particle system yet.

## Run
1. Import project.godot with Godot 4.8.
2. Let the editor finish importing.
3. Run scenes/main.tscn.
4. Keyboard: W/Up accelerate, S/Down brake/reverse, A/D steer, Space handbrake, C camera, L lights, R recover.
5. Touch controls are built into the HUD.

## Tests
Run python -m pip install pytest then python -m pytest -q.
With Godot 4.8 installed, run godot --headless --path . --editor --quit and godot --headless --path . --script res://tests/smoke_test.gd.

The GitHub workflow runs Python structure checks and Godot headless import/scene smoke tests. Android export and real-device FPS/thermal tests must still be run with Godot 4.8 export templates and the target device.
