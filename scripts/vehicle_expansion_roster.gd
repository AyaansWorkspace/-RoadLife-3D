class_name RoadLifeVehicleExpansionRoster
extends RefCounted
## Twenty additional showroom vehicles, bringing the standard showroom roster to 50.
## These are original RoadLife designs with distinct classes, dimensions and drivetrains.

static func build() -> Array[RoadLifeVehicleSpec]:
	var rows: Array[Dictionary] = [
		{"name":"Akitsuki Type-R","cls":"Hot Hatch","hp":315,"torque":420,"mass":1285,"top":258,"drive":"FWD","trans":"Manual","length":4.12,"width":1.86,"height":1.43,"wheelbase":2.56,"track":1.63,"radius":0.34,"cabin_length":2.02,"cabin_height":1.49,"style":"hot_hatch"},
		{"name":"Shogun RZ","cls":"JDM Coupe","hp":485,"torque":570,"mass":1460,"top":298,"drive":"RWD","trans":"Manual","length":4.42,"width":1.91,"height":1.27,"wheelbase":2.64,"track":1.68,"radius":0.36,"cabin_length":1.98,"cabin_height":1.38,"style":"jdm_coupe"},
		{"name":"Kaminari GT-RS","cls":"AWD Sport Coupe","hp":560,"torque":650,"mass":1580,"top":315,"drive":"AWD","trans":"Dual Clutch","length":4.58,"width":1.98,"height":1.32,"wheelbase":2.78,"track":1.72,"radius":0.37,"cabin_length":2.05,"cabin_height":1.42,"style":"awd_coupe"},
		{"name":"Mugen Streetline","cls":"Tuner","hp":390,"torque":480,"mass":1320,"top":282,"drive":"RWD","trans":"Manual","length":4.35,"width":1.91,"height":1.30,"wheelbase":2.62,"track":1.69,"radius":0.36,"cabin_length":1.96,"cabin_height":1.39,"style":"tuner"},
		{"name":"Takara Drift Spec","cls":"Drift Coupe","hp":520,"torque":640,"mass":1370,"top":286,"drive":"RWD","trans":"Manual","length":4.44,"width":1.94,"height":1.29,"wheelbase":2.68,"track":1.72,"radius":0.37,"cabin_length":1.99,"cabin_height":1.38,"style":"drift"},
		{"name":"Kitsune Rally X","cls":"Rally","hp":410,"torque":560,"mass":1325,"top":262,"drive":"AWD","trans":"Sequential","length":4.30,"width":1.94,"height":1.55,"wheelbase":2.62,"track":1.72,"radius":0.42,"cabin_length":1.98,"cabin_height":1.65,"style":"rally"},
		{"name":"Raiko GT3","cls":"GT3 Race","hp":535,"torque":510,"mass":1280,"top":298,"drive":"RWD","trans":"Sequential","length":4.62,"width":2.02,"height":1.18,"wheelbase":2.72,"track":1.78,"radius":0.36,"cabin_length":1.78,"cabin_height":1.26,"style":"gt3"},
		{"name":"Hayabusa LM","cls":"Le Mans Prototype","hp":680,"torque":700,"mass":970,"top":342,"drive":"RWD","trans":"Sequential","length":4.78,"width":2.02,"height":1.02,"wheelbase":2.90,"track":1.82,"radius":0.35,"cabin_length":1.55,"cabin_height":1.14,"style":"prototype"},
		{"name":"Kurogane V12","cls":"V12 Supercar","hp":690,"torque":720,"mass":1510,"top":342,"drive":"RWD","trans":"Dual Clutch","length":4.68,"width":2.02,"height":1.20,"wheelbase":2.72,"track":1.76,"radius":0.36,"cabin_length":1.92,"cabin_height":1.32,"style":"supercar"},
		{"name":"Aozora Hyper GT","cls":"Hyper GT","hp":760,"torque":820,"mass":1640,"top":355,"drive":"AWD","trans":"Dual Clutch","length":4.92,"width":2.02,"height":1.25,"wheelbase":2.90,"track":1.76,"radius":0.37,"cabin_length":2.10,"cabin_height":1.37,"style":"hyper"},
		{"name":"Raiden E-Force","cls":"Electric Sport","hp":480,"torque":780,"mass":1880,"top":275,"drive":"AWD","trans":"Single Speed","length":4.58,"width":1.92,"height":1.42,"wheelbase":2.84,"track":1.68,"radius":0.36,"cabin_length":2.14,"cabin_height":1.51,"style":"electric"},
		{"name":"Kumo E-X","cls":"Electric Hyper","hp":920,"torque":1100,"mass":2020,"top":335,"drive":"AWD","trans":"Single Speed","length":4.86,"width":2.04,"height":1.22,"wheelbase":2.96,"track":1.78,"radius":0.37,"cabin_length":2.06,"cabin_height":1.36,"style":"electric_hyper"},
		{"name":"Tetsu 4x4","cls":"Off-road","hp":330,"torque":560,"mass":2140,"top":198,"drive":"AWD","trans":"Automatic","length":4.72,"width":1.98,"height":1.88,"wheelbase":2.86,"track":1.76,"radius":0.48,"cabin_length":2.12,"cabin_height":1.90,"style":"offroad"},
		{"name":"Kuma Trail XL","cls":"Full-size SUV","hp":390,"torque":620,"mass":2320,"top":215,"drive":"AWD","trans":"Automatic","length":5.02,"width":2.02,"height":1.92,"wheelbase":3.02,"track":1.80,"radius":0.47,"cabin_length":2.36,"cabin_height":1.96,"style":"suv"},
		{"name":"Mizuchi 6x6","cls":"Six-wheel Off-road","hp":520,"torque":780,"mass":3180,"top":190,"drive":"AWD","trans":"Automatic","length":5.72,"width":2.08,"height":2.02,"wheelbase":3.82,"track":1.86,"radius":0.50,"cabin_length":2.42,"cabin_height":2.02,"style":"six_wheel"},
		{"name":"Sazanami Estate","cls":"Sport Wagon","hp":360,"torque":520,"mass":1740,"top":270,"drive":"AWD","trans":"Automatic","length":4.94,"width":1.92,"height":1.55,"wheelbase":2.92,"track":1.68,"radius":0.37,"cabin_length":2.48,"cabin_height":1.65,"style":"wagon"},
		{"name":"Tsuru Heritage","cls":"Classic Coupe","hp":220,"torque":310,"mass":1180,"top":218,"drive":"RWD","trans":"Manual","length":4.20,"width":1.76,"height":1.31,"wheelbase":2.48,"track":1.54,"radius":0.34,"cabin_length":1.94,"cabin_height":1.42,"style":"classic"},
		{"name":"Hoshino Grand Luxe","cls":"Luxury Grand Tourer","hp":510,"torque":680,"mass":1920,"top":305,"drive":"AWD","trans":"Automatic","length":5.06,"width":1.98,"height":1.38,"wheelbase":3.02,"track":1.72,"radius":0.38,"cabin_length":2.38,"cabin_height":1.49,"style":"grand_tourer"},
		{"name":"Suiren Spider","cls":"Mid-engine Roadster","hp":455,"torque":520,"mass":1390,"top":292,"drive":"RWD","trans":"Dual Clutch","length":4.22,"width":1.92,"height":1.20,"wheelbase":2.58,"track":1.68,"radius":0.36,"cabin_length":1.78,"cabin_height":1.29,"style":"roadster"},
		{"name":"Kokoro Track S","cls":"Track Special","hp":590,"torque":610,"mass":1190,"top":318,"drive":"RWD","trans":"Sequential","length":4.40,"width":1.98,"height":1.10,"wheelbase":2.70,"track":1.76,"radius":0.35,"cabin_length":1.70,"cabin_height":1.20,"style":"track"}
	]
	var result: Array[RoadLifeVehicleSpec] = []
	for i in range(rows.size()):
		var row: Dictionary = rows[i]
		var spec := RoadLifeVehicleSpec.new()
		spec.display_name = str(row.name)
		spec.vehicle_class = str(row.cls)
		spec.horsepower = float(row.hp)
		spec.torque_nm = float(row.torque)
		spec.mass_kg = float(row.mass)
		spec.max_speed_kmh = float(row.top)
		spec.acceleration_mps2 = 6.2 + float(row.hp) / 165.0
		spec.braking_mps2 = 11.0 + float(row.hp) / 210.0
		spec.steering_response = 1.0 + (float(row.track) - 1.5) * 0.62
		spec.lateral_grip = 8.0 + float(row.hp) / 330.0
		spec.handbrake_grip = 2.4 if str(row.drive) == "RWD" else 2.0
		spec.fuel_capacity_l = 58.0
		spec.drivetrain = str(row.drive)
		spec.transmission = str(row.trans)
		spec.design_id = 31 + i
		spec.body_length_m = float(row.length)
		spec.body_width_m = float(row.width)
		spec.body_height_m = float(row.height)
		spec.wheelbase_m = float(row.wheelbase)
		spec.track_width_m = float(row.track)
		spec.wheel_radius_m = float(row.radius)
		spec.cabin_length_m = float(row.cabin_length)
		spec.cabin_height_m = float(row.cabin_height)
		spec.front_design = str(row.style)
		spec.rear_design = str(row.style)
		spec.vehicle_identity_tag = str(row.style)
		spec.drift_grip_multiplier = 0.43 if str(row.drive) == "RWD" else (0.62 if str(row.drive) == "FWD" else 0.54)
		spec.final_drive_ratio = 3.6 if str(row.cls).to_lower().contains("track") or str(row.cls).to_lower().contains("rally") else 3.35
		var row_class := str(row.cls).to_lower()
		if str(row.trans) == "Single Speed":
			spec.engine_character = "instant_electric_torque"
			spec.audio_profile = "electric_motor"
		elif row_class.contains("muscle") or row_class.contains("off-road"):
			spec.engine_character = "low_rpm_torque"
			spec.audio_profile = "cross_plane_v8"
		elif row_class.contains("track") or row_class.contains("prototype") or row_class.contains("rally"):
			spec.engine_character = "sharp_high_response"
			spec.audio_profile = "race_engine"
		else:
			spec.engine_character = "balanced_sport"
			spec.audio_profile = "sport_engine"
		result.append(spec)
	return result
