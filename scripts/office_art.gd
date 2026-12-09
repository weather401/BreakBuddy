extends RefCounted

const Activity := preload("res://scripts/activity_tracker.gd").Activity
const Weather := preload("res://scripts/window_weather.gd").Condition
const WindowScene := preload("res://scripts/window_scene.gd")
const Clouds := preload("res://scripts/window_clouds.gd")
const Atmosphere := preload("res://scripts/room_atmosphere.gd")
const Lighting := preload("res://scripts/office_lighting.gd")
const Resident := preload("res://scripts/resident_art.gd")
const Coworker := preload("res://scripts/office_coworker.gd")
const Route := preload("res://scripts/room_route.gd")
const DrinkStation := preload("res://scripts/office_drink_station.gd")
const ApartmentWater := preload("res://scripts/apartment_water.gd")
const FootContact := preload("res://scripts/foot_contact.gd")
const FurnishingArt := preload("res://scripts/furnishing_art.gd")
const CHAIR := preload("res://art/reference_01/chair.png")
const BACKDROP_PATH := "res://art/office/cubicles.png"
const CLEAR_NIGHT_SKYLINE := "res://art/office/skyline_clear_night.png"
const SKYLINES := {
	Weather.CLEAR: "res://art/office/skyline.png",
	Weather.PARTLY_CLOUDY: "res://art/office/skyline_partly_cloudy.png",
	Weather.CLOUDY: "res://art/office/skyline_cloudy.png",
	Weather.FOG: "res://art/office/skyline_fog.png",
	Weather.LIGHT_RAIN: "res://art/office/skyline_rain.png",
	Weather.SLEET: "res://art/office/skyline_sleet.png",
	Weather.SNOW: "res://art/office/skyline_snow.png",
	Weather.THUNDER: "res://art/office/skyline_thunder.png",
}
const OPEN_CUBICLE_WALL := "res://art/office/open_cubicle_wall.png"
const PLANTER_REPAIR_ART := "res://art/office/planter_repair.png"
const DESK_FLOWERS_ART := "res://art/resident/girl/tv_flowering_plant.png"
const DESK_FLOWERS := Rect2(186.5, 37.0, 9.4, 9.2)
const CABINET_PLANT := Rect2(244.4, 35.6, 9.0, 17.75)
const TASK_LAMP := "res://art/office/task_lamp.png"
const TASK_LAMP_LIT := "res://art/office/task_lamp_lit.png"
const TASK_LAMP_RECTS := [Rect2(119.0, 29.5, 14.3, 16.2), Rect2(182.9, 29.35, 11.0, 15.4)]
const SOFA_SUNSET_PRINT := "res://art/office/sofa_sunset_print.png"
const SOFA_SUNSET_PRINT_RECT := Rect2(39.875, 16.75, 21.5, 16.0)
const SOFA_UPHOLSTERY := "res://art/office/sofa_upholstery.png"
const SOFA_UPHOLSTERY_RECT := Rect2(53, 43, 17, 22)
const SOFA_FLAT_PILLOW := "res://art/office/sofa_flat_pillow.png"
const SOFA_FLAT_PILLOW_RECT := Rect2(30.5, 42.3, 13.5, 15.1)
const SLEEP_MARK := preload("res://art/reference_01/sleep_mark.png")
const SOFA_SITTING := [
	"res://art/office/boy_sofa_sit.png", "res://art/office/girl_sofa_sit.png",
]
const SOFA_LYING := [
	"res://art/office/boy_sofa_inward.png", "res://art/office/girl_sofa_inward.png",
]
const SOFA_WALL_ART := "res://art/office/sofa_plant_wall.png"
const SOFA_WALL := Rect2(63.75, 22, 13.5, 44.5)
const SOFA_PLANT_PATH := "res://art/office/sofa_monstera.png"
const SOFA_PLANT_SOURCE_SIZE := Vector2(793, 1983)
const SOFA_PLANT_SOURCE := Rect2(68, 166, 653, 1643)
const SOFA_PLANT := Rect2(66.7, 30.5, 14.0, 35.2)
const WINDOW_FLOOR_ART := "res://art/office/window_floor.png"
const WINDOW_FLOOR := Rect2(198.5, 41.25, 43, 27.0)
const CABINET_DETAIL := "res://art/office/cabinet_detail.png"
const CABINET_DETAIL_POSITION := Vector2i(1893, 302)
# Pose and attachment coordinates are measured against the original artwork.
const STAFF_SOURCE_SIZES := [Vector2(1536, 1024), Vector2(1709, 920)]
const CUP_SOURCE_SIZE := Vector2(1536, 1024)
const WALK_SOURCE_SIZE := Vector2(1774, 887)
const STAFF := ["res://art/office/boy_work_poses.png", "res://art/office/girl_work_poses.png"]
const HEADPHONE_STAFF := [
	"res://art/office/boy_headphones.png",
	"res://art/office/girl_headphones.png",
]
const CUP_STAFF := [
	"res://art/office/boy_cup_poses.png",
	"res://art/office/girl_cup_poses.png",
]
const CUP_POSES := [
	[Rect2(288, 42, 362, 913), Rect2(875, 44, 341, 911)],
	[Rect2(291, 21, 380, 949), Rect2(881, 21, 386, 949)],
]
const CUP_FOOT_X := [[453.5, 1044.5], [469.0, 1077.0]]
const REFILL_CUP_MOUTHS := [Vector2(587, 350), Vector2(604, 373)]
const WALK_STAFF := ["res://art/office/boy_walk.png", "res://art/office/girl_walk.png"]
const FIREWORKS_STAFF := [
	"res://art/office/boy_fireworks_idle.png", "res://art/office/girl_fireworks_idle.png",
]
const FIREWORKS_STAND_HEIGHT := 37.0
# Four profile frames, then two toward the camera and two away from it.
const WALK_POSES := [
	[Rect2(131, 11, 213, 412), Rect2(594, 10, 153, 410), Rect2(1015, 11, 215, 410), Rect2(1483, 11, 154, 411),
		Rect2(150, 454, 161, 410), Rect2(590, 455, 160, 408), Rect2(1030, 455, 160, 407), Rect2(1471, 456, 161, 406)],
	[Rect2(137, 14, 185, 406), Rect2(586, 14, 158, 404), Rect2(1026, 14, 188, 407), Rect2(1473, 14, 158, 406),
		Rect2(142, 457, 160, 410), Rect2(585, 457, 160, 410), Rect2(1025, 457, 164, 410), Rect2(1471, 457, 162, 410)],
]
const WALK_HANDS := [
	[Vector2(301, 217), Vector2(728, 222), Vector2(1187, 212), Vector2(1609, 225),
		Vector2(271, 662), Vector2(707, 665), Vector2(1170, 713), Vector2(1608, 702)],
	[Vector2(290, 232), Vector2(722, 258), Vector2(1185, 229), Vector2(1607, 252),
		Vector2(189, 680), Vector2(607, 716), Vector2(1168, 671), Vector2(1603, 666)],
]
const CHAT_SPRITES := [
	["res://art/office/boy_chat_listen.png", "res://art/office/boy_chat_speak.png",
		"res://art/office/boy_chat_mug.png"],
	["res://art/office/girl_chat_listen.png", "res://art/office/girl_chat_speak.png",
		"res://art/office/girl_chat_mug.png"],
]
const CHAT_PIVOTS := [[0.540, 0.565, 0.545], [0.582, 0.559, 0.583]]
const SOFA_RECLINING := [
	"res://art/office/boy_sofa_recline.png", "res://art/office/girl_sofa_recline.png",
]
const POSES := [
	[Rect2(65, 73, 402, 891), Rect2(568, 73, 464, 891), Rect2(1124, 43, 337, 913)],
	[Rect2(152, 51, 332, 836), Rect2(682, 54, 415, 833), Rect2(1235, 19, 331, 857)],
]
# Centerline of the chair (or of the feet) in the source image, measured independently of the reaching hand.
const POSE_X := [[266.0, 773.0, 1297.0], [320.0, 854.0, 1402.0]]
const SEATED_HEIGHT := 35.0
const DESK_SIP_STAND := 0.22
const DESK_SIP_PICKUP := 0.70
const DESK_SIP_RAISE := 1.02
const DESK_SIP_LOWER := 1.79
const DESK_SIP_SET_DOWN := 2.09
const DESK_SIP_SIT := 2.57
const DESK_SIP_SECONDS := 2.79
const DESK_TYPING_BEATS := [0, 1, 2, 3, 4, 8, 9, 10, 15, 16, 17, 18, 19, 20, 28, 29, 32, 33, 34]
# Trace above the chair back and below the arms. Coordinates are relative to the seat center and sprite height.
const CHAIR_SEAMS := [
	[Vector2(-1.0, 0.505), Vector2(-0.183, 0.505), Vector2(-0.133, 0.418),
		Vector2(0.133, 0.418), Vector2(0.183, 0.505), Vector2(1.0, 0.505)],
	[Vector2(-1.0, 0.561), Vector2(-0.178, 0.561), Vector2(-0.126, 0.465),
		Vector2(0.126, 0.465), Vector2(0.178, 0.561), Vector2(1.0, 0.561)],
]
const SIZE := Vector2(280, 88)
const COMPACT_CANVAS_SIZE := Vector2i(126, 64)
const COMPACT_VIEW_WIDTH := 142.0
const ART := Rect2(2, 6, 276, 79)
const SOURCE := Rect2(0, 127, 2172, 496)
const SEATS := [Vector2(110, 68), Vector2(172, 68)]
const COFFEE := Vector2(18, 65)
const SOFA_REST := Vector2(47, 65.5)
const SOFA_SIT_SECONDS := 0.40
const SOFA_LIE_SECONDS := 0.82
const MUG_SET_DOWN_SECONDS := 0.35
const CHAT_TURN_SECONDS := 1.65
# The open floor between the right desk and the cabinet is directly in front of the glass.
const WINDOW_BREAK := Vector2(220, 65)
# Stand a step forward of the cabinet, beyond the reach of both chat poses.
const COWORKER_CHAT := Vector2(244, 69)
const COWORKER_FIREWORKS_CHANCE := 0.42
# The outer edge of the open window floor stays clear of both desks and the planter.
const COWORKER_FIREWORKS_SPOT := Vector2(235.0, 69.0)
const DESK_CUPS := [Rect2(96.5, 43.5, 3.6, 4.2), Rect2(158, 43.5, 3.6, 4.2)]
const AISLE_Y := 77.0
const MINI_AISLE_Y := 69.5
const DISPLAY_GLASS := Rect2(771, 260, 144, 80)
# Sample the screen, its stand, and its peripherals from the left-hand desk in the original art.
const COMPUTER_PARTS := [
	Rect2(764, 252, 159, 97), Rect2(832, 348, 25, 17), Rect2(812, 364, 64, 5),
	Rect2(772, 369, 132, 22), Rect2(914, 370, 30, 19),
]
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
# Leaf silhouettes in the original backdrop, where the right planter overlaps the new glass.
static var _right_plant_leaves: Array[PackedVector2Array] = [
	PackedVector2Array([
		Vector2(2028, 241), Vector2(2040, 238), Vector2(2058, 239), Vector2(2072, 244),
		Vector2(2087, 254), Vector2(2100, 277), Vector2(2090, 287), Vector2(2070, 276),
		Vector2(2054, 257), Vector2(2042, 250), Vector2(2029, 245),
	]),
	PackedVector2Array([
		Vector2(2009, 269), Vector2(2014, 267), Vector2(2027, 264), Vector2(2044, 266),
		Vector2(2060, 271), Vector2(2074, 277), Vector2(2088, 293), Vector2(2102, 319),
		Vector2(2089, 317), Vector2(2074, 309), Vector2(2060, 296), Vector2(2046, 285),
		Vector2(2033, 278), Vector2(2022, 273), Vector2(2009, 272),
	]),
	PackedVector2Array([
		Vector2(2063, 322), Vector2(2069, 324), Vector2(2082, 335), Vector2(2092, 351),
		Vector2(2090, 359), Vector2(2076, 351), Vector2(2064, 338),
	]),
]
# Outlines in the original art, measured from the upper left of the two cubicles.
const OCCLUDER_ORIGIN := Vector2(560, 187)
static var _desk_occluders: Array[PackedVector2Array] = [
	PackedVector2Array([
		Vector2(499, 8), Vector2(521, 8), Vector2(536, 27), Vector2(536, 181),
		Vector2(502, 181),
	]),
	PackedVector2Array([
		Vector2(205, 65), Vector2(359, 65), Vector2(363, 69), Vector2(363, 157),
		Vector2(360, 162), Vector2(298, 162), Vector2(299, 173), Vector2(312, 179),
		Vector2(252, 179), Vector2(271, 172), Vector2(271, 162), Vector2(206, 162),
		Vector2(204, 158),
	]),
	PackedVector2Array([
		Vector2(54, 124), Vector2(58, 115), Vector2(124, 115), Vector2(134, 123),
		Vector2(134, 181), Vector2(54, 181),
	]),
	PackedVector2Array([
		Vector2(147, 136), Vector2(153, 130), Vector2(157, 141), Vector2(161, 132),
		Vector2(168, 132), Vector2(172, 140), Vector2(176, 133), Vector2(180, 136),
		Vector2(174, 156), Vector2(177, 162), Vector2(176, 181), Vector2(146, 181),
		Vector2(146, 159), Vector2(150, 153),
	]),
	PackedVector2Array([
		Vector2(556, 148), Vector2(557, 119), Vector2(574, 117), Vector2(577, 110),
		Vector2(613, 110), Vector2(616, 118), Vector2(626, 119), Vector2(628, 122),
		Vector2(643, 122), Vector2(645, 152), Vector2(702, 152), Vector2(704, 181),
		Vector2(556, 181),
	]),
	PackedVector2Array([
		Vector2(785, 146), Vector2(788, 142), Vector2(840, 142), Vector2(842, 148),
		Vector2(842, 181), Vector2(785, 181),
	]),
	PackedVector2Array([
		Vector2(841, 109), Vector2(845, 107), Vector2(854, 128), Vector2(855, 107),
		Vector2(861, 107), Vector2(861, 132), Vector2(870, 111), Vector2(875, 110),
		Vector2(874, 117), Vector2(864, 151), Vector2(873, 154), Vector2(874, 181),
		Vector2(844, 181), Vector2(844, 155), Vector2(853, 151),
	]),

]
# Patch only the vacated footprints below the sill and around the two outer posts.
static var _wall_repairs: Array[PackedVector2Array] = [
	PackedVector2Array([
		Vector2(20, 156), Vector2(60, 156), Vector2(60, 180), Vector2(54, 183),
		Vector2(42, 207), Vector2(42, 216), Vector2(51, 217), Vector2(51, 315),
		Vector2(40, 326), Vector2(20, 326),
	]),
	PackedVector2Array([
		Vector2(950, 156), Vector2(1008, 156), Vector2(1008, 328), Vector2(974, 328),
		Vector2(974, 216), Vector2(981, 216), Vector2(981, 205), Vector2(961, 178),
	]),
	PackedVector2Array([Vector2(51, 155), Vector2(500, 155), Vector2(500, 178), Vector2(51, 178)]),
	PackedVector2Array([Vector2(536, 155), Vector2(961, 155), Vector2(961, 178), Vector2(536, 178)]),
]
# Original girl desk plant, in the source-art coordinates used by the wall repairs.
const PLANT_SOURCE := Rect2i(880, 77, 77, 114)
static var _plant_outline := PackedVector2Array([
		Vector2(884, 92), Vector2(889, 85), Vector2(899, 84), Vector2(908, 88),
		Vector2(914, 91), Vector2(919, 81), Vector2(934, 79), Vector2(939, 85),
		Vector2(936, 93), Vector2(925, 103), Vector2(923, 105), Vector2(936, 99),
		Vector2(949, 99), Vector2(953, 106), Vector2(947, 114), Vector2(936, 119),
		Vector2(925, 117), Vector2(923, 128), Vector2(934, 124), Vector2(947, 124),
		Vector2(951, 132), Vector2(945, 140), Vector2(932, 143), Vector2(925, 141),
		Vector2(925, 149), Vector2(938, 150), Vector2(942, 155), Vector2(939, 180),
		Vector2(934, 188), Vector2(904, 188), Vector2(897, 180), Vector2(896, 155), Vector2(901, 143), Vector2(901, 138),
		Vector2(892, 143), Vector2(883, 140), Vector2(885, 131), Vector2(892, 126),
		Vector2(906, 126), Vector2(907, 119), Vector2(897, 124), Vector2(889, 121),
		Vector2(886, 115), Vector2(888, 112), Vector2(901, 109), Vector2(909, 114),
		Vector2(911, 106), Vector2(899, 105),
	])
