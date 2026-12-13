<#
.SYNOPSIS
  Start console-setup and console-server from images already on this machine. Does not pull.

.EXAMPLE
  .\console-up-local.ps1
  .\console-up-local.ps1 -ServerImage ddx-aix-console-server:dc1 -SetupImage ddx-aix-console-setup:dc1
#>
param(
    [string]$ServerImage = "ddx-aix-console-server:v2026.4.0.0.rc2",

    [string]$SetupImage = "ddx-aix-console-setup:v2026.4.0.0.rc2"
)

$ErrorActionPreference = "Stop"

foreach ($image in @($ServerImage, $SetupImage)) {
    docker image inspect $image 1>$null 2>$null
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Local image not found: $image. Build it first, or pass -ServerImage and -SetupImage."
    }
}

$root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$deploy = Join-Path $root "deploy"
$compose = Join-Path $deploy "docker-compose.console.yml"
$composeBehindWeb = Join-Path $deploy "docker-compose.console-behind-web.yml"
$envFile = Join-Path $deploy ".env.console"

if (-not (Test-Path $compose)) {
    Write-Error "Missing $compose"
}

$behindWeb = $false
$webApp = @(
    docker ps --filter "name=ddx-aix-web-app" --filter "status=running" --format "{{.Names}}" 2>$null
)
if ($webApp | Where-Object { $_ -eq "ddx-aix-web-app" }) {
    $behindWeb = $true
}
else {
    $portLines = @(docker ps --format "{{.Names}} {{.Ports}}" 2>$null)
    foreach ($line in $portLines) {
        if ($line -match '(^|\s)ddx-aix-console-server(\s|$)') { continue }
        if ($line -match ':5088->') { $behindWeb = $true }
    }
}

@"
DOCKER_GID=0
CONSOLE_SERVER_IMAGE=$ServerImage
CONSOLE_SETUP_IMAGE=$SetupImage
"@ | Set-Content $envFile -Encoding utf8

$composeArgs = @("-f", $compose)
if ($behindWeb) {
    if (-not (Test-Path $composeBehindWeb)) {
        Write-Error "Host :5088 is already in use (edge web-app), but missing overlay: $composeBehindWeb"
    }
    $composeArgs += @("-f", $composeBehindWeb)
    Write-Host "==> docker compose up (local images, console behind web-app)"
}
else {
    Write-Host "==> docker compose up (local images, host :7080 + :5088)"
}
Write-Host "Server: $ServerImage"
Write-Host "Setup:    $SetupImage"

Push-Location $deploy
try {
    docker compose @composeArgs --env-file $envFile up -d --remove-orphans
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
finally {
    Pop-Location
}

docker ps --filter "name=ddx-aix-console" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
