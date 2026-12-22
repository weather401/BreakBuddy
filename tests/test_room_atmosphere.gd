extends SceneTree

const Atmosphere := preload("res://scripts/room_atmosphere.gd")
const Themes := preload("res://scripts/room_theme.gd")
const Room := preload("res://scripts/room_art.gd")
const Activity := preload("res://scripts/activity_tracker.gd").Activity
var failures: Array[String] = []


func _check(ok: bool, description: String) -> void:
	if not ok:
		failures.append(description)


func _initialize() -> void:
	_run.call_deferred()


func _check_accents() -> void:
	const Accents := preload("res://scripts/living_accents.gd")
	var sheet := load(Accents.SHEET) as Image
	var bounds := Rect2i(Vector2i.ZERO, sheet.get_size())
	_check(Accents.Item.size() == Accents.CELLS.size(), "each prop has an atlas cell")
	for item in Accents.Item.values():
		var cell: Rect2i = Accents.CELLS[item]
		_check(bounds.encloses(cell), "prop %d fits its atlas" % item)
		_check(sheet.get_region(cell).get_used_rect().has_area(), "prop %d is visible" % item)
	var size := Vector2i(24, 33)
	var ivy := Accents.tile(Accents.Item.IVY, size)
	_check(ivy == Accents.tile(Accents.Item.IVY, size), "redrawing the plant reuses its texture")
	_check(ivy != Accents.tile(Accents.Item.FLOWERS, size), "different plants retain distinct textures")
	for tick in 960:
		var time := tick * 0.125
		var air := Accents.breeze(time)
		_check(absf(air) <= 1.0 and absf(air - Accents.breeze(time + 120.0)) < 0.00001,
			"leaf movement stays bounded and loops with the cabin clock")


