extends SceneTree

const DESKTOP := preload("res://scenes/desktop.tscn")
const Policy := preload("res://scripts/desktop_visibility.gd")
var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, description: String) -> void:
	if not condition:
		failures.append(description)


func _settings_toggle_icon(toggle: CheckButton) -> Texture2D:
	var row := toggle.get_parent()
	if row == null or row.get_child_count() < 2:
		return null
	var icon := row.get_child(0)
	return icon.texture if icon is TextureRect else null


func _settings_page_has_text(node: Node, needle: String) -> bool:
	if node is BaseButton and needle in (node as BaseButton).text:
		return true
	if node is Label and needle in (node as Label).text:
		return true
	for child in node.get_children():
		if _settings_page_has_text(child, needle):
			return true
	return false


func _run() -> void:
	var desktop = DESKTOP.instantiate()
	root.add_child(desktop)
	_check(desktop.room.theme == desktop.Themes.Style.OFFICE and desktop._size_percent() == 100,
		"fresh desktop opens in the full office")
	var startup := ConfigFile.new()
	_check(desktop._restore_theme(startup) == desktop.Themes.Style.OFFICE, "missing room opens office")
	for invalid in [-1, 2, false, "0", []]:
		startup.set_value("desktop", "room", invalid)
		_check(desktop._restore_theme(startup) == desktop.Themes.Style.OFFICE, "invalid room falls back safely")
	for style in [desktop.Themes.Style.OFFICE, desktop.Themes.Style.APARTMENT]:
		startup.set_value("desktop", "room", style)
		_check(desktop._restore_theme(startup) == style, "saved room overrides default")
	desktop._set_room_theme(desktop.Themes.Style.APARTMENT)
	await process_frame
	_check(desktop.display_language == "system"
		and TranslationServer.get_locale() == desktop._resolve_system_language(OS.get_locale()),
		"startup uses the system locale")
	desktop._apply_system_language("zh-Hans-CN")
	var room = desktop.room
	var audio_config := ConfigFile.new()
	_check(desktop._restore_pet_frequency(audio_config) == room.PetFrequency.NORMAL, "legacy audio defaults to normal")
	for bad in [-1, 4, false, "0", []]:
		audio_config.set_value("audio", "pet_frequency", bad)
		_check(desktop._restore_pet_frequency(audio_config) == room.PetFrequency.NORMAL, "invalid pet frequency")
	for level in range(4):
		audio_config.set_value("audio", "pet_frequency", level)
		var restored_audio := ConfigFile.new()
		restored_audio.parse(audio_config.encode_to_text())
		_check(desktop._restore_pet_frequency(restored_audio) == level, "pet frequency config round trip")
	_check(desktop._restore_sound_level(audio_config, room.SoundChannel.DESK) == desktop.DEFAULT_SOUND_LEVEL,
		"missing sound preferences use the quiet default level")
	audio_config.set_value("audio", "desk_volume", 0)
	audio_config.set_value("audio", "pet_volume", 35)
	audio_config.set_value("audio", "weather_volume", 200)
	_check(desktop._restore_sound_level(audio_config, room.SoundChannel.DESK) == 0
		and desktop._restore_sound_level(audio_config, room.SoundChannel.PET) == 35
		and desktop._restore_sound_level(audio_config, room.SoundChannel.WEATHER) == 100,
		"saved sound levels load independently and stay within range")
	var desk_audio := ConfigFile.new()
	desk_audio.set_value("desktop", "desk_audio_profile", 1)
	_check(desktop._restore_desk_audio_profile(desk_audio) == 2,
		"the former quiet volume preset migrates to quiet samples")
	desk_audio.set_value("desktop", "desk_audio_version", 2)
	desk_audio.set_value("desktop", "desk_audio_profile", 1)
	_check(desktop._restore_desk_audio_profile(desk_audio) == 1,
		"v2 crisp profile stays crisp")
	desk_audio.set_value("desktop", "desk_audio_version", {})
	desk_audio.set_value("desktop", "desk_audio_profile", [])
	_check(desktop._restore_desk_audio_profile(desk_audio) == 0,
		"malformed desk audio preferences fall back to the soft profile")
	_check(desktop.room.DESK_AUDIO_LABELS.size() == 3
		and desktop.room.DESK_AUDIO_LABELS[0] == "柔和",
		"soft remains the default mouse click profile label")
	_check(room.layout == desktop.Layout.ROOM and room.companion == desktop.Companion.CAT, "initial full room with a cat")
	var menu: PopupMenu = desktop.desktop_menu
	_check(menu.shrink_width and not menu.is_native_menu(), "room menu sizes to its contents")
	var items := 0
	for index in menu.item_count:
		if not menu.is_item_separator(index):
			items += 1
	var petting_shown: bool = desktop._petting_menu_available()
	_check(items == (11 if petting_shown else 10)
		and (menu.get_item_index(desktop.Action.PET_COMPANION) >= 0 if petting_shown
			else menu.get_item_index(desktop.Action.PET_COMPANION) < 0)
		and menu.get_item_index(desktop.Action.LOCK_POSITION) >= 0
		and menu.get_item_text(menu.get_item_index(desktop.Action.CHECK_UPDATES)) == desktop.tr("查看软件版本"),
		"the room menu shows petting only with companions and links to releases in local builds")
	desktop._update_desk_menu_theme(false, 1.0)
	_check(menu.get_item_index(desktop.Action.MUTE) >= 0 and menu.get_item_index(desktop.Action.MINI) >= 0,
		"room menu exposes mute and mini mode")
	desktop._select_menu(desktop.Action.MINI)
	desktop._rebuild_menu()
	_check(menu.get_item_index(desktop.Action.FULL) >= 0 and menu.get_item_index(desktop.Action.MINI) < 0,
		"room menu switches to full mode command")
	desktop._select_menu(desktop.Action.FULL)
	desktop._rebuild_menu()
	var release_index := menu.get_item_index(desktop.Action.CHECK_UPDATES)
	_check(menu.get_item_id(menu.item_count - 1) == desktop.Action.QUIT and release_index >= 0 and menu.get_item_icon(release_index) != null,
		"the room menu groups version with settings and leaves Quit last")
	var light: Theme = menu.theme
	desktop._update_desk_menu_theme(true, 2.0)
	var dark: Theme = menu.theme
	var light_panel: StyleBoxFlat = light.get_stylebox(&"panel", &"PopupMenu")
	var dark_panel: StyleBoxFlat = dark.get_stylebox(&"panel", &"PopupMenu")
	_check(light_panel.bg_color.get_luminance() > 0.85 and dark_panel.bg_color.get_luminance() < 0.24,
		"room popup has distinct light and dark palettes")
	var settings_dark := preload("res://scripts/settings_theme.gd").make(true)
	for component in ["SettingsCard", "OverviewCard", "PopupMenu"]:
		var panel: StyleBoxFlat = settings_dark.get_stylebox("panel", component)
		_check(panel.bg_color == dark_panel.bg_color and panel.border_color == dark_panel.border_color,
			"%s matches the dark shortcut menu" % component)
	_check(menu.get_theme_font_size(&"font_size") == 28, "2x menu applies a 14-point font")
	for popup_theme: Theme in [light, dark]:
		var highlight: StyleBoxFlat = popup_theme.get_stylebox(&"hover", &"PopupMenu")
		var text := popup_theme.get_color(&"font_hover_color", &"PopupMenu")
		var fg := text.srgb_to_linear().get_luminance()
		var bg := highlight.bg_color.srgb_to_linear().get_luminance()
		_check((maxf(fg, bg) + 0.05) / (minf(fg, bg) + 0.05) >= 4.5,
			"menu hover uses contrasting text")
		var glyph := popup_theme.get_icon(&"checked", &"PopupMenu").get_image()
		var neutral := true
		for y in glyph.get_height():
			for x in glyph.get_width():
				var pixel := glyph.get_pixel(x, y)
				if pixel.a > 0.9 and pixel.get_luminance() < 0.95:
					neutral = false
		_check(neutral, "checkmarks take their color from the highlighted row")
	var mark := dark.get_icon(&"checked", &"PopupMenu").get_image()
	var empty := dark.get_icon(&"unchecked", &"PopupMenu").get_image()
	_check(mark.get_size() == empty.get_size() and mark.get_used_rect().size.x > 0 and empty.is_invisible(),
		"unchecked and checked glyphs occupy the same space and only checked has a mark")
	desktop._set_activity(desktop.Activity.GAME)
	var full_size := root.size
	desktop._set_size_percent(80)
	_check(root.size.x == roundi(full_size.x * 0.8) and room.scale.is_equal_approx(Vector2.ONE * 1.6),
		"size adjusts proportionally")
	desktop._set_size_percent(100)
	_check(root.size == full_size and room.activity == desktop.Activity.GAME, "resizing preserves action")
	desktop._set_companion(desktop.Companion.BOTH)
	desktop._set_layout(desktop.Layout.STRIP)
	desktop._set_size_percent(125)
	_check(room.layout == desktop.Layout.STRIP and root.size.x < full_size.x, "mini mode changes footprint")
	_check(room.companion == desktop.Companion.BOTH and room.activity == desktop.Activity.GAME,
		"mode switch preserves companions and action")
	desktop._set_companion(desktop.Companion.DOG)
	_check(room.companion == desktop.Companion.DOG, "dog-only companion mode")
	desktop._set_layout(desktop.Layout.ROOM)
	_check(room.layout == desktop.Layout.ROOM and room.companion == desktop.Companion.DOG and root.size == full_size,
		"full mode restores its bounds and retains the selected companion")
	desktop._set_layout(desktop.Layout.STRIP)
	_check(desktop._size_percent() == 125, "mini restores its saved size separately")
	desktop._set_layout(desktop.Layout.ROOM)
	desktop._show_settings()
	await process_frame
	var opacity_config := ConfigFile.new()
	_check(desktop._restore_opacity(opacity_config) == 100, "old preferences keep full opacity")
	for value in [0, 49, 85, 101, "70", false]:
		opacity_config.set_value("desktop", "opacity_percent", value)
		_check(desktop._restore_opacity(opacity_config) == 100, "invalid opacity remains visible")
	for value in desktop.OPACITY_LEVELS:
		opacity_config.set_value("desktop", "opacity_percent", value)
		_check(desktop._restore_opacity(opacity_config) == value, "restore selectable scene opacity")
	_check(desktop._opacity_choices.get_item_text(0) == "100%" and desktop._opacity_choices.disabled,
		"headless settings keep opacity unavailable")
	var layout_options = desktop.layout_choices
	_check(layout_options.buttons.size() == 2 and layout_options.buttons[0].text == "完整" and layout_options.buttons[1].text == "迷你",
		"appearance offers only the full and mini layouts")
	var full_icon: AtlasTexture = desktop.theme_choices.buttons[0].icon
	layout_options.buttons[1].pressed.emit()
	_check(desktop.layout == desktop.Layout.STRIP and layout_options.selected == 1
		and desktop.theme_choices.buttons[0].icon.atlas != full_icon.atlas
		and desktop.overview_panel._scene.texture == desktop.theme_choices.buttons[0].icon,
		"mini selection updates both scene cards and overview")
	layout_options.buttons[0].pressed.emit()
	desktop._set_atmosphere_mode(5)
	_check(desktop.theme_choices.buttons[0].icon.region.position.x == full_icon.region.size.x * 4,
		"late night selects the fifth preview")
	desktop._set_atmosphere_mode(0)
	var previous := ConfigFile.new()
	_check(desktop._restore_sizes(previous) == [100, 150, 130], "fresh install defaults")
	previous.set_value("desktop", "room", desktop.Themes.Style.OFFICE)
	previous.set_value("desktop", "size", 1)
	_check(desktop._restore_sizes(previous) == [70, 150, 70], "the former small preset migrates to the new minimum")
	previous.set_value("desktop", "size_full_percent", 115)
	previous.set_value("desktop", "size_mini_percent", 87)
	_check(desktop._restore_sizes(previous) == [115, 150, 87], "both layouts restore their own persisted percentages")
	previous.set_value("desktop", "size_full_percent", 136)
	previous.set_value("desktop", "size_mini_percent", 150)
	_check(desktop._restore_sizes(previous) == [136, 150, 150], "legacy manual sizes")
	previous.set_value("desktop", "room", desktop.Themes.Style.APARTMENT)
	previous.set_value("desktop", "size_mini_percent", 95)
	_check(desktop._restore_sizes(previous) == [136, 100, 130], "legacy apartment minimum")
	previous.set_value("desktop", "size_mini_office_percent", 122)
	previous.set_value("desktop", "size_mini_apartment_percent", 139)
	_check(desktop._restore_sizes(previous) == [136, 139, 122], "independent mini sizes override legacy data")
	previous.set_value("desktop", "compact", true)
	_check(desktop._restore_layout(previous) == desktop.Layout.STRIP, "old compact preferences remain mini")
	previous.set_value("desktop", "layout", 3)
	_check(desktop._restore_layout(previous) == desktop.Layout.STRIP, "the version 1 desktop figure migrates to mini")
	previous.set_value("desktop", "layout", 2)
	_check(desktop._restore_layout(previous) == desktop.Layout.ROOM, "the version 1 corner cottage remains full")
	previous.set_value("desktop", "layout_version", 2)
	_check(desktop._restore_layout(previous) == desktop.Layout.STRIP, "the saved desktop figure migrates to mini")
	desktop._set_layout(desktop.Layout.DUO)
	_check(room.layout == desktop.Layout.ROOM, "hidden layouts cannot be selected through settings")
	var tab_bar: TabContainer = desktop.settings.find_children("*", "TabContainer", true, false)[0]
	_check(tab_bar.get_tab_count() == 7 and not tab_bar.tabs_visible and desktop._sidebar.buttons.size() == 7 and tab_bar.get_tab_title(tab_bar.current_tab) == "概览",
		"settings open to the overview with seven sidebar destinations")
	var advanced_page: VBoxContainer = tab_bar.get_node("高级")
	var advanced: TabContainer = advanced_page.get_child(1)
	_check(advanced.get_tab_count() == 3 and not advanced.has_node("素材")
		and desktop.history_panel._clear.ok_button_text == "清空记录"
		and desktop.history_panel._clear.cancel_button_text == "取消", "advanced pages and localized confirmation")
	var appearance_page: Control = tab_bar.get_node("外观")
	_check(appearance_page.find_children("*", "SubViewport", true, false).is_empty()
		and desktop.theme_choices.buttons[0].icon is AtlasTexture and desktop.theme_choices.buttons[1].icon is AtlasTexture,
		"the Appearance page does not render a second room")
	var tracking: Control = advanced.get_node("联动规则")
	var numbers := tracking.find_children("*", "SpinBox", true, false)
	_check(numbers.size() == 4 and numbers[0].get_parent() == numbers[3].get_parent()
		and numbers[0].suffix == "秒" and numbers[3].suffix == "分钟", "timing fields share a grid and show units")
	var calculator := "/System/Applications/Calculator.app"
	if OS.has_feature("macos") and FileAccess.file_exists(calculator.path_join("Contents/Info.plist")):
		var rules_panel = desktop.tracking_panel
		var work_field: TextEdit = rules_panel._fields[desktop.Activity.WORK]
		var previous_text := work_field.text
		rules_panel._application_category = desktop.Activity.WORK
		rules_panel._add_application(calculator)
		_check(work_field.text.contains("com.apple.calculator") and rules_panel._status.text.contains("已添加")
			and not desktop.tracker.rules.has("com.apple.calculator"),
			"selecting an app fills the chosen category and waits for Apply Changes")
		work_field.text = previous_text
	var panel = desktop.history_panel
	var stats_config := ConfigFile.new()
	_check(not desktop._restore_statistics(stats_config, false) and desktop._restore_statistics(stats_config, true),
		"new users opt in and existing users keep tracking")
	stats_config.set_value("settings", "statistics", false)
	_check(not desktop._restore_statistics(stats_config, true), "disabled tracking survives reload")
	desktop.overview_panel.stats_requested.emit()
	_check(tab_bar.get_current_tab_control().name == "使用统计" and desktop._sidebar.buttons[5].button_pressed, "overview opens statistics")
	desktop._advanced_sections.current_tab = 0
	panel.recording.button_pressed = true
	_check(desktop.history.enabled, "statistics toggle starts tracking")
	desktop.history.observe(panel._day, 0, 1.0)
	panel.recording.button_pressed = false
	panel.recording.button_pressed = true
	desktop.history.observe(panel._day, 0, 2.0)
	_check(desktop.history.days().is_empty(), "even a one-second pause breaks duration continuity")
	panel.recording.button_pressed = false
	_check(not desktop.history.enabled and desktop.history_timer.is_stopped(), "statistics toggle stops tracking")
	_check(not panel._group_rows.visible, "empty history hides zero-value rows")
	var work_group: int = desktop.Categories.Group.WORK
	var work_leaf: int = desktop.Categories.Leaf.WORK
	var work_row: Control = panel._groups[work_group].leaves[work_leaf].control
	panel._expanded[work_group] = true
	desktop.history.enabled = true
	for second in 4:
		desktop.history.observe(panel._day, work_leaf, 100.0 + second)
	panel.refresh()
	_check(panel._group_rows.visible and panel._groups[work_group].leaves[work_leaf].control == work_row
		and work_row.visible, "live figures update the existing row")
	desktop.history.enabled = false
	desktop.history.clear()
	panel.refresh()
	_check(desktop.overview_panel._bars.size() == 3
		and desktop.overview_panel._bars[0].value == desktop.vitals.displayed().x
		and desktop.overview_panel._bars[1].value == desktop.vitals.displayed().y
		and desktop.overview_panel._bars[2].value == desktop.vitals.displayed().z
		and desktop.overview_panel._mood.tooltip_text == "状态 · %s" % desktop.vitals.mood_label(),
		"overview shows all three live vitals for the resident")
	var character_summary = desktop.overview_panel
	var overview_icons: Array = character_summary._settings_icons
	_check(overview_icons.size() == 2
		and overview_icons[0].texture != null
		and str(overview_icons[0].get_meta(&"settings_icon")) == "mode"
		and str(overview_icons[1].get_meta(&"settings_icon")) == "activity",
		"overview section headings reuse the settings icon style")
	var metrics: Node = character_summary._bars[0].get_parent().get_parent()
	_check(character_summary._activity.get_parent() == character_summary._mode.get_parent()
		and character_summary._activity.get_parent() is HBoxContainer and metrics is HBoxContainer
		and metrics.get_child_count() == 3, "the character summary and three meters use horizontal rows")
	_check(desktop._size_slider.tick_count == 0, "the scene-size slider has no tick marks")
	_check_vitals(desktop)
	_check_language(desktop, desktop.tracking_panel)
	desktop._set_activity(desktop.Activity.GAME)
	desktop._sidebar.buttons[2].pressed.emit()
	var sound_page: Control = tab_bar.get_node("声音")
	var channels := sound_page.find_children("*", "HSlider", true, false)
	_check(tab_bar.current_tab == 2 and channels.size() == 4 and channels[3].is_visible_in_tree(),
		"sound page shows all four volume levels without expansion")
	desktop._set_action_sounds(false)
	channels[3].value = 23
	_check(room.sound_level(room.SoundChannel.MUSIC) == 23 and not desktop.action_sounds and desktop._muted_hint.visible,
		"editing the music level while muted does not unmute")
	channels[3].value = 0
	desktop._set_action_sounds(true)
	desktop._sidebar.buttons[3].pressed.emit()
	await process_frame
	await process_frame
	var preference: ScrollContainer = tab_bar.get_node("桌面与联动")
	var content: Control = preference.get_child(0)
	_check(content.size.x > 350, "behavior settings fill the window")
	var appearance = desktop.SettingsTheme.Appearance
	var mode_icon := _settings_toggle_icon(desktop.mode_button)
	var passthrough_icon := _settings_toggle_icon(desktop.passthrough_toggle)
	var sound_icon := _settings_toggle_icon(desktop._sound_toggle)
	var overview_icon: Texture2D = character_summary._settings_icons[0].texture
	_check(mode_icon != null and passthrough_icon != null and sound_icon != null,
		"settings toggles reuse the shortcut menu icon style")
	_check(desktop.mode_button.get_theme_constant(&"icon_max_width") >= 46
		and desktop.mode_button.get_theme_icon(&"checked", &"CheckButton").get_width() >= 46
		and desktop.mode_button.get_theme_icon(&"checked", &"CheckButton").get_height() >= 26
		and desktop.mode_button.icon == null,
		"settings switches keep their normal width")
	_check(not _settings_page_has_text(preference, "窗外天气")
		and _settings_page_has_text(advanced_page, "窗外天气")
		and _settings_page_has_text(advanced_page, "联动规则")
		and not _settings_page_has_text(advanced_page, "使用统计") and tab_bar.has_node("使用统计"),
		"advanced owns weather and rules, statistics have their own page")
	var light_icon: Texture2D = mode_icon
	desktop._set_settings_appearance(appearance.LIGHT)
	var light_card: StyleBoxFlat = desktop.settings_surface.get_theme_stylebox("panel", "OverviewCard")
	var light_dialog: StyleBoxFlat = desktop.history_panel._clear.get_theme_stylebox("panel", "AcceptDialog")
	_check(light_card.bg_color.get_luminance() > 0.7 and light_dialog.bg_color.get_luminance() > 0.8,
		"light theme applies across settings cards and child dialogs")
	_check(_settings_toggle_icon(desktop.mode_button) != null
		and _settings_toggle_icon(desktop.mode_button) != light_icon,
		"settings option icons follow the settings appearance")
	_check(character_summary._settings_icons[0].texture != null
		and character_summary._settings_icons[0].texture != overview_icon,
		"overview heading icons follow the settings appearance")
	desktop._set_settings_appearance(appearance.DARK)
	var dark_card: StyleBoxFlat = desktop.settings_surface.get_theme_stylebox("panel", "OverviewCard")
	var dark_dialog: StyleBoxFlat = desktop.history_panel._clear.get_theme_stylebox("panel", "AcceptDialog")
	_check(dark_card.bg_color.get_luminance() < 0.24 and dark_dialog.bg_color.get_luminance() < 0.24,
		"dark theme applies across settings cards and child dialogs")
	desktop._set_settings_appearance(appearance.SYSTEM)
	var shortcut := InputEventKey.new()
	shortcut.keycode = KEY_ESCAPE
	shortcut.pressed = true
	desktop.settings.window_input.emit(shortcut)
	_check(not desktop.settings.visible, "escape closes settings")
	desktop._show_settings()
	shortcut.keycode = KEY_W
	shortcut.meta_pressed = true
	desktop.settings.window_input.emit(shortcut)
	_check(not desktop.settings.visible, "command-W closes settings")
	var choices = desktop.character_choices
	_check(choices.buttons.size() == 2 and choices.buttons[0].text == "男孩"
		and choices.buttons[1].text == "女孩" and choices.buttons[1].icon != null, "room settings expose both residents")
	_check(desktop.anchor_choices.item_count == desktop.ANCHOR_TITLES.size()
		and desktop.anchor_choices.get_item_text(0) == "自由放置"
		and desktop.anchor_choices.get_item_text(9) == "右下角", "settings list the screen positions")
	_check(desktop.window_anchor == desktop.Geometry.ANCHOR_FREE
		and desktop.anchor_choices.selected == desktop.Geometry.ANCHOR_FREE,
		"new installs default to free placement")
	_check(desktop.Geometry.dock_position(root.size, desktop.active_usable, desktop.active_density)
		== desktop.Geometry.anchored_position(root.size, desktop.active_usable, desktop.active_density,
			desktop.Geometry.ANCHOR_TOP_LEFT),
		"free placement falls back to the top-left inset")
	var position: Vector2 = room.route.position
	choices.buttons[desktop.Resident.Character.GIRL].pressed.emit()
	_check(room.resident.character == desktop.Resident.Character.GIRL and room.route.position == position
		and room.activity == desktop.Activity.GAME, "changing the resident preserves activity and position")
	var toggle: CheckButton = desktop.passthrough_toggle
	_check(toggle.disabled, "settings disable click-through without a recovery menu")
	var indicator := StatusIndicator.new()
	desktop.status = indicator
	desktop._select_menu(desktop.Action.PASSTHROUGH)
	await process_frame
	_check(desktop.passthrough and toggle.button_pressed, "menu click-through updates the settings toggle")
	var passthrough_item := menu.get_item_index(desktop.Action.PASSTHROUGH)
	_check(menu.get_item_text(passthrough_item) == "点击穿透" and menu.is_item_checked(passthrough_item),
		"click-through is checked in the menu")
	toggle.toggled.emit(false)
	await process_frame
	_check(not desktop.passthrough and not toggle.button_pressed, "settings restore mouse interaction")
	desktop.status = null
	indicator.free()
	desktop._set_room_theme(desktop.Themes.Style.OFFICE)
	await process_frame
	_check(room.theme == desktop.Themes.Style.OFFICE and desktop.theme_choices.selected == 1
		and not desktop.companion_choices.get_parent().visible,
		"settings apply and select the room theme")
	_check(menu.get_item_index(desktop.Action.PET_COMPANION) < 0,
		"petting stays hidden in scenes without companions")
	_check(room.layout == desktop.Layout.ROOM and room.activity == desktop.Activity.GAME and (
		room.companion == desktop.Companion.DOG), "theme changes preserve layout, activity and pet")
	desktop._set_room_theme(desktop.Themes.Style.APARTMENT)
	await process_frame
	_check(menu.get_item_index(desktop.Action.PET_COMPANION) >= 0
		and not menu.is_item_disabled(menu.get_item_index(desktop.Action.PET_COMPANION)),
		"petting returns when the full apartment is restored")
	desktop._set_layout(desktop.Layout.ROOM)
	desktop._set_room_theme(desktop.Themes.Style.APARTMENT)
	_check(root.size == full_size, "return to the original scene restores full room dimensions")
	_check(room.resident.character == desktop.Resident.Character.GIRL,
		"the selected girl persists across themes and display modes")
	desktop._set_character(desktop.Resident.Character.BOY)
	_check(room.resident.character == desktop.Resident.Character.BOY, "the original boy can be selected again")
	desktop._set_window_anchor(1)
	await process_frame
	_check(desktop.window_anchor == 1 and desktop.anchor_choices.selected == 1 and not desktop.position_locked,
		"settings can move the window without locking it")
	var drag := InputEventMouseButton.new()
	drag.button_index = MOUSE_BUTTON_LEFT
	drag.pressed = true
	drag.position = Vector2(root.size) / 2.0
	desktop._on_overlay_input(drag)
	_check(desktop.dragging, "choosing a screen position still allows dragging")
	desktop.dragging = false
	desktop._select_menu(desktop.Action.LOCK_POSITION)
	await process_frame
	_check(desktop.position_locked and menu.is_item_checked(menu.get_item_index(desktop.Action.LOCK_POSITION)),
		"the desk menu can lock the current position")
	desktop._on_overlay_input(drag)
	_check(not desktop.dragging, "a locked window ignores dragging")
	desktop._select_menu(desktop.Action.LOCK_POSITION)
	await process_frame
	_check(not desktop.position_locked, "the desk menu can unlock the window again")
	desktop.anchor_choices.item_selected.emit(9)
	_check(desktop.window_anchor == 9 and desktop.anchor_choices.selected == 9 and not desktop.position_locked,
		"settings can place the window in the bottom-right without locking")
	desktop.anchor_choices.item_selected.emit(0)
	_check(desktop.window_anchor == 0 and desktop.anchor_choices.selected == 0, "free placement can be restored")
	desktop._on_overlay_input(drag)
	_check(desktop.dragging, "free placement starts a drag")
	desktop.dragging = false
	drag.position = desktop._grip_rect().get_center()
	desktop._on_overlay_input(drag)
	_check(desktop._resizing and not desktop.dragging, "the grip starts a resize instead of moving the window")
	desktop._drag_resize(desktop._resize_start - Vector2i(56, 18))
	_check(desktop._size_percent() == 110 and desktop._size_slider.value == 110.0,
		"drag updates the window and slider together")
	desktop._finish_resize()
	desktop._size_reset.pressed.emit()
	_check(desktop._size_percent() == 100, "Reset restores the standard size")
	desktop._set_layout(desktop.Layout.STRIP)
	desktop._set_size_percent(desktop.Geometry.MIN_SIZE_PERCENT)
	var mini_grip: Rect2 = desktop._grip_rect()
	_check(mini_grip.size.x >= 30.0 * desktop.active_density, "minimum-size mini scene keeps an easy-to-hit resize corner")
	desktop._update_scene_toolbar_hover(mini_grip.get_center())
	_check(not desktop._scene_toolbar_window.visible, "the resize corner stays clear of the scene toolbar")
	drag.position = mini_grip.get_center()
	desktop._on_overlay_input(drag)
	var vertical_direction: int = -1 if desktop._resize_pivot.y == 1.0 else 1
	desktop._drag_resize(desktop._resize_start + Vector2i(0, vertical_direction * 10))
	_check(desktop._resizing and desktop._size_percent() >= desktop.Geometry.MIN_SIZE_PERCENT + 2,
		"a short vertical drag enlarges the smallest mini scene")
	desktop._finish_resize()
	desktop._size_reset.pressed.emit()
	desktop._set_layout(desktop.Layout.ROOM)
	desktop._select_menu(desktop.Action.PASSTHROUGH)
	_check(not root.mouse_passthrough, "passthrough remains off without a recovery menu")
	desktop._select_menu(desktop.Action.VISIBILITY)
	_check(not room.visible and room.clock.is_stopped(), "hide stops the animation")
	desktop._select_menu(desktop.Action.VISIBILITY)
	_check(room.visible and not room.clock.is_stopped(), "show resumes the animation")
	var sound_before_cover: bool = desktop.action_sounds
	desktop._set_action_sounds(false)
	desktop._occluded = true
	desktop._apply_visibility()
	_check(desktop.effective_visible and not room.visible and room.clock.is_stopped()
		and Engine.max_fps == 10, "covering a muted room suspends animation without changing user visibility")
	desktop._set_action_sounds(true)
	_check(not room.visible and not room.clock.is_stopped(), "covered scenes can still play audio")
	desktop._occluded = false
	desktop._apply_visibility()
	desktop._set_action_sounds(sound_before_cover)
	_check(room.visible and not room.clock.is_stopped() and Engine.max_fps == 30, "exposing the room resumes animation")
	desktop.system_state = Policy.FULLSCREEN
	desktop._apply_visibility()
	_check(not room.visible and room.clock.is_stopped() and Engine.max_fps == 10, "full screen reduces work")
	desktop._set_hide_in_fullscreen(false)
	_check(room.visible and not room.clock.is_stopped(), "user can allow overlay in full screen")
	desktop.system_state = Policy.SESSION_UNAVAILABLE | Policy.FULLSCREEN
	desktop._apply_visibility()
	_check(not room.visible and room.clock.is_stopped(), "session sleep overrides full screen preference")
	desktop._select_menu(desktop.Action.VISIBILITY)
	desktop.system_state = 0
	desktop._apply_visibility()
	_check(not room.visible, "wake preserves manual hiding")
	desktop._select_menu(desktop.Action.VISIBILITY)
	_check(room.visible and Engine.max_fps == 30, "explicit show restores frame limit")
	desktop._show_settings()
	tab_bar.current_tab = 0
	var overview = desktop.overview_panel
	var original_character: int = desktop.character
	var original_scene: int = desktop.theme
	var front: Texture2D = overview._portrait.texture
	for index in 2:
		var source: Image = desktop.Resident.DEPTH_WALK[index][0].get_image()
		var edge := mini(source.get_width(), source.get_height())
		var crop := source.get_region(Rect2i(0, 0, edge, edge))
		_check(desktop.Choices.portrait(index).get_image().get_data() == crop.get_data(),
			"portrait preserves the original front-facing crop")
	room.route.snap_to(desktop.Apartment.DESK_SEAT)
	desktop._show_activity(desktop.Activity.VIDEO)
	room.route.advance(10.0)
	desktop._set_room_theme(desktop.Themes.Style.OFFICE)
	_check(overview._portrait.texture == front,
		"the front portrait stays fixed through actions, walking and scene changes")
	desktop._set_character(1 - original_character)
	_check(overview._portrait.texture == desktop.Choices.portrait(1 - original_character) and overview._portrait.texture != front,
		"switching residents shows the other front portrait")
	desktop._set_character(original_character)
	desktop._set_room_theme(original_scene)
	desktop._close_settings()
	_check_sampling(desktop)
	_check_status_shortcuts(desktop)
	_check_history(desktop)
	await _check_foreground_status(desktop)
	await _check_scene_toolbar(desktop)
	_check_temporary_break(desktop)
	_check_desktop_scene_switch(desktop)
	_check_scene_interactions(desktop)
	_check_furnishing_interactions(desktop)
	_check_window_interaction(desktop)
	_check_small_targets(desktop)
	for failure in failures:
		push_error(failure)
	print("Desktop state: ", "PASS" if failures.is_empty() else "FAIL")
	quit(0 if failures.is_empty() else 1)


