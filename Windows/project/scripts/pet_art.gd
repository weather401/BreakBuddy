extends RefCounted

const Activity := preload("res://scripts/activity_tracker.gd").Activity
const FootContact := preload("res://scripts/foot_contact.gd")
const Cast := preload("res://scripts/cast_atlas.gd")
enum Frame { LOOK, BLINK, NAP, GREET }
static var STILL: Array:
	get:
		if STILL.is_empty():
			STILL = [
				Cast.row(Cast.PETS, [Rect2(27,65,265,193), Rect2(340,66,266,192), Rect2(654,112,257,154), Rect2(963,36,263,234)]),
				Cast.row(Cast.PETS, [Rect2(19,706,284,168), Rect2(333,706,279,168), Rect2(648,734,276,142), Rect2(961,654,251,228)]),
			]
		return STILL
static var WALK: Array:
	get:
		if WALK.is_empty():
			WALK = [
				Cast.row(Cast.PETS, [Rect2(27,362,270,197), Rect2(356,370,255,188), Rect2(662,368,264,191), Rect2(975,368,264,190)]),
				Cast.row(Cast.PETS, [Rect2(24,992,279,194), Rect2(346,993,269,192), Rect2(653,995,276,189), Rect2(975,993,263,193)]),
			]
		return WALK
enum Play { MEAL, BOW, POUNCE, SITTING }
static var ACTIONS: Array:
	get:
		if ACTIONS.is_empty():
			ACTIONS = [
				Cast.row(Cast.PLAY, [Rect2(28,64,312,262), Rect2(393,42,307,287), Rect2(722,49,389,243), Rect2(1122,31,309,306)]),
				Cast.row(Cast.PLAY, [Rect2(17,444,338,228), Rect2(381,405,333,267), Rect2(728,400,384,221), Rect2(1126,385,308,294)]),
			]
		return ACTIONS
const MEAL_MOUTH := [Vector2(0.795, 0.935), Vector2(0.825, 0.89)]
enum Pose { ALERT, SLEEP, WALK }
enum PairPose { ALERT, CAT_TAP, CAT_HOP, CAT_GROOM, DOG_BOW, DOG_POUNCE, DOG_TILT }
static var PAIR_POSES: Dictionary:
	get:
		if PAIR_POSES.is_empty():
			PAIR_POSES = {
				PairPose.CAT_TAP: STILL[0][Frame.GREET],
				PairPose.CAT_HOP: ACTIONS[0][Play.POUNCE],
				PairPose.CAT_GROOM: ACTIONS[0][Play.SITTING],
				PairPose.DOG_BOW: ACTIONS[1][Play.BOW],
				PairPose.DOG_POUNCE: ACTIONS[1][Play.POUNCE],
				PairPose.DOG_TILT: STILL[1][Frame.GREET],
			}
		return PAIR_POSES
const TARGET_SIZES := [Vector2(31, 22), Vector2(30, 16), Vector2(33, 24)]


func paint(canvas: CanvasItem, foot: Vector2, dog: bool, pose: int, facing: int,
		beat: int, moving: bool, gait: int, size_factor := 1.0, lift := 0.0, clip_x := Vector2.INF) -> void:
	var index := _pose_index(pose, moving)
	var blink := beat % 32 == 9
	var still := Frame.NAP if index == Pose.SLEEP else (Frame.BLINK if blink else Frame.LOOK)
	var texture: Texture2D = WALK[int(dog)][gait % 4] if moving else STILL[int(dog)][still]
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
	if not moving:
		_breathe(canvas, texture, target, source, beat, local_clip)
	else:
		paint_clipped(canvas, texture, target, Rect2(Vector2.ZERO, source), local_clip)

	canvas.draw_set_transform(Vector2.ZERO)


# Stretch on takeoff and gather the legs in flight instead of cycling the walk.
func paint_bed_jump(canvas: CanvasItem, foot: Vector2, dog: bool, facing: int,
		progress: float, size_factor: float) -> void:
	var tuck := progress >= 0.37 and progress < 0.69
	var frame: Texture2D = WALK[int(dog)][1 if tuck else 0]
	var width := 33.0 * size_factor
	var height := width * frame.get_height() / frame.get_width()
	var pitch := lerpf(-0.32, 0.16, smoothstep(0.12, 0.92, progress))
	canvas.draw_set_transform(foot, pitch * facing, Vector2(facing, 1))
	canvas.draw_texture_rect(frame, Rect2(-width * 0.5, -height, width, height), false)
	canvas.draw_set_transform(Vector2.ZERO)


