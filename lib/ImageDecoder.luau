local band = bit32.band
local rshift = bit32.rshift

local function u16be(s, p)
    local a, b = s:byte(p, p + 1)
    if not b then
        error("Truncated image data")
    end
    return a * 256 + b
end

local function u32be(s, p)
    return u16be(s, p) * 65536 + u16be(s, p + 2)
end

local function u32le(s, p)
    local a, b, c, d = s:byte(p, p + 3)
    if not d then
        error("Truncated image data")
    end
    return a + b * 256 + c * 65536 + d * 16777216
end

local function sampleSize(width, height, options)
    if width < 1 or height < 1 or width > 4096 or height > 4096 or width * height > 4194304 then
        error("Image dimensions exceed supported limits")
    end
    local maximum = math.clamp(math.floor(tonumber(options.Resolution) or 48), 12, 72)
    local ratio = math.min(1, maximum / math.max(width, height))
    local sw = math.max(1, math.floor(width * ratio + 0.5))
    local sh = math.max(1, math.floor(height * ratio + 0.5))
    local xs, ys = {}, {}
    for x = 1, sw do
        xs[x] = math.min(width - 1, math.floor((x - 0.5) * width / sw))
    end
    for y = 1, sh do
        ys[y] = math.min(height - 1, math.floor((y - 0.5) * height / sh))
    end
    return sw, sh, xs, ys
end

local function pixelsResult(width, height, options)
    local sw, sh, xs, ys = sampleSize(width, height, options)
    local pixels, alphas = {}, {}
    return {
        Width = sw,
        Height = sh,
        OriginalWidth = width,
        OriginalHeight = height,
        Frames = { { Pixels = pixels, Alphas = alphas, Delay = 0.1 } },
    },
        xs,
        ys,
        pixels,
        alphas
end

local function buildHuffman(lengths)
    local counts, nextCodes, maps = {}, {}, {}
    for i = 1, #lengths do
        local n = lengths[i]
        if n < 0 or n > 16 then
            error("Invalid compressed image code length")
        end
        if n > 0 then
            counts[n] = (counts[n] or 0) + 1
        end
    end
    local value = 0
    for n = 1, 16 do
        value = (value + (counts[n - 1] or 0)) * 2
        nextCodes[n] = value
        maps[n] = {}
        if value + (counts[n] or 0) > 2 ^ n then
            error("Oversubscribed compressed image codes")
        end
    end
    for symbol = 0, #lengths - 1 do
        local n = lengths[symbol + 1]
        if n > 0 then
            local code = nextCodes[n]
            maps[n][code] = symbol
            nextCodes[n] = code + 1
        end
    end
    return maps
end

