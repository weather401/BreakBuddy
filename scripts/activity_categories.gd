extends RefCounted
## Two-level grouping for the statistics. Each small category is one action the room can show,
## so the recorded time always matches what the resident is doing on screen.

const Activity := preload("res://scripts/activity_tracker.gd").Activity
const Pose := preload("res://scripts/apartment_art.gd").Pose

enum Group { WORK, LEISURE, REST }
enum Leaf {
	WORK, WORK_MUSIC,
	TV, TV_GAME, PC_GAME, BED_HANDHELD, MUSIC, BED_MUSIC, BED_PHONE,
	REST, IDLE, SLEEP, OFFICE_BROWSE,
}

const GROUP_TITLES := ["工作", "娱乐", "休息"]
const GROUP_ICONS := ["💻", "🎮", "☕"]
const GROUP_COLORS := [Color("#65c9ef"), Color("#ffb86b"), Color("#78dda1")]
const LEAF_TITLES := [
	"工作", "边听歌边工作",
	"观看视频", "电视游戏", "电脑游戏", "床上玩掌机", "听音乐", "床上听歌", "床上玩手机",
	"休息", "窗边放空", "睡觉", "浏览资讯",
]
const LEAF_GROUPS := [
	Group.WORK, Group.WORK,
	Group.LEISURE, Group.LEISURE, Group.LEISURE, Group.LEISURE, Group.LEISURE, Group.LEISURE, Group.LEISURE,
	Group.REST, Group.REST, Group.REST, Group.LEISURE,
]
const LEAF_COUNT := 13
## Version 1 stored one total per room action in this order: work, video, game, rest, idle, sleep, music.
const LEGACY_LEAVES := [Leaf.WORK, Leaf.TV, Leaf.PC_GAME, Leaf.REST, Leaf.IDLE, Leaf.SLEEP, Leaf.MUSIC]
const ENGLISH_WEEKDAYS := ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
const ENGLISH_MONTHS := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]


## The small category of whatever the room is showing right now.
static func leaf_for(activity: int, work_music: bool, pose: int) -> int:
	match pose:
		Pose.DESK_GAME:
			return Leaf.PC_GAME
		Pose.BED_MUSIC:
			return Leaf.BED_MUSIC
		Pose.BED_HANDHELD:
			return Leaf.BED_HANDHELD
		Pose.BED_PHONE:
			return Leaf.BED_PHONE
	match activity:
		Activity.WORK:
			return Leaf.WORK_MUSIC if work_music else Leaf.WORK
		Activity.VIDEO:
			return Leaf.TV
		Activity.GAME:
			return Leaf.TV_GAME
		Activity.MUSIC:
			return Leaf.MUSIC
		Activity.REST:
			return Leaf.REST
		Activity.IDLE:
			return Leaf.IDLE
		Activity.SLEEP:
			return Leaf.SLEEP
	return Leaf.IDLE


static func group_of(leaf: int) -> int:
	return LEAF_GROUPS[leaf]


static func leaves_in(group: int) -> Array[int]:
	var result: Array[int] = []
	for leaf in LEAF_COUNT:
		if LEAF_GROUPS[leaf] == group:
			result.append(leaf)
	return result


## Seconds per group from one day's per-leaf seconds.
static func group_totals(leaf_totals: Array) -> Array:
	var result := [0.0, 0.0, 0.0]
	for leaf in mini(leaf_totals.size(), LEAF_COUNT):
		result[LEAF_GROUPS[leaf]] += leaf_totals[leaf]
	return result


static func from_legacy(values: Array) -> Array:
	var result: Array = []
	result.resize(LEAF_COUNT)
	result.fill(0.0)
	for index in mini(values.size(), LEGACY_LEAVES.size()):
		result[LEGACY_LEAVES[index]] += values[index]
	return result


## "2026-12-03" as "2026年12月3日 星期四"; anything malformed is returned unchanged.
static func day_title(day: String) -> String:
	if not is_calendar_day(day):
		return day
	var parts := day.split("-")
	var weekday: int = Time.get_datetime_dict_from_datetime_string(day + "T00:00:00", true).get("weekday", -1)
	var month := int(parts[1])
	if TranslationServer.get_locale().get_slice("_", 0) == "en":
		if month < 1 or month > 12 or weekday < 0 or weekday > 6:
			return day
		return "%s, %s %d, %d" % [ENGLISH_WEEKDAYS[weekday], ENGLISH_MONTHS[month - 1], int(parts[2]), int(parts[0])]
	var names := ["日", "一", "二", "三", "四", "五", "六"]
	var suffix: String = " 星期" + names[weekday] if weekday >= 0 and weekday < 7 else ""
	return "%d年%d月%d日%s" % [int(parts[0]), int(parts[1]), int(parts[2]), suffix]


static func is_calendar_day(day: String) -> bool:
	if day.length() != 10 or day[4] != "-" or day[7] != "-":
		return false
	for index in [0, 1, 2, 3, 5, 6, 8, 9]:
		var digit := day.unicode_at(index)
		if digit < 48 or digit > 57:
			return false
	var year := day.left(4).to_int()
	var month := day.substr(5, 2).to_int()
	var date := day.right(2).to_int()
	if year < 1 or month < 1 or month > 12 or date < 1 or date > 31:
		return false
	var leap := year % 4 == 0 and (year % 100 != 0 or year % 400 == 0)
	var days := [31, 29 if leap else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	return date <= days[month - 1]


static func shift_day(day: String, offset: int) -> String:
	var stamp := Time.get_unix_time_from_datetime_string(day + "T00:00:00")
	return Time.get_date_string_from_unix_time(stamp + offset * 86400)


static func duration_text(seconds: float) -> String:
	var amount := floori(seconds)
	var hours := amount / 3600
	var minutes := (amount % 3600) / 60
	if hours > 0:
		return TranslationServer.translate("%d 小时 %d 分") % [hours, minutes]
	if minutes > 0:
		return TranslationServer.translate("%d 分 %d 秒") % [minutes, amount % 60]
	return TranslationServer.translate("%d 秒") % amount
