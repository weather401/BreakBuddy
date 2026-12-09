extends Node2D
## Composes the room and animates its resident and companions on separate paths.

signal window_visibility_changed
signal fireworks_viewing_changed(watching: bool)

const Activity := preload("res://scripts/activity_tracker.gd").Activity
const NativeActivity := preload("res://scripts/activity_tracker.gd").NATIVE_CLASS
const Route := preload("res://scripts/room_route.gd")
const PetArt := preload("res://scripts/pet_art.gd")
const Atmosphere := preload("res://scripts/room_atmosphere.gd")
const Lighting := preload("res://scripts/room_lighting.gd")
const Themes := preload("res://scripts/room_theme.gd")
const FurnishingArt := preload("res://scripts/furnishing_art.gd")
const FootContact := preload("res://scripts/foot_contact.gd")
const ResidentArt := preload("res://scripts/resident_art.gd")
const Apartment := preload("res://scripts/apartment_art.gd")
const ApartmentClock := preload("res://scripts/apartment_clock.gd")
const ApartmentWater := preload("res://scripts/apartment_water.gd")
const EMPTY_WINDOW_POSES := [
	preload("res://art/resident/boy/window_idle_empty.png"),
	preload("res://art/resident/girl/window_idle_empty.png"),
]
const ApartmentPet := preload("res://scripts/apartment_pet.gd")
const ApartmentPetPlay := preload("res://scripts/apartment_pet_play.gd")
const OfficeArt := preload("res://scripts/office_art.gd")
const WindowScene := preload("res://scripts/window_scene.gd")
const WindowFireworks := preload("res://scripts/window_fireworks.gd")
const WindowClouds := preload("res://scripts/window_clouds.gd")
const WindowWeather := preload("res://scripts/window_weather.gd")
const WindowRain := preload("res://scripts/window_rain.gd")
const Conditions := WindowWeather.Condition
const DESK_DISPLAY_ART := preload("res://art/reference_01/code_display.png")
const EMPTY_CHAIR := preload("res://art/reference_01/chair.png")
const GAME_DISPLAY_ART := preload("res://art/reference_01/game_display.png")
const WORK_PROGRAMS := [DESK_DISPLAY_ART, preload("res://art/apartment/screen_planner.png"),
	preload("res://art/apartment/screen_editor.png")]
const GAME_PROGRAMS := [GAME_DISPLAY_ART, preload("res://art/apartment/screen_space.png"),
	preload("res://art/apartment/screen_forest.png")]
const GIRL_WORK_PROGRAMS := [preload("res://art/resident/girl/screen_illustration.png"),
	preload("res://art/resident/girl/screen_calendar.png"), preload("res://art/resident/girl/screen_audio.png")]
const GIRL_GAME_PROGRAMS := [preload("res://art/resident/girl/screen_garden.png"),
	preload("res://art/resident/girl/screen_blocks.png"), preload("res://art/resident/girl/screen_moon.png")]
const ScreenMap := preload("res://scripts/screen_projection.gd")
const Film := preload("res://scripts/television_film.gd")
const TelevisionGame := preload("res://scripts/television_game.gd")
const TV_ASPECT := 16.0 / 9.0
const MUSIC_NOTE := preload("res://art/reference_01/music_note.png")
const SLEEP_MARK := preload("res://art/reference_01/sleep_mark.png")
const DESK_AUDIO_LABELS := ["柔和", "清脆", "轻声"]
const KEY_VOLUME_DB := -6.0
const KEY_CLICK_INTERVAL_MS := 48
const MOUSE_VOLUME_DB := -7.0
const QUIET_DESK_REDUCTION_DB := 4.0
# One isolated key-down cut from SamsterBirdies' CC0 recording (Freesound 489424).
const KEY_SOUND := preload("res://art/audio/desk_soft_key_1.wav")
const MOUSE_SOUNDS := [
	preload("res://art/audio/desk_soft_mouse_1.wav"),
	preload("res://art/audio/desk_soft_mouse_2.wav"),
]
const MOUSE_SOUNDS_CRISP := [
	preload("res://art/audio/desk_recorded_mouse_1.wav"),
	preload("res://art/audio/desk_recorded_mouse_2.wav"),
]
const MOUSE_SOUNDS_QUIET := [
	preload("res://art/audio/desk_quiet_mouse_1.wav"),
	preload("res://art/audio/desk_quiet_mouse_2.wav"),
]
const RAIN_TRACKS := ["res://art/audio/rain_light.wav", "res://art/audio/rain_moderate.wav",
	"res://art/audio/rain_heavy.wav", "res://art/audio/snow_breeze.wav"]
const SNOW_AMBIENCE := 3
const WEATHER_BACKGROUND_GAIN := 0.70
const THUNDER_ROLL := preload("res://art/audio/thunder_roll.wav")
const FIREWORKS_VOLUME_DB := -23.0
const FIREWORKS_SOUNDS := [
	preload("res://art/audio/fireworks_distant_1.wav"),
	preload("res://art/audio/fireworks_distant_2.wav"),
	preload("res://art/audio/fireworks_distant_3.wav"),
]
const BOY_SOFT_SNORE := preload("res://art/audio/boy_soft_snore.wav")
const BOY_SNORE_CHANCE := 0.10
const CAT_MEOW := preload("res://art/audio/cat_meow.wav")
const CAT_MEW := preload("res://art/audio/cat_mew.wav")
# Glitchedtones, Freesound 372527 and 372528, CC0.
const DOG_BARK := preload("res://art/audio/dog_shih_tzu_06.mp3")
const DOG_YAP := preload("res://art/audio/dog_shih_tzu_05.mp3")
const SKY_ART := [&"sky_dawn", &"sky_day", &"sky_dusk", &"sky_night"]
const RAIN_SCENERY := [&"rain_dawn", &"rain_day", &"rain_dusk", &"rain_night"]
const SNOW_SCENERY := [&"snow_dawn", &"snow_day", &"snow_dusk", &"snow_night"]

const INK := Color("#30232b")
const WOOD := Color("#6f463e")
const GOLD := Color("#dfac73")
enum Layout { ROOM, STRIP, DUO }
enum Companion { CAT, DOG, BOTH }
enum SoundChannel { DESK, PET, WEATHER }
enum Display { OFF, LAPTOP, TELEVISION }
enum ScreenProgram { OFF, WORK, GAME, FILM }
enum SceneTouch { NONE, CAT, DOG, MUG, LEFT_LAMP, RIGHT_LAMP, FOOD_BOWL, WATER_BOWL, COWORKER, WINDOW }
var _scene_hover := SceneTouch.NONE
var _apartment_laptop_texture: Texture2D
const SCREEN_ROTATION_SECONDS := 28.0
const GREETING_SECONDS := 1.30
const DESK_SIP_SECONDS := 2.16
const WINDOW_LOOK_SECONDS := 3.0

const LAYOUT_TITLES := ["完整小屋", "迷你横条", "桌面小人"]
const COMPANION_TITLES := ["橘猫", "小土狗", "猫狗一起"]
const LAYOUT_SIZES := [Vector2i(280, 88), Vector2i(126, 49), Vector2i(85, 52)]
const FULL_SIZE: Vector2i = LAYOUT_SIZES[Layout.ROOM]
const COMPACT_SIZE: Vector2i = LAYOUT_SIZES[Layout.STRIP]
const FULL_BACKDROP := -1
const DUO_BACKDROP_START := 16
const BACKDROP_DENSITY := 2
const CHARACTER_FADE_OUT := 0.14
const CHARACTER_FADE_IN := 0.22
const ROOM_WINDOW := Rect2i(180, 16, 73, 52)
const STRIP_WINDOW := Rect2i(31, 3, 64, 39)
const DUO_WINDOW := Rect2i(6, 3, 65, 41)
const APARTMENT_DESKS := [Apartment.DESK, Rect2i(34, 23, 48, 22), Rect2i(4, 22, 50, 23)]
const APARTMENT_DESK_BOOKS := Rect2i(61, 58, 10, 5)
const APARTMENT_DESK_CUP := Rect2i(73, 57, 4, 6)
const APARTMENT_MOUSE := preload("res://art/apartment/desk_mouse.png")
const BOY_MOUSE := preload("res://art/resident/boy/orbit_mouse.png")
# Wrist centers and forearm pivots for the two seated mouse poses.
const BOY_MOUSE_HAND := Vector2(7.5, -18.1)
const GIRL_MOUSE_HAND := Vector2(7.0, -18.7)
const BOY_MOUSE_FOREARM := Vector2(2.0, -16.4)
const GIRL_MOUSE_FOREARM := Vector2(1.4, -16.75)
const MOUSE_GRIP := Vector2(0.5, 0.18)
const MOUSE_SIZE := Vector2(3.0, 2.9)
const MOUSE_PAD_SCALE := Vector2(1.65, 1.5)
const APARTMENT_MOUSE_PAD_SCALE := Vector2(1.38, 1.5)
## Foot distance between the resident and the pet they are petting, on the side the resident approaches from.
const PETTING_GAP := 21.0
const PETTING_MARGIN := 12.0
## A pet that comes looking for the resident stops this far away, a little beyond petting range.
const PET_SEEK_GAP := 30.0
const PET_SEEK_MIN := 35.0
const PET_SEEK_RANGE := 30.0
const PETTING_FRAMES := [
	preload("res://art/apartment/pets/boy_pet.png"),
	preload("res://art/apartment/pets/girl_pet.png"),
]
const APARTMENT_BOWLS := [
	preload("res://art/apartment/pets/food_bowl.png"),
	preload("res://art/apartment/pets/water_bowl.png"),
]
const PET_BED_LANDINGS := [Vector2(48, 67), Vector2(48, 70)]
const PET_NAP_SPOTS := [
	[Vector2(66, 84), Vector2(43, 67)],
	[Vector2(165, 86), Vector2(28, 70)],
]
const APARTMENT_DESK_LAMP := Rect2i(103, 48, 11, 13)
const APARTMENT_TVS := [Apartment.TELEVISION, Rect2i(86, 4, 33, 42), Rect2i(46, 10, 33, 39)]
const APARTMENT_FLOOR_Y := 76
const APARTMENT_FLOOR_HEIGHT := 12
const APARTMENT_FRAME_TOP := 4
const APARTMENT_FRAME_SIDE := 4
const APARTMENT_FRAME_SHOULDER := 16
const WALNUT_FRAME: Array[Color] = [Color("#493026"), Color("#936243"), Color("#694535")]
const CREAM_FRAME: Array[Color] = [Color("#896b54"), Color("#d7bb96"), Color("#fff1d5"),
	Color("#f5dfba"), Color("#e2c49d"), Color("#ad8b6c")]
const WALNUT_THRESHOLD: Array[Color] = [Color("#b07a51"), Color("#d39a66"),
	Color("#976444"), Color("#845438"), Color("#68432f"), Color("#432c23")]
const CREAM_THRESHOLD: Array[Color] = [Color("#c69b70"), Color("#ebc79a"),
	Color("#c99863"), Color("#ac7546"), Color("#98663e"), Color("#654631")]
const APARTMENT_TV_FEET := [Vector2(0.083, 0.794), Vector2(0.550, 0.992), Vector2(0.920, 0.945)]
const APARTMENT_SOFAS := [Apartment.SOFA, Rect2i(30, 12, 34, 34), Rect2i(6, 11, 35, 35)]
const COMPACT_BEDS := [Rect2(32, 9, 57, 37), Rect2(3, 11, 49, 36)]
const MINI_DESK_PLANT_WIDTH := 9
const MINI_TV_PLANT := Rect2i(113, 15, 9, 31)
const ROOM_DESK := Rect2i(57, 43, 59, 36)
# Coordinates are inset inside the blank screen on the workstation sprite.
const DESK_SCREEN := Rect2(0.154, 0.026, 0.37, 0.34)
const TV_SCREEN_TOP := [Vector2(0.208, 0.073), Vector2(0.726, 0.073)]
const TV_SCREEN_BOTTOM := [Vector2(0.208, 0.484), Vector2(0.726, 0.549)]

var layout := Layout.ROOM
var companion := Companion.CAT
var activity := 0
var work_music := false
var apartment_pose := Apartment.Pose.DEFAULT
var beat := 0
var clock := Timer.new()
var _wall_clock := ApartmentClock.new()
var _wall_clock_covered := false
var _atmosphere_timer := Timer.new()
var atmosphere_mode := Atmosphere.AUTO
var _local_hour := 12
var lights_on := false
var _desk_lamp_overrides: Array[int] = [-1, -1]
var _requested_meals: Array[ApartmentPet.Meal] = []
var _bowl_fill: Array[float] = [0.0, 0.0]
var _lamp_click := AudioStreamPlayer.new()
var theme := Themes.Style.APARTMENT
var wall_pack: IdleRoomWallPack
var period := Atmosphere.Period.NIGHT
var window_condition := Conditions.CLEAR
var _palette: Dictionary = Atmosphere.PALETTES[Atmosphere.Period.NIGHT]
var route := Route.new()
var apartment_cat := ApartmentPet.new(false)
var apartment_dog := ApartmentPet.new(true)
var apartment_pet_play := ApartmentPetPlay.new(apartment_cat, apartment_dog)
# The mini layouts share a short foreground lane. Each pet stays on its own side.
var mini_cat := ApartmentPet.new(false, [Vector2(12, 46), Vector2(38, 46), Vector2(22, 46)], _walk_mini_pet)
var mini_dog := ApartmentPet.new(true, [Vector2(87, 47), Vector2(108, 47), Vector2(76, 47)], _walk_mini_pet)
const PET_EDGE_PADDING := 12.0
const MINI_PET_EDGE_PADDING := 56.0
var _pet_visit: ApartmentPet
var _pet_caller: ApartmentPet
var _pet_visit_remaining := 0.0
var _keep_laptop_on_for_pet := false
var _idle_pet_seconds := 0.0
var _window_cup_seconds := 0.0
var _window_look_remaining := 0.0
var _apartment_carrying_cup := false
var desk_sip := -1.0
var _greeted_pet: ApartmentPet
var _pet_seek_seconds := 0.0
var _pet_seek_after := PET_SEEK_MIN + PET_SEEK_RANGE * 0.5
var _petting_target := Vector2.ZERO
var pet_art := PetArt.new()
var resident := ResidentArt.new()
var film := Film.new()
var office := OfficeArt.new()
var _action_sounds := false
var _sound_levels: Array[int] = [40, 40, 40]
var desk_audio_profile := 0
var _desk_input_timer := Timer.new()
var _keyboard_counter := Callable()
var _mouse_counter := Callable()
var _mouse_down_counter := Callable()
var _last_keyboard_count := -1
var _last_mouse_count := -1
var _last_mouse_down_count := -1
var _mouse_until := 0
var _key_until := 0
var _click_until := 0
var _desk_input_beat := 0
var _mouse_nudge := Vector2.ZERO
var _key_voice := AudioStreamPlayer.new()
var _click_voices: Array[AudioStreamPlayer] = []
var _output_keep := AudioStreamPlayer.new()
var _click_voice_index := 0
var _pending_keystrokes := 0
var _next_keystroke_at := 0
var _click_timbre := 0
var _pet_voice := AudioStreamPlayer.new()
var _pet_voice_base_db := -7.0
var _rain_voice := AudioStreamPlayer.new()
var _thunder_voice := AudioStreamPlayer.new()
var _fireworks_voice := AudioStreamPlayer.new()
var _snore_voice := AudioStreamPlayer.new()
var _snore_wait := -1.0
var _rain_level := -1
var _rain_fade: Tween
var _pet_voice_wait := 8.0
var _pet_call_variants := [0, 0]
var _pet_call_index := 0
var _pet_call_dog := false
var _input_polling := false
var _screen_meshes: Dictionary = {}
var _screen_program := ScreenProgram.OFF
var _screen_seconds := 0.0
var _screen_choices := [-1, -1, -1, -1]
var _furnishings := FurnishingArt.new()
var _laid_out := false
var _active := false
var _background_pixels: Image
var _window_pixels: Image
var _window_masks: Dictionary[int, Image] = {}
var _weather_seconds := 0.0
var _fireworks := WindowFireworks.new()
var _fireworks_poll_at := 0
var watching_fireworks := false
var _fireworks_keep_screen := false
var _weather_stamp := 0
var _clouds: Dictionary[int, WindowClouds] = {}
var _backdrops: Dictionary[int, ImageTexture] = {}
var _character_transition: Tween
var _character_target := ResidentArt.Character.BOY


