# AGENTS.md — Bloodnote

Rules for any coding agent working in this repository. Read `docs/SCOPE.md`, `docs/ARCHITECTURE.md` and `docs/IMPLEMENTATION_PLAN.md` before writing code.

## Locked constraints

1. **Pure Blood**, pinned `toolchain: "0.0.23"` in `workspace.blood`. No Rust, no Electron, no Tauri, no WebView2, no JavaScript.
2. **Windows x64 first** (`pkg/ui/win`: D3D12 + DirectWrite).
3. **Plain Markdown files in a user-chosen folder** are the only source of truth. Never invent a proprietary document format; never modify `.obsidian/`, `.git/`, or unknown metadata folders.
4. **No `.Net` capability** in `package.blood`, `Dep.caps`, or `grants` for the CLI/MCP binaries. No custom crypto or TLS (unaudited in Blood). `scripts/check_seal.ps1` must pass.
5. **v1 scope is locked** in `docs/SCOPE.md`. Do not add graph view, canvas, databases, plugins, sync, or importers to v1. Put new ideas in `docs/ROADMAP.md`.

## Workflow

```powershell
blood guide ui          # exact pkg/ui signatures
blood guide packages    # caps / grants / deps
blood guide testing     # test blocks, TempDir, MemFs, verify
blood check
blood test
blood lint
blood build vellum.main -o bloodnote.exe
```

- Verify exact signatures with `blood guide` and `blood show` before writing code; never guess a Blood API.
- Keep `draw` repeatable and allocation-flat; use `col_rev`/`row_rev` for long lists; test with `ui.FakeShell` / `ui.Window.headless(.Dark)`.
- Every parser gets property tests with shrinking (`pkg/verify`); every state machine (file events, link index, atomic save) gets model-checked invariants.
- Never fabricate benchmark numbers. Record real measurements in `docs/BENCHMARKS.md` with raw results saved in `bench/results/`.
- Use Conventional Commits (`feat:`, `fix:`, `test:`, `docs:`, `chore:`).