func _run() -> void:
	_check_accents()
	_check_office_fades()
	_check_cabin()
	var expected := [Atmosphere.Period.LATE, Atmosphere.Period.DAWN, Atmosphere.Period.DAWN,
		Atmosphere.Period.DAY, Atmosphere.Period.DUSK, Atmosphere.Period.DUSK,
		Atmosphere.Period.NIGHT, Atmosphere.Period.NIGHT, Atmosphere.Period.LATE]
	_check(Atmosphere.resolve(0, 18, 29) == Atmosphere.Period.DUSK, "sunset before 18:30")
	_check(Atmosphere.resolve(0, 18, 30) == Atmosphere.Period.NIGHT, "night starts at 18:30")
	_check(Atmosphere.resolve(4, 23) == Atmosphere.Period.NIGHT, "fixed night remains compatible")
	_check(Atmosphere.resolve(5, 12) == Atmosphere.Period.LATE, "fixed midnight preview")
	var hours := [4, 5, 7, 8, 16, 17, 19, 20, 23]
	for index in hours.size():
		_check(Atmosphere.resolve(Atmosphere.AUTO, hours[index]) == expected[index], "local hour %s" % hours[index])
	var room := Room.new()
	root.add_child(room)
	room.show_layout(Room.Layout.ROOM, Room.Companion.CAT, Activity.WORK)
	room.set_atmosphere_mode(2)
	var before := room._compose_backdrop(Room.FULL_BACKDROP)
	_check(room.period == Atmosphere.Period.DAY, "manual daylight")
	room._apply_local_hour(5)
	_check(not room.lights_on, "05:00 switches lights off")
	room._apply_local_hour(16)
	_check(not room.lights_on, "daytime lights stay off")
	room._apply_local_hour(17)
	_check(not room.lights_on, "manual daylight keeps the lamps off after 17:00")
	room.set_atmosphere_mode(Atmosphere.AUTO)
	room._apply_local_hour(17)
	var lit_backdrop := room._compose_backdrop(Room.FULL_BACKDROP)
	_check(room.lights_on, "17:00 switches lights on")
	room.show_layout(Room.Layout.ROOM, Room.Companion.CAT, Activity.SLEEP)
	var unlit_backdrop := room._compose_backdrop(Room.FULL_BACKDROP)
	var lamp := Vector2i(172, 45) * Room.BACKDROP_DENSITY
	_check(not room.lights_on and lit_backdrop.get_pixelv(lamp) != unlit_backdrop.get_pixelv(lamp),
		"sleep turns the fixtures off while retaining the same outdoor period")
	room.show_layout(Room.Layout.ROOM, Room.Companion.CAT, Activity.WORK)
	_check(room.lights_on, "waking after dark restores lighting")
	room.show_layout(Room.Layout.ROOM, Room.Companion.CAT, Activity.GAME)
	room.route.advance(0.3)
	var in_transit := room.route.position
	room.set_atmosphere_mode(4)
	room._apply_local_hour(12)
	var after := room._compose_backdrop(Room.FULL_BACKDROP)
	_check(room.lights_on, "manual night turns the room lamps on at noon")
	_check(before.get_pixel(198 * room.BACKDROP_DENSITY, 25 * room.BACKDROP_DENSITY) != after.get_pixel(198 * room.BACKDROP_DENSITY, 25 * room.BACKDROP_DENSITY), "daytime and nighttime sky differ")
	_check(after.get_pixel(0, 0).a == 0.0, "night preserves desktop transparency")
	_check(room.activity == Activity.GAME and room.route.position == in_transit, "light changes preserve route and activity")
	room.set_theme(Themes.Style.OFFICE)
	var office := room._compose_backdrop(Room.FULL_BACKDROP)
	room.set_theme(Themes.Style.APARTMENT)
	var apartment := room._compose_backdrop(Room.FULL_BACKDROP)
	_check(office.get_pixel(165 * room.BACKDROP_DENSITY, 25 * room.BACKDROP_DENSITY) != apartment.get_pixel(165 * room.BACKDROP_DENSITY, 25 * room.BACKDROP_DENSITY), "room artwork is distinct")
	room.set_theme(Themes.Style.OFFICE)
	_check(room.activity == Activity.GAME and room.route.position == in_transit, "room changes preserve ongoing movement")
	room.show_layout(Room.Layout.STRIP, Room.Companion.DOG, Activity.GAME)
	var compact := room._compose_backdrop(room._backdrop_key())
	var left_wall_y := roundi(compact.get_height() * 0.84)
	var baseboard_y := roundi(compact.get_height() * 0.861)
	var near_edge := roundi(compact.get_width() * 0.015)
	var beside_desk := roundi(compact.get_width() * 0.052)
	near_edge = maxi(near_edge, 4 * room.BACKDROP_DENSITY)
	for frame: Image in [office, compact]:
		var bounds: Rect2i = frame.get_used_rect()
		for corner in [bounds.position, Vector2i(bounds.end.x - 1, bounds.position.y),
				Vector2i(bounds.position.x, bounds.end.y - 1), bounds.end - Vector2i.ONE]:
			_check(frame.get_pixelv(corner).a > 0.98,
				"office frame has solid square corners in both layouts")
		var center_x := bounds.get_center().x
		var wall_edge := frame.get_pixel(center_x, bounds.position.y)
		var floor_edge := frame.get_pixel(center_x, bounds.end.y - 1)
		var floor_surface := frame.get_pixel(center_x, bounds.end.y - 4 * Room.BACKDROP_DENSITY)
		_check(wall_edge.b > wall_edge.r and floor_edge.r > floor_edge.b
			and floor_edge.get_luminance() < floor_surface.get_luminance(),
			"office uses a cool wall edge above and a darker wood edge below in both layouts")
	var wall := compact.get_pixel(near_edge, left_wall_y).get_luminance()
	var board := compact.get_pixel(near_edge, baseboard_y).get_luminance()
	_check(absf(wall - compact.get_pixel(beside_desk, left_wall_y).get_luminance()) < 0.08
		and absf(board - compact.get_pixel(beside_desk, baseboard_y).get_luminance()) < 0.08
		and wall - board > 0.12, "compact office keeps the left wall and baseboard aligned beside the desk")
	room.set_theme(Themes.Style.APARTMENT)
	var compact_home := room._compose_backdrop(room._backdrop_key())
	_check(compact.get_pixel(79 * room.BACKDROP_DENSITY, 43 * room.BACKDROP_DENSITY) != compact_home.get_pixel(79 * room.BACKDROP_DENSITY, 43 * room.BACKDROP_DENSITY), "compact keeps the selected scene palette")
	room.set_active(true)
	room.set_atmosphere_mode(Atmosphere.AUTO)
	_check(not room._atmosphere_timer.is_stopped(), "automatic lighting checks local time")
	room.set_active(false)
	_check(room._atmosphere_timer.is_stopped(), "hidden overlay stops light polling")
	_check_desk_lamps(room)
	_check_wall_clock()
	for failure in failures:
		push_error(failure)
	print("Room atmosphere: ", "PASS" if failures.is_empty() else "FAIL")
	quit(0 if failures.is_empty() else 1)

func _check_desk_lamps(room: Room) -> void:
	room.set_theme(Themes.Style.APARTMENT)
	room.show_layout(Room.Layout.ROOM, Room.Companion.CAT, Activity.WORK)
	room.set_atmosphere_mode(2)
	room._apply_local_hour(12)
	var scale := Room.BACKDROP_DENSITY
	var lamp_region := Rect2i(99 * scale, 47 * scale, 13 * scale, 8 * scale)
	var boy := room._compose_backdrop(Room.FULL_BACKDROP).get_region(lamp_region)
	room.set_character(Room.ResidentArt.Character.GIRL)
	var girl := room._compose_backdrop(Room.FULL_BACKDROP).get_region(lamp_region)
	room.set_atmosphere_mode(4)
	room._apply_local_hour(12)
	var girl_lit := room._compose_backdrop(Room.FULL_BACKDROP).get_region(lamp_region)
	_check(boy.get_data() != girl.get_data(), "the two residents have distinct desk lamps")
	_check(girl.get_data() != girl_lit.get_data(), "the girl's desk lamp has separate lit artwork")


