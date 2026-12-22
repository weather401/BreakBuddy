extends RefCounted

const SLEEP_AMBIENT := Color("#96a3bd")


static func dim(image: Image, bounds: Rect2, strength: float) -> void:
	var size := Vector2(image.get_size())
	var pixels := Rect2i(bounds.position * size, bounds.size * size).intersection(
		Rect2i(Vector2i.ZERO, image.get_size()))
	var center := bounds.get_center() * size
	var radius := bounds.size * size * 0.5
	for y in range(pixels.position.y, pixels.end.y):
		for x in range(pixels.position.x, pixels.end.x):
			var falloff := 1.0 - smoothstep(0.25, 1.0, ((Vector2(x, y) - center) / radius).length_squared())
			var color := image.get_pixel(x, y)
			var amount := falloff * strength
			color = color.lerp(Color(color.r * 0.44, color.g * 0.47, color.b * 0.56, color.a), amount)
			image.set_pixel(x, y, color)


# Rasterize only when composing a backdrop. Transparent gaps in mini desks stay clear.
static func downlight(image: Image, density: int, rim: Vector2, end: Vector2,
		opening: float, spread: float, energy: float) -> void:
	var rows := ceili((end.y - rim.y) * density)
	for row in rows:
		var t := (row + 0.5) / rows
		var center := rim.lerp(end, t) * density
		var radius := lerpf(opening, spread, t) * density
		var y := floori(center.y)
		var strength := energy * (1.0 - smoothstep(0.38, 1.0, t))
		for x in range(maxi(0, floori(center.x - radius)), mini(image.get_width(), ceili(center.x + radius))):
			var base := image.get_pixel(x, y)
			if base.a == 0.0:
				continue
			var distance := absf(x + 0.5 - center.x) / radius
			var falloff := 1.0 - smoothstep(0.18, 1.0, distance)
			var warm := Color(1.0, 0.69 - t * 0.22, 0.22, base.a)
			image.set_pixel(x, y, base.lerp(warm, strength * falloff))
