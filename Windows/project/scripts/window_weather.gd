extends Node
## Optional city-level forecast. Uses only coordinates explicitly supplied through weather settings.

signal changed(condition: int, status: String)

enum Mode { OFF, LOCAL, DEMO }
## Values are stored in preferences and the forecast cache, so new conditions are only appended.
## Every value from HEAVY_RAIN upward is some kind of precipitation.
enum Condition { CLEAR, PARTLY_CLOUDY, CLOUDY, FOG, HEAVY_RAIN, SLEET, SNOW, THUNDER, LIGHT_RAIN, MODERATE_RAIN }

const LABELS := ["晴", "多云", "阴", "雾", "大雨", "雨夹雪", "雪", "雷雨", "小雨", "中雨"]
## The order shown in the settings menu, which differs from the stored values.
const MENU_ORDER := [Condition.CLEAR, Condition.PARTLY_CLOUDY, Condition.CLOUDY, Condition.FOG,
	Condition.LIGHT_RAIN, Condition.MODERATE_RAIN, Condition.HEAVY_RAIN, Condition.SLEET,
	Condition.SNOW, Condition.THUNDER]
const CACHE := "user://window_weather.json"
const FORECAST := "https://api.met.no/weatherapi/locationforecast/2.0/compact"
const CONTACT_SETTING := "weather/met_contact"
const REFRESH_SECONDS := 3 * 60 * 60
const POLL_SECONDS := 60
const MONTHS := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

var mode := Mode.OFF
var demo := Condition.HEAVY_RAIN
var city := ""
var coordinates := Vector2.ZERO
var has_city := false
var visible_window := false
var cache_path := CACHE
var last_condition := -1
var last_status := ""
var _status_key := ""
var _status_values := PackedStringArray()

var build_contact := ""
var local_contact := ""
var _cache: Dictionary = {}
var _next_request := 0
var _timer := Timer.new()
var _request := HTTPRequest.new()
var _requesting := false


func _ready() -> void:
	build_contact = str(ProjectSettings.get_setting(CONTACT_SETTING, "")).strip_edges()
	_timer.wait_time = POLL_SECONDS
	_timer.timeout.connect(_update)
	add_child(_timer)
	_request.timeout = 12
	_request.body_size_limit = 1024 * 1024
	_request.max_redirects = 2
	_request.request_completed.connect(_received)
	add_child(_request)
	_load_cache()


func set_local_contact(value: String) -> void:
	var next := value.strip_edges()
	if next == local_contact or not valid_contact(next):
		return
	local_contact = next
	if build_contact.is_empty():
		if _requesting:
			_cancel_request()
		_next_request = 0
		_sync()


static func valid_contact(value: String) -> bool:
	if value.is_empty():
		return true
	for i in value.length():
		var code := value.unicode_at(i)
		if code < 33 or code > 126 or code in [40, 41]:
			return false
	if value.begins_with("https://"):
		var host := value.substr(8).get_slice("/", 0)
		return host.contains(".") and not host.contains("@")
	var domain := value.get_slice("@", 1)
	return value.count("@") == 1 and not value.begins_with("@") and domain.contains(".")


func has_live_service() -> bool:
	return not _contact().is_empty()


func _contact() -> String:
	return build_contact if not build_contact.is_empty() else local_contact


func configure(selected: int, sample: int, city_name: String, lat_lon: Vector2, chosen: bool) -> void:
	var next_mode := clampi(selected, Mode.OFF, Mode.DEMO) as Mode
	var next_demo := clampi(sample, Condition.CLEAR, Condition.MODERATE_RAIN) as Condition
	var next_point := lat_lon.snapped(Vector2(0.01, 0.01))
	var region_changed := coordinates != next_point or has_city != chosen
	if _requesting and (next_mode != Mode.LOCAL or region_changed):
		_cancel_request()
	if region_changed:
		_next_request = 0
	mode = next_mode
	demo = next_demo
	city = city_name
	coordinates = next_point
	has_city = chosen
	_sync()


func set_visible_window(enabled: bool) -> void:
	if visible_window != enabled:
		visible_window = enabled
		if not enabled and _requesting:
			_cancel_request()
		_sync()


