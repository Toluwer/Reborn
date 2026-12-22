return function(ctx)
    local New = ctx.New
    local decodeGIF = ctx.decodeGIF
    local backgroundHost = ctx.backgroundHost
    local folder = "reborn-backgrounds"
    local sources = {}
    local choiceNames = {}
    local chooser
    local ownerDestroyed = false
    local generation = 0
    local activeSource
    local currentConfig = {}
    local currentDecoded
    local currentFrame = 1
    local blur = 0
    local opacity = 1
    local dim = 0
    local fit = "Crop"
    local onError
    local errorMessage
    local fillTiles = {}

    local layer = New("Frame", {
        Name = "RebornBackground",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 1,
        Parent = backgroundHost,
    })
    local static = New("ImageButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Image = "",
        ImageTransparency = 1,
        ScaleType = Enum.ScaleType.Crop,
        AutoButtonColor = false,
        Active = false,
        Interactable = false,
        ZIndex = 1,
        Parent = layer,
    })
    local softCopies = {}
    for index = 1, 8 do
        softCopies[index] = New("ImageButton", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Image = "",
            ImageTransparency = 1,
            ScaleType = Enum.ScaleType.Crop,
            AutoButtonColor = false,
            Active = false,
            Interactable = false,
            Visible = false,
            ZIndex = 1,
            Parent = layer,
        })
    end
    local raster = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Visible = false,
        ZIndex = 2,
        Parent = layer,
    })
    local shade = New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Active = false,
        ZIndex = 3,
        Parent = layer,
    })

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
        return nil
    end

    local function report(message)
        errorMessage = message
        if type(onError) == "function" then pcall(onError, message) end
    end

    local function ensureFolder()
        local make = runtime("makefolder")
        local exists = runtime("isfolder")
        if not make or not exists then return false end
        local ok, found = pcall(exists, folder)
        if not ok then return false end
        if not found then
            if not pcall(make, folder) then return false end
        end
        return true
    end

    local function bytesFromURL(url)
        local request = runtime("request") or runtime("http_request")
        if request then
            local ok, response = pcall(request, { Url = url, Method = "GET" })
            if ok and type(response) == "table" then
                local status = tonumber(response.StatusCode or response.status_code) or 0
                local body = response.Body or response.body
                if status >= 200 and status < 300 and type(body) == "string" then
                    return body
                end
            end
        end
        local ok, bytes = pcall(function() return game:HttpGet(url) end)
        if ok and type(bytes) == "string" then return bytes end
        ok, bytes = pcall(function()
            return game:GetService("HttpService"):GetAsync(url)
        end)
        if ok and type(bytes) == "string" then return bytes end
        return nil, "Background download is unavailable"
    end

    local function formatOf(bytes)
        if bytes:sub(1, 6) == "GIF87a" or bytes:sub(1, 6) == "GIF89a" then return "gif" end
        if bytes:byte(1) == 137 and bytes:sub(2, 4) == "PNG" then return "png" end
        if bytes:byte(1) == 255 and bytes:byte(2) == 216 then return "jpg" end
        if bytes:sub(1, 4) == "RIFF" and bytes:sub(9, 12) == "WEBP" then return "webp" end
        if bytes:sub(1, 2) == "BM" then return "bmp" end
        return nil
    end

    local function hashSource(source)
        local hash = 0
        for i = 1, #source do
            hash = (hash * 131 + source:byte(i)) % 2147483647
        end
        return string.format("%08x", hash)
    end

    local function imageSource(source)
        if type(source) == "number" then source = tostring(source) end
        if type(source) ~= "string" then return nil, nil, "Invalid background source" end
        source = source:match("^%s*(.-)%s*$")
        if source == "" then return "none" end
        if source:match("^%d+$") then return "asset", "rbxassetid://" .. source end
        if source:match("^rbxassetid://%d+$") or source:match("^rbxasset://") then
            return "asset", source
        end
        local bytes
        local path = source
        if source:match("^https?://") then
            local failure
            bytes, failure = bytesFromURL(source)
            if not bytes then return nil, nil, failure end
            if #bytes < 8 or #bytes > 6 * 1024 * 1024 then
                return nil, nil, "Background file exceeds the 6 MB limit"
            end
            local ext = formatOf(bytes)
            if not ext then return nil, nil, "Unsupported image format" end
            path = folder .. "/" .. hashSource(source) .. "." .. ext
            if ensureFolder() then
                local write = runtime("writefile")
                if write then pcall(write, path, bytes) end
            end
        else
            local read = runtime("readfile")
            if not read then return nil, nil, "Local file access is unavailable" end
            local ok, result = pcall(read, source)
            if not ok or type(result) ~= "string" then
                return nil, nil, "Background file could not be read"
            end
            bytes = result
            if #bytes < 8 or #bytes > 6 * 1024 * 1024 then
                return nil, nil, "Background file exceeds the 6 MB limit"
            end
        end
        if formatOf(bytes) == "gif" then
            return "gif", bytes
        end
        local asset = runtime("getcustomasset") or runtime("getsynasset")
        if not asset then return nil, nil, "Custom image assets are unsupported in this runtime" end
        if not ensureFolder() and source:match("^https?://") then
            return nil, nil, "File storage is unavailable for external images"
        end
        if source:match("^https?://") then
            local write = runtime("writefile")
            if not write or not pcall(write, path, bytes) then
                return nil, nil, "Could not save the image"
            end
        end
        local ok, uri = pcall(asset, path)
        if not ok or type(uri) ~= "string" or uri == "" then
            return nil, nil, "Custom image asset failed to load"
        end
        return "asset", uri
    end

    local function updateRasterSize()
        if not currentDecoded or not raster.Parent then return end
        local viewport = layer.AbsoluteSize
        if viewport.X <= 0 or viewport.Y <= 0 then return end
        if fit == "Stretch" then
            raster.Size = UDim2.fromScale(1, 1)
            return
        end
        local ratio = currentDecoded.OriginalWidth / currentDecoded.OriginalHeight
        local viewportRatio = viewport.X / viewport.Y
        local width, height
        if (fit == "Contain") == (ratio > viewportRatio) then
            width = viewport.X
            height = width / ratio
        else
            height = viewport.Y
            width = height * ratio
        end
        raster.Size = UDim2.fromOffset(math.ceil(width), math.ceil(height))
    end

    local function blurPixels(frame)
        local radius = math.floor(blur / 3 + 0.5)
        if radius == 0 then return frame.Pixels end
        frame.BlurCache = frame.BlurCache or {}
        if frame.BlurCache[radius] then return frame.BlurCache[radius] end
        local width = currentDecoded.Width
        local height = currentDecoded.Height
        local output = {}
        for y = 1, height do
            for x = 1, width do
                local red, green, blue, count = 0, 0, 0, 0
                for dy = math.max(1, y - radius), math.min(height, y + radius) do
                    for dx = math.max(1, x - radius), math.min(width, x + radius) do
                        local color = frame.Pixels[(dy - 1) * width + dx]
                        if color then
                            red = red + color.R
                            green = green + color.G
                            blue = blue + color.B
                            count = count + 1
                        end
                    end
                end
                if count > 0 then
                    output[(y - 1) * width + x] = Color3.new(
                        red / count, green / count, blue / count)
                end
            end
        end
        frame.BlurCache[radius] = output
        return output
    end

    local function paintFrame(index)
        if not currentDecoded then return end
        local frame = currentDecoded.Frames[index]
        if not frame then return end
        local pixels = blurPixels(frame)
        for i, tile in ipairs(fillTiles) do
            local color = pixels[i]
            if color then
                if tile.BackgroundColor3 ~= color then tile.BackgroundColor3 = color end
                local transparency = 1 - opacity
                if tile.BackgroundTransparency ~= transparency then
                    tile.BackgroundTransparency = transparency
                end
            elseif tile.BackgroundTransparency ~= 1 then
                tile.BackgroundTransparency = 1
            end
        end
        currentFrame = index
    end

    local function createTiles(decoded, ticket)
        for _, tile in ipairs(fillTiles) do tile:Destroy() end
        table.clear(fillTiles)
        local w = decoded.Width
        local h = decoded.Height
        for y = 0, h - 1 do
            for x = 0, w - 1 do
                if ticket ~= generation or ownerDestroyed then return false end
                fillTiles[#fillTiles + 1] = New("Frame", {
                    Position = UDim2.fromScale(x / w, y / h),
                    Size = UDim2.fromScale(1 / w + 0.0001, 1 / h + 0.0001),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Active = false,
                    Parent = raster,
                })
                if #fillTiles % 128 == 0 then task.wait() end
            end
        end
        return ticket == generation and not ownerDestroyed
    end

    local offsets = {{-1,-1},{0,-1},{1,-1},{-1,0},{1,0},{-1,1},{0,1},{1,1}}
    local function applyVisuals()
        shade.BackgroundTransparency = 1 - dim
        static.ScaleType = fit == "Contain" and Enum.ScaleType.Fit
            or fit == "Stretch" and Enum.ScaleType.Stretch or Enum.ScaleType.Crop
        local softened = blur > 0 and static.Image ~= ""
        static.Visible = not softened
        static.ImageTransparency = 1 - opacity
        for i, copy in ipairs(softCopies) do
            copy.Visible = softened
            if softened then
                local ox, oy = offsets[i][1], offsets[i][2]
                local amount = blur * 0.65
                copy.Position = UDim2.fromOffset(math.floor(ox * amount), math.floor(oy * amount))
                copy.Size = UDim2.new(1, 0, 1, 0)
                copy.Image = static.Image
                copy.ScaleType = static.ScaleType
                copy.ImageTransparency = math.clamp(1 - opacity * 0.42, 0, 1)
            end
        end
        if currentDecoded then
            updateRasterSize()
            paintFrame(currentFrame)
        end
    end

    local function stopAnimation()
        generation = generation + 1
        currentDecoded = nil
        raster.Visible = false
        for _, tile in ipairs(fillTiles) do tile:Destroy() end
        table.clear(fillTiles)
    end

    local controller = {}
    function controller:Set(value)
        if ownerDestroyed then return false end
        stopAnimation()
        local ticket = generation
        activeSource = value
        errorMessage = nil
        static.Image = ""
        static.Visible = false
        for _, copy in ipairs(softCopies) do copy.Visible = false end
        if value == nil or value == "" or value == "None" then
            layer.Visible = false
            return true
        end
        layer.Visible = true
        task.spawn(function()
            local ok, kind, result, failure = pcall(imageSource, value)
            if ticket ~= generation or ownerDestroyed or not layer.Parent then return end
            if not ok then
                report(tostring(kind))
                layer.Visible = false
                return
            end
            if not kind then
                report(failure or "Background could not be loaded")
                layer.Visible = false
                return
            end
            if kind == "none" then
                layer.Visible = false
            elseif kind == "asset" then
                static.Image = result
                applyVisuals()
            elseif kind == "gif" then
                local decoded, why = decodeGIF(result, { Resolution = currentConfig.Resolution })
                if ticket ~= generation or ownerDestroyed or not layer.Parent then return end
                if not decoded then
                    report(why or "GIF decoding failed")
                    layer.Visible = false
                    return
                end
                currentDecoded = decoded
                currentFrame = 1
                if not createTiles(decoded, ticket) then return end
                raster.Visible = true
                applyVisuals()
                local frame = 1
                while ticket == generation and layer.Parent and not ownerDestroyed do
                    task.wait(decoded.Frames[frame].Delay)
                    if ticket ~= generation or not layer.Parent or ownerDestroyed then break end
                    frame = frame % #decoded.Frames + 1
                    if layer.Visible then paintFrame(frame) end
                end
            end
        end)
        return true
    end

    function controller:SetBlur(value)
        if ownerDestroyed then return end
        blur = math.clamp(tonumber(value) or 0, 0, 10)
        applyVisuals()
    end

    function controller:SetOpacity(value)
        if ownerDestroyed then return end
        opacity = math.clamp(tonumber(value) or 1, 0, 1)
        applyVisuals()
    end

    function controller:SetDim(value)
        if ownerDestroyed then return end
        dim = math.clamp(tonumber(value) or 0, 0, 0.85)
        applyVisuals()
    end

    function controller:List(extra)
        local list = { "None" }
        local found = {}
        table.clear(sources)
        local function add(name, value)
            if type(name) ~= "string" or name == "" or value == nil then return end
            if found[name] then return end
            found[name] = true
            sources[name] = value
            list[#list + 1] = name
        end
        for _, item in ipairs(type(extra) == "table" and extra or {}) do
            if type(item) == "table" then
                add(tostring(item.Name or item.Title or item.Source or item.Image or ""),
                    item.Source or item.Image or item.Asset)
            elseif type(item) == "string" or type(item) == "number" then
                add(tostring(item), item)
            end
        end
        local ls = runtime("listfiles")
        if ls and ensureFolder() then
            local ok, paths = pcall(ls, folder)
            if ok and type(paths) == "table" then
                table.sort(paths)
                for _, path in ipairs(paths) do
                    if type(path) == "string" then
                        local extension = (path:lower():match("%.([%a%d]+)$") or "")
                        if extension == "gif" or extension == "png" or extension == "jpg"
                            or extension == "jpeg" or extension == "webp" or extension == "bmp" then
                            local name = path:match("[^/\\]+$") or path
                            add(name, path)
                        end
                    end
                end
            end
        end
        choiceNames = list
        if chooser then chooser:SetOptions(list) end
        return table.clone(list)
    end

    function controller:Configure(config)
        if ownerDestroyed then return end
        if type(config) == "string" or type(config) == "number" then
            self:Set(config)
            return
        end
        config = type(config) == "table" and config or {}
        currentConfig = table.clone(config)
        if config.OnError ~= nil then onError = config.OnError end
        fit = (config.Fit == "Contain" or config.Fit == "Stretch")
            and config.Fit or "Crop"
        if config.Blur ~= nil then blur = math.clamp(tonumber(config.Blur) or 0, 0, 10) end
        if config.Opacity ~= nil then opacity = math.clamp(tonumber(config.Opacity) or 1, 0, 1) end
        if config.Dim ~= nil then dim = math.clamp(tonumber(config.Dim) or 0, 0, 0.85) end
        self:List(config.Images)
        applyVisuals()
        local value = config.Source or config.Image
        if value == nil and config.Value and sources[config.Value] then
            value = sources[config.Value]
        end
        if value ~= nil then self:Set(value) end
    end

    function controller:Refresh()
        return self:List(currentConfig.Images)
    end

    function controller:Get()
        return activeSource
    end

    function controller:GetError()
        return errorMessage
    end

    function controller:GetFolder()
        return folder
    end

    backgroundHost.Destroying:Connect(function()
        ownerDestroyed = true
        stopAnimation()
    end)
    layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateRasterSize)
    ensureFolder()

    local function addBackground(section, config)
        config = type(config) == "table" and config or {}
        controller:Configure(config)
        local element = { Source = controller:Get(), Folder = folder }
        local controls = {}

        if config.AllowUserChange == true then
            local options = controller:Refresh()
            local selectedName = "None"
            for name, value in pairs(sources) do
                if value == element.Source then selectedName = name end
            end
            chooser = ctx.addDropdown(section, {
                Text = config.Text or "Background",
                Options = options,
                Value = selectedName,
                Callback = function(value)
                    if value == "None" then
                        controller:Set(nil)
                    else
                        controller:Set(sources[value])
                    end
                    element.Source = controller:Get()
                    if type(config.Callback) == "function" then
                        pcall(config.Callback, element.Source)
                    end
                end,
            })
            controls[#controls + 1] = chooser
            controls[#controls + 1] = ctx.addInput(section, {
                Text = "Image URL or asset",
                Placeholder = "URL, asset ID or local path",
                Value = "",
                Callback = function(value)
                    if type(value) ~= "string" or value == "" then return end
                    controller:Set(value)
                    element.Source = value
                    if type(config.Callback) == "function" then
                        pcall(config.Callback, value)
                    end
                end,
            })
            controls[#controls + 1] = ctx.addSlider(section, {
                Text = "Background blur",
                Min = 0,
                Max = 10,
                Step = 1,
                Value = blur,
                Callback = function(value) controller:SetBlur(value) end,
            })
            controls[#controls + 1] = ctx.addButton(section, {
                Text = "Refresh backgrounds",
                Callback = function() controller:Refresh() end,
            })
        end

        function element:Set(value)
            controller:Set(sources[value] or value)
            self.Source = controller:Get()
        end
        function element:SetBlur(value) controller:SetBlur(value) end
        function element:SetDim(value) controller:SetDim(value) end
        function element:SetOpacity(value) controller:SetOpacity(value) end
        function element:Refresh() return controller:Refresh() end
        function element:GetError() return controller:GetError() end
        function element:Destroy()
            if chooser == controls[1] then chooser = nil end
            for _, control in ipairs(controls) do control:Destroy() end
        end
        return element
    end

    return { Add = addBackground, Controller = controller }
end
