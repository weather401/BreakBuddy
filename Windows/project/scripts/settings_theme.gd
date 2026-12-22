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
const FONT_NAMES := ["Microsoft YaHei UI", "Microsoft JhengHei UI", "Segoe UI"]

const DARK_PANEL := Color("#2c2c2e")
const DARK_BORDER := Color("#48484a")
const DARK_INK := Color("#f5f5f7")
const DARK_MUTED := Color("#bcbcc2")
const DARK_SELECTED := Color("#454548")
const DARK_MENU := Color("#414b59")
const DARK_INDICATOR := Color("#93c7ff")
const DARK_STATUS := Color("#a8dfc7")
const DARK_ACCENT_INK := Color("#142e49")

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
		_regular_font.font_names = PackedStringArray(FONT_NAMES if language == "zh" else ["Segoe UI"])
		_heading_font = null
	return _regular_font


static func _scene_palette(dark: bool) -> Dictionary:
	return {
		"panel": DARK_PANEL if dark else Color("#fffefa"),
		"border": DARK_BORDER if dark else Color("#bcb9ac"),
		"ink": DARK_INK if dark else Color("#293c34"),
		"muted": DARK_MUTED if dark else Color("#626c60"),
		"hover": Color("#39393c") if dark else Color("#edf2e8"),
		"selected": DARK_SELECTED if dark else Color("#e1efe3"),
		"selected_edge": DARK_INDICATOR if dark else Color("#418067"),
	}


