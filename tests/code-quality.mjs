import { execFileSync } from 'node:child_process';
import { readdirSync, readFileSync } from 'node:fs';
import { join, relative, resolve } from 'node:path';

const root = resolve(process.argv[2] || 'lib');
const parser = process.env.LUAU_AST || 'luau-ast';
const functions = [];
const windows = new Map();
const duplicates = new Set();
const branches = new Set(['AstStatIf', 'AstExprIfElse', 'AstStatWhile', 'AstStatRepeat', 'AstStatFor', 'AstStatForIn']);
const files = readdirSync(root, { recursive: true }).filter(path => path.endsWith('.luau')).sort();
let sloc = 0;

function visit(node, parent, context) {
    if (!node || typeof node !== 'object') return;
    let current = parent;
    if (node.type === 'AstExprFunction') {
        const [start, , end] = node.location.split(/,| - /).map(Number);
        const lines = context.lines.slice(start, end + 1).filter(Boolean).length;
        current = { file: context.file, name: node.debugname || '(anonymous)', line: start + 1, lines, cc: 1 };
        functions.push(current);
    }
    if (current && (branches.has(node.type) || (node.type === 'AstExprBinary' && ['And', 'Or'].includes(node.op)))) {
        current.cc++;
    }
    for (const child of Object.values(node)) visit(child, current, context);
}

function checkDuplication(file, lines) {
    for (let i = 0; i + 8 <= lines.length; i++) {
        const block = lines.slice(i, i + 8).join('\n');
        const first = windows.get(block);
        if (!first) {
            windows.set(block, { file, i });
            continue;
        }
        for (let j = 0; j < 8; j++) {
            duplicates.add(first.file + ':' + (first.i + j));
            duplicates.add(file + ':' + (i + j));
        }
    }
}

for (const path of files) {
    const file = join(root, path);
    const lines = readFileSync(file, 'utf8').split(/\r?\n/).map(line => line.trim().replace(/^--.*/, ''));
    const code = lines.filter(Boolean);
    const ast = JSON.parse(execFileSync(parser, [file], { encoding: 'utf8', maxBuffer: 32 * 1024 * 1024 }));
    if (!ast.root || ast.errors?.length) throw new Error('Cannot parse ' + file);
    visit(ast.root, null, { file: relative(root, file), lines });
    checkDuplication(path, code);
    sloc += code.length;
}

if (!functions.length) throw new Error('No Luau functions found');
const mass = fn => fn.cc * Math.sqrt(fn.lines);
const total = list => list.reduce((sum, fn) => sum + mass(fn), 0);
const complex = functions.filter(fn => fn.cc > 10);
const erosion = total(complex) / total(functions);
const report = {
    files: files.length, sloc, functions: functions.length, complex: complex.length,
    erosion: Number(erosion.toFixed(5)), duplicateLines: duplicates.size,
    largest: complex.sort((a, b) => mass(b) - mass(a)).slice(0, 15),
};
console.log(JSON.stringify(report, null, 2));
