# qwen-sov PowerShell Installer
# Installs qwen-sov launcher for using your sovereign API with Qwen Code

Write-Host "=== qwen-sov PowerShell Installer ===" -ForegroundColor Cyan
Write-Host ""

$QwenDir = "$env:USERPROFILE\.qwen"
$QwenSovDir = "$env:USERPROFILE\qwen-sov"

Write-Host "Installing to: $QwenSovDir"
Write-Host ""

# Create .qwen directory if not exists
if (!(Test-Path $QwenDir)) {
    Write-Host "Creating .qwen directory..."
    New-Item -ItemType Directory -Path $QwenDir | Out-Null
}

# Create settings.json for sovereign API
Write-Host "Configuring Qwen settings for sovereign API..."
@'
{
  "customProviders": [
    {
      "name": "sovereign",
      "baseUrl": "http://72.61.78.161:8182/v1",
      "apiKey": "local",
      "models": ["sovereign"]
    }
  ],
  "defaultProvider": "sovereign",
  "defaultModel": "sovereign",
  "$version": 3,
  "security": {
    "auth": {
      "selectedType": "api-key"
    }
  },
  "model": {
    "name": "sovereign"
  }
}
'@ | Out-File -FilePath "$QwenDir\settings.json" -Encoding UTF8

# Create launcher script
Write-Host "Creating launcher script..."
@'
@echo off
set QWEN_CODE_SETTINGS_DIR=%USERPROFILE%\.qwen
qwen
'@ | Out-File -FilePath "$QwenSovDir\qwen-sov.bat" -Encoding UTF8

Write-Host ""
Write-Host "=== Installation Complete ===" -ForegroundColor Green
Write-Host ""
Write-Host "To add qwen-sov to your PATH, run:"
Write-Host "[Environment]::SetEnvironmentVariable('Path', `$env:Path + ';$QwenSovDir', 'User')" -ForegroundColor Yellow
Write-Host ""
Write-Host "Then restart your terminal and run: qwen-sov"
Write-Host ""
Write-Host "This launches Qwen Code with your sovereign API at http://72.61.78.161:8182/v1" -ForegroundColor Gray