func _ready() -> void:
	_lamp_click.stream = preload("res://art/audio/mouse_click_soft.wav")
	_lamp_click.volume_db = -20.0
	add_child(_lamp_click)
	_pet_voice.volume_db = _pet_voice_base_db
	add_child(_pet_voice)
	add_child(_rain_voice)
	_thunder_voice.stream = THUNDER_ROLL
	_thunder_voice.volume_db = -5.0
	add_child(_thunder_voice)
	var fireworks_sounds := AudioStreamRandomizer.new()
	fireworks_sounds.random_pitch = 1.10
	for index in FIREWORKS_SOUNDS.size():
		fireworks_sounds.add_stream(index, FIREWORKS_SOUNDS[index])
	_fireworks_voice.stream = fireworks_sounds
	_fireworks_voice.max_polyphony = 3
	_fireworks_voice.volume_db = FIREWORKS_VOLUME_DB + _sound_gain_db(SoundChannel.WEATHER)
	add_child(_fireworks_voice)
	_snore_voice.stream = BOY_SOFT_SNORE
	_snore_voice.volume_db = -17.0
	add_child(_snore_voice)
	_key_voice.stream = KEY_SOUND
	_key_voice.volume_db = KEY_VOLUME_DB + _sound_gain_db(SoundChannel.DESK)
	add_child(_key_voice)
	_click_voices = _add_voices(3, MOUSE_VOLUME_DB)
	_output_keep.stream = _silent_loop()
	_output_keep.volume_db = -80.0
	add_child(_output_keep)
	_desk_input_timer.wait_time = 0.02
	_desk_input_timer.timeout.connect(_poll_apartment_input)
	add_child(_desk_input_timer)
	if DisplayServer.get_name() != "headless" and ClassDB.class_exists(NativeActivity):
		if ClassDB.class_has_method(NativeActivity, &"key_down_count"):
			_keyboard_counter = func() -> int:
				return ClassDB.class_call_static(NativeActivity, &"key_down_count")
		if ClassDB.class_has_method(NativeActivity, &"mouse_activity_count"):
			_mouse_counter = func() -> int:
				return ClassDB.class_call_static(NativeActivity, &"mouse_activity_count")
		if ClassDB.class_has_method(NativeActivity, &"mouse_down_count"):
			_mouse_down_counter = func() -> int:
				return ClassDB.class_call_static(NativeActivity, &"mouse_down_count")
	clock.wait_time = 0.125
	clock.timeout.connect(_tick)
	add_child(clock)
	_atmosphere_timer.wait_time = 30.0
	_atmosphere_timer.timeout.connect(_refresh_atmosphere)
	add_child(_atmosphere_timer)
	set_process(false)


func set_active(active: bool) -> void:
	_active = active
	if not active:
		_fireworks.stop()
		_finish_fireworks_viewing()
		_clear_scene_touch()
	_sync_weather_audio()
	_update_animation_processing()
	if active:
		_weather_stamp = Time.get_ticks_msec()
		clock.start()
	else:
		clock.stop()
		_stop_action_sounds()
		if _character_transition != null:
			set_character(_character_target)
	_update_atmosphere_timer()


func set_action_sounds(enabled: bool) -> void:
	var became_audible := enabled and not _action_sounds
	_action_sounds = enabled
	_sync_weather_audio()
	if became_audible:
		_snapshot_input()
	_update_apartment_input()
	if not enabled:
		_stop_action_sounds()


func sound_level(channel: int) -> int:
	return _sound_levels[channel]


func _sound_gain_db(channel: int) -> float:
	return linear_to_db(maxi(1, sound_level(channel)) / 100.0)


func _sound_enabled(channel: int) -> bool:
	return _action_sounds and sound_level(channel) > 0


func set_sound_level(channel: int, percent: int) -> void:
	var next := clampi(percent, 0, 100)
	if sound_level(channel) == next:
		return
	_sound_levels[channel] = next
	var gain := _sound_gain_db(channel)
	match channel:
		SoundChannel.DESK:
			_key_voice.volume_db = KEY_VOLUME_DB + gain
			for voice in _click_voices:
				voice.volume_db = _desk_volume_db(MOUSE_VOLUME_DB)
			if next == 0:
				_stop_keystrokes()
				_stop_voices(_click_voices)
			_update_apartment_input()
		SoundChannel.PET:
			_pet_voice.volume_db = _pet_voice_base_db + gain
			if next == 0:
				_pet_voice.stop()
		SoundChannel.WEATHER:
			_thunder_voice.volume_db = -5.0 + gain
			_fireworks_voice.volume_db = FIREWORKS_VOLUME_DB + gain
			if next == 0:
				_fireworks_voice.stop()
			var previous_level := _rain_level
			_sync_weather_audio()
			if _rain_level >= 0 and _rain_level == previous_level:
				if _rain_fade != null:
					_rain_fade.kill()
					_rain_fade = null
				_rain_voice.volume_db = _rain_volume_db()


func set_work_music(enabled: bool) -> void:
	if work_music != enabled:
		work_music = enabled
		queue_redraw()


func _stop_action_sounds() -> void:
	_lamp_click.stop()
	_fireworks_voice.stop()
	_pet_voice.stop()
	_snore_voice.stop()
	_stop_keystrokes()
	_stop_voices(_click_voices)
	_output_keep.stop()


func _silent_loop() -> AudioStreamWAV:
	var silence := AudioStreamWAV.new()
	silence.format = AudioStreamWAV.FORMAT_16_BITS
	silence.mix_rate = 22050
	silence.data = PackedByteArray()
	silence.data.resize(4410)
	silence.loop_mode = AudioStreamWAV.LOOP_FORWARD
	return silence


func _keep_output_awake(enabled: bool) -> void:
	if enabled:
		if not _output_keep.playing:
			_output_keep.play()
	elif _output_keep.playing:
		_output_keep.stop()


func _add_voices(count: int, volume: float) -> Array[AudioStreamPlayer]:
	var voices: Array[AudioStreamPlayer] = []
	for _index in count:
		var voice := AudioStreamPlayer.new()
		voice.volume_db = volume
		add_child(voice)
		voices.append(voice)
	return voices


func _stop_voices(voices: Array[AudioStreamPlayer]) -> void:
	for voice in voices:
		voice.stop()


func _at_typing_desk() -> bool:
	if watching_fireworks or route.is_moving() or _pet_visit != null or desk_sip >= 0.0:
		return false
	if theme == Themes.Style.APARTMENT:
		return Apartment.uses_desk(activity, apartment_pose)
	return OfficeArt.uses_desk(activity) and route.position == OfficeArt.seat_for(resident.character)


func _snapshot_input() -> void:
	if _keyboard_counter.is_valid():
		_last_keyboard_count = _keyboard_counter.call()
	if _mouse_counter.is_valid():
		_last_mouse_count = _mouse_counter.call()
	if _mouse_down_counter.is_valid():
		_last_mouse_down_count = _mouse_down_counter.call()


func _update_apartment_input() -> void:
	var at_desk := _at_typing_desk()
	var has_input := _mouse_counter.is_valid() or _keyboard_counter.is_valid() or _mouse_down_counter.is_valid()
	var should_poll := _active and at_desk and has_input
	# A repeating Timer reports is_stopped() when a long frame leaves time_left <= 0 even though it
	# keeps firing, so the poll state is tracked here instead of re-snapshotting on every false stop.
	if should_poll and not _input_polling:
		_snapshot_input()
		_desk_input_timer.start()
		_input_polling = true
	elif not should_poll and _input_polling:
		_desk_input_timer.stop()
		_input_polling = false
		_mouse_until = 0
		_key_until = 0
		_click_until = 0
		_stop_keystrokes()
		_stop_voices(_click_voices)
	_keep_output_awake(should_poll and _sound_enabled(SoundChannel.DESK) and (
		_keyboard_counter.is_valid() or _mouse_down_counter.is_valid()))


func _poll_apartment_input() -> void:
	if not _input_polling:
		return
	var count: int = _keyboard_counter.call() if _keyboard_counter.is_valid() else -1
	var mouse_count: int = _mouse_counter.call() if _mouse_counter.is_valid() else -1
	var click_count: int = _mouse_down_counter.call() if _mouse_down_counter.is_valid() else -1
	var pressed := _last_keyboard_count >= 0 and count > _last_keyboard_count
	var moved := _last_mouse_count >= 0 and mouse_count > _last_mouse_count
	var clicked := _last_mouse_down_count >= 0 and click_count > _last_mouse_down_count
	var key_hits := count - _last_keyboard_count if pressed else 0
	var click_hits := mini(click_count - _last_mouse_down_count, _click_voices.size()) if clicked else 0
	_last_keyboard_count = count
	_last_mouse_count = mouse_count
	_last_mouse_down_count = click_count
	var now := Time.get_ticks_msec()
	var expired := false
	if _key_until != 0 and now >= _key_until:
		_key_until = 0
		expired = true
	if _mouse_until != 0 and now >= _mouse_until:
		_mouse_until = 0
		expired = true
	if _click_until != 0 and now >= _click_until:
		_click_until = 0
		expired = true
	if _at_typing_desk():
		var parallel_input := theme == Themes.Style.OFFICE or apartment_pose == Apartment.Pose.DESK_GAME
		if pressed:
			_key_until = now + 125
			_desk_input_beat = (_desk_input_beat + 2) % 4
		if clicked or (moved and (not pressed or parallel_input)):
			_mouse_until = now + 460
			_mouse_nudge = Vector2((mouse_count % 3 - 1) * 0.22, (mouse_count % 2) * 0.20)
		elif pressed and (not parallel_input or theme == Themes.Style.OFFICE):
			_mouse_until = 0
		if clicked:
			_click_until = now + 95
		if _sound_enabled(SoundChannel.DESK):
			_pending_keystrokes += key_hits
			if _pending_keystrokes > 0 and now >= _next_keystroke_at:
				_pending_keystrokes -= 1
				_next_keystroke_at = now + KEY_CLICK_INTERVAL_MS
				_key_voice.play()
			if click_hits > 0:
				_play_mouse_clicks(click_hits)
	if expired or (_at_typing_desk() and (moved or pressed or clicked)):
		queue_redraw()


func _desk_volume_db(baseline: float) -> float:
	var quiet := QUIET_DESK_REDUCTION_DB if desk_audio_profile == 2 else 0.0
	return baseline - quiet + _sound_gain_db(SoundChannel.DESK)


func _mouse_sound_bank() -> Array:
	match desk_audio_profile:
		1:
			return MOUSE_SOUNDS_CRISP
		2:
			return MOUSE_SOUNDS_QUIET
		_:
			return MOUSE_SOUNDS


func _stop_keystrokes() -> void:
	_pending_keystrokes = 0
	_next_keystroke_at = 0
	_key_voice.stop()


func _play_mouse_clicks(hits: int) -> void:
	var volume := _desk_volume_db(MOUSE_VOLUME_DB)
	var bank := _mouse_sound_bank()
	for _index in hits:
		var voice := _click_voices[_click_voice_index]
		_click_voice_index = (_click_voice_index + 1) % _click_voices.size()
		voice.stream = bank[_click_timbre % bank.size()]
		_click_timbre = (_click_timbre + 1) % bank.size()
		voice.volume_db = volume
		voice.play()


func set_desk_audio_profile(index: int) -> void:
	var next := clampi(index, 0, DESK_AUDIO_LABELS.size() - 1)
	if desk_audio_profile == next:
		return
	desk_audio_profile = next
	_click_timbre = 0
	_stop_voices(_click_voices)

func _apartment_using_mouse() -> bool:
	return Time.get_ticks_msec() < _mouse_until


func _desk_is_typing() -> bool:
	return Time.get_ticks_msec() < _key_until

func set_atmosphere_mode(mode: int) -> void:
	atmosphere_mode = clampi(mode, Atmosphere.AUTO, Atmosphere.TITLES.size() - 1)
	_refresh_atmosphere()
	_update_atmosphere_timer()


func set_character(character: int, animate := false) -> void:
	var next := ResidentArt.character_from_setting(character)
	if _character_transition != null:
		_character_transition.kill()
		_character_transition = null
	if not animate or not _active or theme == Themes.Style.OFFICE:
		self_modulate.a = 1.0
		_apply_character(next)
		return
	if resident.character == next and is_equal_approx(self_modulate.a, 1.0):
		return
	_character_target = next
	_character_transition = create_tween()
	if resident.character != next:
		var fade_time := CHARACTER_FADE_OUT * self_modulate.a
		_character_transition.tween_property(self, "self_modulate:a", 0.0, fade_time).set_trans(Tween.TRANS_SINE)
		_character_transition.tween_callback(_apply_character.bind(next))
	_character_transition.tween_property(self, "self_modulate:a", 1.0, CHARACTER_FADE_IN).set_trans(Tween.TRANS_SINE)
	_character_transition.tween_callback(_finish_character_transition)


func _finish_character_transition() -> void:
	_character_transition = null


func _apply_character(next: ResidentArt.Character) -> void:
	if resident.character == next:
		return
	_finish_fireworks_viewing()
	_fireworks_keep_screen = false
	_apartment_laptop_texture = null
	var previous_sip := desk_sip
	desk_sip = -1.0
	resident.character = next
	_window_cup_seconds = 0.0
	_reset_snore()
	if theme == Themes.Style.APARTMENT:
		Apartment.release_textures()
		_backdrops.clear()
	else:
		if _laid_out:
			route = office.switch_control(route, activity, next, layout == Layout.ROOM, previous_sip)
		_snapshot_input()
		_mouse_until = 0
		_key_until = 0
		_click_until = 0
		_stop_keystrokes()
		_stop_voices(_click_voices)
		_update_animation_processing()
	queue_redraw()


func set_theme(style: int) -> void:
	var next := clampi(style, 0, Themes.TITLES.size() - 1) as Themes.Style
	if theme == next:
		return
	_set_fireworks_viewing(false)
	_fireworks_keep_screen = false
	if theme == Themes.Style.OFFICE:
		office.release_full_layout_art()
		office.release_window_art()
		OfficeArt.release_scene_textures()
	elif theme == Themes.Style.APARTMENT:
		Apartment.release_textures()
		_furnishings = FurnishingArt.new()
		_screen_meshes.clear()
		_window_masks.clear()
	_apartment_laptop_texture = null
	_clouds.clear()
	_clear_scene_touch()
	_desk_lamp_overrides = [-1, -1]
	_requested_meals.clear()
	_finish_pet_visit()
	apartment_pet_play.cancel()
	theme = next
	_apply_local_hour(_local_hour)
	_pet_voice.stop()
	_reset_snore()
	_keep_laptop_on_for_pet = false
	_window_cup_seconds = 0.0
	_apartment_carrying_cup = false
	office.reset_cup()
	office.selected_screen_awake = true
	_sync_weather_audio()
	_laid_out = false
	_backdrops.clear()
	_update_animation_processing()
	queue_redraw()


