---
name: ts-spell-creator-ac
description: >
  Create WotLK spells for AzerothCore using the AC Spell Forge (TSWoW datascripts to Spell.dbc).
  Use when the user asks to create, modify, or clone custom spells, spell.dbc, datascripts,
  or mentions ac-spell-forge-ts / AC spell forge / TSWoW spell tool.
---

# TS Spell Creator for AzerothCore

Companion to general AzerothCore modding skills. Use **this** skill for spells; use AC/C++ skills for modules, NPC SQL, addons.

## Why this exists

AI is bad at raw `Spell.dbc` editing. We don't migrate AC → TSWoW. We use TSWoW's **datascript compiler** as a sidecar: TypeScript in, `Spell.dbc` out, deploy to AzerothCore.

## Project root

Clone https://github.com/nicolalol3/ac-spell-forge-ts and configure `forge/config.local.cmd`.

## Mandatory workflow

### 1. Sync baseline (every session)

```bat
forge\sync-dbc.cmd
```

Loads full server DBC set + overlays client patch `Spell.dbc` (user's latest custom file).

### 2. Write datascript

Copy examples from `datascripts/examples/` into `forge/tswow-install/modules/acforge/datascripts/`.

```ts
import { std } from "wow/wotlk";

export const MY_SPELL = std.Spells.create("acforge", "my-id", PARENT_SPELL_ID);
MY_SPELL.Name.enGB.set("...");
```

Clone-from-parent is the recommended pattern.

### 3. Build (agent runs this)

```bat
forge\run-build.cmd
```

Do **not** use `--client-only` (skips server dataset DBC).  
IDs: `forge/tswow-install/coredata/IDs.ts`

### 4. Ask user where to deploy

**Never** auto-copy without asking. User picks destination:

```bat
forge\apply-spell-dbc.cmd "THEIR_CHOSEN_PATH"
```

Typical targets: client `DBFilesClient/`, server `dbc/`.

### 5. Remind to restart worldserver and `.learn <id>`

## Scope

**Spells only** for AC: DBC is portable; TSWoW SQL and livescripts are not.

## References

- Repo README and `docs/SETUP.md`
- TSWoW spell tutorial: https://tswow.github.io/tswow-wiki-0.12/introduction/05-custom-spell/
