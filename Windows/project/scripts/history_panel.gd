extends VBoxContainer
## Daily statistics: three groups by default, with the small categories of a group shown on click.

const History := preload("res://scripts/activity_history.gd")
const Categories := preload("res://scripts/activity_categories.gd")
const Style := preload("res://scripts/settings_theme.gd")
const MAX_LISTED_DAYS := 90

signal statistics_changed(enabled: bool)

const PRIVACY_HINT := "关闭后仍可联动动作，不再累计活动时长和键鼠次数。已有记录会保留。"
var _input_counts := Style.label("")
var recording := CheckButton.new()
var clear_counts: Callable
var history: History
var _day := ""
var _day_choices := OptionButton.new()
var _listed_days: Array[String] = []
var _choice_titles: Array[String] = []
var _previous := Button.new()
var _next := Button.new()
var _today_button := Button.new()
var _total := Style.label("", &"SecondaryLabel", 12)
var _expanded := {}
var _group_rows := VBoxContainer.new()
var _groups: Array[Dictionary] = []
var _status := Label.new()
var _export := FileDialog.new()
var _clear := ConfirmationDialog.new()
var _refresh_timer := Timer.new()


func _ready() -> void:
	add_theme_constant_override("separation", 10)
	recording.text = "保存本机统计"
	recording.set_pressed_no_signal(history.enabled)
	recording.toggled.connect(statistics_changed.emit)
	add_child(recording)
	var hint := Style.label(PRIVACY_HINT, &"SecondaryLabel", 12)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(hint)
	add_child(HSeparator.new())
	add_child(Style.label("今日键鼠", &"HeadingLabel", 15))
	add_child(_input_counts)
	add_child(HSeparator.new())
	_day = _today()
	var dates := HBoxContainer.new()
	dates.add_theme_constant_override("separation", 6)
	add_child(dates)
	_previous.text = "‹"
	_previous.tooltip_text = "前一天"
	_previous.pressed.connect(_step_day.bind(-1))
	dates.add_child(_previous)
	_day_choices.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_day_choices.fit_to_longest_item = false
	_day_choices.item_selected.connect(_choose_day)
	dates.add_child(_day_choices)
	_next.text = "›"
	_next.tooltip_text = "后一天"
	_next.pressed.connect(_step_day.bind(1))
	dates.add_child(_next)
	_today_button.text = "今天"
	_today_button.pressed.connect(_go_today)
	dates.add_child(_today_button)

	add_child(_total)
	_group_rows.add_theme_constant_override("separation", 8)
	add_child(_group_rows)
	for group in Categories.GROUP_TITLES.size():
		_groups.append(_build_group(group))

	var actions := HBoxContainer.new()
	var export_button := Button.new()
	export_button.text = "导出 CSV…"
	actions.add_child(export_button)
	export_button.pressed.connect(func():
		_export.title = tr("导出活动时长")
		_export.current_file = tr("摸鱼搭子_活动时长.csv")
		_export.popup_centered_ratio())
	var clear_button := Button.new()
	clear_button.text = "清空时长…"
	clear_button.pressed.connect(func():
		_clear.title = tr("清空活动记录")
		_clear.popup_centered())
	actions.add_child(clear_button)
	add_child(actions)
	if clear_counts.is_valid():
		var erase := Button.new()
		erase.text = "清空今日键鼠次数…"
		add_child(erase)
		var confirm := ConfirmationDialog.new()
		confirm.title = "清空今日键鼠次数"
		confirm.dialog_text = "删除本机保存的今日键盘和鼠标次数？活动时长会保留。"
		confirm.ok_button_text = "清空记录"
		confirm.cancel_button_text = "取消"
		add_child(confirm)
		erase.pressed.connect(func(): confirm.popup_centered())
		confirm.confirmed.connect(func():
			_status.text = "已清空今日键鼠次数" if clear_counts.call() == OK else "清空失败，已保留记录")
	add_child(_status)
	if history.read_only:
		var warning := Style.label("", &"SecondaryLabel", 12)
		warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		add_child(warning)
		_clear.confirmed.connect(func(): warning.visible = history.read_only, CONNECT_DEFERRED)
		warning.text = "历史记录无法完整读取，原文件已保留。本次新增时长仅在内存中，可导出 CSV。"
	_export.access = FileDialog.ACCESS_FILESYSTEM
	_export.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	_export.use_native_dialog = true
	_export.filters = PackedStringArray(["*.csv ; CSV"])
	_export.file_selected.connect(_export_to)
	add_child(_export)
	_clear.ok_button_text = "清空记录"
	_clear.cancel_button_text = "取消"
	_clear.title = "清空活动记录"
	_clear.dialog_text = "删除本机已经保存的全部分类时长？"
	_clear.confirmed.connect(_clear_history)
	add_child(_clear)
	# Today's figures keep moving while the tab is open.
	_refresh_timer.wait_time = 1.0
	_refresh_timer.timeout.connect(_refresh_live)
	add_child(_refresh_timer)
	_refresh_timer.start()
	refresh()


func refresh() -> void:
	if _groups.is_empty():
		return
	_rebuild_day_choices()
	var values := history.totals_for(_day)
	var seconds := Categories.group_totals(values)
	var total := 0.0
	for amount: float in seconds:
		total += amount
	_group_rows.visible = total > 0.0
	if total > 0.0:
		_total.text = tr("当天合计 %s") % Categories.duration_text(total)
	else:
		_total.text = "这一天还没有记录"
	for group in _groups.size():
		_update_group(group, seconds[group], total, values)


func _refresh_live() -> void:
	if is_visible_in_tree() and _day == _today():
		refresh()


