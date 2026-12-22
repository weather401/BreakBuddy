extends SceneTree

const Weather := preload("res://scripts/window_weather.gd")
const WeatherPanel := preload("res://scripts/weather_panel.gd")
const CityIndex := preload("res://scripts/weather_city_index.gd")
const Room := preload("res://scripts/room_art.gd")
const Rain := preload("res://scripts/window_rain.gd")
const Clouds := preload("res://scripts/window_clouds.gd")
const Fireworks := preload("res://scripts/window_fireworks.gd")
var failures: Array[String] = []


func _initialize() -> void:
	TranslationServer.set_locale("zh_CN")
	_run.call_deferred()


func _check(condition: bool, issue: String) -> void:
	if not condition:
		failures.append(issue)


func _run() -> void:
	_check_fireworks()
	_check_office_fireworks()
	_check_fireworks_viewing()
	var rio := CityIndex.search("里约热内卢")
	_check(not rio.is_empty() and rio[0].label.contains("Brazil"),
		"a Chinese alias resolves to a city outside the preset list")
	var zurich := CityIndex.search("Zurich")
	_check(not zurich.is_empty() and zurich[0].label.contains("Switzerland"),
		"city names with diacritics can be found using plain letters")
	var springfields := CityIndex.search("Springfield")
	var distinct_labels := {}
	for city in springfields:
		distinct_labels[city.label] = true
	_check(distinct_labels.size() > 2, "same-name cities have distinguishable region labels")
	var portland := CityIndex.search("Portland, Oregon")
	_check(not portland.is_empty() and portland[0].label.contains("Oregon"),
		"adding a region narrows down the city results")
	_check(CityIndex.search("no-such-city-xyz-4892").is_empty(), "unmatched city queries return no results")
	var now := int(Time.get_unix_time_from_datetime_string("2026-11-27T06:30:00"))
	var payload := {"properties": {"timeseries": [
		{"time": "2026-11-27T08:00:00Z", "data": {
			"next_1_hours": {"summary": {"symbol_code": "sleet"}}}},
		{"time": "2026-11-27T06:00:00Z", "data": {
			"next_1_hours": {"summary": {"symbol_code": "rainshowers_day"}},
			"next_6_hours": {"summary": {"symbol_code": "rainandthunder"}}}},
		{"time": "2026-11-27T07:00:00Z", "data": {
			"next_6_hours": {"summary": {"symbol_code": "snowshowers_night"}}}},
	]}}
	var hours := Weather.decode_forecast(payload, now)
	_check(hours.size() == 3 and Weather.condition_at(hours, now) == Weather.Condition.MODERATE_RAIN,
		"prefer the hourly condition in an unordered forecast")
	for symbol in ["lightrain", "lightrainshowers_day"]:
		_check(Weather.symbol_condition(symbol) == Weather.Condition.LIGHT_RAIN, "%s is light rain" % symbol)
	for symbol in ["rain", "rainshowers_night"]:
		_check(Weather.symbol_condition(symbol) == Weather.Condition.MODERATE_RAIN, "%s is moderate rain" % symbol)
	for symbol in ["heavyrain", "heavyrainshowers_day"]:
		_check(Weather.symbol_condition(symbol) == Weather.Condition.HEAVY_RAIN, "%s is heavy rain" % symbol)
	_check(Weather.symbol_condition("lightrainandthunder") == Weather.Condition.THUNDER
		and Weather.symbol_condition("lightsleet") == Weather.Condition.SLEET,
		"thunder and sleet still win over the rain intensity")
	_check(Weather.has_rain(Weather.Condition.LIGHT_RAIN) and Weather.has_rain(Weather.Condition.MODERATE_RAIN)
		and not Weather.has_rain(Weather.Condition.SNOW), "every rain level draws streaks")
	var cached := [[now - 60, Weather.Condition.LIGHT_RAIN, 3600]]
	_check(Weather.condition_at(cached, now) == Weather.Condition.LIGHT_RAIN
		and Weather.condition_at([[now - 60, Weather.Condition.MODERATE_RAIN, 3600]], now) == Weather.Condition.MODERATE_RAIN,
		"cached light and moderate rain are kept")
	var damaged_hours := [[{}, Weather.Condition.SNOW, 3600], [now - 5, [], 3600],
		[now - 1, Weather.Condition.FOG, 999999], [now - 60.0, float(Weather.Condition.LIGHT_RAIN), 3600.0]]
	_check(Weather.condition_at(damaged_hours, now) == Weather.Condition.LIGHT_RAIN,
		"corrupted cache rows do not override a valid forecast stored as JSON numbers")
	var menu := Weather.MENU_ORDER.duplicate()
	menu.sort()
	_check(menu == range(Weather.LABELS.size()), "the settings menu lists every condition exactly once")
	_check(Weather.condition_at(hours, now + 3600) == Weather.Condition.SNOW,
		"fall back to longer model interval when needed")
	_check(Weather.condition_at(hours, now + 7200) == Weather.Condition.SLEET,
		"newer matching time supersedes an older forecast")
	_check(Weather.condition_at(hours, now + 86400) == -1, "expired forecast is not shown")
	_check(Weather.symbol_condition("heavysnowandthunder") == Weather.Condition.THUNDER, "thunder wins")
	_check(Weather.symbol_condition("unrecognized_default") == -1, "unknown conditions are ignored")
	var weather := Weather.new()
	weather.cache_path = ""
	root.add_child(weather)
	weather.configure(Weather.Mode.OFF, Weather.Condition.HEAVY_RAIN, "", Vector2.ZERO, false)
	_check(weather.last_condition == Weather.Condition.CLEAR and not weather._requesting, "off mode stays offline")
	weather.configure(Weather.Mode.DEMO, Weather.Condition.SNOW, "", Vector2.ZERO, false)
	_check(weather.last_condition == Weather.Condition.SNOW and not weather._requesting, "snow preview stays offline")
	TranslationServer.set_locale("en")
	weather.refresh_language()
	_check(weather.last_status == "Preview · Snow" and weather.last_condition == Weather.Condition.SNOW
		and not weather._requesting, "language changes translate weather captions without fetching a forecast")
	TranslationServer.set_locale("zh_CN")
	weather.configure(Weather.Mode.LOCAL, Weather.Condition.THUNDER, "", Vector2.ZERO, false)
	_check(weather.last_condition == Weather.Condition.CLEAR and not weather._requesting, "no late request without a city")
	weather.build_contact = "fixture"
	weather.configure(Weather.Mode.LOCAL, Weather.Condition.HEAVY_RAIN, "测试城市", Vector2(35.68, 139.69), true)
	_check(weather.last_status == "显示完整小屋后更新天气" and not weather._requesting,
		"windowless layouts explain why the forecast is not updating")
	weather.visible_window = true
	weather._requesting = true
	weather.set_visible_window(false)
	_check(not weather._requesting and weather._timer.is_stopped(), "hiding the window cancels pending forecast work")
	weather.build_contact = ""
	weather.set_visible_window(true)
	_check(weather.last_status == "此版本暂未启用当地天气" and not weather._requesting and weather._timer.is_stopped(),
		"an empty contact prevents requests even when a region and window are active")
	var current := int(Time.get_unix_time_from_system())
	weather._cache = {"point": weather._point_key(), "hours": [[current - 60, Weather.Condition.SNOW, 3600]]}
	weather._update()
	_check(weather.last_condition == Weather.Condition.SNOW and not weather._requesting,
		"a matching and current forecast is available offline")
	weather.configure(Weather.Mode.LOCAL, Weather.Condition.HEAVY_RAIN, "另一城市", Vector2(51.51, -0.13), true)
	_check(weather.last_condition == Weather.Condition.CLEAR and not weather._requesting,
		"switching cities never shows another city's cached forecast")
	weather.configure(Weather.Mode.LOCAL, Weather.Condition.HEAVY_RAIN, "测试城市", Vector2(35.68, 139.69), true)
	weather._cache.hours = [[current - 7200, Weather.Condition.SNOW, 3600]]
	weather._update()
	_check(weather.last_condition == Weather.Condition.CLEAR and not weather._requesting,
		"an expired offline forecast returns to the normal view")
	weather.set_visible_window(false)
	weather.set_local_contact("support@example.org")
	weather.set_local_contact("example.org\r\nHeader: extra")
	_check(weather._contact() == "support@example.org" and not weather._requesting,
		"the local contact is usable without rebuilding and rejects invalid header data")
	var panel := WeatherPanel.new()
	panel.current_mode = Weather.Mode.LOCAL
	panel.live_available = true
	root.add_child(panel)
	panel._finish_location(WeatherPanel.LOCATION_DENIED)
	_check(not panel.chosen, "denying system location does not select a forecast region")
	panel._city_query.text = "里约热内卢"
	panel._search_cities()
	_check(panel._city_results.item_count > 1 and not panel.chosen,
		"city search presents a choice before changing the forecast region")
	panel._choose_city_result(1)
	_check(not panel.chosen and not panel._apply_button.disabled, "choosing a result stages it until Apply")
	panel._apply_selection()
	_check(panel.chosen and panel.city.contains("Brazil") and panel.point.x < 0.0,
		"selecting a search result sets the city and its forecast coordinates")
	panel.chosen = false
	panel._set_source(WeatherPanel.Source.LOCATION)
	var encoded := (357 + 900) * WeatherPanel.LOCATION_GRID_WIDTH + (-1397 + 1800)
	panel._finish_location(encoded)
	_check(not panel.chosen and not panel._apply_button.disabled, "a location fix is staged until Apply")
	_check(not panel._location_settings.visible and panel._location_status.text.contains("应用"),
		"a successful fix asks the user to save the location instead of enabling access")
	panel._apply_selection()
	_check(panel.chosen and panel.point.is_equal_approx(Vector2(35.7, -139.7)),
		"automatic location decodes the approximate coordinates from the native bridge")
	var reopened := WeatherPanel.new()
	reopened.current_mode = Weather.Mode.LOCAL
	reopened.live_available = true
	reopened.city = panel.city
	reopened.point = panel.point
	reopened.chosen = panel.chosen
	root.add_child(reopened)
	_check(reopened._source == WeatherPanel.Source.LOCATION and reopened._location_timer.is_stopped()
		and not reopened._location_settings.visible and reopened._location_status.text == "正在使用已保存的位置",
		"opening settings with saved coordinates neither asks for access nor requests a new fix")
	reopened.free()
	panel._set_candidate("")
	panel._finish_location(WeatherPanel.LOCATION_DENIED)
	_check(panel._apply_button.disabled and panel.point.is_equal_approx(Vector2(35.7, -139.7)),
		"denying a later request preserves the previously selected region")
	_check(panel._location_settings.visible == OS.has_feature("windows"), "only denial exposes the Windows settings action")
	_check(panel._location_status.text.contains("允许本应用获取当前位置"),
		"location denial explains how to allow current location access")
	panel._finish_location(encoded)
	panel._finish_location(WeatherPanel.LOCATION_NO_FIX)
	_check(panel._apply_button.disabled and panel._location_status.text.contains("手动选择城市") and
		panel.point.is_equal_approx(Vector2(35.7, -139.7)), "a failed request discards stale candidates only")
	var chosen_point := panel.point
	var chosen_city := panel.city
	var changes: Array[Vector2] = []
	panel.configuration_changed.connect(
		func(_mode: int, _demo: int, _city: String, point: Vector2, _chosen: bool) -> void:
			changes.append(point))
	panel.display_status("")
	panel._start_location()
	_check(panel._locate.disabled and panel._location_timer.is_stopped() and not panel._location_status.text.is_empty(),
		"unavailable automatic location provides feedback without starting a request")
	panel._finish_location(null)
	panel._finish_location(0.0)
	panel._finish_location(WeatherPanel.LOCATION_MAX_RESULT + 1)
	_check(changes.is_empty() and panel.city == chosen_city and panel.point == chosen_point and panel.chosen,
		"unavailable or invalid location never publishes a replacement for the saved region")
	panel._finish_location(0)
	panel._apply_selection()
	_check(changes == [Vector2(-90, -180)] and panel.point == Vector2(-90, -180),
		"the integer zero is still a valid encoded coordinate")
	panel.configuration_changed.connect(weather.configure)
	panel._mode_selected(Weather.Mode.DEMO)
	panel._mode_selected(Weather.Mode.LOCAL)
	_check(weather.mode == Weather.Mode.LOCAL and weather.coordinates == panel.point and weather.has_city,
		"switching back to local weather immediately reuses the saved location")
	var room := Room.new()
	root.add_child(room)
	room._compose_backdrop(Room.FULL_BACKDROP)
	_check(room._window_masks.has(Room.FULL_BACKDROP), "clear apartment glass has a fireworks mask")
	room._fireworks._start(42)
	room.set_weather(Weather.Condition.SNOW)
	_check(not room._fireworks.active(), "snow immediately ends an active fireworks show")
	var preview := WeatherPanel.new()
	root.add_child(preview)
	preview.configuration_changed.connect(weather.configure)
	weather.changed.connect(func(condition: int, caption: String) -> void:
		room.set_weather(condition)
		preview.display_status(caption))
	preview._mode_selected(Weather.Mode.DEMO)
	var center_glass := Vector2i(206, 29) * Room.BACKDROP_DENSITY
	var glass_colors := {}
	for condition: int in Weather.MENU_ORDER:
		preview._demo_selected(preview._demo.get_item_index(condition))
		var backdrop := room._compose_backdrop(Room.FULL_BACKDROP)
		var color := backdrop.get_pixelv(center_glass)
		_check(room.window_condition == condition and preview._status.text.ends_with(Weather.LABELS[condition]),
			"selecting the preview sends the expected condition to the window")
		_check(not glass_colors.has(color), "preview %d has a distinct first render in the glass" % condition)
		glass_colors[color] = true
	room.set_weather(Weather.Condition.CLEAR)
	var clear := room._compose_backdrop(Room.FULL_BACKDROP)
	room.set_weather(Weather.Condition.SNOW)
	var snow := room._compose_backdrop(Room.FULL_BACKDROP)
	var sample := Vector2i(194, 29) * Room.BACKDROP_DENSITY
	_check(clear.get_pixelv(sample) != snow.get_pixelv(sample), "weather changes the visible glass")
	_check(snow.get_pixel(0, 0).a == 0.0, "weather preserves the transparent desktop")
	var mask: Image = room._window_masks[Room.FULL_BACKDROP]
	_check(mask.get_pixel(18, 34).r > 0.5, "precipitation can reach the bottom of the large pane")
	_check(mask.get_pixel(39, 24).r < 0.5, "the mullion blocks precipitation")
	_check(mask.get_pixel(64, 34).r < 0.5, "the television blocks precipitation")
	var clear_runs := PackedVector2Array()
	var opening := Image.create_empty(10, 6, false, Image.FORMAT_L8)
	opening.fill_rect(Rect2i(1, 0, 3, 6), Color.WHITE)
	opening.fill_rect(Rect2i(6, 0, 3, 6), Color.WHITE)
	Rain._append_clipped(clear_runs, opening, Vector2(0, 1.5), Vector2(9.5, 5), Vector2.ZERO)
	_check(clear_runs.size() == 4 and clear_runs[1].x < 4.0 and clear_runs[2].x >= 6.0,
		"one long rain streak is split at a mullion")
	var far := Rain.points(Room.ROOM_WINDOW.size, mask, 3.25, 0, 1.0, false, false)
	var near := Rain.points(Room.ROOM_WINDOW.size, mask, 3.25, 2, 1.0, false, false)
	var later := Rain.points(Room.ROOM_WINDOW.size, mask, 3.36, 0, 1.0, false, false)
	_check(far[1].size() > near[1].size() and not near[1].is_empty(),
		"rain contains dense distance streaks and sparse foreground streaks")
	_check(later[1] != far[1] and far[1][0].x > far[1][1].x and far[1][0].y < far[1][1].y,
		"streaks move on a continuous clock and fall downwind")
	_check_rain_levels(mask)
	room.set_weather(Weather.Condition.HEAVY_RAIN)
	room.set_active(true)
	room._process(4.25)
	_check(room.is_processing() and room._weather_seconds > 4.0, "rain time advances without wrapping with the beat")
	room.set_active(false)
	_check(not room.is_processing(), "weather animation pauses with the overlay")
	_check_curtain_mask(room)
	_check_slow_weather(room)
	await _check_weather_audio(room)
	for failure in failures:
		push_error(failure)
	print("Window weather: ", "PASS" if failures.is_empty() else "FAIL")
	quit(0 if failures.is_empty() else 1)


