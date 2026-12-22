extends VBoxContainer

signal stats_requested
signal rule_requested
signal resume_requested
signal follow_test_requested
signal follow_test_rule_requested

const Style := preload("res://scripts/settings_theme.gd")
const Choices := preload("res://scripts/settings_choices.gd")
const Atmosphere := preload("res://scripts/room_atmosphere.gd")
const Resident := preload("res://scripts/resident_art.gd")
const METRIC_NAMES := ["心情", "精力", "专注"]

class SegmentMeter extends Control:
	const SEGMENTS := 10
	var value := 0:
		set(amount):
			value = clampi(amount, 0, 100)
			queue_redraw()

	func _draw() -> void:
		var meter_type := theme_type_variation
		var track := get_theme_color(&"track", meter_type)
		var fill := get_theme_color(&"fill", meter_type)
		var border := get_theme_color(&"edge", meter_type)
		draw_rect(Rect2(Vector2.ZERO, size), border, false, 1)
		var width := maxf(0.0, size.x - 4)
		var step := (width + 2.0) / SEGMENTS
		var amount := value / 100.0 * SEGMENTS
		for index in SEGMENTS:
			var left := 2.0 + roundf(index * step)
			var right := 2.0 + roundf((index + 1) * step) - 2.0
			var segment := Rect2(left, 2, maxf(0.0, right - left), maxf(0.0, size.y - 4))
			draw_rect(segment, track)
			segment.size.x = roundf(segment.size.x * clampf(amount - index, 0.0, 1.0))
			if segment.has_area():
				draw_rect(segment, fill)

	func _notification(what: int) -> void:
		if what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_RESIZED:
			queue_redraw()

var _portrait := TextureRect.new()
var _scene := Choices.preview(142)
var _greeting := Style.label("", &"HeadingLabel", 17)
var _location := Style.label("", &"ActivityLabel", 13)
var _mood: Label
var _bars: Array[SegmentMeter] = []
var _values: Array[Label] = []
var _activity := Style.label("", &"HeadingLabel", 15)
var _mode := Style.label("", &"SecondaryLabel", 12)
var _tracking_summary := Style.label("")
var _tracking_hint := Style.label("", &"SecondaryLabel", 12)
var _rule_button := Button.new()
var _resume_button := Button.new()
var _follow_test_button := Button.new()
var _follow_test_result := Style.label("", &"SecondaryLabel", 12)
var _follow_test_rule_button := Button.new()
var _recent := VBoxContainer.new()
var _settings_icons: Array[TextureRect] = []
var _events: Array[Dictionary] = []


func _ready() -> void:
	add_theme_constant_override("separation", 12)
	var header := HBoxContainer.new()
	_greeting.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_greeting)
	header.add_child(_location)
	add_child(header)
	add_child(_scene)
	var card := PanelContainer.new()
	card.theme_type_variation = &"OverviewCard"
	add_child(card)
	var status_row := HBoxContainer.new()
	status_row.add_theme_constant_override("separation", 12)
	card.add_child(status_row)
	var avatar := PanelContainer.new()
	avatar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	avatar.theme_type_variation = &"AvatarFrame"
	status_row.add_child(avatar)
	status_row.add_child(VSeparator.new())
	_portrait.custom_minimum_size = Vector2(52, 52)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	avatar.add_child(_portrait)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	content.add_theme_constant_override("separation", 9)
	status_row.add_child(content)
	var profile := HBoxContainer.new()
	profile.add_theme_constant_override("separation", 8)
	content.add_child(profile)
	_activity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_activity.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_activity.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	profile.add_child(_activity)
	_mode.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	profile.add_child(_mode)

	var metrics := HBoxContainer.new()
	metrics.add_theme_constant_override("separation", 10)
	content.add_child(metrics)
	for index in METRIC_NAMES.size():
		var metric := _add_metric(metrics, index)
		if index == 0:
			_mood = metric

	var tracking_card := PanelContainer.new()
	tracking_card.theme_type_variation = &"SettingsCard"
	add_child(tracking_card)
	var tracking := VBoxContainer.new()
	tracking.add_theme_constant_override("separation", 5)
	tracking_card.add_child(tracking)
	tracking.add_child(_heading("按当前应用切换动作", "mode"))
	for label in [_tracking_summary, _tracking_hint]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tracking.add_child(label)
	var actions := HFlowContainer.new()
	actions.add_theme_constant_override("h_separation", 8)
	actions.add_theme_constant_override("v_separation", 5)
	tracking.add_child(actions)
	_rule_button.pressed.connect(rule_requested.emit)
	actions.add_child(_rule_button)
	_resume_button.text = "开启自动切换"
	_resume_button.pressed.connect(resume_requested.emit)
	actions.add_child(_resume_button)
	_follow_test_button.text = "测试识别"
	_follow_test_button.pressed.connect(follow_test_requested.emit)
	actions.add_child(_follow_test_button)
	_follow_test_result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tracking.add_child(_follow_test_result)
	_follow_test_rule_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_follow_test_rule_button.pressed.connect(follow_test_rule_requested.emit)
	tracking.add_child(_follow_test_rule_button)

	var today_card := PanelContainer.new()
	today_card.theme_type_variation = &"SettingsCard"
	add_child(today_card)
	var today := VBoxContainer.new()
	today.add_theme_constant_override("separation", 8)
	today_card.add_child(today)
	var input_row := HBoxContainer.new()
	today.add_child(input_row)
	var recent_title := _heading("最近动作", "activity")
	recent_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	input_row.add_child(recent_title)
	var stats := Button.new()
	stats.text = "使用统计  ›"
	stats.pressed.connect(stats_requested.emit)
	input_row.add_child(stats)
	today.add_child(HSeparator.new())
	today.add_child(_recent)
	_recent.add_theme_constant_override("separation", 5)


