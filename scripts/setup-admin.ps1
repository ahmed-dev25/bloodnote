# Run elevated (Administrator). Installs Visual Studio 2022 Build Tools with
# the C++ desktop workload and Windows 11 SDK, which Blood needs to link native
# Windows binaries with clang.exe / lld-link.exe.
$ErrorActionPreference = "Continue"
$root = Split-Path -Parent $PSScriptRoot
$logDir = Join-Path $root ".tools"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$log = Join-Path $logDir "admin-install.log"

"=== Vellum toolchain setup $(Get-Date -Format o) ===" | Out-File $log -Encoding utf8
try {
    $out = & winget install --id Microsoft.VisualStudio.2022.BuildTools -e --silent `
        --accept-package-agreements --accept-source-agreements --disable-interactivity `
        --override "--quiet --wait --norestart --nocache --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended" 2>&1
    $out | Out-File $log -Append -Encoding utf8
    "winget exit: $LASTEXITCODE" | Out-File $log -Append -Encoding utf8
} catch {
    "ERROR: $($_.Exception.Message)" | Out-File $log -Append -Encoding utf8
}
"=== DONE $(Get-Date -Format o) ===" | Out-File $log -Append -Encoding utf8
