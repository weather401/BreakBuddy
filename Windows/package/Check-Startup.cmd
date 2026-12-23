@echo off
setlocal
pushd "%~dp0" || exit /b 1
echo Checking the current user's startup shortcut. No settings will be changed.
powershell.exe -NoProfile -NonInteractive -Command "$ErrorActionPreference='Stop'; $path=Join-Path ([Environment]::GetFolderPath('Startup')) 'BreakBuddy.lnk'; Write-Host $path; if (!(Test-Path -LiteralPath $path)) {throw 'Shortcut missing. Turn Launch at login off and back on.'}; $link=(New-Object -ComObject WScript.Shell).CreateShortcut($path); Write-Host 'Target:' $link.TargetPath; if ($link.TargetPath -ne (Get-Item -LiteralPath '.\BreakBuddy.exe').FullName -or $link.Arguments) {throw 'Unexpected startup target or arguments'}; Write-Host 'PASS: shortcut points to this copy. Check that Windows Startup Apps allows it.'"
set "result=%errorlevel%"
popd
pause
exit /b %result%
