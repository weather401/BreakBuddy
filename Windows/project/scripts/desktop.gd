extends Node

const RoomArt := preload("res://scripts/room_art.gd")
const Apartment := preload("res://scripts/apartment_art.gd")
const Resident := preload("res://scripts/resident_art.gd")
const Layout := RoomArt.Layout
const Companion := RoomArt.Companion
const CONFIG_PATH := "user://desktop.cfg"
const VisibilityPolicy := preload("res://scripts/desktop_visibility.gd")
const DailyInputCounts := preload("res://scripts/daily_input_counts.gd")
const ResidentVitals := preload("res://scripts/resident_vitals.gd")
const History := preload("res://scripts/activity_history.gd")
const Categories := preload("res://scripts/activity_categories.gd")
const Timeline := preload("res://scripts/activity_timeline.gd")
const OverviewPanel := preload("res://scripts/overview_panel.gd")
const SettingsTheme := preload("res://scripts/settings_theme.gd")
const Sidebar := preload("res://scripts/settings_sidebar.gd")
const Choices := preload("res://scripts/settings_choices.gd")
const SceneToolbar := preload("res://scripts/scene_toolbar.gd")
const TrackingPanel := preload("res://scripts/tracking_panel.gd")
const HistoryPanel := preload("res://scripts/history_panel.gd")
const WindowWeather := preload("res://scripts/window_weather.gd")
const WeatherPanel := preload("res://scripts/weather_panel.gd")
const Themes := preload("res://scripts/room_theme.gd")
const Atmosphere := preload("res://scripts/room_atmosphere.gd")
const Geometry := preload("res://scripts/desktop_geometry.gd")
const ActivityTracker := preload("res://scripts/activity_tracker.gd")
const Activity := ActivityTracker.Activity
const ACTIVITY_TITLES := ["专注工作", "沙发看电视", "玩游戏", "躺下小憩", "窗边放空", "上床睡觉", "沙发听音乐"]
const WORK_MUSIC_TITLE := "边听歌边工作"
const TEMPORARY_BREAK_SECONDS := 30.0
const TEMPORARY_BREAK_ID := 100
const OFFICE_ACTIVITY_TITLES := ["专注工作", "电脑看视频", "浏览资讯", "沙发小憩", "窗边透气", "工位闭眼休息", "电脑听音乐"]
const ROOM_ACTION_ICONS := ["work", "video", "game", "rest", "window", "sleep", "music",
	"game", "music", "game", "phone", "video", "music", "music"]
const OFFICE_ACTION_ICONS := ["work", "video", "read", "rest", "window", "leave", "music", "music"]
const WEATHER_ICONS := ["sun", "partly", "weather", "fog", "heavy_rain", "sleet", "snow", "thunder",
	"light_rain", "moderate_rain"]
const RECOVERY_REQUEST := "user://show_desktop.request"
const RELEASES_URL := "https://github.com/weather401/BreakBuddy/releases"
const SOUND_LEVEL_KEYS := ["desk_volume", "pet_volume", "weather_volume", "music_volume"]
const SOUND_LEVEL_LABELS := ["键鼠音量", "宠物音量", "天气音量"]
const DEFAULT_SOUND_LEVEL := 40
const DISPLAY_LANGUAGES := ["system", "zh_CN", "en"]
const LANGUAGE_TITLES := ["跟随系统", "中文", "英文"]

const ANCHOR_TITLES := [
	"自由放置",
	"左上角", "顶部居中", "右上角",
	"左侧居中", "屏幕中央", "右侧居中",
	"左下角", "底部居中", "右下角",
]

enum Action {
	VISIBILITY, PET_COMPANION, AUTOMATIC, FLOATING, LOCK_POSITION, PASSTHROUGH, SETTINGS, QUIT,
	FULL, MINI, FOLLOW_PAUSE, MUTE, MENU_QUIT_SEPARATOR, MENU_HEADER_SEPARATOR, MENU_SETTINGS_SEPARATOR,
	CHECK_UPDATES,
}


@onready var _camera_corner := Polygon2D.new()
@onready var room_frame: Control = $RoomFrame
@onready var room = $RoomFrame/Room
@onready var overlay := get_window()
var preferences := ConfigFile.new()
var history := History.new()
var input_counts := DailyInputCounts.new()
var vitals := ResidentVitals.new()
var vitals_timer := Timer.new()
var _vitals_flush_at := 0
var _count_input := false
var _input_flush_at := 0
var _auto_pose := Apartment.Pose.DEFAULT
var _break_started := -1.0
var _next_break_action_at := -1.0
var _last_break_action := -1
var _activity_option_theme := -1
var timeline := Timeline.new()
var overview_panel: OverviewPanel
var tracking_panel: TrackingPanel
var _foreground_id := ""
var _foreground_name := ""
var _foreground_pending := false
var _follow_paused := false
var _temporary_break := Timer.new()
var _activity_after_break := Activity.IDLE
var _pose_after_break := Apartment.Pose.DEFAULT
var _follow_test_timer := Timer.new()
var _follow_test_deadline := 0
var _follow_test_id := ""
var _follow_test_name := ""
var _quick_rule: ScrollContainer
var _quick_rule_name: Label
var _quick_rule_identifier: Label
var _quick_rule_save: Button
var _quick_rule_choices: OptionButton
var _quick_rule_id := ""
var history_panel: HistoryPanel
var wall_pack: IdleRoomWallPack
var weather_panel: WeatherPanel
var weather := WindowWeather.new()
var wall_pack_enabled := false
var shown := true
var effective_visible := true
var _occluded := false
var _welcome_pending := false
var hide_in_fullscreen := true
var action_sounds := true
var _muted_hint: Label
var _sound_toggle: CheckButton
var _settings_icon_targets: Array[Control] = []
var _sound_slider_dragging := false
var system_state := 0
var layout := Layout.ROOM
var companion := Companion.CAT
var character := Resident.Character.BOY
var floating := true
var passthrough := false
var activity := Activity.WORK
var manual_activity := Activity.WORK
var manual_work_music := false
var automatic_work_music := false
var manual_apartment_pose := Apartment.Pose.DEFAULT
var automatic := true
var tracker := ActivityTracker.new()
var activity_timer := Timer.new()
var history_timer := Timer.new()
var mode_button: CheckButton
var activity_choices: OptionButton
var layout_choices: Choices
var companion_choices: Choices
var character_choices: Choices
var theme_choices: Choices
var _sidebar: Sidebar
var _page_title: Label
var _preview_key := []
var _lighting_choices: Choices
var _lock_toggle: CheckButton
var settings_tabs: TabContainer
var _advanced_sections: TabContainer
var _weather_section := -1
var settings_appearance := SettingsTheme.Appearance.SYSTEM
var display_language := "system"
var _applied_settings_dark := -1
var _settings_scale := 0.0
var _settings_work_area := Rect2i()
var passthrough_hint: Label
var login_toggle: CheckButton
var passthrough_toggle: CheckButton
var floating_toggle: CheckButton
var passthrough_notice: AcceptDialog
var instance_claimed := false
var _observing_reopen := false
var login_status_label: Label
var login_settings_button: Button
var desktop_menu: PopupMenu
var _desk_menu_dark := false
var _desk_menu_density := 0.0
var _status_menu_density := 1.0
var status_menu: PopupMenu
var anchor_choices: OptionButton
var settings: Window
var settings_surface: PanelContainer
var status: StatusIndicator
var settled_position := Vector2i.ZERO
var dragging := false
var _drag_origin := Vector2i.ZERO
var scale_factor := Geometry.STANDARD_SCALE
enum SizeSlot { FULL, MINI_APARTMENT, MINI_OFFICE }
const SIZE_DEFAULTS: Array[int] = [Geometry.STANDARD_SIZE_PERCENT, 150, 130]
const SIZE_KEYS := ["size_full_percent", "size_mini_apartment_percent", "size_mini_office_percent"]
var _layout_sizes: Array[int] = SIZE_DEFAULTS.duplicate()
var _size_slider: HSlider
var _size_readout: Label
var _size_range: Label
var _size_reset: Button
var _slider_dragging := false
var _resize_grip := Control.new()
var _scene_toolbar := SceneToolbar.new()
var _scene_toolbar_window := Window.new()
var _toolbar_hint := Window.new()
var _toolbar_hint_surface := PanelContainer.new()
var _toolbar_hint_label := SettingsTheme.base_label("", &"Label", 12)
var _toolbar_hint_since := 0
var _toolbar_hint_text := ""
var _toolbar_hint_button: Button
var _toolbar_hint_bounds := Rect2i()
var _toolbar_notice_until := 0
var _scene_toolbar_timer := Timer.new()
var _scene_toolbar_above := true
var _scene_toolbar_hide_at := -1
const SCENE_TOOLBAR_HIDE_DELAY_MS := 220
const SCENE_TOOLBAR_NEAR_POLL_SECONDS := 0.04
const SCENE_TOOLBAR_IDLE_POLL_SECONDS := 0.12
const SCENE_TOOLBAR_APPROACH_MARGIN := 96.0
# PopupMenu changes text color on focus but leaves item textures untouched.
class ShortcutMenu extends PopupMenu:
	var _highlighted := -1

	func _ready() -> void:
		visibility_changed.connect(_refresh_icons)
		_refresh_icons()

	func _refresh_icons() -> void:
		set_process(visible)
		_highlighted = -1
		for index in item_count:
			if get_item_icon(index) != null:
				set_item_icon_modulate(index, get_theme_color(&"font_color"))

	func _process(_delta: float) -> void:
		var index := get_focused_item()
		if index == _highlighted:
			return
		if _highlighted >= 0 and _highlighted < item_count:
			set_item_icon_modulate(_highlighted, get_theme_color(&"font_color"))
		_highlighted = index
		if index >= 0:
			set_item_icon_modulate(index, get_theme_color(&"font_hover_color"))


# A single ordinary window owns the original Godot-drawn menus. Only this
# window accepts focus. The transparent companion remains non-activating.
var _menu_host: Window
enum ContextSource { SCENE = 1, TRAY = 2 }
enum ContextOp { ATTACH, RAISE, FOREGROUND, HIT_TEST, TEST_TRAY }
var _context_bridge := false
var _menu_trace := "--trace-menu" in OS.get_cmdline_user_args() or "--verify-desktop" in OS.get_cmdline_user_args()
var _menu_had_focus := false
var _menu_focus_ready_at := 0
var _menu_buttons := 0
var _last_request := 0
var _last_source := 0
var _last_native := false
var _active_popup: PopupMenu
var _scene_actions := ShortcutMenu.new()
var _scene_weather := ShortcutMenu.new()
var _scene_pets := ShortcutMenu.new()
var _pressed_scene_touch := RoomArt.SceneTouch.NONE
var _scene_press_position := Vector2.ZERO
const MINI_DRAG_MARGIN := 8.0
const TOUCH_SLOP := 5.0
var _touch_drag := false
var _resizing := false
var _resize_start := Vector2i.ZERO
var _resize_start_scale := 1.0
var _resize_pivot := Vector2.ONE
var _resize_origin := Vector2.ZERO
var _resize_changed := false
var atmosphere_mode := Atmosphere.AUTO
const DEFAULT_ROOM := Themes.Style.OFFICE
var theme := DEFAULT_ROOM
var active_screen := -1
var active_usable := Rect2i()
var active_density := 1.0
var _active_display_id := ""
var _preferred_display_id := ""
var _display_positions: Dictionary = {}
var window_anchor := Geometry.ANCHOR_FREE
const OPACITY_LEVELS := [100, 90, 80, 70, 60, 50]
var scene_opacity := 100
var _opacity_choices: OptionButton
var position_locked := false
var native_desktop := false


func _ready() -> void:
	# Clear only the cut corner. A full clip_children mask makes transparent
	# pixels along the original wooden frame and sill opaque black on Metal.
	var clear_shader := Shader.new()
	clear_shader.code = "shader_type canvas_item; render_mode blend_disabled, unshaded; void fragment() { COLOR = vec4(0.0); }"
	var clear_material := ShaderMaterial.new()
	clear_material.shader = clear_shader
	_camera_corner.material = clear_material
	# Extend past the rounded viewport edge at fractional zoom without moving the diagonal.
	var bevel := RoomArt.CAMERA_BEVEL
	_camera_corner.polygon = PackedVector2Array([Vector2.LEFT, Vector2(bevel, 0), Vector2(-1, bevel + 1)])
	room_frame.add_child(_camera_corner)
	overlay.disable_3d = true
	set_process(false)
	_resize_grip.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_resize_grip)
	if DisplayServer.get_name() != "headless" and not overlay.is_embedded():
		_create_menu_host()
	_create_scene_toolbar()
	_apply_system_language(OS.get_locale())
	native_desktop = DisplayServer.get_name() != "headless" and not overlay.is_embedded()
	if native_desktop and not _is_preview() and ActivityTracker.native_available() and (
			ClassDB.class_has_method(ActivityTracker.NATIVE_CLASS, &"claim_desktop_instance")):
		var result: int = ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"claim_desktop_instance")
		if result == 0:
			overlay.hide()
			var request := FileAccess.open(RECOVERY_REQUEST, FileAccess.WRITE)
			if request != null:
				request.close()
			else:
				push_warning("BreakBuddy could not request desktop recovery.")
			# A second Godot/Play instance used to vanish with no explanation.
			OS.alert(tr("桌宠已经在运行了。\n如果看不见窗口，请检查系统托盘图标，或先退出旧进程再启动。"),
				tr("摸鱼搭子"))
			get_tree().quit()
			return
		instance_claimed = result == 1
		if ClassDB.class_has_method(ActivityTracker.NATIVE_CLASS, &"observe_reopen"):
			_observing_reopen = ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"observe_reopen") == 1
		if result < 0:
			push_warning("BreakBuddy could not acquire its desktop instance lock.")
	var restore := not _is_preview()
	var first_launch := restore and not FileAccess.file_exists(CONFIG_PATH)
	_welcome_pending = first_launch and native_desktop
	if _welcome_pending:
		# Keep the transparent root alive for its transient welcome window.
		effective_visible = false
		room.hide()
	if restore:
		var loaded := preferences.load(CONFIG_PATH) == OK
		display_language = _validated_language(preferences.get_value("settings", "language", "system"))
		_apply_system_language(OS.get_locale())
		vitals.load_from(preferences)
		var saved_appearance: Variant = preferences.get_value("settings", "appearance", SettingsTheme.Appearance.SYSTEM)
		if saved_appearance is int and saved_appearance >= 0 and saved_appearance < SettingsTheme.APPEARANCE_TITLES.size():
			settings_appearance = saved_appearance as SettingsTheme.Appearance
		history.enabled = _restore_statistics(preferences, loaded)
		_count_input = native_desktop and DailyInputCounts.available()
		if _count_input:
			input_counts.load_today(Time.get_date_string_from_system())
			_sample_input_counts()
		history.load_totals()
		wall_pack = IdleRoomWallPack.load_saved()
		wall_pack_enabled = wall_pack != null and preferences.get_value("desktop", "wall_pack", false) == true
		layout = _restore_layout(preferences)
		var old_pet := Companion.DOG if preferences.get_value("desktop", "dog", false) == true else Companion.CAT
		var saved_pet: Variant = preferences.get_value("desktop", "companion", old_pet)
		if saved_pet is int and saved_pet >= 0 and saved_pet < RoomArt.COMPANION_TITLES.size():
			companion = saved_pet as Companion
		character = Resident.character_from_setting(preferences.get_value("desktop", "character", Resident.Character.BOY))
		floating = preferences.get_value("desktop", "floating", true) == true
		hide_in_fullscreen = preferences.get_value("desktop", "hide_in_fullscreen", true) == true
		action_sounds = preferences.get_value("desktop", "action_sounds", not first_launch) == true
		_layout_sizes = _restore_sizes(preferences)
		var display_id: Variant = preferences.get_value("desktop", "preferred_display", "")
		_preferred_display_id = display_id if display_id is String else ""
		var display_positions: Variant = preferences.get_value("desktop", "display_positions", {})
		_display_positions = display_positions if display_positions is Dictionary else {}
		var saved_anchor: Variant = preferences.get_value("desktop", "anchor", Geometry.ANCHOR_FREE)
		if saved_anchor is int and saved_anchor >= Geometry.ANCHOR_FREE and saved_anchor < Geometry.ANCHOR_COUNT:
			window_anchor = saved_anchor
		scene_opacity = _restore_opacity(preferences)
		position_locked = preferences.get_value("desktop", "position_locked", false) == true
		var saved_atmosphere: Variant = preferences.get_value("desktop", "atmosphere", Atmosphere.AUTO)
		if saved_atmosphere is int:
			atmosphere_mode = clampi(saved_atmosphere, Atmosphere.AUTO, Atmosphere.TITLES.size() - 1)
		theme = _restore_theme(preferences)
		automatic = preferences.get_value("activity", "automatic", true) == true
		var saved_action: Variant = preferences.get_value("activity", "manual", Activity.WORK)
		if saved_action is int and saved_action >= 0 and saved_action < ACTIVITY_TITLES.size():
			manual_activity = saved_action as ActivityTracker.Activity
			activity = manual_activity
		manual_work_music = manual_activity == Activity.WORK and (
			preferences.get_value("activity", "manual_work_music", false) == true)
		automatic_work_music = preferences.get_value("activity", "automatic_work_music", false) == true
		var saved_pose: Variant = preferences.get_value("activity", "apartment_pose", Apartment.Pose.DEFAULT)
		if saved_pose is int and saved_pose > Apartment.Pose.DEFAULT and saved_pose <= Apartment.ACTION_STATES.size():
			if Apartment.ACTION_STATES[saved_pose - 1] == manual_activity:
				manual_apartment_pose = saved_pose as Apartment.Pose
		var saved_games: Variant = preferences.get_value("activity", "games", "")
		var saved_rules: Variant = preferences.get_value("activity", "rules", {})
		tracker.rules = ActivityTracker.validated_rules(saved_rules)
		if saved_games is String:
			for identifier in ActivityTracker.game_ids_from_text(saved_games):
				if ActivityTracker.valid_bundle_id(identifier) and not tracker.rules.has(identifier):
					tracker.rules[identifier] = Activity.GAME
		var saved_delay: Variant = preferences.get_value("activity", "delay", 4)
		if saved_delay is int:
			tracker.delay = clampi(saved_delay, 1, 15)
		var saved_minutes: Variant = preferences.get_value("activity", "idle_minutes", ActivityTracker.DEFAULT_MINUTES)
		if saved_minutes is Vector3i and ActivityTracker.valid_idle_minutes(saved_minutes):
			tracker.idle_minutes = saved_minutes
	overlay.title = tr("摸鱼搭子")
	if not restore:
		if "--preview-mini" in OS.get_cmdline_user_args():
			layout = Layout.STRIP
		history.storage = ""
		input_counts.storage = ""
	weather.changed.connect(_show_weather)
	room.window_visibility_changed.connect(_update_weather_visibility)
	room.window_visibility_changed.connect(_sync_input_region)
	room.fireworks_viewing_changed.connect(func(watching: bool) -> void:
		_temporary_break.paused = watching
		_sync_input_region())
	if not restore:
		weather.cache_path = ""
	add_child(weather)
	weather.set_local_contact(str(preferences.get_value("weather", "contact", "")))
	var saved_point: Variant = preferences.get_value("weather", "point", false)
	var valid_point: bool = saved_point is Vector2 and saved_point.is_finite() and (
		absf(saved_point.x) <= 90 and absf(saved_point.y) <= 180)
	var saved_mode: Variant = preferences.get_value("weather", "mode", WindowWeather.Mode.OFF)
	var saved_demo: Variant = preferences.get_value("weather", "demo", WindowWeather.Condition.HEAVY_RAIN)
	weather.configure(
		saved_mode if saved_mode is int else WindowWeather.Mode.OFF,
		saved_demo if saved_demo is int else WindowWeather.Condition.HEAVY_RAIN,
		str(preferences.get_value("weather", "city", "")),
		saved_point if valid_point else Vector2.ZERO, valid_point)
	_create_menu()
	room.set_wall_pack(wall_pack if wall_pack_enabled else null)
	room.christmas.restore(preferences)
	room.set_atmosphere_mode(atmosphere_mode)
	room.set_theme(theme)
	room.set_character(character)
	for channel in SOUND_LEVEL_KEYS.size():
		room.set_sound_level(channel, _restore_sound_level(preferences, channel))
	room.set_action_sounds(action_sounds)
	room.set_desk_audio_profile(_restore_desk_audio_profile(preferences))
	room.pet_frequency = _restore_pet_frequency(preferences)
	if automatic:
		activity = Activity.WORK
	_record_timeline()
	_apply_layout()
	_apply_overlay_options()
	if native_desktop:
		if not _apply_scene_opacity(scene_opacity):
			scene_opacity = 100
		var saved_position: Variant = preferences.get_value("desktop", "position", 0) if restore else 0
		_restore_position(saved_position)
		overlay.window_input.connect(_on_overlay_input)
		overlay.close_requested.connect(_quit)
		var save_timer := Timer.new()
		save_timer.wait_time = 0.7
		save_timer.timeout.connect(_settle_position)
		add_child(save_timer)
		save_timer.start()
	activity_timer.wait_time = 1.0
	activity_timer.timeout.connect(_sample_activity)
	add_child(activity_timer)
	vitals_timer.wait_time = 1.0
	vitals_timer.timeout.connect(_tick_vitals)
	add_child(vitals_timer)
	if not _is_preview():
		vitals_timer.start()
	_follow_test_timer.wait_time = 0.4
	_follow_test_timer.timeout.connect(_poll_follow_test)
	add_child(_follow_test_timer)
	_temporary_break.one_shot = true
	_temporary_break.wait_time = TEMPORARY_BREAK_SECONDS
	_temporary_break.timeout.connect(_finish_temporary_break)
	add_child(_temporary_break)
	if _welcome_pending:
		_show_first_launch.call_deferred()
	history_timer.wait_time = 1.0
	history_timer.timeout.connect(_record_displayed_action)
	add_child(history_timer)
	_refresh_system_visibility()
	_apply_visibility()
	if _is_verification():
		_verify_desktop.call_deferred()
	elif _is_activity_verification():
		_verify_activity.call_deferred()
	elif _is_preview() and _menu_trace:
		get_tree().create_timer(25.0).timeout.connect(get_tree().quit)


