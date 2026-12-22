extends SceneTree

const Desktop := preload("res://scripts/desktop.gd")

class StableDisplayDesktop extends Desktop:
	func _screen_rects() -> Array[Rect2i]:
		return [active_usable]

	func _screen_identifiers(_count: int) -> PackedStringArray:
		return PackedStringArray(["test-display"])

	func _primary_screen() -> int:
		return 0

	func _display_density(_screen: int) -> float:
		return 1.0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var desktop := StableDisplayDesktop.new()
	var room := Desktop.RoomArt.new()
	room.name = "Room"
	desktop.room_frame = Control.new()
	desktop.room_frame.name = "RoomFrame"
	desktop.add_child(desktop.room_frame)
	desktop.room_frame.add_child(room)
	root.add_child(desktop)
	desktop.native_desktop = false
	desktop.active_usable = Rect2i(0, 24, 3000, 1800)
	desktop.active_density = 1.0
	desktop.active_screen = 0
	desktop._active_display_id = "test-display"
	desktop._preferred_display_id = "test-display"
	desktop._apply_layout()
	var expected := root.size
	var expected_scale: Vector2 = desktop.room.scale
	var sizes: Array[int] = desktop._layout_sizes.duplicate()

	# Reproduce a system-resized window without changing the display identity or scale.
	root.size = expected * 2
	desktop.room.scale = expected_scale * 2.0
	desktop._refresh_display()
	var restored: bool = root.size == expected and desktop.room.scale.is_equal_approx(expected_scale)
	var retained: bool = desktop._layout_sizes == sizes
	if not restored:
		push_error("A system-resized scene must restore its expected size on the same display.")
	if not retained:
		push_error("Display recovery must preserve the user's full and mini size preferences.")
	print("Display size recovery: ", "PASS" if restored and retained else "FAIL")
	desktop.queue_free()
	await process_frame
	quit(0 if restored and retained else 1)
