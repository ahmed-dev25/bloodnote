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
- **Editor model (`editor_doc.blood`)**: `EditorDoc` over `ui.SharedDocument` + `v.editor`, single-writer edits through `ui.Scene.edit_document`, read-only mirror for persistence, insert/replace/type/delete/set_text, undo/redo, selection helpers.
- **Autosave model (`autosave.blood`)**: deterministic debounce state machine with property tests.
- **Preview renderer (`preview.blood`)**: pure Markdown block reader + inline flattening (wikilinks, aliases, links, bold/strike/code) with tests and a `pkg/verify` property.
- **CLI (`vellum.com`)**: `files`, `search`, `read`, `append`, `backlinks`, `tasks`, `daily`, `index`, `mcp`. Faster on large vaults: link resolution uses precomputed lowercase keys, FTS rebuilds run in one transaction (backlinks 28.5 s → 4.9 s, search 81.4 s → 7.1 s on 10k notes, still recorded as slow).
- **Sealed stdio MCP server**: `initialize`, `ping`, `tools/list`, `vault_list`, `search`, `get`, `append`, `add_task`, `backlinks`; no `.Net` capability or network symbols (`scripts/check_seal.ps1`).
- **Packaging & release tooling**: per-user NSIS installer (`packaging/vellum.nsi`, built as `dist\Vellum-0.1.0-setup.exe` 2.72 MB and silently installed/uninstalled on the dev laptop), `scripts/package.ps1`, GitHub Actions `ci.yml` and `release.yml` (SignPath Foundation signing wired for when the repo is public).
- **Benchmark harness**: `scripts/bench.ps1` generates a 10,000-note vault and a 60,000-line note, times the CLI, stores raw JSON in `bench/results/`; results and caveats in `docs/BENCHMARKS.md`.
- **Docs**: README, SCOPE, ROADMAP, ARCHITECTURE, UI_SPEC, IMPLEMENTATION_PLAN, BENCHMARKS, RISKS, REFERENCES, DISTRIBUTION, OPEN_SOURCE, STATUS, AGENTS.

### Known limitations

- Editor: no mouse click-to-caret, no IME composition for the multiline editor, codepoint (not UAX#29 cluster) stepping, no in-editor inline WYSIWYG styling/tables/images, `[[` suggestions are accepted by click (not Tab/Enter).
- Daily notes / tasks: GUI `Ctrl+D` opens an existing `Daily/` note (no auto-create or dedicated Tasks/Inbox/quick-capture screen yet).
- External changes use a 3 s rescan instead of a ~100 ms filesystem watcher.
- CLI `backlinks`/`tasks`/`search` over 10,000 notes are still slow per fresh process; comparator benchmarks (Obsidian, solomd, Lokus) and interactive UI timings are not measured.
- Installer has not been tried on a clean Windows profile or built in CI yet; releases are unsigned development builds until SignPath Foundation signing is configured; GitHub repo/remote, release, awesome-list PRs and launch post are deferred to the maintainer.
