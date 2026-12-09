extends RefCounted
## Each pet keeps its own route and rest timer.

const Route := preload("res://scripts/room_route.gd")
const Activity := preload("res://scripts/activity_tracker.gd").Activity
const PetArt := preload("res://scripts/pet_art.gd")

const CAT_AISLE := 84.0
const DOG_AISLE := 85.0
const BED_TAKEOFF_X := 61.0
const FOOD_BOWL := Vector2(133, 81)
const WATER_BOWL := Vector2(149, 81)
const BOWL_SURFACE_OFFSET := Vector2(0, -0.9)
const CAT_STOPS := [Vector2(29, CAT_AISLE), Vector2(99, CAT_AISLE), Vector2(211, CAT_AISLE),
	Vector2(48, CAT_AISLE), Vector2(155, CAT_AISLE),
	Vector2(FOOD_BOWL.x - 8, CAT_AISLE), Vector2(WATER_BOWL.x - 8, CAT_AISLE)]
const DOG_STOPS := [Vector2(64, DOG_AISLE), Vector2(158, DOG_AISLE), Vector2(223, DOG_AISLE),
	Vector2(112, DOG_AISLE), Vector2(175, DOG_AISLE),
	Vector2(WATER_BOWL.x + 8, DOG_AISLE), Vector2(FOOD_BOWL.x + 8, DOG_AISLE)]
const TOY_STOP := 1
const PLAY_SECONDS := 5.5
enum Meal { NONE, FOOD, WATER }
enum Presence { HIDDEN, ENTERING, PRESENT, LEAVING }

var route := Route.new()
var pose := Activity.VIDEO
var presence := Presence.PRESENT
var _dog: bool
var _stops: Array
var _walk: Callable
var _stop := 0
var _rest_remaining: float
var _play_on_arrival := false
var _asleep := false
var _bed_landing := Vector2.INF
var _bed_takeoff := Vector2.INF
var _uses_bowls: bool
var visiting := false
## True while the pet walks over to the resident on its own initiative.
var seeking := false
var visit_facing := -1
var play_elapsed := -1.0
var greeting := -1.0


func _init(dog: bool, stops := [], walk := Callable()) -> void:
	_dog = dog
	_uses_bowls = stops.is_empty()
	_stops = (DOG_STOPS if dog else CAT_STOPS) if stops.is_empty() else stops
	_walk = walk
	_rest_remaining = 6.0 if dog else 3.5
	route.snap_to(_stops[0])


func is_dog() -> bool:
	return _dog


func is_sleeping() -> bool:
	return _asleep


func set_presence(wanted: bool, animated: bool, entrance: float, exit: float) -> void:
	if not animated:
		if wanted and presence != Presence.PRESENT:
			_reset_for_arrival(_stops[0].x)
			_bed_landing = Vector2.INF
			_bed_takeoff = Vector2.INF
			route.snap_to(_stops[_stop])
		elif not wanted:
			route.stop()
		presence = Presence.PRESENT if wanted else Presence.HIDDEN
		return
	if wanted and presence in [Presence.HIDDEN, Presence.LEAVING]:
		var from_outside := presence == Presence.HIDDEN
		_reset_for_arrival(entrance if from_outside else route.position.x)
		if from_outside:
			_bed_landing = Vector2.INF
			_bed_takeoff = Vector2.INF
			route.snap_to(Vector2(entrance, _stops[_stop].y))
		presence = Presence.ENTERING
		if _bed_landing.is_finite() and route.position.y < _bed_takeoff.y:
			route.move_through(_stops[_stop], _bed_exit_path())
		else:
			_move_to_stop()
	elif not wanted and presence in [Presence.PRESENT, Presence.ENTERING]:
		visiting = false
		seeking = false
		_play_on_arrival = false
		play_elapsed = -1.0
		greeting = -1.0
		_asleep = false
		pose = Activity.VIDEO
		presence = Presence.LEAVING
		if _walk.is_valid():
			_walk.call(route, Vector2(exit, _stops[0].y))
		else:
			var aisle := DOG_AISLE if _dog else CAT_AISLE
			if _bed_landing.is_finite() and route.position.y < aisle:
				route.move_through(Vector2(exit, aisle), _bed_exit_path())
			else:
				route.move_to(Vector2(exit, aisle), aisle)
	advance(0.0)


