#Requires -Version 5.1
<#
.SYNOPSIS
    Reproducible Vellum benchmark harness (M7).
.DESCRIPTION
    Generates deterministic fixtures under bench\fixtures (gitignored):
      * vault-10k    - 10,000 Markdown notes in 100 folders, with frontmatter,
                       wikilinks, tasks and tags (plus one 60,000-line note)
      * long-note    - a single 5 MB / 60,000-line Markdown note
    Then times the shipped headless CLI (dist\bloodnote.com) on the same machine,
    Runs times per command (median reported; process startup + file scan are
    included in every number, because each CLI call is a fresh process).
    Raw results are written to bench\results\<date>-<machine>.json.
    Only real measurements are recorded - never hand-edited numbers.
.EXAMPLE
    pwsh -File scripts/bench.ps1
    pwsh -File scripts/bench.ps1 -Notes 2000 -Runs 3
#>
param(
    [int]$Notes = 10000,
    [int]$Runs = 3,
    [string]$Cli = "",
    [switch]$SkipFixtures,
    [string]$FixturesRoot = "bench\fixtures",
    [string]$ResultsDir = "bench\results"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

if (-not $Cli) { $Cli = Join-Path $root "dist\bloodnote.com" }
if (-not (Test-Path $Cli)) { throw "CLI not found at $Cli - run scripts\build.ps1 first" }
$utf8 = New-Object System.Text.UTF8Encoding($false)
$cal = [char]::ConvertFromUtf32(0x1F4C5)

function New-VaultFixture([string]$dir, [int]$count) {
    if (Test-Path $dir) { Remove-Item -Recurse -Force $dir }
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $folders = [math]::Max(1, [math]::Floor($count / 100))
    for ($f = 0; $f -lt $folders; $f++) {
        New-Item -ItemType Directory -Force -Path (Join-Path $dir ("Folder-{0:D3}" -f $f)) | Out-Null
    }
    $sb = New-Object System.Text.StringBuilder
    for ($i = 0; $i -lt $count; $i++) {
        $f = [int]([math]::Floor($i / 100)) % $folders
        $folder = "Folder-{0:D3}" -f $f
        $name = "Note-{0:D5}" -f $i
        $p1i = [int](($i * 7 + 13) % $count)
        $p2i = [int](($i * 31 + 17) % $count)
        $t1 = [int]([math]::Floor($p1i / 100))
        $t2 = [int]([math]::Floor($p2i / 100))
        $p1 = "Note-{0:D5}" -f $p1i
        $p2 = "Note-{0:D5}" -f $p2i
        [void]$sb.Clear()
        [void]$sb.AppendLine("---")
        [void]$sb.AppendLine("title: Note $i")
        [void]$sb.AppendLine("tags: [bench, folder-$f]")
        [void]$sb.AppendLine("---")
        [void]$sb.AppendLine("# Note $i")
        [void]$sb.AppendLine("")
        [void]$sb.AppendLine("Project $($i % 50) planning note in $folder. Task $i is part of the benchmark vault and mentions lorem ipsum dolor sit amet.")
        [void]$sb.AppendLine("")
        [void]$sb.AppendLine("- [ ] Task $i for project $($i % 50) $cal 2026-12-26")
        [void]$sb.AppendLine("- [x] Finished step $i")
        [void]$sb.AppendLine("")
        [void]$sb.AppendLine("See [[$("Folder-{0:D3}" -f $t1)/$p1]] and [[$("Folder-{0:D3}" -f $t2)/$p2|alias $i]].")
        [void]$sb.AppendLine("")
        [IO.File]::WriteAllText((Join-Path (Join-Path $dir $folder) "$name.md"), $sb.ToString(), $utf8)
    }
}

function New-LongNote([string]$dir, [int]$lines) {
    if (Test-Path $dir) { Remove-Item -Recurse -Force $dir }
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $sw = New-Object System.IO.StreamWriter((Join-Path $dir "Long.md"), $false, $utf8)
    try {
        for ($i = 0; $i -lt $lines; $i++) {
            if ($i % 50 -eq 0) {
                $sw.WriteLine("- [ ] Long task $i with a needle-$i marker $cal 2026-12-26")
            } else {
                $sw.WriteLine("Line ${i}: lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore.")
            }
        }
    } finally { $sw.Dispose() }
}

$vaultDir = Join-Path $FixturesRoot "vault-10k"
$longDir = Join-Path $FixturesRoot "long-note"
if (-not $SkipFixtures) {
    Write-Host "==> generating fixtures ($Notes notes + 60,000-line note)" -ForegroundColor Cyan
    New-VaultFixture $vaultDir $Notes
    New-LongNote $longDir 60000
}

$longFile = Join-Path $longDir "Long.md"
$longLines = 0
if (Test-Path $longFile) { $longLines = ([IO.File]::ReadLines($longFile) | Measure-Object -Line).Lines }
$vaultFiles = @(Get-ChildItem $vaultDir -Recurse -Filter *.md).Count
$vaultBytes = (Get-ChildItem $vaultDir -Recurse -Filter *.md | Measure-Object Length -Sum).Sum

$cases = @(
    @{ name = "files (10k vault scan)";       args = @("files", $vaultDir) },
    @{ name = "read one note";                args = @("read", $vaultDir, "Folder-042/Note-04242") },
    @{ name = "backlinks (full link index)";  args = @("backlinks", $vaultDir, "Folder-042/Note-04242") },
    @{ name = "tasks (all open tasks)";       args = @("tasks", $vaultDir) },
    @{ name = "search (FTS5 over 10k notes)"; args = @("search", $vaultDir, "project", "4242") },
    @{ name = "read 5 MB / 60k-line note";    args = @("read", $longDir, "Long") },
    @{ name = "search 5 MB / 60k-line note";  args = @("search", $longDir, "needle-59950") }
)

function Measure-Case([string[]]$cliArgs, [int]$runs) {
    $all = @()
    # warm-up (populates the filesystem cache, skipped from the stats)
    & $Cli @cliArgs | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "CLI failed: $($cliArgs -join ' ')" }
    for ($r = 0; $r -lt $runs; $r++) {
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        & $Cli @cliArgs | Out-Null
        $sw.Stop()
        if ($LASTEXITCODE -ne 0) { throw "CLI failed: $($cliArgs -join ' ')" }
        $all += [math]::Round($sw.Elapsed.TotalMilliseconds, 2)
    }
    return $all
}

