@echo off
setlocal
set "QWEN_CODE_SETTINGS_DIR=%USERPROFILE%\.qwen"
set "QWEN_SOV_HOME=%~dp0"
if "%QWEN_SOV_HOME:~-1%"=="\" set "QWEN_SOV_HOME=%QWEN_SOV_HOME:~0,-1%"
set "LOCAL_QWEN=%QWEN_SOV_HOME%\vendor\node_modules\.bin\qwen.cmd"
set "INSTALLED_QWEN=%USERPROFILE%\qwen-sov\vendor\node_modules\.bin\qwen.cmd"
if exist "%LOCAL_QWEN%" (
  call "%LOCAL_QWEN%" %*
) else if exist "%INSTALLED_QWEN%" (
  call "%INSTALLED_QWEN%" %*
) else (
  qwen %*
)
endlocal