const PLANTER_REPAIR := [Rect2i(422, 125, 88, 120), Rect2i(879, 74, 77, 121)]
const WINDOW_LIGHT := [
	Color(0.98, 0.69, 0.55, 0.18), Color.TRANSPARENT,
	Color(0.91, 0.44, 0.31, 0.29), Color(0.19, 0.25, 0.43, 0.76),
]

static var _glazing: Dictionary[Vector4i, Image] = {}
static var _wall_patch: Image
static var _planter_patches: Array[Image] = []
static var _cabinet_plant_texture: ImageTexture
static var _window_floor: Image
static var _sofa_wall: Image
static var _boy_walk_cutout: ImageTexture
static var _sprite_textures: Dictionary[String, Texture2D] = {}
static var _detail_textures: Dictionary[String, Texture2D] = {}
static var _seated_textures: Dictionary[int, Texture2D] = {}
static var _computer_textures: Array[ImageTexture] = []

var _sofa_plant_texture: Texture2D
var _masks: Dictionary[Vector2i, Image] = {}
var _tint_masks: Dictionary[Vector2i, ImageTexture] = {}
var _clouds := Clouds.new()
var coworker := Coworker.new()
var elapsed := 0.0
var cup_owner := -1
var window_mug_random := RandomNumberGenerator.new()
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
const COWORKER_GREETING_SECONDS := 1.45


