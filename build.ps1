#!/usr/bin/env pwsh
param(
    [Alias('ver')][string]$Version,
    [Alias('publish')][switch]$Release,
    [Alias('github-build')][switch]$Actions,
    [Alias('name')][string]$SERVER_NAME,
    [Alias('host')][string]$GRAPH_URL,
    [string]$STATUS_URL,
    [Alias('rebuild')][switch]$Clean,
    [switch]$Offline
)

$ErrorActionPreference = 'Stop'
Push-Location -LiteralPath $PSScriptRoot
try {
    # A version override must be explicit. Ordinary builds leave the manifest alone.
    if ($Actions -and !$Version) { $Version = $env:version }
    if ($Version) {
        & qpm2 package edit --version $Version --offline
        if ($LASTEXITCODE) { exit $LASTEXITCODE }
    }
    $restore = @('restore')
    if ($Offline) { $restore += '--offline' }
    & qpm2 @restore
    if ($LASTEXITCODE) { exit $LASTEXITCODE }

    $configure = @('-G', 'Ninja', '-S', '.', '-B', 'build')
    $configure += '-DCMAKE_BUILD_TYPE=Release'
    # Clear endpoint overrides cached by earlier builds unless supplied again.
    $configure += @('-USERVER_NAME', '-UGRAPH_URL', '-USTATUS_URL')
    if ($GRAPH_URL -and !$STATUS_URL) { $STATUS_URL = $GRAPH_URL.TrimEnd('/') + '/status' }
    if ($SERVER_NAME) { $configure += "-DSERVER_NAME=$SERVER_NAME" }
    if ($GRAPH_URL)   { $configure += "-DGRAPH_URL=$GRAPH_URL" }
    if ($STATUS_URL)  { $configure += "-DSTATUS_URL=$STATUS_URL" }
    & cmake @configure
    if ($LASTEXITCODE) { exit $LASTEXITCODE }

    $build = @('--build', 'build', '--parallel', '6')
    if ($Clean) { $build += '--clean-first' }
    & cmake @build
    exit $LASTEXITCODE
}
finally { Pop-Location }
