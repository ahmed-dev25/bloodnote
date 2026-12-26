# Build Status

Last updated: 2026-12-26

## Milestones

| Milestone | Status | Notes |
|---|---|---|
| **M0** Toolchain, skeleton | ✅ done | Blood 0.0.23 (Win + Linux), LLVM 20.1.8, VS Build Tools 2022 + Windows SDK 10.0.26100, NSIS 3. `blood check`, `blood test`, `blood build` work on Windows; Smart App Control is Off on the dev laptop. |
| **M1** Vault core + file CRUD | ✅ done | `vault_state.blood` (in-memory semantics) + `vault_fs.blood` (scan, atomic write, rename with link rewrite, delete, index, daily key, `create_vault`, `unique_note_key`), MemFs tests. |
| **M2** Search / links / tasks | ✅ done | `blood-wikilink` integration, backlinks, rename-safe rewriting, Obsidian Tasks dates, FTS5 index store (`index_store.blood`), query parser / fuzzy / snippets, property tests. `LinkIndex.build` now resolves against precomputed lowercase keys (no longer quadratic); FTS rebuilds run in one transaction. |
| **M3** UI shell | ✅ done (resizable sidebar not implemented) | Real-vault sidebar, note pane, backlinks pane, status bar, dark/light, shortcuts. Command palette (`Ctrl+P`) with live search, vault path + **Open vault**, persisted recents (`%LOCALAPPDATA%\Vellum\recent.txt`), in-app **folder browser** (`picker.blood`) with **New vault here**, **New vault**. Recovery banner in the status bar. Resizable sidebar and a separate `Ctrl+O` switcher are not implemented (palette search covers switching). |
| **M4** Live-preview Markdown editor | 🟡 real multiline `v.editor` over `ui.SharedDocument` is now live in the window; preview pane + `[[` popup wired; a few editor niceties remain (see gaps) | The GUI is driven by a `ui.Scene` loop (`app.blood: main`) instead of `ui.app.run`, so the note body is a real `v.editor_in` bound to `EditorDoc` (`editor_doc.blood`, `ui.SharedDocument` + single-writer `Scene.edit_document`, read-only mirror for persistence, undo/redo). Typing, Enter, Space, Backspace/Delete (grapheme/word/line), arrows/Home/End with Shift selection, Ctrl+A/C/X/V/Z/Y are decoded from host events (`edit_keys.blood` pure caret arithmetic, `editor_key` in `app.blood`) and applied to the shared document; window keystrokes were verified end-to-end on Windows (posted WM_CHAR/WM_KEYDOWN typed `AB⏎CD⌫E` → saved `AB\nCEstart`). **Autosave**: `autosave.blood` debounce + 600 ms tick in `sync_turn`, atomic `write_note`, Ctrl+S flush, save-before-switch. **Crash recovery**: dirty buffer snapshotted to `%LOCALAPPDATA%\Vellum\recovery.txt`, offered with Recover/Dismiss on next launch, removed on save. **Preview** (`Ctrl+E`, `preview.blood`): headings, lists, tasks (click a task line to toggle it in the buffer and on disk), quotes, code fences, rules; inline wikilinks/links/bold/strike flattened. **`[[` popup**: suggestions ranked by `link_suggestions`, click a suggestion to complete via `EditorDoc.complete_link`. **External changes**: 3 s rescan; clean buffer reloads from disk, dirty buffer is kept with a status note; Reload note button. Not done: mouse click-to-caret inside the editor (keyboard caret only), IME composition for the multiline editor, combining-grapheme/UAX#29 stepping (codepoint stepping), in-editor inline WYSIWYG styling / tables / images, Tab-to-complete in the popup (click only). |
| **M5** Daily notes / tasks views | 🟡 daily jump + task toggling wired; no dedicated Tasks/Inbox view | `Ctrl+D` selects an existing `Daily/…` note (auto-create in the GUI is not wired; the CLI `daily <vault> <date>` creates one). Open tasks render as clickable checkboxes in the preview and toggle on disk; `all_open_tasks`/`today_tasks`/`inbox_tasks`/`capture_line` exist and are tested, but there is no separate Tasks/Inbox screen or quick-capture UI yet. |
| **M6** Headless CLI + sealed MCP | ✅ done | `vellum.com`: `files`, `search`, `read`, `append`, `backlinks`, `tasks`, `daily`, `index`, `mcp`. `vellum mcp <vault>`: initialize, tools/list, vault_list, search, get, append, add_task, backlinks. `check_seal.ps1` passes (no `.Net`, no network symbols). |
| **M7** NSIS packaging + benchmarks | 🟡 installer + harness + first real numbers done; comparators not measured | `packaging/vellum.nsi` (per-user, Start Menu, HKCU PATH, folder context menu, uninstaller), `scripts/package.ps1` (build → optional signtool → makensis → `dist\SHA256SUMS.txt`), `.github/workflows/ci.yml` (Windows + Linux Docker) and `release.yml` (tag → build → SignPath when configured → GitHub Release, else unsigned pre-release). `scripts/bench.ps1` measures the CLI on 10k notes + a 60,000-line note; raw JSON in `bench/results/`, table and caveats in `docs/BENCHMARKS.md`. **Verified locally:** `scripts/package.ps1` built `dist\Vellum-0.1.0-setup.exe` (2.72 MB); silent install to a temp dir created the binaries, uninstall key, Start Menu folder, HKCU folder context menu and PATH entry (installed `vellum.com files` listed the 7 demo notes); silent uninstall removed everything and restored HKCU PATH byte-for-byte. **Not done:** comparators (Obsidian/solomd/Lokus) not measured; installer not tried on a clean Windows profile; SignPath signing not active (repo not public yet). |
| **M8** v1.0 release | 🟡 workflow ready; GitHub steps left to the maintainer | `release.yml` builds, checksums and publishes a GitHub Release (unsigned pre-release until SignPath is configured). Repo has no remote / is not public yet; `awesome-blood` / `awesome-obsidian-alternatives` PRs and launch post not done (deliberately deferred: GitHub + signing). |