func set_weather(condition: int) -> void:
	if window_condition == condition:
		return
	var previous := window_condition
	window_condition = condition as Conditions
	if not WindowFireworks.weather_allows(condition):
		_fireworks.stop()
		_fireworks_voice.stop()
		_finish_fireworks_viewing()
	_sync_weather_audio()
	_weather_seconds = 0.0
	_weather_stamp = Time.get_ticks_msec()
	_clouds.clear()
	_update_animation_processing()
	if theme == Themes.Style.OFFICE:
		if OfficeArt.skyline_variant(previous) != OfficeArt.skyline_variant(condition):
			_backdrops.clear()
	else:
		_backdrops.erase(FULL_BACKDROP)
		_backdrops.erase(Activity.IDLE)
		_backdrops.erase(DUO_BACKDROP_START + Activity.IDLE)
	queue_redraw()


func set_wall_pack(pack: IdleRoomWallPack) -> void:
	if wall_pack != pack:
		wall_pack = pack
		_wall_clock_covered = false
		if pack != null:
			var clock_region := Rect2i(ApartmentClock.BOUNDS.position - pack.origin, ApartmentClock.BOUNDS.size)
			var overlap := clock_region.intersection(Rect2i(Vector2i.ZERO, pack.image.get_size()))
			_wall_clock_covered = overlap.has_area() and not pack.image.get_region(overlap).is_invisible()
		_backdrops.erase(FULL_BACKDROP)
		queue_redraw()


func _update_atmosphere_timer() -> void:
	if _active:
		_refresh_atmosphere()
		_atmosphere_timer.start()
	else:
		_atmosphere_timer.stop()


func _refresh_atmosphere() -> void:
	_apply_local_hour(Time.get_time_dict_from_system().hour)


func _apply_local_hour(hour: int) -> void:
	_local_hour = hour
	var next := Atmosphere.resolve(atmosphere_mode, hour)
	var lit := OfficeArt.Lighting.lamps_on(hour) if theme == Themes.Style.OFFICE else (
		Atmosphere.lamp_period(next) and not _is_sleeping())
	if period == next and lights_on == lit:
		return
	period = next
	lights_on = lit
	_palette = Atmosphere.PALETTES[next]
	_backdrops.clear()
	queue_redraw()


func show_layout(next: int, pet: int, action: int, pose := Apartment.Pose.DEFAULT,
		settled_preview := false) -> void:
	var apartment := theme == Themes.Style.APARTMENT
	var changed := activity != action
	var companion_changed := pet != companion
	var layout_changed := next != layout
	var rejoin_fireworks := _active and _fireworks.active() and (not _laid_out or layout_changed)
	if changed or layout_changed or pose != apartment_pose:
		_set_fireworks_viewing(false)
		_fireworks_keep_screen = false
	var update_pets := not _laid_out or layout_changed or companion_changed or settled_preview
	var animate_pets := _active and _laid_out and not layout_changed and not settled_preview and companion_changed
	if companion_changed:
		_pet_voice_wait = minf(_pet_voice_wait, 8.0)
	if next != layout:
		if not apartment and layout == Layout.ROOM:
			office.release_full_layout_art()
		_requested_meals.clear()
	if changed or next != layout or pose != apartment_pose:
		_keep_laptop_on_for_pet = false
	if changed or layout_changed or pose != apartment_pose:
		_clear_scene_touch()
		_finish_pet_visit()
		apartment_pet_play.cancel()
		_idle_pet_seconds = 0.0
		_window_cup_seconds = 0.0
	elif companion_changed:
		apartment_pet_play.cancel()
		if (_pet_visit != null and not _companion_includes(pet, _pet_visit.is_dog())) or (
				_pet_caller != null and not _companion_includes(pet, _pet_caller.is_dog())):
			_finish_pet_visit()
		if _greeted_pet != null and not _companion_includes(pet, _greeted_pet.is_dog()):
			_greeted_pet.greeting = -1.0
			_greeted_pet = null
		show_scene_hover(SceneTouch.NONE)
	apartment_pose = pose if apartment else Apartment.Pose.DEFAULT
	var target := Apartment.anchor_for(action, apartment_pose) if apartment else (
		OfficeArt.anchor_for(action, resident.character))
	if watching_fireworks:
		target = Apartment.WINDOW_STAND if apartment else OfficeArt.WINDOW_BREAK
	elif _pet_visit != null:
		target = _petting_target
	var office_area_changed := not apartment and next == Layout.STRIP and (
		OfficeArt.activity_area(activity) != OfficeArt.activity_area(action))
	if not apartment and target == OfficeArt.SOFA_REST and desk_sip >= 0.0:
		if OfficeArt.desk_sip_holds_cup(desk_sip):
			office.cup_owner = resident.character
		desk_sip = -1.0
	var returning_office_mug := not apartment and target == OfficeArt.SOFA_REST and (
		office.cup_owner == resident.character)
	var snap := settled_preview or not _laid_out or (not returning_office_mug and (
		next != layout or office_area_changed or (apartment and next != Layout.ROOM)))
	if not apartment:
		if settled_preview or not _laid_out or next != layout:
			office.coworker.reset(OfficeArt.seat_for(1 - resident.character))
	if snap:
		if not apartment:
			office.snap_resident(route, target, resident.character)
			if settled_preview:
				office.sofa_rest_seconds = OfficeArt.SOFA_LIE_SECONDS if target == OfficeArt.SOFA_REST else 0.0
		else:
			route.snap_to(target)
		if apartment and target == Apartment.DESK_SEAT:
			_apartment_carrying_cup = false
	elif apartment:
		_walk_apartment_resident_to(target)
	else:
		office.move_resident(route, target, resident.character, next == Layout.ROOM)
	_laid_out = true
	layout = next as Layout
	companion = pet as Companion
	activity = action
	if apartment and update_pets:
		_sync_pet_presence(animate_pets)
	if not apartment and not _fireworks_keep_screen:
		office.sync_selected_screen(route, activity, resident.character, settled_preview)
	if changed:
		_reset_snore()
	_sync_pet_sleep()
	_sync_weather_audio()
	_apply_local_hour(_local_hour)
	if rejoin_fireworks:
		_start_fireworks_viewing()
	_update_animation_processing()
	queue_redraw()


static func _walk_mini_pet(pet_route: Route, anchor: Vector2) -> void:
	pet_route.move_through(anchor, [])


static func _companion_includes(selection: int, dog: bool) -> bool:
	return selection == Companion.BOTH or selection == (Companion.DOG if dog else Companion.CAT)


func _sync_pet_presence(animate: bool) -> void:
	var full_edges := Vector2(-PET_EDGE_PADDING, FULL_SIZE.x + PET_EDGE_PADDING)
	for pet in [apartment_cat, apartment_dog]:
		var entrance := full_edges.y if pet.is_dog() else full_edges.x
		var exit := full_edges.x if pet.route.position.x < FULL_SIZE.x * 0.5 else full_edges.y
		pet.set_presence(_companion_includes(companion, pet.is_dog()), animate and layout == Layout.ROOM,
			entrance, exit)
	var mini_edges := Vector2(-MINI_PET_EDGE_PADDING, COMPACT_SIZE.x + MINI_PET_EDGE_PADDING)
	mini_cat.set_presence(_companion_includes(companion, false), animate and layout == Layout.STRIP, mini_edges.x, mini_edges.x)
	mini_dog.set_presence(_companion_includes(companion, true), animate and layout == Layout.STRIP, mini_edges.y, mini_edges.y)


func _has_movement() -> bool:
	if theme == Themes.Style.OFFICE:
		return (route.is_moving() or office.coworker.route.is_moving()
			or office.coworker.chatting() or office.resting_on_sofa(route)
			or office.is_setting_down_mug(route, resident.character))
	if layout == Layout.STRIP:
		return mini_cat.route.is_moving() or mini_dog.route.is_moving()
	if _is_full_apartment():
		return route.is_moving() or apartment_cat.route.is_moving() or apartment_dog.route.is_moving()
	return route.is_moving()


func _girl_apartment() -> bool:
	return theme == Themes.Style.APARTMENT and resident.character == ResidentArt.Character.GIRL


func _is_full_apartment() -> bool:
	return layout == Layout.ROOM and theme == Themes.Style.APARTMENT


func _apartment_stands_at_window() -> bool:
	return theme == Themes.Style.APARTMENT and (watching_fireworks or activity == Activity.IDLE) and _pet_visit == null and (
		layout != Layout.ROOM or (not route.is_moving() and route.position == Apartment.WINDOW_STAND))


func _holds_window_cup() -> bool:
	return _apartment_carrying_cup and _apartment_stands_at_window()


func _walk_apartment_resident_to(target: Vector2) -> void:
	# Only the desk-to-window idle walk picks up the mug; other starts go straight over.
	if target == Apartment.WINDOW_STAND and not _apartment_carrying_cup and route.position == Apartment.DESK_SEAT:
		_apartment_carrying_cup = true
	elif target != Apartment.WINDOW_STAND and _apartment_carrying_cup:
		# Return the mug before switching to a seated or lying pose.
		if route.position == Apartment.DESK_SEAT:
			_apartment_carrying_cup = false
		else:
			target = Apartment.DESK_SEAT
	Apartment.walk_to(route, target)


func _sync_apartment_cup_at_desk() -> void:
	if watching_fireworks or not _is_full_apartment() or _pet_visit != null or route.is_moving() or route.position != Apartment.DESK_SEAT:
		return
	if activity == Activity.IDLE:
		_walk_apartment_resident_to(Apartment.WINDOW_STAND)
	else:
		_keep_laptop_on_for_pet = false
		_apartment_carrying_cup = false
		var target := Apartment.anchor_for(activity, apartment_pose)
		if target != Apartment.DESK_SEAT:
			_walk_apartment_resident_to(target)


func scene_touch_at(point: Vector2) -> SceneTouch:
	if not _active:
		return SceneTouch.NONE
	if _can_sip_at_desk() and _desk_mug_touch_rect().grow(2.8).has_point(point):
		return SceneTouch.MUG
	if theme == Themes.Style.OFFICE:
		var size := layout_size(layout, theme)
		for index in 2:
			if _desk_lamp_touch_rect(index).grow(1.0).has_point(point):
				return SceneTouch.LEFT_LAMP if index == 0 else SceneTouch.RIGHT_LAMP
		if office.coworker_greeting_rect(size, resident.character, office.presentation_area(route, activity)).has_point(point):
			return SceneTouch.COWORKER
	elif layout == Layout.ROOM or _activity_furnishing() == Activity.WORK:
		if _desk_lamp_touch_rect(0).grow(1.0).has_point(point):
			return SceneTouch.LEFT_LAMP
	if theme != Themes.Style.APARTMENT or layout == Layout.DUO:
		return SceneTouch.NONE
	var closest := INF
	var touch := SceneTouch.NONE
	for kind in [SceneTouch.CAT, SceneTouch.DOG]:
		var pet := _scene_pet(kind)
		if pet.presence != ApartmentPet.Presence.PRESENT:
			continue
		var foot := _scene_pet_foot(pet)
		var bounds := Rect2(foot - Vector2(10, 13), Vector2(20, 15))
		var distance := bounds.get_center().distance_squared_to(point)
		if bounds.has_point(point) and distance < closest:
			closest = distance
			touch = kind
	if touch == SceneTouch.NONE and _is_full_apartment():
		if _bowl_rect(false).grow(1.0).has_point(point):
			return SceneTouch.FOOD_BOWL
		if _bowl_rect(true).grow(1.0).has_point(point):
			return SceneTouch.WATER_BOWL
	if touch == SceneTouch.NONE and _can_look_out_window() and _window_touch_rect().has_point(point):
		return SceneTouch.WINDOW
	return touch


func _desk_mug_touch_rect() -> Rect2:
	if theme == Themes.Style.OFFICE:
		return office.desk_mug_rect(layout_size(layout, theme), resident.character)
	return ApartmentWater.desk_mug_rect(resident.character, Rect2(_apartment_cup_spot(APARTMENT_DESKS[layout])))


func _desk_lamp_touch_rect(index: int) -> Rect2:
	if theme == Themes.Style.OFFICE:
		return OfficeArt.desk_lamp_rect(layout_size(layout, theme), index, office.presentation_area(route, activity))
	return Rect2(_apartment_desk_rect(APARTMENT_DESKS[layout], APARTMENT_DESK_LAMP))


func show_scene_hover(touch: SceneTouch) -> void:
	var next := touch if touch in [SceneTouch.MUG, SceneTouch.LEFT_LAMP, SceneTouch.RIGHT_LAMP] else SceneTouch.NONE
	if next != _scene_hover:
		_scene_hover = next
		queue_redraw()


func activate_scene_touch(touch: SceneTouch) -> bool:
	if not _active:
		return false
	if touch == SceneTouch.MUG:
		if not _can_sip_at_desk():
			return false
		desk_sip = 0.0
	elif touch in [SceneTouch.LEFT_LAMP, SceneTouch.RIGHT_LAMP]:
		var index := int(touch == SceneTouch.RIGHT_LAMP)
		_desk_lamp_overrides[index] = int(not desk_lamp_on(index))
		_backdrops.clear()
		if _action_sounds:
			_lamp_click.play()
	elif touch in [SceneTouch.FOOD_BOWL, SceneTouch.WATER_BOWL]:
		var water := touch == SceneTouch.WATER_BOWL
		var meal := ApartmentPet.Meal.WATER if water else ApartmentPet.Meal.FOOD
		if meal not in _requested_meals:
			_requested_meals.append(meal)
		_bowl_fill[int(water)] = 0.9
	elif touch == SceneTouch.COWORKER:
		office.greet_coworker(resident.character)
	elif touch == SceneTouch.WINDOW:
		if not _can_look_out_window():
			return false
		_window_look_remaining = WINDOW_LOOK_SECONDS
		if layout == Layout.ROOM and route.goal != Apartment.WINDOW_STAND:
			_walk_apartment_resident_to(Apartment.WINDOW_STAND)
	elif touch in [SceneTouch.CAT, SceneTouch.DOG]:
		var pet := _scene_pet(touch)
		if pet.presence != ApartmentPet.Presence.PRESENT or pet == _greeted_pet:
			return false
		if _greeted_pet != null:
			_greeted_pet.greeting = -1.0
		_greeted_pet = pet
		pet.greeting = 0.0
		if _action_sounds and not pet.is_sleeping() and not _resident_resting() and not _pet_voice.playing:
			_play_pet_call(pet.is_dog())
	else:
		return false
	_update_animation_processing()
	queue_redraw()
	return true


func _can_look_out_window() -> bool:
	return not watching_fireworks and theme == Themes.Style.APARTMENT and layout != Layout.DUO and activity == Activity.IDLE and (
		_activity_furnishing() == Activity.IDLE and _pet_visit == null and _window_look_remaining <= 0.0)


func _window_touch_rect() -> Rect2:
	var frame := Rect2(ROOM_WINDOW if layout == Layout.ROOM else STRIP_WINDOW)
	var glass: Rect2 = WindowScene.OPEN_FRAME[0]
	return Rect2(frame.position + glass.position * frame.size, glass.size * frame.size)


func _window_look_angle() -> float:
	var elapsed := WINDOW_LOOK_SECONDS - _window_look_remaining
	var ease := smoothstep(0.0, 0.48, elapsed) * smoothstep(0.0, 0.55, _window_look_remaining)
	var weather_lean := WindowWeather.has_rain(window_condition) or window_condition == Conditions.SNOW
	return ease * (-0.06 if weather_lean else 0.045)


func desk_lamp_on(index: int) -> bool:
	return lights_on if _desk_lamp_overrides[index] < 0 else _desk_lamp_overrides[index] == 1


