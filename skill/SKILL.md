---
name: ts-spell-creator-ac
description: >
  Create WotLK spells for AzerothCore using the AC Spell Forge (TSWoW datascripts to Spell.dbc).
  Use when the user asks to create, modify, or clone custom spells, spell.dbc, datascripts,
  or mentions ac-spell-forge-ts / AC spell forge / TSWoW spell tool.
  If only given a GitHub link, read AGENTS.md in the repo root first to bootstrap from scratch.
---

# TS Spell Creator for AzerothCore

Companion to general AzerothCore modding skills. Use **this** skill for spells; use AC/C++ skills for modules, NPC SQL, addons.

## First time / only a repo link?

**Read `AGENTS.md` in the repo root before anything else.**

That file explains:
- What is **in git** (wrapper scripts only) vs **not in git** (TSWoW repack ~2 GB, client, DBCs)
- How to run `forge/scripts/install-tswow-repack.ps1` to download TSWoW automatically
- Full bootstrap checklist through first successful build

Deep playbook: `docs/AGENT-BOOTSTRAP.md`

## Project

https://github.com/nicolalol3/ac-spell-forge-ts

## Bootstrap (agent runs this)

```powershell
git clone https://github.com/nicolalol3/ac-spell-forge-ts.git
cd ac-spell-forge-ts
powershell -ExecutionPolicy Bypass -File forge\scripts\install-tswow-repack.ps1
forge\scripts\verify-install.cmd
```

Then create `forge/config.local.cmd` from example (ask human for WoW client, AC dbc, client patch paths).

```bat
copy forge\node.conf.example forge\tswow-install\node.conf
mkdir forge\tswow-install\modules\acforge\datascripts
xcopy /Y datascripts\examples\*.ts forge\tswow-install\modules\acforge\datascripts\
forge\extract-luaxml.cmd
forge\sync-dbc.cmd
forge\run-build.cmd
```

## Mandatory spell workflow (after bootstrap)

### 1. Sync baseline (every session)

```bat
forge\sync-dbc.cmd
```

### 2. Write datascript

`forge/tswow-install/modules/acforge/datascripts/*.ts`

```ts
import { std } from "wow/wotlk";
export const MY_SPELL = std.Spells.create("acforge", "my-id", PARENT_SPELL_ID);
```

### 3. Build

```bat
forge\run-build.cmd
```

Never `--client-only`. IDs: `forge/tswow-install/coredata/IDs.ts`

### 4. Ask user where to deploy

```bat
forge\apply-spell-dbc.cmd "THEIR_PATH"
```

### 5. Restart worldserver, `.learn <id>`

## Scope

**Spells only** for AC. TSWoW SQL and livescripts are not portable.

## References

- `AGENTS.md`, `docs/AGENT-BOOTSTRAP.md`
- https://tswow.github.io/tswow-wiki-0.12/introduction/05-custom-spell/
