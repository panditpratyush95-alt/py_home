@echo off
setlocal EnableExtensions
set "HERE=%~dp0"
echo ================================================
echo  py - prerequisite check and setup
echo ================================================
echo.
echo This helper checks Python and Ollama.
echo Python is required. Ollama is optional for local-model mode.
echo It does not install third-party Python packages.
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%HERE%Prerequisites\setup_prerequisites.ps1"
if errorlevel 1 (
  echo.
  echo A required prerequisite was not ready. Review the messages above.
  pause
  exit /b 1
)
echo.
echo Launching the normal py installer...
call "%HERE%Install py.bat"
exit /b %ERRORLEVEL%
