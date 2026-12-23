extends Node2D
## Composes the room and animates its resident and companions on separate paths.

signal music_title_changed(title: String)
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
const Accents := preload("res://scripts/living_accents.gd")
const FootContact := preload("res://scripts/foot_contact.gd")
const ResidentArt := preload("res://scripts/resident_art.gd")
const Apartment := preload("res://scripts/apartment_art.gd")
const ApartmentClock := preload("res://scripts/apartment_clock.gd")
const ApartmentWater := preload("res://scripts/apartment_water.gd")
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
const KEY_VOLUME_DB := -8.0
const KEY_CLICK_INTERVAL_MS := 48
const MOUSE_VOLUME_DB := -7.0
const QUIET_DESK_REDUCTION_DB := 4.0
# One isolated key-down cut from SamsterBirdies' CC0 recording (Freesound 489424).
const KEY_SOUNDS := [
	preload("res://art/audio/felt_key_0.wav"), preload("res://art/audio/felt_key_1.wav"),
	preload("res://art/audio/felt_key_2.wav"), preload("res://art/audio/felt_key_3.wav"),
]
const Christmas := preload("res://scripts/christmas.gd")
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
enum Companion { CAT, DOG, BOTH, NONE }
enum SoundChannel { DESK, PET, WEATHER, MUSIC }
enum PetFrequency { OFF, OCCASIONAL, NORMAL, ACTIVE }
const PET_FREQUENCY_LABELS := ["关闭", "偶尔", "正常", "活跃"]
const PET_CALL_RATES := [0.0, 0.5, 1.0, 2.0]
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
const COMPANION_TITLES := ["橘猫", "小土狗", "猫狗一起", "无宠物"]
const LAYOUT_SIZES := [Vector2i(280, 88), Vector2i(126, 49), Vector2i(85, 52)]
const FULL_SIZE: Vector2i = LAYOUT_SIZES[Layout.ROOM]
const COMPACT_SIZE: Vector2i = LAYOUT_SIZES[Layout.STRIP]
const FULL_BACKDROP := -1
const DUO_BACKDROP_START := 16
const BACKDROP_DENSITY := OfficeArt.BACKDROP_DENSITY
const CHARACTER_FADE_OUT := 0.14
const CHARACTER_FADE_IN := 0.22
const ROOM_WINDOW := Rect2i(180, 16, 73, 52)
const DUO_WINDOW := Rect2i(6, 3, 65, 41)
const APARTMENT_DESKS := [Apartment.DESK, Apartment.DESK, Rect2i(4, 22, 50, 23)]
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
const APARTMENT_BOWLS := [
	preload("res://art/apartment/pets/food_bowl.png"),
	preload("res://art/apartment/pets/water_bowl.png"),
]
const PET_BED_LANDINGS := [Vector2(46, 67.5), Vector2(24, 70)]
const PET_NAP_SPOTS := [
	[Vector2(66, 84), Vector2(41.5, 67.5)],
	[Vector2(165, 86), Vector2(21.5, 70)],
]
const APARTMENT_DESK_LAMP := Rect2i(103, 48, 11, 13)
const APARTMENT_TVS := [Apartment.TELEVISION, Apartment.TELEVISION, Rect2i(46, 10, 33, 39)]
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
const APARTMENT_SOFAS := [Apartment.SOFA, Apartment.SOFA, Rect2i(6, 11, 35, 35)]
const DUO_BED := Rect2(3, 11, 49, 36)
# World-space camera bounds. Window watching and sofa activities share one view.
const CAMERA_BEVEL := 12.0
const BEDROOM_VIEW := Rect2(0, 4, 165, 84)
const LOUNGE_VIEW := Rect2(124, 4, 156, 84)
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
var _local_minute := 0
var lights_on := false
var _desk_lamp_overrides: Array[int] = [-1, -1]
var _requested_meals: Array[ApartmentPet.Meal] = []
enum BowlMove { NONE, DELIVER, COLLECT, EXIT }
var _bowl_move := BowlMove.NONE
var _bowl_time := 0.0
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
const PET_EDGE_PADDING := 12.0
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
var _sound_levels: Array[int] = [40, 40, 40, 0]
var christmas := Christmas.new()
var _music := AudioStreamPlayer.new()
const MUSIC_PATHS := ["res://art/audio/winter_window.wav", "res://art/audio/christmas_bells.wav"]
var _music_positions := [0.0, 0.0]
var _music_track := -1
var _key_variant := 0
var _key_rng := RandomNumberGenerator.new()
var desk_audio_profile := 0
const INPUT_ACTIVE_INTERVAL := 1.0 / 30.0
const INPUT_IDLE_INTERVAL := 0.10
var _last_input_at := 0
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
var pet_frequency := PetFrequency.NORMAL
var _pet_call_progress := 0.0
var _pet_idle_interval := randf_range(60.0, 180.0)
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
var _cabin_fade := preload("res://scripts/office_transition.gd").new()
const SIT_SECONDS := 0.42
var _bed_motion := preload("res://scripts/bed_transition.gd").new()
var _bed := preload("res://scripts/apartment_bed.gd").new()
var _sit_elapsed := SIT_SECONDS
var _cabin_ticks := 0
const SETTLED_TICKS := 48 # Six seconds at 8 Hz.
var _settled_ticks := 0
const RAIN_DRAW_INTERVAL := 1.0 / 15.0
var _rain_draw_elapsed := 0.0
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
	_thunder_voice.volume_db = -5.0 + _sound_gain_db(SoundChannel.WEATHER)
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
	add_child(_music)
	_key_voice.stream = KEY_SOUNDS[0]
	_key_voice.volume_db = KEY_VOLUME_DB + _sound_gain_db(SoundChannel.DESK)
	add_child(_key_voice)
	_click_voices = _add_voices(3, MOUSE_VOLUME_DB)
	_output_keep.stream = _silent_loop()
	_output_keep.volume_db = -80.0
	add_child(_output_keep)
	_desk_input_timer.wait_time = INPUT_ACTIVE_INTERVAL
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
		_sit_elapsed = SIT_SECONDS
		_cabin_fade.reset()
		office.transition.reset()
		_sky_state.clear()
		_furniture_state.clear()
	_sync_music()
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
	_sync_music()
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
		SoundChannel.MUSIC:
			_sync_music()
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


func music_title() -> String:
	return "圣诞铃声" if christmas.visible else "冬窗"


func _sync_music() -> void:
	var track := int(christmas.visible)
	var audible := _active and _sound_enabled(SoundChannel.MUSIC)
	if _music.playing and (not audible or track != _music_track):
		_music_positions[_music_track] = _music.get_playback_position()
		_music.stop()
	if not audible:
		return
	_music.volume_db = -10.0 + _sound_gain_db(SoundChannel.MUSIC)
	if track != _music_track:
		var song := load(MUSIC_PATHS[track]) as AudioStreamWAV
		song.loop_mode = AudioStreamWAV.LOOP_FORWARD
		song.loop_end = roundi(song.mix_rate * song.get_length())
		_music.stream = song
		_music_track = track
	if not _music.playing:
		_music.play(fposmod(_music_positions[track], _music.stream.get_length()))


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
		_last_input_at = Time.get_ticks_msec()
		_desk_input_timer.start(INPUT_ACTIVE_INTERVAL)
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
	if pressed or moved or clicked:
		_last_input_at = now
	var interval := INPUT_IDLE_INTERVAL if now - _last_input_at >= 2000 else INPUT_ACTIVE_INTERVAL
	if not is_equal_approx(interval, _desk_input_timer.wait_time):
		_desk_input_timer.start(interval)
	var was_reaching := _mouse_until != 0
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
			if not pressed and now >= _key_until:
				_pending_keystrokes = 0
			_pending_keystrokes = mini(2, _pending_keystrokes + key_hits)
			if _pending_keystrokes > 0 and now >= _next_keystroke_at:
				_pending_keystrokes -= 1
				_next_keystroke_at = now + KEY_CLICK_INTERVAL_MS
				_key_variant = (_key_variant + _key_rng.randi_range(1, KEY_SOUNDS.size() - 1)) % KEY_SOUNDS.size()
				_key_voice.stream = KEY_SOUNDS[_key_variant]
				_key_voice.pitch_scale = _key_rng.randf_range(0.975, 1.025)
				_key_voice.play()
			if click_hits > 0:
				_play_mouse_clicks(click_hits)
	if expired or (_at_typing_desk() and (moved or pressed or clicked)):
		# A keystroke already redraws on press and release. Only the mouse
		# needs intermediate frames to extend or retract the arm.
		if theme == Themes.Style.OFFICE and _active and (was_reaching != (_mouse_until != 0)):
			office.gesture_until = now + 250
			set_process(true)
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
		_set_character_alpha(1.0)
		_apply_character(next)
		return
	if resident.character == next and is_equal_approx(self_modulate.a, 1.0):
		return
	_character_target = next
	_character_transition = create_tween()
	if resident.character != next:
		var fade_time := CHARACTER_FADE_OUT * self_modulate.a
		_character_transition.tween_method(_set_character_alpha, self_modulate.a, 0.0, fade_time).set_trans(Tween.TRANS_SINE)
		_character_transition.tween_callback(_apply_character.bind(next))
	_character_transition.tween_method(_set_character_alpha, 0.0 if resident.character != next else self_modulate.a, 1.0, CHARACTER_FADE_IN).set_trans(Tween.TRANS_SINE)
	_character_transition.tween_callback(_finish_character_transition)


func _set_character_alpha(alpha: float) -> void:
	self_modulate.a = alpha
	for layer in [_cabin_base, _cabin_weather, _cabin_pets, _cabin_trim]:
		if layer != null:
			layer.self_modulate.a = alpha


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
	if period == Atmosphere.Period.LATE:
		_backdrops.clear()
	_window_cup_seconds = 0.0
	_reset_snore()
	if theme == Themes.Style.APARTMENT:
		_cabin_fade.reset()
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
	ResidentArt.release_frames()
	ApartmentWater.release_frames()
	PetArt.release_frames()
	Apartment.release_frames()
	film.release_frames()
	if theme == Themes.Style.OFFICE:
		if _office_sky != null:
			_office_sky.hide()
			_office_sky.queue_free()
			_office_sky = null
			_office_furniture = null
			_furniture_state.clear()
			_sky_state.clear()
		office.release_full_layout_art()
		office.release_window_art()
		OfficeArt.release_scene_textures()
	elif theme == Themes.Style.APARTMENT:
		_release_cabin_layers()
		_cabin_fade.reset()
		Apartment.release_textures()
		_furnishings = FurnishingArt.new()
		_screen_meshes.clear()
		_window_masks.clear()
	_apartment_laptop_texture = null
	_clouds.clear()
	_clear_scene_touch()
	_desk_lamp_overrides = [-1, -1]
	_requested_meals.clear()
	_bowl_fill.fill(0.0)
	_finish_pet_visit()
	apartment_pet_play.cancel()
	_bowl_move = BowlMove.NONE
	theme = next
	self_modulate = Color(Color.WHITE, self_modulate.a)
	_apply_local_hour(_local_hour, _local_minute)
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
	window_condition = condition as Conditions
	if not WindowFireworks.weather_allows(condition):
		_fireworks.stop()
		_fireworks_voice.stop()
		_finish_fireworks_viewing()
	_sync_weather_audio()
	_weather_seconds = 0.0
	_rain_draw_elapsed = 0.0
	_weather_stamp = Time.get_ticks_msec()
	_clouds.clear()
	_update_animation_processing()
	if theme == Themes.Style.OFFICE:
		_apply_local_hour(_local_hour, _local_minute)
		_backdrops.clear()
	else:
		# The windowless desk and rug also receive light from outside.
		_backdrops.clear()
	queue_redraw()


func set_wall_pack(pack: IdleRoomWallPack) -> void:
	if wall_pack != pack:
		wall_pack = pack
		_wall_clock_covered = false
		if pack != null:
			var clock_region := Rect2i(ApartmentClock.BOUNDS.position - pack.origin, ApartmentClock.BOUNDS.size)
			var overlap := clock_region.intersection(Rect2i(Vector2i.ZERO, pack.image.get_size()))
			_wall_clock_covered = overlap.has_area() and not pack.image.get_region(overlap).is_invisible()
		_backdrops.clear()
		queue_redraw()


