# RoadLife 3D — 30-vehicle design foundation audit

Branch: `roadlife-175-upgrade-foundation`

## Vehicle roster

The garage now builds 30 vehicle definitions across micro/city, compact/hatchback, sedan/luxury, muscle, coupe, grand tourer, roadster, classic, sport, rally/rallycross, touring, track/prototype, supercar/hypercar, electric, SUV/off-road, wagon and drift classes.

Each model has its own design ID and dimensional profile: body length, width and height, wheelbase, track width, wheel radius, cabin length and cabin height. The visual factory consumes these values to vary the body shell/cabin mesh proportions and wheel placement. Existing powertrain/handling specification fields are retained and the garage now owns, selects, purchases and persists across all 30 definitions.

## Important accuracy note

These are original stylised procedural models, not exact replicas or artist-authored production assets. Their class and proportion cues are inspired by real-world vehicle segments. They still share a procedural construction language and do not yet have individually sculpted body panels, manufacturer-specific details, or fully bespoke interiors.

**Recommended professional asset pipeline:** Blender for authored low/high-poly vehicle modelling, UVs, baking and LODs; export glTF 2.0 to Godot. CAD tools such as Plasticity/Fusion are useful for hard-surface concept geometry, but Blender is the practical game-asset finishing and export tool. This source update does not include Blender project files or licensed reference assets.

## Integration and validation

- The initial owned vehicle remains the Kitsune GT; other vehicles unlock through the existing in-game credit system.
- Existing vehicle controller, camera, HUD, indicators and traffic factory integration remain in place.
- Added source checks for 30 roster entries and unique dimensional profile support.
- No Godot runtime, APK export, screenshot review, or target Android performance benchmark has been completed in this update. CI must run on this exact commit before tests can be called passing.
- Existing controller is still a kinematic approximation, not a validated tyre/suspension simulation.
