extends RefCounted
## Palette swaps keep the original keyboard mesh, wrist anchors and quilt edges.
## These bounds are in the source sprites, before either room layout is scaled.
const BOY_BED := [
	[Vector2(112, 162), Vector2(117, 129), Vector2(149, 113), Vector2(187, 114),
		Vector2(201, 128), Vector2(221, 119), Vector2(235, 158), Vector2(218, 164)],
	[Vector2(109, 167), Vector2(115, 138), Vector2(148, 117), Vector2(198, 117),
		Vector2(219, 125), Vector2(237, 165), Vector2(221, 171)],
	[Vector2(111, 163), Vector2(116, 135), Vector2(145, 115), Vector2(197, 115),
		Vector2(222, 129), Vector2(230, 161), Vector2(212, 167)],
]
const GIRL_COLLARS := [Rect2i(140, 115, 103, 26), Rect2i(142, 109, 105, 21), Rect2i(144, 118, 63, 24)]


static func seated(source: Texture2D, girl: bool, bed_index := -1) -> Texture2D:
	var pixels := source.get_image()
	var bed := bed_index >= 0
	var area := Rect2i(106, 109, 168, 66) if bed else Rect2i(13, 84, 127, 62)
	var collar: Rect2i = GIRL_COLLARS[bed_index] if bed else Rect2i(33, 94, 64, 27)
	var cut := PackedVector2Array()
	if bed and not girl:
		cut = PackedVector2Array(BOY_BED[bed_index])
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var c := pixels.get_pixel(x, y)
			if c.a < 0.45:
				continue
			if girl:
				# Sage sleeves and the light collar become the same rust rib knit.
				var yarn := c.g8 >= 65 and c.g8 > c.r8 and c.g8 >= c.b8
				var neck := collar.has_point(Vector2i(x, y)) and c.r8 > 163 and c.g8 > 132 and c.b8 > 104
				if bed_index == 1 and x < 162 and y < 121:
					neck = false  # The pink ear cup overlaps the collar.
				if not yarn and not neck:
					continue
				var shade := (c.g * 1.58 if yarn else c.g * 0.9) - (0.08 if x % 6 < 2 else 0.0)
				pixels.set_pixel(x, y, Color("#462021").lerp(Color("#c77541"), clampf(shade, 0, 1)) * Color(1, 1, 1, c.a))
			else:
				# Keep skin, the controller, chair piping and bedding outside the hoodie palette.
				if c.r8 < 125 or c.r8 <= c.g8 or c.g8 < 100 or c.b8 < 102 or c.r8 - c.g8 > 49:
					continue
				if bed:
					if c.g8 < c.b8 - 2 or not Geometry2D.is_point_in_polygon(Vector2(x, y), cut):
						continue
				elif y > 125 or (y >= 108 and x >= 36 and x <= 96):
					continue
				var shade := clampf((c.g - 0.38) * 1.8, 0, 1)
				pixels.set_pixel(x, y, Color("#56261a").lerp(Color("#eb943a"), shade) * Color(1, 1, 1, c.a))
	if not bed:
		# Only the cuffs and heels show through the gap below the chair.
		var top := 197 if girl else 191
		for y in range(top, top + 17):
			for x in range(29, 108):
				if x > 53 and x < 81:
					continue
				var c := pixels.get_pixel(x, y)
				if c.b8 > c.r8 + 9 and c.b8 > c.g8 + 7:
					pixels.set_pixel(x, y, Color(c.b * 0.89, c.b * 0.65, c.b * 0.64, c.a))
	return ImageTexture.create_from_image(pixels)
