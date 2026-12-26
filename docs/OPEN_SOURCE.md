# Open-source hygiene

This repo is intended to be public (MIT). The root [`.gitignore`](../.gitignore) separates public project files from local/private data.

## Public (safe to commit)

- `*.blood` source, `workspace.blood`, `package.blood`, `package.lock`
- `scripts/`, `skills/`, `bench/` harness and raw benchmark JSON
- `README.md`, `AGENTS.md`, `LICENSE`, `docs/*.md`, `THIRD-PARTY-NOTICES.md`

## Ignored (never commit)

| Category | Patterns |
|---|---|
| Local vaults / personal notes | `/vault/`, `/vaults/`, `/notes/`, `/local/`, `/private/`, `/personal/`, `/scratch/`, `/_local/`, `**/.obsidian/**`, `*.local.md`, `*.private.md`, `YYYY-MM-DD.md` |
| App runtime state | `state.json`, `recovery/`, `*.sqlite`, `index.db*`, `config.json`, `recent.json`, `cache/` |
| Secrets & signing | `.env*`, `*.pfx`, `*.p12`, `*.key`, `*.pem`, `*.token`, `credentials.*`, `signing.json` |
| Toolchain & build outputs | `blood-0.0.23-windows-x86_64.zip`, `*.exe`, `*.com`, `*.dll`, `*.pdb`, `/target/`, `/dist/`, `/tools/`, `/.blood/` |
| IDE / OS scratch | `.vscode/`, `.idea/`, `Thumbs.db`, `Desktop.ini`, `*.bak`, `*.tmp`, `*.log` |

## Before every push

```powershell
git status --short
git status --ignored --short        # confirm nothing private is staged
git check-ignore -v path\to\file    # test a specific file
git diff --cached --stat
```

If a secret was ever committed, **rotate it first**, then remove it with `git filter-repo` — deleting in a new commit is not enough.

## Never include

- A real user's vault, notes, attachments or search index
- Signing certificates / passwords / API keys / tokens
- Downloaded Blood compiler archives or built binaries (publish those as GitHub Release assets instead)
- Machine-specific paths or telemetry in benchmark fixtures
