# Triggered by Task Scheduler on logon/unlock. Runs Horizon once per day, only from 08:00 to 18:00.
$now = Get-Date
if ($now.Hour -lt 8 -or $now.Hour -ge 18) { exit 0 }

Set-Location (Split-Path $PSScriptRoot)
New-Item -ItemType Directory -Force logs | Out-Null

$stamp = 'logs\last-success.log'
$today = $now.ToString('yyyy-MM-dd')
if ((Test-Path $stamp) -and (Get-Content $stamp) -eq $today) { exit 0 }

$env:PYTHONUTF8 = '1'
# Redirected by cmd: PowerShell 5.1 would wrap every stderr line in an ErrorRecord.
cmd /c '.venv\Scripts\horizon --hours 24 > logs\horizon.log 2>&1'
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
# Stamped only on success, so a failed run (e.g. network not up yet) retries on the next unlock.
Set-Content $stamp $today
