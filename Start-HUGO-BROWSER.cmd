@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0Start-HugoBrowser.ps1" %*
if errorlevel 1 (
  echo.
  echo HUGO BROWSER could not start. Review the error above.
  pause
)
endlocal
