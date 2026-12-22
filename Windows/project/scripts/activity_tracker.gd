extends RefCounted

enum Activity { WORK, VIDEO, GAME, REST, IDLE, SLEEP, MUSIC }
enum Reason { NO_APP, BUILT_IN, CUSTOM, UNLISTED, INACTIVE }

const Atmosphere := preload("res://scripts/room_atmosphere.gd")
const NATIVE_CLASS := &"IdleRoomWindowsActivity"
const STABLE_SECONDS := 4.0
const DEFAULT_MINUTES := Vector3i(3, 10, 20)

# Exact executable basenames only. Launchers and helpers are independent.
const APPLICATIONS := {
	"code.exe": Activity.WORK,
	"cursor.exe": Activity.WORK,
	"devenv.exe": Activity.WORK,
	"pycharm64.exe": Activity.WORK,
	"idea64.exe": Activity.WORK,
	"rider64.exe": Activity.WORK,
	"studio64.exe": Activity.WORK,
	"webstorm64.exe": Activity.WORK,
	"goland64.exe": Activity.WORK,
	"datagrip64.exe": Activity.WORK,
	"clion64.exe": Activity.WORK,
	"sublime_text.exe": Activity.WORK,
	"notepad.exe": Activity.WORK,
	"notepad++.exe": Activity.WORK,
	"wordpad.exe": Activity.WORK,
	"windowsterminal.exe": Activity.WORK,
	"powershell.exe": Activity.WORK,
	"pwsh.exe": Activity.WORK,
	"cmd.exe": Activity.WORK,
	"conhost.exe": Activity.WORK,
	"gitextensions.exe": Activity.WORK,
	"githubdesktop.exe": Activity.WORK,
	"sourcetree.exe": Activity.WORK,
	"postman.exe": Activity.WORK,
	"apifox.exe": Activity.WORK,
	"trae.exe": Activity.WORK,
	"antigravity.exe": Activity.WORK,
	"codex.exe": Activity.WORK,
	"chatgpt.exe": Activity.WORK,
	"claude.exe": Activity.WORK,
	"docker.exe": Activity.WORK,
	"godot.exe": Activity.WORK,
	"unity.exe": Activity.WORK,
	"unrealeditor.exe": Activity.WORK,
	"winword.exe": Activity.WORK,
	"excel.exe": Activity.WORK,
	"powerpnt.exe": Activity.WORK,
	"outlook.exe": Activity.WORK,
	"olk.exe": Activity.WORK,
	"onenote.exe": Activity.WORK,
	"msaccess.exe": Activity.WORK,
	"visio.exe": Activity.WORK,
	"wps.exe": Activity.WORK,
	"et.exe": Activity.WORK,
	"wpp.exe": Activity.WORK,
	"wpsoffice.exe": Activity.WORK,
	"acrobat.exe": Activity.WORK,
	"acrord32.exe": Activity.WORK,
	"foxitpdfreader.exe": Activity.WORK,
	"sumatrapdf.exe": Activity.WORK,
	"chrome.exe": Activity.WORK,
	"firefox.exe": Activity.WORK,
	"msedge.exe": Activity.WORK,
	"brave.exe": Activity.WORK,
	"opera.exe": Activity.WORK,
	"vivaldi.exe": Activity.WORK,
	"arc.exe": Activity.WORK,
	"qqbrowser.exe": Activity.WORK,
	"quark.exe": Activity.WORK,
	"360se.exe": Activity.WORK,
	"360chrome.exe": Activity.WORK,
	"iexplore.exe": Activity.WORK,
	"wechat.exe": Activity.WORK,
	"weixin.exe": Activity.WORK,
	"wework.exe": Activity.WORK,
	"qq.exe": Activity.WORK,
	"tim.exe": Activity.WORK,
	"dingtalk.exe": Activity.WORK,
	"feishu.exe": Activity.WORK,
	"lark.exe": Activity.WORK,
	"teams.exe": Activity.WORK,
	"ms-teams.exe": Activity.WORK,
	"slack.exe": Activity.WORK,
	"zoom.exe": Activity.WORK,
	"wemeetapp.exe": Activity.WORK,
	"webex.exe": Activity.WORK,
	"discord.exe": Activity.WORK,
	"telegram.exe": Activity.WORK,
	"thunderbird.exe": Activity.WORK,
	"foxmail.exe": Activity.WORK,
	"baidunetdisk.exe": Activity.WORK,
	"onedrive.exe": Activity.WORK,
	"notion.exe": Activity.WORK,
	"obsidian.exe": Activity.WORK,
	"typora.exe": Activity.WORK,
	"zotero.exe": Activity.WORK,
	"figma.exe": Activity.WORK,
	"photoshop.exe": Activity.WORK,
	"illustrator.exe": Activity.WORK,
	"indesign.exe": Activity.WORK,
	"lightroom.exe": Activity.WORK,
	"blender.exe": Activity.WORK,
	"krita.exe": Activity.WORK,
	"clipstudiopaint.exe": Activity.WORK,
	"affinityphoto2.exe": Activity.WORK,
	"resolve.exe": Activity.WORK,
	"capcut.exe": Activity.WORK,
	"jianyingpro.exe": Activity.WORK,
	"obs64.exe": Activity.WORK,
	"paintdotnet.exe": Activity.WORK,
	"mspaint.exe": Activity.WORK,
	"code - insiders.exe": Activity.WORK,
	"adobe premiere pro.exe": Activity.WORK,
	"visual studio code.exe": Activity.WORK,
	"docker desktop.exe": Activity.WORK,
	"microsoft teams.exe": Activity.WORK,
	"网易邮箱大师.exe": Activity.WORK,
	"剪映专业版.exe": Activity.WORK,
	"vlc.exe": Activity.VIDEO,
	"mpv.exe": Activity.VIDEO,
	"potplayermini64.exe": Activity.VIDEO,
	"potplayermini.exe": Activity.VIDEO,
	"mpc-hc.exe": Activity.VIDEO,
	"mpc-hc64.exe": Activity.VIDEO,
	"mpc-be64.exe": Activity.VIDEO,
	"kmplayer.exe": Activity.VIDEO,
	"bilibili.exe": Activity.VIDEO,
	"douyin.exe": Activity.VIDEO,
	"qqlive.exe": Activity.VIDEO,
	"qyclient.exe": Activity.VIDEO,
	"iqiyi.exe": Activity.VIDEO,
	"youku.exe": Activity.VIDEO,
	"xmp.exe": Activity.VIDEO,
	"plex.exe": Activity.VIDEO,
	"jellyfinmediaplayer.exe": Activity.VIDEO,
	"netflix.exe": Activity.VIDEO,
	"wmplayer.exe": Activity.VIDEO,
	"bilibili desktop.exe": Activity.VIDEO,
	"哔哩哔哩.exe": Activity.VIDEO,
	"腾讯视频.exe": Activity.VIDEO,
	"爱奇艺.exe": Activity.VIDEO,
	"优酷.exe": Activity.VIDEO,
	"抖音.exe": Activity.VIDEO,
	"spotify.exe": Activity.MUSIC,
	"cloudmusic.exe": Activity.MUSIC,
	"qqmusic.exe": Activity.MUSIC,
	"kugou.exe": Activity.MUSIC,
	"kuwo.exe": Activity.MUSIC,
	"kwmusic.exe": Activity.MUSIC,
	"yesplaymusic.exe": Activity.MUSIC,
	"foobar2000.exe": Activity.MUSIC,
	"musicbee.exe": Activity.MUSIC,
	"aimp.exe": Activity.MUSIC,
	"itunes.exe": Activity.MUSIC,
	"applemusic.exe": Activity.MUSIC,
	"amazonmusic.exe": Activity.MUSIC,
	"deezer.exe": Activity.MUSIC,
	"tidal.exe": Activity.MUSIC,
	"listen1.exe": Activity.MUSIC,
	"网易云音乐.exe": Activity.MUSIC,
	"酷狗音乐.exe": Activity.MUSIC,
	"酷我音乐.exe": Activity.MUSIC,
	"apple music.exe": Activity.MUSIC,
	"cs2.exe": Activity.GAME,
	"dota2.exe": Activity.GAME,
	"valorant-win64-shipping.exe": Activity.GAME,
	"fortniteclient-win64-shipping.exe": Activity.GAME,
	"tslgame.exe": Activity.GAME,
	"overwatch.exe": Activity.GAME,
	"wow.exe": Activity.GAME,
	"wowclassic.exe": Activity.GAME,
	"hearthstone.exe": Activity.GAME,
	"starcraft.exe": Activity.GAME,
	"sc2_x64.exe": Activity.GAME,
	"genshinimpact.exe": Activity.GAME,
	"yuanshen.exe": Activity.GAME,
	"starrail.exe": Activity.GAME,
	"zenlesszonezero.exe": Activity.GAME,
	"robloxplayerbeta.exe": Activity.GAME,
	"minecraft.windows.exe": Activity.GAME,
	"gta5.exe": Activity.GAME,
	"gta5_enhanced.exe": Activity.GAME,
	"eldenring.exe": Activity.GAME,
	"cyberpunk2077.exe": Activity.GAME,
	"terraria.exe": Activity.GAME,
	"balatro.exe": Activity.GAME,
	"factorio.exe": Activity.GAME,
	"palworld-win64-shipping.exe": Activity.GAME,
	"b1-win64-shipping.exe": Activity.GAME,
	"blackmythwukong.exe": Activity.GAME,
	"r5apex.exe": Activity.GAME,
	"destiny2.exe": Activity.GAME,
	"witcher3.exe": Activity.GAME,
	"bg3.exe": Activity.GAME,
	"bg3_dx11.exe": Activity.GAME,
	"warframe.x64.exe": Activity.GAME,
	"league of legends.exe": Activity.GAME,
	"stardew valley.exe": Activity.GAME,
	"hollow knight.exe": Activity.GAME,
}
const UNRECOGNIZED := -1