func _update_atmosphere_timer() -> void:
	if _active:
		_refresh_atmosphere()
		_atmosphere_timer.start()
	else:
		_atmosphere_timer.stop()


func set_christmas_mode(mode: int) -> void:
	christmas.mode = mode as Christmas.Mode
	_refresh_atmosphere()


func _refresh_atmosphere() -> void:
	var local := Time.get_datetime_dict_from_system()
	if christmas.update(local.month):
		_sync_music()
		music_title_changed.emit(music_title())
		_cabin_fade.reset()
		_backdrops.clear()
		queue_redraw()
	_apply_local_hour(local.hour, local.minute)


func _apply_local_hour(hour: int, minute := 0) -> void:
	_local_minute = minute
	_local_hour = hour
	var next := Atmosphere.resolve(atmosphere_mode, hour, minute)
	var lit := OfficeArt.Lighting.lamps_on(next, window_condition) if theme == Themes.Style.OFFICE else (
		next != Atmosphere.Period.LATE and Atmosphere.lamp_period(next) and not _is_sleeping())
	if period == next and lights_on == lit:
		return
	period = next
	lights_on = lit
	_palette = Atmosphere.PALETTES[Atmosphere.art_index(next)]
	_backdrops.clear()
	queue_redraw()


func show_layout(next: int, pet: int, action: int, pose := Apartment.Pose.DEFAULT,
		settled_preview := false) -> void:
	var apartment := theme == Themes.Style.APARTMENT
	var previous_pose := apartment_pose
	var changed := activity != action
	if period == Atmosphere.Period.LATE and (changed or pose != apartment_pose):
		_backdrops.clear()
	var had_pets := companion != Companion.NONE
	var companion_changed := pet != companion
	var layout_changed := next != layout
	var rejoin_fireworks := _active and _fireworks.active() and (not _laid_out or layout_changed)
	if changed or layout_changed or pose != apartment_pose:
		_set_fireworks_viewing(false)
		_fireworks_keep_screen = false
	var change_stage := layout_changed and (next == Layout.DUO or layout == Layout.DUO)
	var update_pets := not _laid_out or change_stage or companion_changed or settled_preview
	var animate_pets := _active and _laid_out and not layout_changed and not settled_preview and companion_changed
	if companion_changed and pet == Companion.NONE:
		_pet_voice.stop()
	if layout_changed and not apartment and layout == Layout.ROOM:
		office.release_full_layout_art()
	if change_stage or (companion_changed and pet == Companion.NONE):
		_requested_meals.clear()
		_bowl_fill.fill(0.0)
	if changed or next != layout or pose != apartment_pose:
		_keep_laptop_on_for_pet = false
	var reframe := apartment and layout_changed and not changed and pose == apartment_pose and not settled_preview
	if changed or layout_changed or pose != apartment_pose:
		var sip := desk_sip
		var look := _window_look_remaining
		_clear_scene_touch()
		if reframe:
			desk_sip = sip
			_window_look_remaining = look
		_finish_pet_visit()
		apartment_pet_play.cancel()
		_idle_pet_seconds = 0.0
		if not reframe:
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
	if apartment and _active and _laid_out and not settled_preview and not layout_changed and next == Layout.STRIP:
		# Keep the bed transfer visible even when the destination is in the other half.
		if target == Apartment.BED_ENTRY or route.position == Apartment.BED_ENTRY or route.is_moving():
			snap = false
			_apartment_carrying_cup = false
	if snap:
		_settled_ticks = 0
		_bed_motion.snap(target, apartment_pose)
		_sit_elapsed = SIT_SECONDS
		if not apartment:
			office.snap_resident(route, target, resident.character)
			if settled_preview:
				office.sofa_rest_seconds = OfficeArt.SOFA_LIE_SECONDS if target == OfficeArt.SOFA_REST else 0.0
		else:
			# A strip skips the walk, but keeps the same pickup and return rules.
			if target != Apartment.WINDOW_STAND:
				_apartment_carrying_cup = false
			elif _laid_out and not settled_preview and changed and route.position == Apartment.DESK_SEAT:
				_apartment_carrying_cup = true
			route.snap_to(target)
	elif apartment:
		if route.position == Apartment.BED_ENTRY and not route.is_moving() and target != Apartment.BED_ENTRY:
			_bed_motion.pose = previous_pose
		_walk_apartment_resident_to(target)
	else:
		office.move_resident(route, target, resident.character, next == Layout.ROOM)
	_laid_out = true
	layout = next as Layout
	companion = pet as Companion
	activity = action
	if apartment and update_pets:
		if not animate_pets or layout == Layout.DUO:
			_bowl_move = BowlMove.NONE
			_sync_pet_presence(animate_pets)
		elif _bowl_move == BowlMove.NONE:
			if had_pets != (companion != Companion.NONE):
				_start_bowl_move(not had_pets)
			else:
				_sync_pet_presence(true)
	if not apartment and not _fireworks_keep_screen:
		office.sync_selected_screen(route, activity, resident.character, settled_preview)
	if changed:
		_reset_snore()
	_sync_pet_sleep()
	_sync_weather_audio()
	_apply_local_hour(_local_hour, _local_minute)
	if rejoin_fireworks:
		_start_fireworks_viewing()
	_update_animation_processing()
	queue_redraw()


static func _companion_includes(selection: int, dog: bool) -> bool:
	return selection == Companion.BOTH or selection == (Companion.DOG if dog else Companion.CAT)


func _sync_pet_presence(animate: bool) -> void:
	var full_edges := Vector2(-PET_EDGE_PADDING, FULL_SIZE.x + PET_EDGE_PADDING)
	for pet in [apartment_cat, apartment_dog]:
		var entrance := full_edges.y if pet.is_dog() else full_edges.x
		var exit := full_edges.x if pet.route.position.x < FULL_SIZE.x * 0.5 else full_edges.y
		pet.set_presence(_companion_includes(companion, pet.is_dog()), animate and layout != Layout.DUO,
			entrance, exit)
	if companion == Companion.NONE and _bowl_move == BowlMove.NONE:
		PetArt.release_frames()


func _start_bowl_move(delivering: bool) -> void:
	_bowl_move = BowlMove.DELIVER if delivering else BowlMove.COLLECT
	_bowl_time = 0.0
	apartment_cat.approach_bowl(-PET_EDGE_PADDING)
	apartment_dog.approach_bowl(FULL_SIZE.x + PET_EDGE_PADDING)


func _advance_bowl_move(delta: float) -> void:
	var exiting := _bowl_move == BowlMove.EXIT
	for pet: ApartmentPet in [apartment_cat, apartment_dog]:
		# Keep both unavailable for feeding and visits until the shared motion ends.
		var speed := clampf(pet.route.position.distance_to(pet.route.goal) / 14.0, 0.33, 1.0)
		pet.route.advance(delta * (0.72 if exiting else 0.72 * speed))
		if not exiting and not pet.route.is_moving():
			pet.route.facing = -1 if pet.is_dog() else 1
	if apartment_cat.route.is_moving() or apartment_dog.route.is_moving():
		return
	if not exiting:
		_bowl_time += delta
		if _bowl_time < 1.05:
			return
		if _bowl_move == BowlMove.COLLECT:
			_bowl_move = BowlMove.EXIT
			apartment_cat.leave_bowl(-PET_EDGE_PADDING)
			apartment_dog.leave_bowl(FULL_SIZE.x + PET_EDGE_PADDING)
			return
	for pet: ApartmentPet in [apartment_cat, apartment_dog]:
		pet.advance(0.0)
	_bowl_move = BowlMove.NONE
	# A quick change of preference takes effect at the next safe handoff.
	var wants_pets := companion != Companion.NONE
	var bowls_on_floor := not exiting
	if bowls_on_floor != wants_pets:
		_start_bowl_move(wants_pets)
	else:
		if bowls_on_floor:
			apartment_cat.leave_bowl(INF if _companion_includes(companion, false) else -PET_EDGE_PADDING)
			apartment_dog.leave_bowl(INF if _companion_includes(companion, true) else FULL_SIZE.x + PET_EDGE_PADDING)
		_sync_pet_presence(true)
		_sync_pet_sleep()


func resident_in_transit() -> bool:
	return route.is_moving() or (theme == Themes.Style.APARTMENT and layout != Layout.DUO and _bed_motion.active(route))


func _has_movement() -> bool:
	if theme == Themes.Style.OFFICE:
		return (Time.get_ticks_msec() < office.gesture_until or route.is_moving() or office.coworker.route.is_moving()
			or office.coworker.chatting() or office.resting_on_sofa(route)
			or office.is_setting_down_mug(route, resident.character))
	if layout != Layout.DUO:
		return resident_in_transit() or _bowl_move != BowlMove.NONE or _sit_elapsed < SIT_SECONDS or (
			apartment_cat.route.is_moving() or apartment_dog.route.is_moving()
			or apartment_cat.settling_on_bed() or apartment_dog.settling_on_bed())
	return route.is_moving()


func _girl_apartment() -> bool:
	return theme == Themes.Style.APARTMENT and resident.character == ResidentArt.Character.GIRL


func _is_full_apartment() -> bool:
	return layout == Layout.ROOM and theme == Themes.Style.APARTMENT


func has_pet_bowls() -> bool:
	return theme == Themes.Style.APARTMENT and layout != Layout.DUO and companion != Companion.NONE and _bowl_move == BowlMove.NONE


func _apartment_stands_at_window() -> bool:
	return theme == Themes.Style.APARTMENT and (watching_fireworks or activity == Activity.IDLE) and _pet_visit == null and (
		layout == Layout.DUO or (not route.is_moving() and route.position == Apartment.WINDOW_STAND))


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


static func _touch_bounds(rect: Rect2, padding: float, minimum: float) -> Rect2:
	var size := (rect.size + Vector2.ONE * padding * 2.0).max(Vector2.ONE * minimum)
	return Rect2(rect.get_center() - size * 0.5, size)


func scene_touch_at(point: Vector2, minimum := 0.0) -> SceneTouch:
	if not _active or (layout == Layout.STRIP and theme == Themes.Style.APARTMENT and not apartment_view().has_point(point)):
		return SceneTouch.NONE
	var closest := INF
	var touch := SceneTouch.NONE
	var in_office := theme == Themes.Style.OFFICE
	if _can_sip_at_desk():
		var mug := _desk_mug_touch_rect()
		if _touch_bounds(mug, 2.8, minimum).has_point(point):
			closest = mug.get_center().distance_squared_to(point)
			touch = SceneTouch.MUG
	if in_office or layout == Layout.ROOM or _activity_furnishing() == Activity.WORK:
		for index in (2 if in_office else 1):
			var lamp := _desk_lamp_touch_rect(index)
			var distance := lamp.get_center().distance_squared_to(point)
			if distance < closest and _touch_bounds(lamp, 1.0, minimum).has_point(point):
				closest = distance
				touch = SceneTouch.LEFT_LAMP if index == 0 else SceneTouch.RIGHT_LAMP
	if in_office:
		var size := layout_size(layout, theme)
		if touch == SceneTouch.NONE and office.coworker_greeting_rect(size, resident.character, office.presentation_area(route, activity)).has_point(point):
			return SceneTouch.COWORKER
		return touch
	if layout == Layout.DUO:
		return touch
	for kind in [SceneTouch.CAT, SceneTouch.DOG]:
		var pet := _scene_pet(kind)
		if pet.presence != ApartmentPet.Presence.PRESENT:
			continue
		var foot := _scene_pet_foot(pet)
		if not apartment_view().grow(7).has_point(foot):
			continue
		var bounds := Rect2(foot - Vector2(10, 13), Vector2(20, 15))
		var distance := bounds.get_center().distance_squared_to(point)
		if distance < closest and _touch_bounds(bounds, 0.0, minimum).has_point(point):
			closest = distance
			touch = kind
	if touch == SceneTouch.NONE and has_pet_bowls():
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
	var next := touch if touch in [SceneTouch.COWORKER, SceneTouch.MUG, SceneTouch.LEFT_LAMP, SceneTouch.RIGHT_LAMP, SceneTouch.FOOD_BOWL, SceneTouch.WATER_BOWL] else SceneTouch.NONE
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
		if not has_pet_bowls():
			return false
		var water := touch == SceneTouch.WATER_BOWL
		var meal := ApartmentPet.Meal.WATER if water else ApartmentPet.Meal.FOOD
		if meal not in _requested_meals:
			_requested_meals.append(meal)
		_bowl_fill[int(water)] = 1.0
	elif touch == SceneTouch.COWORKER:
		if not office.greet_coworker(resident.character):
			return false
	elif touch == SceneTouch.WINDOW:
		if not _can_look_out_window():
			return false
		_window_look_remaining = WINDOW_LOOK_SECONDS
		if layout == Layout.ROOM and route.goal != Apartment.WINDOW_STAND:
			_walk_apartment_resident_to(Apartment.WINDOW_STAND)
	elif touch in [SceneTouch.CAT, SceneTouch.DOG]:
		var pet := _scene_pet(touch)
		if theme != Themes.Style.APARTMENT or pet.presence != ApartmentPet.Presence.PRESENT or pet == _greeted_pet:
			return false
		if _greeted_pet != null:
			_greeted_pet.greeting = -1.0
		_greeted_pet = pet
		pet.glance_remaining = 0.0
		pet.greeting = 0.0
		if _action_sounds and not pet.napping() and not pet.is_busy() and not _resident_resting() and not _pet_voice.playing:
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
	var frame := Rect2(ROOM_WINDOW)
	var glass: Rect2 = WindowScene.OPEN_FRAME[0]
	return Rect2(frame.position + glass.position * frame.size, glass.size * frame.size)


