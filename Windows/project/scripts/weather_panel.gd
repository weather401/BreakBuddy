extends VBoxContainer

signal configuration_changed(mode: int, demo: int, city: String, point: Vector2, chosen: bool)

const Weather := preload("res://scripts/window_weather.gd")
const CityIndex := preload("res://scripts/weather_city_index.gd")
const ActivityTracker := preload("res://scripts/activity_tracker.gd")
const LOCATION_PENDING := -1
const LOCATION_DENIED := -2
const LOCATION_PERMISSION_PENDING := -5
const LOCATION_NO_FIX := -6
const LOCATION_GRID_WIDTH := 3601
const LOCATION_MAX_RESULT := 1801 * LOCATION_GRID_WIDTH - 1
const CURRENT_LOCATION := "自动定位的附近地区"

enum Source { CITY, LOCATION }

var current_mode := Weather.Mode.OFF
var current_demo := Weather.Condition.HEAVY_RAIN
var city := ""
var point := Vector2.ZERO
var chosen := false
var live_available := false
var _mode: OptionButton
var _demo: OptionButton
var _live_fields := VBoxContainer.new()
var _city_fields := VBoxContainer.new()
var _location_fields := VBoxContainer.new()
var _source_buttons: Array[Button] = []
var _source := Source.CITY
var _city_query: LineEdit
var _city_results: OptionButton
var _city_search_status: Label
var _city_matches: Array[Dictionary]
var _candidate_city := ""
var _candidate_point := Vector2.ZERO
var _apply_button: Button
var _status: Label
var _location_status: Label
var _locate: Button
var _location_settings: Button
var _location_timer := Timer.new()
var _location_deadline := 0


func _ready() -> void:
	add_theme_constant_override("separation", 8)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	add_child(header)
	_mode = _choice(["关闭", "当地天气", "模拟天气"])
	_mode.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mode.fit_to_longest_item = false
	_mode.clip_text = true
	header.add_child(_mode)
	_mode.select(current_mode)
	_mode.item_selected.connect(_mode_selected)
	if not live_available:
		_mode.set_item_disabled(Weather.Mode.LOCAL, true)
		_mode.set_item_text(Weather.Mode.LOCAL, "当地天气（此版本暂不可用）")
	_demo = _choice([])
	for condition: int in Weather.MENU_ORDER:
		_demo.add_item(Weather.LABELS[condition], condition)
	add_child(_demo)
	_demo.select(_demo.get_item_index(current_demo))
	_demo.item_selected.connect(_demo_selected)
	add_child(_live_fields)
	_live_fields.add_theme_constant_override("separation", 9)
	_add_sources()
	_status = _label("")
	add_child(_status)
	_status.hide()
	_set_source(Source.LOCATION if city == CURRENT_LOCATION else Source.CITY)
	_update_fields()
	visibility_changed.connect(func() -> void:
		if not is_visible_in_tree():
			cancel_location())


func _add_sources() -> void:
	var choices := HBoxContainer.new()
	var group := ButtonGroup.new()
	for title: String in ["搜索城市", "自动定位"]:
		var button := Button.new()
		button.text = title
		button.toggle_mode = true
		button.button_group = group
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 32
		button.pressed.connect(_set_source.bind(_source_buttons.size()))
		_source_buttons.append(button)
		choices.add_child(button)
	_live_fields.add_child(choices)
	_live_fields.add_child(_city_fields)
	_add_city_search()
	_live_fields.add_child(_location_fields)
	_locate = Button.new()
	_locate.text = "获取当前位置"
	_locate.theme_type_variation = &"PrimaryButton"
	_locate.pressed.connect(_start_location)
	_location_fields.add_child(_locate)
	_location_status = _label("")
	_location_fields.add_child(_location_status)
	_location_settings = Button.new()
	_location_settings.text = "打开定位设置"
	_location_settings.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_location_settings.hide()
	_location_settings.pressed.connect(func() -> void:
		OS.shell_open("ms-settings:privacy-location"))
	_location_fields.add_child(_location_settings)
	_location_timer.wait_time = 0.25
	_location_timer.timeout.connect(_poll_location)
	add_child(_location_timer)

	_apply_button = Button.new()
	_apply_button.text = "应用"
	_apply_button.theme_type_variation = &"PrimaryButton"
	_apply_button.disabled = true
	_apply_button.custom_minimum_size = Vector2(76, 34)
	_apply_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	_apply_button.pressed.connect(_apply_selection)
	_live_fields.add_child(_apply_button)

	var credits := HFlowContainer.new()
	credits.add_theme_constant_override("h_separation", 12)
	credits.add_child(_link("MET Norway · CC BY 4.0", "https://www.met.no/en/free-meteorological-data/Licensing-and-crediting"))
	credits.add_child(_link("GeoNames · CC BY 4.0", "https://www.geonames.org/"))
	credits.add_child(_link("天气服务条款", "https://docs.api.met.no/doc/TermsOfService.html"))
	_live_fields.add_child(credits)


