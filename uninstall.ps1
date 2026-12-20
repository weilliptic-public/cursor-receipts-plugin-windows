# Removes the hooks install.ps1 added to %USERPROFILE%\.cursor\hooks.json,
# keeping any other hooks in it.

$ErrorActionPreference = "Stop"
$ourHook = "*/bin/cursor-*-hook.exe*"
$hooksFile = Join-Path $env:USERPROFILE ".cursor\hooks.json"
if (-not (Test-Path $hooksFile)) { Write-Host "no $hooksFile"; return }

$config = [IO.File]::ReadAllText($hooksFile) | ConvertFrom-Json
foreach ($event in @($config.hooks.PSObject.Properties)) {
    $others = @($event.Value | Where-Object { $_.command -notlike $ourHook })
    if ($others.Count) {
        $config.hooks | Add-Member -NotePropertyName $event.Name -NotePropertyValue $others -Force
    } else {
        $config.hooks.PSObject.Properties.Remove($event.Name)
    }
}
$utf8 = New-Object System.Text.UTF8Encoding $false
[IO.File]::WriteAllText($hooksFile, (ConvertTo-Json -InputObject $config -Depth 10), $utf8)
Write-Host "removed the receipts hooks from $hooksFile"
