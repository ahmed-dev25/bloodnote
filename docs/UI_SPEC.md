# UI Spec — Bloodnote 1.0

Goal: **clean, calm, unmistakably fast.** Obsidian's workflow, native Windows speed, no Chromium chrome. Think a well-typeset paper notebook with a quiet dark mode — not a dashboard.

## Layout

```text
┌──────────────────────────────────────────────────────────────────────────┐
│  Bloodnote   [vault ▾]          [Search…            ]        [⌘P]   ─ □ ×   │  title/command bar
├──────────────┬───────────────────────────────────────────┬───────────────┤
│  VAULT       │                                           │  BACKLINKS    │
│  ─────────   │                                           │  ──────────   │
│  ☰ Daily     │                                           │  3 mentions   │
│  ☰ Inbox     │            LIVE-PREVIEW EDITOR            │  • Note A…    │
│  ☰ Tasks     │                                           │  • Note B…    │
│  ─────────   │     # Meeting notes                       │               │
│  ▾ Folder    │                                           │               │
│    Note A    │     A clean paragraph with **bold**,      │               │
│    Note B    │     a [[wikilink]], and - [ ] a task.      │               │
│  ▾ Archive   │                                           │               │
│    …         │                                           │               │
├──────────────┴───────────────────────────────────────────┴───────────────┤
│  1,204 notes  ·  indexed in 0.4 s  ·  saved 12:41  ·  UTF-8  ·  Ln 14    │  status bar
└──────────────────────────────────────────────────────────────────────────┘
```

- **Title/command bar:** vault switcher dropdown, global instant search box, command palette button.
- **Left sidebar (resizable, collapsible `Ctrl+B`):** pinned views (Daily, Inbox, Tasks), folder tree with inline create/rename/move/delete, recent vaults at bottom.
- **Center:** one or two split panes (`Ctrl+\`), live-preview Markdown editor. No ribbon, no toolbar clutter.
- **Right pane (collapsible):** backlinks with context lines + outgoing links.
- **Status bar:** note/index count, save state, cursor position, theme toggle.

## Visual style

- **Themes:** `Light` (warm paper `#FAF9F6`, ink `#1F1E1C`, subtle border `#E6E3DC`) and `Dark` (near-black `#141414`, bone white `#EDEBE6`, border `#2A2A2A`). One restrained crimson accent (`#C4122F`) only for active selection / wikilinks / task check.
- **Typography:** Windows system DirectWrite font (Segoe UI Variable Text / system UI) for chrome; a clean monospace for code blocks. Generous line height (~1.6), readable measure (~760 px centered in wide panes).
- **Motion:** minimal and mechanical — fade 80–120 ms for popovers, no springy bounce, no heavy blur. `ui.Style.transition` / `w.prefer(.Reduced)` respected.
- **Empty states:** a new vault opens on today's daily note with a short starter hint, never a blank void.

## Live-preview behavior

- Markdown syntax is present in the buffer (files are plain `.md`) but renders in place: `#` becomes larger text, `**bold**` renders bold, `- [ ]` becomes a clickable checkbox, `[[Target]]` becomes a tinted clickable link, inline image syntax displays the image.
- Clicking a rendered element puts the caret at its exact source byte offset (`blood-wikilink` and `pkg/md` offsets).
- Typing `[[` opens an instant fuzzy autocomplete over vault note names; `Enter` inserts `[[Target]]`, `Tab` accepts alias.
- `v.editor` + `SharedDocument` owns the text buffer; `v.canvas` draws live-preview blocks; `col_rev`/`row_rev` memoize long lists so scrolling stays flat.

## Keyboard map (v1)

| Shortcut | Action |
|---|---|
| `Ctrl+P` | Command palette (everything: commands, notes, settings) |
| `Ctrl+O` | Quick switcher (filename fuzzy) |
| `Ctrl+N` | New note (in current folder) |
| `Ctrl+Shift+N` | New folder |
| `F2` | Rename selected note / folder |
| `Ctrl+Shift+C` | Quick capture to Inbox |
| `Ctrl+D` | Open today's daily note |
| `Ctrl+B` | Toggle sidebar |
| `Ctrl+\` | Split pane (max 2 in v1) |
| `Ctrl+W` | Close pane |
| `Ctrl+F` | Find in current note |
| `Ctrl+Shift+F` | Search across vault (focus global search) |
| `Ctrl+S` | Force save (autosave is on; no dialog) |
| `Esc` | Close popover / palette |

## Smoothness budgets (measured, not assumed)

| Interaction | Budget | Evidence basis |
|---|---|---|
| Cold start to interactive window | <150 ms | `hema` native startup; no WebView2 boot |
| Full frame (sidebar + editor + backlinks) | <1 ms | `hema` measured 63 µs |
| Scroll frame on 20,000-line note | <1 ms | `hema` measured 49 µs on 22k-line Markdown preview |
| Command palette open / fuzzy-filter 5,000 entries | <1 ms | `hema` measured 0.18 ms / 0.26 ms |
| Search 10,000 notes | <10 ms | `bsqlite` FTS5 + SIMD filter (target, verify in M2) |
| Index 5 MB / 60,000-line note | <10 ms | `hema` measured 2.33 ms open + line-index |
| Idle RAM | 35–60 MB | `hema` measured ~54 MB |
| Installed app size | 5–15 MB | no Chromium/WebView2 payload |

Test regression guard: `blood test` includes `ui.FakeShell` / `ui.Window.headless(.Dark)` frame tests asserting `std.perf.heap_allocs()` stays flat after warmup (per `blood guide ui`).
