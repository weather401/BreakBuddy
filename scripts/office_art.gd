extends RefCounted

const Activity := preload("res://scripts/activity_tracker.gd").Activity
const Weather := preload("res://scripts/window_weather.gd").Condition
const WindowScene := preload("res://scripts/window_scene.gd")
const Atmosphere := preload("res://scripts/room_atmosphere.gd")
const Lighting := preload("res://scripts/office_lighting.gd")
const Resident := preload("res://scripts/resident_art.gd")
const Coworker := preload("res://scripts/office_coworker.gd")
const Route := preload("res://scripts/room_route.gd")
const DrinkStation := preload("res://scripts/office_drink_station.gd")
const ApartmentWater := preload("res://scripts/apartment_water.gd")
const Accents := preload("res://scripts/living_accents.gd")
const FootContact := preload("res://scripts/foot_contact.gd")
const FurnishingArt := preload("res://scripts/furnishing_art.gd")
const BREAK_ART := "res://art/office/coffee_break.png"
const EMPTY_CHAIR := Rect2(136, 51, 212, 268)
const BACKDROP_PATH := "res://art/office/studio_shell.png"
const COMPACT_SHELL := "res://art/office/studio_compact_shell.png"
const DESKS := "res://art/office/studio_full_desks.png"
const COMPACT_DESKS := "res://art/office/studio_desks.png"
const WORKSTATION := Rect2(74.5, 15.5, 133, 52.5)
# The panoramas already include full cloud cover. Keep only a faint moving layer.
const CLOUD_DRIFT_OPACITY := 0.18
const DUSK_SKYLINE := "res://art/office/skyline_dusk.png"
const CABINET_PLANT := Rect2(244.4, 35.6, 9.0, 17.75)
const TASK_LAMP_RECTS := [Rect2(121.6, 27.3, 9.3, 17.6), Rect2(183.6, 27.3, 9.3, 17.6)]
const SLEEP_MARK := preload("res://art/reference_01/sleep_mark.png")
const INBETWEENS := "res://art/office/lounge_inbetweens.png"
const REST_LINKS := [
	[Rect2(80,20,185,332), Rect2(396,23,186,329), Rect2(691,48,327,293), Rect2(1071,88,326,225)],
	[Rect2(80,731,181,334), Rect2(395,731,192,339), Rect2(700,750,317,296), Rect2(1075,793,318,235)],
]
const LOUNGE := "res://art/office/lounge_motion.png"
# Indexed by outfit, then upright, leaning, curled and asleep.
const REST_POSES := [
	[Rect2(95, 23, 172, 331), Rect2(383, 32, 265, 324), Rect2(717, 48, 314, 284), Rect2(1081, 86, 319, 220)],
	[Rect2(95, 732, 170, 339), Rect2(396, 737, 265, 334), Rect2(725, 755, 314, 289), Rect2(1090, 793, 313, 228)],
]
const WINDOW_FLOOR := Rect2(198.5, 41.25, 43, 27.0)
# Pose and attachment coordinates are measured against the original artwork.
const WALK_SOURCE_SIZE := Vector2(1448, 1086)
const StaffArt := preload("res://scripts/office_staff.gd")
const WALK_STAFF := ["res://art/office/navy_motion.png", "res://art/office/coral_motion.png"]
# Rear standing poses share the same floor line. Leave room for two viewers.
const STANDING_SHEET := "res://art/office/window_stance.png"
const STANDING := [Rect2(233, 262, 320, 752), Rect2(715, 262, 292, 752)]
const STAND_HEIGHT := 37.5
# Each crop is centred on the heels, independent of the head and cup.
const GAZE_SHEET := "res://art/office/window_gaze.png"
const GAZE_FRAMES := [
	[Rect2(254, 33, 272, 560), Rect2(734, 33, 256, 560)],
	[Rect2(254, 643, 272, 560), Rect2(734, 643, 256, 560)],
]
# Four side steps, two front, two rear, then listen/speak with and without a mug.
const MOTION := [
	[Rect2(108, 12, 172, 310), Rect2(475, 12, 150, 310), Rect2(832, 12, 172, 310), Rect2(1199, 12, 150, 310),
		Rect2(116, 372, 147, 309), Rect2(478, 372, 147, 309), Rect2(840, 372, 146, 309), Rect2(1202, 372, 147, 309),
		Rect2(111, 733, 152, 330), Rect2(473, 733, 172, 330), Rect2(835, 733, 151, 330), Rect2(1197, 733, 152, 330)],
	[Rect2(108, 10, 165, 318), Rect2(473, 10, 142, 318), Rect2(831, 10, 167, 318), Rect2(1197, 10, 142, 318),
		Rect2(109, 368, 145, 322), Rect2(471, 368, 145, 322), Rect2(833, 369, 145, 321), Rect2(1195, 369, 145, 321),
		Rect2(111, 734, 143, 327), Rect2(473, 734, 161, 328), Rect2(835, 734, 143, 327), Rect2(1197, 734, 142, 327)],
]
# Foot centre measured independently of the gesture. Values are in source pixels.
const WALK_GRIPS := [Vector2(0.77, 0.53), Vector2(0.77, 0.55), Vector2(0.77, 0.53), Vector2(0.77, 0.55),
	Vector2(0.71, 0.53), Vector2(0.71, 0.53), Vector2(0.84, 0.63), Vector2(0.84, 0.63)]
const CHAT_PIVOTS := [[76, 76, 76, 76], [71, 71, 71, 71]]
const SEATED_HEIGHT := 35.0
const DESK_SIP_STAND := 0.22
const DESK_SIP_PICKUP := 0.70
const DESK_SIP_RAISE := 1.02
const DESK_SIP_LOWER := 1.79
const DESK_SIP_SET_DOWN := 2.09
const DESK_SIP_SIT := 2.57
const DESK_SIP_SECONDS := 2.79
const DESK_TYPING_BEATS := [0, 1, 2, 3, 4, 8, 9, 10, 15, 16, 17, 18, 19, 20, 28, 29, 32, 33, 34]
const SIZE := Vector2(280, 88)
const COMPACT_CANVAS_SIZE := Vector2i(126, 64)
const COMPACT_VIEW_WIDTH := 142.0
const ART := Rect2(2, 6, 276, 79)
const SEATS := [Vector2(110, 68), Vector2(172, 68)]
const COFFEE := Vector2(18, 65)
const SOFA_REST := Vector2(47, 65.5)
const SOFA_SIT_SECONDS := 0.40
const SOFA_LIE_SECONDS := 0.82
const MUG_SET_DOWN_SECONDS := 0.35
const CHAT_TURN_SECONDS := 1.65
# The open floor between the right desk and the cabinet is directly in front of the glass.
const WINDOW_BREAK := Vector2(219, 65)
# Stand a step forward of the cabinet, beyond the reach of both chat poses.
const COWORKER_CHAT := Vector2(246, 68)
const COWORKER_FIREWORKS_CHANCE := 0.42
# The outer edge of the open window floor stays clear of both desks and the planter.
const COWORKER_FIREWORKS_SPOT := Vector2(235.0, 69.0)
const DESK_CUPS := [Rect2(97, 42.1, 5.2, 4.6), Rect2(159, 42.1, 5.2, 4.6)]
const AISLE_Y := 77.0
const MINI_AISLE_Y := 69.5
const WINDOW := Rect2(73, 7, 193, 34)
const COMPACT_WINDOW := Rect2(73, 7, 129.5, 34)
const LOOKOUT_WINDOW := Rect2(141, 7, 125, 34)
const WINDOW_PANES := 5
const COMPACT_WINDOW_PANES := 3
const FRAME_SIDE := 1.0
const MULLION_WIDTH := 1.5
const FRAME_COLOR := Color("#405565")
const FRAME_HIGHLIGHT := Color("#75909e")
const WALL_EDGE_WIDTH := 2
const FLOOR_EDGE_WIDTH := 3
const FLOOR_EDGE_START := 64.0

static var _glazing: Dictionary[Vector4i, Image] = {}
static var _leaf_mask: Image
static var _chair: ImageTexture
static var _last_used: Dictionary[String, int] = {}
static var _pixel_parts := {}
static var _atlas_images := {}
static var _detail_textures: Dictionary[String, Texture2D] = {}

var _masks: Dictionary[Vector2i, Image] = {}
var transition := preload("res://scripts/office_transition.gd").new()
var coworker := Coworker.new()
var elapsed := 0.0
var _wrist := [Vector2.ZERO, Vector2.ZERO]
var _mouse_reach := [0.0, 0.0]
var _reach_time := [0.0, 0.0]
var gesture_until := 0
var cup_owner := -1
var window_mug_random := RandomNumberGenerator.new()
# Pick a pose only when a window trip begins, independently of taking a mug.
var window_pose_random := RandomNumberGenerator.new()
var gazing_out := false
var _destination_after_mug := Vector2.INF
var _pick_up_mug := false
var _mug_set_down_seconds := 0.0
var _coworker_browser_desk := -1
var _coworker_action_before_tick := -1
var screen_owner := -1
var screen_action := -1
var screen_awake := [true, true]
var workspaces := [0, 0]
var selected_screen_awake: bool:
	get:
		return screen_owner < 0 or screen_awake[screen_owner]
var sip_seconds := 0.0
var sofa_rest_seconds := 0.0
var chat_motion_seconds := 0.0
var greeting_remaining := 0.0
var selection_remaining := 0.0
const COWORKER_GREETING_SECONDS := 1.45


func reset_cup() -> void:
	cup_owner = -1
	_destination_after_mug = Vector2.INF
	_pick_up_mug = false
	_mug_set_down_seconds = 0.0
	sip_seconds = 0.0
	greeting_remaining = 0.0


func snap_resident(route: Route, target: Vector2, character: int) -> void:
	# Reframing a settled window visit should not restart the pose or sip.
	var keep_pose := target == WINDOW_BREAK and (route.goal == target or _destination_after_mug == target)
	if target == WINDOW_BREAK and not keep_pose:
		gazing_out = window_pose_random.randf() < 0.5
	var previous_seconds := sip_seconds
	var holding_mug := target == WINDOW_BREAK and (cup_owner == character or _pick_up_mug
		or (route.goal != WINDOW_BREAK and window_mug_random.randf() < 0.5))
	reset_cup()
	if keep_pose:
		sip_seconds = previous_seconds
	cup_owner = character if holding_mug else -1
	route.snap_to(target)


