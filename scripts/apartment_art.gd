extends RefCounted
## Assets and seated anchors specific to the apartment's full-size room.

const Activity := preload("res://scripts/activity_tracker.gd").Activity
const Route := preload("res://scripts/room_route.gd")
const Character := preload("res://scripts/resident_art.gd").Character

enum Pose { DEFAULT, DESK_GAME, BED_MUSIC, BED_HANDHELD, BED_PHONE, DESK_VIDEO, DESK_MUSIC }
const ACTION_TITLES := ["电脑游戏", "床上听歌", "床上玩掌机", "床上玩手机", "电脑看视频", "电脑听音乐"]
const ACTION_STATES := [Activity.GAME, Activity.MUSIC, Activity.GAME, Activity.REST, Activity.VIDEO, Activity.MUSIC]

const BED := Rect2i(7, 48, 52, 35)
const DESK := Rect2i(57, 52, 59, 27)
# Position of the laptop's front-center point relative to the desk.
const LAPTOP_BASE := Vector2(0.5, 0.416)
const BOY_LAPTOP_SIZE := Vector2(0.275, 0.403)
const GIRL_LAPTOP_SIZE := Vector2(0.275, 0.417)
const BOY_LAPTOP := "res://art/resident/boy/laptop_graphite.png"
const GIRL_LAPTOP := "res://art/resident/girl/laptop_rose.png"
const BOY_LAPTOP_REGION := Rect2(107, 141, 1312, 807)
const GIRL_LAPTOP_REGION := Rect2(80, 76, 1365, 868)
const BOY_LAPTOP_SOURCE_SIZE := Vector2(1526, 1031)
const GIRL_LAPTOP_SOURCE_SIZE := Vector2(1525, 1031)
# Keep the lit content inside each laptop's own bezel.
const BOY_SCREEN_INTERIOR := Rect2(246, 184, 1034, 428)
const GIRL_SCREEN_INTERIOR := Rect2(233, 120, 1059, 472)
const DESK_SEAT := Vector2(86.5, 79)
const FRONT_AISLE := 84.5
# The open long side faces the desk. Approach it from the aisle past the right post.
const BED_ENTRY := Vector2(BED.end.x + 6.5, DESK.end.y + 2.0)
const LAMP_CABINET := Rect2i(162, 37, 20, 41)
const SOFA := Rect2i(184, 50, 32, 32)
const SOFA_SEAT := Vector2(SOFA.position) + Vector2(20, 27)
const SOFA_ENTRY := Vector2(220, FRONT_AISLE)
const SOFA_TEXTURE := "res://art/apartment/side_sofa.png"
const GIRL_SOFA_TEXTURE := "res://art/resident/girl/rose_armchair.png"
const TELEVISION := Rect2i(229, 37, 37, 45)
const WINDOW_STAND := Vector2(202, 71)
# Leave a full half-stride of clearance to the TV and turn directly at the sofa.
const WINDOW_PASSAGE := SOFA_ENTRY.x
const COFFEE_VIEW := "res://art/apartment/window_coffee.png"
const BED_EMPTY := "res://art/apartment/bed_made.png"
const GIRL_BED_EMPTY := "res://art/resident/girl/bed_made.png"
const BED_OCCUPIED := "res://art/apartment/bed_occupied.png"
const TV_SCREEN_TOP := [Vector2(0.197, 0.149), Vector2(0.700, 0.066)]
const TV_SCREEN_BOTTOM := [Vector2(0.197, 0.406), Vector2(0.700, 0.495)]
const CUSHIONS := [
	Rect2i(54, 48, 518, 516), Rect2i(667, 45, 550, 533),
	Rect2i(48, 682, 526, 516), Rect2i(657, 671, 559, 529),
]
const SOFA_ARM := [
	Vector2(5.5, 19), Vector2(8.5, 17), Vector2(21.7, 16.5), Vector2(24, 17.3),
	Vector2(24.5, 18.6), Vector2(24.5, 26.6), Vector2(5.5, 26.6),
]
const GIRL_SOFA_ARM := [
	Vector2(4.5, 19.8), Vector2(5.7, 17.6), Vector2(8.0, 16.15), Vector2(21.2, 16.15),
	Vector2(23.5, 17.15), Vector2(24.7, 19.25), Vector2(24.7, 26.3), Vector2(4.5, 26.3),
]
const DESK_FRAMES := [
	"res://art/apartment/desk_0.png",
	"res://art/apartment/desk_1.png",
]
const DESK_MOUSE_FRAME := "res://art/apartment/desk_2.png"
const BOY_HEADPHONE_FRAMES := [
	"res://art/resident/boy/desk_headphones_0.png",
	"res://art/resident/boy/desk_headphones_1.png",
	"res://art/resident/boy/desk_headphones_2.png",
]
const BED_MUSIC := "res://art/apartment/pillow_music.png"
const BED_HANDHELD := "res://art/apartment/pillow_handheld_headphones.png"
const BED_PHONE := "res://art/apartment/pillow_phone.png"
const BOY_BED_FRAMES := {
	Pose.DEFAULT: BED_OCCUPIED, Pose.BED_MUSIC: BED_MUSIC,
	Pose.BED_HANDHELD: BED_HANDHELD, Pose.BED_PHONE: BED_PHONE,
}
const GIRL_BED_FRAMES := {
	Pose.DEFAULT: "res://art/resident/girl/bed_sleep.png",
	Pose.BED_MUSIC: "res://art/resident/girl/bed_music.png",
	Pose.BED_HANDHELD: "res://art/resident/girl/bed_handheld_headphones.png",
	Pose.BED_PHONE: "res://art/resident/girl/bed_phone.png",
}
const GIRL_DESK_FRAMES := [
	"res://art/resident/girl/desk_0.png",
	"res://art/resident/girl/desk_1.png",
]
const GIRL_HEADPHONE_FRAMES := [
	"res://art/resident/girl/desk_headphones_0.png",
	"res://art/resident/girl/desk_headphones_1.png",
]
const GIRL_COFFEE_VIEW := "res://art/resident/girl/coffee.png"
const TEXTURE_CACHE_LIMIT := 12
static var _textures: Dictionary[String, Texture2D] = {}

