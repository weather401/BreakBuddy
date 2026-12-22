extends SceneTree

const Resident := preload("res://scripts/resident_art.gd")
const Apartment := preload("res://scripts/apartment_art.gd")
const Room := preload("res://scripts/room_art.gd")

var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, issue: String) -> void:
	if not condition:
		failures.append(issue)


func _run() -> void:
	var sheets := [Resident.Cast.BREAKS, Resident.Cast.PLAY, Resident.Cast.PETS, Resident.Cast.WALK, Resident.Cast.POSES]
	for path in sheets:
		_check(not ResourceLoader.has_cached(path), "unused cast sheet loaded at startup: " + path)
	_check_cast()
	_check_bed_motion()
	_check_sleep_cache()
	_check_quilt_contact()
	var room := Room.new()
	root.add_child(room)
	room.set_theme(Room.Themes.Style.OFFICE)
	for path in sheets:
		_check(not ResourceLoader.has_cached(path), "inactive cast sheet retained: " + path)
	room.free()
	var resident := Resident.new()
	var boy := Resident.Character.BOY
	var girl := Resident.Character.GIRL
	var stride := Resident.STRIDE_DISTANCE
	_check(Resident.character_from_setting(null) == boy and Resident.character_from_setting(3) == boy
		and Resident.character_from_setting("1") == boy, "legacy and invalid preferences use the original boy")
	var saved := ConfigFile.new()
	saved.set_value("desktop", "character", girl)
	var loaded := ConfigFile.new()
	_check(loaded.parse(saved.encode_to_text()) == OK
		and Resident.character_from_setting(loaded.get_value("desktop", "character")) == girl,
		"the saved girl selection survives a settings round trip")
	_check(Resident.walk_phase(stride, stride) == 0
		and Resident.walk_phase(stride * 0.25, stride) == 1
		and Resident.walk_phase(stride * 0.5, stride) == 2
		and Resident.walk_phase(stride * 0.75, stride) == 3, "a stride visits all four phases in order")
	for choice in [boy, girl]:
		resident.character = choice
		var frames: Array[Texture2D] = []
		for phase in range(4):
			var frame := resident.walking_frame(stride * phase / 4.0, Vector2.RIGHT)
			_check(frame != null and not frames.has(frame), "each sideways phase has its own full-body sprite")
			frames.append(frame)
		_check(resident.walking_frame(stride, Vector2.LEFT) == frames[0],
			"left and right share a loop with a mirrored side view")
		_check(resident.walking_frame(0.0, Vector2.DOWN) != resident.walking_frame(0.0, Vector2.UP),
			"walking toward and away from the viewer use distinct sprites")
	var empty_bed := Apartment.empty_bed_frame(girl)
	_check(empty_bed != Apartment.empty_bed_frame(boy) and Apartment.sofa_texture(girl)
		!= Apartment.sofa_texture(boy), "resident switches both empty furniture sprites")
	for pose in [Apartment.Pose.DEFAULT, Apartment.Pose.BED_MUSIC, Apartment.Pose.BED_HANDHELD, Apartment.Pose.BED_PHONE]:
		var occupied := Apartment.occupied_bed_frame(pose, girl)
		_check(occupied != Apartment.occupied_bed_frame(pose, boy), "every bed pose uses the selected character")
		_check(occupied.get_size() == empty_bed.get_size(), "the girl bed retains its footprint in each pose")
	_check(Apartment.desk_frame(0, girl) != Apartment.desk_frame(2, girl)
		and Apartment.desk_frame(4, girl) == Apartment.desk_frame(0, girl), "girl has a looped desk action")
	var holiday := preload("res://scripts/christmas.gd")
	var cushions: Array[Texture2D] = []
	for character in [boy, girl]:
		var sheet := load(holiday.SHEETS[character]) as Texture2D
		for item in holiday.Ornament.values():
			var region := holiday.region(item, character == girl)
			_check(Rect2i(Vector2i.ZERO, sheet.get_size()).encloses(region), "holiday sprite stays in its sheet")
		for festive in [false, true]:
			var pillow := Apartment.cushion(character, festive)
			_check(not cushions.has(pillow) and pillow == Apartment.cushion(character, festive),
				"each resident and season has its own cached cushion")
			cushions.append(pillow)
		for mouse in [false, true]:
			for beat in [0, 2]:
				var shirt := Apartment.desk_input_frame(beat, character, mouse).get_image()
				var sleeve := shirt.get_pixel(25, 110) if character == boy else shirt.get_pixel(27, 126)
				_check(sleeve.r > sleeve.g and sleeve.g > sleeve.b, "warm home outfit persists when typing and reaching")
	for failure in failures:
		push_error(failure)
	print("Resident walk: ", "PASS" if failures.is_empty() else "FAIL")
	quit(0 if failures.is_empty() else 1)