func move_resident(route: Route, target: Vector2, character: int, full: bool) -> void:
	var seat := seat_for(character)
	if target != WINDOW_BREAK:
		coworker.leave_chat(seat_for(1 - character), AISLE_Y if full else MINI_AISLE_Y)
	if target == _destination_after_mug or (target == route.goal and not _destination_after_mug.is_finite()):
		return
	_destination_after_mug = Vector2.INF
	_pick_up_mug = false
	_mug_set_down_seconds = 0.0
	if target == WINDOW_BREAK:
		gazing_out = window_pose_random.randf() < 0.5
		if cup_owner != character and window_mug_random.randf() < 0.5:
			if route.position == seat and not route.is_moving():
				cup_owner = character
			else:
				_pick_up_mug = true
				_destination_after_mug = target
				target = seat
	elif cup_owner == character and target != seat:
		_destination_after_mug = target
		target = seat
	walk_to(route, target, full)


func is_setting_down_mug(route: Route, character: int) -> bool:
	return _destination_after_mug == SOFA_REST and cup_owner == character and (
		route.position == seat_for(character) and not route.is_moving())


func presentation_area(route: Route, action: int) -> int:
	if action == Activity.REST and _destination_after_mug == SOFA_REST:
		var desk_view := _view(Vector2(COMPACT_CANVAS_SIZE))
		return Activity.IDLE if route.position.x >= desk_view.end.x else Activity.WORK
	return activity_area(action)


func _finish_mug_stop(route: Route, character: int, desk_delta: float, full: bool) -> void:
	if route.is_moving() or route.position != seat_for(character):
		return
	if is_setting_down_mug(route, character):
		_mug_set_down_seconds += desk_delta
		if _mug_set_down_seconds < MUG_SET_DOWN_SECONDS:
			return
	cup_owner = character if _pick_up_mug else -1
	sip_seconds = 0.0
	_pick_up_mug = false
	if _destination_after_mug.is_finite():
		var target := _destination_after_mug
		_destination_after_mug = Vector2.INF
		walk_to(route, target, full)


func sync_selected_screen(route: Route, action: int, character: int, reassign := false) -> void:
	if reassign or action != screen_action or screen_owner < 0:
		if screen_owner >= 0 and screen_owner != character:
			screen_awake[screen_owner] = true
		screen_action = action
		screen_owner = character
	if screen_owner != character:
		return
	if not screen_lit(action, true):
		screen_awake[character] = false
	elif uses_desk(action):
		screen_awake[character] = not route.is_moving() and route.position == seat_for(character)

func tick_people(route: Route, action: int, character: int, delta: float, full: bool) -> void:
	elapsed += delta
	selection_remaining = maxf(0.0, selection_remaining - delta)
	greeting_remaining = maxf(0.0, greeting_remaining - delta)
	var at_break := _at_break_spot(route, action)
	if not at_break or cup_owner < 0:
		sip_seconds = 0.0
	elif not coworker.chatting():
		sip_seconds = fposmod(sip_seconds + delta, ApartmentWater.SIP_INTERVAL)
	if greeting_remaining > 0.0 and _coworker_can_greet(character) and not (route.goal == WINDOW_BREAK and not at_break):
		return
	var lookout := WINDOW_BREAK
	var window_reserved := route.goal == lookout or route.position == lookout
	coworker.tick(delta, seat_for(1 - character), lookout,
		COWORKER_CHAT, COFFEE, AISLE_Y if full else MINI_AISLE_Y,
		at_break, false, window_reserved)
	if coworker.action != _coworker_action_before_tick:
		_coworker_browser_desk = 1 - character if coworker.action == Coworker.Action.BROWSE else -1
		_coworker_action_before_tick = coworker.action


func invite_coworker_to_fireworks(character: int, full: bool) -> void:
	var colleague := 1 - character
	if coworker.route.position == seat_for(colleague) and not coworker.route.is_moving() and (
			coworker.random.randf() < COWORKER_FIREWORKS_CHANCE):
		coworker.watch_fireworks(COWORKER_FIREWORKS_SPOT, AISLE_Y if full else MINI_AISLE_Y)


func end_coworker_fireworks(character: int, full: bool) -> void:
	if coworker.action == Coworker.Action.FIREWORKS:
		coworker.leave_fireworks(seat_for(1 - character), AISLE_Y if full else MINI_AISLE_Y)


func switch_control(previous: Route, action: int, character: int, full: bool, sip_time: float) -> Route:
	var next := coworker.route
	var next_has_mug := coworker.has_mug
	if next.goal == WINDOW_BREAK:
		gazing_out = coworker.gazing_out
	var previous_character := 1 - character
	var previous_has_mug := cup_owner == previous_character or desk_sip_holds_cup(sip_time)
	if not _desk_sip_seated(sip_time):
		previous.snap_to(_desk_sip_foot(previous_character, sip_time))
	reset_cup()
	selection_remaining = 1.25
	coworker.take_over(previous, seat_for(1 - character), AISLE_Y if full else MINI_AISLE_Y,
		previous_has_mug, previous.position == WINDOW_BREAK)
	_coworker_action_before_tick = coworker.action
	_coworker_browser_desk = -1
	if next_has_mug:
		cup_owner = character
	move_resident(next, anchor_for(action, character), character, full)
	return next


func advance_people(route: Route, character: int, delta: float, full: bool) -> void:
	var at_mug_stop := is_setting_down_mug(route, character)
	var wants_lookout := route.goal == WINDOW_BREAK
	if wants_lookout:
		coworker.yield_lookout(seat_for(1 - character), AISLE_Y if full else MINI_AISLE_Y)
	var sofa_route := route if route.position == SOFA_REST else coworker.route
	var sofa_delta := delta
	if sofa_route.position != SOFA_REST:
		sofa_rest_seconds = 0.0
	elif sofa_route.goal == SOFA_REST:
		sofa_rest_seconds += delta
	else:
		# Sit up before the walking animation takes over.
		var remaining := minf(sofa_rest_seconds, SOFA_LIE_SECONDS)
		sofa_rest_seconds = maxf(0.0, remaining - delta)
		sofa_delta = maxf(0.0, delta - remaining)
	coworker.route.advance(sofa_delta if sofa_route == coworker.route else delta)
	chat_motion_seconds = chat_motion_seconds + delta if coworker.chatting() else 0.0
	# Let the coworker clear the way before the selected resident uses the same aisle.
	var waiting_for_lookout := wants_lookout and coworker.action == Coworker.Action.LEAVE_WINDOW and coworker.route.is_moving()
	var waiting_for_sofa := route.goal == SOFA_REST and coworker.route.position == SOFA_REST
	if not waiting_for_lookout and not waiting_for_sofa:
		route.advance(sofa_delta if sofa_route == route else delta)
	_finish_mug_stop(route, character, delta if at_mug_stop else 0.0, full)


func resting_on_sofa(route: Route) -> bool:
	return route.position == SOFA_REST and (route.goal == SOFA_REST or sofa_rest_seconds > 0.0)


static func _at_break_spot(route: Route, action: int) -> bool:
	return action == Activity.IDLE and route.position == WINDOW_BREAK and not route.is_moving()


static func uses_desk(activity: int) -> bool:
	return activity in [Activity.WORK, Activity.VIDEO, Activity.GAME, Activity.MUSIC]


static func screen_lit(activity: int, selected: bool) -> bool:
	return not selected or activity not in [Activity.REST, Activity.SLEEP]


static func seat_for(character: int) -> Vector2:
	return SEATS[character]


static func activity_area(activity: int) -> int:
	return activity if activity in [Activity.REST, Activity.IDLE] else Activity.WORK


static func anchor_for(activity: int, character: int) -> Vector2:
	if activity == Activity.REST:
		return SOFA_REST
	return WINDOW_BREAK if activity == Activity.IDLE else seat_for(character)


static func walk_to(route: Route, anchor: Vector2, full := true) -> void:
	route.move_to(anchor, AISLE_Y if full else MINI_AISLE_Y)


static func screen_at(seat: Vector2) -> Rect2:
	return Rect2(seat.x - 11.5, 25.9, 23, 13.5)


static func atlas_region(texture: Texture2D, original: Rect2, original_size: Vector2) -> Rect2:
	var scale := texture.get_size() / original_size
	return Rect2(original.position * scale, original.size * scale)


static func _scene_projection(canvas_size: Vector2i, area := Activity.WORK) -> Transform2D:
	var view := _view(Vector2(canvas_size), area)
	var scale_factor := canvas_size.x / view.size.x
	return Transform2D(0.0, Vector2.ONE * scale_factor, 0.0, -view.position * scale_factor)


static func desk_mug_rect(canvas_size: Vector2i, character: int) -> Rect2:
	var project := _scene_projection(canvas_size)
	return project * DESK_CUPS[character]


static func desk_lamp_rect(canvas_size: Vector2i, slot: int, area := Activity.WORK) -> Rect2:
	return _scene_projection(canvas_size, area) * TASK_LAMP_RECTS[slot]


func _coworker_can_greet(character: int) -> bool:
	return not coworker.route.is_moving() and (
		coworker.route.position == seat_for(1 - character) or coworker.action in [Coworker.Action.WINDOW, Coworker.Action.CHAT])


func coworker_greeting_rect(canvas_size: Vector2i, character: int, area := Activity.WORK) -> Rect2:
	if not _coworker_can_greet(character):
		return Rect2()
	var foot := coworker.route.position
	return _scene_projection(canvas_size, area) * Rect2(foot - Vector2(9, 35), Vector2(18, 30))


func greet_coworker(character: int) -> bool:
	if not _coworker_can_greet(character) or greeting_remaining > 0.0:
		return false
	greeting_remaining = COWORKER_GREETING_SECONDS
	return true


func greeting_nod(reply: bool) -> float:
	var start := 0.70 if reply else 0.10
	var duration := 0.65 if reply else 0.78
	var phase := (COWORKER_GREETING_SECONDS - greeting_remaining - start) / duration
	var strength := 0.036 if reply else 0.054
	return strength * sin(PI * smoothstep(0.0, 1.0, phase))


static func desk_sip_holds_cup(seconds: float) -> bool:
	return seconds >= DESK_SIP_PICKUP and seconds < DESK_SIP_SET_DOWN


static func _desk_sip_seated(seconds: float) -> bool:
	return seconds < DESK_SIP_STAND or seconds >= DESK_SIP_SIT


static func _desk_sip_pose(seconds: float) -> int:
	return int(seconds >= DESK_SIP_RAISE and seconds < DESK_SIP_LOWER)


static func _desk_sip_direction(seconds: float) -> Vector2:
	return Vector2.LEFT if seconds < DESK_SIP_PICKUP else Vector2.RIGHT


