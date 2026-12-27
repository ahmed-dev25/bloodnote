# Bloodnote skill (for coding agents)

Bloodnote is a local-first, Obsidian-compatible Markdown notes app for Windows written in pure Blood.
Its vault is a plain folder of `.md` files; Bloodnote never rewrites `.obsidian/`, `.git/` or unknown
metadata folders. Agents can work with a Bloodnote vault headlessly through `bloodnote.com` (CLI) or the
sealed stdio MCP server — both have **no network capability** (no `.Net`, verified by
`scripts/check_seal.ps1`).

## When to use this skill

- The user asks you to search, read, create, edit, or organize notes in a local Markdown/Obsidian-style vault.
- You need backlinks, tasks (`- [ ]` / `- [x]`, Obsidian Tasks dates `📅`/`✅`/`??`/`?`), or a daily note `Daily/YYYY-MM-DD.md`.
- You want to rename/move a note without leaving dangling `[[wikilinks]]`.

## CLI (`bloodnote.com`)

```text
bloodnote.com vaults   [data-dir]                                list recent vaults (state.json + recent.txt)
bloodnote.com files    <vault>                                   list note keys (vault-relative, no .md)
bloodnote.com read     <vault> <key>                             print a note
bloodnote.com append   <vault> <key> <text...>                   append a line (creates the note)
bloodnote.com edit     <vault> <key> <line> <expect|-> <text...> replace 1-based line if it contains <expect>
bloodnote.com rename   <vault> <old key> <new key>               rename/move + rewrite [[links]] in all notes
bloodnote.com delete   <vault> <key>                             delete a note
bloodnote.com mkdir    <vault> <folder>                          create a folder (parents included)
bloodnote.com rmdir    <vault> <folder>                          delete a folder tree (notes and attachments)
bloodnote.com rename-folder <vault> <old folder> <new folder>    rename/move a folder + rewrite [[links]] inside
bloodnote.com search   <vault> <query...>                        FTS5 search; supports tag:#foo and "quoted phrases"
bloodnote.com backlinks <vault> <key>                            notes linking to <key>
bloodnote.com tasks    <vault> [today YYYY-MM-DD]                open tasks, optionally due on/before today
bloodnote.com daily    <vault> <YYYY-MM-DD>                      create/open Daily/<date>.md and print its key
bloodnote.com index    <vault>                                   rebuild the search index, print notes indexed
bloodnote.com mcp      <vault>                                   stdio MCP server (JSON-RPC) for this vault
```

Notes:

- Keys are POSIX-style vault-relative paths without extension (`Projects/Kickoff`). Names are matched
  case-insensitively; `[[Note]]` links resolve exact → shortest suffix → filename.
- `edit` is line-anchored: pass the current text you expect on that line (or `-` to skip the guard).
  A stale guard returns exit code 1 and changes nothing — re-read the note and retry.
- Prefer `edit` over `append` when changing existing content; prefer `rename` over deleting + recreating
  so wikilinks stay valid.

## MCP server

Run `bloodnote.com mcp <vault>` and speak JSON-RPC 2.0 over stdin/stdout (`initialize`, `tools/list`,
`tools/call`). Tools: `vault_list`, `search`, `get`, `append`, `add_task`, `backlinks`, `list_tasks`,
`daily_note`, `rename_note`, `delete_note`, `create_folder`, `rename_folder`, `delete_folder`.
`rename_note` accepts a folder path in `new_key` (move) and rewrites wikilinks; folder names inside
`.obsidian`, `.git`, dotfiles and `node_modules` are refused by the folder tools.
The vault path is fixed by the process argument; the server cannot reach the network.

## Safety rules

- Only touch `.md` files in the vault folder; never modify `.obsidian/`, `.git/`, `node_modules/`.
- Keep edits small and verifiable: read → edit with a guard → read again.
- Ask before deleting notes or renaming folders.
- Respect the user's frontmatter and tags; `title` in frontmatter overrides the filename for display.
