extends PanelContainer

signal scene_requested
signal character_requested
signal layout_requested
signal mode_requested
signal activity_requested
signal weather_requested
signal pet_requested
signal mute_requested

const Style := preload("res://scripts/settings_theme.gd")
const BUTTON_GAP := 5
const BUTTON_SIZE := Vector2(36, 36)
const ICON_SIZE := 24
const ICON_RASTER_SCALE := 2.0
const TOOLBAR_PATHS := {
	"mode": "M4 8h16l-4-4M20 16H4l4 4",
	"manual": "M8 12V5a1.5 1.5 0 0 1 3 0v6h6a2 2 0 0 1 2 2v2c0 4-2 6-6 6h-1c-2 0-3.5-1-5-3l-3-4a1.5 1.5 0 0 1 2.2-2L8 14Z",
	"activity": "M6.5 4.5v15L19 12Z",
	"weather": "M12 2v2m0 16v2M2 12h2m16 0h2M5 5l1.5 1.5m11 11L19 19M5 19l1.5-1.5m11-11L19 5M12 7a5 5 0 1 0 0 10 5 5 0 1 0 0-10Z",
	"scene": "M2 11l10-8 10 8M5 9v12h14V9M10 21v-6h4v6",
	"character": "M12 4a4 4 0 1 0 0 8 4 4 0 1 0 0-8ZM4 20v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1",
	"pet": "M7 16c0-2 3-4.5 5-4.5s5 2.5 5 4.5a2.8 2.8 0 0 1-2.8 2.8c-.9 0-1.3-.5-2.2-.5s-1.3.5-2.2.5A2.8 2.8 0 0 1 7 16Z",
	"layout": "M4 9h5V4m6 0v5h5M4 15h5v5m6 0v-5h5",
	"full": "M4 9V4h5m6 0h5v5M4 15v5h5m6 0h5v-5",
	"sound": "M3 10h4l5-4v12l-5-4H3zm13-1c2 1.5 2 4.5 0 6m3-8c3 2 3 8 0 10",
	"muted": "M3 10h4l5-4v12l-5-4H3z",
}
const RAIN_CLOUD := "M4 9h10a2.5 2.5 0 1 0-.8-5 4 4 0 0 0-7 1A2 2 0 1 0 4 9Z"
const ICON_PATHS := {
	"no_pet": "M9 2a7 7 0 1 0 0 14A7 7 0 0 0 9 2ZM4 4l10 10",
	"break": "M2 6h10v5a4 4 0 0 1-4 4H6a4 4 0 0 1-4-4ZM12 7h2a2 2 0 0 1 0 4h-2M5 2v2m4-2v2",
	"shrink": "M2 7h5V2m4 0v5h5M2 11h5v5m4 0v-5h5",
	"expand": "M2 7V2h5m4 0h5v5M2 11v5h5m4 0h5v-5",

	"tree": "M9 1 4 7h2l-4 6h14l-4-6h2ZM9 13v4",
	"scene": "M2 8 9 2l7 6v7a1 1 0 0 1-1 1H3a1 1 0 0 1-1-1Zm5 8v-5h4v5",
	"character": "M6 3a2.5 2.5 0 1 0 0 5 2.5 2.5 0 0 0 0-5ZM1.5 15v-1.5A3.5 3.5 0 0 1 5 10h2a3.5 3.5 0 0 1 3.5 3.5V15Zm10-9H17m-2-2 2 2-2 2m2 3h-5.5m2 2-2-2 2-2",
	"layout": "M2 4h14v10H2zM2 10h14",
	"activity": "M7 5h8M7 9h8M7 13h8M3 5h.1M3 9h.1M3 13h.1",
	"weather": "M5 14h8a3 3 0 0 0 .1-6A4 4 0 0 0 5.6 7a3.5 3.5 0 1 0-.6 7Z",
	"pet": "M5 11c0-1.5 2.4-3.5 4-3.5s4 2 4 3.5c0 1.3-1.1 2.4-2.4 2.4-.6 0-1-.4-1.6-.4s-1 .4-1.6.4C6.1 13.4 5 12.3 5 11ZM4 7h.1M7 4h.1M11 4h.1M14 7h.1",
	"sound": "M3 7h3l4-3v10l-4-3H3zM13 7c1 1 1 3 0 4m2-6c2 2 2 6 0 8",
	"muted": "M3 7h3l4-3v10l-4-3H3zM13 7l4 4m0-4-4 4",
	"mode": "M2 6h11m-3-3 3 3-3 3m6 3H5m3-3-3 3 3 3",
	"manual": "M3 12 12 3l3 3-9 9H3zm7-7 3 3",
	"work": "M2 4h14v9H2zm5 12h4m-2-3v3",
	"video": "M2 4h14v10H2zm5 3 4 2-4 2z",
	"game": "M5 6h8l3 6-2 1-3-2H7l-3 2-2-1zm0 2v3M3.5 9.5h3M12 9h.1m2 1h.1",
	"read": "M2 5h5l2 2 2-2h5v9h-5l-2 2-2-2H2zm7 2v9",
	"rest": "M2 5v9m0-3h14v3m-11-3V7h4v4m0-2h5l2 2",
	"window": "M3 3h12v12H3zm6 0v12M3 9h12",
	"sleep": "M13 12A6 6 0 0 1 6 4a6 6 0 1 0 7 8Z",
	"leave": "M5 3h7v12H5zm5 6h.1m5-2 2 2-2 2",
	"music": "M7 13V5l7-2v9M7 13c0 2-5 3-5 1s5-3 5-1zm7-1c0 2-5 3-5 1s5-3 5-1z",
	"phone": "M6 2h6v14H6zm2 11h2",
	"sun": "M9 1v2m0 12v2M1 9h2m12 0h2M3.3 3.3l1.5 1.5m8.4 8.4 1.5 1.5m0-11.4-1.5 1.5m-8.4 8.4-1.5 1.5M9 5a4 4 0 1 0 0 8 4 4 0 0 0 0-8Z",
	"partly": "M5 1v2M1 5h2m2 3a3 3 0 1 1 3-4m-3 11h9a3 3 0 1 0-.5-6 4 4 0 0 0-7.2 1A2.5 2.5 0 1 0 5 15Z",
	"fog": "M3 5h11M1 9h16M3 13h11",
	"light_rain": RAIN_CLOUD + "M9 12.5h.1",
	"moderate_rain": RAIN_CLOUD + "M7 12 6 14m5-2-1 2",
	"heavy_rain": RAIN_CLOUD + "M5.5 11.7 3.7 16m6-4.3L7.9 16m6-4.3L12.1 16",
	"sleet": "M4 9h10a2.5 2.5 0 1 0-.8-5 4 4 0 0 0-7 1A2 2 0 1 0 4 9Zm2 3-1 2m5-2v3m-1.5-1.5h3m3-1.5-1 2",
	"snow": "M9 2v14M3 5l12 8M3 13l12-8M7 3l2 2 2-2M7 15l2-2 2 2",
	"thunder": "M4 9h10a2.5 2.5 0 1 0-.8-5 4 4 0 0 0-7 1A2 2 0 1 0 4 9Zm6 0-3 4h4l-3 4",
	"off": "M9 2v7M5 4a6 6 0 1 0 8 0",
	"release": "M3 3h5l7.2 7.2a1 1 0 0 1 0 1.4l-3.6 3.6a1 1 0 0 1-1.4 0L3 8Zm2.5 2.6h.1",
	"location": "M9 16s5-4.5 5-9a5 5 0 0 0-10 0c0 4.5 5 9 5 9Zm0-11a2 2 0 1 0 0 4 2 2 0 0 0 0-4Z",
	"visibility": "M1 9s3-5 8-5 8 5 8 5-3 5-8 5-8-5-8-5Zm8-2a2 2 0 1 0 0 4 2 2 0 0 0 0-4Z",
	"lock": "M4 8h10v8H4zM6 8V5a3 3 0 1 1 6 0v3m-3 3v2",
	"pin": "M6 3h6m-5 0v5l-3 3h10l-3-3V3m-2 8v5",
	"cursor": "M4 2v12l3-3 3 5 2-1-3-5 5-1Z",
	"settings": "M2 5h14M2 9h14M2 13h14M6 3v4m6 0v4m-5 0v4",
	"language": "M9 2a7 7 0 1 0 0 14A7 7 0 0 0 9 2ZM3.5 9h11M9 2c1.8 2.4 1.8 11.2 0 14m0-14C7.2 4.4 7.2 13.2 9 16",
	"size": "M3 7V3h4m8 0h4v4m0 8v4h-4m-8 0H3v-4M7 7l4 4m0-4v4H7m8-4-4 4m4 0h-4V7M7 15l4-4m-4 0h4v4m4 0-4-4m0 4v-4h4",
	"login": "M10 2h4v14h-4M8 9H2m4-3L3 9l3 3",
	"keyboard": "M2 5h14v9H2zm2 3h.1m3 0h.1m3 0h.1m3 0h.1M5 11h8",
	"about": "M9 2a7 7 0 1 0 0 14A7 7 0 0 0 9 2ZM9 8.5v4M9 5.5v.2",
	"levels": "M4 13V5m5 8V3m5 10V7",
}

