class_name RoadLifeVehicleRoster
extends RefCounted
## Thirty original class-based vehicle definitions. Profiles are intentionally stylised,
## dimensionally varied starting points rather than exact replicas of production cars.

static func build() -> Array[RoadLifeVehicleSpec]:
	var rows: Array[Dictionary] = [
		{"name":"Kitsune GT","cls":"Sport","hp":280,"torque":360,"mass":1420,"top":240,"drive":"RWD","trans":"Automatic","length":4.24,"width":1.88,"height":1.34,"wheelbase":2.62,"track":1.62,"radius":0.36,"cabin_length":2.07,"cabin_height":1.43,"style":"sport"},
		{"name":"Komori Sport","cls":"Sport","hp":335,"torque":410,"mass":1360,"top":265,"drive":"RWD","trans":"Automatic","length":4.12,"width":1.91,"height":1.29,"wheelbase":2.55,"track":1.64,"radius":0.37,"cabin_length":1.98,"cabin_height":1.42,"style":"sport"},
		{"name":"Akari Rally","cls":"Rally","hp":295,"torque":430,"mass":1280,"top":225,"drive":"AWD","trans":"Manual","length":4.18,"width":1.86,"height":1.48,"wheelbase":2.58,"track":1.66,"radius":0.41,"cabin_length":2.02,"cabin_height":1.58,"style":"rally"},
		{"name":"Harbor Touring","cls":"Touring","hp":390,"torque":480,"mass":1540,"top":285,"drive":"AWD","trans":"Automatic","length":4.62,"width":1.94,"height":1.31,"wheelbase":2.78,"track":1.68,"radius":0.38,"cabin_length":2.18,"cabin_height":1.42,"style":"touring"},
		{"name":"Tsukiyo Hyper","cls":"Hyper","hp":620,"torque":690,"mass":1490,"top":340,"drive":"AWD","trans":"Dual Clutch","length":4.48,"width":2.02,"height":1.18,"wheelbase":2.72,"track":1.72,"radius":0.35,"cabin_length":1.88,"cabin_height":1.31,"style":"hyper"},
		{"name":"Mizuki Compact","cls":"Compact","hp":155,"torque":210,"mass":1120,"top":195,"drive":"FWD","trans":"Manual","length":3.92,"width":1.76,"height":1.42,"wheelbase":2.48,"track":1.55,"radius":0.32,"cabin_length":2.05,"cabin_height":1.49,"style":"compact"},
		{"name":"Sora City","cls":"Micro","hp":92,"torque":130,"mass":890,"top":155,"drive":"FWD","trans":"Automatic","length":3.48,"width":1.62,"height":1.52,"wheelbase":2.28,"track":1.48,"radius":0.3,"cabin_length":1.88,"cabin_height":1.56,"style":"micro"},
		{"name":"Kumo Hatch","cls":"Compact","hp":185,"torque":240,"mass":1190,"top":205,"drive":"FWD","trans":"Automatic","length":4.02,"width":1.79,"height":1.46,"wheelbase":2.55,"track":1.57,"radius":0.33,"cabin_length":2.1,"cabin_height":1.52,"style":"hatch"},
		{"name":"Rei Sedan","cls":"Sedan","hp":210,"torque":290,"mass":1390,"top":220,"drive":"FWD","trans":"Automatic","length":4.72,"width":1.82,"height":1.43,"wheelbase":2.72,"track":1.58,"radius":0.34,"cabin_length":2.3,"cabin_height":1.51,"style":"sedan"},
		{"name":"Aoi Executive","cls":"Luxury Sedan","hp":315,"torque":430,"mass":1680,"top":255,"drive":"AWD","trans":"Automatic","length":5.02,"width":1.91,"height":1.46,"wheelbase":2.98,"track":1.66,"radius":0.35,"cabin_length":2.38,"cabin_height":1.55,"style":"executive"},
		{"name":"Kaito Muscle","cls":"Muscle","hp":460,"torque":610,"mass":1710,"top":275,"drive":"RWD","trans":"Manual","length":4.92,"width":1.98,"height":1.36,"wheelbase":2.82,"track":1.72,"radius":0.39,"cabin_length":2.05,"cabin_height":1.44,"style":"muscle"},
		{"name":"Raiden Coupe","cls":"Coupe","hp":360,"torque":440,"mass":1480,"top":278,"drive":"RWD","trans":"Dual Clutch","length":4.46,"width":1.92,"height":1.27,"wheelbase":2.68,"track":1.67,"radius":0.36,"cabin_length":2.02,"cabin_height":1.39,"style":"coupe"},
		{"name":"Yoru Grand Tourer","cls":"Grand Tourer","hp":430,"torque":560,"mass":1770,"top":305,"drive":"AWD","trans":"Automatic","length":4.98,"width":1.96,"height":1.34,"wheelbase":2.9,"track":1.7,"radius":0.37,"cabin_length":2.26,"cabin_height":1.46,"style":"grand_tourer"},
		{"name":"Shiden EV","cls":"Electric","hp":280,"torque":520,"mass":1860,"top":235,"drive":"AWD","trans":"Single Speed","length":4.55,"width":1.89,"height":1.44,"wheelbase":2.82,"track":1.65,"radius":0.35,"cabin_length":2.12,"cabin_height":1.51,"style":"electric"},
		{"name":"Hikari EV","cls":"Electric Hyper","hp":740,"torque":900,"mass":1980,"top":325,"drive":"AWD","trans":"Single Speed","length":4.82,"width":2.01,"height":1.24,"wheelbase":2.94,"track":1.75,"radius":0.36,"cabin_length":2.08,"cabin_height":1.37,"style":"electric_hyper"},
		{"name":"Tsubaki Classic","cls":"Classic","hp":175,"torque":260,"mass":1240,"top":190,"drive":"RWD","trans":"Manual","length":4.18,"width":1.72,"height":1.34,"wheelbase":2.42,"track":1.52,"radius":0.34,"cabin_length":1.92,"cabin_height":1.43,"style":"classic"},
		{"name":"Sakura Roadster","cls":"Roadster","hp":240,"torque":300,"mass":1190,"top":228,"drive":"RWD","trans":"Manual","length":3.98,"width":1.81,"height":1.2,"wheelbase":2.36,"track":1.59,"radius":0.34,"cabin_length":1.72,"cabin_height":1.29,"style":"roadster"},
		{"name":"Kaze Track","cls":"Track","hp":510,"torque":570,"mass":1320,"top":310,"drive":"RWD","trans":"Sequential","length":4.36,"width":1.94,"height":1.12,"wheelbase":2.7,"track":1.7,"radius":0.35,"cabin_length":1.76,"cabin_height":1.23,"style":"track"},
		{"name":"Hayate Supercar","cls":"Supercar","hp":585,"torque":640,"mass":1450,"top":330,"drive":"RWD","trans":"Dual Clutch","length":4.52,"width":1.98,"height":1.19,"wheelbase":2.66,"track":1.72,"radius":0.35,"cabin_length":1.92,"cabin_height":1.31,"style":"supercar"},
		{"name":"Onyx Offroad","cls":"Off-road","hp":260,"torque":430,"mass":1760,"top":185,"drive":"AWD","trans":"Automatic","length":4.48,"width":1.94,"height":1.82,"wheelbase":2.68,"track":1.72,"radius":0.46,"cabin_length":2.06,"cabin_height":1.83,"style":"offroad"},
		{"name":"Mori SUV","cls":"SUV","hp":245,"torque":360,"mass":1820,"top":205,"drive":"AWD","trans":"Automatic","length":4.72,"width":1.92,"height":1.72,"wheelbase":2.82,"track":1.68,"radius":0.4,"cabin_length":2.2,"cabin_height":1.78,"style":"suv"},
		{"name":"Tora Performance SUV","cls":"Performance SUV","hp":420,"torque":590,"mass":1980,"top":265,"drive":"AWD","trans":"Automatic","length":4.86,"width":2.02,"height":1.76,"wheelbase":2.92,"track":1.76,"radius":0.42,"cabin_length":2.18,"cabin_height":1.82,"style":"performance_suv"},
		{"name":"Nami Wagon","cls":"Wagon","hp":225,"torque":330,"mass":1580,"top":215,"drive":"AWD","trans":"Automatic","length":4.82,"width":1.84,"height":1.54,"wheelbase":2.86,"track":1.62,"radius":0.36,"cabin_length":2.42,"cabin_height":1.63,"style":"wagon"},
		{"name":"Fuji Rallycross","cls":"Rallycross","hp":380,"torque":520,"mass":1360,"top":250,"drive":"AWD","trans":"Sequential","length":4.32,"width":1.92,"height":1.55,"wheelbase":2.62,"track":1.7,"radius":0.41,"cabin_length":1.98,"cabin_height":1.65,"style":"rallycross"},
		{"name":"Ginga Prototype","cls":"Track Prototype","hp":680,"torque":720,"mass":980,"top":355,"drive":"RWD","trans":"Sequential","length":4.62,"width":2.02,"height":0.98,"wheelbase":2.86,"track":1.78,"radius":0.34,"cabin_length":1.54,"cabin_height":1.12,"style":"prototype"},
		{"name":"Akuma Drift","cls":"Drift","hp":420,"torque":560,"mass":1320,"top":270,"drive":"RWD","trans":"Manual","length":4.42,"width":1.94,"height":1.28,"wheelbase":2.66,"track":1.7,"radius":0.37,"cabin_length":1.98,"cabin_height":1.39,"style":"drift"},
		{"name":"Kitsune R Classic","cls":"Classic Coupe","hp":295,"torque":380,"mass":1320,"top":245,"drive":"RWD","trans":"Manual","length":4.36,"width":1.84,"height":1.3,"wheelbase":2.58,"track":1.61,"radius":0.35,"cabin_length":1.98,"cabin_height":1.4,"style":"classic_coupe"},
		{"name":"Seiran Luxury","cls":"Luxury","hp":355,"torque":490,"mass":1810,"top":270,"drive":"AWD","trans":"Automatic","length":5.08,"width":1.94,"height":1.48,"wheelbase":3.02,"track":1.68,"radius":0.36,"cabin_length":2.42,"cabin_height":1.58,"style":"luxury"},
		{"name":"Kuro Sport Compact","cls":"Sport Compact","hp":250,"torque":340,"mass":1260,"top":238,"drive":"FWD","trans":"Manual","length":4.06,"width":1.84,"height":1.35,"wheelbase":2.54,"track":1.62,"radius":0.35,"cabin_length":1.98,"cabin_height":1.44,"style":"sport_compact"},
		{"name":"Astra GT","cls":"GT","hp":400,"torque":520,"mass":1600,"top":295,"drive":"AWD","trans":"Dual Clutch","length":4.76,"width":1.94,"height":1.32,"wheelbase":2.84,"track":1.68,"radius":0.37,"cabin_length":2.18,"cabin_height":1.44,"style":"gt"}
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
		spec.acceleration_mps2 = 6.7 + float(row.hp) / 150.0
		spec.braking_mps2 = 10.5 + float(row.hp) / 180.0
		spec.steering_response = 1.05 + (float(row.track) - 1.5) * 0.65
		spec.lateral_grip = 8.3 + float(row.hp) / 300.0
		spec.handbrake_grip = 2.35 if str(row.drive) == "RWD" else 2.0
		spec.fuel_capacity_l = 58.0
		spec.drivetrain = str(row.drive)
		spec.transmission = str(row.trans)
		spec.design_id = i + 1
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