static func _desk_sip_pickup_foot(character: int) -> Vector2:
	var mug: Rect2 = DESK_CUPS[character]
	# The cup in the standing pose is below desk height. Align horizontally only.
	return Vector2(mug.get_center().x - DrinkStation.rim_offset(character).x, seat_for(character).y)


static func _desk_sip_progress(seconds: float) -> float:
	return smoothstep(DESK_SIP_STAND, DESK_SIP_PICKUP, seconds) * (
		1.0 - smoothstep(DESK_SIP_SET_DOWN, DESK_SIP_SIT, seconds))


static func _desk_sip_distance(character: int, seconds: float) -> float:
	var progress := _desk_sip_progress(seconds)
	return seat_for(character).distance_to(_desk_sip_pickup_foot(character)) * (
		progress if seconds < DESK_SIP_PICKUP else 1.0 - progress)


static func _desk_sip_foot(character: int, seconds: float) -> Vector2:
	return seat_for(character).lerp(_desk_sip_pickup_foot(character), _desk_sip_progress(seconds))


func _paint_desk_sip_standing(room: Node2D, project: Transform2D, character: int,
		seconds: float) -> void:
	var spot := _desk_sip_foot(character, seconds)
	var foot := project * spot
	var factor := project.x.x
	var tint := transition.tint(spot - Vector2(0, 16))
	# Rise from the seat and ease down before switching back to the seated pose.
	var rise := smoothstep(DESK_SIP_STAND, DESK_SIP_STAND + 0.20, seconds)
	rise *= 1.0 - smoothstep(DESK_SIP_SIT - 0.20, DESK_SIP_SIT, seconds)
	var standing_height := lerpf(0.90, 1.0, rise)
	FootContact.paint(room, foot, 9.5 * factor)
	if desk_sip_holds_cup(seconds):
		var sip := smoothstep(DESK_SIP_RAISE - 0.14, DESK_SIP_RAISE + 0.14, seconds)
		sip *= 1.0 - smoothstep(DESK_SIP_LOWER - 0.12, DESK_SIP_LOWER + 0.14, seconds)
		room.draw_set_transform(foot, -0.024 * sip, Vector2.ONE)
		_paint_cup_pose(room, Vector2.ZERO, factor, character, roundi(sip * 2), tint)
		room.draw_set_transform(Vector2.ZERO)
	else:
		room.draw_set_transform(foot, 0.0, Vector2(1.0, standing_height))
		_paint_walk_frame(room, Vector2.ZERO, factor, character,
			walk_pose(_desk_sip_direction(seconds), _desk_sip_distance(character, seconds)),
			_desk_sip_direction(seconds).x > 0.0, false, tint, _desk_sip_distance(character, seconds))
		room.draw_set_transform(Vector2.ZERO)


# Trimmed source regions on the four-object 1254 x 1254 transparent sheet.
const DETAILS := "res://art/office/studio_accessories.png"
const ACCENTS := "res://art/office/studio_trim.png"
const SHADES := [Rect2(70, 64, 268, 327), Rect2(464, 101, 313, 290)]
const VINE := Rect2(947, 31, 207, 388)
const MUGS := [Rect2(98,490,265,228), Rect2(500,490,268,229), Rect2(911,491,270,227)]
const FIR := Rect2(66,779,290,426)
const PARCELS := Rect2(420,845,397,338)
const SNOW_TREE := Rect2(898,783,288,421)
const SWAG := Rect2(10,68,2150,205)
const WREATH := Rect2(181,427,185,224)
const PLANT := Rect2(694,430,188,208)


const BACKDROP_DENSITY := 2


# Rasterize each prop once on the same two-pixel grid as the room backdrop.
# Crop before resampling so adjacent atlas cells cannot bleed into one another.
static func _prop(room: Node2D, atlas: String, rect: Rect2, source: Rect2, tint: Color) -> void:
	var density: int = BACKDROP_DENSITY
	var pixels := Rect2i((rect.position * density).round(), (rect.size * density).round())
	var key := Vector4i(int(atlas == ACCENTS), int(source.position.x), pixels.size.x, pixels.size.y)
	if not _pixel_parts.has(key):
		if not _atlas_images.has(atlas):
			_atlas_images[atlas] = _source_image(atlas)
		var tile: Image = _atlas_images[atlas].get_region(Rect2i(source))
		tile.fix_alpha_edges()
		tile.resize(pixels.size.x, pixels.size.y, Image.INTERPOLATE_LANCZOS)
		_pixel_parts[key] = ImageTexture.create_from_image(tile)
	var target := Rect2(Vector2(pixels.position) / density, Vector2(pixels.size) / density)
	room.draw_texture_rect(_pixel_parts[key], target, false, tint)


func _workstation(room: Node2D, project: Transform2D, full: bool, focus: bool, character: int) -> void:
	# The worktop sits in front of the glass. Sample light across both desks
	# separately so switching on one lamp never tints its neighbour.
	var path := DESKS if full else COMPACT_DESKS
	var bounds := project * WORKSTATION
	var size := Vector2i((bounds.size * BACKDROP_DENSITY).round())
	var key := Vector3i(size.x, size.y, int(full))
	if not _pixel_parts.has(key):
		var sheet := _source_image(path)
		sheet.convert(Image.FORMAT_RGBA8)
		sheet.fix_alpha_edges()
		sheet.resize(size.x, size.y, Image.INTERPOLATE_LANCZOS)
		_pixel_parts[key] = ImageTexture.create_from_image(sheet)
	var sheet: Texture2D = _pixel_parts[key]
	var other := seat_for(1 - character).x
	# Geometry changes with the view. Light colors also depend on focus and the fade.
	if bounds != _desk_bounds:
		_build_desk_grid(bounds)
	var layer := transition.layers[-1]
	var state := [focus, other, full, layer.period, layer.sky, layer.lamps]
	if transition.layers.size() > 1 or state != _desk_state:
		_desk_state = state if transition.layers.size() == 1 else []
		for i in _desk_uvs.size():
			var uv := _desk_uvs[i]
			var point := WORKSTATION.position + uv * WORKSTATION.size
			var color := transition.tint(point)
			if focus:
				var shade := (1.0 - smoothstep(20.0, 32.0, absf(point.x - other))) * (0.10 if full else 0.17)
				color *= Color.WHITE.lerp(Color(0.05, 0.13, 0.43), shade)
			if uv.y > 0.68 and not is_equal_approx(uv.y, 0.68):
				color *= Color(0.94, 1.04, 1.07)
				if not full:
					color = color.lerp(Color("#9c9bbd") * color, 0.32)
			_desk_colors[i] = color
	RenderingServer.canvas_item_add_triangle_array(room.get_canvas_item(), _desk_indices,
		_desk_points, _desk_colors, _desk_uvs, [], [], sheet.get_rid())


var _desk_bounds := Rect2()
var _desk_state := []
var _desk_points := PackedVector2Array()
var _desk_uvs := PackedVector2Array()
var _desk_indices := PackedInt32Array()
var _desk_colors := PackedColorArray()


func _build_desk_grid(bounds: Rect2) -> void:
	const ROWS := [0.0, 0.42, 0.62, 0.68, 0.82, 1.0]
	_desk_bounds = bounds
	_desk_state.clear()
	_desk_points.clear()
	_desk_uvs.clear()
	_desk_indices.clear()
	for row in ROWS.size():
		for col in 13:
			var uv := Vector2(col / 12.0, ROWS[row])
			_desk_uvs.append(uv)
			_desk_points.append(bounds.position + uv * bounds.size)
			if row > 0 and col > 0:
				var i := row * 13 + col
				_desk_indices.append_array(PackedInt32Array([i - 14, i - 13, i - 1, i - 13, i, i - 1]))
	_desk_colors.resize(_desk_points.size())


func _paint_details(room: Node2D, project: Transform2D, view: Rect2, full: bool, decorated: bool) -> void:
	var atlas := DETAILS
	var ambient := transition.tint(Vector2(58, 54))
	if view.has_point(COFFEE):
		DrinkStation.paint_tray(room, project, transition.tint(Vector2(14, 44)))
		Accents.paint(room, Accents.Item.COFFEE, project * Rect2(7, 18, 13, 11), transition.tint(Vector2(14, 26)))
	if view.has_point(Vector2(110, 40)):
		for slot in 2:
			var x := 78 + 62 * slot
			var local := transition.tint(Vector2(x + 29, 47))
			var power := transition.lamp(slot)
			# Keep the bevel behind the keyboard, cup and forearms.
			room.draw_rect(project * Rect2(x + 1, 47.4, 60, 0.55), Color(Color("#ffcb85") * local, 0.66))
			room.draw_rect(project * Rect2(x + 1, 48.25, 60, 0.6), Color("#5025346e"))
			for i in 3:
				var streak := Rect2(x + 34 + i * 3, 46.35 + 0.36 * i, 13 - i * 3, 0.38)
				room.draw_rect(project * streak, Color(1.0, 0.83, 0.49, 0.18 + power * 0.34))
		var pen_stand := Rect2(93, 37.2, 5, 7.4) if full else Rect2(92.5, 35.8, 5.4, 9.0)
		Accents.paint(room, Accents.Item.PENS, project * pen_stand, transition.tint(pen_stand.get_center()))
	if not full and view.has_point(Vector2(110, 40)):
		var hook := project * Vector2(198, 5.5)
		room.draw_set_transform(hook, Accents.breeze(elapsed) * 0.041)
		_prop(room, atlas, Rect2(Vector2(-5, 0) * project.x.x, Vector2(10, 23) * project.x.x), VINE, ambient)
		room.draw_set_transform(Vector2.ZERO)
	if view.has_point(Vector2(249, 51)):
		if not decorated:
			var cabinet := transition.tint(Vector2(247, 50))
			Accents.paint(room, Accents.Item.BOOKS, project * Rect2(233, 44, 10, 8.4), cabinet)
			_prop(room, ACCENTS, project * Rect2(241, 40.25, 12.5, 14), PLANT, cabinet)
			Accents.paint(room, Accents.Item.BOAT, project * Rect2(251, 41.5, 10, 11), cabinet)
			return
		var lit := ambient.lerp(Color.WHITE, 0.35 + 0.55 * transition.lamp())
		_prop(room, atlas, project * Rect2(232.5, 28.5, 16, 24.5), FIR, lit)
		_prop(room, atlas, project * Rect2(245, 42.7, 15, 10.8), PARCELS, lit)
		for i in 8:
			var position := Vector2(240, 34) + Vector2(sin(i * 2.5) * (1.6 + i * 0.6), i * 1.95)
			_bulb(room, project * position, project.x.x * 0.70, i + 32, transition.lamp())
	elif not full and view.has_point(Vector2(110, 43)):
		if decorated:
			_prop(room, atlas, project * Rect2(75, 30, 10.5, 16.5), SNOW_TREE, ambient.lerp(Color.WHITE, 0.36))
		else:
			_prop(room, ACCENTS, project * Rect2(75, 35, 10.5, 11.75), PLANT, ambient)


