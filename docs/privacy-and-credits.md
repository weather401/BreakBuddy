# 隐私与素材署名 / Privacy and credits

## 隐私

- **前台应用**。应用在本机读取前台应用标识，以决定桌宠在电脑前的动作。联动无需录屏、辅助功能或输入监控权限。
- **每日统计**。运行期间按本地日期保存工作、娱乐和休息时长，以及键盘按下和鼠标点击的总数。键盘计数使用系统提供的累计值。可在「高级 → 使用统计」导出时长 CSV 或清空时长记录。
- **当地天气**。默认关闭。可手动选择城市或坐标，也可以主动请求一次系统定位。查询时，MET Norway 会收到用于查询的坐标与请求 IP。离线天气预览可直接使用。
- **软件更新**。支持应用内更新的发布构建从 GitHub 获取版本信息。登录时启动由用户在设置中开启。

## English

- **Foreground apps.** The app processes the foreground app identifier locally to select a computer-side action. App following requires no Screen Recording, Accessibility, or Input Monitoring permission.
- **Daily totals.** While running, the app stores work, leisure, and rest durations by local date, along with aggregate key press and mouse click counts. Keyboard counts come from a macOS counter that exposes no typed text. Export or clear duration records in **Advanced → Activity Stats**.
- **Local weather.** Off by default. Pick a city or coordinates manually, or explicitly request a one-time system location. MET Norway receives the forecast coordinates and request IP. Offline weather previews are available.
- **Updates and startup.** Builds with in-app updates fetch release information from GitHub. Launch at login is opt-in.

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