func _check_wall_clock() -> void:
	var midnight := Room.ApartmentClock.hand_angles(0, 0, 0)
	_check(midnight.is_zero_approx() and midnight.is_equal_approx(Room.ApartmentClock.hand_angles(12, 0, 0)),
		"midnight and noon both point to twelve")
	var afternoon := Room.ApartmentClock.hand_angles(15, 30, 15)
	_check(afternoon.is_equal_approx(Vector3(TAU * (3.0 + 30.25 / 60.0) / 12.0,
		TAU * 30.25 / 60.0, PI / 2.0)), "wall clock tracks minutes and seconds between hour marks")


func _check_office_fades() -> void:
	var fade := preload("res://scripts/office_transition.gd").new()
	var day := Atmosphere.Period.DAY
	var night := Atmosphere.Period.NIGHT
	const Weather = Room.Conditions
	var counter := Room.OfficeArt.Lighting.tint(true, Vector2(16, 39), 0)
	var lounge := Room.OfficeArt.Lighting.tint(true, Vector2(46, 48), 0)
	_check(counter.r > counter.b and lounge.b > lounge.r, "coffee and sofa keep distinct night colours")
	var desk := Vector2(115, 44)
	fade.update(1, null, day, Weather.CLEAR, 0, false, true, true, 0, 0)
	_check(fade.tint(desk).is_equal_approx(Color.WHITE), "daylight does not add white to the scene")
	fade.update(1, null, night, Weather.CLEAR, 1, true, true, true, 1, 0)
	_check(fade.lamp(0) == 0 and fade.night_weight() == 0, "auto change starts on the visible frame")
	fade.update(1, null, night, Weather.CLEAR, 1, true, true, true, 301, 0)
	_check(is_equal_approx(fade.lamp(0), 0.5) and fade.lamp(1) == 0, "lamp overrides survive dawn and dusk")
	var mid := fade.tint(desk)
	fade.update(1, null, night, Weather.HEAVY_RAIN, 1, true, true, true, 301, 0)
	_check(fade.tint(desk).is_equal_approx(mid), "weather interrupts a fade without a flash")
	fade.update(1, null, night, Weather.HEAVY_RAIN, 1, true, true, true, 306, 5)
	_check(fade.layers.size() == 1 and fade.lamp() == 1, "finished fades release old textures")
	for i in 12:
		fade.update(1, null, day, i % 9, 0, false, false, true, 307 + i * 0.3, 0)
		_check(fade.layers.size() <= 4 and is_equal_approx(fade.tint(desk).a, 1.0), "bounded previews stay opaque")
	fade.update(2, null, day, Weather.CLEAR, 0, false, true, true, 312, 0)
	_check(fade.layers.size() == 1, "never crossfade unrelated camera layouts")
	fade.update(2, null, Atmosphere.Period.LATE, Weather.CLEAR, 1, true, false, true, 313, 0)
	fade.update(2, null, Atmosphere.Period.LATE, Weather.CLEAR, 1, true, false, true, 315, 0)
	_check(fade.late_weight() == 1.0 and fade.night_weight() == 1.0, "late preview uses night shading")
	fade.update(2, null, day, Weather.CLEAR, 0, false, true, true, 316, 0)
	fade.update(2, null, day, Weather.CLEAR, 0, false, true, true, 318, 0)
	_check(fade.late_weight() == 0.0, "restoring auto exits preview promptly")
	const Office = Room.OfficeArt
	_check(Office.typing_hands(0).x > Office.typing_hands(2).x
		and Office.typing_hands(0).y < Office.typing_hands(2).y, "native key beats alternate wrists")
	_check(not is_equal_approx(Office.sparkle(0, 0), Office.sparkle(0, 1))
		and not is_equal_approx(Office.sparkle(0, 0), Office.sparkle(1, 0)), "bulbs change independently")
	var atlas := load(Office.INBETWEENS) as Texture2D
	for frames in Office.REST_LINKS:
		for rect: Rect2 in frames:
			_check(Rect2(Vector2.ZERO, atlas.get_size()).encloses(rect), "sofa transition fits its atlas")