func _check_fireworks() -> void:
	var counts := {}
	for day in range(1, 29):
		var date := "2026-12-%02d" % day
		var slots := Fireworks.slots_for(date)
		counts[slots.size()] = true
		_check(slots[0] >= Fireworks.START and slots[-1] < Fireworks.END,
			"fireworks are scheduled only from 20:00 to midnight")
		if slots.size() == 2:
			_check(slots[1] - slots[0] >= 55 * 60, "two shows have at least 55 minutes between them")
		_check(slots == Fireworks.slots_for(date), "relaunching preserves the night's schedule")
	_check(counts.size() == 2 and counts.has(1) and counts.has(2), "nights vary between one and two shows")
	for condition in Weather.MENU_ORDER:
		var eligible: bool = condition in [Weather.Condition.CLEAR, Weather.Condition.PARTLY_CLOUDY,
			Weather.Condition.CLOUDY, Weather.Condition.FOG]
		_check(Fireworks.weather_allows(condition) == eligible, "only weather without precipitation allows fireworks")
	var date := "2026-12-09"
	var slot := Fireworks.slots_for(date)[0]
	var show := Fireworks.new()
	show.poll(date, slot - 1, true)
	show.poll(date, slot, false)
	show.poll(date, slot + 1, true)
	_check(not show.active(), "a show skipped for bad weather is not replayed later")
	show = Fireworks.new()
	show.poll(date, slot - 10, true)
	show.poll(date, slot + 1, true)
	_check(not show.active(), "a long gap does not replay a missed show")
	show = Fireworks.new()
	show.poll(date, slot - 1, true)
	show.poll(date, slot, true)
	show.advance(2.8)
	var mask := Image.create_empty(73, 52, false, Image.FORMAT_L8)
	mask.fill(Color.WHITE)
	var mullion := Rect2i(35, 0, 4, 52)
	mask.fill_rect(mullion, Color.BLACK)
	var frame := show.render(mask)
	_check(not frame.is_invisible() and frame.get_region(mullion).is_invisible(),
		"the burst is visible but never paints over a window divider")
	show.advance(54.2)
	_check(show.active() and not show.render(mask).is_invisible(), "the finale is still visible at 57 seconds")
	show.advance(Fireworks.DURATION)
	show.poll(date, slot - 1, true)
	show.poll(date, slot, true)
	_check(not show.active(), "rewinding the clock cannot replay a show already passed")


