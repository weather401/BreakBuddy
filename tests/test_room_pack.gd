extends SceneTree

const Room := preload("res://scripts/room_art.gd")
var failures: Array[String] = []


func _check(result: bool, context: String) -> void:
	if not result:
		failures.append(context)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var root_path := OS.get_environment("TMPDIR").path_join("idle-room-pack-%s" % OS.get_process_id())
	DirAccess.make_dir_recursive_absolute(root_path)
	var path := root_path.path_join("manifest.json")
	var image_path := root_path.path_join("poster.png")
	var saved_path := root_path.path_join("saved.json")
	var original := IdleRoomWallPack.import_manifest("res://examples/wall-pack/manifest.json")
	_check(original != null and original.image.get_size() == Vector2i(46, 26), "sample pack imports")
	if original != null:
		_check(original.save(saved_path) == OK, "copy the validated pack into internal storage")
		var reloaded := IdleRoomWallPack.load_saved(saved_path)
		_check(reloaded != null and reloaded.title == original.title and reloaded.origin == original.origin, "restore the copied artwork")
		var room := Room.new()
		root.add_child(room)
		var plain := room._compose_backdrop(Room.FULL_BACKDROP)
		room.set_wall_pack(original)
		var painted := room._compose_backdrop(Room.FULL_BACKDROP)
		for action in [Room.Activity.IDLE, Room.Activity.WORK]:
			room.show_layout(Room.Layout.STRIP, Room.Companion.CAT, action)
			var area := room._backdrop_rect(Rect2i(room.apartment_view()))
			var changed := plain.get_region(area).get_data() != painted.get_region(area).get_data()
			_check(changed == (action == Room.Activity.IDLE), "camera crops custom art in world coordinates")
		_check(plain.get_pixel(181 * room.BACKDROP_DENSITY, 25 * room.BACKDROP_DENSITY) != painted.get_pixel(181 * room.BACKDROP_DENSITY, 25 * room.BACKDROP_DENSITY), "artwork is composited into the full backdrop")
		_check(plain.get_pixel(0, 0) == painted.get_pixel(0, 0), "outer transparency remains unchanged")
	var png := FileAccess.get_file_as_bytes("res://examples/wall-pack/poster.png")
	_write_bytes(image_path, png)
	_write_manifest(path, {"version": 2, "name": "wrong version", "x": 174, "y": 18, "png": "poster.png"})
	_check(IdleRoomWallPack.import_manifest(path) == null, "reject unknown version")
	_write_manifest(path, {"version": 1, "name": "outside", "x": 174, "y": 80, "png": "poster.png"})
	_check(IdleRoomWallPack.import_manifest(path) == null, "reject outside wall")
	_write_manifest(path, {"version": 1, "name": "partial outside", "x": 230, "y": 18, "png": "poster.png"})
	_check(IdleRoomWallPack.import_manifest(path) == null, "reject a partially off-wall PNG")
	_write_manifest(path, {"version": 1, "name": "traversal", "x": 174, "y": 18, "png": "../poster.png"})
	_check(IdleRoomWallPack.import_manifest(path) == null, "reject path traversal")
	_write_manifest(path, {"version": 1, "name": "invalid PNG", "x": 174, "y": 18, "png": "poster.png"})
	png[17] = 4
	_write_bytes(image_path, png)
	_check(IdleRoomWallPack.import_manifest(path) == null, "reject oversized header before decoding")
	for file in [path, image_path, saved_path]:
		DirAccess.remove_absolute(file)
	DirAccess.remove_absolute(root_path)
	for issue in failures:
		push_error(issue)
	print("Room pack: ", "PASS" if failures.is_empty() else "FAIL")
	quit(0 if failures.is_empty() else 1)


func _write_manifest(path: String, data: Dictionary) -> void:
	_write_bytes(path, JSON.stringify(data).to_utf8_buffer())


func _write_bytes(path: String, content: PackedByteArray) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_buffer(content)
	file.close()
