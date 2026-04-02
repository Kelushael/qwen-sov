param(
    [string]$BaseUrl = "http://72.61.78.161:8182/v1",
    [string]$ApiKey = "local",
    [string]$Model = "sovereign",
    [switch]$ForceVendorInstall
)

$ErrorActionPreference = "Stop"

function Ensure-Dir([string]$Path) {
    New-Item -ItemType Directory -Force -Path $Path | Out-Null
}

function Get-NpmCommand {
    $node = Get-Command node -ErrorAction SilentlyContinue
    if (-not $node) {
        throw "Node.js is required. Install Node.js 18+ first."
    }

    $npmCmd = Join-Path (Split-Path $node.Source) "npm.cmd"
    if (Test-Path $npmCmd) {
        return $npmCmd
    }

    $npm = Get-Command npm -ErrorAction SilentlyContinue
    if ($npm) {
        return $npm.Source
    }

    throw "npm is required. Install Node.js/npm first."
}

function Add-UserPath([string]$Dir) {
    $current = [Environment]::GetEnvironmentVariable("Path", "User")
    $parts = @()
    if ($current) {
        $parts = $current -split ';' | Where-Object { $_ }
    }

    if ($parts -notcontains $Dir) {
        $updated = @($parts + $Dir) -join ';'
        [Environment]::SetEnvironmentVariable("Path", $updated, "User")
        if (($env:Path -split ';') -notcontains $Dir) {
            $env:Path = "$env:Path;$Dir"
        }
    }
}

function Merge-Settings([string]$SettingsPath, [string]$ResolvedBaseUrl, [string]$ResolvedApiKey, [string]$ResolvedModel) {
    $scriptPath = Join-Path $env:TEMP "qwen-sov-merge-settings.js"
    @'
const fs = require("fs");
const [settingsPath, baseUrl, apiKey, model] = process.argv.slice(2);
let data = {};
if (fs.existsSync(settingsPath)) {
  try {
    data = JSON.parse(fs.readFileSync(settingsPath, "utf8"));
  } catch {
    data = {};
  }
}
const providers = Array.isArray(data.customProviders)
  ? data.customProviders.filter((provider) => !(provider && provider.name === "sovereign"))
  : [];
providers.push({ name: "sovereign", baseUrl, apiKey, models: [model] });
data.customProviders = providers;
data.defaultProvider = "sovereign";
data.defaultModel = model;
data.$version = data.$version || 3;
data.security = typeof data.security === "object" && data.security ? data.security : {};
data.security.auth = typeof data.security.auth === "object" && data.security.auth ? data.security.auth : {};
data.security.auth.selectedType = "api-key";
data.model = typeof data.model === "object" && data.model ? data.model : {};
data.model.name = model;
fs.writeFileSync(settingsPath, JSON.stringify(data, null, 2));
'@ | Set-Content -Path $scriptPath -Encoding UTF8

    try {
        & node $scriptPath $SettingsPath $ResolvedBaseUrl $ResolvedApiKey $ResolvedModel | Out-Null
        if ($LASTEXITCODE -ne 0) {
            throw "Failed to merge settings.json"
        }
    }
    finally {
        Remove-Item -Path $scriptPath -Force -ErrorAction SilentlyContinue
    }
}

Write-Host "=== qwen-sov Installer ===" -ForegroundColor Cyan
Write-Host ""

$QwenDir = Join-Path $env:USERPROFILE ".qwen"
$InstallRoot = Join-Path $env:USERPROFILE "qwen-sov"
$VendorDir = Join-Path $InstallRoot "vendor"
$BinDir = Join-Path $env:USERPROFILE "bin"
$SettingsPath = Join-Path $QwenDir "settings.json"
$LauncherPath = Join-Path $BinDir "qwen-sov.bat"
$RepoLauncherPath = Join-Path $InstallRoot "qwen-sov.bat"
$LocalQwen = Join-Path $VendorDir "node_modules\\.bin\\qwen.cmd"

Write-Host "Installing to: $InstallRoot"
Write-Host ""

Ensure-Dir $QwenDir
Ensure-Dir $InstallRoot
Ensure-Dir $VendorDir
Ensure-Dir $BinDir

$npmCmd = Get-NpmCommand
if ($ForceVendorInstall -or !(Test-Path $LocalQwen)) {
    Write-Host "Installing bundled qwen-code..."
    & $npmCmd install --prefix $VendorDir qwen-code tiktoken
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to install qwen-code."
    }
}

if ((Test-Path $SettingsPath) -and !(Test-Path "$SettingsPath.bak")) {
    Copy-Item $SettingsPath "$SettingsPath.bak"
}

Write-Host "Configuring Qwen settings..."
Merge-Settings -SettingsPath $SettingsPath -ResolvedBaseUrl $BaseUrl -ResolvedApiKey $ApiKey -ResolvedModel $Model

$launcher = @'
@echo off
setlocal
set "QWEN_CODE_SETTINGS_DIR=%USERPROFILE%\.qwen"
set "QWEN_SOV_HOME=%USERPROFILE%\qwen-sov"
set "LOCAL_QWEN=%QWEN_SOV_HOME%\vendor\node_modules\.bin\qwen.cmd"
if exist "%LOCAL_QWEN%" (
  call "%LOCAL_QWEN%" %*
) else (
  qwen %*
)
endlocal
'@

Set-Content -Path $LauncherPath -Value $launcher -Encoding ASCII
Set-Content -Path $RepoLauncherPath -Value $launcher -Encoding ASCII
Add-UserPath $BinDir

Write-Host ""
Write-Host "=== Installation Complete ===" -ForegroundColor Green
Write-Host "qwen-sov is installed in $BinDir"
Write-Host "Settings live at $SettingsPath"
Write-Host ""
Write-Host "Try: qwen-sov --help" -ForegroundColor Yellow