func _check_office_fireworks() -> void:
	var show := Fireworks.new()
	show._start(42)
	var first_boom := show._shells[0].launch + show._shells[0].rise + Fireworks.SOUND_TRAVEL_TIME
	_check(not show.advance(first_boom - 0.01, true) and show.advance(0.02, true) and not show.advance(0.01, true),
		"the distant boom plays once, just after the visual burst")
	show.advance(0.8)
	for pane_count in [3, 5]:
		var mask := Image.create_empty(pane_count * 38, 34, false, Image.FORMAT_L8)
		mask.fill(Color.WHITE)
		for pane in range(1, pane_count):
			mask.fill_rect(Rect2i(pane * 38 - 1, 0, 3, 34), Color.BLACK)
		var display := show.render(mask, 1.0, pane_count)
		_check(not display.get_region(Rect2i(0, 0, 38, 34)).is_invisible() and (
			not display.get_region(Rect2i((pane_count - 1) * 38, 0, 38, 34)).is_invisible()),
			"office opening bursts light up opposite window panes in both layouts")
		_check(display.get_region(Rect2i(37, 0, 3, 34)).is_invisible(), "office sparks respect the mullion")


func _check_fireworks_viewing() -> void:
	var room := Room.new()
	root.add_child(room)
	for style in [Room.Themes.Style.APARTMENT, Room.Themes.Style.OFFICE]:
		room.set_theme(style)
		room.show_layout(Room.Layout.ROOM, Room.Companion.CAT, Room.Activity.WORK, Room.Apartment.Pose.DEFAULT, true)
		var office_scene: bool = style == Room.Themes.Style.OFFICE
		var desk := room.route.position
		var window := Room.OfficeArt.WINDOW_BREAK if office_scene else Room.Apartment.WINDOW_STAND
		if office_scene:
			_seed_coworker_invitation(room)
		room._fireworks._start(42)
		room._start_fireworks_viewing()
		room._process(6.0)
		_check(room.watching_fireworks and room.route.position == window and room.activity == Room.Activity.WORK,
			"residents reach their scene's window without replacing their previous action")
		if office_scene:
			_check_office_lookouts(room, Room.OfficeArt.SIZE)
		var screen_on := room.office.selected_screen_awake if office_scene else room._seated_display() == Room.Display.LAPTOP
		_check(screen_on and not room._at_typing_desk(), "the desk screen stays lit while its resident watches")
		room._fireworks.advance(25.0)
		room._process(0.02)
		_check(room.watching_fireworks and room.route.position == window, "the resident is still watching after 30 seconds")
		room._fireworks.advance(28.97)
		room._process(0.02)
		_check(not room.watching_fireworks and room.route.goal == desk and room._fireworks_keep_screen,
			"after one minute the resident starts back toward the same desk")
		if office_scene:
			_check(room.office.coworker.route.goal == Room.OfficeArt.seat_for(1 - room.resident.character),
				"the coworker returns to their own desk when the show ends")
		room._process(6.0)
		_check(room.route.position == desk and room._at_typing_desk() and not room._fireworks_keep_screen,
			"the resident returns to work and normal monitor control takes over")
	room.show_layout(Room.Layout.STRIP, Room.Companion.CAT, Room.Activity.WORK, Room.Apartment.Pose.DEFAULT, true)
	_seed_coworker_invitation(room)
	room._fireworks._start(42)
	room._start_fireworks_viewing()
	room._process(6.0)
	_check_office_lookouts(room, Vector2(Room.OfficeArt.COMPACT_CANVAS_SIZE))
	room.set_theme(Room.Themes.Style.APARTMENT)
	room.show_layout(Room.Layout.STRIP, Room.Companion.CAT, Room.Activity.WORK, Room.Apartment.Pose.DEFAULT, true)
	room._fireworks._start(42)
	room._start_fireworks_viewing()
	_check(room.has_window() and room.apartment_view() == Room.LOUNGE_VIEW,
		"mini mode shows its window crop while the resident watches")
	room.set_active(true)
	room._fireworks.advance(18.0)
	room.show_layout(Room.Layout.ROOM, Room.Companion.CAT, Room.Activity.WORK)
	_check(room.watching_fireworks and room.route.goal == Room.Apartment.WINDOW_STAND
		and room._fireworks._elapsed == 18.0, "switching layouts preserves playback and sends the resident to the visible lookout")
	room.set_weather(Weather.Condition.HEAVY_RAIN)
	_check(not room.watching_fireworks and not room._fireworks.active() and room.route.goal == Room.Apartment.DESK_SEAT,
		"rain cancels the show and restores the previous action in the new layout")
	room.free()


