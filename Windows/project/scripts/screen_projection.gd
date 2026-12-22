extends RefCounted

# Corner order is upper left, upper right, lower right, lower left.
static func point(corners: PackedVector2Array, uv: Vector2) -> Vector2:
	var top_left := corners[0]
	var top_right := corners[1]
	var bottom_right := corners[2]
	var bottom_left := corners[3]
	var a := top_right - bottom_right
	var b := bottom_left - bottom_right
	var d := top_left - top_right - bottom_left + bottom_right
	var determinant := a.cross(b)
	var weights := Vector2.ZERO
	if absf(determinant) > 0.0001:
		weights = Vector2(d.cross(b), a.cross(d)) / determinant
	var u := uv.x
	var v := uv.y
	var numerator := top_left + (top_right * (1.0 + weights.x) - top_left) * u
	numerator += (bottom_left * (1.0 + weights.y) - top_left) * v
	return numerator / (1.0 + weights.x * u + weights.y * v)


static func fit(texture_size: Vector2, screen_aspect: float) -> Rect2:
	var ratio := (texture_size.x / texture_size.y) / screen_aspect
	var size := Vector2(minf(1.0, ratio), minf(1.0, 1.0 / ratio))
	return Rect2((Vector2.ONE - size) * 0.5, size)


static func mesh(corners: PackedVector2Array, area: Rect2) -> ArrayMesh:
	const COLUMNS := 8
	const ROWS := 4
	var vertices := PackedVector2Array()
	var coordinates := PackedVector2Array()
	var indices := PackedInt32Array()
	for row in range(ROWS + 1):
		for column in range(COLUMNS + 1):
			var uv := Vector2(float(column) / COLUMNS, float(row) / ROWS)
			var pixel := point(corners, area.position + uv * area.size)
			vertices.append(pixel)
			coordinates.append(uv)
			if column < COLUMNS and row < ROWS:
				var a := row * (COLUMNS + 1) + column
				var b := a + COLUMNS + 1
				indices.append_array(PackedInt32Array([a, a + 1, b, a + 1, b + 1, b]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = coordinates
	arrays[Mesh.ARRAY_INDEX] = indices
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_FLAG_USE_2D_VERTICES)
	return result
