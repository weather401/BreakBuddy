extends RefCounted
## Static pixel decorations in scene units. No timers or input regions.
enum Mode { DECEMBER, ALWAYS, OFF }
const SCHEDULES := ["仅 12 月", "始终显示"]
enum Ornament { TREE, WREATH, GIFTS, GARLAND }
const REGIONS := [
	Rect2i(10, 0, 644, 938), Rect2i(660, 12, 554, 524),
	Rect2i(675, 540, 546, 386), Rect2i(10, 949, 1235, 277),
]

const ROSE_REGIONS := [
	Rect2i(8, 8, 627, 931), Rect2i(667, 0, 517, 516),
	Rect2i(661, 519, 510, 411), Rect2i(0, 944, 1254, 269),
]
const SHEETS := ["res://art/cabin_holiday.png", "res://art/apartment/rose_holiday.png"]

var schedule := Mode.DECEMBER
var mode := Mode.DECEMBER:
	set(value):
		mode = value
		if value != Mode.OFF:
			schedule = value
var visible := false
var _textures := {}


func restore(config: ConfigFile) -> void:
	var saved: Variant = config.get_value("desktop", "christmas", Mode.DECEMBER)
	var previous: Variant = config.get_value("desktop", "christmas_schedule", Mode.ALWAYS)
	schedule = Mode.DECEMBER if previous is int and previous == Mode.DECEMBER else Mode.ALWAYS
	mode = saved as Mode if saved is int and saved in Mode.values() else Mode.DECEMBER


func save_to(config: ConfigFile) -> void:
	config.set_value("desktop", "christmas", mode)
	config.set_value("desktop", "christmas_schedule", schedule)


func update(month: int) -> bool:
	var next := mode == Mode.ALWAYS or (mode == Mode.DECEMBER and month == 12)
	if next == visible:
		return false
	visible = next
	return true


static func region(item: Ornament, girl: bool) -> Rect2i:
	return ROSE_REGIONS[item] if girl else REGIONS[item]


func paint(canvas: CanvasItem, item: Ornament, area: Rect2, girl: bool) -> void:
	var key := item + int(girl) * REGIONS.size()
	if not _textures.has(key):
		var atlas := load(SHEETS[int(girl)]) as Texture2D
		var pixels := atlas.get_image().get_region(region(item, girl))
		pixels.fix_alpha_edges()
		var width: int = [72, 56, 48, 272][item]
		pixels.resize(width, roundi(width * pixels.get_height() / float(pixels.get_width())), Image.INTERPOLATE_LANCZOS)
		_textures[key] = ImageTexture.create_from_image(pixels)
	canvas.draw_texture_rect(_textures[key], area, false)