func paint_bed_nap(canvas: CanvasItem, foot: Vector2, dog: bool, facing: int,
		progress: float, beat: int, scale_factor: float) -> void:
	var tucked := smoothstep(0.32, 0.85, progress)
	var dip := sin(PI * smoothstep(0.0, 0.28, progress))
	var width := 13.75 if dog else 12.5
	# Shadow follows the underside of the body. The paws stay planted as the back rises.
	canvas.draw_set_transform(foot, 0, Vector2(width * 0.56, 1.40) * scale_factor)
	canvas.draw_circle(Vector2(0, -0.26), 1.0, Color("#25172d32"))
	canvas.draw_circle(Vector2(0, -0.35), 0.82, Color("#24132943"))
	canvas.draw_set_transform(foot, 0, Vector2(facing, 1) * scale_factor)
	var stage := Frame.LOOK if progress < 0.32 else (Frame.BLINK if progress < 0.62 else Frame.NAP)
	var texture: AtlasTexture = STILL[int(dog)][stage]
	var height := lerpf(8.4 if dog else 9.3, 7.05 if dog else 7.5, tucked) - dip * 0.85
	var sink := 0.25 + 0.26 * tucked + 0.23 * dip
	var breath := sin(beat * TAU / 32.0) * (0.18 if dog else 0.14) * tucked
	# Only the rib cage breathes. Lower the chin toward the paws before the nap frame.
	var nod := smoothstep(0.28, 0.62, progress) * (1.0 - smoothstep(0.62, 0.90, progress))
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	var atlas_size := texture.atlas.get_size()
	for row in 2:
		for col in 5:
			var x := col * 0.25
			var y := sink
			if row == 0:
				y -= height + breath * (1.0 - smoothstep(0.25, 0.68, x))
				y += nod * smoothstep(0.4, 0.9, x)
			points.append(Vector2((x - 0.5) * width, y))
			uv.append((texture.region.position + texture.region.size * Vector2(x, row)) / atlas_size)
	RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), NAP_INDICES, points,
		PackedColorArray([Color.WHITE]), uv, [], [], texture.atlas.get_rid())
	canvas.draw_set_transform(Vector2.ZERO)


const NAP_INDICES := [0,1,5, 1,6,5, 1,2,6, 2,7,6, 2,3,7, 3,8,7, 3,4,8, 4,9,8]


# Lip positions in each trimmed walking frame, measured from the top left.
const WALK_MOUTH := [
	[Vector2(231, 102), Vector2(221, 93), Vector2(231, 93), Vector2(229, 97)],
	[Vector2(238, 91), Vector2(227, 88), Vector2(237, 88), Vector2(224, 91)],
]


func paint_carrier(canvas: CanvasItem, foot: Vector2, dog: bool, gait: int,
		dip: float, turn: float, clip_x: Vector2) -> Vector2:
	var inward := -1 if dog else 1
	var facing := inward if turn < 0.5 else -inward
	var sprite: Texture2D = WALK[int(dog)][gait % 4]
	var size := sprite.get_size() * ((16.2 if dog else 14.85) / sprite.get_width())
	size.x *= 1.0 - 0.28 * sin(PI * turn)
	var origin := Vector2(-size.x * 0.5, -size.y)
	var lip: Vector2 = WALK_MOUTH[int(dog)][gait % 4]
	FootContact.paint(canvas, foot, size.x * 0.65, clip_x)
	canvas.draw_set_transform(foot, 0, Vector2(facing, 1))
	var bounds := (clip_x - Vector2.ONE * foot.x) * facing
	var clip := Vector2(minf(bounds.x, bounds.y), maxf(bounds.x, bounds.y))
	# Compress into a crouch with the paws planted on the floor.
	var crouch := size * Vector2(1.0 + 0.035 * dip, 1.0 - 0.23 * dip)
	paint_clipped(canvas, sprite, Rect2(Vector2(origin.x, -crouch.y), crouch),
		Rect2(Vector2.ZERO, sprite.get_size()), clip)
	canvas.draw_set_transform(Vector2.ZERO)
	var mouth := Vector2(origin.x, -crouch.y) + crouch * lip / sprite.get_size()
	return foot + Vector2(mouth.x * facing, mouth.y)


