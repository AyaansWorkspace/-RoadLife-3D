# RoadLife 3D — Full-game development pass

Branch: `roadlife-vortex-bespoke-model`

This document distinguishes implemented code from features that still require production assets or runtime verification.

## Integrated systems added or expanded in this pass

### Game flow and interface
- Added a title menu with Play, Garage, Fast Travel/GPS, Special Collection/Auctions, Daily Check-in, Events, Career/Contracts, Settings and Quit.
- Added pause/resume flow. The front-end remains responsive while the game tree is paused.
- Added scrollable special collection and contract screens.
- Added mobile pause, replay, transmission, driver-assist, body-panel and telemetry controls.

### Vehicle and garage
- Added 20 showroom specification entries and merged them with the original 30 and 20 special/completion entries.
- Added per-vehicle persistent upgrade levels instead of a single shared upgrade level.
- Prevented One-of-One vehicles from using the generic performance-upgrade path.
- Added six-speed ratio-based RPM approximation, automatic shifting, manual/sequential shift buttons, traction control, ABS modulation and launch-control toggle.
- Added openable door, hood, trunk and sunroof geometry with pivot animation.
- Added cockpit gear lever and driver-arm geometry with a basic shift animation.
- Added saved per-vehicle paint and three procedural livery styles, with credit-priced garage controls.
- Added a scrollable 70-vehicle registry screen and individual vehicle acquisition status.
- Added live G-force, damage and drift telemetry.
- Improved procedural engine, road, tyre and shift audio response.

### World and activities
- Removed the overlapping legacy blockout ground/road from startup so streamed world chunks own the terrain and highway surface.
- Added local rain particle effects and Sakura petal particles.
- Added persistent hidden collectibles.
- Added fast travel destinations for Sakura Coast, Harbor City, Mountain Pass, Industrial District and Coastal Highway.
- Added a GPS waypoint setter.
- Added four visible service-station locations; repairs and refuelling require proximity to a station.
- Added a Harbor City car-meet venue and a stay-at-location car-meet activity.
- Added sprint and speed-trap event modes alongside checkpoint and drift events.
- Added a simple AI rival to sprint events, win/loss resolution and event-result notifications.
- Added cautious, steady and assertive traffic speed profiles with simple same-lane spacing behaviour.
- Added a lightweight traffic vehicle LOD and quality-preset-driven traffic/particle budgets for mobile devices.
- Added ghost-car replay playback from the captured transform buffer.

### Progression and collection
- Added persistent daily check-in streak rewards.
- Added distance, drift and district-discovery contracts.
- Added achievement tracking and rewards.
- Expanded contracts to include event completion, hidden exploration, top speed, showroom collection and car-meet attendance.
- Added deterministic auction listings with fixed in-game credit prices and distinct high-difficulty entry requirements for all four auction-exclusive vehicles.
- Added the final 70-car completion trigger for The Eternal Automotive Legend title and 10,000,000-credit reward.
- Added acquisition requirements for manufacturer challenges, One-of-One mastery and the final completion vehicle.
- Added hidden unlock triggers for the first, second and final hidden-location vehicles.
- Added lifetime top-speed tracking for the Jesko mastery requirement.

### Integrated runtime services
- Added a live runtime service node connected during world bootstrap, not a disconnected demo script.
- Added five persistent, reward-bearing contracts for distance, drift score, exploration, event completion and top speed.
- Added five persistent achievements for first-distance, drift, collectible, event and night-driving milestones.
- Added distance-based fuel consumption scaled by throttle and the selected vehicle's power, with the engine stopping when fuel is exhausted.
- Added a shared telemetry snapshot for speed, lifetime top speed, fuel, drift score, distance, events and collectibles.
- Added periodic persistence with a temporary write, backup rotation and recovery fallback.
- Added scene smoke-test assertions and Python source-integration checks for the new service.

### Settings
- Added persistent speed units, FPS counter, master volume, HUD scale, HUD opacity and steering sensitivity settings.
- Applied selected speed unit, HUD scale/opacity and steering sensitivity to the mobile HUD and vehicle.

## Exact collection accounting

- 50 showroom vehicles.
- 4 hidden-location exclusives.
- 4 fixed-price auction exclusives.
- 5 manufacturer/special challenge vehicles.
- 6 One-of-One vehicles.
- 1 final completion-reward vehicle.
- Total: **70 vehicle entries**.

The Eternal Automotive Legend title/cosmetic bundle remains separate from the 70 vehicle entries.

### Reliability and gameplay corrections
- Added rear-tyre smoke and bounded drift skidmarks placed against the actual road/terrain collision surface, with particle and mark budgets scaled by Performance/Balanced/High/Ultra settings.
- Added a shared atomic ConfigFile save utility with temporary-file writes, backup rotation and backup recovery.
- Migrated the profile, settings, garage, progression and world-discovery saves to the shared persistence utility.
- Removed duplicate fuel consumption from the runtime telemetry service; the vehicle controller is now the single owner of fuel simulation.
- Removed duplicate distance-reward accumulation from the HUD; runtime telemetry is the single owner and the HUD reads its shared snapshot.
- Connected runtime telemetry to the mobile HUD, including fuel percentage, drift score and accumulated distance.
- Added RPM-dependent torque delivery and a horsepower/mass/speed power ceiling to vehicle acceleration.
- Added short-lived, directional impact sparks for sufficiently hard vehicle collisions.
- Corrected timed event outcomes: checkpoint timeouts fail, drift events require a score threshold, and speed traps require a minimum recorded speed.

## Verification status

The source changes have been committed to the development branch. The smoke and Python checks now cover the runtime service, persistence integration, event win conditions, powertrain hooks and the 70-entry garage catalogue.

**Godot 4.8 has not completed a validation run.** GitHub Actions checkout was also failing because the repository uses SHA-256 Git object IDs while the runner checkout client expected SHA-1. The workflow now downloads the exact commit source archive through the GitHub API instead of using Git checkout. The updated validation run still needs to finish before project import and test results can be confirmed. No claim is made that the current branch parses, imports, launches, or performs correctly until checkout succeeds and Godot tests execute. Android touch, device FPS, heat, memory, save migration, visual review and export remain unverified.

## Still not production-complete

The project is not 99% complete. Major remaining work includes:
- Artist-quality unique vehicle meshes, UVs, PBR textures and manufacturer-specific interiors for all 70 vehicles.
- Real suspension/tyre-force simulation, wheel contact, differential/torque split and robust collision handling.
- A genuinely authored seamless Japanese world with high-detail roads, buildings, terrain, vegetation, bridges, tunnels and landmarks.
- Traffic navigation, collision avoidance, adaptive driver behaviour, police/emergency traffic and race opponents.
- Complete multi-stage racing, rally, circuit, endurance, manufacturer and auction event content.
- Mission chains, NPC interactions, car-meet social systems and a fully authored progression/career campaign.
- Full replay controls, camera rails, replay timeline and screenshot/gallery export.
- Recorded engine/exhaust/tyre/ambience/music assets and vehicle-specific sound banks.
- Full cockpit gauges, mirrors, driver animation, detailed interiors, vehicle-specific openable-panel geometry and damage deformation.
- Robust save migration, settings UI polish, accessibility, controller remapping and Android lifecycle handling.
- Godot import/runtime test, Android export, visual QA and device performance profiling.

These items are explicitly outstanding rather than represented by placeholder code as finished content.
