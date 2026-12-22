extends RefCounted
## Bed coordinates are in room units. Only the pillow, occupant and bedding move.
const Pose := preload("res://scripts/apartment_art.gd").Pose
const COLS := 24
const ROWS := 28
const SIZE := Vector2(52, 35)
var _frame_key: Array
var _sleep_key: Array
var _moving := PackedInt32Array()
var _rest := PackedVector2Array()
var _breathing := PackedFloat32Array()
var _chest := PackedFloat32Array()
var _fabric := PackedColorArray()
var uv := PackedVector2Array()
var indices := PackedInt32Array()
var points := PackedVector2Array()
var colors := PackedColorArray()


func _init() -> void:
	for y in ROWS + 1:
		for x in COLS + 1:
			var i := uv.size()
			uv.append(Vector2(float(x) / COLS, float(y) / ROWS))
			if x < COLS and y < ROWS:
				indices.append_array([i, i+1, i+COLS+1, i+1, i+COLS+2, i+COLS+1])
	points.resize(uv.size())
	colors.resize(uv.size())


func paint(canvas: CanvasItem, texture: Texture2D, area: Rect2, pose: int, girl: bool,
		seconds: float, lift: float, lamp: float) -> void:
	# Pet and weather frames can share the same bed simulation tick.
	var key := [area, pose, girl, seconds, lift, lamp]
	if key != _frame_key:
		update(pose, girl, seconds, lift, lamp, area)
		_frame_key = key
	RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), indices,
		points, colors, uv, [], [], texture.get_rid())


func update(pose: int, girl: bool, seconds: float, lift: float, lamp: float,
		area := Rect2(Vector2.ZERO, SIZE)) -> void:
	_frame_key = []
	var asleep := pose == Pose.DEFAULT
	var seated := pose in [Pose.BED_PHONE, Pose.BED_MUSIC, Pose.BED_HANDHELD]
	var breath := sin(TAU * seconds / (5.0 if asleep else 4.0))
	# For steady sleep only the cheek and quilt move with the breath.
	var geometry := [area, girl, lift, lamp]
	if asleep and geometry == _sleep_key:
		_breathe(breath)
		return
	_sleep_key = geometry if asleep else []
	_moving.clear()
	_rest.clear()
	_breathing.clear()
	_chest.clear()
	_fabric.clear()
	var head := Vector2(0, -0.54 * lift - 0.26 * breath)
	var hands := Vector2(0, -0.35 * lift)
	var roll := 0.0
	var tilt := 0.0
	match pose:
		Pose.BED_MUSIC:
			var rhythm := TAU * seconds / 1.5
			head += Vector2(0.68 * sin(rhythm), 0.38 * cos(2 * rhythm))
			roll = 0.08 * sin(rhythm - 0.4)
			hands.y -= 0.34 * maxf(0, cos(2 * rhythm + 0.6))
		Pose.BED_PHONE:
			# Bring the phone closer, pause to read, then relax the wrists.
			var t := fmod(seconds, 6.0)
			var read := smoothstep(0.5, 1.3, t) - smoothstep(3.8, 5.0, t)
			hands += Vector2(-0.48, -0.92) * read
			head += Vector2(-0.35, -0.3) * read
			roll = -0.044 * read
			tilt = 0.06 * sin(TAU * seconds / 3.0)
		Pose.BED_HANDHELD:
			var steer := sin(TAU * seconds / 3.0)
			var press := maxf(0, sin(TAU * seconds / 0.75)) * (0.5 + 0.5 * steer)
			hands += Vector2(0.52 * steer, -0.38 * press)
			tilt = 0.085 * steer + 0.045 * press
			head.x = 0.48 * sin(TAU * (seconds - 0.25) / 3.0)
			roll = 0.046 * steer

	# Register the front finials and lower rail across the different source drawings.
	var tall := seated and not girl
	var post := 0.63 if tall or (girl and pose == Pose.BED_HANDHELD) else 0.60
	var rail := 0.85 if tall or (girl and pose == Pose.BED_HANDHELD) else 0.83
	var warmth := Color.WHITE.lerp(Color(1.16, 1.01, 0.87), lamp)
	for i in uv.size():
		var p := uv[i]
		var x := p.x - 0.5
		var y := p.y
		var center := 1.0 - smoothstep(0.21, 0.37, absf(x))
		var cloth := (1.0 - smoothstep(0.32, 0.40, absf(x))) * (1.0 - smoothstep(0.71, 0.84, y))
		var pos := p * SIZE
		if y < post:
			pos.y = y * 21.0 / post
		elif y < rail:
			pos.y = 21.0 + (y - post) * 8.0 / (rail - post)
		else:
			pos.y = 29.0 + (y - rail) * 6.0 / (1.0 - rail)
		var shadow := 0.0
		if asleep:
			var cheek := (1.0 - smoothstep(0.13, 0.24, absf(p.x - 0.36))) * smoothstep(0.0, 0.20, y)
			cheek *= 1.0 - smoothstep(0.36, 0.55, y)
			var chest := (1.0 - smoothstep(0.05, 0.32, absf(x - 0.075))) * (1.0 - smoothstep(0.03, 0.33, absf(y - 0.46)))
			pos.y += cheek * ((y - 0.32) * 7.0 - 0.38 * lift) - chest * 0.32 * lift
			if cheek > 0 or chest > 0:
				_moving.append(i)
				_rest.append(area.position + pos * area.size / SIZE)
				_breathing.append((0.16 * cheek + 0.78 * chest) * area.size.y / SIZE.y)
				_chest.append(chest)
				_fabric.append(Color.WHITE.lerp(warmth, cloth))
		elif seated:
			# Give the face its original height. Foreshorten the quilt below the elbows.
			var crown := smoothstep(0.025, 0.115, y) if girl else 1.0
			var face := (1.0 - smoothstep(0.15, 0.24, absf(x))) * crown * (1.0 - smoothstep(0.32, 0.45, y))
			var grip := (1.0 - smoothstep(0.105, 0.205, absf(x))) * smoothstep(0.30, 0.39, y)
			grip *= 1.0 - smoothstep(0.48, 0.60, y)
			var spread := smoothstep(0.24, 0.42, y)
			var torso := lerpf(center, 1.0 - smoothstep(0.28, 0.415, absf(x)), spread)
			torso *= 1.0 - smoothstep(0.45, 0.80, y)
			torso *= 1.0 - smoothstep(0.30, 0.375, absf(x)) * smoothstep(0.46, 0.56, y)
			pos.y += torso * crown * (minf(y, 0.43) * (13.0 if tall else 8.0) - (1.65 if tall else 0.5))
			pos += face * (head + Vector2(-(y - 0.3) * 46, x * 52) * roll)
			pos += grip * (hands + Vector2(-(y - 0.44) * 40, x * 52) * tilt)
			shadow = torso * smoothstep(0.46, 0.56, y) * 0.16
		points[i] = area.position + pos * area.size / SIZE
		colors[i] = Color.WHITE.lerp(warmth, cloth) * Color(1-shadow, 1-shadow, 1-shadow)
	if asleep:
		_breathe(breath)


func _breathe(breath: float) -> void:
	for j in _moving.size():
		var i := _moving[j]
		points[i] = _rest[j] - Vector2(0, _breathing[j] * breath)
		var light := 1.0 - _chest[j] * (0.04 - 0.035 * breath)
		colors[i] = _fabric[j] * Color(light, light, light)