func _window_look_angle() -> float:
	var elapsed := WINDOW_LOOK_SECONDS - _window_look_remaining
	var ease := smoothstep(0.0, 0.48, elapsed) * smoothstep(0.0, 0.55, _window_look_remaining)
	var weather_lean := WindowWeather.has_rain(window_condition) or window_condition == Conditions.SNOW
	return ease * (-0.06 if weather_lean else 0.045)


func desk_lamp_on(index: int) -> bool:
	if _desk_lamp_overrides[index] >= 0:
		return _desk_lamp_overrides[index] == 1
	if period == Atmosphere.Period.LATE:
		if theme == Themes.Style.OFFICE:
			return index == resident.character and OfficeArt.uses_desk(activity)
		return Apartment.uses_desk(activity, apartment_pose)
	if theme == Themes.Style.APARTMENT and not _is_sleeping():
		return OfficeArt.Lighting.lamps_on(period, window_condition)
	return lights_on


func _share_water() -> void:
	# A nearby free companion takes a drink. Never queue a delayed trip or displace a meal.
	if not has_pet_bowls() or apartment_pet_play.active() or not _requested_meals.is_empty():
		return
	var closest: ApartmentPet
	var distance := 36.0
	for pet: ApartmentPet in [apartment_cat, apartment_dog]:
		if pet.reserved_meal() == ApartmentPet.Meal.WATER:
			return
		var gap := pet.route.position.distance_to(ApartmentPet.WATER_BOWL)
		if gap < distance and pet.can_play_together() and not pet.route.is_moving():
			closest = pet
			distance = gap
	if closest != null:
		closest.serve_meal(ApartmentPet.Meal.WATER)
		_bowl_fill[1] = 1.0


func _update_bowls() -> void:
	for index in 2:
		var meal := ApartmentPet.Meal.WATER if index else ApartmentPet.Meal.FOOD
		if meal in _requested_meals:
			continue
		if apartment_cat.current_meal() == meal or apartment_dog.current_meal() == meal:
			_bowl_fill[index] = maxf(0.0, _bowl_fill[index] - clock.wait_time / 3.75)
		elif apartment_cat.reserved_meal() != meal and apartment_dog.reserved_meal() != meal:
			_bowl_fill[index] = 0.0


func _offer_requested_meal() -> void:
	if _requested_meals.is_empty() or _resident_resting() or apartment_pet_play.active():
		return
	var meal := _requested_meals[0]
	var closest: ApartmentPet
	var distance := INF
	for kind in [SceneTouch.CAT, SceneTouch.DOG]:
		if not _companion_includes(companion, kind == SceneTouch.DOG):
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
	return apartment_dog if touch == SceneTouch.DOG else apartment_cat


func _scene_pet_foot(pet: ApartmentPet) -> Vector2:
	return pet.route.position - Vector2(0, pet.bed_jump_lift())


func _clear_scene_touch() -> void:
	show_scene_hover(SceneTouch.NONE)
	desk_sip = -1.0
	office.greeting_remaining = 0.0
	office.selection_remaining = 0.0
	_window_look_remaining = 0.0
	for pet: ApartmentPet in [apartment_cat, apartment_dog]:
		pet.glance_remaining = 0.0
	if _greeted_pet != null:
		_greeted_pet.greeting = -1.0
		_greeted_pet = null


func welcome_greeting() -> void:
	if not _active or _is_sleeping() or watching_fireworks:
		return
	if theme == Themes.Style.OFFICE:
		activate_scene_touch(SceneTouch.COWORKER)
	elif _is_full_apartment() and _pet_visit == null and _pet_caller == null:
		var pet := _nearest_pet_to_resident()
		if pet != null:
			apartment_pet_play.cancel()
			_send_pet_to_resident(pet)


func pet_apartment_companion(manual := true) -> bool:
	if not _active or watching_fireworks or not _is_full_apartment() or _pet_visit != null:
		return false
	apartment_pet_play.cancel()
	# A pet already on its way over is met where it stands; otherwise the resident goes to the nearest one.
	var pet := _pet_caller if _pet_caller != null else _nearest_pet_to_resident()
	if pet == null:
		return false
	# Menu petting should interrupt a sip or window stare, including while resting or asleep.
	desk_sip = -1.0
	if manual and _action_sounds and not _resident_resting() and not _pet_voice.playing:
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
	_update_animation_processing()
	queue_redraw()


## One of the visible pets that is not eating or playing, chosen at random.
func _pick_calling_pet() -> ApartmentPet:
	var free: Array[ApartmentPet] = []
	for pet: ApartmentPet in [apartment_cat, apartment_dog]:
		if pet.can_play_together():
			free.append(pet)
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
			_pet_visit.visit_elapsed = 4.0 - _pet_visit_remaining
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
				pet_apartment_companion(false)
				return
		if activity not in [Activity.WORK, Activity.SLEEP]:
			_pet_seek_seconds += clock.wait_time
			if _pet_seek_seconds >= _pet_seek_after:
				var caller := _pick_calling_pet()
				if caller != null:
					_send_pet_to_resident(caller)


func has_window() -> bool:
	if theme == Themes.Style.OFFICE:
		return true
	if layout == Layout.STRIP:
		return apartment_view() == LOUNGE_VIEW
	return layout == Layout.ROOM or _activity_furnishing() == Activity.IDLE


func _weather_animates() -> bool:
	return has_window() and window_condition not in [Conditions.CLEAR, Conditions.FOG]


## Integrate rain on the frame clock. Slow clouds and snow use the character beat.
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


func _foreground_animating() -> bool:
	return _fireworks.active() or desk_sip >= 0.0 or _greeted_pet != null or _window_look_remaining > 0.0 or (
		layout != Layout.DUO and (_has_movement() or apartment_pet_play.active()))


func _update_animation_processing() -> void:
	set_process(_active and (_weather_needs_frames() or _foreground_animating()))
	_update_apartment_input()


# Only independent motion can bypass the resident and all furniture. During
# crossings the parent still sorts the walker and both pets by foot position.
func _independent_cabin_motion() -> bool:
	return theme == Themes.Style.APARTMENT and layout != Layout.DUO and not (
		resident_in_transit() or _sit_elapsed < SIT_SECONDS or _pet_visit != null
		or _bowl_move != BowlMove.NONE or _greeted_pet != null or desk_sip >= 0.0
		or _scene_hover != SceneTouch.NONE or _fireworks.active() or _window_look_remaining > 0.0
		or _cabin_fade.duration > 0.0)


# Logical half-widths include rounding, foot shadows and the ball at full reach.
# Only the horizontal edges cut across pet paths in the two apartment cameras.
func _mini_pet_visible(pet: ApartmentPet, view: Rect2) -> bool:
	if pet.presence == ApartmentPet.Presence.HIDDEN:
		return false
	var margin := 18.0 if pet.play_elapsed >= 0.0 else 12.0
	if pet.route.is_moving() and pet.play_elapsed < 0.0 and not apartment_pet_play.active():
		margin = 9.0
	var x := pet.route.position.x
	return x >= view.position.x - margin and x <= view.end.x + margin


func _pet_motion_visible() -> bool:
	if apartment_cat.settling_on_bed() or apartment_dog.settling_on_bed():
		return true
	var playing := apartment_pet_play.active()
	if layout == Layout.STRIP:
		var camera := apartment_view()
		return ((playing or apartment_cat.route.is_moving()) and _mini_pet_visible(apartment_cat, camera)
			or (playing or apartment_dog.route.is_moving()) and _mini_pet_visible(apartment_dog, camera))
	var view := apartment_view().grow(24.0)
	return ((playing or apartment_cat.route.is_moving()) and view.has_point(apartment_cat.route.position)
		or (playing or apartment_dog.route.is_moving()) and view.has_point(apartment_dog.route.position))


func _advance_pets(delta: float) -> void:
	apartment_cat.advance(delta * 0.56)
	apartment_dog.advance(delta * 0.68)
	apartment_pet_play.advance(delta)


