# Setup

> **AI agents:** use [AGENT-BOOTSTRAP.md](AGENT-BOOTSTRAP.md) instead — it includes automated TSWoW install and the full missing-parts manifest.

## Requirements

- Windows (TSWoW repack is Windows-first)
- WoW **3.3.5a** client (for one-time luaxml extraction)
- AzerothCore server with a `dbc/` folder
- ~2 GB disk for TSWoW repack extract
- Optional: Cursor + the included agent skill

**TSWoW does not like spaces in paths.** Use something like `C:\Games\WoW335` for the client.

## 1. Install TSWoW repack

**Automated (recommended):**

```powershell
powershell -ExecutionPolicy Bypass -File forge\scripts\install-tswow-repack.ps1
forge\scripts\verify-install.cmd
```

**Manual:**

1. Download the latest installer from [TSWoW releases](https://github.com/tswow/tswow/releases) (`tswow-installer-*.exe`).
2. Extract with 7-Zip (the `.exe` is a 7z archive — no admin needed) so the inner `tswow-install/` folder lands at:

   ```
   forge/tswow-install/
   ```

   You should see `forge/tswow-install/bin/`, `node_modules/`, `package.json`, etc.

3. Copy `forge/node.conf.example` → `forge/tswow-install/node.conf` and set `Default.Client` to your WoW folder.

## 2. Configure paths

```bat
copy forge\config.example.cmd forge\config.local.cmd
```

Edit `config.local.cmd`:

| Variable | Purpose |
|----------|---------|
| `WOW_CLIENT` | Folder with `Wow.exe` |
| `WOW_CLIENT_DATA` | Usually `%WOW_CLIENT%\Data` |
| `CLIENT_PATCH_DBC` | Loose patch `DBFilesClient` with your custom `Spell.dbc` |
| `AC_SERVER_DBC` | AzerothCore worldserver `dbc/` folder |

## 3. Install example datascripts

```bat
mkdir forge\tswow-install\modules\acforge\datascripts
xcopy /Y datascripts\examples\*.ts forge\tswow-install\modules\acforge\datascripts\
```

## 4. One-time luaxml extract

```bat
forge\extract-luaxml.cmd
```

## 5. First build

```bat
forge\sync-dbc.cmd
forge\run-build.cmd
```

Check `forge/tswow-install/coredata/IDs.ts` for assigned spell IDs.

## MySQL note

The repack starts a **local MySQL on port 3310** only during `run-build.cmd`.  
It does not touch your AC database on 3306. Windows Firewall may prompt once — localhost works without Allow on most setups.

## Troubleshooting

| Error | Fix |
|-------|-----|
| Missing `tswow-install` | Install repack (step 1) |
| Missing luaxml | Run `extract-luaxml.cmd` |
| `ER_BAD_DB_ERROR` on first run | Re-run `run-build.cmd` (auth DB bootstrap) |
| Spell not in client | Copy `dataset/dbc/Spell.dbc` to your client patch; restart client |
| Spell not on server | Copy to server `dbc/`; restart worldserver |
