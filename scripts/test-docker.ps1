#Requires -Version 5.1
<#
.SYNOPSIS
    Run the full Blood test suite (VM + host-effect tests) natively on Linux in Docker.
.DESCRIPTION
    Smart App Control on the dev laptop blocks running unsigned Windows .exe files,
    including freshly compiled Blood test binaries. Linux ELF binaries inside the
    Docker/WSL2 VM are unaffected, so this runs the same `blood check` + `blood test`
    as CI. Requires Docker Desktop and the Linux Blood 0.0.23 package extracted at
    -BloodLinux (default: %LOCALAPPDATA%\Programs\BloodLinux).
.EXAMPLE
    pwsh -File scripts/test-docker.ps1
#>
param(
    [string]$BloodLinux = (Join-Path $env:LOCALAPPDATA "Programs\BloodLinux")
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot

if (-not (Test-Path (Join-Path $BloodLinux "blood"))) {
    throw "Linux Blood 0.0.23 not found at $BloodLinux. Extract blood-0.0.23-linux-x86_64.tar.gz there."
}

$image = "vellum-test"
$exists = docker image inspect $image 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "==> building $image" -ForegroundColor Cyan
    docker build -q -f (Join-Path $PSScriptRoot "Dockerfile.test") -t $image $root | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "docker build failed" }
}

docker run --rm `
    -v "${BloodLinux}:/opt/blood:ro" `
    -v "${root}:/work" `
    -w /work `
    $image bash /work/scripts/test-linux.sh
if ($LASTEXITCODE -ne 0) { throw "tests failed" }
