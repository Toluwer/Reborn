import { readFile, writeFile } from 'node:fs/promises';

const root = new URL('../', import.meta.url);
const read = async path => (await readFile(new URL(path, root), 'utf8')).replaceAll('\r\n', '\n');
const init = await read('lib/init.luau');
const sections = [];

async function wrap(name, module) {
    const source = await read(`lib/${module.replaceAll('.', '/')}.luau`);
    const body = source.trimEnd().replace(/^(?=.)/gm, '    ');
    sections.push(`${name} = (function()\n${body}\nend)()\n`);
}

const entry = init.indexOf('local Reborn = {');
if (entry < 0) throw new Error('Missing Reborn entry point');

for (const line of init.slice(0, entry).split('\n')) {
    const statement = line.trim();
    if (!statement || statement === '}') continue;
    if (statement === 'local Components = {') {
        sections.push('local Components = {}\n');
        continue;
    }

    const match = /^(local )?(\w+) = require\(script\.([\w.]+)\),?$/.exec(statement);
    if (!match) throw new Error(`Unrecognized import: ${statement}`);
    const [, declaration, name, module] = match;
    await wrap((declaration || 'Components.') + name, module);
}

const bundle = sections.join('') + init.slice(entry);
const destination = 'src/Reborn.luau';
if (process.argv.includes('--check')) {
    if (bundle !== await read(destination)) throw new Error('Rebuild src/Reborn.luau with node tools/build.mjs');
} else {
    await writeFile(new URL(destination, root), bundle);
}
