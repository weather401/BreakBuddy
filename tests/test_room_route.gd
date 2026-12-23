extends SceneTree

const Route := preload("res://scripts/room_route.gd")
const Activity := preload("res://scripts/activity_tracker.gd").Activity
const ROOM := preload("res://scripts/room_art.gd")

var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, issue: String) -> void:
	if not condition:
		failures.append(issue)


func _run() -> void:
	_check_bed_transfers()
	_check_pet_entrances()
	var room := ROOM.new()
	root.add_child(room)
	_check(Route.DESK == ROOM._desk_seat(ROOM.ROOM_DESK), "the walking route ends directly in front of the monitor")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.WORK)
	_check(room._seated_display() == ROOM.Display.LAPTOP, "a resident starting in the chair uses the laptop")
	room.set_active(true)
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.VIDEO)
	_check(room._seated_display() == ROOM.Display.OFF, "both displays stay off while approaching the couch")
	_check(room.route.is_moving() and room.route.position == ROOM.Apartment.DESK_SEAT, "starts at desk")
	room.route.advance(0.02)
	_check(room.route.position.x == ROOM.Apartment.DESK_SEAT.x and room.route.position.y > ROOM.Apartment.DESK_SEAT.y, "exits through desk approach")
	room.route.advance(0.42)
	_check(room.route.position.y == ROOM.Apartment.FRONT_AISLE and room.route.position.x > ROOM.Apartment.DESK_SEAT.x, "walks on the aisle")
	var in_transit: Vector2 = room.route.position
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.DOG, Activity.SLEEP)
	_check(room.route.position == in_transit and room.companion == ROOM.Companion.DOG, "replans from current location while switching pet")
	room.route.advance(3.0)
	_check(room.route.position == ROOM.Apartment.BED_ENTRY and not room.route.is_moving(), "arrives at sleep zone")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.DOG, Activity.REST)
	_check(room.route.position == ROOM.Apartment.BED_ENTRY and not room.route.is_moving(), "same furniture does not trigger a walk")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.DOG, Activity.GAME)
	room.route.advance(0.5)
	_check(room.route.facing == 1, "walks facing the direction of travel")
	room.set_active(false)
	_check(not room.is_processing() and room.clock.is_stopped(), "hidden room pauses motion")
	room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.DOG, Activity.GAME)
	_check(room.activity == Activity.GAME and not room.route.is_moving(), "the strip preserves the action and settles the resident")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.DOG, Activity.GAME)
	_check(room.route.position == ROOM.Apartment.SOFA_ENTRY and not room.route.is_moving(),
		"returning to full room uses the relocated seat")
	_check(room._seated_display() == ROOM.Display.TELEVISION, "the television turns on at the couch")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.DOG, Activity.IDLE)
	_check(room.route.goal == ROOM.Apartment.WINDOW_STAND and room.route.is_moving()
		and not room._apartment_carrying_cup, "idle from elsewhere goes straight to the window")
	room.route.advance(4.0)
	_check(room.route.position == ROOM.Apartment.WINDOW_STAND and not room.route.is_moving()
		and room._apartment_stands_at_window() and not room._holds_window_cup(),
		"the idle pose starts at the window without a mug detour")
	_check(ROOM.ApartmentWater.SIP[0][0] != load(ROOM.ResidentArt.IDLE)
		and ROOM.ApartmentWater.SIP[1][0] != load(ROOM.ResidentArt.GIRL_POSES[Activity.IDLE]),
		"empty-handed window idle keeps the window-facing pose instead of the side coffee sprite")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.DOG, Activity.WORK)
	_check(room.route.is_moving() and not room._apartment_carrying_cup,
		"returning to the desk does not invent a mug")
	room.route.advance(4.0)
	room._sync_apartment_cup_at_desk()
	_check(room._seated_display() == ROOM.Display.LAPTOP and not room._apartment_carrying_cup,
		"the desk mug stays put until idle starts from the chair")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.DOG, Activity.IDLE)
	_check(room.route.goal == ROOM.Apartment.WINDOW_STAND and room.route.is_moving()
		and room._apartment_carrying_cup and not room._holds_window_cup(),
		"idle from the desk picks up the mug on the way to the window")
	room.route.advance(4.0)
	_check(room.route.position == ROOM.Apartment.WINDOW_STAND and not room.route.is_moving(),
		"the idle pose starts once the resident reaches the window")
	_check(room._holds_window_cup()
		and ROOM.ApartmentWater.MUGS[0] != ROOM.ApartmentWater.MUGS[1],
		"both residents have distinct mugs that move from the desk into the window pose")
	_check(ROOM.ApartmentWater.sip_lift(0.0) == 0.0
		and ROOM.ApartmentWater.sip_lift(ROOM.ApartmentWater.FIRST_SIP + 0.8) == 1.0
		and ROOM.ApartmentWater.sip_lift(ROOM.ApartmentWater.FIRST_SIP + 2.0) == 0.0,
		"the window mug raises and returns to the holding pose after a sip")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.DOG, Activity.SLEEP)
	_check(room.route.goal == ROOM.Apartment.DESK_SEAT and room.route.is_moving()
		and room._apartment_carrying_cup, "carrying a mug routes through the desk before bed")
	room.route.advance(4.0)
	room._sync_apartment_cup_at_desk()
	_check(not room._apartment_carrying_cup and room.route.goal == ROOM.Apartment.BED_ENTRY
		and room.route.is_moving(), "the mug is left on the desk before continuing to bed")
	room.route.advance(4.0)
	_check(room.route.position == ROOM.Apartment.BED_ENTRY and not room.route.is_moving()
		and not room._apartment_carrying_cup, "arrives at bed without the mug")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.DOG, Activity.WORK)
	room.route.advance(4.0)
	room._sync_apartment_cup_at_desk()
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.DOG, Activity.IDLE)
	room.route.advance(4.0)
	_check(room._holds_window_cup(), "idle from the desk restores the carried window mug")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.DOG, Activity.WORK)
	_check(room.route.is_moving() and room._apartment_carrying_cup and not room._holds_window_cup(),
		"the mug remains in hand while returning from the window")
	room.route.advance(4.0)
	room._sync_apartment_cup_at_desk()
	_check(room._seated_display() == ROOM.Display.LAPTOP and not room._apartment_carrying_cup,
		"the mug returns to the desk after the resident sits")
	_check(ROOM.Apartment.WINDOW_STAND.x > ROOM.ROOM_WINDOW.position.x
		and ROOM.Apartment.WINDOW_STAND.x < ROOM.ROOM_WINDOW.get_center().x,
		"the coffee spot remains behind the sofa in front of the large window pane")
	_check(ROOM.Apartment.SOFA.position.x > ROOM.Apartment.LAMP_CABINET.end.x
		and ROOM.Apartment.SOFA.end.x < ROOM.Apartment.TELEVISION.position.x,
		"sofa leaves the lamp cabinet and television clear")
	_check(ROOM.Apartment.is_lying_down(Activity.SLEEP, ROOM.Apartment.Pose.DEFAULT)
		and ROOM.Apartment.is_lying_down(Activity.REST, ROOM.Apartment.Pose.DEFAULT)
		and not ROOM.Apartment.is_lying_down(Activity.REST, ROOM.Apartment.Pose.BED_PHONE),
		"sleep and rest use the complete occupied bed while phone use keeps the sitting pose")
	var full_pixels := room._compose_backdrop(room.FULL_BACKDROP) as Image
	_check(full_pixels.get_size() == room.FULL_SIZE * room.BACKDROP_DENSITY and full_pixels.get_pixel(0, 0).a == 0.0, "full background retains transparency")
	_check(full_pixels.get_pixel(60 * room.BACKDROP_DENSITY, 58 * room.BACKDROP_DENSITY).a == 1.0, "desk and wall bake into the background")
	_check_resident_decor(room, full_pixels)
	_check_character_transition()
	await _check_scene_frames()
	_check_compact_furnishing_parity()
	_check_screen_programs()
	await _check_apartment_keyboard()
	await _check_pet_calls()
	await _check_apartment_pet_care()
	await _check_apartment_pair_play()
	_check_resting_pets()
	await _check_boy_snore()
	_check_nearest_petting()
	_check_pet_seeking()
	_check_settled_room_preview()
	_check_office_control_handoff()
	await _check_office_routes()
	_check_mini_pets()
	room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.DOG, Activity.VIDEO)
	var video_key: int = room._backdrop_key()
	room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.DOG, Activity.GAME)
	_check(room._backdrop_key() == video_key, "television gaming and video share the new lounge furniture")
	var video_pixels := room._compose_backdrop(video_key) as Image
	_check(video_pixels.get_size() == room.FULL_SIZE * room.BACKDROP_DENSITY and video_pixels.get_pixel(0, 0).a == 0.0, "compact background remains transparent")
	var glass_center := room._tv_point(ROOM.APARTMENT_TVS[ROOM.Layout.STRIP], Vector2(0.5, 0.5), true)
	_check(video_pixels.get_pixelv(Vector2i(glass_center * room.BACKDROP_DENSITY)).a > 0.9
		and room.apartment_view().has_point(glass_center),
		"the full television glass is inside the lounge camera")
	var left: Vector2 = room._tv_point(ROOM.Apartment.TELEVISION, Vector2.ZERO, true)
	var right: Vector2 = room._tv_point(ROOM.Apartment.TELEVISION, Vector2.RIGHT, true)
	var lower_left: Vector2 = room._tv_point(ROOM.Apartment.TELEVISION, Vector2.DOWN, true)
	var lower_right: Vector2 = room._tv_point(ROOM.Apartment.TELEVISION, Vector2.ONE, true)
	_check(left.y > right.y and lower_left.y < lower_right.y
		and lower_right.y - right.y > lower_left.y - left.y,
		"the media follows the boy's foreshortened screen facing left toward the sofa")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.VIDEO)
	room.route.advance(4.0)
	var cat_start: Vector2 = room.apartment_cat.route.goal
	var dog_start: Vector2 = room.apartment_dog.route.goal
	_check(cat_start != dog_start, "pets occupy separate spots")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.GAME, ROOM.Apartment.Pose.DESK_GAME)
	_check(room.route.goal == ROOM.Apartment.DESK_SEAT, "apartment computer gaming uses the desk")
	_check(room._seated_display() == ROOM.Display.OFF, "the laptop stays dark while the resident is walking")
	room.route.advance(4.0)
	_check(room._seated_display() == ROOM.Display.LAPTOP, "the laptop wakes after the resident sits down")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.GAME, ROOM.Apartment.Pose.BED_HANDHELD)
	_check(room.route.goal == ROOM.Apartment.BED_ENTRY and room.apartment_cat.route.goal == cat_start
		and room.apartment_dog.route.goal == dog_start, "resident actions do not redirect pets")
	room.route.advance(4.0)
	_check(room._seated_display() == ROOM.Display.OFF, "playing a handheld in bed leaves both screens off")
	room.set_active(true)
	for step in range(28):
		room._tick()
	_check(room.apartment_cat.route.is_moving() and not room.apartment_dog.route.is_moving(),
		"cat starts roaming while the dog stays put")
	for step in range(20):
		room._tick()
	_check(room.apartment_dog.route.is_moving() and room.apartment_dog.route.goal != room.apartment_cat.route.goal,
		"dog starts its own route")
	for pet in [room.apartment_cat, room.apartment_dog]:
		_check(pet.play_elapsed < 0.0, "pet does not play while walking")
		pet.route.advance(4.0)
		pet.tick(0.125)
		_check(pet.play_elapsed == 0.0, "pet starts playing on arrival at its own spot")
		pet.tick(6.0)
		_check(pet.play_elapsed < 0.0 and pet.route.is_moving(), "pet finishes playing and resumes roaming")
	room.set_active(false)
	room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.GAME, ROOM.Apartment.Pose.BED_HANDHELD)
	_check(room.apartment_pose == ROOM.Apartment.Pose.BED_HANDHELD and room.apartment_view() == ROOM.BEDROOM_VIEW
		and room.route.position == ROOM.Apartment.BED_ENTRY, "the mini strip preserves bed activities")
	room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.GAME, ROOM.Apartment.Pose.DESK_GAME)
	_check(room.apartment_view() == ROOM.BEDROOM_VIEW,
		"computer gaming selects the compact laptop")
	room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.IDLE)
	_check(room.has_window() and room.apartment_view() == ROOM.LOUNGE_VIEW,
		"mini strip idle uses the weather window")
	room.show_layout(ROOM.Layout.DUO, ROOM.Companion.BOTH, Activity.REST, ROOM.Apartment.Pose.BED_PHONE)
	_check(room.apartment_pose == ROOM.Apartment.Pose.BED_PHONE and not room.has_window(),
		"desktop character mode preserves the pose without a room window")
	_check(ROOM.Apartment.desk_frame(0) != ROOM.Apartment.desk_frame(2)
		and ROOM.Apartment.desk_frame(4) == ROOM.Apartment.desk_frame(0), "laptop typing loops through two frames")
	var apartment := ROOM.Apartment
	var paths := [apartment.DESK_SEAT, apartment.BED_ENTRY, apartment.SOFA_ENTRY, apartment.WINDOW_STAND]
	for start: Vector2 in paths:
		for end: Vector2 in paths:
			var path := Route.new()
			path.snap_to(start)
			apartment.walk_to(path, end)
			for frame in 500:
				if not path.is_moving():
					break
				path.advance(0.01)
				var step := path.position
				if start == apartment.WINDOW_STAND and end in [apartment.SOFA_ENTRY, apartment.DESK_SEAT]:
					_check(roundf(step.x) + 13 <= room._apartment_tv_area(apartment.TELEVISION).position.x,
						"window return keeps the widest walk frame clear of the console")
				var bed_footprint := Rect2(7, 74, 52, 9)
				var sofa_footprint := Rect2(184, 72, 32, 10)
				_check(not bed_footprint.has_point(step) and not sofa_footprint.has_point(step),
					"resident route clears the bed and sofa footprints")
				_check(step.y <= apartment.FRONT_AISLE and step.y >= apartment.WINDOW_STAND.y,
					"resident keeps their feet on the floor")
			_check(path.position == end, "route settles at its destination")
	for stop: Vector2 in ROOM.ApartmentPet.CAT_STOPS + ROOM.ApartmentPet.DOG_STOPS:
		_check(stop.y >= apartment.BED.end.y and stop.y <= ROOM.FULL_SIZE.y - 3,
			"pet stops stay in the floor lane beyond the beds and furniture")
	for failure in failures:
		push_error(failure)
	print("Room route: ", "PASS" if failures.is_empty() else "FAIL")
	quit(0 if failures.is_empty() else 1)


