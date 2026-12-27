# Implementation Plan — Bloodnote 1.0

Follow milestones in order. **Every milestone ends with `blood check && blood test && blood lint` green** before moving on. Do not start the UI before the vault/index invariants hold; do not publish benchmarks before measuring them on real Windows hardware.

Working cadence with coding agents: read `AGENTS.md`, run `blood guide <topic>` for exact signatures, make a small change, run `blood check/test`, commit.

---

## M0 — Toolchain, skeleton, first native window (Day 1)

**Goal:** prove the Windows Blood GUI pipeline works on this laptop before writing app logic.

1. Install prerequisites on Windows x64:
   - Blood `0.0.23`: `pwsh -File install.ps1 -Version 0.0.23` (from `https://raw.githubusercontent.com/anomalyco/blood/HEAD/tools/install/install.ps1`). Note: compiler auto-download does not work on Windows — install each version explicitly.
   - LLVM/Clang 16+ (`lld-link.exe` on PATH) and Visual Studio Build Tools (C++ desktop workload + Windows 10/11 SDK).
   - PowerShell 7, Git with `core.autocrlf=false`, `core.eol=lf`, `core.symlinks=false`.
2. Verify: `blood --version`, `blood guide`, `blood guide ui`, `blood guide packages`.
3. `git init` in `vellum/`; copy `.gitignore`.
4. Create `workspace.blood` (`toolchain: "0.0.23"`) and validate `package.blood` via `blood pkg add` for each dependency + `blood pkg lock` (fill exact `caps`, `grants`, `allow_ffi`, `allow_callbacks` from the command output — do not guess).
5. Minimal `vellum.main`: `ui.app.run("Bloodnote", 1100, 720, State {}, draw, on)` rendering a text label using `.Dark`; build to `bloodnote.exe`.
6. Add `scripts/check_seal.ps1` stub and `scripts/build.ps1` (`blood check`, `blood test`, `blood lint`, `blood build ... -o bloodnote.exe`).
7. Run the binary on Windows; confirm a native window opens with no console flash.
   - **If Smart App Control stays on:** Windows will not run unsigned dev `.exe`s. Compile on Windows (`blood build` works), run the full native test suite on Linux in Docker (`scripts/test-docker.ps1`), and verify the GUI on a signed build or a non-SAC VM. See [`DISTRIBUTION.md`](DISTRIBUTION.md).

**Done when:** `bloodnote.exe` opens a native D3D12/DirectWrite window; all `package.blood` caps/grants resolved; toolchain pinned; M0 committed.

---

## M1 — Vault core and file CRUD (Days 2–4)

**Goal:** open/create any folder, track changes, save safely. No UI yet beyond a tree dump or TUI harness.

1. `vault/` module:
   - `VaultConfig` persistence in `%LOCALAPPDATA%\Bloodnote\state.json`.
   - `open_existing(path)` / `create_new(path)`: validate folder, skip `.obsidian/`, `.git/`, `node_modules/`.
   - Recursive scan with `walk`, producing `Vec<NoteRecord>` (path, mtime, size, title).
   - File watcher with `watch`, 35 ms debounce, event types `Created/Modified/Removed/Renamed`.
   - `read_note`, `write_atomic` (save via temp file + exclusive rename), `create_note`, `create_folder`, `rename_path`, `delete_path`.
   - Crash recovery: keep last unsaved buffer snapshot in `%LOCALAPPDATA%\Bloodnote\recovery\`, clear on successful save.
2. Tests:
   - `TempDir` / `MemFs` tests for every CRUD operation and ignored path.
   - `pkg/verify` property test for **atomic save invariant** (interrupt at any write step → old or new bytes only).
   - `pkg/verify` model check on the file-event state machine (interleaved create/modify/rename/delete → index matches live file set).

**Done when:** a real 2,000-note folder opens, external file changes appear in `NoteRecord` set within 100 ms, and all invariants pass.

---

## M2 — Search index, wikilinks, backlinks, tasks (Days 5–7)

**Goal:** the data brain that makes the app feel instant.

1. `index/` module:
   - `bsqlite` FTS5 table keyed by normalized vault-relative path; incremental upsert/delete on M1 events; full rebuild command (`bloodnote.com reindex`).
   - `search(query)` returning `SearchHit` with snippet + byte offset; `tag:#foo`, quoted phrases; filename prioritization.