const Wardrobe := preload("res://scripts/cabin_wardrobe.gd")
const Cast := preload("res://scripts/cast_atlas.gd")
static var LOUNGE: Array:
	get:
		if LOUNGE.is_empty():
			LOUNGE = [
				Cast.row(Cast.BREAKS, [Rect2(66,733,215,344), Rect2(426,733,219,344), Rect2(789,736,218,341)]),
				Cast.row(Cast.BREAKS, [Rect2(66,1096,220,340), Rect2(428,1100,221,336), Rect2(791,1100,220,336)]),
			]
		return LOUNGE


static func uses_bed(activity: int, pose: int) -> bool:
	return pose in [Pose.BED_MUSIC, Pose.BED_HANDHELD, Pose.BED_PHONE] or activity in [Activity.REST, Activity.SLEEP]


static func is_lying_down(activity: int, pose: int) -> bool:
	return pose == Pose.DEFAULT and activity in [Activity.REST, Activity.SLEEP]


static func uses_desk(activity: int, pose: int) -> bool:
	return activity == Activity.WORK or pose in [Pose.DESK_GAME, Pose.DESK_VIDEO, Pose.DESK_MUSIC]


static func anchor_for(activity: int, pose: int) -> Vector2:
	if uses_desk(activity, pose):
		return DESK_SEAT
	if uses_bed(activity, pose):
		return BED_ENTRY
	if activity == Activity.IDLE:
		return WINDOW_STAND
	if activity in [Activity.VIDEO, Activity.GAME, Activity.MUSIC]:
		return SOFA_ENTRY
	return Route.anchor_for(activity)


