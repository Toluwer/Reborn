import fs from 'node:fs/promises';
import path from 'node:path';
import { spawn } from 'node:child_process';
import { deflateSync } from 'node:zlib';
import { pathToFileURL } from 'node:url';

const table = Array.from({ length: 256 }, (_, value) => {
    for (let i = 0; i < 8; i++) value = (value >>> 1) ^ ((value & 1) ? 0xedb88320 : 0);
    return value >>> 0;
});

export function crc32(bytes) {
    let value = 0xffffffff;
    for (const byte of bytes) value = (value >>> 8) ^ table[(value ^ byte) & 255];
    return (value ^ 0xffffffff) >>> 0;
}

function chunk(type, bytes) {
    const body = Buffer.concat([Buffer.from(type), bytes]);
    const result = Buffer.alloc(body.length + 8);
    result.writeUInt32BE(bytes.length, 0);
    body.copy(result, 4);
    result.writeUInt32BE(crc32(body), result.length - 4);
    return result;
}

export function encodePNG(width, height, rgba) {
    const stride = width * 4;
    if (rgba.length !== stride * height) throw new Error('Invalid RGBA buffer');
    const raw = Buffer.alloc((stride + 1) * height);
    for (let y = 0; y < height; y++) rgba.copy(raw, y * (stride + 1) + 1, y * stride, (y + 1) * stride);
    const header = Buffer.alloc(13);
    header.writeUInt32BE(width, 0);
    header.writeUInt32BE(height, 4);
    header[8] = 8;
    header[9] = 6;
    return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]),
        chunk('IHDR', header), chunk('IDAT', deflateSync(raw, { level: 3 })), chunk('IEND', Buffer.alloc(0))]);
}

function bounded(value, fallback, min, max) {
    const number = value === undefined ? fallback : Number(value);
    if (!Number.isFinite(number) || number < min || number > max) throw new Error(`Expected a number between ${min} and ${max}`);
    return Math.floor(number);
}

async function metadata(ffmpeg, file) {
    return new Promise((resolve, reject) => {
        const child = spawn(ffmpeg, ['-hide_banner', '-protocol_whitelist', 'file,pipe', '-i', file], { windowsHide: true, stdio: ['ignore', 'ignore', 'pipe'] });
        let text = '';
        child.stderr.on('data', bytes => { text = (text + bytes).slice(-32768); });
        child.on('error', reject);
        child.on('close', () => {
            const duration = text.match(/Duration:\s*(\d+):(\d+):([\d.]+)/);
            const size = text.match(/Video:[^\r\n]*?\b(\d{2,5})x(\d{2,5})\b/);
            if (!duration || !size) return reject(new Error('Could not read video duration and dimensions'));
            let width = Number(size[1]), height = Number(size[2]);
            const rotation = text.match(/(?:rotate\s*:|rotation of)\s*(-?[\d.]+)/i);
            if (rotation && Math.abs(Number(rotation[1])) % 180 === 90) [width, height] = [height, width];
            resolve({ width, height, duration: Number(duration[1]) * 3600 + Number(duration[2]) * 60 + Number(duration[3]) });
        });
    });
}

