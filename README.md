# 摸鱼搭子 · BreakBuddy

**你负责上班，搭子负责提醒你，窗外的晚霞快结束了。**

一款住在 Mac 和 Windows 桌角的像素桌宠。打开编辑器，搭子也坐回电脑前。切回桌面，它可能已经去看风景了。旁边那位同事还在敲键盘，看来今天轮到他值班。

[macOS 预览版](https://github.com/weather401/another-day-of-the-grind/releases/download/v0.9.61-breakbuddy.1/BreakBuddy-0.9.61-macOS.zip) · [Windows x64 测试版](https://github.com/weather401/another-day-of-the-grind/releases/download/v0.9.61-breakbuddy.1/BreakBuddy-0.9.61-Windows-x64.zip) · [版本说明与校验](https://github.com/weather401/another-day-of-the-grind/releases/tag/v0.9.61-breakbuddy.1) · [English](README.en.md) · [本地构建](docs/development.md) · [反馈问题](https://github.com/weather401/another-day-of-the-grind/issues)

![云窗办公室的落日照在木地板上，女孩站在窗边，男孩还在写代码](docs/screenshots/breakbuddy/break.webp)

> **0.9.61 预览版 1** · macOS 包已签名，未经 Apple 公证，系统可能阻止打开。Windows 包未签名，尚未实机验证。需要稳定版可下载 [Mac 正式版「牛马的一天」](https://github.com/weather401/another-day-of-the-grind/releases/tag/v0.9.61)。本页场景来自预览版，仓库源码仍对应旧版。

## 先领一位同事

- **macOS 13 及以上（Apple 芯片 / Intel）** 退出旧版，解压后把 **BreakBuddy.app** 拖到「应用程序」。
- **Windows 11 x64** 完整解压到固定目录，双击 **BreakBuddy.exe**。请保留同目录的 PCK 和 DLL。

首次打开，在欢迎页选好角色和房间，点「开始陪伴」。右键场景，或点 Mac 菜单栏、Windows 系统托盘里的爪印打开设置。鼠标移到场景顶部或底部中央，就能叫出快捷操作条。

## 云窗办公室 · 最短的会，开 30 秒

![白天的云窗办公室，两张工位面朝城市，左边是咖啡机和沙发](docs/screenshots/breakbuddy/office.webp)

两张桌子，一整面落地窗。你选的角色跟随前台应用，另一位自己安排时间，工作、倒水、去窗边。常用应用认错了？可以给它单独指定动作。

试试在跟随模式的动作菜单里选 **「临时休息（30 秒）」**。搭子会去窗边放空，时间一到，自动跟上你当前的应用。你也够时间站起来伸个懒腰。

## 温馨小屋 · 猫狗双全，房租全免

![雪花飘过挂着彩灯的窗户，女孩在书桌前画画，橘猫和小狗各守一边](docs/screenshots/breakbuddy/home.webp)

换个角色，连房间也跟着换。喜欢鲜花和粉色窗帘，还是火箭模型和星空海报？橘猫和小狗可以二选一，也可以全都要。

- **点点猫狗**，看它们怎么回应。再给食碗添粮、水碗加水，等它们自己过来。
- **点一下工位上的杯子**，搭子就会喝一口。至于屏幕外那杯，得你自己来。
- **手动选个游戏**，沙发前的电视和被窝里的掌机都能派上用场。

| 雨夜，客厅开一局 | 雪夜，被窝再开一局 |
| --- | --- |
| ![男孩坐在蓝色扶手椅上玩电视游戏，窗外下着大雨](docs/screenshots/breakbuddy/rain.webp) | ![女孩窝在床上玩掌机，床边趴着橘猫](docs/screenshots/breakbuddy/console.webp) |

窗景可以跟着本地时间从清晨走到深夜，也能一直停在喜欢的时刻。雨、雪、雾和雷雨都可以离线预览。天气合适的夜晚，偶尔还有烟花，搭子会停下手里的事去看。

## 桌面太挤？给搭子换个小工位

| 迷你小屋 | 迷你办公室 |
| --- | --- |
| ![迷你小屋里的床、画桌和橘猫](docs/screenshots/breakbuddy/mini-home.webp) | ![迷你办公室的两个工位和雪夜灯串](docs/screenshots/breakbuddy/mini-office.webp) |

完整布局能看见整间屋子，迷你布局只留眼前这块地方。拖动场景挪位置，拉动边角调大小。开启 **点击穿透** 就能点到后面的窗口。想重新摸猫，去菜单栏或系统托盘的爪印里关掉穿透。

## 今天专注了吗？问的是搭子

「设置 → 概览」里的心情、精力和专注属于角色。工作会提高专注，也会消耗精力。听歌、休息或睡觉能让它缓过来。你今天表现如何，猫没有评分权限。

想回顾一天，可以看键鼠总次数，或按工作、娱乐、休息查看角色活动时长。手动选的动作也会计入时长，记录可导出为 CSV 或清空。

<details>
<summary>查看公开版的角色状态和应用规则</summary>

![公开版概览中的角色心情、精力和专注](docs/screenshots/settings-character-status.webp)

![公开版按活动分类的应用联动规则](docs/screenshots/settings-rules.webp)

</details>

## 隐私与本地数据

预览版首次安装默认关闭本机统计。Windows 按 EXE 文件名匹配应用，数据保存在 `%APPDATA%\BreakBuddy`。以下说明针对 macOS。

**前台应用识别在本机完成。键鼠总次数、活动时长、应用联动规则和偏好设置保存在你的 Mac 上，应用不会把这些记录上传给开发者或其他服务器。**

| 使用的信息 | 用途与保存方式 |
| --- | --- |
| 前台应用名称和标识 | 在本机判断角色该做什么。你添加的应用规则保存在本机。 |
| 键盘、鼠标累计次数与空闲时间 | 驱动角色动作，统计当天总次数。计数使用 macOS 的累计计数接口，键入的文字、具体按键内容和鼠标点击对象不进入统计。 |
| 活动时长和近期动作 | 在本机记录工作、娱乐、休息的时长和角色近期活动。时长可由你导出或清空。 |
| 窗口尺寸、屏幕和会话状态 | 判断全屏、锁屏和息屏，以及恢复桌宠的位置与大小。应用联动无需录屏、辅助功能或输入监控权限。 |

**联网功能由你按需使用。** 当地天气默认关闭。开启后，应用把选定地点的坐标发给 MET Norway 获取预报，服务方同时能看到请求 IP。主动选择系统定位时，仅使用一次位置请求，并在本机把坐标取整到小数点后一位。也可以手动选城市，或一直使用离线模拟天气。

检查更新和下载版本会连接 GitHub 及其下载服务。天气和更新请求不附带本机的键鼠计数、活动时长或联动规则。登录时启动由你在设置中开启。

更多信息见[隐私与素材署名](docs/privacy-and-credits.md)。

## 开发与反馈

源码采用 [MIT 许可证](LICENSE)。[本地构建说明](docs/development.md)列出 Godot 与 macOS 原生扩展的构建步骤。[素材和第三方署名](docs/privacy-and-credits.md)列出引擎、音效、天气数据及参考文档的来源。

欢迎在 [Issues](https://github.com/weather401/another-day-of-the-grind/issues) 提交建议或问题，附上应用版本、操作系统版本、芯片型号和复现步骤即可。