func _process(delta: float) -> void:
	var independent := _independent_cabin_motion()
	# Include both sides of a boundary crossing and the last step before settling.
	var pets_moving := independent and _pet_motion_visible()
	# A settled bedroom has no visible weather. While only pets are moving
	# the 8 Hz clock still drives input state, meals, poses and screen changes.
	if independent and layout == Layout.STRIP and activity == Activity.WORK and (
			not watching_fireworks and not _fireworks_keep_screen and not _apartment_carrying_cup
			and not _keep_laptop_on_for_pet and route.position == Apartment.DESK_SEAT
			and _cabin_pets != null and _cabin_pets.visible and not _weather_needs_frames()):
		_advance_pets(delta)
		if pets_moving or _pet_motion_visible():
			_cabin_pets.queue_redraw()
		if not (apartment_cat.route.is_moving() or apartment_dog.route.is_moving() or apartment_pet_play.active()):
			_update_animation_processing()
		return
	if _fireworks.advance(delta, theme == Themes.Style.OFFICE) and _active and _sound_enabled(SoundChannel.WEATHER):
		_fireworks_voice.play()
	if watching_fireworks and not _fireworks.active():
		_finish_fireworks_viewing()
	if _window_look_remaining > 0.0 and _apartment_stands_at_window():
		var before := WINDOW_LOOK_SECONDS - _window_look_remaining
		_window_look_remaining = maxf(0.0, _window_look_remaining - delta)
		if _window_look_remaining > 0.0 and not apartment_pet_play.active():
			var x := Apartment.WINDOW_STAND.x
			if before < 0.45 and before + delta >= 0.45:
				_scene_pet(SceneTouch.CAT).glance_at(x)
			if before < 0.82 and before + delta >= 0.82:
				_scene_pet(SceneTouch.DOG).glance_at(x)
	if desk_sip >= 0.0:
		if desk_sip < 0.55 and desk_sip + delta >= 0.55 and desk_sip + delta < DESK_SIP_SECONDS:
			_share_water()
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
	elif layout != Layout.DUO:
		var walking := route.is_moving()
		var window_visible := has_window()
		_bed_motion.advance(route, delta, apartment_pose)
		if layout == Layout.STRIP and window_visible != has_window():
			_sync_weather_audio()
			window_visibility_changed.emit()
		_sync_apartment_cup_at_desk()
		_sit_elapsed = minf(SIT_SECONDS, _sit_elapsed + delta)
		if walking:
			_sit_elapsed = SIT_SECONDS
			if not route.is_moving() and _pet_visit == null and route.position in [Apartment.DESK_SEAT, Apartment.SOFA_ENTRY]:
				_sit_elapsed = 0.0
		if _bowl_move != BowlMove.NONE:
			_advance_bowl_move(delta)
		else:
			_advance_pets(delta)
	if not watching_fireworks and not route.is_moving():
		_fireworks_keep_screen = false
	_update_animation_processing()
	if independent and _independent_cabin_motion() and _cabin_base != null:
		if _cabin_pets.visible and (pets_moving or _pet_motion_visible()):
			_cabin_pets.queue_redraw()
		if _weather_needs_frames():
			_rain_draw_elapsed += delta
			if _rain_draw_elapsed >= RAIN_DRAW_INTERVAL or WindowClouds.flashing(window_condition, _weather_seconds):
				_rain_draw_elapsed = fmod(_rain_draw_elapsed, RAIN_DRAW_INTERVAL)
				_cabin_weather.queue_redraw()
		return
	# Limit redraws when only rain is moving. The simulation still advances
	# every frame, and lightning and foreground action draw immediately.
	if _weather_needs_frames() and not _foreground_animating() and not WindowClouds.flashing(window_condition, _weather_seconds):
		_rain_draw_elapsed += delta
		if _rain_draw_elapsed < RAIN_DRAW_INTERVAL:
			return
		_rain_draw_elapsed = fmod(_rain_draw_elapsed, RAIN_DRAW_INTERVAL)
	else:
		_rain_draw_elapsed = 0.0
	queue_redraw()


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
	if theme == Themes.Style.APARTMENT:
		_cabin_ticks = (_cabin_ticks + 1) % 960
		# Keep the atlas through short pauses and both halves of a bed transfer.
		if resident_in_transit() or desk_sip >= 0.0 or _pet_visit != null:
			_settled_ticks = 0
		elif _settled_ticks < SETTLED_TICKS:
			_settled_ticks += 1
			if _settled_ticks == SETTLED_TICKS:
				ResidentArt.release_walk()
				if _at_typing_desk() or Apartment.uses_bed(activity, apartment_pose):
					ApartmentWater.release_frames()
					Apartment.release_frames()
					ResidentArt.POSES = []
	if has_pet_bowls():
		_update_bowls()
		_offer_requested_meal()
		if companion == Companion.BOTH and not _resident_resting() and _pet_visit == null and _pet_caller == null:
			apartment_pet_play.tick_interval(clock.wait_time)
		if not apartment_pet_play.active():
			if _companion_includes(companion, false):
				apartment_cat.tick(clock.wait_time)
			if _companion_includes(companion, true):
				apartment_dog.tick(clock.wait_time)
			if layout == Layout.ROOM:
				_tick_pet_visit()
			elif activity in [Activity.VIDEO, Activity.GAME, Activity.IDLE] and companion == Companion.BOTH:
				var target := Apartment.WINDOW_STAND.x if activity == Activity.IDLE else float(Apartment.TELEVISION.position.x)
				if _cabin_ticks % 160 == 48:
					apartment_cat.glance_at(target)
				elif _cabin_ticks % 160 == 52:
					apartment_dog.glance_at(target)
	_cue_pet_voice()
	_tick_snore(clock.wait_time)
	_update_animation_processing()
	# Keep odd beats for pet blinks even when the desk only needs 4 Hz.
	if is_processing() and not _independent_cabin_motion():
		return
	if beat % 2 == 0 or not (_quiet_office() or _quiet_desk()):
		queue_redraw()
	elif _cabin_pets != null and _cabin_pets.visible:
		_cabin_pets.queue_redraw()
	elif has_pet_bowls():
		queue_redraw()


func _quiet_desk() -> bool:
	return theme == Themes.Style.APARTMENT and activity == Activity.WORK and (
		not work_music and (not _weather_animates() or _weather_needs_frames()) and not _desk_is_typing() and not _apartment_using_mouse()
		and _cabin_fade.duration <= 0.0)


func _quiet_office() -> bool:
	return theme == Themes.Style.OFFICE and activity == Activity.WORK and not work_music and (
		office.greeting_remaining <= 0.0 and office.selection_remaining <= 0.0
		and office.transition.duration <= 0.0 and not _desk_is_typing() and not _apartment_using_mouse()
		and office.coworker.action in [OfficeArt.Coworker.Action.TYPE, OfficeArt.Coworker.Action.READ])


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
	elif layout == Layout.STRIP:
		route.snap_to(Apartment.WINDOW_STAND)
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


func _paint_fireworks(frame: Rect2i, mask: Image, window_panes := 0, canvas: Node2D = self) -> void:
	var opacity := 0.57 if window_condition == Conditions.FOG else 0.93
	_fireworks.paint(canvas, frame, mask, opacity, window_panes)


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

# Keep the fraction earned when switching activities. Only a natural call
# starts a new interval, so petting and app switches cannot postpone it.
func _cue_pet_voice() -> void:
	if pet_frequency == PetFrequency.OFF or not _active or _resident_resting():
		return
	if theme != Themes.Style.APARTMENT or companion == Companion.NONE or not _sound_enabled(SoundChannel.PET):
		return
	var interval := _pet_idle_interval
	if activity == Activity.WORK:
		interval += 120.0
	elif activity in [Activity.VIDEO, Activity.GAME, Activity.MUSIC]:
		interval += 60.0
	_pet_call_progress += clock.wait_time * PET_CALL_RATES[pet_frequency] / interval
	if _pet_call_progress < 1.0 - 1e-9 or _pet_voice.playing:
		return
	preview_pet_call()
	_pet_call_progress = 0.0
	_pet_idle_interval = randf_range(60.0, 180.0)


func preview_pet_call(prefer_dog := false) -> void:
	if theme != Themes.Style.APARTMENT or companion == Companion.NONE or not _sound_enabled(SoundChannel.PET):
		return
	var use_dog := companion == Companion.DOG
	if companion == Companion.BOTH:
		_pet_call_dog = not _pet_call_dog
		use_dog = prefer_dog or _pet_call_dog
	_play_pet_call(use_dog)


func _play_pet_call(dog: bool) -> void:
	if not _sound_enabled(SoundChannel.PET):
		return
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
	if _bed_motion.active(route) or _snore_wait < 0.0 or not _active or not _action_sounds or watching_fireworks or route.is_moving():
		return
	_snore_wait -= delta
	if _snore_wait <= 0.0:
		_snore_wait = -1.0
		_snore_voice.play()


func _resident_resting() -> bool:
	return activity in [Activity.REST, Activity.SLEEP]


func _sync_pet_sleep() -> void:
	if companion == Companion.NONE:
		return
	var resting := _resident_resting()
	# Keep pets awake for the walk-over and the petting pose itself.
	if resting and (route.is_moving() or _bed_motion.active(route) or _pet_visit != null or _pet_caller != null):
		return
	if theme == Themes.Style.APARTMENT and layout != Layout.DUO:
		_sync_apartment_pet_sleep(apartment_cat, resting)
		_sync_apartment_pet_sleep(apartment_dog, resting)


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


# Retain Godot canvas commands between draws, without an extra viewport or texture.
var _office_sky: Node2D
var _office_furniture: Node2D
var _furniture_state: Array = []
var _sky_state: Array = []


func _sync_office_layers(size: Vector2i) -> void:
	if _office_sky == null:
		_office_sky = Node2D.new()
		_office_sky.show_behind_parent = true
		_office_sky.draw.connect(_draw_office_sky)
		_office_furniture = Node2D.new()
		_office_furniture.draw.connect(_draw_office_furniture)
		_office_sky.add_child(_office_furniture)
		add_child(_office_sky)
	# Weather, fireworks and fades advance independently of the furniture.
	# Drop the key while animating so the final settled frame is always drawn.
	var fading := office.transition.layers.size() > 1
	var layer := office.transition.layers[-1]
	var area := office_presentation_area()
	var sky := [size, area, layer.backdrop.get_instance_id(), office.elapsed if christmas.visible else -1.0]
	var moving := fading or _weather_animates() or _fireworks.active()
	if moving or sky != _sky_state:
		_sky_state = [] if moving else sky
		_office_sky.queue_redraw()
	var furniture := [size, area, resident.character, office.desk_focus(self), layer.period, layer.sky, layer.lamps]
	if fading or furniture != _furniture_state:
		_furniture_state = [] if fading else furniture
		_office_furniture.queue_redraw()


func _draw_office_sky() -> void:
	if theme != Themes.Style.OFFICE or office.transition.layers.is_empty():
		return
	var size := layout_size(layout, theme)
	office.transition.draw_background(_office_sky, Rect2(Vector2.ZERO, Vector2(size)))
	office.paint_window(_office_sky, self, size)


func _draw_office_furniture() -> void:
	if theme != Themes.Style.OFFICE or office.transition.layers.is_empty():
		return
	office.paint_furniture(_office_furniture, self, layout_size(layout, theme))


var _cabin_base: Node2D
var _cabin_weather: Node2D
var _cabin_pets: Node2D
var _pets_drawn_at := -1
var _bed_in_base := false
var _cabin_trim: Node2D
var _trim_state: Array = []
var _base_state: Array = []
var _weather_state: Array = []


func _release_cabin_layers() -> void:
	if _cabin_base == null:
		return
	_cabin_base.hide()
	_cabin_base.queue_free()
	_cabin_pets.hide()
	_cabin_pets.queue_free()
	_cabin_base = null
	_cabin_weather = null
	_cabin_pets = null
	_pets_drawn_at = -1
	_bed_in_base = false
	_cabin_trim.queue_free()
	_cabin_trim.hide()
	_cabin_trim = null
	_trim_state.clear()
	_base_state.clear()
	_weather_state.clear()


func _sync_cabin_layers() -> void:
	if _cabin_base == null:
		_cabin_base = Node2D.new()
		_cabin_base.show_behind_parent = true
		_cabin_base.draw.connect(_draw_cabin_base)
		_cabin_weather = Node2D.new()
		_cabin_weather.draw.connect(_draw_cabin_weather)
		_cabin_base.add_child(_cabin_weather)
		add_child(_cabin_base)
		_cabin_pets = Node2D.new()
		_cabin_pets.draw.connect(_draw_cabin_pets)
		add_child(_cabin_pets)
		_cabin_trim = Node2D.new()
		_cabin_trim.draw.connect(_draw_camera_trim)
		add_child(_cabin_trim)
	_cabin_base.self_modulate = self_modulate
	_cabin_weather.self_modulate = self_modulate
	_cabin_pets.self_modulate = self_modulate
	_cabin_trim.self_modulate = self_modulate
	var view := apartment_view()
	_cabin_trim.visible = layout == Layout.STRIP
	var trim := [view, resident.character]
	if trim != _trim_state:
		_trim_state = trim
		_cabin_trim.queue_redraw()
	var texture_id := _cabin_fade.layers[-1].backdrop.get_instance_id()
	var fading := _cabin_fade.layers.size() > 1
	# The made bed has a 24 x 28 mesh. Retain it with the backdrop while
	# working instead of resubmitting all its triangles on every keystroke.
	# Keep the original paint order while the bedside glow overlaps the quilt.
	_bed_in_base = layout == Layout.STRIP and view == BEDROOM_VIEW and not resident_in_transit() and (
		Apartment.uses_desk(activity, apartment_pose) and route.position == Apartment.DESK_SEAT
		and _cabin_fade.late_weight() == 0.0)
	var base := [texture_id, view, _wall_clock_covered, resident.character, int(Time.get_unix_time_from_system()),
		_bed_in_base, _cabin_fade.lamp() if _bed_in_base else 0.0]
	if fading or base != _base_state:
		_base_state = [] if fading else base
		_cabin_base.queue_redraw()
	var weather := [texture_id, view, window_condition, _fireworks.active()]
	if weather != _weather_state or _fireworks.active() or (_weather_animates() and (
			not _weather_needs_frames() or not _independent_cabin_motion())):
		_weather_state = weather
		_cabin_weather.queue_redraw()
	_cabin_pets.visible = _independent_cabin_motion() and has_pet_bowls()
	# The motion pass can have already painted both pets this frame, before
	# the parent's slower redraw. Do not enqueue the same canvas twice.
	if _cabin_pets.visible and (layout != Layout.STRIP or _pets_drawn_at != Engine.get_process_frames()):
		_cabin_pets.queue_redraw()


