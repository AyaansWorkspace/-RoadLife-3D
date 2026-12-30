# Vehicle and Environment Art Foundation

## Current implementation status

This branch contains a procedural vehicle foundation and streamed procedural world blockout. The new class-specific vehicle details are reusable visual families; they are not 70 individually modelled production assets. The current roster contains 30 prototype definitions. Do not describe the final 70-vehicle fleet as complete until all 70 have approved registry entries, individual visual reviews and importable assets.

## Vehicle asset production standard

Each final vehicle should have a dedicated silhouette and front/rear identity, correct class proportions, wheelbase and track dimensions, wheel-arch clearance, glazing, lamp signatures, mirrors, door seams, interior layout and vehicle-appropriate aero. Shared materials and reusable components are encouraged, but body shape, fascia, lighting and cabin should not be a recoloured copy of another car.

Recommended asset handoff is glTF 2.0 binary (.glb) with embedded textures. Keep a source model and texture files in the art source archive; commit optimized .glb deliverables and required textures into the Godot project. Use LODs, sensible material counts, texture atlases where appropriate, collision proxies and named animation pivots. Use fictional RoadLife identities and original designs inspired by real vehicles rather than official badges or exact trademarked replicas.

## Blender / Godot workflow

Blender is the recommended external modelling tool. Export completed scenes as glTF 2.0 .glb and import those assets into Godot. Godot 4.8 can import .blend through Blender's glTF exporter when Blender is installed, but the project should prefer committed .glb deliverables for portable Android/mobile workflows. The Android editor cannot invoke Blender as an external process, so direct .blend import is not a dependable phone-only pipeline.

## Environment production standard

Build the world as streamed, reusable district chunks. Each district needs a distinct road profile, terrain silhouette, vegetation set, architecture language, landmark set, lighting mood and ambient dressing. Coastal, urban/industrial, countryside and mountain districts should be recognizable from a distance, not only by ground colour. Road geometry must be continuous across chunk boundaries, with collision simplified independently from render meshes.

## Mobile performance budgets

- Keep chunk loading radius configurable and profile it on the target device.
- Use instancing or MultiMesh for repeated foliage, lights and small props.
- Use simplified collision meshes and avoid per-prop physics bodies where unnecessary.
- Use LODs and distance-based visibility for buildings, trees and rocks.
- Pool traffic and event props; avoid rebuilding assets every frame.
- Use baked or inexpensive lighting where possible; limit real-time shadow casters.
- Validate stable frame pacing, memory and thermal behaviour on the target Android phone.

## Acceptance gates

1. Vehicle silhouette is recognizable from front, side, rear and three-quarter views.
2. No body/interior/wheel intersections in normal animation ranges.
3. All doors, roof, wing and other moving parts have correct pivots before animation is accepted.
4. Materials remain readable in daylight, night and wet conditions.
5. Each district has at least one memorable landmark and coherent road/terrain transitions.
6. No missing resources; Godot import and smoke tests pass.
7. Visual and performance tests are run on target Android hardware before release claims.