func _check_pet_entrances() -> void:
	for layout in [ROOM.Layout.ROOM, ROOM.Layout.STRIP]:
		var room := ROOM.new()
		root.add_child(room)
		room.show_layout(layout, ROOM.Companion.CAT, Activity.WORK)
		room.set_active(true)
		var cat := room.apartment_cat
		var dog := room.apartment_dog
		var presence = ROOM.ApartmentPet.Presence
		var cat_start := cat.route.position
		cat.play_elapsed = 0.4
		room.show_layout(layout, ROOM.Companion.BOTH, Activity.WORK)
		var floor_end := float(ROOM.FULL_SIZE.x)
		_check(dog.presence == presence.ENTERING and dog.route.is_moving()
			and room._scene_pet_foot(dog).x > floor_end and cat.presence == presence.PRESENT
			and cat.route.position == cat_start and cat.play_elapsed == 0.4,
			"the new dog starts outside the visible floor while the resident cat keeps playing")
		room._process(4.0)
		_check(dog.presence == presence.PRESENT and room._scene_pet_foot(dog).x < floor_end,
			"the dog walks onto the floor and becomes interactive")
		room.show_layout(layout, ROOM.Companion.DOG, Activity.WORK)
		_check(cat.presence == presence.LEAVING and cat.route.position == cat_start and cat.route.is_moving(),
			"the cat begins leaving from its current position")
		room._process(0.15)
		var reversing_at := cat.route.position
		room.show_layout(layout, ROOM.Companion.BOTH, Activity.WORK)
		_check(cat.presence == presence.ENTERING and cat.route.position == reversing_at,
			"changing the selection during departure turns the same pet around in place")
		room._process(4.0)
		_check(cat.presence == presence.PRESENT and not cat.route.is_moving(),
			"the returning cat reaches its stop")
		room.show_layout(layout, ROOM.Companion.DOG, Activity.WORK)
		room.show_layout(layout, ROOM.Companion.BOTH, Activity.WORK)
		_check(cat.presence == presence.PRESENT,
			"reversing before the first step completes immediately at a valid stop")
		room.show_layout(layout, ROOM.Companion.DOG, Activity.WORK)
		room._process(4.0)
		_check(cat.presence == presence.HIDDEN and not cat.route.is_moving()
			and dog.presence == presence.PRESENT and not room.is_processing(),
			"the cat disappears only after its exit and does not keep the room processing frames")
		room.set_active(false)
		room.queue_free()


func _check_compact_furnishing_parity() -> void:
	var room := ROOM.new()
	root.add_child(room)
	for character in 2:
		room.set_character(character)
		room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.WORK)
		var work := room._compose_backdrop(room._backdrop_key())
		var desk: Rect2i = ROOM.APARTMENT_DESKS[ROOM.Layout.STRIP]
		for prop in [ROOM.APARTMENT_DESK_BOOKS, ROOM.APARTMENT_DESK_LAMP]:
			var area := room._backdrop_rect(ROOM._apartment_desk_rect(desk, prop))
			_check(not work.get_region(area).is_invisible(), "the shared desk props are baked into the strip")
		room.desk_sip = 0.82
		room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.WORK)
		_check(room.desk_sip == 0.82, "reframing keeps the desk sip in progress")
		room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.WORK)
		room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.IDLE)
		_check(room._holds_window_cup(), "strip desk departure picks up the same mug")
		room._window_cup_seconds = 9.7
		room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.IDLE)
		_check(room._holds_window_cup() and room._window_cup_seconds == 9.7, "window sip survives layout change")
		room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.VIDEO)
		var lounge := room.apartment_view()
		_check(room.has_window() and room._window_masks.has(ROOM.FULL_BACKDROP), "weather visible behind the sofa")
		room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.IDLE)
		_check(room.apartment_view() == lounge and lounge.encloses(Rect2(ROOM.ROOM_WINDOW))
			and lounge.encloses(Rect2(ROOM.Apartment.SOFA)) and lounge.encloses(Rect2(ROOM.Apartment.TELEVISION)),
			"the lounge and lookout share full-room geometry")
		_check(not room._holds_window_cup(), "leaving the sofa keeps hands empty")
		for pose in range(1, ROOM.Apartment.ACTION_STATES.size() + 1):
			var action: int = ROOM.Apartment.ACTION_STATES[pose - 1]
			room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, action, pose, true)
			var anchor := room.route.position
			var furnishing := room._activity_furnishing()
			room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, action, pose)
			_check(room.apartment_pose == pose and room.route.position == anchor and
				room._activity_furnishing() == furnishing, "strip preserves apartment pose and furniture")
	var work_keys: Array[int] = []
	for mode in [ROOM.Layout.STRIP, ROOM.Layout.DUO]:
		var size := (ROOM.FULL_SIZE if mode == ROOM.Layout.STRIP else ROOM.layout_size(mode)) * ROOM.BACKDROP_DENSITY
		room.show_layout(mode, ROOM.Companion.BOTH, Activity.WORK)
		var key := room._backdrop_key()
		work_keys.append(key)
		room.set_character(ROOM.ResidentArt.Character.BOY)
		var boy_desk := room._compose_backdrop(key)
		room.set_character(ROOM.ResidentArt.Character.GIRL)
		var girl_desk := room._compose_backdrop(key)
		var desk: Rect2i = ROOM.APARTMENT_DESKS[mode]
		var plant_region := Rect2i(Vector2i(desk.end.x + 3, desk.end.y - 17),
			Vector2i(11, 17))
		plant_region = Rect2i(plant_region.position * ROOM.BACKDROP_DENSITY,
			plant_region.size * ROOM.BACKDROP_DENSITY)
		_check(boy_desk.get_size() == size and girl_desk.get_size() == size
			and boy_desk.get_region(plant_region).get_data() != girl_desk.get_region(plant_region).get_data(),
			"both compact sizes have the corresponding room's desk plant")
		room.show_layout(mode, ROOM.Companion.BOTH, Activity.VIDEO)
		var tv_frame := room._compose_backdrop(room._backdrop_key())
		var glass := room._tv_point(ROOM.APARTMENT_TVS[mode], Vector2(0.5, 0.5), true)
		_check(room._current_screen_program() == ROOM.ScreenProgram.FILM and (
			tv_frame.get_pixelv(Vector2i(glass * ROOM.BACKDROP_DENSITY)).a > 0.9),
			"both compact sizes display the apartment television and run its film frames")
		room.set_weather(ROOM.Conditions.LIGHT_RAIN)
		room.show_layout(mode, ROOM.Companion.BOTH, Activity.IDLE)
		var window_key := room._backdrop_key()
		room._compose_backdrop(window_key)
		_check(room.has_window() and room._window_masks.has(window_key),
			"both compact sizes reuse the apartment's animated window")
	_check(work_keys[0] != work_keys[1], "the compact backdrops use separate cache keys")
	room.queue_free()


func _check_apartment_pair_play() -> void:
	var room := ROOM.new()
	root.add_child(room)
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.WORK)
	var play := room.apartment_pet_play
	var cat := room.apartment_cat
	var dog := room.apartment_dog
	cat.route.snap_to(Vector2(198, ROOM.ApartmentPet.CAT_AISLE))
	dog.route.snap_to(Vector2(224, ROOM.ApartmentPet.DOG_AISLE))
	cat._stop = ROOM.ApartmentPet.CAT_STOPS.size() - 2
	play.tick_interval(ROOM.ApartmentPetPlay.FIRST_WAIT)
	_check(not play.active(), "cats and dogs leave meal stops uninterrupted")
	cat._stop = 0
	play.tick_interval(0.125)
	_check(play.phase == ROOM.ApartmentPetPlay.Phase.APPROACHING,
		"nearby awake pets meet after the play interval")
	cat.route.advance(2.0)
	dog.route.advance(2.0)
	play.advance(0.0)
	var dog_start := dog.route.position
	var cat_start := cat.route.position
	play.advance(1.65)
	_check(cat.route.position != cat_start and dog.route.position == dog_start,
		"the cat dodges before the dog pounces")
	room.queue_redraw()
	await process_frame
	await process_frame
	play.advance(0.8)
	_check(dog.route.position != dog_start and (
		minf(cat.route.position.x, dog.route.position.x) > ROOM.ApartmentPet.WATER_BOWL.x + 8.0),
		"the delayed pounce stays clear of the bowls")
	play.advance(ROOM.ApartmentPetPlay.LENGTH)
	_check(not play.active() and play.remaining > 0.0
		and cat.route.goal == ROOM.ApartmentPet.CAT_STOPS[0]
		and dog.route.goal == ROOM.ApartmentPet.DOG_STOPS[0],
		"after playing the pets resume their own routes and wait before playing again")
	cat.route.snap_to(cat_start)
	dog.route.snap_to(dog_start)
	play.tick_interval(play.remaining)
	_check(play.active(), "the pair can start a later round")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.WORK)
	_check(not play.active(), "a companion change immediately releases the pair")
	room.queue_free()


