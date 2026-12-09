extends RefCounted
## Light and dark palettes for the settings window and its controls.

enum Appearance { SYSTEM, LIGHT, DARK }
const APPEARANCE_TITLES := ["跟随系统", "浅色", "深色"]
const METRIC_STYLES := [&"MoodMeter", &"EnergyMeter", &"FocusMeter"]
const METRIC_LABELS := [&"MoodValue", &"EnergyValue", &"FocusValue"]
const BUTTON_TEXT_STATES := [
	"font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color",
]
const SWITCH_WIDTH := 48
const SWITCH_HEIGHT := 28
const FONT_NAMES := ["PingFang SC", "Hiragino Sans GB", "Helvetica Neue"]

static var _regular_font: SystemFont
static var _heading_font: FontVariation
static var _font_language := ""


static func _text_font() -> Font:
	if DisplayServer.get_name() == "headless":
		return null
	var language := TranslationServer.get_locale().get_slice("_", 0)
	if _regular_font == null or language != _font_language:
		_font_language = language
		_regular_font = SystemFont.new()
		_regular_font.font_names = PackedStringArray(FONT_NAMES if language == "zh" else ["Helvetica Neue"])
		_heading_font = null
	return _regular_font


static func _scene_palette(dark: bool) -> Dictionary:
	return {
		"panel": Color("#354252") if dark else Color("#ede5d5"),
		"border": Color("#8192a2") if dark else Color("#827966"),
		"ink": Color("#eef3f6") if dark else Color("#373833"),
		"muted": Color("#bdcad4") if dark else Color("#605947"),
		"hover": Color("#546c78") if dark else Color("#d7dcc2"),
		"selected": Color("#486570") if dark else Color("#c9d2ad"),
		"selected_edge": Color("#82a3aa") if dark else Color("#898f71"),
	}


