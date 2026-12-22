extends RefCounted
## Store only duration totals by local calendar day and activity category.
## Categories are the room actions listed in activity_categories.gd.

const Categories := preload("res://scripts/activity_categories.gd")
const VERSION := 3
const PREVIOUS_VERSION := 2
const PREVIOUS_COUNT := 12
const LEGACY_VERSION := 1
const LEGACY_COUNT := 7
const CATEGORY_COUNT := Categories.LEAF_COUNT
const MAX_GAP_SECONDS := 2.5
const MAX_INPUT_BYTES := 2 * 1024 * 1024
const FLUSH_INTERVAL := 30.0

var storage := "user://activity_history.json"
var enabled := false
var _days: Dictionary = {}
var _day := ""
var _category := -1
var _observed_at := -1.0
var _last_flush := 0.0
var _dirty := false
var read_only := false


func load_totals() -> void:
	if storage.is_empty() or not FileAccess.file_exists(storage):
		return
	# Never replace an unreadable or newer history with a partial set of totals.
	read_only = true
	var file := FileAccess.open(storage, FileAccess.READ)
	if file == null or file.get_length() > MAX_INPUT_BYTES:
		return
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		return
	var data: Variant = parser.data
	if not data is Dictionary or not data.get("days") is Dictionary:
		return
	var version: Variant = data.get("version")
	var widths := {VERSION: CATEGORY_COUNT, PREVIOUS_VERSION: PREVIOUS_COUNT, LEGACY_VERSION: LEGACY_COUNT}
	if not (version is float or version is int) or (
			version != VERSION and version != PREVIOUS_VERSION and version != LEGACY_VERSION):
		return
	var width: int = widths[int(version)]
	read_only = false
	for day in data.days:
		if not day is String or not Categories.is_calendar_day(day):
			read_only = true
			continue
		var values: Variant = data.days[day]
		if not values is Array or values.size() != width:
			read_only = true
			continue
		var totals: Array = []
		for value in values:
			var valid := (value is float or value is int) and is_finite(float(value))
			if not valid:
				read_only = true
			totals.append(clampf(float(value), 0.0, 86400.0) if valid else 0.0)
		if version == PREVIOUS_VERSION:
			totals.append(0.0)
		_days[day] = Categories.from_legacy(totals) if version == LEGACY_VERSION else totals
		if version != VERSION:
			_dirty = true


func observe(day: String, category: int, monotonic: float) -> void:
	if not enabled or category < 0 or category >= CATEGORY_COUNT:
		pause()
		return
	var delta := monotonic - _observed_at
	if day == _day and category == _category and delta > 0.0 and delta <= MAX_GAP_SECONDS:
		if not _days.has(day):
			_days[day] = _empty_day()
		_days[day][category] += delta
		_dirty = true
	_day = day
	_category = category
	_observed_at = monotonic
	if not read_only and _dirty and monotonic - _last_flush >= FLUSH_INTERVAL:
		if flush() == OK:
			_last_flush = monotonic


func pause() -> void:
	_day = ""
	_category = -1
	_observed_at = -1.0


## Local dates that have any recorded time, oldest first.
func days() -> Array[String]:
	var result: Array[String] = []
	for day: String in _days:
		for seconds: float in _days[day]:
			if seconds > 0.0:
				result.append(day)
				break
	result.sort()
	return result


func totals_for(day: String) -> Array:
	var values: Array = _days.get(day, _empty_day())
	return values.duplicate()


func clear() -> Error:
	var result := _write_totals({})
	if result == OK:
		pause()
		_days.clear()
		read_only = false
		_dirty = false
	return result


func flush() -> Error:
	if not _dirty:
		return OK
	if read_only:
		return ERR_FILE_UNRECOGNIZED
	var result := _write_totals(_days)
	if result == OK:
		_dirty = false
	return result


func _write_totals(totals: Dictionary) -> Error:
	if storage.is_empty():
		return OK
	var temporary := storage + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify({"version": VERSION, "days": totals}))
	var result := file.get_error()
	file.close()
	return DirAccess.rename_absolute(temporary, storage) if result == OK else result


func export_csv(path: String) -> Error:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_csv_line(PackedStringArray([tr("日期"), tr("大类"), tr("小类"), tr("秒数")]))
	var dates := _days.keys()
	dates.sort()
	for day in dates:
		var totals := totals_for(day)
		for index in CATEGORY_COUNT:
			var seconds := roundi(totals[index])
			if seconds > 0:
				file.store_csv_line(PackedStringArray([day, tr(Categories.GROUP_TITLES[Categories.group_of(index)]),
					tr(Categories.LEAF_TITLES[index]), str(seconds)]))
	return file.get_error()


static func _empty_day() -> Array:
	var empty: Array = []
	empty.resize(CATEGORY_COUNT)
	empty.fill(0.0)
	return empty