func _check_resident_decor(room: ROOM, original: Image) -> void:
	var full_key := ROOM.FULL_BACKDROP
	var scale := ROOM.BACKDROP_DENSITY
	var desk_art := Rect2i(66 * scale, 19 * scale, 55 * scale, 23 * scale)
	var bed_art := Rect2i(24 * scale, 31 * scale, 15 * scale, 17 * scale)
	var rug := Rect2i(108 * scale, 76 * scale, 66 * scale, 10 * scale)
	room._backdrops[full_key] = ImageTexture.new()
	room._backdrops[Activity.WORK] = ImageTexture.new()
	var old_screen := room._tv_corners(ROOM.Apartment.TELEVISION, true)
	room.set_character(ROOM.ResidentArt.Character.GIRL)
	_check(room._backdrops.is_empty(), "changing the girl invalidates both full and compact furnishings")
	_check(room._tv_corners(ROOM.Apartment.TELEVISION, true) == old_screen,
		"both apartment televisions use the same position and screen projection")
	var changed := room._compose_backdrop(full_key)
	_check(changed.get_region(desk_art).get_data() != original.get_region(desk_art).get_data()
		and changed.get_region(bed_art).get_data() != original.get_region(bed_art).get_data(),
		"selecting the girl changes both framed artwork regions")
	_check(changed.get_region(rug).get_data() != original.get_region(rug).get_data(),
		"selecting the girl changes the rug on the cached apartment floor")
	for rect: Rect2i in [ROOM.Apartment.DESK, ROOM.Apartment.TELEVISION, ROOM.ROOM_WINDOW,
			Rect2i(14, 9, 43, 16), Rect2i(42, 27, 20, 15), Rect2i(126, 30, 35, 48)]:
		var region := Rect2i(rect.position * scale, rect.size * scale)
		_check(changed.get_region(region).get_data() != original.get_region(region).get_data(),
			"girl decor changes the expected furniture region %s" % rect)
	room._backdrops[full_key] = ImageTexture.new()
	room.set_character(ROOM.ResidentArt.Character.BOY)
	_check(not room._backdrops.has(full_key)
		and room._compose_backdrop(full_key).get_data() == original.get_data(),
		"switching back restores the original wall art and rug")

func _check_screen_programs() -> void:
	var room := ROOM.new()
	root.add_child(room)
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.WORK)
	room._tick_screen_program(0.1)
	var first_work := room._desk_media()
	room._tick_screen_program(ROOM.SCREEN_ROTATION_SECONDS)
	var next_work := room._desk_media()
	_check(next_work != first_work, "long desk sessions cycle the screen artwork")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.VIDEO)
	room._tick_screen_program(0.1)
	_check(room._screen_program == ROOM.ScreenProgram.OFF, "screen content stays dark while walking")
	room.route.advance(5.0)
	room._tick_screen_program(0.1)
	var first_film := room.film.frame(0.0).get_data()
	var working_frame := room.film._animation_frame()
	room.film.advance(0.7)
	_check(room.film._animation_frame() == working_frame
		and working_frame.get_data() == room.film.frame(room.film.elapsed).get_data(),
		"the reused television frame matches a fresh frame at the same time")
	room._tick_screen_program(ROOM.SCREEN_ROTATION_SECONDS)
	_check(room.film.frame(0.0).get_data() != first_film, "television sessions rotate through distinct programs")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.WORK)
	room._tick_screen_program(0.1)
	_check(room.film._background == null and room.film._working_frame == null and room.film._texture == null,
		"the television releases its pixel buffers when the screen turns off")
	room.route.advance(5.0)
	room._tick_screen_program(0.1)
	_check(room._desk_media() != next_work, "returning to the computer starts with a different workspace")
	_check_apartment_character_screens(room)
	room.queue_free()


func _check_apartment_character_screens(room: ROOM) -> void:
	var boy := ROOM.ResidentArt.Character.BOY
	var girl := ROOM.ResidentArt.Character.GIRL
	for index in ROOM.WORK_PROGRAMS.size():
		room._screen_choices[ROOM.ScreenProgram.WORK] = index
		room.set_character(boy)
		var workspace := room._desk_media()
		room.set_character(girl)
		_check(room._desk_media() != workspace, "each girl workspace uses its own screen artwork")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.GAME, ROOM.Apartment.Pose.DESK_GAME)
	for index in ROOM.GAME_PROGRAMS.size():
		room._screen_choices[ROOM.ScreenProgram.GAME] = index
		room.set_character(boy)
		var game := room._desk_media()
		room.set_character(girl)
		_check(room._desk_media() != game, "each girl game uses its own screen artwork")
		room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.GAME)
		_check(room._tv_media() != game, "the girl television also uses its own game artwork")
		room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.GAME, ROOM.Apartment.Pose.DESK_GAME)
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.VIDEO)
	for index in ROOM.Film.PROGRAMS.size():
		room._screen_choices[ROOM.ScreenProgram.FILM] = index
		room.set_character(boy)
		room._tv_media()
		var original := room.film.frame(0.0).get_data()
		room.set_character(girl)
		room._tv_media()
		var first_frame := room.film.frame(0.0).get_data()
		_check(first_frame != original, "switching character swaps the television program at the same index")
		_check(room.film.frame(1.3).get_data() != first_frame, "each girl television program animates")


func _check_character_transition() -> void:
	var room := ROOM.new()
	root.add_child(room)
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.WORK)
	room.set_active(true)
	room._apply_local_hour(20)
	var boy := ROOM.ResidentArt.Character.BOY
	var girl := ROOM.ResidentArt.Character.GIRL
	room.set_character(girl, true)
	var tween := room._character_transition
	tween.custom_step(0.06)
	_check(room.resident.character == boy and room.self_modulate.a < 1.0,
		"the old room fades before the character and furniture change")
	tween.custom_step(0.09)
	_check(room.resident.character == girl and room.self_modulate.a < 0.1,
		"the new room appears near the fade midpoint")
	tween.custom_step(0.30)
	_check(room._character_transition == null and is_equal_approx(room.self_modulate.a, 1.0)
		and room.lights_on and room.route.position == ROOM.Apartment.DESK_SEAT
		and room._seated_display() == ROOM.Display.LAPTOP and room.activity == Activity.WORK,
		"the transition restores opacity and seats the girl at her laptop without changing lighting or activity")
	room.set_character(boy, true)
	room._character_transition.custom_step(0.05)
	room.set_character(girl, true)
	room._character_transition.custom_step(0.35)
	_check(room.resident.character == girl and is_equal_approx(room.self_modulate.a, 1.0),
		"quickly reversing character selection recovers the last requested room")
	room.set_character(boy, true)
	room.set_active(false)
	_check(room.resident.character == boy and is_equal_approx(room.self_modulate.a, 1.0),
		"hiding the room applies the pending character immediately")
	room.queue_free()


func _check_scene_frames() -> void:
	var room := ROOM.new()
	root.add_child(room)
	_check(ROOM.Themes.TITLES.size() == 2 and ROOM.LAYOUT_TITLES.size() == 3,
		"two room scenes and three display modes remain")
	for character in ROOM.ResidentArt.CHARACTER_TITLES.size():
		room.set_theme(ROOM.Themes.Style.APARTMENT)
		room.set_character(character)
		room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.IDLE)
		room.route.snap_to(room.route.goal)
		room._window_cup_seconds = ROOM.ApartmentWater.FIRST_SIP + 0.8
		await process_frame
		await process_frame
		for style in ROOM.Themes.TITLES.size():
			room.set_theme(style)
			for layout in ROOM.LAYOUT_TITLES.size():
				room.set_work_music(true)
				room.show_layout(layout, ROOM.Companion.BOTH, Activity.WORK)
				room.route.snap_to(room.route.goal)
				await process_frame
				room.set_work_music(false)
				room.show_layout(layout, ROOM.Companion.BOTH, Activity.GAME)
				room.route.snap_to(room.route.goal)
				await process_frame
	room.queue_free()


