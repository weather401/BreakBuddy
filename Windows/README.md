# BreakBuddy 0.9.64 · Windows 11 x64

[下载便携版 / Download portable ZIP](https://github.com/weather401/BreakBuddy/releases/download/v0.9.64/BreakBuddy-0.9.64-Windows-x64.zip) · [项目首页](../README.md) · [English](../README.en.md)

完整解压后运行 `BreakBuddy.exe`，把 `BreakBuddy.pck` 和 `activity.dll` 留在同一目录。右键场景或点击系统托盘的爪印打开设置。联动规则按 EXE 文件名匹配，偏好和记录保存在 `%APPDATA%\BreakBuddy`。

Extract the entire folder and run `BreakBuddy.exe` alongside its PCK and DLL. Open settings from the scene or the tray paw. App rules match executable names. Preferences and local records live in `%APPDATA%\BreakBuddy`.

[0.9.64 宠物叫声设置 / Pet call frequency](../docs/releases/v0.9.64.md) · [启动项检查 / Launch at login](../docs/releases/v0.9.63.md)

## 在 macOS 上交叉构建 / Cross-build on macOS

在仓库根目录运行以下命令。需要 Python 3.9+、Xcode 命令行工具、Godot 4.7.2 和同版本 Windows 导出模板。可通过 `GODOT_BIN` 指定 Godot 可执行文件，通过 `GODOT_TEMPLATES` 指定包含 Windows 模板的版本目录。

Run from the repository root with Python 3.9+, Xcode Command Line Tools, Godot 4.7.2 and matching Windows export templates. Set `GODOT_BIN` or `GODOT_TEMPLATES` for custom paths.

```sh
cd Windows
python3 -m pip install --target tools/compiler ziglang==0.14.1
python3 -m pip install --target tools/pe lief==0.16.6
./build.sh
```

输出为 `dist/BreakBuddy-0.9.64-Windows-x64.zip` 和同名 SHA-256 文件。脚本编译原生扩展，运行 Godot 测试，导出正式版，写入图标和版本信息，再检查压缩包及资源包启动。日志在 `reports/` 和 `project/reports/`。

The build compiles the native extension, runs the Godot tests, exports and brands the executable, then checks the ZIP and starts the resource pack. Look in `dist/` for the portable ZIP and checksum. Logs go to `reports/` and `project/reports/`.

| 目录 / Directory | 用途 / Purpose |
| --- | --- |
| [project](project/) | 独立 Godot 工程、资源和测试 / Standalone Godot project, assets and tests |
| [native](native/) | Win32 托盘、键鼠、定位与应用识别 / Tray, input, location and app detection |
| [tools](tools/) | 构建环境、版本资源和打包 / Build environment, branding and packaging |
| [package](package/) | 随包说明、检查脚本和许可证 / Instructions, diagnostics and licenses |

`native/fixture.cpp` 为 macOS 上的自动化测试提供固定输入。Windows 运行时加载 `activity.dll`。手动检查前先退出桌宠，再运行包内的 `Check-Windows.cmd`。

The macOS test harness uses fixed inputs from `native/fixture.cpp`. Windows loads `activity.dll`. Quit the app before running the optional `Check-Windows.cmd` diagnostic.