local function inflate(zlib: string, expected)
    if #zlib < 6 then
        error("Truncated PNG compression stream")
    end
    local cmf, flg = zlib:byte(1, 2)
    if band(cmf, 15) ~= 8 or math.floor(cmf / 16) > 7 or (cmf * 256 + flg) % 31 ~= 0 or band(flg, 32) ~= 0 then
        error("Unsupported PNG compression")
    end
    local output = buffer.create(expected)
    local written = 0
    local position, bits, count = 3, 0, 0
    local function readBits(n)
        while count < n do
            local byte = zlib:byte(position)
            if not byte then
                error("Truncated PNG deflate stream")
            end
            bits = bits + byte * 2 ^ count
            count = count + 8
            position = position + 1
        end
        local value = bits % 2 ^ n
        bits = math.floor(bits / 2 ^ n)
        count = count - n
        return value
    end
    local function huffman(tree)
        local code = 0
        for n = 1, 16 do
            code = code * 2 + readBits(1)
            local symbol = tree[n][code]
            if symbol ~= nil then
                return symbol
            end
        end
        error("Invalid PNG Huffman symbol")
    end
    local lengthBase = {
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10,
        11,
        13,
        15,
        17,
        19,
        23,
        27,
        31,
        35,
        43,
        51,
        59,
        67,
        83,
        99,
        115,
        131,
        163,
        195,
        227,
        258,
    }
    local lengthExtra = { 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0 }
    local distanceBase = {
        1,
        2,
        3,
        4,
        5,
        7,
        9,
        13,
        17,
        25,
        33,
        49,
        65,
        97,
        129,
        193,
        257,
        385,
        513,
        769,
        1025,
        1537,
        2049,
        3073,
        4097,
        6145,
        8193,
        12289,
        16385,
        24577,
    }
    local distanceExtra =
        { 0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13 }
    local fixedLiteral, fixedDistance
    local steps = 0
    local final = false
    repeat
        final = readBits(1) == 1
        local kind = readBits(2)
        if kind == 0 then
            readBits(count % 8)
            local len = readBits(16)
            local notlen = readBits(16)
            if band(len + notlen, 65535) ~= 65535 then
                error("Invalid PNG stored block")
            end
            if written + len > expected then
                error("PNG expands past its dimensions")
            end
            for _ = 1, len do
                buffer.writeu8(output, written, readBits(8))
                written = written + 1
            end
        else
            if kind == 3 then
                error("Unsupported PNG deflate block")
            end
            local literalTree, distanceTree
            if kind == 1 then
                if not fixedLiteral then
                    local lengths = {}
                    for i = 0, 287 do
                        lengths[i + 1] = i <= 143 and 8 or i <= 255 and 9 or i <= 279 and 7 or 8
                    end
                    fixedLiteral = buildHuffman(lengths)
                    fixedDistance = buildHuffman(table.create(32, 5))
                end
                literalTree, distanceTree = fixedLiteral, fixedDistance
            else
                local nlit, ndist, ncode = readBits(5) + 257, readBits(5) + 1, readBits(4) + 4
                if nlit > 286 or ndist > 32 then
                    error("Invalid PNG Huffman table sizes")
                end
                local order = { 17, 18, 19, 1, 9, 8, 10, 7, 11, 6, 12, 5, 13, 4, 14, 3, 15, 2, 16 }
                local codeLengths = table.create(19, 0)
                for i = 1, ncode do
                    codeLengths[order[i]] = readBits(3)
                end
                local codeTree = buildHuffman(codeLengths)
                local lengths = {}
                while #lengths < nlit + ndist do
                    local value = huffman(codeTree)
                    if value <= 15 then
                        lengths[#lengths + 1] = value
                    else
                        local repeats, previous
                        if value == 16 then
                            if #lengths == 0 then
                                error("Invalid PNG repeated Huffman length")
                            end
                            repeats, previous = readBits(2) + 3, lengths[#lengths]
                        elseif value == 17 then
                            repeats, previous = readBits(3) + 3, 0
                        else
                            repeats, previous = readBits(7) + 11, 0
                        end
                        if #lengths + repeats > nlit + ndist then
                            error("Invalid PNG Huffman repeats")
                        end
                        for _ = 1, repeats do
                            lengths[#lengths + 1] = previous
                        end
                    end
                end
                local lit, dist = {}, {}
                for i = 1, nlit do
                    lit[i] = lengths[i]
                end
                for i = 1, ndist do
                    dist[i] = lengths[nlit + i]
                end
                literalTree, distanceTree = buildHuffman(lit), buildHuffman(dist)
            end
            while true do
                steps = steps + 1
                if steps % 8192 == 0 then
                    task.wait()
                end
                local symbol = huffman(literalTree)
                if symbol < 256 then
                    if written >= expected then
                        error("PNG expands past its dimensions")
                    end
                    buffer.writeu8(output, written, symbol)
                    written = written + 1
                elseif symbol == 256 then
                    break
                else
                    local idx = symbol - 256
                    if idx < 1 or idx > 29 then
                        error("Invalid PNG match length")
                    end
                    local length = lengthBase[idx] + readBits(lengthExtra[idx])
                    local d = huffman(distanceTree) + 1
                    if d > 30 then
                        error("Invalid PNG match distance")
                    end
                    local distance = distanceBase[d] + readBits(distanceExtra[d])
                    if distance > written or written + length > expected then
                        error("Invalid PNG deflate backreference")
                    end
                    for _ = 1, length do
                        buffer.writeu8(output, written, buffer.readu8(output, written - distance))
                        written = written + 1
                    end
                end
            end
        end
    until final
    if written ~= expected then
        error("Incomplete PNG pixel data")
    end
    return output
end

local function decodePNG(data, options)
    if data:sub(1, 8) ~= "\137PNG\r\n\26\n" then
        error("Invalid PNG signature")
    end
    local position = 9
    local width, height, depth, kind, interlace
    local palette, transparency, idat = {}, nil, {}
    local finished = false
    while position + 11 <= #data do
        local length = u32be(data, position)
        local tag = data:sub(position + 4, position + 7)
        if length > 6 * 1024 * 1024 or position + 11 + length > #data then
            error("Invalid PNG chunk length")
        end
        local value = data:sub(position + 8, position + 7 + length)
        position = position + length + 12
        if tag == "IHDR" then
            if width then
                error("Repeated PNG header")
            end
            if length ~= 13 then
                error("Invalid PNG header")
            end
            width, height = u32be(value, 1), u32be(value, 5)
            depth, kind = value:byte(9, 10)
            if value:byte(11) ~= 0 or value:byte(12) ~= 0 then
                error("Unsupported PNG compression or filter method")
            end
            interlace = value:byte(13)
        elseif tag == "PLTE" then
            if length % 3 ~= 0 or length > 768 then
                error("Invalid PNG palette")
            end
            for i = 1, length, 3 do
                palette[#palette + 1] = { value:byte(i, i + 2) }
            end
        elseif tag == "tRNS" then
            transparency = value
        elseif tag == "IDAT" then
            idat[#idat + 1] = value
        elseif tag == "IEND" then
            finished = true
            break
        elseif tag:byte(1) >= 65 and tag:byte(1) <= 90 then
            error("Unsupported critical PNG chunk: " .. tag)
        end
    end
    if not finished or not width or #idat == 0 then
        error("Incomplete PNG")
    end
    if interlace ~= 0 and interlace ~= 1 then
        error("Unsupported PNG interlace method")
    end
    local channels = ({ [0] = 1, [2] = 3, [3] = 1, [4] = 2, [6] = 4 })[kind]
    if not channels then
        error("Unsupported PNG color type")
    end
    if (kind == 2 or kind == 4 or kind == 6) and depth ~= 8 and depth ~= 16 then
        error("Unsupported PNG color precision")
    end
    if (kind == 0 or kind == 3) and depth ~= 1 and depth ~= 2 and depth ~= 4 and depth ~= 8 and depth ~= 16 then
        error("Unsupported PNG bit depth")
    end
    if kind == 3 and (depth == 16 or #palette == 0) then
        error("Unsupported PNG palette")
    end
    local result, xs, ys, pixels, alphas = pixelsResult(width, height, options)
    local sampledRows = {}
    for sy, y in ipairs(ys) do
        sampledRows[y] = sy
    end
    local passes = interlace == 1
            and {
                { 0, 0, 8, 8 },
                { 4, 0, 8, 8 },
                { 0, 4, 4, 8 },
                { 2, 0, 4, 4 },
                { 0, 2, 2, 4 },
                { 1, 0, 2, 2 },
                { 0, 1, 1, 2 },
            }
        or { { 0, 0, 1, 1 } }
    local expected = 0
    for _, pass in ipairs(passes) do
        local pw = math.max(0, math.ceil((width - pass[1]) / pass[3]))
        local ph = math.max(0, math.ceil((height - pass[2]) / pass[4]))
        pass.Width, pass.Height = pw, ph
        pass.RowBytes = math.ceil(pw * channels * depth / 8)
        if pw > 0 and ph > 0 then
            expected = expected + ph * (pass.RowBytes + 1)
        end
    end
    if expected > 16 * 1024 * 1024 then
        error("PNG pixel data exceeds supported limits")
    end
    local raw = inflate(table.concat(idat), expected)
    local offset = 0
    local bpp = math.max(1, math.ceil(channels * depth / 8))
    local function valueAt(row, x, channel)
        local index = x * channels + channel - 1
        if depth == 16 then
            return buffer.readu8(row, index * 2)
        end
        if depth == 8 then
            return buffer.readu8(row, index)
        end
        local bitIndex = index * depth
        return band(rshift(buffer.readu8(row, math.floor(bitIndex / 8)), 8 - depth - bitIndex % 8), 2 ^ depth - 1)
    end
    local function colorAt(row, x)
        local red, green, blue, alpha = 0, 0, 0, 255
        if kind == 3 then
            local index = valueAt(row, x, 1)
            local entry = palette[index + 1]
            if not entry then
                error("PNG references undefined palette color")
            end
            red, green, blue = entry[1], entry[2], entry[3]
            if transparency and index + 1 <= #transparency then
                alpha = transparency:byte(index + 1)
            end
        elseif kind == 0 or kind == 4 then
            local value = valueAt(row, x, 1)
            local gray = depth < 8 and math.floor(value * 255 / (2 ^ depth - 1) + 0.5) or value
            red, green, blue = gray, gray, gray
            if kind == 4 then
                alpha = valueAt(row, x, 2)
            elseif transparency and #transparency >= 2 and value == u16be(transparency, 1) then
                alpha = 0
            end
        else
            red = valueAt(row, x, 1)
            green = valueAt(row, x, 2)
            blue = valueAt(row, x, 3)
            if kind == 6 then
                alpha = valueAt(row, x, 4)
            elseif
                transparency
                and #transparency >= 6
                and red == u16be(transparency, 1)
                and green == u16be(transparency, 3)
                and blue == u16be(transparency, 5)
            then
                alpha = 0
            end
        end
        return red, green, blue, alpha
    end
    for _, pass in ipairs(passes) do
        local pw, ph, rowBytes = pass.Width, pass.Height, pass.RowBytes
        if pw > 0 and ph > 0 then
            local previous = buffer.create(rowBytes)
            for y = 0, ph - 1 do
                local filter = buffer.readu8(raw, offset)
                offset = offset + 1
                if filter > 4 then
                    error("Unsupported PNG row filter")
                end
                local row = buffer.create(rowBytes)
                for i = 0, rowBytes - 1 do
                    local sample = buffer.readu8(raw, offset + i)
                    local a = i >= bpp and buffer.readu8(row, i - bpp) or 0
                    local b = buffer.readu8(previous, i)
                    local c = i >= bpp and buffer.readu8(previous, i - bpp) or 0
                    local prediction = 0
                    if filter == 1 then
                        prediction = a
                    elseif filter == 2 then
                        prediction = b
                    elseif filter == 3 then
                        prediction = math.floor((a + b) / 2)
                    elseif filter == 4 then
                        local p = a + b - c
                        local pa, pb, pc = math.abs(p - a), math.abs(p - b), math.abs(p - c)
                        prediction = pa <= pb and pa <= pc and a or pb <= pc and b or c
                    end
                    buffer.writeu8(row, i, (sample + prediction) % 256)
                end
                offset = offset + rowBytes
                local fullY = pass[2] + y * pass[4]
                local sy = sampledRows[fullY]
                if sy then
                    for sx, fullX in ipairs(xs) do
                        if fullX >= pass[1] and (fullX - pass[1]) % pass[3] == 0 then
                            local x = (fullX - pass[1]) / pass[3]
                            local red, green, blue, alpha = colorAt(row, x)
                            local idx = (sy - 1) * result.Width + sx
                            pixels[idx] = Color3.fromRGB(red, green, blue)
                            alphas[idx] = alpha / 255
                        end
                    end
                end
                previous = row
                if y % 128 == 127 then
                    task.wait()
                end
            end
        end
    end
    return result
end

local function decodeBMP(data, options)
    if data:sub(1, 2) ~= "BM" or #data < 54 then
        error("Invalid BMP")
    end
    local pixelOffset = u32le(data, 11)
    local infoSize = u32le(data, 15)
    if infoSize < 40 then
        error("Unsupported BMP header")
    end
    local width, rawHeight = u32le(data, 19), u32le(data, 23)
    local height = rawHeight >= 2147483648 and (4294967296 - rawHeight) or rawHeight
    if u16be(string.reverse(data:sub(27, 28)), 1) ~= 1 then
        error("Unsupported BMP planes")
    end
    local bits = data:byte(29) + 256 * data:byte(30)
    if bits ~= 24 and bits ~= 32 then
        error("Only 24-bit and 32-bit BMP images are supported")
    end
    if u32le(data, 31) ~= 0 then
        error("Compressed BMP images are unsupported")
    end
    local result, xs, ys, pixels, alphas = pixelsResult(width, height, options)
    local pitch = math.floor((width * bits + 31) / 32) * 4
    if pixelOffset + pitch * height > #data then
        error("Truncated BMP pixel data")
    end
    for sy, y in ipairs(ys) do
        local row = rawHeight >= 2147483648 and y or height - 1 - y
        for sx, x in ipairs(xs) do
            local p = pixelOffset + row * pitch + x * (bits / 8) + 1
            local blue, green, red = data:byte(p, p + 2)
            local index = (sy - 1) * result.Width + sx
            pixels[index] = Color3.fromRGB(red, green, blue)
            alphas[index] = 1
        end
    end
    return result
end

local function decodeJPEG(data, options)
    if data:byte(1) ~= 255 or data:byte(2) ~= 216 then
        error("Invalid JPEG signature")
    end
    local zigzag = {}
    for diagonal = 0, 14 do
        local low, high = math.max(0, diagonal - 7), math.min(7, diagonal)
        if diagonal % 2 == 0 then
            for y = high, low, -1 do
                zigzag[#zigzag + 1] = y * 8 + diagonal - y + 1
            end
        else
            for y = low, high do
                zigzag[#zigzag + 1] = y * 8 + diagonal - y + 1
            end
        end
    end
    local quantization, huffmanDC, huffmanAC = {}, {}, {}
    local width, height, components, componentById
    local restartInterval = 0
    local scanData, scanSelectors
    local position = 3
    while position <= #data do
        if data:byte(position) ~= 255 then
            error("Malformed JPEG marker")
        end
        repeat
            position = position + 1
        until data:byte(position) ~= 255
        local marker = data:byte(position)
        if not marker then
            error("Truncated JPEG marker")
        end
        position = position + 1
        if marker == 217 then
            break
        end
        if
            marker == 218
            or marker == 219
            or marker == 196
            or marker == 192
            or marker == 194
            or marker == 221
            or (marker >= 224 and marker <= 239)
            or marker == 254
        then
            local length = u16be(data, position)
            if length < 2 or position + length - 1 > #data then
                error("Truncated JPEG segment")
            end
            local part = data:sub(position + 2, position + length - 1)
            position = position + length
            if marker == 219 then
                local p = 1
                while p <= #part do
                    local tag = part:byte(p)
                    p = p + 1
                    local precision, index = math.floor(tag / 16), band(tag, 15)
                    if precision ~= 0 or index > 3 or p + 63 > #part then
                        error("Unsupported JPEG quantization table")
                    end
                    local tableValues = {}
                    for k = 1, 64 do
                        tableValues[zigzag[k]] = part:byte(p)
                        p = p + 1
                    end
                    quantization[index] = tableValues
                end
            elseif marker == 196 then
                local p = 1
                while p <= #part do
                    local tag = part:byte(p)
                    p = p + 1
                    local category, index = math.floor(tag / 16), band(tag, 15)
                    if category > 1 or index > 3 or p + 15 > #part then
                        error("Unsupported JPEG Huffman table")
                    end
                    local counts, total = {}, 0
                    for n = 1, 16 do
                        counts[n] = part:byte(p)
                        total = total + counts[n]
                        p = p + 1
                    end
                    if p + total - 1 > #part then
                        error("Incomplete JPEG Huffman table")
                    end
                    local lengths, symbols = {}, {}
                    for n = 1, 16 do
                        for _ = 1, counts[n] do
                            symbols[#symbols + 1] = part:byte(p)
                            lengths[#lengths + 1] = n
                            p = p + 1
                        end
                    end
                    local maps, nextCodes, code = {}, {}, 0
                    for n = 1, 16 do
                        code = (code + (counts[n - 1] or 0)) * 2
                        if code + counts[n] > 2 ^ n then
                            error("Invalid JPEG Huffman codes")
                        end
                        nextCodes[n] = code
                        maps[n] = {}
                    end
                    for i, n in ipairs(lengths) do
                        maps[n][nextCodes[n]] = symbols[i]
                        nextCodes[n] = nextCodes[n] + 1
                    end
                    if category == 0 then
                        huffmanDC[index] = maps
                    else
                        huffmanAC[index] = maps
                    end
                end
            elseif marker == 192 then
                if components then
                    error("Repeated JPEG frame header")
                end
                if part:byte(1) ~= 8 then
                    error("Only 8-bit JPEG images are supported")
                end
                height, width = u16be(part, 2), u16be(part, 4)
                local number = part:byte(6)
                if number ~= 1 and number ~= 3 then
                    error("Only grayscale and RGB JPEG images are supported")
                end
                if #part ~= 6 + number * 3 then
                    error("Invalid JPEG frame header")
                end
                sampleSize(width, height, options)
                components, componentById = {}, {}
                for i = 1, number do
                    local j = 7 + (i - 1) * 3
                    local id, sampling, qt = part:byte(j, j + 2)
                    local h, v = math.floor(sampling / 16), band(sampling, 15)
                    if h < 1 or h > 4 or v < 1 or v > 4 or qt > 3 then
                        error("Unsupported JPEG sampling factors")
                    end
                    local component = { Id = id, H = h, V = v, QT = qt, DC = 0 }
                    if componentById[id] then
                        error("Repeated JPEG component")
                    end
                    components[i] = component
                    componentById[id] = component
                end
            elseif marker == 194 then
                error("Progressive JPEG is not supported; use PNG or baseline JPEG")
            elseif marker == 221 then
                if #part ~= 2 then
                    error("Invalid JPEG restart interval")
                end
                restartInterval = u16be(part, 1)
            elseif marker == 218 then
                if not components then
                    error("JPEG has no frame header")
                end
                local count = part:byte(1)
                if count ~= #components or #part ~= count * 2 + 4 then
                    error("Only single-scan JPEG images are supported")
                end
                scanSelectors = {}
                for i = 1, count do
                    local id, selector = part:byte(i * 2, i * 2 + 1)
                    local component = componentById[id]
                    if not component then
                        error("Unknown JPEG scan component")
                    end
                    component.DCTable = math.floor(selector / 16)
                    component.ACTable = band(selector, 15)
                    scanSelectors[#scanSelectors + 1] = component
                end
                if part:byte(#part - 2) ~= 0 or part:byte(#part - 1) ~= 63 or part:byte(#part) ~= 0 then
                    error("Only baseline JPEG scans are supported")
                end
                scanData = position
                break
            end
        elseif marker ~= 1 and not (marker >= 208 and marker <= 215) then
            error("Unsupported JPEG frame marker " .. tostring(marker))
        end
    end
    if not scanData or not components then
        error("Incomplete JPEG image")
    end
    local compressed = buffer.create(#data - scanData + 1)
    local segmentRanges = {}
    local out, begin, positionAfter = 0, 0, scanData
    while positionAfter <= #data do
        local byte = data:byte(positionAfter)
        if byte == 255 then
            local nextPos = positionAfter + 1
            while data:byte(nextPos) == 255 do
                nextPos = nextPos + 1
            end
            local marker = data:byte(nextPos)
            if marker == 0 then
                buffer.writeu8(compressed, out, 255)
                out = out + 1
                positionAfter = nextPos + 1
            elseif marker and marker >= 208 and marker <= 215 then
                segmentRanges[#segmentRanges + 1] = { Start = begin, Stop = out }
                begin = out
                positionAfter = nextPos + 1
            else
                break
            end
        else
            buffer.writeu8(compressed, out, byte)
            out = out + 1
            positionAfter = positionAfter + 1
        end
    end
    segmentRanges[#segmentRanges + 1] = { Start = begin, Stop = out }
    local maxH, maxV = 1, 1
    for _, c in ipairs(components) do
        maxH = math.max(maxH, c.H)
        maxV = math.max(maxV, c.V)
        if not quantization[c.QT] or not huffmanDC[c.DCTable] or not huffmanAC[c.ACTable] then
            error("Missing JPEG decoder table")
        end
    end
    local mcuW, mcuH = maxH * 8, maxV * 8
    local mcuCols, mcuRows = math.ceil(width / mcuW), math.ceil(height / mcuH)
    local result, xs, ys, pixels, alphas = pixelsResult(width, height, options)
    local sampleColumns, sampleRows = {}, {}
    for sx, x in ipairs(xs) do
        local col = math.floor(x / mcuW) + 1
        sampleColumns[col] = sampleColumns[col] or {}
        table.insert(sampleColumns[col], { Index = sx, Pixel = x % mcuW })
    end
    for sy, y in ipairs(ys) do
        local row = math.floor(y / mcuH) + 1
        sampleRows[row] = sampleRows[row] or {}
        table.insert(sampleRows[row], { Index = sy, Pixel = y % mcuH })
    end
    local basis = {}
    for x = 0, 7 do
        basis[x] = {}
        for u = 0, 7 do
            basis[x][u + 1] = (u == 0 and 1 / math.sqrt(2) or 1) * math.cos((2 * x + 1) * u * math.pi / 16)
        end
    end
    local function sampleComponent(c, x, y)
        local bx = math.floor(x * c.H / maxH)
        local by = math.floor(y * c.V / maxV)
        local block = c.Blocks[math.floor(by / 8) * c.H + math.floor(bx / 8) + 1]
        local tx, ty = basis[bx % 8], basis[by % 8]
        local sum = 0
        for v = 0, 7 do
            local vco = ty[v + 1]
            local offset = v * 8
            for u = 0, 7 do
                local coefficient = block[offset + u + 1]
                if coefficient and coefficient ~= 0 then
                    sum = sum + coefficient * tx[u + 1] * vco
                end
            end
        end
        return math.clamp(sum / 4 + 128, 0, 255)
    end
    local segmentIndex = 1
    local segment = segmentRanges[segmentIndex]
    local cursor, bitValue, bitCount = segment.Start, 0, 0
    local function readBits(n)
        while bitCount < n do
            if cursor >= segment.Stop then
                error("Truncated JPEG entropy data")
            end
            bitValue = bitValue * 256 + buffer.readu8(compressed, cursor)
            cursor = cursor + 1
            bitCount = bitCount + 8
        end
        local value = math.floor(bitValue / 2 ^ (bitCount - n)) % 2 ^ n
        bitCount = bitCount - n
        bitValue = bitValue % 2 ^ bitCount
        return value
    end
    local function huff(tree)
        local code = 0
        for n = 1, 16 do
            code = code * 2 + readBits(1)
            local result = tree[n][code]
            if result ~= nil then
                return result
            end
        end
        error("Invalid JPEG Huffman code")
    end
    local function signedValue(n)
        if n == 0 then
            return 0
        end
        if n > 16 then
            error("Invalid JPEG coefficient")
        end
        local value = readBits(n)
        if value < 2 ^ (n - 1) then
            value = value - (2 ^ n - 1)
        end
        return value
    end
    local function decodeBlock(component)
        local block = {}
        local qt = quantization[component.QT]
        local dc = signedValue(huff(huffmanDC[component.DCTable]))
        component.DC = component.DC + dc
        block[1] = component.DC * qt[1]
        local index = 2
        while index <= 64 do
            local rs = huff(huffmanAC[component.ACTable])
            local run, size = math.floor(rs / 16), band(rs, 15)
            if size == 0 then
                if run == 0 then
                    break
                end
                if run ~= 15 then
                    error("Invalid JPEG AC run")
                end
                index = index + 16
            else
                index = index + run
                if index > 64 then
                    error("JPEG block coefficient overflow")
                end
                local actual = zigzag[index]
                block[actual] = signedValue(size) * qt[actual]
                index = index + 1
            end
        end
        return block
    end
    local currentMCU = 0
    for my = 1, mcuRows do
        for mx = 1, mcuCols do
            if restartInterval > 0 and currentMCU > 0 and currentMCU % restartInterval == 0 then
                segmentIndex = segmentIndex + 1
                segment = segmentRanges[segmentIndex]
                if not segment then
                    error("Missing JPEG restart marker")
                end
                cursor, bitValue, bitCount = segment.Start, 0, 0
                for _, component in ipairs(components) do
                    component.DC = 0
                end
            end
            for _, component in ipairs(scanSelectors) do
                component.Blocks = {}
                for _ = 1, component.H * component.V do
                    component.Blocks[#component.Blocks + 1] = decodeBlock(component)
                end
            end
            if sampleColumns[mx] and sampleRows[my] then
                for _, row in ipairs(sampleRows[my]) do
                    for _, col in ipairs(sampleColumns[mx]) do
                        local red, green, blue
                        if #components == 1 then
                            red = sampleComponent(components[1], col.Pixel, row.Pixel)
                            green, blue = red, red
                        else
                            local yy = sampleComponent(components[1], col.Pixel, row.Pixel)
                            local cb = sampleComponent(components[2], col.Pixel, row.Pixel) - 128
                            local cr = sampleComponent(components[3], col.Pixel, row.Pixel) - 128
                            red = math.clamp(yy + 1.402 * cr, 0, 255)
                            green = math.clamp(yy - 0.344136 * cb - 0.714136 * cr, 0, 255)
                            blue = math.clamp(yy + 1.772 * cb, 0, 255)
                        end
                        local idx = (row.Index - 1) * result.Width + col.Index
                        pixels[idx] =
                            Color3.fromRGB(math.floor(red + 0.5), math.floor(green + 0.5), math.floor(blue + 0.5))
                        alphas[idx] = 1
                    end
                end
            end
            currentMCU = currentMCU + 1
            if currentMCU % 256 == 0 then
                task.wait()
            end
        end
    end
    return result
end

local function decodeTGA(data: string, options)
    if #data < 18 or data:byte(2) ~= 0 then
        error("Unsupported TGA color map")
    end
    local kind, depth, flags = data:byte(3), data:byte(17), data:byte(18)
    local gray = kind == 3 or kind == 11
    local rle = kind == 10 or kind == 11
    if kind ~= 2 and kind ~= 3 and kind ~= 10 and kind ~= 11 then
        error("Unsupported TGA encoding")
    end
    if (gray and depth ~= 8 and depth ~= 16) or (not gray and depth ~= 24 and depth ~= 32) then
        error("Unsupported TGA pixel depth")
    end
    local w = data:byte(13) + data:byte(14) * 256
    local h = data:byte(15) + data:byte(16) * 256
    local result, xs, ys, pixels, alphas = pixelsResult(w, h, options)
    local selected = {}
    for y, sy in ipairs(ys) do
        for x, sx in ipairs(xs) do
            local sourceX = band(flags, 16) ~= 0 and w - 1 - sx or sx
            local sourceY = band(flags, 32) ~= 0 and sy or h - 1 - sy
            selected[sourceY * w + sourceX] = (y - 1) * result.Width + x
        end
    end
    local p, index, count = 19 + data:byte(1), 0, w * h
    local function pixel()
        local a, b, c, d = data:byte(p, p + depth / 8 - 1)
        if not a or (depth > 8 and not b) or (depth >= 24 and not c) or (depth == 32 and not d) then
            error("Truncated TGA data")
        end
        p = p + depth / 8
        if gray then
            return Color3.fromRGB(a, a, a), depth == 16 and b / 255 or 1
        end
        return Color3.fromRGB(c, b, a), depth == 32 and d / 255 or 1
    end
    while index < count do
        local repeated, n = false, 1
        if rle then
            local header = data:byte(p)
            if not header then
                error("Truncated TGA packet")
            end
            p = p + 1
            repeated, n = header >= 128, header % 128 + 1
        end
        if index + n > count then
            error("Invalid TGA packet length")
        end
        local color, alpha
        if repeated then
            color, alpha = pixel()
        end
        for _ = 1, n do
            if not repeated then
                color, alpha = pixel()
            end
            local target = selected[index]
            if target then
                pixels[target], alphas[target] = color, alpha
            end
            index = index + 1
        end
        if index % 8192 == 0 then
            task.wait()
        end
    end
    return result
end

local function decodeQOI(data, options)
    local w, h = u32be(data, 5), u32be(data, 9)
    if data:byte(13) ~= 3 and data:byte(13) ~= 4 then
        error("Invalid QOI channels")
    end
    local result, xs, ys, pixels, alphas = pixelsResult(w, h, options)
    local selected = {}
    for y, sy in ipairs(ys) do
        for x, sx in ipairs(xs) do
            selected[sy * w + sx] = (y - 1) * result.Width + x
        end
    end
    local cache, p, r, g, b, a, run = {}, 15, 0, 0, 0, 255, 0
    local function byte()
        local value = data:byte(p)
        if not value then
            error("Truncated QOI data")
        end
        p = p + 1
        return value
    end
    for i = 0, w * h - 1 do
        if run > 0 then
            run = run - 1
        else
            local tag = byte()
            if tag == 254 then
                r, g, b = byte(), byte(), byte()
            elseif tag == 255 then
                r, g, b, a = byte(), byte(), byte(), byte()
            elseif tag < 64 then
                local pixel = cache[tag] or { 0, 0, 0, 0 }
                r, g, b, a = pixel[1], pixel[2], pixel[3], pixel[4]
            elseif tag < 128 then
                r, g, b =
                    (r + math.floor(tag / 16) % 4 - 2) % 256,
                    (g + math.floor(tag / 4) % 4 - 2) % 256,
                    (b + tag % 4 - 2) % 256
            elseif tag < 192 then
                local second, dg = byte(), tag % 64 - 32
                r, g, b = (r + dg + math.floor(second / 16) - 8) % 256, (g + dg) % 256, (b + dg + second % 16 - 8) % 256
            else
                run = tag % 64
            end
            cache[(r * 3 + g * 5 + b * 7 + a * 11) % 64] = { r, g, b, a }
        end
        local target = selected[i]
        if target then
            pixels[target], alphas[target] = Color3.fromRGB(r, g, b), a / 255
        end
        if i % 8192 == 0 then
            task.wait()
        end
    end
    if run > 0 or data:sub(p, p + 7) ~= "\0\0\0\0\0\0\0\1" then
        error("Invalid QOI end marker")
    end
    return result
end

local function decode(data, options)
    if type(data) ~= "string" or #data < 16 then
        error("Invalid image data")
    end
    if #data > 6 * 1024 * 1024 then
        error("Image file exceeds 6 MB")
    end
    options = options or {}
    if data:sub(1, 8) == "\137PNG\r\n\26\n" then
        return decodePNG(data, options)
    elseif data:sub(1, 2) == "BM" then
        return decodeBMP(data, options)
    elseif data:byte(1) == 255 and data:byte(2) == 216 then
        return decodeJPEG(data, options)
    elseif data:sub(1, 4) == "qoif" then
        return decodeQOI(data, options)
    elseif
        data:byte(2) == 0
        and (data:byte(3) == 2 or data:byte(3) == 3 or data:byte(3) == 10 or data:byte(3) == 11)
    then
        return decodeTGA(data, options)
    end
    error("This image format is not supported by the custom decoder")
end

return {
    Decode = function(data, options)
        local ok, result = pcall(decode, data, options)
        if ok then
            return result
        end
        return nil, tostring(result)
    end,
}
