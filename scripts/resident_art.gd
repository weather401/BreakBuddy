extends RefCounted
## Each pose shares a foot or seated anchor with the furniture in RoomArt.

enum Character { BOY, GIRL }
const CHARACTER_TITLES := ["男孩", "女孩"]
const Activity := preload("res://scripts/activity_tracker.gd").Activity
const IDLE := preload("res://art/resident/idle.png")
const BOY_POSES := [
	preload("res://art/resident/work_seated.png"),
	preload("res://art/resident/video.png"),
	preload("res://art/resident/game.png"),
	preload("res://art/resident/rest.png"),
	IDLE,
	preload("res://art/resident/sleep.png"),
	preload("res://art/resident/music.png"),
]
const GIRL_POSES := [
	preload("res://art/resident/girl/work.png"),
	preload("res://art/resident/girl/video.png"),
	preload("res://art/resident/girl/game.png"),
	preload("res://art/resident/girl/rest.png"),
	preload("res://art/resident/girl/idle.png"),
	preload("res://art/resident/girl/sleep.png"),
	preload("res://art/resident/girl/music.png"),
]
# Contact, passing, opposite contact, opposite passing.
const SIDE_WALK := [
	[preload("res://art/resident/boy/side_0.png"), preload("res://art/resident/boy/side_1.png"),
		preload("res://art/resident/boy/side_2.png"), preload("res://art/resident/boy/side_3.png")],
	[preload("res://art/resident/girl/side_0.png"), preload("res://art/resident/girl/side_1.png"),
		preload("res://art/resident/girl/side_2.png"), preload("res://art/resident/girl/side_3.png")],
]
const DEPTH_WALK := [
	[preload("res://art/resident/boy/front_0.png"), preload("res://art/resident/boy/front_1.png"),
		preload("res://art/resident/boy/back_0.png"), preload("res://art/resident/boy/back_1.png")],
	[preload("res://art/resident/girl/front_0.png"), preload("res://art/resident/girl/front_1.png"),
		preload("res://art/resident/girl/back_0.png"), preload("res://art/resident/girl/back_1.png")],
]
const STANDING_HEIGHT := 39.0
const HEIGHTS := [31.0, 28.0, 35.0, 22.0, STANDING_HEIGHT, 22.0, 31.0]
const STRIDE_DISTANCE := 32.0
const DEPTH_STRIDE_DISTANCE := 17.0
# Grip locations in the source frames, in the same order as the walk sprites.
const SIDE_GRIPS := [
	[Vector2(91, 113), Vector2(76, 110), Vector2(87, 116), Vector2(77, 107)],
	[Vector2(100, 111), Vector2(91, 109), Vector2(96, 113), Vector2(90, 104)],
]
const DEPTH_GRIPS := [
	[Vector2(21, 118), Vector2(20, 114), Vector2(13, 128), Vector2(14, 115)],
	[Vector2(22, 119), Vector2(22, 116), Vector2(13, 128), Vector2(15, 115)],
]

var character := Character.BOY


static func character_from_setting(value: Variant) -> Character:
	return Character.GIRL if value is int and value == Character.GIRL else Character.BOY


static func walk_phase(distance: float, stride: float) -> int:
	return floori(fposmod(distance, stride) * 4.0 / stride)


func walking_frame(distance: float, direction: Vector2) -> Texture2D:
	if absf(direction.y) > absf(direction.x):
		var offset := 2 if direction.y < 0.0 else 0
		return DEPTH_WALK[character][offset + walk_phase(distance, DEPTH_STRIDE_DISTANCE) / 2]
	return SIDE_WALK[character][walk_phase(distance, STRIDE_DISTANCE)]


static func walking_facing(distance: float, direction: Vector2, facing: int) -> int:
	if absf(direction.y) <= absf(direction.x):
		return facing
	# In the forward pair, both source drawings lead with the same foot.
	return -1 if direction.y > 0.0 and walk_phase(distance, DEPTH_STRIDE_DISTANCE) >= 2 else 1