func _seed_coworker_invitation(room: Room) -> void:
	var random := room.office.coworker.random
	var previous := random.state
	while random.randf() >= Room.OfficeArt.COWORKER_FIREWORKS_CHANCE:
		previous = random.state
	random.state = previous


func _check_office_lookouts(room: Room, canvas_size: Vector2) -> void:
	var office := Room.OfficeArt
	var coworker := room.office.coworker
	_check(coworker.route.position == office.COWORKER_FIREWORKS_SPOT and not coworker.route.is_moving()
		and coworker.action == office.Coworker.Action.FIREWORKS, "the invited coworker stops at the clear viewing position")
	var view := office._view(canvas_size, Room.Activity.IDLE)
	var bounds: Array[Rect2] = []
	for character in office.STANDING.size():
		var anchor := room.route.position if character == room.resident.character else coworker.route.position
		var pose: Rect2 = office.STANDING[character]
		var size := pose.size * (office.STAND_HEIGHT / pose.size.y)
		var silhouette := Rect2(anchor - size * Vector2(0.5, 1.0), size)
		bounds.append(silhouette)
		_check(view.encloses(silhouette) and silhouette.position.x >= office.WINDOW_FLOOR.position.x
			and silhouette.end.x <= office.CABINET_PLANT.position.x, "both standing sprites fit in the open window area")
	_check(not bounds[0].intersects(bounds[1]), "the two standing sprites have separate silhouettes")