func _set_source(source: Source) -> void:
	if source != _source:
		cancel_location()
		_set_candidate("")
		_city_results.hide()
		_city_search_status.hide()
	_source = source
	_source_buttons[source].set_pressed_no_signal(true)
	_city_fields.visible = source == Source.CITY
	_location_fields.visible = source == Source.LOCATION
	_locate.disabled = not _location_timer.is_stopped() or not _location_available()
	if _location_timer.is_stopped():
		_show_saved_location()


func _add_city_search() -> void:
	var row := HBoxContainer.new()
	_city_fields.add_child(row)
	_city_query = LineEdit.new()
	_city_query.placeholder_text = "输入城市名称"
	_city_query.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_city_query.max_length = 80
	_city_query.text_submitted.connect(func(_text: String) -> void: _search_cities())
	_city_query.text_changed.connect(func(_text: String) -> void:
		_set_candidate("")
		_city_results.hide()
		_city_search_status.hide())
	row.add_child(_city_query)
	var submit := Button.new()
	submit.text = "搜索"
	submit.pressed.connect(_search_cities)
	row.add_child(submit)
	_city_search_status = _label("未找到城市")
	_city_search_status.hide()
	_city_fields.add_child(_city_search_status)
	_city_results = OptionButton.new()
	_city_results.fit_to_longest_item = false
	_city_results.clip_text = true
	_city_results.item_selected.connect(_choose_city_result)
	_city_results.hide()
	_city_fields.add_child(_city_results)


func _search_cities() -> void:
	_set_candidate("")
	var query := _city_query.text.strip_edges()
	if query.is_empty():
		return
	_city_matches = CityIndex.search(query)
	_city_results.clear()
	_city_search_status.visible = _city_matches.is_empty()
	_city_results.visible = not _city_matches.is_empty()
	if _city_matches.is_empty():
		return
	_city_results.add_item("选择搜索结果")
	_city_results.set_item_disabled(0, true)
	for match_result in _city_matches:
		_city_results.add_item(match_result.label)
	_city_results.select(0)
	if DisplayServer.get_name() != "headless":
		_city_results.show_popup()


func _choose_city_result(index: int) -> void:
	if index > 0 and index <= _city_matches.size():
		var match_result := _city_matches[index - 1]
		_set_candidate(match_result.label, match_result.point)


func _set_candidate(name: String, value := Vector2.ZERO) -> void:
	_candidate_city = name
	_candidate_point = value
	_apply_button.disabled = name.is_empty()


func _apply_selection() -> void:
	if current_mode != Weather.Mode.LOCAL or _candidate_city.is_empty():
		return
	city = _candidate_city
	point = _candidate_point.snapped(Vector2(0.01, 0.01))
	chosen = true
	_set_candidate("")
	_emit()
	if _source == Source.LOCATION:
		_show_saved_location()


func display_status(value: String) -> void:
	if _status != null:
		_status.text = value
		_status.visible = not value.is_empty()


func select_weather(mode: Weather.Mode, condition: Weather.Condition) -> void:
	if mode != current_mode:
		cancel_location()
		_set_candidate("")
	current_mode = mode
	current_demo = condition
	_mode.select(mode)
	_demo.select(_demo.get_item_index(condition))
	_update_fields()


