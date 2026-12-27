# Risks and Mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| **Blood is pre-alpha (`0.0.23`)** — breaking compiler/std changes before 1.0 | High | Pin `toolchain: "0.0.23"` in `workspace.blood`, pin `package.lock`, upgrade deliberately with `blood guide upgrading` + `api-diff.txt`; keep commits small |
| **Windows `pkg/ui` marked experimental** — desktop UI suites passed on an earlier compiler, not re-run after std-store rewrite | High | M0 proves a real native window on this laptop before app code; follow `kapraran/hema` (working Blood 0.0.23 Windows GUI); report bugs upstream early |
| **Compiler auto-download doesn't work on Windows** | Medium | Install `0.0.23` explicitly via `install.ps1`; document exact prerequisites in M0; don't rely on `BLOOD_TOOLCHAIN_AUTO` |
| **"Entire Obsidian/Notion" expectation** | High | `SCOPE.md` locks v1 to Obsidian-style vault; graph/canvas/databases/plugins/sync explicitly deferred in `ROADMAP.md`; say so in README and release post |
| **No sync / mobile in v1** | Medium | Recommend putting the vault in OneDrive/Dropbox/Syncthing; make external-change handling (M1) rock-solid; no custom server or crypto |
| **Blood crypto/TLS unaudited** | High (security) | Zero network code, zero custom crypto in v1; CLI/MCP compiled without `.Net` capability and checked by `check_seal.ps1` |
| **Obsidian vault compatibility edge cases** (`.obsidian/`, `.canvas`, homonym links, plugins, embeds) | Medium | Implement Tier-1 short-path resolution rules from `awesome-obsidian-alternatives`; property-test wikilink fixtures; ignore rather than corrupt unknown metadata |
| **File-watcher races on Windows / cloud-sync tools** | Medium | 35 ms debounce, compare mtime+size+hash, never overwrite a dirty buffer; crash-recovery snapshot; model-check event interleavings |
| **Writing rich WYSIWYG widgets from scratch in a young UI toolkit** | Medium | Start with clean live-preview + `v.editor`/`SharedDocument` + `v.canvas`; follow `ui.FakeShell` headless tests; keep Notion-style blocks out of v1 |
| **Smaller library ecosystem than Rust** | Medium | Reuse official `pkg/ui`, `pkg/md`, `bsqlite`, `image`, `watch`, `walk`, `verify` + MIT `blood-wikilink`; contribute missing small packages upstream |
| **Windows Smart App Control / SmartScreen blocks unsigned binaries** (dev laptop and end users) | High for shipping | Sign installer + `bloodnote.exe` + `bloodnote.com` in CI **free via SignPath Foundation** (or an EV / Azure Trusted Signing cert); keep unsigned builds labelled dev-only; see [`DISTRIBUTION.md`](DISTRIBUTION.md). Dev laptop keeps SAC on: full native suite runs on Linux in Docker (`scripts/test-docker.ps1`); GUI verification needs a signed build or a non-SAC VM |
| **Benchmark skepticism / hype backlash** | Medium | Publish raw data, methodology, losses and short-run caveats; never claim unmeasured numbers (see `BENCHMARKS.md`) |

## Kill criteria

If M0 cannot produce a stable native window on Windows with Blood `0.0.23`, stop and evaluate `hema` as a base (fork/contribute) or switch to Rust + egui/wgpu before investing in M2+. Do not push into M4 on an unstable UI foundation.
