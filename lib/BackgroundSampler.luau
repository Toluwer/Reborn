local Sampler = {}
local gridSize = 32
local hueBuckets = 18

local function pixelsFromImage(image, offset, size)
    if size.X == 0 then size = image.Size end
    local width = math.max(1, math.floor(size.X))
    local height = math.max(1, math.floor(size.Y))
    local origin = Vector2.new(math.floor(offset.X), math.floor(offset.Y))
    local bytes = image:ReadPixelsBuffer(origin, Vector2.new(width, height))

    local function get(index)
        local p = (index - 1) * 4
        local color = Color3.fromRGB(buffer.readu8(bytes, p), buffer.readu8(bytes, p + 1), buffer.readu8(bytes, p + 2))
        return color, buffer.readu8(bytes, p + 3) / 255
    end
    local function isOpaque()
        for position = 3, buffer.len(bytes) - 1, 4 do
            if buffer.readu8(bytes, position) < 255 then return false end
        end
        return true
    end
    return { Width = width, Height = height, Get = get, IsOpaque = isOpaque }
end

function Sampler.read(ctx, source)
    local frame = source.Frame
    local ok, image = pcall(function()
        return game:GetService("AssetService"):CreateEditableImageAsync(Content.fromUri(frame.Uri))
    end)
    if ok and image then
        local success, pixels = pcall(function()
            return pixelsFromImage(image, ctx.Media.SpriteRect(frame, image.Size))
        end)
        image:Destroy()
        if success then return pixels end
    end

    local file = ctx.Media.Source(source.Source)
    local read = ctx.Media.Runtime("readfile")
    if not (file and file.Path and read) or frame.RectSize then return end
    local decode = file.Path:lower():match("%.gif$") and ctx.decodeGIF or ctx.decodeImage
    local decoded = decode(read(file.Path), { Resolution = 72 })
    if not decoded then return end
    local first = decoded.Frames[1]
    return {
        Width = decoded.Width,
        Height = decoded.Height,
        Get = function(index)
            return first.Pixels[index], first.Alphas and first.Alphas[index] or 1
        end,
    }
end

function Sampler.project(data, fit, viewport, surface)
    local width, height = data.Width, data.Height
    local sx, sy = 1, 1
    if fit ~= Enum.ScaleType.Stretch and viewport.X > 0 and viewport.Y > 0 then
        local scale = fit == Enum.ScaleType.Crop and math.max or math.min
        local ratio = scale(viewport.X / width, viewport.Y / height)
        sx, sy = viewport.X / (width * ratio), viewport.Y / (height * ratio)
    end

    return function(x, y)
        x, y = (x - 0.5) * sx + 0.5, (y - 0.5) * sy + 0.5
        if x < 0 or x > 1 or y < 0 or y > 1 then return end
        local col = math.min(width - 1, math.floor(x * width))
        local row = math.min(height - 1, math.floor(y * height))
        local color, alpha = data.Get(1 + col + row * width)
        if not color or alpha <= 0.05 then return end
        if alpha == 1 then return color end
        return surface:Lerp(color, alpha)
    end
end

function Sampler.dominant(sample)
    local groups, best = {}, nil
    for y = 1, gridSize do
        for x = 1, gridSize do
            local color = sample((x - 0.5) / gridSize, (y - 0.5) / gridSize)
            if not color then continue end

            local hue, saturation, value = color:ToHSV()
            local key = saturation < 0.16 and -1 - math.floor(value * 4) or math.round(hue * hueBuckets) % hueBuckets
            local weight = 0.025 + value * (0.08 + saturation * saturation)
            local group = groups[key]
            if not group then
                group = { score = 0, color = color }
                groups[key] = group
            end
            group.score += weight
            group.color = group.color:Lerp(color, weight / group.score)
            if not best or group.score > best.score then best = group end
        end
    end
    return best and best.color
end

return Sampler