func _check_weather_audio(room: Room) -> void:
	room.show_layout(Room.Layout.ROOM, Room.Companion.CAT, Room.Activity.WORK)
	room.set_active(true)
	room.set_action_sounds(true)
	room.set_weather(Weather.Condition.CLEAR)
	room._fireworks._start(42)
	room._start_fireworks_viewing()
	var first_boom := room._fireworks._shells[0].launch + room._fireworks._shells[0].rise + Fireworks.SOUND_TRAVEL_TIME
	room._fireworks.advance(first_boom - 0.01)
	room._process(0.02)
	_check(room._fireworks_voice.playing and room._fireworks_voice.volume_db < room._thunder_voice.volume_db,
		"both scenes use a quiet distant burst player")
	var weather_level := room.sound_level(Room.SoundChannel.WEATHER)
	room.set_sound_level(Room.SoundChannel.WEATHER, 0)
	_check(not room._fireworks_voice.playing and room._fireworks.active(), "weather mute silences only the fireworks audio")
	room.set_sound_level(Room.SoundChannel.WEATHER, weather_level)
	var previous: AudioStream
	for condition in [Weather.Condition.LIGHT_RAIN, Weather.Condition.MODERATE_RAIN, Weather.Condition.HEAVY_RAIN]:
		room.set_weather(condition)
		var stream: AudioStreamWAV = room._rain_voice.stream
		_check(room._rain_voice.playing and stream != previous
			and stream.loop_mode == AudioStreamWAV.LOOP_FORWARD and stream.loop_end > 0,
			"each rain intensity plays a distinct continuous recording")
		previous = stream
		await create_timer(0.06).timeout
	room.set_weather(Weather.Condition.THUNDER)
	room._weather_seconds = Clouds.FIRST_FLASH_SECONDS - 0.05
	room._process(0.10)
	_check(room._rain_voice.playing and room._thunder_voice.playing
		and Clouds.flashing(Weather.Condition.THUNDER, room._weather_seconds),
		"the first flash plays clearly over the rain about two seconds after choosing thunder")
	var storm: AudioStream = room._rain_voice.stream
	room.set_sound_level(Room.SoundChannel.WEATHER, 35)
	_check(room._rain_voice.playing and room._rain_voice.stream == storm
		and is_equal_approx(room._rain_voice.volume_db, -9.0 + linear_to_db(0.7) + linear_to_db(0.35))
		and is_equal_approx(room._thunder_voice.volume_db, -5.0 + linear_to_db(0.35)),
		"the weather slider adjusts the running rain loop and thunder without replacing the loop")
	room.set_sound_level(Room.SoundChannel.WEATHER, 0)
	_check(room._rain_voice.stream == null and not room._thunder_voice.playing
		and room.window_condition == Weather.Condition.THUNDER,
		"zero weather volume silences rain and thunder without changing the weather")
	room.set_sound_level(Room.SoundChannel.WEATHER, 100)
	_check(room._rain_voice.playing, "raising weather volume resumes the current ambience")
	await create_timer(0.06).timeout
	room.set_weather(Weather.Condition.CLEAR)
	_check(room._rain_voice.stream == null and not room._thunder_voice.playing,
		"clear weather stops both sounds and releases the rain recording")
	room.set_weather(Weather.Condition.SNOW)
	await create_timer(0.40).timeout
	_check(room._rain_level == Room.SNOW_AMBIENCE and room._rain_voice.playing
		and is_equal_approx(room._rain_voice.volume_db, -13.0 + linear_to_db(0.7)),
		"snow plays a separate wind loop at reduced background gain")
	room.set_weather(Weather.Condition.LIGHT_RAIN)
	await create_timer(0.06).timeout
	room.show_layout(Room.Layout.DUO, Room.Companion.CAT, Room.Activity.WORK)
	_check(not room._rain_voice.playing, "a layout without a window stays quiet")
	room.show_layout(Room.Layout.ROOM, Room.Companion.CAT, Room.Activity.WORK)
	await create_timer(0.06).timeout
	room.set_active(false)
	_check(room._rain_voice.stream == null and not room._rain_voice.playing,
		"hiding the room releases the weather audio")
	room.set_active(true)
	_check(room._rain_voice.playing, "showing the room reloads and resumes weather audio")
	room.set_action_sounds(false)
	_check(not room._rain_voice.playing, "the room audio switch mutes weather immediately")
	room.set_active(false)
	await create_timer(0.06).timeout