static func make(dark: bool) -> Theme:
	var result := Theme.new()
	result.default_font_size = 13
	result.default_font = _text_font()
	if result.default_font != null and _heading_font == null:
		# Use the same face data for headings. The macOS Chinese font is a large collection.
		_heading_font = FontVariation.new()
		_heading_font.base_font = result.default_font
		_heading_font.variation_embolden = 0.35
	var palette := _scene_palette(dark)
	var surface := Color("#26313e") if dark else Color("#f8f4ea")
	var panel: Color = palette.panel
	var field := Color("#2b3847") if dark else Color("#f8f4e9")
	var border: Color = palette.border.darkened(0.36) if dark else palette.border.lightened(0.60)
	var ink: Color = palette.ink
	var muted: Color = palette.muted
	var accent := Color("#b6d9de") if dark else Color("#415838")
	var selected: Color = palette.selected
	var hover: Color = palette.hover
	var pressed_border: Color = palette.selected_edge
	var overview := Color("#242f3b") if dark else Color("#eee7d9")
	var overview_border := Color("#6c7885") if dark else Color("#a09684")
	var avatar := Color("#354454") if dark else Color("#e7deca")
	var focus := _focus(accent)

	result.set_stylebox("panel", "PanelContainer", _box(surface, surface, 0))
	result.set_type_variation("SettingsCard", "PanelContainer")
	result.set_stylebox("panel", "SettingsCard", _box(panel, border, 7 if dark else 5, 14, 11))
	result.set_type_variation("OverviewCard", "PanelContainer")
	var status_box := _box(overview, overview_border, 5, 12, 10)
	status_box.border_width_bottom = 2
	result.set_stylebox("panel", "OverviewCard", status_box)
	result.set_type_variation("AvatarFrame", "PanelContainer")
	result.set_stylebox("panel", "AvatarFrame", _box(avatar, overview_border, 3, 4, 4))
	var divider := StyleBoxLine.new()
	divider.color = Color(border, 0.66)
	result.set_stylebox("separator", "HSeparator", divider)
	var vertical_divider := StyleBoxLine.new()
	vertical_divider.vertical = true
	vertical_divider.color = overview_border
	result.set_stylebox("separator", "VSeparator", vertical_divider)
	result.set_constant("separation", "HSeparator", 1)
	result.set_stylebox("panel", "TabContainer", _box(surface, surface, 0, 0, 10))
	result.set_stylebox("tab_selected", "TabContainer", _box(selected, pressed_border, 6, 21, 8))
	result.set_stylebox("tab_unselected", "TabContainer", _box(surface, surface, 6, 21, 8))
	result.set_stylebox("tab_hovered", "TabContainer", _box(hover, hover, 6, 21, 8))
	result.set_color("font_selected_color", "TabContainer", accent)
	result.set_color("font_unselected_color", "TabContainer", muted)
	result.set_color("font_hovered_color", "TabContainer", ink)
	result.set_constant("side_margin", "TabContainer", 0)
	result.set_color("font_color", "Label", ink)
	result.set_type_variation("SecondaryLabel", "Label")
	result.set_color("font_color", "SecondaryLabel", muted)
	result.set_type_variation("HeadingLabel", "Label")
	result.set_type_variation("ActivityLabel", "Label")
	if _heading_font != null:
		result.set_font("font", "HeadingLabel", _heading_font)
		result.set_font("font", "ActivityLabel", _heading_font)
	result.set_color("font_color", "ActivityLabel", accent)
	result.set_type_variation("ErrorLabel", "Label")
	result.set_color("font_color", "ErrorLabel", Color("#ffabb6") if dark else Color("#a52644"))
	var fills := [Color("#aed1a1"), Color("#dec492"), Color("#a2c9e2")] if dark else [
		Color("#5a7955"), Color("#9a713a"), Color("#507897")]
	var values := fills if dark else [Color("#3d5d37"), Color("#785422"), Color("#3b607c")]
	var track := Color("#3f4b5b") if dark else Color("#d9d1bf")
	for index in METRIC_STYLES.size():
		var fill: Color = fills[index]
		result.set_type_variation(METRIC_STYLES[index], "Control")
		result.set_color("track", METRIC_STYLES[index], track)
		result.set_color("fill", METRIC_STYLES[index], fill)
		result.set_color("edge", METRIC_STYLES[index], overview_border)
		result.set_type_variation(METRIC_LABELS[index], "Label")
		result.set_color("font_color", METRIC_LABELS[index], values[index])
	result.set_stylebox("background", "ProgressBar", _box(field, field, 3))
	result.set_stylebox("fill", "ProgressBar", _box(accent, accent, 3))

	for component in ["Button", "OptionButton"]:
		result.set_stylebox("normal", component, _box(field, border, 8, 10, 5))
		result.set_stylebox("hover", component, _box(hover, border, 8, 10, 5))
		result.set_stylebox("pressed", component, _box(selected, pressed_border, 8, 10, 5))
		result.set_stylebox("hover_pressed", component, _box(selected, pressed_border, 8, 10, 5))
		result.set_stylebox("disabled", component, _box(panel, border, 8, 10, 5))
		result.set_stylebox("focus", component, focus)
		for state in BUTTON_TEXT_STATES:
			result.set_color(state, component, ink)
		result.set_color("font_disabled_color", component, muted)
	result.set_constant("arrow_margin", "OptionButton", 9)
	result.set_type_variation("PrimaryButton", "Button")
	result.set_stylebox("normal", "PrimaryButton", _box(selected, pressed_border, 6, 12, 6))
	result.set_stylebox("hover", "PrimaryButton", _box(hover, pressed_border, 6, 12, 6))
	result.set_stylebox("pressed", "PrimaryButton", _box(selected.darkened(0.08), pressed_border, 6, 12, 6))

	result.set_stylebox("normal", "LineEdit", _box(field, border, 8, 9, 5))
	result.set_stylebox("focus", "LineEdit", focus)
	result.set_color("font_color", "LineEdit", ink)
	result.set_stylebox("normal", "TextEdit", _box(field, border, 8, 10, 6))
	result.set_stylebox("focus", "TextEdit", focus)
	result.set_color("font_color", "TextEdit", ink)
	result.set_color("font_placeholder_color", "TextEdit", muted)
	result.set_color("caret_color", "TextEdit", ink)
	result.set_color("font_selected_color", "LineEdit", ink)
	result.set_color("font_uneditable_color", "LineEdit", muted)
	result.set_color("font_placeholder_color", "LineEdit", muted)
	result.set_color("caret_color", "LineEdit", accent)
	result.set_color("selection_color", "LineEdit", selected)
	result.set_stylebox("panel", "PopupMenu", _box(panel, border, 8, 6, 5))
	result.set_stylebox("hover", "PopupMenu", _box(selected, selected, 5, 6, 5))
	result.set_color("font_color", "PopupMenu", ink)
	result.set_color("font_disabled_color", "PopupMenu", muted)
	result.set_color("font_separator_color", "PopupMenu", accent)
	_menu_marks(result, accent, muted, 1.0)
	var menu_divider := StyleBoxLine.new()
	menu_divider.color = border
	for style in ["labeled_separator_left", "labeled_separator_right"]:
		result.set_stylebox(style, "PopupMenu", menu_divider)
	result.set_icon("arrow", "OptionButton", _chevron_icon(muted, false))
	for state in ["up", "up_hover", "up_pressed", "up_disabled"]:
		result.set_icon(state, "SpinBox", _chevron_icon(muted, true))
	for state in ["down", "down_hover", "down_pressed", "down_disabled"]:
		result.set_icon(state, "SpinBox", _chevron_icon(muted, false))
	result.set_color("font_hover_color", "PopupMenu", ink)
	result.set_color("font_color", "LinkButton", accent)
	result.set_color("font_hover_color", "LinkButton", ink)
	result.set_color("font_pressed_color", "LinkButton", ink)
	result.set_color("font_focus_color", "LinkButton", ink)
	for state in BUTTON_TEXT_STATES:
		result.set_color(state, "CheckButton", ink)
	result.set_color("font_disabled_color", "CheckButton", muted)
	var switch_row := StyleBoxEmpty.new()
	switch_row.content_margin_top = 6
	switch_row.content_margin_bottom = 6
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		result.set_stylebox(state, "CheckButton", switch_row)
	result.set_stylebox("focus", "CheckButton", focus)
	# Keep switches at the drawn SVG size; Button.icon_max_width also clamps CheckButton's track.
	result.set_constant("icon_max_width", "CheckButton", SWITCH_WIDTH)
	result.set_stylebox("panel", "AcceptDialog", _box(field, border, 9, 14, 12))
	result.set_constant("buttons_separation", "AcceptDialog", 8)
	result.set_stylebox("scroll", "VScrollBar", _box(Color.TRANSPARENT, Color.TRANSPARENT, 3, 3))
	for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
		var color := Color(accent, 0.44 if state == "grabber" else 0.72)
		result.set_stylebox(state, "VScrollBar", _box(color, color, 3))
	result.set_icon("checked", "CheckButton", _switch_icon(true, true, dark))
	result.set_icon("unchecked", "CheckButton", _switch_icon(false, true, dark))
	result.set_icon("checked_disabled", "CheckButton", _switch_icon(true, false, dark))
	result.set_icon("unchecked_disabled", "CheckButton", _switch_icon(false, false, dark))
	var slider_track := Color("#536276") if dark else Color("#c9c1b0")
	var slider_fill := Color("#91b4b0") if dark else Color("#7c8d68")
	result.set_stylebox("slider", "HSlider", _box(slider_track, slider_track, 2, 0, 2))
	result.set_stylebox("grabber_area", "HSlider", _box(slider_fill, slider_fill, 2, 0, 2))
	result.set_stylebox("grabber_area_highlight", "HSlider", _box(accent, accent, 2, 0, 2))
	result.set_icon("grabber", "HSlider", _slider_handle(field, slider_fill))
	result.set_icon("grabber_highlight", "HSlider", _slider_handle(field, accent))
	result.set_icon("grabber_disabled", "HSlider", _slider_handle(panel, slider_track))
	return result