func _check_scene_toolbar(desktop: Node) -> void:
	desktop._set_action_sounds(false)
	var bar: PanelContainer = desktop._scene_toolbar
	var bar_window: Window = desktop._scene_toolbar_window
	var scene_bounds := Rect2i(root.position, root.size)
	var saved_usable: Rect2i = desktop.active_usable
	desktop.active_usable = scene_bounds.grow(740)
	desktop._place_scene_toolbar()
	_check(not bar_window.visible, "scene toolbar starts hidden")
	var center: Vector2 = desktop._scene_toolbar_activation_area(true).get_center()
	var approaching: Vector2 = center - Vector2(0, 60) * desktop.active_density
	var distant: Vector2 = center - Vector2(0, 300) * desktop.active_density
	_check(is_equal_approx(desktop._scene_toolbar_poll_interval(approaching), 0.04) and
		is_equal_approx(desktop._scene_toolbar_poll_interval(distant), 0.12),
		"the hidden toolbar polls quickly near the scene and slows down farther away")
	desktop._update_scene_toolbar_hover(center - Vector2(0, 15) * desktop.active_density)
	_check(bar_window.visible and bar.size.x > 100 and absf(center.x - root.size.x * 0.5) <= 1.0
		and bar_window.position.y + bar_window.size.y < root.position.y,
		"approaching the top edge from outside reveals the toolbar")
	_check(is_equal_approx(desktop._scene_toolbar_poll_interval(distant), 0.04),
		"the visible toolbar polls quickly to detect leaving it")
	desktop._update_scene_toolbar_hover(Vector2(bar_window.position - root.position) + Vector2(bar_window.size) * 0.5)
	_check(bar_window.visible, "the toolbar stays open while crossing the gap")
	var row: HBoxContainer = bar.get_child(0)
	var character_button: Button = row.get_node("character")
	for button: Button in row.get_children():
		_check(button.text.is_empty() and button.icon != null and not str(button.get_meta(&"hover_title")).is_empty(),
			"toolbar buttons use a compact icon with a hover label")
		_check(button.custom_minimum_size == Vector2(36, 36) and button.icon.get_width() == 48
			and button.get_theme_constant(&"icon_max_width") == 24,
			"toolbar buttons have larger targets and sharper Retina icons")
	var retina_size: Vector2i = bar.fit(1000, 2.0)
	_check(retina_size.y >= 2 * 36 and bar.scale == Vector2(2, 2),
		"the enlarged toolbar keeps its logical size at Retina scale")
	_check(bar.fit(220, 2.0).x <= 220, "the enlarged toolbar still fits restricted screen space")
	desktop._place_scene_toolbar()
	var hint_window: Window = desktop._toolbar_hint
	for button_name in ["weather", "sound"]:
		var button: Button = row.get_node(button_name)
		var target: Rect2i = desktop._shortcut_bounds(button)
		var pointer := Vector2(target.get_center() - root.position)
		desktop._update_scene_toolbar_hover(pointer)
		desktop._toolbar_hint_since = Time.get_ticks_msec() - 500
		desktop._update_scene_toolbar_hover(pointer)
		var hint_rect := Rect2i(hint_window.position, hint_window.size)
		_check(hint_window.visible and hint_window.mouse_passthrough
			and not hint_rect.intersects(Rect2i(bar_window.position, bar_window.size))
			and absi(hint_rect.get_center().x - target.get_center().x) <= 1,
			"each hover title is centered on its own button outside the toolbar")
	desktop._update_toolbar_hint("")
	var original_character: int = desktop.character
	var original_activity: int = desktop.activity
	var original_automatic: bool = desktop.automatic
	var original_tooltip: String = character_button.get_meta(&"hover_title")
	character_button.pressed.emit()
	_check(character_button.icon != null and desktop.character != original_character
		and desktop.room.resident.character == desktop.character and desktop.character_choices.selected == desktop.character,
		"the character shortcut changes the scene resident and the settings selection")
	_check(character_button.get_meta(&"hover_title") != original_tooltip and desktop.activity == original_activity
		and desktop.automatic == original_automatic, "changing the resident preserves the current action and control mode")
	character_button.pressed.emit()
	_check(desktop.character == original_character, "pressing again switches back to the original resident")
	var original_pet: int = desktop.companion
	row.get_node("pet").pressed.emit()
	_check(desktop._scene_pets.visible and desktop._scene_pets.item_count == 4
		and desktop._scene_pets.is_item_checked(original_pet), "pet shortcut lists the current option after the character switch")
	desktop._scene_pets.id_pressed.emit(desktop.Companion.NONE)
	_check(desktop.companion_choices.selected == desktop.Companion.NONE and row.get_node("pet").visible,
		"the pet shortcut can remove companions and stays available to restore them")
	desktop._scene_pets.id_pressed.emit(desktop.Companion.DOG)
	_check(desktop.companion == desktop.Companion.DOG, "pet shortcut applies the selected companion")
	desktop._scene_pets.hide()
	desktop._set_companion(original_pet)
	var mode_button: Button = row.get_node("mode")
	_check(mode_button.disabled == not desktop.ActivityTracker.native_available(),
		"the mode switch reflects availability of app tracking")
	if not mode_button.disabled:
		desktop._set_automatic(true)
		desktop._auto_pose = desktop.Apartment.Pose.DESK_VIDEO
		desktop._show_activity(desktop.Activity.VIDEO)
		desktop._sync_scene_toolbar()
		var follow_icon := mode_button.icon
		_check(mode_button.get_meta(&"hover_title") == "切换到手动", "the tooltip identifies the mode switch")
		mode_button.pressed.emit()
		_check(not desktop.automatic and desktop.activity == desktop.Activity.VIDEO
			and desktop.room.apartment_pose == desktop.Apartment.Pose.DESK_VIDEO,
			"one click switches to manual without restarting the action or pose")
		_check(desktop._toolbar_hint_text == "已切到手动", "the shortcut confirms manual control")
		desktop._sync_scene_toolbar()
		_check(mode_button.icon != follow_icon and mode_button.get_meta(&"hover_title") == "按当前应用切换动作",
			"manual mode has its own icon and tooltip")
		mode_button.pressed.emit()
		_check(desktop.automatic and desktop.room.apartment_pose == desktop.Apartment.Pose.DESK_VIDEO
			and desktop._toolbar_hint_text == "已恢复跟随", "one click restores following with immediate feedback")
	row.get_node("activity").pressed.emit()
	var menu: PopupMenu = desktop._scene_actions
	var heading := 4 if desktop.automatic and not desktop._follow_paused else 3
	_check(menu.visible and menu.item_count == desktop._activity_options().size() + heading,
		"actions menu reuses the scene's available activities")
	_check(menu.get_item_text(menu.get_item_index(desktop.Activity.WORK)) == "专注工作"
		and desktop._activity_options()[desktop.Activity.WORK] == "专注",
		"the cabin shortcut uses the full work label without changing settings")
	var apartment_headings: Array[String] = []
	for index in menu.item_count:
		if menu.is_item_disabled(index) and not menu.is_item_separator(index):
			apartment_headings.append(menu.get_item_text(index))
	_check(apartment_headings == ["电脑", "沙发", "窗边和床铺"],
		"the apartment menu presents each category as a readable, non-selectable text row")
	var desk_video_id: int = desktop.ACTIVITY_TITLES.size() + desktop.Apartment.Pose.DESK_VIDEO - 1
	_check(menu.get_item_text(menu.get_item_index(desk_video_id)) == "看视频"
		and desktop.activity_choices.get_item_text(desktop.activity_choices.get_item_index(desk_video_id)) == "看视频",
		"grouped apartment actions share the shorter labels in the shortcut and settings")
	var target: Rect2i = desktop._scene_menu_rect(Rect2i(bar_window.position, bar_window.size), true,
		menu.size, desktop.active_usable)
	_check(menu.get_item_icon(menu.get_item_index(desktop.Activity.WORK)) != null
		and not scene_bounds.intersects(target) and desktop.active_usable.encloses(target),
		"the action menu uses illustrated rows and requests a position outside the scene")
	var short_screen := Rect2i(-1000, -200, 850, 500)
	var tall_scene := Rect2i(-420, -120, 240, 260)
	var top_bar := Rect2i(-400, -160, 200, 34)
	var bottom_bar := Rect2i(-400, 146, 200, 34)
	var popup_size := Vector2i(320, 240)
	for edge_bar: Rect2i in [top_bar, bottom_bar]:
		var floating_menu: Rect2i = desktop._scene_popup_rect(edge_bar, tall_scene, edge_bar == top_bar, popup_size, short_screen)
		_check(short_screen.encloses(floating_menu) and tall_scene.intersects(floating_menu)
			and floating_menu.size == popup_size,
			"a tall shortcut menu floats over the scene at its full size when neither side fits")
	var opposite_menu: Rect2i = desktop._scene_popup_rect(top_bar, tall_scene, true, Vector2i(200, 100), short_screen)
	_check(short_screen.encloses(opposite_menu) and opposite_menu.position.y > tall_scene.end.y,
		"the shortcut menu tries the other side of the scene before covering it")
	menu.id_pressed.emit(desktop.Activity.IDLE)
	_check(not desktop.automatic and desktop.activity == desktop.Activity.IDLE,
		"an action switches to manual and plays the selected activity")
	menu.hide()
	desktop._update_scene_toolbar_hover(center)
	row.get_node("weather").pressed.emit()
	var weather_menu: PopupMenu = desktop._scene_weather
	_check(weather_menu.visible, "weather choices are available from the scene")
	var local_id: int = desktop.WindowWeather.LABELS.size() + 1
	var local_index := weather_menu.get_item_index(local_id)
	_check(local_index >= 0 and weather_menu.is_item_disabled(local_index) == not desktop.weather.has_live_service(),
		"local weather keeps a visible entry even without a configured provider")
	for index in weather_menu.item_count:
		_check(not weather_menu.is_item_separator(index), "weather options have no standalone divider")
	if desktop.ActivityTracker.native_available():
		_check(ClassDB.class_call_static(desktop.ActivityTracker.NATIVE_CLASS, &"remove_window_shadow", 0) == 0,
			"the native shadow helper safely ignores a missing window")
	_check(weather_menu.get_item_icon(weather_menu.get_item_index(desktop.WindowWeather.Condition.SNOW)) != null,
		"weather choices have matching icons")
	_check(weather_menu.item_count == desktop.WindowWeather.MENU_ORDER.size() + 3,
		"the weather menu has only the weather controls and preview conditions")
	var weather = desktop.WindowWeather.Condition
	var rain_icon_bottom := 0
	for condition in [weather.LIGHT_RAIN, weather.MODERATE_RAIN, weather.HEAVY_RAIN]:
		var rain_icon := weather_menu.get_item_icon(weather_menu.get_item_index(condition))
		var bottom := rain_icon.get_image().get_used_rect().end.y
		_check(bottom > rain_icon_bottom, "rain intensity uses a distinct silhouette with progressively longer streaks")
		rain_icon_bottom = bottom
	weather_menu.id_pressed.emit(desktop.WindowWeather.Condition.SNOW)
	_check(desktop.weather.mode == desktop.WindowWeather.Mode.DEMO
		and desktop.weather.last_condition == desktop.WindowWeather.Condition.SNOW
		and desktop.weather_panel.current_demo == desktop.WindowWeather.Condition.SNOW
		and not desktop.automatic and desktop.activity == desktop.Activity.IDLE,
		"weather updates the scene and settings while preserving the current action")
	weather_menu.id_pressed.emit(desktop.WindowWeather.Condition.CLEAR)
	desktop.room._fireworks._start(42)
	desktop.room._start_fireworks_viewing()
	var before_switch: float = desktop.room._fireworks._elapsed
	var old_room: int = desktop.theme
	var old_mode: bool = desktop.automatic
	desktop.automatic = true
	desktop._break_started = 0.0
	desktop._set_room_theme(desktop.Themes.Style.OFFICE if old_room == desktop.Themes.Style.APARTMENT else desktop.Themes.Style.APARTMENT)
	_check(desktop.room.watching_fireworks and desktop.room._fireworks._elapsed == before_switch,
		"switching scenes in automatic mode joins the current show without replaying it")
	desktop._break_started = -1.0
	desktop.automatic = old_mode
	desktop._set_room_theme(old_room)
	weather_menu.id_pressed.emit(desktop.WindowWeather.Condition.SNOW)
	weather_menu.hide()
	var original_contact: String = desktop.weather.build_contact
	var original_city: String = desktop.weather.city
	var original_point: Vector2 = desktop.weather.coordinates
	var originally_chosen: bool = desktop.weather.has_city
	desktop.weather.build_contact = "weather@example.org"
	desktop._set_weather(desktop.WindowWeather.Mode.DEMO, weather.SNOW, "", Vector2.ZERO, false)
	desktop._select_scene_weather(local_id)
	_check(desktop.settings.visible and desktop.weather_panel.is_visible_in_tree()
		and desktop.weather_panel.current_mode == desktop.WindowWeather.Mode.LOCAL,
		"choosing local weather for the first time opens the location setup page")
	desktop._close_settings()
	desktop._set_weather(desktop.WindowWeather.Mode.DEMO, weather.SNOW, "北京", Vector2(39.9, 116.41), true)
	desktop._select_scene_weather(local_id)
	_check(not desktop.settings.visible and desktop.weather.mode == desktop.WindowWeather.Mode.LOCAL
		and desktop.weather.city == "北京", "local weather with a saved city resumes in one click")
	desktop.weather.build_contact = original_contact
	desktop._set_weather(desktop.WindowWeather.Mode.DEMO, weather.SNOW, original_city, original_point, originally_chosen)
	desktop.weather_panel.select_weather(desktop.WindowWeather.Mode.DEMO, weather.SNOW)
	var away := Vector2(root.size) * 0.5
	desktop._update_scene_toolbar_hover(away, 1000)
	desktop._update_scene_toolbar_hover(away, 1100)
	_check(bar_window.visible, "a brief departure does not collapse the toolbar")
	desktop._update_scene_toolbar_hover(center, 1150)
	desktop._update_scene_toolbar_hover(away, 1200)
	desktop._update_scene_toolbar_hover(away, 1300)
	_check(bar_window.visible, "returning to the activation area resets the hide delay")
	desktop._update_scene_toolbar_hover(away, 1500)
	_check(not bar_window.visible, "the toolbar hides after leaving the area")
	desktop._update_scene_toolbar_hover(desktop._scene_toolbar_activation_area(false).get_center())
	_check(bar_window.visible and bar_window.position.y > scene_bounds.end.y,
		"approaching the bottom edge reveals the toolbar below")
	desktop._hide_scene_toolbar()
	var recovery := StatusIndicator.new()
	desktop.status = recovery
	desktop._set_passthrough(true)
	await process_frame
	_check(desktop.passthrough, "click-through arms for the toolbar check")
	desktop._update_scene_toolbar_monitor()
	if desktop.native_desktop:
		_check(not desktop._scene_toolbar_timer.is_stopped(),
			"click-through keeps polling so the shortcut bar can appear")
	desktop._place_scene_toolbar()
	desktop._show_settings()
	var original_position: Vector2i = desktop.settings.position
	var top := root.position + Vector2i(center)
	var bottom := root.position + Vector2i(desktop._scene_toolbar_activation_area(false).get_center())
	desktop.settings.position = top - Vector2i(40, 40)
	desktop._poll_scene_toolbar(top, 0)
	_check(not bar_window.visible, "settings covering the trigger suppresses the toolbar")
	desktop.settings.position = scene_bounds.end + Vector2i(20, 20)
	desktop._poll_scene_toolbar(top, MOUSE_BUTTON_MASK_LEFT)
	_check(not bar_window.visible, "holding the mouse down does not open the toolbar")
	desktop._poll_scene_toolbar(top, 0)
	_check(bar_window.visible and bar_window.always_on_top,
		"click-through still reveals the toolbar beside open settings")
	desktop._open_scene_actions()
	_check(menu.visible and menu.always_on_top and not menu.transient,
		"scene action shortcuts open from the bar during click-through")
	menu.hide()
	desktop._hide_scene_toolbar()
	desktop._poll_scene_toolbar(bottom, 0)
	_check(bar_window.visible, "bottom edge also responds beside open settings")
	desktop._open_scene_weather()
	_check(weather_menu.visible and desktop.passthrough and (not desktop.native_desktop or root.mouse_passthrough), "weather menu preserves click-through")
	weather_menu.hide()
	desktop._hide_scene_toolbar()
	desktop.settings.position = original_position
	desktop._close_settings()
	desktop._set_passthrough(false)
	desktop.status = null
	recovery.free()
	desktop._hide_scene_toolbar()
	desktop.active_usable = Rect2i(scene_bounds.position - Vector2i(100, 4), scene_bounds.size + Vector2i(200, 800))
	desktop._place_scene_toolbar()
	desktop._update_scene_toolbar_hover(center)
	_check(bar_window.visible and bar_window.position.y > scene_bounds.end.y,
		"a scene close to the top of its display reveals the toolbar below")
	desktop._hide_scene_toolbar()
	desktop.active_usable = saved_usable
	desktop._place_scene_toolbar()
	desktop._set_room_theme(desktop.Themes.Style.OFFICE)
	var office_video_index: int = desktop.activity_choices.get_item_index(desktop.Activity.VIDEO)
	_check(desktop.activity_choices.get_item_text(office_video_index) == "看视频"
		and desktop._action_title(desktop.Activity.VIDEO) == "电脑看视频",
		"office choices use the grouped label while activity history retains context")
	var previous_layout: int = desktop.layout
	var office = desktop.room.OfficeArt
	var room = desktop.room
	desktop._set_layout(desktop.Layout.ROOM)
	desktop.active_usable = Rect2i(root.position, root.size).grow(740)
	desktop._place_scene_toolbar()
	desktop._update_scene_toolbar_hover(desktop._scene_toolbar_activation_area(true).get_center())
	desktop._open_scene_actions()
	var office_headings: Array[String] = []
	for index in menu.item_count:
		if menu.is_item_disabled(index) and not menu.is_item_separator(index):
			office_headings.append(menu.get_item_text(index))
	_check(office_headings == ["工位", "电脑娱乐", "休息区"],
		"the office menu presents all three category titles")
	var menu_work: int = menu.get_item_index(desktop.Activity.WORK)
	_check(menu_work >= 0 and menu.get_item_text(menu_work) == "专注工作",
		"the office shortcut menu uses the full focus action label")
	var menu_sofa: int = menu.get_item_index(desktop.Activity.REST)
	var menu_eyes_closed: int = menu.get_item_index(desktop.Activity.SLEEP)
	_check(menu_sofa > 0 and menu_eyes_closed == menu_sofa + 1
		and menu.get_item_text(menu_sofa - 1) == "休息区"
		and menu.get_item_text(menu_sofa) == "沙发小憩"
		and menu.get_item_text(menu_eyes_closed) == "闭眼休息",
		"the two office rest actions sit together under the rest heading")
	menu.hide()
	desktop._hide_scene_toolbar()
	desktop.active_usable = saved_usable
	desktop._place_scene_toolbar()
	desktop._set_activity(desktop.Activity.WORK)
	room._process(8.0)
	var sleep_index: int = desktop.activity_choices.get_item_index(desktop.Activity.SLEEP)
	desktop.activity_choices.item_selected.emit(sleep_index)
	_check(room.route.position == office.seat_for(room.resident.character) and not room.route.is_moving(),
		"choosing closed-eye rest leaves the office resident seated at their desk")
	var sofa_index: int = desktop.activity_choices.get_item_index(desktop.Activity.REST)
	desktop.activity_choices.item_selected.emit(sofa_index)
	_check(room.route.is_moving() and room.route.goal == office.SOFA_REST,
		"choosing sofa rest sends the office resident to the sofa")
	room._process(8.0)
	room._process(1.0)
	_check(office.rest_pose(room.office.sofa_rest_seconds) == 3,
		"the office resident lies down when they reach the sofa")
	desktop._set_layout(desktop.Layout.STRIP)
	_check(desktop.activity_choices.get_item_index(desktop.Activity.REST) >= 0
		and desktop.activity_choices.get_selected_id() == desktop.Activity.REST
		and room.route.position == office.SOFA_REST and room._backdrop_key() == desktop.Activity.REST,
		"the compact office keeps sofa rest selected and shows its own sofa view")
	desktop._set_layout(previous_layout)
	desktop._set_room_theme(desktop.Themes.Style.APARTMENT)
	var settings_style := preload("res://scripts/settings_theme.gd")
	var saved_settings_theme: Theme = desktop.settings.theme
	for dark_mode: bool in [false, true]:
		var style: Theme = settings_style.make(dark_mode)
		for control: StringName in [&"Button", &"OptionButton", &"CheckButton"]:
			_check(style.get_color(&"font_hover_pressed_color", control) == style.get_color(&"font_color", control),
				"%s selected hover keeps the palette foreground" % control)
		desktop.settings.theme = style
		var action_popup: PopupMenu = desktop.activity_choices.get_popup()
		var heading_color := action_popup.get_theme_color(&"font_separator_color")
		var panel: StyleBoxFlat = action_popup.get_theme_stylebox(&"panel")
		var heading_light := heading_color.srgb_to_linear().get_luminance()
		var panel_light := panel.bg_color.srgb_to_linear().get_luminance()
		var contrast := (maxf(heading_light, panel_light) + 0.05) / (minf(heading_light, panel_light) + 0.05)
		_check(style.has_color(&"font_separator_color", &"PopupMenu") and contrast >= 4.5,
			"manual action category labels contrast with the popup background in both settings themes")
		for popup: PopupMenu in [action_popup, desktop.anchor_choices.get_popup(),
				desktop.history_panel._day_choices.get_popup(), desktop.weather_panel._mode.get_popup()]:
			var selected := popup.get_theme_icon(&"radio_checked").get_image()
			var empty := popup.get_theme_icon(&"radio_unchecked").get_image()
			_check(selected.get_size() == empty.get_size() and not selected.is_invisible() and empty.is_invisible(),
				"settings dropdowns display only the selected mark without shifting unselected labels")
		var switch_on := style.get_icon(&"checked", &"CheckButton").get_image()
		var switch_off := style.get_icon(&"unchecked", &"CheckButton").get_image()
		var switch_disabled := style.get_icon(&"checked_disabled", &"CheckButton").get_image()
		var rail := switch_on.get_pixel(24, 14)
		var expected := settings_style.DARK_INDICATOR if dark_mode else Color("#418067")
		_check(rail.is_equal_approx(expected) and rail != switch_off.get_pixel(24, 14)
			and rail != switch_disabled.get_pixel(24, 14), "switch rail matches theme and distinguishes disabled and off")
		var accent := Color("#93c7ff" if dark_mode else "#285f4e")
		var primary: StyleBoxFlat = style.get_stylebox("normal", "PrimaryButton")
		_check(primary.bg_color == (accent if dark_mode else Color("#2c604f")), "primary button palette")
		_check(style.get_color("font_color", "LinkButton") == accent and
			style.get_color("caret_color", "LineEdit") == accent, "link and caret palette")
		for control in ["LineEdit", "TextEdit"]:
			var focus_ring: StyleBoxFlat = style.get_stylebox("focus", control)
			_check(focus_ring.border_color == accent, "input focus palette")
		for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
			var thumb: StyleBoxFlat = style.get_stylebox(state, "VScrollBar")
			_check(thumb.bg_color == Color(accent, 0.44 if state == "grabber" else 0.72), "scrollbar palette")
		if dark_mode:
			_check(style.get_color("font_color", "ActivityLabel") == Color("#a8dfc7"), "keep green activity status")
			var colors := [Color("#aed1a1"), Color("#dec492"), Color("#a2c9e2")]
			for i in colors.size():
				_check(style.get_color("fill", settings_style.METRIC_STYLES[i]) == colors[i], "preserve metric colors")
		var volume_sliders := 0
		for slider: HSlider in desktop.settings.find_children("*", "HSlider", true, false):
			var volume := slider.theme_type_variation == &"VolumeSlider"
			if volume:
				volume_sliders += 1
			var fill: StyleBoxFlat = slider.get_theme_stylebox("grabber_area")
			var highlight: StyleBoxFlat = slider.get_theme_stylebox("grabber_area_highlight")
			_check(fill.bg_color == (accent if dark_mode else Color("#488268")), "size and volume slider palette")
			_check(highlight.bg_color == (accent.lightened(0.2) if dark_mode else accent), "slider interaction palette")
		_check(volume_sliders == 4, "all four volume controls share the volume theme")
		var handle := style.get_icon(&"grabber", &"HSlider").get_image().get_used_rect()
		_check(handle.size.y > handle.size.x, "settings sliders use a slim vertical handle")
	desktop.settings.theme = saved_settings_theme


