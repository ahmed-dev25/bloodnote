#Requires -Version 5.1
<#
.SYNOPSIS
    Check, test, lint and (when the C toolchain is available) build Vellum.
.EXAMPLE
    pwsh -File scripts/build.ps1
    pwsh -File scripts/build.ps1 -VmTests     # test without Clang / Windows SDK
#>
param(
    [switch]$VmTests,
    [switch]$SkipLint,
    [string]$Output = "dist\vellum.exe"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$blood = Join-Path $env:LOCALAPPDATA "Programs\Blood\bin\blood.exe"
if (-not (Test-Path $blood)) { throw "Blood 0.0.23 not found at $blood. Run the installer first." }

Write-Host "==> blood check" -ForegroundColor Cyan
& $blood check
if ($LASTEXITCODE -ne 0) { throw "blood check failed" }

Write-Host "==> blood test" -ForegroundColor Cyan
if ($VmTests) {
    # VM engine cannot run host-effect (std.sys.Fs) tests; those are tagged "native".
    & $blood test --engine vm --skip-tag native
} else {
    & $blood test
}
if ($LASTEXITCODE -ne 0) { throw "blood test failed" }

if (-not $SkipLint) {
    Write-Host "==> blood lint" -ForegroundColor Cyan
    & $blood lint
    if ($LASTEXITCODE -ne 0) { throw "blood lint failed" }
}

$hasClang = ($null -ne (Get-Command clang.exe -ErrorAction SilentlyContinue)) -or
            (Test-Path "C:\Program Files\LLVM\bin\clang.exe")
if (-not $VmTests -and $hasClang) {
    Write-Host "==> blood build $Output" -ForegroundColor Cyan
    $outPath = Join-Path $root $Output
    New-Item -ItemType Directory -Force -Path (Split-Path $outPath) | Out-Null
    & $blood build vellum.main -o $outPath
    if ($LASTEXITCODE -ne 0) { throw "blood build failed" }
    $cliPath = Join-Path $root "dist\vellum.com"
    & $blood build vellum.cli.main -o $cliPath
    if ($LASTEXITCODE -ne 0) { throw "blood build CLI failed" }
    Write-Host "==> seal check" -ForegroundColor Cyan
    & (Join-Path $PSScriptRoot "check_seal.ps1") -Binary $cliPath
} else {
    Write-Host "==> native build skipped (no clang.exe / -VmTests); VM tests passed." -ForegroundColor Yellow
}

Write-Host "OK" -ForegroundColor Green