func reset_cup() -> void:
	cup_owner = -1
	_destination_after_mug = Vector2.INF
	_pick_up_mug = false
	_mug_set_down_seconds = 0.0
	sip_seconds = 0.0
	greeting_remaining = 0.0


func snap_resident(route: Route, target: Vector2, character: int) -> void:
	var holding_mug := target == WINDOW_BREAK and (cup_owner == character or _pick_up_mug
		or (route.goal != WINDOW_BREAK and window_mug_random.randf() < 0.5))
	reset_cup()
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
	greeting_remaining = maxf(0.0, greeting_remaining - delta)
	var at_break := _at_break_spot(route, action)
	sip_seconds = sip_seconds + delta if cup_owner >= 0 and at_break else 0.0
	if greeting_remaining > 0.0 and coworker.route.position == seat_for(1 - character) and not coworker.route.is_moving():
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
	var previous_character := 1 - character
	var previous_has_mug := cup_owner == previous_character or desk_sip_holds_cup(sip_time)
	if not _desk_sip_seated(sip_time):
		previous.snap_to(_desk_sip_foot(previous_character, sip_time))
	reset_cup()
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


static func _on_backdrop(region: Rect2) -> Rect2:
	var scale := ART.size / SOURCE.size
	return Rect2(ART.position + (region.position - SOURCE.position) * scale, region.size * scale)


static func screen_at(seat: Vector2) -> Rect2:
	var screen := _on_backdrop(DISPLAY_GLASS)
	screen.position.x += seat.x - SEATS[0].x
	return screen


static func atlas_region(texture: Texture2D, original: Rect2, original_size: Vector2) -> Rect2:
	var scale := texture.get_size() / original_size
	return Rect2(original.position * scale, original.size * scale)


static func _scene_projection(canvas_size: Vector2i, area := Activity.WORK) -> Transform2D:
	var view := _view(Vector2(canvas_size), area)
	var scale_factor := canvas_size.x / view.size.x
	return Transform2D(0.0, Vector2.ONE * scale_factor, 0.0, -view.position * scale_factor)


static func desk_mug_rect(canvas_size: Vector2i, character: int) -> Rect2:
	var project := _scene_projection(canvas_size)
	return ApartmentWater.desk_mug_rect(character, Rect2(Rect2i(project * DESK_CUPS[character])))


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


func greet_coworker(character: int) -> void:
	if _coworker_can_greet(character) and greeting_remaining <= 0.0:
		greeting_remaining = COWORKER_GREETING_SECONDS


static func desk_sip_holds_cup(seconds: float) -> bool:
	return seconds >= DESK_SIP_PICKUP and seconds < DESK_SIP_SET_DOWN


static func _desk_sip_seated(seconds: float) -> bool:
	return seconds < DESK_SIP_STAND or seconds >= DESK_SIP_SIT


static func _desk_sip_pose(seconds: float) -> int:
	return int(seconds >= DESK_SIP_RAISE and seconds < DESK_SIP_LOWER)


static func _desk_sip_direction(seconds: float) -> Vector2:
	return Vector2.LEFT if seconds < DESK_SIP_PICKUP else Vector2.RIGHT


static func _desk_sip_pickup_foot(character: int) -> Vector2:
	var region: Rect2 = CUP_POSES[character][0]
	var rim := Vector2(CUP_FOOT_X[character][0], region.end.y)
	var mug: Rect2 = DESK_CUPS[character]
	return Vector2(mug.get_center().x, mug.position.y + 0.5) - (
		REFILL_CUP_MOUTHS[character] - rim) * (38.0 / region.size.y)


static func _desk_sip_progress(seconds: float) -> float:
	return smoothstep(DESK_SIP_STAND, DESK_SIP_PICKUP, seconds) * (
		1.0 - smoothstep(DESK_SIP_SET_DOWN, DESK_SIP_SIT, seconds))


static func _desk_sip_distance(character: int, seconds: float) -> float:
	var progress := _desk_sip_progress(seconds)
	return seat_for(character).distance_to(_desk_sip_pickup_foot(character)) * (
		progress if seconds < DESK_SIP_PICKUP else 1.0 - progress)


static func _desk_sip_foot(character: int, seconds: float) -> Vector2:
	return seat_for(character).lerp(_desk_sip_pickup_foot(character), _desk_sip_progress(seconds))


static func _paint_desk_sip_standing(room: Node2D, project: Transform2D, character: int,
		seconds: float, lamps_lit: bool, desk_lamps: int) -> void:
	var spot := _desk_sip_foot(character, seconds)
	var foot := project * spot
	var factor := project.x.x
	var tint := Lighting.tint(lamps_lit, spot - Vector2(0, 16), desk_lamps)
	FootContact.paint(room, foot, 9.5 * factor)
	if desk_sip_holds_cup(seconds):
		_paint_cup_pose(room, foot, factor, character, _desk_sip_pose(seconds), tint)
	else:
		_paint_walk_frame(room, foot, factor, character,
			walk_pose(_desk_sip_direction(seconds), _desk_sip_distance(character, seconds)),
			_desk_sip_direction(seconds).x > 0.0, false, tint)