var idle_minutes := DEFAULT_MINUTES
var delay := STABLE_SECONDS
var rules: Dictionary = {}
var reason := Reason.NO_APP
var candidate_activity := Activity.IDLE

var _candidate: Activity = Activity.IDLE
var _candidate_since := -1.0
var _asleep := false
# The last work or game action from a recognized app, kept for apps the table does not list.
var _held: Activity = Activity.WORK


## Duration belongs to the action on screen until a new one is confirmed, so the time spent
## debouncing a switch is not lost. An empty foreground (our own window, or none) records
## nothing, unless the tracker confirmed an action anyway, such as sleep.
static func recorded_category(next: int, displayed: int, bundle_id: String) -> int:
	return displayed if next >= 0 or not bundle_id.is_empty() else -1


static func native_available() -> bool:
	return ClassDB.class_exists(NATIVE_CLASS)


static func native_sample() -> Array:
	var identifier: String
	var app_name := ""
	if ClassDB.class_has_method(NATIVE_CLASS, &"frontmost_app_details"):
		var details: String = ClassDB.class_call_static(NATIVE_CLASS, &"frontmost_app_details")
		var fields := details.split("\n", true, 1)
		identifier = fields[0]
		if fields.size() > 1:
			app_name = fields[1].replace("\n", " ").strip_edges()
	else:
		identifier = ClassDB.class_call_static(NATIVE_CLASS, &"frontmost_bundle_id")
	return [identifier, ClassDB.class_call_static(NATIVE_CLASS, &"idle_seconds"), app_name]


