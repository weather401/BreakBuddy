extends SceneTree
## Isolated UI flows. Native window placement and focus still require a desktop run.
const Desktop := preload("res://scenes/desktop.tscn")
const Sidebar := preload("res://scripts/settings_sidebar.gd")
var failed := false


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	if not condition:
		failed = true
		push_error(label)


func _activate(window: Window, button: Button) -> void:
	button.grab_focus()
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_SPACE
		key.pressed = down
		window.push_input(key)


func _run() -> void:
	if not "--preview" in OS.get_cmdline_user_args():
		quit(1)
		return
	var d = Desktop.instantiate()
	root.add_child(d)
	d._set_action_sounds(false)
	d._set_statistics(false)
	d.active_usable = Rect2i(-1440, 40, 1440, 1140)
	d.active_density = 2.0
	d._welcome_pending = true
	d._apply_visibility()
	d._recover_desktop()
	_check(not d.room.visible and not d.effective_visible and d.settings == null,
		"welcome blocks desktop recovery and scene interaction")
	d._set_room_theme(d.Themes.Style.APARTMENT)
	d._set_size_percent(125)
	d._apply_visibility()
	_check(not d.room.visible and not d.effective_visible, "welcome edits keep scene hidden")
	d._finish_welcome()
	_check(d.room.visible and d.effective_visible
		and d.window_anchor == d.Geometry.ANCHOR_FREE and d._size_percent() == 125,
		"completion reveals selected scene with free placement")
	d._set_room_theme(d.Themes.Style.OFFICE)
	d._set_size_percent(100)
	d._show_settings()
	await process_frame
	_check(d.settings.size == Vector2i(1440, 1068), "short 2x screen reserves the title bar")
	var calls := d.settings.find_child("PetFrequency", true, false) as OptionButton
	_check(calls != null and calls.item_count == 4 and calls.selected == 2, "four pet call options default to normal")
	if calls != null:
		for index in [0, 1, 3, 2]:
			calls.select(index)
			calls.item_selected.emit(index)
			_check(d.room.pet_frequency == index and not d.action_sounds, "frequency changes without unmuting")
	for locale in ["en", "zh_CN"]:
		d._apply_system_language(locale)
		for mode in [1, 2]:
			d._set_settings_appearance(mode)
			for page in Sidebar.TITLES.size():
				_activate(d.settings, d._sidebar.buttons[page])
				await process_frame
				await process_frame
				_check(d.settings_tabs.current_tab == page and d._sidebar.buttons[page].button_pressed,
					"space opens the selected sidebar page")
				_check(d.settings_surface.get_combined_minimum_size().x <= d.settings.content_scale_size.x,
					"no horizontal clipping on compact screen %s %d" % [locale, page])
	_activate(d.settings, d._sidebar.buttons[Sidebar.Page.ABOUT])
	var about: Control = d.settings_tabs.get_current_tab_control()
	var actions := about.find_children("*", "Button", true, false)
	_check(actions.size() == 1 and actions[0].text == "检查更新" and
		actions[0].pressed.is_connected(d._select_menu.bind(d.Action.CHECK_UPDATES)),
		"the only About action uses the existing update command")
	d._navigate_settings(Sidebar.Page.APPEARANCE)
	_check(d.theme_choices.buttons[1].button_pressed and not d.companion_choices.is_visible_in_tree(),
		"initial settings show office")
	_activate(d.settings, d.theme_choices.buttons[0])
	for option in d.companion_choices.buttons:
		_check(option.icon != null and option.icon.get_size() == d.companion_choices.buttons[0].icon.get_size(),
			"all pet cards reserve the same icon space above the caption")
	_activate(d.settings, d.companion_choices.buttons[d.Companion.NONE])
	_check(d.companion == d.Companion.NONE and d.overview_panel._scene.texture.atlas.resource_path.ends_with("3.png"),
		"no pets selects the matching room preview")
	_activate(d.settings, d.companion_choices.buttons[2])
	_activate(d.settings, d.character_choices.buttons[1])
	_activate(d.settings, d.theme_choices.buttons[1])
	_check(d.theme == 1 and not d.companion_choices.is_visible_in_tree(), "office hides the pet selector")
	_activate(d.settings, d.theme_choices.buttons[0])
	_check(d.companion_choices.is_visible_in_tree() and d.companion == 2 and d.character == 1,
		"returning home retains the selected character and both pets")
	_activate(d.settings, d.layout_choices.buttons[1])
	_activate(d.settings, d.theme_choices.buttons[1])
	_check(d._size_readout.text == "130%" and d._size_reset.disabled, "office mini default")
	d._size_slider.value = 85
	_activate(d.settings, d.theme_choices.buttons[0])
	_check(d._size_slider.min_value == 100 and d._size_slider.value == 150
		and d._size_readout.text == "150%" and d._size_range.text == "100%–150%",
		"mini apartment shows its effective size and range")
	_check(d._set_size_percent(70) and d._size_percent() == 100,
		"drag and reset respect the apartment minimum")
	_activate(d.settings, d.theme_choices.buttons[1])
	_check(d._size_slider.value == 85 and d._size_range.text == "70%–150%",
		"switching themes preserves smaller office sizes")
	_activate(d.settings, d._size_reset)
	_check(d._size_readout.text == "130%", "reset mini office")
	_activate(d.settings, d.theme_choices.buttons[0])
	d._size_slider.value = 129
	_check(d._size_percent() == 129 and d._size_readout.text == "129%", "fine adjustments within range")
	_activate(d.settings, d._size_reset)
	_check(d._size_readout.text == "150%", "reset mini apartment")
	d._set_size_percent(160)
	_check(d._size_percent() == 150, "mini apartment upper bound")
	_activate(d.settings, d.layout_choices.buttons[0])
	_check(d._size_slider.min_value == 70 and d._size_range.text == "70%–150%", "full range restored")
	for style in [1, 0]:
		_activate(d.settings, d.theme_choices.buttons[style])
		d._size_slider.value = 120
		_activate(d.settings, d._size_reset)
		_check(d._size_readout.text == "100%", "full size reset for both scenes")
	for period in range(1, 6):
		_activate(d.settings, d._lighting_choices.buttons[period])
		var image: AtlasTexture = d.overview_panel._scene.texture
		_check(d.room.period == period - 1 and image.region.position.x == (period - 1) * image.region.size.x,
			"period and preview agree")
	var tree_toggle: CheckButton = d.settings_tabs.get_current_tab_control().find_children("*", "CheckButton", true, false)[0]
	tree_toggle.button_pressed = false
	_check(d.overview_panel._scene.texture.region.position.y == 0, "undecorated preview")
	tree_toggle.button_pressed = true
	var schedule: OptionButton = d.settings_tabs.get_current_tab_control().find_children("*", "OptionButton", true, false)[0]
	schedule.item_selected.emit(1)
	_check(d.overview_panel._scene.texture.region.position.y > 0, "decorated preview")
	d._select_menu(d.Action.LOCK_POSITION)
	_check(d._lock_toggle.button_pressed, "right-click lock updates settings")
	d._lock_toggle.button_pressed = false
	await process_frame
	_check(not d.position_locked and not d.desktop_menu.is_item_checked(d.desktop_menu.get_item_index(d.Action.LOCK_POSITION)),
		"unlock updates menu")
	d._navigate_settings(Sidebar.Page.ADVANCED)
	d._advanced_sections.current_tab = 1
	d._navigate_settings(Sidebar.Page.ADVANCED)
	_check(d._advanced_sections.current_tab == 0, "sidebar returns to advanced index")
	d._close_settings()
	d._sync_settings()
	_check(d.overview_panel._scene.texture == null and d.theme_choices.buttons[0].icon == null
		and d.theme_choices.buttons[1].icon == null, "hidden settings release scene sheets")
	d._show_settings()
	_check(d.overview_panel._scene.texture != null, "reopening settings restores the preview")
	d._close_settings()
	var room = d.room
	room.set_active(true)
	room.show_layout(0, 2, 0, 0, true)
	room.welcome_greeting()
	_check(room._pet_caller != null, "an available pet comes over on first launch")
	d._set_room_theme(1)
	room.show_layout(0, 2, 0, 0, true)
	room.welcome_greeting()
	_check(room.office.greeting_remaining > 0.0, "office colleague greets on first launch")
	_check(not d.history.enabled and not d.action_sounds, "greetings preserve privacy and mute settings")
	room.set_active(false)
	print("Settings navigation: ", "FAIL" if failed else "PASS")
	quit(int(failed))
