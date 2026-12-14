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
$envFile = Join-Path $deploy ".env.console"

if (-not (Test-Path $compose)) {
    Write-Error "Missing $compose"
}

@"
DOCKER_GID=0
CONSOLE_SERVER_IMAGE=$ServerImage
CONSOLE_SETUP_IMAGE=$SetupImage
"@ | Set-Content $envFile -Encoding utf8

$composeArgs = @("-f", $compose)
Write-Host "==> docker compose up (local images, console-setup :7080)"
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