static func sparkle(seconds: float, index: int) -> float:
	# Incommensurate periods avoid a visible pulse across the whole strand.
	var phase := seconds * (1.85 + (index % 5) * 0.21) + index * 2.4
	return 0.5 + 0.33 * sin(phase) + 0.17 * sin(phase * 1.61 + index)


func _bulb(room: Node2D, center: Vector2, scale: float, index: int, level: float) -> void:
	var pulse := sparkle(elapsed, index)
	var glow := (0.26 + level * 0.74) * (0.12 + 0.88 * pulse)
	if _bulbs == null:
		_bulbs = _make_bulbs()
	var radius := scale * 2.55
	var frame := roundi(glow * (BULB_STEPS - 1))
	room.draw_texture_rect_region(_bulbs, Rect2(center - Vector2.ONE * radius, Vector2.ONE * radius * 2.0),
		Rect2(frame * BULB_SIZE, 0, BULB_SIZE, BULB_SIZE))


# Composite the four concentric circles once, keeping the pulse timing per bulb.
const BULB_STEPS := 48
const BULB_SIZE := 48
var _bulbs: ImageTexture


static func _make_bulbs() -> ImageTexture:
	var image := Image.create_empty(BULB_STEPS * BULB_SIZE, BULB_SIZE, false, Image.FORMAT_RGBA8)
	for step in BULB_STEPS:
		var glow := float(step) / (BULB_STEPS - 1)
		var halo := Color(1, 0.58, 0.14, glow * 0.16)
		var inner := halo.blend(Color(1, 0.72, 0.24, glow * 0.36))
		var rim := Color("#bd6e38").lerp(Color("#ffd26b"), glow)
		var core := Color("#ffc46a").lerp(Color("#fffde3"), glow)
		for y in BULB_SIZE:
			for x in BULB_SIZE:
				var radius := (Vector2(x + 0.5, y + 0.5) / BULB_SIZE - Vector2(0.5, 0.5)).length() * 5.1
				if radius <= 2.55:
					var color := core if radius <= 0.55 else (rim if radius <= 0.86 else (inner if radius <= 1.5 else halo))
					image.set_pixel(step * BULB_SIZE + x, y, color)
	return ImageTexture.create_from_image(image)


func _paint_fairy_lights(room: Node2D, project: Transform2D, glass: Rect2, level: float) -> void:
	var cord := PackedVector2Array()
	var wires := PackedVector2Array()
	var scale := project.x.x
	for i in 73:
		var sag := sin(PI * (i % 24) / 24.0)
		cord.append(project * (glass.position + Vector2(glass.size.x * i / 72.0, 0.7 + 3.6 * sag)))
	room.draw_polyline(cord, Color("#2d1f34"), 0.53 * scale)
	for i in range(2, 72, 4):
		wires.append(cord[i])
		wires.append(cord[i] + Vector2.DOWN * scale * 1.1)
	room.draw_multiline(wires, Color("#62384a"), scale * 0.93)
	for i in wires.size() / 2:
		_bulb(room, wires[2 * i + 1], scale, i, level)


func paint_window(room: Node2D, owner_room: Node2D, canvas_size: Vector2i) -> void:
	var area: int = owner_room.office_presentation_area()
	var project := _scene_projection(canvas_size, area)
	var view := _view(Vector2(canvas_size), area)
	var scale_factor := project.x.x
	if _window_for(canvas_size, area).has_area():
		_paint_window(room, owner_room, project, canvas_size, area)
	var level := transition.lamp() * (1.0 - transition.late_weight())
	if owner_room.christmas.visible:
		var glass := _window_for(canvas_size, area)
		if glass.has_area():
			if Vector2(canvas_size) == SIZE:
				var ribbon := Color("#d6d2c7").lerp(Color.WHITE, level)
				_prop(room, ACCENTS, project * Rect2(68, 4, 201, 13), SWAG, ribbon)
				for i in 30:
					var phase := (float(i % 6) + 0.5) / 6.0
					var bulb := Vector2(75.3 + (floorf(i / 6.0) + phase) * 37.1, 10.0 + 4.7 * sin(PI * phase))
					_bulb(room, project * bulb, scale_factor * 0.88, i, level)
			else:
				_paint_fairy_lights(room, project, glass, level)
		if view.encloses(Rect2(63.5, 24.5, 9, 9)):
			_prop(room, ACCENTS, project * Rect2(64, 23.2, 9, 10.5), WREATH, Color.WHITE)
	_atlas_images.clear()


func desk_focus(room: Node2D) -> bool:
	return room._scene_hover != room.SceneTouch.COWORKER and greeting_remaining <= 0


func paint_furniture(room: Node2D, owner_room: Node2D, canvas_size: Vector2i) -> void:
	var area: int = owner_room.office_presentation_area()
	var project := _scene_projection(canvas_size, area)
	var view := _view(Vector2(canvas_size), area)
	var scale_factor := project.x.x
	if view.intersects(WORKSTATION):
		for center in [Vector2(110, 66), Vector2(172, 66)]:
			FootContact.paint(room, project * center, 59.0 * scale_factor)
		_workstation(room, project, Vector2(canvas_size) == SIZE, desk_focus(owner_room), owner_room.resident.character)
	for slot in 2:
		var power := transition.lamp(slot)
		var full_lamp := Vector2(canvas_size) == SIZE
		var shade := Vector2(124.0 + 62.0 * slot, 34.3 if full_lamp else 29.7)
		var lamp_rect: Rect2 = project * TASK_LAMP_RECTS[slot]
		if power > 0:
			var pool := Vector2(shade.x - (4.5 if full_lamp else 1.0), 46.5)
			Accents.task_beam(room, project * shade, project * pool, 11.0 * scale_factor, power)
			for ring in range(8, 0, -1):
				var halo := Color(1, 0.74, 0.32, power * (0.025 + 0.065 * (1.0 - ring / 8.0)))
				room.draw_circle(project * (shade + Vector2(0, 3)), ring * scale_factor, halo)
		var lamp_tint := Color("#42394c").lerp(Color.WHITE, power)
		_prop(room, DETAILS, lamp_rect, SHADES[0 if full_lamp else 1], lamp_tint)
		if power > 0:
			var rim := project * shade
			var radius := Vector2(2.35 if full_lamp else 2.9, 0) * scale_factor
			room.draw_line(rim - radius, rim + radius, Color(1, 0.72, 0.35, power * 0.45), 1.25 * scale_factor)
			room.draw_line(rim - radius, rim + radius, Color(1, 0.96, 0.78, power), 0.54 * scale_factor)
	_atlas_images.clear()


