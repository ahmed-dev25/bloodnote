# Build Status

Last updated: 2026-12-26

## Milestones

| Milestone | Status | Notes |
|---|---|---|
| **M0** Toolchain, skeleton | ✅ done | Blood 0.0.23 (Win + Linux), LLVM 20.1.8, VS Build Tools 2022 + Windows SDK 10.0.26100. `blood check`, `blood test`, `blood build` work on Windows; Smart App Control is Off on the dev laptop. |
| **M1** Vault core + file CRUD | ✅ done | `vault_state.blood` (in-memory semantics) + `vault_fs.blood` (scan, atomic write, rename with link rewrite, delete, index, daily key), MemFs tests. |
| **M2** Search / links / tasks | ✅ done | `blood-wikilink` integration, backlinks, rename-safe rewriting, Obsidian Tasks dates, FTS5 index store (`index_store.blood`), query parser / fuzzy / snippets, property tests. |
| **M3** UI shell | 🟡 shell done on real vaults | `app.blood`: real-vault sidebar, note pane, backlinks pane, status bar, dark/light, shortcuts, headless draw tests. Command palette (`Ctrl+P`) has live search, "Vault folder path" + **Open vault**, persisted recents (`%LOCALAPPDATA%\Vellum\recent.txt`) and an in-app **folder browser** (`picker.blood`: list subfolders, enter, up, open this folder). Not done: resizable sidebar, separate `Ctrl+O` quick-switcher (palette search covers it). |
| **M4** Live-preview editor | 🟡 `ui.SharedDocument` editor core + autosave done & tested; shipped window uses line fields | **Editor core** (`editor_doc.blood`): `EditorDoc` over `ui.SharedDocument` + `v.editor`, single-writer edits via `ui.Scene.edit_document`, read-only text mirror (`ui.doc.Document`) for saving, insert/replace/set_text, undo/redo parity, `[[` suggestions + completion at the pane caret. Native Scene tests render `v.editor` and verify every edit/undo/redo/completion. **Autosave** (`autosave.blood`): debounce state machine (`note_edit`/`tick`/`flush`/`pending`/`settling`) with a `pkg/verify` property test; wired into `AppState` (edits arm 600 ms, `Save` flushes). **Shipped `ui.app.run` window**: editable per-line `v.field` body, Done/Reopen task buttons, `Ctrl+S` atomic save, 600 ms autosave (`cmds.after`). Gaps: the `ui.app` runner has no hook to call `Scene.edit_document`, so the launched window cannot host the multiline `v.editor` yet (it needs a `ui.Scene`-driven loop); no inline WYSIWYG Markdown rendering; the `[[` completion popup is tested on `EditorDoc` but not shown in the line-field window. |
| **M5** Daily notes / tasks views | 🟡 logic done, partly wired | Daily key/CLI/`Ctrl+D` jump, task views (`all_open_tasks`, `today_tasks`, `inbox_tasks`), `capture_line`/`append_capture` tested; task lines in the GUI have Done/Reopen buttons. No dedicated Tasks/Inbox view in the GUI yet. |
| **M6** Headless CLI + sealed MCP | ✅ done | `vellum.com`: `files`, `search`, `read`, `append`, `backlinks`, `tasks`, `daily`, `index`, `mcp`. `vellum mcp <vault>`: initialize, tools/list, vault_list, search, get, append, add_task, backlinks. `check_seal.ps1` passes (no `.Net`, no network symbols). |
| **M7** NSIS packaging + benchmarks | 🟡 scripts + first real numbers done; installer not yet built/run | `packaging/vellum.nsi` (per-user, Start Menu, HKCU PATH, folder context menu, uninstaller), `scripts/package.ps1` (build → optional signtool → makensis → `dist\SHA256SUMS.txt`), `.github/workflows/ci.yml` (Windows + Linux Docker) and `release.yml` (tag → build → SignPath Foundation signing when configured → GitHub Release, otherwise unsigned pre-release). `scripts/bench.ps1` measured the real CLI on 10k notes + a 60,000-line note; raw JSON in `bench/results/`, table and caveats in `docs/BENCHMARKS.md`. **Verified locally:** `scripts/package.ps1` built `dist\Vellum-0.1.0-setup.exe` (2.72 MB, NSIS 3 installed via winget); silent install to a temp dir created the binaries, uninstall key, Start Menu folder, HKCU folder context menu and PATH entry (installed `vellum.com files` listed the 7 demo notes), and silent uninstall removed everything and restored HKCU PATH byte-for-byte. **Not done:** comparators (Obsidian/solomd/Lokus) not measured; SignPath signing not active (repo not public yet); installer built with the dev NSIS was not run on a fresh Windows profile. |
| **M8** v1.0 release | 🟡 workflow ready, not executed | `release.yml` builds, checksums and publishes a GitHub Release (unsigned pre-release until SignPath is configured). Repo has no remote / is not public yet; `awesome-blood` / `awesome-obsidian-alternatives` PRs and launch post not done. |