## Tests

```powershell
blood check
blood test                                 # native Windows (VM + native host tests)
pwsh -File scripts/test-docker.ps1         # full native suite in Linux Docker
pwsh -File scripts/build.ps1               # check + test + lint (advisory) + build both binaries + seal check
```

- Latest run: **115 / 115 passed** natively on Windows and in the Linux Docker suite (`blood check` clean).
- Native tests cover: filesystem vault ops (+ `create_vault`, `unique_note_key`), SQLite FTS5 store, real-vault GUI state, `EditorDoc` over `ui.SharedDocument` (`v.editor` render, insert/replace, undo/redo, `[[` completion), editor key handling in the GUI (typing, Enter, Backspace, Shift-select, undo), autosave/recovery/external-reload flows on MemFs, folder picker navigation, preview renderer, CLI dispatch, MCP JSON-RPC.
- Property tests (`pkg/verify`): path normalisation, Obsidian short-path resolution, frontmatter, tasks, wikilink index/backlink/rename rewriting, vault state rename invariants, link-completion round-trip, autosave debounce timing, caret stepping, Markdown preview bounds.

## Known gaps / follow-ups

1. **Editor niceties**: click-to-caret inside the multiline editor, IME composition for the editor, UAX#29 grapheme/word boundaries, in-editor WYSIWYG styling (`**bold**` stays literal in the buffer; the preview pane shows it flattened), GFM tables and local images, Tab/Enter to accept the `[[` suggestion (click works).
2. **Daily notes / tasks UI**: GUI `Ctrl+D` only opens an existing `Daily/` note; there is no dedicated Tasks/Inbox view or quick-capture screen yet (CLI + pure functions exist).
3. **External changes** are picked up by a 3 s full rescan (clean buffers reload; dirty buffers are kept), not a ~100 ms filesystem watcher.
4. **CLI performance on 10k notes**: `backlinks` 4.9 s, `tasks` 2.8 s, `search` 7.1 s per fresh process (improved ~6–11× from 28.5 s / 81.4 s; still slow, honestly recorded in `docs/BENCHMARKS.md`).
5. **Comparators (Obsidian, solomd, Lokus)** are not measured; interactive latency/RAM/frame-time numbers for the GUI are not yet measured either.
6. **Packaging/signing**: installer built and silently installed/uninstalled on the dev laptop, not on a clean Windows profile or via GitHub Actions; SignPath Foundation signing, public repo, GitHub Release, awesome-list PRs and launch post remain for the maintainer.
7. `bsqlite` FTS5 quirk: `UNINDEXED` columns are unsupported; key is indexed with title/body.

## Recent commits

- `feat(editor): SharedDocument-backed multiline EditorDoc, folder picker model, autosave debounce state machine + tests`
- `feat(release): NSIS per-user installer, package script, CI/release workflows with SignPath, benchmark harness + measured results, docs`
- `feat(ui): persist recent vaults (%LOCALAPPDATA%/Vellum/recent.txt) across sessions`
- `feat(ui): editable line fields, autosave debounce, in-app open vault + recent paths`
- `feat(ui): in-app search field in command palette with live results`
