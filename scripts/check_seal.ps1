#Requires -Version 5.1
<#
.SYNOPSIS
    Verify no .Net capability and no network symbols in the shipped CLI/MCP binary.
#>
param([string]$Binary = "")

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$manifest = Get-Content (Join-Path $root "package.blood") -Raw
if ($manifest -match '\.Net\b') {
    throw "SEAL FAILED: .Net capability or grant found in package.blood"
}
Write-Host "seal: package.blood has no .Net capability"

if ($Binary -and (Test-Path $Binary)) {
    $bytes = [System.IO.File]::ReadAllBytes($Binary)
    $text = [System.Text.Encoding]::ASCII.GetString($bytes)
    $forbidden = @('WSAStartup', 'socket', 'connect', 'InternetOpen', 'WinHttpOpen', 'curl_easy')
    foreach ($sym in $forbidden) {
        if ($text.Contains($sym)) {
            throw "SEAL FAILED: network symbol '$sym' found in $Binary (may be a false positive; inspect before release)"
        }
    }
    Write-Host "seal: no network symbols in $Binary"
}

Write-Host "SEAL OK"
