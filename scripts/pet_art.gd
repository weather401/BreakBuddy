extends RefCounted

const Activity := preload("res://scripts/activity_tracker.gd").Activity
const FootContact := preload("res://scripts/foot_contact.gd")
const CAT := [
	preload("res://art/reference_01/cat_alert.png"),
	preload("res://art/reference_01/cat_sleep_plain.png"),
	preload("res://art/reference_01/cat_walk.png"),
]
const DOG := [
	preload("res://art/reference_01/dog_alert.png"),
	preload("res://art/reference_01/dog_sleep_plain.png"),
	preload("res://art/reference_01/dog_walk.png"),
]
const CAT_PLAY := [
	preload("res://art/reference_01/cat_play_ready.png"),
	preload("res://art/reference_01/cat_play_paw.png"),
]
const DOG_PLAY := [
	preload("res://art/reference_01/dog_play_ready.png"),
	preload("res://art/reference_01/dog_play_paw.png"),
]
const MEAL_POSES := [
	preload("res://art/apartment/pets/cat_meal.png"),
	preload("res://art/apartment/pets/dog_meal.png"),
]
const MEAL_MOUTH := [Vector2(0.84, 0.935), Vector2(0.86, 0.84)]
enum Pose { ALERT, SLEEP, WALK }
enum PairPose { ALERT, CAT_TAP, CAT_HOP, CAT_GROOM, DOG_BOW, DOG_POUNCE, DOG_TILT }
const PAIR_POSES := {
	PairPose.CAT_TAP: preload("res://art/apartment/pets/cat_pair_tap.png"),
	PairPose.CAT_HOP: preload("res://art/apartment/pets/cat_pair_hop.png"),
	PairPose.CAT_GROOM: preload("res://art/apartment/pets/cat_pair_groom.png"),
	PairPose.DOG_BOW: DOG_PLAY[0],
	PairPose.DOG_POUNCE: preload("res://art/apartment/pets/dog_pair_pounce.png"),
	PairPose.DOG_TILT: preload("res://art/apartment/pets/dog_pair_tilt.png"),
}
const TARGET_SIZES := [Vector2(31, 22), Vector2(30, 16), Vector2(33, 24)]


func paint(canvas: CanvasItem, foot: Vector2, dog: bool, pose: int, facing: int,
		beat: int, moving: bool, gait: int, size_factor := 1.0, lift := 0.0, clip_x := Vector2.INF) -> void:
	var index := _pose_index(pose, moving)
	var texture: Texture2D = (DOG if dog else CAT)[index]
	var source := texture.get_size()
	var limits: Vector2 = TARGET_SIZES[index] * size_factor
	var ratio := minf(limits.x / source.x, limits.y / source.y)
	var dimensions := (source * ratio).round()
	var bob := 0.0
	if not moving and pose == Activity.MUSIC:
		bob = -1.0 if beat % 6 >= 3 else 0.0

	if lift <= 0.0:
		FootContact.paint(canvas, foot, dimensions.x * 0.65, clip_x)
	foot.y -= lift
	var target := Rect2(Vector2(roundf(-dimensions.x / 2), bob - dimensions.y), dimensions)
	canvas.draw_set_transform(foot.round(), 0, Vector2(facing, 1))
	var local_clip := Vector2.INF
	if clip_x.is_finite():
		local_clip = (clip_x - Vector2.ONE * roundf(foot.x)) * facing
		local_clip = Vector2(minf(local_clip.x, local_clip.y), maxf(local_clip.x, local_clip.y))
	if moving and lift <= 0.0:
		_stride(canvas, texture, target, source, gait, local_clip)
	elif index == Pose.SLEEP:
		_sleep(canvas, texture, target, source, beat)
	elif local_clip.is_finite():
		_paint_clipped(canvas, texture, target, Rect2(Vector2.ZERO, source), local_clip)
	else:
		canvas.draw_texture_rect(texture, target, false)

	canvas.draw_set_transform(Vector2.ZERO)


func paint_play(canvas: CanvasItem, foot: Vector2, dog: bool, facing: int, seconds: float, scale_factor: float) -> void:
	var phase := fposmod(seconds, 1.25)
	var reaching := phase >= 0.25 and phase < 0.62
	var frame: Texture2D = (DOG_PLAY if dog else CAT_PLAY)[int(reaching)]
	var size := (frame.get_size() * (32.0 * scale_factor / frame.get_width())).round()
	FootContact.paint(canvas, foot, size.x * 0.67)
	canvas.draw_set_transform(foot.round(), 0, Vector2(facing, 1))
	var roll := smoothstep(0.35, 0.73, phase) * (1.0 - smoothstep(0.79, 1.25, phase))
	var toy_x := size.x * 0.52 + 1.0 + roll * 3.5
	var bounce := sin(smoothstep(0.37, 0.81, phase) * PI) * 1.35 if dog else 0.0
	canvas.draw_rect(Rect2(toy_x - 1.6, -0.6, 3.2, 0.6), Color("#3d273654"))
	if dog:
		var ball := Vector2(toy_x, -1.9 - bounce)
		canvas.draw_circle(ball, 1.9, Color("#253f44"))
		canvas.draw_circle(ball - Vector2(0.15, 0.18), 1.45, Color("#67a8a9"))
		canvas.draw_rect(Rect2(ball - Vector2(0.7, 0.94), Vector2(0.85, 0.55)), Color("#c7e5d4"))
	else:
		canvas.draw_circle(Vector2(toy_x, -1.55), 1.7, Color("#674b51"))
		canvas.draw_circle(Vector2(toy_x, -1.65), 1.25, Color("#d6a39d"))
		canvas.draw_circle(Vector2(toy_x + 0.4, -2.55), 0.62, Color("#eed0b9"))
		canvas.draw_polyline(PackedVector2Array([
			Vector2(toy_x + 1.0, -0.7), Vector2(toy_x + 2.35, -0.5), Vector2(toy_x + 2.8, -1.2)
		]), Color("#966363"), 0.65)
	canvas.draw_texture_rect(frame, Rect2(Vector2(roundf(-size.x * 0.56), -size.y), size), false)
	canvas.draw_set_transform(Vector2.ZERO)


