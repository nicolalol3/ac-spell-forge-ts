/**
 * Headless TSWoW datascript runner for agents / CI.
 * Run via forge/run-build.cmd from the forge directory.
 */
'use strict';

const path = require('path');
const fs = require('fs');

const INSTALL = path.join(__dirname, 'tswow-install');
process.chdir(INSTALL);

const forceFlags = [
    '--ipaths=./',
    'server-mode',
    'noclient',
    'nowatch-strict',
    'norealm',
    'noac',
];
for (const f of forceFlags) {
    if (!process.argv.includes(f)) process.argv.push(f);
}

const buildArgs = process.argv
    .slice(2)
    .filter(a => !forceFlags.includes(a) && !a.startsWith('--ipaths='));
if (buildArgs.length === 0) {
    buildArgs.push('--no-shutdown');
}

function ensureSkipExtractDirs(datasetPath) {
    for (const d of ['maps', 'vmaps', 'Buildings']) {
        const p = path.join(datasetPath, d);
        if (!fs.existsSync(p)) fs.mkdirSync(p, { recursive: true });
    }
    const luaCheck = path.join(
        datasetPath, 'luaxml_source', 'Interface', 'GlueXML', 'CharacterCreate.xml'
    );
    if (!fs.existsSync(luaCheck)) {
        throw new Error(
            `Missing luaxml_source. Run forge/extract-luaxml.cmd once. Expected: ${luaCheck}`
        );
    }
}

async function main() {
    const runtime = path.join(INSTALL, 'bin', 'scripts', 'runtime');
    const { term } = require(path.join(runtime, 'util', 'Terminal'));
    const { mysql, Connection } = require(path.join(runtime, 'runtime', 'MySQL'));
    const { Dataset } = require(path.join(runtime, 'runtime', 'Dataset'));
    const { Module } = require(path.join(runtime, 'runtime', 'Modules'));
    const { Datascripts } = require(path.join(runtime, 'runtime', 'Datascripts'));
    const { MiscCommands } = require(path.join(runtime, 'runtime', 'MiscCommands'));
    const { NodeConfig } = require(path.join(runtime, 'runtime', 'NodeConfig'));
    const { Identifier } = require(path.join(runtime, 'runtime', 'Identifiers'));
    const { applyTSTLHack } = require(path.join(runtime, 'runtime', 'TSTLHack'));
    const { Snippets } = require(path.join(runtime, 'runtime', 'Snippets'));
    const { AuthServer } = require(path.join(runtime, 'runtime', 'AuthServer'));
    const { Realm } = require(path.join(runtime, 'runtime', 'Realm'));
    const { Client } = require(path.join(runtime, 'runtime', 'Client'));

    term.log('mysql', 'AC spell forge: build starting...');
    applyTSTLHack();
    Module.cacheEndpoints(true);

    await mysql.initialize();
    for (const type of ['auth', 'characters']) {
        const con = new Connection(NodeConfig.DatabaseSettings(type), type);
        await con.connect();
        await con.disconnect();
    }
    await Dataset.initialize();
    await Client.initialize();
    await Module.initialize();
    await Snippets.initialize();
    await AuthServer.initializeDatabase();
    await Realm.initialize();
    await Datascripts.initialize();
    await MiscCommands.initialize();

    const datasets = Identifier.getDatasets([], 'MATCH_ANY', NodeConfig.DefaultDataset);
    for (const ds of datasets) {
        ensureSkipExtractDirs(ds.path.get());
    }

    Module.cacheEndpoints(false);

    term.log('datascripts', `Running: build data ${buildArgs.join(' ')}`);
    for (const dataset of datasets) {
        await Datascripts.build(dataset, buildArgs);
    }

    term.success('datascripts', 'Build finished OK');
    process.exit(0);
}

main().catch(err => {
    console.error('Build FAILED:', err && err.stack ? err.stack : err);
    process.exit(1);
});