func _check_apartment_keyboard() -> void:
	var room := ROOM.new()
	root.add_child(room)
	var counter := [20]
	var mouse_counter := [300]
	room._keyboard_counter = func() -> int: return counter[0]
	room._mouse_counter = func() -> int: return mouse_counter[0]
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.WORK)
	room.set_action_sounds(true)
	room.set_active(true)
	room._poll_apartment_input()
	_check(room._input_polling and room._output_keep.playing
		and not room._key_voice.playing
		and not room._desk_is_typing()
		and not room._apartment_using_mouse(), "old input is ignored when sitting at the desk")
	room._last_input_at = Time.get_ticks_msec() - 2100
	room._poll_apartment_input()
	_check(is_equal_approx(room._desk_input_timer.wait_time, ROOM.INPUT_IDLE_INTERVAL), "idle counters slow down")
	mouse_counter[0] += 1
	room._poll_apartment_input()
	_check(is_equal_approx(room._desk_input_timer.wait_time, ROOM.INPUT_ACTIVE_INTERVAL), "motion restores fast sampling")
	_check(room._apartment_using_mouse() and not room._key_voice.playing
		and room._click_voices[0].stream == null,
		"moving the pointer selects the reach pose without a key or click sound")
	for character in [ROOM.ResidentArt.Character.BOY, ROOM.ResidentArt.Character.GIRL]:
		_check(ROOM.Apartment.desk_input_frame(0, character, true)
			!= ROOM.Apartment.desk_input_frame(0, character, false), "both residents have a mouse pose")
		_check(ROOM.Apartment.desk_input_frame(0, character, true, true)
			!= ROOM.Apartment.desk_input_frame(0, character, false, true)
			and ROOM.Apartment.desk_input_frame(0, character, true, true)
			!= ROOM.Apartment.desk_input_frame(0, character, true),
			"both residents retain the mouse pose when wearing the new headphones")
		var girl: bool = character == ROOM.ResidentArt.Character.GIRL
		var laptop_texture := load(ROOM.Apartment.GIRL_LAPTOP if girl else ROOM.Apartment.BOY_LAPTOP) as Texture2D
		var laptop_crop := ROOM._apartment_laptop_source(laptop_texture, girl)
		_check(laptop_texture.get_width() <= 512 and Rect2(Vector2.ZERO, laptop_texture.get_size()).encloses(laptop_crop),
			"the smaller laptop texture keeps the entire artwork crop inside the imported image")
		var columns := ROOM._desk_hand_columns(girl, false)
		var stroke := Vector2(0.8, 1.45)
		var left := ROOM._desk_hand_offset(30.0 if girl else 40.0, columns, stroke)
		var right := ROOM._desk_hand_offset(118.0 if girl else 90.0, columns, stroke)
		var torso := ROOM._desk_hand_offset(68, columns, stroke)
		_check(left.y > 0.5 and right.y > 0.8 and torso.is_zero_approx(),
			"both keyboard palms move while the torso stays fixed")
		room.set_character(character)
		for mode in [ROOM.Layout.ROOM, ROOM.Layout.STRIP, ROOM.Layout.DUO]:
			var desk: Rect2i = ROOM.APARTMENT_DESKS[mode]
			var laptop := ROOM._apartment_laptop_area(desk, girl)
			var screen := ROOM.apartment_laptop_screen(mode, girl)
			_check(laptop.grow(-0.2).encloses(screen) and screen.end.y < laptop.get_center().y + 1.8,
				"the lit panel follows the laptop while leaving the keyboard and housing visible")
			var seat := ROOM._apartment_desk_seat(desk)
			_check(absf(seat.x - screen.get_center().x) < 0.2,
				"the chair faces the middle of the laptop in every layout")
			var factor := float(desk.size.y) / ROOM.Apartment.DESK.size.y
			var leftmost_mouse := room._apartment_mouse_rect(desk, Vector2(-0.22, 0.2))
			var laptop_right := laptop.end.x
			_check(leftmost_mouse.position.x > laptop_right + 0.4, "the mouse stays beside the laptop at every position")
			var resting_mouse := room._apartment_mouse_rect(desk, Vector2.ZERO)
			var clicked := room._apartment_mouse_rect(desk, Vector2(0.22, 0.68))
			for mouse in [resting_mouse, clicked]:
				var motion := room._mouse_hand_motion(seat, factor, mouse)
				var wrist := seat + (room._mouse_wrist() + motion) * factor
				_check(mouse.has_point(wrist) and motion.x < 3.6 and absf(motion.y) < 0.7,
					"the hand grips the mouse with a short reach in every layout")
			var pad := ROOM.mouse_pad_for(resting_mouse, ROOM.APARTMENT_MOUSE_PAD_SCALE)
			_check(pad.position.x > laptop_right and pad.get_center().is_equal_approx(resting_mouse.get_center())
				and pad.encloses(clicked),
				"the mouse rests at the pad center and stays on the pad during a click")
	room.set_character(ROOM.ResidentArt.Character.BOY)
	counter[0] += 1
	room._poll_apartment_input()
	_check(room._key_voice.stream in ROOM.KEY_SOUNDS and room._key_voice.playing
		and room._pending_keystrokes == 0
		and room._desk_is_typing() and not room._apartment_using_mouse(),
		"a single press starts one click and the typing animation")
	room._key_until = Time.get_ticks_msec() - 1
	room._poll_apartment_input()
	_check(not room._desk_is_typing() and room._key_until == 0, "typing settles without new keystrokes")
	var preceding_key := room._key_voice.stream
	var preceding_stroke := room._desk_input_beat
	room._next_keystroke_at = Time.get_ticks_msec() + ROOM.KEY_CLICK_INTERVAL_MS
	counter[0] += 2
	room._poll_apartment_input()
	_check(room._desk_input_beat != preceding_stroke, "batched key presses still alternate the leading hand")
	_check(room._pending_keystrokes == 2,
		"batched presses wait for the previous click's interval")
	room._next_keystroke_at = 0
	room._poll_apartment_input()
	_check(room._key_voice.playing and room._pending_keystrokes == 1 and room._key_voice.stream != preceding_key,
		"one queued press plays when the interval has elapsed")
	room._poll_apartment_input()
	_check(room._pending_keystrokes == 1,
		"the next input poll does not start a second click during the interval")
	room._next_keystroke_at = 0
	room._poll_apartment_input()
	_check(room._key_voice.playing and room._pending_keystrokes == 0
		and room._key_voice.stream in ROOM.KEY_SOUNDS,
		"the second click stays in the felt key bank")
	room._next_keystroke_at = 0
	room._poll_apartment_input()
	_check(room._next_keystroke_at == 0, "an unchanged counter does not start another click")
	counter[0] += 50
	room._poll_apartment_input()
	_check(room._pending_keystrokes == 1, "an input burst cannot build up a long playback queue")
	room._key_until = 0
	room._next_keystroke_at = 0
	room._poll_apartment_input()
	_check(room._pending_keystrokes == 0 and room._next_keystroke_at == 0, "stale keystrokes expire silently")
	var clicks := [5]
	room._mouse_down_counter = func() -> int: return clicks[0]
	room._snapshot_input()
	clicks[0] += 1
	room._poll_apartment_input()
	_check(room._click_voices[0].stream == ROOM.MOUSE_SOUNDS[0] and room._click_voices[0].playing
		and room._apartment_using_mouse(), "a mouse press selects the reach pose and plays a click")
	mouse_counter[0] += 3
	room._poll_apartment_input()
	_check(not room._click_voices[1].playing, "pointer movement does not add another click")
	clicks[0] += 2
	room._poll_apartment_input()
	_check(room._click_voices[1].playing and room._click_voices[2].playing,
		"two mouse presses in one sample both play")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.VIDEO)
	_check(not room._input_polling and not room._key_voice.playing
		and not room._click_voices.any(func(voice): return voice.playing),
		"leaving the apartment desk stops keyboard and click sounds and input polling")
	clicks[0] += 1
	room._poll_apartment_input()
	_check(not room._click_voices.any(func(voice): return voice.playing),
		"mouse clicks away from the desk stay silent, same as keystrokes")
	counter[0] += 4
	mouse_counter[0] += 4
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.WORK)
	room.route.advance(5.0)
	room._update_animation_processing()
	room._poll_apartment_input()
	_check(not room._key_voice.playing
		and not room._click_voices.any(func(voice): return voice.playing)
		and not room._apartment_using_mouse(),
		"returning to the apartment desk discards old input and clicks made while away")
	room.set_active(false)
	_check(not room._input_polling, "hidden apartment stops reading input")
	room.set_active(true)
	room.set_action_sounds(false)
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.GAME, ROOM.Apartment.Pose.DESK_GAME)
	counter[0] += 1
	mouse_counter[0] += 1
	clicks[0] += 1
	room._poll_apartment_input()
	_check(room._apartment_using_mouse() and room._desk_is_typing() and not room._output_keep.playing
		and not room._key_voice.playing
		and not room._click_voices.any(func(voice): return voice.playing),
		"muted desktop gaming still uses the mouse while pressing a key or button")
	room.set_desk_audio_profile(2)
	room.set_action_sounds(true)
	counter[0] += 1
	clicks[0] += 1
	room._poll_apartment_input()
	var desk_gain := linear_to_db(room.sound_level(ROOM.SoundChannel.DESK) / 100.0)
	var fixed_keyboard := room._key_voice.playing and room._key_voice.stream in ROOM.KEY_SOUNDS and (
		is_equal_approx(room._key_voice.volume_db, ROOM.KEY_VOLUME_DB + desk_gain))
	var quiet_mouse := room._click_voices.any(func(voice):
		return voice.playing and voice.stream == ROOM.MOUSE_SOUNDS_QUIET[0] and (
			is_equal_approx(voice.volume_db, ROOM.MOUSE_VOLUME_DB - ROOM.QUIET_DESK_REDUCTION_DB + desk_gain)))
	_check(fixed_keyboard and quiet_mouse,
		"the quiet mouse profile leaves keyboard timbre and gain fixed")
	room.set_sound_level(ROOM.SoundChannel.DESK, 50)
	_check(room._key_voice.playing and is_equal_approx(room._key_voice.volume_db,
		ROOM.KEY_VOLUME_DB + linear_to_db(0.5)), "the desk slider still adjusts keyboard volume")
	room.set_sound_level(ROOM.SoundChannel.DESK, 0)
	counter[0] += 1
	clicks[0] += 1
	room._poll_apartment_input()
	_check(room._desk_is_typing() and room._input_polling and not room._output_keep.playing
		and not room._key_voice.playing
		and not room._click_voices.any(func(voice): return voice.playing),
		"muting the desk channel preserves input animation")
	room.set_sound_level(ROOM.SoundChannel.PET, 40)
	room.preview_pet_call()
	_check(room._pet_voice.playing and is_equal_approx(room._pet_voice.volume_db, -4.0 + linear_to_db(0.4)),
		"the pet channel plays at its own volume while desk sound is muted")
	room.set_sound_level(ROOM.SoundChannel.PET, 0)
	room.preview_pet_call()
	_check(not room._pet_voice.playing, "the pet volume can stop a current call and prevent later calls")
	room.queue_free()
	await create_timer(0.25).timeout


func _check_pet_calls() -> void:
	var room := ROOM.new()
	root.add_child(room)
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.WORK)
	room.set_action_sounds(true)
	room.set_active(true)
	_check(room.pet_frequency == ROOM.PetFrequency.NORMAL, "normal pet frequency by default")
	for kind in [Activity.WORK, Activity.VIDEO, Activity.GAME, Activity.MUSIC, Activity.IDLE]:
		room.activity = kind
		var extra := 120 if kind == Activity.WORK else (0 if kind == Activity.IDLE else 60)
		for level in [ROOM.PetFrequency.OCCASIONAL, ROOM.PetFrequency.NORMAL, ROOM.PetFrequency.ACTIVE]:
			room.pet_frequency = level
			var factor: float = [0.0, 2.0, 1.0, 0.5][level]
			for base in [60, 180]:
				room._pet_idle_interval = float(base)
				room._pet_call_progress = 0.0
				room._pet_voice.stop()
				var ticks := roundi((base + extra) * factor / room.clock.wait_time)
				for tick in range(ticks - 1):
					room._cue_pet_voice()
				_check(not room._pet_voice.playing, "no early pet call")
				room._cue_pet_voice()
				_check(room._pet_voice.playing and room._pet_call_progress == 0.0,
					"natural call at interval boundary %d/%d/%d" % [kind, level, base])
	room._pet_voice.stop()
	room._pet_call_progress = 0.5
	room.pet_frequency = ROOM.PetFrequency.OFF
	room._cue_pet_voice()
	_check(not room._pet_voice.playing and room._pet_call_progress == 0.5, "off pauses natural calls")
	room._play_pet_call(false)
	_check(room._pet_voice.playing and room._pet_call_progress == 0.5, "petting preserves natural progress")
	room._pet_voice.stop()
	room.pet_frequency = ROOM.PetFrequency.NORMAL
	for kind in [Activity.REST, Activity.SLEEP]:
		room.activity = kind
		room._cue_pet_voice()
		_check(not room._pet_voice.playing and room._pet_call_progress == 0.5, "rest pauses calls")
	room.activity = Activity.WORK
	room.companion = ROOM.Companion.BOTH
	room._pet_call_dog = false
	room._pet_call_variants = [0, 0]
	for stream in [ROOM.DOG_BARK, ROOM.CAT_MEOW, ROOM.DOG_YAP, ROOM.CAT_MEW]:
		room._pet_voice.stop()
		room._pet_call_progress = 1.0
		room._cue_pet_voice()
		_check(room._pet_voice.playing and room._pet_voice.stream == stream, "species and sounds alternate")
	room.set_action_sounds(false)
	room.preview_pet_call()
	_check(not room._pet_voice.playing, "muting also prevents preview audio")
	room.queue_free()
	await create_timer(0.25).timeout


func _check_apartment_pet_care() -> void:
	var room := ROOM.new()
	root.add_child(room)
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.WORK)
	var pets := [room.apartment_cat, room.apartment_dog]
	var meals := ROOM.ApartmentPet.Meal
	for dog in 2:
		var pet: ROOM.ApartmentPet = pets[dog]
		for _stop in 5:
			pet.tick(10.0)
			_check(pet.current_meal() == meals.NONE, "food and water wait until the pet arrives")
			pet.route.advance(5.0)
		_check(pet.current_meal() == (meals.WATER if dog else meals.FOOD),
			"apartment pets reach separate bowls first")
		_check_meal_contact(pet)
		pet.tick(4.0)
		pet.route.advance(5.0)
		_check(pet.current_meal() == (meals.FOOD if dog else meals.WATER),
			"apartment pets visit their other bowl")
		_check_meal_contact(pet)
	await process_frame
	room.set_active(true)
	var nearest: ROOM.ApartmentPet = room.apartment_cat if room.route.position.distance_squared_to(room.apartment_cat.route.position) \
		<= room.route.position.distance_squared_to(room.apartment_dog.route.position) else room.apartment_dog
	room.pet_apartment_companion()
	_check(room._pet_visit == nearest and not nearest.route.is_moving() and room.route.goal == room._petting_target
		and absf(room._petting_target.x - nearest.route.position.x) == ROOM.PETTING_GAP,
		"resident walks to the nearest pet and the pet holds its spot")
	room.route.advance(5.0)
	await process_frame
	_check(room._seated_display() == ROOM.Display.LAPTOP
		and room._current_screen_program() == ROOM.ScreenProgram.WORK and not room._at_typing_desk(),
		"petting preserves the display without continuing keyboard input")
	for step in range(32):
		room._tick_pet_visit()
	_check(room._pet_visit == null and room.route.goal == ROOM.Apartment.DESK_SEAT
		and room._seated_display() == ROOM.Display.LAPTOP,
		"the original laptop session remains lit on the way back to the desk")
	room.pet_apartment_companion()
	_check(room._pet_visit == nearest, "a repeat visit picks the pet nearest the resident")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.DOG, Activity.VIDEO)
	_check(room._pet_visit == null and not room.apartment_dog.visiting
		and room.route.goal == ROOM.Apartment.SOFA_ENTRY, "changing the action gives control back to the resident")
	room.queue_free()


func _check_boy_snore() -> void:
	var room := ROOM.new()
	root.add_child(room)
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.REST)
	room.set_active(true)
	room.clock.stop()
	room.set_action_sounds(true)
	_check(room._snore_wait < 0.0, "resting awake does not schedule snoring")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.SLEEP)
	room.route.advance(10.0)
	room._snore_wait = 0.125
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.SLEEP)
	_check(is_equal_approx(room._snore_wait, 0.125), "refreshing the same sleep session does not reroll the snore")
	room._tick_snore(0.125)
	_check(room._snore_voice.playing and room._snore_wait < 0.0,
		"an eligible snore starts once and consumes its countdown")
	await create_timer(0.12).timeout
	room.set_action_sounds(false)
	room.set_action_sounds(true)
	room._tick_snore(1.0)
	_check(not room._snore_voice.playing, "turning sound back on does not replay a spent snore")
	room._snore_wait = 0.125
	room.set_character(ROOM.ResidentArt.Character.GIRL)
	_check(room._snore_wait < 0.0, "switching to the girl cancels later snoring")
	room.set_character(ROOM.ResidentArt.Character.BOY)
	room._snore_wait = 0.125
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.IDLE)
	_check(room._snore_wait < 0.0, "waking cancels later snoring")
	room.set_active(false)
	room.free()