func _check_rain_levels(mask: Image) -> void:
	var size := Room.ROOM_WINDOW.size
	var light := Rain.level_of(Weather.Condition.LIGHT_RAIN)
	var moderate := Rain.level_of(Weather.Condition.MODERATE_RAIN)
	var heavy := Rain.level_of(Weather.Condition.HEAVY_RAIN)
	_check(light == Rain.Level.LIGHT and moderate == Rain.Level.MODERATE and heavy == Rain.Level.HEAVY
		and Rain.level_of(Weather.Condition.THUNDER) == Rain.Level.HEAVY
		and Rain.level_of(Weather.Condition.SLEET) == Rain.Level.HEAVY, "conditions map to rain levels")
	var open := Image.create_empty(size.x, size.y, false, Image.FORMAT_L8)
	open.fill(Color.WHITE)
	for layer in Rain.LAYERS.size():
		var counts := []
		for level in [light, moderate, heavy]:
			var streaks := Rain.points(size, open, 3.25, layer, 1.0, false, false, Vector2.ZERO, level)
			counts.append(streaks[0].size() + streaks[1].size())
		_check(counts[0] < counts[1] and counts[1] < counts[2],
			"layer %d gets denser from light to heavy rain" % layer)
	var default_streaks := Rain.points(size, mask, 3.25, 0, 1.0, false, false)
	var cached := Rain._layers[0]
	var heavy_streaks := Rain.points(size, mask, 3.25, 0, 1.0, false, false, Vector2.ZERO, heavy)
	_check(default_streaks == heavy_streaks, "heavy rain keeps the original streaks")
	_check(cached == Rain._layers[0], "same rain profile reuses the initial trajectories")
	var light_streaks := Rain.points(size, mask, 3.25, 2, 1.0, false, false, Vector2.ZERO, light)
	var storm_streaks := Rain.points(size, mask, 3.25, 2, 1.0, true, false, Vector2.ZERO, heavy)
	_check(not light_streaks[1].is_empty() and light_streaks[1][0].x > light_streaks[1][1].x
		and light_streaks[1][0].y < light_streaks[1][1].y,
		"light rain still falls downwind through the same masked streaks")
	_check(Rain.haze(Weather.Condition.LIGHT_RAIN) < Rain.haze(Weather.Condition.MODERATE_RAIN)
		and Rain.haze(Weather.Condition.MODERATE_RAIN) < Rain.haze(Weather.Condition.HEAVY_RAIN)
		and storm_streaks[1].size() > light_streaks[1].size(), "lighter rain dims the sky less")


