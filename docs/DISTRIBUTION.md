# Distribution and Windows Trust

Vellum ships a native unsigned-by-default `.exe` during development. On Windows 11, **Smart App Control (SAC)** and **SmartScreen** judge every binary a user runs. The answer is code signing, not asking users to weaken their machine.

## Why dev builds are blocked locally

- SAC blocks **unsigned** binaries with no cloud reputation — including every `blood build`, `hello.exe`, test runner, and Vellum's own dev build on the developer's machine.
- This is exactly what happened during M0 on the dev laptop. It does **not** reflect what a user of a released Vellum installer experiences.
- **Dev options:** disable SAC on the dev machine (Windows Security → App & browser control → Smart App Control → Off; one-way until Windows reset) **or** run native tests / GUI on a second machine or VM without SAC. Never ship a "turn off Smart App Control" instruction to users.

## How real users install Vellum

1. Download `Vellum-<version>-setup.exe` (NSIS, per-user, no admin) from the GitHub Release.
2. The release installer **and** every shipped binary (`vellum.exe`, `vellum.com`) are Authenticode-signed in CI.
3. Windows SmartScreen shows the publisher name instead of "Unknown publisher"; SAC and Defender treat the publisher as verified.
4. Installer places files in `%LOCALAPPDATA%\Programs\Vellum`, adds PATH/Start Menu/context menu, creates an uninstaller.

## Signing plan (M7)

| Item | Decision |
|---|---|
| Certificate | **EV code-signing certificate** (immediate SmartScreen/SAC reputation) preferred; **Azure Trusted Signing** (~$10/month, low-friction CI integration) as the budget option; OV cert works but reputation builds over time |
| What gets signed | `vellum.exe`, `vellum.com`, and `Vellum-<version>-setup.exe` (sign inner binaries first, then installer) |
| Storage | Certificate / PFX / secrets live **only** in CI secrets or a hardware token; never in git (already ignored by `.gitignore`) |
| CI | GitHub Actions release workflow: `blood check`, `blood test`, build, seal check, sign, package, checksums, publish Release |
| Verification | Release notes include `SHA256SUMS.txt` and `signtool verify /pa /v` output |
| Free fallback for unsigned snapshots | Clearly labelled "unsigned development build" on Releases; expect SmartScreen "More info → Run anyway" |
| Alternative channel | Microsoft Store (MSIX) if signed packaging is preferred; Store-signed apps satisfy SAC automatically |

## What users may still see without a cert

An unsigned dev zip will trigger:

- **SmartScreen:** "Windows protected your PC" → More info → Run anyway.
- **Smart App Control machines:** outright block, no "Run anyway".

Therefore **no public release goes out unsigned** once signing is set up. Until then, Releases are marked pre-alpha/dev snapshots.

## Never ask users to

- Disable Smart App Control, Defender or SmartScreen.
- Add exclusions for `%LOCALAPPDATA%\Programs\Vellum`.

## Related

- `scripts/check_seal.ps1` — proves the CLI/MCP binary has no `.Net` capability or network symbols.
- `docs/IMPLEMENTATION_PLAN.md` M7 — packaging and signing tasks.
- `docs/RISKS.md` — build-machine risk entry.
