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
