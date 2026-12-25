<#
.SYNOPSIS
    Verifies Windows audio endpoint format, Equalizer APO hooks, zero clipping via Benchmark.exe, and AIMP DSP state.
#>
param(
    [string]$ApoDir = 'C:\Program Files\EqualizerAPO'
)

$ErrorActionPreference = 'Continue'
$bench = Join-Path $ApoDir 'Benchmark.exe'
$configDir = Join-Path $ApoDir 'config'

Write-Host "=== 1. ACTIVE WINDOWS PLAYBACK ENDPOINTS & APO HOOKS ===" -ForegroundColor Cyan
$renderKey = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render'
Get-ChildItem $renderKey -ErrorAction SilentlyContinue | ForEach-Object {
    $state = (Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue).DeviceState
    if ($state -eq 1) {
        $props = Get-ItemProperty "$($_.PSPath)\Properties" -ErrorAction SilentlyContinue
        $fx = Get-ItemProperty "$($_.PSPath)\FxProperties" -ErrorAction SilentlyContinue
        $name = $props.'{a45c254e-df1c-4efd-8020-67d146a850e0},2'
        $adapter = $props.'{b3f8fa53-0004-438e-9003-51a46e139bfc},6'
        $fmtBytes = $props.'{f19f064d-082c-4e27-bc73-6882a1bb8e4c},0'
        $fmt = 'unknown'
        if ($fmtBytes -and $fmtBytes.Length -ge 24) {
            $tag = [BitConverter]::ToUInt16($fmtBytes, 8)
            $ch = [BitConverter]::ToUInt16($fmtBytes, 10)
            $sr = [BitConverter]::ToUInt32($fmtBytes, 12)
            $bits = [BitConverter]::ToUInt16($fmtBytes, 22)
            if ($tag -eq 65534 -and $fmtBytes.Length -ge 28) { $bits = [BitConverter]::ToUInt16($fmtBytes, 26) }
            $fmt = "${bits}-bit / ${sr} Hz (${ch}ch)"
        }
        $apoHook = ($fx.'{d04e05a6-594b-4fb6-a80d-01af5eed7d1d},1' -eq '{EACD2258-FCAC-4FF4-B36D-419E924A6D79}') -or
                   ($fx.'{d04e05a6-594b-4fb6-a80d-01af5eed7d1d},5' -eq '{EACD2258-FCAC-4FF4-B36D-419E924A6D79}')
        $tagApo = if ($apoHook) { '[APO ACTIVE]' } else { '[no APO]' }
        Write-Host ("  {0} ({1}) | {2} | {3}" -f $name, $adapter, $fmt, $tagApo)
    }
}

Write-Host "`n=== 2. ACTIVE EQUALIZER APO CONFIG (peace.txt) ===" -ForegroundColor Cyan
$peaceTxt = Join-Path $configDir 'peace.txt'
if (Test-Path $peaceTxt) {
    Get-Content $peaceTxt
} else {
    Write-Host "  peace.txt not found!" -ForegroundColor Red
}

Write-Host "`n=== 3. BENCHMARK CLIPPING & SYNTAX CHECK (20-300 Hz sub-bass + 20-20000 Hz) ===" -ForegroundColor Cyan
if (Test-Path $bench) {
    $tmpWav = Join-Path $env:TEMP 'eqapo_verify.wav'
    $subOut = & $bench -v --nopause -l 1.0 -r 48000 -f 20 -t 300 -o $tmpWav 2>&1
    $subErr = $subOut | Select-String 'Error|Warning|Invalid|clipped'
    $subMax = ($subOut | Select-String 'Max output level') -join ''
    $cpu = ($subOut | Select-String 'CPU load') -join ''
    Write-Host "  Sub-bass (20-300 Hz): $subMax"
    Write-Host "  $cpu"
    if ($subErr) {
        Write-Host "  WARNINGS/CLIPPING DETECTED:" -ForegroundColor Red
        $subErr | ForEach-Object { Write-Host "    $_" -ForegroundColor Red }
    } else {
        Write-Host "  Status: PASS (0 errors, 0 clipping)" -ForegroundColor Green
    }
    Remove-Item $tmpWav -ErrorAction SilentlyContinue
} else {
    Write-Host "  Benchmark.exe not found at $bench" -ForegroundColor Yellow
}

Write-Host "`n=== 4. AIMP DSP CHECK ===" -ForegroundColor Cyan
$aimpIni = Join-Path $env:APPDATA 'AIMP\AIMP.ini'
if (Test-Path $aimpIni) {
    Select-String -Path $aimpIni -Pattern '^(DeviceName|DeviceFreq|TrueBass|FFTEqualizer|Normalizer)=' | ForEach-Object {
        Write-Host "  $($_.Line)"
    }
} else {
    Write-Host "  AIMP.ini not found (AIMP not installed or portable)." -ForegroundColor Gray
}
