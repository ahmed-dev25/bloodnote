# Architecture — Bloodnote

All code is **pure Blood**, compiled with pinned `0.0.23`, targeting `x86_64-pc-windows-msvc`.

## Layer diagram

```text
┌─────────────────────────────────────────────────────────────────┐
│  bloodnote.exe (GUI)  /  bloodnote.com (headless CLI + stdio MCP)     │
├─────────────────────────────────────────────────────────────────┤
│  app/       AppState, Msg, ui.app.run, panes, commands, themes  │
│  ui/        views (sidebar, editor view, backlinks, palette)    │
├─────────────────────────────────────────────────────────────────┤
│  vault/     folder scan/watch, atomic save, rename+link rewrite │
│  index/     bsqlite FTS5 index + LinkIndex + TaskIndex           │
│  md/        live-preview layout, wikilink resolution, frontmatter│
│  cli/ + mcp/  headless commands, stdio MCP (NO .Net capability) │
├─────────────────────────────────────────────────────────────────┤
│  Blood std + official packages: pkg/ui (win/D3D12/DirectWrite), │
│  pkg/md, bsqlite, image, watch, walk, pkg/verify                │
│  External: blood-wikilink v0.1.0 (caps: [])                     │
└─────────────────────────────────────────────────────────────────┘
```

## Verified Blood APIs to build on

Confirm exact signatures with `blood guide ui`, `blood guide std`, `blood guide effects`, `blood guide packages`, `blood guide testing` (offline cards built into the compiler).

| Need | Blood package / API |
|---|---|
| Native Windows window, D3D12, DirectWrite, a11y | `pkg/ui` → `pkg/ui/win`; `ui.app.run(title, w, h, state, draw, on)`; `ui.WindowHost` |
| Layout & widgets | `v.col` / `v.row` / `v.scroll` / `v.stack`, `v.text`, `v.button`, `v.field`, `v.image`, `v.canvas`, `v.editor` + `SharedDocument`, `ui.Cmds`, `col_rev` / `row_rev` for memoized long lists |
| UI tests & headless frames | `ui.FakeShell {}`, `ui.Window.headless(.Dark)` |
| Markdown parsing | `pkg/md` (CommonMark/GFM), `pkg/ui` rich text |
| Wikilinks, headings, block anchors | `github:raythurman2386/blood-wikilink@v0.1.0` — `parse_links`, `unclosed_link`, `headings`, `heading_offset`, `block_offset`, `jump_offset`; returns **byte offsets** into original source for in-place rewriting |
| Full-text index | `bsqlite` (SQLite FTS5), `sql` |
| File scan / watch / atomic I/O | `walk`, `watch`, `std.sys.Fs` (`write_atomic`) |
| Images (PNG/JPEG/WebP/GIF/BMP) | `std` `image` package |
| Invariants & fuzzing | `pkg/verify` (`verify.spec`, `verify.property`), `TempDir`, `MemFs` |

## Data model

All paths are relative to `VaultRoot` using `/` separators; on-disk bytes are never rewritten except on explicit user edit or rename-safe link update.

```text
VaultRoot        = absolute path chosen by user (never modified except user files)
VaultConfig      = { path, name, daily_folder, created_at }        # %LOCALAPPDATA%\Bloodnote\state.json
NoteRecord       = { path, mtime_ns, size, title, frontmatter, headings: [(u64,str)], links: [WikiLink], tasks: [TaskRecord] }
LinkIndex        = resolved_target (normalized path) -> [(source_path, start: u64, end: u64, is_embed: bool)]
TaskRecord       = { path, line, text, done: bool, due: Option<Date>, completed: Option<Date> }
SearchHit        = { path, score, snippet, byte_offset }
AppState         = { vaults, active_vault, tree, index, open_files, panes, theme, palette, selection }
```

**Resolution rule (Obsidian Tier-1 compatible):** index all vault paths alphanumerically; strip `.md` case-insensitively; resolve `[[target]]` by exact path, then shortest suffix match, then filename; when two homonyms exist, prefer the lowest-ranking and disambiguate on rename; aliases in sync with base filename are hidden in reading view.

## Capability and security model

Blood `caps` in `package.blood` / `Dep` bounds what host services code can even request:

| Component | Capabilities |
|---|---|
| `md`, `index` parsing, `wikilink`, `tasks` | `[]` (pure — no host access) |
| `vault`, `index` (SQLite) | `.Fs`, `.Db` |
| GUI app | `.Fs`, `.Stdio`, `.Env`, `.Clock`, `.Scheduler`, `.Db` — **never `.Net`** |
| `bloodnote.com` CLI + `vellum mcp` | `.Fs`, `.Stdio`, `.Env`, `.Clock`, `.Db` — **never `.Net`, never `.Process`** |

`scripts/check_seal.ps1` verifies the compiled CLI/MCP binary contains no network symbols and that `package.blood` grants no `.Net`. This makes the claim *"your agent can use your notes; nothing leaves your PC"* mechanically checkable rather than a promise.

No custom cryptography, TLS, accounts or network code in v1 (Blood's crypto/TLS are unaudited).

## Invariants to verify with `pkg/verify`

1. **Index consistency:** after any file event (create/modify/rename/delete), `SearchIndex` returns exactly the set of live notes matching a query; deleted or renamed-away paths never appear.
2. **Link integrity:** renaming or moving note `A` to `B` leaves zero unresolved links pointing to `A` that previously resolved to it.
3. **Atomic save:** a crash/interrupt during save leaves either the complete old bytes or the complete new bytes on disk — never a truncation.
4. **Wikilink round-trip:** `parse_links` offsets always land on UTF-8 boundaries and point at the original `[[`..`]]`; replacing ranges in reverse offset order preserves text outside links.
5. **Task parity:** toggling a checkbox in the UI flips exactly one byte (` ` ↔ `x`) in one `- [ ]` line on disk.

Property tests with shrinking on arbitrary Markdown fragments, UTF-8, CRLF, fences and inline code; model checking on the file-event state machine (create/modify/rename/delete interleavings).

## Windows-specific notes

From `anomalyco/blood` `docs/windows-bootstrap.md`:
- `x86_64-pc-windows-msvc` is native (no MinGW, no POSIX layer); `blood build` links with `lld-link.exe` against UCRT and embeds a manifest enabling UTF-8, long paths, and per-monitor DPI scaling.
- `pkg/ui/win/` provides Direct3D 12, DirectWrite and accessibility; `hema` proves this in production-shaped code.
- Toolchain needs LLVM/Clang 16+, VS Build Tools (C++ desktop + Windows 10/11 SDK), PowerShell 7. End users need none of this.
- Compiler auto-download does **not** work on Windows yet — install `0.0.23` explicitly with `install.ps1` and pin `toolchain: "0.0.23"`.
- `windows: Windows { icon, product, description, company, copyright }` in `package.blood` sets PE VERSIONINFO without `rc.exe` or `ffi`.

## Manifest draft (`package.blood`)

DRAFT — exact `Dep.caps`, `grants`, `allow_ffi` and `allow_callbacks` must be confirmed with `blood pkg add <name>` + `blood check` during M0. Do not assume this file compiles as written.

```blood
Package {
    name: "vellum"
    version: "0.1.0"
    entry: "vellum.main"
    caps: [.Fs, .Stdio, .Env, .Clock, .Scheduler, .Db]
    deps: [
        Dep { name: "ui", source: .Blood, allow_ffi: true, allow_callbacks: ["blood_ui_live_relayout_cb"] }
        Dep { name: "ui.app", source: .Blood, allow_ffi: true }
        Dep { name: "md", source: .Blood }
        Dep { name: "bsqlite", source: .Blood }
        Dep { name: "watch", source: .Blood }
        Dep { name: "walk", source: .Blood }
        Dep { name: "wikilink", source: .Git { url: "https://github.com/raythurman2386/blood-wikilink.git", tag: "v0.1.0" }, caps: [] }
    ]
    test_deps: [Dep { name: "verify", source: .Blood }]
    windows: Windows {
        product: "Bloodnote"
        description: "Local-first Obsidian-compatible notes"
        company: "Bloodnote"
        copyright: "MIT"
    }
}
```

`workspace.blood` pins the compiler for everyone:

```blood
Workspace {
    members: ["vellum"]
    toolchain: "0.0.23"
}
```