func paint_play(canvas: CanvasItem, foot: Vector2, dog: bool, facing: int, seconds: float, scale_factor: float) -> void:
	var phase := fposmod(seconds, 1.25)
	var reaching := phase >= 0.25 and phase < 0.62
	var frame: Texture2D = ACTIONS[int(dog)][Play.POUNCE if reaching else Play.BOW]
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
		lift: float, motion: float, scale_factor := 1.0) -> void:
	if pose == PairPose.ALERT:
		paint(canvas, foot, dog, Activity.VIDEO, facing, 0, false, 0, (0.49 if dog else 0.45) * scale_factor)
		return
	var texture: Texture2D = PAIR_POSES[pose]
	var width := 16.0 if dog else (12.6 if pose == PairPose.CAT_GROOM else 15.2)
	width *= scale_factor
	var size := Vector2(width, width * texture.get_height() / texture.get_width())
	FootContact.paint(canvas, foot, width * 0.64)
	canvas.draw_set_transform((foot - Vector2(0, lift)).round(), motion * facing, Vector2(facing, 1))
	canvas.draw_texture_rect(texture, Rect2(Vector2(-width * 0.5, -size.y), size), false)
	canvas.draw_set_transform(Vector2.ZERO)


static func meal_mouth_offset(dog: bool, scale_factor: float, facing: float) -> Vector2:
	var sprite: Texture2D = ACTIONS[int(dog)][Play.MEAL]
	var size := sprite.get_size() * (33.0 * scale_factor / sprite.get_width())
	return (MEAL_MOUTH[int(dog)] - Vector2(0.5, 1.0)) * size * Vector2(facing, 1.0)


func paint_meal(canvas: CanvasItem, foot: Vector2, bowl: Vector2, dog: bool,
		drinking: bool, beat: int, scale_factor: float) -> void:
	var frame: Texture2D = ACTIONS[int(dog)][Play.MEAL]
	var width := 33.0 * scale_factor
	var height := width * frame.get_height() / frame.get_width()
	var phase := (beat + (3 if dog else 0)) % (4 if drinking else 8)
	var lift := (1.0 - cos(phase * TAU / (4.0 if drinking else 8.0))) * (0.25 if drinking else 0.45)
	var facing := signf(bowl.x - foot.x)
	FootContact.paint(canvas, foot, width * 0.64)
	canvas.draw_set_transform(foot, 0.0, Vector2(facing, 1.0))
	canvas.draw_texture_rect(frame, Rect2(-width * 0.5, -height - lift, width, height), false)
	canvas.draw_set_transform(Vector2.ZERO)
	if drinking and phase <= 1:
		canvas.draw_line(bowl + Vector2(-facing * 0.2, -0.95), bowl + Vector2(facing * 1.8, -0.95),
			Color("#c8ebed"), 0.65)


func _breathe(canvas: CanvasItem, texture: Texture2D, target: Rect2, source: Vector2, beat: int, clip_x: Vector2) -> void:
	var lower := floorf(source.y * 0.72)
	var y_split := target.position.y + target.size.y * (lower / source.y)
	var lift := sin(beat * TAU / 32.0) * 0.40
	var top := Rect2(target.position - Vector2(0, lift), Vector2(target.size.x, y_split - target.position.y + lift))
	paint_clipped(canvas, texture, top, Rect2(0, 0, source.x, lower), clip_x)
	paint_clipped(canvas, texture, Rect2(target.position.x, y_split, target.size.x, target.end.y - y_split),
		Rect2(0, lower, source.x, source.y - lower), clip_x)


func _pose_index(pose: int, moving: bool) -> int:
	if moving:
		return Pose.WALK
	return Pose.SLEEP if pose in [Activity.REST, Activity.SLEEP] else Pose.ALERT


func paint_clipped(canvas: CanvasItem, texture: Texture2D, target: Rect2, source: Rect2, clip_x: Vector2) -> void:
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



static func release_frames() -> void:
	STILL = []
	WALK = []
	ACTIONS = []
	PAIR_POSES = {}