static func game_ids_from_text(raw: String) -> PackedStringArray:
	var ids := PackedStringArray()
	for item in raw.to_lower().split(",", false):
		var identifier := item.strip_edges()
		if not identifier.is_empty() and identifier not in ids:
			ids.append(identifier)
	return ids


static func valid_bundle_id(identifier: String) -> bool:
	if identifier.length() <= 4 or identifier.length() > 255 or not identifier.ends_with(".exe"):
		return false
	if identifier != identifier.strip_edges() or identifier.begins_with("."):
		return false
	for character in identifier:
		if character.unicode_at(0) < 32 or character in "\\/:*?\"<>|,，":
			return false
	return true


static func valid_idle_minutes(minutes: Vector3i) -> bool:
	return minutes.x >= 1 and minutes.x < minutes.y and minutes.y < minutes.z and minutes.z <= 180


static func validated_rules(raw: Variant) -> Dictionary:
	var clean := {}
	if raw is Dictionary:
		for identifier in raw:
			if identifier is String and valid_bundle_id(identifier) and raw[identifier] in [
					Activity.WORK, Activity.VIDEO, Activity.GAME, Activity.MUSIC]:
				clean[identifier] = int(raw[identifier])
	return clean


static func classify(bundle_id: String, idle: float, games: PackedStringArray,
		minutes := DEFAULT_MINUTES, overrides: Dictionary = {}, local_hour := 12) -> Activity:
	var identifier := bundle_id.to_lower()
	var fallback: Activity = Activity.GAME if identifier in games else APPLICATIONS.get(identifier, Activity.IDLE)
	var kind: Activity = overrides.get(identifier, fallback)
	if Atmosphere.bedtime(local_hour) and idle >= minutes.z * 60:
		return Activity.SLEEP
	# Outside the sleep rule, a foreground player can be watched without input.
	if kind in [Activity.VIDEO, Activity.MUSIC]:
		return kind
	if idle >= minutes.y * 60:
		return Activity.REST
	if idle >= minutes.x * 60:
		return Activity.IDLE
	return kind


