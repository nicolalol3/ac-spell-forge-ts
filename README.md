# AC Spell Forge (TS)

**Write WotLK spells in TypeScript. Export `Spell.dbc` for AzerothCore. No raw DBC surgery.**

Public side project by a vibe coder — built **for fun**, not to prove anything to anyone.  
If it helps you, cool. If it breaks, open an issue — that's why it's public.

---

## Why this exists

AI assistants (and humans) are **terrible** at creating spells by editing `Spell.dbc` directly: hundreds of fields, bitmasks, implicit targets, linked DBC tables, trigger chains…

[TSWoW](https://github.com/tswow/tswow) solves this on **TrinityCore** with **datascripts**: TypeScript APIs like `std.Spells.create()` that compile to DBC + SQL.

Most of us run **AzerothCore** with years of custom modules and **don't want to migrate** to TSWoW.

This repo is a **sidecar**: we borrowed TSWoW's **datascript compiler only** (from their repack), wired it for headless/agent use, and ship the resulting `Spell.dbc` into our AC server + client patch.

We do **not** run TSWoW's worldserver. We do **not** use TSWoW livescripts.

---

## What it does (and doesn't)

| Works on AC | Does not |
|-------------|----------|
| New/edited **spells** via `Spell.dbc` | TSWoW **livescripts** (TC runtime) |
| Clone parent spell + patch in TS | Blind import of TSWoW **SQL** (TC schema) |
| Agent-friendly `run-build.cmd` | Full TSWoW server replacement |

### Why spells only (for now)?

TSWoW datascripts can also emit **Item**, **Creature**, **Quest**, **Class**, etc.  
For **AzerothCore** today:

- **DBC output** is portable (client + worldserver read the same files).
- **SQL output** targets **TrinityCore** table layout — not safe to import on AC without manual translation.
- **Livescripts** are TC-only.

So this forge is intentionally scoped to **spell DBC generation** — the one workflow we actually tested end-to-end on AC.

---

## Quick start

1. **Install TSWoW repack** into `forge/tswow-install/` — see [docs/SETUP.md](docs/SETUP.md)
2. **Copy** `forge/config.example.cmd` → `forge/config.local.cmd` and set your paths
3. **Copy** `datascripts/examples/*.ts` → `forge/tswow-install/modules/acforge/datascripts/`
4. **Sync** baseline DBC (always before building):

   ```bat
   forge\sync-dbc.cmd
   ```

5. **Build**:

   ```bat
   forge\run-build.cmd
   ```

6. **Deploy** `Spell.dbc` where you need it (server `dbc/`, client patch `DBFilesClient/`):

   ```bat
   forge\apply-spell-dbc.cmd "C:\path\to\DBFilesClient"
   ```

7. Restart worldserver. `.learn <id>` — IDs land in `forge/tswow-install/coredata/IDs.ts` after build.

One-time: `forge\extract-luaxml.cmd` if the build complains about missing luaxml.

---

## Repo layout

```
├── README.md
├── skill/                  # Cursor agent skill (English)
├── forge/                  # Headless wrapper scripts (this repo)
│   ├── run-build.cmd
│   ├── sync-dbc.cmd
│   ├── apply-spell-dbc.cmd
│   └── config.example.cmd
├── datascripts/examples/   # Example TypeScript spells
└── docs/SETUP.md
```

**Not included** (too large / machine-specific): TSWoW repack, `node_modules`, MySQL data, extracted DBC/luaxml. You install those locally.

---

## Cursor / AI workflow

See [`skill/SKILL.md`](skill/SKILL.md) for the agent skill.

Summary:

1. Run `sync-dbc.cmd` before every session (keeps `Spell.dbc` baseline current).
2. Write spells in TypeScript under `modules/acforge/datascripts/`.
3. Run `run-build.cmd`.
4. **Ask the human** where to copy the output `Spell.dbc` — don't assume paths.

---

## Credits & license

- Spell API & compiler: [TSWoW](https://github.com/tswow/tswow) (GPL-3.0)
- Wrapper scripts & docs in this repo: GPL-3.0 (see [LICENSE](LICENSE))

---

## Disclaimer

Experimental. Vibe-coded. Use at your own risk.  
Test on a copy of your DBC before overwriting production patches.
