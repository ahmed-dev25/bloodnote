# Build Status

Last updated: 2026-12-26

## Milestones

| Milestone | Status | Notes |
|---|---|---|
| **M0** Toolchain, skeleton | ✅ done | Blood 0.0.23 (Win + Linux), LLVM 20.1.8, VS Build Tools 2022 + Windows SDK 10.0.26100, NSIS 3. `blood check`, `blood test`, `blood build`, `scripts/build.ps1`, `scripts/package.ps1` work on Windows. |
| **M1** Vault core + file CRUD | ✅ done | `vault_state.blood` + `vault_fs.blood` (scan, atomic write, rename with link rewrite, delete, index, daily key, `create_vault`, `unique_note_key`, `note_path`), MemFs tests. |
| **M2** Search / links / tasks | ✅ done | `blood-wikilink` integration, backlinks, rename-safe rewriting, Obsidian Tasks emoji dates **plus ASCII `?? date` / `? date` markers** (`tasks.blood`), FTS5 store, query parser / fuzzy / snippets, property tests. `LinkIndex.build` resolves via `std.Map` lookup tables; `sync_index` in one transaction. |
| **M3** UI shell | ✅ done (no resizable splitter drag, no native OS folder dialog) | Grouped collapsible sidebar (scrolls, capped at 300 rows) with adjustable width (`Sidebar −/+` in the palette, 160–420 pt). Palette is focus-aware: search field focused, snippets, Up/Down/Enter/Esc, command row incl. sidebar width. Back/forward history. Status bar with line/column + word count. **Settings persist** to `%LOCALAPPDATA%\Vellum\state.json` (theme, sidebar on/off + width, preview/backlinks panes, collapsed folders; `settings.blood`). Folder browser includes a **Drives** row (`picker_roots`). Recovery banner, Tasks overlay, quick capture, New note (current folder), Rename (rewrites `[[links]]`), two-step Delete. |
| **M4** Live-preview Markdown editor | 🟡 real multiline `v.editor` over `ui.SharedDocument`; mouse click-to-caret still open | `ui.Scene` loop; `v.editor_in` bound to `EditorDoc`. Typing, Enter, Space, Backspace/Delete, arrows/Home/End, Shift-selection, `Ctrl+A/C/X/V/Z/Y`; UAX#29 grapheme/word stepping via `ui.edit_step`; per-line Home/End; IME commit text inserted. `[[` popup: ranked suggestions, Up/Down pick, Esc dismiss, Enter/Tab accept. Autosave 600 ms, `Ctrl+S`, save-before-switch, crash recovery. Preview pane: headings, lists, clickable task checkboxes, quotes, code, rules, table rows, image labels, outgoing links; scrollable. Backlinks pane: context line per linking note, clickable, scrollable. **External changes**: 150 ms stat probe of the open note, **250 ms folder-stamp watch** across all note folders (`dir_watch.blood`, catches adds/removes/renames anywhere), 3 s full rescan. Cached link index/task list built on demand. |
| **M5** Daily notes / tasks views | ✅ core wired | `Ctrl+D` opens a `Daily/…` note or creates today's `Daily/YYYY-MM-DD.md`. Tasks overlay (`Ctrl+T`) lists open tasks, click to jump. Quick capture (`Ctrl+Shift+C`) appends to `Inbox`. Preview task checkboxes toggle on disk. Task parser accepts both emoji and ASCII due/done dates. No Inbox/Today/All filter tabs. |
| **M6** Headless CLI + sealed MCP | ✅ done | `vellum.com`: `files`, `search`, `read`, `append`, `edit` (line-anchored + expected-text guard), `rename`, `delete`, `backlinks`, `tasks`, `daily`, `index`, `mcp`. MCP tools: `vault_list`, `search`, `get`, `append`, `add_task`, `backlinks`, **`list_tasks`**, **`daily_note`**. `check_seal.ps1` passes. `skills/vellum/SKILL.md`. |
| **M7** NSIS packaging + benchmarks | 🟡 installer + harness + real Vellum numbers (CLI, startup/RAM, in-app frames); comparator apps not measured | CLI benchmarks (three optimization rounds): backlinks 28.5 s → 1.5–2.1 s; search 81.4 s → 2.5 s. GUI: start-to-window ≈0.92 s (demo) / ≈1.16 s (10k notes); RAM ≈62.5 / 70.4 MB. **In-app frame bench** (`blood build vellum.bench.main -o dist\bench.exe`, headless CPU): full frame (sidebar + 20k-line editor + preview + backlinks) **8.2 ms**, palette-filter frame **8.1 ms**, typing/edit frame on the 20k-line note **48 ms** — real misses vs the <1 ms target, recorded in `docs/BENCHMARKS.md`. Installer `dist\Vellum-0.1.0-setup.exe` (2.76 MB) built; installed-GUI typing/autosave verified again; silent uninstall restores PATH. Not done: comparator apps (Obsidian/solomd/Lokus) not installed; installer not tried on a separate clean profile; SignPath signing inactive. |
| **M8** v1.0 release | 🟡 workflow ready; GitHub steps left to the maintainer | Deferred: public repo/remote, GitHub Release, SignPath, awesome-list PRs, launch post. |