func _check_temporary_break(desktop: Node) -> void:
	var original_history = desktop.history
	desktop.history = desktop.History.new()
	desktop.history.storage = ""
	desktop.history.enabled = true
	desktop._set_automatic(true)
	desktop._show_activity(desktop.Activity.WORK)
	desktop._select_scene_activity(desktop.TEMPORARY_BREAK_ID)
	_check(desktop.automatic and desktop.activity == desktop.Activity.IDLE and not desktop._temporary_break.is_stopped(),
		"temporary break goes to the window without disabling follow mode")
	var rules: Dictionary = desktop.tracker.rules.duplicate()
	desktop.tracker.rules["com.example.breaktest"] = desktop.Activity.VIDEO
	desktop._observe_sample("com.example.breaktest", 0.0, 1000.0)
	desktop._observe_sample("com.example.breaktest", 0.0, 1020.0)
	desktop._observe_sample("com.example.breaktest", 0.0, 1021.0)
	desktop._observe_sample("", 0.0, 1022.0)
	_check(desktop.activity == desktop.Activity.IDLE and desktop._activity_after_break == desktop.Activity.VIDEO,
		"foreground changes are recorded without interrupting the break")
	var totals: Array = desktop.history.totals_for(Time.get_date_string_from_system())
	_check(is_equal_approx(totals[desktop.Categories.Leaf.IDLE], 2.0)
		and totals[desktop.Categories.Leaf.WORK] == 0.0 and totals[desktop.Categories.Leaf.TV] == 0.0,
		"temporary rest time counts toward the visible rest action, even on the desktop")
	desktop._temporary_break.timeout.emit()
	_check(desktop.automatic and desktop.activity == desktop.Activity.VIDEO and desktop._temporary_break.is_stopped(),
		"the break ends by following the latest foreground activity")
	desktop._select_scene_activity(desktop.TEMPORARY_BREAK_ID)
	desktop._select_scene_activity(desktop.TEMPORARY_BREAK_ID)
	_check(desktop.automatic and desktop.activity == desktop.Activity.VIDEO and desktop._temporary_break.is_stopped(),
		"the same menu item resumes following early")
	desktop._observe_sample("com.example.breaktest", 0.0, 1030.0)
	desktop._observe_sample("com.example.breaktest", 0.0, 1050.0)
	desktop._select_scene_activity(desktop.TEMPORARY_BREAK_ID)
	desktop._observe_sample("", 0.0, 1051.0)
	desktop._observe_sample("", 0.0, 1071.0)
	desktop._finish_temporary_break()
	_check(desktop.automatic and desktop.activity == desktop.Activity.IDLE,
		"ending a break on the desktop keeps the character away from the old foreground app")
	desktop._select_scene_activity(desktop.TEMPORARY_BREAK_ID)
	desktop._set_activity(desktop.Activity.WORK)
	_check(not desktop.automatic and desktop.activity == desktop.Activity.WORK and desktop._temporary_break.is_stopped(),
		"explicitly selecting a manual action cancels the break")
	desktop.tracker.rules = rules
	desktop.history = original_history


