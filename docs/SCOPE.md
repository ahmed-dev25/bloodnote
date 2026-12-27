# Locked v1 Scope — Bloodnote 1.0

**Status: LOCKED.** Changes to this list require an explicit decision and an update to this file.

## Product principle

A normal person should be able to **point Bloodnote at their existing Obsidian vault folder** (or create a new folder anywhere) and have a complete, fast, clean daily note-taking experience **without exporting, importing, converting, or creating an account**.

- Plain `.md` files on disk are the only source of truth.
- No proprietary database for note content (a local SQLite FTS/cache index is allowed and rebuildable from files).
- `.obsidian/` and other hidden config folders are left untouched.
- External edits from OneDrive, Dropbox, Syncthing, Git or another editor are picked up live.

---

## F1 — Vault management (must have)

| ID | Requirement | Acceptance criterion |
|---|---|---|
| F1.1 | Open any existing local folder as a vault | Selecting a folder with 10,000 `.md` files indexes it without modifying any file; Obsidian vault opens as-is |
| F1.2 | Create a new vault in any chosen location | Creates folder + `Inbox.md`, today's daily note, `Templates/`; no required cloud service |
| F1.3 | Multiple vaults + recent list | Switch vaults from a picker; recent vaults persisted in `%LOCALAPPDATA%\Bloodnote\state.json` |
| F1.4 | Live external change handling | File add / modify / rename / delete / move from outside Bloodnote reflected in tree, index, and open editor within ~100 ms |
| F1.5 | Ignored paths | `.obsidian/`, `.git/`, `node_modules/`, and OS junk skipped by scanner |

## F2 — File CRUD (must have)

- Create note in root or any subfolder; create folder; rename note/folder; move note/folder (drag or command); delete note/folder.
- Rename/move updates `[[wikilinks]]` across the vault using `blood-wikilink` byte offsets (atomic, verified, no partial rewrites).
- Note title = filename; optional `title` in YAML frontmatter overrides display title.

## F3 — Live-preview Markdown editor (must have)

Clean, calm live-preview (Obsidian Live Preview / Typora feel): Markdown syntax fades away as you type; formatting renders in place.

Supported in v1:
- Headings `#`–`######`, bold, italic, strikethrough
- Ordered / unordered / nested lists
- Task checkboxes `- [ ]` / `- [x]` (click to toggle, writes to disk)
- Blockquotes, horizontal rules, inline code, fenced code blocks
- Standard links `[label](path)` and inline local images `![[pic.png]]` / `![](pic.png)` (PNG, JPEG, WebP, GIF, BMP via Blood's `image` package)
- Basic GFM tables (rendered; WYSIWYG table editing is v1.1)
- `[[` autocomplete popover over vault filenames
- Autosave with atomic write + 35 ms debounce, in-buffer undo/redo, crash recovery of unsaved buffer

## F4 — Wikilinks and backlinks (must have)

- Powered by `blood-wikilink` (`parse_links`, `unclosed_link`, `headings`, `jump_offset`, byte offsets).
- `[[target]]`, `[[target|alias]]`, `[[target#heading]]`, `[[#local]]`, `![[embed]]`.
- Short-path resolution with case-insensitive matching and duplicate-name disambiguation (Tier-1 Obsidian compatibility rule).
- Backlinks pane: list of notes linking to the current note, with surrounding context line; click to jump.
- Rename-safe: renaming or moving a note updates all incoming `[[links]]` across the vault.

## F5 — Instant search (must have)

- Full-text search over note bodies + filename search via `bsqlite` FTS5, incrementally updated on file events.
- Result list with title, path, and highlighted snippet; click to open at match.
- Support `tag:#foo` and simple quoted phrases.
- **Target: <10 ms over 10,000 notes** (measured, not assumed).

## F6 — Daily notes and tasks (must have)

- Daily note `YYYY-MM-DD.md` with one-click open / auto-create on launch (configurable folder).
- Global quick capture (`Ctrl+Shift+C` or tray/hotkey; v1 in-app command) appends to Inbox or daily note.
- Task aggregation from `- [ ]` / `- [x]` across the vault into **Inbox / Today / All** views.
- Due-date compatibility with Obsidian's Tasks plugin syntax (`📅 YYYY-MM-DD`, `✅ YYYY-MM-DD`) so existing vaults work unchanged.

## F7 — Interface and navigation (must have)

- Vault switcher, resizable folder-tree sidebar, editor pane, backlinks pane, status bar.
- Quick switcher by filename (`Ctrl+O`) and command palette (`Ctrl+P`), both fuzzy and instant.
- Two split panes, dark/light themes, keyboard-first shortcuts (see `UI_SPEC.md`).
- Smooth native rendering: no visible jank scrolling a 20,000-line note; see `UI_SPEC.md` for budgets.

## F8 — Headless CLI and local agent access (must have)

- `bloodnote.com` (console subsystem, same native binary as the GUI): `vaults`, `files`, `search`, `read`, `edit`, `backlinks`, `daily`.
- `vellum mcp` stdio MCP server: `vault_list`, `search`, `get`, `append`, `add_task`, `backlinks`.
- Compiled **without `.Net` capability**; `check_seal.ps1` verifies zero network symbols in the shipped CLI/MCP binary.
- Ships `AGENTS.md` + `skills/vellum/SKILL.md` for coding agents.

## F9 — Packaging (must have)

- MIT license, per-user NSIS installer (`%LOCALAPPDATA%\Programs\Bloodnote`), no admin rights, PATH entry, "Open folder with Bloodnote" context menu.
- No account, no telemetry, no update phone-home in v1.
- Published benchmark table against Obsidian on the same Windows machine, including losses.

---

## Explicitly OUT of v1 (non-goals)

These are **not** in 1.0. Do not let scope creep delay release:

| Feature | Phase |
|---|---|
| Graph view (force-directed note graph) | v1.1 |
| Notion / Evernote / Apple Notes importer CLI | v1.1 |
| WYSIWYG table editing, templates UI, saved searches | v1.1 |
| JSON Canvas / whiteboard, Obsidian `.canvas` viewer | v2.0 |
| Notion-style databases / drag-and-drop block editor | v2.0 (separate product axis) |
| Plugins, community themes, CSS snippets | v2.0 |
| LaTeX math, Mermaid diagrams, PDF/audio/video embeds | v2.0 |
| Built-in sync, E2EE, mobile apps, real-time collaboration | v3.0+ (Blood crypto/TLS currently unaudited) |

**Sync answer for v1 users:** put the vault folder in OneDrive, Dropbox, Syncthing, or iCloud. Bloodnote's live external-change handling makes folder-sync work without building a sync server.

---

## v1 acceptance criteria

1. A real Obsidian vault (≥2,000 notes, nested folders, `[[links]]`, frontmatter, images) opens read/write with no importer and zero `.obsidian/` modifications.
2. A normal day's workflow works end-to-end: open vault → search → edit with live preview → add task → open daily note → follow `[[link]]` → check backlinks → rename a note and verify links updated.
3. All locked invariants in `docs/ARCHITECTURE.md` pass `blood test`, including `pkg/verify` property/model checks.
4. Published benchmarks on Windows meet the targets in `docs/BENCHMARKS.md` — or explicitly document any miss with raw data.
5. Binary seal check passes (no `.Net` capability, no network symbols in CLI/MCP).
6. Clean NSIS install on a fresh Windows user profile, no admin prompt, app starts in <150 ms.