func _draw_cabin_base() -> void:
	if _cabin_base == null or _cabin_fade.layers.is_empty():
		return
	_cabin_fade.draw_background(_cabin_base, Rect2(Vector2.ZERO, Vector2(FULL_SIZE)))
	if not _wall_clock_covered and apartment_view().intersects(Rect2(_wall_clock.BOUNDS)):
		_wall_clock.paint(_cabin_base, _girl_apartment(), Color.WHITE)
	if _bed_in_base:
		FootContact.paint(_cabin_base, Vector2(32, 84), 48)
		_draw_empty_bed(_cabin_base)


func _draw_cabin_weather() -> void:
	if _cabin_weather != null and has_window():
		_draw_window_weather(ROOM_WINDOW, _cabin_weather)


func _draw_cabin_pets() -> void:
	if _cabin_pets == null or not _cabin_pets.visible:
		return
	if layout == Layout.STRIP:
		_pets_drawn_at = Engine.get_process_frames()
		var view := apartment_view()
		var dog_first := apartment_dog.route.position.y < apartment_cat.route.position.y
		var clip := Vector2(APARTMENT_FRAME_SIDE, FULL_SIZE.x - APARTMENT_FRAME_SIDE)
		# Two actors only. Preserve the original stable order at equal depth.
		for index in 2:
			var dog := dog_first if index == 0 else not dog_first
			if _mini_pet_visible(apartment_dog if dog else apartment_cat, view):
				apartment_pet_play.paint(_cabin_pets, pet_art, dog, beat, clip)
	else:
		_draw_apartment_floor_actors(false, _cabin_pets)
	_draw_occupied_bowl_rims(_cabin_pets)


func _draw() -> void:
	var key := _backdrop_key()
	if not _backdrops.has(key):
		_backdrops.clear()
		_backdrops[key] = ImageTexture.create_from_image(_compose_backdrop(key))
	var size := layout_size(layout, theme)
	var bounds := Rect2(Vector2.ZERO, Vector2(size))
	if theme == Themes.Style.OFFICE:
		var lamps := int(desk_lamp_on(0)) | (int(desk_lamp_on(1)) << 1)
		office.transition.update(key, _backdrops[key], period, window_condition, lamps, lights_on,
			atmosphere_mode == Atmosphere.AUTO, _active, Time.get_ticks_msec() * 0.001, _weather_seconds)
		_sync_office_layers(size)
		office.paint(self, size)
		Accents.finish_frame()
		_draw_scene_hover()
		return
	_cabin_fade.update(key, _backdrops[key], period, window_condition, int(desk_lamp_on(0)), lights_on,
		atmosphere_mode == Atmosphere.AUTO, _active, Time.get_ticks_msec() * 0.001, _weather_seconds)
	# The canvas tint includes pets, clothing and chairs. Preserve the character fade.
	self_modulate = Color(_cabin_light(), self_modulate.a)
	if layout != Layout.DUO:
		_sync_cabin_layers()
		_cabin_accents()
		var nightlight := _cabin_fade.late_weight()
		if nightlight > 0 and wall_pack == null:
			var bulb := Vector2(56, 40) if _girl_apartment() else Vector2(54, 39)
			for ring in range(9, 0, -1):
				draw_circle(bulb, ring, Color(1.9, 1.08, 0.45, nightlight * 0.058))
			draw_circle(bulb, 1.25, Color(2.1, 1.45, 0.76, nightlight))
		if christmas.visible:
			if has_window():
				_cabin_garland(Rect2(182, 15, 68, 11))
			_cabin_tree(Rect2(112, 54, 16, 23))
			christmas.paint(self, Christmas.Ornament.GIFTS, Rect2(117, 71, 11, 8), _girl_apartment())
			if wall_pack == null:
				christmas.paint(self, Christmas.Ornament.WREATH, Rect2(136, 10, 14, 14), _girl_apartment())
		_draw_apartment()
	else:
		_release_cabin_layers()
		_cabin_fade.draw_background(self, bounds)
		_draw_duo_apartment()
	Accents.finish_frame()
	if layout != Layout.DUO or _activity_furnishing() == Activity.WORK:
		var power := _cabin_fade.lamp(0)
		if power > 0:
			var shade := _desk_lamp_touch_rect(0)
			var rim := shade.position + shade.size * Vector2(0.28, 0.36)
			var radius := Vector2(shade.size.x * 0.14, 0.62)
			draw_line(rim - radius, rim + radius, Color(1.65, 1.20, 0.68, power), 0.76, true)
	_draw_scene_hover()
	if _greeted_pet != null:
		_draw_pet_greeting()


func _draw_camera_trim() -> void:
	if _cabin_trim == null or layout != Layout.STRIP:
		return
	var canvas := _cabin_trim
	# Close only the cut side of the dollhouse, outside the furniture and bowls.
	var view := apartment_view()
	var left := view == LOUNGE_VIEW
	var frame := CREAM_FRAME if _girl_apartment() else WALNUT_FRAME
	var sill := CREAM_THRESHOLD if _girl_apartment() else WALNUT_THRESHOLD
	canvas.draw_set_transform(Vector2(view.position.x if left else view.end.x, view.position.y), 0,
		Vector2(1 if left else -1, 1))
	var width := 3.5
	var bottom := view.size.y - 3.0
	var bevel := CAMERA_BEVEL
	for i in frame.size():
		var step := width / frame.size()
		var x := i * step
		canvas.draw_rect(Rect2(x, bevel, step, bottom - bevel), frame[i])
		canvas.draw_line(Vector2(x, bevel + 0.5), Vector2(bevel + x + 0.5, 0), frame[i], step * 0.9)
	for y in sill.size():
		canvas.draw_rect(Rect2(0, bottom + y * 0.5, width + 1, 0.5), sill[y])
	canvas.draw_set_transform(Vector2.ZERO)


func _cabin_tree(area: Rect2) -> void:
	draw_set_transform(area.position + area.size * Vector2(0.5, 0.97), 0, Vector2(1, 0.19))
	draw_circle(Vector2.ZERO, area.size.x * 0.42, Color("#31172862"))
	draw_set_transform(Vector2.ZERO)
	christmas.paint(self, Christmas.Ornament.TREE, area, _girl_apartment())
	_cabin_bulbs(area, Christmas.Ornament.TREE, [Vector2(326, 91), Vector2(265, 279),
		Vector2(403, 376), Vector2(208, 422), Vector2(478, 472), Vector2(276, 598), Vector2(428, 650)])


func _cabin_garland(area: Rect2) -> void:
	christmas.paint(self, Christmas.Ornament.GARLAND, area, _girl_apartment())
	_cabin_bulbs(area, Christmas.Ornament.GARLAND, [Vector2(156, 1094), Vector2(282, 1162),
		Vector2(380, 1166), Vector2(481, 1125), Vector2(547, 1074), Vector2(695, 1070),
		Vector2(793, 1141), Vector2(863, 1168), Vector2(969, 1159), Vector2(1049, 1125)])


func _cabin_bulbs(area: Rect2, item: int, bulbs: Array[Vector2]) -> void:
	if not lights_on:
		return
	var region := Rect2(Christmas.region(item, _girl_apartment()))
	if _girl_apartment():
		if item == Christmas.Ornament.TREE:
			bulbs = [Vector2(316, 149), Vector2(257, 290), Vector2(359, 375), Vector2(442, 472),
				Vector2(248, 591), Vector2(500, 639), Vector2(386, 740)]
		else:
			bulbs = [Vector2(189, 1041), Vector2(281, 1122), Vector2(489, 1085), Vector2(510, 1050),
				Vector2(739, 1051), Vector2(810, 1109), Vector2(972, 1119), Vector2(1050, 1041)]
	for i in bulbs.size():
		var center := area.position + area.size * ((bulbs[i] - region.position) / region.size)
		var glow := OfficeArt.sparkle(_cabin_ticks * clock.wait_time, i + item)
		draw_circle(center, 1.1 + glow, Color(1, 0.62, 0.16, 0.2 * glow))
		draw_circle(center, 0.41, Color(1, 1, 0.74, glow))


func _draw_scene_hover() -> void:
	if _scene_hover in [SceneTouch.NONE, SceneTouch.COWORKER]:
		return
	if _scene_hover in [SceneTouch.FOOD_BOWL, SceneTouch.WATER_BOWL]:
		var bowl := _bowl_rect(_scene_hover == SceneTouch.WATER_BOWL)
		draw_arc(bowl.get_center(), 4.4, 0.18, PI - 0.18, 16, Color("#fff2cc"), 0.65, true)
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
	var sleepy := _greeted_pet.napping()
	var heart := _scene_pet_foot(_greeted_pet) - Vector2(0, (10 if sleepy else 15) + 5 * smoothstep(0.0, 1.0, progress))
	var ink := Color("#e89b9a")
	ink.a = smoothstep(0.0, 0.12, progress) * (1.0 - smoothstep(0.60, 1.0, progress))
	if sleepy:
		draw_texture_rect(SLEEP_MARK, Rect2(heart - Vector2(3, 3), Vector2(6, 4.5)), false, Color(1, 1, 1, ink.a))
		return
	draw_circle(heart - Vector2(1, 0), 1.35, ink)
	draw_circle(heart + Vector2(1, 0), 1.35, ink)
	draw_colored_polygon(PackedVector2Array([heart + Vector2(-2.2, 0.4),
		heart + Vector2(2.2, 0.4), heart + Vector2(0, 2.8)]), ink)


func _cabin_light() -> Color:
	if theme != Themes.Style.APARTMENT or _cabin_fade.layers.is_empty():
		return Color.WHITE
	var tint := Color(0, 0, 0, 0)
	for layer in _cabin_fade.layers:
		var tone := Color.WHITE.lerp(layer.sky, 0.62)
		if layer.weather == Conditions.PARTLY_CLOUDY and not Atmosphere.is_night(layer.period):
			var cloud := 0.5 + 0.5 * sin(_cabin_ticks * TAU / 240.0)
			tone *= Color.WHITE.lerp(Color("#e8edf6"), cloud)
		if layer.period == Atmosphere.Period.LATE:
			tone = layer.sky * (Color("#b6c1d6") if _is_sleeping() else Color("#e7e1fa"))
		elif layer.period == Atmosphere.Period.NIGHT:
			tone *= Lighting.SLEEP_AMBIENT if not layer.lit else Color("#e2ddf4")
		tint += tone * layer.weight
	return tint


static func layout_size(mode: int, room_theme := Themes.Style.APARTMENT) -> Vector2i:
	if mode == Layout.STRIP and room_theme == Themes.Style.OFFICE:
		return OfficeArt.COMPACT_CANVAS_SIZE
	return LAYOUT_SIZES[mode]


func apartment_view() -> Rect2:
	if layout == Layout.STRIP and theme == Themes.Style.APARTMENT:
		if route.is_moving():
			# Switch inside the shared bookcase area, with the resident visible in both views.
			var cut := (BEDROOM_VIEW.end.x + LOUNGE_VIEW.position.x) * 0.5
			return BEDROOM_VIEW if route.position.x < cut else LOUNGE_VIEW
		match _activity_furnishing():
			Activity.REST, Activity.WORK: return BEDROOM_VIEW
			_: return LOUNGE_VIEW
	return Rect2(Vector2.ZERO, Vector2(layout_size(layout, theme)))


