extends RefCounted

const SHEET := "res://art/office/staff_sip.png"
const FRAMES := [
	[Rect2(140, 7, 320, 472), Rect2(620, 7, 272, 472), Rect2(1100, 7, 272, 472)],
	[Rect2(130, 517, 330, 475), Rect2(610, 517, 284, 475), Rect2(1090, 517, 284, 475)],
]
const FEET := [293.0, 293.0]
const RIMS := [Vector2(424, 244), Vector2(422, 756)]
const SPOUTS := [Vector2(24.6, 39.55), Vector2(13.95, 41.25)]
const POUR_START := 0.38
const POUR_STOP := 2.48


static func rim_offset(character: int) -> Vector2:
	var frame: Rect2 = FRAMES[character][0]
	return (RIMS[character] - Vector2(FEET[character], frame.end.y)) * (38.0 / frame.size.y)


static func stance_at(foot: Vector2, character: int, coffee: bool, seconds: float) -> Vector2:
	var rim := rim_offset(character)
	if coffee:
		rim.x = -rim.x
	var spout: Vector2 = SPOUTS[int(coffee)]
	var reach := smoothstep(0.0, POUR_START, seconds) * (1.0 - smoothstep(2.74, 3.1, seconds))
	var stance := foot
	stance.x = lerpf(stance.x, spout.x - rim.x, reach)
	return stance


static func paint_tray(canvas: CanvasItem, project: Transform2D, tint: Color) -> void:
	# Empty the baked-in cup recess below the coffee nozzle, down to the metal lip.
	canvas.draw_rect(project * Rect2(10, 41.4, 7.9, 4.65), Color("#322824") * tint)
	canvas.draw_rect(project * Rect2(10.5, 41.6, 6.9, 3.6), Color("#443733") * tint)
	canvas.draw_rect(project * Rect2(10.4, 45.1, 7.1, 0.68), Color("#88715b") * tint)
	for i in 6:
		canvas.draw_rect(project * Rect2(11 + i, 45.1, 0.48, 0.5), Color("#342c2b") * tint)


static func flow_at(seconds: float) -> Vector2:
	# Leading edge accelerates into the cup. When the valve closes, the tail follows it.
	var head := pow(clampf((seconds - POUR_START) / 0.25, 0.0, 1.0), 1.6)
	var tail := pow(clampf((seconds - POUR_STOP) / 0.19, 0.0, 1.0), 1.6)
	return Vector2(tail, head)


static func paint_drink(canvas: CanvasItem, project: Transform2D, coffee: bool,
		mouth: Vector2, seconds: float, tint: Color) -> void:
	var spout: Vector2 = SPOUTS[int(coffee)]
	var scale := project.x.length()
	var base := Color("#a76035") if coffee else Color("#69bfe1")
	var glint := Color("#ffd599") if coffee else Color("#e0faff")
	var color_light := tint.lerp(Color.WHITE, 0.53)
	var fill := smoothstep(POUR_START + 0.22, POUR_STOP, seconds)
	var surface := mouth + Vector2(0, lerpf(0.04, -0.12, fill))
	if fill > 0.0:
		canvas.draw_set_transform(project * surface, 0.0, Vector2(1.0, 0.35))
		canvas.draw_circle(Vector2.ZERO, (0.5 + fill * 0.52) * scale, base * color_light)
		canvas.draw_set_transform(Vector2.ZERO)

	var visible := flow_at(seconds)
	if visible.x >= visible.y:
		return
	var stream := PackedVector2Array()
	for index in 7:
		var depth := lerpf(visible.x, visible.y, index / 6.0)
		var point := spout.lerp(surface, depth)
		point.x += sin(seconds * 30.0 + depth * 18.0) * 0.045 * sin(depth * PI)
		stream.append(project * point)
	canvas.draw_polyline(stream, base.darkened(0.19) * color_light, maxf(1.2, scale * 0.65), true)
	canvas.draw_polyline(stream, base.lerp(glint, 0.53) * color_light, maxf(0.8, scale * 0.31), true)
	for index in 3:
		var depth := fposmod(seconds * 2.8 + index / 3.0, 1.0)
		if depth > visible.x and depth < visible.y:
			canvas.draw_circle(project * spout.lerp(surface, depth), scale * 0.22, glint * color_light)

	if visible.y >= 1.0:
		for index in 3:
			var phase := fposmod(seconds * 4.2 + index / 3.0, 1.0)
			var offset := Vector2((index - 1) * phase * 0.8, -sin(phase * PI) * 0.72)
			canvas.draw_circle(project * (surface + offset), (0.22 - phase * 0.12) * scale,
				Color(glint * color_light, 1.0 - phase))