2. `md/` module:
   - Install `blood-wikilink v0.1.0` (`caps: []`), build `LinkIndex` from `parse_links` byte offsets.
   - Obsidian Tier-1 short-path resolution (exact → suffix → filename, homonym disambiguation).
   - `backlinks(path)` with context line; `rename_rewrite(old, new)` that applies edits in **reverse byte-offset order** and re-verifies all offsets.
   - `headings` / `jump_offset` for `[[#Heading]]` and `^block-id`.
   - Frontmatter parsing (`blood-frontmatter` or own minimal YAML key/value) + `TaskRecord` extraction supporting `- [ ]`, `- [x]`, `📅 YYYY-MM-DD`, `✅ YYYY-MM-DD`.
3. Tests:
   - Property tests: `parse_links` offsets are UTF-8 boundaries; reverse-order rewrite preserves surrounding bytes; Markdown round-trip.
   - Model check: renaming/moving a note leaves no dangling links; FTS index equals live note set after any event sequence.
   - Parity fixtures from `blood-wikilink` (CRLF, fences, escapes, aliases, Unicode).

**Done when:** <10 ms search on a generated 10,000-note vault; backlinks and rename-safe rewriting verified by tests.

---

## M3 — UI shell and navigation (Days 8–11)

**Goal:** clean working frame with no editor rendering yet (plain text area is fine).

