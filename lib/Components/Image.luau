return function(ctx)
    local createInstance = ctx.New
    local corner = ctx.corner
    local clamp = ctx.clamp
    local rnd = ctx.rnd
    local toWidth = ctx.toWidth
    local theme = ctx.theme
    local geometry = ctx.GEO
    local fonts = ctx.F
    local makeRow = ctx.makeRow
    local setRowDim = ctx.setRowDim
    local overlayBtn = ctx.overlayBtn
    local registerSearch = ctx.registerSearch
    local finishElement = ctx.finishElement

    local mediaModule = ctx.Media

    local function addImage(section, cfg)
        cfg = cfg or {}
        local caption = cfg.Title ~= nil or cfg.Subtitle ~= nil or cfg.Meta ~= nil
        local captionH = caption and (cfg.Subtitle ~= nil and 50 or 34) or 0
        local height =
            clamp(rnd(tonumber(cfg.Height) or geometry.ImageH), math.max(64, captionH + 56), geometry.ImageMaxH)
        local row, face = makeRow(section, height, toWidth(cfg.Width, nil))
        local viewport = createInstance("Frame", {
            Name = "ImageViewport",
            Size = UDim2.new(1, 0, 1, -captionH),
            BackgroundColor3 = theme:Slot("Surface"),
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = face,
        })
        corner(viewport, geometry.ControlRadius)
        local alpha = math.clamp(ctx.finiteNumber(cfg.ImageTransparency or cfg.Transparency) or 0, 0, 1)
        local image = createInstance("ImageLabel", {
            ImageColor3 = cfg.ImageColor3 or cfg.Color or Color3.new(1, 1, 1),
            ImageRectOffset = cfg.ImageRectOffset or cfg.RectOffset or Vector2.zero,
            ImageRectSize = cfg.ImageRectSize or cfg.RectSize or Vector2.zero,
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Image = "",
            ImageTransparency = 1,
            ScaleType = typeof(cfg.ScaleType) == "EnumItem" and cfg.ScaleType
                or cfg.ScaleType == "Crop" and Enum.ScaleType.Crop
                or cfg.ScaleType == "Stretch" and Enum.ScaleType.Stretch
                or Enum.ScaleType.Fit,
            Parent = viewport,
        })
        corner(image, geometry.ControlRadius)
        local status = createInstance("TextLabel", {
            Position = UDim2.fromOffset(12, 0),
            Size = UDim2.new(1, -24, 1, 0),
            BackgroundTransparency = 1,
            FontFace = fonts.Medium,
            TextSize = 12,
            TextColor3 = theme:Slot("TextFaint"),
            TextWrapped = true,
            Text = "Loading image",
            Parent = viewport,
        })

        local titleLabel, subtitleLabel, metaLabel
        if caption then
            if cfg.Title ~= nil then
                titleLabel = createInstance("TextLabel", {
                    Position = UDim2.new(0, 10, 1, -captionH + 6),
                    Size = UDim2.new(cfg.Meta ~= nil and 0.68 or 1, -20, 0, 20),
                    BackgroundTransparency = 1,
                    FontFace = fonts.Semibold,
                    TextSize = 14,
                    TextColor3 = theme:Slot("Text"),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = tostring(cfg.Title),
                    Parent = face,
                })
            end
            if cfg.Subtitle ~= nil then
                subtitleLabel = createInstance("TextLabel", {
                    Position = UDim2.new(0, 10, 1, -23),
                    Size = UDim2.new(1, -20, 0, 16),
                    BackgroundTransparency = 1,
                    FontFace = fonts.Regular,
                    TextSize = 12,
                    TextColor3 = theme:Slot("TextMuted"),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = tostring(cfg.Subtitle),
                    Parent = face,
                })
            end
            if cfg.Meta ~= nil then
                metaLabel = createInstance("TextLabel", {
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -10, 1, -captionH + 6),
                    Size = UDim2.new(0.32, -10, 0, 20),
                    BackgroundTransparency = 1,
                    FontFace = fonts.Regular,
                    TextSize = 11,
                    TextColor3 = theme:Slot("TextFaint"),
                    TextXAlignment = Enum.TextXAlignment.Right,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = tostring(cfg.Meta),
                    Parent = face,
                })
            end
        end

        local disabled = false
        local generation = 0
        local element = { Image = image, Source = nil, Loaded = false, Error = nil }

        local function errorState(message)
            element.Loaded = false
            element.Error = message
            image.ImageTransparency = 1
            status.Text = message
            status.Visible = true
            if type(cfg.OnError) == "function" then
                pcall(cfg.OnError, message)
            end
        end

        local function ready()
            if element.Loaded then
                return
            end
            element.Loaded = true
            element.Error = nil
            image.ImageTransparency = disabled and math.max(alpha, 0.5) or alpha
            status.Visible = false
            if type(cfg.OnLoaded) == "function" then
                pcall(cfg.OnLoaded, element.Source)
            end
        end

        function element:SetImage(value)
            generation = generation + 1
            local ticket = generation
            local function active()
                return ticket == generation and row.Parent ~= nil
            end
            element.Source, element.Loaded, element.Error = value, false, nil
            image.Image = ""
            image.ImageTransparency = 1
            status.Text = "Loading image"
            status.Visible = true
            task.spawn(function()
                local ok, media, failure = pcall(mediaModule.Load, value, {
                    Resolution = cfg.Resolution,
                    DecodeGIF = ctx.decodeGIF,
                    DecodeImage = ctx.decodeImage,
                }, active)
                if not active() then
                    return
                end
                if not ok or not media then
                    errorState(not ok and tostring(media) or failure or "Image unavailable")
                    return
                end
                image.Image = media.Uri
                if not media.Loaded then
                    local loaded, why = mediaModule.Preload(media.Uri, active)
                    if not active() then
                        return
                    end
                    if not loaded then
                        errorState(why or "Image could not be displayed")
                        return
                    end
                end
                ready()
                mediaModule.Animate(media, row, active, function(uri)
                    image.Image = uri
                end)
            end)
        end
        element.Set = element.SetImage

        function element:SetTitle(value)
            if titleLabel then
                titleLabel.Text = tostring(value or "")
            end
        end
        function element:SetSubtitle(value)
            if subtitleLabel then
                subtitleLabel.Text = tostring(value or "")
            end
        end
        function element:SetMeta(value)
            if metaLabel then
                metaLabel.Text = tostring(value or "")
            end
        end

        local overlay
        if type(cfg.Callback) == "function" then
            overlay = overlayBtn(row)
            overlay.Activated:Connect(function()
                if not disabled then
                    cfg.Callback()
                end
            end)
        end
        local function setEnabled(value)
            disabled = not value
            setRowDim(row, face, disabled)
            image.ImageTransparency = not element.Loaded and 1 or disabled and math.max(alpha, 0.5) or alpha
            if titleLabel then
                titleLabel.TextTransparency = disabled and 0.5 or 0
            end
            if subtitleLabel then
                subtitleLabel.TextTransparency = disabled and 0.5 or 0
            end
            if metaLabel then
                metaLabel.TextTransparency = disabled and 0.5 or 0
            end
        end
        row.Destroying:Connect(function()
            generation = generation + 1
        end)
        registerSearch(row, tostring(cfg.Title or "") .. " " .. tostring(cfg.Subtitle or ""), section)
        local output =
            finishElement("Image", element, cfg, row, overlay and { overlay } or { viewport }, nil, setEnabled)
        output.ImageLabel = image
        function output:SetHeight(value)
            row.Size = UDim2.new(
                row.Size.X.Scale,
                row.Size.X.Offset,
                0,
                math.clamp(value, math.max(64, captionH + 56), geometry.ImageMaxH)
            )
        end
        function output:SetRectOffset(value)
            image.ImageRectOffset = value
        end
        function output:SetRectSize(value)
            image.ImageRectSize = value
        end
        function output:SetScaleType(value)
            image.ScaleType = value
        end
        function output:SetColor(value)
            image.ImageColor3 = value
        end
        function output:SetTransparency(value)
            alpha = math.clamp(value, 0, 1)
            if self.Loaded then
                image.ImageTransparency = alpha
            end
        end
        function output:SetRect(offset, size)
            image.ImageRectOffset, image.ImageRectSize = offset, size
        end
        output:SetImage(cfg.Image or cfg.Text)
        return output
    end

    return addImage
end