func paint(room: Node2D, canvas_size: Vector2i) -> void:
	var action: int = room.activity
	var area: int = room.office_presentation_area()
	var project := _scene_projection(canvas_size, area)
	var view := _view(Vector2(canvas_size), area)
	var scale_factor := project.x.x
	var night := transition.night_weight()
	var late := transition.late_weight()
	var full := Vector2(canvas_size) == SIZE
	_paint_details(room, project, view, full, room.christmas.visible)
	if view.has_point(COFFEE) and coworker.action == Coworker.Action.COFFEE and not coworker.route.is_moving():
		var spout: Vector2 = DrinkStation.SPOUTS[int(coworker.coffee_drink)]
		room.draw_circle(project * (spout - Vector2(0, 3)), scale_factor * 0.48, Color("#ffd98c"))

	var active_character: int = room.resident.character
	var chat: bool = not room.watching_fireworks and coworker.chatting() and _at_break_spot(room.route, action)
	var greeting := greeting_remaining > 0.0 and _coworker_can_greet(active_character)
	var speaker := chat_speaker(chat_motion_seconds)
	for character in WALK_STAFF.size():
		var seat := seat_for(character)
		if not view.has_point(seat):
			continue
		var selected := character == active_character
		var route: Route = room.route if selected else coworker.route
		var sipping: bool = selected and room.desk_sip >= 0.0
		# The chair stays planted while the arms, shoulders and head move.
		FootContact.paint(room, project * (seat - Vector2(0, 0.7)), 15.0 * scale_factor)
		var seated := route.position == seat and not route.is_moving() and (
			not selected or not is_setting_down_mug(route, character)) and (
			not sipping or _desk_sip_seated(room.desk_sip))
		if character != cup_owner and (selected or not coworker.has_mug) and (
				not sipping or not desk_sip_holds_cup(room.desk_sip)):
			var cup: Rect2 = DESK_CUPS[character]
			var mug_type := 2 if character == 1 else int(not full)
			var rim := project * Vector2(cup.get_center().x, cup.position.y)
			room.draw_rect(project * Rect2(cup.position.x - 0.6, cup.end.y - 0.5, cup.size.x + 1.2, 0.72),
				Color("#46233a9e"))
			_prop(room, DETAILS, project * cup, MUGS[mug_type], transition.tint(cup.get_center()))
			if seated and screen_awake[character] and (selected or coworker.action == Coworker.Action.TYPE):
				Accents.steam(room, rim, elapsed + (1.2 if character == 0 else 3.7), scale_factor)
		var screen := project * screen_at(seat)
		var tint := transition.tint(seat - Vector2(0, 15))
		var lit: bool = screen_awake[character]
		if not lit:
			room.draw_rect(screen, Color("#222631") * tint)
		else:
			_paint_monitor(room, screen, character)
			if late > 0 and not selected:
				room.draw_rect(screen, Color(0.055, 0.07, 0.15, late * (0.48 if seated else 0.93)))
			if not selected and not greeting and room._scene_hover != room.SceneTouch.COWORKER:
				room.draw_rect(screen, Color("#20233234") if not full else Color("#20233220"))
		if selected and selection_remaining > 0.0:
			var glow := sin(PI * selection_remaining / 1.25)
			var middle := Vector2(screen.get_center().x, screen.end.y + scale_factor)
			var offset := Vector2((2.5 + glow * 3.0) * scale_factor, 0)
			room.draw_line(middle - offset, middle + offset, Color(Color("#ffdc87"), glow), scale_factor * 1.4)
		if seated:
			# The glass and screens emit their own light. Nearby sprites pick up a little screen fill.
			if selected and action == Activity.SLEEP:
				_paint_desk_doze(room, project, seat, character, tint)
			elif lit:
				if night > 0.0:
					tint = tint.lerp(Color("#c2c8ed"), 0.14 * night)
				if sipping:
					var nod := 0.055 * (smoothstep(0.0, DESK_SIP_STAND, room.desk_sip) -
						smoothstep(DESK_SIP_SIT, DESK_SIP_SECONDS, room.desk_sip))
					_paint_seated(room, project * seat, scale_factor, character, Vector2.ZERO,
						tint, _desk_headphones(room), nod)
				else:
					_paint_desk(room, screen, project * seat, scale_factor, character, selected, tint, greeting and not selected)
			else:
				_paint_seated(room, project * seat, scale_factor, character, Vector2.ZERO, tint)
		else:
			if _chair == null:
				var image := load(BREAK_ART) as Image
				_chair = ImageTexture.create_from_image(image.get_region(Rect2i(EMPTY_CHAIR)))
			room.draw_texture_rect(_chair, project * Rect2(seat - Vector2(8, 19), Vector2(16, 19)), false, tint)

	_atlas_images.clear()
	# Back-to-front ordering lets a resident cross behind the other along the aisle.
	var characters := [active_character, 1 - active_character]
	if room.route.position.y > coworker.route.position.y:
		characters.reverse()
	for character: int in characters:
		var selected := character == active_character
		var route: Route = room.route if selected else coworker.route
		if selected and room.desk_sip >= 0.0:
			if not _desk_sip_seated(room.desk_sip):
				_paint_desk_sip_standing(room, project, character, room.desk_sip)
			continue
		if selected and is_setting_down_mug(route, character):
			var drop_spot := _desk_sip_pickup_foot(character)
			_paint_cup_pose(room, project * drop_spot, scale_factor, character, 0,
				transition.tint(drop_spot - Vector2(0, 16)))
			continue
		if not view.has_point(route.position) or (route.position == seat_for(character) and not route.is_moving()):
			continue
		var landing := planting_at_window(route)
		var foot: Vector2 = project * (WINDOW_BREAK if landing else route.position)
		var has_mug := cup_owner == character if selected else coworker.has_mug
		var gaze := gazing_out if selected else coworker.gazing_out
		var tint := transition.tint(route.position - Vector2(0, 16))
		if resting_on_sofa(route):
			_paint_sofa_rest(room, project, character, route.goal == SOFA_REST, tint)
			continue
		FootContact.paint(room, foot, 9.5 * scale_factor)
		if greeting and not selected and not chat:
			_paint_chat_pose(room, foot, scale_factor, character, route.facing > 0, has_mug, true, tint, COWORKER_GREETING_SECONDS - greeting_remaining)
		elif chat:
			var speaking := int(not selected) == speaker
			_paint_chat_pose(room, foot, scale_factor, character, selected, has_mug, speaking, tint)
			if speaking and (selected or not greeting):
				var beat := fposmod(chat_motion_seconds, CHAT_TURN_SECONDS)
				var opacity := smoothstep(0.18, 0.34, beat) * (1.0 - smoothstep(1.22, 1.40, beat))
				_speech_bubble(room, foot, scale_factor, selected, opacity)
		elif not selected and not route.is_moving() and route.position == COFFEE:
			_paint_refill(room, project, foot, scale_factor, character, coworker.coffee_drink, coworker.elapsed, tint)
		elif route.is_moving() and not landing:
			_paint_walk(room, foot, scale_factor, character, route, has_mug, tint)
		elif (selected and room.watching_fireworks and (landing or route.position == WINDOW_BREAK)) or (
				not selected and coworker.action == Coworker.Action.FIREWORKS):
			_paint_window_stand(room, foot, scale_factor, character, tint)
		elif has_mug:
			var lift := ApartmentWater.sip_lift(sip_seconds + 5.0) if selected and _at_break_spot(route, action) else 0.0
			if lift > 0.0:
				_paint_cup_pose(room, foot, scale_factor, character, 2 if lift > 0.5 else 1, tint)
			elif (landing or route.position == WINDOW_BREAK) and gaze:
				_paint_window_stand(room, foot, scale_factor, character, tint, true, true)
			else:
				# Keep the same mug, sleeves and shoes when a colleague starts talking.
				_paint_chat_pose(room, foot, scale_factor, character, true, true, false, tint)
		else:
			_paint_window_stand(room, foot, scale_factor, character, tint, (landing or route.position == WINDOW_BREAK) and gaze)
	if greeting:
		var age := COWORKER_GREETING_SECONDS - greeting_remaining
		var reveal := smoothstep(0.10, 0.38, age) * smoothstep(0.0, 0.28, greeting_remaining)
		if reveal > 0.0:
			var bubble_anchor := project * coworker.route.position
			if coworker.route.position == seat_for(1 - active_character):
				bubble_anchor.y -= scale_factor * 5.0
			_speech_bubble(room, bubble_anchor, scale_factor, active_character == 0, reveal, age)

	# Allow brief gaps between poses without keeping every past animation resident.
	var cutoff := Time.get_ticks_msec() - 2000
	for path in _last_used.keys():
		if _last_used[path] < cutoff:
			_detail_textures.erase(path)
			_last_used.erase(path)


func _paint_desk_doze(canvas: Node2D, project: Transform2D, seat: Vector2, character: int, tint: Color) -> void:
	var nod := 0.07 + sin(elapsed * TAU / 3.6) * 0.015
	_paint_seated(canvas, project * seat, project.x.x, character, Vector2.ZERO, tint, false, nod)
	var drift := fposmod(elapsed, 3.6) / 3.6
	var opacity := smoothstep(0.0, 0.12, drift) * (1.0 - smoothstep(0.60, 0.87, drift))
	# Both seated sprites have their crown centered above the seat. Follow their breathing nod.
	var crown := seat - Vector2(0, SEATED_HEIGHT * (1.0 - nod))
	var mark_size := Vector2(6, 3.4)
	var marker := crown + Vector2(0.5 + drift, -mark_size.y - 1.2 - 2.2 * drift)
	canvas.draw_texture_rect(SLEEP_MARK, project * Rect2(marker, mark_size), false,
		Color(1.0, 1.0, 1.0, opacity))


func _paint_sofa_rest(canvas: CanvasItem, project: Transform2D, character: int,
		settling: bool, tint: Color) -> void:
	var time := sofa_rest_seconds if settling else minf(sofa_rest_seconds, SOFA_LIE_SECONDS)
	var outfit := outfit_for(character, canvas.layout != canvas.Layout.ROOM)
	var step := rest_step(time)
	var linked := step % 2 == 0
	var texture := _detail_texture(INBETWEENS if linked else LOUNGE)
	var frames: Array = REST_LINKS[outfit] if linked else REST_POSES[outfit]
	var region := atlas_region(texture, frames[step / 2], WALK_SOURCE_SIZE)
	var size := region.size * (30.5 / region.size.x)
	var base := Vector2(31.2, 56.1)
	if step < 7:
		# Follow one continuous centre of gravity, including interrupted wake-ups.
		var lower := smoothstep(0.0, 0.26, time)
		var roll := smoothstep(0.30, SOFA_LIE_SECONDS, time)
		var anchor := SOFA_REST + Vector2(-0.55 * roll, -1.0 * lower - 8.4 * roll)
		var height := lerpf(33.8, 29.0, lower) - 7.8 * roll
		size = region.size * (height / region.size.y)
		canvas.draw_texture_rect_region(texture, project * Rect2(anchor - size * Vector2(0.5, 1), size), region, tint)
		return
	var shadow := project * (base + Vector2(15.3, 0.15))
	canvas.draw_set_transform(shadow, 0.0, Vector2(1.0, 0.13))
	canvas.draw_circle(Vector2.ZERO, 14.0 * project.x.length(), Color(0.06, 0.12, 0.14, 0.19), true)
	canvas.draw_set_transform(Vector2.ZERO)
	var resting := project * Rect2(base - Vector2(0, size.y), size)
	var sleep_time := time - SOFA_LIE_SECONDS
	var breath := sin(sleep_time * TAU / 4.15) * 0.23
	_paint_side_sleep_pose(canvas, texture, region, resting, project.x.length(), breath, tint)
	if settling:
		var drift := fposmod(sleep_time, 2.6) / 2.6
		var opacity := smoothstep(0.0, 0.12, drift) * (1.0 - smoothstep(0.65, 1.0, drift))
		var position := base + Vector2(1.5, -size.y - 7.0) + Vector2(1.7, -2.2) * drift
		canvas.draw_texture_rect(SLEEP_MARK, project * Rect2(position, Vector2(8, 4.5)), false,
			Color(1.0, 1.0, 1.0, opacity))


static func outfit_for(character: int, _mini: bool) -> int:
	return character


static func rest_step(seconds: float) -> int:
	if seconds < 0.12:
		return 0
	if seconds < 0.28:
		return 1
	if seconds < SOFA_SIT_SECONDS:
		return 2
	if seconds < 0.52:
		return 3
	if seconds < 0.62:
		return 4
	if seconds < 0.72:
		return 5
	return 6 if seconds < SOFA_LIE_SECONDS else 7


static func rest_pose(seconds: float) -> int:
	return maxi(0, (rest_step(seconds) - 1) / 2)


static func _paint_side_sleep_pose(canvas: CanvasItem, texture: Texture2D, region: Rect2, area: Rect2,
		scale_factor: float, breath: float, tint: Color) -> void:
	var columns := [0.0, 0.26, 0.38, 0.49, 0.64, 1.0]
	var pillow_lift := [1.5, 1.5, 0.2, 0.0, 0.0, 0.0]
	var shoulder := [0.0, 0.0, 0.45, 1.0, 0.0, 0.0]
	for index in range(columns.size() - 1):
		var left: float = columns[index]
		var right: float = columns[index + 1]
		var x0 := area.position.x + area.size.x * left
		var x1 := area.position.x + area.size.x * right
		# Support the head on the cushion without lifting the shoulders or feet.
		var lift0: float = pillow_lift[index] * scale_factor
		var lift1: float = pillow_lift[index + 1] * scale_factor
		var top0: float = area.position.y - lift0 - breath * shoulder[index] * scale_factor
		var top1: float = area.position.y - lift1 - breath * shoulder[index + 1] * scale_factor
		var points := PackedVector2Array([Vector2(x0, top0), Vector2(x1, top1),
			Vector2(x1, area.end.y - lift1), Vector2(x0, area.end.y - lift0)])
		var uv := PackedVector2Array([Vector2(left, 0), Vector2(right, 0),
			Vector2(right, 1), Vector2(left, 1)])
		for i in uv.size():
			uv[i] = (region.position + uv[i] * region.size) / texture.get_size()
		canvas.draw_polygon(points, PackedColorArray([tint]), uv, texture)