func _screen_rects() -> Array[Rect2i]:
	var result: Array[Rect2i] = []
	for index in DisplayServer.get_screen_count():
		result.append(DisplayServer.screen_get_usable_rect(index))
	return result


func _primary_screen() -> int:
	return maxi(0, DisplayServer.get_primary_screen())


func _display_density(screen: int) -> float:
	# macOS window sizes and screen rectangles use the process-wide coordinate scale.
	# The per-screen backing scale can change while the login session is starting.
	if OS.get_name() == "macOS":
		return maxf(1.0, DisplayServer.screen_get_max_scale())
	return maxf(1.0, DisplayServer.screen_get_scale(screen))


func _restore_position(saved_position: Variant) -> void:
	var screens := _screen_rects()
	var identifiers := _screen_identifiers(screens.size())
	var selected := identifiers.find(_preferred_display_id) if not _preferred_display_id.is_empty() else -1
	if selected < 0 and _preferred_display_id.is_empty() and saved_position is Vector2i:
		selected = Geometry.visible_screen(Rect2i(saved_position, overlay.size), screens)
	var screen := _primary_screen() if selected < 0 else selected
	_apply_layout(false, screen)
	_active_display_id = identifiers[screen] if screen < identifiers.size() else ""
	if _preferred_display_id.is_empty():
		_preferred_display_id = _active_display_id
	if window_anchor != Geometry.ANCHOR_FREE:
		_apply_anchor()
		return
	if _restore_display_slot():
		return
	if selected < 0 or saved_position is not Vector2i:
		_dock_position()
	else:
		_set_position(Geometry.clamp_position(saved_position, overlay.size, active_usable))


func _screen_identifiers(count: int) -> PackedStringArray:
	var identifiers := PackedStringArray()
	if ActivityTracker.native_available() and ClassDB.class_has_method(ActivityTracker.NATIVE_CLASS, &"display_identifiers"):
		var value: String = ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"display_identifiers")
		identifiers = value.split("\n")
	if identifiers.size() != count:
		identifiers.resize(count)
		identifiers.fill("")
	for index in count:
		if identifiers[index].is_empty():
			identifiers[index] = "screen-%d" % index
	return identifiers


func _position_is_locked_anchor() -> bool:
	return position_locked and window_anchor != Geometry.ANCHOR_FREE


func _remember_display_slot() -> void:
	if not native_desktop or _position_is_locked_anchor() or _active_display_id.is_empty():
		return
	var positions: Variant = _display_positions.get(_active_display_id, {})
	if positions is not Dictionary:
		positions = {}
	positions[int(layout)] = Geometry.relative_position(overlay.position, overlay.size, active_usable)
	_display_positions[_active_display_id] = positions


func _restore_display_slot() -> bool:
	var positions: Variant = _display_positions.get(_active_display_id, {})
	var saved: Variant = positions.get(int(layout)) if positions is Dictionary else null
	if saved is not Vector2 or not saved.is_finite():
		return false
	_set_position(Geometry.absolute_position(saved, overlay.size, active_usable))
	return true


func _apply_layout(keep_position := false, screen := -1, keep_origin := false) -> void:
	_pressed_scene_touch = RoomArt.SceneTouch.NONE
	var old_bounds := Rect2i(overlay.position, overlay.size)
	var pivot := Vector2.ZERO if keep_origin else Geometry.resize_pivot(window_anchor, old_bounds, active_usable)
	var base := RoomArt.layout_size(layout, theme)
	if native_desktop:
		active_screen = maxi(0, overlay.current_screen) if screen < 0 else screen
		active_usable = DisplayServer.screen_get_usable_rect(active_screen)
		active_density = _display_density(active_screen)
	_resize_overlay(base, pivot, Vector2(old_bounds.position) + Vector2(old_bounds.size) * pivot, keep_position)
	room.set_work_music(_work_music())
	room.show_layout(layout, companion, activity, _apartment_pose())
	_sync_input_region()
	_update_weather_visibility()


func _resize_overlay(base: Vector2i, pivot: Vector2, origin: Vector2, keep_position := true) -> void:
	scale_factor = Geometry.scene_scale(base, active_usable.size, active_density, _size_percent())
	overlay.size = Geometry.window_size(base, scale_factor, active_density)
	room.scale = Vector2.ONE * scale_factor
	if native_desktop and _position_is_locked_anchor():
		_apply_anchor()
	elif native_desktop and keep_position:
		var position := Vector2i((origin - Vector2(overlay.size) * pivot).round())
		_set_position(Geometry.clamp_position(position, overlay.size, active_usable))
	_update_resize_hit_area()
	_place_scene_toolbar()


func _apply_overlay_options() -> void:
	overlay.always_on_top = floating
	# Keep the floating shortcut bar reachable while click-through is on.
	_scene_toolbar_window.always_on_top = floating or passthrough
	_scene_toolbar_window.mouse_passthrough = false
	overlay.mouse_passthrough = (status != null and passthrough) or not effective_visible
	_resize_grip.visible = not overlay.mouse_passthrough
	_sync_input_region()
	if overlay.mouse_passthrough:
		_pressed_scene_touch = RoomArt.SceneTouch.NONE
		room.show_scene_hover(RoomArt.SceneTouch.NONE)
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		if not effective_visible:
			_scene_actions.hide()
			_scene_weather.hide()
			_scene_pets.hide()
			_hide_scene_toolbar()
	if _resizing and not _resize_grip.visible:
		_finish_resize()
	_update_scene_toolbar_monitor()


func _dock_position() -> void:
	if native_desktop:
		_set_position(Geometry.dock_position(overlay.size, active_usable, active_density))


func _apply_anchor() -> void:
	if not native_desktop or window_anchor == Geometry.ANCHOR_FREE:
		return
	var position := Geometry.anchored_position(overlay.size, active_usable, active_density, window_anchor)
	if overlay.position != position:
		_set_position(position)


func _set_position(position: Vector2i) -> void:
	overlay.position = position
	settled_position = overlay.position
	_update_resize_hit_area()
	_place_scene_toolbar()


func _refresh_display(moved_by_user := false) -> void:
	var bounds := Rect2i(overlay.position, overlay.size)
	var screens := _screen_rects()
	if screens.is_empty():
		return
	var identifiers := _screen_identifiers(screens.size())
	var selected := Geometry.visible_screen(bounds, screens)
	if moved_by_user and selected >= 0:
		_preferred_display_id = identifiers[selected]
	else:
		var preferred := identifiers.find(_preferred_display_id)
		selected = preferred if preferred >= 0 else _primary_screen()
	var changed_display := identifiers[selected] != _active_display_id
	var base := RoomArt.layout_size(layout, theme)
	var density := _display_density(selected)
	var expected_scale := Geometry.scene_scale(base, screens[selected].size, density, _size_percent())
	var expected_size := Geometry.window_size(base, expected_scale, density)
	var changed_size: bool = overlay.size != expected_size or not room.scale.is_equal_approx(Vector2.ONE * expected_scale)
	if changed_display or selected != active_screen or screens[selected] != active_usable or (
			not is_equal_approx(density, active_density)) or changed_size:
		_active_display_id = identifiers[selected]
		_apply_layout(moved_by_user, selected)
		_sync_size_control()
		if not moved_by_user and not _position_is_locked_anchor() and not _restore_display_slot():
			if window_anchor != Geometry.ANCHOR_FREE:
				_apply_anchor()
			elif not position_locked:
				_dock_position()
		_save()


# macOS native window dragging starts on mouse-down. Interactive targets need
# to wait for motion, so keep the original grab point in screen coordinates.
func _move_from_touch(pointer: Vector2i) -> void:
	if position_locked or overlay.mouse_passthrough:
		return
	if not _touch_drag:
		if _pressed_scene_touch == RoomArt.SceneTouch.NONE or layout != Layout.STRIP or theme != Themes.Style.APARTMENT:
			return
		if Vector2(pointer - overlay.position).distance_to(_scene_press_position) <= TOUCH_SLOP * active_density:
			return
		_drag_origin = overlay.position
		_pressed_scene_touch = RoomArt.SceneTouch.NONE
		_touch_drag = true
		dragging = true
		_hide_scene_toolbar()
	overlay.position = pointer - Vector2i(_scene_press_position.round())


func _on_overlay_input(event: InputEvent) -> void:
	if _welcome_pending:
		return
	if _resizing:
		if event is InputEventMouseMotion:
			_drag_resize(DisplayServer.mouse_get_position())
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			_drag_resize(DisplayServer.mouse_get_position())
			_finish_resize()
		return
	if event is InputEventMouseMotion:
		if event.button_mask & MOUSE_BUTTON_MASK_LEFT and (
				_touch_drag or _pressed_scene_touch != RoomArt.SceneTouch.NONE):
			var pointer := overlay.position + Vector2i(event.position.round())
			_move_from_touch(DisplayServer.mouse_get_position() if _touch_drag else pointer)
			if _touch_drag:
				return
		if not _shortcut_menu_open():
			_update_scene_toolbar_hover(event.position)
		if _pressed_scene_touch != RoomArt.SceneTouch.NONE and (
			event.position.distance_to(_scene_press_position) > TOUCH_SLOP * active_density):
			_pressed_scene_touch = RoomArt.SceneTouch.NONE
		var touch := _scene_touch_at_pointer(event.position)
		room.show_scene_hover(touch if event.button_mask == 0 else RoomArt.SceneTouch.NONE)
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND
			if touch != RoomArt.SceneTouch.NONE and event.button_mask == 0 else Input.CURSOR_ARROW)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		if _touch_drag:
			if native_desktop:
				_move_from_touch(DisplayServer.mouse_get_position())
			_touch_drag = false
		if dragging:
			_settle_position.call_deferred()
		if _pressed_scene_touch != RoomArt.SceneTouch.NONE:
			var touch := _scene_touch_at_pointer(event.position)
			# Track the pet under the initial press even when it walks out from under the pointer.
			if _pressed_scene_touch in [RoomArt.SceneTouch.CAT, RoomArt.SceneTouch.DOG]:
				touch = _pressed_scene_touch
			if touch == _pressed_scene_touch and event.position.distance_to(_scene_press_position) <= TOUCH_SLOP * active_density:
				if room.activate_scene_touch(touch):
					_apply_scene_vitals(touch)
			_pressed_scene_touch = RoomArt.SceneTouch.NONE
		return
	if _menu_host != null and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		if not event.pressed:
			_pressed_scene_touch = RoomArt.SceneTouch.NONE
			_request_context.call_deferred(ContextSource.SCENE, DisplayServer.mouse_get_position(), false)
		return
	if event is InputEventMouseButton and event.pressed:
		room.show_scene_hover(RoomArt.SceneTouch.NONE)
		if event.button_index == MOUSE_BUTTON_LEFT:
			_hide_scene_toolbar()
			if _resize_grip.visible and _grip_rect().has_point(event.position):
				_begin_resize(DisplayServer.mouse_get_position())
			else:
				_pressed_scene_touch = _scene_touch_at_pointer(event.position)
				_scene_press_position = event.position
				if _pressed_scene_touch == RoomArt.SceneTouch.NONE and not position_locked:
					if not dragging:
						_drag_origin = overlay.position
					dragging = true
					overlay.start_drag()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_pressed_scene_touch = RoomArt.SceneTouch.NONE
			_hide_scene_toolbar()
			_open_desk_menu(DisplayServer.mouse_get_position())


func _scene_touch_at_pointer(point: Vector2) -> RoomArt.SceneTouch:
	if dragging or overlay.mouse_passthrough or _shortcut_menu_open() or (
		_resize_grip.visible and _grip_rect().has_point(point)):
		return RoomArt.SceneTouch.NONE
	return room.scene_touch_at(room.to_local(point), 18.0 * active_density / room.global_scale.x)


func _create_scene_toolbar() -> void:
	_scene_toolbar_window.hide()
	_scene_toolbar_window.borderless = true
	_scene_toolbar_window.unresizable = true
	_scene_toolbar_window.unfocusable = true
	_scene_toolbar_window.transparent = true
	_scene_toolbar_window.transparent_bg = true
	add_child(_scene_toolbar_window)
	_toolbar_hint.hide()
	_toolbar_hint.borderless = true
	_toolbar_hint.unfocusable = true
	_toolbar_hint.transparent = true
	_toolbar_hint.transparent_bg = true
	_toolbar_hint.mouse_passthrough = true
	add_child(_toolbar_hint)
	_toolbar_hint.add_child(_toolbar_hint_surface)
	_toolbar_hint_surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_toolbar_hint_surface.add_child(_toolbar_hint_label)
	_scene_toolbar.scene_requested.connect(func():
		_set_room_theme(Themes.Style.APARTMENT if theme == Themes.Style.OFFICE else Themes.Style.OFFICE))
	_scene_toolbar.character_requested.connect(func():
		_set_character(Resident.Character.BOY if character == Resident.Character.GIRL else Resident.Character.GIRL))
	_scene_toolbar.layout_requested.connect(func():
		_set_layout(Layout.ROOM if layout == Layout.STRIP else Layout.STRIP))
	_scene_toolbar.mode_requested.connect(func(): _select_menu(Action.AUTOMATIC))
	_scene_toolbar.activity_requested.connect(_open_scene_actions)
	_scene_toolbar.weather_requested.connect(_open_scene_weather)
	_scene_toolbar.pet_requested.connect(_open_scene_pets)
	_scene_toolbar.mute_requested.connect(_select_menu.bind(Action.MUTE))
	_scene_toolbar_window.add_child(_scene_toolbar)
	_scene_toolbar_timer.wait_time = SCENE_TOOLBAR_NEAR_POLL_SECONDS
	add_child(_scene_toolbar_timer)
	_scene_toolbar_timer.timeout.connect(_poll_scene_toolbar)
	for menu in [_scene_actions, _scene_weather, _scene_pets]:
		_attach_popup(menu)
	_scene_actions.id_pressed.connect(_select_scene_activity)
	_scene_weather.id_pressed.connect(_select_scene_weather)
	_scene_pets.id_pressed.connect(_set_companion)
	overlay.mouse_exited.connect(func():
		# A quick pull from a pet at the floor can cross the edge before the first motion.
		if not (layout == Layout.STRIP and theme == Themes.Style.APARTMENT and native_desktop
				and _pressed_scene_touch != RoomArt.SceneTouch.NONE
				and DisplayServer.mouse_get_button_state() & MOUSE_BUTTON_MASK_LEFT):
			_pressed_scene_touch = RoomArt.SceneTouch.NONE
		room.show_scene_hover(RoomArt.SceneTouch.NONE)
		Input.set_default_cursor_shape(Input.CURSOR_ARROW))


func _sync_scene_toolbar() -> void:
	_scene_toolbar.sync(_settings_are_dark(), layout == Layout.STRIP,
		theme == Themes.Style.APARTMENT, action_sounds,
		automatic and not _follow_paused, ActivityTracker.native_available(), character == Resident.Character.GIRL)
	_place_scene_toolbar()


func _scene_usable_rect() -> Rect2i:
	if active_usable.has_area():
		return active_usable
	return Rect2i(overlay.position, overlay.size).grow(800)


func _place_scene_toolbar(preferred_side := -1) -> void:
	var usable := _scene_usable_rect()
	var gap := roundi(4 * active_density)
	var bar_size := _scene_toolbar.fit(usable.size.x - gap * 2, active_density)
	var above := overlay.position.y - usable.position.y
	var below := usable.end.y - (overlay.position.y + overlay.size.y)
	var menu_space := bar_size.y + 2 * gap + roundi(190 * active_density)
	if preferred_side < 0 and _scene_toolbar_window.visible:
		preferred_side = int(_scene_toolbar_above)
	if preferred_side == 1 and above >= bar_size.y + gap:
		_scene_toolbar_above = true
	elif preferred_side == 0 and below >= bar_size.y + gap:
		_scene_toolbar_above = false
	else:
		_scene_toolbar_above = above >= menu_space or above >= below
	if maxi(above, below) < bar_size.y + gap:
		_hide_scene_toolbar()
	var x := clampi(overlay.position.x + roundi((overlay.size.x - bar_size.x) * 0.5),
		usable.position.x + gap, usable.end.x - gap - bar_size.x)
	var y := overlay.position.y - gap - bar_size.y if _scene_toolbar_above else overlay.position.y + overlay.size.y + gap
	_scene_toolbar_window.size = bar_size
	_scene_toolbar_window.position = Vector2i(x, y)


func _scene_toolbar_activation_area(above: bool) -> Rect2:
	var center_x := overlay.size.x * 0.5
	var width := minf(overlay.size.x, maxf(overlay.size.x * 0.5, _scene_toolbar_window.size.x + 48 * active_density))
	var height := minf(roundf(34 * active_density), overlay.size.y * 0.32)
	var outer_margin := roundf(8 * active_density)
	var y := -outer_margin if above else overlay.size.y - height
	return Rect2(center_x - width * 0.5, y, width, height + outer_margin)


func _update_scene_toolbar_monitor() -> void:
	# Click-through still needs pointer polling so the shortcut bar can appear.
	var should_track := native_desktop and effective_visible and (
		passthrough or floating or _scene_toolbar_window.visible)
	if not should_track:
		_scene_toolbar_timer.stop()
	elif _scene_toolbar_timer.is_stopped() or (_scene_toolbar_window.visible and
			_scene_toolbar_timer.wait_time > SCENE_TOOLBAR_NEAR_POLL_SECONDS):
		_scene_toolbar_timer.start(SCENE_TOOLBAR_NEAR_POLL_SECONDS)


func _scene_toolbar_poll_interval(pointer: Vector2) -> float:
	var approach := _scene_toolbar_activation_area(true).merge(_scene_toolbar_activation_area(false))
	if _scene_toolbar_window.visible or approach.grow(SCENE_TOOLBAR_APPROACH_MARGIN * active_density).has_point(pointer):
		return SCENE_TOOLBAR_NEAR_POLL_SECONDS
	return SCENE_TOOLBAR_IDLE_POLL_SECONDS


func _pointer_buttons() -> int:
	if OS.has_feature("windows") and ActivityTracker.native_available() and (
			ClassDB.class_has_method(ActivityTracker.NATIVE_CLASS, &"pointer_buttons")):
		return ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"pointer_buttons")
	return DisplayServer.mouse_get_button_state()


func _poll_scene_toolbar() -> void:
	var screen_pointer := DisplayServer.mouse_get_position()
	_poll_toolbar_at(screen_pointer, _pointer_buttons())


func _poll_toolbar_at(screen_pointer: Vector2i, buttons: int) -> void:
	if not effective_visible:
		return
	var pointer := Vector2(screen_pointer - overlay.position)
	var over_settings := settings != null and settings.visible and (
		Rect2i(settings.position, settings.size).has_point(screen_pointer))
	if _scene_toolbar_window.visible or (buttons == 0 and not over_settings):
		_update_scene_toolbar_hover(pointer)
	var interval := _scene_toolbar_poll_interval(pointer)
	if passthrough:
		interval = minf(interval, 0.05)
	if native_desktop and (passthrough or floating or _scene_toolbar_window.visible) and (
			_scene_toolbar_timer.is_stopped() or _scene_toolbar_timer.wait_time != interval):
		_scene_toolbar_timer.start(interval)


func _hide_scene_toolbar() -> void:
	_update_toolbar_hint("")
	_scene_toolbar_window.hide()
	_scene_toolbar_hide_at = -1
	_update_scene_toolbar_monitor()


func _shortcut_menu_open() -> bool:
	return _scene_actions.visible or _scene_weather.visible or _scene_pets.visible or (
		desktop_menu != null and desktop_menu.visible) or (status_menu != null and status_menu.visible)


