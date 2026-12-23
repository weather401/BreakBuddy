摸鱼搭子 BreakBuddy 0.9.63 · Windows 11 x64 便携版

完整解压到固定目录，双击 BreakBuddy.exe。请保留同目录的 BreakBuddy.pck 和 activity.dll。
首次启动在欢迎页选择场景和角色，点击「开始陪伴」。右键场景或点击系统托盘里的爪印打开设置。
开启点击穿透后，将鼠标移到场景顶部或底部中央，仍可使用快捷条。从系统托盘的爪印菜单可以关闭穿透。如果爪印被折叠，请点任务栏的向上箭头。
应用规则按程序文件名识别，例如 Code.exe。多个同名程序会共用规则。
键鼠音效请在「声音」中开启「场景声音」并调高「键鼠音量」。角色坐在工位时，按键和点击会发声，移动鼠标不发声。
自动定位请进入「当地天气 → 自动定位 → 获取当前位置」，授权成功后点「应用」。
统计和当地天气默认关闭。若系统定位不可用，可以直接搜索城市。数据目录为 %APPDATA%\BreakBuddy。
开启「登录时启动」后，按 Win+R 输入 shell:startup 可查看 BreakBuddy.lnk。旧版用户请在原目录先关闭再开启。若系统启动页已打开，请关闭后重新打开，查找 BreakBuddy 或摸鱼搭子。
运行 Check-Startup.cmd 可只读检查启动快捷方式是否指向当前目录的程序。
更换目录前请先关闭登录时启动，在新目录运行后再按需开启。退出请用爪印菜单。
此包未签名。请仅使用可信来源的副本。隐私说明与素材许可见 Licenses。
需要检测时，先退出桌宠，再运行 Check-Windows.cmd。第二阶段保持命令窗口在前台，或切换到记事本。

Extract the complete folder and run BreakBuddy.exe. Keep the PCK and DLL beside it.
Right-click the scene or use the tray paw for settings, click-through recovery and exit.
After enabling launch at login, run Check-Startup.cmd to verify the shortcut target.
For the optional smoke test, quit the app first, then run Check-Windows.cmd.

右键诊断（可选）
退出旧版本，运行 Diagnose-Menus.cmd。在 25 秒内分别右键托盘爪印和房间，中间点击桌面收起菜单。预览会自动退出并用记事本打开菜单日志。source=1 表示房间，source=2 表示托盘。hit=true 表示菜单中心可以接收鼠标点击。
