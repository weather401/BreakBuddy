extends RefCounted

const ResidentArt := preload("res://scripts/resident_art.gd")
const MUGS := [
	preload("res://art/resident/boy/water_mug.png"),
	preload("res://art/resident/girl/water_mug.png"),
]
const Cast := preload("res://scripts/cast_atlas.gd")
# All three cup heights use a common shoe pivot for each resident.
static var SIP: Array:
	get:
		if SIP.is_empty():
			SIP = [
				Cast.row(Cast.BREAKS, [Rect2(72,5,209,352), Rect2(434,5,209,352), Rect2(796,5,209,352)]),
				Cast.row(Cast.BREAKS, [Rect2(69,370,216,348), Rect2(431,370,216,348), Rect2(793,370,222,348)]),
			]
		return SIP
const FOOT_X := [113.0, 121.0]
const RIM := [Vector2(162,206), Vector2(173,202)]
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


static func rim_offset(character: int, height: float) -> Vector2:
	var h: float = SIP[character][0].get_height()
	return (RIM[character] - Vector2(FOOT_X[character], h)) * (height / h)


static func paint_sip(canvas: CanvasItem, character: int, foot: Vector2, height: float,
		lift: float, tint := Color.WHITE, mirrored := false) -> void:
	var frame: Texture2D = SIP[character][roundi(clampf(lift, 0.0, 1.0) * 2)]
	var ratio := height / frame.get_height()
	var width := frame.get_width() * ratio
	var pivot: float = FOOT_X[character] * ratio
	var start := foot - Vector2(width - pivot if mirrored else pivot, height)
	canvas.draw_texture_rect(frame, Rect2(start, Vector2(-width if mirrored else width, height)), false, tint)


static func paint_at_window(canvas: CanvasItem, character: int, foot: Vector2, factor: float,
		elapsed: float) -> void:
	paint_sip(canvas, character, foot, ResidentArt.STANDING_HEIGHT * factor, sip_lift(elapsed))


static func release_frames() -> void:
	SIP = []