func _today() -> String:
	return Time.get_date_string_from_system()


## Keep row controls in place as new activity seconds arrive.
func _build_group(group: int) -> Dictionary:
	var holder := VBoxContainer.new()
	holder.add_theme_constant_override("separation", 4)
	_group_rows.add_child(holder)
	var header := Button.new()
	header.toggle_mode = true
	header.custom_minimum_size.y = 36
	header.toggled.connect(_toggle_group.bind(group))
	holder.add_child(header)
	var line := HBoxContainer.new()
	line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	line.offset_left = 12
	line.offset_right = -12
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override("separation", 8)
	header.add_child(line)
	var arrow := Style.label("▸", &"SecondaryLabel", 12)
	var title := Style.label(Categories.GROUP_TITLES[group], &"HeadingLabel", 14)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var duration := Style.label("", &"Label", 13)
	var percent := Style.label("", &"SecondaryLabel", 12)
	for label: Label in [arrow, title, duration, percent]:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		line.add_child(label)
	var meter := _meter(6)
	holder.add_child(meter)
	var details := VBoxContainer.new()
	details.add_theme_constant_override("separation", 6)
	holder.add_child(details)
	var leaves := {}
	for leaf in Categories.leaves_in(group):
		var row := _leaf_row(leaf)
		details.add_child(row.control)
		leaves[leaf] = row
	var empty := _indent(Style.label("这个大类下暂无小类记录", &"SecondaryLabel", 12))
	details.add_child(empty)
	return {"header": header, "arrow": arrow, "duration": duration, "percent": percent,
		"meter": meter, "details": details, "leaves": leaves, "empty": empty}


func _update_group(group: int, seconds: float, total: float, values: Array) -> void:
	var parts: Dictionary = _groups[group]
	var open: bool = _expanded.get(group, false)
	var share := seconds / total if total > 0.0 else 0.0
	var header: Button = parts.header
	header.set_pressed_no_signal(open)
	header.tooltip_text = "点击收起小类" if open else "点击查看小类"
	parts.arrow.text = "▾" if open else "▸"
	parts.duration.text = Categories.duration_text(seconds)
	parts.percent.text = "%d%%" % roundi(share * 100.0)
	parts.meter.value = share
	parts.details.visible = open
	if not open:
		return
	var has_leaves := false
	for leaf: int in parts.leaves:
		var row: Dictionary = parts.leaves[leaf]
		var amount: float = values[leaf]
		row.control.visible = amount > 0.0
		if amount <= 0.0:
			continue
		has_leaves = true
		var leaf_share := amount / seconds
		row.duration.text = Categories.duration_text(amount)
		row.percent.text = tr("占大类 %d%%") % roundi(leaf_share * 100.0)
		row.meter.value = leaf_share
	parts.empty.visible = not has_leaves


func _leaf_row(leaf: int) -> Dictionary:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 8)
	var name_label := Style.label(Categories.LEAF_TITLES[leaf], &"Label", 12)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(name_label)
	var duration := Style.label("", &"Label", 12)
	var percent := Style.label("", &"SecondaryLabel", 12)
	line.add_child(duration)
	line.add_child(percent)
	box.add_child(line)
	var meter := _meter(4)
	box.add_child(meter)
	return {"control": _indent(box), "duration": duration, "percent": percent, "meter": meter}


func _indent(content: Control) -> MarginContainer:
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 4)
	margin.add_child(content)
	return margin


func _meter(height: int) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = 1.0
	bar.custom_minimum_size.y = height
	return bar


func _toggle_group(open: bool, group: int) -> void:
	_expanded[group] = open
	refresh()


func _rebuild_day_choices() -> void:
	var today := _today()
	var recorded := history.days()
	_listed_days.clear()
	for day in [today, _day]:
		if day not in _listed_days:
			_listed_days.append(day)
	for index in range(recorded.size() - 1, -1, -1):
		if recorded[index] not in _listed_days and _listed_days.size() < MAX_LISTED_DAYS:
			_listed_days.append(recorded[index])
	_listed_days.sort()
	_listed_days.reverse()
	var titles: Array[String] = []
	for day in _listed_days:
		var date := Categories.day_title(day)
		titles.append(tr("%s（今天）") % date if day == today else date)
	# The live refresh runs every second; rebuilding an unchanged list would close an open dropdown.
	if titles != _choice_titles:
		_choice_titles = titles
		_day_choices.clear()
		for title in titles:
			_day_choices.add_item(title)
	_day_choices.select(_listed_days.find(_day))
	var earliest: String = _listed_days.back()
	_previous.disabled = _day <= earliest
	_next.disabled = _day >= today
	_today_button.disabled = _day == today


func _choose_day(index: int) -> void:
	if index >= 0 and index < _listed_days.size():
		_day = _listed_days[index]
		refresh()


func _step_day(offset: int) -> void:
	var next := Categories.shift_day(_day, offset)
	if next > _today():
		return
	_day = next
	refresh()


func _go_today() -> void:
	_day = _today()
	refresh()


func _export_to(path: String) -> void:
	var result := history.export_csv(path)
	_status.text = "已导出活动时长" if result == OK else "导出失败"


func _clear_history() -> void:
	var result := history.clear()
	_status.text = "已清空记录" if result == OK else "清空失败，已保留记录"
	refresh()


func refresh_input_counts(total: Vector2i, available: bool, recording := true) -> void:
	if not recording:
		_input_counts.text = tr("已关闭统计")
		return
	_input_counts.text = tr("键盘 %d 次    ·    鼠标 %d 次") % [total.x, total.y] if available else tr("当前环境不可用")