func _update_scene_toolbar_hover(pointer: Vector2, now := -1) -> void:
	if dragging or _resizing or not effective_visible:
		_hide_scene_toolbar()
		return
	if _shortcut_menu_open():
		_update_toolbar_hint("")
		_scene_toolbar_hide_at = -1
		return
	if _resize_grip.visible and _grip_rect().has_point(pointer):
		_hide_scene_toolbar()
		return
	var bar := Rect2(_scene_toolbar_window.position - overlay.position, _scene_toolbar_window.size)
	if not _scene_toolbar_window.visible:
		var region := overlay.mouse_passthrough_polygon
		if not region.is_empty() and not Geometry2D.is_point_in_polygon(pointer, region):
			return
		var near_top := _scene_toolbar_activation_area(true).has_point(pointer)
		if not near_top and not _scene_toolbar_activation_area(false).has_point(pointer):
			return
		_place_scene_toolbar(int(near_top))
		if not _scene_usable_rect().encloses(Rect2i(_scene_toolbar_window.position, _scene_toolbar_window.size)):
			return
		_scene_toolbar_window.show()
		_remove_scene_window_shadow(_scene_toolbar_window)
		_update_scene_toolbar_monitor()
		return
	if Time.get_ticks_msec() >= _toolbar_notice_until:
		var button := _scene_toolbar.button_at(pointer - bar.position) if bar.has_point(pointer) else null
		var title := tr(str(button.get_meta(&"hover_title"))) if button != null else ""
		_update_toolbar_hint(title, button)
	if _scene_toolbar_activation_area(_scene_toolbar_above).merge(bar).grow(9.0 * active_density).has_point(pointer):
		_scene_toolbar_hide_at = -1
		return
	var timestamp := Time.get_ticks_msec() if now < 0 else now
	if _scene_toolbar_hide_at < 0:
		_scene_toolbar_hide_at = timestamp + SCENE_TOOLBAR_HIDE_DELAY_MS
	elif timestamp >= _scene_toolbar_hide_at:
		_hide_scene_toolbar()


func _update_toolbar_hint(title: String, button: Button = null, immediate := false) -> void:
	var now := Time.get_ticks_msec()
	if title.is_empty() or button == null:
		_toolbar_notice_until = 0
	if title != _toolbar_hint_text or button != _toolbar_hint_button:
		_toolbar_hint_text = title
		_toolbar_hint_button = button
		_toolbar_hint_since = now
		_toolbar_hint.hide()
	if title.is_empty() or button == null or (not immediate and now - _toolbar_hint_since < 320):
		return
	var bounds := _shortcut_bounds(button)
	if _toolbar_hint.visible and bounds == _toolbar_hint_bounds:
		return
	_toolbar_hint_bounds = bounds
	_toolbar_hint_surface.theme = SettingsTheme.scene_hint(_settings_are_dark(), active_density)
	_toolbar_hint_label.add_theme_font_size_override("font_size", roundi(12 * active_density))
	_toolbar_hint_label.text = title
	_toolbar_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var usable := _scene_usable_rect()
	var bar := Rect2i(_scene_toolbar_window.position, _scene_toolbar_window.size)
	var size := Vector2i(_toolbar_hint_surface.get_combined_minimum_size().ceil())
	var hint := _scene_menu_rect(bar, _scene_toolbar_above, size, usable)
	if not usable.encloses(hint):
		hint = _scene_menu_rect(bar, not _scene_toolbar_above, size, usable)
	if usable.encloses(hint):
		hint.position.x = clampi(bounds.get_center().x - size.x / 2, usable.position.x, usable.end.x - size.x)
		_toolbar_hint.position = hint.position
		_toolbar_hint.size = size
		_toolbar_hint.show()
		_remove_scene_window_shadow(_toolbar_hint)
	else:
		_toolbar_hint.hide()


func _shortcut_bounds(button: Button) -> Rect2i:
	var local := SceneToolbar.button_bounds(button)
	return Rect2i(_scene_toolbar_window.position + Vector2i(local.position.round()), Vector2i(local.size.round()))


func _open_scene_actions() -> void:
	if not _scene_toolbar_window.visible:
		return
	_scene_actions.clear()
	var titles := _activity_options(true)
	if automatic and not _follow_paused:
		var label := "临时休息（30 秒）" if _temporary_break.is_stopped() else "立即恢复跟随"
		_scene_actions.add_icon_item(_scene_toolbar.popup_icon("break" if _temporary_break.is_stopped() else "mode", active_density), tr(label), TEMPORARY_BREAK_ID)
	var icons := OFFICE_ACTION_ICONS if theme == Themes.Style.OFFICE else ROOM_ACTION_ICONS
	var groups := _activity_groups()
	for group in groups:
		_scene_actions.add_item(tr(group[0]), 1000 + _scene_actions.item_count)
		_scene_actions.set_item_disabled(_scene_actions.item_count - 1, true)
		for index: int in group[1]:
			var icon := _scene_toolbar.popup_icon(icons[index], active_density)
			_scene_actions.add_icon_radio_check_item(icon, tr(titles[index]), index)
			if not automatic and index == _manual_activity_index(titles.size()):
				_scene_actions.set_item_checked(_scene_actions.item_count - 1, true)
	_popup_scene_menu(_scene_actions, _scene_toolbar.shortcut_button(&"activity"))


func _select_scene_activity(id: int) -> void:
	if id != TEMPORARY_BREAK_ID:
		_set_activity(id)
	elif _temporary_break.is_stopped():
		_start_temporary_break()
	else:
		_finish_temporary_break()


func _open_scene_pets() -> void:
	if not _scene_toolbar_window.visible or theme != Themes.Style.APARTMENT:
		return
	_scene_pets.clear()
	for index in RoomArt.COMPANION_TITLES.size():
		var icon := _scene_toolbar.popup_icon("no_pet" if index == Companion.NONE else "pet", active_density)
		_scene_pets.add_icon_radio_check_item(icon, tr(RoomArt.COMPANION_TITLES[index]), index)
		_scene_pets.set_item_checked(index, index == companion)
	_popup_scene_menu(_scene_pets, _scene_toolbar.shortcut_button(&"pet"))


func _open_scene_weather() -> void:
	if not _scene_toolbar_window.visible:
		return
	_scene_weather.clear()
	var off_id := WindowWeather.LABELS.size()
	var local_id := off_id + 1
	_scene_weather.add_icon_radio_check_item(_scene_toolbar.popup_icon("off", active_density),
		tr("关闭天气效果"), off_id)
	_scene_weather.set_item_checked(0, weather.mode == WindowWeather.Mode.OFF)
	var live_available := weather.has_live_service()
	var local_title := "当地天气"
	if not live_available:
		local_title = "当地天气（此版本暂不可用）"
	elif not weather.has_city:
		local_title = "设置当地天气…"
	_scene_weather.add_icon_radio_check_item(_scene_toolbar.popup_icon("location", active_density),
		tr(local_title), local_id)
	_scene_weather.set_item_disabled(1, not live_available)
	_scene_weather.set_item_checked(1, live_available and weather.has_city and weather.mode == WindowWeather.Mode.LOCAL)
	_scene_weather.add_item(tr("模拟天气"), local_id + 1)
	_scene_weather.set_item_disabled(_scene_weather.item_count - 1, true)
	for condition: int in WindowWeather.MENU_ORDER:
		var icon := _scene_toolbar.popup_icon(WEATHER_ICONS[condition], active_density)
		_scene_weather.add_icon_radio_check_item(icon, tr(WindowWeather.LABELS[condition]), condition)
		_scene_weather.set_item_checked(_scene_weather.item_count - 1,
			weather.mode == WindowWeather.Mode.DEMO and weather.demo == condition)
	_popup_scene_menu(_scene_weather, _scene_toolbar.shortcut_button(&"weather"))


func _select_scene_weather(id: int) -> void:
	var off_id := WindowWeather.LABELS.size()
	var mode := WindowWeather.Mode.DEMO
	if id == off_id:
		mode = WindowWeather.Mode.OFF
	elif id == off_id + 1:
		if not weather.has_live_service():
			return
		mode = WindowWeather.Mode.LOCAL
	elif id < 0 or id >= off_id:
		return
	var condition := id if mode == WindowWeather.Mode.DEMO else weather.demo
	_set_weather(mode, condition, weather.city, weather.coordinates, weather.has_city)
	if weather_panel != null:
		weather_panel.select_weather(mode, condition)
	if mode == WindowWeather.Mode.LOCAL and not weather.has_city:
		_show_settings()
		_navigate_settings(Sidebar.Page.ADVANCED)
		_advanced_sections.current_tab = _weather_section


func _popup_scene_menu(menu: PopupMenu, button: Button) -> void:
	_update_toolbar_hint("")
	menu.theme = SettingsTheme.room_menu(_settings_are_dark(), active_density)
	var bounds := Rect2i(_scene_toolbar_window.position, _scene_toolbar_window.size)
	var usable := _scene_usable_rect()
	var scene := Rect2i(overlay.position, overlay.size)
	var size := _fit_popup(menu, usable)
	bounds.position.x = _shortcut_bounds(button).get_center().x - size.x / 2
	button.theme_type_variation = &"OpenShortcut"
	menu.popup_hide.connect(func() -> void: button.theme_type_variation = &"", CONNECT_ONE_SHOT)
	var rect := _scene_popup_rect(bounds, scene, _scene_toolbar_above, size, usable)
	if _menu_host != null:
		_present_menu.call_deferred(menu, rect)
	else:
		menu.popup(rect)
		if floating or passthrough:
			_float_open_menu(menu)


func _fit_popup(menu: PopupMenu, usable: Rect2i) -> Vector2i:
	if _menu_host != null:
		_dismiss_menu()
		_menu_host.hide()
		# Embedded PopupMenu clamps minimum size to its parent during layout.
		# Measure against the monitor, never against the previously open menu.
		_menu_host.size = usable.size
	menu.max_size = usable.size
	menu.reset_size()
	var measured := menu.size
	if _menu_host != null:
		measured = Geometry.window_size(measured, 1.0, active_density)
	return measured.min(usable.size)


func _scene_popup_rect(anchor: Rect2i, scene: Rect2i, above: bool, size: Vector2i, usable: Rect2i) -> Rect2i:
	var preferred := _scene_menu_rect(anchor, above, size, usable)
	if usable.encloses(preferred):
		return preferred
	var opposite_edge := Rect2i(anchor.position.x, scene.position.y, anchor.size.x, scene.size.y)
	var opposite := _scene_menu_rect(opposite_edge, not above, size, usable)
	if usable.encloses(opposite):
		return opposite
	# Open toward the room and keep the menu within the screen's usable area.
	var over_scene := _scene_menu_rect(anchor, not above, size, usable)
	over_scene.position = Geometry.clamp_position(over_scene.position, size, usable)
	return over_scene


func _remove_scene_window_shadow(window: Window) -> void:
	if not native_desktop or not window.visible or window.is_embedded() or not ActivityTracker.native_available() or (
		not ClassDB.class_has_method(ActivityTracker.NATIVE_CLASS, &"remove_window_shadow")):
		return
	var window_id := window.get_window_id()
	if window_id <= 0:
		return
	var handle := DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE, window_id)
	if handle != 0:
		ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"remove_window_shadow", handle)


func _scene_menu_rect(anchor: Rect2i, above: bool, size: Vector2i, usable: Rect2i) -> Rect2i:
	var gap := roundi(4 * active_density)
	var x := clampi(anchor.position.x, usable.position.x, maxi(usable.position.x, usable.end.x - size.x))
	var y := anchor.position.y - gap - size.y if above else anchor.end.y + gap
	return Rect2i(Vector2i(x, y), size)


func _grip_pivot() -> Vector2:
	return _resize_pivot if _resizing else Geometry.resize_pivot(window_anchor,
		Rect2i(overlay.position, overlay.size), active_usable)


func _grip_rect() -> Rect2:
	var side := minf(32.0 * active_density, mini(overlay.size.x, overlay.size.y) * 0.5)
	var size := Vector2.ONE * side
	# At 70% the upper corner otherwise consumes the right-hand office lamp.
	if layout == Layout.STRIP and theme == Themes.Style.OFFICE:
		size.y = minf(side, 12.0 * scale_factor)
	return Rect2((Vector2(overlay.size) - size) * Geometry.grip_corner(_grip_pivot()), size)


func _update_resize_hit_area() -> void:
	var area := _grip_rect()
	var corner := Geometry.grip_corner(_grip_pivot())
	_resize_grip.position = area.position
	_resize_grip.size = area.size
	_sync_input_region()
	_resize_grip.mouse_default_cursor_shape = Control.CURSOR_BDIAGSIZE if corner.x == corner.y else (
		Control.CURSOR_FDIAGSIZE)


# Crop the live room once, including all art, animation and hit targets.
func _sync_input_region() -> void:
	var crop := layout == Layout.STRIP and theme == Themes.Style.APARTMENT
	var view: Rect2 = room.apartment_view()
	var zoom := RoomArt.COMPACT_SIZE.y / view.size.y if crop else 1.0
	room_frame.clip_contents = crop
	room_frame.scale = Vector2.ONE * zoom
	room_frame.size = view.size * scale_factor
	room_frame.position = ((Vector2(overlay.size) - room_frame.size * zoom) * 0.5).round() if crop else Vector2.ZERO
	room.position = -view.position * scale_factor
	_camera_corner.visible = crop
	if crop:
		var cut_left := view == RoomArt.LOUNGE_VIEW
		_camera_corner.position = Vector2.ZERO if cut_left else Vector2(room_frame.size.x, 0)
		_camera_corner.scale = Vector2(1 if cut_left else -1, 1) * scale_factor
	var polygon := PackedVector2Array()
	if crop and not overlay.mouse_passthrough:
		var margin := 0.0 if position_locked else MINI_DRAG_MARGIN * active_density
		var left := maxf(0, floorf(room_frame.position.x - margin))
		var right := minf(overlay.size.x, ceilf(room_frame.position.x + room_frame.size.x * zoom + margin))
		polygon = Geometry.compact_input_polygon(overlay.size, left, right, _grip_rect())
	if overlay.mouse_passthrough_polygon != polygon:
		overlay.mouse_passthrough_polygon = polygon


func _begin_resize(pointer: Vector2i) -> void:
	_resize_pivot = _grip_pivot()
	_resize_origin = Vector2(overlay.position) + Vector2(overlay.size) * _resize_pivot
	_resize_start = pointer
	_resize_start_scale = scale_factor
	_resize_changed = false
	_resizing = true
	set_process(true)


func _drag_resize(pointer: Vector2i) -> void:
	if pointer == _resize_start and not _resize_changed:
		return
	var base := RoomArt.layout_size(layout, theme)
	var percent := Geometry.dragged_size_percent(Vector2(pointer - _resize_start), base,
		active_density, _resize_start_scale, _resize_pivot)
	if is_equal_approx(Geometry.scene_scale(base, active_usable.size, active_density, percent), scale_factor):
		return
	_resize_changed = _set_size_percent(percent, false) or _resize_changed


func _finish_resize() -> void:
	_resizing = false
	set_process(false)
	_update_resize_hit_area()
	if _resize_changed:
		_save()
	_resize_changed = false


func _process(_delta: float) -> void:
	_drag_resize(DisplayServer.mouse_get_position())
	if (DisplayServer.mouse_get_button_state() & MOUSE_BUTTON_MASK_LEFT) == 0:
		_finish_resize()


func _open_desk_menu(position: Vector2i) -> void:
	_update_toolbar_hint("")
	var screen := DisplayServer.get_screen_from_rect(Rect2i(position, Vector2i.ONE))
	var usable := DisplayServer.screen_get_usable_rect(screen) if screen >= 0 else Rect2i()
	var density := _display_density(screen) if screen >= 0 else active_density
	if not usable.has_area():
		usable = _scene_usable_rect()
	_rebuild_menu()
	_update_desk_menu_theme(_settings_are_dark(), density)
	var size := _fit_popup(desktop_menu, usable)
	_present_menu(desktop_menu, Geometry.context_menu_rect(position, size, usable, roundi(4 * density)))


func _recover_desktop() -> void:
	if _welcome_pending:
		var welcome := get_node_or_null("Welcome") as Window
		if welcome != null and welcome.visible:
			welcome.grab_focus()
		return
	shown = true
	_set_passthrough(false)
	_apply_visibility()
	_hide_scene_toolbar()
	for menu in [desktop_menu, status_menu]:
		if menu != null and menu.visible:
			menu.hide()
	_show_settings()
	if native_desktop and settings.get_window_id() > 0:
		DisplayServer.window_move_to_foreground(settings.get_window_id())


func _settle_position() -> void:
	_refresh_system_visibility()
	_refresh_occlusion()
	_sample_input_counts()
	if settings != null and settings.visible:
		if OS.has_feature("windows"):
			_sync_settings_scale(false)
		_sync_settings_theme()
		_sync_previews()
	var reopen: bool = _observing_reopen and ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"take_reopen") == 1
	if instance_claimed and FileAccess.file_exists(RECOVERY_REQUEST):
		reopen = DirAccess.remove_absolute(RECOVERY_REQUEST) == OK or reopen
	if reopen:
		_recover_desktop()
	if _welcome_pending:
		return
	if _resizing or (dragging and native_desktop and (DisplayServer.mouse_get_button_state() & MOUSE_BUTTON_MASK_LEFT) != 0):
		return
	# Native drag starts on mouse-down, even for a stationary click.
	var moved_by_user := dragging and overlay.position != _drag_origin
	_touch_drag = false
	dragging = false
	_refresh_display(moved_by_user)
	if moved_by_user and not position_locked and window_anchor != Geometry.ANCHOR_FREE:
		window_anchor = Geometry.ANCHOR_FREE
		if anchor_choices != null:
			anchor_choices.select(window_anchor)
	if _position_is_locked_anchor() or (not moved_by_user and window_anchor != Geometry.ANCHOR_FREE):
		_apply_anchor()
	elif overlay.position != settled_position:
		_set_position(Geometry.clamp_position(overlay.position, overlay.size, active_usable))
	var saved_position: Variant = preferences.get_value("desktop", "position", 0)
	if not _is_preview() and (saved_position is not Vector2i or saved_position != overlay.position
			or preferences.get_value("desktop", "preferred_display", "") != _preferred_display_id
			or preferences.get_value("desktop", "anchor", Geometry.ANCHOR_FREE) != window_anchor
			or preferences.get_value("desktop", "position_locked", false) != position_locked):
		_save()


func _create_menu() -> void:
	desktop_menu = _make_menu(&"DeskMenu")
	_update_desk_menu_theme(_settings_are_dark(), 1.0)
	if native_desktop and DisplayServer.has_feature(DisplayServer.FEATURE_STATUS_INDICATOR):
		# Keep the tray unbound so both buttons open the same themed menu.
		status_menu = _make_menu(&"StatusMenu")
		status = StatusIndicator.new()
		status.icon = preload("res://art/paw.svg")
		_update_status_tooltip()
		status.pressed.connect(_tray_pressed, CONNECT_DEFERRED)
		add_child(status)
	else:
		passthrough = false
	_rebuild_menu()


func _create_menu_host() -> void:
	_menu_host = Window.new()
	_menu_host.name = "MenuHost"
	_menu_host.hide()
	_menu_host.borderless = true
	_menu_host.unresizable = true
	_menu_host.transparent = true
	_menu_host.transparent_bg = true
	_menu_host.always_on_top = true
	_menu_host.gui_embed_subwindows = true
	_menu_host.disable_3d = true
	_menu_host.close_requested.connect(_dismiss_menu)
	_menu_host.focus_exited.connect(_check_menu_focus, CONNECT_DEFERRED)
	add_child(_menu_host)
	if OS.has_feature("windows") and ActivityTracker.native_available() and (
			ClassDB.class_has_method(ActivityTracker.NATIVE_CLASS, &"context_window")):
		_context_bridge = _context_window(overlay, ContextOp.ATTACH)
		if _context_bridge:
			get_tree().process_frame.connect(_poll_context_events)
	if _menu_trace:
		print("Menu Windows event bridge: ", _context_bridge)


func _context_window(window: Window, operation: int) -> bool:
	var handle := DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE, window.get_window_id())
	return ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"context_window", handle, operation) == 1


func _poll_context_events() -> void:
	var source: int = ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"take_context_event")
	if source:
		_request_context(source, DisplayServer.mouse_get_position(), true)
	if _active_popup == null or not _menu_host.visible:
		return
	var foreground := _context_window(_menu_host, ContextOp.FOREGROUND)
	var buttons := _pointer_buttons()
	var outside := not Rect2i(_menu_host.position, _menu_host.size).has_point(DisplayServer.mouse_get_position())
	var clicked_outside := outside and (buttons & ~_menu_buttons) != 0
	_menu_buttons = buttons
	# Keep outside clicks live even while foreground ownership settles.
	var settling := Time.get_ticks_msec() < _menu_focus_ready_at
	if (_menu_had_focus and not foreground and not settling) or clicked_outside:
		if _menu_trace:
			print("Menu dismissal: outside=", clicked_outside, " foreground=", foreground)
		_dismiss_menu()
	elif foreground or settling:
		_menu_had_focus = foreground


func _request_context(source: int, position: Vector2i, native_event: bool) -> void:
	var now := Time.get_ticks_msec()
	if _menu_trace:
		print("Menu request ", now, " source=", source, " native=", native_event)
	# The same release can arrive from both Godot and the HWND subclass.
	if source == _last_source and native_event != _last_native and now - _last_request < 200:
		return
	_last_request = now
	_last_source = source
	_last_native = native_event
	if source == ContextSource.TRAY:
		_open_status_menu(MOUSE_BUTTON_RIGHT, position)
	elif source == ContextSource.SCENE and effective_visible and not overlay.mouse_passthrough and not _welcome_pending and not _resizing:
		_hide_scene_toolbar()
		_open_desk_menu(position)


