import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { basename, dirname, join, resolve } from 'node:path';

const root = resolve('.');
const parser = process.env.LUAU_AST || 'luau-ast';
const pages = ['README.md', 'examples/README.md', ...readdirSync('docs').filter(name => name.endsWith('.md')).map(name => 'docs/' + name)];
let docs = '';
let links = 0;
for (const page of pages) {
    const text = readFileSync(page, 'utf8');
    assert(!/[\u00b7\u2014;]/.test(text), `${page}: unsupported punctuation`);
    for (const [, target] of text.matchAll(/\]\(([^)]+)\)/g)) {
        if (/^https?:/.test(target) || target.startsWith('#')) continue;
        const path = target.split('#')[0];
        const full = resolve(dirname(page), path);
        assert(existsSync(full), `${page}: broken link ${target}`);
        assert(readdirSync(dirname(full)).includes(basename(full)), `${page}: incorrect filename case ${target}`);
        links++;
    }
    docs += '\n' + text;
}

const internal = new Set(['Animation', 'BackgroundSampler', 'ComponentContext', 'Core', 'DeviceSelector', 'Fade', 'GifDecoder', 'Icons', 'ImageDecoder', 'InputRouter', 'Keybinds', 'Media', 'Photos', 'PillLayout', 'Popovers', 'ProfileStore', 'ProviderIcons', 'TitleIcon', 'Tooltip', 'WindowTabs', 'WindowChrome', 'Components/DropdownModel', 'Components/DropdownRows']);
const methods = new Set();
function walk(node) {
    if (!node || typeof node !== 'object') return;
    if (node.type === 'AstStatFunction' && node.name?.type === 'AstExprIndexName' && /^[A-Z]/.test(node.name.index)) {
        methods.add(node.name.index);
    }
    for (const value of Object.values(node)) walk(value);
}
for (const file of readdirSync('lib', { recursive: true }).filter(name => name.endsWith('.luau'))) {
    const module = file.replaceAll('\\', '/').replace(/\.luau$/, '');
    if (internal.has(module)) continue;
    const ast = JSON.parse(execFileSync(parser, [join(root, 'lib', file)], { encoding: 'utf8', maxBuffer: 32 * 1024 * 1024 }));
    assert(!ast.errors?.length, file);
    walk(ast.root);
}
const unsupported = new Set(['AddDraggableButton']);
for (const method of methods) if (!unsupported.has(method)) assert(docs.includes(method), `Document public method ${method}`);
assert(!existsSync('docs/development.md'), 'Keep maintainer instructions out of the user guides');
for (const folder of ['docs', 'examples']) {
    for (const name of readdirSync(folder)) assert(!name.includes('-'), `${folder}/${name}: use names without hyphens`);
}
console.log(`${pages.length} documentation pages, ${links} local links and ${[...methods].filter(name => !unsupported.has(name)).length} supported public method names checked`);