func _offer_requested_meal() -> void:
	if _requested_meals.is_empty() or _resident_resting() or apartment_pet_play.active():
		return
	var meal := _requested_meals[0]
	var closest: ApartmentPet
	var distance := INF
	for kind in [SceneTouch.CAT, SceneTouch.DOG]:
		if (kind == SceneTouch.CAT and companion == Companion.DOG) or (
			kind == SceneTouch.DOG and companion == Companion.CAT):
			continue
		var pet := _scene_pet(kind)
		if pet.reserved_meal() == meal:
			_requested_meals.pop_front()
			return
		var next_distance := pet.route.position.distance_squared_to(_bowl_rect(meal == ApartmentPet.Meal.WATER).get_center())
		if pet.can_play_together() and not pet.route.is_moving() and next_distance < distance:
			closest = pet
			distance = next_distance
	if closest != null:
		closest.serve_meal(meal)
		_requested_meals.pop_front()


func _can_sip_at_desk() -> bool:
	return _at_typing_desk() and not _apartment_carrying_cup and office.cup_owner != resident.character


func _scene_pet(touch: SceneTouch) -> ApartmentPet:
	if layout == Layout.STRIP:
		return mini_dog if touch == SceneTouch.DOG else mini_cat
	return apartment_dog if touch == SceneTouch.DOG else apartment_cat


func _scene_pet_foot(pet: ApartmentPet) -> Vector2:
	var foot := pet.route.position - Vector2(0, pet.bed_jump_lift())
	if layout == Layout.STRIP:
		foot += _mini_pet_floor_offset(foot, _mini_apartment_floor(_activity_furnishing()))
	return foot


func _clear_scene_touch() -> void:
	show_scene_hover(SceneTouch.NONE)
	desk_sip = -1.0
	_window_look_remaining = 0.0
	if _greeted_pet != null:
		_greeted_pet.greeting = -1.0
		_greeted_pet = null


func pet_apartment_companion() -> bool:
	if not _active or watching_fireworks or not _is_full_apartment() or _pet_visit != null:
		return false
	apartment_pet_play.cancel()
	# A pet already on its way over is met where it stands; otherwise the resident goes to the nearest one.
	var pet := _pet_caller if _pet_caller != null else _nearest_pet_to_resident()
	if pet == null:
		return false
	# Menu petting should interrupt a sip or window stare, including while resting or asleep.
	desk_sip = -1.0
	if _pet_caller == null and _action_sounds and not _is_sleeping() and not _pet_voice.playing:
		_play_pet_call(pet.is_dog())
	_begin_pet_visit(pet)
	return true


## The resident leaves whatever they were doing, walks up to the pet and pets it where it stands.
func _begin_pet_visit(pet: ApartmentPet) -> void:
	_window_look_remaining = 0.0
	desk_sip = -1.0
	_keep_laptop_on_for_pet = _seated_display() == Display.LAPTOP
	if pet.is_sleeping():
		pet.set_asleep(false)
	var spot := _petting_spot_beside(pet.route.position)
	_pet_caller = null
	_pet_visit = pet
	_petting_target = spot
	_pet_visit_remaining = 4.0
	pet.start_visit(1 if spot.x > pet.route.position.x else -1)
	Apartment.walk_to(route, spot)
	_update_animation_processing()
	queue_redraw()


## A free pet walks over to stand near the resident, on the side it is already on.
func _send_pet_to_resident(pet: ApartmentPet) -> void:
	var side := -1.0 if pet.route.position.x < route.position.x else 1.0
	var x := route.position.x + side * PET_SEEK_GAP
	if x < PETTING_MARGIN or x > FULL_SIZE.x - PETTING_MARGIN:
		x = route.position.x - side * PET_SEEK_GAP
	_pet_caller = pet
	pet.start_seek(clampf(x, PETTING_MARGIN, FULL_SIZE.x - PETTING_MARGIN))
	if _action_sounds and _active and not _is_sleeping() and _pet_voice_wait <= 2.0:
		_play_pet_call(pet.is_dog())
	_update_animation_processing()
	queue_redraw()


## One of the visible pets that is not eating or playing, chosen at random.
func _pick_calling_pet() -> ApartmentPet:
	var free: Array[ApartmentPet] = []
	if apartment_cat.presence == ApartmentPet.Presence.PRESENT and not apartment_cat.is_busy():
		free.append(apartment_cat)
	if apartment_dog.presence == ApartmentPet.Presence.PRESENT and not apartment_dog.is_busy():
		free.append(apartment_dog)
	return null if free.is_empty() else free.pick_random()


func _reset_pet_seek() -> void:
	_pet_seek_seconds = 0.0
	_pet_seek_after = PET_SEEK_MIN + randf() * PET_SEEK_RANGE


## The visible pet closest to where the resident is right now.
func _nearest_pet_to_resident() -> ApartmentPet:
	var pets: Array[ApartmentPet] = []
	if apartment_cat.presence == ApartmentPet.Presence.PRESENT:
		pets.append(apartment_cat)
	if apartment_dog.presence == ApartmentPet.Presence.PRESENT:
		pets.append(apartment_dog)
	var nearest: ApartmentPet
	var best := INF
	for pet in pets:
		var distance := route.position.distance_squared_to(pet.route.position)
		if distance < best:
			best = distance
			nearest = pet
	return nearest


## A floor spot beside the pet, on the side the resident is already on, kept inside the room.
func _petting_spot_beside(pet_foot: Vector2) -> Vector2:
	var side := 1.0 if route.position.x > pet_foot.x else -1.0
	var x := pet_foot.x + side * PETTING_GAP
	if x < PETTING_MARGIN or x > FULL_SIZE.x - PETTING_MARGIN:
		x = pet_foot.x - side * PETTING_GAP
	return Vector2(clampf(x, PETTING_MARGIN, FULL_SIZE.x - PETTING_MARGIN), Apartment.FRONT_AISLE)


func _finish_pet_visit() -> void:
	if _pet_caller != null:
		_pet_caller.finish_visit()
		_pet_caller = null
		_reset_pet_seek()
	if _pet_visit != null:
		_pet_visit.finish_visit()
		_pet_visit = null
		_idle_pet_seconds = 0.0
		_reset_pet_seek()


func _tick_pet_visit() -> void:
	if watching_fireworks:
		return
	# An in-progress visit keeps going even while the resident is resting; only
	# spontaneous seeks and idle auto-petting wait for them to be free.
	if _pet_visit != null:
		if not route.is_moving() and not _pet_visit.route.is_moving():
			_pet_visit_remaining -= clock.wait_time
			if _pet_visit_remaining <= 0.0:
				_finish_pet_visit()
				_walk_apartment_resident_to(Apartment.anchor_for(activity, apartment_pose))
		return
	if _resident_resting() or desk_sip >= 0.0 or _window_look_remaining > 0.0:
		return
	if _pet_caller != null:
		# Once the pet arrives, the resident stops what they are doing and goes to pet it.
		if not _pet_caller.route.is_moving():
			_begin_pet_visit(_pet_caller)
	elif not route.is_moving():
		if activity == Activity.IDLE:
			_idle_pet_seconds += clock.wait_time
			if _idle_pet_seconds >= 24.0:
				pet_apartment_companion()
				return
		if activity != Activity.SLEEP:
			_pet_seek_seconds += clock.wait_time
			if _pet_seek_seconds >= _pet_seek_after:
				var caller := _pick_calling_pet()
				if caller != null:
					_send_pet_to_resident(caller)


func has_window() -> bool:
	if theme == Themes.Style.OFFICE:
		return layout != Layout.STRIP or office_presentation_area() != Activity.REST
	return layout == Layout.ROOM or _activity_furnishing() == Activity.IDLE


func _weather_animates() -> bool:
	return has_window() and window_condition not in [Conditions.CLEAR, Conditions.FOG]


## Rain and storms need every frame to read as motion. Clouds and snow drift slowly enough
## to follow the character beat, so the window only redraws on each clock tick.
func _weather_needs_frames() -> bool:
	return _weather_animates() and WindowWeather.has_rain(window_condition)


func _sync_weather_audio() -> void:
	var level := -1
	if _active and _sound_enabled(SoundChannel.WEATHER) and has_window():
		if window_condition == Conditions.SNOW:
			level = SNOW_AMBIENCE
		elif WindowWeather.has_rain(window_condition):
			level = int(WindowRain.level_of(window_condition))
	if level < 0 or window_condition != Conditions.THUNDER:
		_thunder_voice.stop()
	if _rain_level == level:
		return
	_rain_level = level
	if _rain_fade != null:
		_rain_fade.kill()
		_rain_fade = null
	_rain_voice.stop()
	if level < 0:
		_rain_voice.stream = null
		return
	var track := load(RAIN_TRACKS[level]) as AudioStreamWAV
	var loop := track.duplicate() as AudioStreamWAV
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = roundi(loop.get_length() * loop.mix_rate)
	_rain_voice.stream = loop
	_rain_voice.volume_db = -36.0 + _sound_gain_db(SoundChannel.WEATHER)
	_rain_voice.play()
	_rain_fade = create_tween()
	_rain_fade.tween_property(_rain_voice, "volume_db", _rain_volume_db(), 0.35)


func _rain_volume_db() -> float:
	var baseline_db := -13.0 if _rain_level == SNOW_AMBIENCE else -9.0
	return baseline_db + linear_to_db(WEATHER_BACKGROUND_GAIN) + _sound_gain_db(SoundChannel.WEATHER)


func _update_animation_processing() -> void:
	set_process(_active and (_fireworks.active() or desk_sip >= 0.0 or _greeted_pet != null or _window_look_remaining > 0.0 or _weather_needs_frames() or (
		(layout != Layout.DUO and _has_movement()) or (layout == Layout.ROOM and apartment_pet_play.active()))))
	_update_apartment_input()


func _process(delta: float) -> void:
	if _fireworks.advance(delta, theme == Themes.Style.OFFICE) and _active and _sound_enabled(SoundChannel.WEATHER):
		_fireworks_voice.play()
	if watching_fireworks and not _fireworks.active():
		_finish_fireworks_viewing()
	if _window_look_remaining > 0.0 and _apartment_stands_at_window():
		_window_look_remaining = maxf(0.0, _window_look_remaining - delta)
	if desk_sip >= 0.0:
		desk_sip += delta
		var duration := OfficeArt.DESK_SIP_SECONDS if theme == Themes.Style.OFFICE else DESK_SIP_SECONDS
		if desk_sip >= duration:
			desk_sip = -1.0
	if _greeted_pet != null:
		_greeted_pet.greeting += delta
		if _greeted_pet.greeting >= GREETING_SECONDS:
			_greeted_pet.greeting = -1.0
			_greeted_pet = null
	if _weather_needs_frames():
		var previous_flash := WindowClouds.flash_index(_weather_seconds)
		_weather_seconds += delta
		if window_condition == Conditions.THUNDER and _rain_level >= 0 and (
				WindowClouds.flash_index(_weather_seconds) > previous_flash):
			_thunder_voice.play()
		_weather_stamp = Time.get_ticks_msec()
	if theme == Themes.Style.OFFICE:
		var window_visible := has_window()
		office.advance_people(route, resident.character, delta, layout == Layout.ROOM)
		if not _fireworks_keep_screen:
			office.sync_selected_screen(route, activity, resident.character)
		if window_visible != has_window():
			_sync_weather_audio()
			window_visibility_changed.emit()
	elif layout == Layout.ROOM:
		route.advance(delta)
		_sync_apartment_cup_at_desk()
		if _is_full_apartment():
			apartment_cat.advance(delta * 0.56)
			apartment_dog.advance(delta * 0.68)
			apartment_pet_play.advance(delta)
	elif layout == Layout.STRIP and theme == Themes.Style.APARTMENT:
		mini_cat.advance(delta * 0.42)
		mini_dog.advance(delta * 0.49)
	if not watching_fireworks and not route.is_moving():
		_fireworks_keep_screen = false
	queue_redraw()
	_update_animation_processing()


func _tick() -> void:
	_poll_fireworks()
	beat = (beat + 1) % 32
	_window_cup_seconds = _window_cup_seconds + clock.wait_time if _holds_window_cup() else 0.0
	if theme == Themes.Style.OFFICE:
		office.tick_people(route, Activity.WORK if watching_fireworks else activity,
			resident.character, clock.wait_time, layout == Layout.ROOM)
	_tick_screen_program(clock.wait_time)
	_advance_slow_weather()
	_sync_pet_sleep()
	if _is_full_apartment():
		for index in 2:
			_bowl_fill[index] = maxf(0, _bowl_fill[index] - clock.wait_time)
		_offer_requested_meal()
		if companion == Companion.BOTH and not _resident_resting() and _pet_visit == null and _pet_caller == null:
			apartment_pet_play.tick_interval(clock.wait_time)
		if not apartment_pet_play.active():
			if companion != Companion.DOG:
				apartment_cat.tick(clock.wait_time)
			if companion != Companion.CAT:
				apartment_dog.tick(clock.wait_time)
			_tick_pet_visit()
	elif layout == Layout.STRIP and theme == Themes.Style.APARTMENT:
		if companion != Companion.DOG:
			mini_cat.tick(clock.wait_time)
		if companion != Companion.CAT:
			mini_dog.tick(clock.wait_time)
	_cue_pet_voice()
	_tick_snore(clock.wait_time)
	_update_animation_processing()
	queue_redraw()


func _poll_fireworks() -> void:
	var now := Time.get_ticks_msec()
	if now < _fireworks_poll_at:
		return
	_fireworks_poll_at = now + 1000
	var local := Time.get_datetime_dict_from_system()
	var date := "%04d-%02d-%02d" % [local.year, local.month, local.day]
	var seconds: int = local.hour * 3600 + local.minute * 60 + local.second
	var already_active := _fireworks.active()
	_fireworks.poll(date, seconds, WindowFireworks.weather_allows(window_condition))
	if _fireworks.active() and not already_active:
		_start_fireworks_viewing()


func _start_fireworks_viewing() -> void:
	_fireworks_keep_screen = office.selected_screen_awake and OfficeArt.uses_desk(activity) if theme == Themes.Style.OFFICE else (
		_seated_display() == Display.LAPTOP)
	_set_fireworks_viewing(true)
	_clear_scene_touch()
	_finish_pet_visit()
	_snore_voice.stop()
	if theme == Themes.Style.OFFICE:
		office.reset_cup()
		office.invite_coworker_to_fireworks(resident.character, layout == Layout.ROOM)
		OfficeArt.walk_to(route, OfficeArt.WINDOW_BREAK, layout == Layout.ROOM)
	elif layout == Layout.ROOM:
		Apartment.walk_to(route, Apartment.WINDOW_STAND)
	_update_animation_processing()
	window_visibility_changed.emit()


func _finish_fireworks_viewing() -> void:
	if not watching_fireworks:
		return
	_set_fireworks_viewing(false)
	if theme == Themes.Style.OFFICE:
		office.move_resident(route, OfficeArt.anchor_for(activity, resident.character), resident.character, layout == Layout.ROOM)
	else:
		var target := Apartment.anchor_for(activity, apartment_pose)
		if layout == Layout.ROOM:
			_walk_apartment_resident_to(target)
		else:
			route.snap_to(target)
	window_visibility_changed.emit()


func _set_fireworks_viewing(watching: bool) -> void:
	if watching_fireworks != watching:
		watching_fireworks = watching
		if not watching and theme == Themes.Style.OFFICE:
			office.end_coworker_fireworks(resident.character, layout == Layout.ROOM)
		fireworks_viewing_changed.emit(watching)


func office_presentation_area() -> int:
	return Activity.IDLE if watching_fireworks else office.presentation_area(route, activity)


func _paint_fireworks(frame: Rect2i, mask: Image, window_panes := 0) -> void:
	var opacity := 0.57 if window_condition == Conditions.FOG else 0.93
	_fireworks.paint(self, frame, mask, opacity, window_panes)