func _reset_for_arrival(near_x: float) -> void:
	_stop = 0
	for index in _stops.size() - (2 if _uses_bowls else 0):
		if absf(_stops[index].x - near_x) < absf(_stops[_stop].x - near_x):
			_stop = index
	_asleep = false
	visiting = false
	seeking = false
	_play_on_arrival = false
	play_elapsed = -1.0
	greeting = -1.0
	pose = Activity.VIDEO
	_rest_remaining = 6.0 if _dog else 3.5


func advance(delta: float) -> void:
	if presence == Presence.HIDDEN:
		return
	route.advance(delta)
	if not route.is_moving():
		if presence == Presence.ENTERING:
			presence = Presence.PRESENT
		elif presence == Presence.LEAVING:
			presence = Presence.HIDDEN


func _bed_exit_path() -> Array[Vector2]:
	var path: Array[Vector2] = [_bed_takeoff]
	if route.position.x <= _bed_landing.x:
		path.push_front(_bed_landing)
	return path


func set_asleep(asleep: bool, spot := Vector2.INF, landing := Vector2.INF) -> void:
	if presence != Presence.PRESENT or _asleep == asleep:
		return
	_asleep = asleep
	visiting = false
	seeking = false
	_play_on_arrival = false
	play_elapsed = -1.0
	_stop = 0
	pose = Activity.SLEEP if asleep else Activity.VIDEO
	_rest_remaining = 6.0 if _dog else 3.5
	var aisle := DOG_AISLE if _dog else CAT_AISLE
	if asleep and spot.is_finite():
		_bed_landing = landing
		if landing.is_finite():
			_bed_takeoff = Vector2(BED_TAKEOFF_X, aisle)
			route.move_through(spot, [Vector2(route.position.x, aisle), _bed_takeoff, landing])
		else:
			route.move_to(spot, aisle)
	elif not asleep and _bed_landing.is_finite() and route.position.y < aisle:
		route.move_through(_stops[0], _bed_exit_path())
	else:
		_move_to_stop()


func bed_jump_lift() -> float:
	if not _bed_landing.is_finite() or not route.is_moving():
		return 0.0
	var progress := (_bed_takeoff.y - route.position.y) / (_bed_takeoff.y - _bed_landing.y)
	if progress <= 0.0 or progress >= 1.0:
		return 0.0
	if absf(_bed_takeoff.lerp(_bed_landing, progress).x - route.position.x) > 0.1:
		return 0.0
	return sin(progress * PI) * _bed_takeoff.distance_to(_bed_landing) * 0.25


func tick(delta: float) -> void:
	if presence != Presence.PRESENT:
		return
	if not _asleep and _bed_landing.is_finite() and route.position.y >= _bed_takeoff.y:
		_bed_landing = Vector2.INF
	if _asleep or visiting or seeking or route.is_moving():
		return
	if _play_on_arrival:
		_play_on_arrival = false
		play_elapsed = 0.0
	elif play_elapsed >= 0.0:
		play_elapsed += delta
	_rest_remaining -= delta
	if _rest_remaining > 0.0:
		return
	_stop = (_stop + 1) % _stops.size()
	_move_to_stop()
	_play_on_arrival = _stop == TOY_STOP
	play_elapsed = -1.0
	pose = Activity.SLEEP if _stop % 2 != int(_dog) else Activity.VIDEO
	_rest_remaining = PLAY_SECONDS if _play_on_arrival else (8.0 if pose == Activity.SLEEP else 4.5)
	if _meal_at_stop() != Meal.NONE:
		_rest_remaining = 3.75


