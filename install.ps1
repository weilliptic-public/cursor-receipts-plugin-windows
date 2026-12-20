# Adds the Windows Cursor hooks in this folder to %USERPROFILE%\.cursor\hooks.json,
# like install.sh does on macOS: other hooks in that file are kept, and an
# earlier install of these hooks, from this folder or another, is replaced.
# The old file is kept as hooks.json.receipts-backup; uninstall.ps1 removes
# these hooks again.
#
#   powershell -ExecutionPolicy Bypass -File install.ps1
#
# Cursor runs hook commands in Windows PowerShell 5.1 and turns any failure
# into exit 1, so each command ends with `exit $LASTEXITCODE`: the pre-tool
# hook's exit 2, which blocks a tool when credits run out, then reaches Cursor.

$ErrorActionPreference = "Stop"
$pluginDir = $PSScriptRoot -replace '\\', '/'
$ourHook = "*/bin/cursor-*-hook.exe*"
$utf8 = New-Object System.Text.UTF8Encoding $false

if (-not (Test-Path (Join-Path $PSScriptRoot "bin\cursor-audit-hook.exe"))) {
    throw "No bin\cursor-audit-hook.exe next to this script: in the receipts repo, run tools\windows\build-plugins.ps1 first"
}

$template = [IO.File]::ReadAllText((Join-Path $PSScriptRoot "hooks.json"))
$ours = ($template.Replace("__PLUGIN_DIR__", $pluginDir) | ConvertFrom-Json).hooks

$cursorDir = Join-Path $env:USERPROFILE ".cursor"
New-Item -ItemType Directory -Force -Path $cursorDir | Out-Null
$hooksFile = Join-Path $cursorDir "hooks.json"
if ((Test-Path $hooksFile) -and -not (Test-Path "$hooksFile.receipts-backup")) {
    Copy-Item $hooksFile "$hooksFile.receipts-backup"
    Write-Host "kept the old file as $hooksFile.receipts-backup"
}

$config = if (Test-Path $hooksFile) { [IO.File]::ReadAllText($hooksFile) | ConvertFrom-Json } else { $null }
if (-not $config) { $config = [pscustomobject]@{ version = 1; hooks = [pscustomobject]@{} } }
if (-not $config.hooks) { $config | Add-Member -NotePropertyName hooks -NotePropertyValue ([pscustomobject]@{}) -Force }

foreach ($event in $ours.PSObject.Properties) {
    $others = @()
    if ($config.hooks.PSObject.Properties[$event.Name]) {
        $others = @($config.hooks.($event.Name) | Where-Object { $_.command -notlike $ourHook })
    }
    $config.hooks | Add-Member -NotePropertyName $event.Name -NotePropertyValue (@($others) + @($event.Value)) -Force
}

[IO.File]::WriteAllText($hooksFile, (ConvertTo-Json -InputObject $config -Depth 10), $utf8)
Write-Host "added the receipts hooks to $hooksFile"
Write-Host "Cursor reloads hooks.json on save; start a new Agent chat so sessionStart installs the git hooks."
