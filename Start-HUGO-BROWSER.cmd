@echo off
setlocal
cd /d "%~dp0"
if not exist "%~dp0HUGO-BROWSER.exe" (
  echo HUGO-BROWSER.exe was not found. Extract the complete package first.
  pause
  exit /b 1
)
"%~dp0HUGO-BROWSER.exe"
if errorlevel 1 (
  echo.
  echo HUGO BROWSER could not start. Review the error dialog.
  pause
)
endlocal
