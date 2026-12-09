extends RefCounted

const SPOUTS := [Vector2(23.55, 35.6), Vector2(13.55, 35.8)]
const POUR_START := 0.38
const POUR_STOP := 2.48


static func paint(canvas: CanvasItem, project: Transform2D, tint: Color,
		active_drink: int, light_on: bool) -> void:
	_panel(canvas, project, Rect2(13.8, 25.8, 7.8, 1.1), "#655e56", tint)
	var diffuser := Color("#ffe4b5") if light_on else Color("#c8c0ad") * tint
	canvas.draw_rect(project * Rect2(14.25, 26.55, 6.9, 0.43), diffuser)

	# The source scene has a carafe in this recess. Convert it to a single-cup brewer.
	_panel(canvas, project, Rect2(9.9, 35.7, 7.5, 8.5), "#2a292b", tint)
	_panel(canvas, project, Rect2(10.45, 36.2, 6.4, 6.6), "#484345", tint)
	_panel(canvas, project, Rect2(10.2, 43, 6.9, 1.2), "#5e5753", tint)

	# The freestanding mug baked into the backdrop is covered by the new cooler.
	_panel(canvas, project, Rect2(19, 29.8, 7.4, 15.7), "#293e49", tint)
	_panel(canvas, project, Rect2(19.45, 30.2, 6.5, 14.8), "#a1b2b1", tint)
	_panel(canvas, project, Rect2(19.7, 30.5, 0.47, 13.9), "#c7d3ce", tint)
	_panel(canvas, project, Rect2(20.45, 34.25, 5.15, 9.25), "#324651", tint)
	_panel(canvas, project, Rect2(20.9, 36, 4.26, 6.8), "#506773", tint)
	_panel(canvas, project, Rect2(20.8, 42.75, 4.55, 0.8), "#769295", tint)
	_panel(canvas, project, Rect2(20.9, 31.1, 3.75, 1.65), "#435968", tint)
	_panel(canvas, project, Rect2(21.35, 31.5, 2.7, 0.32), "#9db7bd", tint)

	for index in SPOUTS.size():
		var nozzle: Vector2 = SPOUTS[index]
		_panel(canvas, project, Rect2(nozzle - Vector2(1.17, 1.6), Vector2(2.34, 1.4)), "#26333c", tint)
		_panel(canvas, project, Rect2(nozzle - Vector2(0.78, 0.88), Vector2(1.56, 0.88)), "#b5bdba", tint)
		var indicator := Vector2(25.25, 31.85) if index == 0 else Vector2(14.9, 33.3)
		var lit := Color("#99efff") if index == 0 else Color("#ffc27c")
		canvas.draw_circle(project * indicator, project.x.length() * 0.45,
			lit if index == active_drink else Color("#54636b") * tint)


static func _panel(canvas: CanvasItem, project: Transform2D, area: Rect2, shade: String, tint: Color) -> void:
	canvas.draw_rect(project * area, Color(shade) * tint)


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
	var surface := mouth + Vector2(0, lerpf(0.22, 0.02, fill))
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
		point.x += sin(seconds * 30.0 + depth * 18.0) * 0.14 * sin(depth * PI)
		stream.append(project * point)
	canvas.draw_polyline(stream, base.darkened(0.19) * color_light, maxf(1.2, scale * 0.99), true)
	canvas.draw_polyline(stream, base.lerp(glint, 0.53) * color_light, maxf(0.8, scale * 0.49), true)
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
