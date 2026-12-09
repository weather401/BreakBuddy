extends RefCounted

const ResidentArt := preload("res://scripts/resident_art.gd")
const MUGS := [
	preload("res://art/resident/boy/water_mug.png"),
	preload("res://art/resident/girl/water_mug.png"),
]
const WINDOW_POSES := [
	preload("res://art/resident/boy/window_water_pose.png"),
	preload("res://art/resident/girl/window_water_pose.png"),
]
# Mug position and elbow/hand rows, measured in the original sprites.
const MUG_AREAS := [Rect2(105, 105, 37, 31), Rect2(101, 104, 31, 34)]
const ARM_ROWS := [[0, 72, 122, 139, 158, 180, 300], [0, 70, 114, 133, 149, 166, 248]]
const ARM_WEIGHT := [0.0, 0.0, 1.0, 1.0, 0.40, 0.0, 0.0]
const ARM_COLUMNS := [0.0, 0.62, 0.76, 0.86, 0.95, 1.0]
const FIRST_SIP := 9.0
const SIP_INTERVAL := 20.0


static func sip_lift(seconds: float) -> float:
	var phase := fposmod(seconds, SIP_INTERVAL) - FIRST_SIP
	return smoothstep(0.0, 0.58, phase) * (1.0 - smoothstep(1.24, 1.94, phase))


static func desk_mug_rect(character: int, spot: Rect2) -> Rect2:
	var mug: Texture2D = MUGS[character]
	var width := spot.size.x * (1.14 if character == ResidentArt.Character.BOY else 1.0)
	var size := Vector2(width, width * mug.get_height() / mug.get_width())
	return Rect2(Vector2(spot.get_center().x - width * 0.5, spot.end.y - size.y), size)


static func paint_on_desk(canvas: CanvasItem, character: int, spot: Rect2i, tint: Color) -> void:
	canvas.draw_texture_rect(MUGS[character], desk_mug_rect(character, Rect2(spot)), false, tint)


static func paint_at_window(canvas: CanvasItem, character: int, foot: Vector2, factor: float,
		elapsed: float, hold_mug := true) -> void:
	var frame: Texture2D = WINDOW_POSES[character]
	var source := frame.get_size()
	var size := (source * (ResidentArt.STANDING_HEIGHT * factor / source.y)).round()
	var origin := foot - Vector2(roundf(size.x * 0.54), size.y)
	if not hold_mug:
		canvas.draw_texture_rect(frame, Rect2(origin, size), false)
		return
	var scale := size / source
	var lift := sip_lift(elapsed)
	var reach := Vector2(-1.8, -3.5) * (factor * lift)
	var mug: Texture2D = MUGS[character]
	var grip: Rect2 = MUG_AREAS[character]
	var mug_area := Rect2(origin + grip.position * scale + reach, grip.size * scale)
	if is_zero_approx(lift):
		canvas.draw_texture_rect(mug, mug_area, false)
		canvas.draw_texture_rect(frame, Rect2(origin, size), false)
		return
	var middle := mug_area.get_center()
	var points := PackedVector2Array([mug_area.position, Vector2(mug_area.end.x, mug_area.position.y),
		mug_area.end, Vector2(mug_area.position.x, mug_area.end.y)])
	for index in points.size():
		points[index] = middle + (points[index] - middle).rotated(-0.19 * lift)
	var mug_uv := PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN])
	canvas.draw_polygon(points, PackedColorArray([Color.WHITE]), mug_uv, mug)
	_paint_lifted_arm(canvas, frame, character, origin, size, reach)


static func _paint_lifted_arm(canvas: CanvasItem, frame: Texture2D, character: int,
		origin: Vector2, size: Vector2, reach: Vector2) -> void:
	var rows: Array = ARM_ROWS[character]
	for row in range(rows.size() - 1):
		var top: float = rows[row] / float(frame.get_height())
		var bottom: float = rows[row + 1] / float(frame.get_height())
		for column in range(ARM_COLUMNS.size() - 1):
			var left: float = ARM_COLUMNS[column]
			var right: float = ARM_COLUMNS[column + 1]
			var uv := PackedVector2Array([Vector2(left, top), Vector2(right, top),
				Vector2(right, bottom), Vector2(left, bottom)])
			var corners := PackedVector2Array()
			for index in uv.size():
				var vertex := uv[index]
				var weight: float = ARM_WEIGHT[row + int(index >= 2)]
				corners.append(origin + size * vertex + reach * weight * smoothstep(0.62, 0.95, vertex.x))
			canvas.draw_polygon(corners, PackedColorArray([Color.WHITE]), uv, frame)
