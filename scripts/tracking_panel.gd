extends VBoxContainer

const Style := preload("res://scripts/settings_theme.gd")
const Tracker := preload("res://scripts/activity_tracker.gd")
signal rules_changed(delay: int, minutes: Vector3i, rules: Dictionary)

const CATEGORIES := {Tracker.Activity.WORK: "工作", Tracker.Activity.VIDEO: "视频",
	Tracker.Activity.GAME: "游戏", Tracker.Activity.MUSIC: "音乐"}

var delay := 4
var minutes := Tracker.DEFAULT_MINUTES
var rules: Dictionary = {}
var _delay: SpinBox
var _idle: SpinBox
var _rest: SpinBox
var _sleep: SpinBox
var _fields: Dictionary[int, TextEdit] = {}
var _status := Label.new()
var _message := ""
var _message_value := ""
var _application_picker: FileDialog
var _application_category := -1
var _application_poll: Timer


func _ready() -> void:
	add_theme_constant_override("separation", 8)
	for category in CATEGORIES:
		var heading := HBoxContainer.new()
		var title := Style.label(CATEGORIES[category], &"HeadingLabel", 15)
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		heading.add_child(title)
		if OS.has_feature("macos"):
			var choose := Button.new()
			choose.text = "选应用…"
			choose.custom_minimum_size.y = 28
			choose.pressed.connect(_choose_application.bind(category))
			heading.add_child(choose)
		add_child(heading)

		var field := TextEdit.new()
		field.placeholder_text = tr("应用标识符，每行一个")
		field.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
		field.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		field.custom_minimum_size.y = 48
		var identifiers := PackedStringArray()
		for id in rules:
			if rules[id] == category:
				identifiers.append(id)
		field.text = "\n".join(identifiers)
		field.text_changed.connect(_mark_pending)
		_fields[category] = field
		add_child(field)
	var timing_button := Button.new()
	timing_button.text = "动作切换与休息时间"
	timing_button.toggle_mode = true
	timing_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	timing_button.custom_minimum_size.y = 36
	add_child(timing_button)
	var timing := _grid(self)
	timing.hide()
	timing_button.toggled.connect(func(open: bool) -> void: timing.visible = open)
	_delay = _add_number(timing, "切换延时", "秒", 1, 15, delay)
	_idle = _add_number(timing, "休息动作间隔", "分钟", 1, 180, minutes.x)
	_rest = _add_number(timing, "长休息门槛", "分钟", 1, 180, minutes.y)
	_sleep = _add_number(timing, "夜间入睡", "分钟", 1, 180, minutes.z)
	for number in [_delay, _idle, _rest, _sleep]:
		number.value_changed.connect(func(_value: float) -> void: _mark_pending())
	var save_button := Button.new()
	save_button.text = "应用"
	save_button.add_theme_font_size_override("font_size", 15)
	save_button.custom_minimum_size.y = 38
	save_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	save_button.pressed.connect(_apply)
	add_child(save_button)
	_status.hide()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_status)


func _choose_application(category: int) -> void:
	if _application_poll != null and not _application_poll.is_stopped():
		return
	_application_category = category
	if OS.has_feature("macos") and DisplayServer.get_name() != "headless" and (
			ClassDB.class_has_method(Tracker.NATIVE_CLASS, &"choose_application")):
		var handle := DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE, get_window().get_window_id())
		if ClassDB.class_call_static(Tracker.NATIVE_CLASS, &"choose_application", handle) == 1:
			if _application_poll == null:
				_application_poll = Timer.new()
				_application_poll.wait_time = 0.1
				_application_poll.timeout.connect(_poll_application_selection)
				add_child(_application_poll)
			_application_poll.start()
			return
	# The built-in file browser treats bundles as folders. Select the .app folder itself.
	if _application_picker == null:
		_application_picker = FileDialog.new()
		_application_picker.access = FileDialog.ACCESS_FILESYSTEM
		_application_picker.file_mode = FileDialog.FILE_MODE_OPEN_DIR
		_application_picker.dir_selected.connect(_add_application)
		add_child(_application_picker)
		_application_picker.current_dir = "/Applications"
	_application_picker.title = tr("选择应用的 .app 文件夹")
	_application_picker.popup_centered_ratio()