func _check_desktop_scene_switch(desktop: Node) -> void:
	desktop._set_room_theme(desktop.Themes.Style.APARTMENT)
	desktop._set_automatic(true)
	desktop._auto_pose = desktop.Apartment.Pose.DEFAULT
	desktop._show_activity(desktop.Activity.GAME)
	var now := Time.get_ticks_msec() / 1000.0
	desktop._break_started = now
	desktop._next_break_action_at = now + 60.0
	desktop._set_room_theme(desktop.Themes.Style.OFFICE)
	_check(desktop.activity in [desktop.Activity.IDLE, desktop.Activity.REST],
		"switching scenes during a random desktop break does not move the character to the office computer")
	desktop._set_activity(desktop.Activity.WORK)


func _check_scene_interactions(desktop: Node) -> void:
	var room = desktop.room
	desktop._set_room_theme(desktop.Themes.Style.APARTMENT)
	desktop._set_layout(desktop.Layout.ROOM)
	desktop._set_companion(desktop.Companion.BOTH)
	desktop._set_activity(desktop.Activity.WORK)
	room.route.snap_to(desktop.Apartment.DESK_SEAT)
	room.apartment_cat.route.snap_to(Vector2(35, 84))
	room.apartment_dog.route.snap_to(Vector2(63, 85))
	var dog_point: Vector2 = room.to_global(room._scene_pet_foot(room.apartment_dog) - Vector2(0, 6))
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = dog_point
	click.pressed = true
	desktop._on_overlay_input(click)
	_check(not desktop.dragging and room._greeted_pet == null, "pressing a pet waits for release without dragging")
	var motion := InputEventMouseMotion.new()
	motion.position = dog_point + Vector2(18, 0) * desktop.active_density
	desktop._on_overlay_input(motion)
	click.pressed = false
	desktop._on_overlay_input(click)
	_check(room._greeted_pet == null, "moving off a pet during a press cancels the click")
	click.pressed = true
	desktop._on_overlay_input(click)
	click.pressed = false
	desktop._on_overlay_input(click)
	_check(room._greeted_pet == room.apartment_dog and room._pet_visit == null and not room.route.is_moving(),
		"only the clicked pet responds without interrupting the resident")
	room._process(room.GREETING_SECONDS + 0.1)
	_check(room._greeted_pet == null and room.apartment_dog.greeting < 0, "the pet response ends on its own")

	desktop._set_layout(desktop.Layout.STRIP)
	room.apartment_dog.route.snap_to(Vector2(217, 85))
	_check(room.scene_touch_at(Vector2(217, 79)) == room.SceneTouch.NONE, "off-camera pets do not intercept clicks")
	room.apartment_cat.route.snap_to(Vector2(77, 84))
	var cat_foot: Vector2 = room._scene_pet_foot(room.apartment_cat)
	_check(room.scene_touch_at(cat_foot - Vector2(0, 6)) == room.SceneTouch.CAT,
		"mini pets use their visible position on the compact floor")
	click.position = room.to_global(cat_foot - Vector2(0, 6))
	click.pressed = true
	var origin: Vector2i = desktop.overlay.position
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	desktop._on_overlay_input(click)
	motion.position = click.position + Vector2(2, 0)
	desktop._on_overlay_input(motion)
	_check(not desktop.dragging and desktop._pressed_scene_touch == room.SceneTouch.CAT,
		"minor pointer jitter keeps a pet click")
	motion.position = click.position + Vector2(24, 16)
	desktop._on_overlay_input(motion)
	_check(desktop.dragging and desktop._touch_drag and desktop._pressed_scene_touch == room.SceneTouch.NONE,
		"moving beyond the click threshold drags the compact room from a pet")
	click.pressed = false
	desktop._on_overlay_input(click)
	_check(not desktop._touch_drag and room._greeted_pet == null, "drag release never greets a pet")
	desktop._settle_position()
	desktop._set_position(origin)
	click.pressed = true
	desktop._set_position_locked(true)
	desktop._on_overlay_input(click)
	motion.position = click.position + Vector2(24, 16)
	desktop._on_overlay_input(motion)
	_check(not desktop.dragging, "locked pet targets cannot move the compact room")
	desktop._set_position_locked(false)
	desktop._pressed_scene_touch = room.SceneTouch.NONE
	for style: int in [desktop.Themes.Style.APARTMENT, desktop.Themes.Style.OFFICE]:
		desktop._set_room_theme(style)
		for layout in [desktop.Layout.ROOM, desktop.Layout.STRIP]:
			desktop._set_layout(layout)
			var mug: Rect2
			if style == desktop.Themes.Style.OFFICE:
				var size: Vector2i = room.layout_size(layout, style)
				mug = room.OfficeArt.desk_mug_rect(size, room.resident.character)
				var coworker_mug: Rect2 = room.OfficeArt.desk_mug_rect(size, 1 - room.resident.character)
				_check(room.scene_touch_at(coworker_mug.get_center()) == room.SceneTouch.NONE,
					"the office cup controls only the selected resident")
			else:
				var spot: Rect2i = room._apartment_cup_spot(room.APARTMENT_DESKS[layout])
				mug = room.ApartmentWater.desk_mug_rect(room.resident.character, Rect2(spot))
			_check(room.scene_touch_at(mug.get_center()) == room.SceneTouch.MUG,
				"the cup is clickable in both scenes and layouts")
			motion.position = room.to_global(Vector2(mug.end.x + 2.4, mug.get_center().y))
			motion.button_mask = 0
			desktop._on_overlay_input(motion)
			_check(room._scene_hover == room.SceneTouch.MUG and room.desk_sip < 0.0,
				"the wider cup target shows feedback without drinking")
			motion.button_mask = MOUSE_BUTTON_MASK_LEFT
			desktop._on_overlay_input(motion)
			_check(room._scene_hover == room.SceneTouch.NONE and room.desk_sip < 0.0,
				"moving with the button held shows no feedback and does not drink")
			room.activate_scene_touch(room.SceneTouch.MUG)
			_check(room.desk_sip == 0.0 and not room._at_typing_desk() and desktop.activity == desktop.Activity.WORK,
				"sipping pauses keyboard motion while preserving the current activity")
			if style == desktop.Themes.Style.OFFICE:
				var office = room.OfficeArt
				var seat: Vector2 = room.route.position
				room._process(office.DESK_SIP_PICKUP * 0.5)
				_check(not office._desk_sip_seated(room.desk_sip) and not office.desk_sip_holds_cup(room.desk_sip),
					"the office resident gets up before taking the mug")
				room._process(office.DESK_SIP_RAISE)
				_check(office.desk_sip_holds_cup(room.desk_sip) and office._desk_sip_pose(room.desk_sip) == 1
					and room.office.selected_screen_awake, "the resident takes a sip while the monitor stays on")
				room._process(office.DESK_SIP_SIT - room.desk_sip + 0.01)
				_check(office._desk_sip_seated(room.desk_sip) and not office.desk_sip_holds_cup(room.desk_sip)
					and room.route.position == seat, "the resident returns the mug before settling in the chair")
				room._process(office.DESK_SIP_SECONDS - room.desk_sip + 0.01)
			else:
				room._process(room.DESK_SIP_SECONDS + 0.1)
			_check(room.desk_sip < 0.0 and room._at_typing_desk(), "the resident resumes work after the sip")


