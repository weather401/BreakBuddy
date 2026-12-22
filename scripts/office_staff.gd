extends RefCounted

const Resident := preload("res://scripts/resident_art.gd")

# Frames are measured around the centre caster. The shoulder line sits above
# the mesh chair. The lower half stays anchored through all hand gestures.
const SEATS := [Rect2(204, 687, 269, 577), Rect2(719, 694, 255, 569)]
const SITTING := "res://art/office/staff_round.png"
const COLUMNS := [0.0, 0.17, 0.5, 0.83, 1.0]
const ROWS := [0.0, 0.29, 0.38, 0.45, 0.55]


static func vertex(p: Vector2, hands: Vector2, reach: float, nod: float, lean: float) -> Vector2:
	var side := absf(p.x - 0.5)
	var free_arm := smoothstep(0.31, 0.5, side)
	var arm := smoothstep(0.29, 0.38, p.y) * (1.0 - smoothstep(0.45, 0.55, p.y)) * free_arm
	var head := 1.0 - smoothstep(0.24, 0.45, p.y)
	var press := hands.x if p.x < 0.5 else hands.y
	return p + Vector2(lean * head + (reach * arm if p.x > 0.5 else 0.0), nod * head - arm * press / 35.0)


static var _indices := _body_indices()


static func _body_indices() -> PackedInt32Array:
	var indices := PackedInt32Array()
	for row in ROWS.size() - 2:
		for col in COLUMNS.size() - 1:
			var a := row * COLUMNS.size() + col
			var b := a + COLUMNS.size()
			indices.append_array(PackedInt32Array([a, a + 1, b, a + 1, b + 1, b]))
	return indices


static var _seats: Array[Texture2D] = []


static func release_frames() -> void:
	_seats.clear()


static func seated(canvas: Node2D, foot: Vector2, height: float,
		character: int, hands: Vector2, reach: float, tint: Color, headphones: bool, nod: float, lean: float) -> void:
	if _seats.is_empty():
		var sheet := load(SITTING) as Image
		for region in SEATS:
			_seats.append(ImageTexture.create_from_image(sheet.get_region(Rect2i(region))))
	var texture := _seats[character]
	var src := Rect2(Vector2.ZERO, texture.get_size())
	var size := src.size * height / src.size.y
	var origin := foot - size * Vector2(0.5, 1.0)
	var colors := PackedColorArray([tint])
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	for row in range(1, ROWS.size()):
		for col in COLUMNS.size():
			var p := Vector2(COLUMNS[col], ROWS[row])
			points.append(origin + size * vertex(p, hands, reach, nod, lean))
			uv.append(p)
	RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), _indices, points,
		colors, uv, [], [], texture.get_rid())
	var base := Vector2(0, ROWS[-1])
	canvas.draw_texture_rect_region(texture, Rect2(origin + base * size, size * (Vector2.ONE - base)),
		Rect2(src.position + base * src.size, src.size * (Vector2.ONE - base)), tint)
	var neck := origin + size * Vector2(0.5 + lean, 0.32 + nod)
	Resident.paint_desk_head(canvas, character, neck, size.x * 0.94, headphones, tint)
