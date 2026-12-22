extends RefCounted

const STORAGE := "user://daily_input_counts.cfg"
const NATIVE := &"IdleRoomWindowsActivity"
const KEY_MODULUS := 4294967296

var day := ""
var total := Vector2i.ZERO
var storage := STORAGE
var _previous_key := -1
var _previous_mouse := -1
var _dirty := false


static func available() -> bool:
	return ClassDB.class_has_method(NATIVE, &"key_down_count") and ClassDB.class_has_method(NATIVE, &"mouse_down_count")


func load_today(today: String) -> void:
	day = today
	var config := ConfigFile.new()
	if not storage.is_empty() and config.load(storage) == OK and config.get_value("daily", "date", "") == today:
		var saved: Variant = config.get_value("daily", "counts", Vector2i.ZERO)
		if saved is Vector2i:
			total = saved.max(Vector2i.ZERO)


func pause() -> void:
	_previous_key = -1
	_previous_mouse = -1


func clear() -> Error:
	if not storage.is_empty() and FileAccess.file_exists(storage):
		var result := DirAccess.remove_absolute(storage)
		if result != OK:
			return result
	total = Vector2i.ZERO
	_dirty = false
	pause()
	return OK


func sample(today: String) -> bool:
	var key: int = ClassDB.class_call_static(NATIVE, &"key_down_count")
	var mouse: int = ClassDB.class_call_static(NATIVE, &"mouse_down_count")
	return observe(today, key, mouse)


func observe(today: String, key: int, mouse: int) -> bool:
	# Use wide system counters for subtraction before converting today's increments.
	var changed := today != day
	if changed:
		day = today
		total = Vector2i.ZERO
		_dirty = true
	elif _previous_key >= 0:
		var keys := key - _previous_key
		if keys < 0 and _previous_key > KEY_MODULUS - 10000 and key < 10000:
			keys += KEY_MODULUS
		var increase := Vector2i(maxi(0, keys), maxi(0, mouse - _previous_mouse))
		if increase != Vector2i.ZERO:
			total += increase
			_dirty = true
			changed = true
	_previous_key = key
	_previous_mouse = mouse
	return changed


func flush() -> void:
	if not _dirty or storage.is_empty():
		return
	var config := ConfigFile.new()
	config.set_value("daily", "date", day)
	config.set_value("daily", "counts", total)
	var temporary := storage + ".tmp"
	if config.save(temporary) == OK and DirAccess.rename_absolute(temporary, storage) == OK:
		_dirty = false