func _check_curtain_mask(room: Room) -> void:
	room.set_character(Room.ResidentArt.Character.GIRL)
	room.set_weather(Weather.Condition.HEAVY_RAIN)
	room._compose_backdrop(Room.FULL_BACKDROP)
	var mask: Image = room._window_masks[Room.FULL_BACKDROP]
	_check(mask.get_pixel(30, 15).r > 0.5 and mask.get_pixel(48, 15).r > 0.5,
		"rain shows inside both exposed curtain window panes")
	_check(mask.get_pixel(12, 15).r < 0.5 and mask.get_pixel(40, 15).r < 0.5,
		"the tied curtain and center mullion occlude rain")
	room.set_character(Room.ResidentArt.Character.BOY)


func _check_slow_weather(room: Room) -> void:
	for condition in [Weather.Condition.PARTLY_CLOUDY, Weather.Condition.CLOUDY, Weather.Condition.SNOW]:
		room.set_weather(condition)
		room.set_active(true)
		_check(not room.is_processing(), "slow weather %d follows the clock instead of every frame" % condition)
		room._weather_stamp = Time.get_ticks_msec() - 125
		var before: float = room._weather_seconds
		room._tick()
		_check(room._weather_seconds > before and room._weather_seconds < before + 1.0,
			"clock tick advances slow weather %d by elapsed time" % condition)
		room.set_active(false)
	room.set_weather(Weather.Condition.CLOUDY)
	room.set_active(true)
	room._weather_stamp = Time.get_ticks_msec() - 60000
	var paused: float = room._weather_seconds
	room._tick()
	_check(room._weather_seconds - paused <= 1.0, "a stalled clock does not teleport the clouds")
	room.set_active(false)
	room.set_weather(Weather.Condition.CLEAR)

	var frame := Room.ROOM_WINDOW
	var mask := Image.create_empty(frame.size.x, frame.size.y, false, Image.FORMAT_L8)
	mask.fill_rect(Rect2i(0, 0, 30, frame.size.y), Color.WHITE)
	var layer := Clouds.new()
	layer.refresh(frame, mask, Weather.Condition.CLOUDY, 10.0)
	_check(layer.rebuilds == 1 and layer._texture != null, "cloud layer bakes into one texture")
	layer.refresh(frame, mask, Weather.Condition.CLOUDY, 10.05)
	_check(layer.rebuilds == 1, "sub-quarter-pixel drift reuses the baked clouds")
	layer.refresh(frame, mask, Weather.Condition.CLOUDY, 12.0)
	_check(layer.rebuilds == 2, "visible drift rebuilds the clouds")
	var covered := false
	for y in frame.size.y:
		for x in frame.size.x:
			var alpha := layer._image.get_pixel(x, y).a
			covered = covered or (x < 30 and alpha > 0.05)
			if x >= 30 and alpha > 0.0:
				_check(false, "clouds respect the window mask at %d,%d" % [x, y])
				return
	_check(covered, "clouds appear inside the open glass")
	_check(not layer.refresh(frame, mask, Weather.Condition.CLEAR, 12.0), "clear skies draw no clouds")
	var peak := Clouds.FIRST_FLASH_SECONDS + 0.05
	_check(Clouds.flash_strength(peak) > 0.7 and Clouds.flash_strength(peak + 0.17) < 0.4
		and is_zero_approx(Clouds.flash_strength(peak + 0.5)), "lightning fades to darkness")
	var opening := Image.create_empty(193, 34, false, Image.FORMAT_L8)
	opening.fill(Color.WHITE)
	opening.fill_rect(Rect2i(54, 0, 2, 34), Color.BLACK)
	var bolt := Clouds._lightning(opening, 0)
	var bounds := bolt.get_used_rect()
	_check(bounds.size.x < 40 * Clouds.STRIKE_SCALE and bounds.size.y > 14 * Clouds.STRIKE_SCALE, "lightning is local and descends into the window")
	_check(not bolt.get_region(Rect2i(Vector2i(54, 0) * Clouds.STRIKE_SCALE, Vector2i(2, 34) * Clouds.STRIKE_SCALE)).get_used_rect().has_area(), "lightning respects mullions")
	_check(Clouds._lightning(opening, 1).get_used_rect().position.x > bounds.end.x, "next strike moves")
