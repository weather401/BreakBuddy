extends PanelContainer

const Style := preload("res://scripts/settings_theme.gd")
const Choices := preload("res://scripts/settings_choices.gd")
const TITLES := ["陪伴概览", "场景与角色", "声音", "桌面与联动", "高级设置", "使用统计", "关于摸鱼搭子"]
const ICONS := ["scene", "character", "sound", "work", "settings", "levels", "about"]
enum Page { OVERVIEW, APPEARANCE, SOUND, DESKTOP, ADVANCED, STATS, ABOUT }

signal requested(page: int)

var buttons: Array[Button] = []
var _status := Style.label("", &"ActivityLabel", 13)
var _scene := Style.label("", &"SecondaryLabel", 12)


func _init(attach_icon: Callable) -> void:
	theme_type_variation = &"SettingsSidebar"
	custom_minimum_size.x = 178
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 7)
	add_child(column)
	var mascot := Choices.preview(46)
	mascot.texture = preload("res://art/settings/pause.png")
	column.add_child(mascot)
	var title := Style.label("摸鱼搭子", &"HeadingLabel", 15)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var gap := Control.new()
	gap.custom_minimum_size.y = 10
	column.add_child(gap)
	for i in TITLES.size():
		if i == Page.DESKTOP:
			column.add_child(HSeparator.new())
		var button := Button.new()
		button.text = TITLES[i]
		button.theme_type_variation = &"SidebarButton"
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size.y = 40
		button.toggle_mode = true
		button.add_theme_constant_override("h_separation", 9)
		button.icon = attach_icon.call(ICONS[i])
		button.pressed.connect(requested.emit.bind(i))
		column.add_child(button)
		buttons.append(button)
	column.add_spacer(false)
	column.add_child(_status)
	column.add_child(_scene)


func select(page: int) -> void:
	for index in buttons.size():
		buttons[index].set_pressed_no_signal(index == page)


func describe(mode: String, scene: String, layout: String) -> void:
	_status.text = mode
	_scene.text = "%s  ·  %s" % [tr(scene), tr(layout)]