static func scene_toolbar(dark: bool) -> Theme:
	var result := make(dark)
	var palette := _scene_palette(dark)
	var surface := Color(palette.panel, 0.98) if dark else Color(palette.panel)
	var border: Color = palette.border
	var hovered: Color = palette.hover
	var pressed: Color = palette.selected
	var pressed_border: Color = palette.selected_edge
	var corner := 10 if dark else 5
	var key_corner := 7 if dark else 4
	var panel := _box(surface, border, corner, 5, 4)
	if not dark:
		panel.border_width_bottom = 2
	result.set_stylebox("panel", "PanelContainer", panel)
	var quiet := _box(Color.TRANSPARENT, Color.TRANSPARENT, key_corner, 4, 4)
	for state in ["normal", "disabled"]:
		result.set_stylebox(state, "Button", quiet)
	result.set_stylebox("hover", "Button", _box(hovered, hovered, key_corner, 4, 4))
	for state in ["pressed", "hover_pressed"]:
		result.set_stylebox(state, "Button", _box(pressed, pressed_border, key_corner, 4, 4))
	result.set_type_variation("OpenShortcut", "Button")
	for state in ["normal", "hover", "pressed"]:
		result.set_stylebox(state, "OpenShortcut", _box(pressed, pressed_border, key_corner, 4, 4))
	result.set_color("icon_disabled_color", "Button", Color(1, 1, 1, 0.42))
	return result


