# Bloodnote

**A tiny, fast, local-first Markdown notes app for Windows — written completely in Blood.**

Bloodnote opens any folder of plain `.md` files as an Obsidian-compatible vault. No Electron, no Chromium, no WebView2, no account, no cloud, no subscription, no telemetry. Your notes stay as plain Markdown files you can read with anything.

- **3.34 MB installer** (Obsidian: 382 MB installed)
- **~62–76 MB RAM** (Obsidian 1.16.2 measured on the same machine and 10,000-note vault: 440.5 MB across its processes — roughly **6–7× less memory**)
- **Sub-second startup** — native Direct3D 12 + DirectWrite window, no browser engine
- **Instant editing** — virtualized live-preview editor draws only visible lines; a 20,000-line note stays responsive
- **Zero dependencies at runtime** — a single native `.exe`; the CLI is the same binary family
- **100% pure Blood** — no Rust, no C app code, no JavaScript

## Download & install

Grab the latest installer from [Releases](https://github.com/ahmed-dev25/bloodnote/releases):

1. Run `Bloodnote-0.1.0-setup.exe` (per-user, no admin required).
2. If Windows SmartScreen shows a warning because the development build is not yet code-signed, choose **More info → Run anyway**.
3. Launch Bloodnote, point it at an existing Obsidian vault — or create a new vault anywhere.

The installer adds Start Menu shortcuts, a PATH entry for the CLI, and an **“Open folder with Bloodnote”** Explorer context menu. Uninstalling removes them cleanly.

## What you can do

### Write in a real, modern editor

- **Live-preview Markdown**: inactive lines hide `#` heading marks, `**bold**`, `*italic*`, `~~strike~~`, `==highlight==`, backtick code and `[[wikilink]]` brackets while styling them in place; the caret line shows raw Markdown for editing.
- **Mouse & keyboard**: click to place the caret, drag to select, double-click a word, Shift+click to extend, wheel-scroll. Full Home/End, arrows, word/line selection, `Ctrl+A/C/X/V`, undo/redo, and Enter list continuation with Tab/Shift+Tab indent.
- **35 ms autosave** with atomic writes, crash recovery, and a **“Changed on disk: reload”** button when an external edit conflicts with an unsaved buffer.
- **Live preview pane** (`Ctrl+E`) with clickable task checkboxes, headings, quotes, code, tables, and **BMP / PNG / GIF images rendered as pixels** using pure-Blood decoders.
- **Find in note** (`Ctrl+F`) with match count, wrap-around, and Enter/Next.

### Organize and connect

- **Wikilinks, backlinks and heading links**: `[[Note]]`, `[[Note|alias]]`, `[[Note#Heading]]`, `[label](Note.md#Heading)` and `#^block-id` anchors jump to the right place; backlinks show their source line and click straight to the linking line.
- **Outline** in the preview pane with one-click heading jumps; in-note `[[#Heading]]` links are listed too.
- **Rename or move** a note or folder and every `[[wikilink]]` in the vault is rewritten automatically.
- **Folder actions**: new folder (`Ctrl+Shift+N`), rename folder, two-step delete folder.
- **Blood-red eclipse dark theme** (near-black wine background, crimson borders, rose-white text, blood-red accents for headings, caret and selection) plus a warm parchment light mode.
- **Drag-resizable sidebar**, collapsible folders, back/forward history (`Ctrl+[` / `Ctrl+]`).
- **Quick switch** (`Ctrl+O`) ranks exact, prefix and fuzzy title/key matches; **command palette** (`Ctrl+P`) searches snippets, saves searches, and runs commands.
- **Duplicate note**, **templates** from `Templates/` with `{{date}}`/`{{title}}`, and **saved searches**.

### Daily notes, tasks and capture

- **Daily notes** in a configurable folder (`Ctrl+D`); new vaults include today's daily note.
- **Tasks overlay** (`Ctrl+T`) with **All / Inbox / Today** tabs, `#tag` / `@note` / text filter, due-date sorting or grouping by file, jump-to-line and one-click completion.
- Toggle task checkboxes directly in the editor or preview.
- **Quick capture** (`Ctrl+Shift+C`) to `Inbox` or today's daily note.

### Never lose work, even when other apps touch your vault

- **100 ms external-change detection** via a Win32 FFI directory watcher plus stat/folder-stamp polling; edits from OneDrive, Syncthing, Git or another editor show up immediately.
- Clean buffers reload automatically; dirty buffers are kept safe.
- Settings, recents, daily folder, capture target, saved searches, last note and caret are persisted in `%LOCALAPPDATA%\Bloodnote\state.json`.

### For agents and scripts

- **`bloodnote.com` CLI**: `vaults`, `files`, `search` (persistent incremental SQLite FTS5 index), `read`, `append`, `edit` (guarded line edits), `rename`, `delete`, `mkdir`, `rmdir`, `rename-folder`, `backlinks`, `tasks`, `daily`, `index`, `mcp`.
- **Sealed stdio MCP server**: `vault_list`, `search`, `get`, `append`, `add_task`, `backlinks`, `list_tasks`, `daily_note`, `rename_note`, `delete_note`, `create_folder`, `rename_folder`, `delete_folder`.
- Compiled **without `.Net` capability** — `scripts/check_seal.ps1` verifies no network symbols are present.
- [`skills/vellum/SKILL.md`](skills/vellum/SKILL.md) documents vault access for coding agents.

## Keyboard shortcuts

| Shortcut | Action |
|---|---|
| `Ctrl+O` | Quick switch (fuzzy note finder) |
| `Ctrl+P` | Command palette / full-text search |
| `Ctrl+N` | New note |
| `Ctrl+Shift+N` | New folder |
| `F2` | Rename / move note |
| `Ctrl+F` | Find in note |
| `Ctrl+Shift+F` | Search vault |
| `Ctrl+S` | Save now |
| `Ctrl+E` | Toggle preview pane |
| `Ctrl+T` | Tasks overlay |
| `Ctrl+D` | Open/create today's daily note |
| `Ctrl+Shift+C` | Quick capture |
| `Ctrl+\` | Backlinks pane |
| `Ctrl+B` | Toggle sidebar |
| `Ctrl+[` / `Ctrl+]` | Back / forward history |
| `F1` | Shortcut help |

## Bloodnote vs Obsidian

Measured on the same Windows laptop and the same 10,000-note vault:

| | **Bloodnote** | Obsidian 1.16.2 |
|---|---:|---:|
| Installer / installed size | **3.34 MB** installer (2.01 MB `bloodnote.exe`) | 382 MB installed |
| Memory (working set) | **~62–76 MB** | 440.5 MB (4 Electron processes) |
| Startup to window | sub-second (~0.66–0.8 s) | 514 ms |
| Rendering | Native Direct3D 12 + DirectWrite | Electron / Chromium |
| Plain Markdown vault | Yes — opens Obsidian vaults as-is | Yes |
| Telemetry / account | None | Optional account/sync |
| Runtime | Single native executable | Electron + Chromium runtime |

Full methodology and raw JSON results are in [`docs/BENCHMARKS.md`](docs/BENCHMARKS.md) and `bench/results/`.

## Try it from source

```powershell
# CLI against the bundled demo vault (7 notes, links, tasks, daily note)
.\dist\bloodnote.com files examples\demo-vault
.\dist\bloodnote.com search examples\demo-vault launch
.\dist\bloodnote.com backlinks examples\demo-vault Kickoff
.\dist\bloodnote.com tasks examples\demo-vault 2026-12-26
.\dist\bloodnote.com daily examples\demo-vault 2026-12-26
.\dist\bloodnote.com vaults

# MCP server over stdio for coding agents (no network capability)
.\dist\bloodnote.com mcp examples\demo-vault

# Native GUI window on a real vault (default folder is examples\demo-vault)
.\dist\bloodnote.exe examples\demo-vault
```

## Build, package, benchmark

```powershell
pwsh -File scripts/build.ps1          # fetch packages + check + test + lint + build GUI & CLI + seal check
pwsh -File scripts/package.ps1        # binaries + SHA256SUMS (+ NSIS installer when makensis is installed)
pwsh -File scripts/bench.ps1          # 10k-note CLI benchmark, writes bench\results\*.json
pwsh -File scripts/test-docker.ps1    # full native test suite in Linux Docker
```

Requirements: [Blood 0.0.23](https://github.com/anomalyco/blood) and LLVM/Clang (Windows SDK for the native GUI). The installer needs [NSIS 3](https://nsis.sourceforge.io/).

- **203 automated tests** pass on Windows and in Linux Docker; CI runs both on every push.
- Code is MIT licensed; signing is planned via SignPath Foundation for open source.

## How it is built

- **100% Blood** (`v0.0.23` pinned in `workspace.blood`). No Rust, Electron, Tauri, WebView2 or JavaScript.
- Native Windows UI on `pkg/ui/win`: D3D12 rendering, DirectWrite text, DirectComposition, UIA.
- Pure-Blood custom virtualized editor, Markdown renderer, BMP/PNG/GIF decoders, SQLite FTS5 search via `bsqlite`, wikilinks via `blood-wikilink`.
- Source layout: `vellum/` (Blood sources), `packaging/` (NSIS), `scripts/`, `docs/`, `bench/`, `examples/demo-vault/`.
- Internal package/crate names still use `vellum.*` for continuity; the product and binaries are **Bloodnote**.

## Documentation

- [`docs/STATUS.md`](docs/STATUS.md) — live status, test counts, milestones
- [`docs/BENCHMARKS.md`](docs/BENCHMARKS.md) — measurements and methodology
- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) — modules and data model
- [`docs/SCOPE.md`](docs/SCOPE.md) — v1 feature scope
- [`docs/ROADMAP.md`](docs/ROADMAP.md) — future plans
- [`CHANGELOG.md`](CHANGELOG.md) — release history