func _cancel_request() -> void:
	_request.cancel_request()
	_requesting = false


func _sync() -> void:
	if mode == Mode.LOCAL and has_city and visible_window and not _contact().is_empty():
		if _timer.is_stopped():
			_timer.start()
	else:
		_timer.stop()
	_update()


func _update() -> void:
	if mode == Mode.OFF:
		_publish(Condition.CLEAR, "窗外天气已关闭")
		return
	if mode == Mode.DEMO:
		_publish(demo, "模拟 · %s", PackedStringArray([LABELS[demo]]))
		return
	if not has_city:
		_publish(Condition.CLEAR, "请选择天气位置" if has_live_service() else "此版本暂未启用当地天气")
		return
	var now := int(Time.get_unix_time_from_system())
	var matching := str(_cache.get("point", "")) == _point_key()
	var condition := condition_at(_cache.get("hours", []), now) if matching else -1
	var caption := city if not city.is_empty() else "所选地区"
	if condition >= 0:
		_publish(condition, "%s · %s · 当地预报", PackedStringArray([caption, LABELS[condition]]))
	elif _contact().is_empty():
		_publish(Condition.CLEAR, "此版本暂未启用当地天气")
	elif not _requesting and now < _next_request:
		_publish(Condition.CLEAR, "天气暂不可用，稍后重试")
	elif not visible_window:
		_publish(Condition.CLEAR, "显示完整小屋后更新天气")
	else:
		_publish(Condition.CLEAR, "等待当地预报")
	if not visible_window or _requesting or _contact().is_empty() or now < _next_request:
		return
	if condition >= 0 and now < int(_cache.get("refresh", 0)):
		return
	var headers := PackedStringArray(["User-Agent: BreakBuddy/0.9 (" + _contact() + ")"])
	var modified := str(_cache.get("modified", ""))
	if condition >= 0 and not modified.is_empty() and not modified.contains("\n") and not modified.contains("\r"):
		headers.append("If-Modified-Since: " + modified)
	var url := FORECAST + "?lat=%.2f&lon=%.2f" % [coordinates.x, coordinates.y]
	var result := _request.request(url, headers)
	_requesting = result == OK
	if not _requesting:
		_next_request = now + 30 * 60
		if condition < 0:
			_publish(Condition.CLEAR, "天气暂不可用，稍后重试")


func _received(result: int, code: int, headers: PackedStringArray, bytes: PackedByteArray) -> void:
	_requesting = false
	var now := int(Time.get_unix_time_from_system())
	var info := _headers_by_name(headers)
	if result != HTTPRequest.RESULT_SUCCESS or code not in [200, 203, 304]:
		var wait := 30 * 60
		if code in [403, 429]:
			wait = REFRESH_SECONDS
		var retry: String = info.get("retry-after", "")
		_next_request = maxi(now + wait, now + retry.to_int() if retry.is_valid_int() else _http_date(retry))
		_update()
		return
	var refresh := maxi(now + REFRESH_SECONDS + randi_range(0, 10 * 60), _http_date(info.get("expires", "")))
	if code != 304:
		var hours := decode_forecast(JSON.parse_string(bytes.get_string_from_utf8()), now)
		if hours.is_empty():
			_next_request = now + REFRESH_SECONDS
			_update()
			return
		_cache = {"point": _point_key(), "hours": hours, "modified": info.get("last-modified", "")}
	_cache.refresh = refresh
	_next_request = refresh
	_save_cache()
	_update()


func _point_key() -> String:
	return "%.2f,%.2f" % [coordinates.x, coordinates.y]


func _publish(condition: int, key: String, values := PackedStringArray()) -> void:
	var condition_changed := condition != last_condition
	last_condition = condition
	_status_key = key
	_status_values = values
	refresh_language(condition_changed)


func refresh_language(condition_changed := false) -> void:
	if _status_key.is_empty():
		return
	var status := String(tr(_status_key))
	if not _status_values.is_empty():
		var values: Array[String] = []
		for value in _status_values:
			values.append(tr(value))
		status = status % values
	if condition_changed or status != last_status:
		last_status = status
		changed.emit(last_condition, status)


