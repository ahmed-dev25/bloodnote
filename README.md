# Vellum

**A local-first, Obsidian-compatible notes app for Windows, written completely in Blood.**

Open any folder of Markdown files — or create a new vault anywhere — and get a clean, live-preview notes workspace with `[[wikilinks]]`, backlinks, instant search, daily notes and tasks. No Electron, no Chromium, no WebView2, no account, no cloud, no subscription.

> **Status: M0–M2 complete, M3 UI shell building.** See [`docs/STATUS.md`](docs/STATUS.md) for the live milestone and test status. 83/83 tests pass natively in Docker.

---

## Locked decisions

| Decision | Locked value |
|---|---|
| Language | **100% Blood** (`v0.0.23` pinned). No Rust, no Electron, no Tauri/WebView2. |
| Platform | **Windows 10/11 x64 first.** Native `pkg/ui/win` (Direct3D 12 + DirectWrite + accessibility). |
| v1 shape | **Obsidian-style vault**, not Notion blocks/databases. |
| Data format | Plain Markdown files in a user-chosen folder. Obsidian vault compatible, **no importer**. |
| UI target | Clean live-preview Markdown, keyboard-first, ~60+ fps, <150 ms cold start, 35–60 MB RAM. |
| Agent access | Headless `vellum.com` CLI + stdio MCP, compiled **without `.Net` capability**. |
| Distribution | MIT, per-user NSIS `.exe` installer (no admin), no telemetry. |
| v1 features | Locked in [`docs/SCOPE.md`](docs/SCOPE.md); future phases in [`docs/ROADMAP.md`](docs/ROADMAP.md). |

## Why this can win

- **Empty slot:** no Notion/Obsidian-style app exists in Blood; every "Rust" alternative on Windows is Tauri (Rust core + Edge WebView2) or Flutter (AppFlowy).
- **Proven Windows foundation:** `kapraran/hema` ships a native Windows Blood GUI at ~54 MB RAM with 49–63 µs frames, SIMD search and an NSIS installer.
- **Reusable Blood libraries:** `pkg/ui`, `pkg/md`, `bsqlite`, `blood-wikilink`, `watch`, `walk`, `pkg/verify`.
- **Immediate audience:** existing Obsidian vault owners can point Vellum at their folder on day one.

## Folder map

```text
vellum/
├── README.md                        this file
├── AGENTS.md                        rules for coding agents
├── workspace.blood                  workspace + pinned toolchain
├── package.blood                    DRAFT manifest (validate in M0)
└── docs/
    ├── STATUS.md                    live milestone + test status
    ├── SCOPE.md                     LOCKED v1 features + acceptance criteria
    ├── ROADMAP.md                   v1.1 / v2.0 / v3.0 plan
    ├── ARCHITECTURE.md              modules, data model, capability model
    ├── UI_SPEC.md                   layout, look, keyboard map, smoothness budgets
    ├── IMPLEMENTATION_PLAN.md       M0–M8 tasks, verification, done criteria
    ├── BENCHMARKS.md                measurement protocol + target table
    ├── RISKS.md                     risks and mitigations
    ├── REFERENCES.md                verified sources and APIs
    ├── DISTRIBUTION.md              Windows trust: code signing, Smart App Control, release channel
    └── OPEN_SOURCE.md               public vs ignored files, pre-push checklist
```

## Start here

1. Read [`docs/SCOPE.md`](docs/SCOPE.md) and [`docs/IMPLEMENTATION_PLAN.md`](docs/IMPLEMENTATION_PLAN.md).
2. Install the toolchain as described in **M0**.
3. Work through milestones in order; do not skip verification steps or publish invented benchmarks.

## Try it

```powershell
# CLI against the bundled demo vault (7 notes, links, tasks, daily note)
.\dist\vellum.com files examples\demo-vault
.\dist\vellum.com search examples\demo-vault launch
.\dist\vellum.com backlinks examples\demo-vault Kickoff
.\dist\vellum.com tasks examples\demo-vault 2026-12-26
.\dist\vellum.com daily examples\demo-vault 2026-12-26

# MCP server over stdio for coding agents (no network capability)
.\dist\vellum.com mcp examples\demo-vault

# Native GUI window (currently a shell on sample data; real vault binding is the last code milestone)
.\dist\vellum.exe
```

Binaries are built by `pwsh -File scripts/build.ps1` into `dist\` (`vellum.exe`, `vellum.com`).

## Testing

```powershell
pwsh -File scripts/test-docker.ps1    # full native suite: blood check + blood test (Linux container)
```

- **Why Docker:** Smart App Control blocks running unsigned Windows `.exe`s on the dev laptop (compiled test runners included); Linux ELF binaries inside the Docker/WSL2 VM are unaffected, so the full suite including filesystem tests runs there. See [`docs/DISTRIBUTION.md`](docs/DISTRIBUTION.md).
- Pure-logic tests also run directly on Windows in the VM engine: `blood test --engine vm --skip-tag native`.
- Host-effect tests are tagged `@tag("native")` and need the native runner.

