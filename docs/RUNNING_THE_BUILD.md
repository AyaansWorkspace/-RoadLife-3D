# Running RoadLife 3D

## Requirements
- Godot **4.8 stable**.
- Android export templates matching Godot 4.8 and the Android SDK/JDK are required only when exporting an APK.
- The project is configured for landscape mobile play and the Compatibility renderer.

## Run the game in Godot
1. Download or clone this repository and select the `roadlife-vortex-bespoke-model` branch.
2. Open the folder containing `project.godot` in Godot 4.8.
3. Wait for the first import to finish. Resolve any import errors before running.
4. Press **F6** to run the main scene, or **F5** to run the configured project.
5. The title screen opens paused. Select **PLAY** to begin driving.

## Controls
- Keyboard: W / Up accelerate; S / Down brake or reverse; A / D steer; Space handbrake.
- C camera; L lights; I engine; Q / E indicators; R recover.
- On touch devices, use the on-screen steering, accelerator, brake and handbrake controls. The additional HUD buttons expose camera, weather, recovery, events, garage and vehicle functions.

## Validation
Run these commands from the project root:
```sh
python -m pytest -q
godot --headless --path . --editor --quit
godot --headless --path . --script res://tests/smoke_test.gd
godot --headless --path . --script res://tests/vehicle_collection_smoke_test.gd
godot --headless --path . --script res://tests/vehicle_visual_smoke_test.gd
```

## Android APK status
This repository is a Godot project, not an already exported APK. To make an installable Android build, configure Android export templates, SDK/JDK paths and a signing key in Godot's Editor Settings, then add an Android export preset and export a debug APK. A successful headless scene test does not verify Android installation, touch behaviour, graphics quality, thermal performance or FPS on a physical phone.