func paint_pair(canvas: CanvasItem, foot: Vector2, dog: bool, facing: int, pose: PairPose,
		lift: float, motion: float) -> void:
	if pose == PairPose.ALERT:
		paint(canvas, foot, dog, Activity.VIDEO, facing, 0, false, 0, 0.49 if dog else 0.45)
		return
	var texture: Texture2D = PAIR_POSES[pose]
	var width := 16.0 if dog else (12.6 if pose == PairPose.CAT_GROOM else 15.2)
	var size := Vector2(width, width * texture.get_height() / texture.get_width())
	FootContact.paint(canvas, foot, width * 0.64)
	canvas.draw_set_transform((foot - Vector2(0, lift)).round(), motion * facing, Vector2(facing, 1))
	canvas.draw_texture_rect(texture, Rect2(Vector2(-width * 0.5, -size.y), size), false)
	canvas.draw_set_transform(Vector2.ZERO)


static func meal_mouth_offset(dog: bool, scale_factor: float, facing: float) -> Vector2:
	var sprite: Texture2D = MEAL_POSES[int(dog)]
	var size := sprite.get_size() * (33.0 * scale_factor / sprite.get_width())
	return (MEAL_MOUTH[int(dog)] - Vector2(0.5, 1.0)) * size * Vector2(facing, 1.0)


func paint_meal(canvas: CanvasItem, foot: Vector2, bowl: Vector2, dog: bool,
		drinking: bool, beat: int, scale_factor: float) -> void:
	var frame: Texture2D = MEAL_POSES[int(dog)]
	var width := 33.0 * scale_factor
	var height := width * frame.get_height() / frame.get_width()
	var lift := 0.6 if beat % 4 < 2 else 0.0
	var facing := signf(bowl.x - foot.x)
	FootContact.paint(canvas, foot, width * 0.64)
	canvas.draw_set_transform(foot, 0.0, Vector2(facing, 1.0))
	canvas.draw_texture_rect(frame, Rect2(-width * 0.5, -height - lift, width, height), false)
	canvas.draw_set_transform(Vector2.ZERO)
	if drinking and beat % 4 >= 2:
		canvas.draw_line(bowl + Vector2(-facing * 0.2, -0.95), bowl + Vector2(facing * 1.8, -0.95),
			Color("#c8ebed"), 0.65)


func _sleep(canvas: CanvasItem, texture: Texture2D, target: Rect2, source: Vector2, beat: int) -> void:
	var lower := floorf(source.y * 0.72)
	var y_split := target.position.y + target.size.y * (lower / source.y)
	var lift := sin(beat * TAU / 32.0) * 0.40
	var top := Rect2(target.position - Vector2(0, lift), Vector2(target.size.x, y_split - target.position.y + lift))
	canvas.draw_texture_rect_region(texture, top, Rect2(0, 0, source.x, lower))
	canvas.draw_texture_rect_region(texture, Rect2(target.position.x, y_split, target.size.x, -y_split),
		Rect2(0, lower, source.x, source.y - lower))


func _pose_index(pose: int, moving: bool) -> int:
	if moving or pose == Activity.IDLE:
		return Pose.WALK
	return Pose.SLEEP if pose in [Activity.REST, Activity.SLEEP] else Pose.ALERT


func _stride(canvas: CanvasItem, texture: Texture2D, target: Rect2, source: Vector2, gait: int,
		clip_x := Vector2.INF) -> void:
	var split_source := floorf(source.y * 0.77)
	var split_target := roundf(target.size.y * 0.77)
	var phase: float = [-1.0, 0.0, 1.0, 0.0][gait % 4]
	_paint_clipped(canvas, texture, Rect2(target.position, Vector2(target.size.x, split_target)),
		Rect2(Vector2.ZERO, Vector2(source.x, split_source)), clip_x)
	_paint_clipped(canvas, texture, Rect2(target.position + Vector2(phase, split_target),
		Vector2(target.size.x, target.size.y - split_target)),
		Rect2(Vector2(0, split_source), Vector2(source.x, source.y - split_source)), clip_x)


func _paint_clipped(canvas: CanvasItem, texture: Texture2D, target: Rect2, source: Rect2, clip_x: Vector2) -> void:
	if clip_x.is_finite():
		var left := maxf(clip_x.x, target.position.x)
		var right := minf(clip_x.y, target.end.x)
		if right <= left:
			return
		var ratio := source.size.x / target.size.x
		source.position.x += (left - target.position.x) * ratio
		source.size.x = (right - left) * ratio
		target.position.x = left
		target.size.x = right - left
	canvas.draw_texture_rect_region(texture, target, source)

