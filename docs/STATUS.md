# Build Status

Last updated: 2026-12-26

## Milestones

| Milestone | Status | Notes |
|---|---|---|
| **M0** Toolchain, skeleton | ✅ done | Blood 0.0.23 (Win + Linux), LLVM 20.1.8, VS Build Tools 2022 + Windows SDK 10.0.26100, NSIS 3. `blood check`, `blood test`, `blood build`, `scripts/build.ps1`, `scripts/package.ps1` work on Windows. |
| **M1** Vault core + file CRUD | ✅ done | `vault_state.blood` + `vault_fs.blood` (scan, atomic write, rename with link rewrite, delete, index, daily key, `create_vault`, `unique_note_key`, `note_path`), MemFs tests. |
| **M2** Search / links / tasks | ✅ done | `blood-wikilink` integration, backlinks, rename-safe rewriting, Obsidian Tasks dates, FTS5 store, query parser / fuzzy / snippets, property tests. `LinkIndex.build` resolves via `std.Map` lookup tables; `sync_index` in one transaction. |
| **M3** UI shell | ✅ done (no resizable splitter, no native OS folder dialog) | Sidebar groups notes by top-level folder with **collapsible headers** and scrolls (`ui_lists.blood`), capped at 300 rendered rows. Command palette (`Ctrl+P`) is **focus-aware**: search field focused, `Up`/`Down` move the highlighted hit, `Enter` opens, `Esc` closes; snippet hits; command row; vault path, Open vault, New vault / New vault here, recents, in-app folder browser. **Back/forward history** (`Ctrl+[`/`Ctrl+]`, bar buttons). Status bar with cursor line/column and word count. Recovery banner, Tasks overlay (`Ctrl+T`), quick capture (`Ctrl+Shift+C`), + New note (in the open note's folder), **Rename** (rewrites `[[links]]`) and two-step **Delete**. |
| **M4** Live-preview Markdown editor | 🟡 real multiline `v.editor` over `ui.SharedDocument`; mouse click-to-caret still open | `ui.Scene` loop; `v.editor_in` bound to `EditorDoc`. Typing, Enter, Space, Backspace/Delete, arrows/Home/End, Shift-selection, `Ctrl+A/C/X/V/Z/Y`; grapheme/word stepping via `ui.edit_step` (UAX#29); per-line Home/End; IME commit text inserted. `[[` popup: ranked suggestions, **Up/Down pick, Esc dismiss, Enter/Tab accept**. Autosave 600 ms, `Ctrl+S`, save-before-switch, crash recovery snapshot + Recover/Dismiss. Preview pane (`Ctrl+E`): headings, lists, clickable task checkboxes, quotes, code, rules, table rows, image labels, inline flattening, **outgoing links list**; scrollable. Backlinks pane: **context line per linking note**, clickable, scrollable; cached link index built on demand (only while preview/backlinks are open). 150 ms stat probe + 3 s rescan for external changes. Verified end-to-end on Windows with posted window messages. |
| **M5** Daily notes / tasks views | ✅ core wired | `Ctrl+D` opens a `Daily/…` note or creates today's `Daily/YYYY-MM-DD.md` (`dates.blood`). Tasks overlay (`Ctrl+T`, cached list while open) lists open tasks, click to jump. Quick capture (`Ctrl+Shift+C`) appends to `Inbox`. Task checkboxes toggle in the preview. No Inbox/Today/All filter tabs. |
| **M6** Headless CLI + sealed MCP | ✅ done | `vellum.com`: `files`, `search`, `read`, `append`, **`edit`** (line-anchored with expected-text guard, `line_edit.blood`), **`rename`** (link rewrite), **`delete`**, `backlinks`, `tasks`, `daily`, `index`, `mcp`. MCP: initialize, tools/list, vault_list, search, get, append, add_task, backlinks. `check_seal.ps1` passes. `skills/vellum/SKILL.md` added. |
| **M7** NSIS packaging + benchmarks | 🟡 installer + harness + real Vellum numbers; comparator apps not measured | `packaging/vellum.nsi`, `scripts/package.ps1`, CI/release workflows. CLI benchmarks (three optimization rounds): backlinks 28.5 s → 1.5–2.1 s; search 81.4 s → 2.5 s. GUI: start-to-window ≈0.9 s (demo) / ≈1.2 s (10k notes, down from 1.68 s via `load_state_fast` + `pump_loading`), RAM ≈62.5 / 72.5 MB. Installer `dist\Vellum-0.1.0-setup.exe` (2.75 MB) built; installed-GUI typing/autosave verified; silent uninstall restores PATH exactly. Not done: comparator apps (Obsidian/solomd/Lokus) not installed; installer not tried on a separate clean profile; SignPath signing inactive. |
| **M8** v1.0 release | 🟡 workflow ready; GitHub steps left to the maintainer | Deferred: public repo/remote, GitHub Release, SignPath, awesome-list PRs, launch post. |

## Tests

```powershell
blood check
blood test                                 # native Windows (VM + native host tests)
pwsh -File scripts/test-docker.ps1         # full native suite in Linux Docker
pwsh -File scripts/build.ps1               # check + test + lint (advisory) + build both binaries + seal check
```

- Latest run: **138 / 138 passed** natively on Windows and in the Linux Docker suite (`blood check` clean).
- Native tests cover: vault FS, FTS5 store, GUI state, `EditorDoc` over `ui.SharedDocument`, editor key handling (typing, Enter/Tab suggestion accept, Up/Down/Esc popup, Backspace, Shift-select, undo, IME commit), autosave/recovery/external-reload flows, fast stat probe, daily-note auto-create, quick capture, tasks overlay, folder picker, rename/delete with link rewrite, history navigation, palette hit selection, sidebar folder grouping, search snippets, backlink contexts, outgoing links, line/col + word stats, fast loader + on-demand note load, preview renderer (incl. tables/images), CLI (`edit`/`rename`/`delete`/…), MCP JSON-RPC.
- Property tests (`pkg/verify`): path normalisation, short-path resolution, frontmatter, tasks, wikilink rewriting, vault rename invariants, link-completion round-trip, autosave timing, UAX#29 cluster walk reversibility, Markdown preview bounds.

## Known gaps / follow-ups

1. **Editor**: mouse click-to-caret inside the multiline editor (the `ui` engine hit-tests single-line fields only; keyboard caret only); IME preedit text not drawn inside the editor; no in-editor WYSIWYG styling (preview flattens bold/strike/code); tables/images render as text rows/labels, not laid-out tables or decoded pixels; no drag-select.
2. **Shell**: no resizable splitter or two independent editor panes; no native OS folder dialog (in-app folder browser with drive-less path entry); no real filesystem watcher (150 ms stat probe of the open note + 3 s full rescan) and no diff/conflict dialog; settings (theme, sidebar, daily folder) are not persisted — only recents and the recovery buffer are.
3. **Tasks/daily**: tasks overlay lists all open tasks (no Inbox/Today/All tabs or sort); daily notes always go to `Daily/`.
4. **Performance**: start-to-window ≈0.9 s (demo) / ≈1.2 s (10k notes) vs <150 ms target (first frame still lays out the visible sidebar); RAM ≈62.5 / 72.5 MB vs 35–60 MB target; CLI `backlinks`/`tasks`/`search` still rebuild per fresh process (1.5–2.5 s on 10k notes); in-app interactive timings (keystroke→frame, scroll frame) are not measured.
5. **Comparators** (Obsidian, solomd, Lokus) are not measured; no frame-time instrumentation.
6. **Lint**: `blood lint` reports advisory warnings (`unwired_export`, `clone_in_loop`, …); `-StrictLint` is not enabled yet.
7. **Deferred to maintainer**: SignPath Foundation signing, public GitHub repo/remote, GitHub Release, awesome-list PRs, launch post; installer not tried on a separate clean Windows profile; MCP server could gain `tasks`/`daily`/`edit` tools.
8. `bsqlite` FTS5 quirk: `UNINDEXED` columns are unsupported; the FTS table stores key/title/body.

## Recent commits

- `feat: tasks overlay + quick capture, daily-note auto-create, Enter/Tab link accept, IME commit, UAX#29 stepping, preview tables/images, 150ms stat watcher, CLI lookup-map perf, measured GUI numbers`
- `feat(gui): real multiline v.editor over ui.SharedDocument in the native window (typing, selection, undo/redo, autosave, recovery), preview pane with clickable tasks, [[ completion popup, new note/vault, external reload; CLI 10k-note perf fixes`
- `feat(editor): SharedDocument-backed multiline EditorDoc, folder picker model, autosave debounce state machine + tests`
