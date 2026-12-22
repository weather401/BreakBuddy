extends SceneTree

const Room := preload("res://scripts/room_art.gd")
const Touch := Room.SceneTouch
const Action := Room.Activity
const Pair := Room.PetArt.PairPose
const Meal := Room.ApartmentPet.Meal
var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _check(valid: bool, label: String) -> void:
	if not valid:
		failures.append(label)


func _check_bowl_moves() -> void:
	var room := Room.new()
	root.add_child(room)
	room.show_layout(Room.Layout.ROOM, Room.Companion.NONE, Action.WORK)
	room.set_active(true)
	var cat := room.apartment_cat
	var dog := room.apartment_dog
	for choice in [Room.Companion.CAT, Room.Companion.DOG, Room.Companion.BOTH]:
		room.show_layout(Room.Layout.ROOM, choice, Action.WORK)
		_check(room._bowl_move == Room.BowlMove.DELIVER and not room.has_pet_bowls()
			and cat.route.is_moving() and dog.route.is_moving(), "both deliver before feeding is enabled")
		for frame in 230:
			room._process(1.0 / 30)
		_check(room.has_pet_bowls() and room.scene_touch_at(cat.FOOD_BOWL) == Touch.FOOD_BOWL
			and room.scene_touch_at(dog.WATER_BOWL) == Touch.WATER_BOWL, "both bowls accessible after delivery")
		for pet in [cat, dog]:
			var wanted := Room._companion_includes(choice, pet.is_dog())
			_check(pet.presence == (pet.Presence.PRESENT if wanted else pet.Presence.HIDDEN),
				"only selected pets stay")
		var pet_sheet: WeakRef = weakref(Room.PetArt.WALK[0][0].atlas)
		room.show_layout(Room.Layout.ROOM, Room.Companion.NONE, Action.WORK)
		_check(pet_sheet.get_ref() != null, "keep pet atlas through bowl pickup")
		_check(room._bowl_move == Room.BowlMove.COLLECT and not room.has_pet_bowls(),
			"collect before leaving")
		var left_together := false
		for frame in 240:
			room._process(1.0 / 30)
			if room._bowl_move == Room.BowlMove.EXIT and cat.route.is_moving() and dog.route.is_moving():
				left_together = true
		_check(left_together and cat.presence == cat.Presence.HIDDEN and dog.presence == dog.Presence.HIDDEN,
			"both carry bowls outside")
		_check(pet_sheet.get_ref() == null, "release pet atlas after both pets exit")
	room.show_layout(Room.Layout.ROOM, Room.Companion.DOG, Action.WORK)
	room._process(0.25)
	room.show_layout(Room.Layout.ROOM, Room.Companion.NONE, Action.WORK)
	for frame in 270:
		room._process(1.0 / 30)
	_check(room._bowl_move == Room.BowlMove.NONE and cat.presence == cat.Presence.HIDDEN
		and dog.presence == dog.Presence.HIDDEN, "reversing delivery leaves nothing behind")
	room.queue_free()


