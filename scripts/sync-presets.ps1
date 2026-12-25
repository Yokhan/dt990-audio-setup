<#
.SYNOPSIS
    Syncs DT990*.peace presets between this git repo and Equalizer APO's config folder.
.PARAMETER Pull
    Copy modified DT990*.peace presets FROM Equalizer APO back INTO this repo (before git commit).
#>
param(
    [switch]$Pull,
    [string]$ApoDir = 'C:\Program Files\EqualizerAPO'
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$repoPeaceDir = Join-Path $repoRoot 'presets\peace'
$apoConfigDir = Join-Path $ApoDir 'config'

if (-not (Test-Path $apoConfigDir)) {
    throw "Equalizer APO config directory not found at: $apoConfigDir"
}

if ($Pull) {
    $files = Get-ChildItem -Path $apoConfigDir -Filter 'DT990*.peace'
    foreach ($f in $files) {
        Copy-Item -Path $f.FullName -Destination (Join-Path $repoPeaceDir $f.Name) -Force
        Write-Host "Pulled -> presets\peace\$($f.Name)" -ForegroundColor Cyan
    }
    Write-Host "Done. Review changes with 'git diff' before committing." -ForegroundColor Green
} else {
    $files = Get-ChildItem -Path $repoPeaceDir -Filter 'DT990*.peace'
    foreach ($f in $files) {
        Copy-Item -Path $f.FullName -Destination (Join-Path $apoConfigDir $f.Name) -Force
        Write-Host "Installed -> $apoConfigDir\$($f.Name)" -ForegroundColor Green
    }
    Write-Host "Synced $($files.Count) presets into Peace. Restart Peace if it is currently open." -ForegroundColor Cyan
}