func _check_furnishing_interactions(desktop: Node) -> void:
	var room = desktop.room
	desktop._set_room_theme(desktop.Themes.Style.APARTMENT)
	desktop._set_layout(desktop.Layout.ROOM)
	desktop._set_activity(desktop.Activity.REST)
	for pet in [room.apartment_cat, room.apartment_dog]:
		pet.set_asleep(true)
	_check(room.scene_touch_at(room._bowl_rect(false).get_center()) == room.SceneTouch.FOOD_BOWL
		and room.scene_touch_at(room._bowl_rect(true).get_center()) == room.SceneTouch.WATER_BOWL,
		"both visible bowls have separate click targets")
	room.activate_scene_touch(room.SceneTouch.WATER_BOWL)
	room.activate_scene_touch(room.SceneTouch.WATER_BOWL)
	room._offer_requested_meal()
	var meal: int = room.ApartmentPet.Meal.WATER
	_check(room._requested_meals == [meal] and room.apartment_cat.is_sleeping(), "refilling queues once without waking pets")
	desktop._set_activity(desktop.Activity.WORK)
	room.route.snap_to(desktop.Apartment.DESK_SEAT)
	room.apartment_cat.route.snap_to(Vector2(121, 84))
	room.apartment_dog.route.snap_to(Vector2(52, 85))
	room._offer_requested_meal()
	_check(room._requested_meals.is_empty() and room.apartment_cat.reserved_meal() == meal
		and room.apartment_dog.reserved_meal() != meal, "the nearest available pet heads to the requested bowl")
	room.apartment_cat.route.advance(5.0)
	_check(room.apartment_cat.current_meal() == meal, "the pet starts the existing drinking animation on arrival")

	room.activate_scene_touch(room.SceneTouch.FOOD_BOWL)
	desktop._set_companion(desktop.Companion.NONE)
	desktop._rebuild_menu()
	_check(not room.has_pet_bowls() and room._requested_meals.is_empty() and room._bowl_fill == [0.0, 0.0],
		"removing pets clears an active drink and queued food")
	_check(desktop.desktop_menu.get_item_index(desktop.Action.PET_COMPANION) < 0 and not room.pet_apartment_companion(),
		"no petting command or visit without companions")
	for frame in 300:
		room._process(1.0 / 30)
	for pet in [room.apartment_cat, room.apartment_dog]:
		_check(pet.presence == room.ApartmentPet.Presence.HIDDEN, "no pets remain in either layout")
	for water in [false, true]:
		var target: int = room.SceneTouch.WATER_BOWL if water else room.SceneTouch.FOOD_BOWL
		_check(room.scene_touch_at(room._bowl_rect(water).get_center()) != target
			and not room.activate_scene_touch(target), "hidden bowls cannot be refilled")
	desktop._set_layout(desktop.Layout.STRIP)
	_check(room.companion == desktop.Companion.NONE and not room.has_pet_bowls(), "mini retains no pets")
	desktop._set_layout(desktop.Layout.ROOM)
	desktop._set_companion(desktop.Companion.BOTH)
	for frame in 150:
		room._process(1.0 / 30)
	_check(room.has_pet_bowls() and room.scene_touch_at(room._bowl_rect(true).get_center()) == room.SceneTouch.WATER_BOWL,
		"bringing companions back restores their bowls")

	var apartment_lamp: Rect2i = room._apartment_desk_rect(room.APARTMENT_DESKS[room.layout], room.APARTMENT_DESK_LAMP)
	_check(room.scene_touch_at(Vector2(apartment_lamp.get_center())) == room.SceneTouch.LEFT_LAMP,
		"the apartment desk lamp uses its drawn position")
	var before: bool = room.desk_lamp_on(0)
	var ambient: bool = room.lights_on
	room.activate_scene_touch(room.SceneTouch.LEFT_LAMP)
	_check(room.desk_lamp_on(0) != before and room.lights_on == ambient, "the lamp toggles without changing ambient lighting")
	desktop._set_room_theme(desktop.Themes.Style.OFFICE)
	for layout in [desktop.Layout.ROOM, desktop.Layout.STRIP]:
		desktop._set_layout(layout)
		var size: Vector2i = room.layout_size(layout, room.theme)
		for index in 2:
			var target: int = room.scene_touch_at(room.OfficeArt.desk_lamp_rect(size, index).get_center())
			var other_before: bool = room.desk_lamp_on(1 - index)
			var previous: bool = room.desk_lamp_on(index)
			_check(target == (room.SceneTouch.LEFT_LAMP if index == 0 else room.SceneTouch.RIGHT_LAMP),
				"each office lamp has its own target in full and mini layouts")
			room.activate_scene_touch(target)
			_check(previous != room.desk_lamp_on(index) and other_before == room.desk_lamp_on(1 - index),
				"each office lamp toggles independently")
		var coworker = room.office.coworker
		var coworker_foot: Vector2 = coworker.route.position
		var coworker_target: Rect2 = room.office.coworker_greeting_rect(size, room.resident.character)
		_check(room.scene_touch_at(coworker_target.get_center()) == room.SceneTouch.COWORKER,
			"the seated coworker is clickable")
		room.activate_scene_touch(room.SceneTouch.COWORKER)
		_check(room.office.greeting_remaining > 0.0 and coworker.route.position == coworker_foot
			and desktop.activity == desktop.Activity.WORK, "greeting starts in place without changing the user's activity")
		room.office.tick_people(room.route, room.activity, room.resident.character, 1.6, layout == desktop.Layout.ROOM)
		_check(room.office.greeting_remaining == 0.0, "the greeting ends on its own")