## Tests

```powershell
blood check
blood test                                 # native Windows (VM + native host tests)
pwsh -File scripts/test-docker.ps1         # full native suite in Linux Docker
pwsh -File scripts/build.ps1               # check + test + lint (advisory) + build both binaries + seal check
```

- Latest run: **150 / 150 passed** natively on Windows and in the Linux Docker suite (`blood check` clean).
- Coverage includes: vault FS, FTS5 store, GUI state, `EditorDoc` over `ui.SharedDocument`, editor keys (typing, Enter/Tab accept, Up/Down/Esc popup, Backspace, Shift-select, undo, IME commit), autosave/recovery/external-reload, stat probe + folder-stamp watch, settings persistence (`settings_tests.blood`), sidebar width, picker drives, daily auto-create, quick capture, tasks overlay, rename/delete with link rewrite, history, palette hit navigation, sidebar grouping, search snippets, backlink contexts, outgoing links, stats, fast loader + on-demand load, preview renderer (tables/images), ASCII + emoji task markers, CLI (`edit`/`rename`/`delete`/…), MCP (`list_tasks`, `daily_note`, …).
- Property tests (`pkg/verify`): normalisation, short-path resolution, frontmatter, tasks, wikilink rewriting, vault rename invariants, link-completion round-trip, autosave timing, UAX#29 cluster walk, Markdown preview bounds.

## Known gaps / follow-ups

1. **Editor**: mouse click-to-caret / drag-select inside the multiline editor (the `ui` engine hit-tests single-line fields only; keyboard caret only); IME preedit text not drawn inside the editor; no in-editor WYSIWYG styling (preview flattens bold/strike/code); tables/images render as text rows/labels, not laid-out tables or decoded pixels.
2. **Frame performance**: typing in a 20,000-line note costs ~48 ms per edit frame (full re-layout of the 2.1 MB editor text) and a full frame is ~8 ms headless — far above the <1 ms budget; needs editor text virtualization/visible-range layout (or upstream ui support).
3. **Shell**: no drag-resizable splitter (width via palette buttons, persisted) and no two independent editor panes; no native OS folder dialog (in-app browser with drive roots); external structural changes use folder-stamp polling (250 ms) rather than an OS watcher; no diff/conflict dialog on external edits.
4. **Tasks/daily**: tasks overlay lists all open tasks (no Inbox/Today/All tabs or sort); daily notes always go to `Daily/`.
5. **Startup/RAM**: ~0.9 s (demo) / ~1.2 s (10k notes) start-to-window vs <150 ms target; RAM 62–70 MB vs 35–60 MB target (all note texts stay in memory).
6. **Comparators** (Obsidian, solomd, Lokus) are not measured; interactive native-GPU frame timings (incl. scroll frame on a 60k-line note) are not measured (only the headless CPU step path).
7. **Lint**: ~600 advisory findings (`unwired_export`, `clone_in_loop`, …); `-StrictLint` is not enabled.
8. **Deferred to maintainer**: SignPath Foundation signing, public GitHub repo/remote, GitHub Release, awesome-list PRs, launch post; installer not tried on a separate clean Windows profile.
9. `bsqlite` FTS5 quirk: `UNINDEXED` columns are unsupported; the FTS table stores key/title/body.

## Recent commits

- `feat(gui): rename/delete with link rewrite, folder sidebar, history, palette keyboard nav + snippets, popup pick/dismiss, backlink contexts + outgoing links, scroll panes, stats, fast background vault loading; CLI edit/rename/delete; skills/vellum/SKILL.md`
- `feat: tasks overlay + quick capture, daily-note auto-create, Enter/Tab link accept, IME commit, UAX#29 stepping, preview tables/images, 150ms stat watcher, CLI lookup-map perf, measured GUI numbers`
- `feat(gui): real multiline v.editor over ui.SharedDocument in the native window …`