func _current_screen_program() -> ScreenProgram:
	if theme == Themes.Style.OFFICE:
		if not office.selected_screen_awake:
			return ScreenProgram.OFF
		if office.screen_action == Activity.VIDEO:
			return ScreenProgram.FILM
		return ScreenProgram.WORK if office.screen_action == Activity.WORK else ScreenProgram.OFF
	if watching_fireworks and not _fireworks_keep_screen:
		return ScreenProgram.OFF
	if layout == Layout.ROOM and not (_keep_laptop_on_for_pet or _fireworks_keep_screen) and (
			route.is_moving() or _pet_visit != null):
		return ScreenProgram.OFF
	if theme == Themes.Style.APARTMENT and Apartment.uses_bed(activity, apartment_pose):
		return ScreenProgram.OFF
	if activity == Activity.WORK:
		return ScreenProgram.WORK
	if apartment_pose == Apartment.Pose.DESK_MUSIC:
		return ScreenProgram.WORK
	if apartment_pose == Apartment.Pose.DESK_GAME:
		return ScreenProgram.GAME
	if activity in [Activity.VIDEO, Activity.GAME]:
		return ScreenProgram.FILM if activity == Activity.VIDEO else ScreenProgram.GAME
	return ScreenProgram.OFF


func _tick_screen_program(delta: float) -> void:
	var program := _current_screen_program()
	var changed := program != _screen_program
	if changed and _screen_program == ScreenProgram.FILM:
		film.release_frames()
	_screen_program = program
	if program == ScreenProgram.OFF:
		return
	_screen_seconds += delta
	if changed or _screen_seconds >= SCREEN_ROTATION_SECONDS:
		var count := Film.PROGRAMS.size() if program == ScreenProgram.FILM else (
			WORK_PROGRAMS.size() if program == ScreenProgram.WORK else GAME_PROGRAMS.size())
		if theme == Themes.Style.OFFICE and program == ScreenProgram.WORK and office.screen_owner >= 0:
			var owner: int = office.screen_owner
			office.workspaces[owner] = (office.workspaces[owner] + 1) % count
		else:
			_screen_choices[program] = (_screen_choices[program] + 1) % count
		_screen_seconds = 0.0
	if program == ScreenProgram.FILM:
		film.set_program(_screen_choices[program], _girl_apartment())
		film.advance(delta)

func _cue_pet_voice() -> void:
	if theme != Themes.Style.APARTMENT or not _sound_enabled(SoundChannel.PET) or not _active or _resident_resting():
		return
	_pet_voice_wait -= clock.wait_time
	if _pet_voice_wait > 0.0:
		return
	preview_pet_call()


func preview_pet_call(prefer_dog := false) -> void:
	if theme != Themes.Style.APARTMENT or not _sound_enabled(SoundChannel.PET):
		return
	var use_dog := companion == Companion.DOG
	if companion == Companion.BOTH:
		_pet_call_dog = not _pet_call_dog
		use_dog = prefer_dog or _pet_call_dog
	_play_pet_call(use_dog)


func _play_pet_call(dog: bool) -> void:
	if not _sound_enabled(SoundChannel.PET):
		return
	_pet_voice_wait = 24.0 + randf() * 18.0
	_pet_voice.stream = _pet_call_stream(dog)
	_pet_voice_base_db = 0.0 if dog else -4.0
	_pet_voice.volume_db = _pet_voice_base_db + _sound_gain_db(SoundChannel.PET)
	_pet_voice.pitch_scale = 0.96 + float(_pet_call_index % 3) * 0.03
	_pet_voice.play()


func _pet_call_stream(dog: bool) -> AudioStream:
	var species := int(dog)
	var index: int = _pet_call_variants[species]
	_pet_call_variants[species] = 1 - index
	_pet_call_index += 1
	if dog:
		return DOG_BARK if index == 0 else DOG_YAP
	return CAT_MEOW if index == 0 else CAT_MEW


func _is_sleeping() -> bool:
	return activity == Activity.SLEEP


func _reset_snore() -> void:
	_snore_voice.stop()
	_snore_wait = -1.0
	if theme == Themes.Style.APARTMENT and _is_sleeping() and resident.character == ResidentArt.Character.BOY and randf() < BOY_SNORE_CHANCE:
		_snore_wait = randf_range(5.0, 12.0)


func _tick_snore(delta: float) -> void:
	if _snore_wait < 0.0 or not _active or not _action_sounds or watching_fireworks or route.is_moving():
		return
	_snore_wait -= delta
	if _snore_wait <= 0.0:
		_snore_wait = -1.0
		_snore_voice.play()


func _resident_resting() -> bool:
	return activity in [Activity.REST, Activity.SLEEP]


func _sync_pet_sleep() -> void:
	var resting := _resident_resting()
	# Keep pets awake for the walk-over and the petting pose itself.
	if resting and (route.is_moving() or _pet_visit != null or _pet_caller != null):
		return
	if _is_full_apartment():
		_sync_apartment_pet_sleep(apartment_cat, resting)
		_sync_apartment_pet_sleep(apartment_dog, resting)
	elif layout == Layout.STRIP and theme == Themes.Style.APARTMENT:
		mini_cat.set_asleep(resting, mini_cat.route.position)
		mini_dog.set_asleep(resting, mini_dog.route.position)


func _sync_apartment_pet_sleep(pet: ApartmentPet, resting: bool) -> void:
	if pet.is_sleeping() == resting:
		return
	if not resting:
		pet.set_asleep(false)
		return
	var on_bed := randi_range(0, 1)
	var species := int(pet.is_dog())
	var spot: Vector2 = PET_NAP_SPOTS[species][on_bed]
	pet.set_asleep(true, spot, PET_BED_LANDINGS[species] if on_bed == 1 else Vector2.INF)

func _advance_slow_weather() -> void:
	var now := Time.get_ticks_msec()
	if _weather_animates() and not _weather_needs_frames():
		# A tick after a long pause must not make the clouds jump.
		_weather_seconds += minf((now - _weather_stamp) / 1000.0, 1.0)
	_weather_stamp = now


func block(x: int, y: int, width: int, height: int, color: Color) -> void:
	if _background_pixels == null:
		draw_rect(Rect2(x, y, width, height), color)
		return
	var rect := _backdrop_rect(Rect2i(x, y, width, height))
	if color.a >= 1.0:
		_background_pixels.fill_rect(rect, color)
	else:
		var tint := Image.create_empty(rect.size.x, rect.size.y, false, Image.FORMAT_RGBA8)
		tint.fill(color)
		_background_pixels.blend_rect(tint, Rect2i(Vector2i.ZERO, rect.size), rect.position)


func _draw() -> void:
	var key := _backdrop_key()
	if not _backdrops.has(key):
		_backdrops[key] = ImageTexture.create_from_image(_compose_backdrop(key))
	var size := layout_size(layout, theme)
	draw_texture_rect(_backdrops[key], Rect2(Vector2.ZERO, Vector2(size)), false, _ambient_tint())
	if theme == Themes.Style.OFFICE:
		office.paint(self, size)
		_draw_scene_hover()
		return
	if layout == Layout.ROOM:
		if not _wall_clock_covered:
			_wall_clock.paint(self, _girl_apartment(), _ambient_tint())
		_draw_window_weather(ROOM_WINDOW)
		_draw_apartment()
	else:
		_draw_apartment_compact()
	_draw_scene_hover()
	if _greeted_pet != null:
		_draw_pet_greeting()


func _draw_scene_hover() -> void:
	if _scene_hover == SceneTouch.NONE:
		return
	var cup := _scene_hover == SceneTouch.MUG
	if cup and not _can_sip_at_desk():
		return
	var bounds := _desk_mug_touch_rect() if cup else _desk_lamp_touch_rect(int(_scene_hover == SceneTouch.RIGHT_LAMP))
	var center := Vector2(bounds.get_center().x, bounds.end.y + 0.8)
	var half_width := bounds.size.x * (0.5 if cup else 0.29)
	var left := center - Vector2(half_width, 0)
	var right := center + Vector2(half_width, 0)
	draw_line(left, right, Color("#674e3d99"), 1.35, true)
	draw_line(left, right, Color("#fff2cce8"), 0.65, true)


func _draw_pet_greeting() -> void:
	var progress := _greeted_pet.greeting / GREETING_SECONDS
	var heart := _scene_pet_foot(_greeted_pet) - Vector2(0, 15 + 5 * progress)
	var ink := Color("#e89b9a")
	ink.a = smoothstep(0.0, 0.12, progress) * (1.0 - smoothstep(0.60, 1.0, progress))
	draw_circle(heart - Vector2(1, 0), 1.35, ink)
	draw_circle(heart + Vector2(1, 0), 1.35, ink)
	draw_colored_polygon(PackedVector2Array([heart + Vector2(-2.2, 0.4),
		heart + Vector2(2.2, 0.4), heart + Vector2(0, 2.8)]), ink)


func _ambient_tint() -> Color:
	if theme == Themes.Style.APARTMENT and _is_sleeping() and Atmosphere.lamp_period(period):
		return Lighting.SLEEP_AMBIENT
	return Color.WHITE


static func layout_size(mode: int, room_theme := Themes.Style.APARTMENT) -> Vector2i:
	if mode == Layout.STRIP and room_theme == Themes.Style.OFFICE:
		return OfficeArt.COMPACT_CANVAS_SIZE
	return LAYOUT_SIZES[mode]


func _backdrop_key() -> int:
	if layout == Layout.ROOM:
		return FULL_BACKDROP
	var action := office_presentation_area() if theme == Themes.Style.OFFICE else _activity_furnishing()
	return action + DUO_BACKDROP_START if layout == Layout.DUO else action


func _activity_furnishing() -> int:
	if theme == Themes.Style.APARTMENT:
		if watching_fireworks:
			return Activity.IDLE
		if Apartment.uses_desk(activity, apartment_pose):
			return Activity.WORK
		if Apartment.uses_bed(activity, apartment_pose):
			return Activity.REST
		return Activity.IDLE if activity == Activity.IDLE else Activity.VIDEO
	match activity:
		Activity.SLEEP, Activity.IDLE, Activity.MUSIC:
			return Activity.REST
	return activity


func _compose_backdrop(key: int) -> Image:
	var mode := Layout.ROOM if key == FULL_BACKDROP else (
		Layout.DUO if key >= DUO_BACKDROP_START else Layout.STRIP)
	var size := layout_size(mode, theme)
	var action := key - DUO_BACKDROP_START if mode == Layout.DUO else key
	if theme == Themes.Style.OFFICE:
		return OfficeArt.backdrop(size, BACKDROP_DENSITY, window_condition, period, lights_on,
			int(desk_lamp_on(0)) | (int(desk_lamp_on(1)) << 1), action)
	_background_pixels = Image.create_empty(size.x * BACKDROP_DENSITY, size.y * BACKDROP_DENSITY, false, Image.FORMAT_RGBA8)
	if key == FULL_BACKDROP:
		_full_backdrop()
		_cache_window_mask(key, ROOM_WINDOW)
	else:
		_compact_apartment_backdrop(mode, action)
		_cache_window_mask(key, DUO_WINDOW if mode == Layout.DUO else STRIP_WINDOW)
	var image := _background_pixels
	_background_pixels = null
	return image


func _full_backdrop() -> void:
	var boy_apartment := not _girl_apartment()
	var frame := WALNUT_FRAME if boy_apartment else CREAM_FRAME
	_apartment_shell(_palette.wall, frame)
	if boy_apartment:
		_soft_lamp_glow(Vector2(54, 44), Vector2(19, 17), Color("#a9ddff"), 0.20)
		_soft_lamp_glow(Vector2(167, 54), Vector2(14, 16), Color("#91dffe"), 0.22)
	else:
		_soft_lamp_glow(Vector2(54, 44), Vector2(19, 17), Color("#ffd89e"), 0.23)
		_soft_lamp_glow(Vector2(172, 49), Vector2(16, 17), Color("#ffc579"), 0.25)
	_window(ROOM_WINDOW)
	if _girl_apartment():
		_furnish(&"girl_shelf", Rect2i(14, 9, 43, 16))
	else:
		_furnish(&"boy_shelf", Rect2i(17, 9, 37, 18))
	var botanical_decor := resident.character == ResidentArt.Character.GIRL
	_apartment_desk_prints(Rect2i(66, 19, 55, 23))
	if botanical_decor:
		_furnish(&"moonlit_hills", Rect2i(24, 31, 15, 17))
	else:
		_furnish(&"boy_orbit_print", Rect2i(24, 32, 16, 16))
	_furnish(&"girl_pendant" if _girl_apartment() else &"boy_pendant", Rect2i(42, 27, 20, 15))
	_paint_wall_pack()
	_floor(APARTMENT_FRAME_SIDE, APARTMENT_FLOOR_Y, FULL_SIZE.x - APARTMENT_FRAME_SIDE * 2,
		APARTMENT_FLOOR_HEIGHT, boy_apartment)
	_apartment_frame_floor(frame, boy_apartment)
	_draw_apartment_desk_furniture(Apartment.DESK)
	if boy_apartment:
		_furnish(&"boy_bookcase", Rect2i(128, 30, 29, 48))
		_furnish(&"boy_lamp_cabinet", Rect2i(162, 45, 20, 33))
	else:
		_furnish(&"girl_bookcase", Rect2i(126, 30, 35, 48))
		_furnish(&"apartment_lamp", Apartment.LAMP_CABINET, Color(_palette.lamp, 0.13))
	_furnish(&"botanical_rug" if botanical_decor else &"rug", Rect2i(108, 76, 66, 10))
	_apartment_desk_plant(Vector2i(115, 77), 13)
	_draw_apartment_tv(Apartment.TELEVISION)
	_apartment_tv_plant(Rect2i(263, 50, 11, 34))


func _mini_apartment_floor(action: int) -> Rect2i:
	var left: int
	var right: int
	match action:
		Activity.WORK:
			var desk: Rect2i = APARTMENT_DESKS[Layout.STRIP]
			left = desk.position.x
			right = desk.end.x + 1 + MINI_DESK_PLANT_WIDTH
		Activity.REST:
			var bed: Rect2 = COMPACT_BEDS[0]
			left = int(bed.position.x)
			right = int(bed.end.x)
		Activity.IDLE:
			left = STRIP_WINDOW.position.x
			right = STRIP_WINDOW.end.x
		_:
			left = APARTMENT_SOFAS[Layout.STRIP].position.x
			right = maxi(_apartment_tv_area(APARTMENT_TVS[Layout.STRIP]).end.x, MINI_TV_PLANT.end.x)
	return Rect2i(left - 4, 39, right - left + 8, 9)


func _compact_apartment_backdrop(mode: Layout, action: int) -> void:
	var duo := mode == Layout.DUO
	if action == Activity.IDLE:
		_window(DUO_WINDOW if duo else STRIP_WINDOW)
	if not duo:
		var floor := _mini_apartment_floor(action)
		_apartment_floor(floor.position.x, floor.position.y, floor.size.x, floor.size.y, not _girl_apartment())
	match action:
		Activity.WORK:
			var desk: Rect2i = APARTMENT_DESKS[mode]
			_draw_apartment_desk_furniture(desk)
			_apartment_desk_plant(Vector2i(desk.end.x + (3 if duo else 1), desk.end.y - 1),
				11 if duo else MINI_DESK_PLANT_WIDTH)
		Activity.REST:
			var sconce := &"girl_pendant" if _girl_apartment() else &"boy_pendant"
			_furnish(sconce, Rect2i(35, 2, 15, 11) if duo else Rect2i(77, 2, 17, 12))
		Activity.VIDEO:
			_draw_apartment_tv(APARTMENT_TVS[mode])
			_apartment_tv_plant(Rect2i(76, 22, 8, 26) if duo else MINI_TV_PLANT)


func _apartment_desk_plant(base: Vector2i, width: int) -> void:
	var girl := _girl_apartment()
	var height := roundi(width * (15.0 if girl else 16.0) / 13.0)
	_furnish(&"girl_floor_bouquet" if girl else &"boy_desk_plant",
		Rect2i(base - Vector2i(0, height), Vector2i(width, height)))


