import assert from 'node:assert/strict';
import fs from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { inflateSync } from 'node:zlib';
import { importVideo, encodePNG, crc32 } from '../tools/import-videos.mjs';

const ffmpeg = process.argv[2] || process.env.FFMPEG_PATH || 'ffmpeg';
const directory = await fs.mkdtemp(path.join(os.tmpdir(), 'reborn-video-test-'));
let checks = 0;
const check = (condition, message) => { assert.ok(condition, message); checks++; };
try {
    check(crc32(Buffer.from('123456789')) === 0xcbf43926, 'CRC32 interoperability');
    const png = encodePNG(2, 1, Buffer.from([255, 0, 0, 255, 0, 255, 0, 128]));
    let offset = 8;
    const data = [];
    while (offset < png.length) {
        const size = png.readUInt32BE(offset), kind = png.toString('ascii', offset + 4, offset + 8);
        const body = png.subarray(offset + 4, offset + 8 + size);
        check(crc32(body) === png.readUInt32BE(offset + 8 + size), `PNG ${kind} checksum`);
        if (kind === 'IDAT') data.push(body.subarray(4));
        offset += size + 12;
    }
    assert.deepEqual([...inflateSync(Buffer.concat(data))], [0, 255, 0, 0, 255, 0, 255, 0, 128]); checks++;
    for (const extension of ['mp4', 'webm']) {
        const file = path.join(directory, `video with spaces.${extension}`);
        const result = spawnSync(ffmpeg, ['-hide_banner', '-loglevel', 'error', '-f', 'lavfi',
            '-i', 'testsrc2=size=384x216:rate=30', '-t', '2.2', '-an', '-c:v', extension === 'mp4' ? 'libx264' : 'libvpx',
            '-pix_fmt', 'yuv420p', '-y', file], { windowsHide: true, encoding: 'utf8' });
        assert.equal(result.status, 0, result.error?.message || result.stderr);
        const imported = await importVideo(file, { ffmpeg });
        const manifest = imported.manifest;
        check(manifest.FrameCount === 66, `${extension} retained the full clip`);
        check(manifest.FPS === 30, `${extension} frame timing`);
        check(manifest.Version === 2 && manifest.Padding === 2 && manifest.Atlases.length > 1, `${extension} padded multi-atlas output`);
        check(manifest.Atlases.every(sheet => sheet.Columns * (manifest.Width + 4) <= 1024
            && sheet.Rows * (manifest.Height + 4) <= 1024), `${extension} sheets fit native texture limits`);
        const first = await fs.readFile(path.join(directory, manifest.Folder, manifest.Atlases[0].File));
        const width = first.readUInt32BE(16);
        const chunks = [];
        for (let pos = 8; pos < first.length;) {
            const length = first.readUInt32BE(pos);
            if (first.toString('ascii', pos + 4, pos + 8) === 'IDAT') chunks.push(first.subarray(pos + 8, pos + 8 + length));
            pos += length + 12;
        }
        const pixels = inflateSync(Buffer.concat(chunks)), stride = width * 4 + 1;
        const pixel = (x, y) => [...pixels.subarray(y * stride + 1 + x * 4, y * stride + 5 + x * 4)];
        assert.deepEqual(pixel(0, 2), pixel(2, 2)); checks++;
        assert.deepEqual(pixel(2, 0), pixel(2, 2)); checks++;
        check(manifest.Atlases.reduce((n, sheet) => n + sheet.Frames, 0) === manifest.FrameCount, `${extension} atlas frame accounting`);
        check(manifest.SourceBytes === (await fs.stat(file)).size, `${extension} source identity`);
        check((await importVideo(file, { ffmpeg })).skipped, `${extension} unchanged import reused`);
        const last = path.join(directory, manifest.Folder, manifest.Atlases.at(-1).File);
        const original = await fs.readFile(last);
        const damaged = Buffer.from(original);
        damaged[damaged.length - 1] ^= 1;
        await fs.writeFile(last, damaged);
        check(!(await importVideo(file, { ffmpeg })).skipped, `${extension} damaged atlas repaired`);
        assert.deepEqual(await fs.readFile(last), original);
        checks++;
        await fs.unlink(last);
        check(!(await importVideo(file, { ffmpeg })).skipped, `${extension} missing atlas repaired`);
        const reduced = await importVideo(file, { ffmpeg, fps: 15 });
        check(reduced.manifest.FrameCount === 33, `${extension} fps change regenerated timing`);
        const disk = JSON.parse(await fs.readFile(file + '.reborn.json', 'utf8'));
        check(disk.FPS === 15 && disk.FrameCount === 33, `${extension} manifest published after import`);
    }
    const run = (...args) => spawnSync(process.execPath, ['tools/import-videos.mjs', ...args], {
        windowsHide: true, encoding: 'utf8', timeout: 30000,
    });
    const imported = run(directory, '--ffmpeg', ffmpeg, '--fps', '15');
    check(imported.status === 0 && !imported.stdout, 'CLI should reuse both unchanged videos');
    check(run(directory, '--width').status !== 0, 'Missing option value accepted');
    check(run(directory, '--unknown').status !== 0, 'Unknown option accepted');
    const lockPath = path.join(directory, '.reborn-video-importer.json.lock');
    await fs.writeFile(lockPath, String(process.pid));
    const concurrent = run(directory, '--watch');
    check(concurrent.status === 1 && concurrent.stderr.includes('already watching'), 'Second watcher accepted');
    check(await fs.readFile(lockPath, 'utf8') === String(process.pid), 'Existing watcher lock was changed');
    await assert.rejects(importVideo(path.join(directory, 'file.txt'), { ffmpeg }), /WebM or MP4/); checks++;
    console.log(`${checks} video import checks passed`);
} finally {
    const resolved = path.resolve(directory);
    assert.ok(resolved.startsWith(path.resolve(os.tmpdir()) + path.sep) && path.basename(resolved).startsWith('reborn-video-test-'));
    await fs.rm(resolved, { recursive: true, force: true });
}