func _attach_popup(menu: PopupMenu) -> void:
	menu.prefer_native_menu = false
	if _menu_host == null:
		menu.unfocusable = true
		add_child(menu)
		return
	_menu_host.add_child(menu)
	menu.window_input.connect(_hosted_menu_input.bind(menu))
	menu.popup_hide.connect(_popup_closed.bind(menu))


func _check_menu_focus() -> void:
	# Embedded child focus also emits focus_exited. Only dismiss on OS focus loss.
	# Windows caches activation asynchronously. Poll actual foreground ownership instead.
	if _context_bridge:
		return
	if _menu_host.visible and not DisplayServer.window_is_focused(_menu_host.get_window_id()):
		_dismiss_menu()


func _dismiss_menu() -> void:
	if _active_popup != null:
		_active_popup.hide()


func _popup_closed(menu: PopupMenu) -> void:
	if menu == _active_popup:
		if _menu_trace:
			print("Menu closed ", menu.name, " at ", Time.get_ticks_msec())
		_active_popup = null
		_hide_unused_host.call_deferred()


func _hide_unused_host() -> void:
	if _active_popup == null and _menu_host.visible:
		_menu_host.hide()


func _present_menu(menu: PopupMenu, rect: Rect2i) -> void:
	if _menu_host == null:
		menu.popup(rect)
		return
	_dismiss_menu()
	_menu_host.size = rect.size
	_menu_host.position = rect.position
	_menu_host.show()
	if _context_bridge:
		_menu_buttons = _pointer_buttons()
		_menu_had_focus = _context_window(_menu_host, ContextOp.RAISE)
	else:
		_menu_host.grab_focus()
	_active_popup = menu
	if _menu_trace:
		print("Menu opening ", menu.name, " at ", Time.get_ticks_msec(), " foreground=", _menu_had_focus)
	# Host placement is in screen coordinates, the embedded menu is local.
	menu.popup(Rect2i(Vector2i.ZERO, _menu_host.size))
	# PopupMenu.popup() re-enables FLAG_POPUP. Clear it AFTER opening so
	# Popup::_parent_focused cannot close the menu on delayed host activation.
	# The host handles outside clicks and focus loss, and we handle Esc.
	menu.popup_window = false
	_menu_focus_ready_at = Time.get_ticks_msec() + 300
	if _menu_trace and _context_bridge:
		await get_tree().create_timer(0.25).timeout
		if _active_popup == menu and _menu_host.visible:
			print("Menu visible=", menu.visible, " hit=", _context_window(_menu_host, ContextOp.HIT_TEST))


func _hosted_menu_input(event: InputEvent, menu: PopupMenu) -> void:
	if event.is_action_pressed(&"ui_cancel") and _active_popup == menu:
		_dismiss_menu()


func _tray_pressed(button: int, position: Vector2i) -> void:
	if button not in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		return
	# The Windows indicator sends a button-down notification. Don't hand
	# the corresponding release to a menu that wasn't open at press time.
	var mask := MOUSE_BUTTON_MASK_RIGHT if button == MOUSE_BUTTON_RIGHT else MOUSE_BUTTON_MASK_LEFT
	var deadline := Time.get_ticks_msec() + 2500
	while _pointer_buttons() & mask:
		if Time.get_ticks_msec() >= deadline:
			return
		await get_tree().process_frame
	if button == MOUSE_BUTTON_RIGHT:
		_request_context(ContextSource.TRAY, position, false)
	else:
		_open_status_menu(button, position)


func _make_menu(menu_name: StringName) -> PopupMenu:
	var menu := ShortcutMenu.new()
	menu.name = menu_name
	_attach_popup(menu)
	menu.id_pressed.connect(_select_menu)
	return menu


func _open_status_menu(_mouse_button: int, mouse_position: Vector2i) -> void:
	if _welcome_pending:
		_recover_desktop()
		return
	if status_menu == null or (status_menu.visible and _active_popup == status_menu):
		return
	_update_toolbar_hint("")
	_rebuild_menu()
	var screen := DisplayServer.get_screen_from_rect(Rect2i(mouse_position, Vector2i.ONE))
	var usable := DisplayServer.screen_get_usable_rect(screen) if screen >= 0 else active_usable
	if not usable.has_area():
		usable = _scene_usable_rect()
	var density := _display_density(screen) if screen >= 0 else active_density
	_status_menu_density = density
	status_menu.theme = SettingsTheme.room_menu(_settings_are_dark(), density)
	_update_menu_icons(status_menu, density)
	var size := _fit_popup(status_menu, usable)
	var anchor := mouse_position
	if status != null:
		var indicator := status.get_rect()
		if indicator.has_area() and indicator.end.x > usable.position.x and (
				indicator.position.x < usable.end.x and abs(indicator.end.y - usable.position.y) < 80 * density):
			anchor = Vector2i(indicator.position.x, indicator.end.y)
	_present_menu(status_menu, Geometry.context_menu_rect(anchor, size, usable, roundi(4 * density)))
	if _menu_host == null:
		_float_open_menu(status_menu)


func _float_open_menu(menu: PopupMenu) -> void:
	# PopupMenu.popup() establishes a transient parent. macOS requires detaching
	# the open window before raising it, then clearing the flag before reuse.
	if menu.visible and not menu.always_on_top:
		menu.transient = false
		menu.always_on_top = true
		menu.popup_hide.connect(func(): menu.always_on_top = false, CONNECT_ONE_SHOT)


func _update_desk_menu_theme(dark: bool, density: float) -> void:
	density = maxf(1.0, density)
	if _desk_menu_dark == dark and is_equal_approx(_desk_menu_density, density):
		return
	_desk_menu_dark = dark
	_desk_menu_density = density
	desktop_menu.theme = SettingsTheme.room_menu(dark, density)
	_update_menu_icons(desktop_menu, _desk_menu_density)


func _update_menu_icons(menu: PopupMenu, density: float) -> void:
	var icons := {Action.VISIBILITY: "visibility", Action.PET_COMPANION: "pet", Action.AUTOMATIC: "mode",
		Action.FOLLOW_PAUSE: "mode", Action.FULL: "expand", Action.MINI: "shrink",
		Action.MUTE: "muted" if action_sounds else "sound", Action.FLOATING: "pin",
		Action.LOCK_POSITION: "lock", Action.PASSTHROUGH: "cursor", Action.SETTINGS: "settings",
		Action.QUIT: "off", Action.CHECK_UPDATES: "release"}
	for index in menu.item_count:
		var id := menu.get_item_id(index)
		if icons.has(id):
			menu.set_item_icon(index, _scene_toolbar.popup_icon(icons[id], density))


func _petting_menu_available() -> bool:
	return theme == Themes.Style.APARTMENT and layout == Layout.ROOM and companion != Companion.NONE


func _rebuild_menu() -> void:
	_populate_menu(desktop_menu)
	_update_menu_icons(desktop_menu, _desk_menu_density)
	if status_menu != null:
		_populate_menu(status_menu)
		if status_menu.visible:
			_update_menu_icons(status_menu, _status_menu_density)
	_sync_scene_toolbar()


func _populate_menu(menu: PopupMenu) -> void:
	menu.clear()
	var status_items := menu == status_menu
	menu.add_item(tr("隐藏") if shown else tr("显示场景"), Action.VISIBILITY)
	if layout == Layout.ROOM:
		menu.add_item(tr("切换到迷你布局"), Action.MINI)
	else:
		menu.add_item(tr("切换到完整布局"), Action.FULL)
	menu.add_item(tr("静音" if action_sounds else "取消静音"), Action.MUTE)
	var supported := ActivityTracker.native_available()
	if _petting_menu_available():
		menu.add_item(tr("摸摸宠物"), Action.PET_COMPANION)
		menu.set_item_disabled(menu.get_item_index(Action.PET_COMPANION), not effective_visible)
	menu.add_separator("", Action.MENU_HEADER_SEPARATOR)
	if status_items:
		menu.add_item(tr("暂停联动" if automatic and not _follow_paused else "恢复自动联动"), Action.FOLLOW_PAUSE)
		menu.set_item_disabled(menu.get_item_index(Action.FOLLOW_PAUSE), not supported)
	else:
		menu.add_check_item(tr("按当前应用切换动作"), Action.AUTOMATIC)
		menu.set_item_checked(menu.get_item_index(Action.AUTOMATIC), supported and automatic and not _follow_paused)
		menu.set_item_disabled(menu.get_item_index(Action.AUTOMATIC), not supported)
		menu.add_check_item(tr("桌面置顶"), Action.FLOATING)
		menu.set_item_checked(menu.get_item_index(Action.FLOATING), floating)
		menu.add_check_item(tr("固定位置"), Action.LOCK_POSITION)
		menu.set_item_checked(menu.get_item_index(Action.LOCK_POSITION), position_locked)
	menu.add_check_item(tr("点击穿透"), Action.PASSTHROUGH)
	menu.set_item_checked(menu.get_item_index(Action.PASSTHROUGH), passthrough)
	menu.set_item_disabled(menu.get_item_index(Action.PASSTHROUGH), status == null)
	menu.add_separator("", Action.MENU_SETTINGS_SEPARATOR)
	menu.add_item(tr("设置…"), Action.SETTINGS)
	if not status_items:
		menu.add_item(tr("检查更新…" if _in_app_updates_available() else "查看软件版本"), Action.CHECK_UPDATES)
	menu.add_separator("", Action.MENU_QUIT_SEPARATOR)
	menu.add_item(tr("退出"), Action.QUIT)


func _select_menu(id: int) -> void:
	match id:
		Action.VISIBILITY:
			shown = not shown
			_apply_visibility()
		Action.AUTOMATIC:
			_set_automatic(not automatic or _follow_paused)
			return
		Action.FULL, Action.MINI:
			_set_layout(Layout.ROOM if id == Action.FULL else Layout.STRIP)
			return
		Action.FOLLOW_PAUSE:
			if automatic and not _follow_paused:
				if not _temporary_break.is_stopped():
					_finish_temporary_break()
				_follow_paused = true
				_update_activity_timer()
				_sync_settings()
				_rebuild_menu.call_deferred()
			else:
				_set_automatic(true)
			return
		Action.MUTE:
			_set_action_sounds(not action_sounds)
			return
		Action.FLOATING:
			_set_floating(not floating)
			return
		Action.LOCK_POSITION:
			_set_position_locked(not position_locked)
			return
		Action.PASSTHROUGH:
			_set_passthrough(not passthrough)
			return
		Action.PET_COMPANION:
			if room.pet_apartment_companion():
				_apply_vitals_touch(ResidentVitals.Touch.PET)
			return
		Action.SETTINGS:
			_show_settings()
		Action.CHECK_UPDATES:
			if _in_app_updates_available() and ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"check_for_updates") == 1:
				return
			OS.shell_open(RELEASES_URL)
			return
		Action.QUIT:
			_quit()
			return
	_save()
	_rebuild_menu.call_deferred()


func _in_app_updates_available() -> bool:
	return ClassDB.class_has_method(ActivityTracker.NATIVE_CLASS, &"update_support_available") and (
		ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"update_support_available") == 1)


func _show_first_launch() -> void:
	var welcome := Window.new()
	welcome.name = "Welcome"
	welcome.visible = false
	welcome.unresizable = true
	welcome.transient = true
	welcome.exclusive = true
	welcome.title = tr("摸鱼搭子")
	welcome.theme = SettingsTheme.make(_settings_are_dark(), false)
	add_child(welcome)
	var panel := PanelContainer.new()
	welcome.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 18)
	panel.add_child(margin)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	margin.add_child(body)
	var content := VBoxContainer.new()
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(scroll)
	var done := Button.new()
	done.text = "开始陪伴"
	done.theme_type_variation = &"PrimaryButton"
	done.custom_minimum_size.y = 34
	body.add_child(done)
	done.pressed.connect(func():
		welcome.hide()
		welcome.queue_free()
		_finish_welcome(), CONNECT_ONE_SHOT)
	welcome.close_requested.connect(_quit)
	welcome.window_input.connect(func(event: InputEvent):
		if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
			_quit())
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 8)
	scroll.add_child(content)
	content.add_child(SettingsTheme.base_label("欢迎来到摸鱼搭子", &"HeadingLabel", 19))
	var picture := Choices.preview(126)
	content.add_child(picture)
	var scenes := _settings_choice(content, "场景", Themes.TITLES, _set_room_theme)
	scenes.select(theme)
	var characters := _settings_choice(content, "控制角色", Resident.CHARACTER_TITLES, _set_character)
	characters.select(character)
	var pet_row := VBoxContainer.new()
	pet_row.add_theme_constant_override("separation", 10)
	content.add_child(pet_row)
	var pets := _settings_choice(pet_row, "宠物", RoomArt.COMPANION_TITLES, _set_companion)
	pets.select(companion)
	var greeting := SettingsTheme.base_label("", &"SecondaryLabel", 12)
	greeting.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(greeting)
	var update_hint := func(_index: int):
		picture.texture = Choices.scene(theme, layout, character, companion, room.period, room.christmas.visible)
		pet_row.visible = theme == Themes.Style.APARTMENT
		greeting.visible = theme == Themes.Style.OFFICE or companion != Companion.NONE
		greeting.text = "点一下同事，打个招呼。" if theme == Themes.Style.OFFICE else "点一下猫猫或小狗，打个招呼。"
	for choice in [scenes, characters, pets]:
		choice.item_selected.connect(update_hint)
	update_hint.call(theme)
	var size := HSlider.new()
	size.max_value = Geometry.MAX_SIZE_PERCENT
	size.step = 1
	size.custom_minimum_size.y = 30
	var readout := SettingsTheme.base_label("")
	var heading := HBoxContainer.new()
	var title := SettingsTheme.base_label("场景大小")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	var limits := SettingsTheme.base_label("", &"SecondaryLabel", 12)
	heading.add_child(limits)
	heading.add_child(readout)
	_sync_size_slider(size, limits, readout)
	scenes.item_selected.connect(func(_index: int): _sync_size_slider(size, limits, readout))
	content.add_child(heading)
	content.add_child(size)
	size.value_changed.connect(func(value: float) -> void:
		_set_size_percent(roundi(value), false)
		readout.text = "%d%%" % _size_percent())
	_settings_toggle(content, "场景声音", action_sounds, _set_action_sounds)
	_settings_toggle(content, "保存本机统计", history.enabled, _set_statistics)
	var privacy := SettingsTheme.base_label(HistoryPanel.PRIVACY_HINT, &"SecondaryLabel", 12)
	privacy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(privacy)
	var hint := SettingsTheme.base_label("鼠标移到场景顶部或底部中央可打开快捷操作。设置在系统托盘爪印里。", &"SecondaryLabel", 12)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(hint)
	_size_panel_window(welcome, Vector2i(530, 690), Vector2i(440, 430))
	welcome.show()
	welcome.grab_focus()


func _finish_welcome() -> void:
	# Place the final size once, without locking subsequent drags to an anchor.
	_set_position(Geometry.anchored_position(overlay.size, active_usable, active_density,
		Geometry.ANCHOR_BOTTOM_RIGHT))
	_welcome_pending = false
	_apply_visibility()
	_save()
	room.welcome_greeting()


# Keep type at its intended point size on shorter screens. Scroll the detail
# column first, scaling the whole panel only below its minimum usable size.
func _size_panel_window(window: Window, ideal: Vector2i, minimum: Vector2i) -> void:
	var density := maxi(1, roundi(active_density))
	var usable := active_usable if active_usable.has_area() else Rect2i(Vector2i.ZERO, ideal * density)
	var available := (usable.size / density - Vector2i(0, 36)).max(Vector2i.ONE)
	var logical := ideal.min(available).max(minimum)
	var scale := minf(1.0, minf(float(available.x) / logical.x, float(available.y) / logical.y))
	window.content_scale_size = logical
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	window.size = Vector2i(Vector2(logical * density) * scale)
	if native_desktop:
		window.position = usable.position + (usable.size - window.size) / 2 + Vector2i(0, 18 * density)


func _sync_settings_scale(opening: bool) -> void:
	var screen := active_screen if opening else settings.current_screen
	var area := active_usable
	var density := active_density
	if OS.has_feature("windows") and native_desktop and screen >= 0:
		area = DisplayServer.screen_get_usable_rect(screen)
		# The Windows backend exposes effective monitor DPI. Keep fractional scales.
		density = maxf(1.0, DisplayServer.screen_get_dpi(screen) / 96.0)
	if not opening and area == _settings_work_area and is_equal_approx(density, _settings_scale):
		return
	_settings_work_area = area
	_settings_scale = density
	_layout_settings(area, density, opening)


func _layout_settings(area: Rect2i, density: float, opening: bool) -> void:
	var ideal := Vector2i(774, 630)
	var minimum := Vector2i(704, 524)
	if not area.has_area():
		area = Rect2i(Vector2i.ZERO, Vector2i((Vector2(ideal) * density).round()))
	var available := Vector2(area.size) / density - Vector2(0, 36)
	var logical := ideal.min(Vector2i(available.floor())).max(minimum)
	var fit := minf(1.0, minf(available.x / logical.x, available.y / logical.y))
	var target := Vector2i((Vector2(logical) * density * maxf(0.0, fit)).round()).max(Vector2i.ONE)
	var center := area.get_center() if opening else settings.position + settings.size / 2
	settings.content_scale_size = logical
	settings.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	settings.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	settings.size = target
	if native_desktop:
		var top := Vector2i(0, roundi(36 * density))
		var origin := center - target / 2
		if opening:
			origin += top / 2
		settings.position = origin.clamp(area.position + top, area.end - target)


func _draw_sidebar_indicator(button: Button) -> void:
	if button.button_pressed and _settings_are_dark():
		var color := button.get_theme_color(&"indicator")
		var start := Vector2(3, button.size.y * 0.5 - 8)
		button.draw_line(start, start + Vector2(0, 16), color, 3.0, true)


func _show_settings() -> void:
	if settings == null:
		settings = Window.new()
		settings.title = tr("摸鱼搭子")
		settings.unresizable = true
		settings.transparent_bg = false
		settings.transient = false
		settings.visible = false
		add_child(settings)
		settings.close_requested.connect(_close_settings)
		settings.window_input.connect(_on_settings_input)
		_sync_settings_theme()
		settings_surface = PanelContainer.new()
		settings.add_child(settings_surface)
		settings_surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var shell := HBoxContainer.new()
		shell.add_theme_constant_override("separation", 0)
		settings_surface.add_child(shell)
		_sidebar = Sidebar.new(_scene_toolbar.sidebar_icon)
		shell.add_child(_sidebar)
		for button in _sidebar.buttons:
			button.draw.connect(_draw_sidebar_indicator.bind(button))
		var margin := MarginContainer.new()
		margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		shell.add_child(margin)
		for side in ["left", "top", "right", "bottom"]:
			margin.add_theme_constant_override("margin_" + side, 22)
		var detail := VBoxContainer.new()
		detail.add_theme_constant_override("separation", 14)
		margin.add_child(detail)
		_page_title = SettingsTheme.label("", &"HeadingLabel", 21)
		detail.add_child(_page_title)
		settings_tabs = TabContainer.new()
		settings_tabs.tabs_visible = false
		settings_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
		detail.add_child(settings_tabs)
		overview_panel = OverviewPanel.new()
		overview_panel.set_character(character)
		overview_panel.rule_requested.connect(_show_quick_rule)
		overview_panel.resume_requested.connect(_set_automatic.bind(true))
		overview_panel.follow_test_requested.connect(_start_follow_test)
		overview_panel.follow_test_rule_requested.connect(func():
			_show_rule_for_app(_follow_test_id, _follow_test_name))
		overview_panel.bind_settings_icons(_attach_settings_icon)
		_add_settings_tab(settings_tabs, "概览", overview_panel, false)
		var appearance := VBoxContainer.new()
		_add_settings_tab(settings_tabs, "外观", appearance, false)
		_add_appearance_settings(appearance)
		var sound := VBoxContainer.new()
		_add_settings_tab(settings_tabs, "声音", sound, false)
		_add_sound_settings(sound)
		var behavior := VBoxContainer.new()
		behavior.add_theme_constant_override("separation", 12)
		_add_settings_tab(settings_tabs, "桌面与联动", behavior, false)
		_add_behavior_settings(behavior)
		_add_advanced_settings()
		_add_about_settings()
		_sidebar.requested.connect(_navigate_settings)
		settings_tabs.tab_changed.connect(_sync_sidebar)
		_sync_sidebar(settings_tabs.current_tab)

	_record_timeline()
	_sync_settings()
	_refresh_login_item()
	_refresh_input_counts()
	history_panel.refresh()
	if not settings.visible:
		_sync_settings_scale(true)
		if native_desktop or DisplayServer.get_name() == "headless":
			settings.show()
		else:
			settings.popup_centered()
	_sync_previews()
	settings.grab_focus()
	if not settings.focus_entered.is_connected(_refresh_login_item):
		settings.focus_entered.connect(_refresh_login_item)
	_sync_settings_theme()
	_update_frame_limit()