func _paint_monitor(room: Node2D, screen: Rect2, character: int) -> void:
	if character == screen_owner:
		match screen_action:
			Activity.GAME:
				_paint_browser(room, screen, floori(elapsed * 0.52 + character), character)
				return
			Activity.VIDEO:
				room.draw_texture_rect(room._tv_media(), screen, false)
				return
			Activity.MUSIC:
				paint_music(room, screen, elapsed)
				return
	elif character == _coworker_browser_desk:
		_paint_browser(room, screen, floori(elapsed * 0.52 + character), character)
		return
	room.draw_texture_rect(room._office_desk_media(character), screen, false)


func _paint_desk(room: Node2D, screen: Rect2, seat: Vector2, scale: float, character: int,
		selected: bool, tint: Color, greeting := false) -> void:
	var action: int = room.activity
	var browsing := screen_action == Activity.GAME and character == screen_owner
	var work := action == Activity.WORK if selected else coworker.action == Coworker.Action.TYPE
	var beat := _desk_beat(character)
	var native_input: bool = selected and room._input_polling
	var typing: bool = not greeting and (room._desk_is_typing() if native_input else work and beat % 42 in DESK_TYPING_BEATS)
	var mouse := not greeting and _desk_mouse(room, selected, beat)
	# Follow real input between idle ticks, with a short release after each press.
	var motion_time := Time.get_ticks_msec() * 0.001 if native_input else elapsed
	var dt := clampf(motion_time - _reach_time[character], 0.0, 0.15)
	_reach_time[character] = motion_time
	_mouse_reach[character] = move_toward(_mouse_reach[character], float(mouse), dt / 0.22)
	var stroke: int = room._desk_input_beat if native_input else beat
	var fingers := Vector2.ZERO
	var click: bool = mouse and (Time.get_ticks_msec() < room._click_until if native_input else beat % 4 == 0)
	if typing:
		fingers = typing_hands(stroke)
	if mouse:
		fingers.y = 0.15 if click else 0.86
	if typing and browsing:
		_screen_block(room, screen, Rect2(0.30 + 0.13 * (stroke / 2), 0.065, 0.02, 0.06), Color("#4d6679"))
	elif typing and (character != screen_owner or screen_action == Activity.WORK):
		var caret := Vector2(0.17 + 0.08 * (beat % 5), 0.39 + 0.10 * (floori(beat / 5.0) % 4))
		_screen_block(room, screen, Rect2(caret, Vector2(0.035, 0.10)), Color("#acedd5"))
	if mouse:
		var phase: float = float(room._last_mouse_count) * 0.022 if native_input else elapsed + character
		var cursor := Vector2(0.48 + 0.32 * sin(phase * 2.1), 0.50 + 0.23 * cos(phase * 1.7))
		var tip := screen.position + cursor * screen.size
		var edge := minf(screen.size.x * 0.07, screen.size.y * 0.1)
		room.draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(0, edge * 1.7),
			tip + Vector2(edge, edge)]), Color("#fff3d9"))
		if click:
			room.draw_arc(tip, edge * 1.45, 0.0, TAU, 12, Color("#edc794"), maxf(0.2, edge * 0.24))
	var headphones := selected and _desk_headphones(room)
	var nod := 0.0
	if greeting:
		nod = greeting_nod(false)
	elif selected and not typing and not mouse:
		if greeting_remaining > 0.0:
			nod = greeting_nod(true)
		elif headphones:
			nod = 0.009 * (1.0 - cos(elapsed * TAU))
	elif not selected and room.desk_sip >= 0.0 and not typing and not mouse:
		nod = 0.026 * sin(PI * smoothstep(0.7, 1.7, room.desk_sip))
	if not greeting and greeting_remaining <= 0.0 and not mouse:
		# Offset the two breathing cycles. Short keystrokes do not move the chair.
		var breath := 0.5 - 0.5 * cos(elapsed * TAU / (3.8 + character * 0.55) + character * 2.1)
		nod += breath * (0.007 if typing else 0.014)
	var lean := 0.013 * sin(elapsed * 1.22 + character * 2.4)
	if greeting_remaining > 0.0:
		lean += nod * (1.15 if character == 0 else -1.15)
	# Relax the wrists over several beats instead of snapping straight back to rest.
	_wrist[character] = _wrist[character].lerp(fingers, 1.0 - exp(-dt * (15.0 if typing else 8.5)))
	fingers = _wrist[character]
	var reach := smoothstep(0.0, 1.0, _mouse_reach[character])
	_paint_seated(room, seat, scale, character, fingers, tint, headphones, nod, lean + 0.018 * reach, reach)


static func typing_hands(stroke: int) -> Vector2:
	var lead := cos(float(stroke % 4) * PI * 0.5)
	return Vector2(0.6 + 0.52 * lead, 0.55 - 0.48 * lead)


func _desk_beat(character: int) -> int:
	return floori(elapsed * 8.0) + character * 5


func _desk_mouse(room: Node2D, selected: bool, beat: int) -> bool:
	if selected:
		if room._input_polling:
			return room._apartment_using_mouse()
		return (room.activity == Activity.WORK and beat % 32 in [20, 21]) or (
			room.activity == Activity.GAME and beat % 12 < 5)
	return coworker.action == Coworker.Action.MOUSE or (coworker.action == Coworker.Action.BROWSE and beat % 12 < 5)


static func _desk_headphones(room: Node2D) -> bool:
	return room.activity == Activity.MUSIC or (room.activity == Activity.WORK and room.work_music)


static func _screen_block(canvas: CanvasItem, screen: Rect2, area: Rect2, color: Color) -> void:
	canvas.draw_rect(Rect2(screen.position + area.position * screen.size, area.size * screen.size), color)


static func _paint_browser(canvas: CanvasItem, screen: Rect2, page: int, character: int) -> void:
	if character == Resident.Character.GIRL:
		canvas.draw_rect(screen, Color("#f0e5ed"))
		_screen_block(canvas, screen, Rect2(0, 0, 1, 0.18), Color("#856f98"))
		_screen_block(canvas, screen, Rect2(0.24, 0.052, 0.68, 0.08), Color("#f6edf4"))
		var thumbnails := [Color("#b87d98"), Color("#8e84b6"), Color("#d39d89")]
		for index in 2:
			var x := 0.09 + index * 0.44
			_screen_block(canvas, screen, Rect2(x, 0.29, 0.37, 0.38), thumbnails[(index + page) % 3])
			_screen_block(canvas, screen, Rect2(x, 0.73, 0.30, 0.055), Color("#745a79"))
			_screen_block(canvas, screen, Rect2(x, 0.84, 0.22, 0.04), Color("#a48ca8"))
		return
	canvas.draw_rect(screen, Color("#e1e7e9"))
	_screen_block(canvas, screen, Rect2(0, 0, 1, 0.18), Color("#6b8294"))
	_screen_block(canvas, screen, Rect2(0.24, 0.052, 0.68, 0.08), Color("#e7edf0"))
	for index in 3:
		var y := 0.27 + index * 0.23
		var thumbnail: Color = [Color("#679eaa"), Color("#9788ac"), Color("#a59d78")][(index + page) % 3]
		_screen_block(canvas, screen, Rect2(0.09, y, 0.25, 0.17), thumbnail)
		_screen_block(canvas, screen, Rect2(0.41, y + 0.01, 0.42 - 0.055 * ((index + page) % 3), 0.05), Color("#4d6679"))
		_screen_block(canvas, screen, Rect2(0.41, y + 0.11, 0.32, 0.035), Color("#8b9eaa"))


static func paint_music(canvas: CanvasItem, screen: Rect2, elapsed: float) -> void:
	canvas.draw_rect(screen, Color("#242b46"))
	_screen_block(canvas, screen, Rect2(0.12, 0.19, 0.31, 0.48), Color("#8b81bc"))
	_screen_block(canvas, screen, Rect2(0.52, 0.27, 0.33, 0.06), Color("#d9d7ed"))
	_screen_block(canvas, screen, Rect2(0.12, 0.81, 0.76, 0.05), Color("#4d5678"))
	_screen_block(canvas, screen, Rect2(0.12, 0.81, 0.76 * fposmod(elapsed / 24.0, 1.0), 0.05), Color("#a9a1dc"))
	for index in 4:
		var height := 0.09 + 0.18 * absf(sin(elapsed * 4.0 + index * 2.0))
		_screen_block(canvas, screen, Rect2(0.53 + index * 0.09, 0.66 - height, 0.036, height), Color("#b3ccec"))


static func chat_speaker(time: float) -> int:
	var phrase := fposmod(time, CHAT_TURN_SECONDS)
	if phrase < 0.18 or phrase > 1.40:
		return -1
	return (floori(time / CHAT_TURN_SECONDS) + 1) % 2


func _paint_chat_pose(canvas: CanvasItem, foot: Vector2, factor: float, character: int,
		right: bool, mug: bool, speaking: bool, tint: Color, greeting_phrase := -1.0) -> void:
	var phrase := fposmod(chat_motion_seconds, CHAT_TURN_SECONDS) if greeting_phrase < 0.0 else greeting_phrase
	var pose := 8 + _chat_pose(phrase, mug, speaking)
	var outfit := outfit_for(character, canvas.layout != canvas.Layout.ROOM)
	var texture := _detail_texture(WALK_STAFF[outfit])
	var frame: Rect2 = MOTION[outfit][pose]
	var source := atlas_region(texture, frame, WALK_SOURCE_SIZE)
	var size := frame.size * (38.0 * factor / frame.size.y)
	var pivot: float = CHAT_PIVOTS[outfit][pose - 8] / frame.size.x
	var origin := foot - Vector2(size.x * (pivot if right else 1.0 - pivot), size.y)
	var nod := 0.0
	if greeting_phrase >= 0.0:
		nod = greeting_nod(false) * 24.0 * factor
	elif coworker.chatting() and not speaking and chat_speaker(chat_motion_seconds) >= 0:
		var progress := clampf((phrase - 0.76) / 0.46, 0.0, 1.0)
		nod = sin(progress * PI) * 0.72 * factor
	# Keep the shoes fixed during a nod or the small inhale between turns.
	nod += 0.18 * factor * sin(elapsed * 1.85 + character * PI)
	var head_height := 0.41
	var head_source := Rect2(source.position, Vector2(source.size.x, source.size.y * head_height))
	var torso_source := Rect2(Vector2(source.position.x, head_source.end.y),
		Vector2(source.size.x, source.size.y - head_source.size.y))
	_paint_oriented_sprite(canvas, texture, head_source, origin + Vector2(0, nod),
		Vector2(size.x, size.y * head_height - nod), right, tint)
	_paint_oriented_sprite(canvas, texture, torso_source, origin + Vector2(0, size.y * head_height),
		Vector2(size.x, size.y * (1.0 - head_height)), right, tint)