func _poll_application_selection() -> void:
	var path: String = ClassDB.class_call_static(Tracker.NATIVE_CLASS, &"take_application_selection")
	if path.is_empty():
		return
	_application_poll.stop()
	if path != ".":
		_add_application(path)


func _add_application(path: String) -> void:
	var output := []
	var info := path.path_join("Contents/Info.plist")
	if path.get_extension().to_lower() != "app" or not FileAccess.file_exists(info) or (
			OS.execute("/usr/libexec/PlistBuddy", ["-c", "Print CFBundleIdentifier", info], output) != 0
			or output.is_empty()):
		_feedback("无法读取所选应用的标识。", &"ErrorLabel")
		return
	var identifier := str(output[0]).strip_edges().to_lower()
	if not Tracker.valid_bundle_id(identifier):
		_feedback("所选应用的标识无效。", &"ErrorLabel")
		return
	prefill_rule(identifier, _application_category)
	_feedback("已添加 %s", &"ActivityLabel", path.get_file().get_basename())


func prefill_rule(identifier: String, selected_category: int) -> void:
	for category in _fields:
		var kept := PackedStringArray()
		for value in _split_identifiers(_fields[category].text):
			var existing := value.strip_edges()
			if not existing.is_empty() and existing.to_lower() != identifier:
				kept.append(existing)
		if category == selected_category:
			kept.append(identifier)
		_fields[category].text = "\n".join(kept)


static func _split_identifiers(value: String) -> PackedStringArray:
	return value.replace(",", "\n").replace("，", "\n").split("\n", false)


func _grid(parent: Control) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 8)
	parent.add_child(grid)
	return grid


func _add_row(grid: GridContainer, title: String, field: Control) -> void:
	var label := Style.label(title, &"Label", 15)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(label)
	grid.add_child(field)


func _add_number(grid: GridContainer, title: String, unit: String, minimum: int, maximum: int, initial: int) -> SpinBox:
	var number := SpinBox.new()
	number.min_value = minimum
	number.max_value = maximum
	number.value = initial
	number.suffix = tr(unit)
	number.get_line_edit().add_theme_font_size_override("font_size", 14)
	number.custom_minimum_size = Vector2(140, 34)
	_add_row(grid, title, number)
	return number


func _mark_pending() -> void:
	_feedback("有尚未应用的更改", &"SecondaryLabel")


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_delay.suffix = tr("秒")
		for number in [_idle, _rest, _sleep]:
			number.suffix = tr("分钟")
		for field in _fields.values():
			field.placeholder_text = tr("应用标识符，每行一个")
		_refresh_message()


func _refresh_message() -> void:
	_status.text = tr(_message) if _message_value.is_empty() else tr(_message) % _message_value


func _feedback(message: String, label_style: StringName, value := "") -> void:
	_message = message
	_message_value = value
	_refresh_message()
	_status.theme_type_variation = label_style
	_status.visible = not message.is_empty()


func _apply() -> void:
	var next_minutes := Vector3i(_idle.value, _rest.value, _sleep.value)
	if not Tracker.valid_idle_minutes(next_minutes):
		_feedback("休息动作间隔、长休息门槛和夜间入睡时间需依次递增。", &"ErrorLabel")
		return
	var next_rules := {}
	for category in _fields:
		for item in _split_identifiers(_fields[category].text):
			var identifier := item.strip_edges().to_lower()
			if identifier.is_empty():
				continue
			if not Tracker.valid_bundle_id(identifier):
				_feedback("请填写有效的应用标识符。", &"ErrorLabel")
				return
			if next_rules.has(identifier) and next_rules[identifier] != category:
				_feedback("%s 出现在多个分类中。", &"ErrorLabel", identifier)
				return
			next_rules[identifier] = category
	rules_changed.emit(int(_delay.value), next_minutes, next_rules)
	_feedback("已应用。", &"ActivityLabel")