func _check_cabin() -> void:
	var room := Room.new()
	root.add_child(room)
	room.set_character(0)
	room.set_atmosphere_mode(4)
	room.show_layout(Room.Layout.ROOM, Room.Companion.BOTH, Activity.WORK)
	var night := room._compose_backdrop(Room.FULL_BACKDROP)
	var glow := night.get_pixelv(Vector2i(53, 44) * Room.BACKDROP_DENSITY)
	_check(glow.r > 0.9 and glow.g > 0.72 and glow.g > glow.b, "warm light reaches the bedside wall")
	var wall := night.get_pixelv(Vector2i(30, 28) * Room.BACKDROP_DENSITY)
	_check(glow.get_luminance() > wall.get_luminance() + 0.35, "bedside pool stays local at night")
	room._desk_lamp_overrides[0] = 0
	var unlit := room._compose_backdrop(Room.FULL_BACKDROP)
	var beam := Vector2i(102, 56) * Room.BACKDROP_DENSITY
	_check(night.get_pixelv(beam).r > unlit.get_pixelv(beam).r + 0.2,
		"manual switch removes the angled light below the desk shade")
	_check(unlit.get_pixelv(Vector2i(53, 44) * Room.BACKDROP_DENSITY) == glow,
		"desk switch leaves the bedside lamp unchanged")
	room._desk_lamp_overrides[0] = -1
	_check(room.apartment_dog.route.position.x > Room.Apartment.SOFA.position.x, "dog starts beside sofa")
	room.show_layout(Room.Layout.ROOM, Room.Companion.BOTH, Activity.VIDEO)
	room._process(4.0)
	_check(room._seat_lift() > 2.0 and not room.route.is_moving(), "seating begins after the walk")
	room._process(Room.SIT_SECONDS)
	_check(is_zero_approx(room._seat_lift()), "seating motion ends at the original anchor")
	room.show_layout(Room.Layout.STRIP, Room.Companion.BOTH, Activity.WORK)
	room.set_atmosphere_mode(2)
	room.set_weather(Room.Conditions.CLEAR)
	var desk := room._compose_backdrop(room._backdrop_key())
	room._desk_lamp_overrides[0] = 1
	var lit_desk := room._compose_backdrop(room._backdrop_key())
	var pool := Vector2i(98, 61) * Room.BACKDROP_DENSITY
	_check(lit_desk.get_pixelv(pool).g > desk.get_pixelv(pool).g + 0.12,
		"the mini lamp casts warm light on the worktop")
	_check(lit_desk.get_pixel(0, 0).a == 0 and room.apartment_view().encloses(Rect2(Room.Apartment.DESK)),
		"the camera contains the full desk and uses the original transparent backdrop edge")
	_check(room._desk_lamp_touch_rect(0).has_point(Vector2(106, 52.75)), "brass shade stays inside the mini lamp target")
	room._desk_lamp_overrides[0] = -1
	room._backdrops[Room.FULL_BACKDROP] = ImageTexture.create_from_image(desk)
	room.set_weather(Room.Conditions.HEAVY_RAIN)
	_check(not room._backdrops.has(Room.FULL_BACKDROP), "weather invalidates windowless desk")
	_check(desk.get_data() != room._compose_backdrop(room._backdrop_key()).get_data(), "rain cools the mini desk")
	_check(room.desk_lamp_on(0), "heavy rain lights the cabin desk")
	room.set_atmosphere_mode(5)
	room.show_layout(Room.Layout.ROOM, Room.Companion.BOTH, Activity.SLEEP)
	_check(not room.lights_on and not room.desk_lamp_on(0), "sleep suppresses weather lighting")
	room.show_layout(Room.Layout.ROOM, Room.Companion.BOTH, Activity.WORK)
	_check(not room.lights_on and room.desk_lamp_on(0), "late work only lights the desk")
	room._desk_lamp_overrides[0] = 0
	room.set_atmosphere_mode(0)
	room._apply_local_hour(18, 30)
	room.set_weather(Room.Conditions.CLEAR)
	_check(room.period == Atmosphere.Period.NIGHT and not room.desk_lamp_on(0), "weather retains minutes and manual override")
	room.show_layout(Room.Layout.STRIP, Room.Companion.BOTH, Activity.VIDEO)
	room.apartment_cat.route.stop()
	room.apartment_dog.route.stop()
	room._cabin_ticks = 47
	room._tick()
	_check(room.apartment_cat.glance_remaining > 0 and room.apartment_dog.glance_remaining == 0, "cat looks first")
	for step in 4:
		room._tick()
	_check(room.apartment_dog.glance_remaining > 0 and room.apartment_dog.glance_facing == 1, "dog follows toward TV")
	room.apartment_dog.route.snap_to(Vector2(217, 85))
	_check(room._scene_pet_foot(room.apartment_dog).x + 10 < Room.Apartment.TELEVISION.position.x, "dog clears TV planter")
	room.free()