1. `app/` + `ui/`:
   - `AppState { vaults, active_vault, tree, index, panes, theme, palette, selection, status }`, `Msg` enum.
   - `ui.app.run` with title/command bar, resizable sidebar, folder tree (`col_rev` memoized), backlinks pane, status bar.
   - Vault switcher dropdown: open existing folder via native folder picker, create new vault, recent vaults.
   - Quick switcher (`Ctrl+O`) and command palette (`Ctrl+P`) using SIMD fuzzy match over paths + command list.
   - Dark/light themes, split panes (`Ctrl+\`, max 2), `Ctrl+B` sidebar toggle.
   - Keyboard map from `UI_SPEC.md` wired through `v.key` / window input.
2. Tests: `ui.FakeShell`, `ui.Window.headless(.Dark)` draw tests; `std.perf.heap_allocs()` flat after warmup; palette latency budget.

**Done when:** a user can open/switch vaults, browse the tree, find and open any note via `Ctrl+O`, and navigate with the keyboard at <1 ms interaction latency.

---

## M4 — Live-preview Markdown editor (Days 12–16)

**Goal:** the core writing experience — clean, live, fast.

1. `v.editor` + `SharedDocument` for the buffer; undo/redo; caret/selection tracking.
2. Live-preview renderer with `pkg/md` + `v.canvas`: headings, bold/italic/strike, lists, nested lists, task checkboxes (click toggles `- [ ]` ↔ `- [x]` on disk), quotes, code blocks/fences, inline code, rules, basic GFM tables, standard links, inline local images (`image` package: PNG/JPEG/WebP/GIF/BMP).
3. `[[` autocomplete popover using `wikilink.unclosed_link` + fuzzy filename match; `Enter`/`Tab` insert; click `[[link]]` jumps to target (and `#heading` / `^block` via `jump_offset`).
4. Autosave: 35 ms debounce, atomic write, status bar save indicator, external-change conflict handling (reload if buffer clean; prompt/keep recovery copy if dirty).
5. Tests: caret↔source offset accuracy, checkbox toggle parity, autosave recovery, scroll frame budget on a 20,000-line note.

**Done when:** writing feels like Obsidian Live Preview; clicking any rendered element positions the caret correctly; no visible jank on a 20k-line file.

---

## M5 — Daily notes, quick capture, task views (Days 17–19)

**Goal:** the daily-use loop that makes it a habit.

1. Daily note `YYYY-MM-DD.md` in configured folder, auto-create on launch or `Ctrl+D`.
2. Quick capture `Ctrl+Shift+C` → append timestamped line to Inbox or daily note.
3. Task views `Inbox`, `Today`, `All` computed from `TaskIndex`, click to jump to source line, toggle done in place.
4. Templates folder scaffolding for new vaults; basic frontmatter display in note header.

**Done when:** a normal day's workflow (open → capture → search → edit → task → daily note) works without leaving keyboard.

---

## M6 — Headless CLI and sealed MCP (Days 20–22)

**Goal:** agent-native, private, mechanically verifiable.

1. `bloodnote.com` (console subsystem, same binary as `bloodnote.exe`, `hema` pattern):
   `vaults`, `files`, `search`, `read`, `edit` (hash/line-anchored single edit), `backlinks`, `daily`, `reindex`, `import` (stub for v1.1).
2. `vellum mcp` stdio MCP server: `vault_list`, `search`, `get`, `append`, `add_task`, `backlinks`. Off by default; explicit vault path argument.
3. Capability seal: no `.Net` in `package.blood` or any `Dep.caps`/`grants`; `scripts/check_seal.ps1` scans compiled `bloodnote.com` for network symbols and fails CI on any hit.
4. `AGENTS.md` + `skills/vellum/SKILL.md`.

**Done when:** `bloodnote.com` + `vellum mcp` work headlessly; seal check passes; an agent can search and add a note with zero network capability in the binary.

---

## M7 — Windows packaging and honest benchmarks (Days 23–25)

**Goal:** installable by a normal person; provably faster with published data.

1. NSIS per-user installer (`%LOCALAPPDATA%\Programs\Bloodnote`, no admin), PATH entry, Start Menu shortcut, "Open folder with Bloodnote" context menu.
2. **Code signing (required before public release):** apply to **SignPath Foundation (free for open-source)** once the repo is public; sign `bloodnote.exe`, `bloodnote.com` and `Bloodnote-<version>-setup.exe` from GitHub Actions, verify with `signtool verify /pa /v`, publish `SHA256SUMS.txt`. No paid certificate is required. Unsigned builds are labelled dev-only. See [`DISTRIBUTION.md`](DISTRIBUTION.md).
3. `docs/BENCHMARKS.md` harness: generate a reproducible 10,000-note vault + 5 MB/60,000-line note; measure Bloodnote, Obsidian, `solomd`, and `Lokus` on the **same Windows PC**, 3 medians, raw JSON saved.
4. Publish the table **including every loss** and methodology caveats (like `hema` and `Napkin Canvas` did).
5. README, 30-second demo video, `LICENSE` (MIT), `THIRD-PARTY-NOTICES.md`.

**Done when:** fresh Windows user profile installs Bloodnote without admin and opens an existing Obsidian vault; benchmark table is real, reproducible and honest.

---

## M8 — v1.0 Release (Day 26)

1. GitHub Release with the **code-signed** `.exe` installer + `SHA256SUMS.txt` (signed only after M7 signing is wired; otherwise mark as unsigned dev snapshot).
2. PR to `neiii/awesome-blood` (`projects.json`) and `slimhk45/awesome-obsidian-alternatives`.
3. Show HN + X post with the benchmark table and the "open your Obsidian vault, no Electron, no WebView2, 40 MB RAM" story.
4. Triage issues → feed v1.1 (`ROADMAP.md`: graph view, importer, WYSIWYG tables).

---

## Definition of Done (every milestone)

- [ ] `blood check && blood test && blood lint` pass
- [ ] New invariants property-tested or model-checked
- [ ] No `.Net` capability introduced in CLI/MCP
- [ ] Benchmarks updated if a hot path changed
- [ ] `docs/` updated if scope or architecture changed
- [ ] Commit with Conventional Commit message