static func _chat_pose(phrase: float, mug: bool, speaking: bool) -> int:
	return 2 * int(mug) + int(speaking and phrase >= 0.26 and phrase <= 1.12)


static func walk_pose(direction: Vector2, distance: float) -> int:
	if absf(direction.y) <= absf(direction.x):
		return Resident.walk_phase(distance, Resident.STRIDE_DISTANCE)
	var first := 4 if direction.y > 0.0 else 6
	return first + Resident.walk_phase(distance, Resident.DEPTH_STRIDE_DISTANCE) / 2


# Both rear walk frames show a sole. Plant the feet for the last step at
# the glass, even if the simulation has a fraction of a step left to travel.
static func planting_at_window(route: Route) -> bool:
	return route.is_moving() and route.goal == WINDOW_BREAK and route.position.x == WINDOW_BREAK.x \
		and route.position.y >= WINDOW_BREAK.y and route.position.y <= WINDOW_BREAK.y + 1.5


static func _paint_walk(canvas: CanvasItem, foot: Vector2, factor: float, character: int, route: Route,
		mug: bool, tint: Color) -> void:
	var pose := walk_pose(route.direction(), route.distance_walked)
	_paint_walk_frame(canvas, foot, factor, character, pose, pose >= 4 or route.facing > 0, mug, tint, route.distance_walked)


static func _paint_walk_frame(canvas: CanvasItem, foot: Vector2, factor: float, character: int,
		pose: int, right: bool, mug: bool, tint: Color, distance: float) -> void:
	var frame: Rect2 = MOTION[character][pose]
	var texture := _detail_texture(WALK_STAFF[character])
	var phase := distance * TAU / Resident.STRIDE_DISTANCE
	var height := 37.6 - 0.4 * cos(2.0 * phase) if pose < 4 else 38.0
	var draw_size := frame.size * (height * factor / frame.size.y)
	var origin := foot - draw_size * Vector2(0.5, 1.0)
	_paint_oriented_sprite(canvas, texture, atlas_region(texture, frame, WALK_SOURCE_SIZE), origin, draw_size, right, tint)
	if mug:
		var hand: Vector2 = WALK_GRIPS[pose]
		if not right:
			hand.x = 1.0 - hand.x
		var mug_texture: Texture2D = ApartmentWater.MUGS[character]
		var size := mug_texture.get_size() * (3.8 * factor / mug_texture.get_height())
		canvas.draw_texture_rect(mug_texture, Rect2(origin + hand * draw_size - size * Vector2(0.5, 0.75), size), false, tint)


func _paint_window_stand(canvas: CanvasItem, foot: Vector2, factor: float, character: int,
		tint: Color, gaze := false, mug := false) -> void:
	var texture := _detail_texture(GAZE_SHEET if gaze else STANDING_SHEET)
	var frame: Rect2 = GAZE_FRAMES[int(mug)][character] if gaze else STANDING[character]
	var scale := STAND_HEIGHT * factor / frame.size.y
	# Split below the clasped hands so breathing won't move the legs.
	var split := frame.position.y + 400.0 if gaze else 750.0
	var waist := foot - Vector2(frame.size.x * 0.5, frame.end.y - split) * scale
	var legs := Rect2(frame.position.x, split, frame.size.x, frame.end.y - split)
	canvas.draw_texture_rect_region(texture, Rect2(waist, legs.size * scale), legs, tint)
	# Breathe from the waist up. Neither heel moves while waiting at the glass.
	var upper := Rect2(frame.position, Vector2(frame.size.x, split - frame.position.y))
	var height := upper.size.y * scale + sin(elapsed * TAU / (4.6 + character * 0.7) + character * 2.0) * 0.32 * factor
	var area := Rect2(waist - Vector2(0, height), Vector2(upper.size.x * scale, height))
	canvas.draw_texture_rect_region(texture, area, upper, tint)


static func release_scene_textures() -> void:
	StaffArt.release_frames()
	_last_used.clear()
	_detail_textures.clear()
	_pixel_parts.clear()
	_glazing.clear()
	_atlas_images.clear()
	_leaf_mask = null
	_chair = null


func release_full_layout_art() -> void:
	_pixel_parts.clear()
	_atlas_images.clear()


func release_window_art() -> void:
	_bulbs = null
	_masks.clear()
	transition.reset()


static func _detail_texture(path: String) -> Texture2D:
	_last_used[path] = Time.get_ticks_msec()
	if not _detail_textures.has(path):
		_detail_textures[path] = load(path) as Texture2D
	return _detail_textures[path]


static func _source_image(path: String) -> Image:
	return FurnishingArt.source_image(path)


static func _paint_oriented_sprite(canvas: CanvasItem, texture: Texture2D, region: Rect2, origin: Vector2,
		size: Vector2, right: bool, tint: Color) -> void:
	if right:
		canvas.draw_texture_rect_region(texture, Rect2(origin, size), region, tint)
		return
	var corners := PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN])
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	for corner in corners:
		points.append(origin + corner * size)
		var sample := corner if right else Vector2(1.0 - corner.x, corner.y)
		uv.append((region.position + sample * region.size) / texture.get_size())
	canvas.draw_polygon(points, PackedColorArray([tint]), uv, texture)

func _speech_bubble(canvas: CanvasItem, foot: Vector2, factor: float, right: bool, reveal := 1.0, age := -1.0) -> void:
	var center := foot + Vector2(4 if right else -4, -43) * factor
	var paper := Color("#f3efe3")
	paper.a = reveal
	center.y += factor * 1.5 * (1.0 - reveal)
	var seconds := chat_motion_seconds if age < 0.0 else age
	canvas.draw_rect(Rect2(center - Vector2(4.6, 2.2) * factor, Vector2(9.2, 4.4) * factor), paper)
	canvas.draw_colored_polygon(PackedVector2Array([center + Vector2(-2.2, 1.5) * factor,
		center + Vector2(0.2, 1.5) * factor, center + Vector2(-1.4, 4.2) * factor]), paper)
	for dot in 3:
		var color := Color("#4e627d") if (floori(seconds * 7.0) - dot) % 4 != 0 else Color("#a0afbf")
		color.a = reveal
		canvas.draw_circle(center + Vector2((dot - 1) * 2.3, 0) * factor, factor * 0.48, color)


static func _paint_cup_pose(canvas: Node2D, foot: Vector2, factor: float, character: int, pose: int,
		tint: Color, mirrored := false) -> void:
	var rect: Rect2 = DrinkStation.FRAMES[character][pose]
	var ratio := 38.0 * factor / rect.size.y
	var pivot: float = DrinkStation.FEET[character] - rect.position.x + 480 * pose
	var origin := foot - Vector2(rect.size.x - pivot if mirrored else pivot, rect.size.y) * ratio
	_paint_oriented_sprite(canvas, _detail_texture(DrinkStation.SHEET), rect, origin, rect.size * ratio, not mirrored, tint)


static func _paint_refill(canvas: Node2D, project: Transform2D, foot: Vector2, scale: float,
		character: int, coffee: bool, seconds: float, tint: Color) -> void:
	var stance := DrinkStation.stance_at(project.affine_inverse() * foot, character, coffee, seconds)
	var rim := DrinkStation.rim_offset(character)
	if coffee:
		rim.x = -rim.x
	_paint_cup_pose(canvas, project * stance, scale, character, 0, tint, coffee)
	DrinkStation.paint_drink(canvas, project, coffee, stance + rim, seconds, tint)


static func _paint_seated(canvas: Node2D, foot: Vector2, factor: float, character: int,
		hands: Vector2, tint: Color, headphones := false, nod := 0.0, lean := 0.0, reach := 0.0) -> void:
	StaffArt.seated(canvas, foot, SEATED_HEIGHT * factor,
		character, hands, 0.19 * reach, tint, headphones, nod, lean)


static func skyline_path(period: int, weather: int) -> String:
	if period == Atmosphere.Period.DUSK and weather == Weather.CLEAR:
		return DUSK_SKYLINE
	return "res://art/office/panorama/%s_%s.png" % [
		Atmosphere.Period.keys()[period].to_lower(), Weather.keys()[weather].to_lower()]


static func backdrop(canvas_size: Vector2i, density: int, weather := Weather.CLEAR,
		period := Atmosphere.Period.DAY, lamps_lit := false, desk_lamps := -1, area := Activity.WORK) -> Image:
	var view := _view(Vector2(canvas_size), area)
	var scale_factor := canvas_size.x / view.size.x * density
	var compact := canvas_size == COMPACT_CANVAS_SIZE and area not in [Activity.IDLE, Activity.REST]
	var source := _source_image(COMPACT_SHELL if compact else BACKDROP_PATH)
	var art := view if compact else ART
	var visible := view.intersection(art)
	var region := Rect2i((visible.position - art.position) * Vector2(source.get_size()) / art.size,
		visible.size * Vector2(source.get_size()) / art.size)
	var layer := source.get_region(region)
	if not compact and region.intersects(Rect2i(390, 334, 102, 178)):
		# Extend the exposed upholstery on the studio shell before scaling and
		# lighting. Work on the cropped layer, never on the shared source.
		for x in range(401, 490, 12):
			layer.blit_rect(source, Rect2i(385, 334, 12, 98), Vector2i(x, 334) - region.position)
		for x in range(392, 489, 7):
			layer.blit_rect(source, Rect2i(384, 432, 7, 13), Vector2i(x, 432) - region.position)
		layer.blit_rect(source, Rect2i(257, 445, 99, 67), Vector2i(391, 445) - region.position)
	var position := Vector2i(((visible.position - view.position) * scale_factor).round())
	var size := Vector2i((visible.size * scale_factor).round())
	layer.resize(size.x, size.y, Image.INTERPOLATE_LANCZOS)
	layer.convert(Image.FORMAT_RGBA8)
	var image := Image.create_empty(canvas_size.x * density, canvas_size.y * density, false, Image.FORMAT_RGBA8)
	image.blit_rect(layer, Rect2i(Vector2i.ZERO, size), position)
	var mask := desk_lamps if desk_lamps >= 0 else (3 if lamps_lit else 0)
	Lighting.paint_interior(image, view.position, scale_factor, period, weather, mask)
	var window := _window_for(canvas_size, area)
	var target := Rect2i()
	if window.has_area():
		var panes := _window_panes_for(canvas_size)
		var key := Vector4i(period, weather, panes, roundi(window.position.x))
		if not _glazing.has(key):
			_glazing.clear()
			_glazing[key] = _make_glazing(period, weather, window, panes)
		var glass := _glazing[key].duplicate()
		target = Rect2i((window.position - view.position) * scale_factor, window.size * scale_factor)
		glass.resize(target.size.x, target.size.y, Image.INTERPOLATE_LANCZOS)
		image.blend_rect(glass, Rect2i(Vector2i.ZERO, target.size), target.position)
	if compact:
		# Continuous cool skirting and a narrow lit bevel below the wall.
		var y := roundi(image.get_height() * 0.861)
		var width := image.get_width() - 6 * density
		image.fill_rect(Rect2i(3 * density, y - density, width, density), Color("#606083") * Lighting.tint(Atmosphere.is_night(period), Vector2(73,60), mask, Lighting.daylight(period, weather)))
		image.fill_rect(Rect2i(3 * density, y, width, density + 1), Color("#15172e"))
	else:
		_paint_outer_frame(image, density, target, roundi((FLOOR_EDGE_START - view.position.y) * scale_factor))
	return image