var _layout: Button
var _mode: Button
var _activity: Button
var _character: Button
var _pet: Button
var _sound: Button
var _icons: Dictionary[String, Texture2D] = {}
var _dark := -1


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", BUTTON_GAP)
	row.sort_children.connect(queue_redraw)
	add_child(row)
	_mode = _add_button(row, "mode", "", mode_requested.emit)
	_mode.toggle_mode = true
	_activity = _add_button(row, "activity", "", activity_requested.emit)
	_add_button(row, "weather", "切换窗外天气", weather_requested.emit)
	_add_button(row, "scene", "切换场景", scene_requested.emit)
	_character = _add_button(row, "character", "", character_requested.emit)
	_pet = _add_button(row, "pet", "切换宠物", pet_requested.emit)
	_layout = _add_button(row, "layout", "", layout_requested.emit)
	_sound = _add_button(row, "sound", "", mute_requested.emit)
	_sound.toggle_mode = true


func _draw() -> void:
	if _dark < 0:
		return
	var edge: Color = Style.shortcut_palette(bool(_dark)).border
	for button: Button in [shortcut_button(&"scene"), _layout]:
		var x: float = get_child(0).position.x + button.position.x - BUTTON_GAP * 0.5
		draw_line(Vector2(x, 13), Vector2(x, size.y - 13), edge, 1.0)


