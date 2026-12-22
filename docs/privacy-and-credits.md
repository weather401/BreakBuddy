# 隐私与素材署名 / Privacy and credits

## 隐私

应用在你的 Mac 上识别前台应用并驱动角色动作。全新安装默认关闭「保存本机统计」，已有用户沿用原设置。关闭统计后停止累计活动时长和键鼠次数，联动仍可使用。可在「设置 → 使用统计」分别清空两类记录。键鼠总次数、活动时长、自定义联动规则和偏好设置保存在本机，应用不会将这些记录上传给开发者或其他服务器。

| 信息 | 用途与保存方式 |
| --- | --- |
| 前台应用名称和标识 | 在本机选择电脑桌前的活动。你配置的应用规则保存在本机。 |
| 键盘按下、鼠标点击累计次数和空闲时间 | 使用 macOS 系统计数驱动动作和当天统计。统计只保存总次数。 |
| 活动时长和近期角色动作 | 启用统计后在本机保存工作、娱乐、休息时长。最近动作只在本次运行的内存中显示。时长可在「设置 → 使用统计」导出 CSV 或清空。 |
| 窗口边界、屏幕标识和会话状态 | 判断全屏、锁屏和息屏，并恢复不同布局的位置和大小。屏幕标识与位置偏好保存在本机。 |

键盘计数通过 macOS 累计计数接口完成，应用不会把键入文字、具体按键内容、密码、网页内容或鼠标点击对象记录进统计。前台应用联动和全屏判断无需录屏、辅助功能或输入监控权限。

当地天气默认关闭。离线模拟天气直接在本机显示。主动开启当地天气后，MET Norway 会收到所选坐标、应用的通用天气请求标识和请求 IP。城市名称搜索在本机完成。选择系统定位时，会请求一次位置，并在本机将经纬度取整到小数点后一位。可手动选择城市或坐标。

软件更新从 GitHub 及其下载服务获取版本清单和安装包，这些服务会收到正常联网请求的 IP 等连接信息。天气与更新请求不包含本机的键鼠计数、活动记录或自定义应用规则。

登录时启动由用户主动开启，由 macOS 登录项管理。用户手动导出 CSV、提交问题或分享截图时，可自行选择需要分享的内容。

## English

New installations start with local statistics off. Upgrades retain existing settings. Turning off statistics stops counting input and activity time while app following continues. Clear each separately in Settings → Activity Stats. Recent actions stay in memory for this session. Input totals, activity durations, custom app rules, and preferences are stored locally. The app does not upload these records to the developer or other servers.

| Information | Purpose and storage |
| --- | --- |
| Foreground app name and identifier | Choose computer-side activities locally. Custom rules are saved locally. |
| Aggregate key press and mouse click counts, and idle time | Drive animation and daily totals through macOS counters. Only aggregate counts enter the statistics. |
| Activity durations and recent character actions | Keep local work, leisure, and rest records. Export or clear duration totals in Settings → Activity Stats. |
| Window bounds, display identifier, and session state | Detect fullscreen, lock, and sleep, and restore layout placement and size. Display and position preferences are saved locally. |

Input statistics exclude typed text, individual key contents, passwords, page content, and click targets. App following and fullscreen detection require no Screen Recording, Accessibility, or Input Monitoring permission.

The local forecast is off by default. Offline weather previews run locally. When you enable the forecast, MET Norway receives the selected coordinates, the app's generic weather request identifier, and the request IP. City name search runs locally. System location is requested once when you choose it, and coordinates are rounded to one decimal place on your Mac. You may also select a city or coordinates manually.

Update checks and downloads contact GitHub and its download services. These services receive connection information such as the request IP. Weather and update requests do not contain your input totals, activity records, or custom app rules.

Launch at login is opt-in and managed by macOS. You choose what to share when exporting CSV files, reporting an issue, or sharing screenshots.

## 源码许可 / Source code license

项目自有源码采用 [MIT](../LICENSE) 许可证，版权署名为 weather401。图像、音频与第三方数据按各自授权使用。

Project-owned source code is available under the [MIT License](../LICENSE), copyright weather401. Artwork, audio, and third-party data follow their respective terms.

## 项目生成素材 / Assets created for this project

- 云窗办公室夜景由项目对话生成，并以同一白天窗景为底图调整楼群灯光。工位窗前的男女角色背影也有项目内的生成记录。
- The Cloudview Office skyline at night was created in the project conversation and adapted from the daylight view. The project also records the creation of the boy and girl sprites seen from behind at the office window.

项目作者 weather401 确认下列音效由 Codex 为本项目制作。项目记录里保留了音效的使用记录和文件名。

The project author, weather401, identifies the following sound effects as commissioned from Codex for this project. The project records document their filenames and use.