static func make(dark: bool, settings_page := true) -> Theme:
	var result := Theme.new()
	result.default_font_size = 14 if settings_page else 13
	result.default_font = _text_font()
	if result.default_font != null and _heading_font == null:
		# Use the same face data for headings. The macOS Chinese font is a large collection.
		_heading_font = FontVariation.new()
		_heading_font.base_font = result.default_font
		_heading_font.variation_embolden = 0.35
	var palette := _scene_palette(dark)
	var surface := Color("#1c1c1e") if dark else Color("#faf9f3")
	var panel: Color = palette.panel
	var field := Color("#232325") if dark else Color("#faf9f4")
	var border: Color = palette.border if dark else palette.border.lightened(0.60)
	var ink: Color = palette.ink
	var muted: Color = palette.muted
	var accent := DARK_INDICATOR if dark else Color("#285f4e")
	var selected: Color = palette.selected
	var hover: Color = palette.hover
	var pressed_border: Color = palette.selected_edge
	var overview_border := DARK_BORDER if dark else Color("#e1ded1")
	var avatar := DARK_SELECTED if dark else Color("#f1eee1")
	var focus := _focus(accent)

	result.set_stylebox("panel", "PanelContainer", _box(surface, surface, 0))
	result.set_type_variation("SettingsCard", "PanelContainer")
	result.set_stylebox("panel", "SettingsCard", _box(panel, border, 12, 16, 13))
	result.set_type_variation("OverviewCard", "PanelContainer")
	var status_box := _box(panel, overview_border, 12, 16, 13)
	status_box.border_width_bottom = 1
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
	result.set_stylebox("panel", "TabContainer", StyleBoxEmpty.new())
	result.set_type_variation("SettingsSidebar", "PanelContainer")
	var rail := Color("#242426") if dark else Color("#f0eee3")
	result.set_stylebox("panel", "SettingsSidebar", _box(rail, rail, 0, 12, 22))
	result.set_type_variation("SidebarButton", "Button")
	result.set_stylebox("normal", "SidebarButton", _box(rail, rail, 9, 10, 6))
	result.set_stylebox("hover", "SidebarButton", _box(hover, hover, 9, 10, 6))
	var primary := DARK_INDICATOR if dark else Color("#2c604f")
	var contrast := DARK_ACCENT_INK if dark else Color.WHITE
	var dark_selection := dark and settings_page
	var nav_fill := DARK_MENU if dark_selection else primary
	var nav_text := DARK_INK if dark_selection else contrast
	var nav_icon := DARK_INDICATOR if dark_selection else contrast
	result.set_color("indicator", "SidebarButton", DARK_INDICATOR if dark_selection else Color.TRANSPARENT)
	if dark_selection:
		for type in ["SidebarButton", "ChoiceButton", "OptionButton"]:
			result.set_stylebox("focus", type, focus)
	for state in ["pressed", "hover_pressed"]:
		result.set_stylebox(state, "SidebarButton", _box(nav_fill, nav_fill, 9, 10, 6))
		result.set_color("font_" + state + "_color", "SidebarButton", nav_text)
	for state in ["normal", "hover", "focus", "pressed", "hover_pressed"]:
		var icon_color := nav_icon if state in ["pressed", "hover_pressed"] else ink
		result.set_color("icon_" + state + "_color", "SidebarButton", icon_color)
	result.set_type_variation("ChoiceButton", "Button")
	result.set_stylebox("normal", "ChoiceButton", _box(panel, border, 10, 6, 6))
	result.set_stylebox("hover", "ChoiceButton", _box(hover, pressed_border, 10, 6, 6))
	for state in ["pressed", "hover_pressed"]:
		var choice := _box(DARK_MENU if dark_selection else selected, pressed_border, 10, 6, 6)
		choice.set_border_width_all(2)
		result.set_stylebox(state, "ChoiceButton", choice)
		result.set_color("font_" + state + "_color", "ChoiceButton", nav_text if dark_selection else accent)
	result.set_color("font_color", "Label", ink)
	result.set_type_variation("SecondaryLabel", "Label")
	result.set_color("font_color", "SecondaryLabel", muted)
	result.set_type_variation("HeadingLabel", "Label")
	result.set_type_variation("ActivityLabel", "Label")
	if _heading_font != null:
		result.set_font("font", "HeadingLabel", _heading_font)
		result.set_font("font", "ActivityLabel", _heading_font)
	result.set_color("font_color", "ActivityLabel", DARK_STATUS if dark else accent)
	result.set_type_variation("ErrorLabel", "Label")
	result.set_color("font_color", "ErrorLabel", Color("#ffabb6") if dark else Color("#a52644"))
	var fills := [Color("#aed1a1"), Color("#dec492"), Color("#a2c9e2")] if dark else [
		Color("#5a7955"), Color("#9a713a"), Color("#507897")]
	var values := fills if dark else [Color("#3d5d37"), Color("#785422"), Color("#3b607c")]
	var track := Color("#48484a") if dark else Color("#e7e6dc")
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
		if component != "OptionButton" or not dark_selection:
			result.set_stylebox("focus", component, focus)
		for state in BUTTON_TEXT_STATES:
			result.set_color(state, component, ink)
		result.set_color("font_disabled_color", component, muted)
	result.set_constant("arrow_margin", "OptionButton", 9)
	result.set_type_variation("PrimaryButton", "Button")
	for state in BUTTON_TEXT_STATES:
		result.set_color(state, "PrimaryButton", contrast)
	result.set_stylebox("normal", "PrimaryButton", _box(primary, primary, 8, 12, 6))
	result.set_stylebox("hover", "PrimaryButton", _box(primary.lightened(0.08), primary, 8, 12, 6))
	result.set_stylebox("pressed", "PrimaryButton", _box(primary.darkened(0.08), primary, 8, 12, 6))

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
	var menu_hover: Color = nav_fill if dark else selected
	result.set_stylebox("hover", "PopupMenu", _box(menu_hover, menu_hover, 5, 6, 5))
	result.set_color("font_color", "PopupMenu", ink)
	result.set_color("font_disabled_color", "PopupMenu", muted)
	result.set_color("font_separator_color", "PopupMenu", accent)
	_menu_marks(result, Color.WHITE if dark else accent, muted, 1.0)
	var menu_divider := StyleBoxLine.new()
	menu_divider.color = border
	for style in ["labeled_separator_left", "labeled_separator_right"]:
		result.set_stylebox(style, "PopupMenu", menu_divider)
	result.set_icon("arrow", "OptionButton", _chevron_icon(muted, false))
	for state in ["up", "up_hover", "up_pressed", "up_disabled"]:
		result.set_icon(state, "SpinBox", _chevron_icon(muted, true))
	for state in ["down", "down_hover", "down_pressed", "down_disabled"]:
		result.set_icon(state, "SpinBox", _chevron_icon(muted, false))
	result.set_color("font_hover_color", "PopupMenu", nav_text if dark else ink)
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
	var slider_track := Color("#545458") if dark else Color("#e4e5db")
	var slider_fill := DARK_INDICATOR if dark else Color("#488268")
	var slider_hover := DARK_INDICATOR.lightened(0.2) if dark else accent
	result.set_stylebox("slider", "HSlider", _box(slider_track, slider_track, 2, 0, 2))
	result.set_stylebox("grabber_area", "HSlider", _box(slider_fill, slider_fill, 2, 0, 2))
	result.set_stylebox("grabber_area_highlight", "HSlider", _box(slider_hover, slider_hover, 2, 0, 2))
	result.set_icon("grabber", "HSlider", _slider_handle(field, slider_fill))
	result.set_icon("grabber_highlight", "HSlider", _slider_handle(field, slider_hover))
	result.set_icon("grabber_disabled", "HSlider", _slider_handle(panel, slider_track))
	result.set_type_variation("VolumeSlider", "HSlider")
	return result


