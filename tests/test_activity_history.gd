extends SceneTree

const History := preload("res://scripts/activity_history.gd")
const DailyInput := preload("res://scripts/daily_input_counts.gd")
const Timeline := preload("res://scripts/activity_timeline.gd")
const DAY := "2026-12-01"
const NEXT := "2026-12-02"
var failures: Array[String] = []


func _check(result: bool, context: String) -> void:
	if not result:
		failures.append(context)


func _initialize() -> void:
	TranslationServer.set_locale("zh_CN")
	var path := OS.get_environment("TMPDIR").path_join("idle-room-history-%s.json" % OS.get_process_id())
	var history := History.new()
	history.storage = path
	history.observe(DAY, 0, 1.0)
	history.observe(DAY, 0, 2.0)
	_check(history.totals_for(DAY)[0] == 0.0 and not FileAccess.file_exists(path), "opt-in default")
	history.enabled = true
	history.observe(DAY, 0, 3.0)
	history.observe(DAY, 0, 4.0)
	history.observe(DAY, 1, 5.0)
	history.observe(DAY, 1, 6.0)
	history.observe(DAY, 1, 70.0)
	history.pause()
	history.observe(DAY, 0, 71.0)
	history.observe(NEXT, 0, 72.0)
	history.observe(NEXT, 0, 73.0)
	_check(history.totals_for(DAY)[0] == 1.0 and history.totals_for(DAY)[1] == 1.0, "no cross-action or suspension time")
	_check(history.totals_for(NEXT)[0] == 1.0, "local midnight splits without double counting")
	_check(history.flush() == OK and FileAccess.file_exists(path), "save aggregates")
	var restored := History.new()
	restored.storage = path
	restored.load_totals()
	_check(restored.totals_for(NEXT)[0] == 1.0, "read saved totals")
	var csv_path := path + ".csv"
	_check(restored.export_csv(csv_path) == OK, "CSV written")
	var csv := FileAccess.get_file_as_string(csv_path)
	_check(csv.contains("日期,大类,小类,秒数") and csv.count("工作,工作") == 2 and csv.count("工作,边听歌边工作") == 1,
		"CSV contains the group and small category of each day")
	TranslationServer.set_locale("en")
	_check(restored.export_csv(csv_path) == OK, "English CSV written")
	csv = FileAccess.get_file_as_string(csv_path)
	_check(csv.contains("Date,Category,Activity,Seconds") and csv.contains("Work,Work with music"),
		"CSV headers and action names follow the selected language")
	TranslationServer.set_locale("zh_CN")
	_check(restored.days() == ([DAY, NEXT] as Array[String]), "recorded days are listed oldest first")
	var json := FileAccess.get_file_as_string(path)
	_check(json.contains("days") and not json.contains("bundle") and not json.contains("observed_at"), "no foreground application or timestamps")
	restored.storage = path.path_join("unwritable.json")
	_check(restored.clear() != OK and restored.totals_for(NEXT)[0] == 1.0,
		"a failed clear keeps the saved totals visible")
	restored.storage = path
	_check(restored.clear() == OK, "clear saved records")
	var reread := History.new()
	reread.storage = path
	reread.load_totals()
	_check(reread.totals_for(DAY)[0] == 0.0 and reread.totals_for(NEXT)[0] == 0.0, "cleared records stay empty")
	_check_daily_input(path + ".input")
	_check_timeline()
	_check_categories()
	_check_legacy_file()
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(csv_path)
	for issue in failures:
		push_error(issue)
	print("Activity history: ", "PASS" if failures.is_empty() else "FAIL")
	quit(0 if failures.is_empty() else 1)