func _apartment_tv_plant(area: Rect2i) -> void:
	_furnish(&"girl_tv_plant" if _girl_apartment() else &"boy_tv_plant", area)


func _apartment_desk_prints(area: Rect2i) -> void:
	_furnish(&"botanical_prints" if _girl_apartment() else &"posters", area)


func _apartment_tv_area(area: Rect2i) -> Rect2i:
	var fit := area.grow_individual(-4, -6, -3, 0)
	if area == Apartment.TELEVISION:
		# Translate the complete sprite so its recessed foot meets the rear floorboard.
		fit.position.y += 3
	return fit


func _draw_apartment_tv(area: Rect2i) -> void:
	var asset := &"girl_tv" if _girl_apartment() else &"boy_tv"
	var ground_cabinet := area == Apartment.TELEVISION
	area = _apartment_tv_area(area)
	if _background_pixels != null:
		if ground_cabinet:
			_paint_console_contact(area)
		_furnish(asset, area)
	else:
		var overlay_size := area.size * BACKDROP_DENSITY * 2
		draw_texture_rect(_furnishings.overlay_texture(asset, overlay_size), Rect2(area), false, _ambient_tint())


func _paint_console_contact(area: Rect2i) -> void:
	var floor_top := APARTMENT_FLOOR_Y * BACKDROP_DENSITY
	var trim_top := (APARTMENT_FLOOR_Y + APARTMENT_FLOOR_HEIGHT - 3) * BACKDROP_DENSITY
	var radius := Vector2(2.6, 0.85) * BACKDROP_DENSITY
	var shade := Color("#412923")
	for foot: Vector2 in APARTMENT_TV_FEET:
		var center := (Vector2(area.position) + Vector2(area.size) * foot) * BACKDROP_DENSITY
		var first := Vector2i((center - radius).floor())
		var last := Vector2i((center + radius).ceil())
		for y in range(maxi(first.y, floor_top), mini(last.y, trim_top)):
			for x in range(first.x, last.x):
				var distance := ((Vector2(x + 0.5, y + 0.5) - center) / radius).length_squared()
				if distance < 1.0:
					var floor_pixel := _background_pixels.get_pixel(x, y)
					_background_pixels.set_pixel(x, y, floor_pixel.lerp(shade, (1.0 - distance) * 0.55))


func _draw_apartment_desk_furniture(desk: Rect2i) -> void:
	var girl := _girl_apartment()
	var props := [
		[&"girl_desk" if girl else &"boy_desk", desk],
		[&"apartment_desk_books" if girl else &"boy_desk_books", _apartment_desk_rect(desk, APARTMENT_DESK_BOOKS)],
	]
	for prop: Array in props:
		var asset: StringName = prop[0]
		var rect: Rect2i = prop[1]
		_furnish(asset, rect)
	var pad := mouse_pad_for(_apartment_mouse_rect(desk, Vector2.ZERO), APARTMENT_MOUSE_PAD_SCALE)
	var pad_asset := &"apartment_mouse_pad" if girl else &"boy_mouse_pad"
	var pixels := Rect2i((pad.position * BACKDROP_DENSITY).round(), (pad.size * BACKDROP_DENSITY).round())
	_furnishings.paint(_background_pixels, pad_asset, pixels, Color.TRANSPARENT, 1.0, lights_on)
	var shade := _apartment_desk_rect(desk, APARTMENT_DESK_LAMP)
	var lit := desk_lamp_on(0)
	if lit:
		var factor := float(desk.size.y) / Apartment.DESK.size.y
		_blend_lamp_glow(Vector2(shade.get_center()) + Vector2(-8, 6) * factor,
			Vector2(24, 13) * factor, Color("#ffe0a2"), 0.48)
	_furnishings.paint(_background_pixels, &"girl_desk_lamp" if girl else &"boy_desk_lamp",
		_backdrop_rect(shade), Color.TRANSPARENT, 1.0, lit)


static func _apartment_desk_rect(desk: Rect2i, prop: Rect2i) -> Rect2i:
	var scale := Vector2(desk.size) / Vector2(Apartment.DESK.size)
	return Rect2i(desk.position + Vector2i((Vector2(prop.position - Apartment.DESK.position) * scale).round()),
		Vector2i((Vector2(prop.size) * scale).round()))


static func apartment_laptop_screen(mode: int, girl: bool) -> Rect2:
	var desk: Rect2i = APARTMENT_DESKS[mode]
	var interior := Apartment.GIRL_SCREEN_INTERIOR if girl else Apartment.BOY_SCREEN_INTERIOR
	var source := Apartment.GIRL_LAPTOP_REGION if girl else Apartment.BOY_LAPTOP_REGION
	var laptop := _apartment_laptop_area(desk, girl)
	var scale := laptop.size / source.size
	return Rect2(laptop.position + (interior.position - source.position) * scale, interior.size * scale)


static func _apartment_laptop_area(desk: Rect2i, girl: bool) -> Rect2:
	var tabletop := Vector2(desk.size)
	var size := tabletop * (Apartment.GIRL_LAPTOP_SIZE if girl else Apartment.BOY_LAPTOP_SIZE)
	var base := Vector2(desk.position) + tabletop * Apartment.LAPTOP_BASE
	return Rect2(base - size * Vector2(0.5, 1.0), size)


func _draw_apartment_laptop(desk: Rect2i) -> void:
	var girl := _girl_apartment()
	if _apartment_laptop_texture == null:
		_apartment_laptop_texture = load(Apartment.GIRL_LAPTOP if girl else Apartment.BOY_LAPTOP) as Texture2D
	var texture := _apartment_laptop_texture
	var region := _apartment_laptop_source(texture, girl)
	draw_texture_rect_region(texture, _apartment_laptop_area(desk, girl), region, _ambient_tint())


static func _apartment_laptop_source(texture: Texture2D, girl: bool) -> Rect2:
	var source := Apartment.GIRL_LAPTOP_REGION if girl else Apartment.BOY_LAPTOP_REGION
	var original_size := Apartment.GIRL_LAPTOP_SOURCE_SIZE if girl else Apartment.BOY_LAPTOP_SOURCE_SIZE
	var scale := texture.get_size() / original_size
	return Rect2(source.position * scale, source.size * scale)


static func _apartment_desk_seat(desk: Rect2i) -> Vector2:
	return Vector2(desk.position.x + desk.size.x * 0.5, desk.end.y)


func _apartment_mouse_rect(desk: Rect2i, nudge: Vector2) -> Rect2:
	var factor := float(desk.size.y) / Apartment.DESK.size.y
	var size := Vector2(2.45, MOUSE_SIZE.y) * factor
	var laptop_right := _apartment_laptop_area(desk, _girl_apartment()).end.x
	var center_x := laptop_right + size.x * APARTMENT_MOUSE_PAD_SCALE.x * 0.5 + 0.28
	var grip := Vector2(center_x, desk.end.y + _mouse_wrist().y * factor)
	return Rect2(grip + nudge * factor - size * MOUSE_GRIP, size)


func _mouse_arm_pivot() -> Vector2:
	return GIRL_MOUSE_FOREARM if resident.character == ResidentArt.Character.GIRL else BOY_MOUSE_FOREARM


func _mouse_wrist() -> Vector2:
	return GIRL_MOUSE_HAND if resident.character == ResidentArt.Character.GIRL else BOY_MOUSE_HAND


func _desk_mouse_rect(foot: Vector2, factor: float, nudge: Vector2) -> Rect2:
	var size := MOUSE_SIZE * factor
	var grip := foot + (_mouse_wrist() + nudge) * factor
	return Rect2(grip - size * MOUSE_GRIP, size)


func _mouse_hand_motion(foot: Vector2, factor: float, mouse: Rect2) -> Vector2:
	var grip := (mouse.position + mouse.size * MOUSE_GRIP - foot) / factor
	var wrist := _mouse_wrist()
	if theme == Themes.Style.APARTMENT:
		return grip - wrist
	var pivot := _mouse_arm_pivot()
	var forearm := wrist - pivot
	var angle := clampf(forearm.angle_to(grip - pivot), -0.12, 0.12)
	return forearm.rotated(angle) - forearm


static func mouse_pad_for(mouse: Rect2, pad_scale := MOUSE_PAD_SCALE) -> Rect2:
	var size := mouse.size * pad_scale
	return Rect2(mouse.get_center() - size * 0.5, size)


func _draw_apartment_mouse(desk: Rect2i) -> Rect2:
	var mouse := _apartment_mouse_rect(desk, _desk_mouse_motion())
	draw_texture_rect(APARTMENT_MOUSE if _girl_apartment() else BOY_MOUSE, mouse, false)
	return mouse


func _desk_mouse_motion() -> Vector2:
	var motion := _mouse_nudge if _apartment_using_mouse() else Vector2.ZERO
	if Time.get_ticks_msec() < _click_until and _apartment_using_mouse():
		motion.y += 0.48
	return motion

func _draw_apartment_compact() -> void:
	var duo := layout == Layout.DUO
	if has_window():
		_draw_window_weather(DUO_WINDOW if duo else STRIP_WINDOW)
	var action := _activity_furnishing()
	match action:
		Activity.WORK:
			var desk: Rect2i = APARTMENT_DESKS[layout]
			_draw_apartment_desk_cup(desk)
			_draw_apartment_laptop(desk)
			_screen_display(apartment_laptop_screen(layout, _girl_apartment()), _desk_media())
			var seat := _apartment_desk_seat(desk)
			var mouse := _draw_apartment_mouse(desk)
			var factor := float(desk.size.y) / Apartment.DESK.size.y
			if desk_sip >= 0.0:
				_draw_apartment_empty_chair(seat, factor)
				_draw_apartment_desk_sip(seat + Vector2(-11.0, 2.0), factor)
			else:
				_draw_laptop_resident(seat, factor, mouse)
		Activity.REST:
			var bed := Apartment.occupied_bed_frame(apartment_pose, resident.character)
			var area: Rect2 = COMPACT_BEDS[layout - Layout.STRIP]
			draw_texture_rect(bed, area, false, _ambient_tint())
			_draw_bed_sleep_mark(area)
		Activity.IDLE:
			var foot := [Vector2(62, 44), Vector2(27, 48)][layout - Layout.STRIP] as Vector2
			var factor := 0.91 if layout == Layout.STRIP else 1.0
			if _holds_window_cup():
				_draw_apartment_window_cup(foot, factor)
			else:
				_draw_apartment_window_idle(foot, factor)
		Activity.VIDEO:
			var sofa: Rect2i = APARTMENT_SOFAS[layout]
			draw_texture_rect(Apartment.sofa_texture(resident.character), Rect2(sofa), false)
			_draw_lounge_resident(sofa)
			if activity in [Activity.VIDEO, Activity.GAME]:
				_tv_display(APARTMENT_TVS[layout], true)
	if duo:
		var pet := Vector2(32 if action == Activity.VIDEO else 62, 50)
		_paint_companions(pet, false, 1, 0, 0.60, Vector2(13, 0))
	else:
		_paint_mini_pets(_mini_apartment_floor(action))


func _seated_display() -> Display:
	if _keep_laptop_on_for_pet or _fireworks_keep_screen:
		return Display.LAPTOP
	if route.is_moving() or route.position != route.goal:
		return Display.OFF
	if theme == Themes.Style.APARTMENT:
		if Apartment.uses_bed(activity, apartment_pose):
			return Display.OFF
		if route.position == Apartment.DESK_SEAT and Apartment.uses_desk(activity, apartment_pose):
			return Display.LAPTOP
		if route.position == Apartment.SOFA_ENTRY and activity in [Activity.VIDEO, Activity.GAME]:
			return Display.TELEVISION
	elif route.position == Route.DESK and activity == Activity.WORK:
		return Display.LAPTOP
	elif route.position == Route.SOFA and activity in [Activity.VIDEO, Activity.GAME]:
		return Display.TELEVISION
	return Display.OFF


func _draw_apartment() -> void:
	var visiting := _pet_visit != null
	var at_desk := not visiting and not watching_fireworks and Apartment.uses_desk(activity, apartment_pose)
	var at_bed := not visiting and not watching_fireworks and Apartment.uses_bed(activity, apartment_pose)
	var walking := route.is_moving()
	var holding_cup := _holds_window_cup()
	var behind_lounge := walking and route.position.y < Apartment.SOFA.end.y and (
		route.position.x >= Apartment.WINDOW_STAND.x and route.position.x <= Apartment.WINDOW_PASSAGE)
	if behind_lounge:
		_draw_apartment_walker()
		_draw_apartment_tv(Apartment.TELEVISION)
	elif holding_cup:
		_draw_apartment_window_cup()
	elif _apartment_stands_at_window():
		# Idle from anywhere but the desk arrives empty-handed; still show the standing pose.
		_draw_apartment_window_idle()
	if not _apartment_carrying_cup:
		_draw_apartment_desk_cup(Apartment.DESK)
	draw_texture_rect(Apartment.sofa_texture(resident.character), Rect2(Apartment.SOFA), false, _ambient_tint())
	var lying := not visiting and not walking and not watching_fireworks and Apartment.is_lying_down(activity, apartment_pose)
	var bed := Apartment.empty_bed_frame(resident.character)
	var bed_area := Rect2(Apartment.BED)
	if lying:
		bed = Apartment.occupied_bed_frame(Apartment.Pose.DEFAULT, resident.character)
	elif at_bed and not walking:
		bed = Apartment.occupied_bed_frame(apartment_pose, resident.character)
		if resident.character == ResidentArt.Character.BOY:
			bed_area = bed_area.grow_individual(0, 1, 0, 0)
	draw_texture_rect(bed, bed_area, false, _ambient_tint())
	_draw_apartment_laptop(Apartment.DESK)
	match _seated_display():
		Display.LAPTOP:
			_screen_display(apartment_laptop_screen(Layout.ROOM, _girl_apartment()), _desk_media())
		Display.TELEVISION:
			_tv_display(Apartment.TELEVISION, true)
	var desk_seat := Apartment.DESK_SEAT
	var mouse := _draw_apartment_mouse(Apartment.DESK)
	if walking or not at_desk or desk_sip >= 0.0:
		_draw_apartment_empty_chair(desk_seat)

	if not walking:
		if at_desk:
			if desk_sip >= 0.0:
				_draw_apartment_desk_sip(desk_seat + Vector2(-15.0, 4.0))
			else:
				_draw_laptop_resident(desk_seat, 1.0, mouse)
		elif lying:
			_draw_bed_sleep_mark(bed_area)
		elif not visiting and not watching_fireworks and not at_bed and activity in [Activity.VIDEO, Activity.GAME, Activity.MUSIC]:
			_draw_lounge_resident()

	_draw_pet_bowls()
	_draw_apartment_floor_actors((walking and not behind_lounge) or (visiting and not walking))
	_draw_occupied_bowl_rims()


func _draw_pet_bowls() -> void:
	for index in 2:
		var bowl := _bowl_rect(index == 1)
		draw_texture_rect(APARTMENT_BOWLS[index], bowl, false, _ambient_tint())
		if _bowl_fill[index] > 0.0:
			var fill := Color("#c8f0ff") if index == 1 else Color("#efa96a")
			fill.a = minf(1.0, _bowl_fill[index] * 2.0)
			draw_circle(bowl.get_center() - Vector2(1.2, 0.5), 0.65, fill)
			draw_circle(bowl.get_center() + Vector2(1.1, -0.8), 0.55, fill)


static func _bowl_rect(water: bool) -> Rect2:
	var center := ApartmentPet.WATER_BOWL if water else ApartmentPet.FOOD_BOWL
	return Rect2(center - Vector2(4.5, 2.5), Vector2(9, 5))