func paint(room: Node2D, canvas_size: Vector2i) -> void:
	var action: int = room.activity
	var area: int = room.office_presentation_area()
	var project := _scene_projection(canvas_size, area)
	var view := _view(Vector2(canvas_size), area)
	var scale_factor := project.x.x
	var lamps_lit: bool = room.lights_on
	var desk_lamps := int(room.desk_lamp_on(0)) | (int(room.desk_lamp_on(1)) << 1)
	if _window_for(canvas_size, area).has_area():
		_paint_window(room, project, canvas_size, room.period, room.window_condition, room._weather_seconds, area)
	var lamp := _detail_texture(TASK_LAMP_LIT if desk_lamps & 1 else TASK_LAMP)
	room.draw_texture_rect(lamp, project * TASK_LAMP_RECTS[0], false)
	lamp = _detail_texture(TASK_LAMP_LIT if desk_lamps & 2 else TASK_LAMP)
	var right_lamp := project * TASK_LAMP_RECTS[1]
	_paint_oriented_sprite(room, lamp, Rect2(Vector2.ZERO, lamp.get_size()), right_lamp.position,
		right_lamp.size, false, Color.WHITE)
	var full := Vector2(canvas_size) == SIZE
	if full:
		if _sofa_plant_texture == null:
			_sofa_plant_texture = load(SOFA_PLANT_PATH) as Texture2D
		var plant_region := atlas_region(_sofa_plant_texture, SOFA_PLANT_SOURCE, SOFA_PLANT_SOURCE_SIZE)
		room.draw_texture_rect_region(_sofa_plant_texture, project * SOFA_PLANT, plant_region,
			Lighting.tint(lamps_lit, SOFA_PLANT.get_center()))
		if _cabinet_plant_texture == null:
			_cabinet_plant_texture = ImageTexture.create_from_image(_make_cabinet_plant(_source_image(BACKDROP_PATH)))
		room.draw_texture_rect(_cabinet_plant_texture, project * CABINET_PLANT, false,
			Lighting.tint(lamps_lit, CABINET_PLANT.get_center()))
	room.draw_texture_rect(_detail_texture(DESK_FLOWERS_ART), project * DESK_FLOWERS, false,
		Lighting.tint(lamps_lit, DESK_FLOWERS.get_center()))
	if view.has_point(COFFEE):
		var drink := -1
		if coworker.action == Coworker.Action.COFFEE and not coworker.route.is_moving() and (
				coworker.elapsed >= DrinkStation.POUR_START and coworker.elapsed < DrinkStation.POUR_STOP):
			drink = int(coworker.coffee_drink)
		DrinkStation.paint(room, project, Lighting.tint(lamps_lit, Vector2(23, 39)), drink, lamps_lit)

	var active_character: int = room.resident.character
	var chat: bool = not room.watching_fireworks and coworker.chatting() and _at_break_spot(room.route, action)
	var greeting := greeting_remaining > 0.0 and _coworker_can_greet(active_character)
	var speaker := chat_speaker(chat_motion_seconds)
	for character in STAFF.size():
		var seat := seat_for(character)
		if not view.has_point(seat):
			continue
		var selected := character == active_character
		var route: Route = room.route if selected else coworker.route
		var sipping: bool = selected and room.desk_sip >= 0.0
		var seated := route.position == seat and not route.is_moving() and (
			not selected or not is_setting_down_mug(route, character)) and (
			not sipping or _desk_sip_seated(room.desk_sip))
		if character == 1:
			if _computer_textures.is_empty():
				_prepare_computer_textures(_source_image(BACKDROP_PATH))
			for index in COMPUTER_PARTS.size():
				var part: Rect2 = COMPUTER_PARTS[index]
				var target := _on_backdrop(part)
				target.position.x += seat.x - SEATS[0].x
				room.draw_texture_rect(_computer_textures[index], project * target, false,
					Lighting.tint(lamps_lit, target.get_center()))
		if character != cup_owner and (selected or not coworker.has_mug) and (
				not sipping or not desk_sip_holds_cup(room.desk_sip)):
			var cup: Rect2 = DESK_CUPS[character]
			ApartmentWater.paint_on_desk(room, character, Rect2i(project * cup), Lighting.tint(lamps_lit, cup.get_center()))
		var screen := project * screen_at(seat)
		var tint := Lighting.tint(lamps_lit, seat - Vector2(0, 15), desk_lamps)
		var lit: bool = screen_awake[character]
		if not lit:
			room.draw_rect(screen, Color("#222631") * tint)
		else:
			_paint_monitor(room, screen, character)
		if seated:
			# The glass and screens emit their own light. Nearby sprites pick up a little screen fill.
			if selected and action == Activity.SLEEP:
				_paint_desk_doze(room, project, seat, character, tint)
			elif lit:
				if lamps_lit:
					tint = tint.lerp(Color("#c2c8ed"), 0.14)
				if sipping:
					var nod := 0.055 * (smoothstep(0.0, DESK_SIP_STAND, room.desk_sip) -
						smoothstep(DESK_SIP_SIT, DESK_SIP_SECONDS, room.desk_sip))
					_paint_staff(room, project * seat, scale_factor, character, 0, Vector2.ZERO,
						tint, _desk_headphones(room), nod)
				else:
					_paint_desk(room, screen, project * seat, scale_factor, character, selected, tint, greeting and not selected)
			else:
				_paint_staff(room, project * seat, scale_factor, character, 0, Vector2.ZERO, tint)
		else:
			room.draw_texture_rect(CHAIR, project * Rect2(seat - Vector2(8, 21), Vector2(16, 21)), false, tint)

	if view.has_point(SOFA_REST) and sofa_rest_seconds >= SOFA_SIT_SECONDS and (
			resting_on_sofa(room.route) or resting_on_sofa(coworker.route)):
		room.draw_texture_rect(_detail_texture(SOFA_FLAT_PILLOW), project * SOFA_FLAT_PILLOW_RECT, false,
			Lighting.tint(lamps_lit, SOFA_FLAT_PILLOW_RECT.get_center()))

	# Back-to-front ordering lets a resident cross behind the other along the aisle.
	var characters := [active_character, 1 - active_character]
	if room.route.position.y > coworker.route.position.y:
		characters.reverse()
	for character: int in characters:
		var selected := character == active_character
		var route: Route = room.route if selected else coworker.route
		if selected and room.desk_sip >= 0.0:
			if not _desk_sip_seated(room.desk_sip):
				_paint_desk_sip_standing(room, project, character, room.desk_sip, lamps_lit, desk_lamps)
			continue
		if selected and is_setting_down_mug(route, character):
			var drop_spot := _desk_sip_pickup_foot(character)
			_paint_cup_pose(room, project * drop_spot, scale_factor, character, 0,
				Lighting.tint(lamps_lit, drop_spot - Vector2(0, 16), desk_lamps))
			continue
		if not view.has_point(route.position) or (route.position == seat_for(character) and not route.is_moving()):
			continue
		var foot: Vector2 = project * route.position
		var has_mug := cup_owner == character if selected else coworker.has_mug
		var tint := Lighting.tint(lamps_lit, route.position - Vector2(0, 16), desk_lamps)
		if resting_on_sofa(route):
			_paint_sofa_rest(room, project, character, route.goal == SOFA_REST, tint)
			continue
		FootContact.paint(room, foot, 9.5 * scale_factor)
		if greeting and not selected and not chat:
			_paint_chat_pose(room, foot, scale_factor, character, route.facing > 0, has_mug, true, tint, 0.55)
		elif chat:
			var speaking := int(not selected) == speaker
			_paint_chat_pose(room, foot, scale_factor, character, selected, has_mug, speaking, tint)
			if speaking and (selected or not greeting):
				_speech_bubble(room, foot, scale_factor, selected)
		elif not selected and not route.is_moving() and route.position == COFFEE:
			_paint_refill(room, project, foot, scale_factor, character, coworker.coffee_drink, coworker.elapsed, tint)
		elif route.is_moving():
			_paint_walk(room, foot, scale_factor, character, route, has_mug, tint)
		elif (selected and room.watching_fireworks and route.position == WINDOW_BREAK) or (
				not selected and coworker.action == Coworker.Action.FIREWORKS):
			_paint_fireworks_stand(room, foot, scale_factor, character, tint)
		elif has_mug:
			var sip := selected and _at_break_spot(route, action) and ApartmentWater.sip_lift(sip_seconds + 5.0) > 0.5
			_paint_cup_pose(room, foot, scale_factor, character, int(sip), tint)
		else:
			_paint_staff(room, foot, scale_factor, character, 2, Vector2.ZERO, tint)
	if greeting:
		_speech_bubble(room, project * coworker.route.position, scale_factor, active_character == 0)


