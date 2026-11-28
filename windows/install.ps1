# Installs a Windows scheduled task that runs hello.ps1 every 5 hours.
# Usage:  .\install.ps1                 (first hello in 1 minute)
#         .\install.ps1 -StartAt 06:00  (first hello at 6:00, then 11:00, 16:00, 21:00, 02:00 ...)
#         .\install.ps1 -Uninstall
param(
    [string]$StartAt,
    [switch]$Uninstall
)
$taskName = 'Claude Hello every 5h'
$home2 = Join-Path $env:USERPROFILE '.claude-hello'

if ($Uninstall) {
    Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction SilentlyContinue
    Write-Host "Removed task '$taskName'. Log folder kept at $home2"
    return
}

New-Item -ItemType Directory -Force $home2 | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'hello.ps1') $home2 -Force
$script = Join-Path $home2 'hello.ps1'

$start = if ($StartAt) { [datetime]::Parse($StartAt) } else { (Get-Date).AddMinutes(1) }
if ($start -lt (Get-Date)) { $start = $start.AddDays(1) }

$action   = New-ScheduledTaskAction -Execute 'powershell.exe' `
            -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$script`""
# 5 h 1 min, so each hello lands just after the previous window has ended
$trigger  = New-ScheduledTaskTrigger -Once -At $start -RepetitionInterval (New-TimeSpan -Hours 5 -Minutes 1)
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -WakeToRun `
            -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
            -ExecutionTimeLimit (New-TimeSpan -Minutes 5)

Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Settings $settings -Force | Out-Null
Write-Host "Installed '$taskName'. First hello: $start, then every 5 h 1 min."
Write-Host "Log: $home2\hello.log"