$results = @()
foreach ($c in $cases) {
    $samples = Measure-Case $c.args $Runs
    $sorted = @($samples | Sort-Object)
    $median = $sorted[[int][math]::Floor($sorted.Count / 2)]
    $results += [pscustomobject]@{
        name = $c.name
        command = ($c.args | ForEach-Object { Split-Path $_ -Leaf }) -join " "
        runs_ms = $samples
        median_ms = $median
    }
    Write-Host ("  {0,-34} median {1,8:N1} ms  runs: {2}" -f $c.name, $median, ($samples -join ", "))
}

$cpu = (Get-CimInstance Win32_Processor | Select-Object -First 1).Name
$ramGb = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 1)
$os = (Get-CimInstance Win32_OperatingSystem).Caption + " " + (Get-CimInstance Win32_OperatingSystem).Version
$commit = ""
try { $commit = (git rev-parse --short HEAD 2>$null) } catch {}
$record = [ordered]@{
    date = (Get-Date).ToString("yyyy-MM-dd")
    kind = "vellum-cli-process-benchmark"
    vellum_version = "0.1.0"
    commit = "$commit"
    blood = "0.0.23"
    machine = [ordered]@{ cpu = "$cpu"; logical_processors = [Environment]::ProcessorCount; ram_gb = $ramGb; os = "$os" }
    fixtures = [ordered]@{ vault_notes = $vaultFiles; vault_bytes = $vaultBytes; long_note_lines = $longLines; long_note_bytes = (Get-Item $longFile).Length }
    methodology = "Each sample is a fresh dist\bloodnote.com process invocation (includes OS process start, stdout pipe, vault scan/index). Median of $Runs runs after one warm-up run not counted. Only Vellum is measured here; comparators (Obsidian, solomd, Lokus) are measured manually with the same fixtures - see docs/BENCHMARKS.md."
    results = $results
}

New-Item -ItemType Directory -Force -Path $ResultsDir | Out-Null
$stamp = (Get-Date).ToString("yyyy-MM-dd") + "-" + ($env:COMPUTERNAME -replace '[^A-Za-z0-9-]', '_')
$outFile = Join-Path $ResultsDir "vellum-cli-$stamp.json"
$record | ConvertTo-Json -Depth 6 | Set-Content -Path $outFile -Encoding utf8

Write-Host ""
Write-Host "| Operation (fresh CLI process, includes startup) | Median ms | Runs ms |" -ForegroundColor Green
Write-Host "|---|---:|---|"
foreach ($r in $results) {
    Write-Host ("| {0} | {1:N1} | {2} |" -f $r.name, $r.median_ms, ($r.runs_ms -join ", "))
}
Write-Host ""
Write-Host "raw: $outFile"