export async function importVideo(input, settings = {}) {
    const file = path.resolve(input);
    if (!/\.(webm|mp4)$/i.test(file)) throw new Error('Choose a WebM or MP4 file');
    const stat = await fs.stat(file);
    if (!stat.isFile() || stat.size === 0 || stat.size > 64 * 1024 * 1024) throw new Error('Video must be a regular file of up to 64 MB');
    const fps = bounded(settings.fps, 30, 1, 60);
    const maxWidth = bounded(settings.width, 384, 64, 1024);
    const pixelBudget = bounded(settings.pixelBudget, 24 * 1024 * 1024, 1024 * 1024, 64 * 1024 * 1024);
    const ffmpeg = settings.ffmpeg || process.env.FFMPEG_PATH || 'ffmpeg';
    const fingerprint = `${fps}:${maxWidth}:${pixelBudget}:safe-atlas-v2`;
    const sourceCRC = crc32(await fs.readFile(file)).toString(16).padStart(8, '0');
    const manifestPath = file + '.reborn.json';
    try {
        const existing = JSON.parse(await fs.readFile(manifestPath, 'utf8'));
        if (existing.Version === 2 && existing.Padding === 2 && existing.SourceBytes === stat.size && existing.SourceMtime === stat.mtimeMs
            && existing.SourceCRC === sourceCRC && /^reborn-video-[\w-]+$/.test(existing.Folder)
            && existing.Settings === fingerprint && existing.Atlases.length > 0
            && existing.Atlases.every(sheet => /^\d{4}\.png$/.test(sheet.File)
                && typeof sheet.CRC === 'string' && /^[a-f0-9]{8}$/.test(sheet.CRC)
                && Number.isInteger(sheet.Bytes) && sheet.Bytes >= 24)) {
            await Promise.all(existing.Atlases.map(sheet => fs.access(path.join(path.dirname(file), existing.Folder, sheet.File))));
            return { file, skipped: true, manifest: existing };
        }
    } catch {}
    const info = await metadata(ffmpeg, file);
    if (info.duration <= 0 || info.duration * fps > 1800) throw new Error('Video exceeds 1,800 frames; choose a lower --fps value');
    const estimatedFrames = Math.ceil(info.duration * fps);
    const scale = Math.min(1, Math.min(maxWidth, 1020) / info.width, 512 / info.height,
        Math.sqrt(pixelBudget / (estimatedFrames * info.width * info.height * 1.2)));
    const width = Math.max(2, Math.floor(info.width * scale / 2) * 2);
    const height = Math.max(2, Math.floor(info.height * scale / 2) * 2);
    const padding = 2;
    const cellWidth = width + padding * 2, cellHeight = height + padding * 2;
    const columns = Math.max(1, Math.floor(1024 / cellWidth));
    const rows = Math.max(1, Math.floor(1024 / cellHeight));
    const capacity = columns * rows;
    const folder = `reborn-video-${sourceCRC}-${width}-${height}-${fps}-v2`;
    const directory = path.join(path.dirname(file), folder);
    await fs.mkdir(directory, { recursive: true });
    const manifest = { Version: 2, SourceBytes: stat.size, SourceCRC: sourceCRC, SourceMtime: stat.mtimeMs,
        Settings: fingerprint, Width: width, Height: height, Padding: padding, FPS: fps, FrameCount: 0, Folder: folder, Atlases: [] };
    const frameBytes = width * height * 4;
    const atlasWidth = columns * cellWidth;
    let atlas = Buffer.alloc(atlasWidth * rows * cellHeight * 4);
    let inAtlas = 0, frameOffset = 0;
    const frame = Buffer.alloc(frameBytes);
    const writeAtlas = async () => {
        const usedRows = Math.ceil(inAtlas / columns);
        const name = `${String(manifest.Atlases.length + 1).padStart(4, '0')}.png`;
        const bytes = encodePNG(atlasWidth, usedRows * cellHeight, atlas.subarray(0, atlasWidth * usedRows * cellHeight * 4));
        await fs.writeFile(path.join(directory, name), bytes);
        manifest.Atlases.push({ File: name, Frames: inAtlas, Columns: columns, Rows: usedRows,
            Bytes: bytes.length, CRC: crc32(bytes).toString(16).padStart(8, '0') });
        inAtlas = 0;
        atlas.fill(0);
    };
    const child = spawn(ffmpeg, ['-hide_banner', '-loglevel', 'error', '-nostdin', '-protocol_whitelist', 'file,pipe', '-i', file,
        '-map', '0:v:0', '-an', '-vf', `fps=${fps},scale=${width}:${height}:flags=lanczos`,
        '-pix_fmt', 'rgba', '-f', 'rawvideo', 'pipe:1'], { windowsHide: true, stdio: ['ignore', 'pipe', 'pipe'] });
    let errorText = '';
    child.stderr.on('data', bytes => { errorText = (errorText + bytes).slice(-16384); });
    const completion = new Promise(resolve => {
        child.on('error', error => resolve({ error }));
        child.on('close', code => resolve({ code }));
    });
    try {
        for await (const bytes of child.stdout) {
            let offset = 0;
            while (offset < bytes.length) {
                const size = Math.min(frameBytes - frameOffset, bytes.length - offset);
                bytes.copy(frame, frameOffset, offset, offset + size);
                frameOffset += size;
                offset += size;
                if (frameOffset !== frameBytes) continue;
                if (manifest.FrameCount >= 1800) throw new Error('Decoded video exceeds 1,800 frames');
                const x = inAtlas % columns * cellWidth + padding, y = Math.floor(inAtlas / columns) * cellHeight + padding;
                for (let row = 0; row < height; row++) {
                    frame.copy(atlas, ((y + row) * atlasWidth + x) * 4, row * width * 4, (row + 1) * width * 4);
                    for (let edge = 1; edge <= padding; edge++) {
                        frame.copy(atlas, ((y + row) * atlasWidth + x - edge) * 4, row * width * 4, row * width * 4 + 4);
                        frame.copy(atlas, ((y + row) * atlasWidth + x + width - 1 + edge) * 4, (row + 1) * width * 4 - 4, (row + 1) * width * 4);
                    }
                }
                for (let edge = 1; edge <= padding; edge++) {
                    atlas.copy(atlas, ((y - edge) * atlasWidth + x - padding) * 4,
                        (y * atlasWidth + x - padding) * 4, (y * atlasWidth + x - padding + cellWidth) * 4);
                    atlas.copy(atlas, ((y + height - 1 + edge) * atlasWidth + x - padding) * 4,
                        ((y + height - 1) * atlasWidth + x - padding) * 4,
                        ((y + height - 1) * atlasWidth + x - padding + cellWidth) * 4);
                }
                manifest.FrameCount++;
                inAtlas++;
                frameOffset = 0;
                if (inAtlas === capacity) await writeAtlas();
            }
        }
        const result = await completion;
        if (result.error) throw result.error;
        if (result.code !== 0 || frameOffset !== 0 || manifest.FrameCount === 0) throw new Error(errorText || 'Video decoding failed');
        if (inAtlas) await writeAtlas();
        const pixels = manifest.Atlases.reduce((sum, sheet) => sum + sheet.Columns * cellWidth * sheet.Rows * cellHeight, 0);
        if (pixels > 64 * 1024 * 1024) throw new Error('Video atlas exceeds the texture budget');
        const after = await fs.stat(file);
        if (after.size !== stat.size || after.mtimeMs !== stat.mtimeMs) throw new Error('Video changed during import; retrying on the next scan');
        const temporary = manifestPath + '.tmp';
        await fs.writeFile(temporary, JSON.stringify(manifest));
        await fs.rename(temporary, manifestPath);
        return { file, skipped: false, manifest };
    } catch (error) {
        child.kill();
        throw error;
    }
}