func _move_to_stop() -> void:
	var target: Vector2 = _stops[_stop]
	var meal := _meal_at_stop()
	if meal != Meal.NONE:
		var bowl := FOOD_BOWL if meal == Meal.FOOD else WATER_BOWL
		var facing := -1.0 if _dog else 1.0
		target = bowl + BOWL_SURFACE_OFFSET - Vector2(facing * 0.6, 0.0)
		target -= PetArt.meal_mouth_offset(_dog, _sprite_scale(), facing)
	if _walk.is_valid():
		_walk.call(route, target)
	else:
		route.move_to(target, DOG_AISLE if _dog else CAT_AISLE)


func _meal_at_stop() -> Meal:
	if not _uses_bowls or _stop < _stops.size() - 2:
		return Meal.NONE
	var food := (_stop == _stops.size() - 2) != _dog
	return Meal.FOOD if food else Meal.WATER


func current_meal() -> Meal:
	return Meal.NONE if route.is_moving() else reserved_meal()


func reserved_meal() -> Meal:
	return Meal.NONE if presence != Presence.PRESENT or _asleep or visiting or seeking else _meal_at_stop()


func serve_meal(meal: Meal) -> void:
	if meal == Meal.NONE or not _uses_bowls:
		return
	_stop = _stops.size() - 2 + int((meal == Meal.WATER) != _dog)
	_rest_remaining = 3.75
	_move_to_stop()


func _sprite_scale() -> float:
	return 0.49 if _dog else 0.45


## True while the pet is occupied with a meal or its toy and would rather not be called away.
func is_busy() -> bool:
	return reserved_meal() != Meal.NONE or play_elapsed >= 0.0


func can_play_together() -> bool:
	return presence == Presence.PRESENT and not (_asleep or visiting or seeking or _play_on_arrival or play_elapsed >= 0.0
		or _meal_at_stop() != Meal.NONE or (not route.is_moving() and pose == Activity.SLEEP))


func resume_after_play() -> void:
	route.stop()
	_move_to_stop()


## The pet drops what it is doing and walks along its aisle to `x` to ask the resident for attention.
func start_seek(x: float) -> void:
	var aisle := DOG_AISLE if _dog else CAT_AISLE
	seeking = true
	_play_on_arrival = false
	play_elapsed = -1.0
	route.move_to(Vector2(x, aisle), aisle)


## The pet holds its current spot for the resident to come over; `facing` turns it toward them.
func start_visit(facing: int) -> void:
	seeking = false
	visiting = true
	visit_facing = facing
	_play_on_arrival = false
	play_elapsed = -1.0
	route.stop()


func finish_visit() -> void:
	visiting = false
	seeking = false
	_stop = 0
	pose = Activity.VIDEO
	_rest_remaining = 6.0 if _dog else 3.5
	_move_to_stop()


func paint(canvas: CanvasItem, art: PetArt, beat: int, scale_factor := 1.0, offset := Vector2.ZERO,
		clip_x := Vector2.INF) -> void:
	var size := _sprite_scale() * scale_factor
	var foot := route.position + offset
	var meal := current_meal()
	if meal != Meal.NONE:
		var bowl := FOOD_BOWL if meal == Meal.FOOD else WATER_BOWL
		art.paint_meal(canvas, foot, bowl + offset, _dog, meal == Meal.WATER, beat, size)
		return
	if play_elapsed >= 0.0:
		art.paint_play(canvas, foot, _dog, route.facing, play_elapsed, size)
		return
	var moving := route.is_moving()
	if greeting >= 0.0 and not moving and not _asleep and not visiting and not seeking:
		var reaction := PetArt.PairPose.DOG_TILT if _dog else PetArt.PairPose.CAT_TAP
		if greeting >= 0.14 and greeting < 0.86:
			art.paint_pair(canvas, foot, _dog, route.facing, reaction, 0.0, sin(greeting * 18.0) * 0.045)
			return
	var at_visit := visiting and not moving
	var lift := bed_jump_lift()
	art.paint(canvas, foot, _dog, Activity.VIDEO if at_visit else pose,
		visit_facing if at_visit else route.facing, beat, moving, int(route.distance_walked / 2.5), size, lift,
		clip_x if presence != Presence.PRESENT else Vector2.INF)
