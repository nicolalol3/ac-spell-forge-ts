# For AI agents — start here

If a human gave you **only** this repo link, read this file first.  
It explains what this project is, what is **not** in git, and how to bootstrap a working forge **from scratch** on Windows.

Human vibe-coder side project. For fun. Not a product pitch.

---

## What this repo is

A **sidecar spell forge** for **AzerothCore (WotLK 3.3.5a)**:

- Write spells in **TypeScript** (TSWoW datascript API)
- Run a headless build → get **`Spell.dbc`**
- Copy `Spell.dbc` into AC worldserver `dbc/` + client patch
- **Do not** migrate to TSWoW / TrinityCore

We use TSWoW only as a **compiler**. We never run TSWoW's game server.

---

## What is IN this git repo (small)

| Path | Purpose |
|------|---------|
| `forge/*.cmd`, `forge/agent-build.js` | Headless build wrapper around TSWoW |
| `forge/config.example.cmd` | Path template → copy to `config.local.cmd` |
| `forge/node.conf.example` | TSWoW config template |
| `datascripts/examples/` | Example `.ts` spells |
| `skill/SKILL.md` | Cursor agent skill (spell workflow) |
| `docs/SETUP.md` | Human-oriented setup |
| `docs/AGENT-BOOTSTRAP.md` | **Full autonomous setup playbook (read this next)** |

---

## What is NOT in git (you must install locally)

| Missing piece | Why not in git | Size (approx.) | How to get it |
|---------------|----------------|----------------|---------------|
| **TSWoW repack** (`forge/tswow-install/`) | ~200 MB, third-party binaries, `node_modules` | ~1–2 GB extracted | [TSWoW releases](https://github.com/tswow/tswow/releases) or run `forge/scripts/install-tswow-repack.ps1` |
| **WoW 3.3.5a client** | Blizzard game files, cannot redistribute | ~15 GB | User must own / provide client |
| **AzerothCore `dbc/` folder** | Server-specific, large binaries | ~50–100 MB | From user's AC server install |
| **Client patch `Spell.dbc`** | User's custom overlay | varies | User's loose MPQ patch folder |
| **MySQL data** (`coredata/database/`) | Runtime artifact | grows | Created automatically on first build |
| **Extracted luaxml** | Extracted from client MPQs | ~100 MB | One-time via `forge/extract-luaxml.cmd` |
| **Working `dbc/` inside dataset** | Build artifact | ~100 MB | Created by `sync-dbc.cmd` + `run-build.cmd` |

**You cannot build spells until `forge/tswow-install/` exists.**  
The wrapper scripts in git are useless without the TSWoW repack.

---

## Agent bootstrap checklist (order matters)

Do these steps yourself (do not ask the human to "go install TSWoW" unless a step fails).

### Phase 0 — Clone

```bat
git clone https://github.com/nicolalol3/ac-spell-forge-ts.git
cd ac-spell-forge-ts
```

### Phase 1 — Install TSWoW repack (required)

**Option A — automated (recommended for agents):**

```powershell
powershell -ExecutionPolicy Bypass -File forge\scripts\install-tswow-repack.ps1
```

**Option B — manual:** see [docs/AGENT-BOOTSTRAP.md](docs/AGENT-BOOTSTRAP.md) § TSWoW repack.

**Verify:**

```bat
forge\scripts\verify-install.cmd
```

Must print `OK` for `tswow-install`, `node.exe`, `wow data lib`.

### Phase 2 — Configure paths

1. Ask the human for (or discover on disk):
   - WoW 3.3.5a client folder (`Wow.exe`) — **no spaces in path** if possible
   - AzerothCore server `dbc/` folder
   - Client loose patch `DBFilesClient/` (where their custom `Spell.dbc` lives)
2. Create `forge/config.local.cmd` from `forge/config.example.cmd`
3. Copy `forge/node.conf.example` → `forge/tswow-install/node.conf`, set `Default.Client`

### Phase 3 — Install datascript module

```bat
mkdir forge\tswow-install\modules\acforge\datascripts
xcopy /Y datascripts\examples\*.ts forge\tswow-install\modules\acforge\datascripts\
```

### Phase 4 — One-time luaxml extract

```bat
forge\extract-luaxml.cmd
```

Skip if `forge/tswow-install/modules/default/datasets/dataset/luaxml_source/Interface/GlueXML/CharacterCreate.xml` already exists.

### Phase 5 — First successful build

```bat
forge\sync-dbc.cmd
forge\run-build.cmd
```

Read spell IDs: `forge/tswow-install/coredata/IDs.ts`

### Phase 6 — Deploy (ask human)

**Always ask** where to copy output `Spell.dbc`:

```bat
forge\apply-spell-dbc.cmd "PATH\TO\DBFilesClient"
```

Also copy to server `dbc/` if they want server-side. Restart worldserver.

---

## Spell creation workflow (after bootstrap)

1. `forge\sync-dbc.cmd` — **every session**, before editing spells
2. Write/edit `.ts` in `forge/tswow-install/modules/acforge/datascripts/`
3. `forge\run-build.cmd` — never pass `--client-only`
4. Read new IDs from `coredata/IDs.ts`
5. Ask human where to deploy `Spell.dbc`

API reference (after repack installed):  
`forge/tswow-install/bin/scripts/wow/wotlk/std/Spell/`

Tutorial: https://tswow.github.io/tswow-wiki-0.12/introduction/05-custom-spell/

---

## Scope limits (do not promise more)

| TSWoW can emit | Safe for AzerothCore today |
|----------------|----------------------------|
| `Spell.dbc` | **Yes** — this repo's purpose |
| Other `.dbc` (Item, Creature, …) | Possible in theory, not documented/tested here |
| World **SQL** | **No** — TrinityCore schema |
| **Livescripts** | **No** — TC runtime only |

---

## Common failures

| Symptom | Fix |
|---------|-----|
| `bundled node not found` | Install TSWoW repack (Phase 1) |
| Missing luaxml | `forge\extract-luaxml.cmd` |
| `ER_BAD_DB_ERROR` | Re-run `run-build.cmd` |
| Build OK but spell unchanged | You used `--client-only`; use default `run-build.cmd` |
| Windows Firewall mysqld popup | Localhost works without Allow; port **3310** only |
| Spaces in paths | TSWoW may refuse; use path without spaces for client |

---

## Full playbook

Details, extract commands, directory tree after install: **[docs/AGENT-BOOTSTRAP.md](docs/AGENT-BOOTSTRAP.md)**

Spell-only Cursor skill: **[skill/SKILL.md](skill/SKILL.md)**