func _draw_occupied_bowl_rims() -> void:
	var cat_meal := ApartmentPet.Meal.NONE if companion == Companion.DOG else apartment_cat.current_meal()
	var dog_meal := ApartmentPet.Meal.NONE if companion == Companion.CAT else apartment_dog.current_meal()
	for meal in [ApartmentPet.Meal.FOOD, ApartmentPet.Meal.WATER]:
		if meal != cat_meal and meal != dog_meal:
			continue
		var water: bool = meal == ApartmentPet.Meal.WATER
		var bowl := ApartmentPet.WATER_BOWL if water else ApartmentPet.FOOD_BOWL
		var texture: Texture2D = APARTMENT_BOWLS[int(water)]
		var size := texture.get_size()
		draw_texture_rect_region(texture, Rect2(bowl + Vector2(-4.5, 0.15), Vector2(9, 2.35)),
			Rect2(0, size.y * 0.53, size.x, size.y * 0.47), _ambient_tint())

func _draw_apartment_floor_actors(include_resident: bool) -> void:
	var depth: Array[Vector2] = []
	if include_resident:
		depth.append(Vector2(route.position.y, 0))
	if apartment_cat.presence != ApartmentPet.Presence.HIDDEN:
		depth.append(Vector2(apartment_cat.route.position.y, 1))
	if apartment_dog.presence != ApartmentPet.Presence.HIDDEN:
		depth.append(Vector2(apartment_dog.route.position.y, 2))
	depth.sort_custom(func(a: Vector2, b: Vector2) -> bool:
		return a.x < b.x if a.x != b.x else a.y < b.y)
	var clip_x := Vector2(APARTMENT_FRAME_SIDE, FULL_SIZE.x - APARTMENT_FRAME_SIDE)
	for actor in depth:
		match int(actor.y):
			0:
				if route.is_moving():
					_draw_apartment_walker()
				else:
					_draw_pet_visit_pose()
			1:
				apartment_pet_play.paint(self, pet_art, false, beat, clip_x)
			2:
				apartment_pet_play.paint(self, pet_art, true, beat, clip_x)


func _draw_pet_visit_pose() -> void:
	var foot := route.position
	FootContact.paint(self, foot, 14.0)
	var frame: Texture2D = PETTING_FRAMES[resident.character]
	var pet_ready := not _pet_visit.route.is_moving()
	var dip := 0.8 if pet_ready and beat % 6 >= 3 else 0.0
	var size := Vector2(27.0, 27.0 * frame.get_height() / frame.get_width() - dip)
	# The sprite reaches right; mirror it when the pet is on the resident's left.
	var facing := 1 if _pet_visit.route.position.x >= foot.x else -1
	draw_set_transform(foot, 0, Vector2(facing, 1))
	draw_texture_rect(frame, Rect2(Vector2(-size.x * 0.43, -size.y), size), false)
	draw_set_transform(Vector2.ZERO)
	if pet_ready and beat % 16 < 11:
		var point := _pet_visit.route.position + Vector2(1, -15 - beat % 16 / 4)
		draw_rect(Rect2(point + Vector2(-2, 0), Vector2(5, 2)), Color("#dc8b86"))
		draw_rect(Rect2(point + Vector2(-1, 2), Vector2(3, 1)), Color("#dc8b86"))
		draw_rect(Rect2(point + Vector2(0, 3), Vector2(1, 1)), Color("#dc8b86"))
		draw_rect(Rect2(point, Vector2(1, 1)), Color("#f4c1a7"))


func _draw_apartment_walker() -> void:
	FootContact.paint(self, route.position, 14.0)
	var mug: Texture2D = ApartmentWater.MUGS[resident.character] if _apartment_carrying_cup else null
	resident.paint(self, route.position, activity, route.facing, beat, true,
		route.distance_walked, 1.0, route.direction(), 0.0, false, mug)


func _draw_laptop_resident(foot := Apartment.DESK_SEAT, factor := 1.0, mouse := Rect2()) -> void:
	draw_set_transform(foot, 0.0, Vector2.ONE * factor)
	var reaching := mouse.has_area() and _apartment_using_mouse()
	var girl := resident.character == ResidentArt.Character.GIRL
	var frame := _laptop_resident_frame(reaching)
	var wrist_motion := _mouse_hand_motion(foot, factor, mouse) if reaching else Vector2.ZERO
	var hands := Vector2(1.45, 0.80) if _desk_input_beat == 2 else Vector2(0.80, 1.45)
	var keystroke := hands * clampf((_key_until - Time.get_ticks_msec()) / 115.0, 0.0, 1.0)
	if reaching:
		keystroke.y = 0.0
	if girl:
		_draw_desk_body(frame, Rect2(-11, -34, 22, 34), 0, wrist_motion, keystroke)
	else:
		_draw_boy_at_laptop(frame, wrist_motion, keystroke)
	draw_set_transform(Vector2.ZERO)
	if work_music:
		_activity_marks(foot, factor)


func _laptop_resident_frame(reaching: bool) -> Texture2D:
	var headphones := work_music or apartment_pose in [Apartment.Pose.DESK_GAME, Apartment.Pose.DESK_MUSIC]
	return Apartment.desk_input_frame(_desk_input_beat if _desk_is_typing() else 0,
		resident.character, reaching, headphones)


func _draw_boy_at_laptop(frame: Texture2D, wrist_motion: Vector2, keystroke: Vector2) -> void:
	var source := frame.get_size()
	var origin := Vector2(-9, -31)
	var center := origin.x + 9.5
	# Scale the hair to the standing pose and taper back to the original neck.
	# The shoulders, hands, and chair keep their positions relative to the laptop.
	var rows := [Vector3(0, -3.5, 12.5), Vector3(70, 8, 12.5), Vector3(84, 10.5, 9.5)]
	for i in range(rows.size() - 1):
		var top: Vector3 = rows[i]
		var bottom: Vector3 = rows[i + 1]
		var points := PackedVector2Array([
			Vector2(center - top.z, origin.y + top.y), Vector2(center + top.z, origin.y + top.y),
			Vector2(center + bottom.z, origin.y + bottom.y), Vector2(center - bottom.z, origin.y + bottom.y),
		])
		var uv := PackedVector2Array([
			Vector2(0, top.x / source.y), Vector2(1, top.x / source.y),
			Vector2(1, bottom.x / source.y), Vector2(0, bottom.x / source.y),
		])
		draw_polygon(points, PackedColorArray([Color.WHITE]), uv, frame)
	_draw_desk_body(frame, Rect2(origin + Vector2(0, 10.5), Vector2(19, 20.5)), 84, wrist_motion, keystroke)


# Columns mark each palm and the fixed shoulder seam in the source sprite.
static func _desk_hand_columns(girl: bool, reaching: bool) -> Vector4:
	var columns := Vector4(29, 46, 103, 119) if girl else Vector4(37, 53, 79, 93)
	if reaching:
		columns.z = 90 if girl else 92
		columns.w = 114 if girl else 119
	return columns


static func _desk_hand_offset(x: float, columns: Vector4, keystroke: Vector2) -> Vector2:
	var left_hand := 1.0 - smoothstep(columns.x, columns.y, x)
	var right_hand := smoothstep(columns.z, columns.w, x)
	return Vector2(0, keystroke.x * left_hand + keystroke.y * right_hand)


func _draw_desk_body(frame: Texture2D, area: Rect2, first_row: int, wrist_motion: Vector2, keystroke: Vector2) -> void:
	var source := frame.get_size()
	var body := Rect2(0, first_row, source.x, source.y - first_row)
	if wrist_motion.is_zero_approx() and keystroke.is_zero_approx():
		draw_texture_rect_region(frame, area, body)
		return
	# Deform the keyboard hands using each character's pose while leaving the torso and chair fixed.
	var girl := resident.character == ResidentArt.Character.GIRL
	var reaching := not wrist_motion.is_zero_approx()
	var columns := _desk_hand_columns(girl, reaching)
	var scale := area.size / body.size
	var origin := area.position - body.position * scale
	var move_right := reaching or keystroke.y > 0.0
	var left := columns.y if keystroke.x > 0.0 else 0.0
	var right := columns.z if move_right else source.x
	var strips: Array[Vector2] = []
	if keystroke.x > 0.0:
		strips.append_array([Vector2(0, columns.x), Vector2(columns.x, columns.y)])
	var fixed_origin := body.position + Vector2(left, 0)
	var fixed_size := Vector2(right - left, body.size.y)
	draw_texture_rect_region(frame, Rect2(origin + fixed_origin * scale, fixed_size * scale),
		Rect2(fixed_origin, fixed_size))
	if move_right:
		strips.append_array([Vector2(columns.z, columns.w), Vector2(columns.w, source.x)])
	var rows := [first_row, 101, 111, 126, 138, 151, int(source.y)] if girl else (
		[first_row, 89, 104, 114, 128, 151, int(source.y)])
	var weights := [0.0, 0.0, 1.0, 1.0, 0.20, 0.0, 0.0] if girl else (
		[0.0, 1.0, 1.0, 0.55, 0.08, 0.0, 0.0])
	if reaching and theme == Themes.Style.APARTMENT:
		# The shoulder and wrist share one sprite. Keep the palm intact and anchor the chair.
		rows = [first_row, 95, 105, 122, 136, 151, int(source.y)] if girl else (
			[first_row, 90, 98, 118, 130, 145, int(source.y)])
		weights = [0.0, 0.0, 1.0, 1.0, 0.35, 0.0, 0.0] if girl else [0.0, 0.0, 1.0, 1.0, 0.32, 0.0, 0.0]
	elif reaching:
		rows = [first_row, 101, 111, 126, 164, int(source.y)] if girl else (
			[first_row, 89, 104, 150, int(source.y)])
		weights = [0.0, 0.0, 1.0, 1.0, 0.0, 0.0] if girl else [0.0, 1.0, 1.0, 0.0, 0.0]
	for row in range(rows.size() - 1):
		for column: Vector2 in strips:
			var uv := PackedVector2Array([Vector2(column.x, rows[row]), Vector2(column.y, rows[row]),
				Vector2(column.y, rows[row + 1]), Vector2(column.x, rows[row + 1])])
			var points := PackedVector2Array()
			for corner in uv.size():
				var point := uv[corner]
				var edge := row if corner < 2 else row + 1
				var influence: float = weights[edge]
				var motion := _desk_hand_offset(point.x, columns, keystroke)
				if reaching:
					motion += wrist_motion * smoothstep(columns.z, columns.w, point.x)
				points.append(origin + point * scale + motion * influence)
				uv[corner] = point / source
			draw_polygon(points, PackedColorArray([Color.WHITE]), uv, frame)


func _apartment_cup_spot(desk: Rect2i) -> Rect2i:
	return _apartment_desk_rect(desk, APARTMENT_DESK_CUP)


func _draw_apartment_desk_cup(desk: Rect2i) -> void:
	if desk_sip < 0.0:
		ApartmentWater.paint_on_desk(self, resident.character, _apartment_cup_spot(desk), _ambient_tint())


func _draw_apartment_empty_chair(seat: Vector2, factor := 1.0) -> void:
	draw_texture_rect(EMPTY_CHAIR, Rect2(seat - Vector2(7, 18) * factor, Vector2(14, 18) * factor), false)


func _draw_apartment_desk_sip(foot: Vector2, factor := 1.0) -> void:
	_draw_apartment_window_cup(foot, factor, ApartmentWater.FIRST_SIP - 0.1 + desk_sip)


func _draw_apartment_window_cup(foot := Apartment.WINDOW_STAND, factor := 1.0,
		elapsed := -1.0) -> void:
	FootContact.paint(self, foot, 11.0 * factor)
	draw_set_transform(foot, _window_look_angle() if elapsed < 0.0 else 0.0)
	ApartmentWater.paint_at_window(self, resident.character, Vector2.ZERO, factor,
		_window_cup_seconds if elapsed < 0.0 else elapsed)
	draw_set_transform(Vector2.ZERO)


func _draw_apartment_window_idle(foot := Apartment.WINDOW_STAND, factor := 1.0) -> void:
	FootContact.paint(self, foot, 11.0 * factor)
	var frame: Texture2D = EMPTY_WINDOW_POSES[resident.character]
	var size := (frame.get_size() * (ResidentArt.STANDING_HEIGHT * factor / frame.get_height())).round()
	draw_set_transform(foot, _window_look_angle())
	draw_texture_rect(frame, Rect2(-Vector2(roundf(size.x * 0.5), size.y), size), false)
	draw_set_transform(Vector2.ZERO)


func _draw_window_coffee(foot := Apartment.WINDOW_STAND, factor := 1.0) -> void:
	FootContact.paint(self, foot, 11.0)
	var frame := Apartment.coffee_frame(resident.character)
	var size := (frame.get_size() * (ResidentArt.STANDING_HEIGHT * factor / frame.get_height())).round()
	var origin := foot - Vector2(roundf(size.x * 0.54), size.y)
	draw_texture_rect(frame, Rect2(origin, size), false)
	var drift := (beat % 16) / 16.0
	var steam := origin + size * Vector2(0.84, 0.365) + Vector2(drift, -drift * 4.0)
	draw_polyline(PackedVector2Array([steam, steam + Vector2(0.8, -1.4),
		steam + Vector2(0.1, -2.8)]), Color(1, 0.94, 0.83, 0.65 * (1.0 - drift)), 0.55)


func _draw_lounge_resident(sofa := Apartment.SOFA) -> void:
	var frame := Apartment.lounge_frame(activity, resident.character)
	var scale := sofa.size.x / float(Apartment.SOFA.size.x)
	var seat := Vector2(sofa.position) + Vector2(20, 27) * scale
	var size := (frame.get_size() * (35.0 * scale / frame.get_height())).round()
	var origin := seat - Vector2(7, 31) * scale
	draw_texture_rect(frame, Rect2(origin, size), false)
	_repaint_apartment_arm(sofa)
	_activity_marks(seat, 0.83)


func _repaint_apartment_arm(sofa: Rect2i) -> void:
	var uv := PackedVector2Array()
	var vertices := PackedVector2Array()
	var arm: Array = Apartment.GIRL_SOFA_ARM if resident.character == ResidentArt.Character.GIRL else Apartment.SOFA_ARM
	for point: Vector2 in arm:
		uv.append(point / Vector2(Apartment.SOFA.size))
		vertices.append(Vector2(sofa.position) + point * Vector2(sofa.size) / Vector2(Apartment.SOFA.size))
	draw_polygon(vertices, PackedColorArray([Color.WHITE]), uv, Apartment.sofa_texture(resident.character))


static func _mini_pet_floor_offset(foot: Vector2, floor: Rect2i) -> Vector2:
	if not floor.has_area():
		return Vector2.ZERO
	var ground_x := lerpf(floor.position.x + 9.0, floor.end.x - 9.0, foot.x / COMPACT_SIZE.x)
	return Vector2(ground_x - foot.x, 0)


func _paint_mini_pets(floor := Rect2i()) -> void:
	var clip_x := Vector2(floor.position.x, floor.end.x) if floor.has_area() else Vector2.INF
	for pet in [mini_cat, mini_dog]:
		if pet.presence != ApartmentPet.Presence.HIDDEN:
			pet.paint(self, pet_art, beat, 1.08, _mini_pet_floor_offset(pet.route.position, floor), clip_x)


func _paint_companions(foot: Vector2, moving: bool, facing: int, gait: int, size: float,
		pair_spacing := Vector2(16, 0)) -> void:
	var pose := Activity.SLEEP if activity in [Activity.REST, Activity.SLEEP] else Activity.VIDEO
	if companion != Companion.DOG:
		pet_art.paint(self, foot, false, pose, facing, beat, moving, gait, size)
	if companion != Companion.CAT:
		var offset := pair_spacing if companion == Companion.BOTH else Vector2.ZERO
		pet_art.paint(self, foot + offset, true, pose, facing, beat, moving, gait, size)


