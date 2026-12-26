# Build Status

Last updated: 2026-12-27

## Milestones

| Milestone | Status | Notes |
|---|---|---|
| **M0** Toolchain, skeleton | ✅ done | Blood 0.0.23 (Win + Linux), LLVM 20.1.8, VS Build Tools 2022 + Windows SDK 10.0.26100, NSIS 3. `blood check`, `blood test`, `blood build`, `scripts/build.ps1`, `scripts/package.ps1`, `scripts/bench.ps1`, `scripts/bench-obsidian.ps1` work on Windows. |
| **M1** Vault core + file CRUD | ✅ done | `vault_state.blood` + `vault_fs.blood` (scan, atomic write, rename with link rewrite, delete, index, daily key, `create_vault`, `unique_note_key`, `note_path`), MemFs tests. |
| **M2** Search / links / tasks | ✅ done | `blood-wikilink` integration, backlinks, rename-safe rewriting, Obsidian Tasks emoji dates plus ASCII `?? date` / `? date` markers, FTS5 store, query parser / fuzzy / snippets, property tests. `LinkIndex.build` resolves via `std.Map` lookup tables; `sync_index` in one transaction. |
| **M3** UI shell | ✅ done (no drag-resizable splitter, no native OS folder dialog) | Grouped collapsible sidebar (scrolls, capped at 300 rows, 60 on the first frame, adjustable width via palette `Sidebar −/+`), focus-aware palette with snippets + Up/Down/Enter/Esc + command row, **quick switch (`Ctrl+O`)** with cached fuzzy hits (`quick_switch_hits`), back/forward history (`Ctrl+[`/`Ctrl+]`), status bar line/column + word count, persisted settings in `%LOCALAPPDATA%\Vellum\state.json` (incl. `daily_folder`, `last_note`, `last_caret`), folder browser with drive roots, recovery banner, tasks overlay, quick capture, New note (current folder), **Duplicate note**, **template insertion** (`Templates/*` with `{{date}}`/`{{title}}`), Rename (rewrites `[[links]]`), two-step Delete. |
| **M4** Live-preview Markdown editor | 🟡 real multiline `v.editor` over `ui.SharedDocument`; mouse click-to-caret and in-editor styling still open | `ui.Scene` loop; `v.editor_in` bound to `EditorDoc`. Typing, Enter, Space, Backspace/Delete, arrows/Home/End, Shift-selection, `Ctrl+A/C/X/V/Z/Y`; UAX#29 stepping via `ui.edit_step`; IME commit text. **Enter continues lists/tasks/quotes/ordered lists** (and ends on an empty marker); **Tab inserts two spaces, Shift+Tab outdents**. `[[` popup: ranked, Up/Down pick, Esc dismiss, Enter/Tab accept. Autosave 600 ms, crash recovery. Preview pane: headings, lists, clickable task checkboxes, quotes, code, rules, table rows, **image pixels for BMP and PNG** (pure-Blood `bmp.blood` + `png.blood` zlib/PNG decoders + `Window.upload_image` + `v.image`; JPEG/WebP/GIF remain labels), **document outline with jump-to-heading**, outgoing links; scrollable. Backlinks pane with context lines. External changes: 100 ms open-note stat probe + 100/250 ms folder-stamp watch + 3 s rescan (idle CPU ~1.6% of one core); a dirty buffer keeps its text, sets a conflict flag and shows a **"Changed on disk: reload"** button. Restores last note and caret on launch. |
| **M5** Daily notes / tasks views | ✅ done | `Ctrl+D` creates/opens today's daily note under the **configurable `daily_folder`** (default `Daily/`); tasks overlay with **All / Inbox / Today tabs**, sorted by due date (undated last), click to **jump to the task line**, ✓ to **toggle it on disk**; quick capture to `Inbox`; preview checkboxes toggle on disk; emoji + ASCII due/done markers. |
| **M6** Headless CLI + sealed MCP | ✅ done | `vellum.com`: `files`, `search`, `read`, `append`, `edit`, `rename`, `delete`, `backlinks`, `tasks`, `daily`, `index`, `mcp`. MCP tools: `vault_list`, `search`, `get`, `append`, `add_task`, `backlinks`, `list_tasks`, `daily_note`. `check_seal.ps1` passes. `skills/vellum/SKILL.md`. |
| **M7** NSIS packaging + benchmarks | 🟡 Vellum + Obsidian measured on the same fixture; solomd/Lokus and comparator interactive timings not measured | CLI: backlinks 28.5 s → 1.5–2.1 s, search 81.4 s → 2.5 s on 10k notes. GUI: start-to-window 663 ms (demo) / 781 ms (10k); RAM 63.4 / 75.5 MB; in-app first frame 14.9 ms (demo, preview on with BMPs) / 183 ms (10k, while background loading). In-app frame bench (headless CPU, latest re-measure): full 6.8–7.0 ms, palette 6.7–6.9 ms, typing frame 22.6–24.5 ms on a 20k-line note. **Obsidian 1.16.2 on the same 10k fixture**: installed 382 MB, start-to-window **514 ms** (Obsidian wins), working set 440.5 MB summed over 4 Electron processes. Installer `dist\Vellum-0.1.0-setup.exe` (2.79 MB) built; installed-GUI typing/autosave verified; silent uninstall restores PATH. SignPath signing inactive. |
| **M8** v1.0 release | 🟡 workflow ready; GitHub steps left to the maintainer | Deferred: public repo/remote, GitHub Release, SignPath, awesome-list PRs, launch post. |

