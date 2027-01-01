return function(ctx)
    local createInstance, mediaModule = ctx.New, ctx.Media
    local renderStepped = game:GetService("RunService").RenderStepped
    local folder = "reborn-backgrounds"
    local sources, chooser = {}, nil
    local currentConfig, activeSource, errorMessage = {}, nil, nil
    local generation, destroyed = 0, false
    local texturePins = {}
    local snapshot
    local blur, opacity, dim, fit = 0, 1, 0, "Crop"
    local onError
    local layer = createInstance("Frame", {
        Name = "RebornBackground",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 1,
        Parent = ctx.backgroundHost,
    })
    local static = createInstance("ImageLabel", {
        Name = "BackgroundImage",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Image = "",
        ZIndex = 1,
        Parent = layer,
    })
    local copies = {}
    for i = 1, 8 do
        copies[i] = createInstance("ImageLabel", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Image = "",
            Visible = false,
            ZIndex = 1,
            Parent = layer,
        })
    end
    local videoGroup = createInstance("CanvasGroup", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 1,
        Parent = layer,
    })
    local video = createInstance("VideoFrame", {
        Name = "BackgroundVideo",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Video = "",
        Volume = 0,
        Looped = true,
        Playing = false,
        Parent = videoGroup,
    })
    local shade = createInstance("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Active = false,
        ZIndex = 3,
        Parent = layer,
    })

    local function ensureFolder()
        local make, exists = mediaModule.Runtime("makefolder"), mediaModule.Runtime("isfolder")
        if not make or not exists then
            return false
        end
        local ok, found = pcall(exists, folder)
        if not ok then
            return false
        end
        if not found and not pcall(make, folder) then
            return false
        end
        return true
    end

    local function report(message)
        errorMessage = message
        if type(onError) == "function" then
            pcall(onError, message)
        end
    end

    local function sizeVideo()
        if not videoGroup.Visible then
            return
        end
        local res, viewport = video.Resolution, layer.AbsoluteSize
        if fit == "Stretch" or res.X <= 0 or res.Y <= 0 or viewport.X <= 0 or viewport.Y <= 0 then
            video.Size = UDim2.fromScale(1, 1)
            return
        end
        local scale = fit == "Contain" and math.min(viewport.X / res.X, viewport.Y / res.Y)
            or math.max(viewport.X / res.X, viewport.Y / res.Y)
        video.Size = UDim2.fromOffset(math.ceil(res.X * scale), math.ceil(res.Y * scale))
    end

    local offsets = { { -1, -1 }, { 0, -1 }, { 1, -1 }, { -1, 0 }, { 1, 0 }, { -1, 1 }, { 0, 1 }, { 1, 1 } }
    local function applyVisuals()
        shade.BackgroundTransparency = 1 - dim
        static.ScaleType = fit == "Contain" and Enum.ScaleType.Fit
            or fit == "Stretch" and Enum.ScaleType.Stretch
            or Enum.ScaleType.Crop
        local softened = blur > 0 and static.Image ~= ""
        static.Visible = static.Image ~= "" and not softened
        static.ImageTransparency = 1 - opacity
        for i, copy in ipairs(copies) do
            copy.Visible = softened
            if softened then
                copy.Position =
                    UDim2.fromOffset(math.floor(offsets[i][1] * blur * 0.65), math.floor(offsets[i][2] * blur * 0.65))
                copy.Size = UDim2.fromScale(1, 1)
                copy.Image = static.Image
                copy.ImageRectSize = static.ImageRectSize
                copy.ImageRectOffset = static.ImageRectOffset
                copy.ScaleType = static.ScaleType
                copy.ImageTransparency = math.clamp(1 - opacity * 0.42, 0, 1)
            else
                copy.Image = ""
            end
        end
        videoGroup.GroupTransparency = 1 - opacity
        video.Volume = math.clamp(tonumber(currentConfig.Volume) or 0, 0, 1)
        sizeVideo()
    end

    local function clear()
        generation = generation + 1
        snapshot = nil
        for _, pin in pairs(texturePins) do
            pin:Destroy()
        end
        table.clear(texturePins)
        ctx.backgroundHost:SetAttribute("HasBackground", false)
        static.Image = ""
        static.ImageRectOffset = Vector2.zero
        static.ImageRectSize = Vector2.zero
        static.Visible = false
        video:Pause()
        video.Video = ""
        videoGroup.Visible = false
        for _, copy in ipairs(copies) do
            copy.Visible = false
            copy.Image = ""
        end
    end

    local function showFrame(frame)
        local pin = texturePins[frame.Uri]
        if static.Image ~= frame.Uri then
            static.Image = frame.Uri
        end
        local contentSize = pin and pin.ContentImageSize or static.ContentImageSize
        local offset, size = mediaModule.SpriteRect(frame, contentSize)
        static.ImageRectOffset, static.ImageRectSize = offset, size
        if blur == 0 then
            return
        end
        for _, copy in ipairs(copies) do
            copy.Image = frame.Uri
            copy.ImageRectOffset, copy.ImageRectSize = offset, size
        end
    end

    local function animate(media, active)
        local frames = media.Frames
        local index, elapsed, last = 1, 0, nil
        while active() do
            if not mediaModule.Visible(layer) then
                last = nil
                task.wait(0.1)
                continue
            end
            renderStepped:Wait()
            if not active() then
                return
            end
            local now = os.clock()
            if last then
                elapsed += now - last
            end
            last = now
            local previous = index
            if media.ImportedVideo then
                index = math.floor(elapsed * media.FPS) % #frames + 1
            else
                for _ = 1, #frames do
                    if elapsed < frames[index].Delay then
                        break
                    end
                    elapsed -= frames[index].Delay
                    index = index % #frames + 1
                end
            end
            if previous ~= index then
                showFrame(frames[index])
            end
        end
    end

    local function loadVideo(uri, active)
        video.Video = uri
        videoGroup.Visible = true
        applyVisuals()
        video:Play()
        task.spawn(function()
            pcall(function()
                game:GetService("ContentProvider"):PreloadAsync({ video })
            end)
        end)
        local deadline = os.clock() + 20
        while active() and not video.IsLoaded and os.clock() < deadline do
            task.wait(0.05)
        end
        if not active() then
            return false
        end
        if video.IsLoaded then
            return true
        end
        video:Pause()
        video.Video = ""
        videoGroup.Visible = false
        return false, "Video playback unavailable; use a permitted Roblox video asset or a compatible WebM"
    end

    local function followVisibility(active)
        local playing = true
        while active() do
            local visible = mediaModule.Visible(layer)
            if visible ~= playing then
                if visible then
                    video:Play()
                else
                    video:Pause()
                end
                playing = visible
            end
            task.wait(0.1)
        end
    end

    local function loadImage(media, value, active)
        if media.ImportedVideo then
            for _, frame in ipairs(media.Frames) do
                if texturePins[frame.Uri] then
                    continue
                end
                texturePins[frame.Uri] = createInstance("ImageLabel", {
                    Name = "VideoTexture",
                    Size = UDim2.fromOffset(1, 1),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Image = frame.Uri,
                    ZIndex = 0,
                    Parent = layer,
                })
            end
        end
        local first = media.Frames and media.Frames[1] or media
        showFrame(first)
        applyVisuals()
        if not media.Loaded then
            local loaded, why = mediaModule.Preload(media.Uri, active)
            if not loaded or not active() then
                return false, why
            end
        end
        snapshot = { Frame = first, Fit = static.ScaleType, Source = value, Size = static.ContentImageSize }
        return true
    end

    local controller = {}
    function controller:Snapshot()
        return snapshot
    end
    function controller:Set(value)
        if destroyed then
            return false
        end
        clear()
        local ticket = generation
        local function active()
            return ticket == generation and not destroyed and layer.Parent ~= nil
        end
        activeSource, errorMessage = value, nil
        if value == nil or value == "" or value == "None" then
            layer.Visible = false
            return true
        end
        layer.Visible = true
        local options = {
            Resolution = currentConfig.Resolution,
            MediaType = currentConfig.MediaType,
            AllowVideo = true,
            DecodeGIF = ctx.decodeGIF,
            DecodeImage = ctx.decodeImage,
        }
        task.spawn(function()
            local ok, media, failure = pcall(mediaModule.Load, value, options, active)
            if not active() then
                return
            end
            if not ok or not media then
                report(not ok and tostring(media) or failure or "Background could not be loaded")
                layer.Visible = false
                return
            end
            local loaded, why
            if media.Kind == "video" then
                loaded, why = loadVideo(media.Uri, active)
            else
                loaded, why = loadImage(media, value, active)
            end
            if not active() then
                return
            end
            if not loaded then
                layer.Visible = false
                report(why or "Background could not be displayed")
                return
            end
            ctx.backgroundHost:SetAttribute("HasBackground", true)
            if type(currentConfig.OnLoaded) == "function" then
                pcall(currentConfig.OnLoaded, value)
            end
            if media.Kind == "video" then
                followVisibility(active)
            elseif media.Frames and #media.Frames > 1 then
                animate(media, active)
            end
        end)
        return true
    end

    function controller:SetBlur(value)
        if destroyed then
            return
        end
        blur = math.clamp(tonumber(value) or 0, 0, 10)
        applyVisuals()
    end
    function controller:SetOpacity(value)
        if destroyed then
            return
        end
        opacity = math.clamp(tonumber(value) or 1, 0, 1)
        applyVisuals()
    end
    function controller:SetDim(value)
        if destroyed then
            return
        end
        dim = math.clamp(tonumber(value) or 0, 0, 0.85)
        applyVisuals()
    end

    function controller:List(extra)
        local list, found = { "None" }, { None = true }
        table.clear(sources)
        local function add(name, value)
            if type(name) ~= "string" or name == "" or value == nil or found[name] then
                return
            end
            if not mediaModule.Source(value) then
                return
            end
            found[name], sources[name] = true, value
            list[#list + 1] = name
        end
        for _, item in ipairs(type(extra) == "table" and extra or {}) do
            if type(item) == "table" then
                add(
                    tostring(item.Name or item.Title or item.Source or item.Image or ""),
                    item.Source or item.Image or item.Asset
                )
            elseif type(item) == "string" or type(item) == "number" then
                add(tostring(item), item)
            end
        end
        if tostring(currentConfig.MediaType):lower() ~= "video" then
            add("Yosemite", "Yosemite")
            add("Grand Teton", "Grand Teton")
        end
        local listFiles = mediaModule.Runtime("listfiles")
        if listFiles and ensureFolder() then
            local ok, files = pcall(listFiles, folder)
            if ok and type(files) == "table" then
                table.sort(files)
                for _, file in ipairs(files) do
                    local parsed = mediaModule.Source(file)
                    if parsed and parsed.Path then
                        add(file:match("[^/\\]+$") or file, file)
                    end
                end
            end
        end
        if chooser then
            chooser:SetOptions(list)
        end
        return table.clone(list)
    end

    function controller:Configure(config)
        if destroyed then
            return
        end
        if type(config) == "string" or type(config) == "number" then
            self:Set(config)
            return
        end
        currentConfig = type(config) == "table" and table.clone(config) or {}
        config = currentConfig
        if config.OnError ~= nil then
            onError = config.OnError
        end
        fit = (config.Fit == "Contain" or config.Fit == "Stretch") and config.Fit or "Crop"
        if config.Blur ~= nil then
            blur = math.clamp(tonumber(config.Blur) or 0, 0, 10)
        end
        if config.Opacity ~= nil then
            opacity = math.clamp(tonumber(config.Opacity) or 1, 0, 1)
        end
        if config.Dim ~= nil then
            dim = math.clamp(tonumber(config.Dim) or 0, 0, 0.85)
        end
        self:List(config.Images)
        applyVisuals()
        local value = config.Source or config.Image or (config.Value and sources[config.Value])
        if value ~= nil then
            self:Set(value)
        end
    end
    function controller:Refresh()
        local list = self:List(currentConfig.Images)
        if errorMessage and activeSource then
            self:Set(activeSource)
        end
        return list
    end
    function controller:GetFolder()
        return folder
    end
    function controller:Get()
        return activeSource
    end
    function controller:GetError()
        return errorMessage
    end

    ctx.backgroundHost.Destroying:Connect(function()
        destroyed = true
        clear()
    end)
    layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(sizeVideo)
    video:GetPropertyChangedSignal("Resolution"):Connect(sizeVideo)

    local function addBackground(section, config)
        config = type(config) == "table" and config or {}
        controller:Configure(config)
        local element = { Source = controller:Get(), Folder = folder }
        local controls = {}
        if config.AllowUserChange == true then
            local pathInput
            local options = controller:List(config.Images)
            local function currentPath()
                local src = mediaModule.Source(controller:Get())
                return src and src.Path or ""
            end
            local function selection()
                local src = controller:Get()
                if not src or src == "" then
                    return "None"
                end
                for _, name in ipairs(options) do
                    local item = sources[name]
                    if
                        item == src
                        or (
                            type(item) == "string"
                            and type(src) == "string"
                            and item:gsub("\\", "/") == src:gsub("\\", "/")
                        )
                    then
                        return name
                    end
                end
                return "Custom"
            end
            chooser = ctx.addDropdown(section, {
                Text = config.Text or "Background",
                Options = options,
                Value = selection(),
                Callback = function(value)
                    controller:Set(value ~= "None" and sources[value] or nil)
                    element.Source = controller:Get()
                    pathInput:Set(currentPath())
                    if type(config.Callback) == "function" then
                        pcall(config.Callback, element.Source)
                    end
                end,
            })
            controls[#controls + 1] = chooser
            pathInput = ctx.addInput(section, {
                Text = "File path",
                Placeholder = "Folder/image.png",
                Value = currentPath(),
                Verify = function(value)
                    local src = mediaModule.Source(value)
                    return src and src.Path ~= nil
                end,
                Callback = function(value)
                    if value == "" and currentPath() == "" then
                        return
                    end
                    element:Set(value ~= "" and value or nil)
                    if type(config.Callback) == "function" then
                        pcall(config.Callback, element.Source)
                    end
                end,
            })
            controls[#controls + 1] = pathInput
            controls[#controls + 1] = ctx.addSlider(section, {
                Text = "Background blur",
                Min = 0,
                Max = 10,
                Step = 1,
                Value = blur,
                Callback = function(value)
                    controller:SetBlur(value)
                    if config.OnBlur then
                        config.OnBlur(blur)
                    end
                end,
            })
            controls[#controls + 1] = ctx.addButton(section, {
                Text = "Refresh backgrounds",
                Callback = function()
                    element:Refresh()
                end,
            })
            function element:Sync(list)
                if list then
                    options = list
                end
                chooser:Set(selection())
                pathInput:Set(currentPath())
            end
        end
        function element:Set(value)
            controller:Set(sources[value] or value)
            self.Source = controller:Get()
            if self.Sync then
                self:Sync()
            end
        end
        function element:SetBlur(value)
            controller:SetBlur(value)
        end
        function element:SetDim(value)
            controller:SetDim(value)
        end
        function element:SetOpacity(value)
            controller:SetOpacity(value)
        end
        function element:Refresh()
            local list = controller:Refresh()
            if self.Sync then
                self:Sync(list)
            end
            return list
        end
        function element:GetError()
            return controller:GetError()
        end
        function element:Destroy()
            if chooser == controls[1] then
                chooser = nil
            end
            for _, control in ipairs(controls) do
                control:Destroy()
            end
        end
        return element
    end
    return { Add = addBackground, Controller = controller }
end
