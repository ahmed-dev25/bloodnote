# Build Status

Last updated: 2026-12-26

## Milestones

| Milestone | Status | Notes |
|---|---|---|
| **M0** Toolchain, skeleton | ✅ done | Blood 0.0.23 (Win + Linux), LLVM 20.1.8, VS Build Tools 2022 + Windows SDK 10.0.26100, NSIS 3. `blood check`, `blood test`, `blood build`, `scripts/build.ps1`, `scripts/package.ps1` work on Windows. |
| **M1** Vault core + file CRUD | ✅ done | `vault_state.blood` + `vault_fs.blood` (scan, atomic write, rename with link rewrite, delete, index, daily key, `create_vault`, `unique_note_key`, `note_path`), MemFs tests. |
| **M2** Search / links / tasks | ✅ done | `blood-wikilink` integration, backlinks, rename-safe rewriting, Obsidian Tasks dates, FTS5 store (FTS table is the single store), query parser / fuzzy / snippets, property tests. `LinkIndex.build` resolves via `std.Map` lookup tables (exact + file-name), `sync_index` runs in one transaction. |
| **M3** UI shell | ✅ done (resizable sidebar not implemented) | Real-vault sidebar, note pane, backlinks pane, status bar, dark/light, shortcuts. Command palette (`Ctrl+P`): live search, vault path, Open vault, **New vault** / **New vault here**, persisted recents (`%LOCALAPPDATA%\Vellum\recent.txt`), in-app **folder browser** (`picker.blood`). Recovery banner, **Tasks overlay** (`Ctrl+T`), **quick capture** (`Ctrl+Shift+C` → appends to `Inbox`), **+ New note**. Resizable sidebar and a separate `Ctrl+O` switcher are not implemented (palette search covers switching). |
| **M4** Live-preview Markdown editor | 🟡 real multiline `v.editor` over `ui.SharedDocument` live in the window; nearly all editor features wired — mouse click-to-caret remains | GUI driven by a `ui.Scene` loop; note body is `v.editor_in` bound to `EditorDoc`. Keys decoded from host events (`editor_key` + `edit_keys.blood`): typing, Enter, Space, Backspace/Delete, arrows/Home/End, Shift-selection, `Ctrl+A/C/X/V/Z/Y`; **grapheme/word stepping delegates to `ui.edit_step` (UAX#29)**, line edges are per source line. **IME**: `EV_COMMIT` composed text (`COMMIT_COMPOSED`) is inserted via `ui.field_ime_text` (preedit underline rendering by the OS IME only). **`[[` popup**: suggestions ranked by `link_suggestions`; **Enter/Tab accept the top suggestion**, clicking a suggestion completes it. **Autosave** 600 ms + `Ctrl+S` + save-before-switch; **crash recovery** snapshot (`recovery.txt`) with Recover/Dismiss banner. **Preview pane** (`Ctrl+E`, `preview.blood`): headings, lists, tasks (click a task line to toggle `- [ ]` ⇄ `- [x]` on disk), quotes, code fences, rules, **GFM table rows**, **image embeds** (`![[pic.png]]`, `![alt](url)` shown as `[image] name`), inline flattening. **External changes**: fast **150 ms stat probe** of the open note + 3 s full vault rescan; clean buffers reload, dirty buffers are kept with a status note; Reload note button. Verified end-to-end on Windows with posted window messages (typing, Enter, Backspace, autosave, Enter-accepting a `[[` suggestion, clean exit). **Not done:** mouse click-to-caret inside the editor (the `ui` engine only hit-tests single-line fields; keyboard caret only), IME preedit composition display, in-editor inline WYSIWYG styling (bold stays literal in the buffer; preview flattens it), rendering actual image pixels (no `image` package in the project), table editing. |
| **M5** Daily notes / tasks views | ✅ core wired | `Ctrl+D` opens a `Daily/…` note or **creates today's** `Daily/YYYY-MM-DD.md` (`dates.blood`: pure civil-date conversion + `today_string()`/`today_daily_key()`). **Tasks overlay** (`Ctrl+T`) lists open tasks from all notes, click to jump to the source note. **Quick capture** (`Ctrl+Shift+C`) appends to `Inbox` (`append_capture`) and refreshes an open Inbox buffer. Task checkboxes toggle from the preview pane. No separate Inbox/Today filter tabs (the overlay shows all open tasks). |
| **M6** Headless CLI + sealed MCP | ✅ done | `vellum.com`: `files`, `search`, `read`, `append`, `backlinks`, `tasks`, `daily`, `index`, `mcp`; `vellum mcp <vault>`: initialize, tools/list, vault_list, search, get, append, add_task, backlinks. `check_seal.ps1` passes (no `.Net`, no network symbols). |
| **M7** NSIS packaging + benchmarks | 🟡 installer + harness + real Vellum numbers done; comparator apps not measured | `packaging/vellum.nsi`, `scripts/package.ps1`, CI/release workflows (Windows + Linux Docker; SignPath wired for later). `scripts/bench.ps1` measured the CLI three times across optimizations (backlinks 28.5 s → 4.9 s → **1.52 s**; search 81.4 s → 7.1 s → **2.46 s**; tasks → **1.49 s**). GUI measured: start-to-window **690 ms** (demo) / **1,682 ms** (10k notes), RAM **63.3 / 69.8 MB**. **Verified locally:** `dist\Vellum-0.1.0-setup.exe` (2.74 MB) silently installed to a temp dir; the **installed GUI** launched, typed `INSTALLED-OK ` into a note via posted messages and autosaved it; silent uninstall removed everything and restored HKCU PATH byte-for-byte. **Not done:** comparator apps (Obsidian/solomd/Lokus) not installed/measured; installer not tried on a separate clean Windows profile; SignPath signing not active. |
| **M8** v1.0 release | 🟡 workflow ready; GitHub steps left to the maintainer | `release.yml` publishes a GitHub Release (unsigned pre-release until SignPath is configured). Deferred: public repo/remote, GitHub Release, SignPath, awesome-list PRs, launch post. |

## Tests

```powershell
blood check
blood test                                 # native Windows (VM + native host tests)
pwsh -File scripts/test-docker.ps1         # full native suite in Linux Docker
pwsh -File scripts/build.ps1               # check + test + lint (advisory) + build both binaries + seal check
```

- Latest run: **125 / 125 passed** natively on Windows and in the Linux Docker suite (`blood check` clean).
- Native tests cover: vault FS (+ `create_vault`, `unique_note_key`), FTS5 store, GUI state, `EditorDoc` over `ui.SharedDocument`, editor key handling (typing, Enter/Tab suggestion accept, Backspace, Shift-select, undo, IME commit path), autosave/recovery/external-reload flows, fast stat probe, daily-note auto-create, quick capture, tasks overlay, folder picker, preview renderer (incl. tables/images), CLI dispatch, MCP JSON-RPC.
- Property tests (`pkg/verify`): path normalisation, Obsidian short-path resolution, frontmatter, tasks, wikilink index/backlink/rename rewriting, vault state rename invariants, link-completion round-trip, autosave debounce timing, UAX#29 cluster walk reversibility, Markdown preview bounds.

## Known gaps / follow-ups

1. **Editor**: mouse click-to-caret is not implemented (the `ui` engine hit-tests only single-line fields, so the multiline editor moves the caret by keyboard only); IME preedit text is not drawn inside the editor; no in-editor WYSIWYG styling (preview flattens bold/strike/code; tables/images are shown as text rows rather than laid-out tables or decoded pixels).
2. **Tasks/daily**: the tasks overlay lists all open tasks (no Inbox/Today/All tabs); daily notes are created under `Daily/` (not configurable in a UI yet).
3. **Performance**: GUI start-to-window is 690 ms (demo) / 1.68 s (10k notes) because startup loads all notes synchronously; RAM 63–70 MB is above the 35–60 MB target; CLI `backlinks`/`tasks`/`search` still rebuild per-process (1.5–2.5 s on 10k notes); interactive in-app timings (keystroke→frame, scroll) are not measured yet.
4. **Comparators** (Obsidian, solomd, Lokus) are not measured; no frame-time instrumentation yet.
5. **Deferred to maintainer**: SignPath Foundation signing, public GitHub repo/remote, GitHub Release, awesome-list PRs, launch post; installer not tried on a separate clean Windows profile.
6. `bsqlite` FTS5 quirk: `UNINDEXED` columns are unsupported; FTS table stores key/title/body.

## Recent commits

- `feat(gui): real multiline v.editor over ui.SharedDocument in the native window (typing, selection, undo/redo, autosave, recovery), preview pane with clickable tasks, [[ completion popup, new note/vault, external reload; CLI 10k-note perf fixes`
- `feat(editor): SharedDocument-backed multiline EditorDoc, folder picker model, autosave debounce state machine + tests`
- `feat(release): NSIS per-user installer, package script, CI/release workflows with SignPath, benchmark harness + measured results, docs`
