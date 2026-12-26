# Build Status

Last updated: 2026-12-26

## Milestones

| Milestone | Status | Notes |
|---|---|---|
| **M0** Toolchain, skeleton | ✅ done — native GUI window verified (title "Vellum", 73 MB working set) | Blood 0.0.23 (Win + Linux), LLVM 20.1.8, VS Build Tools 2022 + Windows SDK 10.0.26100 installed. `blood check` + `blood build` work on Windows. Native tests run in Linux Docker because Windows Smart App Control blocks unsigned dev `.exe`s on the laptop. |
| **M1** Vault core + file CRUD | ✅ pure core done | `vault_state.blood` (in-memory semantics) + `vault_fs.blood` (scan, atomic write, rename with link rewrite, delete, index, daily key). 5 native FS tests passing in Docker. |
| **M2** Search / links / tasks | ✅ done | `blood-wikilink` integration, backlinks, rename-safe rewriting, Obsidian Tasks dates, `sql` + `sql.sqlite` FTS5 index (`index_store.blood`), query parser / fuzzy / snippets. 6 native FTS tests + property tests. |
| **M3** UI shell | 🟡 shell done, sample data only | `app.blood`: `AppState`/`Msg`, title bar, sidebar, editor placeholder, backlinks pane, status bar, dark/light, keyboard shortcuts, headless draw tests (Windows build 1.31 MB). Real vault data + editor not wired yet. |
| **M4** Live-preview editor | 🟡 real vault bound in GUI; editor widget pending | `AppState` now holds real vault data (`open_state`, `load_docs`); GUI accepts a vault path argument (default `examples/demo-vault`), sidebar lists real note titles, body shows the selected note, backlinks pane uses the real `LinkIndex`, `Ctrl+D` selects the Daily note, `Ctrl+S` saves via `write_note` (verified headlessly + launched on Windows with demo vault, 63.5 MB RAM). Remaining: `v.editor`/`SharedDocument` in-app text editing + live Markdown preview, clickable checkboxes in draw, folder picker, in-app search box. | Needs `v.editor` + `SharedDocument`, `pkg/md` rendering, `[[` autocomplete, autosave wiring |
| **M5** Daily notes / tasks views | 🟡 logic done | Daily key/CLI, task views (`inbox_tasks`, `today_tasks`, `all_open_tasks`), `capture_line` + `append_capture` tested. UI views not wired. |
| **M6** Headless CLI + sealed MCP | ✅ done | `vellum.com` (6.3 MB): `files`, `search`, `read`, `append`, `backlinks`, `tasks`, `daily`, `index`, `mcp`. `vellum mcp <vault>`: initialize, tools/list, vault_list, search, get, append, add_task, backlinks. `check_seal.ps1` passes on the built binary (no `.Net`, no network symbols). 6 native tests. |
| **M7** NSIS packaging + benchmarks | ⬜ not started | Needs code-signing cert (see `DISTRIBUTION.md`), NSIS script, benchmark harness |
| **M8** v1 release | ⬜ not started | GitHub Release, community posts |

## Tests

```powershell
pwsh -File scripts/test-docker.ps1        # full native suite (Linux container): blood check + blood test
blood test --engine vm --skip-tag native  # pure logic on Windows VM (no native exe launch)
```

- Latest run: **90 / 90 passed** natively on Windows and in Docker (`blood check` clean).
- Native tests cover: filesystem vault ops, SQLite FTS5 index store, headless UI frame rendering (dark, light, split, palette), CLI dispatch, MCP JSON-RPC tools.
- Pure tests cover: path normalisation, Obsidian short-path resolution, frontmatter, tasks (incl. `📅`/`✅` dates + toggle inversion), wikilink index/backlinks/rename rewriting, vault state machine, search query/tag/phrase/fuzzy/snippets, `pkg/verify` shrinking properties.

## Known blockers / follow-ups

1. **Windows Smart App Control is Off on the dev laptop** (dev-only decision). End users still need a signed installer; free OSS signing via SignPath Foundation is planned at M7 (`docs/DISTRIBUTION.md`).
2. **Real data not wired into UI yet**: sidebar/editor show sample titles; next step is connecting `vault_fs` + `index_store` + `ui.SharedDocument`.
3. **Windows `pkg/ui` is experimental**; headless rendering verified on Linux, real window not yet run on Windows.
4. **bsqlite FTS5 quirk**: `UNINDEXED` columns are not supported; key is indexed alongside title/body.
5. External change watching (`watch` package) and crash recovery not implemented.

## Recent commits

- `feat: SQLite FTS5 index store (sql + sql.sqlite) with native tests`
- `feat: native UI shell (app state, draw/on, headless tests)` — see `git log`
- `test: run full native suite in Linux Docker container`
- `docs: Windows distribution and code-signing plan`
