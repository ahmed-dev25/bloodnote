# Bloodnote

**A local-first, Obsidian-compatible notes app for Windows, written completely in Blood.**

Open any folder of Markdown files — or create a new vault anywhere — and get a clean, live-preview notes workspace with `[[wikilinks]]`, backlinks, instant search, daily notes and tasks. No Electron, no Chromium, no WebView2, no account, no cloud, no subscription.

> **Status: native GUI with a custom virtualized live-preview editor (visible caret/selection, mouse click/drag/double-click selection, wheel scroll, syntax fading on inactive rows, typing, UAX#29 caret/word stepping, undo/redo, IME commit, 600 ms autosave, crash recovery, Markdown preview pane with clickable task checkboxes, tables, image labels and BMP/PNG/GIF image pixels (pure-Blood decoders), `[[` link popup completed by click or Enter/Tab), folder browser, rename with `[[link]]` rewrite, two-step delete, grouped collapsible sidebar folders, back/forward history, palette Up/Down/Enter with snippets, backlinks with context lines, outgoing links, scrollable panes, tasks overlay with All/Inbox/Today tabs, text/tag/note filter and group-by-file, quick capture, daily-note auto-create in a configurable daily folder, quick switch (`Ctrl+O`) with cached fuzzy matches, find-in-note (`Ctrl+F`), heading outline jump plus `[[Note#Heading]]`/`[label](Note.md#Heading)` heading and `#^block` anchors, list continuation on Enter, Tab/Shift+Tab indent, duplicate note, template insertion, quick capture to Inbox or the daily note, saved searches, new/rename/delete folder prompts (link-rewriting), restore last note/caret, recents in `state.json`, external-conflict reload button, F1 shortcut help, 100 ms open-note stat probe + 100/250 ms folder-stamp watch, persisted UI settings (`state.json`), drive roots in the folder browser; CLI + sealed MCP; NSIS installer built and verified locally (including the installed GUI); benchmark harness with honest Bloodnote numbers.** Deferred: GitHub release, SignPath signing, comparator apps (see [`docs/STATUS.md`](docs/STATUS.md) for live status and the remaining gaps). 203/203 tests pass natively on Windows and in Linux Docker.

---

## Locked decisions

| Decision | Locked value |
|---|---|
| Language | **100% Blood** (`v0.0.23` pinned). No Rust, no Electron, no Tauri/WebView2. |
| Platform | **Windows 10/11 x64 first.** Native `pkg/ui/win` (Direct3D 12 + DirectWrite + accessibility). |
| v1 shape | **Obsidian-style vault**, not Notion blocks/databases. |
| Data format | Plain Markdown files in a user-chosen folder. Obsidian vault compatible, **no importer**. |
| UI target | Clean live-preview Markdown, keyboard-first, ~60+ fps, <150 ms cold start, 35–60 MB RAM. |
| Agent access | Headless `bloodnote.com` CLI + stdio MCP, compiled **without `.Net` capability**. |
| Distribution | MIT, per-user NSIS `.exe` installer (no admin), no telemetry. |
| v1 features | Locked in [`docs/SCOPE.md`](docs/SCOPE.md); future phases in [`docs/ROADMAP.md`](docs/ROADMAP.md). |

## Why this can win

- **Empty slot:** no Notion/Obsidian-style app exists in Blood; every "Rust" alternative on Windows is Tauri (Rust core + Edge WebView2) or Flutter (AppFlowy).
- **Proven Windows foundation:** `kapraran/hema` ships a native Windows Blood GUI at ~54 MB RAM with 49–63 µs frames, SIMD search and an NSIS installer.
- **Reusable Blood libraries:** `pkg/ui`, `pkg/md`, `bsqlite`, `blood-wikilink`, `watch`, `walk`, `pkg/verify`.
- **Immediate audience:** existing Obsidian vault owners can point Bloodnote at their folder on day one.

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
├── vellum/                          Blood sources (package.blood, app.blood, editor_doc.blood, picker.blood, autosave.blood, …)
├── packaging/vellum.nsi             per-user NSIS installer (no admin; Start Menu, PATH, folder context menu)
├── scripts/                         build.ps1, test-docker.ps1, check_seal.ps1, package.ps1, bench.ps1
├── bench/                           benchmark harness docs + raw JSON results (fixtures are gitignored)
├── examples/demo-vault/             7-note Obsidian-style demo vault (links, tasks, daily note)
├── .github/workflows/               ci.yml (Windows + Linux Docker) and release.yml (tag → build → SignPath → Release)
└── CHANGELOG.md                     release history
```

## Start here

1. Read [`docs/SCOPE.md`](docs/SCOPE.md) and [`docs/IMPLEMENTATION_PLAN.md`](docs/IMPLEMENTATION_PLAN.md).
2. Install the toolchain as described in **M0**.
3. Work through milestones in order; do not skip verification steps or publish invented benchmarks.

## Try it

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

In the GUI the note body is a **custom virtualized live-preview editor**: inactive lines hide Markdown markers (`#`, `**`/`__`/`~~`/`==`, backticks, wikilink brackets) and style headings, quotes, code and tasks, while the caret line shows raw source; click to place the caret, drag to select, double-click a word, Shift+click to extend, and wheel-scroll; only visible rows are drawn so 20,000-line notes stay responsive. Type directly into the note; Enter/Space, Backspace/Delete, arrows/Home/End, Shift-selection, `Ctrl+A/C/X/V`, `Ctrl+Z`/`Ctrl+Y` work, and the buffer **autosaves 35 ms after you stop typing** (atomic write); `Ctrl+S` saves immediately, and unsaved buffers are snapshotted to `%LOCALAPPDATA%\Bloodnote\recovery.txt` and offered for recovery on the next launch. `Ctrl+E` toggles the **Markdown preview pane** (headings, lists, code, quotes, rules; task checkboxes render as buttons that toggle `- [ ]` ⇄ `- [x]` in the file). Typing `[[` opens a **link-completion popup** (click a suggestion, or press **Enter/Tab** to accept the top one). `Ctrl+T` opens the **Tasks** overlay with **All / Inbox / Today** tabs, tasks sorted by due date (undated last): click a task to jump to its line in the note, click **✓** to toggle it on disk. `Ctrl+Shift+C` opens **quick capture** (appends a line to `Inbox`, or to today's daily note after switching the target in the capture bar). `Ctrl+F` opens **find in note** (case-insensitive, match counter, Enter/Next jumps with wrap, Esc closes); `Ctrl+N` creates a new note, `F2` opens Rename with the field focused (Enter applies, Esc cancels), `Ctrl+Shift+F` opens vault search, and `F1` shows a shortcut help panel. `Ctrl+O` opens **quick switch** (type a note name; exact, prefix and fuzzy matches are ranked, cached, and reused every frame until the query, mode or vault changes). Enter continues lists, tasks (`- [ ] `), quotes and ordered lists, and removes an empty marker; Tab inserts two spaces and Shift+Tab outdents the line. `Ctrl+P` opens the palette with **live search**, **Duplicate** note, **Templates** from the `Templates/` folder (inserted at the caret with `{{date}}`/`{{title}}` expanded), a **Daily folder** field, a vault path field, **Open vault**, **New vault** / **New vault here**, persisted recent vaults (`%LOCALAPPDATA%\Bloodnote\recent.txt`) and an in-app **folder browser**; **+ New note** creates `Untitled`, `Untitled 1`, …; `Ctrl+D` opens a daily note under the configured daily folder (default `Daily/`), creating `YYYY-MM-DD.md` for today when none exists; `Ctrl+\` shows the backlinks pane; `Ctrl+B` toggles the sidebar. Edits made outside Bloodnote are picked up by a **100 ms stat probe** of the open note (plus a 3 s full vault rescan); clean buffers reload, dirty buffers are kept with a **"Changed on disk: reload"** button. The last open note and caret position are restored on the next launch.

Navigation and file management in the GUI: the palette (`Ctrl+P`) is focused while open — type to search (snippets shown), `Up`/`Down` move the highlighted hit, `Enter` opens it, `Esc` closes; `Ctrl+[` / `Ctrl+]` (or the Back/Forward buttons) walk the note history; the sidebar groups notes by top-level folder with collapsible headers; **Rename** rewrites every `[[link]]` in the vault and **Delete** asks for a second click; **+ New note** creates the note in the open note's folder; the preview pane lists the note's **outline** (headings, click to jump) and outgoing links (wikilinks and standard `[label](Note.md#Heading)` links; clicking jumps to the heading or `#^block` anchor), and the backlinks pane shows the linking line as context; sidebar, preview and backlinks scroll. Folder actions: `Ctrl+Shift+N`/palette "New folder", "Rename folder" (rewrites `[[links]]` throughout the folder) and a two-step "Delete folder"; Rename also accepts `folder/Name` to move a note. The Tasks overlay has a filter field (`#tag`, `@note`, or text) and a "Sorted by due"/"Grouped by file" toggle. The palette search has "Save this search" and a "Saved searches" row (one click re-runs, `×` deletes; persisted in `state.json`). The CLI adds `vaults`, `edit` (line-anchored, guarded), `rename`, `delete`, `mkdir`, `rmdir`, `rename-folder`; the MCP server adds `list_tasks`, `daily_note`, `rename_note`, `delete_note`, `create_folder`, `rename_folder`, `delete_folder`; `skills/vellum/SKILL.md` documents vault access for coding agents. UI settings (theme, sidebar width, open panes, collapsed folders, daily folder, capture target, recent vaults, saved searches, last note and caret) persist in `%LOCALAPPDATA%\Bloodnote\state.json`. An in-app frame benchmark (`blood build vellum.bench.main -o dist\bench.exe`) reports headless CPU frame costs in `docs/BENCHMARKS.md`.
Binaries are built by `pwsh -File scripts/build.ps1` into `dist\` (`bloodnote.exe`, `bloodnote.com`).

## Build, package, benchmark

```powershell
pwsh -File scripts/build.ps1                      # check + test + lint + build GUI & CLI + seal check
pwsh -File scripts/package.ps1                    # binaries + SHA256SUMS (+ NSIS installer when makensis is installed)
pwsh -File scripts/bench.ps1                      # generate 10k-note + 5 MB fixtures, measure the CLI, write bench\results\*.json
pwsh -File scripts/test-docker.ps1                # native test suite in Linux Docker
```

- The NSIS installer needs [NSIS 3](https://nsis.sourceforge.io/) (`makensis.exe`, e.g. `winget install NSIS.NSIS`). Without it `package.ps1` still builds signed/unsigned binaries and checksums and reports the installer as skipped (`-RequireInstaller` makes that fatal, as the release workflow does).
- Signing is free via **SignPath Foundation** for open source; the `Release` workflow submits the binaries and the installer to SignPath when the repository contains `SIGNPATH_API_TOKEN` and the `SIGNPATH_*` variables, otherwise it publishes an **unsigned development build** pre-release. No paid certificate is required.
- Measured numbers and methodology (CLI, GUI startup/RAM, in-app frame bench, and Obsidian 1.16.2 on the same 10k-note fixture via `scripts/bench-obsidian.ps1`) live in [`docs/BENCHMARKS.md`](docs/BENCHMARKS.md); raw JSON in `bench/results/`.

## Testing

```powershell
pwsh -File scripts/test-docker.ps1    # full native suite: blood check + blood test (Linux container)
```

- **Why Docker:** Smart App Control blocks running unsigned Windows `.exe`s on the dev laptop (compiled test runners included); Linux ELF binaries inside the Docker/WSL2 VM are unaffected, so the full suite including filesystem tests runs there. See [`docs/DISTRIBUTION.md`](docs/DISTRIBUTION.md).
- Pure-logic tests also run directly on Windows in the VM engine: `blood test --engine vm --skip-tag native`.
- Host-effect tests are tagged `@tag("native")` and need the native runner.

