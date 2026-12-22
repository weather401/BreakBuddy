extends RefCounted

const CENTER := Vector2(169.5, 24.5)
const BOUNDS := Rect2i(161, 16, 19, 19)

var _time: Dictionary
var _refresh_at := 0


static func hand_angles(hour: int, minute: int, second: int) -> Vector3:
	var elapsed_minutes := minute + second / 60.0
	return Vector3((hour % 12 + elapsed_minutes / 60.0) * TAU / 12.0,
		elapsed_minutes * TAU / 60.0, second * TAU / 60.0)


func paint(canvas: CanvasItem, girl: bool, tint: Color) -> void:
	var now := Time.get_ticks_msec()
	if _time.is_empty() or now >= _refresh_at:
		_time = Time.get_time_dict_from_system()
		_refresh_at = now + 200
	var angles := hand_angles(_time.hour, _time.minute, _time.second)
	var marks: Color
	var hands: Color
	var accent: Color
	if girl:
		canvas.draw_circle(CENTER + Vector2(0.5, 1), 8.0, Color("#583c4248"))
		canvas.draw_circle(CENTER, 8.0, Color("#80584e") * tint)
		canvas.draw_circle(CENTER, 7.5, Color("#e7ae9b") * tint)
		canvas.draw_circle(CENTER - Vector2(0.15, 0.15), 6.25, Color("#fff0d9") * tint)
		marks = Color("#ad7867") * tint
		hands = Color("#70423b") * tint
		accent = Color("#ae5f51") * tint
	else:
		# A stepped brass bezel catches the light above the recessed blue dial.
		canvas.draw_circle(CENTER + Vector2(0.6, 0.9), 8.0, Color("#44231b60"))
		canvas.draw_circle(CENTER, 8.0, Color("#422a21") * tint)
		canvas.draw_circle(CENTER, 7.5, Color("#ac6637") * tint)
		canvas.draw_circle(CENTER - Vector2(0.15, 0.25), 7.1, Color("#f1be70") * tint)
		canvas.draw_circle(CENTER, 6.5, Color("#142531") * tint)
		canvas.draw_circle(CENTER + Vector2(0, 0.2), 6.0, Color("#284557") * tint)
		marks = Color("#ffcd78") * tint
		hands = Color("#fff2ce") * tint
		accent = Color("#ff7952") * tint

	for tick in 12:
		var direction := Vector2.UP.rotated(tick * TAU / 12.0)
		if not girl and tick % 3 == 0:
			canvas.draw_circle(CENTER + direction * 5.1, 0.62, marks)
		elif tick % 3 == 0:
			canvas.draw_line(CENTER + direction * 4.55, CENTER + direction * 5.45, marks, 0.65, true)
		else:
			canvas.draw_circle(CENTER + direction * 5.25, 0.23, marks)
	canvas.draw_line(CENTER, CENTER + Vector2.UP.rotated(angles.x) * 3.1, hands, 0.95, true)
	canvas.draw_line(CENTER, CENTER + Vector2.UP.rotated(angles.y) * 4.65, hands, 0.6, true)
	canvas.draw_line(CENTER, CENTER + Vector2.UP.rotated(angles.z) * 4.9, accent, 0.35, true)
	canvas.draw_circle(CENTER, 0.57, hands)
