extends RefCounted
## All desktop rectangles use the display server's coordinate space.


const MIN_SIZE_PERCENT := 70
const MAX_SIZE_PERCENT := 150
const STANDARD_SIZE_PERCENT := 100
const STANDARD_SCALE := 2.0


static func scene_scale(base: Vector2i, available: Vector2i, density: float, percent: int) -> float:
	var intended := STANDARD_SCALE * density * percent / 100.0
	if available.x <= 0 or available.y <= 0:
		return intended
	return minf(intended, minf(float(available.x) / base.x, float(available.y) / base.y))


# macOS converts window bounds to whole points. Round outward once so the
# requested size survives that conversion and still contains the entire art.
static func window_size(base: Vector2i, scale_factor: float, pixels_per_point: float) -> Vector2i:
	var unit := maxi(1, roundi(pixels_per_point))
	var pixels := Vector2i((Vector2(base) * scale_factor).ceil())
	return ((pixels + Vector2i.ONE * (unit - 1)) / unit) * unit


static func compact_input_polygon(size: Vector2i, left: float, right: float, grip: Rect2) -> PackedVector2Array:
	# Construct from the upper left, then mirror toward the actual resize corner.
	var at_right := grip.position.x > 0
	var near := size.x - right if at_right else left
	var far := size.x - left if at_right else right
	var points := PackedVector2Array([Vector2(0, 0), Vector2(far, 0),
		Vector2(far, size.y), Vector2(near, size.y)])
	if near > 0:
		points.append(Vector2(near, grip.size.y))
		points.append(Vector2(0, grip.size.y))
	for i in points.size():
		if at_right:
			points[i].x = size.x - points[i].x
		if grip.position.y > 0:
			points[i].y = size.y - points[i].y
	return points


static func resize_pivot(anchor: int, bounds: Rect2i, usable: Rect2i) -> Vector2:
	if anchor != ANCHOR_FREE:
		var slot := anchor - 1
		return Vector2(slot % 3, slot / 3) * 0.5
	if not usable.has_area():
		return Vector2.ONE
	var center := Vector2(bounds.get_center() - usable.get_center())
	return Vector2(int(center.x >= 0), int(center.y >= 0))


static func grip_corner(pivot: Vector2) -> Vector2:
	return Vector2(int(pivot.x < 1.0), int(pivot.y < 1.0))


static func dragged_size_percent(delta: Vector2, base: Vector2i, density: float,
		initial_scale: float, pivot: Vector2) -> int:
	var diagonal := Vector2(base) * (grip_corner(pivot) - pivot)
	# Count outward motion equally on both axes so wide scenes respond to vertical drags, too.
	var scale := initial_scale + delta.dot(diagonal.sign()) / (absf(diagonal.x) + absf(diagonal.y))
	return clampi(roundi(scale * 100.0 / (STANDARD_SCALE * density)), MIN_SIZE_PERCENT, MAX_SIZE_PERCENT)


static func visible_screen(bounds: Rect2i, screens: Array[Rect2i]) -> int:
	var best := -1
	var biggest := 0
	for index in screens.size():
		var overlap := screens[index].intersection(bounds).get_area()
		if overlap > biggest:
			best = index
			biggest = overlap
	return best


static func clamp_position(origin: Vector2i, size: Vector2i, usable: Rect2i) -> Vector2i:
	return origin.clamp(usable.position, (usable.end - size).max(usable.position))


static func context_menu_rect(pointer: Vector2i, size: Vector2i, usable: Rect2i, gap: int) -> Rect2i:
	var origin := pointer + Vector2i(gap, gap)
	if origin.x + size.x > usable.end.x:
		origin.x = pointer.x - gap - size.x
	if origin.y + size.y > usable.end.y:
		origin.y = pointer.y - gap - size.y
	return Rect2i(clamp_position(origin, size, usable), size)


static func relative_position(position: Vector2i, size: Vector2i, usable: Rect2i) -> Vector2:
	var travel := (usable.size - size).max(Vector2i.ONE)
	return (Vector2(position - usable.position) / Vector2(travel)).clamp(Vector2.ZERO, Vector2.ONE)


static func absolute_position(relative: Vector2, size: Vector2i, usable: Rect2i) -> Vector2i:
	var travel := (usable.size - size).max(Vector2i.ZERO)
	return usable.position + Vector2i((relative.clamp(Vector2.ZERO, Vector2.ONE) * Vector2(travel)).round())


const ANCHOR_FREE := 0
const ANCHOR_TOP_LEFT := 1
const ANCHOR_BOTTOM_RIGHT := 9
const ANCHOR_COUNT := 10


static func dock_position(size: Vector2i, usable: Rect2i, density: float) -> Vector2i:
	return anchored_position(size, usable, density, ANCHOR_TOP_LEFT)


## Anchors 1–9 read left to right, top to bottom. Edges use the same inset as docking.
static func anchored_position(size: Vector2i, usable: Rect2i, density: float, anchor: int) -> Vector2i:
	var slot := clampi(anchor, 1, ANCHOR_COUNT - 1) - 1
	var padding := Vector2i((Vector2(18, 14) * density).round())
	var origin := usable.position + padding
	var limit := (usable.end - size - padding).max(origin)
	var point := Vector2i(
		_anchor_axis(origin.x, limit.x, slot % 3),
		_anchor_axis(origin.y, limit.y, int(slot / 3)))
	return clamp_position(point, size, usable)


static func _anchor_axis(start: int, finish: int, slot: int) -> int:
	if slot <= 0:
		return start
	if slot >= 2:
		return finish
	return int(round(float(start + finish) * 0.5))