func _backdrop_key() -> int:
	if layout == Layout.ROOM or (theme == Themes.Style.APARTMENT and layout == Layout.STRIP):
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
	if theme == Themes.Style.APARTMENT and mode == Layout.STRIP:
		mode = Layout.ROOM
	var size := layout_size(mode, theme)
	var action := key - DUO_BACKDROP_START if mode == Layout.DUO else key
	if theme == Themes.Style.OFFICE:
		return OfficeArt.backdrop(size, BACKDROP_DENSITY, window_condition, period, lights_on,
			int(desk_lamp_on(0)) | (int(desk_lamp_on(1)) << 1), action)
	_background_pixels = Image.create_empty(size.x * BACKDROP_DENSITY, size.y * BACKDROP_DENSITY, false, Image.FORMAT_RGBA8)
	if mode != Layout.DUO:
		_full_backdrop()
		_cache_window_mask(key, ROOM_WINDOW)
	else:
		_duo_apartment_backdrop(action)
		_cache_window_mask(key, DUO_WINDOW)
	var image := _background_pixels
	_background_pixels = null
	return image


func _full_backdrop() -> void:
	var boy_apartment := not _girl_apartment()
	var frame := WALNUT_FRAME if boy_apartment else CREAM_FRAME
	var wall: Color = _palette.wall
	if boy_apartment:
		wall = wall.lerp(Color("#f6c998"), 0.22)
	if Atmosphere.is_night(period):
		wall = Color("#522939") if boy_apartment else Color("#704051")
	elif period == Atmosphere.Period.DUSK:
		wall = wall.lerp(Color("#a34c41"), 0.56)
	_apartment_shell(wall, frame)
	# Recessed panels and a narrow moulding behind the furniture.
	var wood := Color("#652d26") if boy_apartment else Color("#a56147")
	block(9, 63, 262, 13, wood)
	for x in range(11, 268, 6):
		block(x, 64, 1, 11, wood.darkened(0.35))
		block(x + 1, 64, 1, 10, wood.lightened(0.09))
	block(9, 62, 262, 1, wood.lightened(0.26))
	block(9, 63, 262, 1, wood.darkened(0.44))
	block(9, 74, 262, 2, wood.darkened(0.32))
	_soft_lamp_glow(Vector2(54, 45), Vector2(31, 26), Color("#ff862e"), 0.65)
	if lights_on:
		Lighting.downlight(_background_pixels, BACKDROP_DENSITY, Vector2(55, 39),
			Vector2(53, 66), 5, 26, 0.78)
	_soft_lamp_glow(Vector2(54, 41), Vector2(14, 12), Color("#fff1aa"), 0.74)
	_soft_lamp_glow(Vector2(172, 50), Vector2(29, 29), Color("#ff9b36"), 0.78)
	_soft_lamp_glow(Vector2(172, 51), Vector2(13, 14), Color("#ffe98a"), 0.71)
	_blend_lamp_glow(Vector2(222, 46), Vector2(61, 48), _window_spill(), 0.32)
	if period == Atmosphere.Period.LATE:
		_blend_lamp_glow(Vector2(54, 43), Vector2(17, 15), Color("#ffcc88"), 0.74)
		_blend_lamp_glow(Vector2(54, 41), Vector2(6, 6), Color("#ffedac"), 0.93)
	_cabin_beams(boy_apartment)
	_window(ROOM_WINDOW)
	if _girl_apartment():
		_furnish(&"girl_shelf", Rect2i(14, 9, 43, 16))
	else:
		_furnish(&"boy_shelf", Rect2i(17, 9, 37, 18))
	var botanical_decor := resident.character == ResidentArt.Character.GIRL
	_apartment_desk_prints(Rect2i(66, 19, 55, 23))
	if botanical_decor:
		_furnish(&"moonlit_hills", Rect2i(25, 28, 14, 16))
	else:
		_furnish(&"boy_orbit_print", Rect2i(25, 29, 14, 14))
	_furnish(&"girl_pendant" if _girl_apartment() else &"boy_pendant", Rect2i(42, 27, 20, 15))
	_paint_wall_pack()
	_cabin_floor(frame, boy_apartment)
	for x in [58, 106, 129, 153, 164, 177]:
		block(x - 2, 78, 8, 1, Color("#3a193557"))
		block(x, 79, 5, 1, Color("#481b302e"))
	_draw_apartment_desk_furniture(Apartment.DESK)
	if boy_apartment:
		_furnish(&"boy_bookcase", Rect2i(128, 30, 29, 48))
	else:
		_furnish(&"girl_bookcase", Rect2i(126, 30, 35, 48))
	_lamp_cabinet(Rect2i(162, 45, 20, 33) if boy_apartment else Apartment.LAMP_CABINET)
	_furnish(&"botanical_rug" if botanical_decor else &"rug", Rect2i(108, 76, 66, 10),
		Color("#922637", 0.44 if boy_apartment else 0.24))
	if boy_apartment:
		# Woven diamonds flank the bowls, leaving the middle free for feeding.
		for x in [119, 141, 163]:
			for row in range(-2, 3):
				var half := 2 - absi(row)
				for side in [-1, 1] if half else [0]:
					block(x + side * half * 2, 80 + row, 2, 1, Color("#ffd183be"))
			block(x, 80, 2, 1, Color("#ffbf57"))
	if lights_on and boy_apartment:
		# Amber lenses keep the original metal rims and small specular highlights.
		_boy_lamp_lens(Vector2(55, 39), true)
		_boy_lamp_lens(Vector2(173, 52), false)
	if not christmas.visible:
		_apartment_desk_plant(Vector2i(115, 77), 13)
	_draw_apartment_tv(Apartment.TELEVISION)
	_apartment_tv_plant(Rect2i(263, 50, 11, 34))


func _cabin_beams(walnut: bool) -> void:
	var timber := Color("#86432a") if walnut else Color("#bd8056")
	block(20, 5, 240, 3, timber)
	block(20, 5, 240, 1, timber.lightened(0.27))
	block(20, 8, 240, 1, timber.darkened(0.37))
	for x in range(23, 250, 17):
		block(x, 6, 5 + x % 6, 1, Color("#ffcf8540"))
		block(x + 4, 7, 6, 1, Color("#441e2b45"))
	for i in 4:
		block(20, 9 + i, 240, 1, Color("#462030", 0.14 - i * 0.033))
	for x in [7, 59, 121, 254, 270]:
		var top := 9 if x in [59, 121, 254] else 19
		block(x, top, 3, 76 - top, timber.darkened(0.18))
		block(x + 1, top, 1, 76 - top, timber.lightened(0.15))
		block(x + 3, top, 1, 76 - top, Color("#48202a48"))
		for y in range(top + 4, 73, 16):
			block(x + 1, y, 1, 3 + x % 5, Color("#56233445"))
		block(x, top + 1, 3, 2, timber.darkened(0.45))
		block(x + 1, top + 1, 1, 1, Color("#e6ae68"))
	for i in 13:
		for x in [19 - i, 258 + i]:
			block(x, 6 + i, 3, 3, timber)
			block(x + 1, 6 + i, 1, 1, timber.lightened(0.32))


func _cabin_accents() -> void:
	var air := Accents.breeze(_cabin_ticks * clock.wait_time)
	var tint := Color.WHITE
	if wall_pack == null:
		if not _girl_apartment():
			draw_set_transform(Vector2(111, 7), air * 0.058)
			Accents.paint(self, Accents.Item.MOBILE, Rect2(-7, 0, 14, 12), tint)
			draw_set_transform(Vector2.ZERO)
			var hook := Vector2(134, 8)
			draw_circle(hook, 0.85, Color("#663d29") * tint)
			for side in [-1, 1]:
				draw_line(hook, Vector2(134 + side * 2.6, 27), Color("#87552d") * tint, 0.4, true)
			Accents.paint(self, Accents.Item.IVY, Rect2(126, 19.5, 13, 14), tint, air * 0.65)
		else:
			Accents.paint(self, Accents.Item.IVY, Rect2(44, 10, 10, 12), tint, air * 0.65)
		if has_window():
			_curtain_folds(ROOM_WINDOW, air)
	# Keep the shadows on the floor, behind both the furniture and passing pets.
	if not _bed_in_base:
		FootContact.paint(self, Vector2(32, 84), 48)
	FootContact.paint(self, Vector2(200, 83), 31)
	FootContact.paint(self, Vector2(86, 80), 26)


func _curtain_folds(frame: Rect2i, air: float) -> void:
	var tint := Color.WHITE
	var cloth := Color("#bd6267") if _girl_apartment() else Color("#304468")
	for side in [-1, 1]:
		var knot := Vector2(frame.position) + Vector2(frame.size) * Vector2(0.115 if side < 0 else 0.885, 0.51)
		var length := 4.0 if frame == ROOM_WINDOW and side > 0 else frame.size.y * 0.34
		var bottom := knot + Vector2(side * 2.1 + air * 1.1, length)
		var tip := bottom + Vector2(-side * (1.8 + air * 0.6), -0.8)
		draw_colored_polygon(PackedVector2Array([knot, bottom, tip]), cloth * tint)
		draw_line(knot, tip, Color(cloth.lightened(0.36) * tint, 0.75), 0.52)
		draw_line(knot, bottom, Color("#341d3666"), 0.55)


func _window_spill() -> Color:
	if window_condition in [Conditions.SNOW, Conditions.SLEET]:
		return Color("#c9e3ff")
	if WindowWeather.has_rain(window_condition):
		return Color("#92a9d0")
	if window_condition in [Conditions.CLOUDY, Conditions.FOG]:
		return Color("#b6bfd0")
	return [Color("#f9b2c5"), Color("#fff1c3"), Color("#ffab62"), Color("#879cdd")][Atmosphere.art_index(period)]


func _floor_sunbeams() -> void:
	if Atmosphere.is_night(period) or window_condition not in [Conditions.CLEAR, Conditions.PARTLY_CLOUDY]:
		return
	var slope: float = [0.83, -0.24, -1.05][Atmosphere.art_index(period)]
	var strength := 0.42 if period == Atmosphere.Period.DUSK else 0.28
	if window_condition == Conditions.PARTLY_CLOUDY:
		strength *= 0.4
	for y in range(76, 85):
		var start := 188 + roundi((y - 65) * slope)
		for pane in 3:
			block(start + 18 * pane, y, 15, 1, Color(_window_spill(), strength))
			block(start + 18 * pane + 15, y, 3, 1, Color("#48263b", strength * 0.58))


func _cabin_floor(frame: Array[Color], boy_apartment: bool) -> void:
	_floor(APARTMENT_FRAME_SIDE, APARTMENT_FLOOR_Y, FULL_SIZE.x - APARTMENT_FRAME_SIDE * 2,
		APARTMENT_FLOOR_HEIGHT, boy_apartment)
	_cabin_boards()
	_floor_sunbeams()
	_apartment_frame_floor(frame, boy_apartment)


func _cabin_boards() -> void:
	var night := Atmosphere.is_night(period)
	block(6, 76, 268, 9, Color("#471525", 0.57 if night else 0.25))
	for row in 3:
		var y := 77 + row * 3
		block(6, y, 268, 1, Color("#50202a77"))
		block(6, y + 1, 268, 1, Color("#ffca842b"))
		for x in range(14 + row * 14, 269, 46):
			block(x, y, 1, 3, Color("#4d242960"))
			block(x + 2, y + 1, 5, 1, Color("#ffe8ae42"))
		for grain in range(9 + row * 5, 254, 21):
			block(grain, y + 2, 4 + grain % 9, 1, Color("#40101c38"))
	for x: int in [54, 104, 172, 221]:
		var window := x == 221
		if not window and not (desk_lamp_on(0) if x == 104 else lights_on):
			continue
		var tint := _window_spill() if window else Color("#ffcf72")
		_blend_lamp_glow(Vector2(x, 79), Vector2(28 if window else 12, 7), tint, 0.36)
		for row in 3:
			block(x - 4 + row, 78 + row * 3, 8 - row * 2, 1, Color(tint, 0.46))
			block(x - 1, 78 + row * 3, 2, 1, Color(tint, 0.68))


func _boy_lamp_lens(center: Vector2, pendant: bool, scale := 1.0) -> void:
	var radius := Vector2(5, 2.6 if pendant else 4.0) * scale
	_blend_lamp_glow(center, radius, Color("#ffdc65" if pendant else "#ffcc51"), 0.99)