func _check_window_interaction(desktop: Node) -> void:
	var room = desktop.room
	desktop._set_room_theme(desktop.Themes.Style.APARTMENT)
	desktop._set_layout(desktop.Layout.ROOM)
	desktop._set_activity(desktop.Activity.WORK)
	var glass: Vector2 = room._window_touch_rect().get_center()
	_check(room.scene_touch_at(glass) != room.SceneTouch.WINDOW, "window clicks leave work alone")
	desktop._set_activity(desktop.Activity.IDLE)
	room.route.snap_to(desktop.Apartment.DESK_SEAT)
	_check(room.scene_touch_at(glass) == room.SceneTouch.WINDOW, "idle residents respond to clicks on the glass")
	room.activate_scene_touch(room.SceneTouch.WINDOW)
	room._process(0.05)
	_check(room.route.goal == desktop.Apartment.WINDOW_STAND and room.route.is_moving()
		and room._window_look_remaining == room.WINDOW_LOOK_SECONDS, "watching waits for the resident to reach the window")
	room.route.advance(10.0)
	room._process(0.72)
	room.set_weather(room.Conditions.CLEAR)
	_check(room._window_look_angle() > 0.0, "clear weather uses the upward glance")
	room.set_weather(room.Conditions.LIGHT_RAIN)
	_check(room._window_look_angle() < 0.0, "rain uses the closer look")
	room._process(room.WINDOW_LOOK_SECONDS)
	_check(room._window_look_remaining == 0.0 and desktop.activity == desktop.Activity.IDLE, "the reaction ends without changing activity")
	desktop._set_layout(desktop.Layout.STRIP)
	_check(room.scene_touch_at(room._window_touch_rect().get_center()) == room.SceneTouch.WINDOW,
		"the mini window responds when it is visible")
	room.activate_scene_touch(room.SceneTouch.WINDOW)
	desktop._set_activity(desktop.Activity.REST)
	_check(room._window_look_remaining == 0.0, "rest clears a pending look at the window")


