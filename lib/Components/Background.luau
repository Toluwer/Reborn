return function(ctx)
    local New, Media = ctx.New, ctx.Media
    local renderStepped = game:GetService("RunService").RenderStepped
    local folder = "reborn-backgrounds"
    local sources, chooser = {}, nil
    local currentConfig, activeSource, errorMessage = {}, nil, nil
    local generation, destroyed = 0, false
    local texturePins = {}
    local snapshot
    local blur, opacity, dim, fit = 0, 1, 0, "Crop"
    local onError
    local layer = New("Frame", {
        Name = "RebornBackground", Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        ClipsDescendants = true, ZIndex = 1, Parent = ctx.backgroundHost,
    })
    local static = New("ImageLabel", {
        Name = "BackgroundImage",
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, Image = "", ZIndex = 1, Parent = layer,
    })
    local copies = {}
    for i = 1, 8 do
        copies[i] = New("ImageLabel", {
            BackgroundTransparency = 1, BorderSizePixel = 0, Image = "",
            Visible = false, ZIndex = 1, Parent = layer,
        })
    end
    local videoGroup = New("CanvasGroup", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, Visible = false, ZIndex = 1, Parent = layer,
    })
    local video = New("VideoFrame", {
        Name = "BackgroundVideo",
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        Video = "", Volume = 0, Looped = true, Playing = false, Parent = videoGroup,
    })
    local shade = New("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1, BorderSizePixel = 0, Active = false,
        ZIndex = 3, Parent = layer,
    })

    local function ensureFolder()
        local make, exists = Media.Runtime("makefolder"), Media.Runtime("isfolder")
        if not make or not exists then return false end
        local ok, found = pcall(exists, folder)
        if not ok then return false end
        if not found and not pcall(make, folder) then return false end
        return true
    end

    local function report(message)
        errorMessage = message
        if type(onError) == "function" then pcall(onError, message) end
    end

    local function sizeVideo()
        if not videoGroup.Visible then return end
        local res, viewport = video.Resolution, layer.AbsoluteSize
        if fit == "Stretch" or res.X <= 0 or res.Y <= 0 or viewport.X <= 0 or viewport.Y <= 0 then
            video.Size = UDim2.fromScale(1, 1)
            return
        end
        local scale = fit == "Contain" and math.min(viewport.X / res.X, viewport.Y / res.Y)
            or math.max(viewport.X / res.X, viewport.Y / res.Y)
        video.Size = UDim2.fromOffset(math.ceil(res.X * scale), math.ceil(res.Y * scale))
    end

    local offsets = {{-1,-1},{0,-1},{1,-1},{-1,0},{1,0},{-1,1},{0,1},{1,1}}
    local function applyVisuals()
        shade.BackgroundTransparency = 1 - dim
        static.ScaleType = fit == "Contain" and Enum.ScaleType.Fit
            or fit == "Stretch" and Enum.ScaleType.Stretch or Enum.ScaleType.Crop
        local softened = blur > 0 and static.Image ~= ""
        static.Visible = static.Image ~= "" and not softened
        static.ImageTransparency = 1 - opacity
        for i, copy in ipairs(copies) do
            copy.Visible = softened
            if softened then
                copy.Position = UDim2.fromOffset(math.floor(offsets[i][1] * blur * 0.65),
                    math.floor(offsets[i][2] * blur * 0.65))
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
        for _, pin in pairs(texturePins) do pin:Destroy() end
        table.clear(texturePins)
        ctx.backgroundHost:SetAttribute("HasBackground", false)
        static.Image = ""
        static.ImageRectOffset = Vector2.zero
        static.ImageRectSize = Vector2.zero
        static.Visible = false
        video:Pause()
        video.Video = ""
        videoGroup.Visible = false
        for _, copy in ipairs(copies) do copy.Visible = false; copy.Image = "" end
    end

    local controller = {}
    function controller:Snapshot() return snapshot end
    function controller:Set(value)
        if destroyed then return false end
        clear()
        local ticket = generation
        local function active() return ticket == generation and not destroyed and layer.Parent ~= nil end
        activeSource, errorMessage = value, nil
        if value == nil or value == "" or value == "None" then
            layer.Visible = false
            return true
        end
        layer.Visible = true
        local options = {
            Resolution = currentConfig.Resolution,
            MediaType = currentConfig.MediaType,
            AllowVideo = true, DecodeGIF = ctx.decodeGIF, DecodeImage = ctx.decodeImage,
        }
        task.spawn(function()
            local ok, media, failure = pcall(Media.Load, value, options, active)
            if not active() then return end
            if not ok or not media then
                report(not ok and tostring(media) or failure or "Background could not be loaded")
                layer.Visible = false
                return
            end
            if media.ImportedVideo then
                for _, frame in ipairs(media.Frames) do
                    if not texturePins[frame.Uri] then
                        texturePins[frame.Uri] = New("ImageLabel", {
                            Name = "VideoTexture", Size = UDim2.fromOffset(1, 1),
                            BackgroundTransparency = 1, BorderSizePixel = 0,
                            Image = frame.Uri, ZIndex = 0, Parent = layer,
                        })
                    end
                end
            end
            local function rect(frame)
                local pin = texturePins[frame.Uri]
                local contentSize = pin and pin.ContentImageSize or static.ContentImageSize
                local offset, size = Media.SpriteRect(frame, contentSize)
                static.ImageRectOffset, static.ImageRectSize = offset, size
            end
            if media.Kind == "video" then
                video.Video = media.Uri
                videoGroup.Visible = true
            else
                static.Image = media.Uri
                rect(media.Frames and media.Frames[1] or media)
            end
            applyVisuals()
            if media.Kind == "video" then
                video:Play()
                task.spawn(function()
                    pcall(function() game:GetService("ContentProvider"):PreloadAsync({video}) end)
                end)
                local deadline = os.clock() + 20
                while active() and not video.IsLoaded and os.clock() < deadline do task.wait(0.05) end
                if not active() then return end
                if not video.IsLoaded then
                    video:Pause()
                    video.Video = ""
                    videoGroup.Visible = false
                    layer.Visible = false
                    report("Video playback unavailable; use a permitted Roblox video asset or a compatible WebM")
                    return
                end
            elseif not media.Loaded then
                local loaded, why = Media.Preload(media.Uri, active)
                if not active() then return end
                if not loaded then
                    report(why or "Background could not be displayed")
                    layer.Visible = false
                    video:Pause()
                    return
                end
            end
            if media.Kind ~= "video" then
                snapshot = {
                    Frame = media.Frames and media.Frames[1] or media,
                    Fit = static.ScaleType, Source = value, Size = static.ContentImageSize,
                }
            end
            ctx.backgroundHost:SetAttribute("HasBackground", true)
            if type(currentConfig.OnLoaded) == "function" then pcall(currentConfig.OnLoaded, value) end
            if media.Kind == "video" then
                local playing = false
                while active() do
                    local visible = Media.Visible(layer)
                    if visible ~= playing then
                        if visible then video:Play() else video:Pause() end
                        playing = visible
                    end
                    task.wait(0.1)
                end
            elseif media.Frames and #media.Frames > 1 then
                local index, elapsed, last, playing = 1, 0, os.clock(), false
                while active() do
                    if Media.Visible(layer) then renderStepped:Wait() else task.wait(0.1) end
                    local now = os.clock()
                    if not active() then break end
                    local visible = Media.Visible(layer)
                    if visible then
                        if playing then elapsed = elapsed + now - last end
                        local nextIndex
                        local steps = 0
                        if media.ImportedVideo then
                            nextIndex = math.floor(elapsed * media.FPS) % #media.Frames + 1
                        else
                            nextIndex = index
                            while elapsed >= media.Frames[nextIndex].Delay and steps < #media.Frames do
                                elapsed = elapsed - media.Frames[nextIndex].Delay
                                nextIndex = nextIndex % #media.Frames + 1
                                steps = steps + 1
                            end
                        end
                        if nextIndex ~= index or steps > 0 then
                            index = nextIndex
                            if static.Image ~= media.Frames[index].Uri then static.Image = media.Frames[index].Uri end
                            rect(media.Frames[index])
                            for _, copy in ipairs(copies) do
                                if copy.Visible then
                                    copy.Image = static.Image
                                    copy.ImageRectOffset = static.ImageRectOffset
                                    copy.ImageRectSize = static.ImageRectSize
                                end
                            end
                        end
                    end
                    playing = visible
                    last = now
                end
            end
        end)
        return true
    end

    function controller:SetBlur(value)
        if destroyed then return end
        blur = math.clamp(tonumber(value) or 0, 0, 10)
        applyVisuals()
    end
    function controller:SetOpacity(value)
        if destroyed then return end
        opacity = math.clamp(tonumber(value) or 1, 0, 1)
        applyVisuals()
    end
    function controller:SetDim(value)
        if destroyed then return end
        dim = math.clamp(tonumber(value) or 0, 0, 0.85)
        applyVisuals()
    end

    function controller:List(extra)
        local list, found = { "None" }, {}
        table.clear(sources)
        local function add(name, value)
            if type(name) ~= "string" or name == "" or value == nil or found[name] then return end
            if not Media.Source(value) then return end
            found[name], sources[name] = true, value
            list[#list + 1] = name
        end
        for _, item in ipairs(type(extra) == "table" and extra or {}) do
            if type(item) == "table" then
                add(tostring(item.Name or item.Title or item.Source or item.Image or ""), item.Source or item.Image or item.Asset)
            elseif type(item) == "string" or type(item) == "number" then add(tostring(item), item) end
        end
        local ls = Media.Runtime("listfiles")
        if ls and ensureFolder() then
            local ok, paths = pcall(ls, folder)
            if ok and type(paths) == "table" then
                table.sort(paths)
                for _, path in ipairs(paths) do
                    if type(path) == "string" then
                        local ext = path:lower():match("%.([%a%d]+)$")
                        if ext and ({gif=true,png=true,jpg=true,jpeg=true,webp=true,bmp=true,
                            tga=true,ico=true,qoi=true,webm=true,mp4=true})[ext] then
                            add(path:match("[^/\\]+$") or path, path)
                        end
                    end
                end
            end
        end
        if chooser then chooser:SetOptions(list) end
        return table.clone(list)
    end

    function controller:Configure(config)
        if destroyed then return end
        if type(config) == "string" or type(config) == "number" then self:Set(config); return end
        currentConfig = type(config) == "table" and table.clone(config) or {}
        config = currentConfig
        if config.OnError ~= nil then onError = config.OnError end
        fit = (config.Fit == "Contain" or config.Fit == "Stretch") and config.Fit or "Crop"
        if config.Blur ~= nil then blur = math.clamp(tonumber(config.Blur) or 0, 0, 10) end
        if config.Opacity ~= nil then opacity = math.clamp(tonumber(config.Opacity) or 1, 0, 1) end
        if config.Dim ~= nil then dim = math.clamp(tonumber(config.Dim) or 0, 0, 0.85) end
        self:List(config.Images)
        applyVisuals()
        local value = config.Source or config.Image or (config.Value and sources[config.Value])
        if value ~= nil then self:Set(value) end
    end
    function controller:Refresh()
        local list = self:List(currentConfig.Images)
        if errorMessage and activeSource then self:Set(activeSource) end
        return list
    end
    function controller:Get() return activeSource end
    function controller:GetError() return errorMessage end
    function controller:GetFolder() return folder end

    ctx.backgroundHost.Destroying:Connect(function() destroyed = true; clear() end)
    layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(sizeVideo)
    video:GetPropertyChangedSignal("Resolution"):Connect(sizeVideo)
    ensureFolder()

    local function addBackground(section, config)
        config = type(config) == "table" and config or {}
        controller:Configure(config)
        local element = { Source = controller:Get(), Folder = folder }
        local controls = {}
        if config.AllowUserChange == true then
            local selected = "None"
            local options = controller:Refresh()
            for name, value in pairs(sources) do if value == controller:Get() then selected = name; break end end
            chooser = ctx.addDropdown(section, {
                Text = config.Text or "Background", Options = options, Value = selected,
                Callback = function(value)
                    controller:Set(value ~= "None" and sources[value] or nil)
                    element.Source = controller:Get()
                    if type(config.Callback) == "function" then pcall(config.Callback, element.Source) end
                end,
            })
            controls[#controls + 1] = chooser
            controls[#controls + 1] = ctx.addInput(section, {
                Text = "Local file or asset", Placeholder = "File path or Roblox asset ID", Value = "",
                Callback = function(value)
                    if type(value) ~= "string" or value == "" then return end
                    controller:Set(value)
                    element.Source = value
                    if type(config.Callback) == "function" then pcall(config.Callback, value) end
                end,
            })
            controls[#controls + 1] = ctx.addSlider(section, {
                Text = "Background blur", Min = 0, Max = 10, Step = 1, Value = blur,
                Callback = function(value) controller:SetBlur(value) end,
            })
            controls[#controls + 1] = ctx.addButton(section, {
                Text = "Refresh backgrounds", Callback = function() controller:Refresh() end,
            })
        end
        function element:Set(value) controller:Set(sources[value] or value); self.Source = controller:Get() end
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