func _lamp_cabinet(area: Rect2i) -> void:
	if _girl_apartment():
		_furnish(&"apartment_lamp", area, Color(_palette.lamp, 0.13))
	else:
		_furnish(&"boy_lamp_cabinet", area)


func _duo_apartment_backdrop(action: int) -> void:
	match action:
		Activity.IDLE:
			_window(DUO_WINDOW)
		Activity.WORK:
			var desk: Rect2i = APARTMENT_DESKS[Layout.DUO]
			_draw_apartment_desk_furniture(desk)
			_apartment_desk_plant(desk.end + Vector2i(3, -1), 11)
		Activity.REST:
			_furnish(&"girl_pendant" if _girl_apartment() else &"boy_pendant", Rect2i(35, 2, 15, 11))
		Activity.VIDEO:
			_draw_apartment_tv(APARTMENT_TVS[Layout.DUO])
			_apartment_tv_plant(Rect2i(76, 22, 8, 26))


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
	if ground_cabinet:
		_paint_console_contact(area)
	_furnish(asset, area)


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
	_furnish(&"girl_desk" if girl else &"boy_desk", desk)
	_furnish(&"apartment_desk_books" if girl else &"boy_desk_books",
		_apartment_desk_rect(desk, APARTMENT_DESK_BOOKS))
	var lip := _apartment_desk_rect(desk, Rect2i(59, 63, 55, 1))
	block(lip.position.x, lip.position.y, lip.size.x, 1, Color("#ffcd7959"))
	block(lip.position.x, lip.position.y + 1, lip.size.x, 1, Color("#562c2748"))
	_blend_lamp_glow(Vector2(desk.end.x - 4, lip.position.y), Vector2(19, 12), _window_spill(), 0.24)
	var pad := mouse_pad_for(_apartment_mouse_rect(desk, Vector2.ZERO), APARTMENT_MOUSE_PAD_SCALE)
	var pad_asset := &"apartment_mouse_pad" if girl else &"boy_mouse_pad"
	var pixels := Rect2i((pad.position * BACKDROP_DENSITY).round(), (pad.size * BACKDROP_DENSITY).round())
	_furnishings.paint(_background_pixels, pad_asset, pixels, Color.TRANSPARENT, 1.0, lights_on)
	var shade := _apartment_desk_rect(desk, APARTMENT_DESK_LAMP)
	var lit := desk_lamp_on(0)
	if lit:
		var factor := float(desk.size.y) / Apartment.DESK.size.y
		_blend_lamp_glow(Vector2(shade.get_center()) + Vector2(-8, 6) * factor,
			Vector2(21, 14) * factor, Color("#ffb440"), 0.40)
		var rim := Vector2(shade.position) + Vector2(shade.size) * Vector2(0.28, 0.36)
		var pool := Vector2(rim.x - 8 * factor, lip.position.y - 1)
		Lighting.downlight(_background_pixels, BACKDROP_DENSITY, rim, pool + Vector2(-3, 4),
			2.2 * factor, 13 * factor, 0.72)
		_blend_lamp_glow(pool, Vector2(10, 2.6) * factor, Color("#ffdf82"), 0.64)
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
	draw_texture_rect_region(texture, _apartment_laptop_area(desk, girl), region, Color.WHITE)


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

func _draw_duo_apartment() -> void:
	var action := _activity_furnishing()
	if has_window():
		_draw_window_weather(DUO_WINDOW)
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
				_draw_apartment_desk_sip(seat + Vector2(-11, 2), factor)
			else:
				_draw_laptop_resident(seat, factor, mouse)
		Activity.REST:
			_draw_occupied_bed(DUO_BED)
		Activity.IDLE:
			_draw_window_resident(Vector2(27, 48), 1.0)
		Activity.VIDEO:
			var sofa: Rect2i = APARTMENT_SOFAS[layout]
			_upholstered_sofa(sofa)
			_draw_lounge_resident(sofa)
			if activity in [Activity.VIDEO, Activity.GAME]:
				_tv_display(APARTMENT_TVS[layout], true)
	var pet := Vector2(32 if action == Activity.VIDEO else 62, 50)
	_paint_companions(pet, false, 1, 0, 0.60, Vector2(13, 0))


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


func _draw_empty_bed(canvas: Node2D) -> void:
	_bed.paint(canvas, Apartment.empty_bed_frame(resident.character), Rect2(Apartment.BED),
		-1, _girl_apartment(), 0.0, 0.0, _cabin_fade.lamp())


func _draw_apartment() -> void:
	var visiting := _pet_visit != null
	var at_desk := not visiting and not watching_fireworks and Apartment.uses_desk(activity, apartment_pose)
	var at_bed := not visiting and not watching_fireworks and Apartment.uses_bed(activity, apartment_pose)
	var walking := route.is_moving()
	var behind_lounge := walking and route.position.y < Apartment.SOFA.end.y and (
		route.position.x >= Apartment.WINDOW_STAND.x and route.position.x <= Apartment.WINDOW_PASSAGE)
	if behind_lounge:
		_draw_apartment_walker()
	elif _apartment_stands_at_window():
		_draw_window_resident(Apartment.WINDOW_STAND, 1.0)
	var view := apartment_view()
	var desk_visible := view.intersects(Rect2(Apartment.DESK).grow(6))
	if desk_visible and not _apartment_carrying_cup:
		_draw_apartment_desk_cup(Apartment.DESK)
	if view.intersects(Rect2(Apartment.SOFA)):
		_upholstered_sofa(Apartment.SOFA)
	var transferring := _bed_motion.active(route)
	if transferring:
		_bed_motion.draw(self, resident, _bed, _cabin_ticks * clock.wait_time, _cabin_fade.lamp())
	elif at_bed and not walking:
		_draw_occupied_bed(Rect2(Apartment.BED))
		_bed_motion.draw_shoes(self, resident.character)
	elif not _bed_in_base and view.intersects(Rect2(Apartment.BED)):
		_draw_empty_bed(self)
	if desk_visible:
		_draw_apartment_laptop(Apartment.DESK)
	else:
		_apartment_laptop_texture = null
	match _seated_display():
		Display.LAPTOP:
			_screen_display(apartment_laptop_screen(Layout.ROOM, _girl_apartment()), _desk_media())
		Display.TELEVISION:
			_tv_display(Apartment.TELEVISION, true)
	var desk_seat := Apartment.DESK_SEAT
	var mouse := _draw_apartment_mouse(Apartment.DESK) if desk_visible else Rect2()
	if desk_visible and (walking or not at_desk or desk_sip >= 0.0):
		_draw_apartment_empty_chair(desk_seat)

	if not walking:
		if at_desk:
			if desk_sip >= 0.0:
				_draw_apartment_desk_sip(desk_seat + Vector2(-15.0, 4.0))
			else:
				_draw_laptop_resident(desk_seat, 1.0, mouse)
		elif not visiting and not watching_fireworks and not at_bed and activity in [Activity.VIDEO, Activity.GAME, Activity.MUSIC]:
			_draw_lounge_resident()

	if has_pet_bowls() or (_bowl_move == BowlMove.COLLECT and _bowl_time <= 0.35):
		_draw_pet_bowls()
	if _cabin_pets.visible:
		return
	_draw_apartment_floor_actors((walking and not transferring and not behind_lounge) or (visiting and not walking))
	if has_pet_bowls():
		_draw_occupied_bowl_rims()


func _draw_pet_bowls() -> void:
	for index in 2:
		var bowl := _bowl_rect(index == 1)
		draw_texture_rect(APARTMENT_BOWLS[index], bowl, false, Color.WHITE)
		if _bowl_fill[index] > 0.0:
			var fill := Color("#c8f0ff") if index == 1 else Color("#efa96a")
			fill.a = minf(1.0, _bowl_fill[index] * 2.0)
			draw_circle(bowl.get_center() - Vector2(1.2, 0.5), 0.65, fill)
			draw_circle(bowl.get_center() + Vector2(1.1, -0.8), 0.55, fill)


static func _bowl_rect(water: bool) -> Rect2:
	var center := ApartmentPet.WATER_BOWL if water else ApartmentPet.FOOD_BOWL
	return Rect2(center - Vector2(4.5, 2.5), Vector2(9, 5))


func _draw_occupied_bowl_rims(canvas: Node2D = self) -> void:
	var cat_meal := ApartmentPet.Meal.NONE if companion == Companion.DOG else apartment_cat.current_meal()
	var dog_meal := ApartmentPet.Meal.NONE if companion == Companion.CAT else apartment_dog.current_meal()
	for meal in [ApartmentPet.Meal.FOOD, ApartmentPet.Meal.WATER]:
		if meal != cat_meal and meal != dog_meal:
			continue
		var water: bool = meal == ApartmentPet.Meal.WATER
		var bowl := ApartmentPet.WATER_BOWL if water else ApartmentPet.FOOD_BOWL
		var texture: Texture2D = APARTMENT_BOWLS[int(water)]
		var size := texture.get_size()
		canvas.draw_texture_rect_region(texture, Rect2(bowl + Vector2(-4.5, 0.15), Vector2(9, 2.35)),
			Rect2(0, size.y * 0.53, size.x, size.y * 0.47), Color.WHITE)

func _draw_apartment_floor_actors(include_resident: bool, canvas: Node2D = self) -> void:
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
			1, 2:
				var dog := actor.y == 2
				if _bowl_move == BowlMove.NONE:
					if layout == Layout.STRIP:
						var foot := apartment_dog.route.position if dog else apartment_cat.route.position
						# Allow for tails, shadows and jumps at the camera edge.
						if not apartment_view().grow(24.0).has_point(foot):
							continue
					apartment_pet_play.paint(canvas, pet_art, dog, beat, clip_x)
				else:
					_draw_bowl_move(apartment_dog if dog else apartment_cat, clip_x)


func _draw_bowl_move(pet: ApartmentPet, clip_x: Vector2) -> void:
	var dog := pet.is_dog()
	var path := pet.route
	if _bowl_move == BowlMove.COLLECT and _bowl_time == 0.0:
		pet.paint(self, pet_art, beat, 1.0, Vector2.ZERO, clip_x)
		return
	var delivering := _bowl_move == BowlMove.DELIVER
	var lower := smoothstep(0.06, 0.35, _bowl_time)
	var rise := smoothstep(0.43, 0.74, _bowl_time)
	var turn := smoothstep(0.74, 1.05, _bowl_time)
	var carried := (1.0 - lower if delivering else rise)
	var bowl := _bowl_rect(dog)
	# Plant the forepaws under the body before lowering the bowl.
	var gait := int(path.distance_walked / 3.5) if path.is_moving() else 3
	var mouth := pet_art.paint_carrier(self, path.position, dog, gait,
		lower - rise, turn, clip_x)
	if delivering or _bowl_time > 0.35:
		# Bite the near rim. The bowl looks shallower at muzzle height.
		var reach := (-1 if dog else 1) * cos(PI * turn)
		var grip := Vector2(path.position.x + (absf(mouth.x - path.position.x) + 3.7) * reach,
			mouth.y + 1.02 + sin(PI * turn))
		var center := bowl.get_center().lerp(grip, carried)
		bowl.size.y -= 0.9 * carried
		bowl.position = center - bowl.size * 0.5
		var texture: Texture2D = APARTMENT_BOWLS[int(dog)]
		pet_art.paint_clipped(self, texture, bowl, Rect2(Vector2.ZERO, texture.get_size()), clip_x)


