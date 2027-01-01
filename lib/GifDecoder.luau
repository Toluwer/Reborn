local function decodeLZW(bytes, minimum, expected)
    if minimum < 2 or minimum > 8 then
        error("Unsupported GIF LZW code size")
    end
    local clear = 2 ^ minimum
    local stop = clear + 1
    local size = minimum + 1
    local nextCode = stop + 1
    local prefix = {}
    local suffix = {}
    local buffer = 0
    local buffered = 0
    local position = 1
    local previous = -1
    local previousFirst = 0
    local steps = 0
    local output = {}
    local count = 0

    local function code()
        while buffered < size do
            local value = bytes:byte(position)
            if not value then
                return nil
            end
            buffer = buffer + value * 2 ^ buffered
            buffered = buffered + 8
            position = position + 1
        end
        local current = buffer % 2 ^ size
        buffer = math.floor(buffer / 2 ^ size)
        buffered = buffered - size
        return current
    end

    while count < expected do
        steps = steps + 1
        if steps % 8192 == 0 then
            task.wait()
        end
        local current = code()
        if not current then
            error("GIF image data is truncated")
        end
        if current == clear then
            size = minimum + 1
            nextCode = stop + 1
            previous = -1
        elseif current == stop then
            break
        else
            if current > nextCode then
                error("Invalid GIF LZW code")
            end
            local cursor = current
            local stack = {}
            if cursor == nextCode then
                if previous < 0 then
                    error("Invalid GIF LZW prefix")
                end
                stack[#stack + 1] = previousFirst
                cursor = previous
            end
            local visited = 0
            while cursor >= clear do
                visited = visited + 1
                if visited > 4096 or prefix[cursor] == nil then
                    error("Invalid GIF LZW dictionary")
                end
                stack[#stack + 1] = suffix[cursor]
                cursor = prefix[cursor]
            end
            local first = cursor
            stack[#stack + 1] = first
            for index = #stack, 1, -1 do
                count = count + 1
                if count > expected then
                    error("GIF frame exceeds declared dimensions")
                end
                output[count] = stack[index]
            end
            if previous >= 0 and nextCode < 4096 then
                prefix[nextCode] = previous
                suffix[nextCode] = first
                nextCode = nextCode + 1
                if nextCode == 2 ^ size and size < 12 then
                    size = size + 1
                end
            end
            previous = current
            previousFirst = first
        end
    end

    if count ~= expected then
        error("GIF frame is incomplete")
    end
    return output
end

local function decode(data, options)
    if type(data) ~= "string" or #data < 14 then
        error("Empty or invalid GIF")
    end
    if #data > 6 * 1024 * 1024 then
        error("GIF file exceeds 6 MB")
    end
    if data:sub(1, 6) ~= "GIF89a" and data:sub(1, 6) ~= "GIF87a" then
        error("Not a GIF87a or GIF89a file")
    end
    options = options or {}
    local position = 7
    local function byte()
        local v = data:byte(position)
        if not v then
            error("Truncated GIF")
        end
        position = position + 1
        return v
    end
    local function word()
        local lo = byte()
        return lo + byte() * 256
    end
    local function take(n)
        if n < 0 or position + n - 1 > #data then
            error("Truncated GIF block")
        end
        local value = data:sub(position, position + n - 1)
        position = position + n
        return value
    end
    local function palette(size)
        local result = {}
        for i = 1, size do
            local red = byte()
            local green = byte()
            local blue = byte()
            result[i] = Color3.fromRGB(red, green, blue)
        end
        return result
    end
    local function subBlocks()
        local chunks = {}
        repeat
            local amount = byte()
            if amount == 0 then
                break
            end
            chunks[#chunks + 1] = take(amount)
        until false
        return table.concat(chunks)
    end

    local width = word()
    local height = word()
    if width < 1 or height < 1 or width > 2048 or height > 2048 or width * height > 2097152 then
        error("GIF dimensions exceed supported limits")
    end

    local packed = byte()
    local backgroundIndex = byte()
    byte()
    local globalColors
    if bit32.band(packed, 128) ~= 0 then
        globalColors = palette(2 ^ (bit32.band(packed, 7) + 1))
    end

    local maxResolution = math.clamp(math.floor(tonumber(options.Resolution) or 96), 12, 192)
    local ratio = math.min(1, maxResolution / math.max(width, height))
    local sampleWidth = math.max(1, math.floor(width * ratio + 0.5))
    local sampleHeight = math.max(1, math.floor(height * ratio + 0.5))
    local samplesX = {}
    local samplesY = {}
    for i = 1, sampleWidth do
        samplesX[i] = math.min(width - 1, math.floor((i - 0.5) * width / sampleWidth))
    end
    for i = 1, sampleHeight do
        samplesY[i] = math.min(height - 1, math.floor((i - 0.5) * height / sampleHeight))
    end

    local canvas = {}
    local backgroundColor = globalColors and globalColors[backgroundIndex + 1] or nil
    local frames = {}
    local gce = { delay = 0.1, transparent = nil, disposal = 0 }
    local totalPixels = 0

    while position <= #data do
        local marker = byte()
        if marker == 59 then
            break
        elseif marker == 33 then
            local kind = byte()
            if kind == 249 then
                if byte() ~= 4 then
                    error("Invalid graphic control extension")
                end
                local flags = byte()
                local delay = word()
                local transparent = byte()
                if byte() ~= 0 then
                    error("Invalid graphic control terminator")
                end
                gce = {
                    delay = math.clamp(delay > 0 and delay / 100 or 0.1, 0.02, 10),
                    transparent = bit32.band(flags, 1) ~= 0 and transparent or nil,
                    disposal = bit32.band(bit32.rshift(flags, 2), 7),
                }
            else
                subBlocks()
            end
        elseif marker == 44 then
            if #frames >= 120 then
                error("GIF exceeds 120 frames")
            end
            if (#frames + 1) * sampleWidth * sampleHeight > 2097152 then
                error("GIF exceeds sampled pixel budget")
            end
            local x = word()
            local y = word()
            local frameWidth = word()
            local frameHeight = word()
            local flags = byte()
            if frameWidth < 1 or frameHeight < 1 or x + frameWidth > width or y + frameHeight > height then
                error("Invalid GIF frame bounds")
            end
            totalPixels = totalPixels + frameWidth * frameHeight
            if frameWidth * frameHeight > 2097152 or totalPixels > 12000000 then
                error("GIF animation exceeds decoding budget")
            end
            local localColors = bit32.band(flags, 128) ~= 0 and palette(2 ^ (bit32.band(flags, 7) + 1)) or globalColors
            if not localColors then
                error("GIF frame has no color palette")
            end
            local minimum = byte()
            local indices = decodeLZW(subBlocks(), minimum, frameWidth * frameHeight)
            local restoreColor = backgroundColor
            if gce.transparent ~= nil and gce.transparent == backgroundIndex then
                restoreColor = nil
            end
            if #frames == 0 and restoreColor then
                for index = 1, sampleWidth * sampleHeight do
                    canvas[index] = restoreColor
                end
            end
            local rows = {}
            if bit32.band(flags, 64) ~= 0 then
                for _, pass in ipairs({ { 0, 8 }, { 4, 8 }, { 2, 4 }, { 1, 2 } }) do
                    for current = pass[1], frameHeight - 1, pass[2] do
                        rows[#rows + 1] = current
                    end
                end
            else
                for current = 0, frameHeight - 1 do
                    rows[#rows + 1] = current
                end
            end
            local reverseRows = {}
            for i, row in ipairs(rows) do
                reverseRows[row] = i - 1
            end
            local previous = gce.disposal == 3 and table.clone(canvas) or nil

            for sy = 1, sampleHeight do
                local sourceY = samplesY[sy]
                if sourceY >= y and sourceY < y + frameHeight then
                    local sourceRow = reverseRows[sourceY - y]
                    for sx = 1, sampleWidth do
                        local sourceX = samplesX[sx]
                        if sourceX >= x and sourceX < x + frameWidth then
                            local index = indices[sourceRow * frameWidth + sourceX - x + 1]
                            if index ~= gce.transparent then
                                canvas[(sy - 1) * sampleWidth + sx] = localColors[index + 1]
                            end
                        end
                    end
                end
            end

            frames[#frames + 1] = { Pixels = table.clone(canvas), Delay = gce.delay }
            if gce.disposal == 2 then
                for sy = 1, sampleHeight do
                    local sourceY = samplesY[sy]
                    if sourceY >= y and sourceY < y + frameHeight then
                        for sx = 1, sampleWidth do
                            local sourceX = samplesX[sx]
                            if sourceX >= x and sourceX < x + frameWidth then
                                canvas[(sy - 1) * sampleWidth + sx] = restoreColor
                            end
                        end
                    end
                end
            elseif gce.disposal == 3 and previous then
                canvas = previous
            end
            gce = { delay = 0.1, transparent = nil, disposal = 0 }
            if #frames % 6 == 0 then
                task.wait()
            end
        else
            error("Unsupported or corrupted GIF block")
        end
    end

    if #frames == 0 then
        error("GIF contains no frames")
    end
    return {
        Width = sampleWidth,
        Height = sampleHeight,
        Frames = frames,
        OriginalWidth = width,
        OriginalHeight = height,
    }
end

return {
    Decode = function(data, options)
        local ok, decoded = pcall(decode, data, options)
        if ok then
            return decoded
        end
        return nil, tostring(decoded)
    end,
}
