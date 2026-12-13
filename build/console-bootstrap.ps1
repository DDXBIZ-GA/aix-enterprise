<#
.SYNOPSIS
  Initial console deploy (AMD64 / ARM64): require -Tag, pull GHCR images, start project ddx-aix-console.

.DESCRIPTION
  Only console-setup + console-server.
  Creates external network ddx-aix-net when missing.
  Multi-arch GHCR images work on Windows and Linux (AMD64 or ARM64).

.EXAMPLE
  .\console-bootstrap.ps1 -Tag v2027.1.0.0
  .\console-bootstrap.ps1 -Tag v2027.1.0.0 -Registry ghcr.io/ddxbiz-ga
  .\console-bootstrap.ps1 -Tag v2027.1.0.0 -SkipPull
  .\console-bootstrap.ps1 -Tag v2027.1.0.0 -SkipPrune
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$Tag,

    [string]$Registry = "ghcr.io/ddxbiz-ga",

    [switch]$SkipPull,

    # Skip removing dangling (<none>) images left by retag/pull.
    [switch]$SkipPrune
)

$ErrorActionPreference = "Stop"

$root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$deploy = Join-Path $root "deploy"
$compose = Join-Path $deploy "docker-compose.console.yml"
$composeBehindWeb = Join-Path $deploy "docker-compose.console-behind-web.yml"
$envFile = Join-Path $deploy ".env.console"
$secrets = Join-Path $root "secrets"
$networkName = "ddx-aix-net"

$serverImage = "$Registry/ddx-aix-console-server:$Tag"
$webImage = "$Registry/ddx-aix-console-setup:$Tag"

function Ensure-Dir([string]$p) {
    if (-not (Test-Path $p)) { New-Item -ItemType Directory -Path $p -Force | Out-Null }
}

function New-SecretFile([string]$path) {
    if (Test-Path $path) { return }
    $alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789".ToCharArray()
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    $chars = New-Object char[] 32
    $buf = New-Object byte[] 1
    for ($i = 0; $i -lt 32; $i++) {
        do {
            $rng.GetBytes($buf)
        } while ($buf[0] -ge 248) # 4 * 62; reject so modulo 62 is uniform
        $chars[$i] = $alphabet[$buf[0] % 62]
    }
    (-join $chars) | Set-Content $path -NoNewline -Encoding ascii
    Write-Host "Created $(Split-Path $path -Leaf)"
}

function Ensure-AixNetwork {
    # Avoid `docker network inspect` under $ErrorActionPreference=Stop: a missing
    # network writes stderr and PowerShell treats it as a terminating error, so
    # create never runs. List by name instead.
    $names = @(docker network ls --format "{{.Name}}" 2>$null)
    if ($LASTEXITCODE -ne 0) {
        Write-Error "docker network ls failed (is Docker running?)"
    }
    if ($names -notcontains $networkName) {
        Write-Host "==> docker network create $networkName"
        docker network create $networkName | Out-Null
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
}

function Test-ConsoleBehindWeb {
    # Edge web-app (or anything else) already owns host :5088 — do not publish it
    # from console-server. Overlay clears console-server ports; Docker DNS remains.
    $webApp = @(
        docker ps --filter "name=ddx-aix-web-app" --filter "status=running" --format "{{.Names}}" 2>$null
    )
    if ($webApp | Where-Object { $_ -eq "ddx-aix-web-app" }) {
        return $true
    }
    $portLines = @(docker ps --format "{{.Names}} {{.Ports}}" 2>$null)
    foreach ($line in $portLines) {
        if ($line -match '(^|\s)ddx-aix-console-server(\s|$)') { continue }
        if ($line -match ':5088->') { return $true }
    }
    return $false
}

if (-not (Test-Path $compose)) {
    Write-Error "Missing $compose"
}

Write-Host "Project:  ddx-aix-console"
Write-Host "Tag:      $Tag"
Write-Host "Server:   $serverImage"
Write-Host "Web:      $webImage"
Write-Host "Root:     $root"
Write-Host ""

Ensure-Dir (Join-Path $root "config\default")
Ensure-Dir (Join-Path $root "console_server\ssl")
Ensure-Dir $secrets
Ensure-Dir $deploy

New-SecretFile (Join-Path $secrets "platform_key")
New-SecretFile (Join-Path $secrets "encryption_key")
New-SecretFile (Join-Path $secrets "postgres_password")

# Nginx inside console-setup reads this on /platform/ and sends the Bearer token.
# The browser never stores the key. Quoted value must not contain ", \, $, or #.
function Write-PlatformAuthConf {
    $keyPath = Join-Path $secrets "platform_key"
    $key = ([System.IO.File]::ReadAllText($keyPath)).Trim()
    if (-not $key) {
        Write-Error "platform_key is empty"
    }
    if ($key -match '["\\$#\s]') {
        Write-Error "platform_key contains characters that cannot be embedded in nginx config"
    }
    $nginxDir = Join-Path $deploy "nginx"
    Ensure-Dir $nginxDir
    $authPath = Join-Path $nginxDir "platform-auth.conf"
    $line = "proxy_set_header Authorization `"Bearer $key`";`n"
    $utf8 = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText($authPath, $line, $utf8)
    Write-Host "Wrote deploy\nginx\platform-auth.conf"
}

Write-PlatformAuthConf

@"
DOCKER_GID=0
CONSOLE_SERVER_IMAGE=$serverImage
CONSOLE_WEB_IMAGE=$webImage
"@ | Set-Content $envFile -Encoding utf8

Ensure-AixNetwork

if (-not $SkipPull) {
    Write-Host "==> docker pull $webImage"
    docker pull $webImage
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    Write-Host "==> docker pull $serverImage"
    docker pull $serverImage
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
else {
    Write-Host "==> SkipPull - using images already on this machine"
}

$behindWeb = Test-ConsoleBehindWeb
$composeArgs = @("-f", $compose)
if ($behindWeb) {
    if (-not (Test-Path $composeBehindWeb)) {
        Write-Error "Host :5088 is already in use (edge web-app), but missing overlay: $composeBehindWeb"
    }
    $composeArgs += @("-f", $composeBehindWeb)
    Write-Host "==> docker compose up (console behind web-app; host :5088 stays on nginx)"
}
else {
    Write-Host "==> docker compose up (console only; host :7080 + :5088)"
}

Push-Location $deploy
try {
    docker compose @composeArgs --env-file $envFile up -d --remove-orphans
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
finally {
    Pop-Location
}

if (-not $SkipPrune) {
    # Retagged pulls leave <none>:<none> layers; prune dangling only (safe).
    Write-Host "==> docker image prune (dangling)"
    docker image prune -f
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "image prune failed (exit $LASTEXITCODE); continuing"
    }
}
else {
    Write-Host "==> SkipPrune - leaving dangling images on this machine"
}

docker ps --filter "name=ddx-aix-console" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
Write-Host ""
Write-Host "Open http://127.0.0.1:7080  (setup wizard)"
if ($behindWeb) {
    Write-Host "API  https://127.0.0.1:5088/healthz  (via edge nginx; console-server has no host :5088)"
}
else {
    Write-Host "API  http://127.0.0.1:5088/healthz"
}