func _add_button(row: HBoxContainer, icon_name: String, hint: String, action: Callable) -> Button:
	var button := Button.new()
	button.name = icon_name
	button.set_meta(&"hover_title", hint)
	button.focus_mode = Control.FOCUS_NONE
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.expand_icon = true
	button.add_theme_constant_override(&"icon_max_width", ICON_SIZE)
	button.custom_minimum_size = BUTTON_SIZE
	button.pressed.connect(action)
	row.add_child(button)
	return button


func sync(dark: bool, mini: bool, pet_available: bool, sound: bool, following: bool, can_follow: bool,
		is_girl: bool) -> void:
	if _dark != int(dark):
		_dark = int(dark)
		queue_redraw()
		theme = Style.scene_toolbar(dark)
	if not _icons.has("mode"):
		for name: String in TOOLBAR_PATHS:
			_icons[name] = _make_toolbar_icon(name)
		for button: Button in get_child(0).get_children():
			button.icon = _icons[String(button.name)]
	following = following and can_follow
	_mode.icon = _icons["mode" if following else "manual"]
	_mode.set_meta(&"hover_title", "切换到手动" if following else "按当前应用切换动作")
	_mode.disabled = not can_follow
	_mode.set_pressed_no_signal(not following)
	_activity.set_meta(&"hover_title", "选择动作（切换为手动）" if following else "选择动作")
	_character.set_meta(&"hover_title", "切换到男孩" if is_girl else "切换到女孩")
	_layout.icon = _icons["full" if mini else "layout"]
	_layout.set_meta(&"hover_title", "切换到完整布局" if mini else "切换到迷你布局")
	shortcut_button(&"scene").set_meta(&"hover_title", "切换到办公室" if pet_available else "切换到小屋")
	_pet.visible = pet_available
	_sound.set_pressed_no_signal(not sound)
	_sound.icon = _icons["sound" if sound else "muted"]
	_sound.set_meta(&"hover_title", "静音" if sound else "取消静音")


func button_at(at: Vector2) -> Button:
	for button: Button in get_child(0).get_children():
		if button.visible and button_bounds(button).has_point(at):
			return button
	return null


func fit(available_width: int, density: float) -> Vector2i:
	reset_size()
	var factor := minf(density, available_width / maxf(1.0, size.x))
	scale = Vector2.ONE * maxf(0.25, factor)
	return Vector2i((size * scale).ceil())


func sidebar_icon(name: String) -> Texture2D:
	return _make_icon(name, "#ffffff", 1.0)


func popup_icon(name: String, density: float) -> Texture2D:
	var key := "popup/%s/%s" % [name, density]
	if not _icons.has(key):
		_icons[key] = _make_icon(name, "#ffffff", density * (16.0 / 18.0))
	return _icons[key]


func menu_icon(name: String, dark: bool, density: float) -> Texture2D:
	var key := "%s/%d/%s" % [name, int(dark), density]
	if not _icons.has(key):
		_icons[key] = _make_icon(name, "#" + Style.DARK_INK.to_html(false) if dark else "#344d41", density * (16.0 / 18.0))
	return _icons[key]


func shortcut_button(name: StringName) -> Button:
	return get_child(0).get_node(NodePath(name))


static func button_bounds(button: Button) -> Rect2:
	return button.get_global_transform() * Rect2(Vector2.ZERO, button.size)


static func _make_toolbar_icon(name: String) -> Texture2D:
	var detail := ""
	if name == "pet":
		detail = '<path d="M4 10h.1m4.8-4h.1m6 0h.1m4.8 4h.1" stroke-width="3.5"/>'
	elif name == "muted":
		detail = '<path d="m16 10 5 5m0-5-5 5"/>'
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24"><g fill="none" stroke="white" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="%s"/>%s</g></svg>'
	var icon := Image.new()
	icon.load_svg_from_string(svg % [TOOLBAR_PATHS[name], detail], ICON_RASTER_SCALE)
	return ImageTexture.create_from_image(icon)


static func _make_icon(name: String, ink: String, density: float, stroke := 1.5) -> Texture2D:
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 18 18"><path d="%s" fill="none" stroke="%s" stroke-width="%s" stroke-linecap="round" stroke-linejoin="round"/></svg>'
	var icon := Image.new()
	icon.load_svg_from_string(svg % [ICON_PATHS[name], ink, stroke], density)
	return ImageTexture.create_from_image(icon)
