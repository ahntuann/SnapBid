param(
  [int]$Port = 3000,
  [switch]$StopPostgres
)

$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$pgRoot = Join-Path $env:USERPROFILE "scoop\apps\postgresql\current"
$pgCtl = Join-Path $pgRoot "bin\pg_ctl.exe"
$dataDir = Join-Path $pgRoot "data"

Write-Host "[stop-local] Stopping Rails processes on port $Port..."
$portPattern = "rails s.*-p\s+$Port"
$railsPids = Get-CimInstance Win32_Process |
  Where-Object {
    $_.CommandLine -and
    $_.CommandLine -match $portPattern -and
    ($_.Name -match "ruby|cmd|powershell")
  } |
  Select-Object -ExpandProperty ProcessId -Unique

if ($railsPids) {
  foreach ($procId in $railsPids) {
    Stop-Process -Id $procId -Force
    Write-Host "[stop-local] Stopped Rails PID $procId"
  }
} else {
  Write-Host "[stop-local] No Rails process found for this project."
}

if ($StopPostgres) {
  if (-not (Test-Path $pgCtl)) {
    throw "PostgreSQL not found at $pgCtl"
  }

  Write-Host "[stop-local] Stopping PostgreSQL..."
  & $pgCtl stop -D $dataDir -m fast
}

Write-Host "[stop-local] Done."