func _check_foreground_status(desktop: Node) -> void:
	if not desktop.ActivityTracker.native_available():
		return
	desktop.tracker.reset()
	desktop._show_activity(desktop.Activity.WORK)
	desktop._observe_sample("Com.Example.Client", 0.0, 800.0, "Example Client")
	_check(desktop.overview_panel._tracking_summary.text.begins_with("Example Client")
		and desktop.overview_panel._tracking_hint.text.contains("未识别"), "overview explains an unrecognized app")
	var other: TextEdit = desktop.tracking_panel._fields[desktop.Activity.GAME]
	other.text = "com.example.draft"
	desktop._show_settings()
	desktop.overview_panel.rule_requested.emit()
	await process_frame
	await process_frame
	_check(desktop._quick_rule.visible and not desktop.settings_tabs.visible
		and desktop._quick_rule_id == "com.example.client",
		"the app rule opens inside the same settings window")
	var editor: Rect2 = desktop._quick_rule.get_global_rect()
	_check(editor.encloses(desktop._quick_rule_choices.get_global_rect())
		and editor.encloses(desktop._quick_rule_save.get_global_rect())
		and desktop._quick_rule_choices.size.y >= 36,
		"the rule editor contains the action selector and save button")
	desktop._quick_rule_choices.select(desktop._quick_rule_choices.get_item_index(desktop.Activity.VIDEO))
	desktop._quick_rule_save.pressed.emit()
	_check(desktop.settings_tabs.visible and not desktop._quick_rule.visible,
		"saving returns to the preferences tabs")
	desktop._close_settings()
	_check(desktop.tracker.rules.get("com.example.client") == desktop.Activity.VIDEO
		and other.text == "com.example.draft", "quick rule saves the pending app without overwriting other drafts")
	desktop._observe_sample("Com.Example.Client", 0.0, 801.0, "Example Client")
	_check(desktop.overview_panel._tracking_hint.text.contains("等待切换"), "overview shows the debounced target")
	desktop._observe_sample("Com.Example.Client", 0.0, 806.0, "Example Client")
	_check(desktop.overview_panel._tracking_hint.text.contains("自定义")
		and desktop.timeline.entries().back().title == "电脑看视频", "custom app rule applies and records its detailed action")
	desktop._set_activity(desktop.Activity.WORK)
	desktop._show_settings()
	_check(not desktop._capture_follow_test_sample("", ""), "the desktop is not a valid rule target")
	_check(desktop._capture_follow_test_sample("Com.Example.Tested", "Tested App"),
		"the recognition test captures the application's normalized identifier")
	desktop._sync_foreground_status()
	_check(desktop.overview_panel._follow_test_rule_button.visible
		and desktop.overview_panel._follow_test_result.text.contains("暂无匹配")
		and not desktop.overview_panel._rule_button.visible,
		"the result offers a rule even in manual mode")
	desktop.overview_panel._follow_test_rule_button.pressed.emit()
	_check(desktop._quick_rule_id == "com.example.tested" and desktop._quick_rule_name.text == "Tested App",
		"the rule dialog targets the tested app instead of the live foreground app")
	desktop._quick_rule_choices.select(desktop._quick_rule_choices.get_item_index(desktop.Activity.MUSIC))
	desktop._quick_rule_save.pressed.emit()
	_check(desktop.tracker.rules.get("com.example.tested") == desktop.Activity.MUSIC
		and desktop.overview_panel._follow_test_rule_button.text == "编辑此应用规则…"
		and desktop.overview_panel._follow_test_result.text.contains("电脑听音乐")
		and not desktop.automatic and desktop.activity == desktop.Activity.WORK,
		"saving refreshes the result without switching out of manual control")
	desktop._save_quick_rule("com.example.tested", desktop.Activity.VIDEO)
	_check(desktop._follow_test_status().contains("电脑看视频"),
		"the test reports the computer action used by foreground video apps")
	desktop._close_settings()


func _check_status_shortcuts(desktop: Node) -> void:
	desktop.status_menu = desktop._make_menu(&"TestMenuBar")
	desktop._rebuild_menu()
	var menu: PopupMenu = desktop.status_menu
	_check(menu.get_item_index(desktop.Action.MUTE) >= 0
		and menu.get_item_index(desktop.Action.PASSTHROUGH) >= 0
		and menu.get_item_index(desktop.Action.MINI if desktop.layout == desktop.Layout.ROOM else desktop.Action.FULL) >= 0
		and menu.get_item_index(desktop.Action.CHECK_UPDATES) < 0
		and menu.get_item_index(desktop.Action.PET_COMPANION) >= 0,
		"menu bar keeps mute, click-through and petting with layout but no version row")
	desktop._set_room_theme(desktop.Themes.Style.OFFICE)
	desktop._rebuild_menu()
	_check(menu.get_item_index(desktop.Action.PET_COMPANION) < 0,
		"menu bar hides petting when the scene has no companions")
	desktop._set_room_theme(desktop.Themes.Style.APARTMENT)
	desktop._set_layout(desktop.Layout.ROOM)
	desktop._rebuild_menu()
	_check(menu.get_item_index(desktop.Action.PET_COMPANION) >= 0,
		"menu bar shows petting again in the full apartment")
	var action: int = desktop.activity
	desktop._select_menu(desktop.Action.FOLLOW_PAUSE)
	_check(desktop._follow_paused and desktop.activity == action and desktop.overview_panel._resume_button.visible,
		"pausing retains the current action and offers resume")
	desktop._select_menu(desktop.Action.FOLLOW_PAUSE)
	_check(not desktop._follow_paused and desktop.automatic, "the same shortcut resumes following")
	desktop._set_action_sounds(true)
	desktop._select_menu(desktop.Action.MUTE)
	_check(not desktop.action_sounds and not desktop._sound_toggle.button_pressed, "menu bar mute updates settings")
	desktop._select_menu(desktop.Action.MUTE)
	desktop._open_status_menu(MOUSE_BUTTON_LEFT, Vector2i(80, 24))
	_check(menu.always_on_top and not menu.transient, "status clicks keep an always-on-top recovery menu")
	menu.hide()


func _check_sampling(desktop: Node) -> void:
	_check(Policy.session_available(0) and Policy.session_available(Policy.FULLSCREEN)
		and not Policy.session_available(Policy.SESSION_UNAVAILABLE), "only sleep and session loss stop the clock")
	if not desktop.ActivityTracker.native_available():
		return
	desktop.native_desktop = true
	desktop.automatic = true
	desktop.shown = true
	desktop.hide_in_fullscreen = true
	desktop.system_state = 0
	desktop._apply_visibility()
	_check(not desktop.activity_timer.is_stopped(), "automatic mode samples the foreground")
	desktop.system_state = Policy.FULLSCREEN
	desktop._apply_visibility()
	_check(not desktop.effective_visible and not desktop.activity_timer.is_stopped(),
		"a full-screen app hides the pet but keeps counting")
	desktop.system_state = 0
	desktop.shown = false
	desktop._apply_visibility()
	_check(not desktop.effective_visible and not desktop.activity_timer.is_stopped(),
		"manual hiding keeps counting")
	var previous_weather: int = desktop.room.window_condition
	desktop.room.set_weather(desktop.room.Conditions.HEAVY_RAIN)
	desktop.shown = true
	desktop.system_state = Policy.SESSION_UNAVAILABLE
	desktop._apply_visibility()
	_check(desktop.activity_timer.is_stopped(), "screen sleep stops the clock")
	_check(not desktop.room.visible and not desktop.room.is_processing() and desktop.room.clock.is_stopped(),
		"starting with sleeping displays keeps rain and animation paused")
	desktop.system_state = 0
	desktop._apply_visibility()
	_check(not desktop.activity_timer.is_stopped(), "waking resumes sampling")
	_check(desktop.room.visible and not desktop.room.clock.is_stopped()
		and (not desktop.room.has_window() or desktop.room.is_processing()), "wake restores visible rain")
	desktop.room.set_weather(previous_weather)
	desktop.automatic = false
	desktop._apply_visibility()
	_check(desktop.activity_timer.is_stopped(), "a posed action does not count as use")
	desktop.automatic = true
	desktop.native_desktop = false
	desktop._apply_visibility()


func _check_language(desktop: Node, tracking: Control) -> void:
	var names: Dictionary = ProjectSettings.get_setting("application/config/name_localized")
	_check(ProjectSettings.get_setting("application/config/name") == "BreakBuddy" and names.get("en") == "BreakBuddy",
		"English project and bundle names match")
	for locale in ["zh", "zh_CN", "zh_TW"]:
		_check(names.get(locale) == "摸鱼搭子", "Chinese bundle name for " + locale)
	for tag in ["zh_CN", "zh-Hans-CN", "zh_TW", "zh-Hant-TW", "zh"]:
		_check(desktop._resolve_system_language(tag) == "zh_CN", "Chinese locale: " + tag)
	for tag in ["en_US", "en-TW", "ja_JP", "fr_FR", ""]:
		_check(desktop._resolve_system_language(tag) == "en", "English fallback: " + tag)
	var field: TextEdit = tracking._fields[desktop.Activity.WORK]
	field.text = "com.example.unapplied"
	tracking._mark_pending()
	desktop._apply_system_language("ja-JP")
	_check(desktop.tr("欢迎来到摸鱼搭子") == "Welcome to BreakBuddy"
		and desktop.tr("摸鱼搭子_活动时长.csv") == "BreakBuddy_Activity.csv"
		and desktop.tr("摸鱼搭子 · 点击穿透已开启") == "BreakBuddy · Click-through enabled",
		"English branding in welcome, export and menu bar")
	_check(desktop.settings.title == "BreakBuddy" and desktop.desktop_menu.get_item_text(0) == "Hide",
		"English applies to window title properties and the room menu")
	_check(desktop.settings.atr(desktop.settings.title) == "BreakBuddy",
		"automatic window title translation retains the English app name")
	desktop.settings.hide()
	desktop._show_settings()
	_check(desktop.settings.atr(desktop.settings.title) == "BreakBuddy",
		"the reopened settings window retains its English title")
	_check(desktop.settings_tabs.atr("概览") == "Overview" and desktop.layout_choices.atr("完整") == "Full",
		"the English catalog covers tab titles and layout choices")
	_check(desktop.settings.atr(desktop.LANGUAGE_TITLES[1]) == "中文",
		"the language picker shows 中文 in the English interface")
	_check(desktop.overview_panel._mood.tooltip_text.begins_with("Status · ")
		and desktop.history_panel._day_choices.get_item_text(0).contains("(today)"),
		"formatted overview and statistics are localized immediately")
	_check(desktop.weather.last_status == "Window weather is off"
		and desktop.Categories.duration_text(62.0) == "1 min 2 sec", "English weather status and time units")
	_check(field.text == "com.example.unapplied" and tracking._delay.suffix == "sec"
		and tracking._status.text == "You have unapplied changes", "language changes retain unfinished app rules")
	desktop._apply_system_language("zh-Hant-TW")
	_check(desktop.settings.title == "摸鱼搭子"
		and desktop.settings.atr(desktop.settings.title) == "摸鱼搭子"
		and desktop.overview_panel._mood.tooltip_text.begins_with("状态 · ")
		and tracking._delay.suffix == "秒", "switching back restores Chinese labels")
	desktop._set_display_language(2)
	desktop._apply_system_language("zh-Hant-TW")
	_check(TranslationServer.get_locale() == "en" and desktop.settings.title == "BreakBuddy",
		"English can override a Chinese system")
	desktop._set_display_language(1)
	desktop._apply_system_language("ja-JP")
	_check(TranslationServer.get_locale() == "zh_CN" and desktop.settings.title == "摸鱼搭子",
		"Chinese can override a non-Chinese system")
	desktop._set_display_language(0)
	desktop._apply_system_language("zh-Hant-TW")
	field.clear()
	tracking._status.text = ""


