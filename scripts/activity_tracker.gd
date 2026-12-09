extends RefCounted

enum Activity { WORK, VIDEO, GAME, REST, IDLE, SLEEP, MUSIC }
enum Reason { NO_APP, BUILT_IN, CUSTOM, UNLISTED, INACTIVE }

const Atmosphere := preload("res://scripts/room_atmosphere.gd")
const NATIVE_CLASS := &"IdleRoomMacActivity"
const STABLE_SECONDS := 4.0
const DEFAULT_MINUTES := Vector3i(3, 10, 20)

# Match exact bundle IDs so related helpers and launchers do not inherit an activity.
const APPLICATIONS := {
	# Development and AI.
	"com.apple.dt.xcode": Activity.WORK,
	"com.todesktop.230313mzl4w4u92": Activity.WORK,
	"com.microsoft.vscode": Activity.WORK,
	"com.microsoft.vscodeinsiders": Activity.WORK,
	"com.google.antigravity": Activity.WORK,
	"com.google.android.studio": Activity.WORK,
	"com.jetbrains.intellij": Activity.WORK,
	"com.jetbrains.pycharm": Activity.WORK,
	"com.jetbrains.webstorm": Activity.WORK,
	"com.jetbrains.rider": Activity.WORK,
	"com.jetbrains.goland": Activity.WORK,
	"com.jetbrains.datagrip": Activity.WORK,
	"dev.zed.zed": Activity.WORK,
	"org.godotengine.godot": Activity.WORK,
	"com.unity3d.unityeditor5.x": Activity.WORK,
	"com.docker.docker": Activity.WORK,
	"com.github.githubclient": Activity.WORK,
	"com.torusknot.sourcetree": Activity.WORK,
	"com.postmanlabs.mac": Activity.WORK,
	"com.insomnia.app": Activity.WORK,
	"com.tinyapp.tableplus": Activity.WORK,
	"org.jkiss.dbeaver.core.product": Activity.WORK,
	"com.danpristupov.fork": Activity.WORK,
	"com.sublimemerge": Activity.WORK,
	"com.openai.chat": Activity.WORK,
	"com.openai.codex": Activity.WORK,
	"com.anthropic.claudefordesktop": Activity.WORK,
	"com.apple.terminal": Activity.WORK,
	"com.googlecode.iterm2": Activity.WORK,
	"dev.warp.warp-stable": Activity.WORK,
	"com.mitchellh.ghostty": Activity.WORK,
	"org.alacritty": Activity.WORK,
	"net.kovidgoyal.kitty": Activity.WORK,
	"com.sublimetext.4": Activity.WORK,
	# Browsers.
	"com.apple.safari": Activity.WORK,
	"com.apple.safaritechnologypreview": Activity.WORK,
	"com.google.chrome": Activity.WORK,
	"com.google.chrome.beta": Activity.WORK,
	"org.chromium.chromium": Activity.WORK,
	"org.mozilla.firefox": Activity.WORK,
	"com.microsoft.edgemac": Activity.WORK,
	"company.thebrowser.browser": Activity.WORK,
	"com.brave.browser": Activity.WORK,
	"com.operasoftware.opera": Activity.WORK,
	"com.vivaldi.vivaldi": Activity.WORK,
	"com.kagi.kagimacos": Activity.WORK,
	"app.zen-browser.zen": Activity.WORK,
	# Documents, notes, and organization.
	"com.apple.iwork.pages": Activity.WORK,
	"com.apple.iwork.numbers": Activity.WORK,
	"com.apple.iwork.keynote": Activity.WORK,
	"com.apple.pages": Activity.WORK,
	"com.apple.numbers": Activity.WORK,
	"com.apple.keynote": Activity.WORK,
	"com.microsoft.word": Activity.WORK,
	"com.microsoft.excel": Activity.WORK,
	"com.microsoft.powerpoint": Activity.WORK,
	"com.microsoft.onenote.mac": Activity.WORK,
	"com.microsoft.onedrive": Activity.WORK,
	"com.kingsoft.wpsoffice.mac": Activity.WORK,
	"org.libreoffice.script": Activity.WORK,
	"com.adobe.acrobat.pro": Activity.WORK,
	"com.adobe.reader": Activity.WORK,
	"com.apple.preview": Activity.WORK,
	"com.apple.notes": Activity.WORK,
	"com.apple.reminders": Activity.WORK,
	"com.apple.ical": Activity.WORK,
	"com.apple.freeform": Activity.WORK,
	"com.apple.textedit": Activity.WORK,
	"md.obsidian": Activity.WORK,
	"notion.id": Activity.WORK,
	"abnerworks.typora": Activity.WORK,
	"com.linear": Activity.WORK,
	"com.basecamp.basecamp": Activity.WORK,
	"com.lukilabs.lukiapp.craft": Activity.WORK,
	# Design and content creation.
	"com.figma.desktop": Activity.WORK,
	"com.bohemiancoding.sketch3": Activity.WORK,
	"com.canva.affinity": Activity.WORK,
	"com.seriflabs.affinitydesigner2": Activity.WORK,
	"com.seriflabs.affinityphoto2": Activity.WORK,
	"com.seriflabs.affinitypublisher2": Activity.WORK,
	"com.adobe.photoshop": Activity.WORK,
	"com.adobe.illustrator": Activity.WORK,
	"com.adobe.lightroomcc": Activity.WORK,
	"com.adobe.premierepro": Activity.WORK,
	"com.adobe.aftereffects": Activity.WORK,
	"org.blenderfoundation.blender": Activity.WORK,
	"com.apple.finalcut": Activity.WORK,
	"com.apple.imovieapp": Activity.WORK,
	"com.apple.logic10": Activity.WORK,
	"com.apple.garageband10": Activity.WORK,
	"com.cockos.reaper": Activity.WORK,
	"org.audacityteam.audacity": Activity.WORK,
	"org.audacityteam.audacity4": Activity.WORK,
	"com.apple.photos": Activity.WORK,
	"com.blackmagic-design.davinciresolve": Activity.WORK,
	"com.lemon.lvoverseas": Activity.WORK,
	"com.obsproject.obs-studio": Activity.WORK,
	# Mail, chat, and meetings.
	"com.apple.mail": Activity.WORK,
	"com.apple.mobilesms": Activity.WORK,
	"com.apple.facetime": Activity.WORK,
	"com.microsoft.outlook": Activity.WORK,
	"org.mozilla.thunderbird": Activity.WORK,
	"com.microsoft.teams": Activity.WORK,
	"com.microsoft.teams2": Activity.WORK,
	"com.tencent.xinwechat": Activity.WORK,
	"com.tencent.qq": Activity.WORK,
	"com.tinyspeck.slackmacgap": Activity.WORK,
	"com.electron.lark": Activity.WORK,
	"com.alibaba.dingtalkmac": Activity.WORK,
	"com.tencent.weworkmac": Activity.WORK,
	"us.zoom.xos": Activity.WORK,
	"com.cisco.webexmeetingsapp": Activity.WORK,
	"com.webex.meetingmanager": Activity.WORK,
	"com.hnc.discord": Activity.WORK,
	"com.whatsapp.whatsapp": Activity.WORK,
	"org.whispersystems.signal-desktop": Activity.WORK,
	"ru.keepcoder.telegram": Activity.WORK,
	"org.telegram.desktop": Activity.WORK,
	# Mainland China macOS clients. Use shipped app bundle IDs, not mobile IDs.
	"com.tencent.meeting": Activity.WORK,
	"com.tencent.tencentmeeting": Activity.WORK,
	"com.tencent.mac.tdappdesktop": Activity.WORK,
	"com.tencent.qqbrowserappmac": Activity.WORK,
	"com.netease.macmail": Activity.WORK,
	"com.quark.desktop": Activity.WORK,
	"com.baidu.baidunetdisk-mac": Activity.WORK,
	"com.alicloud.smartdrive": Activity.WORK,
	"net.nutstore.osxapp": Activity.WORK,
	"com.xunlei.thunder": Activity.WORK,
	"com.youdao.note.youdaonotemac": Activity.WORK,
	"com.youdao.youdaodict": Activity.WORK,
	"com.yuque.app": Activity.WORK,
	"com.mubu.desktop": Activity.WORK,
	"net.xmind.vana.app": Activity.WORK,
	"com.lemon.lvpro": Activity.WORK,
	"com.snipaste": Activity.WORK,
	"com.tencent.wechat.devtools": Activity.WORK,
	"io.dcloud.hbuilderx": Activity.WORK,
	"cn.apifox.app": Activity.WORK,
	"cn.trae.app": Activity.WORK,
	# Video and music playback stay active during short periods without input.
	"com.apple.quicktimeplayerx": Activity.VIDEO,
	"com.apple.tv": Activity.VIDEO,
	"com.apple.dvdplayer": Activity.VIDEO,
	"com.colliderli.iina": Activity.VIDEO,
	"org.videolan.vlc": Activity.VIDEO,
	"io.mpv": Activity.VIDEO,
	"com.firecore.infuse": Activity.VIDEO,
	"tv.danmaku.bili": Activity.VIDEO,
	"com.bilibili.bilibilipc": Activity.VIDEO,
	"com.bytedance.douyin.desktop": Activity.VIDEO,
	"com.youku.mac": Activity.VIDEO,
	"com.iqiyi.player": Activity.VIDEO,
	"com.tencent.tenvideo": Activity.VIDEO,
	"com.xunlei.xlplayer": Activity.VIDEO,
	"tv.plex.desktop": Activity.VIDEO,
	"org.jellyfin.jellyfin": Activity.VIDEO,
	"com.stremio.stremio-shell-macos": Activity.VIDEO,
	"com.westbridge.stremio": Activity.VIDEO,
	"com.eltima.elmediaplayer": Activity.VIDEO,
	"com.apple.music": Activity.MUSIC,
	"com.apple.podcasts": Activity.MUSIC,
	"com.spotify.client": Activity.MUSIC,
	"com.netease.163music": Activity.MUSIC,
	"com.tencent.qqmusic": Activity.MUSIC,
	"com.tencent.qqmusicmac": Activity.MUSIC,
	"com.electron.yesplaymusic": Activity.MUSIC,
	"com.tidal.desktop": Activity.MUSIC,
	"com.amazon.music": Activity.MUSIC,
	"com.deezer.deezer": Activity.MUSIC,
	"com.listen1.listen1": Activity.MUSIC,
	"com.foobar2000.mac": Activity.MUSIC,
	"com.qobuz.qobuzdesktop": Activity.MUSIC,
	"com.qobuz.desktop": Activity.MUSIC,
	# Games with their own macOS bundle IDs.
	"com.apple.chess": Activity.GAME,
	"com.aspyr.civ6.appstore": Activity.GAME,
	"com.roblox.robloxplayer": Activity.GAME,
	"org.openemu.openemu": Activity.GAME,
	"org.dolphin-emu.dolphin": Activity.GAME,
	"com.tencent.start.mac.start": Activity.GAME,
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
	if identifier.length() > 180 or identifier.begins_with(".") or identifier.ends_with(".") or (
			not identifier.contains(".") or identifier.contains("..")):
		return false
	for character in identifier:
		if not character in "abcdefghijklmnopqrstuvwxyz0123456789.-_":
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
