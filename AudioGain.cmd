@echo off

setlocal

chcp 65001 >nul

pushd "%~dp0"

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0AudioGain.ps1" %*

set "EXITCODE=%ERRORLEVEL%"

popd

if "%~1"=="" if not "%EXITCODE%"=="0" pause >nul

exit /b %EXITCODE%

