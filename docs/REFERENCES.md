# Verified References

Every API and comparison in these docs was checked against these sources on 26 Dec 2026.

## Blood official

- [blood-lang.org](https://blood-lang.org) — language overview, incremental checks, model checking, effects, native UI
- [anomalyco/blood README (dev)](https://github.com/anomalyco/blood/blob/dev/README.md) — packages table, incremental check numbers, pre-alpha warning
- [docs/windows-bootstrap.md](https://github.com/anomalyco/blood/blob/dev/docs/windows-bootstrap.md) — Windows x86-64 native support, `pkg/ui/win` (Direct3D 12, DirectWrite, accessibility), install/build steps, manifest details
- [docs/guide/packages.md](https://github.com/anomalyco/blood/blob/dev/docs/guide/packages.md) — `package.blood`, `workspace.blood`, `caps`, `grants`, `toolchain`, Windows VERSIONINFO
- [docs/guide/ui.md](https://github.com/anomalyco/blood/blob/dev/docs/guide/ui.md) — `ui.app.run`, `v.col/row/scroll`, `v.editor`, `v.canvas`, `ui.Cmds`, `ui.FakeShell`, `ui.Window.headless`, manifest flags
- `blood guide <topic>` — offline reference cards shipped in the compiler (`language`, `ownership`, `effects`, `bytes`, `packages`, `concurrency`, `testing`, `ui`, `perf`, `ffi`, `style`, `naming`, `traps`, `upgrading`)

## Blood ecosystem building blocks

- [kapraran/hema](https://github.com/kapraran/hema) — native Windows Blood GUI, MIT, ~54 MB RAM, 57 µs SIMD search, 49 µs Markdown preview scroll frame, 63 µs full frame, 0.18 ms palette open, NSIS installer, `hema.exe`/`hema.com` pattern; **primary Windows foundation to study**
- [raythurman2386/blood-wikilink](https://github.com/raythurman2386/blood-wikilink) — MIT, `caps: []`, `parse_links`, `unclosed_link`, `headings`, `heading_offset`, `block_offset`, `jump_offset`, byte offsets, property/parity tests
- [raythurman2386/blood-frontmatter](https://github.com/raythurman2386/blood-frontmatter), [blood-mdblocks](https://github.com/msalexms/blood-mdblocks), [muninn-vault-lint](https://github.com/raythurman2386/muninn-vault-lint) — Markdown vault utilities
- [rassul-red/napkin-canvas](https://github.com/rassul-red/napkin-canvas) — pure-Blood HTML/CSS/GPU/PDF engine, 14 MB, MIT; honest benchmark methodology and WPT conformance reporting
- [isthisben/clot](https://github.com/isthisben/clot) — 385 KB native macOS Blood+ObjC app replacing a $229 / 200+ MB Electron recorder
- [neiii/awesome-blood](https://github.com/neiii/awesome-blood) — curated ecosystem index (submit via `projects.json`)

## Competing notes landscape (why this slot is open)

- [slimhk45/awesome-obsidian-alternatives](https://github.com/slimhk45/awesome-obsidian-alternatives) — Tier-1 Obsidian-vault-compatible criteria and stack survey
- [AppFlowy](https://github.com/AppFlowy-IO/AppFlowy) — 81.9k stars, Flutter + Rust backend, Notion alternative
- [solomd](https://github.com/zhitongblog/solomd) — 2.0k stars, Tauri/Rust (~15 MB installer), Typora/Obsidian alternative
- [Lokus](https://github.com/lokus-ai/lokus) — 858 stars, Rust + Tauri, Obsidian-compatible, Windows installer, FCL license
- [swarmvault](https://github.com/swarmclawai/swarmvault) — 750 stars, local-first LLM wiki / Obsidian alternative
- [thought-desk](https://github.com/kusule1351-hue/thought-desk) — 355 stars, Rust + Tauri, reports ~115 MB RAM
- [Vaultite](https://github.com/Vaultite/vaultite) — 296 stars, local-first Markdown knowledge base

Key takeaway: no pure-native, zero-WebView, Obsidian-vault-compatible Windows app exists in Blood (or Rust without Tauri).
