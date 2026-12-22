extends SceneTree

const Room := preload("res://scripts/room_art.gd")
const Decor := Room.Christmas
var failed := false


func _check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failed = true


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var decor := Decor.new()
	_check(not decor.update(11) and not decor.visible, "November")
	_check(decor.update(12) and decor.visible and not decor.update(12), "December entry and stable state")
	_check(decor.update(1) and not decor.visible, "January reset")
	var config := ConfigFile.new()
	for old in [0, 1, 2, -1, 3, "1", false]:
		config.set_value("desktop", "christmas", old)
		decor.restore(config)
		_check(decor.mode == (old if old is int and old in [0, 1, 2] else 0), "legacy mode %s" % old)
	config.set_value("desktop", "christmas", 2)
	config.set_value("desktop", "christmas_schedule", "bad")
	decor.restore(config)
	_check(decor.mode == Decor.Mode.OFF and decor.schedule == Decor.Mode.ALWAYS, "invalid schedule")
	for schedule in [Decor.Mode.ALWAYS, Decor.Mode.DECEMBER]:
		decor.mode = schedule
		decor.mode = Decor.Mode.OFF
		decor.save_to(config)
		var restored := Decor.new()
		restored.restore(config)
		restored.update(12)
		_check(not restored.visible and restored.schedule == schedule, "disabled after restart")
		restored.mode = restored.schedule
		restored.update(11)
		_check(restored.visible == (schedule == Decor.Mode.ALWAYS), "restore schedule")
	var room := Room.new()
	root.add_child(room)
	room.show_layout(Room.Layout.ROOM, Room.Companion.BOTH, Room.Activity.WORK)
	room.set_christmas_mode(Decor.Mode.ALWAYS)
	_check(room.christmas.visible, "always visible")
	room.set_christmas_mode(Decor.Mode.OFF)
	_check(not room.christmas.visible, "decorations disabled")
	for character in 2:
		room.set_character(character)
		for mode in [Room.Layout.ROOM, Room.Layout.STRIP]:
			room.show_layout(mode, Room.Companion.BOTH, Room.Activity.WORK)
			var key := room._backdrop_key()
			var normal := room._compose_backdrop(key).get_data()
			room.set_christmas_mode(Decor.Mode.ALWAYS)
			_check(normal != room._compose_backdrop(key).get_data(), "tree replaces desk plant in either view")
			room.set_christmas_mode(Decor.Mode.OFF)
			_check(normal == room._compose_backdrop(key).get_data(), "plant restored in either view")
	await process_frame
	room.set_action_sounds(true)
	room.set_active(true)
	_check(is_equal_approx(room._thunder_voice.volume_db, -5.0 + linear_to_db(0.4)), "initial thunder gain")
	_check(room._music.stream == null, "music is opt-in")
	room.set_sound_level(Room.SoundChannel.MUSIC, 35)
	_check(room._music.playing and room._music.stream.loop_end > 0, "music starts and loops")
	var regular := room._music.stream
	var title := Label.new()
	room.add_child(title)
	room.music_title_changed.connect(title.set_text)
	room.set_christmas_mode(Decor.Mode.ALWAYS)
	var carol := room._music.stream as AudioStreamWAV
	_check(room._music.playing and carol.resource_path.ends_with("christmas_bells.wav")
		and carol.loop_mode == AudioStreamWAV.LOOP_FORWARD and carol.loop_end == 64 * carol.mix_rate
		and title.text == "圣诞铃声", "visible decorations select the looping carol and update the label")
	room.set_christmas_mode(Decor.Mode.OFF)
	_check(room._music.stream == regular and room._music.playing and title.text == "冬窗",
		"turning decorations off restores Winter Window")
	room.set_active(false)
	room.set_christmas_mode(Decor.Mode.ALWAYS)
	_check(not room._music.playing, "hide pauses music")
	room.set_active(true)
	_check(room._music.playing and room._music.stream == carol, "restore uses the current theme")
	room.set_action_sounds(false)
	_check(not room._music.playing, "global mute")
	room.set_christmas_mode(Decor.Mode.OFF)
	room.set_christmas_mode(Decor.Mode.ALWAYS)
	_check(not room._music.playing, "switching themes cannot override mute")
	room.set_sound_level(Room.SoundChannel.MUSIC, 0)
	await process_frame
	room.set_action_sounds(true)
	_check(not room._music.playing, "zero music volume remains silent")
	room.queue_free()
	await create_timer(0.25).timeout
	print("Season and music: ", "FAIL" if failed else "PASS")
	quit(int(failed))
