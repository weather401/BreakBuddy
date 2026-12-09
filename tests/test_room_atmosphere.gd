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


func _run() -> void:
	var expected := [Atmosphere.Period.NIGHT, Atmosphere.Period.DAWN, Atmosphere.Period.DAWN,
		Atmosphere.Period.DAY, Atmosphere.Period.DAY, Atmosphere.Period.DUSK,
		Atmosphere.Period.DUSK, Atmosphere.Period.NIGHT, Atmosphere.Period.NIGHT]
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
