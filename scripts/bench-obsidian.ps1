#Requires -Version 5.1
<#
.SYNOPSIS
    Measure Obsidian on the same Windows machine and fixture vault as the Vellum
    benchmarks: start-to-window (process spawn to a visible Obsidian window),
    working set after settling (sum over all Obsidian processes), installed size.
.DESCRIPTION
    Points the user's %APPDATA%\obsidian\obsidian.json at -Vault (backing up any
    existing config and restoring it afterwards). Obsidian is a multi-process
    Electron app: RAM is the sum of WorkingSet64 over all Obsidian processes
    (includes shared pages more than once) and is not directly comparable to a
    single-process native working set; the numbers are reported with that caveat.
.EXAMPLE
    pwsh -File scripts/bench-obsidian.ps1 -Vault bench\fixtures\vault-10k -Runs 3
#>
param(
    [Parameter(Mandatory = $true)][string]$Vault,
    [int]$Runs = 3,
    [int]$SettleSeconds = 15,
    [string]$ObsidianExe = "",
    [string]$ResultsDir = "bench\results"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
$vaultPath = (Resolve-Path $Vault).Path
if (-not $ObsidianExe) {
    foreach ($c in @((Join-Path $env:LOCALAPPDATA "Programs\Obsidian\Obsidian.exe"), (Join-Path $env:LOCALAPPDATA "Obsidian\Obsidian.exe"))) {
        if (Test-Path $c) { $ObsidianExe = $c; break }
    }
}
if (-not $ObsidianExe -or -not (Test-Path $ObsidianExe)) { throw "Obsidian.exe not found (pass -ObsidianExe)" }

$cfgDir = Join-Path $env:APPDATA "obsidian"
$cfgFile = Join-Path $cfgDir "obsidian.json"
New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null
$hadCfg = Test-Path $cfgFile
if ($hadCfg) { Copy-Item $cfgFile "$cfgFile.vellum-backup" -Force }
$vaultId = "a1b2c3d4e5f60718"
$jsonVault = $vaultPath.Replace("\", "\\")
Set-Content -Path $cfgFile -Encoding ascii -Value "{`"vaults`":{`"$vaultId`":{`"path`":`"$jsonVault`",`"ts`":1798243200000,`"open`":true}}}"

function Get-ObsidianProcs {
    @(Get-Process -Name "Obsidian" -ErrorAction SilentlyContinue)
}
function Close-Obsidian {
    foreach ($p in Get-ObsidianProcs) {
        try { if ($p.MainWindowHandle -ne 0) { [void]$p.CloseMainWindow() } } catch {}
    }
    Start-Sleep -Seconds 3
    foreach ($p in Get-ObsidianProcs) { try { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } catch {} }
    Start-Sleep -Seconds 2
}

try {
    Close-Obsidian
    $version = (Get-Item $ObsidianExe).VersionInfo.ProductVersion
    # warm-up launch: creates .obsidian/ inside the vault and builds the initial cache
    Write-Host "==> Obsidian $version warm-up launch on $vaultPath" -ForegroundColor Cyan
    Start-Process -FilePath $ObsidianExe -ArgumentList "obsidian://open?path=$([uri]::EscapeDataString($vaultPath))" | Out-Null
    Start-Sleep -Seconds ($SettleSeconds + 10)
    Close-Obsidian

    $times = @()
    $rams = @()
    for ($r = 0; $r -lt $Runs; $r++) {
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        Start-Process -FilePath $ObsidianExe -ArgumentList "obsidian://open?path=$([uri]::EscapeDataString($vaultPath))" | Out-Null
        $shown = $false
        while (-not $shown -and $sw.ElapsedMilliseconds -lt 60000) {
            Start-Sleep -Milliseconds 10
            foreach ($p in Get-ObsidianProcs) {
                try { if ($p.MainWindowHandle -ne 0 -and $p.MainWindowTitle) { $shown = $true; break } } catch {}
            }
        }
        $sw.Stop()
        $times += [math]::Round($sw.Elapsed.TotalMilliseconds, 0)
        Start-Sleep -Seconds $SettleSeconds
        $sum = 0.0
        foreach ($p in Get-ObsidianProcs) { try { $p.Refresh(); $sum += $p.WorkingSet64 } catch {} }
        $rams += [math]::Round($sum / 1MB, 1)
        Write-Host ("  run {0}: start-to-window {1} ms, working set sum {2} MB over {3} processes" -f ($r + 1), $times[-1], $rams[-1], (Get-ObsidianProcs).Count)
        Close-Obsidian
    }
    $installDir = Split-Path $ObsidianExe -Parent
    $installMb = [math]::Round(((Get-ChildItem $installDir -Recurse -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum) / 1MB, 1)
    $sortedT = @($times | Sort-Object)
    $sortedR = @($rams | Sort-Object)
    $record = [ordered]@{
        date = (Get-Date).ToString("yyyy-MM-dd")
        app = "Obsidian"
        version = "$version"
        kind = "obsidian-gui-benchmark"
        fixture = $vaultPath
        installed_mb = $installMb
        start_to_window_runs_ms = $times
        start_to_window_median_ms = $sortedT[[int][math]::Floor($sortedT.Count / 2)]
        working_set_sum_runs_mb = $rams
        working_set_sum_median_mb = $sortedR[[int][math]::Floor($sortedR.Count / 2)]
        settle_seconds = $SettleSeconds
        methodology = "Start-Process Obsidian.exe obsidian://open?path=<vault>; poll every 10 ms for an Obsidian process with a non-empty MainWindowTitle; RAM is the sum of WorkingSet64 over all Obsidian processes (Electron multi-process, shared pages counted per process) after $SettleSeconds s; warm vault cache from a prior launch. PowerShell harness: scripts/bench-obsidian.ps1."
    }
    New-Item -ItemType Directory -Force -Path $ResultsDir | Out-Null
    $stamp = (Get-Date).ToString("yyyy-MM-dd") + "-" + ($env:COMPUTERNAME -replace '[^A-Za-z0-9-]', '_')
    $outFile = Join-Path $ResultsDir "obsidian-$stamp.json"
    $record | ConvertTo-Json -Depth 5 | Set-Content -Path $outFile -Encoding utf8
    Write-Host ("Obsidian {0}: installed {1} MB; start-to-window median {2} ms; RAM sum median {3} MB" -f $version, $installMb, $record.start_to_window_median_ms, $record.working_set_sum_median_mb) -ForegroundColor Green
    Write-Host "raw: $outFile"
} finally {
    Close-Obsidian
    if ($hadCfg) { Move-Item "$cfgFile.vellum-backup" $cfgFile -Force } else { Remove-Item $cfgFile -ErrorAction SilentlyContinue }
}
