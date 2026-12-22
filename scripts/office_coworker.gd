extends RefCounted

const Route := preload("res://scripts/room_route.gd")
enum Action { TYPE, READ, MOUSE, BROWSE, WINDOW, COFFEE, CHAT, RETURN, LEAVE_WINDOW, FIREWORKS }

var route := Route.new()
var random := RandomNumberGenerator.new()
var action := Action.READ
var remaining := 0.0
var elapsed := 0.0
var chat_cooldown := 0.0
var has_mug := false
var gazing_out := false
var coffee_drink := false


func reset(seat: Vector2) -> void:
	route.snap_to(seat)
	has_mug = false
	chat_cooldown = random.randf_range(8.0, 14.0)
	_begin(Action.TYPE, 3.0)


func take_over(previous: Route, seat: Vector2, aisle: float, holding_mug: bool, leaving_window: bool) -> void:
	route = previous
	has_mug = holding_mug
	chat_cooldown = random.randf_range(8.0, 14.0)
	if not route.is_moving() and route.position == seat:
		_begin(Action.TYPE, 3.0)
	else:
		_begin(Action.LEAVE_WINDOW if leaving_window else Action.RETURN, 0.4)
		route.move_to(seat, aisle)


func tick(delta: float, seat: Vector2, window: Vector2, chat_spot: Vector2, coffee: Vector2, aisle: float,
		player_at_window: bool, station_busy := false, window_reserved := false) -> void:
	if action == Action.FIREWORKS:
		return
	chat_cooldown = maxf(0.0, chat_cooldown - delta)
	if window_reserved or player_at_window:
		yield_lookout(seat, aisle)
	if (action == Action.CHAT and not player_at_window) or (action == Action.COFFEE and station_busy):
		_return_to_desk(seat, aisle)
	if route.is_moving():
		return
	if route.position == seat:
		has_mug = false
	elapsed += delta
	remaining -= delta
	if remaining > 0.0:
		return
	if player_at_window and chat_cooldown <= 0.0:
		_begin(Action.CHAT, 5.5)
		chat_cooldown = random.randf_range(35.0, 60.0)
		route.move_to(chat_spot, aisle)
		return
	if route.position != seat:
		_return_to_desk(seat, aisle)
		return
	var roll := random.randf()
	if roll < 0.42:
		_begin(Action.TYPE, random.randf_range(2.0, 5.0))
	elif roll < 0.64:
		_begin(Action.READ, random.randf_range(1.7, 3.0))
	elif roll < 0.81:
		_begin(Action.MOUSE, random.randf_range(1.0, 2.5))
	elif roll < 0.88:
		_begin(Action.BROWSE, random.randf_range(2.0, 4.0))
	elif roll < 0.95 and not player_at_window and not window_reserved:
		_begin(Action.WINDOW, random.randf_range(3.0, 6.0))
		has_mug = random.randf() < 0.5
		gazing_out = random.randf() < 0.5
		route.move_to(window, aisle)
	elif not station_busy:
		_begin(Action.COFFEE, 3.2)
		has_mug = true
		coffee_drink = random.randf() < 0.5
		route.move_to(coffee, aisle)
	else:
		_begin(Action.READ, 2.0)


func _begin(next: Action, seconds: float) -> void:
	action = next
	remaining = seconds
	elapsed = 0.0


func yield_lookout(seat: Vector2, aisle: float) -> void:
	if action == Action.WINDOW:
		_return_to_desk(seat, aisle)


func leave_chat(seat: Vector2, aisle: float) -> void:
	if action == Action.CHAT:
		_return_to_desk(seat, aisle)


func watch_fireworks(spot: Vector2, aisle: float) -> void:
	_begin(Action.FIREWORKS, 0.0)
	route.move_to(spot, aisle)


func leave_fireworks(seat: Vector2, aisle: float) -> void:
	if action == Action.FIREWORKS:
		_return_to_desk(seat, aisle)


func _return_to_desk(seat: Vector2, aisle: float) -> void:
	_begin(Action.LEAVE_WINDOW if action == Action.WINDOW else Action.RETURN, 0.4)
	route.move_to(seat, aisle)


func chatting() -> bool:
	return action == Action.CHAT and not route.is_moving()