func _check_resting_pets() -> void:
	var room := ROOM.new()
	root.add_child(room)
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.WORK)
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.REST)
	_check(not room.apartment_cat.is_sleeping(), "pets stay awake while the resident walks to bed")
	room.route.advance(5.0)
	room._tick()
	_check(not room.apartment_cat.is_sleeping(), "pets wait until the resident has tucked in")
	room._process(2.0)
	room._tick()
	var cat_goal := room.apartment_cat.route.goal
	var dog_goal := room.apartment_dog.route.goal
	_check(room.apartment_cat.is_sleeping() and room.apartment_dog.is_sleeping()
		and cat_goal in ROOM.PET_NAP_SPOTS[0] and dog_goal in ROOM.PET_NAP_SPOTS[1] and cat_goal != dog_goal,
		"both pets select separate floor or mattress spots once the resident settles")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.SLEEP)
	room._tick()
	_check(room.apartment_cat.route.goal == cat_goal and room.apartment_dog.route.goal == dog_goal,
		"continuing from rest to sleep keeps both pets on their chosen routes")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.WORK)
	_check(not room.apartment_cat.is_sleeping() and not room.apartment_dog.is_sleeping(),
		"both pets wake up and resume their routines when the resident leaves bed")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.REST)
	room.route.advance(5.0)
	room._tick()
	room.set_active(true)
	var napping: ROOM.ApartmentPet = room.apartment_cat if room.apartment_cat.is_sleeping() else room.apartment_dog
	_check(room._resident_resting() and napping.is_sleeping(),
		"resting again leaves at least one pet asleep for menu petting")
	_check(room.pet_apartment_companion() and room._pet_visit != null and room.route.is_moving()
		and not room._pet_visit.is_sleeping(),
		"menu petting wakes a companion and starts a walk even while resting")
	var visiting: ROOM.ApartmentPet = room._pet_visit
	room.route.advance(5.0)
	room._tick()
	_check(room._pet_visit == visiting and not visiting.is_sleeping(),
		"pets stay awake for the petting pose instead of being put back to sleep")
	for step in range(32):
		room._tick_pet_visit()
	_check(room._pet_visit == null and room.route.goal == ROOM.Apartment.anchor_for(Activity.REST, ROOM.Apartment.Pose.DEFAULT),
		"after a rest-time visit the resident returns to bed")
	for species in range(2):
		var pet := ROOM.ApartmentPet.new(species == 1)
		var spot: Vector2 = ROOM.PET_NAP_SPOTS[species][1]
		pet.set_asleep(true, spot, ROOM.PET_BED_LANDINGS[species])
		pet.route.advance(pet.route.position.distance_to(pet._bed_takeoff) / pet.route.WALK_SPEED + 0.10)
		_check(pet.bed_jump_lift() > 2.0, "the pet gets airborne between the floor and the mattress")
		pet.route.advance(3.0)
		_check(pet.route.position == spot and Rect2(18, 64, 29, 7).has_point(spot)
			and pet.bed_jump_lift() == 0.0, "the pet settles flat in the quilt area")
		_check(pet.settling_on_bed(), "landing starts a separate lie-down motion")
		pet.advance(ROOM.ApartmentPet.BED_SETTLE_TIME * 0.5)
		_check(pet.settling_on_bed() and pet.route.position == spot, "paws stay on the quilt while lowering the head")
		pet.advance(ROOM.ApartmentPet.BED_SETTLE_TIME)
		_check(not pet.settling_on_bed() and pet.napping(), "the nap returns to slow breathing after settling")
		pet.set_asleep(false)
		var jumped_down := false
		for frame in range(20):
			pet.route.advance(0.025)
			jumped_down = jumped_down or pet.bed_jump_lift() > 2.0
		_check(jumped_down, "waking leads to a jump down from the mattress")
		pet.advance(5.0)
		pet.set_asleep(true, spot, ROOM.PET_BED_LANDINGS[species])
		pet.advance(5.0)
		pet.advance(0.1)
		pet.set_asleep(false)
		_check(not pet.settling_on_bed() and pet.route.is_moving(), "waking can interrupt the tuck")
	_check(ROOM.PET_BED_LANDINGS[1].x + 16.0 < ROOM.PET_BED_LANDINGS[0].x,
		"the dog lands clear of the sleeping cat")
	room.queue_free()


func _check_meal_contact(pet: ROOM.ApartmentPet) -> void:
	var bowl := ROOM.ApartmentPet.FOOD_BOWL if pet.current_meal() == ROOM.ApartmentPet.Meal.FOOD else ROOM.ApartmentPet.WATER_BOWL
	var facing := signf(bowl.x - pet.route.position.x)
	var mouth := pet.route.position + ROOM.ApartmentPet.PetArt.meal_mouth_offset(
		pet.is_dog(), pet._sprite_scale(), facing)
	_check(Rect2(bowl - Vector2(1.5, 1.6), Vector2(3.0, 1.5)).has_point(mouth),
		"the muzzle reaches the food or water surface before the bowl's front rim")


func _check_nearest_petting() -> void:
	var room := ROOM.new()
	root.add_child(room)
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.WORK)
	room.set_active(true)
	room.apartment_cat.route.snap_to(Vector2(40, ROOM.ApartmentPet.CAT_AISLE))
	room.apartment_dog.route.snap_to(Vector2(200, ROOM.ApartmentPet.DOG_AISLE))
	room.route.snap_to(Vector2(170, ROOM.Apartment.FRONT_AISLE))
	room.pet_apartment_companion()
	_check(room._pet_visit == room.apartment_dog, "the dog is visited when it is nearer to the resident")
	_check(room.route.goal == Vector2(200 - ROOM.PETTING_GAP, ROOM.Apartment.FRONT_AISLE)
		and room.apartment_dog.visit_facing == -1,
		"the resident stands on the side they came from and the dog turns toward them")
	_check(not room.apartment_dog.route.is_moving() and room.apartment_dog.route.position == Vector2(200, ROOM.ApartmentPet.DOG_AISLE),
		"the dog stops where it is instead of walking to a fixed spot")
	room.route.advance(5.0)
	for step in range(32):
		room._tick_pet_visit()
	_check(room._pet_visit == null, "the first visit ends")
	room.route.snap_to(Vector2(60, ROOM.Apartment.FRONT_AISLE))
	room.pet_apartment_companion()
	_check(room._pet_visit == room.apartment_cat and room.route.goal == Vector2(40 + ROOM.PETTING_GAP, ROOM.Apartment.FRONT_AISLE)
		and room.apartment_cat.visit_facing == 1,
		"a resident on the cat's right goes to the cat and the cat turns right")
	room.queue_free()


func _check_pet_seeking() -> void:
	var room := ROOM.new()
	root.add_child(room)
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.WORK)
	room.set_active(true)
	var cat: ROOM.ApartmentPet = room.apartment_cat
	var dog: ROOM.ApartmentPet = room.apartment_dog
	var aisle := ROOM.ApartmentPet.CAT_AISLE
	cat.route.snap_to(Vector2(200, aisle))
	dog.route.snap_to(Vector2(30, ROOM.ApartmentPet.DOG_AISLE))
	room.route.snap_to(ROOM.Apartment.DESK_SEAT)
	room._send_pet_to_resident(cat)
	var stop_x := ROOM.Apartment.DESK_SEAT.x + ROOM.PET_SEEK_GAP
	_check(room._pet_caller == cat and cat.seeking and cat.route.is_moving()
		and cat.route.goal == Vector2(stop_x, aisle), "a pet walks over to the side of the resident it is on")
	room._tick_pet_visit()
	_check(room._pet_visit == null and not room.route.is_moving() and room.route.position == ROOM.Apartment.DESK_SEAT,
		"the resident keeps working while the pet is still on its way")
	cat.tick(30.0)
	_check(cat.route.is_moving() and cat.seeking, "a seeking pet is not pulled back to its routine")
	cat.route.advance(20.0)
	room._tick_pet_visit()
	_check(room._pet_visit == cat and room._pet_caller == null and cat.visiting and not cat.seeking
		and room.route.is_moving() and room.route.goal == Vector2(stop_x - ROOM.PETTING_GAP, ROOM.Apartment.FRONT_AISLE)
		and cat.visit_facing == -1, "when the pet arrives the resident stops working and walks over to pet it")
	room.route.advance(5.0)
	for step in range(32):
		room._tick_pet_visit()
	_check(room._pet_visit == null and room.route.goal == ROOM.Apartment.DESK_SEAT and not cat.visiting,
		"the resident goes back to the prior action afterwards")

	room.route.snap_to(ROOM.Apartment.DESK_SEAT)
	cat.route.advance(20.0)
	room._pet_seek_after = 1.0
	room._pet_seek_seconds = 0.0
	for step in range(9):
		room._tick_pet_visit()
	_check(room._pet_caller == null, "work does not trigger a visit")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.MUSIC, 0, true)
	for step in range(9):
		room._tick_pet_visit()
	_check(room._pet_caller != null and room._pet_caller.seeking, "a free pet eventually comes looking on its own")
	room.pet_apartment_companion()
	_check(room._pet_visit != null and room._pet_caller == null and room._pet_visit.visiting,
		"petting by hand meets a pet that is already on its way")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.VIDEO)
	room._send_pet_to_resident(dog)
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.GAME)
	_check(room._pet_caller == null and not dog.seeking, "changing the action cancels the pet's trip")

	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.MUSIC, 0, true)
	room._pet_seek_after = 1.0
	room._pet_seek_seconds = 0.0
	cat.play_elapsed = 0.5
	for step in range(12):
		room._tick_pet_visit()
	_check(room._pet_caller == null, "a pet that is playing is not called away")
	cat.play_elapsed = -1.0
	room._tick_pet_visit()
	_check(room._pet_caller == cat, "the cat comes once it has finished playing")
	room._finish_pet_visit()
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.SLEEP)
	room.route.snap_to(ROOM.Apartment.BED_ENTRY)
	room._pet_seek_after = 1.0
	room._pet_seek_seconds = 0.0
	for step in range(12):
		room._tick_pet_visit()
	_check(room._pet_caller == null, "pets let a sleeping resident rest")
	room.queue_free()


func _check_settled_room_preview() -> void:
	var preview := ROOM.new()
	root.add_child(preview)
	preview.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.WORK, ROOM.Apartment.Pose.DEFAULT, true)
	preview.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.VIDEO, ROOM.Apartment.Pose.DEFAULT, true)
	_check(preview.route.position == ROOM.Apartment.SOFA_ENTRY and not preview.route.is_moving()
		and preview._seated_display() == ROOM.Display.TELEVISION,
		"the single-frame apartment preview shows the destination pose and turns on its television")
	preview.set_theme(ROOM.Themes.Style.OFFICE)
	preview.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.REST, ROOM.Apartment.Pose.DEFAULT, true)
	_check(preview.route.position == ROOM.OfficeArt.SOFA_REST
		and ROOM.OfficeArt.rest_pose(preview.office.sofa_rest_seconds) == 3,
		"the office preview shows a settled sofa break on its first frame")
	preview.set_character(ROOM.ResidentArt.Character.GIRL)
	preview.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.REST, ROOM.Apartment.Pose.DEFAULT, true)
	_check(preview.office.screen_awake == [true, false] and not preview.is_processing(),
		"switching the preview character updates both monitors without running the room animation")
	preview.queue_free()