static func scene_hint(dark: bool, density: float) -> Theme:
	var result := Theme.new()
	result.default_font = _text_font()
	var palette := _scene_palette(dark)
	result.set_stylebox("panel", "PanelContainer", _box(palette.panel, palette.border,
		roundi((7 if dark else 4) * density), roundi(9 * density), roundi(5 * density)))
	result.set_color("font_color", "Label", palette.ink)
	return result


static func room_menu(dark: bool, density: float = 1.0, shortcut := false) -> Theme:
	var result := Theme.new()
	if TranslationServer.get_locale().begins_with("zh"):
		result.default_font = _text_font()
	var surface := Color("#252933") if dark else Color("#fcfcfd")
	var border := Color("#454a59") if dark else Color("#d8dbe3")
	var ink := Color("#f3f4f8") if dark else Color("#202530")
	var muted := Color("#a2a8b7") if dark else Color("#626978")
	var hover := Color("#414a60") if dark else Color("#e8edf8")
	if shortcut:
		var palette := _scene_palette(dark)
		surface = palette.panel
		border = palette.border
		ink = palette.ink
		muted = palette.muted
		hover = palette.hover
	var corner := 9 if not shortcut or dark else 5
	# PopupMenu measures its rows in window pixels, including its minimum window size.
	result.set_font_size(&"font_size", &"PopupMenu", roundi(14 * density))
	result.set_stylebox(&"panel", &"PopupMenu", _box(surface, border,
		roundi(corner * density), roundi(8 * density), roundi(5 * density)))
	result.set_stylebox(&"hover", &"PopupMenu", _box(hover, hover, roundi(6 * density)))
	var separator := StyleBoxLine.new()
	separator.color = border
	separator.thickness = roundi(density)
	result.set_stylebox(&"separator", &"PopupMenu", separator)
	result.set_color(&"font_color", &"PopupMenu", ink)
	result.set_color(&"font_hover_color", &"PopupMenu", ink)
	result.set_color(&"font_disabled_color", &"PopupMenu", muted)
	result.set_constant(&"v_separation", &"PopupMenu", roundi(7 * density))
	result.set_constant(&"h_separation", &"PopupMenu", roundi(7 * density))
	for key in [&"item_start_padding", &"item_end_padding"]:
		result.set_constant(key, &"PopupMenu", roundi(6 * density))
	var check := (Color("#a8ddd5") if dark else Color("#4b5b36")) if shortcut else ink
	_menu_marks(result, check, muted, density)
	return result


