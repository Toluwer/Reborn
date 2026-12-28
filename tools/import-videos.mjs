import { parseArgs } from 'node:util';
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

const checksum = bytes => crc32(bytes).toString(16).padStart(8, '0');

async function readManifest(file) {
    try {
        return JSON.parse(await fs.readFile(file, 'utf8'));
    } catch (error) {
        if (error.code === 'ENOENT' || error instanceof SyntaxError) return null;
        throw error;
    }
}

async function validSheet(directory, sheet) {
    if (!sheet || !/^\d{4}\.png$/.test(sheet.File) || !Number.isInteger(sheet.Bytes)) return false;
    const file = path.join(directory, sheet.File);
    try {
        const stat = await fs.stat(file);
        if (!stat.isFile() || stat.size !== sheet.Bytes || stat.size > 5 * 1024 * 1024) return false;
        return checksum(await fs.readFile(file)) === sheet.CRC;
    } catch (error) {
        if (error.code === 'ENOENT') return false;
        throw error;
    }
}

async function cachedImport(manifestPath, identity) {
    const cached = await readManifest(manifestPath);
    if (!cached || !Object.entries(identity).every(([key, value]) => cached[key] === value)) return null;
    if (!/^reborn-video-[\w-]+$/.test(cached.Folder)) return null;
    if (!Array.isArray(cached.Atlases) || !cached.Atlases.length) return null;

    const directory = path.join(path.dirname(manifestPath), cached.Folder);
    for (const sheet of cached.Atlases) {
        if (!await validSheet(directory, sheet)) return null;
    }
    return cached;
}

function copyFrame(frame, atlas, index, layout) {
    const { width, height, columns, padding, cellWidth, cellHeight } = layout;
    const stride = columns * cellWidth * 4;
    const start = Math.floor(index / columns) * cellHeight * stride + index % columns * cellWidth * 4;
    for (let y = 0; y < cellHeight; y++) {
        const src = Math.min(height - 1, Math.max(0, y - padding)) * width * 4;
        const dst = start + y * stride;
        const end = src + width * 4;
        frame.copy(atlas, dst + padding * 4, src, end);
        for (let edge = 0; edge < padding; edge++) {
            frame.copy(atlas, dst + edge * 4, src, src + 4);
            frame.copy(atlas, dst + (cellWidth - edge - 1) * 4, end - 4, end);
        }
    }
}

async function* rawFrames(stream, frameBytes) {
    const frame = Buffer.alloc(frameBytes);
    let filled = 0;
    for await (const bytes of stream) {
        let offset = 0;
        while (offset < bytes.length) {
            const copied = bytes.copy(frame, filled, offset);
            offset += copied;
            filled += copied;
            if (filled === frameBytes) {
                yield frame;
                filled = 0;
            }
        }
    }
    if (filled) throw new Error('Incomplete video frame');
}

async function writeJSON(file, value) {
    const temporary = file + `.${process.pid}.tmp`;
    await fs.writeFile(temporary, JSON.stringify(value));
    await fs.rename(temporary, file);
}

function atlasLayout(info, fps, maxWidth, pixelBudget) {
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
    return { width, height, padding, cellWidth, cellHeight, columns, rows, capacity };
}

async function* decodeFrames(file, ffmpeg, { width, height }, fps) {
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
        yield* rawFrames(child.stdout, width * height * 4);
        const result = await completion;
        if (result.error) throw result.error;
        if (result.code !== 0) throw new Error(errorText || 'Video decoding failed');
    } catch (error) {
        child.kill();
        throw error;
    }
}

async function decodeVideo(file, ffmpeg, layout, directory, manifest) {
    const { cellWidth, cellHeight, columns, rows, capacity } = layout;
    const atlasWidth = columns * cellWidth;
    const atlas = Buffer.alloc(atlasWidth * rows * cellHeight * 4);
    let inAtlas = 0;
    const writeAtlas = async () => {
        const usedRows = Math.ceil(inAtlas / columns);
        const name = `${String(manifest.Atlases.length + 1).padStart(4, '0')}.png`;
        const bytes = encodePNG(atlasWidth, usedRows * cellHeight, atlas.subarray(0, atlasWidth * usedRows * cellHeight * 4));
        await fs.writeFile(path.join(directory, name), bytes);
        manifest.Atlases.push({ File: name, Frames: inAtlas, Columns: columns, Rows: usedRows,
            Bytes: bytes.length, CRC: checksum(bytes) });
        inAtlas = 0;
        atlas.fill(0);
    };

    for await (const frame of decodeFrames(file, ffmpeg, layout, manifest.FPS)) {
        if (manifest.FrameCount >= 1800) throw new Error('Decoded video exceeds 1,800 frames');
        copyFrame(frame, atlas, inAtlas, layout);
        manifest.FrameCount++;
        inAtlas++;
        if (inAtlas === capacity) await writeAtlas();
    }
    if (!manifest.FrameCount) throw new Error('Video contained no frames');
    if (inAtlas) await writeAtlas();
    const pixels = manifest.Atlases.reduce((sum, sheet) => sum + sheet.Columns * cellWidth * sheet.Rows * cellHeight, 0);
    if (pixels > 64 * 1024 * 1024) throw new Error('Video atlas exceeds the texture budget');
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
    const identity = {
        Version: 2, Padding: 2, Settings: fingerprint,
        SourceCRC: checksum(await fs.readFile(file)),
        SourceBytes: stat.size, SourceMtime: stat.mtimeMs,
    };
    const manifestPath = file + '.reborn.json';
    const cached = await cachedImport(manifestPath, identity);
    if (cached) return { file, skipped: true, manifest: cached };

    const layout = atlasLayout(await metadata(ffmpeg, file), fps, maxWidth, pixelBudget);
    const { width, height } = layout;
    const folder = `reborn-video-${identity.SourceCRC}-${width}-${height}-${fps}-v2`;
    const directory = path.join(path.dirname(file), folder);
    await fs.mkdir(directory, { recursive: true });
    const manifest = {
        ...identity, Width: width, Height: height, FPS: fps,
        FrameCount: 0, Folder: folder, Atlases: [],
    };
    await decodeVideo(file, ffmpeg, layout, directory, manifest);
    const after = await fs.stat(file);
    if (after.size !== stat.size || after.mtimeMs !== stat.mtimeMs) {
        throw new Error('Video changed during import; retrying on the next scan');
    }
    await writeJSON(manifestPath, manifest);
    return { file, skipped: false, manifest };
}