func _check_vitals(desktop: Node) -> void:
	var reload = desktop.ResidentVitals.new()
	var saved := ConfigFile.new()
	reload.load_from(saved)
	_check(reload.displayed() == Vector3i(80, 80, 80), "all new-install vitals start at 80%")
	reload.tick(desktop.Activity.WORK, 1.0)
	_check(reload.dirty and reload.displayed() == Vector3i(80, 80, 80),
		"fractional progress is saved even when the rounded values have not moved")
	reload.save_to(saved)
	saved.set_value("vitals", "date", "2020-01-01")
	var restored = desktop.ResidentVitals.new()
	restored.load_from(saved)
	_check(restored.values.is_equal_approx(reload.values), "the previous day's saved values survive relaunch")
	saved.set_value("vitals", "mood", 43.0)
	saved.set_value("vitals", "energy", 1.0)
	saved.set_value("vitals", "focus", 86.0)
	restored.load_from(saved)
	_check(restored.displayed() == Vector3i(60, 35, 86) and restored.dirty,
		"legacy depletion is restored to the new floor while focus is preserved")
	restored.save_to(saved)
	restored.load_from(saved)
	_check(not restored.dirty, "saving the recovered values avoids a repeated migration")
	for relaxing_action in [desktop.Activity.VIDEO, desktop.Activity.MUSIC]:
		var before: Vector3 = restored.values
		restored.tick(relaxing_action, 60.0)
		_check(restored.values.x > before.x and restored.values.y > before.y,
			"passive entertainment restores both mood and energy")
	var workday = desktop.ResidentVitals.new()
	var workday_with_music = desktop.ResidentVitals.new()
	var milestones := {3600: Vector2i(79, 77), 14400: Vector2i(76, 69), 28800: Vector2i(72, 58)}
	for second in range(1, 28801):
		workday.tick(desktop.Activity.WORK, 1.0)
		workday_with_music.tick(desktop.Activity.WORK, 1.0, true)
		if milestones.has(second):
			var state: Vector3i = workday.displayed()
			_check(Vector2i(state.x, state.y) == milestones[second],
				"the normal workday reserves mood and energy after %d hours" % (second / 3600))
	var quiet_shift: Vector3i = workday.displayed()
	var music_shift: Vector3i = workday_with_music.displayed()
	_check(music_shift.x > quiet_shift.x and music_shift.y == quiet_shift.y,
		"background music lifts mood independently of the eight-hour energy budget")
	desktop.vitals.values = Vector3(70, 70, 70)
	desktop.vitals._cooldowns.clear()
	desktop.vitals.dirty = false
	var before_work: Vector3 = desktop.vitals.values
	# A few minutes of work change the stored values before the rounded display moves.
	for _second in 180:
		desktop.vitals.tick(desktop.Activity.WORK, 1.0)
	_check(desktop.vitals.values.y < before_work.y,
		"working drains energy over time")
	_check(desktop.vitals.values.x < before_work.x,
		"working slowly drains mood")
	var drained_mood: float = desktop.vitals.values.x
	desktop.vitals.values = Vector3(70, 70, 70)
	for _second in 180:
		desktop.vitals.tick(desktop.Activity.WORK, 1.0, true)
	_check(desktop.vitals.values.x > drained_mood,
		"work music softens mood drain without removing it")
	var before_mood: int = desktop.vitals.displayed().x
	_check(desktop.vitals.apply_touch(desktop.ResidentVitals.Touch.PET)
		and desktop.vitals.displayed().x > before_mood,
		"petting the companion restores mood")
	_check(not desktop.vitals.apply_touch(desktop.ResidentVitals.Touch.PET),
		"petting stays on a short cooldown")
	desktop.vitals.values = Vector3(50, 70, 70)
	desktop._sync_settings()
	_check(desktop.overview_panel._mood.tooltip_text == "状态 · 平静"
		and desktop.overview_panel._bars[0].value == 50
		and desktop.overview_panel._values[0].text == "50%",
		"overview mood label follows the live vitals value")
	desktop.vitals.values = Vector3(80, 30, 70)
	desktop._sync_settings()
	_check(desktop.overview_panel._mood.tooltip_text == "状态 · 疲惫",
		"tiredness prefers low energy over high mood")
	desktop.vitals.values = Vector3(30, 70, 70)
	_check(desktop.vitals.mood_label() == "平静",
		"low mood alone is calm, not tired, when energy is fine")
	var rest = desktop.ResidentVitals.new()
	var idle = desktop.ResidentVitals.new()
	rest.values = Vector3(50, 40, 50)
	idle.values = Vector3(50, 40, 50)
	for _second in 60:
		rest.tick(desktop.Activity.REST, 1.0)
		idle.tick(desktop.Activity.IDLE, 1.0)
	_check(rest.values.y > idle.values.y and idle.values.x > rest.values.x,
		"rest restores stamina more while idling lifts mood more")
	desktop._set_activity(desktop.Activity.REST)


func _check_history(desktop: Node) -> void:
	var Act = desktop.Activity
	var Leaf = desktop.Categories.Leaf
	desktop.history.enabled = true
	desktop.history.clear()
	desktop.tracker.reset()
	desktop._show_activity(Act.WORK)
	var today := Time.get_date_string_from_system()
	for second in range(100, 105):
		desktop._observe_sample("com.apple.dt.Xcode", 0.0, float(second))
	var totals: Array = desktop.history.totals_for(today)
	_check(is_equal_approx(totals[Leaf.WORK], 4.0), "stable foreground counts each second")
	for second in range(105, 109):
		desktop._observe_sample("org.videolan.vlc", 0.0, float(second))
		_check(desktop.activity == Act.WORK, "the room keeps the old action while debouncing")
	totals = desktop.history.totals_for(today)
	_check(is_equal_approx(totals[Leaf.WORK], 8.0) and totals[Leaf.TV] == 0.0,
		"debounce seconds stay with the action on screen")
	desktop._observe_sample("org.videolan.vlc", 0.0, 109.0)
	_check(desktop.activity == Act.VIDEO and desktop._apartment_pose() == desktop.Apartment.Pose.DESK_VIDEO,
		"the foreground video appears at the computer once stable")
	desktop._observe_sample("org.videolan.vlc", 0.0, 110.0)
	totals = desktop.history.totals_for(today)
	_check(is_equal_approx(totals[Leaf.WORK], 9.0) and is_equal_approx(totals[Leaf.TV], 1.0),
		"time moves to the new bucket only after the switch")
	desktop._observe_sample("", 0.0, 111.0)
	desktop._observe_sample("", 0.0, 112.0)
	totals = desktop.history.totals_for(today)
	_check(is_equal_approx(totals[Leaf.TV], 1.0), "no foreground application records nothing")
	desktop._observe_sample("com.example.unlisted", 1.0, 113.0)
	desktop._observe_sample("com.example.unlisted", 1.0, 114.0)
	totals = desktop.history.totals_for(today)
	_check(totals[Leaf.IDLE] == 0.0, "an unlisted app in use is not recorded as idle")
	# Manual control: what the room shows is what gets recorded.
	desktop.history.clear()
	var apartment_base: int = desktop.ACTIVITY_TITLES.size()
	var expected := {
		0: Leaf.WORK, 1: Leaf.TV, 3: Leaf.REST, 4: Leaf.IDLE, 5: Leaf.SLEEP, 6: Leaf.MUSIC,
		apartment_base: Leaf.PC_GAME, apartment_base + 1: Leaf.BED_MUSIC,
		apartment_base + 2: Leaf.BED_HANDHELD, apartment_base + 3: Leaf.BED_PHONE,
		apartment_base + 4: Leaf.TV, apartment_base + 5: Leaf.MUSIC,
		apartment_base + 6: Leaf.WORK_MUSIC,
	}
	for choice: int in expected:
		desktop._set_activity(choice)
		_check(not desktop.automatic and desktop._displayed_leaf() == expected[choice],
			"manual action %d is recorded as category %d" % [choice, expected[choice]])
		_check(not desktop.history_timer.is_stopped(), "manual control keeps the recorder running")
	desktop._set_activity(apartment_base + 3)
	desktop.history.pause()
	var start := 500.0
	for second in 4:
		desktop.history.observe(today, desktop._displayed_leaf(), start + second)
	totals = desktop.history.totals_for(today)
	_check(is_equal_approx(totals[Leaf.BED_PHONE], 3.0)
		and desktop.Categories.group_of(Leaf.BED_PHONE) == desktop.Categories.Group.LEISURE,
		"manual bed-phone time counts as leisure")
	desktop._set_automatic(true)
	_check(desktop.history_timer.is_stopped() != desktop.activity_timer.is_stopped(),
		"exactly one history sampler runs in automatic mode, even when foreground sampling is unavailable")
	desktop.history.enabled = false
	desktop.history.clear()

func _check_small_targets(desktop: Node) -> void:
	var room = desktop.room
	desktop.active_usable = Rect2i(0, 0, 2880, 1800)
	desktop.active_density = 2.0
	desktop._set_layout(desktop.Layout.ROOM)
	desktop._set_size_percent(123)
	desktop._set_layout(desktop.Layout.STRIP)
	desktop._size_reset.pressed.emit()
	_check(desktop._size_percent() == 150 and desktop._layout_sizes[0] == 123, "reset only mini apartment")
	desktop._set_layout(desktop.Layout.ROOM)
	desktop._size_reset.pressed.emit()
	_check(desktop._size_percent() == 100 and desktop._layout_sizes[1] == 150, "full size reset")
	desktop._set_activity(desktop.Activity.WORK)
	desktop._set_companion(desktop.Companion.BOTH)
	room.apartment_cat.route.snap_to(Vector2(35, 84))
	room.apartment_dog.route.snap_to(Vector2(45, 84))
	_check(room.scene_touch_at(Vector2(39, 78)) == room.SceneTouch.CAT
		and room.scene_touch_at(Vector2(41, 78)) == room.SceneTouch.DOG, "nearest pet wins an overlapping click")
	for style in [desktop.Themes.Style.APARTMENT, desktop.Themes.Style.OFFICE]:
		desktop._set_room_theme(style)
		for layout in [desktop.Layout.ROOM, desktop.Layout.STRIP]:
			desktop._set_layout(layout)
			for character in 2:
				desktop._set_character(character)
				room.show_layout(layout, desktop.Companion.BOTH, desktop.Activity.WORK, 0, true)
				for percent in [70, 100, 150]:
					desktop._set_size_percent(percent)
					var targets := {room.SceneTouch.MUG: room._desk_mug_touch_rect().get_center(),
						room.SceneTouch.LEFT_LAMP: room._desk_lamp_touch_rect(0).get_center()}
					if style == desktop.Themes.Style.OFFICE:
						targets[room.SceneTouch.RIGHT_LAMP] = room._desk_lamp_touch_rect(1).get_center()
					else:
						room.apartment_cat.route.snap_to(Vector2(77, 84))
						room.apartment_dog.route.snap_to(Vector2(110, 85))
						for pet in [room.SceneTouch.CAT, room.SceneTouch.DOG]:
							targets[pet] = room._scene_pet_foot(room._scene_pet(pet)) - Vector2(0, 6)
					for anchor in [1, 3, 7, 9]:
						desktop.window_anchor = anchor
						desktop._update_resize_hit_area()
						var region := root.mouse_passthrough_polygon
						if style == desktop.Themes.Style.APARTMENT and layout == desktop.Layout.STRIP:
							_check(Geometry2D.is_point_in_polygon(desktop._grip_rect().get_center(), region),
								"compact input region preserves the grip")
							for x in [1, root.size.x - 1]:
								_check(not Geometry2D.is_point_in_polygon(Vector2(x, root.size.y * 0.5), region),
									"transparent side margin does not intercept clicks")
						else:
							_check(region.is_empty(), "other scenes clear the compact input region")
						for kind in targets:
							var point: Vector2 = room.to_global(targets[kind])
							_check(region.is_empty() or Geometry2D.is_point_in_polygon(point, region),
								"compact controls stay inside the input polygon")
							_check(desktop._scene_touch_at_pointer(point) == kind,
								"target %d style %d layout %d character %d size %d anchor %d" % [kind, style, layout, character, percent, anchor])
						_check(desktop._scene_touch_at_pointer(desktop._grip_rect().get_center()) == room.SceneTouch.NONE,
							"resize gesture keeps priority in every corner")

	desktop._set_room_theme(desktop.Themes.Style.APARTMENT)
	for action in [desktop.Activity.REST, desktop.Activity.IDLE, desktop.Activity.VIDEO, desktop.Activity.WORK]:
		desktop._show_activity(action)
		var view: Rect2 = room.apartment_view()
		var edge: Vector2 = room.to_global(view.end - Vector2(1, 5))
		_check(Geometry2D.is_point_in_polygon(edge, root.mouse_passthrough_polygon), "switching activity retains the floor edge")
		for sign_x in [-1, 1]:
			var border := Vector2(view.end.x if sign_x > 0 else view.position.x, view.get_center().y)
			var unit: Vector2 = Vector2.RIGHT * sign_x * float(desktop.active_density)
			var inside: Vector2 = room.to_global(border) + unit * 6
			var outside: Vector2 = room.to_global(border) + unit * 10
			_check(Geometry2D.is_point_in_polygon(inside, root.mouse_passthrough_polygon), "both edges allow a near miss")
			_check(not Geometry2D.is_point_in_polygon(outside, root.mouse_passthrough_polygon), "outer margin releases input")
		var span: Vector2 = room.to_global(view.end) - room.to_global(view.position)
		_check(is_equal_approx(span.aspect(), view.size.aspect()) and is_equal_approx(span.y,
			desktop.scale_factor * room.COMPACT_SIZE.y), "camera preserves the full room aspect ratio and fits the strip")
		_check(desktop.room_frame.clip_contents, "the entire room is clipped at the same boundary")