func _navigate_settings(page: int) -> void:
	_dismiss_quick_rule()
	if page == Sidebar.Page.ADVANCED:
		_advanced_sections.current_tab = 0
	if settings_tabs.current_tab == page:
		_sync_sidebar(page)
	else:
		settings_tabs.current_tab = page


func _sync_sidebar(page: int) -> void:
	_sidebar.select(page)
	_page_title.text = Sidebar.TITLES[page]
	if page == Sidebar.Page.STATS:
		history_panel.refresh()


func _open_usage_stats() -> void:
	_navigate_settings(Sidebar.Page.STATS)
	history_panel.recording.grab_focus()


func _about_text(parent: Container, content: String) -> void:
	var paragraph := SettingsTheme.label(content)
	paragraph.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(paragraph)


func _add_about_settings() -> void:
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 12)
	_add_settings_tab(settings_tabs, Sidebar.TITLES[Sidebar.Page.ABOUT], page, false)
	var intro := _settings_group(page, "")
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
	intro.add_child(header)
	var logo := Choices.preview(62)
	logo.custom_minimum_size.x = 62
	logo.texture = preload("res://art/settings/pause.png")
	header.add_child(logo)
	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(details)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 10)
	details.add_child(heading)
	heading.add_child(SettingsTheme.label("摸鱼搭子", &"HeadingLabel", 17))
	heading.add_child(SettingsTheme.label("v" + ProjectSettings.get_setting("application/config/version", ""), &"SecondaryLabel", 13))
	var updates := Button.new()
	updates.text = "检查更新"
	updates.custom_minimum_size = Vector2(86, 28)
	updates.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	updates.pressed.connect(_select_menu.bind(Action.CHECK_UPDATES))
	heading.add_child(updates)
	_about_text(details, "工作时，角色陪你敲键盘。休息时，回小屋听雨、逗猫，或在沙发上打个盹。")
	details.add_child(SettingsTheme.label("由 weather401 开发 · 使用 Godot 引擎", &"SecondaryLabel", 12))
	var privacy := _settings_group(page, "用户隐私保护")
	for section in [
		["应用联动与键鼠", "角色根据前台程序文件名和空闲时间切换动作。键鼠联动只统计活动次数，不记录输入的文字、密码或点击对象。"],
		["本机统计与删除", "活动时长、今日键鼠次数和联动规则保存在这台电脑上，不会上传。关闭统计后，角色仍可联动。已有记录会保留，你可以分别清空时长和次数。"],
		["天气与联网", "模拟天气离线运行。开启当地天气后，MET Norway 会收到所选坐标、请求标识和 IP 地址。选择自动定位时，应用会请求一次位置。"],
	]:
		privacy.add_child(HSeparator.new())
		privacy.add_child(SettingsTheme.label(section[0], &"HeadingLabel", 14))
		_about_text(privacy, section[1])
	_about_text(privacy, "检查更新或下载时，GitHub 及其下载服务会收到 IP 地址等连接信息。")


func _add_advanced_settings() -> void:
	var page := VBoxContainer.new()
	page.name = "高级"
	page.add_theme_constant_override("separation", 8)
	settings_tabs.add_child(page)
	var back := Button.new()
	back.text = "‹ 返回高级"
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	back.hide()
	page.add_child(back)
	var sections := TabContainer.new()
	_advanced_sections = sections
	sections.tabs_visible = false
	sections.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(sections)
	var index := VBoxContainer.new()
	index.add_theme_constant_override("separation", 12)
	_add_settings_tab(sections, "高级", index, false)

	tracking_panel = TrackingPanel.new()
	tracking_panel.delay = int(tracker.delay)
	tracking_panel.minutes = tracker.idle_minutes
	tracking_panel.rules = tracker.rules
	tracking_panel.rules_changed.connect(_set_tracking_options)
	_add_settings_tab(sections, "联动规则", tracking_panel)
	history_panel = HistoryPanel.new()
	history_panel.history = history
	history_panel.statistics_changed.connect(_set_statistics)
	history_panel.clear_counts = _clear_counts
	_add_settings_tab(settings_tabs, "使用统计", history_panel)
	weather_panel = WeatherPanel.new()
	weather_panel.current_mode = weather.mode
	weather_panel.current_demo = weather.demo
	weather_panel.city = weather.city
	weather_panel.point = weather.coordinates
	weather_panel.chosen = weather.has_city
	weather_panel.live_available = weather.has_live_service()
	weather_panel.configuration_changed.connect(_set_weather)
	_weather_section = sections.get_tab_count()
	_add_settings_tab(sections, "窗外天气", weather_panel)
	weather_panel.display_status(weather.last_status)
	overview_panel.stats_requested.connect(_open_usage_stats)
	var display := _settings_group(index, "显示")
	var language := _settings_choice(display, "显示语言", LANGUAGE_TITLES, _set_display_language, "language")
	language.select(DISPLAY_LANGUAGES.find(display_language))
	var colors := _settings_choice(display, "设置页主题", SettingsTheme.APPEARANCE_TITLES, _set_settings_appearance, "settings")
	colors.select(settings_appearance)
	var advanced := _settings_group(index, "")
	var shortcuts := {
		"窗外天气  ›": {"section": _weather_section, "icon": "weather", "hint": "预览雨雪，或跟随当地天气。"},
		"联动规则  ›": {
			"section": sections.get_tab_idx_from_control(sections.get_node("联动规则")),
			"icon": "mode", "hint": "指定应用对应的动作，调整切换和休息时间。"
		},
	}
	var section_buttons := {}
	var first_shortcut := true
	for title: String in shortcuts:
		var shortcut: Dictionary = shortcuts[title]
		var section: int = shortcut.section
		if first_shortcut:
			first_shortcut = false
		else:
			advanced.add_child(HSeparator.new())
		var entry := Button.new()
		entry.text = title
		entry.custom_minimum_size.y = 34
		entry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		entry.alignment = HORIZONTAL_ALIGNMENT_LEFT
		entry.expand_icon = true
		entry.add_theme_constant_override(&"icon_max_width", 18)
		entry.add_theme_constant_override(&"h_separation", 8)
		_attach_settings_icon(entry, shortcut.icon)
		entry.pressed.connect(func() -> void:
			sections.current_tab = section
			back.grab_focus())
		advanced.add_child(entry)
		var note := SettingsTheme.label(shortcut.hint, &"SecondaryLabel", 12)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		advanced.add_child(note)
		section_buttons[section] = entry
	back.pressed.connect(func() -> void:
		var previous := sections.current_tab
		sections.current_tab = 0
		section_buttons[previous].grab_focus())
	sections.tab_changed.connect(func(section: int) -> void:
		back.visible = section > 0
		if settings_tabs.current_tab == Sidebar.Page.ADVANCED:
			_page_title.text = sections.get_tab_title(section) if section > 0 else Sidebar.TITLES[Sidebar.Page.ADVANCED])


func _add_settings_tab(tabs: TabContainer, title: String, page: Control, boxed := true) -> void:
	var scroll := ScrollContainer.new()
	scroll.name = title
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	tabs.add_child(scroll)
	var body := page
	if boxed:
		var card := PanelContainer.new()
		card.theme_type_variation = &"SettingsCard"
		card.add_child(page)
		body = card
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(body)


func _add_appearance_settings(appearance: VBoxContainer) -> void:
	appearance.add_theme_constant_override("separation", 12)
	var top := HBoxContainer.new()
	appearance.add_child(top)
	var heading := SettingsTheme.label("场景", &"HeadingLabel", 15)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(heading)
	layout_choices = Choices.new(["完整", "迷你"], _set_layout)
	layout_choices.custom_minimum_size.x = 180
	top.add_child(layout_choices)
	theme_choices = Choices.new(Themes.TITLES, _set_room_theme, 118)
	appearance.add_child(theme_choices)
	for button in theme_choices.buttons:
		button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var cast := HBoxContainer.new()
	cast.add_theme_constant_override("separation", 16)
	appearance.add_child(cast)
	var people := VBoxContainer.new()
	people.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	people.size_flags_stretch_ratio = 2
	cast.add_child(people)
	people.add_child(SettingsTheme.label("控制角色", &"HeadingLabel", 15))
	character_choices = Choices.new(Resident.CHARACTER_TITLES, _set_character, 78)
	people.add_child(character_choices)
	for i in character_choices.buttons.size():
		character_choices.buttons[i].icon = Choices.portrait(i)
	var pets := VBoxContainer.new()
	pets.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pets.size_flags_stretch_ratio = 4
	cast.add_child(pets)
	pets.add_child(SettingsTheme.label("宠物", &"HeadingLabel", 15))
	companion_choices = Choices.new(RoomArt.COMPANION_TITLES, _set_companion, 78)
	pets.add_child(companion_choices)
	for i in range(Companion.BOTH + 1):
		companion_choices.buttons[i].icon = Choices.pet(i)
	_attach_settings_icon(companion_choices.buttons[Companion.NONE], "no_pet")
	var visual := _settings_group(appearance, "")
	_add_size_settings(visual)
	visual.add_child(HSeparator.new())
	var periods := Atmosphere.TITLES.duplicate()
	periods[0] = "自动"
	_lighting_choices = Choices.new(periods, _set_atmosphere_mode)
	_lighting_choices.buttons[0].tooltip_text = "跟随时间"
	_lighting_choices.accessibility_name = "窗外时段"
	_lighting_choices.select(atmosphere_mode)
	visual.add_child(_lighting_choices)
	var decor: RoomArt.Christmas = room.christmas
	var enabled := decor.mode != RoomArt.Christmas.Mode.OFF
	var christmas_toggle := _settings_toggle(visual, "圣诞主题", enabled, func(on: bool):
		room.set_christmas_mode(decor.schedule if on else RoomArt.Christmas.Mode.OFF)
		_sync_previews()
		_save(), "tree")
	var schedule := _settings_choice(visual, "显示时段", RoomArt.Christmas.SCHEDULES, func(mode: int):
		room.set_christmas_mode(mode)
		_sync_previews()
		_save(), "sun")
	schedule.select(decor.schedule)
	schedule.disabled = not enabled
	christmas_toggle.toggled.connect(func(on: bool): schedule.disabled = not on)


func _sync_previews() -> void:
	if theme_choices == null or not settings.visible:
		return
	var key := [layout, character, companion, room.period, room.christmas.visible, theme]
	if key == _preview_key:
		return
	_preview_key = key
	for style in theme_choices.buttons.size():
		theme_choices.buttons[style].icon = Choices.scene(style, layout, character, companion,
			room.period, room.christmas.visible)
	overview_panel.show_scene(theme_choices.buttons[theme].icon, Themes.TITLES[theme], room.period)


func _add_sound_settings(page: VBoxContainer) -> void:
	page.add_theme_constant_override("separation", 14)
	var sound := _settings_group(page, "")
	_sound_toggle = _settings_toggle(sound, "场景声音", action_sounds, _set_action_sounds, "sound")
	var profile := _settings_choice(sound, "鼠标音色", RoomArt.DESK_AUDIO_LABELS, _set_desk_audio_profile, "cursor")
	profile.select(room.desk_audio_profile)
	var calls := _settings_choice(sound, "宠物叫声频率", RoomArt.PET_FREQUENCY_LABELS, _set_pet_frequency, "pet")
	calls.name = "PetFrequency"
	calls.select(room.pet_frequency)
	calls.tooltip_text = tr("仅影响自然叫声。关闭后，主动摸宠物仍有声音。")
	_muted_hint = SettingsTheme.label("已静音。开启场景声音后，音量设置才会生效。", &"SecondaryLabel", 12)
	_muted_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_muted_hint.visible = not action_sounds
	sound.add_child(_muted_hint)
	var levels := _settings_group(page, "各项音量")
	for channel in [RoomArt.SoundChannel.DESK, RoomArt.SoundChannel.PET, RoomArt.SoundChannel.WEATHER]:
		levels.add_child(HSeparator.new())
		_add_sound_level_setting(levels, channel)
	var music := _settings_group(page, "背景音乐")
	music.add_child(HSeparator.new())
	_add_sound_level_setting(music, RoomArt.SoundChannel.MUSIC)


func _add_behavior_settings(behavior: VBoxContainer) -> void:
	var actions := _settings_group(behavior, "动作")
	mode_button = _settings_toggle(actions, "按当前应用切换动作", automatic, _set_automatic, "mode")
	var mode_hint := SettingsTheme.label("例如，切到已归类为「音乐」的应用时，桌宠会开始听歌。", &"SecondaryLabel", 12)
	mode_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	actions.add_child(mode_hint)
	activity_choices = _settings_choice(actions, "手动动作", [],
		func(index: int) -> void: _set_activity(activity_choices.get_item_id(index)), "activity")
	_settings_toggle(actions, "工作时自动戴耳机", automatic_work_music, _set_automatic_work_music, "music")

	var desktop := _settings_group(behavior, "桌面")
	anchor_choices = _settings_choice(desktop, "位置", ANCHOR_TITLES, _set_window_anchor, "location")
	anchor_choices.select(window_anchor)
	var percentages := OPACITY_LEVELS.map(func(level: int): return "%d%%" % level)
	_opacity_choices = _settings_choice(desktop, "场景不透明度", percentages, _select_opacity, "visibility")
	_opacity_choices.select(OPACITY_LEVELS.find(scene_opacity))
	_opacity_choices.disabled = not _supports_opacity()
	_lock_toggle = _settings_toggle(desktop, "固定位置", position_locked, _set_position_locked, "lock")
	floating_toggle = _settings_toggle(desktop, "桌面置顶", floating, _set_floating, "pin")
	passthrough_toggle = _settings_toggle(desktop, "点击穿透", passthrough, _set_passthrough, "cursor")
	passthrough_toggle.disabled = status == null
	passthrough_hint = SettingsTheme.label("从系统托盘爪印关闭", &"SecondaryLabel", 12)
	passthrough_hint.visible = passthrough
	desktop.add_child(passthrough_hint)
	_settings_toggle(desktop, "全屏时隐藏", hide_in_fullscreen, _set_hide_in_fullscreen, "visibility")
	_add_login_settings(desktop)


func _add_sound_level_setting(parent: VBoxContainer, channel: int) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 8)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(heading)
	if channel == RoomArt.SoundChannel.MUSIC:
		var cover := Choices.preview(62)
		cover.custom_minimum_size.x = 94
		var picture := Choices.scene(Themes.Style.APARTMENT, Layout.ROOM, Resident.Character.GIRL,
			Companion.BOTH, Atmosphere.Period.NIGHT, true)
		# Frame the desk and the decorated window within the full cabin.
		var tile := picture.region
		picture.region = Rect2(tile.position + tile.size * Vector2(0.15, 0.08), tile.size * Vector2(0.43, 0.90))
		cover.texture = ImageTexture.create_from_image(picture.get_image())
		heading.add_child(cover)
	else:
		heading.add_child(_settings_icon_view(["keyboard", "pet", "weather"][channel]))
	var is_music := channel == RoomArt.SoundChannel.MUSIC
	var title := SettingsTheme.label(room.music_title() if is_music else SOUND_LEVEL_LABELS[channel])
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if is_music:
		room.music_title_changed.connect(title.set_text)
		var track := VBoxContainer.new()
		track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		track.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		heading.add_child(track)
		track.add_child(title)
		var loop_hint := SettingsTheme.label("循环播放", &"SecondaryLabel", 12)
		loop_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		track.add_child(loop_hint)
	else:
		heading.add_child(title)
	var slider := HSlider.new()
	slider.theme_type_variation = &"VolumeSlider"
	slider.custom_minimum_size = Vector2(188, 30)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.max_value = 100
	slider.step = 1
	slider.value = room.sound_level(channel)
	row.add_child(slider)
	var readout := SettingsTheme.label("%d%%" % room.sound_level(channel))
	readout.custom_minimum_size.x = 42
	readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	readout.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(readout)
	slider.drag_started.connect(func(): _sound_slider_dragging = true)
	slider.drag_ended.connect(func(changed: bool):
		_sound_slider_dragging = false
		if changed:
			_save())
	slider.value_changed.connect(func(value: float):
		var percent := roundi(value)
		room.set_sound_level(channel, percent)
		readout.text = "%d%%" % percent
		if not _sound_slider_dragging:
			_save())


func _add_login_settings(login: VBoxContainer) -> void:
	login_toggle = _settings_toggle(login, "登录时启动", false, _set_login_item, "login")
	login_status_label = SettingsTheme.label("", &"SecondaryLabel", 12)
	login_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	login.add_child(login_status_label)
	login_settings_button = Button.new()
	login_settings_button.text = "打开系统启动应用"
	login_settings_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	login_settings_button.pressed.connect(func():
		if ClassDB.class_has_method(ActivityTracker.NATIVE_CLASS, &"open_login_items"):
			ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"open_login_items")
		else:
			OS.shell_open("ms-settings:startupapps"))
	login.add_child(login_settings_button)


func _settings_group(parent: Container, title: String) -> VBoxContainer:
	var card := PanelContainer.new()
	card.theme_type_variation = &"SettingsCard"
	parent.add_child(card)
	var fields := VBoxContainer.new()
	fields.add_theme_constant_override("separation", 8)
	card.add_child(fields)
	if not title.is_empty():
		fields.add_child(SettingsTheme.label(title, &"HeadingLabel", 15))
	return fields


func _settings_toggle(parent: VBoxContainer, title: String, value: bool, change: Callable,
		icon_name := "") -> CheckButton:
	if parent.get_child_count() > 0:
		parent.add_child(HSeparator.new())
	# Keep the row icon off CheckButton.icon — icon_max_width also shrinks the switch.
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)
	if not icon_name.is_empty():
		row.add_child(_settings_icon_view(icon_name))
	var toggle := CheckButton.new()
	toggle.text = title
	toggle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	toggle.set_pressed_no_signal(value)
	toggle.toggled.connect(change)
	row.add_child(toggle)
	return toggle


func _login_item_available() -> bool:
	return native_desktop and not _is_preview() and ActivityTracker.native_available() and (
		ClassDB.class_has_method(ActivityTracker.NATIVE_CLASS, &"login_item_status"))


func _refresh_login_item(change_failed := false) -> void:
	if login_toggle == null:
		return
	var current := -1
	if _login_item_available():
		current = ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"login_item_status")
	login_toggle.disabled = current < 0
	login_toggle.set_pressed_no_signal(current > 0)
	if change_failed:
		login_status_label.text = "无法更改启动应用"
	elif current == 2:
		login_status_label.text = "已注册，但 Windows 已禁用。请在系统启动应用中启用 BreakBuddy。"
	elif current == 3:
		login_status_label.text = "正在使用旧版启动项。关闭再开启可改用启动快捷方式。"
	elif current < 0:
		login_status_label.text = "当前环境不可用"
	else:
		login_status_label.text = ""

	login_status_label.visible = not login_status_label.text.is_empty()
	login_settings_button.visible = current >= 0


func _set_login_item(enabled: bool) -> void:
	if not _login_item_available():
		return
	var method := &"enable_login_item" if enabled else &"disable_login_item"
	var result: int = ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, method)
	_refresh_login_item(result < 0)


func _exit_tree() -> void:
	if vitals.dirty:
		_save()
	input_counts.flush()
	_flush_history()


func _quit() -> void:
	_sample_input_counts()
	_finish_desktop(0)


func _finish_desktop(exit_code: int) -> void:
	# Let the mixer drain looping WAV players before destroying the scene tree.
	room.set_active(false)
	await get_tree().create_timer(0.12).timeout
	get_tree().quit(exit_code)


func _flush_history() -> void:
	var result := history.flush()
	if result != OK:
		push_warning("Could not save aggregate history: %s" % error_string(result))


func _on_settings_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (
			event.keycode == KEY_ESCAPE or (event.keycode == KEY_W and event.meta_pressed)):
		settings.set_input_as_handled()
		if event.keycode == KEY_ESCAPE and _quick_rule != null and _quick_rule.visible:
			_dismiss_quick_rule()
		else:
			_close_settings()


func _settings_are_dark() -> bool:
	if settings_appearance == SettingsTheme.Appearance.SYSTEM:
		return DisplayServer.get_name() == "headless" or DisplayServer.is_dark_mode()
	return settings_appearance == SettingsTheme.Appearance.DARK


func _sync_settings_theme() -> void:
	if settings == null:
		return
	var dark := _settings_are_dark()
	if _applied_settings_dark == int(dark):
		return
	_applied_settings_dark = int(dark)
	settings.theme = SettingsTheme.make(dark)
	_refresh_settings_icons()
	if passthrough_notice != null:
		passthrough_notice.theme = settings.theme


func _settings_menu_icon(icon_name: String) -> Texture2D:
	if icon_name == "no_pet":
		return Choices.no_pet(_settings_are_dark())
	return _scene_toolbar.menu_icon(icon_name, _settings_are_dark(), 36.0 / 16.0)


func _attach_settings_icon(control: Control, icon_name: String) -> void:
	control.set_meta(&"settings_icon", icon_name)
	_settings_icon_targets.append(control)
	_apply_settings_icon(control)


func _apply_settings_icon(control: Control) -> void:
	var icon := _settings_menu_icon(str(control.get_meta(&"settings_icon")))
	if control is TextureRect:
		(control as TextureRect).texture = icon
	elif control is Button:
		(control as Button).icon = icon