static func recognized(bundle_id: String, games := PackedStringArray(), overrides: Dictionary = {}) -> int:
	var identifier := bundle_id.to_lower()
	if identifier in overrides:
		return overrides[identifier]
	if identifier in games:
		return Activity.GAME
	return APPLICATIONS.get(identifier, UNRECOGNIZED)


## Maps a sample to what the room should show. Debounce is not applied here.
func _kind(bundle_id: String, idle: float, games: PackedStringArray, local_hour: int) -> Activity:
	var result := classify(bundle_id, idle, games, idle_minutes, rules, local_hour)
	var recognized_kind := recognized(bundle_id, games, rules)
	if result == Activity.SLEEP or (result in [Activity.REST, Activity.IDLE] and idle >= idle_minutes.x * 60.0):
		reason = Reason.INACTIVE
	elif bundle_id.is_empty():
		reason = Reason.NO_APP
	elif rules.has(bundle_id.to_lower()):
		reason = Reason.CUSTOM
	else:
		reason = Reason.UNLISTED if recognized_kind == UNRECOGNIZED else Reason.BUILT_IN
	if reason == Reason.UNLISTED:
		return _held
	return result


func reset() -> void:
	_candidate_since = -1.0


## The displayed action is kept while an unrecognized app is used with recent input, so the
## idle category only describes time away from the keyboard.
func observe(bundle_id: String, idle: float, now: float, games := PackedStringArray(), local_hour := 12, foreground_only := false) -> int:
	var kind := Activity.IDLE
	if foreground_only:
		if bundle_id.is_empty():
			reason = Reason.NO_APP
			if local_hour < Atmosphere.MORNING_HOUR and idle >= idle_minutes.z * 60.0:
				kind = Activity.SLEEP
		else:
			kind = _kind(bundle_id, 0.0, games, Atmosphere.MORNING_HOUR)
	else:
		kind = _kind(bundle_id, idle, games, local_hour)
	candidate_activity = kind
	if _asleep and kind != Activity.SLEEP:
		_asleep = false
		_candidate = kind
		_candidate_since = now
		return _accept(kind)
	if not foreground_only and bundle_id.is_empty() and kind != Activity.SLEEP:
		reset()
		return -1
	if _candidate_since < 0.0 or kind != _candidate:
		_candidate = kind
		_candidate_since = now
	if now - _candidate_since < delay:
		return -1
	_asleep = _candidate == Activity.SLEEP
	return _accept(_candidate)


func _accept(kind: Activity) -> int:
	if reason in [Reason.BUILT_IN, Reason.CUSTOM] and kind in [Activity.WORK, Activity.GAME]:
		_held = kind
	return kind