func _add_metric(parent: HBoxContainer, index: int) -> Label:
	var group := VBoxContainer.new()
	group.add_theme_constant_override("separation", 3)
	group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(group)
	var heading := HBoxContainer.new()
	group.add_child(heading)
	var title := Style.label(METRIC_NAMES[index], &"Label", 12)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	heading.add_child(title)
	var value := Style.label("", Style.METRIC_LABELS[index], 12)
	heading.add_child(value)
	_values.append(value)

	var bar := SegmentMeter.new()
	bar.custom_minimum_size.y = 11
	bar.theme_type_variation = Style.METRIC_STYLES[index]
	bar.tooltip_text = METRIC_NAMES[index]
	group.add_child(bar)
	_bars.append(bar)
	return title


func _heading(title: String, icon_name: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(18, 18)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.set_meta(&"settings_icon", icon_name)
	_settings_icons.append(icon)
	row.add_child(icon)
	var label := Style.label(title, &"HeadingLabel", 15)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(label)
	return row


func bind_settings_icons(attach: Callable) -> void:
	if is_node_ready():
		_bind_settings_icons(attach)
	else:
		ready.connect(_bind_settings_icons.bind(attach), CONNECT_ONE_SHOT)


func _bind_settings_icons(attach: Callable) -> void:
	for icon in _settings_icons:
		attach.call(icon, str(icon.get_meta(&"settings_icon")))


func set_character(character: Resident.Character) -> void:
	_portrait.texture = Choices.portrait(character)


func clear_scene() -> void:
	_scene.texture = null


func show_scene(picture: Texture2D, title: String, period: int) -> void:
	_scene.texture = picture
	_greeting.text = ["早安，慢慢醒来", "你好，今天也一起加油", "傍晚好，伸个懒腰吧", "晚上好，今天辛苦了", "夜深了，记得休息"][period]
	_location.text = "%s  ·  %s" % [tr(title), tr(Atmosphere.TITLES[period + 1])]


func refresh(stats: Vector3i, mood_label: String, action: String, mode: String,
		events: Array[Dictionary]) -> void:
	_mood.tooltip_text = tr("状态 · %s") % tr(mood_label)
	_bars[0].tooltip_text = _mood.tooltip_text
	for index in _bars.size():
		_bars[index].value = stats[index]
		_values[index].text = "%d%%" % stats[index]
	_activity.text = tr("正在%s") % tr(action)
	_activity.tooltip_text = _activity.text
	_mode.text = mode
	refresh_events(events)


func refresh_tracking(summary: String, reason: String, rule_label: String) -> void:
	_tracking_summary.text = summary
	_tracking_summary.visible = not summary.is_empty()
	_tracking_hint.text = reason
	_tracking_hint.visible = not reason.is_empty()
	_rule_button.text = rule_label
	_rule_button.visible = not rule_label.is_empty()


func refresh_follow_controls(supported: bool, can_resume: bool, testing: bool, result: String, rule_label: String) -> void:
	_resume_button.visible = can_resume
	_follow_test_button.visible = supported
	_follow_test_button.disabled = testing
	_follow_test_result.text = result
	_follow_test_result.visible = not result.is_empty()
	_follow_test_rule_button.text = rule_label
	_follow_test_rule_button.visible = not rule_label.is_empty()


func refresh_events(events: Array[Dictionary]) -> void:
	if events == _events and _recent.get_child_count() > 0:
		return
	_events = events
	for child in _recent.get_children():
		_recent.remove_child(child)
		child.queue_free()
	if events.is_empty():
		_recent.add_child(Style.label("今天还没有动作记录", &"SecondaryLabel"))
	for index in range(events.size() - 1, -1, -1):
		var event := events[index]
		var row := HBoxContainer.new()
		_recent.add_child(row)
		var title := Style.label(event.title)
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(title)
		var minute: int = event.minute
		row.add_child(Style.label("%02d:%02d" % [minute / 60, minute % 60], &"SecondaryLabel", 12))
		if index > 0:
			_recent.add_child(HSeparator.new())