static func _paint_outer_frame(image: Image, density: int, window: Rect2i, floor_start := -1) -> void:
	var size := image.get_size()
	var art := image.get_used_rect()
	var wall_width := WALL_EDGE_WIDTH * density
	var floor_depth := FLOOR_EDGE_WIDTH * density
	var top := maxi(0, art.position.y - 2 * density)
	if window.has_area():
		top = maxi(0, mini(top, window.position.y - wall_width))
	var bottom := mini(size.y, art.end.y + 2 * density)
	var center_x := art.get_center().x
	var wall_y := mini(art.end.y - 1, art.position.y + density)
	var floor_y := maxi(art.position.y, mini(art.end.y - 1, bottom - floor_depth - density))
	var wall := Color("#304958") if size.x == int(SIZE.x * density) else image.get_pixel(center_x, wall_y)
	if size.x == COMPACT_CANVAS_SIZE.x * density and window.has_area():
		wall = wall.lerp(Color("#403b62"), 0.68)
	var floor := image.get_pixel(center_x, floor_y)
	var floor_line := floor_start if floor_start >= 0 else bottom - floor_depth
	for y in range(top, bottom - floor_depth):
		var source_y := clampi(y, wall_y, floor_y)
		var floor_mix := smoothstep(float(floor_line - density), float(floor_line + density), float(y))
		if y < art.position.y:
			image.fill_rect(Rect2i(0, y, size.x, 1), wall)
		for x in wall_width:
			var right := size.x - 1 - x
			var left_tone := wall.lerp(image.get_pixel(maxi(art.position.x, wall_width + density), source_y), 0.25)
			var right_tone := wall.lerp(image.get_pixel(mini(art.end.x - 1, right - wall_width - density), source_y), 0.25)
			var shade := 0.27 if x < density else 0.07
			if not window.has_point(Vector2i(x, y)):
				image.set_pixel(x, y, left_tone.lerp(floor, floor_mix).darkened(shade))
			if not window.has_point(Vector2i(right, y)):
				image.set_pixel(right, y, right_tone.lerp(floor, floor_mix).darkened(shade))
	for y in range(top, top + wall_width):
		var tone := wall.darkened(0.22) if y < top + density else wall.lightened(0.07)
		for x in size.x:
			if not window.has_point(Vector2i(x, y)):
				image.set_pixel(x, y, tone)
	for x in size.x:
		var sample_x := clampi(x, art.position.x + wall_width, art.end.x - wall_width - 1)
		var wood := floor.lerp(image.get_pixel(sample_x, floor_y), 0.5)
		for y in range(bottom - floor_depth, bottom):
			var tone := wood.darkened(0.25) if y >= bottom - density else wood.darkened(0.10)
			if not window.has_point(Vector2i(x, y)):
				image.set_pixel(x, y, tone)


static func _view(canvas_size: Vector2, area := Activity.WORK) -> Rect2:
	if canvas_size == SIZE:
		return Rect2(Vector2.ZERO, SIZE)
	if canvas_size == Vector2(COMPACT_CANVAS_SIZE):
		# Pan between the sofa, desks and window without changing the floor line or scale.
		var left := 67.0
		if area == Activity.REST:
			left = 1.0
		elif area == Activity.IDLE:
			left = 135.0
		var height := COMPACT_VIEW_WIDTH / canvas_size.aspect()
		return Rect2(left, 72.0 - height, COMPACT_VIEW_WIDTH, height)
	var width := 140.0
	var height := width / canvas_size.aspect()
	return Rect2(70.5, 71.0 - height, width, height)


static func _window_for(canvas_size: Vector2i, area := Activity.WORK) -> Rect2:
	if canvas_size != COMPACT_CANVAS_SIZE:
		return WINDOW
	match area:
		Activity.IDLE:
			return LOOKOUT_WINDOW
		_:
			return COMPACT_WINDOW


static func _window_panes_for(canvas_size: Vector2i) -> int:
	return COMPACT_WINDOW_PANES if canvas_size == COMPACT_CANVAS_SIZE else WINDOW_PANES


static func _pane_width(window: Rect2, panes: int) -> float:
	return (window.size.x - FRAME_SIDE * 2.0 - MULLION_WIDTH * (panes - 1)) / panes


static func _frame_paint(point: Vector2, window := WINDOW, panes := WINDOW_PANES) -> Color:
	var edge := point - window.position
	if edge.x < FRAME_SIDE or edge.y < 0.9 or window.end.x - point.x <= FRAME_SIDE or window.end.y - point.y <= 1.0:
		return FRAME_COLOR
	if edge.y < 1.3 or window.end.y - point.y <= 1.45:
		return FRAME_HIGHLIGHT
	var pane_width := _pane_width(window, panes)
	var offset := fposmod(edge.x - FRAME_SIDE, pane_width + MULLION_WIDTH)
	if offset >= pane_width:
		return FRAME_HIGHLIGHT if offset >= pane_width + MULLION_WIDTH - 0.35 else FRAME_COLOR
	return Color.TRANSPARENT


static func _inside_glazing(point: Vector2, window := WINDOW) -> bool:
	if not window.has_point(point):
		return false
	if point.x >= 254 or (point.x < 83 and window == WINDOW):
		# Keep leaves in the regenerated shell in front of the weather layer.
		if _leaf_mask == null:
			var shell := _source_image(BACKDROP_PATH)
			_leaf_mask = Image.create_empty(1120, 352, false, Image.FORMAT_L8)
			for ix in range(73 * 4, 266 * 4):
				if ix >= 83 * 4 and ix < 254 * 4:
					continue
				for iy in range(7 * 4, 41 * 4):
					var uv := (Vector2(ix, iy) / 4.0 - ART.position) / ART.size
					var c := shell.get_pixelv(Vector2i(uv * Vector2(shell.get_size())))
					if c.b < 0.48 and c.g > c.b:
						_leaf_mask.set_pixel(ix, iy, Color.WHITE)
		if _leaf_mask.get_pixelv(Vector2i(point * 4)).r > 0.5:
			return false
	return not (point.x >= 139 and point.x < 143 and point.y > 17)


static func _make_glazing(period: int, weather: int, window: Rect2, panes: int) -> Image:
	const DENSITY := 4
	var size := Vector2i(window.size * DENSITY)
	var path := skyline_path(period, weather)
	var texture := load(path) as Texture2D
	var skyline := texture.get_image()
	# All variants use the same half-resolution grid, starting at source row 192.
	# Keep the approved sunset as the master instead of shipping a second copy.
	if path == DUSK_SKYLINE:
		skyline.resize(1086, 362, Image.INTERPOLATE_LANCZOS)
		skyline = skyline.get_region(Rect2i(0, 96, 1086, 250))
	var width := 1086 if window == WINDOW else 934
	var height := roundi(width * window.size.y / window.size.x)
	var glass := skyline.get_region(Rect2i(0 if window == WINDOW else 44, 0, width, height))
	var clear_night := Atmosphere.is_night(period) and weather == Weather.CLEAR
	glass.resize(size.x, size.y, Image.INTERPOLATE_LANCZOS)
	glass.convert(Image.FORMAT_RGBA8)
	var pane_width := _pane_width(window, panes)
	for y in size.y:
		for x in size.x:
			var point := window.position + (Vector2(x, y) + Vector2(0.5, 0.5)) / DENSITY
			if not _inside_glazing(point, window):
				glass.set_pixel(x, y, Color.TRANSPARENT)
				continue
			var frame := _frame_paint(point, window, panes)
			if frame.a > 0.0:
				glass.set_pixel(x, y, frame)
			elif clear_night:
				var local := point - window.position
				var pane_x := fposmod(local.x - FRAME_SIDE, pane_width + MULLION_WIDTH)
				var edge_distance := minf(pane_x, pane_width - pane_x)
				var side_sheen := 0.055 * (1.0 - smoothstep(0.0, 2.2, edge_distance))
				var top_sheen := 0.07 * (1.0 - smoothstep(1.3, 5.0, local.y))
				if side_sheen + top_sheen > 0.0:
					var exterior := glass.get_pixel(x, y)
					glass.set_pixel(x, y, exterior.lerp(Color("#b0c0d5"), side_sheen + top_sheen))
	return glass


func _paint_window(canvas: Node2D, room: Node2D, project: Transform2D, canvas_size: Vector2i, area: int) -> void:
	var window := _window_for(canvas_size, area)
	var panes := _window_panes_for(canvas_size)
	var projected := project * window
	var frame := Rect2i(projected.position.round(), projected.size.round())
	if not _masks.has(frame.size):
		var mask := Image.create_empty(frame.size.x, frame.size.y, false, Image.FORMAT_L8)
		var sample_step := window.size / Vector2(frame.size)
		for y in frame.size.y:
			for x in frame.size.x:
				var point := window.position + (Vector2(x, y) + Vector2(0.5, 0.5)) * sample_step
				if _inside_glazing(point, window) and _frame_paint(point, window, panes).a == 0.0:
					mask.set_pixel(x, y, Color.WHITE)
		_masks[frame.size] = mask
	var mask: Image = _masks[frame.size]
	room._paint_fireworks(frame, mask, panes, canvas)
	var current_weight := 0.0
	for layer in transition.layers:
		if layer.weather == room.window_condition:
			current_weight += layer.weight
		else:
			WindowScene.paint(canvas, frame, mask, layer.weather, transition.now - layer.birth,
				layer.clouds, layer.weight, CLOUD_DRIFT_OPACITY)
	WindowScene.paint(canvas, frame, mask, room.window_condition, room._weather_seconds,
		transition.layers[-1].clouds, current_weight, CLOUD_DRIFT_OPACITY)
