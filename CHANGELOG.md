# Changelog

All notable changes to Vellum. Format follows [Keep a Changelog](https://keepachangelog.com/); versions use [SemVer](https://semver.org/).

## [0.1.0] - Unreleased (development snapshot)

### Added

- **Vault engine (pure Blood 0.0.23)**: Obsidian-compatible vault keys, path normalisation, short-path resolution, frontmatter parsing, Obsidian Tasks (`- [ ]` / `- [x]`, `📅` / `✅` dates, toggle), wikilink index/backlinks/rename rewrite (`blood-wikilink`), search query parser (tags, phrases, fuzzy, snippets), SQLite FTS5 index store, atomic note writes, `create_vault` starter notes, `unique_note_key`.
- **Native Windows GUI (`vellum.exe`, D3D12/DirectWrite via `pkg/ui`)**: driven by a `ui.Scene` loop so the note body is a real multiline `v.editor` over `ui.SharedDocument`:
  - typing, Enter/Space, Backspace/Delete (grapheme/word/line), arrows/Home/End with Shift selection, `Ctrl+A/C/X/V`, `Ctrl+Z/Y` (pure caret arithmetic in `edit_keys.blood`);
  - 600 ms autosave with atomic writes, `Ctrl+S` flush, save-before-note-switch, crash-recovery snapshot + Recover/Dismiss banner;
  - Markdown preview pane (`Ctrl+E`, `preview.blood`) with clickable task checkboxes that toggle `- [ ]` ⇄ `- [x]` on disk;
  - `[[` link-completion popup ranked by `link_suggestions`, caret-aware completion via `EditorDoc.complete_link`;
  - sidebar of real notes, **+ New note**, backlinks pane (`Ctrl+\`), `Ctrl+D` daily-note jump, dark/light theme;
  - command palette (`Ctrl+P`) with live search, vault path, Open vault, New vault / New vault here, persisted recent vaults (`%LOCALAPPDATA%\Vellum\recent.txt`) and an in-app folder browser (`picker.blood`);
  - external-change rescan every 3 s (clean buffers reload from disk, dirty buffers are kept with a status note), Reload note button.
- **Follow-up editor/GUI wave**:
  - UAX#29 grapheme-cluster and word stepping delegated to `ui.edit_step` (combining marks stay with their base; Backspace removes a whole cluster); Home/End move to source-line edges.
  - IME: composed commit text (`EV_COMMIT` + `COMMIT_COMPOSED`) is inserted into the shared document via `ui.field_ime_text`.
  - `[[` popup: Enter/Tab accept the top ranked suggestion; click still works.
  - Markdown preview reads GFM table rows (separator rows skipped) and image embeds (`![[pic.png]]` / `![alt](url)` shown as `[image] name`).
  - `Ctrl+D` auto-creates today's `Daily/YYYY-MM-DD.md` when the vault has none (`dates.blood`: civil-date conversion + `today_string()`).
  - Tasks overlay (`Ctrl+T`) listing open tasks across the vault with jump-to-note; quick capture (`Ctrl+Shift+C`) appending to `Inbox`; both tested in `app_features_tests.blood`.
  - External changes: 150 ms stat probe of the open note (size + mtime) in addition to the 3 s full-vault rescan.
  - CLI performance round 3: link resolution via `std.Map` lookup tables, FTS-only index store (no separate `notes` table): `backlinks` 4.9 s to 1.52 s and `search` 7.1 s to 2.46 s on 10,000 notes; GUI measured at 690 ms (demo) / 1.68 s (10k vault) start-to-window and 63 to 70 MB working set.
- **Second follow-up wave (navigation, file CRUD, startup)**:
  - Palette is focus-aware: opening it focuses the search field; typing filters with snippet hits, `Up`/`Down` move the highlighted hit, `Enter` opens it, `Esc` closes. Palette command row for New note / Rename / Tasks / Capture / Daily / Preview / Backlinks.
  - Back/forward note history (`Ctrl+[` / `Ctrl+]`, bar buttons).
  - Sidebar groups notes by top-level folder with collapsible headers and scrolls (`ui_lists.blood`: `sidebar_rows`); new notes are created in the open note's folder.
  - Rename (vault-wide `[[link]]` rewrite via `rename_note`) and two-step Delete wired to the GUI; guarded rename collisions.
  - Backlinks pane shows each linking line as context and is clickable; preview pane lists outgoing links and toggles tasks; sidebar/preview/backlinks are scrollable.
  - `[[` popup: Up/Down pick a suggestion, Esc dismisses, Enter/Tab accept the picked one.
  - Status bar shows cursor line/column and word count; link index and task list are cached and built on demand.
  - Fast startup: `load_state_fast` lists keys only and `pump_loading` reads notes in background batches (10k-note start-to-window 1.68 s to ~1.2 s); selecting an unloaded note reads it on demand.
  - CLI: `edit` (line-anchored single-line edit with expected-text guard, `line_edit.blood`), `rename` (link rewrite), `delete`; `skills/vellum/SKILL.md` for coding agents.
- **Third follow-up wave (settings, watcher, MCP, benchmarks)**:
  - Persistent UI settings in `%LOCALAPPDATA%\Vellum\state.json` (`settings.blood`): theme, sidebar visibility + width (160–420 pt, `Sidebar −/+` palette commands), preview/backlinks panes, collapsed folders; loaded at startup, saved on toggle and exit.
  - Folder browser lists existing **drive roots** (`picker_roots`) so any drive can be browsed without an OS dialog.
  - **Folder-stamp watch** (`dir_watch.blood`): polls every note folder every 250 ms and triggers a rescan on add/remove/rename anywhere in the vault (on top of the 150 ms open-note stat probe and 3 s rescan).
  - Task parser accepts ASCII `?? YYYY-MM-DD` (due) and `? YYYY-MM-DD` (completed) markers in addition to the emoji, as documented in SCOPE F6.
  - MCP tools `list_tasks` (optional `today` filter) and `daily_note` (creates `Daily/<date>.md` on demand).
  - In-app frame benchmark (`vellum/bench_main.blood`, `dist\bench.exe`): full frame 8.2 ms, palette frame 8.1 ms, typing frame 48 ms on a 20,000-line note (headless CPU) — recorded honestly in `docs/BENCHMARKS.md`.
- **Fourth follow-up wave (image preview, lint, native timing, Obsidian comparator)**:
  - Preview pane renders **BMP images** (`bmp.blood`: 24/32-bit BI_RGB decoder, bottom-up/top-down, RGBA8; uploaded with `Window.upload_image` and drawn with `v.image`); other formats stay as text labels. `PreviewLine.asset` carries the local file reference.
  - `blood lint --fix` applied repo-wide: `needless_clone` advice 559 → 188, all 152 tests still pass; remaining findings are documented (silent catch-and-default patterns, unwired exports, clone-in-loop).
  - Native in-app timing via `VELLUM_STATS=1` (`%LOCALAPPDATA%\Vellum\stats.txt`): first presented frame 14.9 ms (demo, preview on with BMPs) / 183 ms (10k vault, during background load); typed-frame average 29.7 ms / 128.9 ms (one-shot observation).
  - **Obsidian 1.16.2 comparator measured** on the same machine and `vault-10k` fixture (`scripts/bench-obsidian.ps1`, raw JSON in `bench/results/`): installed size 382 MB (Vellum 2.76 MB installer + 8.1 MB binaries); start-to-window 514 ms vs Vellum 1,157 ms (Obsidian wins); working set 440.5 MB summed over 4 Electron processes vs Vellum 70.4 MB single process. solomd and Lokus remain unmeasured.
- **Fifth follow-up wave (pure-Blood PNG decoding, faster pure-Blood polling, no new dependencies)**:
  - Pure-Blood zlib/DEFLATE inflater (stored, fixed and dynamic Huffman, LZ77 back-references, output cap) and PNG decoder (`png.blood`): non-interlaced, bit depth 8/16 for gray/RGB/gray+alpha/RGBA, 1/2/4/8 palette, all five scanline filters; `decode_image` dispatches BMP/PNG. No C codecs, no FFI, no new packages; decoded textures are cached and uploaded once per image (`v.image`). Tests cover stored/fixed streams, a real dynamic-Huffman zlib stream, a real 16×16 RGBA PNG, filter reversal and palette PNGs.
  - Faster pure-Blood external-change polling: open-note stat probe 150 → 100 ms; folder-stamp watch 250 → 100 ms for vaults with ≤ 64 folders (250 ms otherwise); idle CPU measured 1.56% of one core with preview on.
  - Re-measured: full frame 6.8 ms, palette frame 6.7 ms, typing frame on a 20,000-line note 23 ms (was 8.2 / 8.1 / 48 ms); start-to-window 663 ms (demo) / 781 ms (10k); RAM 63.4 / 75.5 MB. Executable 1.77 MB (+0.03 MB after the PNG decoder); installer 2.77 MB.
- **Sixth follow-up wave (navigation & editing batch, pure Blood only)**:
  - **Quick switch (`Ctrl+O`)**: `quick_switch_hits` ranks exact, title/key prefix and fuzzy matches; the palette reuses cached hits (`g.hits`) that are rebuilt only when the query, mode or vault contents change instead of rescanning every doc per frame. `Ctrl+O` toggles it; `Ctrl+P` stays full-text search.
  - **Task views**: overlay tabs **All / Inbox / Today** (`task_tab_items`), sorted by due date with undated last (`sort_tasks_due`); clicking a task jumps to its note and puts the caret on the task line (`line_offset`), **✓** toggles the checkbox on disk (indices match the displayed sorted/filtered rows).
  - **Typing helpers**: Enter continues tasks, bullets, quotes and ordered lists (incrementing numbers) and removes an empty marker; Tab inserts two spaces, Shift+Tab outdents the current line (`list_continuation`, `list_line_is_empty`).
  - **Outline**: ATX headings (frontmatter skipped) are parsed into `g.outline_cache` and shown in the preview with jump-to-heading.
  - **Notes**: Duplicate note (`<key> copy`, unique name), template insertion from `Templates/` with `{{date}}`/`{{title}}` expansion, configurable **daily folder** persisted in `state.json` and used by `Ctrl+D`, last note and caret restored on launch / saved on exit.
  - **External edits**: a dirty buffer whose note changed on disk sets `external_conflict` and shows a **"Changed on disk: reload"** button; reloading clears the flag.
  - **Startup/frames**: first frame caps the sidebar at 60 rows; steady-state frames unchanged. Re-measured headless frame bench: full 6.8–7.0 ms, palette 6.7–6.9 ms, typing frame 22.6–24.5 ms on a 20,000-line note (previous 6.8 / 6.7 / 23 ms). Installer `dist\Vellum-0.1.0-setup.exe` 2.79 MB (+0.02 MB); tests **167 / 167** on Windows and in Linux Docker.
- **Seventh follow-up wave (polish batch, pure Blood only)**:
  - **Find in note (`Ctrl+F`)**: `find_ci` / `count_matches_ci` (ASCII case-insensitive, wrap), `FindNext` with match counter (`find_pos / find_total`), Enter/Next jumps, Esc/Close clears; palette full-text hits now move the caret to the first match of the query (`first_search_term`).
  - **Heading links**: `LinkEdge.heading` carries `[[Note#Heading]]` anchors; `outgoing_links` lists targets with their heading; clicking a link in LINKS IN THIS NOTE jumps to that heading (`heading_offset`, case-insensitive ATX match) or to the note top when missing.
  - **Shortcuts per UI_SPEC**: `Ctrl+N` new note, `F2` rename (rename field focused, Enter applies, Esc cancels), `Ctrl+Shift+F` vault search (`OpenSearch`), `F1` shortcut help overlay. `Esc` closes palette/find/rename/help; focus routing (`refocus_target`) returns to palette search, find, rename or the editor.
  - **Quick capture target**: appends to `Inbox` or today's daily note (`append_daily_capture`, creates the note with a date heading); toggled in the capture bar and persisted as `capture_target`.
  - **Recents in `state.json`** (SCOPE F1.3): `Settings.recent` persisted and merged with legacy `recent.txt`; `open_vault_now` saves both. Settings parsing now unescapes JSON strings (`json_unescape`) so Windows paths round-trip.
  - Size: `vellum.exe` 1.89 MB (+0.03 MB), installer 2.80 MB (+0.01 MB). Tests **177 / 177** on Windows and in Linux Docker. Frame bench A/B: no measurable change (see `docs/BENCHMARKS.md`).
- **Eighth follow-up wave (folders, saved searches, task views, standard links; pure Blood only)**:
  - **Folder operations (SCOPE F2)**: `create_folder`, `folder_exists`, `keys_in_folder`, `rename_folder` (moves the tree and rewrites every wikilink pointing inside it), `delete_folder` (removes the tree, reports deleted notes); hidden/config folders (`.obsidian`, `.git`, dotfiles, `node_modules`) are refused. GUI prompts: `Ctrl+Shift+N` / palette "New folder", "Rename folder", two-step "Delete folder"; Rename accepts `folder/Name` to move a note (rename already rewrote links). CLI `mkdir`, `rmdir`, `rename-folder`; MCP `rename_note`, `delete_note`, `create_folder`, `rename_folder`, `delete_folder`; CLI `vaults` lists recent vaults from `state.json` + `recent.txt`.
  - **Saved searches (v1.1 named views)**: `saved_search_*`, `upsert_saved_search`, `remove_saved_search`; palette "Save this search" + "Saved searches" row (one-click re-run, `×` delete); persisted in `state.json` (`saved_searches`, cap 12). Settings string parsing is now escape-aware with `json_unescape` (quotes, tabs, backslashes round-trip).
  - **Task views polish**: filter field (`#tag`, `@note`, or text), "Sorted by due" / "Grouped by file" toggle; `task_filter_items`, `group_tasks_by_file`, `shown_tasks`; OpenTask/CompleteTask index the same filtered/sorted rows the overlay draws.
  - **Links**: standard Markdown links `[label](Note.md#Heading)` are parsed (`markdown_link_targets`, `standard_note_links`, merged with wikilinks by `merge_out_links`) and shown in LINKS IN THIS NOTE; `#^block-id` anchors resolve to the line carrying the block id (`block_offset`); heading anchors are case-insensitive exact ATX text. Cached in `g.md_links` on a 250 ms debounce while preview is open.
  - Size: `vellum.exe` 1.95 MB (+0.06 MB), installer 2.84 MB (+0.04 MB). Tests **189 / 189** on Windows and in Linux Docker. Frame bench A/B: no regression (see `docs/BENCHMARKS.md`).
- **Ninth follow-up wave (custom virtualized live-preview editor, pure Blood)**:
  - New `live_editor.blood`: soft-wrap row layout (`rows_build`, byte-chunked, ~4 ms for 20k lines), line classification, live-preview display for inactive rows (heading `#`/task `- ` prefixes, `**`/`__`/`~~`/`==`/backtick/wikilink markers hidden; `[[Target|Alias]]` shows the alias; tasks become `[ ]`/`[x]`), per-character mapping between display columns and raw byte offsets, caret x/y, hit-testing active (raw) and inactive (display) rows, selection column mapping and word spans.
  - `gui_draw` replaces `v.editor_in` with a custom editor: monospace grid, only visible rows are drawn (virtualized), heading/quote/code/task styles, selection and caret painted on a `v.canvas_static` overlay, wheel scroll; `EditorDoc` now edits its `ui.doc.Document` mirror directly with its own selection + undo history (no Scene field binding required) and invalidates the Scene on commit.
  - Raw host pointer events (`EV_DOWN`/`EV_MOVE`/`EV_UP`/`EV_SCROLL` with 1/16 pt coordinates) drive click-to-caret, drag-select (with auto-scroll), double-click word selection, Shift+click extend and wheel scrolling; the editor container is focusable and keeps raw key/IME routing. Host monospace cell width is calibrated via `HostTextProbe.measure`.
  - Preview/outline rebuilds are debounced 120 ms while typing; palette hit cache only computes while the palette is open. Typing frame on a 20,000-line note including a full `sync_turn`: 21–23 ms (previously 48–57 ms without `sync_turn`); full frame 9.1–9.3 ms, palette 8.8 ms.
  - Size: `vellum.exe` 1.98 MB (+0.03 MB), installer 2.85 MB (+0.01 MB). Tests **195 / 195** on Windows and in Linux Docker.
- **Tenth follow-up wave (editor/links polish, pure Blood)**:
  - **Autosave debounce** default 35 ms (was 600 ms); typed pauses flush promptly with the existing atomic write + recovery cleanup.
  - **In-editor task checkboxes**: clicking the checkbox region of a task row (active raw or inactive live-preview row) toggles `- [ ]` / `- [x]` in place while preserving the caret.
  - **Backlinks jump to the linking line**: `BacklinkView.offset` carries the source offset; clicking a backlink opens the source note and puts the caret on `[[link]]`.
  - **Local heading links**: `local_wiki_headings` collects `[[#Heading]]` / `[[#Heading|label]]`; the preview lists them under IN THIS NOTE and clicking jumps via `outline_offset` against the cached outline.
  - Size: `vellum.exe` 1.99 MB, installer 2.86 MB. Tests **198 / 198** on Windows and in Linux Docker.
- **Editor model (`editor_doc.blood`)**: `EditorDoc` over `ui.SharedDocument` + `v.editor`, single-writer edits through `ui.Scene.edit_document`, read-only mirror for persistence, insert/replace/type/delete/set_text, undo/redo, selection helpers.
- **Autosave model (`autosave.blood`)**: deterministic debounce state machine with property tests.
- **Preview renderer (`preview.blood`)**: pure Markdown block reader + inline flattening (wikilinks, aliases, links, bold/strike/code) with tests and a `pkg/verify` property.
- **CLI (`vellum.com`)**: `files`, `search`, `read`, `append`, `backlinks`, `tasks`, `daily`, `index`, `mcp`. Faster on large vaults: link resolution uses precomputed lowercase keys, FTS rebuilds run in one transaction (backlinks 28.5 s → 4.9 s, search 81.4 s → 7.1 s on 10k notes, still recorded as slow).
- **Sealed stdio MCP server**: `initialize`, `ping`, `tools/list`, `vault_list`, `search`, `get`, `append`, `add_task`, `backlinks`; no `.Net` capability or network symbols (`scripts/check_seal.ps1`).
- **Packaging & release tooling**: per-user NSIS installer (`packaging/vellum.nsi`, built as `dist\Vellum-0.1.0-setup.exe` 2.72 MB and silently installed/uninstalled on the dev laptop), `scripts/package.ps1`, GitHub Actions `ci.yml` and `release.yml` (SignPath Foundation signing wired for when the repo is public).
- **Benchmark harness**: `scripts/bench.ps1` generates a 10,000-note vault and a 60,000-line note, times the CLI, stores raw JSON in `bench/results/`; results and caveats in `docs/BENCHMARKS.md`.
- **Docs**: README, SCOPE, ROADMAP, ARCHITECTURE, UI_SPEC, IMPLEMENTATION_PLAN, BENCHMARKS, RISKS, REFERENCES, DISTRIBUTION, OPEN_SOURCE, STATUS, AGENTS.

### Known limitations

- Editor: custom virtualized live-preview editor (syntax fading, caret/selection, mouse click/drag/double-click, wheel, IME commit) is in place; still missing per-span inline glyph styling inside a line (whole-row styles only; headings are bold/accent, not larger), in-editor checkbox clicks, IME preedit drawing and table rendering (preview shows table rows as text); only BMP and PNG images render (JPEG/WebP/GIF stay labels); typing on a 20,000-line note with preview open costs 21-23 ms per frame including sync_turn (headless CPU; incremental row patching would remove the 4 ms row rebuild); native OS folder dialog and OS file watcher are not wired yet (FFI now allowed); no drag-resizable splitter (width via palette commands) or two independent editor panes; external changes use pure-Blood polling (100 ms stat probe + 100/250 ms folder-stamp watch + 3 s rescan); a dirty buffer that changed on disk offers a Reload button but there is no side-by-side diff dialog; startup (0.66-1.56 s depending on load) is still above 150 ms and RAM (63-76 MB) above the 35 to 60 MB target; solomd and Lokus remain unmeasured.
- Daily notes / tasks: daily notes go to the configured daily folder (default `Daily/`); the tasks overlay shows the first 10 rows of the active tab, the outline the first 12 headings, and Templates the first 4 notes under `Templates/`.
- Find / links / files: find-in-note is ASCII case-insensitive and moves the caret (no match highlighting in the editor); heading/block anchors (`[[Note#Heading]]`, `[label](Note.md#Heading)`, `#^block-id`) are clickable from LINKS IN THIS NOTE but not from preview body text; standard Markdown link targets with spaces need `%20` or `<>`. Folder actions are palette prompts and CLI/MCP commands (no drag-and-drop tree; empty folders are not listed in the note-grouped sidebar); deleting a folder also deletes its subfolders and attachments.
- External changes use a 100 ms stat probe of the open note, a 100/250 ms folder-stamp watch and a 3 s full-vault rescan (no OS filesystem watcher).
- CLI `backlinks`/`tasks`/`search` over 10,000 notes still rebuild per fresh process (1.5 to 2.5 s); GUI start-to-window (690 ms demo / 1.68 s on 10k notes) and RAM (63 to 70 MB) miss their targets; Obsidian 1.16.2 was measured on the same machine and 10k-note fixture (start-to-window 514 ms vs Vellum 781-1,157 ms depending on load; working set 440.5 MB over 4 processes vs 70-76 MB; installed 382 MB vs 2.84 MB installer) - solomd, Lokus and interactive search/frame timings of comparators are not measured.
- Installer has not been tried on a clean Windows profile or built in CI yet; releases are unsigned development builds until SignPath Foundation signing is configured; GitHub repo/remote, release, awesome-list PRs and launch post are deferred to the maintainer.