func _refresh_settings_icons() -> void:
	for index in range(_settings_icon_targets.size() - 1, -1, -1):
		var control := _settings_icon_targets[index]
		if not is_instance_valid(control):
			_settings_icon_targets.remove_at(index)
			continue
		_apply_settings_icon(control)


func _set_settings_appearance(index: int) -> void:
	settings_appearance = index as SettingsTheme.Appearance
	_sync_settings_theme()
	_sync_scene_toolbar()
	_save()


static func _resolve_system_language(system_locale: String) -> String:
	var language := system_locale.strip_edges().to_lower().replace("-", "_").get_slice("_", 0)
	return "zh_CN" if language.get_slice("@", 0) == "zh" else "en"


static func _validated_language(value: Variant) -> String:
	return str(value) if value in DISPLAY_LANGUAGES else "system"


func _set_display_language(index: int) -> void:
	if index < 0 or index >= DISPLAY_LANGUAGES.size():
		return
	display_language = DISPLAY_LANGUAGES[index]
	_apply_system_language(OS.get_locale())
	_save()


func _apply_system_language(system_locale: String) -> void:
	var locale := _resolve_system_language(system_locale) if display_language == "system" else display_language
	if TranslationServer.get_locale() == locale:
		return
	TranslationServer.set_locale(locale)
	overlay.title = tr("摸鱼搭子")
	if settings != null:
		settings.title = tr("摸鱼搭子")
		_preview_key.clear()
		_applied_settings_dark = -1
		_sync_settings_theme()
		_sync_settings()
		_refresh_input_counts()
		_refresh_login_item()
		history_panel.refresh()
	if desktop_menu != null:
		_desk_menu_density = 0.0
		_update_desk_menu_theme(_settings_are_dark(), active_density)
		weather.refresh_language()
		_update_status_tooltip()
		_rebuild_menu()


func _update_status_tooltip() -> void:
	if status != null:
		status.tooltip = tr("摸鱼搭子 · 点击穿透已开启") if passthrough else tr("摸鱼搭子")


func _close_settings() -> void:
	_dismiss_quick_rule()
	if _sound_slider_dragging:
		_sound_slider_dragging = false
		_save()
	if weather_panel != null:
		weather_panel.cancel_location()
	if not _follow_test_timer.is_stopped():
		_follow_test_timer.stop()
		_follow_test_deadline = 0
	settings.hide()
	_preview_key.clear()
	for button in theme_choices.buttons:
		button.icon = null
	overview_panel.clear_scene()
	_update_frame_limit()


func _set_hide_in_fullscreen(enabled: bool) -> void:
	hide_in_fullscreen = enabled
	_apply_visibility()
	_save()


func _settings_choice(content: VBoxContainer, title: String, labels: Array, change: Callable,
		icon_name := "") -> OptionButton:
	content.add_child(HSeparator.new())
	var field := HBoxContainer.new()
	field.add_theme_constant_override("separation", 12)
	content.add_child(field)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 8)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	field.add_child(heading)
	if not icon_name.is_empty():
		heading.add_child(_settings_icon_view(icon_name))
	var label := SettingsTheme.label(title)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.add_child(label)
	var choices := OptionButton.new()
	choices.custom_minimum_size = Vector2(212, 30)
	choices.fit_to_longest_item = false
	choices.clip_text = true
	for text in labels:
		choices.add_item(text)
	field.add_child(choices)
	choices.item_selected.connect(change)
	return choices


func _settings_icon_view(icon_name: String) -> TextureRect:
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(18, 18)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_attach_settings_icon(icon, icon_name)
	return icon


func _add_size_settings(content: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	content.add_child(row)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 8)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(heading)
	heading.add_child(_settings_icon_view("size"))
	var title := SettingsTheme.label("场景大小")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var labels := VBoxContainer.new()
	labels.add_theme_constant_override("separation", 0)
	heading.add_child(labels)
	labels.add_child(title)
	_size_range = SettingsTheme.label("", &"SecondaryLabel", 12)
	labels.add_child(_size_range)
	_size_slider = HSlider.new()
	_size_slider.max_value = Geometry.MAX_SIZE_PERCENT
	_size_slider.step = 1.0
	_size_slider.custom_minimum_size = Vector2(146, 30)
	row.add_child(_size_slider)
	_size_readout = SettingsTheme.label("")
	_size_readout.custom_minimum_size.x = 38
	_size_readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(_size_readout)
	_size_reset = Button.new()
	_size_reset.text = "重置"
	_size_reset.pressed.connect(func(): _set_size_percent(_default_size()))
	row.add_child(_size_reset)
	_sync_size_control()
	_size_slider.drag_started.connect(func(): _slider_dragging = true)
	_size_slider.drag_ended.connect(func(changed: bool):
		_slider_dragging = false
		if changed:
			_save())
	_size_slider.value_changed.connect(func(value: float): _set_size_percent(roundi(value), not _slider_dragging))


static func _restore_theme(config: ConfigFile) -> Themes.Style:
	var saved: Variant = config.get_value("desktop", "room", DEFAULT_ROOM)
	if saved is int and saved >= 0 and saved < Themes.TITLES.size():
		return saved as Themes.Style
	return DEFAULT_ROOM


static func _restore_layout(config: ConfigFile) -> Layout:
	var fallback := Layout.STRIP if config.get_value("desktop", "compact", false) == true else Layout.ROOM
	var saved: Variant = config.get_value("desktop", "layout", fallback)
	if saved is not int:
		return Layout.ROOM
	# In version 1, 2 was a corner room and 3 was the desktop figure.
	var figure := 3 if config.get_value("desktop", "layout_version", 1) == 1 else Layout.DUO
	return Layout.STRIP if saved == Layout.STRIP or saved == figure else Layout.ROOM


static func _restore_sizes(config: ConfigFile) -> Array[int]:
	var sizes: Array[int] = SIZE_DEFAULTS.duplicate()
	var preset: Variant = config.get_value("desktop", "size", false)
	# The legacy mini value has no theme of its own. Keep it for the last selected room.
	var office := _restore_theme(config) == Themes.Style.OFFICE
	var legacy_slot := SizeSlot.MINI_OFFICE if office else SizeSlot.MINI_APARTMENT
	for slot in SIZE_KEYS.size():
		var fallback: Variant = sizes[slot]
		if preset is int and slot in [SizeSlot.FULL, legacy_slot]:
			fallback = preset * 50
		if slot == legacy_slot:
			fallback = config.get_value("desktop", "size_mini_percent", fallback)
		var value: Variant = config.get_value("desktop", SIZE_KEYS[slot], fallback)
		if value is int:
			sizes[slot] = clampi(value, _size_minimum(slot), Geometry.MAX_SIZE_PERCENT)
	return sizes


func _set_layout(index: int) -> void:
	if index == layout or (index != Layout.ROOM and index != Layout.STRIP):
		return
	if _resizing:
		_finish_resize()
	_remember_display_slot()
	layout = index as Layout
	_apply_layout(window_anchor == Geometry.ANCHOR_FREE, active_screen, true)
	if native_desktop and window_anchor != Geometry.ANCHOR_FREE:
		_apply_anchor()
	_sync_size_control()
	_sync_settings()
	_save()
	_rebuild_menu.call_deferred()


func _set_companion(index: int) -> void:
	companion = index as Companion
	room.show_layout(layout, companion, activity, _apartment_pose())
	_sync_settings()
	_save()
	_rebuild_menu.call_deferred()


func _set_character(index: int) -> void:
	character = Resident.character_from_setting(index)
	room.set_character(character, native_desktop)
	if overview_panel != null:
		overview_panel.set_character(character)
	_sync_settings()
	_sync_scene_toolbar()
	_save()


func _set_action_sounds(enabled: bool) -> void:
	action_sounds = enabled
	room.set_action_sounds(enabled)
	if _occluded:
		_sync_scene_activity()
	if _sound_toggle != null:
		_sound_toggle.set_pressed_no_signal(enabled)
		_muted_hint.visible = not enabled
	_save()
	_rebuild_menu.call_deferred()


func _set_desk_audio_profile(index: int) -> void:
	room.set_desk_audio_profile(index)
	_save()


func _set_pet_frequency(index: int) -> void:
	room.pet_frequency = index as RoomArt.PetFrequency
	_save()


static func _restore_pet_frequency(config: ConfigFile) -> RoomArt.PetFrequency:
	var saved: Variant = config.get_value("audio", "pet_frequency", RoomArt.PetFrequency.NORMAL)
	if saved is int and saved >= 0 and saved < RoomArt.PET_FREQUENCY_LABELS.size():
		return saved as RoomArt.PetFrequency
	return RoomArt.PetFrequency.NORMAL


static func _restore_sound_level(config: ConfigFile, channel: int) -> int:
	var fallback := 0 if channel == RoomArt.SoundChannel.MUSIC else DEFAULT_SOUND_LEVEL
	var saved: Variant = config.get_value("audio", SOUND_LEVEL_KEYS[channel], fallback)
	return clampi(saved, 0, 100) if saved is int else fallback


static func _restore_desk_audio_profile(config: ConfigFile) -> int:
	var saved_profile: Variant = config.get_value("desktop", "desk_audio_profile", 0)
	var profile: int = saved_profile if saved_profile is int else 0
	var version: Variant = config.get_value("desktop", "desk_audio_version", 1)
	# v1: 0 standard MX Blue, 1 quieter volume. v2: 0 soft, 1 crisp, 2 quiet samples.
	if version is int and version < 2:
		profile = 2 if profile >= 1 else 0
	return clampi(profile, 0, RoomArt.DESK_AUDIO_LABELS.size() - 1)


static func _restore_opacity(config: ConfigFile) -> int:
	var value: Variant = config.get_value("desktop", "opacity_percent", 100)
	return value if value is int and value in OPACITY_LEVELS else 100


func _supports_opacity() -> bool:
	return native_desktop and ActivityTracker.native_available() and ClassDB.class_has_method(
		ActivityTracker.NATIVE_CLASS, &"set_window_opacity")


func _apply_scene_opacity(percent: int) -> bool:
	if not _supports_opacity():
		return false
	var handle := DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE, overlay.get_window_id())
	return handle != 0 and ClassDB.class_call_static(
		ActivityTracker.NATIVE_CLASS, &"set_window_opacity", handle, percent) == percent


func _select_opacity(index: int) -> void:
	var percent: int = OPACITY_LEVELS[index]
	if _apply_scene_opacity(percent):
		scene_opacity = percent
		_save()
	else:
		_opacity_choices.select(OPACITY_LEVELS.find(scene_opacity))


func _set_floating(enabled: bool) -> void:
	floating = enabled
	_apply_overlay_options()
	if is_instance_valid(floating_toggle):
		floating_toggle.set_pressed_no_signal(floating)
	_save()
	_rebuild_menu.call_deferred()


func _set_passthrough(enabled: bool) -> void:
	if enabled and status != null and native_desktop and not _is_preview() and (
			not preferences.get_value("desktop", "passthrough_explained", false)):
		if not is_instance_valid(passthrough_notice):
			passthrough_notice = AcceptDialog.new()
			passthrough_notice.dialog_text = "开启后，鼠标会点到小屋后面的窗口。\n再次点击系统托盘爪印里的「点击穿透」即可恢复。"
			passthrough_notice.ok_button_text = "知道了"
			passthrough_notice.theme = settings.theme if settings != null else SettingsTheme.make(_settings_are_dark())
			add_child(passthrough_notice)
		passthrough_notice.title = tr("点击穿透")
		passthrough_notice.popup_centered()
		preferences.set_value("desktop", "passthrough_explained", true)
		_save()
	passthrough = enabled and status != null
	if passthrough:
		dragging = false
		_touch_drag = false
	_apply_overlay_options()
	if is_instance_valid(passthrough_toggle):
		passthrough_toggle.set_pressed_no_signal(passthrough)
		passthrough_hint.visible = passthrough
	_update_status_tooltip()
	_rebuild_menu.call_deferred()


func _set_window_anchor(index: int) -> void:
	if index < Geometry.ANCHOR_FREE or index >= Geometry.ANCHOR_COUNT or index == window_anchor:
		return
	window_anchor = index
	_apply_anchor()
	_update_resize_hit_area()
	if anchor_choices != null:
		anchor_choices.select(window_anchor)
	_save()
	_rebuild_menu.call_deferred()


func _set_position_locked(enabled: bool) -> void:
	if position_locked == enabled:
		return
	position_locked = enabled
	if _lock_toggle != null:
		_lock_toggle.set_pressed_no_signal(enabled)
	if position_locked and window_anchor != Geometry.ANCHOR_FREE:
		_apply_anchor()
	_update_resize_hit_area()
	_save()
	_rebuild_menu.call_deferred()


func _size_slot() -> int:
	if layout != Layout.STRIP:
		return SizeSlot.FULL
	return SizeSlot.MINI_OFFICE if theme == Themes.Style.OFFICE else SizeSlot.MINI_APARTMENT


static func _size_minimum(slot: int) -> int:
	return Geometry.STANDARD_SIZE_PERCENT if slot == SizeSlot.MINI_APARTMENT else Geometry.MIN_SIZE_PERCENT


func _size_percent() -> int:
	return _layout_sizes[_size_slot()]


func _default_size() -> int:
	return SIZE_DEFAULTS[_size_slot()]


func _sync_size_slider(slider: HSlider, limits: Label, readout: Label) -> void:
	var minimum := _size_minimum(_size_slot())
	# Raising min_value can emit value_changed and overwrite the new scene’s preference.
	slider.set_block_signals(true)
	slider.min_value = minimum
	slider.set_value_no_signal(_size_percent())
	slider.set_block_signals(false)
	limits.text = "%d%%–%d%%" % [minimum, Geometry.MAX_SIZE_PERCENT]
	readout.text = "%d%%" % _size_percent()


func _sync_size_control() -> void:
	if _size_slider != null:
		var value := _size_percent()
		_sync_size_slider(_size_slider, _size_range, _size_readout)
		var default_size := _default_size()
		_size_reset.disabled = value == default_size
		_size_reset.tooltip_text = tr("恢复默认大小 %d%%") % default_size


func _set_size_percent(value: int, save := true) -> bool:
	var percent := clampi(value, _size_minimum(_size_slot()), Geometry.MAX_SIZE_PERCENT)
	if percent == _size_percent():
		return false
	_layout_sizes[_size_slot()] = percent
	var pivot := _grip_pivot()
	var origin := _resize_origin if _resizing else (Vector2(overlay.position) + Vector2(overlay.size) * pivot)
	_resize_overlay(RoomArt.layout_size(layout, theme), pivot, origin)
	_sync_size_control()
	if save:
		_save()
	return true


func _set_weather(mode: int, demo: int, city: String, point: Vector2, chosen: bool) -> void:
	weather.configure(mode, demo, city, point, chosen)
	_save()


func _show_weather(condition: int, caption: String) -> void:
	room.set_weather(condition)
	if weather_panel != null:
		weather_panel.display_status(caption)


func _update_weather_visibility() -> void:
	weather.set_visible_window(native_desktop and effective_visible and room.has_window())


func _set_atmosphere_mode(mode: int) -> void:
	atmosphere_mode = mode
	room.set_atmosphere_mode(mode)
	if _lighting_choices != null:
		_lighting_choices.select(mode)
	_sync_previews()
	_save()


func _set_room_theme(style: int) -> void:
	if _resizing:
		_finish_resize()
	var refresh_desktop_action := style != theme and automatic and not _follow_paused and (
		_temporary_break.is_stopped() and _break_started >= 0.0 and activity != Activity.SLEEP)
	theme = style as Themes.Style
	room.set_theme(theme)
	_apply_layout(true)
	_sync_size_control()
	if refresh_desktop_action:
		_next_break_action_at = -1.0
		if not room.watching_fireworks:
			_follow_desktop(Activity.IDLE, Time.get_ticks_msec() / 1000.0)
	_record_timeline()
	_sync_settings()
	_save()
	_rebuild_menu.call_deferred()


func _sync_settings() -> void:
	if overview_panel == null:
		return
	if anchor_choices != null:
		anchor_choices.select(window_anchor)
	var supported := ActivityTracker.native_available()
	mode_button.disabled = not supported
	mode_button.set_pressed_no_signal(supported and automatic and not _follow_paused)
	layout_choices.select(layout)
	companion_choices.select(companion)
	companion_choices.get_parent().visible = theme == Themes.Style.APARTMENT
	theme_choices.select(theme)
	_sync_previews()
	character_choices.select(character)
	_sync_activity_choices()
	var mode := "自动联动" if automatic and supported else "手动控制"
	if _follow_paused:
		mode = "联动已暂停"
	elif not _temporary_break.is_stopped():
		mode = "临时休息中"
	_sidebar.describe(mode, Themes.TITLES[theme], "完整" if layout == Layout.ROOM else "迷你")
	overview_panel.refresh(vitals.displayed(), vitals.mood_label(),
		_action_title(activity, _apartment_pose(), _work_music()), mode, timeline.entries())
	_sync_foreground_status()


func _action_title(action: int, pose := Apartment.Pose.DEFAULT, work_with_music := false) -> String:
	if action == Activity.WORK and work_with_music:
		return WORK_MUSIC_TITLE
	if pose != Apartment.Pose.DEFAULT:
		return Apartment.ACTION_TITLES[pose - 1]
	if theme == Themes.Style.OFFICE:
		return OFFICE_ACTIVITY_TITLES[action]
	return "电视游戏" if action == Activity.GAME else ACTIVITY_TITLES[action]


func _sync_foreground_status() -> void:
	if overview_panel == null:
		return
	var supported := ActivityTracker.native_available()
	overview_panel.refresh_follow_controls(supported and native_desktop, supported and (
		not automatic or _follow_paused or not _temporary_break.is_stopped()),
		not _follow_test_timer.is_stopped(), _follow_test_status(), _app_rule_button_label(_follow_test_id))
	if not _temporary_break.is_stopped():
		overview_panel.refresh_tracking(tr("临时休息结束后自动恢复跟随"), "", "")
		return
	if _follow_paused:
		overview_panel.refresh_tracking("", "", "")
		return
	if not automatic or not ActivityTracker.native_available():
		overview_panel.refresh_tracking("", "", "")
		return
	var reason := tracker.reason
	if _foreground_id.is_empty():
		var no_app := tr("桌面休息时间")
		if reason == ActivityTracker.Reason.INACTIVE:
			no_app = tr("无输入达到设定时间")
		overview_panel.refresh_tracking(no_app, "", "")
		return
	var displayed := tr(_action_title(activity, _apartment_pose(), _work_music()))
	var summary := "%s  →  %s" % [_foreground_name, displayed]
	var detail := ""
	if _foreground_pending:
		detail = tr("等待切换至%s") % tr(_action_title(tracker.candidate_activity,
			_foreground_pose(tracker.candidate_activity) if theme == Themes.Style.APARTMENT else Apartment.Pose.DEFAULT,
			automatic_work_music))
	elif reason == ActivityTracker.Reason.INACTIVE:
		detail = tr("无输入达到设定时间")
	elif tracker.rules.has(_foreground_id):
		detail = tr("自定义规则")
	elif reason == ActivityTracker.Reason.UNLISTED:
		detail = tr("未识别 · 沿用动作")
	overview_panel.refresh_tracking(summary, detail, _app_rule_button_label(_foreground_id))


func _app_rule_button_label(identifier: String) -> String:
	if not ActivityTracker.valid_bundle_id(identifier):
		return ""
	return tr("编辑此应用规则…" if tracker.rules.has(identifier) else "添加此应用规则…")


func _start_follow_test() -> void:
	if not native_desktop or not ActivityTracker.native_available():
		return
	_follow_test_id = ""
	_follow_test_name = ""
	_follow_test_deadline = Time.get_ticks_msec() + 18_000
	_follow_test_timer.start()
	_sync_foreground_status()


func _poll_follow_test() -> void:
	var sample := ActivityTracker.native_sample()
	if _capture_follow_test_sample(sample[0], sample[2]):
		_follow_test_timer.stop()
	elif Time.get_ticks_msec() >= _follow_test_deadline:
		_follow_test_timer.stop()
	else:
		return
	_sync_foreground_status()


func _capture_follow_test_sample(identifier: String, app_name: String) -> bool:
	var normalized := identifier.to_lower()
	if not ActivityTracker.valid_bundle_id(normalized):
		return false
	_follow_test_id = normalized
	_follow_test_name = app_name if not app_name.is_empty() else identifier
	return true


func _follow_test_status() -> String:
	if not _follow_test_timer.is_stopped():
		return tr("请切到要测试的应用，再回来查看结果。")
	if not _follow_test_id.is_empty():
		var match_kind := ActivityTracker.recognized(_follow_test_id, PackedStringArray(), tracker.rules)
		if match_kind == ActivityTracker.UNRECOGNIZED:
			return tr("测试结果：%s 暂无匹配规则") % _follow_test_name
		var pose := _foreground_pose(match_kind) if theme == Themes.Style.APARTMENT else Apartment.Pose.DEFAULT
		return tr("测试结果：%s → %s") % [
			_follow_test_name, tr(_action_title(match_kind, pose, automatic_work_music))]
	return tr("没有检测到其他应用，可以再试一次。") if _follow_test_deadline > 0 else ""