func _paint_desk_doze(canvas: Node2D, project: Transform2D, seat: Vector2, character: int, tint: Color) -> void:
	var nod := 0.07 + sin(elapsed * TAU / 3.6) * 0.015
	_paint_staff(canvas, project * seat, project.x.x, character, 0, Vector2.ZERO, tint, false, nod)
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
	var frame := _sofa_frame(character, time)
	if time < SOFA_SIT_SECONDS:
		var size := frame.get_size() * (29.0 / frame.get_height())
		var settle := smoothstep(0.0, SOFA_SIT_SECONDS, time)
		var feet := SOFA_REST + Vector2(0, lerpf(-1.0, -0.2, settle))
		canvas.draw_texture_rect(frame, project * Rect2(feet - size * Vector2(0.5, 1), size), false, tint)
		return
	if time < SOFA_LIE_SECONDS:
		var size := frame.get_size() * (24.0 / frame.get_width())
		var settle := smoothstep(SOFA_SIT_SECONDS, SOFA_LIE_SECONDS, time)
		var contact := Vector2(lerpf(47.5, 46.7, settle), lerpf(56.6, 55.6, settle))
		var rect := Rect2(contact - size * Vector2(0.52, 1.0), size)
		canvas.draw_texture_rect(frame, project * rect, false, tint)
		return

	var size := frame.get_size() * (30.5 / frame.get_width())
	var base := Vector2(32.2, 55.4)
	var shadow := project * (base + Vector2(15.3, 0.15))
	canvas.draw_set_transform(shadow, 0.0, Vector2(1.0, 0.13))
	canvas.draw_circle(Vector2.ZERO, 14.0 * project.x.length(), Color(0.06, 0.12, 0.14, 0.19), true)
	canvas.draw_set_transform(Vector2.ZERO)
	var resting := project * Rect2(base - Vector2(0, size.y), size)
	var sleep_time := time - SOFA_LIE_SECONDS
	var breath := sin(sleep_time * TAU / 4.15) * 0.23
	_paint_side_sleep_pose(canvas, frame, resting, project.x.length(), breath, tint)
	if settling:
		var drift := fposmod(sleep_time, 2.6) / 2.6
		var opacity := smoothstep(0.0, 0.12, drift) * (1.0 - smoothstep(0.65, 1.0, drift))
		var position := base + Vector2(1.5, -size.y - 7.5) + Vector2(1.7, -3.2) * drift
		canvas.draw_texture_rect(SLEEP_MARK, project * Rect2(position, Vector2(8, 4.5)), false,
			Color(1.0, 1.0, 1.0, opacity))


static func _sofa_frame(character: int, seconds: float) -> Texture2D:
	if seconds < SOFA_SIT_SECONDS:
		return _detail_texture(SOFA_SITTING[character])
	if seconds < SOFA_LIE_SECONDS:
		return _detail_texture(SOFA_RECLINING[character])
	return _detail_texture(SOFA_LYING[character])


