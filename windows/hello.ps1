# Sends "Hello" to Claude so a new 5-hour usage window starts right away.
# Uses Haiku to spend as little of the limit as possible.
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
$log = Join-Path $dir 'hello.log'
$claude = Join-Path $env:USERPROFILE '.local\bin\claude.exe'
Set-Location $dir
try {
    $reply = & $claude -p 'Hello' --model haiku 2>&1 | Out-String
    $status = if ($LASTEXITCODE -eq 0) { 'OK' } else { "FAILED ($LASTEXITCODE)" }
} catch {
    $reply = $_.Exception.Message
    $status = 'FAILED'
}
$line = "{0}  {1}  {2}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm'), $status, ($reply.Trim() -replace '\s+', ' ')
Add-Content -Path $log -Value $line
# keep the log short
$all = Get-Content $log
if ($all.Count -gt 200) { $all | Select-Object -Last 200 | Set-Content $log }
