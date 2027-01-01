local gap = 6

local function dimensions(value)
    if typeof(value) == "UDim2" then
        value = value.X.Offset
    end
    return math.clamp(math.round(tonumber(value) or 20), 12, 24)
end

local function opaque(pixels)
    if not pixels then
        return false
    end
    if pixels.IsOpaque then
        return pixels.IsOpaque()
    end
    for index = 1, pixels.Width * pixels.Height do
        local _, alpha = pixels.Get(index)
        if alpha < 1 then
            return false
        end
    end
    return true
end

return function(core, icons, modules, state, theme, config)
    local source = config.Icon
    if not source or source == "" then
        return
    end
    local size = dimensions(config.IconSize)
    local titleIcon = { Space = 0 }
    local views = {}
    local asset, rounded
    local width, height = size, size

    function titleIcon:Attach(label, lineHeight)
        local holder = core.New("Frame", {
            Name = "TitleHolder",
            BackgroundTransparency = 1,
            Parent = label.Parent,
            Position = label.Position,
            AnchorPoint = label.AnchorPoint,
            Size = label.Size,
        })
        core.New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, gap),
            Parent = holder,
        })
        label.AutomaticSize = Enum.AutomaticSize.None
        label.TextTruncate = Enum.TextTruncate.AtEnd
        label.Parent = holder
        local image = core.New("ImageLabel", {
            Name = "TitleIcon",
            Size = UDim2.fromOffset(size, size),
            ScaleType = Enum.ScaleType.Fit,
            LayoutOrder = label.LayoutOrder - 1,
            BackgroundTransparency = 1,
            Visible = false,
            Parent = holder,
        })
        local natural = 0
        local function fit()
            local scale = holder.AbsoluteSize.Y / lineHeight
            if scale <= 0 then
                return
            end
            local available = math.max(0, math.floor(holder.AbsoluteSize.X / scale + 0.5))
            image.Visible = asset ~= nil and available >= width
            local room = available - (image.Visible and self.Space or 0)
            label.Size = UDim2.fromOffset(math.clamp(natural, 0, math.max(0, room)), lineHeight)
        end
        local function measure()
            local text, font = label.Text, label.FontFace
            local width = core.measureText(text, label.TextSize, font)
            if not holder.Parent or text ~= label.Text or font ~= label.FontFace then
                return
            end
            natural = math.ceil(width)
            fit()
        end
        local function show()
            if not holder.Parent then
                return
            end
            image.Size = UDim2.fromOffset(width, height)
            image.Image = asset.Url
            image.ImageRectOffset = asset.ImageRectOffset or Vector2.zero
            image.ImageRectSize = asset.ImageRectSize or Vector2.zero
            if asset.Tint then
                theme:Bind(image, "ImageColor3", "Text")
            end
            if rounded then
                core.corner(image, math.max(1, math.floor(math.min(width, height) / 4)))
            end
            fit()
        end
        views[holder] = show
        holder.Destroying:Once(function()
            views[holder] = nil
        end)
        holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
        label:GetPropertyChangedSignal("Text"):Connect(measure)
        label:GetPropertyChangedSignal("TextSize"):Connect(measure)
        label:GetPropertyChangedSignal("FontFace"):Connect(measure)
        measure()
        if asset then
            show()
        end
        return holder
    end

    local function active()
        return not state.destroyed
    end
    local function load()
        if type(source) == "string" and source:match("^[%a][%w%-]*$") then
            local icon = icons.GetAsset(source, size)
            if icon then
                return {
                    Url = icon.Url,
                    ImageRectSize = icon.ImageRectSize,
                    ImageRectOffset = icon.ImageRectOffset,
                    Tint = true,
                }
            end
        end
        if type(source) == "table" and source.Url then
            return source
        end
        local media = modules.Media.Load(source, {
            DecodeImage = modules.ImageDecoder.Decode,
            DecodeGIF = modules.GifDecoder.Decode,
            Resolution = 48,
        }, active)
        if not media or not active() then
            return
        end
        if not media.Loaded and not modules.Media.Preload(media.Uri, active) then
            return
        end
        local ctx =
            { Media = modules.Media, decodeImage = modules.ImageDecoder.Decode, decodeGIF = modules.GifDecoder.Decode }
        local ok, pixels = pcall(modules.BackgroundSampler.read, ctx, { Frame = { Uri = media.Uri }, Source = source })
        if ok and pixels then
            local ratio = size / math.max(pixels.Width, pixels.Height)
            width = math.max(1, math.round(pixels.Width * ratio))
            height = math.max(1, math.round(pixels.Height * ratio))
        end
        return { Url = media.Uri }, ok and opaque(pixels)
    end
    task.defer(function()
        local ok, result, shape = pcall(load)
        if not ok or not result or not active() then
            return
        end
        asset, rounded = result, shape
        titleIcon.Space = width + gap
        for _, show in pairs(views) do
            show()
        end
        if titleIcon.OnLoad then
            titleIcon.OnLoad()
        end
    end)
    return titleIcon
end
