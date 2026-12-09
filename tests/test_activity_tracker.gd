extends SceneTree

const Tracker := preload("res://scripts/activity_tracker.gd")
const Activity := Tracker.Activity

var failures: Array[String] = []


func _check(value: bool, label: String) -> void:
	if not value:
		failures.append(label)


func _initialize() -> void:
	var games := Tracker.game_ids_from_text(" com.Example.Game, com.example.game, ")
	_check(games == PackedStringArray(["com.example.game"]), "normalize game IDs")
	_check(Tracker.classify("com.apple.dt.Xcode", 0, games) == Activity.WORK, "Xcode")
	_check(Tracker.classify("com.todesktop.230313mzl4w4u92", 0, games) == Activity.WORK, "Cursor")
	_check(Tracker.classify("com.google.Chrome", 0, games) == Activity.WORK, "browser remains computer activity")
	_check(Tracker.classify("org.videolan.vlc", 1500, games) == Activity.VIDEO, "foreground media remains active")
	_check(Tracker.classify("com.apple.Music", 5, games) == Activity.MUSIC, "Music")
	_check(Tracker.classify("com.example.Game", 0, games) == Activity.GAME, "custom game")
	_check(Tracker.classify("com.valvesoftware.steam", 0, games) == Activity.IDLE, "launcher is not a game")
	_check(Tracker.classify("com.apple.dt.Xcode", 180, games) == Activity.IDLE, "idle threshold")
	_check(Tracker.classify("com.apple.dt.Xcode", 600, games) == Activity.REST, "rest threshold")
	_check(Tracker.classify("com.apple.dt.Xcode", 1200, games) == Activity.REST, "daytime quiet never triggers bedtime")

	_check(Tracker.classify("com.apple.dt.Xcode", 1200, games, Tracker.DEFAULT_MINUTES, {}, 21) == Activity.REST,
		"evening idle waits until bedtime")
	_check(Tracker.classify("com.apple.dt.Xcode", 1200, games, Tracker.DEFAULT_MINUTES, {}, 22) == Activity.SLEEP,
		"22:00 is the first bedtime hour")
	_check(Tracker.classify("org.videolan.vlc", 1200, games, Tracker.DEFAULT_MINUTES, {}, 2) == Activity.SLEEP,
		"overnight idle also applies to media left open")
	var overnight := Tracker.new()
	_check(overnight.observe("", 1200, 0, games, 22) == -1, "overnight idle starts debounce")
	_check(overnight.observe("", 1204, 4, games, 22) == Activity.SLEEP, "empty foreground still permits sleep")
	_check(overnight.observe("com.apple.dt.Xcode", 0, 5, games, 22) == Activity.WORK, "input wakes immediately")
	overnight.observe("com.apple.dt.Xcode", 1200, 10, games, 4)
	_check(overnight.observe("com.apple.dt.Xcode", 1204, 14, games, 4) == Activity.SLEEP, "sleep spans midnight")
	_check(overnight.observe("com.apple.dt.Xcode", 1205, 15, games, 5) == Activity.REST, "morning ends automatic sleep")
	var tracker := Tracker.new()
	_check(tracker.observe("com.apple.dt.Xcode", 0, 0, games) == -1, "work starts debounce")
	_check(tracker.observe("org.videolan.vlc", 0, 2, games) == -1, "rapid app switch")
	_check(tracker.observe("com.example.game", 0, 4, games) == -1, "game starts debounce")
	_check(tracker.observe("com.example.game", 0, 7.9, games) == -1, "game waits")
	_check(tracker.observe("com.example.game", 0, 8, games) == Activity.GAME, "game becomes stable")
	_check(tracker.observe("", 0, 8.1, games) == -1, "ignore own or unavailable foreground")
	_check(tracker.observe("com.example.game", 0, 9, games) == -1, "foreground gap resets debounce")

	var tuned := Tracker.new()
	tuned.rules = Tracker.validated_rules({"com.example.stream": Activity.VIDEO, "invalid": Activity.GAME})
	tuned.idle_minutes = Vector3i(1, 2, 3)
	tuned.delay = 2
	_check(tuned.rules.size() == 1, "only well-formed bundle rules survive")
	_check(tuned.observe("com.example.stream", 500, 0, games) == -1, "custom debounce")
	_check(tuned.observe("com.example.stream", 500, 2, games) == Activity.VIDEO, "custom video override remains active")
	_check(tuned.observe("com.apple.dt.Xcode", 130, 3, games) == -1, "custom rest threshold starts")
	_check(tuned.observe("com.apple.dt.Xcode", 130, 5, games) == Activity.REST, "configured idle thresholds apply")
	_check(not Tracker.valid_idle_minutes(Vector3i(4, 3, 20)), "idle cutoffs must be in order")
	_check(Tracker.classify("com.apple.Terminal", 0, games) == Activity.WORK, "terminal is built in")
	_check(Tracker.classify("com.tencent.xinWeChat", 0, games) == Activity.WORK, "chat is built in")
	_check(Tracker.classify("com.netease.163music", 600, games) == Activity.MUSIC, "domestic music player")
	_check(Tracker.classify("tv.danmaku.bili", 0, games) == Activity.VIDEO, "domestic video client")
	_check_expanded_app_rules()
	var foreground := Tracker.new()
	foreground.delay = 2
	foreground.observe("com.apple.dt.Xcode", 3600.0, 0.0, games, 1, true)
	_check(foreground.observe("com.apple.dt.Xcode", 3600.0, 2.0, games, 1, true) == Activity.WORK,
		"open foreground apps stay at the computer even after midnight")
	foreground.observe("", 3600.0, 3.0, games, 1, true)
	_check(foreground.observe("", 3600.0, 5.0, games, 1, true) == Activity.SLEEP,
		"the desktop enters sleep after midnight with enough idle time")
	_check(foreground.observe("org.videolan.vlc", 0.0, 6.0, games, 1, true) == Activity.VIDEO,
		"a foreground app wakes the character")
	foreground.observe("", 3600.0, 7.0, games, 23, true)
	_check(foreground.observe("", 3600.0, 9.0, games, 23, true) == Activity.IDLE,
		"desktop rest starts before midnight without forcing sleep")

	var unlisted := Tracker.new()
	var shown := -1
	for second in range(0, 5):
		var seen := unlisted.observe("com.example.unlisted", 1, second, games)
		shown = seen if seen >= 0 else shown
	_check(shown == Activity.WORK, "an unlisted app with input starts from the working action")
	_check(unlisted.observe("com.example.game", 0, 5, games) == -1, "listed game starts debounce")
	_check(unlisted.observe("com.example.game", 0, 9, games) == Activity.GAME, "listed game is recognized")
	_check(unlisted.observe("com.example.unlisted", 2, 10, games) == Activity.GAME,
		"an unlisted app with input keeps the last recognized action without flicker")
	_check(unlisted.observe("com.example.unlisted", 200, 15, games) == -1, "no input is still idle")
	_check(unlisted.observe("com.example.unlisted", 204, 19, games) == Activity.IDLE,
		"an unlisted app without input is idle")
	_check(unlisted.observe("com.example.unlisted", 0, 20, games) == -1, "input after idle starts debounce")
	_check(unlisted.observe("com.example.unlisted", 0, 24, games) == Activity.GAME,
		"input after idle restores the last recognized action")
	var brief_game := Tracker.new()
	brief_game.observe("com.example.game", 0, 0, games)
	brief_game.observe("com.example.unlisted", 0, 1, games)
	_check(brief_game.observe("com.example.unlisted", 0, 5, games) == Activity.WORK,
		"an unconfirmed game does not replace the fallback action")
	var media := Tracker.new()
	media.observe("org.videolan.vlc", 0, 0, games)
	media.observe("org.videolan.vlc", 0, 4, games)
	_check(media.observe("com.example.unlisted", 1, 5, games) == -1 and (
		media.observe("com.example.unlisted", 1, 9, games) == Activity.WORK),
		"a player is not carried over to an unlisted app")
	_check(Tracker.recorded_category(-1, Activity.WORK, "com.example.next") == Activity.WORK,
		"debounce time belongs to the action on screen")
	_check(Tracker.recorded_category(-1, Activity.WORK, "") == -1, "no foreground records nothing")
	_check(Tracker.recorded_category(Activity.SLEEP, Activity.REST, "") == Activity.REST,
		"a confirmed action keeps the displayed bucket for the interval that led to it")
	if Tracker.native_available():
		var sample := Tracker.native_sample()
		_check(sample[0] is String and sample[1] is float and is_finite(sample[1]) and sample[1] >= 0.0,
			"native extension exports expected types")
		_check(sample[2] is String, "foreground name is optional text")
	for failure in failures:
		push_error(failure)
	print("Activity tracker: ", "PASS" if failures.is_empty() else "FAIL")
	quit(0 if failures.is_empty() else 1)