func _show_quick_rule() -> void:
	if automatic:
		_show_rule_for_app(_foreground_id, _foreground_name)


func _show_rule_for_app(identifier: String, app_name: String) -> void:
	if not ActivityTracker.valid_bundle_id(identifier):
		return
	if _quick_rule == null:
		_add_quick_rule_editor()
	_quick_rule_id = identifier
	var category := ActivityTracker.recognized(identifier, PackedStringArray(), tracker.rules)
	_quick_rule_choices.select(maxi(0, _quick_rule_choices.get_item_index(category)))
	_quick_rule_name.text = app_name if not app_name.is_empty() else identifier
	_quick_rule_identifier.text = identifier
	_quick_rule_identifier.visible = _quick_rule_name.text != identifier
	settings_tabs.hide()
	_page_title.hide()
	_quick_rule.show()
	_quick_rule.scroll_vertical = 0
	_quick_rule_choices.grab_focus()


func _add_quick_rule_editor() -> void:
	_quick_rule = ScrollContainer.new()
	_quick_rule.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_quick_rule.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_quick_rule.follow_focus = true
	_quick_rule.hide()
	settings_tabs.get_parent().add_child(_quick_rule)

	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 12)
	_quick_rule.add_child(page)
	page.add_child(SettingsTheme.label("应用联动规则", &"HeadingLabel", 18))
	var card := _settings_group(page, "")
	card.add_theme_constant_override("separation", 8)
	_quick_rule_name = SettingsTheme.label("", &"HeadingLabel", 16)
	_quick_rule_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.add_child(_quick_rule_name)
	_quick_rule_identifier = SettingsTheme.label("", &"SecondaryLabel", 12)
	_quick_rule_identifier.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	card.add_child(_quick_rule_identifier)
	card.add_child(HSeparator.new())
	card.add_child(SettingsTheme.label("角色动作"))
	_quick_rule_choices = OptionButton.new()
	_quick_rule_choices.custom_minimum_size.y = 38
	for category in TrackingPanel.CATEGORIES:
		_quick_rule_choices.add_item(TrackingPanel.CATEGORIES[category], category)
	card.add_child(_quick_rule_choices)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override("separation", 8)
	page.add_child(buttons)
	var cancel := Button.new()
	cancel.text = "取消"
	cancel.custom_minimum_size = Vector2(76, 34)
	cancel.pressed.connect(_dismiss_quick_rule)
	buttons.add_child(cancel)
	_quick_rule_save = Button.new()
	_quick_rule_save.text = "保存规则"
	_quick_rule_save.custom_minimum_size = Vector2(90, 34)
	_quick_rule_save.theme_type_variation = &"PrimaryButton"
	_quick_rule_save.pressed.connect(func() -> void:
		_save_quick_rule(_quick_rule_id, _quick_rule_choices.get_selected_id())
		_dismiss_quick_rule())
	buttons.add_child(_quick_rule_save)


func _dismiss_quick_rule() -> void:
	if _quick_rule != null and _quick_rule.visible:
		_quick_rule.hide()
		_page_title.show()
		settings_tabs.show()


func _save_quick_rule(identifier: String, category: int) -> void:
	if not ActivityTracker.valid_bundle_id(identifier) or category not in TrackingPanel.CATEGORIES:
		return
	var rules := tracker.rules.duplicate()
	rules[identifier] = category
	_set_tracking_options(int(tracker.delay), tracker.idle_minutes, rules)
	tracking_panel.prefill_rule(identifier, category)


func _apartment_pose() -> Apartment.Pose:
	if theme != Themes.Style.APARTMENT:
		return Apartment.Pose.DEFAULT
	if automatic:
		return _auto_pose if _temporary_break.is_stopped() else Apartment.Pose.DEFAULT
	return manual_apartment_pose


func _activity_options(shortcut := false) -> Array:
	# These labels appear with group headings. Overview and timeline use _action_title().
	var titles := (OFFICE_ACTIVITY_TITLES if theme == Themes.Style.OFFICE else ACTIVITY_TITLES).duplicate()
	if not shortcut:
		titles[Activity.WORK] = "专注"
	titles[Activity.MUSIC] = "听音乐"
	if theme == Themes.Style.APARTMENT:
		titles[Activity.VIDEO] = "看电视"
		titles[Activity.GAME] = "电视游戏"
		titles[Activity.REST] = "小憩"
		titles[Activity.IDLE] = "放空"
		titles[Activity.SLEEP] = "睡觉"
		# Keep the extra options in Apartment.Pose order.
		titles.append_array(["玩游戏", "听歌", "玩掌机", "玩手机", "看视频", "听音乐"])
	else:
		titles[Activity.VIDEO] = "看视频"
		titles[Activity.SLEEP] = "闭眼休息"
	titles.append(WORK_MUSIC_TITLE)
	return titles


func _manual_activity_index(option_count: int) -> int:
	if manual_work_music:
		return option_count - 1
	if theme == Themes.Style.APARTMENT and manual_apartment_pose != Apartment.Pose.DEFAULT:
		return ACTIVITY_TITLES.size() + manual_apartment_pose - 1
	return int(manual_activity)


func _activity_groups() -> Array:
	if theme == Themes.Style.OFFICE:
		return [["工位", [Activity.WORK, ACTIVITY_TITLES.size()]],
			["电脑娱乐", [Activity.VIDEO, Activity.GAME, Activity.MUSIC]],
			["休息区", [Activity.REST, Activity.SLEEP, Activity.IDLE]]]
	return [["电脑", [0, 13, 11, 7, 12]], ["沙发", [1, 2, 6]], ["窗边和床铺", [4, 3, 8, 9, 10, 5]]]


func _sync_activity_choices() -> void:
	var titles := _activity_options()
	if _activity_option_theme != theme:
		_activity_option_theme = theme
		activity_choices.clear()
		for group in _activity_groups():
			activity_choices.add_separator(group[0])
			activity_choices.set_item_id(activity_choices.item_count - 1, 1000 + activity_choices.item_count)
			for id: int in group[1]:
				activity_choices.add_item(titles[id], id)
	activity_choices.select(activity_choices.get_item_index(_manual_activity_index(titles.size())))

func _work_music() -> bool:
	return activity == Activity.WORK and (automatic_work_music if automatic else manual_work_music)


func _set_automatic_work_music(enabled: bool) -> void:
	automatic_work_music = enabled
	_show_activity(activity)
	_save()


func _set_automatic(enabled: bool, keep_current_action := true) -> void:
	var changing_mode := automatic != enabled or _follow_paused
	var on_break := not _temporary_break.is_stopped()
	var resumed_activity := _activity_after_break if on_break else activity
	var resumed_pose := _pose_after_break if on_break else _apartment_pose()
	if automatic and not enabled and keep_current_action:
		manual_activity = activity
		manual_apartment_pose = _apartment_pose()
		manual_work_music = _work_music()
	_temporary_break.stop()
	_follow_paused = false
	if automatic != enabled:
		_foreground_id = ""
		_foreground_name = ""
		_foreground_pending = false
		tracker.reset()
		_break_started = -1.0
		_next_break_action_at = -1.0
	automatic = enabled
	if automatic:
		_auto_pose = resumed_pose
	_show_activity(resumed_activity if automatic else manual_activity)
	_update_activity_timer()
	if changing_mode and _scene_toolbar_window.visible:
		_toolbar_notice_until = Time.get_ticks_msec() + 1100
		_update_toolbar_hint(tr("已恢复跟随" if automatic else "已切到手动"),
			_scene_toolbar.shortcut_button(&"mode"), true)
	_save()
	_rebuild_menu.call_deferred()


func _start_temporary_break() -> void:
	if not automatic or _follow_paused or not _temporary_break.is_stopped():
		return
	_activity_after_break = activity
	_pose_after_break = _auto_pose
	_temporary_break.start()
	_show_activity(Activity.IDLE)
	_record_displayed_action()


func _finish_temporary_break() -> void:
	_temporary_break.stop()
	_auto_pose = _pose_after_break
	_show_activity(_activity_after_break)
	_record_displayed_action()


func _set_activity(index: int) -> void:
	var work_music_index := ACTIVITY_TITLES.size()
	if theme == Themes.Style.APARTMENT:
		work_music_index += Apartment.ACTION_TITLES.size()
	if index < 0 or index > work_music_index:
		return
	manual_work_music = index == work_music_index
	if manual_work_music:
		manual_activity = Activity.WORK
		manual_apartment_pose = Apartment.Pose.DEFAULT
	elif index < ACTIVITY_TITLES.size():
		manual_activity = index as ActivityTracker.Activity
		manual_apartment_pose = Apartment.Pose.DEFAULT
	else:
		if theme != Themes.Style.APARTMENT:
			return
		var offset := index - ACTIVITY_TITLES.size()
		manual_activity = Apartment.ACTION_STATES[offset]
		manual_apartment_pose = (offset + 1) as Apartment.Pose
	_set_automatic(false, false)


func _set_tracking_options(delay: int, minutes: Vector3i, rules: Dictionary) -> void:
	tracker.delay = delay
	tracker.idle_minutes = minutes
	tracker.rules = rules
	_foreground_pending = false
	_update_activity_timer()
	_sync_foreground_status()
	_save()


func _refresh_system_visibility() -> void:
	if not native_desktop or not ActivityTracker.native_available() or (
			not ClassDB.class_has_method(ActivityTracker.NATIVE_CLASS, &"desktop_state")):
		return
	var latest: int = ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"desktop_state")
	if latest != system_state:
		system_state = latest
		_apply_visibility()


func _refresh_occlusion() -> void:
	if not native_desktop or not effective_visible or not ActivityTracker.native_available() or (
			not ClassDB.class_has_method(ActivityTracker.NATIVE_CLASS, &"window_occluded")):
		return
	var handle := DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE, overlay.get_window_id())
	var covered: bool = handle != 0 and ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"window_occluded", handle) == 1
	if covered == _occluded:
		return
	_occluded = covered
	_sync_scene_activity()
	_update_frame_limit()


func _sync_scene_activity() -> void:
	# Leave the NSWindow mapped so AppKit can report when it is exposed again.
	# Keep sound and activity tracking independent of visual occlusion.
	room.visible = effective_visible and not _occluded
	room.set_active(effective_visible and (not _occluded or action_sounds))
	if room.visible:
		room.queue_redraw()


func _apply_visibility() -> void:
	var previous := effective_visible
	effective_visible = not _welcome_pending and VisibilityPolicy.should_show(shown, hide_in_fullscreen, system_state)
	if previous != effective_visible:
		_rebuild_menu.call_deferred()
	if not effective_visible:
		_occluded = false
	_sync_scene_activity()
	_update_weather_visibility()
	_apply_overlay_options()
	_update_activity_timer(false)
	_update_frame_limit()


func _update_frame_limit() -> void:
	var settings_visible := settings != null and settings.visible
	var scene_visible := effective_visible and not _occluded
	Engine.max_fps = 30 if _welcome_pending or scene_visible or settings_visible else 10


func _sampling_allowed() -> bool:
	return native_desktop and automatic and not _follow_paused and ActivityTracker.native_available() and (
		VisibilityPolicy.session_available(system_state))


## Sampling follows the session, not the overlay: a hidden pet in a full-screen game still
## has to count the time. Restart debounce and the duration clock only when the timer
## changes state, or when the settings that feed it changed.
func _update_activity_timer(restart := true) -> void:
	var allowed := _sampling_allowed()
	var running := not activity_timer.is_stopped()
	if restart or allowed != running:
		tracker.reset()
		_break_started = -1.0
		_next_break_action_at = -1.0
		history.pause()
	if allowed and not running:
		activity_timer.start()
	elif not allowed and running:
		activity_timer.stop()
	_update_history_timer()


## Without foreground sampling (manual control) the room's own action is what gets recorded.
func _update_history_timer() -> void:
	var needed := history.enabled and activity_timer.is_stopped() and VisibilityPolicy.session_available(system_state)
	if needed and history_timer.is_stopped():
		history.pause()
		history_timer.start()
	elif not needed and not history_timer.is_stopped():
		history_timer.stop()
		history.pause()


## The small statistics category of the action the room is showing, whatever caused it.
func _displayed_leaf() -> int:
	if room.watching_fireworks:
		return Categories.Leaf.IDLE
	return _activity_leaf(activity, _apartment_pose(), _work_music())


func _activity_leaf(action: int, pose: int, work_music: bool) -> int:
	if theme == Themes.Style.OFFICE and action == Activity.GAME:
		return Categories.Leaf.OFFICE_BROWSE
	return Categories.leaf_for(action, work_music, pose)


func _record_displayed_action() -> void:
	history.observe(Time.get_date_string_from_system(), _displayed_leaf(), Time.get_ticks_msec() / 1000.0)


func _sample_activity() -> void:
	if room.watching_fireworks:
		tracker.reset()
		_record_displayed_action()
		if _next_break_action_at >= 0.0:
			_next_break_action_at += activity_timer.wait_time
		return
	if settings == null or not settings.visible or not settings.has_focus():
		var sample := ActivityTracker.native_sample()
		var distinguishes_desktop := ClassDB.class_has_method(ActivityTracker.NATIVE_CLASS, &"foreground_is_desktop")
		var on_desktop: bool = distinguishes_desktop and ClassDB.class_call_static(
			ActivityTracker.NATIVE_CLASS, &"foreground_is_desktop") == 1
		if on_desktop:
			sample[0] = ""
			sample[2] = ""
		if on_desktop or not distinguishes_desktop or not sample[0].is_empty():
			_observe_sample(sample[0], sample[1], Time.get_ticks_msec() / 1000.0, sample[2])
			return
	tracker.reset()
	if _temporary_break.is_stopped():
		history.pause()
	else:
		_record_displayed_action()


func _observe_sample(bundle_id: String, idle: float, monotonic: float, app_name := "") -> void:
	var local: Dictionary = Time.get_datetime_dict_from_system()
	var previous_reason := tracker.reason
	var previous_candidate := tracker.candidate_activity
	var next := tracker.observe(bundle_id, idle, monotonic, PackedStringArray(), local.hour, true)
	var identifier := bundle_id.to_lower()
	var name := app_name if not app_name.is_empty() else bundle_id
	var pending := next < 0 and tracker.candidate_activity != activity and tracker.reason != ActivityTracker.Reason.NO_APP
	var status_changed := identifier != _foreground_id or name != _foreground_name or pending != _foreground_pending or (
		tracker.reason != previous_reason or (pending and tracker.candidate_activity != previous_candidate))
	_foreground_id = identifier
	_foreground_name = name
	_foreground_pending = pending
	var shown := _displayed_leaf()
	if not bundle_id.is_empty():
		_break_started = -1.0
		_next_break_action_at = -1.0
	if not _temporary_break.is_stopped():
		if next >= 0:
			_activity_after_break = next as ActivityTracker.Activity
			_pose_after_break = Apartment.Pose.DEFAULT if bundle_id.is_empty() else _foreground_pose(next)
		history.observe(Time.get_date_string_from_system(), shown, monotonic)
		return
	if history.enabled:
		var day := Time.get_date_string_from_system()
		history.observe(day, ActivityTracker.recorded_category(next, shown, bundle_id), monotonic)
	if next >= 0:
		if bundle_id.is_empty():
			_follow_desktop(next, monotonic)
		else:
			var pose := _foreground_pose(next)
			if next != activity or _auto_pose != pose:
				_auto_pose = pose
				_show_activity(next as ActivityTracker.Activity)
		if history.enabled and _displayed_leaf() != shown:
			# Moves to the new bucket without crediting this interval to it.
			history.observe(Time.get_date_string_from_system(), _displayed_leaf(), monotonic)
	_record_timeline()
	if status_changed:
		_sync_foreground_status()


func _foreground_pose(action: int) -> Apartment.Pose:
	match action:
		Activity.GAME:
			return Apartment.Pose.DESK_GAME
		Activity.VIDEO:
			return Apartment.Pose.DESK_VIDEO
		Activity.MUSIC:
			return Apartment.Pose.DESK_MUSIC
	return Apartment.Pose.DEFAULT


func _follow_desktop(next: int, now: float) -> void:
	if next == Activity.SLEEP:
		_auto_pose = Apartment.Pose.DEFAULT
		_next_break_action_at = -1.0
		if activity != Activity.SLEEP or room.apartment_pose != _apartment_pose():
			_show_activity(Activity.SLEEP)
		return
	if _break_started < 0.0:
		_break_started = now
	if now < _next_break_action_at:
		return
	# Early breaks use the window or sofa. Longer breaks can also move to the bed.
	var choices := [Activity.IDLE, Activity.REST] if theme == Themes.Style.OFFICE else [
		Activity.IDLE, Activity.VIDEO, Activity.GAME, Activity.MUSIC]
	if theme == Themes.Style.APARTMENT and now - _break_started >= tracker.idle_minutes.y * 60.0:
		choices.append(Activity.REST)
	choices.erase(_last_break_action)
	var action: int = choices.pick_random()
	_last_break_action = action
	_next_break_action_at = now + randf_range(0.65, 1.0) * tracker.idle_minutes.x * 60.0
	_auto_pose = Apartment.Pose.DEFAULT
	if action == Activity.REST and theme == Themes.Style.APARTMENT:
		_auto_pose = [Apartment.Pose.DEFAULT, Apartment.Pose.BED_MUSIC, Apartment.Pose.BED_PHONE].pick_random()
		if _auto_pose == Apartment.Pose.BED_MUSIC:
			action = Activity.MUSIC
	_show_activity(action as ActivityTracker.Activity)


static func _restore_statistics(config: ConfigFile, existing: bool) -> bool:
	return config.get_value("settings", "statistics", existing) == true


func _set_statistics(enabled: bool) -> void:
	if history.enabled == enabled:
		return
	if not enabled:
		_sample_input_counts()
		input_counts.flush()
		_flush_history()
	input_counts.pause()
	history.pause()
	history.enabled = enabled
	_sample_input_counts()
	_refresh_input_counts()
	_update_history_timer()
	if history_panel != null:
		history_panel.recording.set_pressed_no_signal(enabled)
	_save()


func _clear_counts() -> Error:
	var result := input_counts.clear()
	if result == OK:
		_sample_input_counts()
		_refresh_input_counts()
	return result


func _sample_input_counts() -> void:
	if not _count_input or not history.enabled:
		return
	if input_counts.sample(Time.get_date_string_from_system()):
		_refresh_input_counts()
	var now := Time.get_ticks_msec()
	if now >= _input_flush_at:
		input_counts.flush()
		_input_flush_at = now + 15000


func _tick_vitals() -> void:
	if not VisibilityPolicy.session_available(system_state):
		return
	var current := Activity.IDLE if room.watching_fireworks else activity
	if current == Activity.WORK and native_desktop and ActivityTracker.native_available():
		var idle: float = ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"idle_seconds")
		if idle >= tracker.idle_minutes.x * 60.0:
			current = Activity.IDLE
	var changed := vitals.tick(current, vitals_timer.wait_time, _work_music())
	if changed and settings != null and settings.visible:
		_sync_settings()
	var now := Time.get_ticks_msec()
	if vitals.dirty and now >= _vitals_flush_at:
		_vitals_flush_at = now + 15000
		_save()


func _apply_scene_vitals(touch: RoomArt.SceneTouch) -> void:
	var kind := -1
	match touch:
		RoomArt.SceneTouch.CAT, RoomArt.SceneTouch.DOG:
			kind = ResidentVitals.Touch.PET
		RoomArt.SceneTouch.FOOD_BOWL, RoomArt.SceneTouch.WATER_BOWL:
			kind = ResidentVitals.Touch.BOWL
		RoomArt.SceneTouch.COWORKER:
			kind = ResidentVitals.Touch.COWORKER
		RoomArt.SceneTouch.WINDOW:
			kind = ResidentVitals.Touch.WINDOW
		RoomArt.SceneTouch.MUG:
			kind = ResidentVitals.Touch.MUG
		RoomArt.SceneTouch.LEFT_LAMP, RoomArt.SceneTouch.RIGHT_LAMP:
			kind = ResidentVitals.Touch.LAMP
	if kind >= 0:
		_apply_vitals_touch(kind)


func _apply_vitals_touch(kind: int) -> void:
	if not vitals.apply_touch(kind):
		return
	_sync_settings()
	_save()


func _refresh_input_counts() -> void:
	if history_panel != null:
		history_panel.refresh_input_counts(input_counts.total, _count_input, history.enabled)


func _show_activity(selected: ActivityTracker.Activity) -> void:
	var changed := selected != activity
	activity = selected
	room.set_work_music(_work_music())
	var pose := _apartment_pose()
	if changed or room.apartment_pose != pose:
		room.show_layout(layout, companion, activity, pose)
		_sync_input_region()
		_update_weather_visibility()
	_record_timeline()
	_sync_settings()
	if status_menu != null:
		_rebuild_menu.call_deferred()


func _record_timeline() -> void:
	var title := _action_title(activity, _apartment_pose(), _work_music())
	if timeline.observe(title, Time.get_datetime_dict_from_system()) and overview_panel != null:
		overview_panel.refresh_events(timeline.entries())


