<#
.SYNOPSIS
    Bootstraps Equalizer APO + Peace GUI and installs DT 990 Pro presets on any Windows 10/11 PC.
.PARAMETER DefaultPreset
    Which preset to activate by default: 'Main' (default) or 'DeepBass'.
#>
param(
    [ValidateSet('Main', 'DeepBass')]
    [string]$DefaultPreset = 'Main',
    [string]$ApoDir = 'C:\Program Files\EqualizerAPO'
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$configDir = Join-Path $ApoDir 'config'
$dlDir = Join-Path $repoRoot 'downloads'

Write-Host "=== DT 990 Pro Audio Setup ===" -ForegroundColor Cyan

# 1. Check Equalizer APO & Peace GUI installation
$hasApo = Test-Path (Join-Path $ApoDir 'EqualizerAPO.dll')
$hasPeace = Test-Path (Join-Path $configDir 'Peace.exe')

if (-not $hasApo -or -not $hasPeace) {
    New-Item -ItemType Directory -Force -Path $dlDir | Out-Null
    Write-Host "Equalizer APO or Peace GUI is not installed yet. Downloading official SourceForge installers..." -ForegroundColor Yellow

    if (-not $hasApo) {
        $apoExe = Join-Path $dlDir 'EqualizerAPO64-Setup.exe'
        if (-not (Test-Path $apoExe)) {
            curl.exe -L -o $apoExe "https://sourceforge.net/projects/equalizerapo/files/latest/download" --silent --show-error
        }
        Write-Host "  [1] Run: $apoExe" -ForegroundColor White
        Write-Host "      -> In Configurator/DeviceSelector, check ONLY your audio interface / headphones playback device." -ForegroundColor Gray
        Write-Host "      -> Reboot Windows after installing Equalizer APO." -ForegroundColor Gray
    }

    if (-not $hasPeace) {
        $peaceExe = Join-Path $dlDir 'PeaceSetup.exe'
        if (-not (Test-Path $peaceExe)) {
            curl.exe -L -o $peaceExe "https://sourceforge.net/projects/peace-equalizer-apo-extension/files/latest/download" --silent --show-error
        }
        Write-Host "  [2] After reboot, run: $peaceExe -> Install -> choose 'Full Interface'." -ForegroundColor White
    }

    Write-Host "`nOnce Equalizer APO and Peace are installed, re-run this script to copy and activate all presets." -ForegroundColor Cyan
    exit 0
}

# 2. Copy presets via sync-presets.ps1
& (Join-Path $PSScriptRoot 'sync-presets.ps1') -ApoDir $ApoDir

# 3. Activate chosen default preset
$presetMap = @{
    'Main'     = @{
        Name  = 'DT990 - 1. Open Stage & Punch (MAIN)'
        Peace = 'DT990 - 1. Open Stage & Punch (MAIN).peace'
        Txt   = '01_Open_Stage_and_Punch_MAIN.txt'
    }
    'DeepBass' = @{
        Name  = 'DT990 - 1B. Open Stage & Deep Bass'
        Peace = 'DT990 - 1B. Open Stage & Deep Bass.peace'
        Txt   = '01B_Open_Stage_and_Deep_Bass.txt'
    }
}

$chosen = $presetMap[$DefaultPreset]
$peaceSrc = Join-Path $repoRoot ("presets\peace\" + $chosen.Peace)
$txtSrc = Join-Path $repoRoot ("presets\apo-txt\" + $chosen.Txt)

# Stop Peace briefly so it doesn't overwrite peace.ini/peace.txt on exit
Get-Process Peace -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 400

Copy-Item -Path $peaceSrc -Destination (Join-Path $configDir 'Last Configuration.peace') -Force

$filters = (Get-Content $txtSrc -Raw).Trim()
$peaceTxt = "Device: all`r`nChannel: all`r`n$filters`r`n"
[IO.File]::WriteAllText((Join-Path $configDir 'peace.txt'), $peaceTxt)

$configTxtPath = Join-Path $configDir 'config.txt'
if (-not (Test-Path $configTxtPath) -or ((Get-Content $configTxtPath -Raw) -notmatch 'Include:\s*peace\.txt')) {
    [IO.File]::WriteAllText($configTxtPath, "Include: peace.txt`r`n")
}

$peaceIniPath = Join-Path $configDir 'peace.ini'
if (Test-Path $peaceIniPath) {
    $ini = Get-Content $peaceIniPath -Raw
    if ($ini -match 'Selected Configuration=.*') {
        $ini = $ini -replace 'Selected Configuration=.*', ("Selected Configuration=" + $chosen.Name)
    }
    if ($ini -match 'OnOff=\d+') {
        $ini = $ini -replace 'OnOff=\d+', 'OnOff=1'
    }
    [IO.File]::WriteAllText($peaceIniPath, $ini)
}

Write-Host "Activated preset: $($chosen.Name)" -ForegroundColor Green

# 4. Launch Peace GUI and run verification
Start-Process -FilePath (Join-Path $configDir 'Peace.exe') -WorkingDirectory $configDir
Start-Sleep -Seconds 2

& (Join-Path $PSScriptRoot 'verify-audio.ps1') -ApoDir $ApoDir