func _choice(labels: Array) -> OptionButton:
	var option := OptionButton.new()
	for value in labels:
		option.add_item(value)
	return option


func _label(value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.theme_type_variation = &"SecondaryLabel"
	return label


func _link(title: String, uri: String) -> LinkButton:
	var link := LinkButton.new()
	link.text = title
	link.uri = uri
	link.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return link


func _mode_selected(index: int) -> void:
	select_weather(index as Weather.Mode, current_demo)
	_emit()


func _demo_selected(index: int) -> void:
	current_demo = _demo.get_item_id(index) as Weather.Condition
	_emit()


func _update_fields() -> void:
	_demo.visible = current_mode == Weather.Mode.DEMO
	_live_fields.visible = live_available and current_mode == Weather.Mode.LOCAL


func _emit() -> void:
	configuration_changed.emit(current_mode, current_demo, city, point, chosen)


func _location_available() -> bool:
	return OS.has_feature("windows") and DisplayServer.get_name() != "headless" and (
		ClassDB.class_exists(ActivityTracker.NATIVE_CLASS) and
		ClassDB.class_has_method(ActivityTracker.NATIVE_CLASS, &"request_weather_location") and
		ClassDB.class_has_method(ActivityTracker.NATIVE_CLASS, &"poll_weather_location") and
		ClassDB.class_has_method(ActivityTracker.NATIVE_CLASS, &"cancel_weather_location"))


func _start_location() -> void:
	if not _location_available():
		_show_location_status("自动定位不可用")
		return
	_set_candidate("")
	var result: int = ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"request_weather_location")
	if result in [LOCATION_PENDING, LOCATION_PERMISSION_PENDING]:
		_locate.disabled = true
		_location_deadline = Time.get_ticks_msec() + 30_000
		_show_location_progress(result)
		_location_timer.start()
	else:
		_finish_location(result)


func _poll_location() -> void:
	var result: int = ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"poll_weather_location")
	if result not in [LOCATION_PENDING, LOCATION_PERMISSION_PENDING] or Time.get_ticks_msec() >= _location_deadline:
		_finish_location(result)
	else:
		_show_location_progress(result)


func _show_location_progress(result: int) -> void:
	_show_location_status("等待定位授权…" if result == LOCATION_PERMISSION_PENDING else "正在定位…")


func _show_saved_location() -> void:
	if chosen and city == CURRENT_LOCATION:
		_show_location_status("正在使用已保存的位置")
	else:
		_show_location_status("" if _location_available() else "自动定位不可用")


func _show_location_status(value: String, offer_settings := false) -> void:
	_location_status.text = value
	_location_status.visible = not value.is_empty()
	_location_settings.visible = offer_settings and OS.has_feature("windows")


func _finish_location(result: Variant) -> void:
	cancel_location()
	_set_candidate("")
	if result is int and result >= 0 and result <= LOCATION_MAX_RESULT:
		var encoded := int(result)
		_set_candidate(CURRENT_LOCATION, Vector2(
			(encoded / LOCATION_GRID_WIDTH - 900) / 10.0,
			(encoded % LOCATION_GRID_WIDTH - 1800) / 10.0))
		_show_location_status("已获取当前位置，点击「应用」保存。")
	elif result == LOCATION_DENIED:
		_show_location_status(
			"请在「隐私和安全性 → 位置」开启定位服务和桌面应用位置访问，允许本应用获取当前位置。", true)
	elif result == LOCATION_PERMISSION_PENDING:
		_show_location_status("未收到定位授权", true)
	elif result in [LOCATION_PENDING, LOCATION_NO_FIX]:
		_show_location_status("暂时无法获取位置，请重试或手动选择城市。", true)
	else:
		_show_location_status("请检查 Windows 定位服务，或手动选择城市。", true)


func cancel_location() -> void:
	if not _location_timer.is_stopped():
		_location_timer.stop()
		ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"cancel_weather_location")
		_show_saved_location()
	if _locate != null:
		_locate.disabled = not _location_available()
