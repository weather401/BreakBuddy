extends SceneTree

const Geometry := preload("res://scripts/desktop_geometry.gd")
var failures: Array[String] = []


func _check(condition: bool, description: String) -> void:
	if not condition:
		failures.append(description)


func _initialize() -> void:
	var primary := Rect2i(0, 48, 3000, 1900)
	var secondary := Rect2i(-1800, -80, 1800, 1040)
	var relative := Geometry.relative_position(Vector2i(-1550, 100), Vector2i(800, 320), secondary)
	_check(Geometry.absolute_position(relative, Vector2i(800, 320), secondary) == Vector2i(-1550, 100),
		"display-relative placement round trips on a negative origin")
	_check(secondary.encloses(Rect2i(Geometry.absolute_position(relative, Vector2i(1200, 640), secondary),
		Vector2i(1200, 640))), "remembered placement fits when the display or layout changes size")
	var screens: Array[Rect2i] = [primary, secondary]
	var room := Vector2i(1024, 360)
	var saved := Rect2i(Vector2i(-1510, 320), room)
	_check(Geometry.visible_screen(saved, screens) == 1, "negative display origin")
	screens.pop_back()
	_check(Geometry.visible_screen(saved, screens) == -1, "removed display")
	_check(primary.encloses(Rect2i(Geometry.dock_position(room, primary, 2), room)), "fallback lands inside primary usable area")
	_check(Geometry.visible_screen(Rect2i(-100, 80, 600, 200), [primary, secondary]) == 0, "largest overlap selects display")
	var base := Vector2i(280, 88)
	_check(Geometry.scene_scale(base, primary.size, 2.0, 100) == 4.0, "Retina standard scale remains the same")
	_check(Geometry.window_size(base, 5.56, 2.0) == Vector2i(1558, 490), "139% Retina width survives point rounding")
	_check(Geometry.window_size(base, 5.6, 2.0) == Vector2i(1568, 494), "140% Retina height survives point rounding")
	for canvas in [base, Vector2i(126, 49), Vector2i(126, 64)]:
		for density in [1, 2]:
			for percent in range(70, 151):
				var scale_factor := Geometry.scene_scale(canvas, primary.size, density, percent)
				var size := Geometry.window_size(canvas, scale_factor, density)
				var padding := size - Vector2i((Vector2(canvas) * scale_factor).ceil())
				_check(size / density * density == size and padding.x >= 0 and padding.y >= 0
					and padding.x < density and padding.y < density, "window fits art at whole points")
	var fitted := Geometry.scene_scale(base, Vector2i(220, 80), 2.0, 150)
	_check(is_equal_approx(fitted, 220.0 / 280.0), "scene fits even below 1x on a small screen")
	_check(Geometry.resize_pivot(3, saved, secondary) == Vector2(1, 0)
		and Geometry.grip_corner(Vector2(1, 0)) == Vector2(0, 1), "top-right anchor resizes from the lower left")
	_check(Geometry.resize_pivot(5, saved, secondary) == Vector2(0.5, 0.5), "center anchor resizes about the center")
	_check(Geometry.dragged_size_percent(Vector2(-56, 17.6), base, 1.0, 2.0, Vector2(1, 0)) == 110,
		"dragging along the opposite diagonal increases scale")
	_check(Geometry.dragged_size_percent(Vector2(-1000, -400), base, 1.0, 2.0, Vector2.ZERO) == 70,
		"the drag respects the minimum scale")
	var near_top := Vector2i(10, 55)
	_check(Geometry.clamp_position(near_top, room, primary) == near_top, "free placement keeps exact near-edge positions")
	_check(Geometry.clamp_position(Vector2i(10, 0), room, primary) == Vector2i(10, 48),
		"free placement reaches the upper usable edge just below the menu bar")
	_check(Geometry.clamp_position(Vector2i(4000, 3000), room, primary) == primary.end - room, "clamps outside screen")
	var menu_size := Vector2i(270, 420)
	var lower_right := secondary.end - Vector2i(5, 5)
	var flipped_menu := Geometry.context_menu_rect(lower_right, menu_size, secondary, 8)
	_check(secondary.encloses(flipped_menu) and flipped_menu.end == lower_right - Vector2i(8, 8),
		"the context menu opens above and left of a click near a secondary screen corner")
	var near_middle := secondary.get_center()
	var tall_menu := Geometry.context_menu_rect(near_middle, Vector2i(270, 920), secondary, 8)
	_check(secondary.encloses(tall_menu) and tall_menu.size.y == 920,
		"the context menu keeps its full height even when it overlaps the click point")
	_check(Geometry.ANCHOR_COUNT == 10 and Geometry.ANCHOR_TOP_LEFT == 1
		and Geometry.ANCHOR_BOTTOM_RIGHT == 9, "nine screen slots plus free placement")
	var padding := Vector2i(36, 28)
	var origin := primary.position + padding
	var limit := primary.end - room - padding
	_check(Geometry.anchored_position(room, primary, 2.0, Geometry.ANCHOR_TOP_LEFT) == origin, "top-left uses the dock inset")
	_check(Geometry.anchored_position(room, primary, 2.0, 3) == Vector2i(limit.x, origin.y), "top-right stays on the top inset")
	_check(Geometry.anchored_position(room, primary, 2.0, 5) == Vector2i(int((origin.x + limit.x) / 2.0), int((origin.y + limit.y) / 2.0)), "center uses the usable midpoint")
	_check(Geometry.anchored_position(room, primary, 2.0, Geometry.ANCHOR_TOP_LEFT) == Geometry.dock_position(room, primary, 2.0), "top-left matches docking")
	var seen: Array[Vector2i] = []
	for anchor in range(1, Geometry.ANCHOR_COUNT):
		var spot := Geometry.anchored_position(room, primary, 2.0, anchor)
		_check(primary.encloses(Rect2i(spot, room)), "anchor %s stays inside" % anchor)
		_check(not seen.has(spot), "anchor %s is distinct" % anchor)
		seen.append(spot)
	var side := Rect2i(-1800, -80, 1800, 1040)
	var parked := Geometry.anchored_position(room, side, 1.0, 1)
	_check(parked == Vector2i(-1782, -66), "top-left respects a negative display origin")
	_check(side.encloses(Rect2i(parked, room)), "anchored window stays inside a negative display")
	_check(Geometry.anchored_position(Vector2i(4000, 3000), primary, 2.0, Geometry.ANCHOR_BOTTOM_RIGHT) == primary.position, "oversized window stays at the usable origin")
	for failure in failures:
		push_error(failure)
	print("Desktop geometry: ", "PASS" if failures.is_empty() else "FAIL")
	quit(0 if failures.is_empty() else 1)
