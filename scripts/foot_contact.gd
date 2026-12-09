extends RefCounted

static func paint(canvas: CanvasItem, foot: Vector2, width: float, clip_x := Vector2.INF) -> void:
	var center := foot.round()
	var outer := Rect2(center + Vector2(-width * 0.50, -1.65), Vector2(width, 1.4))
	var inner := Rect2(center + Vector2(-width * 0.34, -1.15), Vector2(width * 0.68, 1.0))
	if clip_x.is_finite():
		var clip := Rect2(clip_x.x, outer.position.y, clip_x.y - clip_x.x, outer.size.y + 1.0)
		outer = outer.intersection(clip)
		inner = inner.intersection(clip)
	if outer.has_area():
		canvas.draw_rect(outer, Color("#311f2633"))
	if inner.has_area():
		canvas.draw_rect(inner, Color("#311f2660"))