static func _menu_marks(result: Theme, color: Color, muted: Color, density: float) -> void:
	var marked := _menu_mark(color, density, true)
	var disabled := _menu_mark(muted, density, true)
	var empty := _menu_mark(color, density, false)
	for key in [&"checked", &"radio_checked"]:
		result.set_icon(key, &"PopupMenu", marked)
	for key in [&"checked_disabled", &"radio_checked_disabled"]:
		result.set_icon(key, &"PopupMenu", disabled)
	for key in [&"unchecked", &"radio_unchecked", &"unchecked_disabled", &"radio_unchecked_disabled"]:
		result.set_icon(key, &"PopupMenu", empty)


static func _menu_mark(color: Color, density: float, checked: bool) -> ImageTexture:
	var mark := '<path d="M3 8l3.1 3.1L13 4.4" fill="none" stroke="#%s" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>' % color.to_html(false) if checked else ""
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16">%s</svg>' % mark
	var image := Image.new()
	image.load_svg_from_string(svg, density)
	return ImageTexture.create_from_image(image)


static func label(title: String, variation: StringName = &"Label", size := 13) -> Label:
	var control := Label.new()
	control.text = title
	control.theme_type_variation = variation
	control.add_theme_font_size_override("font_size", maxi(12, size))
	return control


static func _box(color: Color, border: Color, corner: int, horizontal := 0, vertical := 0) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.border_color = border
	box.set_border_width_all(1 if color != border else 0)
	box.set_corner_radius_all(corner)
	box.content_margin_left = horizontal
	box.content_margin_right = horizontal
	box.content_margin_top = vertical
	box.content_margin_bottom = vertical
	return box


static func _chevron_icon(color: Color, up: bool) -> ImageTexture:
	var path := "M3 8l4-4 4 4" if up else "M3 4l4 4 4-4"
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="14" height="12"><path d="%s" fill="none" stroke="#%s" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/></svg>' % [path, color.to_html(false)]
	var image := Image.new()
	image.load_svg_from_string(svg)
	return ImageTexture.create_from_image(image)


static func _switch_icon(enabled: bool, interactive: bool, dark: bool) -> ImageTexture:
	var surface: Color = _scene_palette(dark).panel
	var rail := Color("#9bbab0" if dark else "#687d55") if enabled else Color("#303d4e" if dark else "#d7d0c2")
	var edge := rail if enabled else Color("#778697" if dark else "#a89f8e")
	var knob := Color("#273941" if dark and enabled else ("#e5ebed" if dark else "#fcf9ef"))
	if not interactive:
		rail = rail.lerp(surface, 0.55)
		edge = edge.lerp(surface, 0.50)
		knob = knob.lerp(surface, 0.48)
	var position := 35 if enabled else 13
	var svg := ('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d">'
		+ '<rect x="2.5" y="3.5" width="43" height="21" rx="10.5" fill="#%s" stroke="#%s"/>'
		+ '<circle cx="%d" cy="14" r="7.5" fill="#%s"/></svg>') % [
		SWITCH_WIDTH, SWITCH_HEIGHT, rail.to_html(false), edge.to_html(false), position, knob.to_html(false)]
	var image := Image.new()
	image.load_svg_from_string(svg)
	return ImageTexture.create_from_image(image)


static func _slider_handle(fill: Color, edge: Color) -> ImageTexture:
	var svg := ('<svg xmlns="http://www.w3.org/2000/svg" width="12" height="18">'
		+ '<rect x="2" y="1.5" width="8" height="15" rx="3" fill="#%s" stroke="#%s" stroke-width="1.2"/>'
		+ '</svg>') % [fill.to_html(false), edge.to_html(false)]
	var image := Image.new()
	image.load_svg_from_string(svg)
	return ImageTexture.create_from_image(image)


static func _focus(accent: Color) -> StyleBoxFlat:
	var ring := _box(Color.TRANSPARENT, accent, 8)
	ring.draw_center = false
	return ring