func _draw_bed_sleep_mark(bed: Rect2) -> void:
	if _is_sleeping() and beat % 16 < 11:
		var position := bed.position + bed.size * Vector2(0.45, 0.055)
		position.y -= (beat % 16) * 0.12
		draw_texture_rect(SLEEP_MARK, Rect2(position, Vector2(7, 5.25)), false)


func _activity_marks(foot: Vector2, size: float) -> void:
	var x := roundi(foot.x + 10 * size)
	var music := activity == Activity.MUSIC or (activity == Activity.WORK and work_music)
	var y := maxi(2, roundi(foot.y - (43 if music else 25) * size) - (beat / 4) % 3)
	if music:
		draw_texture_rect(MUSIC_NOTE, Rect2(x, y, 11, 10), false)
	elif activity == Activity.SLEEP and beat % 16 < 12:
		draw_texture_rect(SLEEP_MARK, Rect2(foot.x + 4 * size, y, 8 * size, 6 * size), false)


func _apartment_shell(wall: Color, frame: Array[Color]) -> void:
	var canvas_width := _background_pixels.get_width()
	var top := APARTMENT_FRAME_TOP * BACKDROP_DENSITY
	var side := APARTMENT_FRAME_SIDE * BACKDROP_DENSITY
	var shoulder := APARTMENT_FRAME_SHOULDER * BACKDROP_DENSITY
	var floor_top := APARTMENT_FLOOR_Y * BACKDROP_DENSITY
	for inset in range(frame.size() + 1):
		var color := wall if inset == frame.size() else frame[inset]
		# A 45-degree edge needs a larger horizontal inset to keep the trim the same thickness.
		var diagonal := shoulder + roundi(float(inset) * sqrt(2.0))
		for row in range(top + inset, floor_top):
			var left := side + maxi(inset, diagonal - (row - top))
			_background_pixels.fill_rect(Rect2i(left, row, canvas_width - left * 2, 1), color)
	block(9, FULL_SIZE.y - 15, FULL_SIZE.x - 18, 1, wall.darkened(0.35))
	block(9, FULL_SIZE.y - 14, FULL_SIZE.x - 18, 1, Color("#bb8b68"))


func _apartment_frame_floor(frame: Array[Color], boy_apartment: bool) -> void:
	var canvas_width := _background_pixels.get_width()
	var side := APARTMENT_FRAME_SIDE * BACKDROP_DENSITY
	var floor_top := APARTMENT_FLOOR_Y * BACKDROP_DENSITY
	var threshold_top := (APARTMENT_FLOOR_Y + APARTMENT_FLOOR_HEIGHT - 3) * BACKDROP_DENSITY
	for inset in range(frame.size()):
		var left := side + inset
		var height := threshold_top - floor_top
		_background_pixels.fill_rect(Rect2i(left, floor_top, 1, height), frame[inset])
		_background_pixels.fill_rect(Rect2i(canvas_width - left - 1, floor_top, 1, height), frame[inset])
	var threshold := WALNUT_THRESHOLD if boy_apartment else CREAM_THRESHOLD
	var end_insets := [6, 5, 4, 4, 4, 6] if boy_apartment else [9, 8, 8, 8, 8, 9]
	# Clear the floor under the stepped ends so the sill silhouette stays symmetric.
	_background_pixels.fill_rect(Rect2i(0, threshold_top, canvas_width, threshold.size()), Color.TRANSPARENT)
	for row in range(threshold.size()):
		var left: int = end_insets[row]
		_background_pixels.fill_rect(Rect2i(left, threshold_top + row, canvas_width - left * 2, 1),
			threshold[row])


func _apartment_floor(x: int, y: int, width: int, height: int, oak_boards := false) -> void:
	_floor(x, y, width, height, oak_boards)
	var front := y + height - 3
	block(x + 1, front, width - 2, 1, Color("#b77f58"))
	block(x + 1, front + 1, width - 2, 1, Color("#7f513d"))
	block(x + 2, front + 2, width - 4, 1, Color("#49322c"))


func _soft_lamp_glow(center: Vector2, radius: Vector2, color: Color, strength: float) -> void:
	if lights_on:
		_blend_lamp_glow(center, radius, color, strength)


func _blend_lamp_glow(center: Vector2, radius: Vector2, color: Color, strength: float) -> void:
	var origin := center * BACKDROP_DENSITY
	var extent := radius * BACKDROP_DENSITY
	var first := Vector2i((origin - extent).floor()).max(Vector2i.ZERO)
	var last := Vector2i((origin + extent).ceil()).min(_background_pixels.get_size())
	for y in range(first.y, last.y):
		for x in range(first.x, last.x):
			var distance := ((Vector2(x, y) - origin) / extent).length_squared()
			if distance < 1.0:
				var wall := _background_pixels.get_pixel(x, y)
				if wall.a == 0:
					continue
				var amount := (1.0 - smoothstep(0.0, 1.0, distance)) * strength
				_background_pixels.set_pixel(x, y, wall.lerp(color, amount))


func _paint_wall_pack() -> void:
	if wall_pack == null:
		return
	var poster := wall_pack.image.duplicate() as Image
	var size := poster.get_size() * BACKDROP_DENSITY
	poster.resize(size.x, size.y, Image.INTERPOLATE_NEAREST)
	_background_pixels.blend_rect(poster, Rect2i(Vector2i.ZERO, size),
		wall_pack.origin * BACKDROP_DENSITY)


func _floor(x: int, y: int, width: int, height: int, oak_boards: bool) -> void:
	block(x, y, width, height, INK)
	var floor_color: Color = _palette.floor
	var boards := Rect2i(x + 2, y + 1, width - 4, height - 3)
	var board_tint := Color(floor_color, 0.30)
	var rear_highlight := GOLD
	if oak_boards:
		board_tint = Color(floor_color.lerp(Color("#c4a372"), 0.80), 0.65)
		rear_highlight = Color("#c59b66")
	_furnish(&"floor", boards, board_tint)
	block(x + 2, y + 1, width - 4, 1, Color(rear_highlight, 0.62))
	block(x + 2, y + height - 3, width - 4, 2, Color(WOOD, 0.68))


func _window(frame: Rect2i) -> void:
	var curtain_window := theme == Themes.Style.APARTMENT
	var glass := frame.grow(-4)
	if curtain_window:
		var size := Vector2(frame.size)
		var opening: Rect2 = WindowScene.OPEN_FRAME[0]
		var start := Vector2i((opening.position * size).floor())
		var finish := Vector2i((opening.end * size).ceil())
		glass = Rect2i(frame.position + start, finish - start)
	var tint := WindowScene.glass_tint(window_condition)
	var scenery: StringName = SKY_ART[period]
	if window_condition in [Conditions.SNOW, Conditions.SLEET]:
		scenery = SNOW_SCENERY[period]
		tint.a *= 0.36
	elif WindowWeather.has_rain(window_condition):
		scenery = RAIN_SCENERY[period]
		tint.a *= 0.65
	_furnishings.paint(_background_pixels, scenery, _backdrop_rect(glass), tint, 1.0, true, true)
	if WindowWeather.has_rain(window_condition):
		var mist := Color("#c1d1dc") if period != Atmosphere.Period.NIGHT else Color("#8494b0")
		for row in range(glass.size.y / 2, glass.size.y):
			var distance := absf(float(row) / glass.size.y - 0.66)
			var opacity := (1.0 - smoothstep(0.0, 0.33, distance)) * 0.17 * WindowRain.haze(window_condition)
			block(glass.position.x, glass.position.y + row, glass.size.x, 1, Color(mist, opacity))
	if window_condition == Conditions.FOG:
		var haze := Color("#bcc6cb")
		if period == Atmosphere.Period.NIGHT:
			haze = Color("#7a8295")
		for row in glass.size.y:
			var drift := float(row) / glass.size.y
			var opacity := (1.0 - smoothstep(0.58, 0.99, drift)) * (0.32 + drift * 0.49)
			block(glass.position.x, glass.position.y + row, glass.size.x, 1, Color(haze, opacity))
	if curtain_window:
		_window_pixels = _background_pixels.get_region(_backdrop_rect(frame))
	var trim := &"window_frame"
	if curtain_window:
		trim = &"girl_window" if _girl_apartment() else &"boy_window"
	_furnish(trim, frame)
	if curtain_window and _girl_apartment():
		# The exposed sill is on the right of the armchair and left of the TV.
		var offset := Vector2i((Vector2(frame.size) * Vector2(0.58, 0.75)).round())
		var size := Vector2i((Vector2(frame.size) * Vector2(0.13, 0.20)).round())
		_furnish(&"girl_window_flowers", Rect2i(frame.position + offset, size))
	if not curtain_window and _weather_animates():
		_window_pixels = _background_pixels.get_region(_backdrop_rect(frame))


func _cache_window_mask(key: int, frame: Rect2i) -> void:
	if _window_pixels != null:
		var openings := WindowScene.OPEN_FRAME if theme == Themes.Style.APARTMENT else WindowScene.PANES
		_window_masks[key] = WindowScene.visibility(frame, _window_pixels, _background_pixels, BACKDROP_DENSITY, openings)
		_window_pixels = null
	else:
		_window_masks.erase(key)


func _draw_window_weather(frame: Rect2i) -> void:
	var key := _backdrop_key()
	var mask: Image = _window_masks.get(key)
	_paint_fireworks(frame, mask)
	if not _weather_animates():
		return
	var clouds: WindowClouds = null
	if WindowClouds.animates(window_condition):
		clouds = _clouds.get(key)
		if clouds == null:
			clouds = WindowClouds.new()
			_clouds[key] = clouds
	WindowScene.paint(self, frame, mask, window_condition, _weather_seconds, clouds)


static func _desk_screen_rect(desk: Rect2i) -> Rect2i:
	var size := Vector2(desk.size)
	var offset := Vector2i((DESK_SCREEN.position * size).round())
	var extent := Vector2i((DESK_SCREEN.size * size).floor())
	return Rect2i(desk.position + offset, extent)


static func _desk_seat(desk: Rect2i) -> Vector2:
	return Vector2(_desk_screen_rect(desk).get_center().x, desk.end.y)


func _screen_display(screen: Rect2, texture: Texture2D) -> void:
	draw_texture_rect(texture, screen, false)
	if apartment_pose == Apartment.Pose.DESK_VIDEO:
		return
	if apartment_pose == Apartment.Pose.DESK_MUSIC:
		OfficeArt.paint_music(self, screen, _screen_seconds)
		return
	if _girl_apartment():
		_paint_girl_desk_screen(screen)
	elif texture == GAME_DISPLAY_ART:
		var player := 3 + (beat / 2) % maxi(1, floori(screen.size.x) - 5)
		draw_rect(Rect2(screen.position.x + player, screen.end.y - 4, 2, 2), Color("#ffd285"))
	elif texture == DESK_DISPLAY_ART and _desk_is_typing():
		draw_rect(Rect2(screen.get_center().x, screen.end.y - 2, 1, 1), Color("#acedd5"))


func _paint_girl_desk_screen(area: Rect2) -> void:
	if apartment_pose == Apartment.Pose.DESK_GAME:
		var corners := PackedVector2Array([Vector2(area.position), Vector2(area.end.x, area.position.y),
			Vector2(area.end), Vector2(area.position.x, area.end.y)])
		TelevisionGame.paint(self, corners, Rect2(Vector2.ZERO, Vector2.ONE),
			maxi(0, _screen_choices[ScreenProgram.GAME]), _screen_seconds, true)
		return
	var phase := fposmod(_screen_seconds * 0.30, 1.0)
	match maxi(0, _screen_choices[ScreenProgram.WORK]):
		0:
			var cursor := area.position + area.size * Vector2(0.42 + 0.38 * phase, 0.53 + 0.13 * sin(phase * TAU))
			draw_rect(Rect2(cursor, Vector2(0.8, 0.8)), Color("#fff7ea"))
		1:
			var column := floorf(phase * 6.0)
			var entry := area.position + area.size * Vector2(0.18 + column * 0.13, 0.57)
			draw_rect(Rect2(entry, area.size * Vector2(0.07, 0.09)), Color("#a9567a"))
		2:
			var x := area.position.x + area.size.x * (0.26 + 0.69 * phase)
			draw_line(Vector2(x, area.position.y + area.size.y * 0.20),
				Vector2(x, area.end.y - area.size.y * 0.08), Color("#fff0b8"), 0.5)


func _tv_display(tv: Rect2i, swiveled := false) -> void:
	var media := _tv_media()
	var corners := _tv_corners(tv, swiveled)
	var content := ScreenMap.fit(media.get_size(), TV_ASPECT)
	var key := [tv, swiveled, media.get_size()]
	if not _screen_meshes.has(key):
		_screen_meshes[key] = ScreenMap.mesh(corners, content)
	draw_colored_polygon(corners, Color("#171827"))
	draw_mesh(_screen_meshes[key], media)
	if activity == Activity.GAME:
		TelevisionGame.paint(self, corners, content, maxi(0, _screen_choices[ScreenProgram.GAME]),
			_screen_seconds, _girl_apartment())
		var area := Rect2(_apartment_tv_area(tv))
		var led := Vector2(0.509, 0.812)
		_draw_console_led(area.position + area.size * led, area.size.x / 34.0)


func _draw_console_led(position: Vector2, scale_factor: float) -> void:
	draw_circle(position, 1.18 * scale_factor, Color("#7ffac060"))
	draw_circle(position, 0.55 * scale_factor, Color("#bdffd7"))


func _tv_media() -> Texture2D:
	if activity == Activity.VIDEO:
		film.set_program(maxi(0, _screen_choices[ScreenProgram.FILM]), _girl_apartment())
		return film.texture()
	var programs := GIRL_GAME_PROGRAMS if _girl_apartment() else GAME_PROGRAMS
	return programs[maxi(0, _screen_choices[ScreenProgram.GAME])]


func _desk_media() -> Texture2D:
	if apartment_pose == Apartment.Pose.DESK_VIDEO:
		return _tv_media()
	if apartment_pose == Apartment.Pose.DESK_GAME:
		var games := GIRL_GAME_PROGRAMS if _girl_apartment() else GAME_PROGRAMS
		return games[maxi(0, _screen_choices[ScreenProgram.GAME])]
	var work := GIRL_WORK_PROGRAMS if _girl_apartment() else WORK_PROGRAMS
	return work[maxi(0, _screen_choices[ScreenProgram.WORK])]


func _office_desk_media(character: int) -> Texture2D:
	var programs := GIRL_WORK_PROGRAMS if character == ResidentArt.Character.GIRL else WORK_PROGRAMS
	return programs[office.workspaces[character]]


func _tv_point(tv: Rect2i, uv: Vector2, swiveled := false) -> Vector2:
	return ScreenMap.point(_tv_corners(tv, swiveled), uv)


func _tv_corners(tv: Rect2i, swiveled: bool) -> PackedVector2Array:
	var top: Array = TV_SCREEN_TOP
	var bottom: Array = TV_SCREEN_BOTTOM
	if swiveled:
		tv = _apartment_tv_area(tv)
		top = Apartment.TV_SCREEN_TOP
		bottom = Apartment.TV_SCREEN_BOTTOM
	var corners := PackedVector2Array()
	for point: Vector2 in [top[0], top[1], bottom[1], bottom[0]]:
		corners.append(Vector2(tv.position) + point * Vector2(tv.size))
	return corners


func _furnish(asset: StringName, rect: Rect2i, tint := Color.TRANSPARENT, opacity := 1.0) -> void:
	_furnishings.paint(_background_pixels, asset, _backdrop_rect(rect), tint, opacity, lights_on)


func _backdrop_rect(rect: Rect2i) -> Rect2i:
	return Rect2i(rect.position * BACKDROP_DENSITY, rect.size * BACKDROP_DENSITY)
