@echo off
REM qwen-sov Windows Installer
REM Installs qwen-sov launcher for using your sovereign API with Qwen Code

echo === qwen-sov Windows Installer ===
echo.

set QWEN_DIR=%USERPROFILE%\.qwen
set QWEN_SOV_DIR=%USERPROFILE%\qwen-sov

echo Installing to: %QWEN_SOV_DIR%
echo.

REM Create .qwen directory if not exists
if not exist "%QWEN_DIR%" (
    echo Creating .qwen directory...
    mkdir "%QWEN_DIR%"
)

REM Create settings.json for sovereign API
echo Configuring Qwen settings for sovereign API...
(
echo {
echo   "customProviders": [
echo     {
echo       "name": "sovereign",
echo       "baseUrl": "http://72.61.78.161:8182/v1",
echo       "apiKey": "local",
echo       "models": ["sovereign"]
echo     }
echo   ],
echo   "defaultProvider": "sovereign",
echo   "defaultModel": "sovereign",
echo   "$version": 3,
echo   "security": {
echo     "auth": {
echo       "selectedType": "api-key"
echo     }
echo   },
echo   "model": {
echo     "name": "sovereign"
echo   }
echo }
) > "%QWEN_DIR%\settings.json"

REM Create launcher script
echo Creating launcher script...
(
echo @echo off
echo set QWEN_CODE_SETTINGS_DIR=%%USERPROFILE%%\.qwen
echo qwen
) > "%QWEN_SOV_DIR%\qwen-sov.bat"

echo.
echo === Installation Complete ===
echo.
echo To add qwen-sov to your PATH, run in PowerShell as Admin:
echo [Environment]::SetEnvironmentVariable('Path', $env:Path + ';%QWEN_SOV_DIR%', 'User')
echo.
echo Then restart your terminal and run: qwen-sov
echo.
echo This launches Qwen Code with your sovereign API at http://72.61.78.161:8182/v1
pause