# Desktop popups sit directly over the wallpaper, independently of the settings window.
static func shortcut_palette(dark: bool) -> Dictionary:
	return {
		"panel": DARK_PANEL if dark else Color("#fbf9f2"),
		"border": DARK_BORDER if dark else Color("#dedbd1"),
		"ink": DARK_INK if dark else Color("#33433c"),
		"muted": DARK_MUTED if dark else Color("#68736d"),
		"hover": DARK_MENU if dark else Color("#305c50"),
		"highlight_ink": DARK_INK if dark else Color("#ffffff"),
		"selected": DARK_SELECTED if dark else Color("#e1eee6"),
	}


static func scene_toolbar(dark: bool) -> Theme:
	var result := Theme.new()
	var palette := shortcut_palette(dark)
	result.set_stylebox("panel", "PanelContainer", _box(palette.panel, palette.border, 14, 9, 5))
	var quiet := _box(Color.TRANSPARENT, Color.TRANSPARENT, 9, 4, 4)
	var highlight := _box(palette.hover, palette.hover, 9, 4, 4)
	for state in ["normal", "disabled"]:
		result.set_stylebox(state, "Button", quiet)
	for state in ["hover", "hover_pressed"]:
		result.set_stylebox(state, "Button", highlight)
	result.set_stylebox("pressed", "Button", _box(palette.selected, palette.selected, 9, 4, 4))
	result.set_type_variation("OpenShortcut", "Button")
	for state in ["normal", "hover", "pressed"]:
		result.set_stylebox(state, "OpenShortcut", highlight)
	for key in ["icon_normal_color", "icon_pressed_color"]:
		result.set_color(key, "Button", palette.ink)
		result.set_color(key, "OpenShortcut", palette.highlight_ink)
	for key in ["icon_hover_color", "icon_hover_pressed_color"]:
		result.set_color(key, "Button", palette.highlight_ink)
	result.set_color("icon_disabled_color", "Button", Color(palette.ink, 0.42))
	return result


static func scene_hint(dark: bool, density: float) -> Theme:
	var result := Theme.new()
	result.default_font = _text_font()
	var palette := shortcut_palette(dark)
	result.set_stylebox("panel", "PanelContainer", _box(palette.panel, palette.border,
		roundi(11 * density), roundi(9 * density), roundi(7 * density)))
	result.set_color("font_color", "Label", palette.ink)
	return result


static func room_menu(dark: bool, density: float = 1.0) -> Theme:
	var result := Theme.new()
	result.default_font = _text_font()
	var palette := shortcut_palette(dark)
	var surface: Color = palette.panel
	var border: Color = palette.border
	var ink: Color = palette.ink
	var muted: Color = palette.muted
	var hover: Color = palette.hover
	var corner := 14
	# PopupMenu measures its rows in window pixels, including its minimum window size.
	result.set_font_size(&"font_size", &"PopupMenu", roundi(14 * density))
	result.set_stylebox(&"panel", &"PopupMenu", _box(surface, border,
		roundi(corner * density), roundi(8 * density), roundi(8 * density)))
	result.set_stylebox(&"hover", &"PopupMenu", _box(hover, hover, roundi(8 * density)))
	var separator := StyleBoxLine.new()
	separator.color = border
	separator.thickness = roundi(density)
	result.set_stylebox(&"separator", &"PopupMenu", separator)
	result.set_color(&"font_color", &"PopupMenu", ink)
	result.set_color(&"font_hover_color", &"PopupMenu", palette.highlight_ink)
	result.set_color(&"font_disabled_color", &"PopupMenu", muted)
	result.set_constant(&"v_separation", &"PopupMenu", roundi(10 * density))
	result.set_constant(&"h_separation", &"PopupMenu", roundi(8 * density))
	for key in [&"item_start_padding", &"item_end_padding"]:
		result.set_constant(key, &"PopupMenu", roundi(8 * density))
	# PopupMenu multiplies the check texture by the current row text color.
	_menu_marks(result, Color.WHITE, Color.WHITE, density)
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
	# Settings labels include dynamically created rows such as activity history.
	return base_label(title, variation, size + 1 if size in [12, 13] else size)


static func base_label(title: String, variation: StringName = &"Label", size := 13) -> Label:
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
	var on_color := DARK_INDICATOR if dark else Color("#418067")
	var rail := on_color if enabled else Color("#1c1c1e" if dark else "#dddcd2")
	var edge := rail if enabled else Color("#77777c" if dark else "#b6b8ad")
	var knob := DARK_ACCENT_INK if dark and enabled else Color("#e5e5ea" if dark else "#fcf9ef")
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