## Tests

```powershell
blood check
blood test                                 # native Windows (VM + native host tests)
pwsh -File scripts/test-docker.ps1         # full native suite in Linux Docker
blood test --engine vm --skip-tag native   # pure logic only (no host effects)
```

- Latest Windows run: **105 / 105 passed** (`blood check` clean).
- Native tests cover: filesystem vault ops, SQLite FTS5 store, real-vault GUI state + headless rendering (dark, light, split, palette, folder browser), `EditorDoc` over `ui.SharedDocument` (v.editor render, insert/replace, undo/redo, `[[` completion), folder picker navigation (MemFs), CLI dispatch, MCP JSON-RPC.
- Property tests (`pkg/verify`): path normalisation, Obsidian short-path resolution, frontmatter, tasks, wikilink index/backlink/rename rewriting, vault state rename invariants, link-completion round-trip, autosave debounce timing.

## Known gaps / follow-ups

1. **Multiline `v.editor` in the shipped window**: `EditorDoc` (ui.SharedDocument-backed) is implemented and tested against `ui.Scene`, but `ui.app.run` gives no access to the scene's `edit_document`/input routing, so the launched GUI still edits one line per field. Next step: drive the window with a `ui.Scene` loop (or wait for an editor hook in `ui.app`) and replace the line fields with `v.editor` + live Markdown.
2. **Installer on a fresh profile**: `Vellum-0.1.0-setup.exe` was built and silently installed/uninstalled on the dev laptop, but not yet on a clean Windows user profile or via the GitHub Actions artifact job.
3. **Signing**: apply to SignPath Foundation once the repo is public; configure `SIGNPATH_API_TOKEN` + `SIGNPATH_*` variables for `release.yml`. Until then releases are unsigned development builds (SAC machines block them; see `docs/DISTRIBUTION.md`).
4. **CLI performance on 10k notes**: `backlinks` (28.5 s) and `search` (81.4 s) rebuild everything per process; needs a persistent FTS index and basename-keyed link resolution (recorded honestly in `docs/BENCHMARKS.md`).
5. External change watching (`watch` package) and crash recovery are not implemented.
6. `bsqlite` FTS5 quirk: `UNINDEXED` columns are unsupported; key is indexed with title/body.
7. Comparator benchmarks and launch material (demo video, PRs, posts) are still to do.

## Recent commits

- `feat(editor): SharedDocument-backed multiline EditorDoc, folder picker model, autosave debounce state machine + tests`
- `feat(ui): persist recent vaults (%LOCALAPPDATA%/Vellum/recent.txt) across sessions`
- `feat(ui): editable line fields, autosave debounce, in-app open vault + recent paths`
- `feat(ui): in-app search field in command palette with live results`
- `feat(ui): clickable task Done/Reopen buttons wired to ToggleTask`
- `feat: bind real vault data into native GUI (AppState loads vault, real sidebar/body/backlinks, save, task toggle)`