func _check_daily_input(path: String) -> void:
	var counts := DailyInput.new()
	counts.storage = path
	counts.load_today(DAY)
	counts.observe(DAY, 100, 400)
	counts.observe(DAY, 104, 403)
	_check(counts.total == Vector2i(4, 3), "input starts counting at launch")
	counts.flush()
	var restored := DailyInput.new()
	restored.storage = path
	restored.load_today(DAY)
	restored.observe(DAY, 127, 500)
	restored.observe(DAY, 129, 501)
	_check(restored.total == Vector2i(6, 4), "restart preserves totals and does not count while closed")
	restored.pause()
	restored.observe(DAY, 139, 504)
	_check(restored.total == Vector2i(6, 4), "paused input is never backfilled")
	restored.pause()
	restored.observe(NEXT, 140, 505)
	restored.observe(NEXT, 142, 510)
	_check(restored.total == Vector2i(2, 5), "local midnight resets counts and keeps the new day")
	restored.observe(NEXT, 0, 0)
	_check(restored.total == Vector2i(2, 5), "system counter reset does not underflow")
	_check(restored.clear() == OK and restored.total == Vector2i.ZERO, "clear input totals")
	restored.flush()
	_check(not FileAccess.file_exists(path), "exit does not recreate cleared counts")


func _check_timeline() -> void:
	var timeline := Timeline.new()
	var time := {"year": 2026, "month": 12, "day": 1, "hour": 22, "minute": 4}
	timeline.observe("工作", time)
	time.minute = 5
	timeline.observe("工作", time)
	_check(timeline.entries() == [{"title": "工作", "minute": 1324}], "repeated samples do not duplicate an activity")
	timeline.observe("边听歌边工作", time)
	_check(timeline.entries().back().title == "边听歌边工作", "distinct poses with the same base activity are recorded")
	for transition in range(1, 13):
		time.minute = 5 + transition
		timeline.observe(str(transition % 7), time)
	var recent := timeline.entries()
	_check(recent.size() == 10 and recent.front() == {"title": "3", "minute": 1328}
		and recent.back() == {"title": "5", "minute": 1337}, "the ten most recent transitions remain")
	time.day = 2
	time.hour = 0
	time.minute = 1
	timeline.observe("听音乐", time)
	_check(timeline.entries() == [{"title": "听音乐", "minute": 1}], "midnight starts a fresh timeline")


func _check_categories() -> void:
	var Cat := History.Categories
	var Act: Dictionary = Cat.Activity
	var Pose = Cat.Pose
	_check(Cat.leaf_for(Act.WORK, false, Pose.DEFAULT) == Cat.Leaf.WORK
		and Cat.leaf_for(Act.WORK, true, Pose.DEFAULT) == Cat.Leaf.WORK_MUSIC, "work and work with music are separate")
	_check(Cat.leaf_for(Act.GAME, false, Pose.DESK_GAME) == Cat.Leaf.PC_GAME
		and Cat.leaf_for(Act.GAME, false, Pose.DEFAULT) == Cat.Leaf.TV_GAME
		and Cat.leaf_for(Act.GAME, false, Pose.BED_HANDHELD) == Cat.Leaf.BED_HANDHELD, "game poses follow the scene")
	_check(Cat.leaf_for(Act.REST, false, Pose.BED_PHONE) == Cat.Leaf.BED_PHONE
		and Cat.group_of(Cat.Leaf.BED_PHONE) == Cat.Group.LEISURE, "phone in bed is leisure, not rest")
	_check(Cat.leaf_for(Act.MUSIC, false, Pose.BED_MUSIC) == Cat.Leaf.BED_MUSIC
		and Cat.leaf_for(Act.MUSIC, false, Pose.DEFAULT) == Cat.Leaf.MUSIC, "music on the sofa and in bed differ")
	for activity in 7:
		_check(Cat.leaf_for(activity, false, Pose.DEFAULT) in range(Cat.LEAF_COUNT), "every action has a category")
	_check(Cat.LEAF_TITLES.size() == Cat.LEAF_COUNT and Cat.LEAF_GROUPS.size() == Cat.LEAF_COUNT,
		"category tables are complete")
	var totals := []
	totals.resize(Cat.LEAF_COUNT)
	totals.fill(0.0)
	totals[Cat.Leaf.WORK] = 30.0
	totals[Cat.Leaf.WORK_MUSIC] = 10.0
	totals[Cat.Leaf.TV] = 5.0
	totals[Cat.Leaf.SLEEP] = 7.0
	_check(Cat.group_totals(totals) == [40.0, 5.0, 7.0], "groups add up their small categories")
	_check(Cat.day_title("2026-12-03") == "2026年12月3日 星期四", "day title shows year, month and day")
	_check(Cat.is_calendar_day("2024-02-29") and not Cat.is_calendar_day("2026-02-29")
		and not Cat.is_calendar_day("+026-12-03") and not Cat.is_calendar_day("2026-13-03"),
		"stored dates must be valid calendar days with four numeric year digits")
	_check(Cat.shift_day("2026-12-01", -1) == "2026-11-30" and Cat.shift_day("2026-12-31", 1) == "2027-01-01",
		"day stepping crosses month and year")


