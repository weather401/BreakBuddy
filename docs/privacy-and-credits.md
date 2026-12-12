# 隐私与素材署名 / Privacy and credits

## 隐私

应用在你的 Mac 上识别前台应用、驱动角色动作并累计每日统计。键鼠总次数、活动时长、自定义联动规则和偏好设置保存在本机，应用不会将这些记录上传给开发者或其他服务器。

| 信息 | 用途与保存方式 |
| --- | --- |
| 前台应用名称和标识 | 在本机选择电脑桌前的活动。你配置的应用规则保存在本机。 |
| 键盘按下、鼠标点击累计次数和空闲时间 | 使用 macOS 系统计数驱动动作和当天统计。统计只保存总次数。 |
| 活动时长和近期角色动作 | 在本机保存工作、娱乐、休息时长和近期角色活动。时长可在「高级 → 使用统计」导出 CSV 或清空。 |
| 窗口边界、屏幕标识和会话状态 | 判断全屏、锁屏和息屏，并恢复不同布局的位置和大小。屏幕标识与位置偏好保存在本机。 |

键盘计数通过 macOS 累计计数接口完成，应用不会把键入文字、具体按键内容、密码、网页内容或鼠标点击对象记录进统计。前台应用联动和全屏判断无需录屏、辅助功能或输入监控权限。

当地天气默认关闭。离线模拟天气直接在本机显示。主动开启当地天气后，MET Norway 会收到所选坐标、应用的通用天气请求标识和请求 IP。城市名称搜索在本机完成。选择系统定位时，会请求一次位置，并在本机将经纬度取整到小数点后一位。可手动选择城市或坐标。

软件更新从 GitHub 及其下载服务获取版本清单和安装包，这些服务会收到正常联网请求的 IP 等连接信息。天气与更新请求不包含本机的键鼠计数、活动记录或自定义应用规则。

登录时启动由用户主动开启，由 macOS 登录项管理。用户手动导出 CSV、提交问题或分享截图时，可自行选择需要分享的内容。

## English

Foreground app recognition, character behavior, and daily statistics are processed on your Mac. Input totals, activity durations, custom app rules, and preferences are stored locally. The app does not upload these records to the developer or other servers.

| Information | Purpose and storage |
| --- | --- |
| Foreground app name and identifier | Choose computer-side activities locally. Custom rules are saved locally. |
| Aggregate key press and mouse click counts, and idle time | Drive animation and daily totals through macOS counters. Only aggregate counts enter the statistics. |
| Activity durations and recent character actions | Keep local work, leisure, and rest records. Export or clear duration totals in Advanced → Activity Stats. |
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

## 第三方署名 / Third-party credits

| 素材 / Asset | 来源和许可 / Source and terms |
| --- | --- |
| 游戏引擎 / Engine | [Godot Engine](https://godotengine.org/license/), MIT. See [Godot and bundled components](third-party/Godot.txt). |
| macOS 应用内更新 / In-app updates | [Sparkle 2.10.1](https://github.com/sparkle-project/Sparkle/tree/2.10.1). Update-enabled builds bundle the framework. See [Sparkle and bundled components](third-party/Sparkle.txt). |
| 当地天气 / Local forecast | [MET Norway](https://docs.api.met.no/doc/License.html), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The app maps forecasts to pixel-art weather states. [API terms](https://docs.api.met.no/doc/TermsOfService.html) |
| 离线城市索引 / Offline city index | [GeoNames source data](https://download.geonames.org/export/dump/), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The project extracts names, aliases, coordinates, and regions from `cities500`, `countryInfo`, and `admin1CodesASCII` and indexes them locally. |
| 键盘音效 / Key sound | SamsterBirdies, [Typing on a keyboard](https://freesound.org/people/SamsterBirdies/sounds/489424/), [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). `desk_soft_key_1.wav` is a roughly 24 ms excerpt near 0.34 s, with fades and gain adjustment. |
| 鼠标音效 / Mouse sounds | OwlStorm, [Mouse Clicks & Scrolls](https://freesound.org/people/OwlStorm/sounds/320146/), [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). The soft, crisp, and quiet mouse profiles use excerpts and gain variations of the clicks. |
| 狗叫声 / Dog barks | Glitchedtones, Freesound [Single 05](https://freesound.org/people/Glitchedtones/sounds/372528/) and [Single 06](https://freesound.org/people/Glitchedtones/sounds/372527/), [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). The source IDs are recorded next to `dog_shih_tzu_05.mp3` and `dog_shih_tzu_06.mp3` in the app code. |

## 文档参考 / Documentation references

- 引擎署名与随包许可文本参考 [Godot 的分发许可文档](https://docs.godotengine.org/en/stable/about/complying_with_licenses.html)。Godot 许可文件使用本项目构建引擎提供的许可证和版权信息。
- The macOS distribution guide adapts [Apple's Developer ID guidance](https://developer.apple.com/developer-id/) and [notarization documentation](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution) to the project scripts.