func _check_cast() -> void:
	var sheets := {}
	for index in 2:
		for row in [Resident.SIDE_WALK[index], Resident.DEPTH_WALK[index], Resident.POSES[index],
				Apartment.LOUNGE[index], Room.ApartmentWater.SIP[index], Room.PetArt.STILL[index],
				Room.PetArt.WALK[index], Room.PetArt.ACTIONS[index]]:
			for frame: AtlasTexture in row:
				var texture := frame.atlas
				if not sheets.has(texture):
					sheets[texture] = texture.get_image()
				var pixels: Image = sheets[texture]
				_check(frame.filter_clip and Rect2(Vector2.ZERO, texture.get_size()).encloses(frame.region),
					"cast frame stays within the shared sheet")
				var bounds := pixels.get_region(Rect2i(frame.region)).get_used_rect()
				_check(bounds.size.x > frame.region.size.x * 0.75 and bounds.size.y > frame.region.size.y * 0.75,
					"cast frame has a complete silhouette")
		for phase in 4:
			for depth in [false, true]:
				var frame: AtlasTexture = (Resident.DEPTH_WALK if depth else Resident.SIDE_WALK)[index][phase]
				var grip: Vector2 = (Resident.DEPTH_GRIPS if depth else Resident.SIDE_GRIPS)[index][phase]
				var pixels: Image = sheets[frame.atlas]
				_check(pixels.get_pixelv(Vector2i(frame.region.position + grip)).a > 0.5,
					"mug grip stays on the resident for each step %d/%d/%s" % [index, phase, depth])
		var foot := Room.OfficeArt._desk_sip_pickup_foot(index)
		# Independently measured horizontal distance between the shoes and extended mug.
		var rim := foot + Vector2(131.0 * 38 / 472 if index == 0 else 129.0 * 38 / 475, 0)
		var station := Room.OfficeArt.DrinkStation
		var pixels := (load(station.SHEET) as Texture2D).get_image()
		for frame: Rect2 in station.FRAMES[index]:
			_check(Rect2(Vector2.ZERO, pixels.get_size()).encloses(frame), "each sip fits its sheet")
		_check(pixels.get_pixelv(Vector2i(station.RIMS[index])).a > 0.5, "stream target lies on cup rim")
		_check(foot.y == Room.OfficeArt.seat_for(index).y and
			is_equal_approx(rim.x, Room.OfficeArt.DESK_CUPS[index].get_center().x),
			"pickup aligns with the cup without lifting the resident above the floor")
	_check(sheets.size() == 5, "all five cast sheets are used")


func _check_bed_motion() -> void:
	var bed := preload("res://scripts/apartment_bed.gd").new()
	for girl in [false, true]:
		for pose in [Apartment.Pose.DEFAULT, Apartment.Pose.BED_MUSIC, Apartment.Pose.BED_PHONE, Apartment.Pose.BED_HANDHELD]:
			bed.update(pose, girl, 0.0, 0.0, 0.0)
			var start := bed.points.duplicate()
			var motion := 0.0
			for tick in [0, 2, 5, 11, 18, 30, 44]:
				bed.update(pose, girl, tick * 0.125, 2.6 if tick == 0 else 0.0, 0.0)
				for i in bed.points.size():
					var uv := bed.uv[i]
					if uv.x < 0.1 or uv.x > 0.9 or uv.y > 0.86:
						_check(start[i] == bed.points[i], "bedposts and footboard stay anchored")
					elif tick > 0:
						motion = maxf(motion, start[i].distance_to(bed.points[i]))
				for k in range(0, bed.indices.size(), 3):
					var a := bed.points[bed.indices[k]]
					var b := bed.points[bed.indices[k+1]]
					var c := bed.points[bed.indices[k+2]]
					if (b-a).cross(c-a) <= 0:
						_check(false, "bed folds over itself %s" % str([girl, pose, tick, bed.uv[bed.indices[k]]]))
						break
			_check(motion > 0.35, "each bed activity moves independently of arrival")


func _check_sleep_cache() -> void:
	var bed := preload("res://scripts/apartment_bed.gd").new()
	for area: Rect2 in [Rect2(Apartment.BED), Rect2(Room.DUO_BED)]:
		for light in [0.0, 0.8]:
			bed.update(Apartment.Pose.DEFAULT, false, 0.75, 0.0, light, area)
			bed.update(Apartment.Pose.DEFAULT, false, 2.0, 0.0, light, area)
			var fresh := preload("res://scripts/apartment_bed.gd").new()
			fresh.update(Apartment.Pose.DEFAULT, false, 2.0, 0.0, light, area)
			_check(bed.points == fresh.points and bed.colors == fresh.colors,
				"cached breathing matches a fresh bed after lighting or layout changes")


func _check_quilt_contact() -> void:
	var motion := preload("res://scripts/bed_transition.gd").new()
	var grip := Vector2(39, 67)
	for tick in range(12, 101):
		motion.progress = tick / 100.0
		var feet := motion.shoe_anchor()
		_check(feet.x > Apartment.BED.end.x and feet.y > Apartment.DESK.end.y
			and feet.y < Apartment.BED.end.y, "slippers stay on the floor beside the bed, clear of the desk")
		var hip := motion.hip_position(motion.progress, true)
		if tick >= 25 and tick <= 38:
			_check(hip == motion.SIDE_SEAT and hip.x > Apartment.BED.end.x - 7
				and hip.y < Apartment.BED.end.y - 12, "sit on the side until the shoes are off")
		if motion.progress >= motion.SHOE_OFF:
			_check(feet == motion.SHOE_FOOT, "lifting legs cannot move the parked shoes")
	for lying in [false, true]:
		var edge := motion.wrap_height(grip.x, grip, 0.65, lying)
		_check(absf(edge - grip.y) < 0.3, "fingers stay in contact with the lifted edge")
		_check(motion.wrap_height(grip.x + 4.5, grip, 0.65, lying) < edge - 1,
			"bent knees support the quilt above the grip")
		_check(motion.wrap_height(grip.x + 6, grip, 0.55, lying) < motion.wrap_height(grip.x, grip, 0.55, lying) - 3,
			"the toes go under the fold before the lap")
		for col in range(13, 54):
			var last := 76.9
			for tick in range(50, 87):
				var y := motion.wrap_height(col, grip, tick * 0.01, lying)
				_check(y < 77 and y > 58 and absf(y - last) < 3.0, "no jump or inversion along the quilt")
				last = y
	_check(motion.wrap_height(36, grip, motion.SETTLE, true) < motion.wrap_height(36, grip, motion.SETTLE, false) - 4,
		"the sleeper pulls the quilt higher than a seated reader")
