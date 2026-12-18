local cache = {}

return function(ctx)
    local New = ctx.New
    local corner = ctx.corner
    local clamp = ctx.clamp
    local rnd = ctx.rnd
    local toWidth = ctx.toWidth
    local theme = ctx.theme
    local GEO = ctx.GEO
    local F = ctx.F
    local makeRow = ctx.makeRow
    local setRowDim = ctx.setRowDim
    local overlayBtn = ctx.overlayBtn
    local registerSearch = ctx.registerSearch
    local finishElement = ctx.finishElement

    local function runtime(name)
        if type(getgenv) == "function" then
            local ok, env = pcall(getgenv)
            if ok and type(env) == "table" and type(env[name]) == "function" then
                return env[name]
            end
        end
        local env = getfenv()
        if type(env[name]) == "function" then return env[name] end
        if type(_G[name]) == "function" then return _G[name] end
    end

    local function fetch(url)
        local request = runtime("request") or runtime("http_request")
        if request then
            local ok, response = pcall(request, { Url = url, Method = "GET" })
            if not ok or type(response) ~= "table" then return nil, "Request failed" end
            local status = tonumber(response.StatusCode or response.status_code)
            if response.Success == false or status and (status < 200 or status >= 300) then
                return nil, "HTTP " .. tostring(status or "error")
            end
            if type(response.Body) == "string" then return response.Body end
            return nil, "Empty response"
        end
        local ok, result = pcall(function() return game:HttpGet(url) end)
        if ok and type(result) == "string" then return result end
        local httpOk, body = pcall(function()
            return game:GetService("HttpService"):GetAsync(url)
        end)
        if httpOk and type(body) == "string" then return body end
        return nil, "HTTP access unavailable"
    end

    local function formatOf(data)
        if data:byte(1) == 137 and data:sub(2, 4) == "PNG" then return "png" end
        if data:byte(1) == 255 and data:byte(2) == 216 and data:byte(3) == 255 then return "jpg" end
        if data:sub(1, 4) == "RIFF" and data:sub(9, 12) == "WEBP" then return "webp" end
        if data:sub(1, 6) == "GIF89a" or data:sub(1, 6) == "GIF87a" then return "gif" end
        if data:sub(1, 2) == "BM" then return "bmp" end
    end

    local function pathFor(url, extension)
        local hash = 0
        for index = 1, #url do
            hash = (hash * 131 + url:byte(index)) % 2147483647
        end
        local folder = "reborn-images"
        local makefolder = runtime("makefolder")
        local isfolder = runtime("isfolder")
        if makefolder and isfolder then
            local ok, exists = pcall(isfolder, folder)
            if not ok or not exists then pcall(makefolder, folder) end
            return folder .. "/" .. string.format("%08x", hash) .. "." .. extension
        end
        return folder .. "-" .. string.format("%08x", hash) .. "." .. extension
    end

    local function localImage(source)
        if cache[source] then return cache[source] end
        local uri
        if source:match("^https?://") then
            local data, failure = fetch(source)
            if not data then return nil, failure end
            if #data < 12 or #data > 6 * 1024 * 1024 then
                return nil, "Image exceeds size limit or is empty"
            end
            local extension = formatOf(data)
            if not extension then return nil, "Unsupported image file" end
            local path = pathFor(source, extension)
            local customWriter = runtime("writecustomasset")
            if customWriter then
                local ok, result = pcall(customWriter, path, data)
                if ok and type(result) == "string" and result ~= "" then uri = result end
            end
            if not uri then
                local write = runtime("writefile")
                local load = runtime("getcustomasset") or runtime("getsynasset")
                if not write or not load then return nil, "External image loading unsupported in this runtime" end
                if not pcall(write, path, data) then return nil, "Unable to save downloaded image" end
                local ok, result = pcall(load, path)
                if ok and type(result) == "string" and result ~= "" then uri = result end
            end
        else
            local load = runtime("getcustomasset") or runtime("getsynasset")
            if not load then return nil, "Local image loading unsupported in this runtime" end
            local ok, result = pcall(load, source)
            if ok and type(result) == "string" and result ~= "" then uri = result end
        end
        if not uri then return nil, "Image format not supported by runtime" end
        cache[source] = uri
        return uri
    end

    local function addImage(section, cfg)
        cfg = cfg or {}
        local caption = cfg.Title ~= nil or cfg.Subtitle ~= nil or cfg.Meta ~= nil
        local captionH = caption and (cfg.Subtitle ~= nil and 44 or 28) or 0
        local height = clamp(rnd(tonumber(cfg.Height) or GEO.ImageH), math.max(64, captionH + 56), GEO.ImageMaxH)
        local row, face = makeRow(section, height, toWidth(cfg.Width, nil))
        local viewport = New("Frame", {
            Position = UDim2.fromOffset(6, 6),
            Size = UDim2.new(1, -12, 1, -12 - captionH),
            BackgroundColor3 = theme.Surface,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = face,
        })
        corner(viewport, 5)
        local image = New("ImageLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Image = "",
            ImageTransparency = 1,
            ScaleType = cfg.ScaleType == "Crop" and Enum.ScaleType.Crop
                or cfg.ScaleType == "Stretch" and Enum.ScaleType.Stretch or Enum.ScaleType.Fit,
            Parent = viewport,
        })
        local status = New("TextLabel", {
            Position = UDim2.fromOffset(12, 0),
            Size = UDim2.new(1, -24, 1, 0),
            BackgroundTransparency = 1,
            FontFace = F.Medium,
            TextSize = 12,
            TextColor3 = theme.TextFaint,
            TextWrapped = true,
            Text = "Loading image",
            Parent = viewport,
        })

        local titleLabel, subtitleLabel, metaLabel
        if caption then
            if cfg.Title ~= nil then
                titleLabel = New("TextLabel", {
                    Position = UDim2.new(0, 12, 1, -captionH - 2),
                    Size = UDim2.new(1, cfg.Meta ~= nil and -102 or -24, 0, 20),
                    BackgroundTransparency = 1,
                    FontFace = F.Semibold,
                    TextSize = 13,
                    TextColor3 = theme.Text,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = tostring(cfg.Title),
                    Parent = face,
                })
            end
            if cfg.Subtitle ~= nil then
                subtitleLabel = New("TextLabel", {
                    Position = UDim2.new(0, 12, 1, -20),
                    Size = UDim2.new(1, -24, 0, 15),
                    BackgroundTransparency = 1,
                    FontFace = F.Regular,
                    TextSize = 11,
                    TextColor3 = theme.TextMuted,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = tostring(cfg.Subtitle),
                    Parent = face,
                })
            end
            if cfg.Meta ~= nil then
                metaLabel = New("TextLabel", {
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -12, 1, -captionH - 2),
                    Size = UDim2.fromOffset(76, 20),
                    BackgroundTransparency = 1,
                    FontFace = F.Regular,
                    TextSize = 11,
                    TextColor3 = theme.TextFaint,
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
            if type(cfg.OnError) == "function" then pcall(cfg.OnError, message) end
        end

        local function ready()
            if element.Loaded then return end
            element.Loaded = true
            element.Error = nil
            image.ImageTransparency = disabled and 0.5 or 0
            status.Visible = false
            if type(cfg.OnLoaded) == "function" then pcall(cfg.OnLoaded, element.Source) end
        end

        image:GetPropertyChangedSignal("IsLoaded"):Connect(function()
            if image.IsLoaded and image.Image ~= "" then ready() end
        end)

        function element:SetImage(value)
            generation = generation + 1
            local ticket = generation
            local source = type(value) == "string" and value:match("^%s*(.-)%s*$") or nil
            element.Source, element.Loaded, element.Error = source, false, nil
            image.Image = ""
            image.ImageTransparency = 1
            status.Text = "Loading image"
            status.Visible = true
            if not source or source == "" then
                errorState("No image selected")
                return
            end
            task.spawn(function()
                local uri, failure = localImage(source)
                if ticket ~= generation or not row.Parent then return end
                if not uri then
                    errorState(failure or "Image unavailable")
                    return
                end
                image.Image = uri
                if image.IsLoaded then ready() end
                task.delay(12, function()
                    if ticket == generation and row.Parent and not image.IsLoaded then
                        errorState("Image could not be displayed")
                    end
                end)
            end)
        end
        element.Set = element.SetImage

        function element:SetTitle(value)
            if titleLabel then titleLabel.Text = tostring(value or "") end
        end
        function element:SetSubtitle(value)
            if subtitleLabel then subtitleLabel.Text = tostring(value or "") end
        end
        function element:SetMeta(value)
            if metaLabel then metaLabel.Text = tostring(value or "") end
        end

        local overlay
        if type(cfg.Callback) == "function" then
            overlay = overlayBtn(row)
            overlay.Activated:Connect(function()
                if not disabled then cfg.Callback() end
            end)
        end
        local function setEnabled(value)
            disabled = not value
            setRowDim(row, face, disabled)
            image.ImageTransparency = not element.Loaded and 1 or disabled and 0.5 or 0
            if titleLabel then titleLabel.TextTransparency = disabled and 0.5 or 0 end
            if subtitleLabel then subtitleLabel.TextTransparency = disabled and 0.5 or 0 end
            if metaLabel then metaLabel.TextTransparency = disabled and 0.5 or 0 end
        end
        row.Destroying:Connect(function() generation = generation + 1 end)
        registerSearch(row, tostring(cfg.Title or "") .. " " .. tostring(cfg.Subtitle or ""), section)
        local output = finishElement("Image", element, cfg, row, overlay and {overlay} or {viewport}, nil, setEnabled)
        output:SetImage(cfg.Image or cfg.Text)
        return output
    end

    return addImage
end
