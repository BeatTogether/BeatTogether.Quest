#!/usr/bin/env pwsh
param(
    [string]$QmodName = 'BeatTogether',
    [Alias('ver')][string]$Version,
    [Alias('name')][string]$SERVER_NAME,
    [Alias('host')][string]$GRAPH_URL,
    [string]$STATUS_URL,
    [Alias('rebuild')][switch]$Clean,
    [Alias('publish')][switch]$Release,
    [Alias('actions', 'pack')][switch]$Package,
    [switch]$Offline,
    [switch]$Help
)

if ($Help) {
    Write-Output 'buildQMOD.ps1 [name] [-Clean] [-Offline] [-Version version] [-Package]'
    Write-Output 'Use -Package to package existing build outputs without recompiling.'
    return
}

$ErrorActionPreference = 'Stop'
Push-Location -LiteralPath $PSScriptRoot
try {
    if ([string]::IsNullOrWhiteSpace($QmodName)) { throw 'A QMOD name is required' }
    if (!$Package) {
        & ./build.ps1 -Clean:$Clean -Release:$Release -Offline:$Offline -Version $Version -SERVER_NAME $SERVER_NAME -GRAPH_URL $GRAPH_URL -STATUS_URL $STATUS_URL
        if ($LASTEXITCODE) { exit $LASTEXITCODE }
    } elseif ($Version -and $Version -ne (Get-Content ./qpm2.json -Raw | ConvertFrom-Json).version) {
        throw 'Build the requested version before packaging'
    }
    if (!$QmodName.EndsWith('.qmod')) { $QmodName += '.qmod' }
    & qpm2 qmod zip --skip_build --offline $QmodName
    exit $LASTEXITCODE
}
finally { Pop-Location }