func _check_expanded_app_rules() -> void:
	var expected := {
		"com.kingsoft.wpsoffice.mac": Activity.WORK,
		"com.apple.Pages": Activity.WORK,
		"com.apple.iWork.Pages": Activity.WORK,
		"com.google.antigravity": Activity.WORK,
		"com.openai.codex": Activity.WORK,
		"com.microsoft.teams2": Activity.WORK,
		"com.alibaba.DingTalkMac": Activity.WORK,
		"com.linear": Activity.WORK,
		"com.kagi.kagimacOS": Activity.WORK,
		"com.seriflabs.affinityphoto2": Activity.WORK,
		"org.mozilla.thunderbird": Activity.WORK,
		"com.webex.meetingmanager": Activity.WORK,
		"com.lemon.lvoverseas": Activity.WORK,
		"com.bilibili.bilibiliPC": Activity.VIDEO,
		"com.bytedance.douyin.desktop": Activity.VIDEO,
		"org.jellyfin.Jellyfin": Activity.VIDEO,
		"com.apple.podcasts": Activity.MUSIC,
		"com.amazon.music": Activity.MUSIC,
		"com.deezer.Deezer": Activity.MUSIC,
		"com.apple.Chess": Activity.GAME,
		"com.roblox.RobloxPlayer": Activity.GAME,
		"com.tencent.meeting": Activity.WORK,
		"com.tencent.mac.tdappdesktop": Activity.WORK,
		"com.tencent.qqbrowserappmac": Activity.WORK,
		"com.netease.macmail": Activity.WORK,
		"com.quark.desktop": Activity.WORK,
		"com.baidu.BaiduNetdisk-mac": Activity.WORK,
		"com.alicloud.smartdrive": Activity.WORK,
		"com.lemon.lvpro": Activity.WORK,
		"cn.apifox.app": Activity.WORK,
		"cn.trae.app": Activity.WORK,
		"com.xunlei.XLPlayer": Activity.VIDEO,
		"com.electron.yesplaymusic": Activity.MUSIC,
		"com.tencent.start.mac.Start": Activity.GAME,
	}
	for identifier: String in expected:
		_check(Tracker.recognized(identifier) == expected[identifier], identifier + " built-in classification")
	_check(Tracker.recognized("com.valvesoftware.steam") == Tracker.UNRECOGNIZED
		and Tracker.recognized("com.microsoft.teams2.helper") == Tracker.UNRECOGNIZED
		and Tracker.recognized("com.quark.desktop.helper") == Tracker.UNRECOGNIZED,
		"launchers and helpers do not inherit app classifications")
	_check(Tracker.recognized("com.tencent.meeting", PackedStringArray(),
		{"com.tencent.meeting": Activity.VIDEO}) == Activity.VIDEO,
		"custom rules override mainland app defaults")
	var custom := {"com.bilibili.bilibilipc": Activity.WORK}
	var games := PackedStringArray(["com.bilibili.bilibilipc"])
	_check(Tracker.classify("com.bilibili.bilibiliPC", 0, games, Tracker.DEFAULT_MINUTES, custom) == Activity.WORK,
		"custom rule overrides the built-in video rule and the game list")
	var tracker := Tracker.new()
	tracker.observe("com.apple.Chess", 0, 0)
	_check(tracker.observe("com.apple.Chess", 0, 4) == Activity.GAME, "recognized game settles")
	tracker.observe("com.kingsoft.wpsoffice.mac", 0, 5)
	_check(tracker.observe("com.kingsoft.wpsoffice.mac", 0, 9) == Activity.WORK,
		"switching from a game to WPS resumes working")