func _check_office_control_handoff() -> void:
	var room := ROOM.new()
	root.add_child(room)
	var office := ROOM.OfficeArt
	var boy := ROOM.ResidentArt.Character.BOY
	var girl := ROOM.ResidentArt.Character.GIRL
	room.set_theme(ROOM.Themes.Style.OFFICE)
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.WORK)
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.REST)
	room._process(7.0)
	room._process(1.0)
	room.office.coworker.route.snap_to(office.WINDOW_BREAK)
	room.office.coworker.action = office.Coworker.Action.WINDOW
	room.set_character(girl)
	_check(room.route.position == office.WINDOW_BREAK
		and room.office.coworker.route.position == office.SOFA_REST,
		"switching office control leaves both physical residents where they were")
	room._process(0.15)
	_check(room.office.coworker.route.position == office.SOFA_REST
		and room.office.coworker.route.goal == office.seat_for(boy),
		"the former controlled resident sits up before walking back to the desk")
	room._process(7.0)
	room._process(7.0)
	_check(room.route.position == office.SOFA_REST
		and room.office.coworker.route.position == office.seat_for(boy),
		"both residents finish their new routes from their original positions")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.CAT, Activity.WORK)
	room._process(7.0)
	room.desk_sip = office.DESK_SIP_RAISE + 0.1
	var sip_foot := office._desk_sip_foot(girl, room.desk_sip)
	room.set_character(boy)
	_check(room.office.coworker.route.position.is_equal_approx(sip_foot)
		and room.office.coworker.has_mug and room.route.position == office.seat_for(boy),
		"handoff during a desk sip preserves the resident's visible position and mug")
	room.queue_free()


func _check_office_routes() -> void:
	var office := ROOM.OfficeArt
	var room := ROOM.new()
	root.add_child(room)
	room.set_theme(ROOM.Themes.Style.OFFICE)
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.WORK)
	_check(room.layout == ROOM.Layout.ROOM and ROOM.layout_size(ROOM.Layout.ROOM) == ROOM.FULL_SIZE,
		"office shares the full apartment dimensions")
	var boy := ROOM.ResidentArt.Character.BOY
	var girl := ROOM.ResidentArt.Character.GIRL
	_check(room.route.position == office.seat_for(boy) and room.has_window(), "office opens at the selected resident's desk")
	_check(office.screen_at(office.seat_for(boy)).size == office.screen_at(office.seat_for(girl)).size,
		"both workstations use matching displays")
	var previous_workspaces: Array = room.office.workspaces.duplicate()
	room.office.workspaces[boy] = 1
	room.office.workspaces[girl] = 2
	_check(room._office_desk_media(boy) == ROOM.WORK_PROGRAMS[1]
		and room._office_desk_media(girl) == ROOM.GIRL_WORK_PROGRAMS[2],
		"each physical workstation keeps a separate workspace")
	room.office.workspaces = previous_workspaces
	_check(office.screen_lit(Activity.IDLE, true)
		and office.screen_lit(Activity.IDLE, false),
		"office displays stay lit when residents leave their desks for the lookout")
	for rest: int in [Activity.REST, Activity.SLEEP]:
		_check(not office.screen_lit(rest, true) and office.screen_lit(rest, false),
			"rest powers down only the selected resident's office display")
	for character in [boy, girl]:
		var desk_x: float = office.seat_for(character).x
		_check(office._inside_glazing(Vector2(desk_x, 12.0))
			and office._inside_glazing(Vector2(desk_x, 24.0)),
			"the panoramic glass is visible behind both desks")
	_check(not office._inside_glazing(Vector2(139, 30))
		and office._inside_glazing(Vector2(77, 30))
		and office._inside_glazing(Vector2(199, 28)),
		"only the divider between the desks blocks the window")
	_check_office_window_panes(Vector2i(office.SIZE), 5)
	_check_office_window_panes(office.COMPACT_CANVAS_SIZE, 3)
	for character in [boy, girl]:
		_check(office.anchor_for(Activity.REST, character) == office.SOFA_REST,
			"sofa breaks use the sofa in both layouts")
		_check(office.anchor_for(Activity.SLEEP, character) == office.seat_for(character),
			"desk dozing uses the resident's own chair in both layouts")
	_check(office.anchor_for(Activity.IDLE, boy) == office.WINDOW_BREAK
		and office.anchor_for(Activity.IDLE, girl) == office.WINDOW_BREAK,
		"office idle has a lookout in each layout")
	_check(office.WINDOW_FLOOR.has_point(office.WINDOW_BREAK)
		and absf(office.WINDOW_FLOOR.get_center().x - office.WINDOW_BREAK.x) < 2.0,
		"the idle destination is centered in the open floor between the desk and cabinet")
	_check(office.chat_speaker(0.04) == -1 and office.chat_speaker(0.6) == 1
		and office.chat_speaker(1.5) == -1 and office.chat_speaker(2.2) == 0,
		"office conversations alternate speakers with a pause between turns")
	for mini in [false, true]:
		var chat_reach := 0.0
		for character in [boy, girl]:
			var outfit: int = office.outfit_for(character, mini)
			_check(outfit == character, "office outfit is independent of layout")
			for coffee in [false, true]:
				var station := ROOM.OfficeArt.DrinkStation
				var nozzle: Vector2 = station.SPOUTS[int(coffee)]
				var rim := station.rim_offset(character)
				if coffee:
					rim.x = -rim.x
				for tick in range(321):
					var seconds := tick * 0.01
					var flow := station.flow_at(seconds)
					if flow.x < flow.y:
						var mouth := station.stance_at(office.COFFEE, character, coffee, seconds) + rim
						_check(is_equal_approx(mouth.x, nozzle.x) and mouth.y > nozzle.y,
							"the mug stays below the nozzle through the last drop")
			var reach := 0.0
			for pose in 4:
				var frame: Rect2 = office.MOTION[outfit][8 + pose]
				var pivot: float = office.CHAT_PIVOTS[outfit][pose]
				reach = maxf(reach, (frame.size.x - pivot) * 38.0 / frame.size.y)
			chat_reach += reach
		_check(office.COWORKER_CHAT.x - office.WINDOW_BREAK.x - chat_reach >= 4.0,
			"both office layouts leave space between the facing characters' gestures and mugs")
	_check(office._chat_pose(0.6, true, true) == 3 and office._chat_pose(0.6, true, false) == 2,
		"a speaker keeps their mug while taking turns")
	_check(office.rest_pose(0.1) == 0 and office.rest_pose(0.45) == 1 and office.rest_pose(0.7) == 2
		and office.rest_pose(office.SOFA_LIE_SECONDS) == 3, "all four sofa poses are reachable")
	var last_step := Route.new()
	last_step.snap_to(office.WINDOW_BREAK + Vector2.DOWN * 3.0)
	last_step.move_through(office.WINDOW_BREAK, [])
	_check(not office.planting_at_window(last_step), "keep the approach animated")
	last_step.advance(2.0 / Route.FURNITURE_SPEED)
	_check(office.planting_at_window(last_step), "both heels land before the final walk frame can linger")
	last_step.advance(0.1)
	_check(not last_step.is_moving() and last_step.position == office.WINDOW_BREAK, "arrive at the glass")
	office.walk_to(last_step, office.SEATS[0])
	_check(not office.planting_at_window(last_step), "departure immediately resumes walking")
	_check(office.walk_pose(Vector2.RIGHT, 0) == 0 and office.walk_pose(Vector2.LEFT, 9) == 1
		and office.walk_pose(Vector2.DOWN, 0) == 4 and office.walk_pose(Vector2.UP, 9) == 7,
		"office walking selects contact, passing and depth poses")
	for character in office.WALK_STAFF.size():
		var atlas := load(office.WALK_STAFF[character]) as Texture2D
		_check(atlas.resource_path.begins_with("res://art/office/") and office.MOTION[character].size() == 12,
			"each office character uses a dedicated walking atlas")
		_check(atlas.get_width() <= 768, "the office walk texture stays within its runtime resolution budget")
		for original: Rect2 in office.MOTION[character]:
			var region := office.atlas_region(atlas, original, office.WALK_SOURCE_SIZE)
			_check(region.has_area() and Rect2(Vector2.ZERO, atlas.get_size()).encloses(region),
				"the complete walking frame is inside its office atlas")
	var couch := load(office.LOUNGE) as Texture2D
	for frames: Array in office.REST_POSES:
		for rect: Rect2 in frames:
			var source: Rect2 = office.atlas_region(couch, rect, office.WALK_SOURCE_SIZE)
			_check(source.has_area() and Rect2(Vector2.ZERO, couch.get_size()).encloses(source),
				"rest frames fit the lounge sheet")
	var interrupted := ROOM.OfficeArt.new()
	var departure := ROOM.Route.new()
	departure.snap_to(office.SOFA_REST)
	interrupted.sofa_rest_seconds = 0.55
	office.walk_to(departure, office.seat_for(boy))
	interrupted.advance_people(departure, boy, 0.25, true)
	_check(departure.position == office.SOFA_REST and office.rest_pose(interrupted.sofa_rest_seconds) == 0,
		"an interrupted recline reverses to sitting before walking")
	interrupted.advance_people(departure, boy, 0.4, true)
	_check(departure.position != office.SOFA_REST and interrupted.sofa_rest_seconds == 0,
		"the resident walks only after getting up")
	var screen_owner: int = room.office.screen_owner
	var screen_action: int = room.office.screen_action
	var screen_awake: Array = room.office.screen_awake.duplicate()
	room.set_character(girl)
	_check(room.office.screen_owner == screen_owner and room.office.screen_action == screen_action
		and room.office.screen_awake == screen_awake, "switching control preserves both physical monitors")
	_check(room.route.position == office.seat_for(girl) and office.seat_for(boy) != room.route.position,
		"switching the controlled resident uses the other seat")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.REST)
	room._tick()
	_check(room.route.is_moving() and not room._at_typing_desk(), "office break leaves the selected desk")
	room.route.advance(0.70)
	_check(is_equal_approx(room.route.position.y, office.AISLE_Y), "office resident uses the front aisle")
	room.route.advance(5.0)
	_check(room.route.position == office.SOFA_REST and room.office.resting_on_sofa(room.route),
		"office break reaches the sofa before the resting pose begins")
	room._process(0.6)
	_check(room.office.sofa_rest_seconds >= office.SOFA_SIT_SECONDS and room.office.cup_owner == -1,
		"office rest settles onto the sofa without picking up a drink")
	var reception := room.office.coworker
	reception.action = office.Coworker.Action.COFFEE
	reception.remaining = 3.2
	reception.elapsed = 0.0
	reception.route.snap_to(office.COFFEE)
	room._tick()
	_check(reception.action == office.Coworker.Action.COFFEE and reception.elapsed > 0.0,
		"the coworker can still pour a drink while the selected resident is resting")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.VIDEO)
	_check(not room.office.selected_screen_awake, "choosing video on the sofa does not wake the monitor")
	room._process(0.15)
	_check(room.route.position == office.SOFA_REST and not room.office.selected_screen_awake,
		"the resident sits up before walking and the monitor stays asleep")
	room._tick()
	_check(room.route.is_moving() and room.film.elapsed == 0.0, "office video waits for the resident")
	room._process(7.0)
	room._tick()
	_check(room.route.position == office.seat_for(girl) and room.film.elapsed > 0.0 and room.office.selected_screen_awake,
		"office video plays on the selected resident's computer")
	var coworker: RefCounted = room.office.coworker
	coworker.route.snap_to(office.WINDOW_BREAK)
	coworker.action = office.Coworker.Action.WINDOW
	coworker.remaining = 3.0
	room.office.window_mug_random.seed = 0
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.IDLE)
	_check(room.office.cup_owner == girl and room.route.is_moving(),
		"the selected resident takes only her mug when leaving for the window")
	room._tick()
	_check(coworker.route.goal == office.seat_for(boy),
		"an approaching resident gets the centered lookout to themselves")
	room.route.advance(7.0)
	room._tick()
	_check(room.route.position == office.WINDOW_BREAK and room.office.sip_seconds > 0.0,
		"the resident reaches the open window area and starts the drink timer")
	_check(room.office.selected_screen_awake, "leaving the desk for the window keeps the monitor on")
	coworker.route.advance(7.0)
	coworker.remaining = 0.0
	coworker.chat_cooldown = 0.0
	room._tick()
	coworker.route.advance(7.0)
	_check(coworker.chatting() and coworker.route.position == office.COWORKER_CHAT,
		"the independent coworker can walk up to chat")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.REST)
	_check(room.route.goal == office.seat_for(girl) and not coworker.chatting(),
		"interrupting a conversation immediately sends the coworker back and routes the mug to the desk")
	room._process(7.0)
	_check(room.office.is_setting_down_mug(room.route, girl) and room.office.cup_owner == girl
		and room.route.position == office.seat_for(girl),
		"the resident pauses at her workstation to set the mug down")
	room._process(office.MUG_SET_DOWN_SECONDS)
	_check(room.office.cup_owner == -1 and room.route.goal == office.SOFA_REST,
		"the sofa trip starts after the resident returns the mug")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.WORK)
	room._process(7.0)
	_check(room.route.position == office.seat_for(girl) and room.office.cup_owner == -1,
		"the mug returns to its desk with the resident")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.SLEEP)
	_check(not room.route.is_moving() and room.route.position == office.seat_for(girl)
		and not room.office.resting_on_sofa(room.route) and not room.office.selected_screen_awake
		and room.office.screen_awake[boy] and not room._at_typing_desk(),
		"desk dozing stays seated, pauses input and darkens only the selected monitor")
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.WORK)
	_check(room.office.selected_screen_awake and room._at_typing_desk(),
		"waking at the desk resumes work immediately without walking")
	room.set_action_sounds(true)
	room.set_active(true)
	room.preview_pet_call()
	room.pet_apartment_companion()
	_check(not room._pet_voice.playing and room._pet_visit == null, "office suppresses pet sound and visits")
	room.set_weather(room.Conditions.THUNDER)
	await process_frame
	await process_frame
	room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.WORK)
	_check(room.has_window() and room.route.position == office.seat_for(girl),
		"compact office retains the weather window and selected workstation")
	var mini_size := ROOM.layout_size(ROOM.Layout.STRIP, ROOM.Themes.Style.OFFICE)
	var office_view := office._view(Vector2(mini_size))
	var desk_glazing: Rect2 = office.COMPACT_WINDOW
	_check(office_view.encloses(desk_glazing)
		and office_view.position.y < office.WINDOW.position.y
		and office_view.end.x - desk_glazing.end.x > office.WALL_EDGE_WIDTH
		and mini_size.x == ROOM.COMPACT_SIZE.x
		and office_view.encloses(office.screen_at(office.seat_for(boy)))
		and office_view.encloses(office.screen_at(office.seat_for(girl)))
		and not office_view.has_point(office.COFFEE)
		and not office_view.has_point(office.WINDOW_BREAK)
		and not office_view.intersects(office.CABINET_PLANT),
		"compact office frames both desks and excludes the rest of the room")
	await process_frame
	room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.GAME)
	_check(room.has_window() and room._at_typing_desk() and room._current_screen_program() == ROOM.ScreenProgram.OFF,
		"office browsing accepts mouse input without running the game screen program")
	room.office.window_mug_random.seed = 0
	room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.IDLE)
	var lookout_view := office._view(Vector2(mini_size), Activity.IDLE)
	_check(room._backdrop_key() == Activity.IDLE and room.office.cup_owner == girl
		and room.route.position == office.WINDOW_BREAK and lookout_view.has_point(room.route.position)
		and not lookout_view.has_point(office.SOFA_REST),
		"compact office focuses the window and shows the resident holding their mug")
	coworker.route.snap_to(office.seat_for(boy))
	coworker.remaining = 0.0
	coworker.chat_cooldown = 0.0
	room._tick()
	coworker.route.advance(7.0)
	_check(coworker.chatting() and coworker.route.position == office.COWORKER_CHAT,
		"compact office chat uses its own spaced standing position")
	room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.REST)
	_check(room._backdrop_key() == Activity.IDLE and room.route.goal == office.seat_for(girl),
		"the compact view keeps the mug carrier visible as she leaves the window")
	room._process(7.0)
	_check(room._backdrop_key() == Activity.WORK and room.office.is_setting_down_mug(room.route, girl),
		"the compact view shows the desk while the mug is set down")
	room._process(office.MUG_SET_DOWN_SECONDS)
	_check(room.office.cup_owner == -1 and room.route.goal == office.SOFA_REST,
		"the compact resident walks to the sofa empty-handed")
	room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.WORK)
	_check(room._backdrop_key() == Activity.WORK and room.office.cup_owner == -1
		and room.route.position == office.seat_for(girl) and room.office.selected_screen_awake,
		"the compact desk view shows the seated resident, returned mug and awake monitor")
	room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.REST)
	var sofa_view := office._view(Vector2(mini_size), Activity.REST)
	room._process(office.SOFA_LIE_SECONDS + 0.1)
	_check(room._backdrop_key() == Activity.REST and sofa_view.has_point(room.route.position)
		and not sofa_view.has_point(office.seat_for(girl)) and room.has_window()
		and office.rest_pose(room.office.sofa_rest_seconds) == 3,
		"compact sofa breaks show the resident lying down in a dedicated crop")
	_check(sofa_view.size == office_view.size and sofa_view.size == lookout_view.size
		and sofa_view.position.y == office_view.position.y and sofa_view.position.y == lookout_view.position.y
		and sofa_view.intersects(office._window_for(mini_size, Activity.REST)),
		"the sofa camera pans horizontally at the same scale and floor height as the desks and lookout")
	var refill_bounds := Rect2(office.COFFEE - Vector2(10, 40), Vector2(21, 41))
	_check(sofa_view.encloses(refill_bounds),
		"the compact sofa crop includes a standing coworker at either drink spout with headroom")
	room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.SLEEP)
	_check(room._backdrop_key() == Activity.WORK and room.route.position == office.seat_for(girl)
		and not room.office.selected_screen_awake, "desk dozing returns to the compact workstation")
	_check_office_shared_lookout()
	_check_office_keyboard(room)
	room.set_active(false)
	_check_office_lighting()
	_check_office_weather_art(room)
	await create_timer(0.10).timeout
	room.queue_free()


