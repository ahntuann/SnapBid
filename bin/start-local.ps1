param(
  [int]$Port = 3000,
  [string]$PostgresPassword = "phu",
  [switch]$NoBundleInstall,
  [switch]$Foreground
)

$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$pgRoot = Join-Path $env:USERPROFILE "scoop\apps\postgresql\current"
$pgBin = Join-Path $pgRoot "bin"
$pgCtl = Join-Path $pgBin "pg_ctl.exe"
$psql = Join-Path $pgBin "psql.exe"
$pgIsReady = Join-Path $pgBin "pg_isready.exe"
$dataDir = Join-Path $pgRoot "data"
$pgLog = Join-Path $dataDir "server.log"

if (-not (Test-Path $pgCtl)) {
  throw "PostgreSQL not found at $pgCtl. Install with: scoop install postgresql -u"
}

if (-not (Test-Path $dataDir)) {
  throw "PostgreSQL data directory not found at $dataDir"
}

Write-Host "[start-local] Checking PostgreSQL status..."
& $pgCtl status -D $dataDir *> $null
if ($LASTEXITCODE -ne 0) {
  Write-Host "[start-local] Starting PostgreSQL..."
  & $pgCtl start -D $dataDir -l $pgLog
}

& $pgIsReady -h 127.0.0.1 -p 5432
if ($LASTEXITCODE -ne 0) {
  throw "PostgreSQL is not accepting connections on 127.0.0.1:5432"
}

Write-Host "[start-local] Ensuring postgres password..."
& $psql -U postgres -h 127.0.0.1 -p 5432 -d postgres -c "ALTER USER postgres WITH PASSWORD '$PostgresPassword';" *> $null

Write-Host "[start-local] Preparing Rails app..."
Push-Location $projectRoot
try {
  Remove-Item Env:DATABASE_URL -ErrorAction SilentlyContinue

  & bundle check *> $null
  if ($LASTEXITCODE -ne 0) {
    if ($NoBundleInstall) {
      throw "Missing gems detected and -NoBundleInstall was provided. Run bundle install first."
    }
    Write-Host "[start-local] Installing gems..."
    & bundle install
    if ($LASTEXITCODE -ne 0) {
      throw "bundle install failed"
    }
  }

  Write-Host "[start-local] Creating databases..."
  & bundle exec rails db:create
  if ($LASTEXITCODE -ne 0) {
    throw "rails db:create failed"
  }

  Write-Host "[start-local] Running db:prepare..."
  & bundle exec rails db:prepare
  if ($LASTEXITCODE -ne 0) {
    throw "rails db:prepare failed"
  }

  $railsCommand = "Set-Location '$projectRoot'; Remove-Item Env:DATABASE_URL -ErrorAction SilentlyContinue; bundle exec rails s -b 127.0.0.1 -p $Port"

  if ($Foreground) {
    Write-Host "[start-local] Starting Rails in current terminal on http://127.0.0.1:$Port"
    Invoke-Expression $railsCommand
  } else {
    Write-Host "[start-local] Starting Rails in a new terminal on http://127.0.0.1:$Port"
    Start-Process powershell -ArgumentList "-NoExit", "-Command", $railsCommand | Out-Null
    Write-Host "[start-local] Done."
  }
}
finally {
  Pop-Location
}
