extends RefCounted
## All positions are foot anchors in the full room's logical canvas.

const Activity := preload("res://scripts/activity_tracker.gd").Activity
const DESK := Vector2(76, 79)
const SOFA := Vector2(192, 77)
const BED := Vector2(32, 69)
const RUG := Vector2(151, 80)
const AISLE_Y := 81.0
const WALK_SPEED := 79.0
const FURNITURE_SPEED := 40.0

var position := DESK
var goal := DESK
var facing := 1
var distance_walked := 0.0
var _waypoints: Array[Vector2] = []


static func anchor_for(activity: int) -> Vector2:
	match activity:
		Activity.WORK:
			return DESK
		Activity.VIDEO, Activity.GAME, Activity.MUSIC:
			return SOFA
		Activity.REST, Activity.SLEEP:
			return BED
		_:
			return RUG


func snap_to(anchor: Vector2) -> void:
	_waypoints.clear()
	position = anchor
	goal = anchor
	facing = 1
	distance_walked = 0.0


## Halts in place, dropping any remaining waypoints.
func stop() -> void:
	_waypoints.clear()
	goal = position


func move_to(anchor: Vector2, aisle_y := AISLE_Y) -> void:
	move_through(anchor, [Vector2(position.x, aisle_y), Vector2(anchor.x, aisle_y)])


func move_through(anchor: Vector2, via: Array[Vector2]) -> void:
	if anchor == goal:
		return
	goal = anchor
	_waypoints.clear()
	if position.is_equal_approx(anchor):
		return
	for point in via:
		_append_waypoint(point)
	_append_waypoint(anchor)


func _append_waypoint(point: Vector2) -> void:
	var previous := position if _waypoints.is_empty() else _waypoints.back() as Vector2
	if not previous.is_equal_approx(point):
		_waypoints.append(point)


func is_moving() -> bool:
	return not _waypoints.is_empty()


func direction() -> Vector2:
	return position.direction_to(_waypoints[0]) if is_moving() else Vector2.ZERO


func advance(delta: float) -> void:
	var remaining := maxf(0.0, delta)
	while is_moving() and remaining > 0.0:
		var next := _waypoints[0]
		var offset := next - position
		var seconds := offset.length() / (WALK_SPEED if absf(offset.x) > 0.01 else FURNITURE_SPEED)
		if absf(offset.x) > 0.01:
			facing = 1 if offset.x > 0.0 else -1
		var before := position
		if remaining >= seconds:
			position = next
			_waypoints.pop_front()
		else:
			position += offset * (remaining / seconds)
		distance_walked += before.distance_to(position)
		remaining -= seconds