function parseOptions(args) {
    const { values, positionals } = parseArgs({
        args, allowPositionals: true,
        options: {
            watch: { type: 'boolean', default: false },
            ffmpeg: { type: 'string' },
            fps: { type: 'string' },
            width: { type: 'string' },
            'pixel-budget': { type: 'string' },
        },
    });
    if (positionals.length !== 1) throw new Error('Choose one file or folder');
    const { watch, 'pixel-budget': pixelBudget, ...settings } = values;
    return { input: path.resolve(positionals[0]), watch, settings: { ...settings, pixelBudget } };
}

async function activeWatcher(lockPath) {
    const pid = Number(await fs.readFile(lockPath, 'utf8'));
    if (!Number.isInteger(pid) || pid <= 0) return false;
    try {
        process.kill(pid, 0);
        return true;
    } catch (error) {
        if (error.code === 'EPERM') return true;
        if (error.code !== 'ESRCH') throw error;
        return false;
    }
}

async function acquireLock(lockPath) {
    try {
        await fs.writeFile(lockPath, String(process.pid), { flag: 'wx' });
    } catch (error) {
        if (error.code !== 'EEXIST') throw error;
        if (await activeWatcher(lockPath)) throw new Error('A video importer is already watching this folder');
        await fs.unlink(lockPath);
        await fs.writeFile(lockPath, String(process.pid), { flag: 'wx' });
    }
}

async function watchFolder(directory, scan) {
    const status = path.join(directory, '.reborn-video-importer.json');
    const lock = status + '.lock';
    await acquireLock(lock);
    let stopped = false;
    const stop = () => { stopped = true; };
    process.on('SIGINT', stop);
    process.on('SIGTERM', stop);
    let heartbeat;
    let pending = Promise.resolve();
    const pulse = () => writeJSON(status, { Version: 1, Updated: Math.floor(Date.now() / 1000), PID: process.pid });
    try {
        await pulse();
        heartbeat = setInterval(() => {
            pending = pending.then(pulse).catch(error => console.error(error.message));
        }, 3000);
        console.log(`Watching ${directory}`);
        while (!stopped) {
            await scan();
            if (!stopped) await new Promise(resolve => setTimeout(resolve, 2000));
        }
    } finally {
        clearInterval(heartbeat);
        await pending;
        process.off('SIGINT', stop);
        process.off('SIGTERM', stop);
        await fs.rm(status, { force: true });
        await fs.unlink(lock);
    }
}

async function fileStamp(file) {
    try {
        const stat = await fs.stat(file);
        return `${stat.size}:${stat.mtimeMs}`;
    } catch (error) {
        if (error.code === 'ENOENT') return null;
        throw error;
    }
}

async function outputStamps(file, manifest) {
    const folder = path.join(path.dirname(file), manifest.Folder);
    const paths = [file, file + '.reborn.json', ...manifest.Atlases.map(sheet => path.join(folder, sheet.File))];
    return Promise.all(paths.map(fileStamp));
}

async function unchanged(file, previous) {
    if (!previous) return false;
    const current = await outputStamps(file, previous.manifest);
    return current.every((stamp, i) => stamp !== null && stamp === previous.stamps[i]);
}

function createScanner(files, settings, watch) {
    const failures = new Map();
    const completed = new Map();

    async function processFile(file) {
        try {
            if (watch && await unchanged(file, completed.get(file))) return;
            const { skipped, manifest } = await importVideo(file, settings);
            if (watch) completed.set(file, { manifest, stamps: await outputStamps(file, manifest) });
            failures.delete(file);
            if (!skipped) console.log(`Imported ${path.basename(file)}: ${manifest.FrameCount} frames at ${manifest.FPS} fps, ${manifest.Width}x${manifest.Height}`);
        } catch (error) {
            const message = `${path.basename(file)}: ${error.message}`;
            if (failures.get(file) !== message) console.error(message);
            failures.set(file, message);
            if (!watch) process.exitCode = 1;
        }
    }

    return async function scan() {
        for (const file of await files()) await processFile(file);
    };
}

async function videosIn(directory) {
    const entries = await fs.readdir(directory, { withFileTypes: true });
    return entries.filter(entry => entry.isFile() && /\.(webm|mp4)$/i.test(entry.name))
        .map(entry => path.join(directory, entry.name));
}

async function main(args) {
    const { input, watch, settings } = parseOptions(args);
    const directory = (await fs.stat(input)).isDirectory();
    const files = directory ? () => videosIn(input) : () => [input];
    const scan = createScanner(files, settings, watch);
    if (watch) await watchFolder(directory ? input : path.dirname(input), scan);
    else await scan();
}

if (process.argv[1] && import.meta.url === pathToFileURL(path.resolve(process.argv[1])).href) {
    main(process.argv.slice(2)).catch(error => { console.error(error.message); process.exitCode = 1; });
}
