class_name RoadLifeVehicleSpec
extends Resource

@export var display_name := "Kitsune GT"
@export var vehicle_class := "Sport"
@export var horsepower := 280.0
@export var torque_nm := 360.0
@export var mass_kg := 1420.0
@export var max_speed_kmh := 240.0
@export var acceleration_mps2 := 8.5
@export var braking_mps2 := 12.0
@export var steering_response := 1.25
@export var lateral_grip := 10.0
@export var handbrake_grip := 2.4
@export var fuel_capacity_l := 60.0
@export var drivetrain := "RWD"
@export var transmission := "Automatic"

@export_group("Vehicle design profile")
@export_range(1, 50) var design_id := 1
@export_range(3.4, 5.4, 0.01) var body_length_m := 4.24
@export_range(1.55, 2.15, 0.01) var body_width_m := 1.88
@export_range(1.15, 2.05, 0.01) var body_height_m := 1.34
@export_range(2.2, 3.25, 0.01) var wheelbase_m := 2.62
@export_range(1.45, 1.85, 0.01) var track_width_m := 1.62
@export_range(0.29, 0.48, 0.01) var wheel_radius_m := 0.36
@export_range(1.65, 2.35, 0.01) var cabin_length_m := 2.07
@export_range(1.05, 1.75, 0.01) var cabin_height_m := 1.43
@export var front_design := "sport"
@export var rear_design := "sport"

@export_group("Collection metadata")
@export var registry_id := ""
@export var rarity := "Showroom"
@export var acquisition_method := "ShowroomPurchase"
@export var showroom_eligible := true

@export_group("Vehicle identity and dynamics")
@export_range(2500.0, 10000.0, 50.0) var engine_redline_rpm := 7600.0
@export_range(500.0, 1800.0, 50.0) var engine_idle_rpm := 850.0
@export var gear_ratios: Array[float] = [3.15, 2.18, 1.62, 1.28, 1.02, 0.82]
@export_range(2.0, 5.5, 0.01) var final_drive_ratio := 3.35
@export_range(20.0, 45.0, 0.5) var steering_lock_degrees := 34.0
@export_range(0.2, 1.0, 0.01) var drift_grip_multiplier := 0.48
@export_range(0.0, 3.0, 0.01) var aerodynamic_downforce := 0.65
@export_range(0.25, 0.75, 0.01) var front_weight_bias := 0.52
@export var engine_character := "balanced"
@export var audio_profile := "sport_v6"
@export var vehicle_identity_tag := "road"
