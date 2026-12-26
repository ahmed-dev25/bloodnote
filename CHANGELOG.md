# Changelog

All notable changes to Vellum. Format follows [Keep a Changelog](https://keepachangelog.com/); versions use [SemVer](https://semver.org/).

## [0.1.0] - Unreleased (development snapshot)

### Added

- **Vault engine (pure Blood 0.0.23)**: Obsidian-compatible vault keys, path normalisation, short-path resolution, frontmatter parsing, Obsidian Tasks (`- [ ]` / `- [x]`, `📅` / `✅` dates, toggle), wikilink index/backlinks/rename rewrite (`blood-wikilink`), search query parser (tags, phrases, fuzzy, snippets), SQLite FTS5 index store, atomic note writes.
- **Native Windows GUI (`vellum.exe`, D3D12/DirectWrite via `pkg/ui`)**: loads a real vault folder (launch argument, default `examples/demo-vault`); sidebar of note titles; editable per-line body fields; Done/Reopen buttons on task lines; backlinks pane (`Ctrl+\`); `Ctrl+D` daily-note jump; `Ctrl+S` atomic save plus 600 ms autosave debounce; dark/light theme; command palette (`Ctrl+P`) with live search, vault path field, "Open vault", persisted recent vaults (`%LOCALAPPDATA%\Vellum\recent.txt`) and an in-app folder browser.
- **Multiline editor core (`editor_doc.blood`)**: `EditorDoc` built on `ui.SharedDocument` + `v.editor`, single-writer edits through `ui.Scene.edit_document`, read-only mirror for persistence, insert/replace/set_text, undo/redo, `[[` link suggestions and caret-aware completion. Tested with native headless `ui.Scene` tests.
- **Autosave model (`autosave.blood`)**: deterministic debounce state machine with property tests; wired into GUI state.
- **Folder picker model (`picker.blood`)**: Windows/POSIX parent/join helpers, visible-subfolder listing, enter/up/jump navigation; MemFs-tested; wired into the palette.
- **CLI (`vellum.com`)**: `files`, `search`, `read`, `append`, `backlinks`, `tasks`, `daily`, `index`, `mcp`.
- **Sealed stdio MCP server**: `initialize`, `ping`, `tools/list`, `vault_list`, `search`, `get`, `append`, `add_task`, `backlinks`; no `.Net` capability or network symbols (`scripts/check_seal.ps1`).
- **Packaging & release tooling**: per-user NSIS installer script (`packaging/vellum.nsi`), `scripts/package.ps1` (optional signtool, installer, `SHA256SUMS.txt`), GitHub Actions `ci.yml` (Windows + Linux Docker) and `release.yml` (tag → build → SignPath Foundation signing when configured → GitHub Release).
- **Benchmark harness**: `scripts/bench.ps1` generates a 10,000-note vault and a 60,000-line note, times the CLI, and stores raw JSON in `bench/results/`; first measured results and caveats in `docs/BENCHMARKS.md`.
- **Docs**: README, SCOPE, ROADMAP, ARCHITECTURE, UI_SPEC, IMPLEMENTATION_PLAN, BENCHMARKS, RISKS, REFERENCES, DISTRIBUTION, OPEN_SOURCE, STATUS, AGENTS.

### Known limitations

- The launched `ui.app.run` window edits one line per text field; the multiline `v.editor`/`SharedDocument` editor is implemented and tested against `ui.Scene` but not yet hosted by the app runner.
- The NSIS installer (`dist\Vellum-0.1.0-setup.exe`, 2.72 MB) was built and silently installed/uninstalled on the dev laptop; it has not yet been tried on a clean Windows profile or as a CI-built artifact.
- Releases are unsigned development builds until SignPath Foundation signing is configured.
- CLI `backlinks`/`search` over 10,000 notes are slow (see `docs/BENCHMARKS.md`).