func _check_office_shared_lookout() -> void:
	var design := ROOM.OfficeArt.new()
	var player := ROOM.OfficeArt.Route.new()
	for full: bool in [true, false]:
		var lookout := design.WINDOW_BREAK
		var player_seat := design.seat_for(0)
		var coworker_seat := design.seat_for(1)
		for pose_seed in [0, 4]:
			for mug_seed in [0, 4]:
				design.reset_cup()
				player.snap_to(player_seat)
				design.coworker.reset(coworker_seat)
				design.coworker.remaining = 45.0
				design.window_mug_random.seed = mug_seed
				design.window_pose_random.seed = pose_seed
				if full:
					design.move_resident(player, lookout, 0, true)
					player.advance(7.0)
				else:
					design.snap_resident(player, lookout, 0)
				var state := design.window_pose_random.state
				_check(design.gazing_out == (pose_seed == 0) and (design.cup_owner == 0) == (mug_seed == 0),
					"the window pose and mug are independent choices")
				design.tick_people(player, Activity.IDLE, 0, 9.0, full)
				design.snap_resident(player, lookout, 0)
				design.move_resident(player, lookout, 0, not full)
				design.tick_people(player, Activity.IDLE, 0, 12.0, not full)
				_check(design.window_pose_random.state == state and design.gazing_out == (pose_seed == 0),
					"time and layout changes do not reroll a window visit")
				design.snap_resident(player, player_seat, 0)
				design.snap_resident(player, lookout, 0)
				_check(design.window_pose_random.state != state, "returning to the window rolls again")
		design.reset_cup()
		player.snap_to(player_seat)
		design.coworker.reset(coworker_seat)
		design.coworker.remaining = 0.0
		design.coworker.random.seed = 4 # First roll selects window idle.
		design.tick_people(player, Activity.WORK, 0, 0.1, full)
		_check(design.coworker.route.goal == lookout
			and lookout == design.anchor_for(Activity.IDLE, 0),
			"both office residents choose the same free lookout")
		design.coworker.route.advance(7.0)
		design.walk_to(player, lookout, full)
		design.advance_people(player, 0, 0.05, full)
		_check(design.coworker.route.goal == coworker_seat and player.position == player_seat,
			"occupied lookout is vacated before the selected resident starts along its route")
		design.advance_people(player, 0, 7.0, full)
		_check(player.position == lookout and design.coworker.route.position == coworker_seat,
			"selected resident takes over the shared lookout")
		design.coworker.remaining = 0.0
		design.coworker.chat_cooldown = 10.0
		design.coworker.random.seed = 4
		design.tick_people(player, Activity.IDLE, 0, 0.1, full)
		_check(design.coworker.route.goal != lookout,
			"independent window idling cannot target the occupied lookout")
		for seed in [0, 4]:
			player.snap_to(player_seat)
			design.reset_cup()
			design.window_mug_random.seed = seed
			design.move_resident(player, lookout, 0, full)
			_check((design.cup_owner == 0) == (seed == 0),
				"window trips can start with a mug or empty-handed")
			var roll_state := design.window_mug_random.state
			design.move_resident(player, lookout, 0, full)
			_check(design.window_mug_random.state == roll_state,
				"refreshing an ongoing window trip does not roll again")
		player.snap_to(design.SOFA_REST)
		design.reset_cup()
		design.window_mug_random.seed = 0
		design.move_resident(player, lookout, 0, full)
		_check(player.goal == player_seat and design.cup_owner == -1,
			"starting a mug trip away from the desk first goes back for the mug")
		design.advance_people(player, 0, 7.0, full)
		_check(player.position == player_seat and player.goal == lookout and design.cup_owner == 0,
			"the resident takes the mug only after reaching their own desk")
		for seed in [4, 12]:
			player.snap_to(player_seat)
			design.coworker.reset(coworker_seat)
			design.coworker.remaining = 0.0
			design.coworker.random.seed = seed
			design.tick_people(player, Activity.WORK, 0, 0.1, full)
			_check(design.coworker.route.goal == lookout and design.coworker.has_mug == (seed == 12),
				"independent window trips can also start with or without the mug")


func _check_office_keyboard(room: Node2D) -> void:
	var inputs := [70, 71, 72]
	room._keyboard_counter = func() -> int: return inputs[0]
	room._mouse_counter = func() -> int: return inputs[1]
	room._mouse_down_counter = func() -> int: return inputs[2]
	room.set_weather(ROOM.Conditions.CLEAR)
	room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.WORK)
	room.office.coworker.action = ROOM.OfficeArt.Coworker.Action.READ
	room.office.selection_remaining = 0.0
	room.office.greeting_remaining = 0.0
	room.office.gesture_until = 0
	room._update_animation_processing()
	_check(room._quiet_office(), "a quiet desk can redraw on alternate beats")
	inputs[0] += 1
	room._poll_apartment_input()
	_check(room._desk_is_typing() and not room._quiet_office() and room.office.gesture_until == 0,
		"a key press updates immediately without starting the mouse reach loop")
	room._key_until = 0
	room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.MUSIC)
	room._update_animation_processing()
	room._poll_apartment_input()
	_check(room._input_polling and not room._desk_is_typing(), "the seated office resident ignores earlier input")
	inputs[0] += 1
	inputs[1] += 1
	inputs[2] += 1
	room._poll_apartment_input()
	_check(room._desk_is_typing() and room._apartment_using_mouse() and room._click_until > 0
		and room._key_voice.playing
		and room._click_voices.any(func(voice): return voice.playing),
		"office typing, mouse reach and both sounds react in the same input sample")
	room.set_action_sounds(false)
	inputs[0] += 1
	inputs[2] += 1
	room._poll_apartment_input()
	_check(room._desk_is_typing() and room._apartment_using_mouse()
		and not room._key_voice.playing
		and not room._click_voices.any(func(voice): return voice.playing),
		"office input gestures still work when sound is off")
	room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.IDLE)
	_check(not room._input_polling, "the office keyboard and mouse stop when the resident leaves the desk")