func paint(canvas: CanvasItem, foot: Vector2, activity: int, facing: int, beat: int,
		moving: bool, distance: float, scale_factor: float, direction := Vector2.ZERO,
		rotation := 0.0, work_music := false, held_item: Texture2D = null) -> void:
	var poses := GIRL_POSES if character == Character.GIRL else BOY_POSES
	var frame: Texture2D = poses[activity]
	var height: float = HEIGHTS[activity]
	var grip := Vector2.ZERO
	if moving:
		frame = walking_frame(distance, direction)
		var depth := absf(direction.y) > absf(direction.x)
		var stride := DEPTH_STRIDE_DISTANCE if depth else STRIDE_DISTANCE
		var phase := walk_phase(distance, stride)
		height = STANDING_HEIGHT - (1.0 if phase % 2 == 0 else 0.0)
		facing = walking_facing(distance, direction, facing)
		if depth:
			grip = DEPTH_GRIPS[character][(2 if direction.y < 0.0 else 0) + phase / 2]
		else:
			grip = SIDE_GRIPS[character][phase]
	elif activity in [Activity.REST, Activity.SLEEP, Activity.MUSIC] and beat % 8 >= 4:
		height += 1.0
	var dimensions := (frame.get_size() * (height * scale_factor / frame.get_height())).round()
	var origin := Vector2(roundf(-dimensions.x / 2.0), -dimensions.y)
	canvas.draw_set_transform(foot.round(), rotation, Vector2(facing, 1.0))
	canvas.draw_texture_rect(frame, Rect2(origin, dimensions), false)
	if moving and held_item != null:
		var hand := origin + dimensions * grip / frame.get_size()
		var item_height := 4.15 * scale_factor
		var item_size := Vector2(item_height * held_item.get_width() / held_item.get_height(), item_height)
		canvas.draw_texture_rect(held_item, Rect2(hand - item_size * Vector2(0.50, 0.83), item_size), false)
	var girl := character == Character.GIRL
	if not moving and activity == Activity.WORK and work_music:
		var hair := Rect2(origin + dimensions * Vector2(0.17, 0.025),
			dimensions * Vector2(0.66, 0.35 if girl else 0.31))
		paint_headphones(canvas, hair, false, girl, true)
	canvas.draw_set_transform(Vector2.ZERO)


static func paint_headphones(canvas: CanvasItem, head: Rect2, side: bool, girl: bool,
		desk_fit := false, tint := Color.WHITE) -> void:
	var origin := head.position
	var size := head.size
	var band := PackedVector2Array([
		origin + size * Vector2(0.07 if not side else 0.18, 0.69),
		origin + size * Vector2(0.09 if not side else 0.22, 0.32),
		origin + size * Vector2(0.21 if not side else 0.40, 0.10),
		origin + size * Vector2(0.68, 0.045),
	])
	if not side:
		band.append(origin + size * Vector2(0.88, 0.23))
		band.append(origin + size * Vector2(0.96, 0.69))
	var edge := Color("#28212b")
	var shell := Color("#f0ceb6") if girl else Color("#b9c7d6")
	var trim := Color("#a06f6b") if girl else Color("#657487")
	var weight := size.x * (0.10 if desk_fit else 0.19)
	if desk_fit:
		shell = Color("#c19b8d") if girl else Color("#8593a0")
		trim = Color("#72595a") if girl else Color("#4e5c68")
	edge *= tint
	shell *= tint
	trim *= tint
	canvas.draw_polyline(band, edge, weight)
	canvas.draw_polyline(band, shell, weight * 0.54)
	var cups := [Vector2(0.25, 0.70)] if side else [Vector2(0.07, 0.71), Vector2(0.94, 0.71)]
	for cup: Vector2 in cups:
		var center := origin + size * cup
		var rim := Vector2(weight * 1.63, size.y * (0.24 if desk_fit else 0.32))
		canvas.draw_rect(Rect2(center - rim * 0.5, rim), edge)
		var pad := rim * Vector2(0.72, 0.78)
		canvas.draw_rect(Rect2(center - pad * 0.5, pad), trim if not side else shell)
		var shine := pad * Vector2(0.64, 0.29)
		canvas.draw_rect(Rect2(center - Vector2(shine.x * 0.50, pad.y * 0.38), shine), shell)
