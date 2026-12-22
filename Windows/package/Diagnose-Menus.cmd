@echo off
setlocal
pushd "%~dp0"
echo Right-click the tray paw and the room in the next 25 seconds.
echo This temporary preview will close automatically.
start "" /wait "BreakBuddy.exe" --log-file "%TEMP%\BreakBuddy-menus.log" -- --preview --trace-menu
findstr /B /C:"Menu " "%TEMP%\BreakBuddy-menus.log" > "%TEMP%\BreakBuddy-menu-events.txt"
notepad "%TEMP%\BreakBuddy-menu-events.txt"
popd
