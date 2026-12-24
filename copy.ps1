#!/usr/bin/env pwsh
param(
    [switch]$Clean,
    [switch]$Offline,
    [switch]$NoStart,
    [switch]$Log,
    [switch]$DebugLog
)

$ErrorActionPreference = 'Stop'
Push-Location -LiteralPath $PSScriptRoot
try {
    & ./build.ps1 -Clean:$Clean -Offline:$Offline
    if ($LASTEXITCODE) { exit $LASTEXITCODE }
    & adb push build/libBeatTogether.so /sdcard/ModData/com.beatgames.beatsaber/Modloader/mods/libBeatTogether.so
    if ($LASTEXITCODE) { exit $LASTEXITCODE }
    if (!$NoStart) {
        & adb shell am force-stop com.beatgames.beatsaber
        if ($LASTEXITCODE) { exit $LASTEXITCODE }
        & adb shell am start com.beatgames.beatsaber/com.unity3d.player.UnityPlayerGameActivity
        if ($LASTEXITCODE) { exit $LASTEXITCODE }
        if ($Log -or $args[0] -eq '--log') { & ./logging.ps1 --file }
        if ($DebugLog -or $args[0] -eq '--debug') { & ./logging.ps1 }
    }
}
finally { Pop-Location }