func _draw_pet_visit_pose() -> void:
	var foot := route.position
	FootContact.paint(self, foot, 14.0)
	var frame: AtlasTexture = ResidentArt.POSES[resident.character][ResidentArt.Pose.CROUCH]
	var pet_ready := not _pet_visit.route.is_moving()
	var elapsed := 4.0 - _pet_visit_remaining
	var stroke := sin(PI * smoothstep(0.0, 0.85, fposmod(elapsed, 1.0)))
	var dip := stroke * 1.15 if pet_ready else 0.0
	var size := frame.get_size() * (31.0 / frame.get_height())
	var facing := 1 if _pet_visit.route.position.x >= foot.x else -1
	draw_set_transform(foot, 0, Vector2(facing, 1))
	# The hand occupies the bottom right of the silhouette. Anchor the head and knees.
	var origin := Vector2(-size.x * 0.32, -size.y)
	var rows := [0.0, 0.58, 0.74, 1.0]
	for row in rows.size() - 1:
		var points := PackedVector2Array()
		var uv := PackedVector2Array()
		for corner in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.ONE, Vector2i.DOWN]:
			var v := Vector2(corner.x, rows[row + corner.y])
			points.append(origin + v * size + Vector2.DOWN * dip * v.x * smoothstep(0.58, 0.74, v.y))
			uv.append((frame.region.position + v * frame.region.size) / frame.atlas.get_size())
		draw_polygon(points, PackedColorArray([Color.WHITE]), uv, frame.atlas)
	draw_set_transform(Vector2.ZERO)
	if pet_ready and fposmod(elapsed, 2.0) < 1.4:
		var point := _pet_visit.route.position + Vector2(1, -15 - fposmod(elapsed, 2.0) * 3.0)
		draw_rect(Rect2(point + Vector2(-2, 0), Vector2(5, 2)), Color("#dc8b86"))
		draw_rect(Rect2(point + Vector2(-1, 2), Vector2(3, 1)), Color("#dc8b86"))
		draw_rect(Rect2(point + Vector2(0, 3), Vector2(1, 1)), Color("#dc8b86"))
		draw_rect(Rect2(point, Vector2(1, 1)), Color("#f4c1a7"))


func _draw_apartment_walker() -> void:
	FootContact.paint(self, route.position, 14.0)
	var mug: Texture2D = ApartmentWater.MUGS[resident.character] if _apartment_carrying_cup else null
	resident.paint(self, route.position, activity, route.facing, beat, true,
		route.distance_walked, 1.0, route.direction(), 0.0, false, mug)


func _seat_lift() -> float:
	# Lower the upper body, then settle into the cushion without shifting the chair.
	var t := _sit_elapsed / SIT_SECONDS
	return 2.6 * (1.0 - smoothstep(0.0, 0.74, t)) - 0.4 * sin(PI * smoothstep(0.52, 1.0, t))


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
	var breath := sin(beat * TAU / 32.0) * 0.24
	var nod := breath
	var tilt := 0.0
	if _greeted_pet != null and not _greeted_pet.napping() and not reaching and not _desk_is_typing():
		var response := sin(PI * smoothstep(0.25, 1.18, _greeted_pet.greeting))
		nod = 1.15 * response
		tilt = signf(_scene_pet_foot(_greeted_pet).x - foot.x) * response * 0.105
	elif work_music or activity == Activity.MUSIC:
		nod = 0.35 * (1.0 - cos(beat * TAU / 8.0))
		tilt = 0.052 * sin(beat * TAU / 16.0)
	# The chair hides most of the torso. Move the neck and collar together.
	var lift := _seat_lift() * 0.55
	var split := 88 if girl else 84
	var body_height := 34.0 * (1.0 - float(split) / frame.get_height()) if girl else 20.5
	var body := Rect2(-11 if girl else -9, -body_height, 22 if girl else 19, body_height)
	_draw_desk_body(frame, body, split, wrist_motion, keystroke, lift)
	var headphones := work_music or apartment_pose in [Apartment.Pose.DESK_GAME, Apartment.Pose.DESK_MUSIC]
	# A slight left lean keeps the active edge of the display visible above the right wrist.
	var width := 16.5
	var neck := Vector2(-1.75, body.position.y - lift + (0.6 if girl else -0.15) + nod)
	var task_tint := Color.WHITE.lerp(Color(1.2, 1.08, 0.96), _cabin_fade.lamp(0))
	draw_set_transform(foot + neck * factor, tilt, Vector2.ONE * factor)
	ResidentArt.paint_desk_head(self, resident.character, Vector2.ZERO, width, headphones, task_tint)
	draw_set_transform(Vector2.ZERO)
	if work_music:
		_activity_marks(foot, factor)


func _laptop_resident_frame(reaching: bool) -> Texture2D:
	return Apartment.desk_input_frame(_desk_input_beat if _desk_is_typing() else 0, resident.character, reaching)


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


func _draw_desk_body(frame: Texture2D, area: Rect2, first_row: int, wrist_motion: Vector2, keystroke: Vector2, lift: float) -> void:
	var source := frame.get_size()
	var body := Rect2(0, first_row, source.x, source.y - first_row)
	if is_zero_approx(lift) and wrist_motion.is_zero_approx() and keystroke.is_zero_approx():
		draw_texture_rect_region(frame, area, body)
		return
	# During seating the center strip follows the shoulders. Otherwise only the hands move.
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
	if not is_zero_approx(lift):
		strips.append(Vector2(left, right))
	else:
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
				# Fade the shoulder displacement out before the chair back and wrists.
				var shoulder := lift * (1.0 - inverse_lerp(first_row, rows[2], point.y)) if edge < 2 else 0.0
				points.append(origin + point * scale + motion * influence - Vector2(0, shoulder))
				uv[corner] = point / source
			draw_polygon(points, PackedColorArray([Color.WHITE]), uv, frame)


func _apartment_cup_spot(desk: Rect2i) -> Rect2i:
	return _apartment_desk_rect(desk, APARTMENT_DESK_CUP)


func _draw_apartment_desk_cup(desk: Rect2i) -> void:
	if desk_sip < 0.0:
		var spot := _apartment_cup_spot(desk)
		var cup := ApartmentWater.desk_mug_rect(resident.character, Rect2(spot))
		draw_rect(Rect2(cup.position.x - 0.6, cup.end.y - 0.3, cup.size.x + 1.2, 0.7), Color("#65372d"))
		ApartmentWater.paint_on_desk(self, resident.character, spot, Color.WHITE)
		if not _resident_resting() and _activity_furnishing() == Activity.WORK:
			Accents.steam(self, Vector2(cup.get_center().x, cup.position.y), _cabin_ticks * clock.wait_time + 1.25, 1.0)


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


func _draw_window_resident(foot: Vector2, factor: float) -> void:
	if _holds_window_cup():
		_draw_apartment_window_cup(foot, factor)
	else:
		_draw_apartment_window_idle(foot, factor)


func _draw_apartment_window_idle(foot := Apartment.WINDOW_STAND, factor := 1.0) -> void:
	FootContact.paint(self, foot, 11.0 * factor)
	var frame: Texture2D = ResidentArt.POSES[resident.character][ResidentArt.Pose.WINDOW]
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


func _upholstered_sofa(sofa: Rect2i) -> void:
	draw_texture_rect(Apartment.sofa_texture(resident.character), Rect2(sofa), false)
	# The bottom seam rests on the seat, behind the raised arm. Keep the cushion
	# against the backrest while the resident sits down or gets up.
	var scale := Vector2(sofa.size) / Vector2(Apartment.SOFA.size)
	var anchor := Vector2(17.6, 17.4) if _girl_apartment() else Vector2(17.0, 17.8)
	var size := Vector2(11.4, 11.6) if _girl_apartment() else Vector2(10.2, 11.2)
	var pillow := Apartment.cushion(resident.character, christmas.visible)
	draw_set_transform(Vector2(sofa.position) + anchor * scale, -0.16, scale)
	var area := Rect2(Vector2(-size.x * 0.5, -size.y), size)
	draw_texture_rect(pillow, Rect2(area.position + Vector2(-0.55, 0.32), size), false, Color("#26131c75"))
	draw_texture_rect(pillow, area, false)
	draw_set_transform(Vector2.ZERO)
	_repaint_apartment_arm(sofa)


func _draw_lounge_resident(sofa := Apartment.SOFA) -> void:
	var frame := Apartment.lounge_frame(activity, resident.character)
	var scale := sofa.size.x / float(Apartment.SOFA.size.x)
	var seat := Vector2(sofa.position) + Vector2(20, 27) * scale
	var size := (frame.get_size() * (35.0 * scale / frame.get_height())).round()
	var breath := sin(beat * TAU / 32.0) * 0.36 * scale + _seat_lift()
	size.y += breath
	var origin := seat - Vector2(7, 31) * scale - Vector2(0, breath)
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


func _paint_companions(foot: Vector2, moving: bool, facing: int, gait: int, size: float,
		pair_spacing := Vector2(16, 0)) -> void:
	var pose := Activity.SLEEP if activity in [Activity.REST, Activity.SLEEP] else Activity.VIDEO
	if _companion_includes(companion, false):
		pet_art.paint(self, foot, false, pose, facing, beat, moving, gait, size)
	if _companion_includes(companion, true):
		var offset := pair_spacing if companion == Companion.BOTH else Vector2.ZERO
		pet_art.paint(self, foot + offset, true, pose, facing, beat, moving, gait, size)


func _draw_occupied_bed(area: Rect2) -> void:
	var seconds := _cabin_ticks * clock.wait_time
	var lift := _seat_lift() if layout != Layout.DUO else 0.0
	_bed.paint(self, Apartment.occupied_bed_frame(apartment_pose, resident.character),
		area, apartment_pose, _girl_apartment(), seconds, lift, _cabin_fade.lamp())
	if _is_sleeping():
		var phase := fmod(seconds, 5.0) / 5.0
		var alpha := smoothstep(0, 0.16, phase) - smoothstep(0.56, 0.86, phase)
		var origin := area.position + area.size * Vector2(0.58 + phase * 0.06, 0.14 - phase * 0.17)
		draw_texture_rect(SLEEP_MARK, Rect2(origin, Vector2(6, 4.5)), false, Color(1, 1, 1, alpha))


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
				_background_pixels.set_pixel(x, y, Color(wall.lerp(color, amount), wall.a))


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
		board_tint = Color(floor_color.lerp(Color("#ab542a"), 0.75), 0.35)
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
	var scenery: StringName = SKY_ART[Atmosphere.art_index(period)]
	if window_condition in [Conditions.SNOW, Conditions.SLEET]:
		scenery = SNOW_SCENERY[Atmosphere.art_index(period)]
		tint.a *= 0.36
	elif WindowWeather.has_rain(window_condition):
		scenery = RAIN_SCENERY[Atmosphere.art_index(period)]
		tint.a *= 0.65
	_furnishings.paint(_background_pixels, scenery, _backdrop_rect(glass), tint, 1.0, true, true)
	if WindowWeather.has_rain(window_condition):
		var mist := Color("#c1d1dc") if not Atmosphere.is_night(period) else Color("#8494b0")
		for row in range(glass.size.y / 2, glass.size.y):
			var distance := absf(float(row) / glass.size.y - 0.66)
			var opacity := (1.0 - smoothstep(0.0, 0.33, distance)) * 0.17 * WindowRain.haze(window_condition)
			block(glass.position.x, glass.position.y + row, glass.size.x, 1, Color(mist, opacity))
	if window_condition == Conditions.FOG:
		var haze := Color("#bcc6cb")
		if Atmosphere.is_night(period):
			haze = Color("#7a8295")
		for row in glass.size.y:
			var drift := float(row) / glass.size.y
			var opacity := (1.0 - smoothstep(0.58, 0.99, drift)) * (0.32 + drift * 0.49)
			block(glass.position.x, glass.position.y + row, glass.size.x, 1, Color(haze, opacity))
	if window_condition == Conditions.SNOW:
		_blend_lamp_glow(Vector2(glass.get_center().x, glass.end.y - 1), Vector2(glass.size.x * 0.58, 6), Color("#e0efff"), 0.48)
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


func _draw_window_weather(frame: Rect2i, canvas: Node2D = self) -> void:
	var key := _backdrop_key()
	var mask: Image = _window_masks.get(key)
	_paint_fireworks(frame, mask, 0, canvas)
	if not _weather_animates():
		return
	var clouds: WindowClouds = null
	if WindowClouds.animates(window_condition):
		clouds = _clouds.get(key)
		if clouds == null:
			clouds = WindowClouds.new()
			_clouds[key] = clouds
	WindowScene.paint(canvas, frame, mask, window_condition, _weather_seconds, clouds)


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
