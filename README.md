# 牛马的一天

[English](README.en.md) · [下载 macOS 版](https://github.com/weather401/another-day-of-the-grind/releases) · [反馈问题](https://github.com/weather401/another-day-of-the-grind/issues)

**住在桌角的像素桌宠，陪你上班、摸鱼，也陪你发会儿呆。**

打开编辑器，角色坐到电脑前陪你工作。回到桌面，它会自己找点事做。你也可以让它去窗边透口气，顺手摸摸猫。

![云窗办公室实机截图，两个角色坐在各自的工位，窗外是城市夜景](docs/screenshots/cloudview-office.webp)

*云窗办公室 · macOS 实机截图*

## 两个场景，各有各的日常

| 场景 | 可以怎么玩 |
| --- | --- |
| **温馨小屋** | 选男孩或女孩，养橘猫、小狗，也可以两只一起养。点击宠物看它们回应，给食碗添食、水碗添水。角色可以打游戏、看电视、躺床上听歌，或到窗边站一会儿。 |
| **云窗办公室** | 两个人各有一个工位。你控制其中一位，另一位会自主打字、倒水或去窗边。忙累了可以在椅子上闭眼休息，也可以走到沙发上侧躺。 |

![温馨小屋场景预览，角色在电脑桌前，小屋里有床、沙发和电视](docs/screenshots/cozy-room-preview.webp)

*温馨小屋 · 场景美术预览*

## 把桌宠放进你的工作日

- **跟随应用**。切到编辑器、影音或游戏应用，角色会在电脑前做场景支持的对应动作。回到桌面后，它可以自行挑选休息动作。你也能给指定应用添加联动规则。
- **随时接管**。从快捷操作条切到手动，直接选一个动作。跟随模式下也可以安排一次 30 秒的窗边休息，结束后继续联动。
- **给桌面留点空间**。完整模式展示整间屋子，迷你模式聚焦当前活动区域。可以拖放、缩放，也可以开启点击穿透。从菜单栏爪印能随时找回桌宠。
- **把天气带进小屋**。窗景按本地时间在清晨、白天、傍晚和夜间切换。想下雨或看雪时，可用离线天气预览，也能按需开启当地天气。
- **回看今天的节奏**。在概览查看当天的键鼠计数。在高级设置查看按天累计的工作、娱乐与休息时长，也可以导出 CSV。

![温馨小屋迷你布局渲染，电脑桌旁有两只宠物](docs/screenshots/cozy-room-mini-preview.png)

*迷你布局 · 早期工程渲染预览*

## 安装与上手

1. 在 [GitHub Releases](https://github.com/weather401/another-day-of-the-grind/releases) 选择 macOS ZIP。应用要求 **macOS 13 或更新版本**，构建目标包含 Apple 芯片与 Intel。
2. 解压，将 **Another Day of the Grind.app** 拖入「应用程序」，再从 Finder 打开。
3. 点击菜单栏爪印进入「设置 → 外观」，选择场景、布局和语言。把鼠标移到场景顶部或底部中央，可唤出快捷操作条。

应用在本机统计时长与键鼠次数。当地天气为可选联网功能。详见[隐私和素材署名](docs/privacy-and-credits.md)。

## 开发与反馈

使用 Godot 和 macOS 原生扩展构建，步骤见[本地构建说明](docs/development.md)。项目源码使用 [MIT 许可证](LICENSE)。第三方项目、素材及引用文档见[署名说明](docs/privacy-and-credits.md)。遇到问题时，欢迎在 [Issues](https://github.com/weather401/another-day-of-the-grind/issues) 附上应用版本、macOS 版本、芯片型号和复现步骤。