func _load_cache() -> void:
	if cache_path.is_empty():
		return
	var file := FileAccess.open(cache_path, FileAccess.READ)
	if file == null or file.get_length() > 65536:
		return
	var saved: Variant = JSON.parse_string(file.get_as_text())
	if saved is Dictionary and saved.get("hours") is Array and saved.get("point") is String and (
			_is_integer(saved.get("refresh")) and saved.get("modified", "") is String):
		_cache = saved


func _save_cache() -> void:
	if cache_path.is_empty():
		return
	var temporary := cache_path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(_cache))
		var error := file.get_error()
		file.close()
		if error == OK:
			DirAccess.rename_absolute(temporary, cache_path)


## Conditions drawn with falling rain streaks on the glass.
static func has_rain(condition: int) -> bool:
	return condition in [Condition.LIGHT_RAIN, Condition.MODERATE_RAIN, Condition.HEAVY_RAIN,
		Condition.SLEET, Condition.THUNDER]


static func symbol_condition(symbol: String) -> int:
	var code := symbol.get_slice("_", 0)
	if code.contains("thunder"):
		return Condition.THUNDER
	if code.contains("sleet"):
		return Condition.SLEET
	if code.contains("snow"):
		return Condition.SNOW
	if code.contains("rain"):
		if code.begins_with("light"):
			return Condition.LIGHT_RAIN
		return Condition.HEAVY_RAIN if code.begins_with("heavy") else Condition.MODERATE_RAIN
	match code:
		"clearsky":
			return Condition.CLEAR
		"fair", "partlycloudy":
			return Condition.PARTLY_CLOUDY
		"cloudy":
			return Condition.CLOUDY
		"fog":
			return Condition.FOG
	return -1


static func decode_forecast(value: Variant, now: int) -> Array:
	var properties: Variant = value.get("properties") if value is Dictionary else null
	var series: Variant = properties.get("timeseries") if properties is Dictionary else null
	var hours := []
	if not series is Array:
		return hours
	for entry in series:
		if not entry is Dictionary or not entry.get("time") is String or not entry.get("data") is Dictionary:
			continue
		var timestamp := int(Time.get_unix_time_from_datetime_string(entry.time.trim_suffix("Z")))
		if timestamp < now - 6 * 3600 or timestamp > now + 24 * 3600:
			continue
		for horizon in ["next_1_hours", "next_6_hours", "next_12_hours"]:
			var interval: Variant = entry.data.get(horizon)
			var summary: Variant = interval.get("summary") if interval is Dictionary else null
			if summary is Dictionary and summary.get("symbol_code") is String:
				var condition := symbol_condition(summary.symbol_code)
				if condition >= 0:
					hours.append([timestamp, condition, int(horizon.get_slice("_", 1)) * 3600])
					break
	hours.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	return hours


static func condition_at(hours: Array, now: int) -> int:
	var latest := -1
	var condition := -1
	for hour in hours:
		if not hour is Array or hour.size() != 3 or not (
				_is_integer(hour[0]) and _is_integer(hour[1]) and _is_integer(hour[2])):
			continue
		var start := int(hour[0])
		var value := int(hour[1])
		var duration := int(hour[2])
		if duration in [3600, 21600, 43200] and value >= Condition.CLEAR and value <= Condition.MODERATE_RAIN and (
				start > latest and start <= now and now < start + duration):
			latest = start
			condition = value
	return condition


static func _is_integer(value: Variant) -> bool:
	return value is int or (value is float and is_finite(value) and value == floorf(value))


static func _headers_by_name(headers: PackedStringArray) -> Dictionary:
	var lookup := {}
	for header in headers:
		var colon := header.find(":")
		if colon >= 0:
			lookup[header.left(colon).to_lower()] = header.substr(colon + 1).strip_edges()
	return lookup


static func _http_date(value: String) -> int:
	var parts := value.split(" ", false)
	if parts.size() != 6 or parts[5] != "GMT":
		return 0
	var month := MONTHS.find(parts[2]) + 1
	if month == 0:
		return 0
	return int(Time.get_unix_time_from_datetime_string("%04d-%02d-%02dT%s" % [
		parts[3].to_int(), month, parts[1].to_int(), parts[4]]))