static func walk_to(path: Route, target: Vector2) -> void:
	var via: Array[Vector2] = []
	var start := path.position
	if start.x < WINDOW_PASSAGE and start.x >= WINDOW_STAND.x and start.y < WINDOW_STAND.y + 0.1:
		via.append(Vector2(WINDOW_PASSAGE, WINDOW_STAND.y))
		start = via.back()
	via.append(Vector2(start.x, FRONT_AISLE))
	if target == WINDOW_STAND:
		via.append(Vector2(WINDOW_PASSAGE, FRONT_AISLE))
		via.append(Vector2(WINDOW_PASSAGE, WINDOW_STAND.y))
	else:
		via.append(Vector2(target.x, FRONT_AISLE))
	path.move_through(target, via)


static func desk_frame(beat: int, character := Character.BOY, headphones := false) -> Texture2D:
	if character == Character.GIRL:
		var frames := GIRL_HEADPHONE_FRAMES if headphones else GIRL_DESK_FRAMES
		return _texture(frames[(beat / 2) % frames.size()], character)
	var frames := BOY_HEADPHONE_FRAMES if headphones else DESK_FRAMES
	return _texture(frames[(beat / 2) % DESK_FRAMES.size()], character)


static func desk_input_frame(beat: int, character: int, using_mouse: bool, headphones := false) -> Texture2D:
	if character == Character.GIRL:
		var frames := GIRL_HEADPHONE_FRAMES if headphones else GIRL_DESK_FRAMES
		return _texture(frames[int(using_mouse)], character)
	if using_mouse:
		return _texture(BOY_HEADPHONE_FRAMES[2] if headphones else DESK_MOUSE_FRAME, character)
	return desk_frame(beat, character, headphones)


static func empty_bed_frame(character: int) -> Texture2D:
	return _texture(GIRL_BED_EMPTY if character == Character.GIRL else BED_EMPTY)


static func cushion(character: int, festive: bool) -> Texture2D:
	var index := character + 2 * int(festive)
	var key := "cushion_%d" % index
	if not _textures.has(key):
		var sheet := load("res://art/apartment/cushions.png") as Texture2D
		var image := sheet.get_image().get_region(CUSHIONS[index])
		image.fix_alpha_edges()
		image.resize(48, 48, Image.INTERPOLATE_LANCZOS)
		_cache(key, ImageTexture.create_from_image(image))
	return _textures[key]


static func sofa_texture(character: int) -> Texture2D:
	return _texture(GIRL_SOFA_TEXTURE if character == Character.GIRL else SOFA_TEXTURE)


static func occupied_bed_frame(pose: int, character: int) -> Texture2D:
	var frames := GIRL_BED_FRAMES if character == Character.GIRL else BOY_BED_FRAMES
	var index := [Pose.BED_MUSIC, Pose.BED_HANDHELD, Pose.BED_PHONE].find(pose)
	if index < 0:
		return _texture(frames[Pose.DEFAULT])
	return _texture(frames[pose], character, index)


static func coffee_frame(character: int) -> Texture2D:
	return _texture(GIRL_COFFEE_VIEW if character == Character.GIRL else COFFEE_VIEW)


static func lounge_frame(activity: int, character: int) -> Texture2D:
	var index := 1 if activity == Activity.GAME else (2 if activity == Activity.MUSIC else 0)
	return LOUNGE[character][index]


static func release_textures() -> void:
	_textures.clear()


static func _texture(path: String, outfit := -1, bed_index := -1) -> Texture2D:
	var texture: Texture2D = _textures.get(path)
	if texture == null:
		texture = load(path) as Texture2D
		if outfit >= 0:
			texture = Wardrobe.seated(texture, outfit == Character.GIRL, bed_index)
	_cache(path, texture)
	return texture


static func _cache(key: String, texture: Texture2D) -> void:
	_textures.erase(key)
	if _textures.size() >= TEXTURE_CACHE_LIMIT:
		_textures.erase(_textures.keys()[0])
	_textures[key] = texture


static func release_frames() -> void:
	LOUNGE = []
