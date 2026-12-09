extends SceneTree

const Resident := preload("res://scripts/resident_art.gd")
const Apartment := preload("res://scripts/apartment_art.gd")
const Room := preload("res://scripts/room_art.gd")

var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, issue: String) -> void:
	if not condition:
		failures.append(issue)


func _run() -> void:
	var resident := Resident.new()
	var boy := Resident.Character.BOY
	var girl := Resident.Character.GIRL
	var stride := Resident.STRIDE_DISTANCE
	_check(Resident.character_from_setting(null) == boy and Resident.character_from_setting(3) == boy
		and Resident.character_from_setting("1") == boy, "legacy and invalid preferences use the original boy")
	var saved := ConfigFile.new()
	saved.set_value("desktop", "character", girl)
	var loaded := ConfigFile.new()
	_check(loaded.parse(saved.encode_to_text()) == OK
		and Resident.character_from_setting(loaded.get_value("desktop", "character")) == girl,
		"the saved girl selection survives a settings round trip")
	_check(Resident.walk_phase(stride, stride) == 0
		and Resident.walk_phase(stride * 0.25, stride) == 1
		and Resident.walk_phase(stride * 0.5, stride) == 2
		and Resident.walk_phase(stride * 0.75, stride) == 3, "a stride visits all four phases in order")
	for choice in [boy, girl]:
		resident.character = choice
		var frames: Array[Texture2D] = []
		for phase in range(4):
			var frame := resident.walking_frame(stride * phase / 4.0, Vector2.RIGHT)
			_check(frame != null and not frames.has(frame), "each sideways phase has its own full-body sprite")
			frames.append(frame)
		_check(resident.walking_frame(stride, Vector2.LEFT) == frames[0],
			"left and right share a loop with a mirrored side view")
		_check(resident.walking_frame(0.0, Vector2.DOWN) != resident.walking_frame(0.0, Vector2.UP),
			"walking toward and away from the viewer use distinct sprites")
	var empty_bed := Apartment.empty_bed_frame(girl)
	_check(empty_bed != Apartment.empty_bed_frame(boy) and Apartment.sofa_texture(girl)
		!= Apartment.sofa_texture(boy), "resident switches both empty furniture sprites")
	for pose in [Apartment.Pose.DEFAULT, Apartment.Pose.BED_MUSIC, Apartment.Pose.BED_HANDHELD, Apartment.Pose.BED_PHONE]:
		var occupied := Apartment.occupied_bed_frame(pose, girl)
		_check(occupied != Apartment.occupied_bed_frame(pose, boy), "every bed pose uses the selected character")
		_check(occupied.get_size() == empty_bed.get_size(), "the girl bed retains its footprint in each pose")
	_check(Apartment.desk_frame(0, girl) != Apartment.desk_frame(2, girl)
		and Apartment.desk_frame(4, girl) == Apartment.desk_frame(0, girl), "girl has a looped desk action")
	for failure in failures:
		push_error(failure)
	print("Resident walk: ", "PASS" if failures.is_empty() else "FAIL")
	quit(0 if failures.is_empty() else 1)
