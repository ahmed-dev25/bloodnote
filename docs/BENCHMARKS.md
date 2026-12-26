# Benchmark Protocol — Vellum

**No numbers are claimed until measured.** Fill this table from real runs on the target Windows PC in M7 and keep the raw JSON alongside it. Publish where Vellum *loses* — that's what makes the table credible.

## Environment to record

- Windows version/build, CPU, RAM, disk (SSD/HDD), display refresh rate
- Blood compiler version (`0.0.23`), Vellum commit SHA, comparator versions
- Power mode, other running apps, load average, warm vs cold filesystem cache

## Fixtures (generate with `scripts/gen_fixtures.ps1`)

| Fixture | Shape |
|---|---|
| Small vault | 20 notes, 2 folders, 40 links |
| Real vault | 2,000 notes, nested folders, frontmatter, `[[links]]`, local images |
| Large vault | **10,000 notes**, ~80 MB total, 20,000 cross-links |
| Long note | 5 MB / 60,000 lines of Markdown |
| Graph stress (v1.1) | 2,000 nodes / 12,000 edges |

## Measurements (median of 3 runs each)

| Metric | How to measure | Target | Vellum | Obsidian | solomd | Lokus |
|---|---|---|---:|---:|---:|---:|
| Installed app size | Folder size after installer, excluding user data | 5–15 MB | TBD | TBD | TBD | TBD |
| Idle RAM (2,000-note vault) | Working set after 60 s idle | 35–60 MB | TBD | TBD | TBD | TBD |
| Cold start to interactive | Process start → first drawn frame | <150 ms | TBD | TBD | TBD | TBD |
| Search 10,000 notes | Keystroke → results drawn | <10 ms | TBD | TBD | TBD | TBD |
| Full frame (sidebar+editor+backlinks) | `blood bench` / frame timer | <1 ms | TBD | TBD | TBD | TBD |
| Scroll frame, 60,000-line note | `blood bench` | <1 ms | TBD | TBD | TBD | TBD |
| Command palette open + filter 5,000 | Input → frame | <1 ms | TBD | TBD | TBD | TBD |
| Index 5 MB note | File change → index updated | <10 ms | TBD | TBD | TBD | TBD |
| Full reindex 10,000 notes | Cold vault open → searchable | document | TBD | TBD | TBD | TBD |

## Rules

1. Same machine, same power settings, same fixture folder, interleaved runs.
2. Measure comparable operations honestly: if a comparator lazy-loads, say so; if Vellum excludes a feature a comparator has, say so.
3. `blood bench` gives in-process numbers; include process startup and GPU presentation separately.
4. Save raw results in `bench/results/<date>-<machine>.json` and link from the release notes.
5. **Never substitute extrapolated numbers for measured ones.** Targets in this document are goals, not results.
