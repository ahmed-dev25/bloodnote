#Requires -Version 5.1
<#
.SYNOPSIS
    Build Bloodnote (GUI + CLI), optionally sign with signtool, build the NSIS
    per-user installer and write dist\SHA256SUMS.txt.
.DESCRIPTION
    No paid certificate is needed or assumed. Signing is optional and only runs
    when -CertThumbprint is supplied (CI passes the SignPath/Azure Trusted
    Signing certificate thumbprint after the service signs, or signs via
    signtool with a certificate in the runner's cert store). Without NSIS
    installed and without -RequireInstaller the script builds the binaries,
    writes checksums for what exists and reports the installer as skipped.
.EXAMPLE
    pwsh -File scripts/package.ps1
    pwsh -File scripts/package.ps1 -RequireInstaller -Version 0.1.0
#>
param(
    [string]$Version = "0.1.0",
    [switch]$SkipBuild,
    [switch]$RequireInstaller,
    [string]$CertThumbprint = "",
    [string]$SignTool = "",
    [string]$TimestampUrl = "http://timestamp.digicert.com",
    [string]$MakeNsis = ""
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
$dist = Join-Path $root "dist"

if (-not $SkipBuild) {
    Write-Host "==> build (scripts\build.ps1)" -ForegroundColor Cyan
    & (Join-Path $PSScriptRoot "build.ps1")
    if ($LASTEXITCODE -ne 0) { throw "build failed" }
}

$exe = Join-Path $dist "bloodnote.exe"
$cli = Join-Path $dist "bloodnote.com"
foreach ($f in @($exe, $cli)) {
    if (-not (Test-Path $f)) { throw "missing build output: $f (run scripts\build.ps1 first)" }
}

function Find-SignTool {
    if ($SignTool -and (Test-Path $SignTool)) { return $SignTool }
    $cmd = Get-Command signtool.exe -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $kits = Join-Path ${env:ProgramFiles(x86)} "Windows Kits\10\bin"
    if (Test-Path $kits) {
        $cand = Get-ChildItem $kits -Recurse -Filter signtool.exe -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -match '\\x64\\' } | Sort-Object FullName -Descending | Select-Object -First 1
        if ($cand) { return $cand.FullName }
    }
    return ""
}

function Invoke-Sign([string]$file, [string]$tool) {
    & $tool sign /sha1 $CertThumbprint /fd SHA256 /tr $TimestampUrl /td SHA256 $file
    if ($LASTEXITCODE -ne 0) { throw "signtool failed for $file" }
}

$signing = $false
$st = ""
if ($CertThumbprint) {
    $st = Find-SignTool
    if (-not $st) { throw "signtool.exe not found; pass -SignTool <path> or remove -CertThumbprint" }
    Write-Host "==> signtool sign bloodnote.exe, bloodnote.com" -ForegroundColor Cyan
    Invoke-Sign $exe $st
    Invoke-Sign $cli $st
    $signing = $true
} else {
    Write-Host "==> signing skipped (no -CertThumbprint; binaries are unsigned dev builds)" -ForegroundColor Yellow
}

# Locate makensis
$nsis = ""
if ($MakeNsis -and (Test-Path $MakeNsis)) { $nsis = $MakeNsis }
else {
    $cmd = Get-Command makensis.exe -ErrorAction SilentlyContinue
    if ($cmd) { $nsis = $cmd.Source }
    elseif (Test-Path "${env:ProgramFiles(x86)}\NSIS\makensis.exe") { $nsis = "${env:ProgramFiles(x86)}\NSIS\makensis.exe" }
    elseif (Test-Path "$env:ProgramFiles\NSIS\makensis.exe") { $nsis = "$env:ProgramFiles\NSIS\makensis.exe" }
}

$installer = Join-Path $dist "Bloodnote-$Version-setup.exe"
if ($nsis) {
    # Keep the NSIS script and the manifest version in lockstep for this build.
    $nsisScript = Join-Path $root "packaging\bloodnote.nsi"
    $nsisText = Get-Content $nsisScript -Raw
    $nsisText = $nsisText -replace '!define APP_VERSION "[^"]*"', "!define APP_VERSION `"$Version`""
    Set-Content $nsisScript $nsisText -NoNewline
    Write-Host "==> makensis packaging\bloodnote.nsi" -ForegroundColor Cyan
    Push-Location (Join-Path $root "packaging")
    try { & $nsis /V2 "bloodnote.nsi"; if ($LASTEXITCODE -ne 0) { throw "makensis failed" } }
    finally { Pop-Location }
    if (-not (Test-Path $installer)) { throw "installer not produced: $installer" }
    if ($signing) {
        Write-Host "==> signtool sign installer" -ForegroundColor Cyan
        Invoke-Sign $installer $st
    }
} else {
    $msg = "NSIS (makensis.exe) not found; installer skipped. Install NSIS 3 (winget install NSIS.NSIS) or pass -MakeNsis <path>."
    if ($RequireInstaller) { throw $msg }
    Write-Host "==> $msg" -ForegroundColor Yellow
}

# SHA256SUMS.txt for every artifact that exists
$lines = @()
foreach ($f in @($exe, $cli, $installer)) {
    if (Test-Path $f) {
        $h = (Get-FileHash $f -Algorithm SHA256).Hash.ToLowerInvariant()
        $lines += "$h  $(Split-Path $f -Leaf)"
    }
}
$sums = Join-Path $dist "SHA256SUMS.txt"
Set-Content -Path $sums -Value ($lines -join "`n") -Encoding ascii

Write-Host ""
Write-Host "Artifacts:" -ForegroundColor Green
Get-ChildItem $dist -File | Where-Object { $_.Name -match '^(bloodnote\.(exe|com)|Bloodnote-.*-setup\.exe)$' } |
    ForEach-Object { "  {0,-32} {1,10:N0} bytes" -f $_.Name, $_.Length }
if (Test-Path $installer) { "  installer: $(Split-Path $installer -Leaf)" } else { "  installer: skipped (unsigned portable binaries only)" }
"  checksums: $sums"
