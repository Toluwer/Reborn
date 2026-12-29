local Media = {}

function Media.Runtime(name)
    if type(getgenv) == "function" then
        local ok, env = pcall(getgenv)
        if ok and type(env) == "table" and type(env[name]) == "function" then return env[name] end
    end
    local env = getfenv()
    if type(env[name]) == "function" then return env[name] end
    if type(_G[name]) == "function" then return _G[name] end
    return nil
end

local unsupportedBrands = { avif = true, avis = true, heic = true, heix = true, mif1 = true }
local tgaTypes = { [2] = true, [3] = true, [10] = true, [11] = true }
local imageSignatures = {
    ["\26\69\223\163"] = "webm",
    ["\0\0\1\0"] = "ico",
    qoif = "qoi",
}

function Media.Format(data, path)
    if data:sub(1, 8) == "\137PNG\r\n\26\n" then return "png" end
    if data:sub(1, 6) == "GIF87a" or data:sub(1, 6) == "GIF89a" then return "gif" end
    if data:byte(1) == 255 and data:byte(2) == 216 then return "jpg" end
    if data:sub(1, 2) == "BM" then return "bmp" end
    if data:sub(1, 4) == "RIFF" and data:sub(9, 12) == "WEBP" then return "webp" end
    local signature = imageSignatures[data:sub(1, 4)]
    if signature then return signature end
    if data:sub(5, 8) == "ftyp" then
        local brand = data:sub(9, 12)
        if unsupportedBrands[brand] then return nil end
        return "mp4"
    end
    if type(path) == "string" and path:lower():match("%.tga$") then
        if tgaTypes[data:byte(3)] then return "tga" end
    end
    return nil
end

function Media.Source(value: unknown)
    if type(value) == "number" then
        if value < 1 or value % 1 ~= 0 or value == math.huge then return nil, "Invalid asset ID" end
        return { Uri = "rbxassetid://" .. string.format("%.0f", value) }
    end
    if type(value) ~= "string" then return nil, "Choose a local file or Roblox asset" end
    local source = value:match("^%s*(.-)%s*$")
    if source == "" then return nil, "No media selected" end
    if source:match("^%d+$") then return { Uri = "rbxassetid://" .. source } end
    local lower = source:lower()
    if lower:match("^rbxassetid://%d+$") or lower:match("^rbxasset://") or lower:match("^rbxthumb://") then
        return { Uri = source }
    end
    if source:find("://", 1, true) or source:sub(1, 2) == "//" then
        return nil, "URLs are not supported; choose a local file or Roblox asset"
    end
    return { Path = source }
end

function Media.Visible(instance)
    while instance do
        if instance:IsA("GuiObject") and not instance.Visible then return false end
        if instance:IsA("LayerCollector") and not instance.Enabled then return false end
        instance = instance.Parent
    end
    return true
end

function Media.SpriteRect(frame, contentSize)
    local offset, size = frame.RectOffset or Vector2.zero, frame.RectSize or Vector2.zero
    local sheet = frame.SheetSize
    if not sheet or sheet.X <= 0 or sheet.Y <= 0 then return offset, size end
    local fallback = math.min(1, 1024 / math.max(sheet.X, sheet.Y))
    local sx = contentSize and contentSize.X > 0 and contentSize.X / sheet.X or fallback
    local sy = contentSize and contentSize.Y > 0 and contentSize.Y / sheet.Y or fallback
    return Vector2.new(offset.X * sx, offset.Y * sy), Vector2.new(size.X * sx, size.Y * sy)
end

function Media.Preload(uri, active, timeout)
    local done, success = false, false
    task.spawn(function()
        local ok = pcall(function()
            local provider = game:GetService("ContentProvider")
            provider:PreloadAsync({ uri }, function(_, status)
                success = status == Enum.AssetFetchStatus.Success
            end)
        end)
        success = ok and success
        done = true
    end)
    local deadline = os.clock() + (timeout or 8)
    repeat
        if active and not active() then return false, "Cancelled" end
        if done then
            if success then return true, nil end
            return false, "The runtime could not display this media"
        end
        task.wait(0.03)
    until os.clock() >= deadline
    return false, "Media loading timed out"
end

local crcTable = {}
for i = 0, 255 do
    local value = i
    for _ = 1, 8 do
        value = bit32.bxor(bit32.rshift(value, 1), bit32.band(value, 1) == 1 and 0xEDB88320 or 0)
    end
    crcTable[i] = value
