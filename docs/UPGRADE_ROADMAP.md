# RoadLife 3D — 175-upgrade initialization

This branch initializes exactly 25 major systems and 150 supporting upgrades (six per major system). Statuses distinguish working foundations from queued implementation work.

## Major systems

1. **Vehicle physics** (vehicle_physics)
2. **Camera system** (camera_system)
3. **Vehicle visuals** (vehicle_visuals)
4. **Garage** (garage)
5. **Customization** (customization)
6. **Open world** (open_world)
7. **Roads and regions** (roads_regions)
8. **Traffic** (traffic)
9. **Driver AI** (driver_ai)
10. **Drift and events** (drift_events)
11. **Missions** (missions)
12. **Progression** (progression)
13. **Fuel and service** (fuel_service)
14. **Weather** (weather)
15. **Day and night** (time_cycle)
16. **Lighting and audio** (lighting_audio)
17. **Interface** (interface)
18. **Mobile input** (mobile_input)
19. **Performance** (performance)
20. **World streaming** (streaming)
21. **Vehicle damage** (damage)
22. **Navigation** (navigation)
23. **Photo and replay** (photo_replay)
24. **Discovery** (discovery)
25. **Settings and saves** (settings_save)

## Supporting upgrades

### 1. Vehicle physics
- [ ] Throttle curve
- [ ] Brake strength
- [ ] Coast drag
- [ ] Low-speed steering assist
- [ ] High-speed steering reduction
- [ ] Grip recovery

### 2. Camera system
- [ ] Follow damping
- [ ] Collision margin
- [ ] Look-ahead distance
- [ ] Cockpit FOV
- [ ] Hood offset
- [ ] Camera shake

### 3. Vehicle visuals
- [ ] Primary paint
- [ ] Secondary paint
- [ ] Metallic slider
- [ ] Roughness slider
- [ ] Window tint
- [ ] Wheel material

### 4. Garage
- [ ] Garage filter
- [ ] Vehicle class tags
- [ ] Preview rotation
- [ ] Stat comparison
- [ ] Favourite vehicle
- [ ] Spawn confirmation

### 5. Customization
- [ ] Paint presets
- [ ] Wheel radius
- [ ] Ride-height presets
- [ ] Front grip tune
- [ ] Rear grip tune
- [ ] Tune reset

### 6. Open world
- [ ] Region ID
- [ ] World seed
- [ ] Ground material
- [ ] Road material
- [ ] Landmark visibility
- [ ] World debug overlay

### 7. Roads and regions
- [ ] Lane width
- [ ] Edge line width
- [ ] Stripe spacing
- [ ] Shoulder width
- [ ] Prop spacing
- [ ] Banner duration

### 8. Traffic
- [ ] Spawn interval
- [ ] Maximum traffic
- [ ] Minimum speed
- [ ] Maximum speed
- [ ] Spawn radius
- [ ] Despawn radius

### 9. Driver AI
- [ ] Cruise speed
- [ ] Braking distance
- [ ] Lane offset
- [ ] Signal delay
- [ ] Yield distance
- [ ] Reaction delay

### 10. Drift and events
- [ ] Drift multiplier
- [ ] Angle threshold
- [ ] Speed threshold
- [ ] Combo grace period
- [ ] Checkpoint radius
- [ ] Result persistence

### 11. Missions
- [ ] Mission title
- [ ] Mission description
- [ ] Target distance
- [ ] Time limit
- [ ] Reward credits
- [ ] Retry option

### 12. Progression
- [ ] Starting credits
- [ ] Distance reward interval
- [ ] Distance reward amount
- [ ] Unlock requirement
- [ ] Reward popup duration
- [ ] Career percentage

### 13. Fuel and service
- [ ] Tank capacity
- [ ] Fuel per kilometre
- [ ] Fuel warning
- [ ] Service radius
- [ ] Repair cost multiplier
- [ ] Fuel price

### 14. Weather
- [ ] Rain intensity
- [ ] Fog density
- [ ] Blend duration
- [ ] Wet reflection
- [ ] Wet grip adjustment
- [ ] Weather cycle toggle

### 15. Day and night
- [ ] Start hour
- [ ] Day length
- [ ] Night ambient
- [ ] Sunrise time
- [ ] Sunset time
- [ ] Clock format

### 16. Lighting and audio
- [ ] Headlight intensity
- [ ] Indicator interval
- [ ] Master volume
- [ ] Engine volume
- [ ] Environment volume
- [ ] Mute toggle

### 17. Interface
- [ ] HUD scale
- [ ] HUD opacity
- [ ] Speed units
- [ ] Minimap toggle
- [ ] Telemetry toggle
- [ ] Pause on focus loss

### 18. Mobile input
- [ ] Touch button size
- [ ] Touch opacity
- [ ] Steering sensitivity
- [ ] Steering deadzone
- [ ] Touch layout
- [ ] Haptics toggle

### 19. Performance
- [ ] Shadow distance
- [ ] Texture quality
- [ ] Effects quality
- [ ] Anti-aliasing
- [ ] Resolution scale
- [ ] FPS display

### 20. World streaming
- [ ] Chunk load radius
- [ ] Chunk unload radius
- [ ] LOD distance
- [ ] Prop density
- [ ] Occlusion culling
- [ ] Pool capacity

### 21. Vehicle damage
- [ ] Damage display
- [ ] Impact flash
- [ ] Damage cap
- [ ] Repair cooldown
- [ ] Handling damage scale
- [ ] Reset damage on recovery

### 22. Navigation
- [ ] Waypoint size
- [ ] Route visibility
- [ ] Destination distance
- [ ] District display
- [ ] Navigation update
- [ ] Map zoom

### 23. Photo and replay
- [ ] Photo FOV
- [ ] Photo exposure
- [ ] Hide HUD
- [ ] Replay interval
- [ ] Replay speed
- [ ] Camera easing

### 24. Discovery
- [ ] Discovery reward
- [ ] Banner duration
- [ ] Marker style
- [ ] Landmark radius
- [ ] Discovery audio
- [ ] Completion tracker

### 25. Settings and saves
- [ ] Autosave interval
- [ ] Profile slots
- [ ] Reset settings
- [ ] Schema version
- [ ] Last vehicle save
- [ ] Last district save

## Status meanings
- foundation_active: first-pass working implementation exists.
- foundation_setting_or_hook: a usable setting or integration hook exists; full feature depth remains.
- initialized_queued: uniquely identified and linked to its major system, but not yet implemented as finished gameplay.

A feature is marked complete only after implementation, reproducible tests and, where relevant, Android-device validation.