async function main(args) {
    const settings = {};
    let input, watch = false;
    for (let i = 0; i < args.length; i++) {
        const arg = args[i];
        if (arg === '--watch') watch = true;
        else if (arg === '--ffmpeg') settings.ffmpeg = args[++i];
        else if (arg === '--fps') settings.fps = args[++i];
        else if (arg === '--width') settings.width = args[++i];
        else if (arg === '--pixel-budget') settings.pixelBudget = args[++i];
        else if (arg.startsWith('--')) throw new Error(`Unknown option ${arg}`);
        else if (!input) input = arg;
        else throw new Error('Choose one file or folder');
    }
    if (!input) throw new Error('Usage: node tools/import-videos.mjs <file-or-folder> [--watch] [--ffmpeg <path>] [--fps 30] [--width 384]');
    const resolved = path.resolve(input), stat = await fs.stat(resolved);
    const failures = new Map();
    const completed = new Map();
    const statusPath = path.join(stat.isDirectory() ? resolved : path.dirname(resolved), '.reborn-video-importer.json');
    const lockPath = statusPath + '.lock';
    let lock;
    const heartbeat = async () => {
        const temporary = statusPath + `.${process.pid}.tmp`;
        await fs.writeFile(temporary, JSON.stringify({ Version: 1, Updated: Math.floor(Date.now() / 1000), PID: process.pid }));
        await fs.rename(temporary, statusPath);
    };
    if (watch) {
        try { lock = await fs.open(lockPath, 'wx'); }
        catch (error) {
            if (error.code !== 'EEXIST') throw error;
            let live = false;
            try {
                const pid = Number(await fs.readFile(lockPath, 'utf8'));
                if (Number.isInteger(pid) && pid > 0) { process.kill(pid, 0); live = true; }
            } catch (failure) { if (failure.code === 'EPERM') live = true; }
            if (live) throw new Error('A video importer is already watching this folder');
            await fs.unlink(lockPath);
            lock = await fs.open(lockPath, 'wx');
        }
        await lock.writeFile(String(process.pid));
        await heartbeat();
        setInterval(() => heartbeat().catch(error => console.error(error.message)), 3000).unref();
    }
    const scan = async () => {
        const files = stat.isDirectory() ? (await fs.readdir(resolved)).filter(name => /\.(webm|mp4)$/i.test(name)).map(name => path.join(resolved, name)) : [resolved];
        for (const file of files) {
            try {
                const sourceStat = await fs.stat(file);
                const outputStat = await fs.stat(file + '.reborn.json').catch(() => null);
                const signature = `${sourceStat.size}:${sourceStat.mtimeMs}:${outputStat?.mtimeMs || 0}`;
                const previous = completed.get(file);
                if (watch && previous?.signature === signature) {
                    try { await Promise.all(previous.files.map(name => fs.access(name))); continue; } catch {}
                }
                const result = await importVideo(file, settings);
                const currentStat = await fs.stat(file + '.reborn.json');
                completed.set(file, {
                    signature: `${sourceStat.size}:${sourceStat.mtimeMs}:${currentStat.mtimeMs}`,
                    files: result.manifest.Atlases.map(sheet => path.join(path.dirname(file), result.manifest.Folder, sheet.File)),
                });
                failures.delete(file);
                if (!result.skipped) console.log(`Imported ${path.basename(file)}: ${result.manifest.FrameCount} frames at ${result.manifest.FPS} fps, ${result.manifest.Width}x${result.manifest.Height}`);
            } catch (error) {
                const message = `${path.basename(file)}: ${error.message}`;
                if (failures.get(file) !== message) console.error(message);
                failures.set(file, message);
                if (!watch) process.exitCode = 1;
            }
        }
    };
    await scan();
    if (watch) {
        console.log(`Watching ${resolved}`);
        let stopped = false;
        process.on('SIGINT', () => { stopped = true; });
        process.on('SIGTERM', () => { stopped = true; });
        while (!stopped) {
            await new Promise(resolve => setTimeout(resolve, 2000));
            if (!stopped) await scan();
        }
        await lock.close();
        await fs.unlink(lockPath).catch(() => {});
        await fs.unlink(statusPath).catch(() => {});
    }
}

if (process.argv[1] && import.meta.url === pathToFileURL(path.resolve(process.argv[1])).href) {
    main(process.argv.slice(2)).catch(error => { console.error(error.message); process.exitCode = 1; });
}
