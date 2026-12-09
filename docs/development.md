# 本地构建 / Local development

## 环境 / Requirements

- macOS 13+，Python 3，Xcode 和 macOS SDK。
- Godot 4.7.2 和对应版本的 macOS 导出模板。
- 包含 `project.godot`、`devflow`、脚本、原生扩展源文件、素材与数据的工程目录。

从源码仓库根目录运行以下命令。Run these commands at the root of the Godot source checkout.

```sh
./devflow doctor
./devflow build-native
./devflow test
./devflow run
```

- `build-native` 编译前台应用识别、系统状态和键鼠计数使用的 macOS 扩展。
- `test` 验证桌宠动作、场景路线、布局与活动统计等逻辑。
- `./devflow build-macos` 导出本地验证用的应用。
- 已打开桌宠时，先从菜单栏爪印退出，再启动开发构建。

The native extension provides foreground app detection, system state and input counts. The test command covers behaviors including character actions, movement, layout and activity tracking. Use `./devflow build-macos` for a local test build. Quit the running desktop companion before starting another build.

## 工程入口 / Source map

| 路径 / Path | 职责 / Purpose |
| --- | --- |
| `scenes/desktop.tscn` | 桌宠场景入口 / desktop scene entry point |
| `scripts/desktop.gd` | 窗口、菜单与联动 / windows, menus and foreground app following |
| `scripts/room_art.gd` | 场景渲染与互动 / rendering and scene interaction |
| `native/macos/` | macOS 原生扩展 / native macOS extension |
| `locale/` | 界面翻译 / interface translations |
| `tests/` | 工程测试 / project tests |