## Tests

```powershell
blood check
blood test                                 # native Windows (VM + native host tests)
pwsh -File scripts/test-docker.ps1         # full native suite in Linux Docker
pwsh -File scripts/build.ps1               # check + test + lint (advisory) + build both binaries + seal check
```

- Latest run: **167 / 167 passed** natively on Windows and in the Linux Docker suite (`blood check` clean).
- Coverage includes: vault FS, FTS5 store, GUI state, `EditorDoc` over `ui.SharedDocument`, editor keys, autosave/recovery/external-reload, stat probe + folder-stamp watch, settings persistence (incl. `daily_folder`, `last_note`, `last_caret`), sidebar width, picker drives, daily auto-create (+ configurable folder), quick capture, tasks overlay (tabs All/Inbox/Today, due sort, jump-to-line, toggle on disk), quick switch fuzzy ranking + hit cache, list continuation / Tab indentation, outline parsing + jump-to-heading, duplicate note, template insertion, external-conflict flag + reload, rename/delete with link rewrite, history, palette hit navigation, sidebar grouping, search snippets, backlink contexts, outgoing links, stats, fast loader + on-demand load, preview renderer (tables/images/assets), **BMP decoder** and **pure-Blood zlib/PNG decoder** (stored/fixed/dynamic Huffman, 16x16 RGBA PNG, filters, palette PNG), ASCII + emoji task markers, CLI (`edit`/`rename`/`delete`/…), MCP (`list_tasks`, `daily_note`, …).
- Lint: `blood lint --fix` applied repo-wide again after this batch; the tool reports 134 remaining warnings; the rest are intentional catch-and-default patterns (`silent_catch`, `empty_catch_swallow`), unwired exports, `clone_in_loop` and `needless_clone` advice; `-StrictLint` is not yet enabled.

## Known gaps / follow-ups

1. **Editor**: mouse click-to-caret / drag-select inside the multiline editor (the `ui` engine hit-tests single-line fields only); IME preedit text not drawn inside the editor; no in-editor WYSIWYG styling (preview flattens bold/strike/code; tables render as text rows; BMP and PNG images render as pixels (pure Blood); JPEG/WebP/GIF stay labels).
2. **Frame performance**: typing in a 20,000-line note costs ~23 ms per edit frame (full re-layout of the editor text; observed 23–32 ms depending on machine load) and a full frame is ~7 ms headless; needs editor text virtualization (or upstream `ui` support).
3. **Shell**: no drag-resizable splitter (width via palette, persisted) and no two independent editor panes; no native OS folder dialog (in-app browser with drive roots); external changes use pure-Blood polling (100 ms stat probe + 100/250 ms folder stamps + 3 s rescan) rather than an OS watcher (no FFI); a dirty buffer that changed on disk shows a Reload button but there is no side-by-side diff dialog.
4. **Tasks/daily**: tasks overlay shows the first 10 rows of the active tab; the outline lists the first 12 headings; templates are read from the `Templates/` folder (first 4 shown in the palette).
5. **Startup/RAM**: 0.66 s (demo) / 0.78 s (10k notes) start-to-window in the latest clean run, 0.9–1.6 s when the machine is busy (Obsidian measured 514 ms on the same 10k fixture); RAM 63–76 MB vs 35–60 MB target (all note texts stay in memory).
6. **Comparators**: Obsidian 1.16.2 measured (size, start-to-window, working set); **solomd and Lokus not measured**; comparator interactive search/frame timings and native-GPU scroll frames not measured.
7. **Lint**: `-StrictLint` not enabled (see above).
8. **Deferred to maintainer**: SignPath Foundation signing, public GitHub repo/remote, GitHub Release, awesome-list PRs, launch post; installer not tried on a separate clean Windows profile.
9. `bsqlite` FTS5 quirk: `UNINDEXED` columns are unsupported; the FTS table stores key/title/body.

## Recent commits

- `feat: quick switch (Ctrl+O), task tabs/sort/jump/complete, list continuation + Tab indent, outline jump, duplicate/templates, daily folder setting, restore last note/caret, conflict reload (167 tests)`
- `feat: pure-Blood PNG decoder (zlib/DEFLATE + filters) rendered via v.image, faster 100 ms pure-Blood polling, re-measured frames/startup (157 tests)`
- `feat: BMP image preview via v.image, native VELLUM_STATS timing, Obsidian 1.16.2 comparator benchmark on the same 10k fixture, lint --fix pass (needless_clone 559 -> 188)`
- `feat: persisted UI settings (state.json), sidebar width, picker drive roots, 250ms folder-stamp watcher, ASCII task date markers, MCP list_tasks/daily_note, in-app frame benchmark + measured results`
- `feat(gui): rename/delete with link rewrite, folder sidebar, history, palette keyboard nav + snippets, popup pick/dismiss, backlink contexts + outgoing links, scroll panes, stats, fast background vault loading; CLI edit/rename/delete; skills/vellum/SKILL.md`
