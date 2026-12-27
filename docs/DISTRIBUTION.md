# Distribution and Windows Trust

Bloodnote ships a native unsigned-by-default `.exe` during development. On Windows 11, **Smart App Control (SAC)** and **SmartScreen** judge every binary a user runs. The answer is code signing, not asking users to weaken their machine.

## Why dev builds are blocked locally

- SAC blocks **unsigned** binaries with no cloud reputation — including every `blood build`, `hello.exe`, test runner, and Bloodnote's own dev build on the developer's machine.
- This is exactly what happened during M0 on the dev laptop. It does **not** reflect what a user of a released Bloodnote installer experiences.
- **Dev options:** disable SAC on the dev machine (Windows Security → App & browser control → Smart App Control → Off; one-way until Windows reset) **or** run native tests / GUI on a second machine or VM without SAC. Never ship a "turn off Smart App Control" instruction to users.

## How real users install Bloodnote

1. Download `Bloodnote-<version>-setup.exe` (NSIS, per-user, no admin) from the GitHub Release.
2. The release installer **and** every shipped binary (`bloodnote.exe`, `bloodnote.com`) are Authenticode-signed in CI.
3. Windows SmartScreen shows the publisher name instead of "Unknown publisher"; SAC and Defender treat the publisher as verified.
4. Installer places files in `%LOCALAPPDATA%\Programs\Bloodnote`, adds PATH/Start Menu/context menu, creates an uninstaller.

## Signing plan (M7)

| Item | Decision |
|---|---|
| Certificate | **SignPath Foundation (free for open source)** — [signpath.org](https://signpath.org/): they verify the binary was built from the public repository, issue a certificate in the project's name, and keep the private key in their HSM. Apply once the repo is public with an OSI license (MIT) and a release workflow. **Cost: $0.** |
| What gets signed | `bloodnote.exe`, `bloodnote.com`, and `Bloodnote-<version>-setup.exe` (sign inner binaries first, then installer) |
| Storage | Private key stays in SignPath's HSM (no PFX, no USB token, nothing to store in git). Signing is triggered from GitHub Actions via the SignPath GitHub Action with origin verification, so users can tie the binary to the commit. |
| CI | GitHub Actions release workflow: `blood check`, `blood test`, build, seal check, submit to SignPath for signing, package, checksums, publish Release |
| Verification | Release notes include `SHA256SUMS.txt` and `signtool verify /pa /v` output |
| Free fallback for unsigned snapshots | Clearly labelled "unsigned development build" on Releases; expect SmartScreen "More info → Run anyway" (SAC machines still block unsigned builds) |
| Paid alternatives (not required) | EV / OV code-signing cert, Azure Trusted Signing (~$10/month). Do not budget for these while SignPath Foundation fits. |
| Alternative channel | Microsoft Store (MSIX) if signed packaging is preferred; Store-signed apps satisfy SAC automatically |

### Eligibility notes for SignPath Foundation

- Public repository, OSI-approved license (Bloodnote is MIT), active project.
- Builds must run in CI (GitHub Actions) so SignPath can verify origin.
- Apply at <https://signpath.org/> (Projects → Apply) when the repo is public and produces a release artifact.
- Until approval: releases are marked **unsigned development builds**; no public release is promoted as "signed".

## What users may still see without a cert

An unsigned dev zip will trigger:

- **SmartScreen:** "Windows protected your PC" → More info → Run anyway.
- **Smart App Control machines:** outright block, no "Run anyway".

Therefore **no public release goes out unsigned** once signing is set up. Until then, Releases are marked pre-alpha/dev snapshots.

## Never ask users to

- Disable Smart App Control, Defender or SmartScreen.
- Add exclusions for `%LOCALAPPDATA%\Programs\Bloodnote`.

## Related

- `scripts/check_seal.ps1` — proves the CLI/MCP binary has no `.Net` capability or network symbols.
- `docs/IMPLEMENTATION_PLAN.md` M7 — packaging and signing tasks.
- `docs/RISKS.md` — build-machine risk entry.

## Packaging as built (M7)

| Piece | File | What it does |
|---|---|---|
| Installer script | `packaging/vellum.nsi` | NSIS 3 (Unicode, `RequestExecutionLevel user`): installs `bloodnote.exe` + `bloodnote.com` to `%LOCALAPPDATA%\Programs\Bloodnote`, writes an uninstaller registered under `HKCU\...\Uninstall\Bloodnote`, Start Menu shortcuts, appends the folder to per-user `PATH` once (`HKCU\Environment`, `WM_SETTINGCHANGE` broadcast), adds "Open folder with Bloodnote" to `HKCU\Software\Classes\Directory[\Background]\shell\Bloodnote`, and removes all of it on uninstall. |
| Package script | `scripts/package.ps1` | Runs `scripts/build.ps1`, optionally signs `bloodnote.exe`/`bloodnote.com` with `signtool` (`-CertThumbprint`), runs `makensis`, optionally signs the installer, writes `dist\SHA256SUMS.txt`. Without `makensis` it still writes checksums and reports the installer as skipped; `-RequireInstaller` makes that fatal. |
| CI | `.github/workflows/ci.yml` | Windows runner: Blood 0.0.23 install, `blood check`/`test`/`lint`, build both binaries, seal check, package, upload artifacts. Ubuntu runner: Linux Docker native suite. |
| Release | `.github/workflows/release.yml` | On `v*` tags: build + seal check; if `secrets.SIGNPATH_API_TOKEN` and the `SIGNPATH_*` variables are configured, submit inner binaries to SignPath Foundation, verify with `signtool verify /pa /v`, build the installer, submit the installer to SignPath, verify; write `SHA256SUMS.txt`; `gh release create` (marked pre-release when unsigned). |

**State on the dev laptop (2026-12-26):** NSIS 3 was installed via `winget install NSIS.NSIS`; `scripts/package.ps1` built `dist\Bloodnote-0.1.0-setup.exe` (2,723,758 bytes) and `dist\SHA256SUMS.txt`. Silent install (`/S /D=<temp>`) created `bloodnote.exe`, `bloodnote.com` and `uninstall.exe`, the HKCU Uninstall key, the Start Menu folder, the folder context-menu keys and the PATH entry (the installed CLI listed the 7 demo notes); silent uninstall removed the folder and all registry keys and restored HKCU `Path` exactly. Not yet tested: a clean Windows user profile, and the CI-built artifact. Signing is not active until the repository is public and the SignPath Foundation application is approved.
