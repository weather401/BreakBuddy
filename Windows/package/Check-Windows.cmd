@echo off
setlocal
pushd "%~dp0"
echo Checking the desktop, menus and window behavior...
start "" /wait "BreakBuddy.exe" --log-file "%TEMP%\BreakBuddy-desktop.log" -- --preview --verify-desktop
if errorlevel 1 goto fail
findstr /C:"Desktop smoke: PASS" "%TEMP%\BreakBuddy-desktop.log" >nul || goto fail
echo Keep this console or Notepad in the foreground for 6 seconds.
start "" /wait "BreakBuddy.exe" --log-file "%TEMP%\BreakBuddy-activity.log" -- --preview --verify-activity
if errorlevel 1 goto fail
findstr /C:"Activity smoke: PASS" "%TEMP%\BreakBuddy-activity.log" >nul || goto fail
echo PASS
popd
pause
exit /b 0
:fail
echo FAILED. See "%TEMP%\BreakBuddy-desktop.log" and "%TEMP%\BreakBuddy-activity.log".
popd
pause
exit /b 1