func _is_preview() -> bool:
	var args := OS.get_cmdline_user_args()
	return "--preview" in args or _is_verification() or _is_activity_verification()


func _is_verification() -> bool:
	return OS.has_feature("desktop_smoke") or "--verify-desktop" in OS.get_cmdline_user_args()


func _is_activity_verification() -> bool:
	return OS.has_feature("activity_smoke") or "--verify-activity" in OS.get_cmdline_user_args()


func _save() -> void:
	if _welcome_pending or _is_preview():
		return
	_remember_display_slot()
	preferences.set_value("desktop", "position", overlay.position)
	preferences.set_value("desktop", "preferred_display", _preferred_display_id)
	preferences.set_value("desktop", "display_positions", _display_positions)
	preferences.set_value("desktop", "anchor", window_anchor)
	if _supports_opacity():
		preferences.set_value("desktop", "opacity_percent", scene_opacity)
	preferences.set_value("desktop", "position_locked", position_locked)
	preferences.set_value("desktop", "layout", layout)
	preferences.set_value("desktop", "layout_version", 2)
	preferences.set_value("settings", "statistics", history.enabled)
	preferences.set_value("settings", "appearance", settings_appearance)
	preferences.set_value("settings", "language", display_language)
	for slot in SIZE_KEYS.size():
		preferences.set_value("desktop", SIZE_KEYS[slot], _layout_sizes[slot])
	preferences.set_value("desktop", "atmosphere", atmosphere_mode)
	room.christmas.save_to(preferences)
	preferences.set_value("desktop", "room", theme)
	preferences.set_value("desktop", "wall_pack", wall_pack_enabled)
	preferences.set_value("weather", "mode", weather.mode)
	preferences.set_value("weather", "contact", weather.local_contact)
	preferences.set_value("weather", "demo", weather.demo)
	preferences.set_value("weather", "city", weather.city)
	preferences.set_value("weather", "point", weather.coordinates if weather.has_city else null)
	preferences.set_value("desktop", "companion", companion)
	preferences.set_value("desktop", "character", character)
	preferences.set_value("desktop", "floating", floating)
	if preferences.has_section_key("desktop", "passthrough"):
		preferences.erase_section_key("desktop", "passthrough")
	preferences.set_value("desktop", "hide_in_fullscreen", hide_in_fullscreen)
	preferences.set_value("desktop", "action_sounds", action_sounds)
	preferences.set_value("desktop", "desk_audio_profile", room.desk_audio_profile)
	preferences.set_value("desktop", "desk_audio_version", 2)
	preferences.set_value("audio", "pet_frequency", room.pet_frequency)
	for channel in SOUND_LEVEL_KEYS.size():
		preferences.set_value("audio", SOUND_LEVEL_KEYS[channel], room.sound_level(channel))
	preferences.set_value("activity", "automatic", automatic)
	preferences.set_value("activity", "manual", manual_activity)
	preferences.set_value("activity", "manual_work_music", manual_work_music)
	preferences.set_value("activity", "automatic_work_music", automatic_work_music)
	preferences.set_value("activity", "apartment_pose", manual_apartment_pose)
	preferences.set_value("activity", "games", "")
	preferences.set_value("activity", "rules", tracker.rules)
	preferences.set_value("activity", "delay", int(tracker.delay))
	preferences.set_value("activity", "idle_minutes", tracker.idle_minutes)
	vitals.save_to(preferences)
	var temporary := CONFIG_PATH + ".tmp"
	var issue := preferences.save(temporary)
	if issue == OK:
		issue = DirAccess.rename_absolute(temporary, CONFIG_PATH)
	if issue != OK:
		push_warning("Could not save desktop settings: %s" % error_string(issue))
	else:
		vitals.dirty = false


func _has_native_window(window: Window) -> bool:
	if window == null or not window.visible or window.is_embedded():
		return false
	var id := window.get_window_id()
	return id > 0 and DisplayServer.get_window_list().has(id) and (
		DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE, id) != 0)


func _host_shows_menu(menu: PopupMenu) -> bool:
	print("Menu check: ", menu, " / ", _active_popup, " host ", _menu_host.visible, " ", _menu_host.size, " menu ", menu.position if menu else null, " ", menu.size if menu else null)
	if menu and _menu_host.visible and "--capture-menus" in OS.get_cmdline_user_args():
		_menu_host.get_texture().get_image().save_png("res://reports/menu-" + str(menu.name).validate_filename() + ".png")
	return menu != null and menu == _active_popup and menu.visible and menu.is_embedded() and (
		not menu.is_native_menu() and _has_native_window(_menu_host) and _menu_host.always_on_top and
		not _menu_host.mouse_passthrough and menu.item_count > 0 and _menu_host.size.x > 50 and
		_menu_host.size.y > 50 and menu.position == Vector2i.ZERO and
		(not _context_bridge or _context_window(_menu_host, ContextOp.HIT_TEST)))


func _simulate_delayed_menu_focus() -> void:
	# Windows can activate the host after its embedded menu has opened.
	await get_tree().create_timer(0.15).timeout
	_menu_host.focus_entered.emit()
	await get_tree().create_timer(0.45).timeout


func _verify_menu_escape(menu: PopupMenu, failures: Array[String]) -> void:
	var cancel := InputEventKey.new()
	cancel.keycode = KEY_ESCAPE
	cancel.pressed = true
	menu.window_input.emit(cancel)
	if menu.visible or _active_popup == menu:
		failures.append("Escape: " + str(menu.name))


func _verify_desktop() -> void:
	# The compact input polygon checks below exercise the apartment.
	_set_room_theme(Themes.Style.APARTMENT)
	_set_hide_in_fullscreen(false)
	var failures: Array[String] = []
	if not native_desktop or not overlay.transparent or not overlay.borderless or not overlay.unfocusable:
		failures.append("native overlay flags")
	if not _apply_scene_opacity(50) or overlay.mouse_passthrough:
		failures.append("scene opacity at 50% must preserve input")
	if not _apply_scene_opacity(100):
		failures.append("restore full scene opacity")
	if not overlay.always_on_top or status == null:
		failures.append("floating / status indicator")
	if status_menu == null or desktop_menu.is_native_menu():
		failures.append("the room popup should be independent of the native status menu")
	else:
		# Wait for the native window to finish its initial activation before opening a popup.
		await RenderingServer.frame_post_draw
		await get_tree().create_timer(0.4).timeout
		_update_scene_toolbar_hover(_scene_toolbar_activation_area(true).get_center())
		if not _has_native_window(_scene_toolbar_window):
			failures.append("shortcut toolbar lacks a native window")
		for open_menu: Callable in [_open_scene_actions, _open_scene_weather, _open_scene_pets]:
			_update_scene_toolbar_hover(_scene_toolbar_activation_area(true).get_center())
			open_menu.call()
			await _simulate_delayed_menu_focus()
			if not _host_shows_menu(_active_popup):
				failures.append("shortcut popup: " + str(open_menu.get_method()))
			else:
				_verify_menu_escape(_active_popup, failures)
			_dismiss_menu()
			await get_tree().process_frame
		_hide_scene_toolbar()
		var previous_beat: int = room.beat
		var right_click := InputEventMouseButton.new()
		right_click.button_index = MOUSE_BUTTON_RIGHT
		right_click.pressed = false
		_on_overlay_input(right_click)
		await _simulate_delayed_menu_focus()
		if not _host_shows_menu(desktop_menu):
			failures.append("context menu did not stay visible")
		if room.beat == previous_beat:
			failures.append("room animation did not advance while the context menu was open")
		_verify_menu_escape(desktop_menu, failures)
		await get_tree().process_frame
		_set_passthrough(true)
		_hide_scene_toolbar()
		_poll_toolbar_at(overlay.position + Vector2i(_scene_toolbar_activation_area(true).get_center()), 0)
		if not _scene_toolbar_window.visible or _scene_toolbar_window.mouse_passthrough or _scene_toolbar_timer.is_stopped():
			failures.append("click-through toolbar hover")
		_scene_toolbar.shortcut_button(&"weather").pressed.emit()
		await _simulate_delayed_menu_focus()
		if not _host_shows_menu(_scene_weather):
			failures.append("click-through weather menu")
		_dismiss_menu()
		_hide_scene_toolbar()
		if OS.has_feature("windows"):
			if not _context_bridge or not _context_window(overlay, ContextOp.TEST_TRAY):
				failures.append("Windows tray callback unavailable")
		else:
			status.pressed.emit(MOUSE_BUTTON_RIGHT, Vector2i(status.get_rect().get_center()))
		await _simulate_delayed_menu_focus()
		if not _host_shows_menu(status_menu):
			failures.append("tray")
		_verify_menu_escape(status_menu, failures)
		_dismiss_menu()
		await get_tree().process_frame
		status.pressed.emit(MOUSE_BUTTON_LEFT, Vector2i(status.get_rect().get_center()))
		await _simulate_delayed_menu_focus()
		if not _host_shows_menu(status_menu):
			failures.append("tray left click")
		var was_enabled := action_sounds
		status_menu.set_focused_item(status_menu.get_item_index(Action.MUTE))
		var accept := InputEventKey.new()
		accept.keycode = KEY_ENTER
		accept.pressed = true
		_menu_host.push_input(accept, true)
		await get_tree().process_frame
		if status_menu.visible or was_enabled == action_sounds:
			failures.append("tray selection")
		_set_action_sounds(was_enabled)
		_dismiss_menu()
		if "--capture-menus" in OS.get_cmdline_user_args():
			print("Menu failures: ", failures)
			_finish_desktop(0 if failures.is_empty() else 1)
			return
		_set_passthrough(false)
	await RenderingServer.frame_post_draw
	var frame := overlay.get_texture().get_image()
	if frame.is_empty() or frame.get_pixel(0, 0).a > 0.01:
		failures.append("transparent viewport edge")
	_set_window_anchor(Geometry.ANCHOR_TOP_LEFT)
	_drag_origin = overlay.position
	dragging = true
	_settle_position()
	if window_anchor != Geometry.ANCHOR_TOP_LEFT:
		failures.append("a stationary click cleared the window anchor")
	_set_window_anchor(Geometry.ANCHOR_FREE)
	var full_size := overlay.size
	var full_position := Geometry.absolute_position(Vector2(0.75, 0.75), full_size, active_usable)
	_set_position(full_position)
	# macOS aligns the requested backing pixels to whole display points.
	if Vector2(overlay.position).distance_to(full_position) > active_density:
		failures.append("initial position outside display rounding tolerance")
	full_position = overlay.position
	_display_positions[_active_display_id] = {Layout.STRIP: Vector2.ZERO}
	_set_layout(Layout.STRIP)
	if overlay.size.x >= full_size.x or room.layout != Layout.STRIP:
		failures.append("mini layout")
	if overlay.mouse_passthrough_polygon.is_empty():
		failures.append("missing compact input region")
	_select_menu(Action.PASSTHROUGH)
	if not overlay.mouse_passthrough or not overlay.mouse_passthrough_polygon.is_empty():
		failures.append("global click-through overrides compact input")
	_select_menu(Action.PASSTHROUGH)
	if overlay.mouse_passthrough or overlay.mouse_passthrough_polygon.is_empty():
		failures.append("restoring compact input after click-through")
	if overlay.position != full_position:
		failures.append("mini layout moved away from the current position")
	_set_companion(Companion.BOTH)
	if room.companion != Companion.BOTH:
		failures.append("pet switch")
	_set_layout(Layout.ROOM)
	if overlay.size != full_size or room.companion != Companion.BOTH:
		failures.append("restored full layout and companion selection")
	if overlay.position != full_position:
		failures.append("full layout moved away from the current position")
	_set_room_theme(Themes.Style.OFFICE)
	for mode in [Layout.STRIP, Layout.ROOM]:
		_set_layout(mode)
		await RenderingServer.frame_post_draw
		if room.layout != mode or overlay.position != full_position or theme != Themes.Style.OFFICE:
			failures.append("office layout or position after switching")
	# Compare screen samples against source textures under repeatable daylight.
	room.set_atmosphere_mode(Atmosphere.Period.DAY + 1)
	_set_room_theme(Themes.Style.APARTMENT)
	await _verify_room_frames(failures)
	room.set_atmosphere_mode(atmosphere_mode)
	_select_menu(Action.PASSTHROUGH)
	if not overlay.mouse_passthrough:
		failures.append("click-through flag")
	if status_menu != null and status != null:
		status.pressed.emit(MOUSE_BUTTON_RIGHT, Vector2i(status.get_rect().get_center()))
		await get_tree().create_timer(0.3).timeout
		if not _host_shows_menu(status_menu) or (
				not status_menu.is_item_checked(status_menu.get_item_index(Action.PASSTHROUGH))):
			failures.append("status recovery menu during click-through")
		status_menu.hide()
		status_menu.id_pressed.emit(Action.PASSTHROUGH)
	else:
		_select_menu(Action.PASSTHROUGH)
	if overlay.mouse_passthrough:
		failures.append("click-through restored")
	_select_menu(Action.VISIBILITY)
	if room.visible or not overlay.mouse_passthrough:
		failures.append("hide overlay")
	_select_menu(Action.VISIBILITY)
	if not room.visible or overlay.mouse_passthrough:
		failures.append("restore overlay")
	_select_menu(Action.SETTINGS)
	await get_tree().process_frame
	if not _has_native_window(settings):
		failures.append("settings window")
	else:
		var settings_position := settings.position
		var room_position := overlay.position
		var moved := Geometry.clamp_position(room_position + Vector2i(-80, -40), overlay.size, active_usable)
		if moved == room_position:
			moved = Geometry.clamp_position(room_position + Vector2i(80, 40), overlay.size, active_usable)
		_set_position(moved)
		await get_tree().process_frame
		if settings.position != settings_position:
			failures.append("the settings window followed the room")
		_set_position(room_position)
		_select_menu(Action.PASSTHROUGH)
		await get_tree().process_frame
		if not desktop_menu.is_item_checked(desktop_menu.get_item_index(Action.PASSTHROUGH)) or not passthrough_toggle.button_pressed:
			failures.append("click-through recovery menu and settings")
		passthrough_toggle.toggled.emit(false)
		if overlay.mouse_passthrough or passthrough_toggle.button_pressed:
			failures.append("click-through restored from settings")
		settings.close_requested.emit()
		if settings.visible or not room.visible:
			failures.append("closing settings")
		_set_passthrough(true)
		_recover_desktop()
		await get_tree().process_frame
		if overlay.mouse_passthrough or not _has_native_window(settings):
			failures.append("reopen should recover input and recreate the settings window")
		settings.close_requested.emit()
	if status != null:
		await get_tree().create_timer(0.5).timeout
		print("Native status rect: ", status.get_rect(), " usable screen: ", active_usable)
	for failure in failures:
		push_error(failure)
	print("Desktop smoke: ", "PASS" if failures.is_empty() else "FAIL")
	if not OS.has_feature("desktop_smoke"):
		_finish_desktop(0 if failures.is_empty() else 1)


func _verify_room_frames(failures: Array[String]) -> void:
	for mode in [Layout.ROOM, Layout.STRIP]:
		_set_layout(mode)
		var layout_name: String = RoomArt.LAYOUT_TITLES[mode]
		var logical_size := Vector2(RoomArt.layout_size(mode, theme))
		for action in [Activity.WORK, Activity.GAME, Activity.VIDEO, Activity.MUSIC, Activity.SLEEP]:
			_set_activity(action)
			var label := "%s / %s" % [layout_name, ACTIVITY_TITLES[action]]
			# Both cameras now show the walk and the sit/stand sequence at the bed.
			var settle_deadline := Time.get_ticks_msec() + 6000
			while room.resident_in_transit() and Time.get_ticks_msec() < settle_deadline:
				await get_tree().process_frame
			if room.resident_in_transit():
				failures.append(label + ": character did not reach the furniture")
				continue
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var frame := overlay.get_texture().get_image()
			if frame.is_empty() or not frame.get_used_rect().has_area() or frame.get_pixel(0, 0).a > 0.01:
				failures.append(label + ": missing or opaque room frame")
				continue
			if mode == Layout.STRIP and theme == Themes.Style.APARTMENT:
				var view: Rect2 = room.apartment_view()
				var lounge := view == RoomArt.LOUNGE_VIEW
				var inset := RoomArt.APARTMENT_FRAME_SIDE * 0.5
				var outer := Vector2(view.size.x - inset if lounge else inset, view.size.y * 0.5)
				var corner := Vector2(inset if lounge else view.size.x - inset, inset)
				for point in [outer, corner]:
					if frame.get_pixelv(Vector2i(room.to_global(view.position + point))).a > 0.01:
						failures.append(label + ": opaque mini room margin or corner")
			var density := Vector2(frame.get_size()) / logical_size
			var swiveled := true
			if action == Activity.WORK:
				var screen := RoomArt.apartment_laptop_screen(mode, character == Resident.Character.GIRL)
				# At mini scale a pixel covers several source texels. Compare at its actual center.
				var monitor := Rect2(room.to_global(screen.position), room.to_global(screen.end) - room.to_global(screen.position))
				var sample := (monitor.position + monitor.size * Vector2(0.90, 0.78)).floor() + Vector2(0.5, 0.5)
				var uv := (sample - monitor.position) / monitor.size
				if not _frame_color(frame, density, sample / density, _texture_color(room._desk_media(), uv)):
					failures.append(label + ": monitor content missing")
				continue
			if action not in [Activity.VIDEO, Activity.GAME]:
				continue
			var tv: Rect2i = RoomArt.APARTMENT_TVS[mode]
			var housing := Vector2(tv.position) + Vector2(tv.size) * Vector2(0.95, 0.33)
			var media_uv := Vector2(0.51, 0.51) if action == Activity.VIDEO else Vector2(0.49, 0.13)
			var media: Texture2D = room._tv_media()
			var area := RoomArt.ScreenMap.fit(media.get_size(), RoomArt.TV_ASPECT)
			var content: Vector2 = room._tv_point(tv, area.position + media_uv * area.size, swiveled)
			content = room.to_global(content) / density
			housing = room.to_global(housing) / density
			var expected_color := _texture_color(media, media_uv)
			if not _frame_color(frame, density, content, expected_color) or (
					_frame_color(frame, density, housing, expected_color)):
				failures.append(label + ": screen content or right housing")
	_set_layout(Layout.ROOM)
	_set_activity(Activity.WORK)


func _texture_color(texture: Texture2D, uv: Vector2) -> Color:
	var image := texture.get_image()
	return image.get_pixelv(Vector2i(uv * Vector2(image.get_size())))


func _frame_color(frame: Image, density: Vector2, position: Vector2, target: Color) -> bool:
	var pixel := Vector2i((position * density).floor())
	if not Rect2i(Vector2i.ZERO, frame.get_size()).has_point(pixel):
		return false
	var sample := frame.get_pixelv(pixel)
	return sample.a > 0.95 and absf(sample.r - target.r) < 0.14 and (
		absf(sample.g - target.g) < 0.14 and absf(sample.b - target.b) < 0.14)


func _verify_activity() -> void:
	var passed := ActivityTracker.native_available()
	if passed:
		var sample := ActivityTracker.native_sample()
		passed = sample[0] is String and sample[1] is float and is_finite(sample[1]) and sample[1] >= 0.0 and sample[2] is String
		passed = passed and ClassDB.class_has_method(ActivityTracker.NATIVE_CLASS, &"frontmost_app_details")
		passed = passed and ClassDB.class_has_method(ActivityTracker.NATIVE_CLASS, &"display_identifiers")
		if "--expect-update-support" in OS.get_cmdline_user_args():
			passed = passed and _in_app_updates_available()
		passed = passed and ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"desktop_state") is int
		passed = passed and ClassDB.class_has_method(ActivityTracker.NATIVE_CLASS, &"claim_desktop_instance")
		passed = passed and ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"key_down_count") is int
		passed = passed and ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"mouse_down_count") is int
		passed = passed and ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"mouse_activity_count") is int
		passed = passed and ClassDB.class_has_method(ActivityTracker.NATIVE_CLASS, &"login_item_status")
		if OS.has_feature("template"):
			var login_state: int = ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"login_item_status")
			print("Native startup entry status: ", login_state)
			passed = passed and login_state >= 0
		passed = passed and ClassDB.class_has_method(ActivityTracker.NATIVE_CLASS, &"request_weather_location")
		passed = passed and ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"poll_weather_location") == -4
		if native_desktop:
			await get_tree().create_timer(6.0).timeout
			sample = ActivityTracker.native_sample()
			passed = passed and not sample[0].is_empty()
			var ready: int = ClassDB.class_call_static(ActivityTracker.NATIVE_CLASS, &"counters_ready")
			print("Input counters ready: ", ready == 1)
			passed = passed and ready == 1
			print("Native foreground detected: ", not sample[0].is_empty(), " · action: ", ACTIVITY_TITLES[activity])
			_set_activity(Activity.GAME)
			passed = passed and not automatic and activity == Activity.GAME and activity_timer.is_stopped()
			_set_automatic(true)
			passed = passed and automatic and not activity_timer.is_stopped()
	print("Activity smoke: ", "PASS" if passed else "FAIL")
	if not OS.has_feature("activity_smoke"):
		get_tree().quit(0 if passed else 1)