| 音效 / Sound effect | 文件 / Files |
| --- | --- |
| 猫叫 / Cat meows | `cat_meow.wav`, `cat_mew.wav` |
| 小雨、中雨、大雨 / Light, moderate, and heavy rain | `rain_light.wav`, `rain_moderate.wav`, `rain_heavy.wav` |
| 雪天环境音和雷声 / Snow ambience and thunder | `snow_breeze.wav`, `thunder_roll.wav` |
| 男孩轻鼾 / Boy's soft snore | `boy_soft_snore.wav` |
| 远处烟花 / Distant fireworks | `fireworks_distant_1.wav`, `fireworks_distant_2.wav`, `fireworks_distant_3.wav` |

《圣诞铃声》为传统曲目《We Wish You a Merry Christmas》的项目自制器乐编曲与合成录音。Christmas Bells is an in-house synthesized arrangement of the traditional carol We Wish You a Merry Christmas.

《冬窗》是为本项目合成的原创电钢琴循环曲。Winter Window is an original electric piano loop synthesized for this project.

## 第三方署名 / Third-party credits

| 素材 / Asset | 来源和许可 / Source and terms |
| --- | --- |
| 游戏引擎 / Engine | [Godot Engine](https://godotengine.org/license/), MIT. See [Godot and bundled components](third-party/Godot.txt). |
| macOS 应用内更新 / In-app updates | [Sparkle 2.10.1](https://github.com/sparkle-project/Sparkle/tree/2.10.1). Update-enabled builds bundle the framework. See [Sparkle and bundled components](third-party/Sparkle.txt). |
| 当地天气 / Local forecast | [MET Norway](https://docs.api.met.no/doc/License.html), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The app maps forecasts to pixel-art weather states. [API terms](https://docs.api.met.no/doc/TermsOfService.html) |
| 离线城市索引 / Offline city index | [GeoNames source data](https://download.geonames.org/export/dump/), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The project extracts names, aliases, coordinates, and regions from `cities500`, `countryInfo`, and `admin1CodesASCII` and indexes them locally. |
| 键盘音效 / Key sound | SamsterBirdies, [Typing on a keyboard](https://freesound.org/people/SamsterBirdies/sounds/489424/), [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). `desk_soft_key_1.wav` is a roughly 24 ms excerpt near 0.34 s, with fades and gain adjustment. The four felt_key variants filter this excerpt and add synthesized key resonance. |
| 鼠标音效 / Mouse sounds | OwlStorm, [Mouse Clicks & Scrolls](https://freesound.org/people/OwlStorm/sounds/320146/), [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). The soft, crisp, and quiet mouse profiles use excerpts and gain variations of the clicks. |
| 狗叫声 / Dog barks | Glitchedtones, Freesound [Single 05](https://freesound.org/people/Glitchedtones/sounds/372528/) and [Single 06](https://freesound.org/people/Glitchedtones/sounds/372527/), [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). The source IDs are recorded next to `dog_shih_tzu_05.mp3` and `dog_shih_tzu_06.mp3` in the app code. |

## 文档参考 / Documentation references

- 引擎署名与随包许可文本参考 [Godot 的分发许可文档](https://docs.godotengine.org/en/stable/about/complying_with_licenses.html)。Godot 许可文件使用本项目构建引擎提供的许可证和版权信息。
- The macOS distribution guide adapts [Apple's Developer ID guidance](https://developer.apple.com/developer-id/) and [notarization documentation](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution) to the project scripts.

### 办公室光影试用版 · 2026-12-14

晚霞窗景 `skyline_dusk.png` 与独立摆件图集 `winter_details.png` 由本项目对话生成。后者包含小树、礼物、格纹搭毯与垂吊绿植。角色、键鼠联动、天气与灯光由程序分层绘制。

### 办公室角色试用版 · 2026-12-14

依据项目参考图 A03、A04，在本项目对话中生成了四张透明图集。工位坐姿使用 `staff_round.png`，迷你男角色行走和举杯使用 `hoodie.png`，空椅和举杯使用 `coffee_break.png`，花环、书本、文具与绿植使用 `office_accents.png`。衣服、光照与动作由场景和当前活动驱动。完整办公室行走、同事交谈和沙发休息等仍使用旧素材。

### 办公室动作与家具 · 2026-12-14

本项目对话依据工位造型和 A03、A04 生成了三套行走与交谈图集（`navy_motion.png`、`cream_motion.png`、`coral_motion.png`）、四阶段沙发休息图集（`lounge_motion.png`）和家具图集（`oak_details.png`）。办公室根据布局和角色选用服装，走路按路程切帧，交谈与休息由程序驱动。

### 云窗办公室 · 昼夜与节日 · 2026-12-14

按本项目提供的 A03、A04 重新生成了完整和迷你室内底图（studio_shell、studio_compact_shell）、双桌（studio_full_desks、studio_desks）、晴朗晚霞（studio_sunset、compact_dusk）、台灯与杯子等摆件（studio_accessories）和节日装饰（studio_trim）。沙发过渡动作来自本项目生成的 lounge_inbetweens。文件均位于 art/office，格式为 PNG。屏幕、时间、天气、点按区域和灯泡明暗由程序控制。非晚霞时段的天气窗景继续使用项目原有天气图集。
