#Requires -Version 5.1
<#
.SYNOPSIS
    Verify no .Net capability and no network symbols in the shipped CLI/MCP binary.
#>
param([string]$Binary = "")

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

foreach ($rel in @("workspace.blood", "vellum\package.blood")) {
    $path = Join-Path $root $rel
    if (Test-Path $path) {
        $manifest = Get-Content $path -Raw
        if ($manifest -match '\.Net\b') {
            throw "SEAL FAILED: .Net capability or grant found in $rel"
        }
        Write-Host "seal: $rel has no .Net capability"
    }
}

if ($Binary -and (Test-Path $Binary)) {
    $bytes = [System.IO.File]::ReadAllBytes((Resolve-Path $Binary))
    $text = [System.Text.Encoding]::ASCII.GetString($bytes)
    $forbidden = @('WSAStartup', 'InternetOpen', 'WinHttpOpen', 'curl_easy')
    foreach ($sym in $forbidden) {
        if ($text.Contains($sym)) {
            throw "SEAL FAILED: network symbol '$sym' found in $Binary (inspect before release)"
        }
    }
    Write-Host "seal: no forbidden network symbols in $Binary"
}

Write-Host "SEAL OK"
