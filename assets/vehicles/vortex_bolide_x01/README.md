# Vortex Bolide X-01 — bespoke model pass 01

This is the first dedicated RoadLife vehicle model script. It deliberately does not call or inherit from the shared vehicle visual factory.

## Open in Godot
1. Open the RoadLife project in Godot 4.x.
2. Open `res://scenes/vehicles/vortex_bolide_x01.tscn`.
3. The attached `@tool` script builds the blockout mesh in the editor; the same build function runs when the scene is instantiated at runtime.
4. Use the scene as a visual prototype only until it has been checked in the Godot editor and on the target Android device.

## Current model contents
- Bespoke low, wide hypercar body shell and separate cockpit glazing.
- Two crossed emissive LED bars per headlight housing, forming the signature X.
- Front splitter, canards, side intakes, side skirts, rear diffuser and large rear wing.
- Four independent wheel pivot nodes with tyres, forged-rim ring, ten visual spokes and center lock.
- Basic two-seat cockpit, dashboard, console and instrument display.
- Separate named nodes for the main visual parts to support later materials, damage, animation and customisation.

## Important limitations of pass 01
- This is a procedural mesh blockout, not a finished hand-sculpted production asset.
- The wheel spoke layout, body normals, cockpit proportions and headlight placement still need visual inspection.
- No UV unwrap, texture maps, collision mesh, suspension, steering rig, door/bonnet animations or export-ready LODs are included yet.
- No Godot editor import, runtime, or Android performance test has been run in this environment.
- Do not connect this prototype to the live vehicle roster until it passes visual and technical review.

## Performance direction
Keep the model suitable for the Helio G99 target: reuse materials, keep small trim geometry restrained, create simplified LODs for distance, and avoid expensive transparent layers or real-time reflections as defaults.
