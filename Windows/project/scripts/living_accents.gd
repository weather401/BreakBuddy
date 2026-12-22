extends RefCounted
## Small shared props are rasterized once per world size, independent of desktop zoom.
const SHEET := "res://art/detail/living_accents.png"
static var _source: Image
enum Item { IVY, MOBILE, STAR, PENS, BOOKS, KNIT, COFFEE, FLOWERS, BOAT }
const CELLS := [
	Rect2i(43, 30, 349, 388), Rect2i(445, 17, 360, 340), Rect2i(879, 76, 321, 281),
	Rect2i(103, 436, 231, 350), Rect2i(428, 469, 393, 307), Rect2i(865, 446, 348, 318),
	Rect2i(19, 852, 387, 328), Rect2i(461, 814, 351, 379), Rect2i(866, 810, 343, 386),
]
static var _tiles: Dictionary[Vector3i, Texture2D] = {}


static func tile(item: Item, pixels: Vector2i) -> Texture2D:
	var key := Vector3i(item, pixels.x, pixels.y)
	if not _tiles.has(key):
		if _source == null:
			_source = load(SHEET) as Image
		var image := _source.get_region(CELLS[item])
		image.fix_alpha_edges()
		image.resize(pixels.x, pixels.y, Image.INTERPOLATE_LANCZOS)
		_tiles[key] = ImageTexture.create_from_image(image)
	return _tiles[key]


static func finish_frame() -> void:
	_source = null


static func paint(canvas: CanvasItem, item: Item, area: Rect2, tint: Color, sway := 0.0) -> void:
	var texture := tile(item, Vector2i((area.size * 3.0).round()))
	if is_zero_approx(sway):
		canvas.draw_texture_rect(texture, area, false, tint)
		return
	# Leaves move above the rim, while the ceramic base stays on the table.
	var seam := 0.55
	var size := area.size
	var origin := area.position
	var shift := Vector2(sway, 0)
	var right := Vector2(size.x, 0)
	var down := Vector2(0, size.y * seam)
	canvas.draw_polygon(PackedVector2Array([origin + shift, origin + right + shift,
		origin + right + down, origin + down]), PackedColorArray([tint]),
		PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2(1, seam), Vector2(0, seam)]), texture)
	canvas.draw_texture_rect_region(texture, Rect2(origin + down, size - down),
		Rect2(Vector2(0, seam) * texture.get_size(), Vector2(1, 1 - seam) * texture.get_size()), tint)


static func breeze(seconds: float) -> float:
	# Both periods divide the cabin's 120-second tick cycle.
	return 0.66 * sin(seconds * TAU / 8.0) + 0.34 * sin(seconds * TAU / 15.0)


static func steam(canvas: CanvasItem, rim: Vector2, seconds: float, scale: float) -> void:
	var phase := fposmod(seconds, 5.0) / 5.0
	if phase >= 0.8:
		return
	var opacity := smoothstep(0.0, 0.18, phase) * (1.0 - smoothstep(0.4, 0.8, phase))
	var points := PackedVector2Array()
	for i in 7:
		var height := i * 0.75 + phase * 4.0
		var drift := sin(height * 1.1 - phase * 9.0) * (0.42 + i * 0.06)
		points.append(rim + Vector2(drift, -height) * scale)
	canvas.draw_polyline(points, Color(1.0, 0.955, 0.84, opacity * 0.52), scale * 0.5, true)


# A feathered fan between the bulb and its pool, in canvas coordinates.
static func task_beam(canvas: CanvasItem, bulb: Vector2, pool: Vector2, width: float, power: float) -> void:
	if power <= 0:
		return
	for side in [-1, 1]:
		var edge := Vector2(side * width, 0)
		var core := Color(1.0, 0.73, 0.30, 0.38 * power)
		var clear := Color(core, 0)
		canvas.draw_polygon(PackedVector2Array([bulb, bulb + edge * 0.22, pool + edge, pool]),
			PackedColorArray([core, clear, clear, Color(core, 0.14 * power)]))


static func reading_lamp(canvas: CanvasItem, rim: Vector2, power: float) -> void:
	var ink := Color("#411f22")
	var brass := Color("#ce772e")
	var glint := Color("#ffda78")
	var foot := rim + Vector2(3.5, 7)
	var elbow := rim + Vector2(6, -1)
	var joint := rim + Vector2(1.6, -3.5)
	var arm := PackedVector2Array([foot, elbow, joint, rim])
	canvas.draw_polyline(arm, ink, 1.6)
	canvas.draw_polyline(arm, brass, 0.83)
	for pin in [elbow, joint, foot]:
		canvas.draw_circle(pin, 1.17, ink)
		canvas.draw_circle(pin, 0.83, brass)
		canvas.draw_circle(pin - Vector2(0.13, 0.19), 0.39, glint)
	canvas.draw_rect(Rect2(foot - Vector2(3.6, 0.6), Vector2(7.2, 1.65)), ink)
	canvas.draw_rect(Rect2(foot - Vector2(3.2, 0.5), Vector2(6.4, 1.1)), brass)
	canvas.draw_line(foot - Vector2(2.7, 0.45), foot + Vector2(0.6, -0.45), glint, 0.5)
	var shade := PackedVector2Array([rim + Vector2(-3, -1.4), rim + Vector2(-1.8, -3.1),
		rim + Vector2(0.6, -3.7), rim + Vector2(2.4, -2.8), rim + Vector2(3, -0.9),
		rim + Vector2(2.8, 1.35), rim + Vector2(-3, -1.4)])
	canvas.draw_colored_polygon(shade.slice(0, 6), brass)
	canvas.draw_polyline(shade, ink, 0.56)
	canvas.draw_line(rim + Vector2(-1.9, -1.7), rim + Vector2(-0.3, -3.1), glint, 0.7)
	var radius := Vector2(2.45, 1.12)
	canvas.draw_line(rim - radius, rim + radius, Color("#784534").lerp(Color(1.7,1.32,0.76), power), 1.1)
