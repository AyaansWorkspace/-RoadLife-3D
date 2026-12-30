# RoadLife 3D — 250-upgrade development audit

Branch: `roadlife-175-upgrade-foundation`

## Scope

The upgrade catalogue contains exactly 50 major systems and 200 minor upgrades. The catalogue deliberately separates planned work from systems with a first implementation. It does not claim all 250 features are complete.

## Changes in this integration update

- Replaced the player's box-only car appearance with a procedural multi-section body shell, glazed cabin, painted roof and pillars, bumpers, grille, lights, mirrors, handles, side skirts, cockpit trim, dashboard, seats, steering wheel and alloy wheel assemblies.
- Reused the vehicle visual factory for ambient traffic vehicles.
- Added vehicle-class styling differences for rally, touring and hyper configurations, and moved the default camera into the cockpit.
- Added body roll/steering-wheel visual response, indicator blinking and mobile left/right indicator controls.
- Reduced chunk load radius to a nine-chunk working set and skip chunk rebuild checks until the player crosses a chunk boundary.
- Added flashing indicator lamp meshes and improved throttle response using a speed-dependent torque approximation and vehicle-mass scaling.
- Reduced forward speed after significant collision velocity loss.
- Added procedural asphalt and terrain shaders for fine surface variation.
- Improved regional environment geometry with road markings, lane dividers, barriers, street-light geometry, clustered tree crowns, facade windows and rounded rock silhouettes.
- Expanded the master catalogue from 25/150 to 50/200 and added tests for counts, parent references, unique IDs and resource paths.
- Extended automated static checks to validate the scene's resource references and the newly added model/shader systems.

## Feature status

| System | Status | Notes |
|---|---|---|
| 50 major / 200 minor catalogue | CATALOGUED | Four uniquely linked minor upgrades per major system. |
| Procedural vehicle mesh | FOUNDATION IN PROGRESS | Much more detailed than boxes; still not production artist-authored geometry. |
| Vehicle physics | FOUNDATION IN PROGRESS | Kinematic handling approximation; no physical tyre/suspension solver yet. |
| Cockpit | FOUNDATION IN PROGRESS | Dashboard, steering wheel, seats and tinted cabin are procedural. |
| Traffic | FOUNDATION IN PROGRESS | Ambient path motion with improved visual models; no rule-aware traffic AI. |
| World streaming | FOUNDATION IN PROGRESS | Chunk creation/unloading and procedural regional props. |
| Environment materials | FOUNDATION IN PROGRESS | Asphalt/terrain noise shaders; no complete authored texture set. |
| Weather and time | FOUNDATION IN PROGRESS | Basic environment/fog/time transitions; no complete rain/wet-road system. |
| Garage and progression | FOUNDATION IN PROGRESS | Five resources, purchase and basic upgrades. |
| Events and drift | FOUNDATION IN PROGRESS | Checkpoint and handbrake drift scoring foundations. |
| Audio | FOUNDATION IN PROGRESS | Procedural engine tone only; no recorded engine/ambience/music library. |
| Android build | NOT VERIFIED | No APK export verified in this update. |
| Target-device performance | NOT VERIFIED | No FPS, thermal or memory measurements on the physical device. |

## Test evidence

- Source-level checks are defined in `tests/test_catalog.py`, including catalogue integrity, resource-path existence, balanced GDScript delimiters, cockpit default and streaming budget checks.
- Godot 4.8 import/parser and scene smoke tests are defined in `tests/smoke_test.gd` and `.github/workflows/validation.yml`.
- Tests must run against the exact latest commit before they can be reported as passing.
- No screenshot-based visual review or target-device benchmark has been performed by this source-only update. The latest GitHub Actions run is queued; it has not reported a pass or failure yet.

## Known limitations and next validation priorities

1. Run the Godot 4.8 headless import/parser to catch GDScript, shader and resource errors.
2. Run the scene smoke test and resolve every runtime error/warning.
3. Inspect actual rendered vehicle views from cockpit, front, side and rear; refine body topology and cabin visibility.
4. Replace kinematic movement with a validated wheel-contact/suspension and tyre-force model.
5. Build authored road/terrain/foliage/architecture assets and improve world continuity.
6. Validate touch controls, UI safe areas, frame pacing, memory and thermal limits on Android.
