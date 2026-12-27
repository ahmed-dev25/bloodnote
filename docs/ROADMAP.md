# Roadmap — Bloodnote

Scope philosophy: **ship a real daily driver in 1.0, then earn the right to add complexity.** Each phase ships independently with its own benchmarks and no regressions to the locked v1 feature set.

---

## v1.0 — Local-first Obsidian-compatible vault (LOCKED)

See [`SCOPE.md`](SCOPE.md). Windows x64, pure Blood, native `pkg/ui/win`, plain Markdown vault, live preview, wikilinks/backlinks, FTS, daily notes, tasks, command palette, sealed CLI + MCP, NSIS installer.

**Exit criteria:** all F1–F9 acceptance criteria in `SCOPE.md` pass; real users can switch from Obsidian with zero migration.

---

## v1.1 — "Switcher comfort"

Goal: remove the remaining friction for someone moving from Obsidian or another notes app.

| Feature | Notes |
|---|---|
| **Graph view** | Native GPU force-directed graph over `LinkIndex`; Obsidian's signature feature, cheap with our own `v.canvas` + D3D12 |
| **Importer CLI** | `bloodnote.com import notion|evernote|apple-notes DIR` — reads standard exports, writes plain Markdown + attachments; no cloud credentials |
| **WYSIWYG table editing** | Add row/column, cell navigation |
| **Templates** | Insert template file with `{{date}}` / `{{title}}` substitution |
| **Saved searches / named views** | Store queries in `%LOCALAPPDATA%\Bloodnote\views.json` |
| **Task views polish** | Group by file, sort by due date, filter by tag |

**Exit criteria:** graph view renders a 2,000-note vault at 60 fps; importer converts a real Notion export with attachments intact; no v1 benchmark regresses.

---

## v2.0 — Depth and extensibility

Goal: match Obsidian's higher-end workflows while staying native and sub-100 MB.

| Feature | Notes |
|---|---|
| **JSON Canvas viewer/editor** | Read/write Obsidian `.canvas` files (Tier-1 compatibility) |
| **Properties / table view** | Frontmatter-driven table view of notes (Notion-like database light) |
| **Advanced Markdown** | Math (LaTeX rendering), Mermaid via our own SVG layout, footnotes, callouts |
| **More embeds** | PDF page rendering, audio/video preview via native Windows media bridge |
| **Plugin API (capability-gated)** | Sandboxed Blood/WASM extensions with explicit `caps`; never full process access by default |
| **macOS + Linux ports** | Same pure-Blood core; `pkg/ui` Metal and Vulkan hosts (`pkg/ui/win` → `pkg/ui` shared draw code) |

**Exit criteria:** Tier-1 status in `awesome-obsidian-alternatives` (open any Obsidian vault without importer, JSON Canvas on roadmap/implemented); Windows/macOS/Linux parity on core features.

---

## v3.0 — Multi-device (conditional)

Goal: solve phone/PC without compromising privacy — **blocked until Blood's cryptography and TLS are audited.**

| Feature | Notes |
|---|---|
| **CRDT / local-first sync** | Only after crypto audit; or continue recommending folder-sync (OneDrive/Syncthing) |
| **Mobile shells** | iOS/Android via Blood native UI or `blood-native` |
| **Optional collaboration** | Shared vaults, tracked changes (MCP-agent edits as reviewable diffs) |

**Exit criteria:** audited crypto; independent security review; opt-in sync that never puts plaintext on third-party servers.

---

## Explicitly not on the roadmap

- Replacing Notion's full block-editor + real-time team database product (different product; would require WebView-class flexibility and years of work).
- Building our own cloud service or account system.
- Obsidian plugin compatibility (plugins target Chromium/Electron APIs; capability-gated native equivalents only).