static func _paint_side_sleep_pose(canvas: CanvasItem, texture: Texture2D, area: Rect2,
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
	var stroke: int = room._desk_input_beat if native_input else beat
	var fingers := Vector2.ZERO
	var click: bool = mouse and (Time.get_ticks_msec() < room._click_until if native_input else beat % 4 == 0)
	if typing:
		fingers = Vector2(1.3, 0.40) if stroke % 4 < 2 else Vector2(0.40, 1.3)
	if mouse:
		fingers.y = 2.5 if click else 1.65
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
		var progress := clampf((COWORKER_GREETING_SECONDS - greeting_remaining - 0.10) / 0.64, 0.0, 1.0)
		nod = sin(progress * PI) * 0.035
	_paint_staff(room, seat, scale, character, int(mouse), fingers, tint, headphones, nod)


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
	var pose := _chat_pose(phrase, mug, speaking)
	var texture := _detail_texture(CHAT_SPRITES[character][pose])
	var size := texture.get_size() * (38.0 * factor / texture.get_height())
	var pivot: float = CHAT_PIVOTS[character][pose]
	var origin := foot - Vector2(size.x * (pivot if right else 1.0 - pivot), size.y)
	var nod := 0.0
	if not speaking and chat_speaker(chat_motion_seconds) >= 0:
		var progress := clampf((phrase - 0.76) / 0.46, 0.0, 1.0)
		nod = sin(progress * PI) * 0.72 * factor
	var source := Rect2(Vector2.ZERO, texture.get_size())
	# Compress just the head for a small nod while the torso and feet stay planted.
	var head_height := 0.32
	var head_source := Rect2(Vector2.ZERO, Vector2(source.size.x, source.size.y * head_height))
	var torso_source := Rect2(Vector2(0, head_source.end.y),
		Vector2(source.size.x, source.size.y - head_source.size.y))
	_paint_oriented_sprite(canvas, texture, head_source, origin + Vector2(0, nod),
		Vector2(size.x, size.y * head_height - nod), right, tint)
	_paint_oriented_sprite(canvas, texture, torso_source, origin + Vector2(0, size.y * head_height),
		Vector2(size.x, size.y * (1.0 - head_height)), right, tint)


static func _chat_pose(phrase: float, mug: bool, speaking: bool) -> int:
	if mug:
		return 2
	return int(speaking and phrase >= 0.31 and phrase <= 0.90)


static func walk_pose(direction: Vector2, distance: float) -> int:
	if absf(direction.y) <= absf(direction.x):
		return Resident.walk_phase(distance, Resident.STRIDE_DISTANCE)
	var first := 4 if direction.y > 0.0 else 6
	return first + Resident.walk_phase(distance, Resident.DEPTH_STRIDE_DISTANCE) / 2


static func _paint_walk(canvas: CanvasItem, foot: Vector2, factor: float, character: int, route: Route,
		mug: bool, tint: Color) -> void:
	var pose := walk_pose(route.direction(), route.distance_walked)
	_paint_walk_frame(canvas, foot, factor, character, pose, pose >= 4 or route.facing > 0, mug, tint)


static func _paint_walk_frame(canvas: CanvasItem, foot: Vector2, factor: float, character: int,
		pose: int, right: bool, mug: bool, tint: Color) -> void:
	var region: Rect2 = WALK_POSES[character][pose]
	var height := 37.0 if pose % 2 == 0 else 38.0
	var draw_size := region.size * (height * factor / region.size.y)
	var origin := foot - Vector2(draw_size.x * 0.5, draw_size.y)
	var texture := _walk_texture(character)
	_paint_oriented_sprite(canvas, texture, atlas_region(texture, region, WALK_SOURCE_SIZE), origin, draw_size, right, tint)
	if mug:
		var grip: Vector2 = WALK_HANDS[character][pose]
		var hand := (grip - region.position) / region.size
		if not right:
			hand.x = 1.0 - hand.x
		var mug_texture: Texture2D = ApartmentWater.MUGS[character]
		var size := mug_texture.get_size() * (3.8 * factor / mug_texture.get_height())
		canvas.draw_texture_rect(mug_texture, Rect2(origin + hand * draw_size - size * Vector2(0.5, 0.75), size), false, tint)


func _paint_fireworks_stand(canvas: CanvasItem, foot: Vector2, factor: float, character: int, tint: Color) -> void:
	var texture := _detail_texture(FIREWORKS_STAFF[character])
	var size := texture.get_size() * (FIREWORKS_STAND_HEIGHT * factor / texture.get_height())
	# Keep both shoes planted, with gentle breathing on different rhythms.
	var cycle := 4.6 + character * 0.7
	size.y += sin(elapsed * TAU / cycle + character * 2.0) * 0.32 * factor
	canvas.draw_texture_rect(texture, Rect2(foot - size * Vector2(0.5, 1.0), size), false, tint)


static func release_scene_textures() -> void:
	_sprite_textures.clear()
	_detail_textures.clear()
	_seated_textures.clear()
	_computer_textures.clear()
	_glazing.clear()
	_planter_patches.clear()
	_wall_patch = null
	_window_floor = null
	_sofa_wall = null
	_cabinet_plant_texture = null
	_boy_walk_cutout = null


func release_full_layout_art() -> void:
	_sofa_plant_texture = null
	_cabinet_plant_texture = null


func release_window_art() -> void:
	_masks.clear()
	_tint_masks.clear()
	_clouds = Clouds.new()


static func _detail_texture(path: String) -> Texture2D:
	if not _detail_textures.has(path):
		_detail_textures[path] = load(path) as Texture2D
	return _detail_textures[path]


static func seated_texture(character: int) -> Texture2D:
	if not _seated_textures.has(character):
		_seated_textures[character] = load(STAFF[character]) as Texture2D
	return _seated_textures[character]


static func _source_image(path: String) -> Image:
	return FurnishingArt.source_image(path)


static func _prepare_computer_textures(source: Image) -> void:
	for part: Rect2 in COMPUTER_PARTS:
		_computer_textures.append(ImageTexture.create_from_image(source.get_region(Rect2i(part))))


static func _sprite_texture(path: String) -> Texture2D:
	if not _sprite_textures.has(path):
		if _sprite_textures.size() >= 4:
			_sprite_textures.erase(_sprite_textures.keys()[0])
		_sprite_textures[path] = load(path) as Texture2D
	return _sprite_textures[path]


static func _walk_texture(character: int) -> Texture2D:
	if character == Resident.Character.GIRL:
		return _sprite_texture(WALK_STAFF[character])
	if _boy_walk_cutout == null:
		# Keep the sprite outlines while removing the translucent studio halo in this atlas.
		var source := _source_image(WALK_STAFF[character])
		source.convert(Image.FORMAT_RGBA8)
		var pixels := source.get_data()
		for offset in range(3, pixels.size(), 4):
			pixels[offset] = roundi(smoothstep(0.66, 0.86, float(pixels[offset]) / 255.0) * 255.0)
		_boy_walk_cutout = ImageTexture.create_from_image(Image.create_from_data(
			source.get_width(), source.get_height(), false, Image.FORMAT_RGBA8, pixels))
	return _boy_walk_cutout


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

func _speech_bubble(canvas: CanvasItem, foot: Vector2, factor: float, right: bool) -> void:
	var center := foot + Vector2(4 if right else -4, -43) * factor
	var paper := Color("#f3efe3")
	canvas.draw_rect(Rect2(center - Vector2(4.6, 2.2) * factor, Vector2(9.2, 4.4) * factor), paper)
	canvas.draw_colored_polygon(PackedVector2Array([center + Vector2(-2.2, 1.5) * factor,
		center + Vector2(0.2, 1.5) * factor, center + Vector2(-1.4, 4.2) * factor]), paper)
	for dot in 3:
		var color := Color("#4e627d") if (floori(chat_motion_seconds * 7.0) - dot) % 4 != 0 else Color("#a0afbf")
		canvas.draw_circle(center + Vector2((dot - 1) * 2.3, 0) * factor, factor * 0.48, color)


static func _paint_cup_pose(canvas: Node2D, foot: Vector2, factor: float, character: int, pose: int,
		tint: Color, mirrored := false) -> void:
	var region: Rect2 = CUP_POSES[character][pose]
	var scale := 38.0 * factor / region.size.y
	var pivot: float = CUP_FOOT_X[character][pose] - region.position.x
	var origin := foot - Vector2(region.size.x - pivot if mirrored else pivot, region.size.y) * scale
	var texture := _sprite_texture(CUP_STAFF[character])
	_paint_oriented_sprite(canvas, texture, atlas_region(texture, region, CUP_SOURCE_SIZE),
		origin, region.size * scale, not mirrored, tint)


static func _paint_refill(canvas: Node2D, project: Transform2D, foot: Vector2, scale: float,
		character: int, coffee: bool, seconds: float, tint: Color) -> void:
	var region: Rect2 = CUP_POSES[character][0]
	var rim: Vector2 = REFILL_CUP_MOUTHS[character]
	var cup_offset := Vector2(rim.x - CUP_FOOT_X[character][0], rim.y - region.end.y) * (
		38.0 / region.size.y)
	var lift := smoothstep(0.0, DrinkStation.POUR_START, seconds) * (
		1.0 - smoothstep(2.74, 3.1, seconds))
	var shift := Vector2(1.15 if coffee else 0.0, 0.45 - lift * 0.75)
	if coffee:
		cup_offset.x = -cup_offset.x
	_paint_cup_pose(canvas, foot + shift * scale, scale, character, 0, tint, coffee)
	var mouth := project.affine_inverse() * foot + shift + cup_offset
	DrinkStation.paint_drink(canvas, project, coffee, mouth, seconds, tint)


static func _paint_staff(canvas: Node2D, foot: Vector2, factor: float, character: int,
		pose: int, hands: Vector2, tint: Color, headphones := false, nod := 0.0) -> void:
	var seated := seated_texture(character)
	var texture: Texture2D = _sprite_texture(HEADPHONE_STAFF[character]) if headphones else seated
	var region: Rect2 = POSES[character][pose]
	if pose == 2:
		var ratio := 38.0 * factor / region.size.y
		var origin := foot - Vector2(POSE_X[character][pose] - region.position.x, region.size.y) * ratio
		canvas.draw_texture_rect_region(texture, Rect2(origin, region.size * ratio),
			atlas_region(texture, region, STAFF_SOURCE_SIZES[character]), tint)
		return
	if headphones:
		region = region.grow(2.0)
	var height := SEATED_HEIGHT * factor
	var top_center := foot - Vector2(0, height)
	if pose == 0 and not headphones and hands == Vector2.ZERO and is_zero_approx(nod):
		var ratio := height / region.size.y
		var origin := top_center - Vector2((POSE_X[character][0] - region.position.x) * ratio, 0)
		canvas.draw_texture_rect_region(texture, Rect2(origin, region.size * ratio),
			atlas_region(texture, region, STAFF_SOURCE_SIZES[character]), tint)
		return
	var neutral: Rect2 = POSES[character][0]
	_paint_seated_layer(canvas, top_center, height, character, 0, seated, neutral,
		tint, Vector2.ZERO, true)
	_paint_seated_layer(canvas, top_center, height, character, pose, texture, region, tint, hands, false, nod)


static func _paint_seated_layer(canvas: Node2D, top_center: Vector2, height: float, character: int,
		pose: int, texture: Texture2D, region: Rect2, tint: Color, hands: Vector2, chair: bool, nod := 0.0) -> void:
	var source_height := region.size.y
	var texture_size: Vector2 = STAFF_SOURCE_SIZES[character]
	var pivot: float = POSE_X[character][pose]
	var left := (region.position.x - pivot) / source_height
	var right := (region.end.x - pivot) / source_height
	var seam: Array = CHAIR_SEAMS[character]
	var arm_top := 0.35 if character == Resident.Character.BOY else 0.415
	var arm_limit: float = seam[3].x
	var outer_arm: float = seam[4].x
	for index in seam.size() - 1:
		var start: Vector2 = seam[index]
		var finish: Vector2 = seam[index + 1]
		var x0 := maxf(left, start.x)
		var x1 := minf(right, finish.x)
		if x0 >= x1:
			continue
		var xs := Vector2(x0, x1)
		var hem := Vector2(
			lerpf(start.y, finish.y, inverse_lerp(start.x, finish.x, x0)),
			lerpf(start.y, finish.y, inverse_lerp(start.x, finish.x, x1)))
		var rows := PackedVector2Array([hem, Vector2.ONE] if chair else [Vector2.ZERO, hem])
		var lift := Vector2.ZERO
		if not chair and hands != Vector2.ZERO:
			var middle := (hem + Vector2.ONE * arm_top) * 0.5
			rows = PackedVector2Array([Vector2.ZERO, Vector2.ONE * arm_top, middle, hem])
			var hand := hands.x if x1 <= 0.0 else hands.y
			lift = Vector2(
				smoothstep(arm_limit, outer_arm, absf(x0)),
				smoothstep(arm_limit, outer_arm, absf(x1))) * (hand / SEATED_HEIGHT)
			lift = lift.min((middle - Vector2.ONE * arm_top) * 0.72)
		elif not is_zero_approx(nod):
			rows = PackedVector2Array([Vector2.ZERO, hem.min(Vector2.ONE * 0.33), hem])
		for row in rows.size() - 1:
			var top := rows[row]
			var bottom := rows[row + 1]
			var samples := PackedVector2Array([Vector2(xs.x, top.x), Vector2(xs.y, top.y),
				Vector2(xs.y, bottom.y), Vector2(xs.x, bottom.x)])
			var points := PackedVector2Array()
			var uv := PackedVector2Array()
			for index_in_quad in samples.size():
				var point := samples[index_in_quad]
				var grid_row := row + int(index_in_quad >= 2)
				var column := 0 if index_in_quad in [0, 3] else 1
				var offset: float = lift[column] if grid_row == 2 else 0.0
				var head_dip := nod if grid_row == 0 else 0.0
				points.append(top_center + Vector2(point.x, point.y - offset + head_dip) * height)
				uv.append((Vector2(pivot, region.position.y) + point * source_height) / texture_size)
			canvas.draw_polygon(points, PackedColorArray([tint]), uv, texture)


static func skyline_variant(weather: int) -> int:
	match weather:
		Weather.MODERATE_RAIN, Weather.HEAVY_RAIN:
			return Weather.LIGHT_RAIN
		_:
			return weather if SKYLINES.has(weather) else Weather.CLEAR


static func backdrop(canvas_size: Vector2i, density: int, weather := Weather.CLEAR,
		period := Atmosphere.Period.DAY, lamps_lit := false, desk_lamps := -1, area := Activity.WORK) -> Image:
	var view := _view(Vector2(canvas_size), area)
	var visible := view.intersection(ART)
	var ratio := SOURCE.size / ART.size
	var region := Rect2i(SOURCE.position + (visible.position - ART.position) * ratio, visible.size * ratio)
	var scale_factor := canvas_size.x / view.size.x * density
	var position := Vector2i(((visible.position - view.position) * scale_factor).round())
	var size := Vector2i((visible.size * scale_factor).round())
	var source := _source_image(BACKDROP_PATH)
	if DisplayServer.get_name() != "headless":
		if _computer_textures.is_empty():
			_prepare_computer_textures(source)
		if Vector2(canvas_size) == SIZE and _cabinet_plant_texture == null:
			_cabinet_plant_texture = ImageTexture.create_from_image(_make_cabinet_plant(source))
	var layer := source.get_region(region)
	source = null
	if _wall_patch == null:
		_wall_patch = _make_wall_patch()
	layer.blend_rect(_wall_patch, Rect2i(Vector2i.ZERO, _wall_patch.get_size()),
		Vector2i(OCCLUDER_ORIGIN) - region.position)
	_apply_planter_patches(layer, region.position)
	if CABINET_DETAIL_POSITION.x < region.end.x:
		var cabinet := _source_image(CABINET_DETAIL)
		cabinet.convert(layer.get_format())
		layer.blend_rect(cabinet, Rect2i(Vector2i.ZERO, cabinet.get_size()),
			CABINET_DETAIL_POSITION - region.position)
	layer.resize(size.x, size.y, Image.INTERPOLATE_LANCZOS)
	var image := Image.create_empty(canvas_size.x * density, canvas_size.y * density, false, Image.FORMAT_RGBA8)
	layer.convert(image.get_format())
	image.blit_rect(layer, Rect2i(Vector2i.ZERO, size), position)
	if visible.intersects(WINDOW_FLOOR):
		if _window_floor == null:
			_window_floor = _feather_wall_patch(WINDOW_FLOOR_ART)
		_blend_wall_patch(image, _window_floor, WINDOW_FLOOR, view.position, scale_factor)
	if visible.intersects(SOFA_WALL):
		if _sofa_wall == null:
			_sofa_wall = _feather_wall_patch(SOFA_WALL_ART)
		_blend_wall_patch(image, _sofa_wall, SOFA_WALL, view.position, scale_factor)
	if visible.intersects(SOFA_SUNSET_PRINT_RECT):
		_blend_wall_patch(image, _source_image(SOFA_SUNSET_PRINT), SOFA_SUNSET_PRINT_RECT,
			view.position, scale_factor)
	if visible.intersects(SOFA_UPHOLSTERY_RECT):
		_blend_wall_patch(image, _source_image(SOFA_UPHOLSTERY), SOFA_UPHOLSTERY_RECT,
			view.position, scale_factor)
	# Continue the horizontal skirting board and desktop through the old prop footprints.
	# Match the adjoining wall row by row without stretching the wood grain below it.
	if canvas_size == COMPACT_CANVAS_SIZE:
		# The compact crop cuts through the full-room sample. Use the intact strip beside the desk
		# for both the wall and its baseboard so the board meets the table at a consistent height.
		_repair_horizontal_strip(image, view, scale_factor, Rect2(69.3, 41.2, 10.0, 27.1), Vector2(77.2, 78.0))
	else:
		_repair_horizontal_strip(image, view, scale_factor, Rect2(69.3, 41.2, 9.15, 20.1), Vector2(71.1, 72.6))
		_repair_horizontal_strip(image, view, scale_factor, Rect2(69.8, 57.5, 9.8, 11), Vector2(70, 72))
	_repair_horizontal_strip(image, view, scale_factor, Rect2(120.6, 40.0, 13.0, 7.8), Vector2(133.7, 135.7))
	if lamps_lit or desk_lamps > 0:
		Lighting.paint_interior(image, view.position, scale_factor, lamps_lit, desk_lamps)
	var window := _window_for(canvas_size, area)
	var target := Rect2i()
	if window.has_area():
		var variant := skyline_variant(weather)
		var panes := _window_panes_for(canvas_size)
		var clear_night := variant == Weather.CLEAR and period == Atmosphere.Period.NIGHT
		var key := Vector4i(variant, panes, roundi(window.position.x), int(clear_night))
		if not _glazing.has(key):
			if _glazing.size() >= 4:
				_glazing.erase(_glazing.keys()[0])
			var skyline: String = CLEAR_NIGHT_SKYLINE if clear_night else SKYLINES[variant]
			_glazing[key] = _make_glazing(skyline, window, panes)
		var glass := _glazing[key].duplicate()
		target = Rect2i((window.position - view.position) * scale_factor, window.size * scale_factor)
		glass.resize(target.size.x, target.size.y, Image.INTERPOLATE_LANCZOS)
		image.blend_rect(glass, Rect2i(Vector2i.ZERO, target.size), target.position)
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
	var wall := image.get_pixel(center_x, wall_y)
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
		if area == Activity.REST:
			# Keep the standing refill pose and the sofa in the same crop.
			var width := 88.0
			var height := width / canvas_size.aspect()
			return Rect2(1.0, 69.0 - height, width, height)
		var height := COMPACT_VIEW_WIDTH / canvas_size.aspect()
		return Rect2(135.0 if area == Activity.IDLE else 67.0, 72.0 - height, COMPACT_VIEW_WIDTH, height)
	var width := 140.0
	var height := width / canvas_size.aspect()
	return Rect2(70.5, 71.0 - height, width, height)


static func _window_for(canvas_size: Vector2i, area := Activity.WORK) -> Rect2:
	if canvas_size != COMPACT_CANVAS_SIZE:
		return WINDOW
	match area:
		Activity.REST:
			return Rect2()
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
	var source_point := SOURCE.position + (point - ART.position) * SOURCE.size / ART.size
	if point.x >= 254.0:
		for outline in _right_plant_leaves:
			if Geometry2D.is_point_in_polygon(source_point, outline):
				return false
	return not _occludes_window(source_point - OCCLUDER_ORIGIN)


static func _occludes_window(point: Vector2) -> bool:
	if point.y < 8.0 or point.x >= 953.0:
		return false
	for outline in _desk_occluders:
		if Geometry2D.is_point_in_polygon(point, outline):
			return true
	return false


static func _apply_planter_patches(layer: Image, region_origin: Vector2i) -> void:
	if _planter_patches.is_empty():
		var edited := _source_image(PLANTER_REPAIR_ART)
		edited.convert(Image.FORMAT_RGBA8)
		for box: Rect2i in PLANTER_REPAIR:
			var patch := edited.get_region(box)
			for y in box.size.y:
				for x in box.size.x:
					var edge := mini(mini(x, box.size.x - 1 - x), mini(y, box.size.y - 1 - y))
					if edge < 5:
						patch.set_pixel(x, y, Color(patch.get_pixel(x, y), smoothstep(0.0, 5.0, edge)))
			_planter_patches.append(patch)
	for index in _planter_patches.size():
		var patch := _planter_patches[index]
		var offset: Vector2i = Vector2i(OCCLUDER_ORIGIN) + PLANTER_REPAIR[index].position - region_origin
		layer.blend_rect(patch, Rect2i(Vector2i.ZERO, patch.get_size()), offset)


static func _make_cabinet_plant(source: Image) -> Image:
	var region := Rect2i(Vector2i(OCCLUDER_ORIGIN) + PLANT_SOURCE.position, PLANT_SOURCE.size)
	var plant := source.get_region(region)
	plant.convert(Image.FORMAT_RGBA8)
	for y in PLANT_SOURCE.size.y:
		for x in PLANT_SOURCE.size.x:
			var point := Vector2(PLANT_SOURCE.position + Vector2i(x, y)) + Vector2(0.5, 0.5)
			var inside := Geometry2D.is_point_in_polygon(point, _plant_outline)
			var pixel := plant.get_pixel(x, y)
			# Leaves and stems are olive against the original blue-gray partition.
			if point.y < 151.0 and pixel.b > pixel.r - 0.025:
				inside = false
			if not inside:
				plant.set_pixel(x, y, Color.TRANSPARENT)
	return plant


static func _blend_wall_patch(image: Image, art: Image, area: Rect2, origin: Vector2, scale: float) -> void:
	var patch := art.duplicate()
	var target := Rect2i((area.position - origin) * scale, area.size * scale)
	patch.resize(target.size.x, target.size.y, Image.INTERPOLATE_LANCZOS)
	image.blend_rect(patch, Rect2i(Vector2i.ZERO, target.size), target.position)


static func _repair_horizontal_strip(image: Image, view: Rect2, scale: float, area: Rect2,
		sample_x: Vector2) -> void:
	var visible := view.intersection(area)
	if not visible.has_area() or sample_x.x < view.position.x or sample_x.y > view.end.x:
		return
	var target := Rect2i((visible.position - view.position) * scale, visible.size * scale)
	var sample_start := roundi((sample_x.x - view.position.x) * scale)
	var sample_end := roundi((sample_x.y - view.position.x) * scale)
	var strip := image.get_region(Rect2i(sample_start, target.position.y,
		maxi(1, sample_end - sample_start), target.size.y))
	strip.resize(target.size.x, target.size.y, Image.INTERPOLATE_BILINEAR)
	for y in target.size.y:
		var vertical := minf(y, target.size.y - 1 - y) / scale
		for x in target.size.x:
			var scene_x := visible.position.x + x / scale
			var horizontal := minf(scene_x - area.position.x, area.end.x - scene_x)
			var alpha := smoothstep(0.0, 0.9, minf(horizontal, vertical))
			var pixel := target.position + Vector2i(x, y)
			image.set_pixelv(pixel, image.get_pixelv(pixel).lerp(strip.get_pixel(x, y), alpha))


static func _feather_wall_patch(path: String) -> Image:
	var patch := _source_image(path)
	patch.convert(Image.FORMAT_RGBA8)
	var size := patch.get_size()
	for y in size.y:
		for x in size.x:
			var edge := minf(mini(x, size.x - 1 - x), mini(y, size.y - 1 - y))
			if edge < 9.0:
				patch.set_pixel(x, y, Color(patch.get_pixel(x, y), smoothstep(0.0, 9.0, edge)))
	return patch


static func _make_wall_patch() -> Image:
	var patch := _source_image(OPEN_CUBICLE_WALL)
	patch.convert(Image.FORMAT_RGBA8)
	for y in patch.get_height():
		for x in patch.get_width():
			var point := Vector2(x + 0.5, y + 0.5)
			var repair := false
			for outline in _wall_repairs:
				if Geometry2D.is_point_in_polygon(point, outline):
					repair = true
					break
			if not repair or _occludes_window(point):
				patch.set_pixel(x, y, Color.TRANSPARENT)
	return patch


static func _make_glazing(skyline_path: String, window: Rect2, panes: int) -> Image:
	const DENSITY := 4
	var size := Vector2i(window.size * DENSITY)
	var texture := load(skyline_path) as Texture2D
	var skyline := texture.get_image() if texture != null else null
	if skyline == null:
		skyline = Image.load_from_file(skyline_path)
	var skyline_size := skyline.get_size()
	var clear_night := skyline_path == CLEAR_NIGHT_SKYLINE
	# Share the crop across lighting and weather variants so the skyline does not shift.
	var skyline_scale := skyline_size.x / WINDOW.size.x
	var horizon_start := Vector2i(roundi((window.position.x - WINDOW.position.x) * skyline_scale),
		roundi(skyline_size.y * 0.32))
	var scene_width := mini(skyline_size.x - horizon_start.x, roundi(skyline_scale * window.size.x))
	var glass := skyline.get_region(Rect2i(horizon_start, Vector2i(scene_width, skyline_size.y - horizon_start.y)))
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


func _paint_window(room: Node2D, project: Transform2D, canvas_size: Vector2i,
		period: int, weather: int, elapsed: float, area: int) -> void:
	var weather_tint := WindowScene.glass_tint(weather)
	# The exterior art supplies most of the weather color. Leave enough tint to distinguish rain intensity.
	weather_tint.a *= 0.35
	# The clear-night texture already has night lighting baked in.
	var tint := Color.TRANSPARENT if weather == Weather.CLEAR and period == Atmosphere.Period.NIGHT else (
		weather_tint.blend(WINDOW_LIGHT[period]))
	var window := _window_for(canvas_size, area)
	var panes := _window_panes_for(canvas_size)
	var projected := project * window
	var frame := Rect2i(projected.position.round(), projected.size.round())
	if not _masks.has(frame.size):
		var mask := Image.create_empty(frame.size.x, frame.size.y, false, Image.FORMAT_L8)
		var tint_image := Image.create_empty(frame.size.x, frame.size.y, false, Image.FORMAT_RGBA8)
		var sample_step := window.size / Vector2(frame.size)
		for y in frame.size.y:
			for x in frame.size.x:
				var point := window.position + (Vector2(x, y) + Vector2(0.5, 0.5)) * sample_step
				if _inside_glazing(point, window) and _frame_paint(point, window, panes).a == 0.0:
					mask.set_pixel(x, y, Color.WHITE)
					tint_image.set_pixel(x, y, Color.WHITE)
		_masks[frame.size] = mask
		_tint_masks[frame.size] = ImageTexture.create_from_image(tint_image)
	if tint.a > 0.0:
		room.draw_texture_rect(_tint_masks[frame.size], projected, false, tint)
	var mask: Image = _masks[frame.size]
	room._paint_fireworks(frame, mask, panes)
	WindowScene.paint(room, frame, mask, weather, elapsed, _clouds)