func _check_office_lighting() -> void:
	var office := ROOM.OfficeArt
	var periods := ROOM.Atmosphere.Period
	var cafe := Vector2(31, 72)
	var room := ROOM.new()
	root.add_child(room)
	room.theme = ROOM.Themes.Style.OFFICE
	for hour in [17, 20, 23]:
		room._apply_local_hour(hour)
		_check(room.lights_on, "office lamps follow dusk and night")
	room._apply_local_hour(0)
	_check(room.lights_on and room.period == periods.LATE, "midnight office period")
	_check(room.desk_lamp_on(0) != room.desk_lamp_on(1), "only active desk receives overtime light")
	room._apply_local_hour(4)
	_check(room.lights_on, "office lamps stay lit through the early morning")
	room._apply_local_hour(5)
	_check(not room.lights_on, "office lamps turn off at the morning cutoff")
	room.set_atmosphere_mode(2)
	room._apply_local_hour(1)
	_check(not room.lights_on, "fixed day overrides local midnight")
	room.set_weather(ROOM.Conditions.HEAVY_RAIN)
	_check(room.lights_on and room.desk_lamp_on(1), "rain fills the work surface")
	room._desk_lamp_overrides[1] = 0
	room.set_atmosphere_mode(4)
	room.set_weather(ROOM.Conditions.CLEAR)
	_check(room.desk_lamp_on(0) and not room.desk_lamp_on(1), "manual lamp survives weather and period")
	room.free()
	var ambient := office.Lighting.tint(true, cafe)
	_check(office.Lighting.tint(false, cafe) == Color.WHITE and ambient.v < 1.0,
		"office night has cooler ambient light")
	for desk in [Vector2(116, 46), Vector2(178, 45)]:
		var desk_light := office.Lighting.tint(true, desk)
		_check(desk_light.r > desk_light.b and desk_light.v > ambient.v,
			"both office desk lamps keep their work surfaces warm and bright at night")
	var drink_light := office.Lighting.tint(true, Vector2(23, 39))
	_check(drink_light.r > drink_light.b and drink_light.v > ambient.v,
		"the under-shelf light softly illuminates the water dispenser and brewer")
	for layout in [ROOM.Layout.ROOM, ROOM.Layout.STRIP]:
		var canvas_size := ROOM.layout_size(layout, ROOM.Themes.Style.OFFICE)
		var day: Image = office.backdrop(canvas_size, 2, ROOM.Conditions.CLEAR, periods.DAY)
		var evening: Image = office.backdrop(canvas_size, 2, ROOM.Conditions.CLEAR, periods.NIGHT)
		var night: Image = office.backdrop(canvas_size, 2, ROOM.Conditions.CLEAR, periods.NIGHT, true)
		var view := office._view(Vector2(canvas_size))
		var scale := canvas_size.x / view.size.x * 2.0
		var sample := cafe if layout == ROOM.Layout.ROOM else Vector2(153, 66)
		var floor_sample := Vector2i((sample - view.position) * scale)
		var window := office._window_for(canvas_size)
		var sky_sample := Vector2i((window.position + Vector2(12, 4) - view.position) * scale)
		_check(evening.get_pixelv(sky_sample).get_luminance() < day.get_pixelv(sky_sample).get_luminance(),
			"clear night uses its own dark skyline in both office layouts")
		var restored_day: Image = office.backdrop(canvas_size, 2, ROOM.Conditions.CLEAR, periods.DAY)
		_check(restored_day.get_pixelv(sky_sample) == day.get_pixelv(sky_sample),
			"switching away from night restores the daylight skyline")
		_check(evening.get_pixelv(floor_sample).v < day.get_pixelv(floor_sample).v
			and night.get_pixelv(floor_sample).v < day.get_pixelv(floor_sample).v,
			"night darkens the office floor with or without desk lamps")


func _check_office_window_panes(canvas_size: Vector2i, pane_count: int) -> void:
	var office := ROOM.OfficeArt
	var window := office._window_for(canvas_size)
	var view := office._view(Vector2(canvas_size))
	var density := ROOM.BACKDROP_DENSITY
	var scale := float(canvas_size.x * density) / view.size.x
	var projected := Rect2i((window.position - view.position) * scale, window.size * scale)
	var image := Image.create_empty(canvas_size.x * density, canvas_size.y * density, false, Image.FORMAT_RGBA8)
	image.fill_rect(Rect2i(0, projected.position.y - density, image.get_width(), projected.end.y), Color.BLACK)
	image.fill_rect(projected, Color.MAGENTA)
	office._paint_outer_frame(image, density, projected)
	var window_pixels := Image.create_empty(projected.size.x, projected.size.y, false, Image.FORMAT_RGBA8)
	window_pixels.fill(Color.MAGENTA)
	_check(image.get_region(projected).get_data() == window_pixels.get_data(),
		"the outer frame leaves every pixel of the office window visible")
	var widths: Array[int] = []
	var width := 0
	# Sample the frame above the furniture at the same density used to render the skyline mask.
	for column in roundi(window.size.x * 4.0):
		var point := Vector2(window.position.x + (column + 0.5) / 4.0, window.position.y + 4.0)
		if office._frame_paint(point, window, pane_count).a == 0.0:
			width += 1
		elif width > 0:
			widths.append(width)
			width = 0
	_check(widths.size() == pane_count and widths.count(widths.front()) == pane_count,
		"every office pane in this layout has the same clear width")


func _check_office_weather_art(room: Node2D) -> void:
	room.set_atmosphere_mode(2)
	var office := ROOM.OfficeArt
	var square := Vector2i(50, 31)
	for layout in [ROOM.Layout.ROOM, ROOM.Layout.STRIP]:
		room.show_layout(layout, ROOM.Companion.BOTH, Activity.WORK)
		var canvas_size := ROOM.layout_size(layout, ROOM.Themes.Style.OFFICE)
		var density := ROOM.BACKDROP_DENSITY
		var view := office._view(Vector2(canvas_size))
		var factor := canvas_size.x / view.size.x * density
		var interior := Vector2i((Vector2(142, 61) - view.position) * factor)
		var sample := Vector2(207, 16) if layout == ROOM.Layout.ROOM else Vector2(147, 20)
		var outdoors := Vector2i((sample - view.position) * factor)
		var window_sample := Rect2i(outdoors, square)
		var key: int = room._backdrop_key()
		var art_hashes := {}
		room.set_weather(ROOM.Conditions.CLEAR)
		var clear: Image = room._compose_backdrop(key)
		for condition in ROOM.Conditions.values():
			room._backdrops[key] = ImageTexture.create_from_image(clear)
			room.set_weather(condition)
			var backdrop: Image = room._compose_backdrop(key)
			art_hashes[hash(backdrop.get_region(window_sample).get_data())] = true
			if condition in [ROOM.Conditions.THUNDER, ROOM.Conditions.LIGHT_RAIN]:
				_check(backdrop.get_pixelv(interior).get_luminance() < clear.get_pixelv(interior).get_luminance(),
					"rain lowers interior daylight")
			if condition != ROOM.Conditions.CLEAR:
				_check(not room._backdrops.has(key), "weather art change invalidates the displayed backdrop")
		_check(art_hashes.size() == ROOM.Conditions.size(), "each office skyline is visible through the glass")
	var paths := {}
	for period in ROOM.Atmosphere.Period.values():
		for condition in ROOM.Conditions.values():
			var path := office.skyline_path(period, condition)
			var texture := load(path) as Texture2D
			var expected := Vector2(2172,724) if path == office.DUSK_SKYLINE else Vector2(1086,250)
			_check(texture != null and texture.get_size() == expected, "registered office panorama: " + path)
			paths[path] = true
	_check(paths.size() == 50, "all five periods have ten distinct office panoramas")


func _check_mini_pets() -> void:
	var room := ROOM.new()
	root.add_child(room)
	for action in [Activity.WORK, Activity.REST, Activity.IDLE, Activity.VIDEO]:
		room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, action, 0, true)
		var key := room._backdrop_key()
		var pose := room.route.position
		room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, action)
		var view := room.apartment_view()
		_check(key == room._backdrop_key() and view.has_point(pose) and room.route.position == pose,
			"switching to the camera preserves the same backdrop and resident position")
		_check(Rect2(Vector2.ZERO, Vector2(ROOM.FULL_SIZE)).encloses(view), "crop stays inside the room")
	room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.WORK)
	var dog := room.apartment_dog
	var camera := ROOM.BEDROOM_VIEW
	dog.route.snap_to(Vector2(camera.end.x + 15, 85))
	dog.play_elapsed = 0.6
	_check(room._mini_pet_visible(dog, camera), "retain the toy when a pet is beyond the cut edge")
	dog.play_elapsed = -1.0
	dog.route.move_to(Vector2(camera.end.x - 10, 85), 85)
	_check(not room._pet_motion_visible(), "a fully cropped walk does not require motion frames")
	dog.advance(0.1)
	_check(room._pet_motion_visible(), "redraw before the leading paw crosses the right edge")
	dog.route.snap_to(Vector2(ROOM.LOUNGE_VIEW.position.x - 8, 85))
	_check(room._mini_pet_visible(dog, ROOM.LOUNGE_VIEW), "retain partial sprites at the left edge")
	dog.route.snap_to(Vector2(217, 85))
	room.set_active(true)
	room.apartment_cat.route.move_to(Vector2(100, 84), 84)
	room.apartment_dog.route.move_to(Vector2(115, 85), 85)
	room._process(0.15)
	var cat_position := room.apartment_cat.route.position
	var dog_position := room.apartment_dog.route.position
	room.show_layout(ROOM.Layout.ROOM, ROOM.Companion.BOTH, Activity.WORK)
	_check(room.apartment_cat.route.position == cat_position and room.apartment_dog.route.position == dog_position
		and room.apartment_cat.route.is_moving() and room.apartment_dog.route.is_moving(), "the camera never relocates pets")
	room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.REST)
	_check(room.apartment_cat.is_sleeping() and room.apartment_dog.is_sleeping(), "mini pets nap while the resident rests")
	room.set_theme(ROOM.Themes.Style.OFFICE)
	room.show_layout(ROOM.Layout.STRIP, ROOM.Companion.BOTH, Activity.WORK)
	_check(room.apartment_cat.is_sleeping() and room.apartment_dog.is_sleeping(), "office leaves apartment pets inactive")
	room.set_active(false)
	_check(not room.is_processing() and room.clock.is_stopped(), "hidden mini pets pause with the room")
	room.queue_free()


func _check_bed_transfers() -> void:
	for mode in [ROOM.Layout.ROOM, ROOM.Layout.STRIP]:
		var room := ROOM.new()
		root.add_child(room)
		room.show_layout(mode, ROOM.Companion.NONE, Activity.WORK)
		room.set_active(true)
		room.show_layout(mode, ROOM.Companion.NONE, Activity.SLEEP)
		_check(room.route.goal.x > ROOM.Apartment.BED.end.x and room.route.goal.y < ROOM.Apartment.BED.end.y,
			"bed route turns past the footboard to the right side")
		room._process(1.0)
		var motion := room._bed_motion
		_check(room.route.position == ROOM.Apartment.BED_ENTRY and motion.active(room.route),
			"the walker reaches the bed before sitting")
		room._process(0.6)
		var seated := motion.progress
		_check(seated > 0.25 and seated < 0.41, "the resident pauses at the edge before lifting the feet")
		room.show_layout(mode, ROOM.Companion.NONE, Activity.WORK)
		room._process(0.15)
		_check(motion.progress < seated and room.route.position == ROOM.Apartment.BED_ENTRY,
			"an interrupted sit reverses in place")
		room.show_layout(mode, ROOM.Companion.NONE, Activity.SLEEP)
		room._process(2.0)
		_check(motion.progress == 1.0 and not motion.active(room.route), "bed transfer finishes")
		room.show_layout(mode, ROOM.Companion.NONE, Activity.VIDEO)
		room._process(1.1)
		_check(room.route.position == ROOM.Apartment.BED_ENTRY and motion.progress > 0.25
			and motion.progress < 0.41, "getting up pauses on the bed edge before walking")
		if mode == ROOM.Layout.STRIP:
			_check(room.apartment_view() == ROOM.BEDROOM_VIEW, "the camera stays on the rising resident")
		room._process(4.0)
		_check(room.route.position == ROOM.Apartment.SOFA_ENTRY and motion.progress == 0.0,
			"the resident walks on after getting up")
		if mode == ROOM.Layout.STRIP:
			_check(room.apartment_view() == ROOM.LOUNGE_VIEW, "camera follows the walker into the lounge")
		room.set_active(false)
		room.free()