end

local function be32(value)
    return string.char(bit32.extract(value, 24, 8), bit32.extract(value, 16, 8),
        bit32.extract(value, 8, 8), bit32.band(value, 255))
end

local function checksum(body: string)
    local crc = 0xFFFFFFFF
    for i = 1, #body do
        crc = bit32.bxor(bit32.rshift(crc, 8), crcTable[bit32.band(bit32.bxor(crc, body:byte(i)), 255)])
        if i % 65536 == 0 then task.wait() end
    end
    return bit32.bnot(crc)
end

local function chunk(kind, data)
    local body = kind .. data
    return be32(#data) .. body .. be32(checksum(body))
end

function Media.PNG(width, height, frame)
    local rows = {}
    for y = 0, height - 1 do
        local row = { "\0" }
        for x = 1, width do
            local i = y * width + x
            local pixel = frame.Pixels[i]
            local color = pixel or Color3.new(0, 0, 0)
            local alpha = pixel and (frame.Alphas and frame.Alphas[i] or 1) or 0
            row[#row + 1] = string.char(math.clamp(math.floor(color.R * 255 + 0.5), 0, 255),
                math.clamp(math.floor(color.G * 255 + 0.5), 0, 255),
                math.clamp(math.floor(color.B * 255 + 0.5), 0, 255),
                math.clamp(math.floor(alpha * 255 + 0.5), 0, 255))
        end
        rows[#rows + 1] = table.concat(row)
    end
    local raw = table.concat(rows)
    local blocks = { "\120\1" }
    for p = 1, #raw, 65535 do
        local size = math.min(65535, #raw - p + 1)
        local inverse = 65535 - size
        blocks[#blocks + 1] = string.char(p + size > #raw and 1 or 0, size % 256,
            math.floor(size / 256), inverse % 256, math.floor(inverse / 256)) .. raw:sub(p, p + size - 1)
    end
    local a, b = 1, 0
    for i = 1, #raw do a = (a + raw:byte(i)) % 65521; b = (b + a) % 65521 end
    blocks[#blocks + 1] = be32(b * 65536 + a)
    return "\137PNG\r\n\26\n" .. chunk("IHDR", be32(width) .. be32(height) .. "\8\6\0\0\0")
        .. chunk("IDAT", table.concat(blocks)) .. chunk("IEND", "")
end

local sequence = 0
local session = tostring(os.time()) .. tostring({}):gsub("[^%w]", "")
local function publish(data: string, extension, key)
    local write = Media.Runtime("writefile")
    local asset = Media.Runtime("getcustomasset") or Media.Runtime("getsynasset")
    if not write or not asset then return nil, "Local media requires writefile and getcustomasset" end
    local folder = "reborn-media-cache"
    local make, exists = Media.Runtime("makefolder"), Media.Runtime("isfolder")
    local prefix = folder .. "-"
    if make and exists then
        local ok, found = pcall(exists, folder)
        if ok and (found or pcall(make, folder)) then prefix = folder .. "/" end
    end
    local name = prefix .. (key or string.format("%08x", checksum(data))) .. "-" .. tostring(#data) .. "." .. extension
    local read = Media.Runtime("readfile")
    local matched = false
    if read then
        local found, cached = pcall(read, name)
        matched = found and cached == data
        if found and not matched then
            sequence = sequence + 1
            name = prefix .. session .. "-" .. tostring(sequence) .. "." .. extension
        end
    end
    local ok, uri = pcall(function()
        if not matched then write(name, data) end
        return asset(name)
    end)
    if ok and type(uri) == "string" and uri ~= "" then return uri end
    return nil, "The runtime could not import this local file"
end

function Media.ImportPNG(bytes)
    return publish(bytes, "png")
end

function Media.ValidateVideo(manifest, bytes, crc)
    if type(manifest) ~= "table" or (manifest.Version ~= 1 and manifest.Version ~= 2) then return nil, "Invalid video import version" end
    if manifest.SourceBytes ~= bytes or manifest.SourceCRC ~= crc then return nil, "Video changed; import it again" end
    local function integer(value, low, high)
        return type(value) == "number" and value == value and value % 1 == 0 and value >= low and value <= high
    end
    if not integer(manifest.Width, 2, 1024) or not integer(manifest.Height, 2, 1024)
        or not integer(manifest.FPS, 1, 60) or not integer(manifest.FrameCount, 1, 1800) then
        return nil, "Invalid video frame dimensions or timing"
    end
    if type(manifest.Folder) ~= "string" or #manifest.Folder > 100
        or not manifest.Folder:match("^reborn%-video%-[%w%-]+$") then return nil, "Invalid video cache folder" end
    if type(manifest.Atlases) ~= "table" or #manifest.Atlases < 1 or #manifest.Atlases > 128 then
        return nil, "Invalid video atlas count"
    end
    local count, pixels = 0, 0
    local padding = manifest.Version == 2 and manifest.Padding or 0
    if not integer(padding, 0, 4) then return nil, "Invalid video frame padding" end
    local cellWidth, cellHeight = manifest.Width + 2 * padding, manifest.Height + 2 * padding
    local limit = manifest.Version == 2 and 1024 or 2048
    for _, atlas in ipairs(manifest.Atlases) do
        if type(atlas) ~= "table" or type(atlas.File) ~= "string" or not atlas.File:match("^%d%d%d%d%.png$")
            or type(atlas.CRC) ~= "string" or #atlas.CRC ~= 8 or not atlas.CRC:match("^%x+$")
            or not integer(atlas.Bytes, 24, 20 * 1024 * 1024)
            or not integer(atlas.Columns, 1, 1024) or not integer(atlas.Rows, 1, 1024)
            or not integer(atlas.Frames, 1, 1800) or atlas.Frames > atlas.Columns * atlas.Rows
            or atlas.Columns * cellWidth > limit or atlas.Rows * cellHeight > limit then
            return nil, "Invalid video atlas geometry"
        end
        count = count + atlas.Frames
        pixels = pixels + atlas.Columns * cellWidth * atlas.Rows * cellHeight
    end
    if count ~= manifest.FrameCount or pixels > 64 * 1024 * 1024 then return nil, "Video atlas exceeds its frame or texture budget" end
    return manifest
end

local function importedVideo(path, data: string, active)
    local read = Media.Runtime("readfile")
    local parent = path:match("^(.*[/\\])") or ""
    local crc = string.format("%08x", checksum(data))
    local http = game:GetService("HttpService")
    local deadline = os.clock() + 45
    local manifest, failure
    repeat
        if active and not active() then return nil, "Cancelled" end
        local ok, json = pcall(read, path .. ".reborn.json")
        failure = "Import this local video with tools/import-videos.mjs, then select it again"
        if ok and type(json) == "string" and #json <= 65536 then
            local parsed, value = pcall(http.JSONDecode, http, json)
            if parsed then manifest, failure = Media.ValidateVideo(value, #data, crc) end
        end
        if manifest then break end
        local watching, status = pcall(function() return http:JSONDecode(read(parent .. ".reborn-video-importer.json")) end)
        if not watching or type(status) ~= "table" or status.Version ~= 1 or type(status.Updated) ~= "number"
            or math.abs(os.time() - status.Updated) > 15 or os.clock() >= deadline then return nil, failure end
        task.wait(0.2)
    until false
    local frames, size = {}, Vector2.new(manifest.Width, manifest.Height)
    local padding = manifest.Version == 2 and manifest.Padding or 0
    local cellWidth, cellHeight = manifest.Width + 2 * padding, manifest.Height + 2 * padding
    for _, atlas in ipairs(manifest.Atlases) do
        local found, image = pcall(read, parent .. manifest.Folder .. "/" .. atlas.File)
        if not found or type(image) ~= "string" or #image ~= atlas.Bytes
            or image:sub(1, 8) ~= "\137PNG\r\n\26\n" then return nil, "Video atlas is missing or invalid; import the video again" end
        local header = buffer.fromstring(image:sub(17, 24))
        local function big(offset)
            return buffer.readu8(header, offset) * 16777216 + buffer.readu8(header, offset + 1) * 65536
                + buffer.readu8(header, offset + 2) * 256 + buffer.readu8(header, offset + 3)
        end
        if big(0) ~= atlas.Columns * cellWidth or big(4) ~= atlas.Rows * cellHeight then
            return nil, "Video atlas dimensions do not match its manifest"
        end
        local uri, why = publish(image, "png", atlas.CRC:lower())
        if not uri then return nil, why end
        local loaded, reason = Media.Preload(uri, active)
        if not loaded then return nil, reason end
        for i = 0, atlas.Frames - 1 do
            frames[#frames + 1] = { Uri = uri, RectSize = size,
                RectOffset = Vector2.new(i % atlas.Columns * cellWidth + padding, math.floor(i / atlas.Columns) * cellHeight + padding),
                SheetSize = Vector2.new(atlas.Columns * cellWidth, atlas.Rows * cellHeight),
                Delay = 1 / manifest.FPS }
        end
        if active and not active() then return nil, "Cancelled" end
    end
    return { Kind = "image", Uri = frames[1].Uri, Frames = frames, Loaded = true, ImportedVideo = true,
        RectSize = frames[1].RectSize, RectOffset = frames[1].RectOffset, Duration = #frames / manifest.FPS,
        FPS = manifest.FPS }
end

local function iconPNG(data: string)
    if #data < 6 then return nil, "Invalid icon directory" end
    local count = data:byte(5) + data:byte(6) * 256
    if count < 1 or count > 256 or #data < 6 + count * 16 then return nil, "Invalid icon directory" end

    local directory = buffer.fromstring(data:sub(1, 6 + count * 16))
    local best, area = nil, 0
    for i = 0, count - 1 do
        local p = 6 + i * 16
        local size = buffer.readu32(directory, p + 8)
        local offset = buffer.readu32(directory, p + 12)
        if size < 8 or offset + size > #data then continue end
        if data:sub(offset + 1, offset + 8) ~= "\137PNG\r\n\26\n" then continue end

        local w, h = data:byte(p + 1, p + 2)
        local pixels = (w == 0 and 256 or w) * (h == 0 and 256 or h)
        if pixels > area then
            best, area = data:sub(offset + 1, offset + size), pixels
        end
    end
    if not best then return nil, "This icon needs a PNG-encoded image entry" end
    return best
end

local function localFile(path)
    local read = Media.Runtime("readfile")
    if not read then return nil, "Local file access is unavailable" end
    local ok, data = pcall(read, path)
    if not ok or type(data) ~= "string" then return nil, "Local media file could not be read" end
    local format = Media.Format(data, path)
    if not format then return nil, "Unsupported media format" end
    if format == "webm" or format == "mp4" then
        if #data > 64 * 1024 * 1024 then return nil, "Video exceeds the 64 MB limit" end
        return data, format, true
    end
    if #data > 6 * 1024 * 1024 then return nil, "Image exceeds the 6 MB limit" end
    if format == "ico" then
        local png, reason = iconPNG(data)
        if not png then return nil, reason end
        return png, "png"
    end
    return data, format
end

local function publishFrames(decoded, active)
    local frames = {}
    for _, frame in ipairs(decoded.Frames) do
        if active and not active() then return nil, "Cancelled" end
        local uri, reason = publish(Media.PNG(decoded.Width, decoded.Height, frame), "png")
        if not uri then return nil, reason end
        frames[#frames + 1] = { Uri = uri, Delay = math.max(0.02, tonumber(frame.Delay) or 0.1) }
        task.wait()
    end
    if #frames == 0 then return nil, "Image has no frames" end
    for _, frame in ipairs(frames) do
        local loaded, reason = Media.Preload(frame.Uri, active)
        if not loaded then return nil, reason end
    end
    return { Kind = "image", Uri = frames[1].Uri, Frames = frames, Loaded = true }
end

local function loadImage(data, format, options, active)
    local decoder = options.DecodeImage
    if format == "gif" then
        decoder = options.DecodeGIF
    else
        local uri = publish(data, format)
        if uri then
            local loaded = Media.Preload(uri, active)
            if active and not active() then return nil, "Cancelled" end
            if loaded then return { Kind = "image", Uri = uri, Loaded = true } end
        end
    end
    if not decoder then return nil, "This format is not supported by the runtime" end
    local decoded, why = decoder(data, { Resolution = options.Resolution })
    if not decoded then return nil, why or "Media could not be decoded" end
    return publishFrames(decoded, active)
end

function Media.Load(value, options, active)
    options = options or {}
    local source, failure = Media.Source(value)
    if not source then return nil, failure end
    if active and not active() then return nil, "Cancelled" end
    if source.Uri then
        return { Kind = options.MediaType == "Video" and "video" or "image", Uri = source.Uri }
    end
    local data, format, video = localFile(source.Path)
    if not data then return nil, format end
    if video then
        if not options.AllowVideo then return nil, "Videos are supported as backgrounds" end
        return importedVideo(source.Path, data, active)
    end
    return loadImage(data, format, options, active)
end

return Media