func _run() -> void:
	_check_bowl_moves()
	var staff := preload("res://scripts/office_staff.gd")
	for x: float in staff.COLUMNS:
		var anchor := Vector2(x, 0.55)
		_check(staff.vertex(anchor, Vector2(1, 1), 0.19, 0.08, 0.06) == anchor,
			"chair stays fixed at the limit of typing and nodding")
	var hand := Vector2(1, 0.38)
	_check(staff.vertex(hand, Vector2(1, 0), 0, 0, 0) == hand, "left press leaves right wrist alone")
	_check(staff.vertex(hand, Vector2.ZERO, 0.19, 0, 0).x > 1.0, "right hand reaches mouse")
	var sitting := load(staff.SITTING) as Image
	for rect: Rect2 in staff.SEATS:
		_check(Rect2(Vector2.ZERO, sitting.get_size()).encloses(rect), "office pose fits atlas")
		_check(rect.position.y > sitting.get_height() * 0.5, "both layouts use the office wardrobe row")
	var stance_art := Room.OfficeArt
	var grid := Room.OfficeArt.new()
	for bounds in [Rect2(0, 0, 266, 105), Rect2(8, 4, 133, 52.5)]:
		grid._build_desk_grid(bounds)
		_check(grid._desk_indices.size() == 60 * 6 and grid._desk_points.size() == 78
			and grid._desk_points[0] == bounds.position and grid._desk_points[-1] == bounds.end,
			"one shared grid covers all 60 desk cells after changing layouts")
	_check(staff._indices.size() == 12 * 6, "both sleeves and torso share the 12 body cells")
	var sheet := (load(stance_art.STANDING_SHEET) as Texture2D).get_image()
	_check(stance_art.WALK_STAFF.size() == staff.SEATS.size() and stance_art.STANDING.size() == staff.SEATS.size(),
		"one office wardrobe per resident")
	for rect: Rect2 in stance_art.STANDING:
		for side in [-1, 1]:
			var heel := Vector2i(rect.get_center().x + side * 41, rect.end.y - 10)
			_check(sheet.get_pixelv(heel).a > 0.9, "both shoes reach the floor in the stationary pose")
	for layout in [Room.Layout.ROOM, Room.Layout.STRIP]:
		var room := Room.new()
		root.add_child(room)
		room.show_layout(layout, Room.Companion.BOTH, Action.WORK)
		room.set_active(true)
		var cat := room._scene_pet(Touch.CAT)
		var dog := room._scene_pet(Touch.DOG)
		var goal := cat.route.position + Vector2(20, 0)
		cat.route.move_through(goal, [])
		_check(room.activate_scene_touch(Touch.CAT), "walking cat accepts contact")
		room._process(0.24)
		var pause := cat.route.position
		_check(cat.greeting_pose() == Pair.CAT_TAP and cat.route.goal == goal, "cat reaches without losing route")
		room._process(0.48)
		_check(cat.route.position == pause and cat.greeting_pose() == Pair.CAT_GROOM, "cat grooms before returning")
		room._process(0.65)
		_check(cat.route.position != pause and cat.greeting < 0, "cat resumes")
		room.activate_scene_touch(Touch.DOG)
		room._process(0.2)
		_check(dog.greeting_pose() == Pair.DOG_BOW, "dog bows first")
		room._process(0.4)
		_check(dog.greeting_pose() == Pair.DOG_TILT and room._at_typing_desk(), "dog tilts without taking over work")
		room.show_layout(layout, Room.Companion.BOTH, Action.SLEEP, 0, true)
		_check(room._greeted_pet == null and dog.greeting < 0, "sleep cancels active greeting")
		room.activate_scene_touch(Touch.DOG)
		room._process(0.45)
		_check(dog.napping() and dog.greeting_pose() == Pair.ALERT, "sleeping dog stays asleep")
		room.show_layout(layout, Room.Companion.BOTH, Action.IDLE, 0, true)
		cat.route.advance(10)
		dog.route.advance(10)
		room.activate_scene_touch(Touch.WINDOW)
		room._process(0.55)
		_check(cat.glance_remaining > 0 and dog.glance_remaining == 0, "cat looks first")
		room._process(0.35)
		_check(dog.glance_remaining > 0, "dog follows")
		room.show_layout(layout, Room.Companion.BOTH, Action.WORK, 0, true)
		cat.route.snap_to(Vector2(125, 84) if layout == Room.Layout.ROOM else Vector2(25,46))
		room.activate_scene_touch(Touch.MUG)
		room._process(0.52)
		room._process(0.04)
		if layout == Room.Layout.ROOM:
			_check(cat.reserved_meal() == Meal.WATER, "nearby cat follows a sip")
			room._update_bowls()
			_check(room._bowl_fill[1] == 1.0, "water waits for arrival")
			cat.route.advance(10)
			room._update_bowls()
			_check(room._bowl_fill[1] < 1 and room._bowl_fill[1] > 0, "water declines on arrival")
		else:
			_check(cat.reserved_meal() == Meal.NONE, "mini layout has no invisible bowls")
		room.set_theme(Room.Themes.Style.OFFICE)
		room.show_layout(layout, Room.Companion.BOTH, Action.WORK, 0, true)
		_check(room.desk_sip < 0 and room._bowl_fill[1] == 0, "switch cancels sip")
		_check(room.activate_scene_touch(Touch.COWORKER) and not room.activate_scene_touch(Touch.COWORKER),
			"repeated taps cannot restart the greeting")
		var office := room.office
		office.tick_people(room.route, Action.WORK, 0, 0.5, layout == Room.Layout.ROOM)
		_check(office.greeting_nod(false) > 0.04 and office.greeting_nod(true) < 0.001, "colleague nods first")
		office.tick_people(room.route, Action.WORK, 0, 0.52, layout == Room.Layout.ROOM)
		_check(office.greeting_nod(true) > 0.03 and office.greeting_nod(false) < 0.001, "resident replies later")
		room.set_character(1)
		_check(office.selection_remaining > 0, "control switch highlights new workstation")
		office.tick_people(room.route, Action.WORK, 1, 1.5, layout == Room.Layout.ROOM)
		_check(office.selection_remaining == 0, "workstation highlight expires")
		room.set_active(false)
		_check(office.greeting_remaining == 0.0, "no stale greeting on restore")
		room.queue_free()
	await process_frame
	for issue in failures:
		push_error(issue)
	print("Companion motion: ", "PASS" if failures.is_empty() else "FAIL")
	quit(int(not failures.is_empty()))