func _check_legacy_file() -> void:
	var path := OS.get_environment("TMPDIR").path_join("idle-room-history-legacy-%s.json" % OS.get_process_id())
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify({"version": 1, "days": {DAY: [10, 20, 30, 40, 50, 60, 70]}}))
	file.close()
	var history := History.new()
	history.storage = path
	history.load_totals()
	var Leaf = History.Categories.Leaf
	var totals := history.totals_for(DAY)
	_check(totals.size() == History.CATEGORY_COUNT and totals[Leaf.WORK] == 10.0 and totals[Leaf.TV] == 20.0
		and totals[Leaf.PC_GAME] == 30.0 and totals[Leaf.REST] == 40.0 and totals[Leaf.IDLE] == 50.0
		and totals[Leaf.SLEEP] == 60.0 and totals[Leaf.MUSIC] == 70.0, "version 1 totals move to the new categories")
	_check(history.flush() == OK, "migrated totals are saved in the new format")
	_check(FileAccess.get_file_as_string(path).contains("\"version\":%d" % History.VERSION), "saved file uses the current version")
	var previous := FileAccess.open(path, FileAccess.WRITE)
	previous.store_string(JSON.stringify({"version": 2, "days": {DAY: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]}}))
	previous.close()
	var migrated := History.new()
	migrated.storage = path
	migrated.load_totals()
	_check(migrated.totals_for(DAY)[Leaf.SLEEP] == 12.0 and migrated.totals_for(DAY)[Leaf.OFFICE_BROWSE] == 0.0,
		"version 2 records survive the new office browsing category")
	var malformed := FileAccess.open(path, FileAccess.WRITE)
	malformed.store_string(JSON.stringify({"version": 2.5, "days": {DAY: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]}}))
	malformed.close()
	var rejected := History.new()
	rejected.storage = path
	rejected.load_totals()
	_check(rejected.days().is_empty() and rejected.totals_for(DAY).size() == History.CATEGORY_COUNT,
		"a fractional schema version cannot install an array with missing categories")
	for raw in ["{", JSON.stringify({"version": History.VERSION + 1, "days": {}}), JSON.stringify({"version": History.VERSION, "days": {DAY: [1]}})]:
		var broken := FileAccess.open(path, FileAccess.WRITE)
		broken.store_string(raw)
		broken.close()
		var guarded := History.new()
		guarded.storage = path
		guarded.enabled = true
		guarded.load_totals()
		guarded.observe(NEXT, 0, 29.0)
		guarded.observe(NEXT, 0, 30.0)
		_check(guarded.read_only and guarded.flush() != OK and FileAccess.get_file_as_string(path) == raw,
			"failed reads protect original data on autosave and exit")
		_check(guarded.clear() == OK and not guarded.read_only, "explicit reset allows saves again")
	DirAccess.remove_absolute(path)
