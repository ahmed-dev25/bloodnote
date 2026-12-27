#Requires -Version 5.1
<#
.SYNOPSIS
    Check, test, lint and (when the C toolchain is available) build Bloodnote.
.EXAMPLE
    pwsh -File scripts/build.ps1
    pwsh -File scripts/build.ps1 -VmTests     # test without Clang / Windows SDK
#>
param(
    [switch]$VmTests,
    [switch]$SkipLint,
    [switch]$StrictLint,
    [string]$Output = "dist\bloodnote.exe"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$blood = Join-Path $env:LOCALAPPDATA "Programs\Blood\bin\blood.exe"
if (-not (Test-Path $blood)) { throw "Blood 0.0.23 not found at $blood. Run the installer first." }

# Make the per-user Blood + LLVM toolchains visible to blood test/build even when
# the caller's shell does not have them on PATH yet (blood test needs clang.exe).
foreach ($dir in @((Join-Path $env:LOCALAPPDATA "Programs\Blood\bin"), (Join-Path $env:LOCALAPPDATA "Programs\LLVM\bin"), "C:\Program Files\LLVM\bin")) {
    if ((Test-Path (Join-Path $dir "clang.exe")) -or ((Test-Path (Join-Path $dir "blood.exe")))) {
        if (($env:PATH -split ';') -notcontains $dir) { $env:PATH = "$dir;$env:PATH" }
    }
}

Write-Host "==> blood pkg fetch" -ForegroundColor Cyan
& $blood pkg fetch
if ($LASTEXITCODE -ne 0) { throw "blood pkg fetch failed" }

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
    if ($LASTEXITCODE -ne 0) {
        if ($StrictLint) { throw "blood lint failed" }
        Write-Host "blood lint reported findings (advisory); pass -StrictLint to make lint failures fatal." -ForegroundColor Yellow
    }
}

$hasClang = ($null -ne (Get-Command clang.exe -ErrorAction SilentlyContinue)) -or
            (Test-Path "C:\Program Files\LLVM\bin\clang.exe")
if (-not $VmTests -and $hasClang) {
    Write-Host "==> blood build $Output" -ForegroundColor Cyan
    $outPath = Join-Path $root $Output
    New-Item -ItemType Directory -Force -Path (Split-Path $outPath) | Out-Null
    & $blood build vellum.main -o $outPath
    if ($LASTEXITCODE -ne 0) { throw "blood build failed" }
    $cliPath = Join-Path $root "dist\bloodnote.com"
    & $blood build vellum.cli.main -o $cliPath
    if ($LASTEXITCODE -ne 0) { throw "blood build CLI failed" }
    Write-Host "==> seal check" -ForegroundColor Cyan
    & (Join-Path $PSScriptRoot "check_seal.ps1") -Binary $cliPath
} else {
    Write-Host "==> native build skipped (no clang.exe / -VmTests); VM tests passed." -ForegroundColor Yellow
}

Write-Host "OK" -ForegroundColor Green
