<#
.SYNOPSIS
  Imports remote JSON files straight into the app on a connected phone and
  restarts it.

.DESCRIPTION
  Accepts export bundles ("format": "remotify-remotes") and single remotes.
  Each remote is written to the app's storage as <id>.json, replacing a remote
  with the same id. Needs a debug or profile build: release builds block
  adb run-as.

.EXAMPLE
  ./scripts/import-remotes.ps1 path/to/remote.json other.json
#>
param(
  [Parameter(Mandatory, ValueFromRemainingArguments)]
  [string[]]$Files
)

$ErrorActionPreference = 'Stop'
$package = 'com.solely.remotify_ir'
$tmp = '/data/local/tmp/remotify-import.json'

$adb = (Get-Command adb -ErrorAction SilentlyContinue).Source
if (-not $adb) {
  $adb = Join-Path $env:LOCALAPPDATA 'Android/Sdk/platform-tools/adb.exe'
}
if (-not (Test-Path $adb)) { throw 'adb not found. Install the Android SDK platform-tools.' }

$devices = & $adb devices | Select-Object -Skip 1 | Where-Object { $_ -match '\tdevice$' }
if (-not $devices) { throw 'No phone connected. Connect it over USB or wireless debugging.' }

function Invoke-AppShell([string]$command) {
  $output = & $adb shell "run-as $package $command" 2>&1
  if ($LASTEXITCODE -ne 0) { throw "run-as failed (is a debug build installed?): $output" }
}

$remotes = foreach ($file in $Files) {
  $json = Get-Content $file -Raw | ConvertFrom-Json
  if ($json.format -eq 'remotify-remotes') { $json.remotes } else { $json }
}
if (-not $remotes) { throw 'No remotes found in the given files.' }

Invoke-AppShell 'mkdir -p app_flutter/remotes'
$staging = New-TemporaryFile
try {
  foreach ($remote in $remotes) {
    if ($remote.id -notmatch '^[A-Za-z0-9-]{1,64}$') { throw "Invalid remote id '$($remote.id)'." }
    $remote | ConvertTo-Json -Depth 32 -Compress | Set-Content $staging -NoNewline -Encoding utf8NoBOM
    & $adb push $staging $tmp 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Copying $($remote.name) failed." }
    $target = "app_flutter/remotes/$($remote.id).json"
    Invoke-AppShell "cp $tmp $target"
    Invoke-AppShell "chmod 600 $target"
    Write-Host "Imported $($remote.name)"
  }
} finally {
  Remove-Item $staging
  & $adb shell rm -f $tmp | Out-Null
}

& $adb shell am force-stop $package | Out-Null
& $adb shell am start -n "$package/.MainActivity" | Out-Null
Write-Host 'App restarted.'
