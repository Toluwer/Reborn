local themeModule = (function()
    local defaultTheme = {
        Background = Color3.fromRGB(17, 17, 17),
        Surface = Color3.fromRGB(24, 24, 24),
        SectionSurface = Color3.fromRGB(30, 30, 30),
        Overlay = Color3.fromRGB(36, 36, 36),
        Chip = Color3.fromRGB(24, 24, 24),
        RowHover = Color3.fromRGB(45, 45, 45),
        OptionHover = Color3.fromRGB(45, 45, 45),
        Line = Color3.fromRGB(48, 48, 48),
        LineStrong = Color3.fromRGB(56, 56, 56),
        Text = Color3.fromRGB(244, 244, 244),
        TextMuted = Color3.fromRGB(170, 170, 170),
        TextFaint = Color3.fromRGB(119, 119, 119),
        Accent = Color3.fromRGB(44, 103, 197),
        AccentHover = Color3.fromRGB(59, 120, 215),
        Success = Color3.fromRGB(41, 211, 145),
        Error = Color3.fromRGB(230, 60, 60),
        ToggleOff = Color3.fromRGB(45, 45, 45),
        Handle = Color3.fromRGB(244, 244, 244),
    }

    local fontFamily = "rbxasset://fonts/families/BuilderSans.json"

    local fonts = {
        Regular = Font.new(fontFamily, Enum.FontWeight.Regular),
        Medium = Font.new(fontFamily, Enum.FontWeight.Medium),
        Semibold = Font.new(fontFamily, Enum.FontWeight.SemiBold),
        Bold = Font.new(fontFamily, Enum.FontWeight.Bold),
        Mono = Font.fromEnum(Enum.Font.Code),
    }

    local geometry = {
        WindowMaxW = 620,
        WindowMaxH = 450,
        MobileWindowMaxW = 620,
        MobileWindowMaxH = 450,
        WidgetMaxW = 420,
        WidgetMaxH = 420,
        WindowRadius = 8,
        Header = 36,
        HeaderPad = 14,
        WinBtn = 44,
        WidgetHeader = 36,
        WidgetBtnW = 32,
        WidgetInset = 8,
        WidgetGrip = 16,
        Sidebar = 160,
        TabH = 38,
        ContentPadT = 16,
        ContentPadS = 18,
        ContentPadB = 22,
        SectionGap = 20,
        SectionHeadH = 20,
        SectionHeadGap = 6,
        RowH = 44,
        RowPad = 12,
        RowRadius = 6,
        RowGap = 9,
        SwitchW = 42,
        SwitchH = 24,
        Knob = 18,
        SliderH = 62,
        SliderTrackH = 22,
        ProgressH = 52,
        MeterLabelH = 16,
        MeterPadTop = 8,
        MeterValueGap = 8,
        RailH = 4,
        HandleD = 12,
        OptH = 30,
        PopupRadius = 8,
        PopupInset = 6,
        PopupGap = 2,
        PopupMaxRows = 7,
        ChipH = 28,
        ChipMinW = 40,
        ChipMaxW = 128,
        ControlGap = 10,
        ControlRadius = 5,
        Swatch = 22,
        PopW = 204,
        SVH = 140,
        HueW = 14,
        FieldW = 180,
        FieldMinW = 64,
        FieldH = 30,
        ToastW = 294,
        PillH = 34,
        GridGap = 10,
        ImageH = 156,
        ImageMinH = 64,
        ImageMaxH = 400,
    }

    local names = { "Blue", "Red", "Orange", "Yellow", "Green", "Teal", "Purple", "Pink", "Gray", "White" }
    local presets = {
        Blue = defaultTheme.Accent,
        Red = Color3.fromRGB(239, 68, 68),
        Orange = Color3.fromRGB(249, 115, 22),
        Yellow = Color3.fromRGB(234, 179, 8),
        Green = Color3.fromRGB(34, 197, 94),
        Teal = Color3.fromRGB(20, 184, 166),
        Purple = Color3.fromRGB(168, 85, 247),
        Pink = Color3.fromRGB(236, 72, 153),
        Gray = Color3.fromRGB(107, 114, 128),
        White = Color3.new(1, 1, 1),
    }
    local white, black = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

    local function linear(c)
        return c <= 0.04045 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4
    end

    local function luminance(r, g, b)
        return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
    end

    local function brightnessOf(color)
        return luminance(color.R, color.G, color.B)
    end

    local function inkFor(brightness)
        return brightness > math.sqrt(0.05 * 1.05) - 0.05 and black or white
    end

    local function foreground(color)
        return inkFor(brightnessOf(color))
    end

    local function lighten(color, brightness, minimum)
        if brightness >= minimum then
            return color, brightness
        end
        local r, g, b = color.R, color.G, color.B
        local low, high, result = 0, 1, 1
        for _ = 1, 7 do
            local t = (low + high) / 2
            local light = luminance(r + (1 - r) * t, g + (1 - g) * t, b + (1 - b) * t)
            if light < minimum then
                low = t
            else
                high, result = t, light
            end
        end
        return color:Lerp(white, high), result
    end

    local function palette(root, name, overlay, hover)
        local accent, brightness = root, brightnessOf(root)
        if not name then
            accent, brightness = lighten(root, brightness, 0.153)
        end
        local ink = inkFor(brightness)
        local knob = ink
        if name then
            knob = name == "White" and black or white
        end
        if not hover then
            hover = name == "Blue" and defaultTheme.AccentHover or accent:Lerp(brightness > 0.8 and black or white, 0.12)
        end
        local minText = (brightnessOf(overlay) + 0.05) * 4.5 - 0.05
        return {
            Root = root,
            Accent = accent,
            AccentHover = hover,
            AccentText = lighten(accent, brightness, minText),
            OnAccent = ink,
            ToggleKnob = knob,
        }
    end

    local palettes = {}
    for name, color in pairs(presets) do
        palettes[name] = palette(color, name, defaultTheme.Overlay)
    end

    local function resolve(value, overlay)
        if type(value) == "string" then
            if presets[value] then
                if overlay == defaultTheme.Overlay then
                    return palettes[value]
                end
                return palette(presets[value], value, overlay)
            end
            if not value:match("^#%x%x%x%x%x%x$") then
                return
            end
            value = Color3.fromHex(value:sub(2))
        end
        if typeof(value) == "Color3" then
            return palette(value, nil, overlay)
        end
        if type(value) == "table" then
            local root = value.Accent or defaultTheme.Accent
            if typeof(root) ~= "Color3" then
                return
            end
            local hover = typeof(value.AccentHover) == "Color3" and value.AccentHover or nil
            return palette(root, not value.Accent and "Blue" or nil, overlay, hover)
        end
        return nil
    end

    local function create(initial)
        local colors = table.clone(defaultTheme)
        if type(initial) == "table" then
            for key, color in pairs(initial) do
                if typeof(color) == "Color3" then
                    colors[key] = color
                end
            end
        end
        colors.Selection = colors.LineStrong
        local listeners, properties = {}, {}
        local methods = {}

        local function subscribe(group, instance, binding)
            group[binding] = instance
            local connection = instance.Destroying:Once(function()
                group[binding] = nil
            end)
            return function()
                if connection then
                    connection:Disconnect()
                end
                group[binding] = nil
            end
        end

        function methods:Watch(instance, update)
            return subscribe(listeners, instance, { update = update })
        end

        function methods:Bind(instance, property, key)
            local group = properties[key]
            if not group then
                group = { color = self[key], targets = {} }
                properties[key] = group
            end
            instance[property] = self[key]
            return subscribe(group.targets, instance, { property = property })
        end

        local current
        function methods:Slot(key)
            return { Theme = self, Key = key }
        end
        function methods:Set(value)
            local overrides = type(value) == "table" and value
            local overlay = overrides and typeof(overrides.Overlay) == "Color3" and overrides.Overlay or self.Overlay
            local nextColors = resolve(overrides and overrides.Preset or value, overlay)
            if not nextColors then
                return false
            end
            if not overrides and current == nextColors then
                return true
            end
            if overrides then
                for key, color in pairs(value) do
                    if defaultTheme[key] and typeof(color) == "Color3" then
                        self[key] = color
                    end
                end
                self.Selection = self.LineStrong
            end
            current = not overrides and nextColors or nil
            self.Preset = type(value) == "string" and presets[value] and value or overrides and overrides.Preset or nil
            for key, color in pairs(nextColors) do
                self[key] = color
            end
            if overrides and typeof(overrides.AccentHover) == "Color3" then
                self.AccentHover = overrides.AccentHover
            end
            for key, group in pairs(properties) do
                local color = self[key]
                if color == group.color then
                    continue
                end
                group.color = color
                for binding, object in pairs(group.targets) do
                    object[binding.property] = color
                end
            end
            for binding, object in pairs(listeners) do
                if object.Parent then
                    binding.update(object)
                end
            end
            return true
        end

        setmetatable(colors, { __index = methods })
        if not colors:Set(initial) then
            colors:Set("Blue")
        end
        return colors
    end

    return {
        Default = defaultTheme,
        Fonts = fonts,
        Geometry = geometry,
        Create = create,
        Names = table.freeze(names),
        Presets = table.freeze(presets),
        Foreground = foreground,
        Luminance = brightnessOf,
    }
end)()
local createAnimation = (function()
    return function(TweenService)
        local liveTweens = setmetatable({}, { __mode = "k" })

        local function detachTween(registry, animation)
            for property, current in pairs(registry) do
                if current == animation then
                    registry[property] = nil
                end
            end
        end

        local function tween(instance, duration, properties, style, direction)
            local registry = liveTweens[instance] or {}
            local conflicts = {}
            for property in pairs(properties) do
                local previous = registry[property]
                if previous then
                    conflicts[previous] = true
                end
            end
            for previous in pairs(conflicts) do
                detachTween(registry, previous)
                previous:Cancel()
            end

            local animation = TweenService:Create(
                instance,
                TweenInfo.new(duration, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out),
                properties
            )

            liveTweens[instance] = registry
            for property in pairs(properties) do
                registry[property] = animation
            end

            animation.Completed:Once(function()
                detachTween(registry, animation)
                if next(registry) == nil and liveTweens[instance] == registry then
                    liveTweens[instance] = nil
                end
            end)
            animation:Play()
            return animation
        end

        local function killTween(instance, property)
            local registry = liveTweens[instance]
            if not registry then
                return
            end
            local animation = registry[property]
            if not animation then
                return
            end

            detachTween(registry, animation)
            animation:Cancel()
            if next(registry) == nil and liveTweens[instance] == registry then
                liveTweens[instance] = nil
            end
        end

        local function completed(animation, callback)
            if animation.PlaybackState == Enum.PlaybackState.Completed then
                callback()
                return
            end
            if animation.PlaybackState == Enum.PlaybackState.Cancelled then
                return
            end
            animation.Completed:Once(function(playback)
                if playback == Enum.PlaybackState.Completed then
                    callback()
                end
            end)
        end

        return {
            Tween = tween,
            Cancel = killTween,
            Completed = completed,
        }
    end
end)()
local createFade = (function()
    return function(tween, killTween, completed)
        local function capture(instance)
            local fields = {}
            local function add(name)
                local value = instance[name]
                fields[name] = { base = value, last = value }
            end
            if instance:IsA("GuiObject") then
                add("BackgroundTransparency")
            end
            if instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox") then
                add("TextTransparency")
                add("TextStrokeTransparency")
            end
            if instance:IsA("ImageLabel") or instance:IsA("ImageButton") then
                add("ImageTransparency")
            end
            if instance:IsA("ScrollingFrame") then
                add("ScrollBarImageTransparency")
            end
            if instance:IsA("UIStroke") then
                add("Transparency")
            end
            return next(fields) and fields or nil
        end

        local function apply(instance, fields, alpha)
            for name, field in pairs(fields) do
                local current = instance[name]
                if current ~= field.last then
                    field.base = current
                end
                local value = field.base + (1 - field.base) * alpha
                if current ~= value then
                    instance[name] = value
                end
                field.last = instance[name]
            end
        end

        local function restore(instance, fields)
            for name, field in pairs(fields) do
                if instance[name] == field.last then
                    instance[name] = field.base
                end
            end
        end

        return function(root)
            local driver
            local records = {}
            local connections = {}
            local generation = 0
            local destroyed = false

            local function render(alpha)
                for instance, fields in pairs(records) do
                    if instance == root or instance:IsDescendantOf(root) then
                        apply(instance, fields, alpha)
                    else
                        records[instance] = nil
                    end
                end
            end

            local function reset(restoreProperties)
                generation = generation + 1
                if not driver then
                    return
                end
                killTween(driver, "Value")
                for _, connection in ipairs(connections) do
                    connection:Disconnect()
                end
                table.clear(connections)
                if restoreProperties ~= false then
                    for instance, fields in pairs(records) do
                        if instance == root or instance:IsDescendantOf(root) then
                            restore(instance, fields)
                        end
                    end
                end
                table.clear(records)
                driver:Destroy()
                driver = nil
            end

            local function start()
                if driver then
                    return
                end
                driver = Instance.new("NumberValue")
                records[root] = capture(root)
                for _, instance in ipairs(root:GetDescendants()) do
                    records[instance] = capture(instance)
                end
                table.insert(
                    connections,
                    driver:GetPropertyChangedSignal("Value"):Connect(function()
                        if driver and not destroyed then
                            render(driver.Value)
                        end
                    end)
                )
                table.insert(
                    connections,
                    root.DescendantAdded:Connect(function(instance)
                        if not driver or destroyed or not instance:IsDescendantOf(root) or records[instance] then
                            return
                        end
                        local fields = capture(instance)
                        if fields then
                            records[instance] = fields
                            apply(instance, fields, driver.Value)
                        end
                    end)
                )
                table.insert(
                    connections,
                    root.DescendantRemoving:Connect(function(instance)
                        local fields = records[instance]
                        records[instance] = nil
                        if fields and not destroyed then
                            restore(instance, fields)
                        end
                    end)
                )
            end

            local function set(alpha)
                if destroyed then
                    return
                end
                start()
                generation = generation + 1
                killTween(driver, "Value")
                driver.Value = math.clamp(alpha, 0, 1)
                render(driver.Value)
            end

            local function play(alpha, duration, style, direction, callback)
                if destroyed then
                    return
                end
                start()
                generation = generation + 1
                local current = generation
                local animation = tween(driver, duration, { Value = alpha }, style, direction)
                completed(animation, function()
                    if destroyed or generation ~= current then
                        return
                    end
                    render(alpha)
                    if callback then
                        callback()
                    end
                    if not destroyed and generation == current then
                        reset()
                    end
                end)
            end

            root.Destroying:Connect(function()
                destroyed = true
                reset(false)
            end)
            return { Set = set, Play = play, Reset = reset }
        end
    end
end)()
local createCore = (function()
    return function(themeModule, createAnimation, createFade)
        local TweenService = game:GetService("TweenService")
        local UserInputService = game:GetService("UserInputService")
        local TextService = game:GetService("TextService")
        local Players = game:GetService("Players")
        local HttpService = game:GetService("HttpService")

        local fonts = themeModule.Fonts

        local function runCleanup(callback, ...)
            local ok, reason = pcall(callback, ...)
            if not ok then
                warn("Reborn cleanup: " .. tostring(reason))
            end
            return ok, reason
        end

        local function rnd(x)
            return math.floor(x + 0.5)
        end
        local function clamp(v, a, b)
            if v < a then
                return a
            elseif v > b then
                return b
            end
            return v
        end

        local function toWidth(w, def)
            if type(w) == "number" then
                if w > 0 and w < 1 then
                    return UDim.new(w, 0)
                end
                if w >= 1 then
                    return UDim.new(0, rnd(w))
                end
            end
            return def
        end

        local function finiteNumber(raw)
            local value = tonumber(raw)
            if value and math.abs(value) < math.huge then
                return value
            end
            return nil
        end

        local function createInstance(className, props)
            local inst = Instance.new(className)
            if className == "ScrollingFrame" then
                inst.ScrollBarImageColor3 = Color3.fromRGB(139, 139, 139)
                inst.ScrollBarImageTransparency = 0.48
            end
            local parent = nil
            if props then
                for k, v in pairs(props) do
                    if k == "Parent" then
                        parent = v
                    elseif type(v) == "table" and v.Theme and v.Key then
                        v.Theme:Bind(inst, k, v.Key)
                    else
                        inst[k] = v
                    end
                end
            end
            if parent then
                inst.Parent = parent
            end
            return inst
        end

        local function corner(inst, r)
            return createInstance("UICorner", { CornerRadius = UDim.new(0, r), Parent = inst })
        end

        local function padding(inst, t, r, b, l)
            return createInstance("UIPadding", {
                PaddingTop = UDim.new(0, t or 0),
                PaddingRight = UDim.new(0, r or 0),
                PaddingBottom = UDim.new(0, b or 0),
                PaddingLeft = UDim.new(0, l or 0),
                Parent = inst,
            })
        end

        local function list(parent, gap, sortOrder)
            return createInstance("UIListLayout", {
                Padding = UDim.new(0, gap or 0),
                SortOrder = sortOrder or Enum.SortOrder.LayoutOrder,
                Parent = parent,
            })
        end

        local motion = createAnimation(TweenService)
        local tween = motion.Tween
        local killTween = motion.Cancel

        local textCache = {}
        local textCacheCount = 0
        local textCacheLimit = 512

        local function cacheWidth(key, width)
            if textCache[key] == nil then
                if textCacheCount >= textCacheLimit then
                    table.clear(textCache)
                    textCacheCount = 0
                end
                textCacheCount = textCacheCount + 1
            end
            textCache[key] = width
            return width
        end

        local function measureText(text, size, font)
            local key = tostring(font.Family)
                .. ":"
                .. tostring(font.Weight)
                .. ":"
                .. tostring(font.Style)
                .. ":"
                .. tostring(size)
                .. ":"
                .. text
            local cached = textCache[key]
            if cached ~= nil then
                return cached
            end
            if font == fonts.Mono then
                local ok, w = pcall(function()
                    return TextService:GetTextSize(text, size, Enum.Font.Code, Vector2.new(4096, size * 2)).X
                end)
                if ok and w then
                    return cacheWidth(key, w)
                end
            else
                local params = Instance.new("GetTextBoundsParams")
                params.Text = text
                params.Size = size
                params.Font = font
                params.Width = 4096
                local ok, bounds = pcall(function()
                    return TextService:GetTextBoundsAsync(params)
                end)
                params:Destroy()
                if ok and bounds then
                    return cacheWidth(key, bounds.X)
                end
                local fallback = font.Weight == Enum.FontWeight.Bold and Enum.Font.GothamBold
                    or font.Weight == Enum.FontWeight.SemiBold and Enum.Font.GothamSemibold
                    or font.Weight == Enum.FontWeight.Medium and Enum.Font.GothamMedium
                    or Enum.Font.Gotham
                local measured, w = pcall(function()
                    return TextService:GetTextSize(text, size, fallback, Vector2.new(4096, size * 2)).X
                end)
                if measured and w then
                    return w
                end
            end
            return rnd(#text * size * 0.58)
        end

        local function colorToHex(c)
            local function to(v)
                return string.format("%02X", clamp(math.floor(v * 255 + 0.5), 0, 255))
            end
            return "#" .. to(c.R) .. to(c.G) .. to(c.B)
        end

        local function hexToColor(value)
            if typeof(value) == "Color3" then
                return value
            end
            if type(value) ~= "string" then
                return nil
            end
            local hex = value:match("^#?(%x%x%x%x%x%x)$")
            if not hex then
                return nil
            end
            return Color3.fromRGB(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16))
        end

        local function keyDisplayName(name)
            return (name:gsub("(%l)(%u)", "%1 %2"))
        end

        local function fmtNum(n)
            if math.abs(n - math.floor(n + 0.5)) < 1e-6 then
                return string.format("%d", math.floor(n + 0.5))
            end
            local s = string.format("%.2f", n)
            s = s:gsub("0+$", "")
            s = s:gsub("%.$", "")
            return s
        end

        local mouseNames = {
            [Enum.UserInputType.MouseButton1] = "Left Mouse",
            [Enum.UserInputType.MouseButton2] = "Right Mouse",
            [Enum.UserInputType.MouseButton3] = "Middle Mouse",
        }

        local function resolveParent(config)
            if config and config.Parent then
                return config.Parent, false
            end
            local ok, hidden = pcall(function()
                if gethui then
                    return gethui()
                end
                return nil
            end)
            if ok and type(hidden) == "Instance" then
                return hidden, true
            end
            local okCore = pcall(function()
                local probe = Instance.new("Folder")
                probe.Parent = game:GetService("CoreGui")
                probe:Destroy()
            end)
            if okCore then
                return game:GetService("CoreGui"), false
            end
            local player = Players.LocalPlayer
            if player then
                local pg = player:FindFirstChild("PlayerGui")
                if pg then
                    return pg, false
                end
                local okWait, waited = pcall(function()
                    return player:WaitForChild("PlayerGui", 5)
                end)
                if okWait and waited then
                    return waited, false
                end
            end
            error("Reborn: no usable GUI parent (no gethui, no CoreGui access, no LocalPlayer) — pass config.Parent")
        end

        local function randomName()
            local t = {}
            for i = 1, 12 do
                t[i] = string.char(97 + math.random(0, 25))
            end
            return table.concat(t)
        end

        local orderBase = math.random(100000, 800000)
        local orderSeq = 0
        local function nextOrder()
            orderSeq = orderSeq + 1
            return math.min(orderBase + orderSeq, 900000)
        end

        local function protectGui(g)
            pcall(function()
                if syn and syn.protect_gui then
                    syn.protect_gui(g)
                end
            end)
            pcall(function()
                if protect_gui then
                    protect_gui(g)
                end
            end)
        end

        local function normCfg(a, b)
            local config
            if type(a) == "string" then
                config = { Text = a }
            elseif type(a) == "table" then
                config = table.clone(a)
            else
                config = {}
            end
            if type(b) == "function" and config.Callback == nil then
                config.Callback = b
            end
            if config.Value == nil then
                config.Value = config.Default
            end
            config.Flag = config.Flag or config.Idx
            config.Callback = config.Callback or config.Func
            config.Options = config.Options or config.Values
            return config
        end

        return {
            runCleanup = runCleanup,
            TweenService = TweenService,
            UserInputService = UserInputService,
            TextService = TextService,
            Players = Players,
            HttpService = HttpService,
            rnd = rnd,
            finiteNumber = finiteNumber,
            clamp = clamp,
            toWidth = toWidth,
            New = createInstance,
            corner = corner,
            padding = padding,
            list = list,
            tween = tween,
            killTween = killTween,
            completed = motion.Completed,
            fade = createFade(tween, killTween, motion.Completed),
            measureText = measureText,
            colorToHex = colorToHex,
            hexToColor = hexToColor,
            keyDisplayName = keyDisplayName,
            fmtNum = fmtNum,
            MOUSE_NAMES = mouseNames,
            resolveParent = resolveParent,
            randomName = randomName,
            nextOrder = nextOrder,
            protectGui = protectGui,
            normCfg = normCfg,
        }
    end
end)()
local createIcons = (function()
    return function(core)
        local createInstance = core.New
        local sourceUrl =
            "https://raw.githubusercontent.com/latte-soft/lucide-roblox/11213a3a4938c5594e0765d8671f2af52c5ab47e/lib/Icons.luau"

        local function moduleAt(instance)
            if not instance or typeof(instance) ~= "Instance" then
                return nil
            end
            if instance:IsA("Folder") then
                return moduleAt(instance:FindFirstChild("init") or instance:FindFirstChild("Init"))
            end
            if instance:IsA("ModuleScript") then
                local ok, provider = pcall(require, instance)
                if ok and type(provider) == "table" and type(provider.GetAsset) == "function" then
                    return provider
                end
            end
            return nil
        end

        local function fromContainer(container)
            if not container or typeof(container) ~= "Instance" then
                return nil
            end
            local direct = moduleAt(container:FindFirstChild("Lucide"))
            if direct then
                return direct
            end
            local packages = container:FindFirstChild("Packages")
            if packages then
                return moduleAt(packages:FindFirstChild("Lucide"))
            end
            return nil
        end

        local provider
        if typeof(script) == "Instance" then
            local parent = script.Parent
            provider = fromContainer(parent)
            if not provider and parent then
                provider = fromContainer(parent.Parent)
            end
        end
        if not provider then
            provider = fromContainer(game:GetService("ReplicatedStorage"))
        end

        local catalog
        if not provider then
            local ok, source = pcall(function()
                return game:HttpGet(sourceUrl)
            end)
            if not ok or type(source) ~= "string" or source == "" then
                ok, source = pcall(function()
                    return game:GetService("HttpService"):GetAsync(sourceUrl)
                end)
            end
            if ok and type(source) == "string" and type(loadstring) == "function" then
                local compiled = loadstring(source)
                if compiled then
                    local loaded, data = pcall(compiled)
                    if
                        loaded
                        and type(data) == "table"
                        and type(data["48px"]) == "table"
                        and type(data["256px"]) == "table"
                    then
                        catalog = data
                    end
                end
            end
        end

        if not provider and not catalog then
            warn(
                "[Reborn] Lucide icons unavailable. Install latte-soft/lucide-icons or allow access to its pinned catalog."
            )
        end

        local resolved = {}
        local function getAsset(name, size)
            if type(name) == "table" and type(name.Url) == "string" then
                return name
            end
            if type(name) == "number" then
                return { Url = "rbxassetid://" .. name }
            end
            if type(name) ~= "string" then
                return nil
            end
            if name:match("^rbxasset") then
                return { Url = name }
            end
            name = name:lower():match("^%s*(.-)%s*$")
            local iconSize = size and size > 48 and 256 or 48
            local cacheKey = name .. ":" .. iconSize
            if resolved[cacheKey] ~= nil then
                return resolved[cacheKey] or nil
            end

            local asset
            if provider then
                local ok, result = pcall(provider.GetAsset, name, iconSize)
                if
                    ok
                    and type(result) == "table"
                    and type(result.Url) == "string"
                    and typeof(result.ImageRectSize) == "Vector2"
                    and typeof(result.ImageRectOffset) == "Vector2"
                then
                    asset = result
                end
            elseif catalog then
                local entry = catalog[iconSize == 48 and "48px" or "256px"][name]
                if
                    type(entry) == "table"
                    and type(entry[1]) == "number"
                    and type(entry[2]) == "table"
                    and type(entry[3]) == "table"
                then
                    asset = {
                        Url = "rbxassetid://" .. string.format("%.0f", entry[1]),
                        ImageRectSize = Vector2.new(entry[2][1], entry[2][2]),
                        ImageRectOffset = Vector2.new(entry[3][1], entry[3][2]),
                    }
                end
            end
            resolved[cacheKey] = asset or false
            return asset
        end

        local function create(parent, name, size, color)
            size = type(size) == "number" and math.max(1, size) or 16
            local asset = getAsset(name, size)
            if not asset and (provider or catalog) then
                return nil
            end
            return createInstance("ImageLabel", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.fromOffset(size, size),
                Image = asset and asset.Url or "",
                ImageTransparency = asset and 0 or 1,
                ImageRectSize = asset and asset.ImageRectSize or Vector2.new(0, 0),
                ImageRectOffset = asset and asset.ImageRectOffset or Vector2.new(0, 0),
                ImageColor3 = color or Color3.new(1, 1, 1),
                Parent = parent,
            })
        end

        return {
            Create = create,
            GetAsset = getAsset,
            SetProvider = function(value)
                assert(type(value) == "table" and type(value.GetAsset) == "function", "Expected an icon provider")
                table.clear(resolved)
                provider = value
            end,
            Provider = provider,
            Available = provider ~= nil or catalog ~= nil,
        }
    end
end)()
local createNotifications = (function()
    return function(reborn, core, themeModule, icons)
        local defaultTheme = themeModule.Default
        local fonts = themeModule.Fonts
        local geometry = themeModule.Geometry
        local icon = icons.Create
        local createInstance = core.New
        local corner = core.corner
        local padding = core.padding
        local tween = core.tween
        local killTween = core.killTween
        local completed = core.completed
        local measureText = core.measureText
        local resolveParent = core.resolveParent
        local randomName = core.randomName
        local protectGui = core.protectGui

        local toastTypes = {
            info = { color = defaultTheme.Accent, name = "info" },
            success = { color = defaultTheme.Success, name = "circle-check" },
            error = { color = defaultTheme.Error, name = "circle-x" },
        }

        local function buildToastLayer(gui, theme, getScale)
            local layer = createInstance("Frame", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -18, 0, 18),
                Size = UDim2.new(0, geometry.ToastW, 1, -36),
                BackgroundTransparency = 1,
                ClipsDescendants = false,
                ZIndex = 50,
                Parent = gui,
            })
            local state = { items = {} }
            local relayout
            local function setSide(side)
                local left = side == "Left" or side == "TopLeft" or side == "BottomLeft"
                local bottom = side == "BottomLeft" or side == "BottomRight"
                if state.left == left and state.bottom == bottom then
                    return
                end
                state.left, state.bottom = left, bottom
                local x, y = left and 0 or 1, bottom and 1 or 0
                layer.AnchorPoint = Vector2.new(x, y)
                layer.Position = UDim2.new(x, left and 18 or -18, y, bottom and -18 or 18)
                state.offset = (left and -1 or 1) * (geometry.ToastW + 18)
                if relayout then
                    relayout(false)
                end
            end
            setSide(reborn.NotifySide)

            relayout = function(animate)
                local side = state.left and 0 or 1
                local y, edge = 0, state.bottom and 1 or 0
                for _, item in ipairs(state.items) do
                    item.toast.AnchorPoint = Vector2.new(side, edge)
                    local h = item.toast.Size.Y.Offset
                    if animate then
                        tween(item.toast, 0.18, { Position = UDim2.new(side, 0, edge, y) })
                    else
                        killTween(item.toast, "Position")
                        item.toast.Position = UDim2.new(side, 0, edge, y)
                    end
                    y += (state.bottom and -1 or 1) * (h + 8)
                end
            end

            local function cancelExpiry(item)
                if not item.expiry then
                    return
                end
                local expiry = item.expiry
                item.expiry = nil
                task.cancel(expiry)
            end

            local function dismiss(item)
                if item.closed then
                    return
                end
                item.closed, item.Destroyed = true, true
                cancelExpiry(item)
                local index = table.find(state.items, item)
                if index then
                    table.remove(state.items, index)
                end
                if not item.toast.Parent or not layer.Parent then
                    return
                end
                local exit = tween(item.toast, 0.22, {
                    Position = UDim2.new(
                        item.toast.AnchorPoint.X,
                        state.offset,
                        item.toast.AnchorPoint.Y,
                        item.toast.Position.Y.Offset
                    ),
                })
                completed(exit, function()
                    if item.toast.Parent then
                        item.toast:Destroy()
                    end
                end)
                relayout(true)
            end

            local function notify(cfg)
                if not layer.Parent then
                    return
                end
                cfg = cfg or {}
                local iconSize = cfg.BigIcon and 22 or 16
                local inset = iconSize + 10
                local kind = toastTypes[cfg.Type] or toastTypes.info
                local toast = createInstance("Frame", {
                    Position = UDim2.new(0, state.offset, 0, 0),
                    Size = UDim2.fromOffset(84, iconSize + 22),
                    BackgroundColor3 = theme.Overlay,
                    BackgroundTransparency = 0,
                    BorderSizePixel = 0,
                    Parent = layer,
                })
                corner(toast, 8)
                padding(toast, 11, 12, 11, 12)

                local ic = icon(toast, cfg.Icon or kind.name, iconSize, cfg.IconColor or kind.color)
                    or icon(toast, kind.name, 16, kind.color)
                if ic then
                    ic.Position = UDim2.fromOffset(0, 1)
                end
                local copy = createInstance("Frame", {
                    Position = UDim2.fromOffset(inset, 0),
                    Size = UDim2.new(1, -inset, 0, 0),
                    BackgroundTransparency = 1,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    Parent = toast,
                })
                local lines = core.list(copy, 3)
                local title = createInstance("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    FontFace = fonts.Semibold,
                    TextSize = 13,
                    TextColor3 = cfg.TitleColor or theme.Text,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Text = tostring(cfg.Title or "Notification"),
                    TextWrapped = true,
                    LayoutOrder = 1,
                    Parent = copy,
                })
                local desc = createInstance("TextLabel", {
                    LayoutOrder = 2,
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    FontFace = fonts.Regular,
                    TextSize = 12,
                    TextColor3 = cfg.DescriptionColor or theme.TextMuted,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Top,
                    TextWrapped = true,
                    Text = tostring(cfg.Description or ""),
                    Parent = copy,
                })
                desc.Visible = desc.Text ~= ""

                local hit = createInstance("TextButton", {
                    Position = UDim2.new(0, -12, 0, -11),
                    Size = UDim2.new(1, 24, 1, 22),
                    BackgroundTransparency = 1,
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = 10,
                    Parent = toast,
                })
                local item = { toast = toast, closed = false, Destroyed = false }
                local generation, preferred = 0, 84
                local function fit()
                    if item.closed or not toast.Parent then
                        return
                    end
                    local scale = math.max(0.01, getScale and getScale() or 1)
                    local available = math.max(72, gui.AbsoluteSize.X / scale - 36)
                    local height = math.max(iconSize, math.ceil(lines.AbsoluteContentSize.Y / scale))
                    local size = UDim2.fromOffset(math.min(preferred, geometry.ToastW, available), height + 22)
                    if toast.Size == size then
                        return
                    end
                    toast.Size = size
                    relayout(true)
                end
                lines:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)
                local resized = layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
                toast.Destroying:Once(function()
                    resized:Disconnect()
                end)
                function item:Destroy()
                    dismiss(self)
                end
                function item:Resize()
                    if self.closed then
                        return
                    end
                    generation += 1
                    local version = generation
                    local width = measureText(title.Text, title.TextSize, title.FontFace)
                    if desc.Visible then
                        width = math.max(width, measureText(desc.Text, desc.TextSize, desc.FontFace))
                    end
                    if self.closed or version ~= generation then
                        return
                    end
                    preferred = math.ceil(width) + inset + 28
                    fit()
                end
                function item:ChangeTitle(value)
                    if self.closed then
                        return
                    end
                    title.Text = tostring(value)
                    self:Resize()
                end
                function item:ChangeDescription(value)
                    if self.closed then
                        return
                    end
                    desc.Text = tostring(value or "")
                    desc.Visible = desc.Text ~= ""
                    self:Resize()
                end
                local bar
                function item:ChangeStep(step, total)
                    if self.closed then
                        return
                    end
                    if not bar then
                        bar = createInstance("Frame", {
                            Position = UDim2.new(0, 0, 1, 6),
                            BorderSizePixel = 0,
                            BackgroundColor3 = theme.Accent,
                            Parent = toast,
                        })
                    end
                    local ratio = math.clamp(step / math.max(1, total or cfg.Steps or 1), 0, 1)
                    tween(bar, 0.12, { Size = UDim2.new(ratio, 0, 0, 2) })
                end
                if cfg.Steps then
                    item:ChangeStep(0)
                end
                if cfg.SoundId then
                    local sound = createInstance("Sound", {
                        SoundId = tonumber(cfg.SoundId) and "rbxassetid://" .. cfg.SoundId or cfg.SoundId,
                        Volume = math.clamp(cfg.Volume or 0.5, 0, 1),
                        Parent = toast,
                    })
                    sound:Play()
                end
                hit.Activated:Connect(function()
                    if cfg.Callback then
                        task.spawn(cfg.Callback, item)
                    end
                    dismiss(item)
                end)
                item:Resize()
                if not layer.Parent or not toast.Parent then
                    return
                end
                table.insert(state.items, item)
                while #state.items > 5 do
                    dismiss(state.items[1])
                end
                relayout(false)
                local targetY = toast.Position.Y.Offset
                local side, edge = toast.AnchorPoint.X, toast.AnchorPoint.Y
                toast.Position = UDim2.new(side, state.offset, edge, targetY)
                tween(toast, 0.24, { Position = UDim2.new(side, 0, edge, targetY) }, Enum.EasingStyle.Quint)
                local dur = cfg.Persist and 0 or tonumber(cfg.Duration or cfg.Time) or 3.6
                if dur > 0 and dur < 3600 then
                    item.expiry = task.delay(dur, function()
                        item.expiry = nil
                        dismiss(item)
                    end)
                end
                return item
            end

            layer.Destroying:Connect(function()
                for _, item in ipairs(state.items) do
                    item.closed, item.Destroyed = true, true
                    cancelExpiry(item)
                end
                table.clear(state.items)
            end)

            return { Layer = layer, Notify = notify, SetSide = setSide, Relayout = relayout }
        end

        local function normNotify(a, b)
            if type(a) == "string" then
                local t = { Title = a }
                if type(b) == "string" then
                    t.Description = b
                end
                if type(b) == "number" then
                    t.Duration = b
                end
                return t
            end
            return a or {}
        end

        function reborn:Notify(a, b)
            local cfg = normNotify(a, b)
            if not self.NotificationsEnabled then
                return
            end
            if #self._windows > 0 then
                local w = self._windows[#self._windows]
                return w:Notify(cfg)
            end
            if not self._toastGui or not self._toastGui.Parent then
                local tparent, viaHidden = resolveParent(nil)
                self._toastGui = createInstance("ScreenGui", {
                    Name = randomName(),
                    ResetOnSpawn = false,
                    IgnoreGuiInset = true,
                    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
                    DisplayOrder = math.random(900001, 999999),
                })
                if not viaHidden then
                    protectGui(self._toastGui)
                end
                self._toastGui.Parent = tparent
                self._toastLayer = buildToastLayer(self._toastGui, defaultTheme)
            end
            return self._toastLayer.Notify(cfg)
        end

        return { Build = buildToastLayer, Normalize = normNotify }
    end
end)()
local attachConfig = (function()
    return function(reborn, core, owner, state, config, context, modules)
        local HttpService, profileStore = core.HttpService, modules.ProfileStore
        local settings = type(config.Config) == "table" and config.Config or {}
        local title = tostring(settings.Id or config.Id or config.Title or "Reborn"):gsub("[^%w_%-]", "-")
        if title == "" then
            title = "Reborn"
        end
        title = title:sub(1, 96)
        local folder, subfolder = settings.Folder or "reborn", settings.SubFolder or title
        local profile, metadata, themes
        local ignored, order = {}, {}
        local active, pending, restoring = nil, nil, false
        local manager = { AutoSave = settings.AutoSave == true, IncludeTheme = settings.IncludeTheme ~= false }
        owner.Config = manager
        state.controls = state.controls or {}
        state.toggles = state.toggles or {}
        owner.Toggles, owner.Controls = state.toggles, state.controls
        function owner:GetControl(flag)
            return self.Controls[flag]
        end

        local function location(root, sub)
            local parts = {}
            for part in tostring(root):gmatch("[^/\\]+") do
                if not profileStore.Name(part) then
                    error("Invalid profile folder", 0)
                end
                table.insert(parts, part)
            end
            if #parts == 0 then
                error("Missing profile folder", 0)
            end
            if sub and sub ~= "" then
                if not profileStore.Name(sub) then
                    error("Invalid profile subfolder", 0)
                end
                table.insert(parts, sub)
            end
            local dir = table.concat(parts, "/")
            local function open(path)
                return profileStore.Open(reborn._configs, path, modules.Media.Runtime)
            end
            profile, metadata, themes = open(dir), open(dir .. "/settings"), open(dir .. "/themes")
            folder, subfolder = root, sub
            manager.Directory, manager.Persistent = dir, profile.Persistent
            active, pending = nil, nil
        end
        location(folder, subfolder)

        function manager:SetFolder(value)
            location(value, subfolder)
        end
        function manager:SetSubFolder(value)
            location(folder, value)
        end
        function manager:SetIgnoreIndexes(flags)
            table.clear(ignored)
            for key, value in pairs(flags or {}) do
                if type(key) == "number" then
                    ignored[value] = true
                else
                    ignored[key] = value
                end
            end
        end
        function manager:SetLoadingOrder(flags, sequence)
            table.clear(order)
            if flags == false then
                return
            end
            if flags == true then
                flags = sequence
            end
            for i, flag in ipairs(flags or {}) do
                order[flag] = i
            end
        end
        function manager:IgnoreThemeSettings()
            self.IncludeTheme = false
        end
        function manager:Current()
            return active
        end
        manager:SetIgnoreIndexes(settings.Ignore)
        manager:SetLoadingOrder(settings.Order)

        local function finite(value)
            return type(value) == "number" and math.abs(value) < math.huge
        end
        local function scalar(value)
            return type(value) == "string" or type(value) == "boolean" or finite(value)
        end
        local function array(values)
            if type(values) ~= "table" then
                return nil
            end
            local result = {}
            for i, value in ipairs(values) do
                if not scalar(value) then
                    return nil
                end
                result[i] = value
            end
            return result
        end

        local function snapshot(entry)
            local el, kind = entry.el, entry.kind
            if el.GetConfigValue then
                return el:GetConfigValue()
            end
            if kind == "Keybind" then
                return el.Name
            end
            if kind == "ColorPicker" then
                return el.Hex
            end
            if kind == "Input" then
                return el.Text
            end
            if kind == "Image" then
                return el.Source
            end
            if kind == "Dropdown" and entry.cfg.Multi then
                return array(el.Value)
            end
            if scalar(el.Value) then
                return el.Value
            end
            return nil
        end

        local function restore(entry, value, fire)
            local el, kind = entry.el, entry.kind
            if el.SetConfigValue then
                el:SetConfigValue(value, fire)
                return
            end
            if kind == "Image" then
                if type(value) == "string" or finite(value) then
                    el:SetImage(value)
                end
                return
            end
            if kind == "Dropdown" and entry.cfg.Multi then
                value = array(value)
            elseif kind == "Slider" or kind == "ProgressBar" then
                value = core.finiteNumber(value)
            elseif kind == "Toggle" or kind == "Checkbox" then
                if type(value) ~= "boolean" then
                    return
                end
            elseif kind == "Dropdown" then
                if not scalar(value) then
                    return
                end
            elseif type(value) ~= "string" then
                return
            end
            if value ~= nil and el.Set then
                el:Set(value, fire)
            end
        end

        local function flagOf(entry)
            local flag = entry.el.Flag
            if entry.destroyed or entry.cfg.IgnoreConfig or type(flag) ~= "string" or flag == "" or ignored[flag] then
                return nil
            end
            return flag
        end

        function owner:GetConfig()
            local values = {}
            for _, entry in ipairs(state.elements) do
                local flag = flagOf(entry)
                if flag then
                    values[flag] = snapshot(entry)
                end
            end
            return values
        end

        function owner:SetConfig(values, fire)
            if state.destroyed or restoring or type(values) ~= "table" then
                return false
            end
            local queue = {}
            for index, entry in ipairs(state.elements) do
                local flag = flagOf(entry)
                if flag and values[flag] ~= nil then
                    table.insert(queue, { entry = entry, flag = flag, index = index, rank = order[flag] or math.huge })
                end
            end
            table.sort(queue, function(a, b)
                if a.rank == b.rank then
                    return a.index < b.index
                end
                return a.rank < b.rank
            end)
            restoring, pending = true, nil
            for _, item in ipairs(queue) do
                if item.entry.destroyed then
                    continue
                end
                local ok, why = pcall(restore, item.entry, values[item.flag], fire == true)
                if not ok then
                    restoring = false
                    return false, item.flag .. " - " .. tostring(why)
                end
            end
            restoring = false
            return true
        end

        local function encode()
            local record = { Version = 1, Values = owner:GetConfig() }
            if manager.IncludeTheme then
                record.Theme = owner.Theme.Preset or core.colorToHex(owner.Theme.Root)
                if owner.ThemeManager then
                    record.Palette = HttpService:JSONDecode(owner.ThemeManager:Export())
                end
            end
            return HttpService:JSONEncode(record)
        end

        function manager:SaveJSON()
            local ok, json = pcall(encode)
            if not ok then
                return nil, json
            end
            return json
        end

        function manager:LoadJSON(json, fire)
            local ok, decoded = pcall(HttpService.JSONDecode, HttpService, json)
            if not ok or type(decoded) ~= "table" then
                return nil, "Invalid profile JSON"
            end
            local values = decoded
            if type(decoded.Values) == "table" and decoded.Version ~= nil then
                if decoded.Version ~= 1 then
                    return nil, "Unsupported profile version"
                end
                values = decoded.Values
                if self.IncludeTheme then
                    if type(decoded.Palette) == "table" and owner.ThemeManager then
                        local applied, why = owner.ThemeManager:Import(HttpService:JSONEncode(decoded.Palette))
                        if not applied then
                            return nil, why
                        end
                    elseif type(decoded.Theme) == "string" then
                        owner:SetTheme(decoded.Theme)
                    end
                end
            end
            local applied, why = owner:SetConfig(values, fire)
            if not applied then
                return nil, why or "Could not apply profile"
            end
            return values
        end

        function manager:Save(name)
            if state.destroyed then
                return false, "Window closed"
            end
            name = name or active or "default"
            local json, why = self:SaveJSON()
            if not json then
                return false, why
            end
            local ok, result = pcall(profile.Write, profile, name, json)
            if ok then
                active, pending = profileStore.Name(name), nil
            end
            return ok, result
        end

        function manager:Load(name, fire)
            name = name or active or "default"
            local ok, json = pcall(profile.Read, profile, name)
            if not ok then
                return nil, json
            end
            if not json then
                return nil, "Profile not found"
            end
            local values, why = self:LoadJSON(json, fire)
            if values then
                active = profileStore.Name(name)
            end
            return values, why
        end

        function manager:RefreshConfigList()
            local ok, names = pcall(profile.List, profile)
            if ok then
                return names
            end
            return {}, names
        end

        function manager:GetAutoloadConfig()
            local ok, value = pcall(metadata.Read, metadata, "autoload")
            if not ok or not value then
                return nil
            end
            local parsed, name = pcall(HttpService.JSONDecode, HttpService, value)
            if parsed and type(name) == "string" then
                return profileStore.Name(name)
            end
            return nil
        end
        function manager:SaveAutoloadConfig(name)
            local found, data = pcall(profile.Read, profile, name)
            if not found or not data then
                return false, "Choose an existing profile"
            end
            return pcall(metadata.Write, metadata, "autoload", HttpService:JSONEncode(profileStore.Name(name)))
        end
        function manager:DeleteAutoLoadConfig()
            local ok, result = pcall(metadata.Delete, metadata, "autoload")
            if not ok then
                return false, result
            end
            return result
        end
        function manager:LoadAutoloadConfig(fire)
            local name = self:GetAutoloadConfig()
            if not name then
                return nil, "No startup profile"
            end
            return self:Load(name, fire ~= false)
        end

        function manager:Delete(name)
            name = name or active or "default"
            local ok, result = pcall(profile.Delete, profile, name)
            if not ok then
                return false, result
            end
            if not result then
                return false, "Profile not found"
            end
            if active == name then
                active, pending = nil, nil
            end
            if self:GetAutoloadConfig() == name then
                self:DeleteAutoLoadConfig()
            end
            return true
        end

        function manager:SetAutoSave(enabled)
            self.AutoSave = enabled == true
            pending = nil
        end

        state.profileChanged = function(entry)
            if not manager.AutoSave or restoring or not active then
                return
            end
            if entry and not flagOf(entry) then
                return
            end
            local ticket = {}
            pending = ticket
            task.delay(0.4, function()
                if pending ~= ticket or state.destroyed then
                    return
                end
                pending = nil
                local ok, why = manager:Save(active)
                if not ok then
                    warn(why)
                end
            end)
        end

        owner.Theme:Watch(context.backgroundHost, function()
            if manager.IncludeTheme then
                state.profileChanged()
            end
        end)

        state.flushConfig = function()
            if pending and active then
                manager:Save(active)
            end
            pending = nil
        end

        function manager:BuildConfigSection(target)
            target = target or owner
            local group = target.Section and target:Section("Profiles") or target
            return modules.ProfilePanel(group, self, modules.Media.Runtime)
        end

        function owner:SaveConfig(name)
            return manager:Save(name)
        end
        function owner:LoadConfig(name, fire)
            return manager:Load(name, fire)
        end
        function owner:DeleteConfig(name)
            return manager:Delete(name)
        end
        function owner:ListConfigs()
            return manager:RefreshConfigList()
        end
        function owner:ExportConfig()
            return manager:SaveJSON()
        end
        function owner:ImportConfig(json, fire)
            return manager:LoadJSON(json, fire)
        end
        function owner:LoadAutoloadConfig(fire)
            return manager:LoadAutoloadConfig(fire)
        end
        function owner:ConfigSection(target)
            return manager:BuildConfigSection(target)
        end
        function manager:ThemeStore()
            return themes
        end
        function manager:SetDefaultTheme(name)
            if not name then
                return pcall(metadata.Delete, metadata, "default-theme")
            end
            return pcall(metadata.Write, metadata, "default-theme", HttpService:JSONEncode(name))
        end
        function manager:GetDefaultTheme()
            local ok, json = pcall(metadata.Read, metadata, "default-theme")
            if not ok or not json then
                return nil
            end
            local valid, value = pcall(HttpService.JSONDecode, HttpService, json)
            if valid and type(value) == "string" then
                return profileStore.Name(value)
            end
            return nil
        end
        local editor = modules.ThemeManager(owner, context, context.themeModule, HttpService)
        if settings.LoadDefaultTheme ~= false then
            editor:LoadDefault()
        end
        if settings.Autoload then
            local startup = manager:GetAutoloadConfig()
            if startup then
                state.scheduleLoad = function()
                    local marker = {}
                    state.loadMarker = marker
                    task.delay(0.15, function()
                        if state.destroyed or active or state.loadMarker ~= marker then
                            return
                        end
                        state.scheduleLoad = nil
                        manager:Load(startup, true)
                    end)
                end
                state.scheduleLoad()
            end
        end
    end
end)()
local createNavigation = (function()
    return function(context, tabsHolder, content, popovers)
        local fonts = context.F
        local geometry = context.GEO
        local createInstance = context.New
        local corner = context.corner
        local padding = context.padding
        local list = context.list
        local measureText = context.measureText
        local theme = context.theme
        local state = context.state
        local icon = context.icon
        local tween = context.tween
        local killTween = context.killTween
        local completed = context.completed

        local closeAllPops = popovers.CloseAll

        local function newSection(tab, name, badge, host)
            local options = type(name) == "table" and name or {}
            if type(name) == "table" then
                name, badge = options.Name or options.Title or options.Text, options.Badge
            end
            local parent = host and host.Rows or tab.Page
            if not host and tab.Columns then
                parent = tab.Columns[tab._nextCol]
                tab._nextCol = tab._nextCol == 1 and 2 or 1
            end

            local sec = createInstance("Frame", {
                LayoutOrder = #state.sections + 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = parent,
            })

            local sectionLayout = list(sec, geometry.SectionHeadGap)

            local head = createInstance("TextButton", {
                LayoutOrder = 1,
                Size = UDim2.new(1, 0, 0, geometry.SectionHeadH),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                AutoButtonColor = false,
                Text = "",
                Parent = sec,
            })
            local titleText = tostring(name or "")
            local title = createInstance("TextLabel", {
                Position = UDim2.fromOffset(2, 0),
                Size = UDim2.new(1, -28, 1, 0),
                BackgroundTransparency = 1,
                FontFace = fonts.Semibold,
                TextSize = 13,
                TextColor3 = theme:Slot("TextMuted"),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = titleText,
                Parent = head,
            })
            local headingName = options.Icon or options.IconName
            local headingIcon = headingName and icon(head, headingName, 16, theme.TextMuted)
            local updateBadge
            local headerRight = 30
            if badge then
                local btext = tostring(badge)
                local badgeW = math.ceil(measureText(btext, 10, fonts.Bold)) + 10
                local bd = createInstance("TextLabel", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Size = UDim2.fromOffset(0, 16),
                    BackgroundColor3 = theme:Slot("Overlay"),
                    BorderSizePixel = 0,
                    FontFace = fonts.Bold,
                    TextSize = 10,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = btext,
                    Parent = head,
                })
                corner(bd, 4)
                theme:Bind(bd, "TextColor3", "AccentText")
                padding(bd, 0, 5, 0, 5)
                updateBadge = function()
                    local left = title.Position.X.Offset
                    local width = math.max(0, head.AbsoluteSize.X / (state.scale or 1) - left - headerRight)
                    local badgeWidth = math.min(badgeW, math.floor(width * 0.4))
                    local gap = badgeWidth >= 16 and 8 or 0
                    bd.Visible = gap > 0
                    local available = math.max(0, width - (gap > 0 and badgeWidth + gap or 0))
                    local titleWidth = math.min(math.ceil(title.TextBounds.X / (state.scale or 1)), available)
                    title.Size = UDim2.new(0, available, 1, 0)
                    bd.Size = UDim2.fromOffset(badgeWidth, 16)
                    bd.Position = UDim2.new(0, left + titleWidth + gap, 0.5, 0)
                end
                head:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateBadge)
                title:GetPropertyChangedSignal("TextBounds"):Connect(updateBadge)
            end

            local sectionInset = 8
            local body = createInstance("Frame", {
                LayoutOrder = 2,
                Size = UDim2.new(1, 0, 0, 0),
                BackgroundColor3 = theme:Slot("SectionSurface"),
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = sec,
            })
            corner(body, geometry.RowRadius + 2)
            local clip = createInstance("ScrollingFrame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 0,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                CanvasSize = UDim2.new(),
                Position = UDim2.fromOffset(0, 5),
                Size = UDim2.new(1, -3, 1, -10),
                ClipsDescendants = true,
                ScrollingEnabled = false,
                Parent = body,
            })
            local rows = createInstance("Frame", {
                Position = UDim2.fromOffset(sectionInset, sectionInset - 5),
                Size = UDim2.new(1, 3 - sectionInset * 2, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = clip,
            })
            local rowLayout = list(rows, geometry.RowGap)

            local chevron = icon(head, "chevron-up", 14, theme.TextMuted)
            local chevronFallback
            if chevron then
                chevron.Position = UDim2.new(1, -18, 0.5, -7)
            else
                chevronFallback = createInstance("TextLabel", {
                    Position = UDim2.new(1, -22, 0, 0),
                    Size = UDim2.new(0, 20, 1, 0),
                    BackgroundTransparency = 1,
                    FontFace = fonts.Semibold,
                    TextSize = 15,
                    TextColor3 = theme:Slot("TextMuted"),
                    Text = "⌃",
                    Parent = head,
                })
            end

            local section = { Frame = sec, Rows = rows, Body = body, Header = head, _tab = tab, Collapsed = false }
            section._parent = host
            function section:_layoutHeader(floating)
                local inset = floating and 0 or 2
                local size = floating and 20 or 16
                local arrow = floating and 22 or 16
                local button = self.PopOutButton
                local hasButton = button and self.PopOutButtonVisible and self.PopOutEnabled
                local buttonSize = floating and 24 or 20
                local buttonSpace = hasButton and buttonSize + 6 or 0
                local hasChevron = not options.DisableCollapsing
                headerRight = buttonSpace + (hasChevron and arrow + 8 or 4)
                head.Size = UDim2.new(1, 0, 0, floating and 26 or geometry.SectionHeadH)
                if headingIcon then
                    headingIcon.Size = UDim2.fromOffset(size, size)
                    headingIcon.AnchorPoint = Vector2.new(0, 0.5)
                    headingIcon.Position = UDim2.new(0, inset, 0.5, 0)
                    inset += size + (floating and 9 or 6)
                end
                title.Position = UDim2.fromOffset(inset, 0)
                title.Size = UDim2.new(1, -inset - headerRight, 1, 0)
                title.TextSize = floating and 16 or 13
                local indicator = chevron or chevronFallback
                indicator.Visible = hasChevron
                indicator.AnchorPoint = Vector2.new(1, 0.5)
                indicator.Size = UDim2.fromOffset(arrow, arrow)
                indicator.Position = UDim2.new(1, -buttonSpace, 0.5, 0)
                if button then
                    button.Visible = hasButton == true
                    button.AnchorPoint = Vector2.new(1, 0.5)
                    button.Position = UDim2.fromScale(1, 0.5)
                    button.Size = UDim2.fromOffset(buttonSize, buttonSize)
                end
                if chevronFallback then
                    chevronFallback.TextSize = arrow
                end
                if updateBadge then
                    updateBadge()
                end
            end
            section:_layoutHeader(false)
            table.insert(state.sections, section)

            local sectionAnimating = false
            local function setResizing(value)
                if sectionAnimating == value then
                    return
                end
                sectionAnimating = value
                if value then
                    clip.ScrollBarThickness = 0
                    if section.PoppedOut then
                        section._resizingParent = sec.Parent
                        sec.Parent:SetAttribute("Resizing", true)
                    else
                        tab._resizing = (tab._resizing or 0) + 1
                        tab._scroller.ScrollBarThickness = 0
                    end
                elseif section._resizingParent then
                    local holder = section._resizingParent
                    section._resizingParent = nil
                    if holder.Parent then
                        holder:SetAttribute("Resizing", nil)
                    end
                else
                    tab._resizing = math.max(0, (tab._resizing or 1) - 1)
                    tab._refreshScroll()
                end
            end

            local function contentHeight()
                local scale = math.max(0.01, state.scale or 1)
                local rowsHeight = math.ceil(rowLayout.AbsoluteContentSize.Y / scale)
                local height = rowsHeight > 0 and rowsHeight + sectionInset * 2 or 0
                local limit = section.MaxHeight or math.huge
                clip.ScrollingEnabled = height > limit
                clip.ScrollBarThickness = clip.ScrollingEnabled and not sectionAnimating and 3 or 0
                clip.CanvasSize = UDim2.fromOffset(0, clip.ScrollingEnabled and math.max(0, height - 10) or 0)
                if not clip.ScrollingEnabled then
                    clip.CanvasPosition = Vector2.zero
                end
                return math.min(height, limit)
            end

            local sectionAnimationGeneration = 0
            local sectionTarget

            local function resizeBody(animate)
                if not body.Parent then
                    return
                end
                animate = animate and state.motion ~= false and (not state.animations or state.animations.Groupbox ~= false)
                local height = section.Collapsed and 0 or contentHeight()
                local target = UDim2.new(1, 0, 0, height)
                local gap = UDim.new(0, section.Collapsed and 0 or geometry.SectionHeadGap)
                if animate and sectionAnimating and sectionTarget == target then
                    return
                end
                setResizing(animate)
                sectionTarget = target
                body.Visible = true
                if animate then
                    sectionAnimationGeneration = sectionAnimationGeneration + 1
                    local generation = sectionAnimationGeneration
                    local animation = tween(body, 0.28, { Size = target }, Enum.EasingStyle.Quint)
                    tween(sectionLayout, 0.28, { Padding = gap }, Enum.EasingStyle.Quint)
                    completed(animation, function()
                        if generation ~= sectionAnimationGeneration or not body.Parent then
                            return
                        end
                        setResizing(false)
                        local finalHeight = section.Collapsed and 0 or contentHeight()
                        if finalHeight ~= height then
                            resizeBody(true)
                        end
                    end)
                else
                    sectionAnimationGeneration = sectionAnimationGeneration + 1
                    killTween(body, "Size")
                    killTween(sectionLayout, "Padding")
                    body.Size = target
                    sectionLayout.Padding = gap
                end
            end

            function section:SetCollapsed(value, immediate)
                if state.motion == false or state.animations and state.animations.Groupbox == false then
                    immediate = true
                end
                local collapsed = value == true
                if self.Collapsed == collapsed then
                    return
                end
                self.Collapsed = collapsed
                closeAllPops()
                context.input.Cancel()
                if not collapsed then
                    body.Visible = true
                end
                rows.Interactable = not collapsed
                if chevron then
                    if immediate then
                        killTween(chevron, "Rotation")
                        chevron.Rotation = collapsed and 180 or 0
                    else
                        tween(chevron, 0.22, { Rotation = collapsed and 180 or 0 }, Enum.EasingStyle.Quart)
                    end
                elseif chevronFallback then
                    chevronFallback.Text = collapsed and "⌄" or "⌃"
                end
                resizeBody(not immediate)
            end

            function section:ToggleCollapsed()
                self:SetCollapsed(not self.Collapsed)
            end

            function section:Collapse()
                self:SetCollapsed(true)
            end

            function section:Expand()
                self:SetCollapsed(false)
            end

            function section:IsCollapsed()
                return self.Collapsed
            end

            head.Activated:Connect(function()
                if section._dragged or options.DisableCollapsing then
                    return
                end
                if section._popOutInput or section._popOutPressedAt and os.clock() - section._popOutPressedAt < 0.2 then
                    return
                end
                section:ToggleCollapsed()
            end)
            head.MouseEnter:Connect(function()
                if chevron then
                    tween(chevron, 0.12, { ImageColor3 = theme.Text })
                elseif chevronFallback then
                    chevronFallback.TextColor3 = theme.Text
                end
            end)
            head.MouseLeave:Connect(function()
                if chevron then
                    tween(chevron, 0.12, { ImageColor3 = theme.TextMuted })
                elseif chevronFallback then
                    chevronFallback.TextColor3 = theme.TextMuted
                end
            end)
            rowLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                if not section.Collapsed then
                    resizeBody(sectionAnimating)
                end
            end)
            task.defer(function()
                if body.Parent and not section.Collapsed and not sectionAnimating then
                    resizeBody(false)
                end
            end)

            context.install(section)
            section.Title = title
            function section:Resize(instant)
                resizeBody(instant == false)
            end
            function section:SetText(value)
                title.Text = tostring(value)
                self:RefreshPopOutPlaceholder()
            end
            function section:SetVisible(value)
                self.Hidden = not value
                sec.Visible = not self.Hidden
                self:RefreshPopOutPlaceholder()
            end
            function section:SetOrder(value)
                sec.LayoutOrder = value
                self:RefreshPopOutPlaceholder()
            end
            function section:Destroy()
                sec:Destroy()
            end
            sec.Destroying:Once(function()
                setResizing(false)
                local index = table.find(state.sections, section)
                if index then
                    table.remove(state.sections, index)
                end
            end)
            function section:SetMaxHeight(height)
                self.MaxHeight = height
                resizeBody(false)
            end
            context.decorateSection(section, options)
            return section
        end

        function context.decorateSubTab(sub, tab)
            function sub:AddGroupbox(value, side)
                local info = type(value) == "table" and value or { Name = value }
                local target = self
                side = side or info.Side
                if side then
                    if not self.Sides then
                        local holder = self:DependencyBox()
                        local layout = holder.Frame:FindFirstChildOfClass("UIListLayout")
                        layout.FillDirection = Enum.FillDirection.Horizontal
                        layout.Padding = UDim.new(0, geometry.GridGap)
                        self.Sides = { holder:DependencyBox(), holder:DependencyBox() }
                        for _, column in ipairs(self.Sides) do
                            column.Frame.Size = UDim2.new(0.5, -geometry.GridGap / 2, 0, 0)
                        end
                    end
                    target = self.Sides[(side == 2 or side == "Right") and 2 or 1]
                end
                return newSection(tab, info, nil, target)
            end
            sub.Section = sub.AddGroupbox
            function sub:AddLeftGroupbox(name)
                return self:AddGroupbox(name, 1)
            end
            function sub:AddRightGroupbox(name)
                return self:AddGroupbox(name, 2)
            end
        end

        local tabGeneration = 0
        local function switchTab(tab)
            local previous = state.activeTab
            if
                tab.Destroyed
                or not tab.Button.Visible
                or tab == previous
                or state.closed
                or state.min
                or state.destroyed
            then
                return
            end

            context.input.Cancel()
            closeAllPops()
            if state.listening then
                state.listening._cancel()
            end
            tabGeneration = tabGeneration + 1
            local generation = tabGeneration
            local incoming = tab._scroller
            local outgoing = previous and previous._scroller
            local direction = previous and (tab._index > previous._index and 1 or -1) or 1
            local side = state.direction
            local vertical = side == "top" or side == "bottom"
            if side == "left" or side == "top" then
                direction = -1
            elseif side == "right" or side == "bottom" then
                direction = 1
            end
            local span = vertical and content.AbsoluteSize.Y or content.AbsoluteSize.X
            local offset = state.swipe
            if offset and offset > 1 then
                offset = offset * (state.scale or 1) / math.max(1, span)
            end
            direction *= math.min(1, offset or 1)
            local shift = UDim2.fromScale(vertical and 0 or direction, vertical and direction or 0)
            local reversing = outgoing and incoming.Visible

            for _, other in ipairs(state.tabs) do
                local scroller = other._scroller
                killTween(scroller, "Position")
                scroller.Interactable = false
                scroller.ScrollingEnabled = false
                if other ~= previous and other ~= tab then
                    scroller.Visible = false
                    other.Page.Visible = false
                    scroller.Position = UDim2.new(0, 0, 0, 0)
                end
            end

            state.activeTab = tab
            if previous then
                previous._setActive(false)
            end
            tab._setActive(true)
            if state.onTabSelected then
                state.onTabSelected(tab)
            end

            if not outgoing or state.motion == false or state.animations and state.animations.TabSwitch == false then
                if outgoing then
                    outgoing.Visible = false
                    previous.Page.Visible = false
                end
                tab.Page.Visible = true
                incoming.Position = UDim2.new(0, 0, 0, 0)
                incoming.Visible = true
                incoming.Interactable = true
                incoming.ScrollingEnabled = true
                return
            end

            if not reversing then
                incoming.Position = outgoing.Position + shift
                incoming.CanvasPosition = Vector2.new(0, 0)
            end

            tab.Page.Visible = true
            incoming.Visible = true
            outgoing.Visible = true

            local duration = state.tabTime
                or math.clamp(
                    0.28 * math.max(math.abs(incoming.Position.X.Scale), math.abs(incoming.Position.Y.Scale)),
                    0.12,
                    0.28
                )
            tween(outgoing, duration, { Position = UDim2.new() - shift }, Enum.EasingStyle.Quart)
            local arrival = tween(incoming, duration, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Quart)
            completed(arrival, function()
                if generation ~= tabGeneration or state.destroyed or not incoming.Parent then
                    return
                end
                outgoing.Visible = false
                previous.Page.Visible = false
                outgoing.Position = UDim2.new(0, 0, 0, 0)
                incoming.Interactable = true
                incoming.ScrollingEnabled = true
            end)
        end

        local function addTab(name, iconName)
            local btn = createInstance("TextButton", {
                LayoutOrder = #state.tabs + 1,
                Size = UDim2.new(1, 0, 0, geometry.TabH),
                BackgroundTransparency = 1,
                BackgroundColor3 = theme:Slot("Text"),
                Text = tostring(name or "Tab"),
                FontFace = fonts.Medium,
                TextSize = 14,
                TextColor3 = theme.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                AutoButtonColor = false,
                BorderSizePixel = 0,
                Parent = tabsHolder,
            })
            corner(btn, 6)
            local ic = iconName and icon(btn, iconName, 16, theme.TextMuted)
            if ic then
                ic.ZIndex = 2
            end
            local inset = padding(btn, 0, 12, 0, ic and 38 or 12)
            local function layoutTab(compact)
                local text = tostring(name or "Tab")
                if compact then
                    local stop = utf8.offset(text, 2)
                    text = ic and "" or text:sub(1, stop and stop - 1 or -1)
                end
                btn.Text = text
                btn.TextXAlignment = compact and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
                inset.PaddingLeft = UDim.new(0, compact and 0 or ic and 38 or 12)
                inset.PaddingRight = UDim.new(0, compact and 0 or 12)
                if ic then
                    ic.AnchorPoint = Vector2.new(0.5, 0.5)
                    ic.Position = compact and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, -18, 0.5, 0)
                    local size = compact and 18 or 16
                    ic.Size = UDim2.fromOffset(size, size)
                end
            end
            layoutTab(false)

            local scroller = createInstance("ScrollingFrame", {
                Size = UDim2.new(1, -4, 1, -21),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                ScrollBarThickness = 0,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                CanvasSize = UDim2.new(0, 0, 0, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ScrollingEnabled = false,
                Interactable = false,
                Visible = false,
                Parent = content,
            })
            local page = createInstance("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Visible = false,
                Parent = scroller,
            })
            padding(
                page,
                geometry.ContentPadT,
                math.max(6, geometry.ContentPadS - 4),
                math.max(0, geometry.ContentPadB - 21),
                geometry.ContentPadS
            )
            local pageList = list(page, geometry.SectionGap)

            local tab = {
                Name = name,
                Button = btn,
                Icon = ic,
                _layoutTab = layoutTab,
                Page = page,
                _scroller = scroller,
                _index = #state.tabs + 1,
                Columns = nil,
                _nextCol = 1,
                _pageList = pageList,
            }

            function tab._refreshScroll()
                if not scroller.Parent then
                    return
                end
                local overflow = page.AbsoluteSize.Y > scroller.AbsoluteSize.Y + 1
                scroller.ScrollBarThickness = overflow and (tab._resizing or 0) == 0 and 4 or 0
            end
            page:GetPropertyChangedSignal("AbsoluteSize"):Connect(tab._refreshScroll)
            scroller:GetPropertyChangedSignal("AbsoluteSize"):Connect(tab._refreshScroll)
            local hovered = false
            local selected = false
            local function render()
                local foreground = (selected or (hovered and state.deviceMode ~= "mobile")) and theme.Text
                    or theme.TextMuted
                if state.deviceMode == "mobile" then
                    killTween(btn, "BackgroundTransparency")
                    killTween(btn, "BackgroundColor3")
                    btn.BackgroundTransparency = 1
                    tween(btn, 0.10, { TextColor3 = foreground })
                else
                    tween(btn, 0.12, {
                        BackgroundColor3 = theme.Text,
                        BackgroundTransparency = selected and (hovered and 0.87 or 0.90) or (hovered and 0.95 or 1),
                        TextColor3 = foreground,
                    })
                end
                if ic then
                    tween(ic, 0.12, { ImageColor3 = foreground })
                end
                btn.FontFace = selected and fonts.Semibold or fonts.Medium
            end
            local lastText, lastMuted = theme.Text, theme.TextMuted
            theme:Watch(btn, function()
                if lastText == theme.Text and lastMuted == theme.TextMuted then
                    return
                end
                lastText, lastMuted = theme.Text, theme.TextMuted
                render()
            end)
            local function setActive(active)
                selected = active
                render()
            end
            function tab:Hover(value)
                hovered = value == true
                render()
            end
            btn.MouseEnter:Connect(function()
                hovered = true
                render()
            end)
            btn.MouseLeave:Connect(function()
                hovered = false
                render()
            end)
            btn.Activated:Connect(function()
                if not state.mobileSuppressTabActivation and not state.mobileSegmentDragging then
                    switchTab(tab)
                end
            end)
            btn.InputBegan:Connect(function(input)
                if state.onMobileSegmentPress then
                    state.onMobileSegmentPress(tab, input)
                end
            end)
            tab._setActive = setActive

            function tab:Select()
                switchTab(tab)
            end

            local empty
            function tab._searchLayout(query, matches)
                if tab.IsKeyTab or tab.IsCustomTab then
                    return
                end
                local any = matches[page]
                if tab.Columns then
                    local left, right = tab.Columns[1], tab.Columns[2]
                    any = matches[left] or matches[right]
                    local center = query ~= "" and any and not (matches[left] and matches[right])
                    left.Position = center and UDim2.new(0.25, geometry.GridGap / 4, 0, 0) or UDim2.new()
                    right.Position = center and left.Position or UDim2.new(0.5, geometry.GridGap / 2, 0, 0)
                end
                if query ~= "" and not any and not empty then
                    empty = createInstance("TextLabel", {
                        Name = "NoResults",
                        Size = UDim2.new(1, 0, 0, 44),
                        BackgroundTransparency = 1,
                        Text = "No matches in this tab",
                        TextSize = 14,
                        FontFace = fonts.Medium,
                        TextColor3 = theme:Slot("TextMuted"),
                        Parent = page,
                    })
                end
                if empty then
                    empty.Visible = query ~= "" and not any
                end
            end
            function tab:SetColumns(n)
                if n ~= 2 then
                    return
                end
                if tab.Columns then
                    return
                end
                pageList:Destroy()
                tab.Columns = {}
                for i = 1, 2 do
                    local col = createInstance("Frame", {
                        Position = UDim2.new(0.5 * (i - 1), (i == 1) and 0 or geometry.GridGap / 2, 0, 0),
                        Size = UDim2.new(0.5, -(geometry.GridGap / 2), 0, 0),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        BackgroundTransparency = 1,
                        Parent = page,
                    })
                    list(col, geometry.SectionGap)
                    tab.Columns[i] = col
                end
                local nextColumn = 1
                for _, section in ipairs(state.sections) do
                    if section._tab == tab and not section._parent and not section.PoppedOut then
                        local frame = section.Frame
                        frame.Size = UDim2.new(1, 0, 0, 0)
                        frame.Position = UDim2.new(0, 0, 0, 0)
                        frame.Parent = tab.Columns[nextColumn]
                        nextColumn = nextColumn == 1 and 2 or 1
                    end
                end
                tab._nextCol = nextColumn
            end

            function tab:RefreshSides()
                for _, section in ipairs(state.sections) do
                    if section._tab == self and section.Frame.Parent then
                        section:Resize(true)
                    end
                end
                self._refreshScroll()
            end
            tab.Resize = tab.RefreshSides
            function tab:Section(name2, badge2)
                return newSection(tab, name2, badge2)
            end

            context.decorateTab(tab)
            table.insert(state.tabs, tab)
            popovers.TrackScroll(tab)
            if not state.activeTab then
                state.activeTab = tab
                page.Visible = true
                scroller.Visible = true
                scroller.Interactable = true
                scroller.ScrollingEnabled = true
                setActive(true)
            end
            return tab
        end

        return addTab
    end
end)()
local createPopovers = (function()
    return function(core, themeModule, state, gui, windowFrame, connect, viewportBounds)
        local geometry = themeModule.Geometry
        local killTween = core.killTween
        local open = state.openPops

        local function find(pop)
            for index, record in ipairs(open) do
                if record.pop == pop then
                    return record, index
                end
            end
            return nil
        end

        local function unregisterPop(pop)
            local _, index = find(pop)
            if index then
                table.remove(open, index)
            end
        end

        local function registerPop(row, pop, setOpen, popH, popW, alignRight)
            unregisterPop(pop)
            table.insert(open, {
                row = row,
                pop = pop,
                popH = popH,
                popW = popW,
                alignRight = alignRight == true,
                close = function()
                    setOpen(false)
                end,
            })
        end

        local function closePop(pop)
            local record = find(pop)
            if record then
                record.close()
            end
        end

        local function closeAll(except)
            for i = #open, 1, -1 do
                local record = open[i]
                if record.pop ~= except then
                    record.close()
                end
            end
        end

        local function contains(element, point)
            local position = element.AbsolutePosition
            local size = element.AbsoluteSize
            return point.X >= position.X - 1
                and point.X <= position.X + size.X + 1
                and point.Y >= position.Y - 1
                and point.Y <= position.Y + size.Y + 1
        end

        local function closeOutside(point)
            for i = #open, 1, -1 do
                local record = open[i]
                if not contains(record.row, point) and not contains(record.pop, point) then
                    record.close()
                end
            end
        end

        local function mountPop(row, pop, popH, popW, alignRight)
            local scale = state.rootScale or state.scale or 1
            local innerScale = math.max(0.01, state.contentScale or 1)
            local origin = gui.AbsolutePosition
            local rp = (row.AbsolutePosition - origin) / scale
            local rs = row.AbsoluteSize / scale
            local bounds = viewportBounds and viewportBounds() or gui.AbsoluteSize / scale
            local gap = 6 * innerScale
            local above = rp.Y - gap - 8
            local below = bounds.Y - 8 - rp.Y - rs.Y - gap
            local opensUp = below < popH * innerScale and above > below
            popW = math.min(popW, math.max(1, (bounds.X - 16) / innerScale))
            popH = math.min(popH, math.max(1, math.max(above, below) / innerScale))
            local drawnWidth, drawnHeight = popW * innerScale, popH * innerScale
            local inset = rs.X > geometry.RowH * innerScale and geometry.RowPad * innerScale or 0
            local x = alignRight and rp.X + rs.X - inset - drawnWidth or rp.X
            local y = opensUp and rp.Y - gap - drawnHeight or rp.Y + rs.Y + gap
            x = math.clamp(x, 8, math.max(8, bounds.X - drawnWidth - 8))
            y = math.clamp(y, 8, math.max(8, bounds.Y - drawnHeight - 8))
            pop.Parent = gui
            pop.ZIndex = 45
            pop.AnchorPoint = Vector2.new(0, 0)
            pop.Size = UDim2.fromOffset(popW, popH)
            local popupScale = pop:FindFirstChild("RebornPopupScale")
            if not popupScale then
                popupScale = Instance.new("UIScale")
                popupScale.Name = "RebornPopupScale"
                popupScale.Parent = pop
            end
            popupScale.Scale = innerScale
            return x, y, drawnHeight, opensUp
        end

        local function trackTabScroll(tab)
            local scroller = tab._scroller
            local lastCanvasY = scroller.CanvasPosition.Y
            connect(scroller:GetPropertyChangedSignal("CanvasPosition"), function()
                local cy = scroller.CanvasPosition.Y
                local d = cy - lastCanvasY
                lastCanvasY = cy
                if d == 0 or state.activeTab ~= tab then
                    return
                end
                if (state.scale and state.scale ~= 1) or (state.contentScale and state.contentScale ~= 1) then
                    closeAll()
                    return
                end
                local wp = windowFrame.AbsolutePosition - gui.AbsolutePosition
                local wb = wp.Y + windowFrame.AbsoluteSize.Y
                local topMin = wp.Y + geometry.Header + 8
                for i = #open, 1, -1 do
                    local p = open[i]
                    if not p.row:IsDescendantOf(scroller) then
                        continue
                    end
                    local pos = p.pop.Position
                    local ny = pos.Y.Offset - d
                    local pb = ny + (p.popH or 0)
                    if pb < topMin + 4 or ny > wb - 12 then
                        p.close()
                    else
                        killTween(p.pop, "Position")
                        p.pop.Position = UDim2.new(0, pos.X.Offset, 0, ny)
                    end
                end
            end)
        end

        return {
            Register = registerPop,
            Unregister = unregisterPop,
            Close = closePop,
            CloseAll = closeAll,
            CloseOutside = closeOutside,
            Contains = contains,
            Mount = mountPop,
            TrackScroll = trackTabScroll,
        }
    end
end)()
local createLifecycle = (function()
    return function(state, popovers, inputRouter)
        local entries = state.elements
        local searchRows = state.searchRows
        local byRow = {}
        local searchByRow = {}
        local connections = {}
        local query = ""
        local hideTip, tipHover

        local function remove(array, value)
            local index = table.find(array, value)
            if index then
                table.remove(array, index)
            end
        end

        local function disconnect(row)
            local scope = connections[row]
            if not scope then
                return
            end
            connections[row] = nil
            for _, connection in ipairs(scope) do
                connection:Disconnect()
            end
        end

        local function connect(row, signal, callback)
            local scope = connections[row]
            if not scope then
                scope = {}
                connections[row] = scope
                table.insert(
                    scope,
                    row.Destroying:Once(function()
                        task.defer(disconnect, row)
                    end)
                )
            end
            local connection = signal:Connect(callback)
            table.insert(scope, connection)
            return connection
        end

        local function isVisible(row)
            local entry = byRow[row]
            return not entry or (not entry.hidden and not entry.destroyed)
        end

        local function refreshSearch()
            if state.destroyed then
                return
            end
            local matches = {}
            local groups = {}

            local function matchSection(section)
                while section do
                    if section.Destroyed or section.Visible == false then
                        return
                    end
                    matches[section] = true
                    section = section._parent
                end
            end
            for _, record in ipairs(searchRows) do
                local frame = record.frame
                if frame.Parent then
                    local visible = isVisible(frame)
                    local owner = record.section and record.section._tab
                    local match = visible
                        and (query == "" or not owner or owner.IsKeyTab or record.text:find(query, 1, true) ~= nil)
                    if record.group then
                        local group = record.group
                        frame.Visible = visible
                        if groups[group] == nil then
                            groups[group] = group.Visible
                                    and not record.section._isRow
                                    and byRow[group]
                                    and byRow[group].kind ~= "Row"
                                or false
                        end
                        if match then
                            groups[group] = true
                        end
                        if match and isVisible(group) then
                            matchSection(record.section)
                        end
                    else
                        frame.Visible = match
                        if match and record.section then
                            matchSection(record.section)
                        end
                    end
                end
            end

            for group, matched in pairs(groups) do
                if group.Parent then
                    group.Visible = isVisible(group) and (query == "" or matched)
                end
            end
            local columns = {}
            for _, section in ipairs(state.sections) do
                local frame = section.Frame
                if frame.Parent then
                    frame.Visible = not section.Hidden and (query == "" or matches[section] == true)
                    if section.PoppedOut then
                        section:RefreshPopOutPlaceholder()
                    end
                    if frame.Visible then
                        local dock = section.PopOutPlaceholder
                        columns[dock and dock.Parent or frame.Parent] = true
                    end
                end
            end
            for _, tab in ipairs(state.tabs or {}) do
                if tab._searchLayout then
                    tab._searchLayout(query, columns)
                end
            end
        end

        local function registerSearch(frame, text, section)
            local record = searchByRow[frame]
            if not record then
                local group = section and section._isRow and section.Frame or nil
                record = {
                    frame = frame,
                    group = group,
                    section = group and section._parent or section,
                }
                searchByRow[frame] = record
                table.insert(searchRows, record)
            end
            record.text = tostring(text or ""):lower()
            if query ~= "" then
                refreshSearch()
            end
        end

        local function unregisterSearch(frame)
            local record = searchByRow[frame]
            if not record then
                return
            end
            searchByRow[frame] = nil
            remove(searchRows, record)
            if record.group and record.group.Parent then
                local hasChildren = false
                for _, remaining in ipairs(searchRows) do
                    if remaining.group == record.group then
                        hasChildren = true
                        break
                    end
                end
                if not hasChildren then
                    record.group.Visible = query == "" and isVisible(record.group)
                end
            end
        end

        local function search(text)
            query = tostring(text or ""):lower()
            if query ~= "" then
                inputRouter.Cancel()
                popovers.CloseAll()
                if hideTip then
                    hideTip()
                end
            end
            refreshSearch()
        end

        local function closeElementPopup(entry)
            if entry.pop then
                popovers.Close(entry.pop)
                entry.pop.Visible = false
            end
        end

        local function destroy(entry, external)
            if entry.destroyed then
                return
            end
            entry.destroyed = true
            entry.el.Destroyed = true
            if state.controls and state.controls[entry.el.Flag] == entry.el then
                state.controls[entry.el.Flag] = nil
            end
            if state.toggles and state.toggles[entry.el.Flag] == entry.el then
                state.toggles[entry.el.Flag] = nil
            end
            entry.disabled = true

            local row = entry.row
            inputRouter.Cancel(row)
            disconnect(row)

            if entry.kind == "Keybind" then
                if state.listening == entry.el then
                    if not external and entry.el._cancel then
                        entry.el._cancel()
                    end
                    state.listening = nil
                end
                entry.el.Callback = nil
                entry.el.Active = false
                remove(state.keybinds, entry.el)
            end

            if not external and entry.setEnabled then
                pcall(entry.setEnabled, false)
            end

            if entry.pop then
                popovers.Unregister(entry.pop)
                entry.pop:Destroy()
            end

            unregisterSearch(row)
            byRow[row] = nil
            remove(entries, entry)

            if not external then
                row:Destroy()
            end
            if not state.destroyed then
                refreshSearch()
            end
        end

        local function finish(kind, el, cfg, row, hosts, pop, setEnabled)
            el._kind = kind
            el.Flag = cfg.Flag
            el._row = row

            local entry = {
                kind = kind,
                el = el,
                cfg = cfg,
                row = row,
                pop = pop,
                setEnabled = setEnabled,
                disabled = false,
                hidden = false,
                destroyed = false,
            }
            byRow[row] = entry
            table.insert(entries, entry)

            local callback = cfg.Callback
            local listeners, clicks, observers = {}, {}, {}
            local function subscribe(listeners, fn)
                assert(type(fn) == "function", "Expected a function")
                listeners[fn] = true
                return function()
                    listeners[fn] = nil
                end
            end
            local function emit(listeners, ...)
                for fn in pairs(listeners) do
                    local ok, why = pcall(fn, ...)
                    if not ok then
                        warn(why)
                    end
                end
            end
            local function changed(...)
                if entry.destroyed or state.destroyed then
                    return
                end
                if kind == "Keybind" and state.refreshKeys then
                    state.refreshKeys()
                end
                if state.profileChanged then
                    state.profileChanged(entry)
                end
                emit(observers, el)
                emit(listeners, ...)
            end
            function el:OnChanged(fn)
                return subscribe(listeners, fn)
            end
            function el:OnClick(fn)
                return subscribe(clicks, fn)
            end
            function el:Observe(fn)
                return subscribe(observers, fn)
            end
            if type(cfg.Changed) == "function" then
                el:OnChanged(cfg.Changed)
            end
            if type(cfg.Clicked) == "function" then
                el:OnClick(cfg.Clicked)
            end
            el._changed = changed
            cfg.Callback = function(...)
                if entry.disabled or entry.destroyed or state.destroyed then
                    return
                end
                if kind == "Keybind" or kind == "Button" then
                    if state.refreshKeys and kind == "Keybind" then
                        state.refreshKeys()
                    end
                    emit(clicks, ...)
                else
                    changed(...)
                end
                if callback then
                    local ok, why = pcall(callback, ...)
                    if not ok then
                        if state.onError then
                            state.onError(why)
                        else
                            warn(why)
                        end
                    end
                end
            end
            if kind == "Keybind" then
                el.Callback = cfg.Callback
            end
            if el.Set and kind ~= "Paragraph" and kind ~= "Button" then
                local set = el.Set
                function el:Set(value, fire, ...)
                    if entry.destroyed then
                        return
                    end
                    local result = set(self, value, fire, ...)
                    if not fire or kind == "ProgressBar" or entry.disabled then
                        emit(observers, self)
                        if result ~= false and state.profileChanged then
                            state.profileChanged(entry)
                        end
                    end
                    return result
                end
                function el:SetValue(value, fire)
                    return self:Set(value, fire ~= false)
                end
            end
            el.Visible, el.Disabled, el.Type = true, false, kind
            function el:SetDisabled(value)
                self:SetEnabled(not value)
            end
            if not el.SetText then
                function el:SetText(value)
                    local label = self.Label or self.Button or row:FindFirstChild("RowLabel", true)
                    if not label then
                        return
                    end
                    label.Text = tostring(value or "")
                    local record = searchByRow[row]
                    if record then
                        registerSearch(row, label.Text, record.section)
                    end
                end
            end
            local flag = el.Flag
            if flag then
                state.controls = state.controls or {}
                state.controls[flag] = el
                if kind == "Toggle" or kind == "Checkbox" then
                    state.toggles[flag] = el
                end
                if state.scheduleLoad then
                    state.scheduleLoad()
                end
            end

            function el:SetEnabled(value)
                local disabled = not value
                if entry.destroyed or state.destroyed or entry.disabled == disabled then
                    return
                end
                entry.disabled = disabled
                self.Disabled, cfg.Disabled = disabled, disabled
                if disabled then
                    inputRouter.Cancel(row)
                end
                if setEnabled then
                    setEnabled(not disabled)
                end
            end

            function el:SetVisible(value)
                if entry.destroyed or state.destroyed then
                    return
                end
                entry.hidden = not value
                self.Visible = not entry.hidden
                if not value then
                    inputRouter.Cancel(row)
                    closeElementPopup(entry)
                    if kind == "Row" then
                        for _, child in ipairs(entries) do
                            if child.row.Parent == row then
                                inputRouter.Cancel(child.row)
                                closeElementPopup(child)
                            end
                        end
                    end
                end
                row.Visible = not entry.hidden
                refreshSearch()
                if not value and hideTip then
                    hideTip()
                end
            end

            function el:SetTooltip(text)
                if entry.destroyed or state.destroyed then
                    return
                end
                cfg.Tooltip = text
                if hideTip and (not text or tostring(text) == "") then
                    hideTip()
                end
            end

            function el:Destroy()
                if entry.destroyed then
                    return
                end
                if hideTip and not state.destroyed then
                    hideTip()
                end
                destroy(entry, false)
            end

            connect(row, row.Destroying, function()
                destroy(entry, true)
            end)

            if tipHover and hosts and #hosts > 0 then
                tipHover(row, cfg, hosts)
            end
            if cfg.Disabled then
                el:SetEnabled(false)
            end
            if cfg.Visible == false then
                el:SetVisible(false)
            end
            if kind == "Keybind" and state.refreshKeys then
                task.defer(state.refreshKeys)
            end
            if query ~= "" then
                refreshSearch()
            end
            return el
        end

        local function destroyAll()
            while #entries > 0 do
                destroy(entries[#entries], true)
            end
            for row in pairs(connections) do
                disconnect(row)
            end
            table.clear(byRow)
            table.clear(searchByRow)
            table.clear(searchRows)
        end

        local function setTooltips(hide, hover)
            hideTip = hide
            tipHover = hover
        end

        return {
            Connect = connect,
            RegisterSearch = registerSearch,
            Search = search,
            Finish = finish,
            DestroyAll = destroyAll,
            SetTooltips = setTooltips,
        }
    end
end)()
local createInput = (function()
    return function(UserInputService, connect)
        local capture = nil
        local beganHandlers = {}
        local endedHandlers = {}
        local mouseButton = Enum.UserInputType.MouseButton1
        local mouseMovement = Enum.UserInputType.MouseMovement
        local touch = Enum.UserInputType.Touch

        local function isPointer(input)
            return input.UserInputType == mouseButton or input.UserInputType == touch
        end

        local function cancel(owner)
            if not capture or (owner and capture.owner ~= owner) then
                return
            end
            local previous = capture
            capture = nil
            if previous.finished then
                previous.finished()
            end
        end

        local function begin(owner, input, moved, finished)
            if not isPointer(input) or capture then
                return false
            end
            capture = {
                owner = owner,
                input = input,
                mouse = input.UserInputType == mouseButton,
                moved = moved,
                finished = finished,
            }
            return true
        end

        local function onBegan(callback)
            table.insert(beganHandlers, callback)
        end

        local function onEnded(callback)
            table.insert(endedHandlers, callback)
        end

        connect(UserInputService.InputBegan, function(input, processed)
            for _, callback in ipairs(beganHandlers) do
                if callback(input, processed) == true then
                    break
                end
            end
        end)

        connect(UserInputService.InputChanged, function(input)
            local current = capture
            if not current then
                return
            end
            if current.mouse then
                if input.UserInputType ~= mouseMovement then
                    return
                end
            elseif input ~= current.input then
                return
            end
            current.moved(input)
        end)

        connect(UserInputService.InputEnded, function(input, processed)
            local current = capture
            if current and (input == current.input or (current.mouse and input.UserInputType == mouseButton)) then
                cancel()
            end
            for _, callback in ipairs(endedHandlers) do
                callback(input, processed)
            end
        end)

        connect(UserInputService.WindowFocusReleased, function()
            cancel()
        end)

        local function destroy()
            cancel()
            table.clear(beganHandlers)
            table.clear(endedHandlers)
        end

        return {
            Begin = begin,
            Cancel = cancel,
            IsPointer = isPointer,
            OnBegan = onBegan,
            OnEnded = onEnded,
            Destroy = destroy,
        }
    end
end)()
local createComponentContext = (function()
    return function(core, themeModule, icons, components, state, theme, inputRouter, lifecycle, popovers, backgroundHost)
        local fonts = themeModule.Fonts
        local geometry = themeModule.Geometry
        local createInstance = core.New
        local corner = core.corner
        local tween = core.tween
        local killTween = core.killTween
        local closeAllPops = popovers.CloseAll

        local rowStates = setmetatable({}, { __mode = "k" })

        local function renderRow(face, state, immediate)
            local color = state.hovered and not state.still and not state.disabled and theme.RowHover or theme.Overlay
            if immediate then
                killTween(face, "BackgroundColor3")
                face.BackgroundColor3 = color
            else
                tween(face, 0.12, { BackgroundColor3 = color })
            end
            face.BackgroundTransparency = state.inline and 1 or state.disabled and 0.3 or 0
        end

        local function setRowDim(row, face, disabled)
            local rowState = rowStates[row]
            if not rowState then
                return
            end
            rowState.disabled = disabled
            renderRow(face, rowState, true)
        end

        local function makeRow(section, h, w)
            local row = createInstance("Frame", {
                Size = w and UDim2.new(w.Scale, w.Offset, 0, h) or UDim2.new(1, 0, 0, h),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 1,
                Parent = section.Rows,
            })
            local face = createInstance("Frame", {
                Position = UDim2.new(0, 0, 0, 0),
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundColor3 = theme:Slot("Overlay"),
                BorderSizePixel = 0,
                Parent = row,
            })
            corner(face, geometry.RowRadius)
            local rowState = { hovered = false, disabled = false, inline = section.Inline, face = face }
            if section.Inline then
                face.BackgroundTransparency = 1
            end
            rowStates[row] = rowState
            if section.Inline then
                return row, face
            end
            row.MouseEnter:Connect(function()
                if rowState.still then
                    return
                end
                rowState.hovered = true
                renderRow(face, rowState, false)
            end)
            row.MouseLeave:Connect(function()
                if rowState.still then
                    return
                end
                rowState.hovered = false
                renderRow(face, rowState, false)
            end)
            row:GetPropertyChangedSignal("Visible"):Connect(function()
                if not row.Visible then
                    rowState.hovered = false
                    renderRow(face, rowState, true)
                end
            end)
            return row, face
        end

        local function rowLabel(row, text, clear)
            local lbl = createInstance("TextLabel", {
                Name = "RowLabel",
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, geometry.RowPad, 0.5, 0),
                Size = UDim2.new(1, -(geometry.RowPad + (clear or 60)), 0, 16),
                BackgroundTransparency = 1,
                FontFace = fonts.Medium,
                TextSize = 14,
                TextColor3 = theme:Slot("Text"),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = tostring(text or ""),
                ZIndex = 5,
                Parent = row,
            })
            return lbl
        end

        local function overlayBtn(row)
            return createInstance("TextButton", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 10,
                Parent = row,
            })
        end

        local function meterRange(minimum, maximum)
            local low, high = core.finiteNumber(minimum), core.finiteNumber(maximum)
            if low and high and high > low and core.finiteNumber(high - low) then
                return low, high
            end
            return nil, nil
        end

        local function initialRange(cfg, isSlider)
            local low = core.finiteNumber(cfg.Min) or 0
            local high = core.finiteNumber(cfg.Max) or 100
            if isSlider and high <= low then
                high = low + 1
            end
            if not meterRange(low, high) then
                return 0, 100
            end
            return low, high
        end

        local function dimMeter(disabled, label, display, rail, fill)
            local textFade = disabled and 0.5 or 0
            local railFade = disabled and 0.6 or 0
            label.TextTransparency = textFade
            display.TextTransparency = textFade
            rail.BackgroundTransparency = railFade
            fill.BackgroundTransparency = railFade
        end

        local function meterHeader(row, text, valueWidth)
            local top = createInstance("Frame", {
                Position = UDim2.fromOffset(geometry.RowPad, geometry.MeterPadTop),
                Size = UDim2.new(1, -geometry.RowPad * 2, 0, geometry.MeterLabelH),
                BackgroundTransparency = 1,
                Parent = row,
            })
            local label = createInstance("TextLabel", {
                Name = "RowLabel",
                Size = UDim2.new(1 - valueWidth, valueWidth > 0 and -geometry.MeterValueGap or 0, 1, 0),
                BackgroundTransparency = 1,
                FontFace = fonts.Medium,
                TextSize = 14,
                TextColor3 = theme:Slot("Text"),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = tostring(text or ""),
                Parent = top,
            })
            local display = createInstance("TextLabel", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, 0, 0, 0),
                Size = UDim2.new(valueWidth, 0, 1, 0),
                BackgroundTransparency = 1,
                FontFace = fonts.Medium,
                TextSize = 13,
                TextColor3 = theme:Slot("TextMuted"),
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = "",
                Visible = valueWidth > 0,
                Parent = top,
            })
            return label, display
        end

        local function dividerLines(parent, label, left, right)
            local function line(name, anchor)
                return createInstance("Frame", {
                    Name = name,
                    AnchorPoint = Vector2.new(anchor, 0.5),
                    BackgroundColor3 = theme:Slot("LineStrong"),
                    BorderSizePixel = 0,
                    Visible = false,
                    Parent = parent,
                })
            end
            local first = line("Rule", 1)
            local last = label and line("EndRule", 0)
            local active = true
            local function layout()
                local scale = math.max(state.scale or 1, 0.01)
                local width = parent.AbsoluteSize.X / scale - left - right
                local mid = (left - right) / 2
                local named = label and label.Text ~= ""
                local gap = named and math.ceil(label.TextBounds.X / scale / 2) + 10 or 0
                local limit = math.max(8, math.floor(42 - gap / 3))
                local length = math.clamp(math.floor(width / 2 - gap), 0, limit)
                first.Visible = active and length >= 8 and (not named or label.TextFits)
                first.Size = UDim2.fromOffset(named and length or 2 * length, 1)
                first.Position = UDim2.new(0.5, mid + (named and -gap or length), 0.5, 0)
                if last then
                    last.Visible = first.Visible and named
                    last.Size = UDim2.fromOffset(length, 1)
                    last.Position = UDim2.new(0.5, mid + gap, 0.5, 0)
                end
            end
            parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
            if label then
                label:GetPropertyChangedSignal("Text"):Connect(layout)
                label:GetPropertyChangedSignal("TextBounds"):Connect(layout)
                label:GetPropertyChangedSignal("TextFits"):Connect(layout)
            end
            layout()
            return first, last, function(visible)
                active = visible
                layout()
            end
        end

        local context = {
            dividerLines = dividerLines,
            meterHeader = meterHeader,
            meterRange = meterRange,
            initialRange = initialRange,
            dimMeter = dimMeter,
            F = fonts,
            GEO = geometry,
            backgroundHost = backgroundHost,
            Media = components.Media,
            decodeGIF = components.GifDecoder.Decode,
            decodeImage = components.ImageDecoder.Decode,
            MOUSE_NAMES = core.MOUSE_NAMES,
            New = createInstance,
            TweenService = core.TweenService,
            UserInputService = core.UserInputService,
            input = inputRouter,
            clamp = core.clamp,
            closeAllPops = closeAllPops,
            colorToHex = core.colorToHex,
            connect = lifecycle.Connect,
            corner = corner,
            finiteNumber = core.finiteNumber,
            finishElement = lifecycle.Finish,
            fmtNum = core.fmtNum,
            hexToColor = core.hexToColor,
            icon = icons.Create,
            killTween = killTween,
            completed = core.completed,
            fade = core.fade,
            list = core.list,
            makeRow = makeRow,
            disableRowHover = function(row)
                local style = rowStates[row]
                if not style then
                    return
                end
                style.still = true
                renderRow(style.face, style, true)
            end,
            measureText = core.measureText,
            mountPop = popovers.Mount,
            nextOrder = core.nextOrder,
            normCfg = core.normCfg,
            overlayBtn = overlayBtn,
            padding = core.padding,
            registerPop = popovers.Register,
            registerSearch = lifecycle.RegisterSearch,
            rnd = core.rnd,
            rowLabel = rowLabel,
            setRowDim = setRowDim,
            state = state,
            theme = theme,
            themeModule = themeModule,
            foreground = themeModule.Foreground,
            toWidth = core.toWidth,
            tween = tween,
            unregisterPop = popovers.Unregister,
        }

        context.addToggle = components.Toggle(context)
        context.addSlider = components.Slider(context)
        context.addProgressBar = components.ProgressBar(context)
        context.addDropdown = components.Dropdown(context, components.DropdownModel, components.DropdownRows)
        context.addKeybind = components.Keybind(context)
        context.addColorPicker = components.ColorPicker(context)
        context.addInput = components.Input(context)
        context.addButton = components.Button(context)
        context.addParagraph = components.Paragraph(context)
        context.addImage = components.Image(context)
        context.addRowContainer = components.Row(context)
        local backgrounds
        local function ensureBackground()
            if not backgrounds then
                backgrounds = components.Background(context)
                context.background = backgrounds.Controller
            end
            return backgrounds
        end
        context.background = {
            Configure = function(_, options)
                ensureBackground().Controller:Configure(options)
            end,
        }
        context.addBackground = function(section, config)
            return ensureBackground().Add(section, config)
        end

        context.addThemePicker =
            components.ThemePicker(context, themeModule, components.BackgroundSampler, components.ThemeLens)
        components.Controls(context, components)
        components.NavigationTools(context, components)
        return context
    end
end)()
local bindKeybinds = (function()
    return function(core, state, inputRouter, popovers, onEscape)
        local keyDisplayName = core.keyDisplayName

        local function held(kb)
            for _, modifier in ipairs(kb.Modifiers) do
                if not core.UserInputService:IsKeyDown(modifier) then
                    return false
                end
            end
            return true
        end

        local function matchesKeybind(keybind, input)
            return (keybind.KeyCode ~= nil and keybind.KeyCode ~= Enum.KeyCode.None and input.KeyCode == keybind.KeyCode)
                or (keybind.UserInputType ~= nil and input.UserInputType == keybind.UserInputType)
        end

        inputRouter.OnBegan(function(input, gameProcessed)
            if state.destroyed then
                return
            end
            if state.listening and input.UserInputType == Enum.UserInputType.Keyboard then
                if input.KeyCode == Enum.KeyCode.Escape then
                    state.listening._cancel()
                elseif input.KeyCode == Enum.KeyCode.Backspace then
                    state.listening._commit("None", nil, nil)
                else
                    state.listening._commit(keyDisplayName(input.KeyCode.Name), input.KeyCode, nil)
                end
                return true
            end
            if not gameProcessed then
                for _, kb in ipairs(table.clone(state.keybinds)) do
                    if state.destroyed then
                        return
                    end
                    if matchesKeybind(kb, input) and kb.Callback and held(kb) then
                        if kb.Mode == "Toggle" then
                            kb.Active = not kb.Active
                            kb.Callback(kb.Active, kb.Name, input, gameProcessed)
                        elseif kb.Mode == "Hold" then
                            if not kb.Active then
                                kb.Active = true
                                kb.Callback(true, kb.Name, input, gameProcessed)
                            end
                        else
                            kb.Callback(kb.Name, input, gameProcessed)
                        end
                        if kb._renderMobileButton then
                            kb._renderMobileButton()
                        end
                    end
                end
            end
            if state.destroyed then
                return
            end
            if
                input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch
            then
                local m = Vector2.new(input.Position.X, input.Position.Y)
                popovers.CloseOutside(m)
                if state.listening and not gameProcessed then
                    local chip = state.listening._chip
                    if chip == nil or not popovers.Contains(chip, m) then
                        state.listening._cancel()
                    end
                end
            end
            if input.KeyCode == Enum.KeyCode.Escape then
                if onEscape then
                    onEscape()
                else
                    popovers.CloseAll()
                end
            end
        end)
        inputRouter.OnEnded(function(input, gameProcessed)
            for _, kb in ipairs(table.clone(state.keybinds)) do
                if state.destroyed then
                    return
                end
                if
                    kb.Mode == "Hold"
                    and kb.Active
                    and kb.Callback
                    and (matchesKeybind(kb, input) or table.find(kb.Modifiers, input.KeyCode))
                then
                    kb.Active = false
                    kb.Callback(false, kb.Name, input, gameProcessed)
                    if kb._renderMobileButton then
                        kb._renderMobileButton()
                    end
                end
            end
        end)
    end
end)()
local createTooltip = (function()
    return function(core, themeModule, theme, state, gui, viewportSize, root)
        local createInstance = core.New
        local corner = core.corner
        local fonts = themeModule.Fonts
        local clamp = core.clamp
        local measureText = core.measureText
        local tween = core.tween
        local killTween = core.killTween
        local completed = core.completed
        local TextService = game:GetService("TextService")

        local tipWrap = createInstance("Frame", {
            Name = "RebornTooltip",
            AnchorPoint = Vector2.new(0, 0.5),
            Size = UDim2.fromOffset(0, 32),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 60,
            Parent = root or gui,
        })
        corner(tipWrap, 8)
        local tipScaler = createInstance("UIScale", { Scale = 1, Parent = tipWrap })
        local tipFace = createInstance("Frame", {
            Position = UDim2.new(0, 0, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = theme:Slot("SectionSurface"),
            BorderSizePixel = 0,
            Parent = tipWrap,
        })
        corner(tipFace, 8)
        local edge = createInstance("UIStroke", { Color = theme:Slot("LineStrong"), Thickness = 1, Parent = tipFace })
        local tipBody = createInstance("ScrollingFrame", {
            Name = "Content",
            Position = UDim2.fromOffset(10, 8),
            Size = UDim2.new(1, -20, 1, -16),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = theme:Slot("Text"),
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Parent = tipFace,
        })
        local tipTxt = createInstance("TextLabel", {
            Size = UDim2.new(1, 0, 0, 16),
            BackgroundTransparency = 1,
            FontFace = fonts.Medium,
            TextSize = 14,
            TextColor3 = theme:Slot("Text"),
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextWrapped = true,
            TextTruncate = Enum.TextTruncate.None,
            Text = "",
            Parent = tipBody,
        })

        local tipState = { gen = 0, armed = false }
        local function hideTip()
            tipState.gen = tipState.gen + 1
            if not tipState.armed then
                return
            end
            tipState.armed = false
            tween(edge, 0.1, { Transparency = 1 })
            tween(tipFace, 0.1, { BackgroundTransparency = 1 })
            local exit = tween(tipTxt, 0.1, { TextTransparency = 1 })
            completed(exit, function()
                if not tipState.armed and tipWrap.Parent and not state.destroyed then
                    tipWrap.Visible = false
                end
            end)
        end
        local function showTip(text, row)
            local clean = tostring(text or "")
            if clean == "" then
                return
            end
            local scale = state.rootScale or state.scale or 1
            local rp, rs = (row.AbsolutePosition - (root or gui).AbsolutePosition) / scale, row.AbsoluteSize / scale
            local vy = viewportSize()
            local generation = tipState.gen
            local sizeScale = math.max(0.01, state.contentScale or 1)
            local tw = math.min(
                math.max(52, math.ceil(measureText(clean, 14, fonts.Medium)) + 26),
                320,
                math.max(21, (vy.X - 20) / sizeScale)
            )
            local params = Instance.new("GetTextBoundsParams")
            params.Text = clean
            params.Size = 14
            params.Font = fonts.Medium
            params.Width = math.max(1, tw - 20)
            local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
            params:Destroy()
            if not ok then
                bounds =
                    TextService:GetTextSize(clean, 14, Enum.Font.GothamMedium, Vector2.new(math.max(1, tw - 20), 100000))
            end
            local textHeight = math.max(16, math.ceil(bounds.Y) + 2)
            local th = math.min(math.max(32, textHeight + 16), 360, math.max(17, (vy.Y - 20) / sizeScale))
            tipScaler.Scale = sizeScale
            if
                generation ~= tipState.gen
                or state.destroyed
                or state.closed
                or state.min
                or not gui.Enabled
                or not row.Parent
            then
                return
            end
            local x = rp.X + rs.X + 12 * sizeScale
            if x + tw * sizeScale > vy.X - 10 then
                x = rp.X - 12 * sizeScale - tw * sizeScale
            end
            x = clamp(x, 10, math.max(10, vy.X - 10 - tw * sizeScale))
            local halfHeight = th * sizeScale / 2
            local cy = clamp(rp.Y + rs.Y / 2, 10 + halfHeight, math.max(10 + halfHeight, vy.Y - 10 - halfHeight))
            killTween(edge, "Transparency")
            edge.Transparency = 0
            killTween(tipFace, "BackgroundTransparency")
            killTween(tipTxt, "TextTransparency")
            killTween(tipWrap, "Position")
            tipTxt.Text = clean
            tipTxt.Size = UDim2.new(1, 0, 0, textHeight)
            tipBody.CanvasSize = UDim2.fromOffset(0, textHeight)
            tipBody.CanvasPosition = Vector2.zero
            tipBody.ScrollingEnabled = textHeight > th - 16
            tipWrap.Size = UDim2.fromOffset(tw, th)
            tipWrap.Position = UDim2.fromOffset(math.round(x), math.round(cy))
            tipWrap.Rotation = 0
            tipWrap.Visible = true
            tipFace.BackgroundTransparency = 0
            tipTxt.TextTransparency = 0
        end
        local function leaveTip()
            tipState.gen = tipState.gen + 1
            local generation = tipState.gen
            task.delay(0.15, function()
                if generation == tipState.gen then
                    hideTip()
                end
            end)
        end
        tipWrap.MouseEnter:Connect(function()
            tipState.gen = tipState.gen + 1
        end)
        tipWrap.MouseLeave:Connect(leaveTip)
        local function tipHover(row, cfg, hosts)
            for _, host in ipairs(hosts) do
                host.MouseEnter:Connect(function()
                    local text = cfg.Disabled and cfg.DisabledTooltip or cfg.Tooltip
                    if text and tostring(text) ~= "" then
                        tipState.gen = tipState.gen + 1
                        local gen = tipState.gen
                        task.delay(0.55, function()
                            if
                                tipState.gen ~= gen
                                or state.destroyed
                                or state.closed
                                or state.min
                                or not gui.Enabled
                                or not row.Parent
                            then
                                return
                            end
                            local ancestor = row
                            while ancestor and ancestor ~= gui do
                                if ancestor:IsA("GuiObject") and not ancestor.Visible then
                                    return
                                end
                                ancestor = ancestor.Parent
                            end
                            if ancestor ~= gui then
                                return
                            end
                            tipState.armed = true
                            showTip(text, row)
                        end)
                    end
                end)
                host.MouseLeave:Connect(leaveTip)
            end
        end

        local function dispose()
            tipState.gen = tipState.gen + 1
            tipState.armed = false
            if tipWrap.Parent then
                tipWrap.Visible = false
            end
        end

        return hideTip, tipHover, dispose
    end
end)()
local createWidget = (function()
    return function(
        reborn,
        core,
        themeModule,
        icons,
        notifications,
        components,
        attachConfig,
        createPopovers,
        createLifecycle,
        createInput,
        createComponentContext,
        bindKeybinds,
        createTooltip
    )
        local createInstance = core.New
        local corner = core.corner
        local tween = core.tween
        local killTween = core.killTween
        local completed = core.completed
        local fonts = themeModule.Fonts
        local geometry = themeModule.Geometry
        local headerHeight = geometry.WidgetHeader
        local contentInset = geometry.WidgetInset
        local buttonWidth = geometry.WidgetBtnW

        local function viewportSize()
            local camera = workspace.CurrentCamera
            return camera and camera.ViewportSize or Vector2.new(1920, 1080)
        end

        local function number(value, default)
            local n = tonumber(value)
            if n and n == n and math.abs(n) < math.huge then
                return n
            end
            return default
        end

        function reborn:CreateWidget(config)
            config = table.clone(config or {})
            local theme = themeModule.Create(config.Theme)
            local parent = core.resolveParent(config)
            local gui = createInstance("ScreenGui", {
                Name = "RebornWidget",
                ResetOnSpawn = false,
                IgnoreGuiInset = true,
                ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
                DisplayOrder = core.nextOrder(),
                Parent = parent,
            })

            local connections = {}
            local cleanups = {}
            local function connect(signal, callback)
                local connection = signal:Connect(callback)
                table.insert(connections, connection)
                return connection
            end
            local state = {
                closed = false,
                min = false,
                destroyed = false,
                openPops = {},
                keybinds = {},
                searchRows = {},
                sections = {},
                elements = {},
                tabs = {},
            }
            local router = createInput(core.UserInputService, connect)
            local maxWidth = math.clamp(number(config.MaxWidth, geometry.WidgetMaxW), 180, geometry.WidgetMaxW)
            local minWidth = math.clamp(number(config.MinWidth, 180), 120, maxWidth)
            local width = math.clamp(number(config.Width, 290), minWidth, maxWidth)
            local maxHeight =
                math.clamp(number(config.MaxHeight, geometry.WidgetMaxH), headerHeight + 24, geometry.WidgetMaxH)
            local fixedHeight = config.Height ~= "Auto" and tonumber(config.Height) or nil
            if fixedHeight then
                fixedHeight = math.max(headerHeight, number(fixedHeight, maxHeight))
            end
            local offset = #reborn._widgets * 24
            local position = typeof(config.Position) == "Vector2" and config.Position
                or Vector2.new(24 + offset, 70 + offset)

            local panel = createInstance("Frame", {
                Position = UDim2.fromOffset(position.X, position.Y),
                Size = UDim2.fromOffset(width, headerHeight + contentInset * 2),
                BackgroundColor3 = theme:Slot("Surface"),
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Active = true,
                Parent = gui,
            })
            corner(panel, geometry.WindowRadius)
            local panelFade = core.fade(panel)
            local backgroundHost = createInstance("CanvasGroup", {
                Name = "BackgroundHost",
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = panel,
            })
            corner(backgroundHost, geometry.WindowRadius)
            local header = createInstance("Frame", {
                Size = UDim2.new(1, 0, 0, headerHeight),
                BackgroundTransparency = 1,
                Parent = panel,
            })
            local separator = createInstance("Frame", {
                Position = UDim2.new(0, 0, 1, -1),
                Size = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = theme:Slot("Line"),
                BorderSizePixel = 0,
                Parent = header,
            })
            local title = createInstance("TextLabel", {
                Position = UDim2.fromOffset(geometry.RowPad, 0),
                Size = UDim2.new(1, -buttonWidth * 2 - geometry.RowPad * 2, 1, 0),
                BackgroundTransparency = 1,
                Text = tostring(config.Title or "Widget"),
                FontFace = fonts.Semibold,
                TextSize = 14,
                TextColor3 = theme:Slot("Text"),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = header,
            })
            local titleIcon = components.TitleIcon(core, icons, components, state, theme, config)
            if titleIcon then
                titleIcon:Attach(title, headerHeight)
            end
            local dragZone = createInstance("TextButton", {
                Size = UDim2.new(1, -buttonWidth * 2, 1, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                Parent = header,
            })
            local function headerButton(offsetX, name, isClose)
                local button = createInstance("TextButton", {
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, offsetX, 0, 0),
                    Size = UDim2.fromOffset(buttonWidth, headerHeight),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    Text = "",
                    AutoButtonColor = false,
                    Parent = header,
                })
                local extension = isClose and geometry.WindowRadius * 2 or 0
                local highlight = createInstance("Frame", {
                    Position = UDim2.fromOffset(-extension, 0),
                    Size = UDim2.new(1, extension, 1, extension),
                    BackgroundColor3 = isClose and theme.Error or theme.RowHover,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Parent = button,
                })
                if isClose then
                    corner(highlight, geometry.WindowRadius)
                end
                local glyph = icons.Create(button, name, 16, theme.TextFaint)
                if glyph then
                    glyph.AnchorPoint = Vector2.new(0.5, 0.5)
                    glyph.Position = UDim2.fromScale(0.5, 0.5)
                    glyph.ZIndex = 2
                end
                local function hover(value)
                    tween(highlight, 0.12, { BackgroundTransparency = value and 0 or 1 })
                    if glyph then
                        local color = value and (isClose and Color3.new(1, 1, 1) or theme.Text) or theme.TextFaint
                        tween(glyph, 0.12, { ImageColor3 = color })
                    end
                end
                button.MouseEnter:Connect(function()
                    hover(true)
                end)
                button.MouseLeave:Connect(function()
                    hover(false)
                end)
                return button, glyph, highlight
            end
            local collapseButton, chevron = headerButton(-buttonWidth, "chevron-up", false)
            local closeButton, _, closeHighlight = headerButton(0, "x", true)
            local body = createInstance("ScrollingFrame", {
                Position = UDim2.fromOffset(0, headerHeight),
                Size = UDim2.new(1, -4, 1, -headerHeight - 6),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 0,
                ScrollingEnabled = false,
                CanvasSize = UDim2.fromOffset(0, 0),
                ScrollingDirection = Enum.ScrollingDirection.Y,
                ClipsDescendants = true,
                Parent = panel,
            })
            local rows = createInstance("Frame", {
                Position = UDim2.fromOffset(contentInset, contentInset),
                Size = UDim2.new(1, 4 - contentInset * 2, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = body,
            })
            local layout = core.list(rows, geometry.RowGap)
            local grip = createInstance("TextButton", {
                AnchorPoint = Vector2.new(1, 1),
                Position = UDim2.new(1, -2, 1, -2),
                Size = UDim2.fromOffset(geometry.WidgetGrip, geometry.WidgetGrip),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                Visible = true,
                ZIndex = 10,
                Parent = panel,
            })
            local gripIcon = icons.Create(grip, "move-diagonal-2", 13, theme.TextFaint)
            if gripIcon then
                gripIcon.Position = UDim2.new(0.5, -6.5, 0.5, -6.5)
                gripIcon.ZIndex = 11
                grip.MouseEnter:Connect(function()
                    tween(gripIcon, 0.12, { ImageColor3 = theme.Text })
                end)
                grip.MouseLeave:Connect(function()
                    tween(gripIcon, 0.12, { ImageColor3 = theme.TextFaint })
                end)
            end

            local popovers = createPopovers(core, themeModule, state, gui, panel, connect, viewportSize)
            local lifecycle = createLifecycle(state, popovers, router)
            local context = createComponentContext(
                core,
                themeModule,
                icons,
                components,
                state,
                theme,
                router,
                lifecycle,
                popovers,
                backgroundHost
            )
            if config.Background ~= nil then
                context.background:Configure(config.Background)
            end
            local section = { Frame = rows, Rows = rows }
            table.insert(state.sections, section)
            bindKeybinds(core, state, router, popovers)
            local hideTip, tipHover, disposeTooltip = createTooltip(core, themeModule, theme, state, gui, viewportSize)
            lifecycle.SetTooltips(hideTip, tipHover)

            local bottomInset = geometry.WidgetGrip + 2
            local targetHeight = headerHeight + contentInset * 2
            local targetWidth = width
            local generation = 0
            local layoutGeneration = 0
            local resizing = false
            local function refreshScroll()
                local overflow = not state.min and body.Visible and body.CanvasSize.Y.Offset > body.AbsoluteSize.Y + 1
                body.ScrollBarThickness = overflow and not resizing and 4 or 0
                body.ScrollingEnabled = overflow and not resizing
                if not overflow and not resizing and not state.min then
                    body.CanvasPosition = Vector2.zero
                end
            end
            local function contentHeight()
                return layout.AbsoluteContentSize.Y + contentInset + bottomInset
            end
            local function constrainPosition()
                local viewport = viewportSize()
                local minimum = state.min and headerHeight
                    or headerHeight + math.min(contentHeight(), geometry.RowH + contentInset + bottomInset)
                local x = math.clamp(panel.Position.X.Offset, 0, math.max(0, viewport.X - width))
                local y = math.clamp(panel.Position.Y.Offset, 0, math.max(0, viewport.Y - minimum))
                local position = UDim2.fromOffset(x, y)
                if panel.Position ~= position then
                    killTween(panel, "Position")
                    panel.Position = position
                end
            end

            local function updateLayout(animate)
                if state.destroyed then
                    return
                end
                local viewport = viewportSize()
                local limit = math.max(1, math.min(maxWidth, viewport.X - contentInset * 2))
                width = math.clamp(width, math.min(minWidth, limit), limit)
                constrainPosition()
                local content = contentHeight()
                body.CanvasSize = UDim2.fromOffset(0, math.max(0, content - 6))
                local available = math.max(headerHeight, math.min(maxHeight, viewport.Y - panel.Position.Y.Offset))
                local height = state.min and headerHeight or math.min(fixedHeight or headerHeight + content, available)
                local size = UDim2.fromOffset(width, height)
                if targetHeight == height and targetWidth == width and (animate or panel.Size == size) then
                    if state.min and panel.Size.Y.Offset == headerHeight then
                        body.Visible = false
                    end
                    refreshScroll()
                    return
                end
                targetHeight, targetWidth = height, width
                layoutGeneration += 1
                local currentLayout = layoutGeneration
                resizing = animate == true
                refreshScroll()
                if animate then
                    local transition = tween(panel, 0.20, { Size = size }, Enum.EasingStyle.Quart)
                    local current = generation
                    completed(transition, function()
                        if state.destroyed or currentLayout ~= layoutGeneration then
                            return
                        end
                        if generation == current and state.min then
                            body.Visible = false
                        end
                        resizing = false
                        task.defer(function()
                            if not state.destroyed and currentLayout == layoutGeneration then
                                refreshScroll()
                            end
                        end)
                    end)
                else
                    killTween(panel, "Size")
                    panel.Size = size
                    if state.min then
                        body.Visible = false
                    end
                    resizing = false
                    refreshScroll()
                end
            end
            local function foreground()
                if not state.destroyed then
                    gui.DisplayOrder = core.nextOrder()
                end
            end
            panel.InputBegan:Connect(function(input)
                if router.IsPointer(input) then
                    foreground()
                end
            end)
            dragZone.InputBegan:Connect(function(input)
                if state.destroyed or not router.IsPointer(input) then
                    return
                end
                local start = input.Position
                killTween(panel, "Position")
                local origin = panel.Position
                if
                    router.Begin(panel, input, function(movement)
                        local delta = movement.Position - start
                        panel.Position = UDim2.fromOffset(origin.X.Offset + delta.X, origin.Y.Offset + delta.Y)
                        constrainPosition()
                        updateLayout(false)
                    end)
                then
                    foreground()
                    hideTip()
                    popovers.CloseAll()
                end
            end)
            grip.InputBegan:Connect(function(input)
                if state.destroyed or state.min or not router.IsPointer(input) then
                    return
                end
                local start = input.Position.X
                local initial = width
                if
                    router.Begin(grip, input, function(movement)
                        width = initial + movement.Position.X - start
                        updateLayout(false)
                        constrainPosition()
                    end)
                then
                    foreground()
                    popovers.CloseAll()
                end
            end)
            connect(layout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
                if not state.min then
                    updateLayout(true)
                end
            end)
            connect(body:GetPropertyChangedSignal("CanvasPosition"), function()
                hideTip()
                popovers.CloseAll()
            end)
            local camera = workspace.CurrentCamera
            if camera then
                connect(camera:GetPropertyChangedSignal("ViewportSize"), function()
                    updateLayout(false)
                    constrainPosition()
                end)
            end

            local toastLayer
            local widget = {
                Title = title.Text,
                Gui = gui,
                Theme = theme,
            }

            local function collapse(value)
                if state.destroyed or state.min == value then
                    return
                end
                state.min = value
                generation = generation + 1
                router.Cancel()
                hideTip()
                popovers.CloseAll()
                if state.listening then
                    state.listening._cancel()
                end
                if not value then
                    body.Visible = true
                end
                body.Interactable = not value
                separator.Visible = not value
                closeHighlight.Size = UDim2.new(1, geometry.WindowRadius * 2, 1, value and 0 or geometry.WindowRadius * 2)
                grip.Visible = not value
                if chevron then
                    tween(chevron, 0.20, { Rotation = value and 180 or 0 }, Enum.EasingStyle.Quart)
                end
                updateLayout(true)
            end

            local function stop(external)
                if state.destroyed then
                    return
                end
                state.destroyed = true
                state.closed = true
                generation = generation + 1
                router.Destroy()
                disposeTooltip()
                if not external then
                    if state.listening then
                        state.listening._cancel()
                    end
                    popovers.CloseAll()
                end
                for _, connection in ipairs(connections) do
                    connection:Disconnect()
                end
                table.clear(connections)
                lifecycle.DestroyAll()
                if toastLayer then
                    toastLayer.Layer:Destroy()
                    toastLayer = nil
                end
                table.clear(state.keybinds)
                table.clear(state.openPops)
                table.clear(state.sections)
                for index = #cleanups, 1, -1 do
                    core.runCleanup(cleanups[index])
                end
                table.clear(cleanups)
                if type(config.OnClose) == "function" then
                    core.runCleanup(config.OnClose, widget)
                end
            end

            local finalized = false
            local function finalize(external)
                if state.flushConfig then
                    state.flushConfig()
                end
                if finalized then
                    return
                end
                finalized = true
                stop(external)
                local index = table.find(reborn._widgets, widget)
                if index then
                    table.remove(reborn._widgets, index)
                end
                if not external then
                    gui:Destroy()
                end
            end

            function widget:AddCleanup(callback)
                if type(callback) ~= "function" then
                    return
                end
                if state.destroyed then
                    core.runCleanup(callback)
                else
                    table.insert(cleanups, callback)
                end
            end

            function widget:Close()
                if state.destroyed then
                    return
                end
                panel.Interactable = false
                stop()
                if finalized or not gui.Parent then
                    return
                end
                killTween(panel, "Size")
                panelFade.Play(1, 0.16, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, function()
                    finalize(false)
                end)
            end

            function widget:Destroy()
                finalize(false)
            end

            function widget:SetCollapsed(value)
                collapse(value == true)
            end

            function widget:Minimize()
                collapse(true)
            end

            function widget:ToggleCollapsed()
                collapse(not state.min)
            end

            function widget:SetVisible(value)
                if state.destroyed then
                    return
                end
                if not value then
                    router.Cancel()
                    hideTip()
                    popovers.CloseAll()
                    if state.listening then
                        state.listening._cancel()
                    end
                end
                gui.Enabled = value == true
            end

            function widget:Notify(a, b)
                if state.destroyed or not reborn.NotificationsEnabled then
                    return
                end
                if not toastLayer then
                    toastLayer = notifications.Build(gui, theme)
                end
                return toastLayer.Notify(notifications.Normalize(a, b))
            end

            function widget:SetTitle(value)
                if state.destroyed then
                    return
                end
                widget.Title = tostring(value or "")
                title.Text = widget.Title
            end

            function widget:SetPosition(value)
                if state.destroyed or typeof(value) ~= "Vector2" then
                    return
                end
                panel.Position = UDim2.fromOffset(value.X, value.Y)
                constrainPosition()
                popovers.CloseAll()
                updateLayout(false)
            end

            function widget:SetWidth(value)
                if state.destroyed then
                    return
                end
                width = number(value, width)
                popovers.CloseAll()
                updateLayout(true)
                constrainPosition()
            end

            function widget:SetHeight(value)
                if state.destroyed then
                    return
                end
                assert(
                    value == nil or value == "Auto" or type(value) == "number" and value > 0 and value < math.huge,
                    "Widget height must be a positive number or Auto"
                )
                fixedHeight = value ~= "Auto" and value or nil
                if fixedHeight then
                    fixedHeight = math.max(headerHeight, fixedHeight)
                end
                popovers.CloseAll()
                updateLayout(true)
                constrainPosition()
            end

            function widget:SetTheme(value)
                return theme:Set(value)
            end

            function widget:SetBackground(options)
                context.background:Configure(options)
                return context.background
            end

            context.install(section, widget)

            local profile = table.clone(config)
            profile.Title = "Widget-" .. tostring(config.Id or widget.Title)
            profile.Id = nil
            attachConfig(reborn, core, widget, state, profile, context, components)
            collapseButton.Activated:Connect(function()
                collapse(not state.min)
            end)
            closeButton.Activated:Connect(function()
                widget:Close()
            end)
            gui.Destroying:Connect(function()
                finalize(true)
            end)
            table.insert(reborn._widgets, widget)
            updateLayout(false)
            constrainPosition()
            panelFade.Set(1)
            panelFade.Play(0, 0.20, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
            return widget
        end
    end
end)()
local createPillLayout = (function()
    local tooltipWidth = "RebornPillWidth"
    local displayOrder = "RebornPillOrder"
    local tooltipGap = 8

    return function(parent, gui, viewportSize, pillHeight, onPosition)
        local watched = {}
        local destroyed = false
        local queued = false
        local position

        local function entries()
            local result = {}
            for _, child in ipairs(parent:GetChildren()) do
                local width = child:GetAttribute(tooltipWidth)
                local order = child:GetAttribute(displayOrder)
                if child:IsA("ScreenGui") and type(width) == "number" and width > 0 and type(order) == "number" then
                    table.insert(result, {
                        gui = child,
                        width = width,
                        order = order,
                        height = child:GetAttribute("RebornPillHeight") or pillHeight,
                    })
                end
            end
            table.sort(result, function(a, b)
                if a.order == b.order then
                    return a.gui.Name < b.gui.Name
                end
                return a.order < b.order
            end)
            return result
        end

        local function refresh()
            if destroyed or gui.Parent ~= parent or (gui:GetAttribute(tooltipWidth) or 0) <= 0 then
                return
            end
            local active = entries()
            local limit = math.max(1, viewportSize().X - tooltipGap * 2)
            local first, y = 1, 14
            while first <= #active do
                local last, total = first, active[first].width
                while last < #active do
                    local extra = active[last + 1].width + tooltipGap
                    if total + extra > limit then
                        break
                    end
                    total = total + extra
                    last = last + 1
                end
                local x = -total / 2
                local rowHeight = 0
                for index = first, last do
                    local item = active[index]
                    rowHeight = math.max(rowHeight, item.height)
                    if item.gui == gui then
                        local nextPosition = UDim2.new(0.5, x + item.width / 2, 0, y)
                        if nextPosition ~= position then
                            position = nextPosition
                            onPosition(position)
                        end
                        return
                    end
                    x = x + item.width + tooltipGap
                end
                first = last + 1
                y = y + rowHeight + tooltipGap
            end
        end

        local function schedule()
            if destroyed or queued then
                return
            end
            queued = true
            task.defer(function()
                queued = false
                refresh()
            end)
        end

        local function watch(child)
            if watched[child] or not child:IsA("ScreenGui") then
                return
            end
            watched[child] = {
                child:GetAttributeChangedSignal(tooltipWidth):Connect(schedule),
                child:GetAttributeChangedSignal(displayOrder):Connect(schedule),
                child:GetAttributeChangedSignal("RebornPillHeight"):Connect(schedule),
            }
        end

        for _, child in ipairs(parent:GetChildren()) do
            watch(child)
        end
        local added = parent.ChildAdded:Connect(function(child)
            watch(child)
            schedule()
        end)
        local removed = parent.ChildRemoved:Connect(function(child)
            if watched[child] then
                for _, connection in ipairs(watched[child]) do
                    connection:Disconnect()
                end
                watched[child] = nil
            end
            schedule()
        end)

        local function setWidth(width)
            if destroyed then
                return
            end
            local previous = gui:GetAttribute(tooltipWidth) or 0
            if previous <= 0 and width > 0 then
                local order = 0
                for _, item in ipairs(entries()) do
                    order = math.max(order, item.order)
                end
                gui:SetAttribute(displayOrder, order + 1)
                position = nil
            end
            if previous ~= width then
                gui:SetAttribute(tooltipWidth, width)
            end
            if width > 0 then
                refresh()
            else
                position = nil
            end
        end

        local function destroy()
            if destroyed then
                return
            end
            destroyed = true
            added:Disconnect()
            removed:Disconnect()
            for _, connections in pairs(watched) do
                for _, connection in ipairs(connections) do
                    connection:Disconnect()
                end
            end
            table.clear(watched)
            if gui.Parent then
                gui:SetAttribute(tooltipWidth, 0)
            end
        end

        return { SetWidth = setWidth, Refresh = refresh, Destroy = destroy }
    end
end)()
local createWindowChrome = (function()
    return function(core, themeModule, icons)
        local geometry = themeModule.Geometry
        local createInstance = core.New
        local corner = core.corner
        local tween = core.tween
        local icon = icons.Create

        local function captions(cluster, faceCorner, theme, connect)
            local function sharedCaption(x, iconName, isClose)
                local b = createInstance("TextButton", {
                    Position = UDim2.fromOffset(x, 0),
                    Size = UDim2.new(0, geometry.WinBtn, 1, 0),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    Text = "",
                    AutoButtonColor = false,
                    Parent = cluster,
                })
                local extension = isClose and 2 * math.max(geometry.WindowRadius, geometry.PillH / 2 + 1) or 0
                local highlight = createInstance("Frame", {
                    Position = UDim2.fromOffset(-extension, 0),
                    Size = UDim2.new(1, extension, 1, extension),
                    BackgroundColor3 = theme:Slot(isClose and "Error" or "Text"),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Parent = b,
                })
                if isClose then
                    local highlightCorner = corner(highlight, faceCorner.CornerRadius.Offset)
                    connect(faceCorner:GetPropertyChangedSignal("CornerRadius"), function()
                        highlightCorner.CornerRadius = faceCorner.CornerRadius
                    end)
                end
                local ic = icon(b, iconName, 18, theme.TextFaint)
                ic.Position = UDim2.new(0.5, -9, 0.5, -9)
                ic.ZIndex = 2
                b.MouseEnter:Connect(function()
                    tween(ic, 0.1, { ImageColor3 = isClose and Color3.new(1, 1, 1) or theme.Text })
                    tween(highlight, 0.1, { BackgroundTransparency = isClose and 0 or 0.88 })
                end)
                b.MouseLeave:Connect(function()
                    tween(ic, 0.1, { ImageColor3 = theme.TextFaint })
                    tween(highlight, 0.1, { BackgroundTransparency = 1 })
                end)
                return b, ic
            end

            return sharedCaption
        end

        local function panelDivider(theme, backgroundHost, connect, parent, name, position, size, rotation)
            local divider = createInstance("Frame", {
                Name = name,
                Position = position,
                Size = size,
                BackgroundColor3 = theme:Slot("Text"),
                BackgroundTransparency = 0.925,
                BorderSizePixel = 0,
                Parent = parent,
            })
            createInstance("UIGradient", {
                Rotation = rotation,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(0.14, 0),
                    NumberSequenceKeypoint.new(0.86, 0),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = divider,
            })
            local function refreshDivider()
                divider.BackgroundTransparency = backgroundHost:GetAttribute("HasBackground") and 0.855 or 0.925
            end
            connect(backgroundHost:GetAttributeChangedSignal("HasBackground"), refreshDivider)
            refreshDivider()
            return divider
        end

        return { Captions = captions, Divider = panelDivider }
    end
end)()
local createWindowTabs = (function()
    return function(core, themeModule, state, theme, elements, connect, getWindow, getWidth)
        local UserInputService = core.UserInputService
        local fonts = themeModule.Fonts
        local geometry = themeModule.Geometry
        local rnd = core.rnd
        local clamp = core.clamp
        local tween = core.tween
        local killTween = core.killTween
        local measureText = core.measureText
        local bodyGroup = elements.bodyGroup
        local content = elements.content
        local header = elements.header
        local mobileHeader = elements.mobileHeader
        local mobileHolder = elements.mobileHolder
        local mobileTitle = elements.mobileTitle
        local segmentIndicator = elements.segmentIndicator
        local sidebar = elements.sidebar
        local sidebarDivider = elements.sidebarDivider
        local tabLayout = elements.tabLayout
        local tabScroller = elements.tabScroller
        local tabsHolder = elements.tabsHolder
        local tabTop = elements.tabTop
        local tabBottom = elements.tabBottom
        local segmentTargetX
        local segmentTargetWidth
        local segmentUpdateTask
        local suppressionTask
        local segmentDragInput
        local segmentDragOrigin
        local segmentDragOffset
        local segmentDragCenter
        local segmentDragMoved = false
        local segmentPreviewTab

        local function resetSegmentDrag()
            segmentDragInput = nil
            segmentDragOrigin = nil
            segmentDragOffset = nil
            segmentDragCenter = nil
            segmentDragMoved = false
            segmentPreviewTab = nil
            state.mobileSegmentDragging = false
            segmentTargetX, segmentTargetWidth = nil, nil
        end

        local function tabGeometry(tab)
            if not tab or not tab.Button or not tab.Button.Parent then
                return nil
            end
            local button = tab.Button
            local scale = math.max(0.01, state.scale or 1)
            local width = button.AbsoluteSize.X / scale
            if width <= 0 then
                width = button.Size.X.Offset
            end
            if width <= 0 then
                return nil
            end
            local offset = (button.AbsolutePosition.X - tabsHolder.AbsolutePosition.X) / scale
            if tabsHolder.AbsoluteSize.X <= 0 then
                offset = button.Position.X.Offset
            end
            return tabsHolder.Position.X.Offset + offset, width
        end

        local function syncSegmentIndicator(animated)
            if state.deviceMode ~= "mobile" then
                segmentIndicator.Visible = false
                segmentTargetX, segmentTargetWidth = nil, nil
                return
            end
            if state.mobileSegmentDragging then
                return
            end
            local x, width = tabGeometry(state.activeTab)
            if not x or width <= 0 then
                return
            end
            local scrollX = tabScroller.CanvasPosition.X
            local visibleWidth = tabScroller.AbsoluteSize.X / math.max(0.01, state.scale)
            if x < scrollX or x + width > scrollX + visibleWidth then
                segmentIndicator.Visible = false
                segmentTargetX, segmentTargetWidth = nil, nil
                return
            end
            if
                segmentIndicator.Visible
                and segmentTargetX
                and math.abs(segmentTargetX - x) < 0.5
                and math.abs(segmentTargetWidth - width) < 0.5
            then
                return
            end
            local targetPosition = UDim2.fromOffset(rnd(x), 4)
            local targetSize = UDim2.fromOffset(rnd(width), 40)
            local wasVisible = segmentIndicator.Visible
            segmentTargetX, segmentTargetWidth = x, width
            segmentIndicator.Visible = true
            if animated and wasVisible then
                tween(segmentIndicator, 0.30, {
                    Position = targetPosition,
                    Size = targetSize,
                }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
            else
                killTween(segmentIndicator, "Position")
                killTween(segmentIndicator, "Size")
                segmentIndicator.Position = targetPosition
                segmentIndicator.Size = targetSize
            end
        end

        local function queueSegmentUpdate()
            if segmentUpdateTask then
                return
            end
            segmentUpdateTask = task.defer(function()
                segmentUpdateTask = nil
                if not state.destroyed then
                    syncSegmentIndicator(true)
                end
            end)
        end

        local function updateTabCanvas()
            local window = getWindow()
            local windowWidth = getWidth()
            if state.deviceMode == "mobile" then
                local count, width = 0, 0
                for _, tab in ipairs(state.tabs) do
                    if tab.Button.Visible then
                        count += 1
                        width += tab._mobileWidth or tab.Button.Size.X.Offset
                    end
                end
                width += math.max(0, count - 1) * tabLayout.Padding.Offset

                local margin = 14
                local titleWidth = math.min(
                    math.ceil(measureText(mobileTitle.Text, mobileTitle.TextSize, mobileTitle.FontFace))
                        + (state.titleIcon and state.titleIcon.Space or 0),
                    math.max(0, math.floor(windowWidth * 0.24))
                )
                mobileHolder.Size = UDim2.fromOffset(titleWidth, 60)
                local left = margin + titleWidth + 12
                local right = windowWidth - margin
                if window and window.SearchBox then
                    local search = window.SearchContainer
                    local fieldWidth = math.min(math.clamp(rnd(windowWidth * 0.24), 96, 156), right - left - 84)
                    search.Visible = fieldWidth >= 90
                    if search.Visible then
                        search.Size = UDim2.fromOffset(fieldWidth, 34)
                        right -= fieldWidth + 10
                    end
                end
                local available = math.max(0, right - left)
                local trim = math.min(12, math.max(0, math.ceil((width + 8 - available) / math.max(count, 1))))
                for _, tab in ipairs(state.tabs) do
                    if tab.Button.Visible and tab._mobileWidth then
                        local size = UDim2.fromOffset(tab._mobileWidth - trim, 40)
                        if tab.Button.Size ~= size then
                            tab.Button.Size = size
                        end
                        width -= trim
                    end
                end
                tabsHolder.Size = UDim2.fromOffset(width, 40)
                local pillWidth = count > 0 and math.min(width + 8, available) or 0
                local centeredX = (windowWidth - pillWidth) / 2
                local pillX = math.max(left, math.min(centeredX, right - pillWidth))
                tabScroller.Position = UDim2.fromOffset(rnd(pillX), 6)
                tabScroller.Size = UDim2.fromOffset(rnd(pillWidth), 48)
                tabScroller.CanvasSize = UDim2.fromOffset(width + 8, 0)
                tabScroller.Visible = count > 0

                local scrollable = width + 8 > pillWidth + 0.5
                if not state.mobileSegmentDragging then
                    tabScroller.ScrollingEnabled = scrollable
                end
                if not scrollable then
                    killTween(tabScroller, "CanvasPosition")
                    tabScroller.CanvasPosition = Vector2.new(0, 0)
                end
                queueSegmentUpdate()
            else
                local scale = math.max(0.01, state.scale)
                local height = rnd(tabLayout.AbsoluteContentSize.Y / scale)
                local total = rnd(sidebar.AbsoluteSize.Y / scale)
                local available = math.max(0, total - tabTop - tabBottom)
                local overflow = height > available
                local viewport = available
                if overflow and available >= geometry.TabH then
                    local gap = tabLayout.Padding.Offset
                    local rows = math.floor((available + gap) / (geometry.TabH + gap))
                    viewport = rows * (geometry.TabH + gap) - gap
                end
                local top = tabTop + rnd((available - viewport) / 2)
                tabScroller.Position = UDim2.fromOffset(0, top)
                tabScroller.Size = UDim2.new(1, -2, 0, viewport)
                local offset = clamp(rnd((total - height) / 2) - top, 0, math.max(0, viewport - height))
                tabsHolder.Position = UDim2.fromOffset(10, offset)
                tabsHolder.Size = UDim2.new(1, -18, 0, height)
                tabScroller.CanvasSize = UDim2.fromOffset(0, overflow and height or 0)
                tabScroller.ScrollingEnabled = overflow
                tabScroller.ScrollBarThickness = overflow and 3 or 0
                if not overflow then
                    killTween(tabScroller, "CanvasPosition")
                    tabScroller.CanvasPosition = Vector2.zero
                end
            end
        end

        local function styleMobileTab(tab)
            local button = tab.Button
            local width =
                math.max(84, math.min(220, math.ceil(measureText(tostring(tab.Name or "Tab"), 16, fonts.Semibold)) + 36))
            tab.Compact = false
            tab._mobileWidth = width
            tab:SetTooltip(tab.Tooltip)
            button.Text = tostring(tab.Name or "Tab")
            button.Size = UDim2.fromOffset(width, 40)
            button.TextSize = 16
            button.ZIndex = 4
            button.BackgroundTransparency = 1
            button.TextXAlignment = Enum.TextXAlignment.Center
            for _, child in ipairs(button:GetChildren()) do
                if child:IsA("ImageLabel") then
                    child.Visible = false
                elseif child:IsA("UIPadding") then
                    child.PaddingLeft = UDim.new(0, 10)
                    child.PaddingRight = UDim.new(0, 10)
                end
            end
            local pagePadding = tab.Page:FindFirstChildOfClass("UIPadding")
            if pagePadding then
                pagePadding.PaddingTop = UDim.new(0, 8)
                pagePadding.PaddingBottom = UDim.new(0, 12)
                pagePadding.PaddingLeft = UDim.new(0, 12)
                pagePadding.PaddingRight = UDim.new(0, 12)
            end
        end

        local function applyMobileLayout()
            local window = getWindow()
            window.SidebarCompacted = false
            header.Visible = false
            mobileHeader.Visible = true
            bodyGroup.Position = UDim2.fromOffset(0, 60)
            bodyGroup.Size = UDim2.new(1, 0, 1, -60)
            sidebar.Visible = false
            sidebarDivider.Visible = false
            if window.SearchBox then
                local search = window.SearchContainer
                search.Parent = mobileHeader
                search.Position = UDim2.new(1, -14, 0.5, 0)
                search.ZIndex = 26
            end
            tabScroller.Parent = mobileHeader
            tabScroller.ZIndex = 25
            tabScroller.BackgroundColor3 = theme.Overlay
            tabScroller.BackgroundTransparency = 0
            tabScroller.ScrollingDirection = Enum.ScrollingDirection.X
            tabScroller.ScrollBarThickness = 0
            tabsHolder.Position = UDim2.fromOffset(4, 4)
            tabLayout.FillDirection = Enum.FillDirection.Horizontal
            tabLayout.Padding = UDim.new(0, 0)
            content.Position = UDim2.fromOffset(0, 0)
            content.Size = UDim2.fromScale(1, 1)
            for _, tab in ipairs(state.tabs) do
                styleMobileTab(tab)
                tab._setActive(tab == state.activeTab)
            end
            updateTabCanvas()
            queueSegmentUpdate()
        end

        local function bindNavigation()
            state.onTabSelected = function(tab)
                local window = getWindow()
                window.ActiveTab = tab
                tab:UpdateTabInfo()
                syncSegmentIndicator(true)
                if state.deviceMode ~= "mobile" then
                    if tabScroller.ScrollingEnabled then
                        local scale = math.max(0.01, state.scale)
                        local top = (tab.Button.AbsolutePosition.Y - tabsHolder.AbsolutePosition.Y) / scale
                        local height = tabScroller.AbsoluteSize.Y / scale
                        local lower = top + tab.Button.AbsoluteSize.Y / scale - height
                        local current = tabScroller.CanvasPosition.Y
                        local goal = clamp(current, math.min(lower, top), top)
                        goal = clamp(goal, 0, math.max(0, tabScroller.CanvasSize.Y.Offset - height))
                        killTween(tabScroller, "CanvasPosition")
                        if state.motion == false then
                            tabScroller.CanvasPosition = Vector2.new(0, goal)
                        elseif math.abs(goal - current) > 1 then
                            tween(tabScroller, 0.18, { CanvasPosition = Vector2.new(0, goal) })
                        end
                    end
                    return
                end
                local x, width = tabGeometry(tab)
                if not x then
                    return
                end
                local visibleWidth = tabScroller.AbsoluteSize.X / math.max(0.01, state.scale)
                local current = tabScroller.CanvasPosition.X
                local target = current
                if x < current + 4 then
                    target = x - 4
                elseif x + width > current + visibleWidth - 4 then
                    target = x + width - visibleWidth + 4
                end
                target = clamp(target, 0, math.max(0, tabScroller.CanvasSize.X.Offset - visibleWidth))
                if math.abs(target - current) > 1 then
                    tween(tabScroller, 0.30, {
                        CanvasPosition = Vector2.new(target, 0),
                    }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
                end
            end
        end

        local function nearestSegment(center)
            local closest, nearestDistance
            for _, tab in ipairs(state.tabs) do
                local x, width = tabGeometry(tab)
                if x and width > 0 then
                    local distance = math.abs(x + width / 2 - center)
                    if not nearestDistance or distance < nearestDistance then
                        closest, nearestDistance = tab, distance
                    end
                end
            end
            return closest
        end

        local function segmentPosition(input)
            return (input.Position.X - tabScroller.AbsolutePosition.X) / math.max(0.01, state.scale)
                + tabScroller.CanvasPosition.X
        end

        local function segmentWidthAt(center)
            local previousCenter
            local previousWidth
            for _, tab in ipairs(state.tabs) do
                local x, width = tabGeometry(tab)
                if x and width > 0 then
                    local midpoint = x + width / 2
                    if previousCenter and center <= midpoint then
                        local distance = math.max(1, midpoint - previousCenter)
                        local progress = clamp((center - previousCenter) / distance, 0, 1)
                        return previousWidth + (width - previousWidth) * progress
                    end
                    previousCenter, previousWidth = midpoint, width
                end
            end
            return previousWidth or 0
        end

        state.onMobileSegmentPress = function(tab, input)
            if
                state.deviceMode ~= "mobile"
                or state.deviceTransitioning
                or state.closed
                or state.min
                or state.destroyed
                or tab ~= state.activeTab
                or segmentDragInput
                or tabScroller.ScrollingEnabled
            then
                return
            end
            if
                input.UserInputType ~= Enum.UserInputType.Touch
                and input.UserInputType ~= Enum.UserInputType.MouseButton1
            then
                return
            end
            local x, width = tabGeometry(tab)
            if not x or width <= 0 then
                return
            end
            segmentDragInput = input
            segmentDragOrigin = input.Position.X
            segmentDragOffset = segmentPosition(input) - (x + width / 2)
            segmentDragCenter = x + width / 2
            segmentDragMoved = false
            segmentPreviewTab = tab
            tabScroller.ScrollingEnabled = false
        end

        local function segmentMove(input)
            if not segmentDragInput or state.deviceMode ~= "mobile" then
                return
            end
            if segmentDragInput.UserInputType == Enum.UserInputType.Touch then
                if input ~= segmentDragInput then
                    return
                end
            elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
                return
            end
            if not segmentDragMoved and math.abs(input.Position.X - segmentDragOrigin) <= 6 then
                return
            end
            segmentDragMoved = true
            state.mobileSegmentDragging = true
            segmentTargetX, segmentTargetWidth = nil, nil
            killTween(segmentIndicator, "Position")
            killTween(segmentIndicator, "Size")

            local first = state.tabs[1]
            local last = state.tabs[#state.tabs]
            local firstX, firstWidth = tabGeometry(first)
            local lastX, lastWidth = tabGeometry(last)
            if not firstX or not lastX then
                return
            end
            local desired = segmentPosition(input) - segmentDragOffset
            segmentDragCenter = clamp(desired, firstX + firstWidth / 2, lastX + lastWidth / 2)
            local nearest = nearestSegment(segmentDragCenter)
            if not nearest then
                return
            end
            local width = segmentWidthAt(segmentDragCenter)
            segmentIndicator.Position = UDim2.fromOffset(rnd(segmentDragCenter - width / 2), 4)
            segmentIndicator.Size = UDim2.fromOffset(rnd(width), 40)
            if nearest ~= segmentPreviewTab then
                segmentPreviewTab = nearest
                for _, item in ipairs(state.tabs) do
                    item._setActive(item == nearest)
                end
            end
        end

        local function endSegmentDrag(input)
            if not segmentDragInput then
                return
            end
            local original = segmentDragInput
            if original.UserInputType == Enum.UserInputType.Touch then
                if input ~= original then
                    return
                end
            elseif input.UserInputType ~= Enum.UserInputType.MouseButton1 then
                return
            end
            local moved = segmentDragMoved
            local selected = moved and nearestSegment(segmentDragCenter) or state.activeTab
            resetSegmentDrag()
            tabScroller.ScrollingEnabled = tabScroller.CanvasSize.X.Offset > tabScroller.Size.X.Offset + 0.5
            if moved then
                state.mobileSuppressTabActivation = true
                if suppressionTask then
                    task.cancel(suppressionTask)
                end
                suppressionTask = task.delay(0.1, function()
                    suppressionTask = nil
                    state.mobileSuppressTabActivation = false
                end)
            end
            if moved and selected and selected ~= state.activeTab then
                selected:Select()
            else
                for _, item in ipairs(state.tabs) do
                    item._setActive(item == state.activeTab)
                end
                syncSegmentIndicator(moved)
            end
        end

        local function bindInput()
            connect(UserInputService.InputChanged, segmentMove)
            connect(UserInputService.InputEnded, endSegmentDrag)
            connect(UserInputService.WindowFocusReleased, function()
                if not segmentDragInput then
                    return
                end
                resetSegmentDrag()
                tabScroller.ScrollingEnabled = tabScroller.CanvasSize.X.Offset > tabScroller.Size.X.Offset + 0.5
                for _, tab in ipairs(state.tabs) do
                    tab._setActive(tab == state.activeTab)
                end
                syncSegmentIndicator(true)
            end)
        end

        local function destroy()
            resetSegmentDrag()
            state.mobileSuppressTabActivation = false
            if segmentUpdateTask then
                task.cancel(segmentUpdateTask)
                segmentUpdateTask = nil
            end
            if suppressionTask then
                task.cancel(suppressionTask)
                suppressionTask = nil
            end
        end

        connect(tabScroller:GetPropertyChangedSignal("CanvasPosition"), function()
            if state.deviceMode == "mobile" then
                syncSegmentIndicator(false)
            end
        end)
        connect(tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"), updateTabCanvas)
        connect(sidebar:GetPropertyChangedSignal("AbsoluteSize"), function()
            if state.deviceMode ~= "mobile" then
                updateTabCanvas()
            end
        end)
        connect(mobileHeader:GetPropertyChangedSignal("AbsoluteSize"), function()
            if state.deviceMode == "mobile" then
                updateTabCanvas()
            end
        end)
        updateTabCanvas()

        return {
            UpdateCanvas = updateTabCanvas,
            StyleMobile = styleMobileTab,
            ApplyMobileLayout = applyMobileLayout,
            BindNavigation = function()
                bindNavigation()
                bindInput()
            end,
            Destroy = destroy,
        }
    end
end)()
local createWindow = (function()
    return function(
        reborn,
        core,
        themeModule,
        icons,
        notifications,
        components,
        attachConfig,
        createNavigation,
        createPopovers,
        createLifecycle,
        createInput,
        createComponentContext,
        bindKeybinds,
        createTooltip,
        createPillLayout,
        createWindowTabs,
        createWindowChrome
    )
        local fonts = themeModule.Fonts
        local geometry = themeModule.Geometry
        local icon = icons.Create
        local buildToastLayer = notifications.Build
        local normNotify = notifications.Normalize
        local UserInputService = core.UserInputService
        local rnd = core.rnd
        local clamp = core.clamp
        local createInstance = core.New
        local corner = core.corner
        local list = core.list
        local tween = core.tween
        local killTween = core.killTween
        local completed = core.completed
        local measureText = core.measureText
        local resolveParent = core.resolveParent
        local randomName = core.randomName
        local nextOrder = core.nextOrder
        local protectGui = core.protectGui

        local chrome = createWindowChrome(core, themeModule, icons)
        local captions = chrome.Captions

        local createDeviceSelector = components.DeviceSelector(core, themeModule, icon, captions)

        function reborn:CreateWindow(config, previous)
            config = table.clone(config or {})
            local inheritedMode = previous and table.find(reborn._windows, previous) and previous.DeviceMode

            if typeof(config.Size) == "UDim2" then
                config.Size = Vector2.new(config.Size.X.Offset, config.Size.Y.Offset)
            end
            local theme = themeModule.Create(config.Theme)

            local parent, viaHidden = resolveParent(config)

            local gui = createInstance("ScreenGui", {
                Name = randomName(),
                ResetOnSpawn = false,
                IgnoreGuiInset = true,
                ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
                DisplayOrder = nextOrder(),
            })
            gui:SetAttribute("RebornPillOrder", 0)
            gui:SetAttribute("RebornPillWidth", 0)
            if not viaHidden then
                protectGui(gui)
            end
            gui.Parent = parent

            local connections = {}

            local function connect(signal, callback)
                local connection = signal:Connect(callback)
                table.insert(connections, connection)
                return connection
            end

            local inputRouter = createInput(UserInputService, connect)

            local camera = workspace.CurrentCamera or workspace:FindFirstChildOfClass("Camera")
            local autoScale = config.AutoScale == true
            local refreshDisplay = function() end
            local minimumLogicalWidth = geometry.Sidebar
                + 1
                + geometry.ContentPadS * 2
                + math.max(
                    geometry.FieldW * 2 + geometry.GridGap,
                    geometry.FieldW + geometry.RowPad * 2 + geometry.ControlGap
                )
            local minimumLogicalHeight = geometry.Header
                + geometry.ContentPadT
                + geometry.ContentPadB
                + 2
                    * (geometry.SectionHeadH + geometry.SectionHeadGap + geometry.SliderH + geometry.RowH + geometry.RowGap)
            local designWidth =
                clamp(config.Size and config.Size.X or geometry.WindowMaxW, minimumLogicalWidth, geometry.WindowMaxW)
            local designHeight =
                clamp(config.Size and config.Size.Y or geometry.WindowMaxH, minimumLogicalHeight, geometry.WindowMaxH)

            local function physicalViewportSize()
                if gui.AbsoluteSize.X > 0 and gui.AbsoluteSize.Y > 0 then
                    return gui.AbsoluteSize
                end
                local current = workspace.CurrentCamera or camera
                if current and current.ViewportSize.X > 0 and current.ViewportSize.Y > 0 then
                    return current.ViewportSize
                end
                return Vector2.new(1920, 1080)
            end

            local function fitScale(viewport, width, height)
                if width <= viewport.X * 0.98 and height <= viewport.Y * 0.93 then
                    return 1
                end
                return math.max(
                    0.01,
                    math.min(1, viewport.X * 0.96 / math.max(1, width), viewport.Y * 0.88 / math.max(1, height))
                )
            end

            local GuiService = game:GetService("GuiService")

            local function safeArea()
                local topLeft, bottomRight = GuiService:GetGuiInset()
                return topLeft, bottomRight
            end

            local function mobileDimensions(physical)
                local topLeft, bottomRight = safeArea()
                local availableWidth = math.max(2, physical.X - topLeft.X - bottomRight.X - 24)
                local availableHeight = math.max(2, physical.Y - topLeft.Y - bottomRight.Y - 24)
                local landscape = physical.X >= physical.Y
                local width = math.min(geometry.MobileWindowMaxW, availableWidth, physical.X * (landscape and 0.70 or 0.90))
                local height = math.min(
                    geometry.MobileWindowMaxH,
                    availableHeight,
                    physical.Y * (landscape and 0.78 or 0.70),
                    width * 0.70
                )
                return math.max(2, math.floor(width)), math.max(2, math.floor(height))
            end

            local function mobilePosition(physical, width, height, desiredX, desiredY)
                local topLeft = safeArea()
                local right = math.max(0, physical.X - width)
                local bottom = math.max(0, physical.Y - height)
                local centeredX = (physical.X - width) / 2
                local initialY = math.min(topLeft.Y + 12, bottom)
                return UDim2.fromOffset(
                    rnd(clamp(desiredX or centeredX, 0, right)),
                    rnd(clamp(desiredY or initialY, 0, bottom))
                )
            end

            local lastViewport = physicalViewportSize()
            local displayScale = autoScale and fitScale(lastViewport, designWidth, designHeight) or 1
            local root = createInstance("Frame", {
                Name = "DisplayRoot",
                Size = UDim2.fromScale(1 / displayScale, 1 / displayScale),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = gui,
            })
            local scaler = createInstance("UIScale", { Scale = displayScale, Parent = root })

            local function viewportSize()
                return physicalViewportSize() / displayScale
            end

            local function sizeBounds()
                local viewport = viewportSize()
                local maxWidth = math.min(geometry.WindowMaxW, viewport.X * 0.96)
                local maxHeight = math.min(geometry.WindowMaxH, viewport.Y * 0.88)
                return math.min(maxWidth, minimumLogicalWidth),
                    math.min(maxHeight, minimumLogicalHeight),
                    maxWidth,
                    maxHeight
            end

            local function computeSize()
                local viewport = viewportSize()
                local width = math.floor(math.min(designWidth, geometry.WindowMaxW, viewport.X * 0.96) / 2) * 2
                local height = math.floor(math.min(designHeight, geometry.WindowMaxH, viewport.Y * 0.88) / 2) * 2
                return math.max(2, width), math.max(2, height)
            end
            local windowWidth, windowHeight = computeSize()

            local state = {
                scale = displayScale,
                rootScale = displayScale,
                contentScale = 1,
                deviceSelectionPending = true,
                deviceTransitioning = false,
                deviceMode = nil,
                dragged = false,
                min = false,
                closed = false,
                listening = nil,
                openPops = {},
                keybinds = {},
                mobileGui = gui,
                mobileViewport = physicalViewportSize,
                mobileSafeArea = safeArea,
                mobileControlSerial = 0,
                mobileControlsReady = false,
                searchRows = {},
                sections = {},
                tabs = {},
                library = reborn,
                controls = #reborn._windows == 0 and reborn.Options or {},
                toggles = #reborn._windows == 0 and reborn.Toggles or {},
                elements = {},
            }

            local window = nil

            local windowFrame = createInstance("Frame", {
                Name = randomName(),
                Size = UDim2.new(0, windowWidth, 0, windowHeight),
                BackgroundColor3 = theme.Surface,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = root,
            })
            local windowFade = core.fade(windowFrame)
            local confirmFade, settleConfirm
            local winCorner = corner(windowFrame, geometry.WindowRadius)
            local windowFace = createInstance("Frame", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = windowFrame,
            })
            local faceCorner = corner(windowFace, geometry.WindowRadius)
            local backgroundHost = createInstance("CanvasGroup", {
                Name = "BackgroundHost",
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = windowFace,
            })
            corner(backgroundHost, geometry.WindowRadius)

            local interfaceLayer = createInstance("Frame", {
                Name = "InterfaceLayer",
                ZIndex = 2,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = windowFace,
            })
            local interfaceScaler = createInstance("UIScale", { Scale = 1, Parent = interfaceLayer })
            local function resizeInterface()
                state.contentScale = 1
                state.rootScale = displayScale
                state.scale = displayScale
                interfaceLayer.Size = UDim2.fromOffset(windowWidth, windowHeight)
                interfaceScaler.Scale = 1
                if window and window.SetSidebarWidth and not state.min and not window.SidebarCompacted then
                    window:SetSidebarWidth(window:GetSidebarWidth())
                end
            end
            resizeInterface()

            local function recenter()
                if state.dragged or state.closed or state.min or state.restoring then
                    return
                end
                killTween(windowFrame, "Position")
                local v = viewportSize()
                windowFrame.Position = UDim2.new(0, rnd(v.X / 2 - windowWidth / 2), 0, rnd(v.Y / 2 - windowHeight / 2))
            end
            recenter()
            do
                local tx, ty = windowFrame.Position.X.Offset, windowFrame.Position.Y.Offset
                windowFrame.Position = UDim2.new(0, tx, 0, ty + 14)
                tween(windowFrame, 0.38, {
                    Position = UDim2.new(0, tx, 0, ty),
                }, Enum.EasingStyle.Quint)
            end

            if camera then
                connect(camera:GetPropertyChangedSignal("ViewportSize"), function()
                    refreshDisplay()
                end)
            end

            local header = createInstance("Frame", {
                Size = UDim2.new(1, 0, 0, geometry.Header),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 20,
                Parent = interfaceLayer,
            })
            chrome.Divider(
                theme,
                backgroundHost,
                connect,
                header,
                "HeaderDivider",
                UDim2.new(0, 14, 1, -1),
                UDim2.new(1, -28, 0, 1),
                0
            )

            local clusterW = geometry.WinBtn * 2

            local dragZone = createInstance("Frame", {
                Position = UDim2.new(0, geometry.HeaderPad, 0, 0),
                Size = UDim2.new(1, -geometry.HeaderPad - clusterW, 0, geometry.Header),
                BackgroundTransparency = 1,
                Parent = header,
            })
            local titleLabel = createInstance("TextLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.new(0, 0, 0, 16),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                FontFace = fonts.Semibold,
                TextSize = 14,
                TextColor3 = theme:Slot("Text"),
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = tostring(config.Title or "Reborn"),
                Parent = dragZone,
            })

            local cluster = createInstance("Frame", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.new(0, clusterW, 0, geometry.Header),
                BackgroundTransparency = 1,
                Parent = header,
            })

            local captionButton = captions(cluster, faceCorner, theme, connect)
            local minimizeButton, minimizeIcon = captionButton(0, "minus", false)
            local plusIcon = icon(minimizeButton, "plus", 18, theme.TextFaint)
            plusIcon.Position = UDim2.new(0.5, -9, 0.5, -9)
            plusIcon.ZIndex = 2
            plusIcon.Visible = false
            local closeButton = captionButton(geometry.WinBtn, "x", true)

            state.titleIcon = components.TitleIcon(core, icons, components, state, theme, config)
            local mobileHeader = createInstance("Frame", {
                Name = "MobileHeader",
                Size = UDim2.new(1, 0, 0, 60),
                BackgroundTransparency = 1,
                Visible = false,
                ZIndex = 22,
                Parent = interfaceLayer,
            })
            chrome.Divider(
                theme,
                backgroundHost,
                connect,
                mobileHeader,
                "HeaderDivider",
                UDim2.new(0, 14, 1, -1),
                UDim2.new(1, -28, 0, 1),
                0
            )
            local mobileDragZone = createInstance("Frame", {
                Position = UDim2.fromOffset(0, 0),
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Active = true,
                Parent = mobileHeader,
            })
            local mobileTitle = createInstance("TextLabel", {
                Position = UDim2.fromOffset(14, 0),
                Size = UDim2.new(1, -28, 1, 0),
                BackgroundTransparency = 1,
                FontFace = fonts.Semibold,
                TextSize = 16,
                TextColor3 = theme:Slot("Text"),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = tostring(config.Title or "Reborn"),
                Parent = mobileDragZone,
            })
            local mobileHolder = state.titleIcon and state.titleIcon:Attach(mobileTitle, 60) or mobileTitle
            local bodyGroup = createInstance("Frame", {
                Position = UDim2.new(0, 0, 0, geometry.Header),
                Size = UDim2.new(1, 0, 1, -geometry.Header),
                BackgroundTransparency = 1,
                Parent = interfaceLayer,
            })

            local sidebar = createInstance("Frame", {
                Size = UDim2.new(0, geometry.Sidebar, 1, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = bodyGroup,
            })
            local sidebarExtension = 2 * math.max(geometry.WindowRadius, geometry.PillH / 2 + 1)
            local sidebarFill = createInstance("Frame", {
                Name = "SidebarSurface",
                Position = UDim2.fromOffset(0, -sidebarExtension),
                Size = UDim2.new(1, sidebarExtension, 1, sidebarExtension),
                BackgroundColor3 = theme:Slot("Surface"),
                BorderSizePixel = 0,
                Parent = sidebar,
            })
            local sidebarCorner = corner(sidebarFill, faceCorner.CornerRadius.Offset)
            connect(backgroundHost:GetAttributeChangedSignal("HasBackground"), function()
                sidebarFill.BackgroundTransparency = backgroundHost:GetAttribute("HasBackground") and 1 or 0
            end)
            connect(faceCorner:GetPropertyChangedSignal("CornerRadius"), function()
                sidebarCorner.CornerRadius = faceCorner.CornerRadius
            end)
            local sidebarDivider = chrome.Divider(
                theme,
                backgroundHost,
                connect,
                bodyGroup,
                "SidebarDivider",
                UDim2.fromOffset(geometry.Sidebar, 12),
                UDim2.new(0, 1, 1, -24),
                90
            )

            local tabTop, tabBottom = 48, 48
            local tabScroller = createInstance("ScrollingFrame", {
                Position = UDim2.fromOffset(0, tabTop),
                Size = UDim2.new(1, -2, 1, -tabTop - tabBottom),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                ScrollBarThickness = 0,
                ScrollingEnabled = false,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                CanvasSize = UDim2.fromOffset(0, 0),
                Parent = sidebar,
            })
            corner(tabScroller, 24)
            local tabsHolder = createInstance("Frame", {
                Position = UDim2.fromOffset(10, 0),
                Size = UDim2.new(1, -20, 0, 0),
                BackgroundTransparency = 1,
                ZIndex = 3,
                Parent = tabScroller,
            })
            local tabLayout = list(tabsHolder, 3)
            local segmentIndicator = createInstance("Frame", {
                Name = "MobileSelection",
                Position = UDim2.fromOffset(4, 4),
                Size = UDim2.fromOffset(0, 40),
                BackgroundColor3 = theme:Slot("LineStrong"),
                BorderSizePixel = 0,
                Visible = false,
                ZIndex = 2,
                Parent = tabScroller,
            })
            corner(segmentIndicator, 20)
            createInstance("UIStroke", {
                Color = theme:Slot("Text"),
                Thickness = 1,
                Transparency = 0.93,
                Parent = segmentIndicator,
            })
            local content = createInstance("Frame", {
                Position = UDim2.new(0, geometry.Sidebar + 1, 0, 0),
                Size = UDim2.new(1, -(geometry.Sidebar + 1), 1, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = bodyGroup,
            })

            local tabLayoutController = createWindowTabs(
                core,
                themeModule,
                state,
                theme,
                {
                    bodyGroup = bodyGroup,
                    content = content,
                    header = header,
                    mobileHeader = mobileHeader,
                    mobileHolder = mobileHolder,
                    mobileTitle = mobileTitle,
                    segmentIndicator = segmentIndicator,
                    sidebar = sidebar,
                    sidebarDivider = sidebarDivider,
                    tabLayout = tabLayout,
                    tabScroller = tabScroller,
                    tabsHolder = tabsHolder,
                    tabTop = tabTop,
                    tabBottom = tabBottom,
                },
                connect,
                function()
                    return window
                end,
                function()
                    return windowWidth
                end
            )
            local updateTabCanvas = tabLayoutController.UpdateCanvas
            local styleMobileTab = tabLayoutController.StyleMobile
            local applyMobileLayout = tabLayoutController.ApplyMobileLayout

            local pillTitleText = tostring(config.Title or "Reborn")
            local pillTitleW = rnd(measureText(pillTitleText, 14, fonts.Semibold))
            local pillRestW = 24 + pillTitleW
            local pillColor = Color3.fromRGB(24, 24, 24)
            local pill = createInstance("TextButton", {
                Name = "MinimizedPill",
                AnchorPoint = Vector2.new(0.5, 0),
                Position = UDim2.new(0.5, 0, 0, 14),
                Size = UDim2.new(0, pillRestW, 0, geometry.PillH),
                BackgroundColor3 = pillColor,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                ClipsDescendants = true,
                Visible = false,
                ZIndex = 40,
                Parent = gui,
            })
            corner(pill, geometry.PillH / 2)
            local pillContent = createInstance("Frame", {
                AnchorPoint = Vector2.new(0.5, 0),
                Position = UDim2.new(0.5, 0, 0, 0),
                Size = UDim2.new(0, pillRestW, 1, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = pill,
            })
            local pillTitle = createInstance("TextLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.new(0, pillTitleW, 0, 18),
                BackgroundTransparency = 1,
                FontFace = fonts.Semibold,
                TextSize = 14,
                TextColor3 = Color3.fromRGB(245, 245, 245),
                TextXAlignment = Enum.TextXAlignment.Center,
                Text = pillTitleText,
                Parent = pillContent,
            })
            local morphTitle = createInstance("TextLabel", {
                Name = "MinimizedWindowTitle",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.new(1, -24, 0, 18),
                BackgroundTransparency = 1,
                FontFace = fonts.Semibold,
                TextSize = 14,
                TextColor3 = Color3.fromRGB(245, 245, 245),
                TextTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = pillTitleText,
                Visible = false,
                Active = false,
                ZIndex = 45,
                Parent = windowFace,
            })
            local pillHint = createInstance("TextLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 22 + pillTitleW, 0.5, 0),
                Size = UDim2.new(0, 0, 0, 15),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                FontFace = fonts.Regular,
                TextSize = 13,
                TextColor3 = Color3.fromRGB(245, 245, 245),
                TextTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Center,
                Text = "Click to open",
                Parent = pillContent,
            })
            local pillClear = false
            local pillHoldInput
            local blend = createInstance("NumberValue", { Parent = windowFrame })
            local function paintMorph()
                local amount = blend.Value
                windowFrame.BackgroundColor3 = theme.Surface:Lerp(pillColor, amount)
                windowFrame.BackgroundTransparency = pillClear and 0.45 * amount or 0
            end
            connect(blend.Changed, paintMorph)
            theme:Watch(windowFrame, paintMorph)
            local function setBlend(amount)
                killTween(blend, "Value")
                blend.Value = amount
                paintMorph()
            end
            local physicalPillTarget = UDim2.new(0.5, 0, 0, 14)
            local pillTarget = physicalPillTarget
            local logicalPillWidth = 0
            local morphingToPill = false
            local hoverGeneration = 0
            local mobilePillPinned
            local mobilePillDragging = false

            local function clampMobilePill(centerX, topY)
                local screen = physicalViewportSize()
                local halfWidth = pillRestW / 2
                local minX = halfWidth
                local maxX = math.max(minX, screen.X - halfWidth)
                local minY = 0
                local maxY = math.max(0, screen.Y - geometry.PillH)
                return Vector2.new(rnd(clamp(centerX, minX, maxX)), rnd(clamp(topY, minY, maxY)))
            end

            local function morphPosition(physicalWidth)
                local viewport = physicalViewportSize()
                local x = (viewport.X * physicalPillTarget.X.Scale + physicalPillTarget.X.Offset - physicalWidth / 2)
                    / displayScale
                local y = (viewport.Y * physicalPillTarget.Y.Scale + physicalPillTarget.Y.Offset) / displayScale
                return UDim2.fromOffset(x, y)
            end

            local function applyPillTarget(position)
                if state.deviceMode == "mobile" then
                    if mobilePillDragging then
                        return
                    end
                    local viewport = physicalViewportSize()
                    local center = mobilePillPinned
                        or Vector2.new(
                            viewport.X * position.X.Scale + position.X.Offset,
                            viewport.Y * position.Y.Scale + position.Y.Offset
                        )
                    if not mobilePillPinned then
                        local topLeft = safeArea()
                        center = Vector2.new(center.X, math.max(center.Y, topLeft.Y + 4))
                    end
                    center = clampMobilePill(center.X, center.Y)
                    if mobilePillPinned then
                        mobilePillPinned = center
                    end
                    position = UDim2.fromOffset(center.X, center.Y)
                end
                physicalPillTarget = position
                pillTarget = position
                if pill.Visible then
                    if pill.Position ~= position then
                        tween(pill, 0.20, { Position = position }, Enum.EasingStyle.Quint)
                    end
                else
                    pill.Position = position
                    if morphingToPill then
                        tween(windowFrame, 0.20, { Position = morphPosition(pillRestW) }, Enum.EasingStyle.Quint)
                    end
                end
            end
            local pillLayout = createPillLayout(parent, gui, physicalViewportSize, geometry.PillH, applyPillTarget)
            local function setPillWidth(width)
                logicalPillWidth = width
                gui:SetAttribute("RebornPillHeight", geometry.PillH)
                if state.deviceMode == "mobile" and mobilePillPinned and width > 0 then
                    pillLayout.SetWidth(0)
                    if not mobilePillDragging then
                        applyPillTarget(UDim2.fromOffset(mobilePillPinned.X, mobilePillPinned.Y))
                    end
                else
                    pillLayout.SetWidth(width)
                end
            end
            if camera then
                connect(camera:GetPropertyChangedSignal("ViewportSize"), function()
                    pillLayout.Refresh()
                    if morphingToPill then
                        tween(windowFrame, 0.20, { Position = morphPosition(pillRestW) }, Enum.EasingStyle.Quint)
                    end
                end)
            end

            local function snapPillRest()
                hoverGeneration = hoverGeneration + 1
                killTween(pill, "Size")
                killTween(pillContent, "Size")
                killTween(pillTitle, "Position")
                killTween(pillHint, "TextTransparency")
                killTween(pill, "BackgroundTransparency")
                killTween(pillTitle, "TextTransparency")
                pill.Size = UDim2.new(0, pillRestW, 0, geometry.PillH)
                pillContent.Size = UDim2.new(0, pillRestW, 1, 0)
                pillTitle.Position = UDim2.fromScale(0.5, 0.5)
                pillHint.TextTransparency = 1
                pill.BackgroundTransparency = pillClear and 0.45 or 0
                pillTitle.TextTransparency = pillClear and 0.4 or 0
            end

            local function configureMobilePill()
                pillTitleText = "Tap to open"
                pillTitleW = rnd(measureText(pillTitleText, 14, fonts.Semibold))
                pillRestW = 24 + pillTitleW
                pillTitle.Text = pillTitleText
                morphTitle.Text = pillTitleText
                pillTitle.TextSize = 14
                pillTitle.Size = UDim2.fromOffset(pillTitleW, 18)
                pillHint.Text = ""
                pillHint.Visible = false
                snapPillRest()
            end

            pill.MouseEnter:Connect(function()
                if state.deviceMode == "mobile" then
                    return
                end
                hoverGeneration = hoverGeneration + 1
                local generation = hoverGeneration
                if not state.min or not pill.Visible or state.destroyed then
                    return
                end
                local key = window and window.ToggleKey or config.ToggleKey
                local hint = key and ("Click or " .. tostring(key) .. " to open") or "Click to open"
                pillHint.Text = hint
                local hintWidth = rnd(measureText(hint, pillHint.TextSize, fonts.Regular))
                local w = 34 + pillTitleW + hintWidth
                if generation ~= hoverGeneration or not state.min or not pill.Visible or state.destroyed then
                    return
                end
                setPillWidth(w)
                tween(pill, 0.2, { Size = UDim2.new(0, w, 0, geometry.PillH) }, Enum.EasingStyle.Quint)
                tween(pillContent, 0.2, { Size = UDim2.new(0, w, 1, 0) }, Enum.EasingStyle.Quint)
                tween(pillTitle, 0.2, {
                    Position = UDim2.new(0, 12 + pillTitleW / 2, 0.5, 0),
                }, Enum.EasingStyle.Quint)
                tween(pillHint, 0.2, { TextTransparency = pillClear and 0.55 or 0 })
            end)
            pill.MouseLeave:Connect(function()
                if state.deviceMode == "mobile" then
                    return
                end
                hoverGeneration = hoverGeneration + 1
                if not state.min or not pill.Visible or state.destroyed then
                    return
                end
                setPillWidth(pillRestW)
                tween(pill, 0.2, { Size = UDim2.new(0, pillRestW, 0, geometry.PillH) }, Enum.EasingStyle.Quint)
                tween(pillContent, 0.2, { Size = UDim2.new(0, pillRestW, 1, 0) }, Enum.EasingStyle.Quint)
                tween(pillTitle, 0.2, {
                    Position = UDim2.fromScale(0.5, 0.5),
                }, Enum.EasingStyle.Quint)
                tween(pillHint, 0.2, { TextTransparency = 1 })
            end)

            local toastLayer

            local function beginDrag(input)
                if state.closed or state.min or state.restoring or not inputRouter.IsPointer(input) then
                    return
                end
                local start = input.Position
                local origin = windowFrame.Position
                if
                    not inputRouter.Begin(windowFrame, input, function(movement)
                        killTween(windowFrame, "Position")
                        local viewport = viewportSize()
                        local delta = (movement.Position - start) / displayScale
                        if state.deviceMode == "mobile" then
                            windowFrame.Position = mobilePosition(
                                physicalViewportSize(),
                                windowWidth,
                                windowHeight,
                                origin.X.Offset + delta.X,
                                origin.Y.Offset + delta.Y
                            )
                        else
                            local x = clamp(origin.X.Offset + delta.X, -windowWidth + 140, viewport.X - 140)
                            local y = clamp(origin.Y.Offset + delta.Y, 0, viewport.Y - geometry.Header)
                            if state.snap then
                                x, y = state.snap(x, y, viewport)
                            end
                            windowFrame.Position = UDim2.new(0, rnd(x), 0, rnd(y))
                        end
                    end)
                then
                    return
                end
                state.dragged = true
                killTween(windowFrame, "Position")
            end
            dragZone.InputBegan:Connect(beginDrag)

            local popovers = createPopovers(core, themeModule, state, root, windowFrame, connect)
            local closeAllPops = popovers.CloseAll
            local lifecycle = createLifecycle(state, popovers, inputRouter)

            local grip = createInstance("TextButton", {
                Name = "ResizeWindow",
                AnchorPoint = Vector2.new(1, 1),
                Position = UDim2.new(1, -4, 1, -4),
                Size = UDim2.new(0, 20, 0, 20),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 25,
                Parent = windowFace,
            })
            local gripIcon = icon(grip, "move-diagonal-2", 13, theme.TextFaint)
            gripIcon.Position = UDim2.new(0.5, -6.5, 0.5, -6.5)
            gripIcon.ZIndex = 26
            grip.MouseEnter:Connect(function()
                tween(gripIcon, 0.12, { ImageColor3 = theme.Text })
            end)
            grip.MouseLeave:Connect(function()
                tween(gripIcon, 0.12, { ImageColor3 = theme.TextFaint })
            end)
            grip.InputBegan:Connect(function(input)
                if state.closed or state.min or state.restoring or not inputRouter.IsPointer(input) then
                    return
                end
                local start = input.Position
                local width = windowFrame.Size.X.Offset
                local height = windowFrame.Size.Y.Offset
                if
                    not inputRouter.Begin(grip, input, function(movement)
                        local delta = (movement.Position - start) / displayScale
                        local minWidth, minHeight, maxWidth, maxHeight = sizeBounds()
                        if state.deviceMode == "mobile" then
                            local inset, edge = safeArea()
                            maxWidth =
                                math.max(2, math.min(geometry.MobileWindowMaxW, lastViewport.X - inset.X - edge.X - 24))
                            maxHeight =
                                math.max(2, math.min(geometry.MobileWindowMaxH, lastViewport.Y - inset.Y - edge.Y - 24))
                            minWidth, minHeight = math.min(300, maxWidth), math.min(210, maxHeight)
                        end
                        windowWidth = math.floor(clamp(width + delta.X, minWidth, maxWidth) / 2) * 2
                        windowHeight = math.floor(clamp(height + delta.Y, minHeight, maxHeight) / 2) * 2
                        windowFrame.Size = UDim2.fromOffset(windowWidth, windowHeight)
                        resizeInterface()
                        if state.deviceMode == "mobile" then
                            local pos = windowFrame.Position
                            windowFrame.Position =
                                mobilePosition(lastViewport, windowWidth, windowHeight, pos.X.Offset, pos.Y.Offset)
                            updateTabCanvas()
                        end
                    end)
                then
                    return
                end
                closeAllPops()
                killTween(windowFrame, "Size")
                killTween(windowFrame, "Position")
                windowWidth, windowHeight = width, height
            end)

            local morphGeneration = 0
            local headerFade = core.fade(header)
            local mobileHeaderFade = core.fade(mobileHeader)
            local bodyFade = core.fade(bodyGroup)

            local function resetMorphContent()
                headerFade.Reset()
                mobileHeaderFade.Reset()
                bodyFade.Reset()
                killTween(backgroundHost, "GroupTransparency")
                backgroundHost.Visible = true
                backgroundHost.GroupTransparency = 0
                killTween(morphTitle, "TextTransparency")
                morphTitle.Visible = false
                morphTitle.TextTransparency = 1
                header.Visible = state.deviceMode ~= "mobile"
                mobileHeader.Visible = state.deviceMode == "mobile"
                bodyGroup.Visible = true
            end

            local function fadeMorphContent(generation)
                backgroundHost.Visible = true
                local backgroundFade = tween(backgroundHost, 0.10, {
                    GroupTransparency = 1,
                }, Enum.EasingStyle.Sine)
                completed(backgroundFade, function()
                    if generation == morphGeneration and state.min and not state.destroyed then
                        backgroundHost.Visible = false
                    end
                end)
                local function fadePart(part, fade)
                    if not part.Visible then
                        return
                    end
                    fade.Play(1, 0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, function()
                        if generation == morphGeneration and state.min and not state.destroyed then
                            part.Visible = false
                        end
                    end)
                end
                fadePart(header, headerFade)
                fadePart(mobileHeader, mobileHeaderFade)
                fadePart(bodyGroup, bodyFade)
            end

            local function revealMorphContent(generation)
                if generation ~= morphGeneration or state.min or state.closed or state.destroyed then
                    return
                end
                backgroundHost.GroupTransparency = 0
                backgroundHost.Visible = true
                local function revealPart(part, fade)
                    if not part.Visible then
                        fade.Set(1)
                    end
                    part.Visible = true
                    fade.Play(0, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
                end
                if state.deviceMode == "mobile" then
                    revealPart(mobileHeader, mobileHeaderFade)
                else
                    revealPart(header, headerFade)
                end
                revealPart(bodyGroup, bodyFade)
            end

            local function setMinimized(m)
                if state.destroyed or state.min == m or state.deviceSelectionPending or state.deviceTransitioning then
                    return
                end
                if m and state.closed then
                    return
                end
                morphGeneration = morphGeneration + 1
                local generation = morphGeneration
                pillHoldInput = nil
                local wasRestoring = state.restoring
                state.restoring = not m
                state.min = m
                if state.motion == false or state.animations.ToggleWindow == false then
                    morphingToPill = false
                    killTween(windowFrame, "Position")
                    killTween(windowFrame, "Size")
                    setBlend(0)
                    setPillWidth(m and pillRestW or 0)
                    inputRouter.Cancel()
                    closeAllPops()
                    if state.listening then
                        state.listening._cancel()
                    end
                    if m then
                        state.minPos = { x = windowFrame.Position.X.Offset, y = windowFrame.Position.Y.Offset }
                        snapPillRest()
                        pill.Position = pillTarget
                    else
                        resetMorphContent()
                        windowFrame.Size = UDim2.fromOffset(windowWidth, windowHeight)
                        if state.minPos then
                            windowFrame.Position = UDim2.fromOffset(state.minPos.x, state.minPos.y)
                        end
                    end
                    state.restoring = false
                    windowFrame.Visible, windowFrame.Interactable = not m, not m
                    pill.Visible = m
                    return
                end
                if m then
                    windowFade.Reset()
                    windowFrame.Interactable = false
                    inputRouter.Cancel()
                    closeAllPops()
                    if state.listening then
                        state.listening._cancel()
                    end
                    grip.Visible = false
                    minimizeIcon.Visible = false
                    plusIcon.Visible = true
                    if not wasRestoring or not state.minPos then
                        state.minPos = { x = windowFrame.Position.X.Offset, y = windowFrame.Position.Y.Offset }
                    end
                    killTween(windowFrame, "Position")
                    killTween(windowFrame, "Size")
                    local tw = pillRestW
                    setPillWidth(pillRestW)
                    killTween(morphTitle, "TextTransparency")
                    morphTitle.Visible = false
                    morphTitle.TextTransparency = 1
                    fadeMorphContent(generation)
                    task.delay(0.06, function()
                        if generation ~= morphGeneration or not state.min or state.closed or state.destroyed then
                            return
                        end
                        morphingToPill = true
                        tween(windowFrame, 0.36, { Position = morphPosition(tw) }, Enum.EasingStyle.Quint)
                        local morph = tween(windowFrame, 0.36, {
                            Size = UDim2.fromOffset(tw / displayScale, geometry.PillH / displayScale),
                        }, Enum.EasingStyle.Quint)
                        tween(
                            winCorner,
                            0.36,
                            { CornerRadius = UDim.new(0, geometry.PillH / 2 / displayScale) },
                            Enum.EasingStyle.Quint
                        )
                        tween(
                            faceCorner,
                            0.36,
                            { CornerRadius = UDim.new(0, geometry.PillH / 2 / displayScale) },
                            Enum.EasingStyle.Quint
                        )
                        tween(blend, 0.27, { Value = 1 }, Enum.EasingStyle.Quart)
                        task.delay(0.14, function()
                            if
                                generation ~= morphGeneration
                                or not state.min
                                or state.closed
                                or state.destroyed
                                or not windowFrame.Parent
                            then
                                return
                            end
                            morphTitle.Text = pillTitleText
                            morphTitle.TextSize = 14 / displayScale
                            morphTitle.Size = UDim2.new(1, -24 / displayScale, 0, 18 / displayScale)
                            morphTitle.Visible = true
                            tween(morphTitle, 0.14, {
                                TextTransparency = pillClear and 0.4 or 0,
                            }, Enum.EasingStyle.Sine)
                        end)
                        completed(morph, function()
                            if
                                generation == morphGeneration
                                and state.min
                                and not state.destroyed
                                and windowFrame.Parent
                            then
                                morphingToPill = false
                                header.Visible = false
                                mobileHeader.Visible = false
                                bodyGroup.Visible = false
                                headerFade.Reset()
                                mobileHeaderFade.Reset()
                                bodyFade.Reset()
                                local center = windowFrame.Position.X.Offset + windowFrame.Size.X.Offset / 2
                                local y = windowFrame.Position.Y.Offset
                                killTween(windowFrame, "Position")
                                setBlend(1)
                                snapPillRest()
                                pill.Position = UDim2.new(
                                    0.5,
                                    center * displayScale - physicalViewportSize().X / 2,
                                    0,
                                    y * displayScale
                                )
                                pill.Visible = true
                                windowFrame.Visible = false
                                morphTitle.Visible = false
                                if pill.Position ~= pillTarget then
                                    tween(pill, 0.20, { Position = pillTarget }, Enum.EasingStyle.Quint)
                                end
                            end
                        end)
                    end)
                else
                    windowFrame.Interactable = false
                    local revealNow = windowFrame.Visible
                        and (header.Visible or mobileHeader.Visible)
                        and bodyGroup.Visible
                        and windowFrame.Size.Y.Offset >= windowHeight * 0.65
                    if not revealNow then
                        header.Visible = false
                        mobileHeader.Visible = false
                        bodyGroup.Visible = false
                        headerFade.Reset()
                        mobileHeaderFade.Reset()
                        bodyFade.Reset()
                    end
                    minimizeIcon.Visible = true
                    plusIcon.Visible = false
                    killTween(backgroundHost, "GroupTransparency")
                    backgroundHost.Visible = false
                    backgroundHost.GroupTransparency = 1
                    killTween(morphTitle, "TextTransparency")
                    morphTitle.Visible = false
                    morphTitle.TextTransparency = 1
                    killTween(windowFrame, "Position")
                    killTween(windowFrame, "Size")
                    local v = viewportSize()
                    morphingToPill = false
                    if not windowFrame.Visible then
                        setBlend(1)
                        local tw = pill.Size.X.Offset / displayScale
                        local screen = physicalViewportSize()
                        local center = (screen.X * pill.Position.X.Scale + pill.Position.X.Offset) / displayScale
                        local top = (screen.Y * pill.Position.Y.Scale + pill.Position.Y.Offset) / displayScale
                        windowFrame.Position = UDim2.fromOffset(center - tw / 2, top)
                        windowFrame.Size = UDim2.fromOffset(tw, geometry.PillH / displayScale)
                        windowFrame.Visible = true
                    end
                    pill.Visible = false
                    killTween(pill, "Position")
                    setPillWidth(0)
                    snapPillRest()
                    local tx, ty
                    if state.minPos then
                        tx, ty = state.minPos.x, state.minPos.y
                    else
                        tx, ty = rnd(v.X / 2 - windowWidth / 2), rnd(v.Y / 2 - windowHeight / 2)
                    end
                    local restore = tween(
                        windowFrame,
                        0.34,
                        { Size = UDim2.new(0, windowWidth, 0, windowHeight), Position = UDim2.new(0, tx, 0, ty) },
                        Enum.EasingStyle.Quint
                    )
                    tween(winCorner, 0.34, { CornerRadius = UDim.new(0, geometry.WindowRadius) }, Enum.EasingStyle.Quint)
                    tween(faceCorner, 0.34, { CornerRadius = UDim.new(0, geometry.WindowRadius) }, Enum.EasingStyle.Quint)
                    tween(blend, 0.23, { Value = 0 }, Enum.EasingStyle.Quart)
                    completed(restore, function()
                        if generation ~= morphGeneration or state.destroyed or state.closed or state.min then
                            return
                        end
                        if state.deviceMode == "mobile" then
                            killTween(winCorner, "CornerRadius")
                            killTween(faceCorner, "CornerRadius")
                            winCorner.CornerRadius = UDim.new(0, geometry.WindowRadius)
                            faceCorner.CornerRadius = UDim.new(0, geometry.WindowRadius)
                            killTween(morphTitle, "TextTransparency")
                            morphTitle.Visible = false
                            morphTitle.TextTransparency = 1
                            windowFrame.Size = UDim2.fromOffset(windowWidth, windowHeight)
                            windowFrame.Position = UDim2.fromOffset(tx, ty)
                            task.defer(function()
                                if generation ~= morphGeneration or state.destroyed or state.closed or state.min then
                                    return
                                end
                                revealMorphContent(generation)
                            end)
                            task.delay(0.18, function()
                                if generation ~= morphGeneration or state.destroyed or state.closed or state.min then
                                    return
                                end
                                state.restoring = false
                                resetMorphContent()
                                grip.Visible = true
                                windowFrame.Interactable = true
                                refreshDisplay()
                            end)
                        else
                            revealMorphContent(generation)
                            task.delay(0.18, function()
                                if generation ~= morphGeneration or state.destroyed or state.closed or state.min then
                                    return
                                end
                                state.restoring = false
                                resetMorphContent()
                                grip.Visible = true
                                windowFrame.Interactable = true
                                refreshDisplay()
                            end)
                        end
                    end)
                end
            end

            local function closeWindow()
                if state.closed or state.destroyed or state.deviceSelectionPending or state.deviceTransitioning then
                    return
                end
                if config.DestroyOnClose then
                    window:Destroy()
                    return
                end
                state.closed = true
                morphGeneration = morphGeneration + 1
                morphingToPill = false
                hoverGeneration = hoverGeneration + 1
                setPillWidth(0)
                killTween(pill, "Position")
                inputRouter.Cancel()
                closeAllPops()
                if state.min or state.restoring then
                    state.min = false
                    state.restoring = false
                    pill.Visible = false
                    grip.Visible = true
                    resetMorphContent()
                    minimizeIcon.Visible = true
                    plusIcon.Visible = false
                    killTween(windowFrame, "Position")
                    killTween(windowFrame, "Size")
                    setBlend(0)
                    killTween(winCorner, "CornerRadius")
                    killTween(faceCorner, "CornerRadius")
                    windowFrame.Size = UDim2.new(0, windowWidth, 0, windowHeight)
                    winCorner.CornerRadius = UDim.new(0, geometry.WindowRadius)
                    faceCorner.CornerRadius = UDim.new(0, geometry.WindowRadius)
                    if state.minPos then
                        windowFrame.Position = UDim2.new(0, state.minPos.x, 0, state.minPos.y)
                    end
                end
                killTween(windowFrame, "Position")
                killTween(windowFrame, "Size")
                state.closeGeneration = (state.closeGeneration or 0) + 1
                local generation = state.closeGeneration
                if not windowFrame.Visible then
                    return
                end
                if settleConfirm then
                    settleConfirm()
                end
                windowFrame.Interactable = false
                windowFade.Play(1, 0.20, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, function()
                    if
                        state.closed
                        and state.closeGeneration == generation
                        and not state.destroyed
                        and windowFrame.Parent
                    then
                        windowFrame.Visible = false
                    end
                end)
            end

            minimizeButton.Activated:Connect(function()
                setMinimized(not state.min)
            end)

            local pillHoldFired = false
            pill.InputBegan:Connect(function(input)
                if
                    input.UserInputType ~= Enum.UserInputType.MouseButton1
                    and input.UserInputType ~= Enum.UserInputType.Touch
                then
                    return
                end
                if not state.min or state.closed or state.destroyed then
                    return
                end
                pillHoldFired = false
                local hold = { input = input }
                pillHoldInput = hold

                if state.deviceMode == "mobile" then
                    local start = input.Position
                    local viewport = physicalViewportSize()
                    local origin = Vector2.new(
                        viewport.X * pill.Position.X.Scale + pill.Position.X.Offset,
                        viewport.Y * pill.Position.Y.Scale + pill.Position.Y.Offset
                    )
                    local moved = false
                    inputRouter.Begin(pill, input, function(movement)
                        if not state.min or state.destroyed then
                            return
                        end
                        local delta = movement.Position - start
                        if not moved and delta.Magnitude < 8 then
                            return
                        end
                        if not moved then
                            moved = true
                            pillHoldInput = nil
                            pillHoldFired = true
                            mobilePillDragging = true
                            mobilePillPinned = origin
                            killTween(pill, "Position")
                            pillLayout.SetWidth(0)
                        end
                        mobilePillPinned = clampMobilePill(origin.X + delta.X, origin.Y + delta.Y)
                        pill.Position = UDim2.fromOffset(mobilePillPinned.X, mobilePillPinned.Y)
                    end, function()
                        if not moved then
                            return
                        end
                        pillHoldFired = true
                        mobilePillDragging = false
                        if not state.destroyed and state.min and mobilePillPinned then
                            mobilePillPinned = clampMobilePill(mobilePillPinned.X, mobilePillPinned.Y)
                            physicalPillTarget = UDim2.fromOffset(mobilePillPinned.X, mobilePillPinned.Y)
                            pillTarget = physicalPillTarget
                            pill.Position = physicalPillTarget
                        end
                    end)
                end

                task.delay(3, function()
                    if hold ~= pillHoldInput or not state.min or not pill.Visible or state.closed or state.destroyed then
                        return
                    end
                    pillHoldInput = nil
                    pillHoldFired = true
                    pillClear = not pillClear
                    local bg = pillClear and 0.45 or 0
                    local tx = pillClear and 0.4 or 0
                    tween(pill, 0.5, { BackgroundTransparency = bg }, Enum.EasingStyle.Quint)
                    tween(pillTitle, 0.5, { TextTransparency = tx }, Enum.EasingStyle.Quint)
                    if pillHint.TextTransparency < 1 then
                        tween(pillHint, 0.5, { TextTransparency = pillClear and 0.55 or 0 }, Enum.EasingStyle.Quint)
                    end
                end)
            end)
            inputRouter.OnEnded(function(input)
                local pressed = pillHoldInput and pillHoldInput.input
                if
                    input == pressed
                    or pressed
                        and input.UserInputType == Enum.UserInputType.MouseButton1
                        and pressed.UserInputType == Enum.UserInputType.MouseButton1
                then
                    pillHoldInput = nil
                end
            end)
            connect(UserInputService.WindowFocusReleased, function()
                pillHoldInput = nil
            end)
            pill.Activated:Connect(function()
                if not pillHoldFired and not mobilePillDragging then
                    setMinimized(false)
                end
            end)

            local function reopen()
                if not state.closed or state.unloading or state.destroyed then
                    return
                end
                state.closed = false
                if state.min then
                    setMinimized(false)
                end
                closeAllPops()
                state.closeGeneration = (state.closeGeneration or 0) + 1
                if not windowFrame.Visible then
                    windowFade.Set(1)
                end
                windowFrame.Visible = true
                windowFrame.Interactable = false
                windowFade.Play(0, 0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, function()
                    if not state.closed and not state.destroyed then
                        windowFrame.Interactable = true
                        refreshDisplay()
                    end
                end)
            end

            local applyFilter = lifecycle.Search

            local hideTip, tipHover, disposeTooltip =
                createTooltip(core, themeModule, theme, state, gui, viewportSize, root)
            lifecycle.SetTooltips(hideTip, tipHover)
            windowFrame:GetPropertyChangedSignal("Visible"):Connect(function()
                if not windowFrame.Visible then
                    hideTip()
                end
            end)
            bodyGroup:GetPropertyChangedSignal("Visible"):Connect(function()
                if not bodyGroup.Visible then
                    hideTip()
                end
            end)

            dragZone.InputBegan:Connect(function()
                closeAllPops()
            end)

            local confirmActive = false
            local confirmGeneration = 0
            local scrim, card

            settleConfirm = function()
                if not card then
                    return
                end
                confirmGeneration = confirmGeneration + 1
                confirmFade.Reset()
                killTween(card, "Position")
                killTween(scrim, "BackgroundTransparency")
                if confirmActive then
                    card.Position = UDim2.new(0.5, 0, 0.5, 0)
                    scrim.BackgroundTransparency = 0.42
                else
                    card.Visible = false
                    scrim.Visible = false
                end
            end

            local function hideConfirm()
                if not confirmActive or state.unloading then
                    return
                end
                confirmActive = false
                confirmGeneration = confirmGeneration + 1
                local generation = confirmGeneration
                tween(scrim, 0.15, { BackgroundTransparency = 1 })
                card.Interactable = false
                tween(card, 0.15, { Position = UDim2.new(0.5, 0, 0.5, 8) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                confirmFade.Play(1, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In, function()
                    if generation == confirmGeneration and not confirmActive and not state.destroyed and card.Parent then
                        card.Visible = false
                        scrim.Visible = false
                    end
                end)
            end

            local function unloadNow()
                if state.closed or state.unloading or not confirmActive then
                    return
                end
                state.unloading = true
                closeWindow()
                task.delay(0.22, function()
                    if state.unloading and gui.Parent then
                        pcall(function()
                            window:Destroy()
                        end)
                    end
                end)
            end

            local function showConfirm()
                if confirmActive or state.closed then
                    return
                end
                setMinimized(false)
                closeAllPops()
                if not scrim then
                    scrim = createInstance("Frame", {
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundColor3 = Color3.new(0, 0, 0),
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        ZIndex = 30,
                        Visible = false,
                        Parent = windowFace,
                    })
                    corner(scrim, geometry.WindowRadius)
                    card = createInstance("Frame", {
                        ClipsDescendants = true,
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        Size = UDim2.new(0, 420, 0, 156),
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        Visible = false,
                        ZIndex = 31,
                        Parent = windowFace,
                    })
                    corner(card, 8)
                    local cardFace = createInstance("Frame", {
                        Position = UDim2.new(0, 0, 0, 0),
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundColor3 = theme:Slot("Overlay"),
                        BorderSizePixel = 0,
                        Parent = card,
                    })
                    corner(cardFace, 8)
                    createInstance("TextLabel", {
                        Position = UDim2.new(0, 20, 0, 20),
                        Size = UDim2.new(1, -40, 0, 16),
                        BackgroundTransparency = 1,
                        FontFace = fonts.Semibold,
                        TextSize = 14,
                        TextColor3 = theme:Slot("Text"),
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Text = "Close UI",
                        Parent = cardFace,
                    })
                    createInstance("TextLabel", {
                        Position = UDim2.new(0, 20, 0, 44),
                        Size = UDim2.new(1, -40, 0, 40),
                        BackgroundTransparency = 1,
                        FontFace = fonts.Regular,
                        TextSize = 14,
                        TextColor3 = theme:Slot("TextMuted"),
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextYAlignment = Enum.TextYAlignment.Top,
                        TextWrapped = true,
                        Text = "Are you sure you want to close this window?",
                        Parent = cardFace,
                    })
                    local cancelWrap = createInstance("Frame", {
                        Position = UDim2.new(0, 24, 0, 100),
                        Size = UDim2.new(0.5, -29, 0, 36),
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        Parent = cardFace,
                    })
                    corner(cancelWrap, 6)
                    local cancelB = createInstance("TextButton", {
                        Position = UDim2.new(0, 0, 0, 0),
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundColor3 = theme:Slot("Surface"),
                        BackgroundTransparency = 0,
                        Text = "Cancel",
                        FontFace = fonts.Semibold,
                        TextSize = 14,
                        TextColor3 = theme:Slot("TextMuted"),
                        AutoButtonColor = false,
                        BorderSizePixel = 0,
                        Parent = cancelWrap,
                    })
                    corner(cancelB, 6)
                    local closeWrap = createInstance("Frame", {
                        Position = UDim2.new(0.5, 5, 0, 100),
                        Size = UDim2.new(0.5, -29, 0, 36),
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        Parent = cardFace,
                    })
                    corner(closeWrap, 6)
                    local closeB = createInstance("TextButton", {
                        Position = UDim2.new(0, 0, 0, 0),
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundColor3 = theme.Error,
                        Text = "Close",
                        FontFace = fonts.Semibold,
                        TextSize = 14,
                        TextColor3 = Color3.new(1, 1, 1),
                        AutoButtonColor = false,
                        BorderSizePixel = 0,
                        Parent = closeWrap,
                    })
                    corner(closeB, 6)
                    cancelB.MouseEnter:Connect(function()
                        tween(cancelB, 0.12, { BackgroundColor3 = theme.RowHover })
                        tween(cancelB, 0.12, { TextColor3 = theme.Text })
                    end)
                    cancelB.MouseLeave:Connect(function()
                        tween(cancelB, 0.12, { BackgroundColor3 = theme.Surface })
                        tween(cancelB, 0.12, { TextColor3 = theme.TextMuted })
                    end)
                    closeB.MouseEnter:Connect(function()
                        tween(closeB, 0.12, { BackgroundColor3 = Color3.fromRGB(238, 80, 80) })
                    end)
                    closeB.MouseLeave:Connect(function()
                        tween(closeB, 0.12, { BackgroundColor3 = theme.Error })
                    end)
                    cancelB.Activated:Connect(hideConfirm)
                    closeB.Activated:Connect(unloadNow)
                    confirmFade = core.fade(card)
                end
                confirmActive = true
                confirmGeneration = confirmGeneration + 1
                card.Size = UDim2.new(0, math.min(420, windowWidth - 48), 0, 156)
                if not card.Visible then
                    scrim.BackgroundTransparency = 1
                    card.Position = UDim2.new(0.5, 0, 0.5, 8)
                    confirmFade.Set(1)
                end
                scrim.Visible = true
                card.Visible = true
                card.Interactable = true
                confirmFade.Play(0, 0.23, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
                tween(scrim, 0.20, { BackgroundTransparency = 0.42 })
                tween(card, 0.23, { Position = UDim2.new(0.5, 0, 0.5, 0) }, Enum.EasingStyle.Quart)
            end

            closeButton.Activated:Connect(showConfirm)

            local mobileLastTapTime = 0
            local mobileLastTapPosition
            local mobileGestureGeneration = 0
            mobileDragZone.InputBegan:Connect(function(input)
                if
                    state.deviceMode ~= "mobile"
                    or state.destroyed
                    or state.closed
                    or state.min
                    or state.restoring
                    or state.deviceTransitioning
                    or confirmActive
                    or not inputRouter.IsPointer(input)
                then
                    return
                end
                if tabScroller.Parent == mobileHeader and tabScroller.Visible then
                    local position = tabScroller.AbsolutePosition
                    local size = tabScroller.AbsoluteSize
                    if
                        input.Position.X >= position.X
                        and input.Position.X <= position.X + size.X
                        and input.Position.Y >= position.Y
                        and input.Position.Y <= position.Y + size.Y
                    then
                        return
                    end
                end
                local startingPoint = input.Position
                local startingPosition = windowFrame.Position
                local moved = false
                local held = false

                if
                    not inputRouter.Begin(mobileDragZone, input, function(movement)
                        local delta = movement.Position - startingPoint
                        if not moved and delta.Magnitude < 9 then
                            return
                        end
                        if not moved then
                            moved = true
                            mobileGestureGeneration = mobileGestureGeneration + 1
                            mobileLastTapTime = 0
                            mobileLastTapPosition = nil
                            state.dragged = true
                            killTween(windowFrame, "Position")
                        end
                        windowFrame.Position = mobilePosition(
                            physicalViewportSize(),
                            windowWidth,
                            windowHeight,
                            startingPosition.X.Offset + delta.X / displayScale,
                            startingPosition.Y.Offset + delta.Y / displayScale
                        )
                    end, function()
                        mobileGestureGeneration = mobileGestureGeneration + 1
                        if moved or held or state.destroyed or state.closed or state.min or confirmActive then
                            return
                        end
                        local now = os.clock()
                        if
                            mobileLastTapPosition
                            and now - mobileLastTapTime <= 0.34
                            and (startingPoint - mobileLastTapPosition).Magnitude <= 28
                        then
                            mobileLastTapTime = 0
                            mobileLastTapPosition = nil
                            setMinimized(true)
                        else
                            mobileLastTapTime = now
                            mobileLastTapPosition = startingPoint
                        end
                    end)
                then
                    return
                end

                mobileGestureGeneration = mobileGestureGeneration + 1
                local generation = mobileGestureGeneration
                task.delay(0.7, function()
                    if
                        generation ~= mobileGestureGeneration
                        or moved
                        or held
                        or state.destroyed
                        or state.closed
                        or state.min
                        or state.deviceMode ~= "mobile"
                        or confirmActive
                    then
                        return
                    end
                    held = true
                    mobileLastTapTime = 0
                    mobileLastTapPosition = nil
                    showConfirm()
                end)
            end)
            connect(UserInputService.WindowFocusReleased, function()
                mobileGestureGeneration = mobileGestureGeneration + 1
                mobileLastTapTime = 0
                mobileLastTapPosition = nil
            end)

            local context = createComponentContext(
                core,
                themeModule,
                icons,
                components,
                state,
                theme,
                inputRouter,
                lifecycle,
                popovers,
                backgroundHost
            )
            if config.Background ~= nil then
                context.background:Configure(config.Background)
            end

            local addTab = createNavigation(context, tabsHolder, content, popovers)

            tabLayoutController.BindNavigation()

            bindKeybinds(core, state, inputRouter, popovers, function()
                if confirmActive then
                    hideConfirm()
                else
                    closeAllPops()
                end
            end)

            window = {
                Title = tostring(config.Title or "Reborn"),
                Theme = theme,
                Gui = gui,
                MainFrame = windowFrame,
                Tabs = state.tabs,
            }

            local function fitWindow(viewport)
                if state.deviceMode == "mobile" then
                    windowWidth, windowHeight = mobileDimensions(viewport)
                else
                    local maxWidth = math.min(geometry.WindowMaxW, viewport.X * 0.96)
                    local maxHeight = math.min(geometry.WindowMaxH, viewport.Y * 0.88)
                    windowWidth = math.min(windowWidth, math.max(2, math.floor(maxWidth / 2) * 2))
                    windowHeight = math.min(windowHeight, math.max(2, math.floor(maxHeight / 2) * 2))
                end
                if not state.min then
                    windowFrame.Size = UDim2.fromOffset(windowWidth, windowHeight)
                end
                resizeInterface()
            end

            local function repositionWindow(viewport, previous)
                local saved = state.min and state.minPos
                local x, y
                if state.dragged then
                    x = saved and saved.x or windowFrame.Position.X.Offset
                    y = saved and saved.y or windowFrame.Position.Y.Offset
                end
                local position
                if state.deviceMode == "mobile" then
                    position = mobilePosition(viewport, windowWidth, windowHeight, x, y)
                else
                    local function place(coord, size, before, after)
                        local fraction = coord and (coord + size / 2) / math.max(1, before) or 0.5
                        return rnd(clamp(fraction * after - size / 2, 0, math.max(0, after - size)))
                    end
                    position = UDim2.fromOffset(
                        place(x, windowWidth, previous.X, viewport.X),
                        place(y, windowHeight, previous.Y, viewport.Y)
                    )
                end
                if saved then
                    saved.x, saved.y = position.X.Offset, position.Y.Offset
                else
                    killTween(windowFrame, "Position")
                    windowFrame.Position = position
                end
            end

            local refreshPending = false
            refreshDisplay = function(force)
                if state.destroyed or state.deviceTransitioning then
                    return
                end
                if state.restoring or (state.min and not pill.Visible) then
                    if not refreshPending then
                        refreshPending = true
                        task.delay(0.4, function()
                            refreshPending = false
                            refreshDisplay(force)
                        end)
                    end
                    return
                end
                local physical = physicalViewportSize()
                local nextScale = state.deviceMode == "mobile" and 1
                    or state.dpi
                    or (autoScale and fitScale(physical, designWidth, designHeight) or 1)
                if not force and physical == lastViewport and nextScale == displayScale then
                    return
                end
                local previousViewport = lastViewport / displayScale
                lastViewport = physical
                inputRouter.Cancel()
                closeAllPops()
                hideTip()
                displayScale = nextScale
                state.rootScale = nextScale
                root.Size = UDim2.fromScale(1 / displayScale, 1 / displayScale)
                scaler.Scale = displayScale
                local viewport = physical / displayScale
                fitWindow(viewport)
                repositionWindow(viewport, previousViewport)
                updateTabCanvas()
                if state.deviceMode == "mobile" then
                    for _, kb in ipairs(state.keybinds) do
                        if kb._refreshMobileButton then
                            kb._refreshMobileButton()
                        end
                    end
                end
                setPillWidth(logicalPillWidth)
                if state.min then
                    pillLayout.Refresh()
                    applyPillTarget(physicalPillTarget)
                end
            end

            function window:Appearance(profile)
                local storage =
                    components.ProfileStore.Open(reborn._configs, "reborn-backgrounds", components.Media.Runtime)
                return components.Appearance(self, profile, storage, core.HttpService, context)
            end

            function window:AddCleanup(fn)
                assert(type(fn) == "function", "Expected a cleanup function")
                state.cleanups = state.cleanups or {}
                table.insert(state.cleanups, fn)
            end

            function window:Tab(name, iconName, description, order)
                local info = type(name) == "table" and name or {}
                local tab = addTab(
                    info.Name or info.Title or info.Text or type(name) == "string" and name or "Tab",
                    info.Icon or iconName
                )
                tab.Window, tab.Container = self, tab.Page
                if info.Order or order then
                    tab:SetOrder(info.Order or order)
                end
                tab.Description = info.Description or description
                tab:SetTooltip(info.Tooltip)
                if state.activeTab == tab then
                    self.ActiveTab = tab
                    tab:UpdateTabInfo()
                end
                if info.Visible == false then
                    tab:SetVisible(false)
                end
                if self:IsSidebarCompacted() then
                    self:SetCompact(true)
                end
                if state.deviceMode == "mobile" then
                    styleMobileTab(tab)
                    tab._setActive(tab == state.activeTab)
                    updateTabCanvas()
                end
                return tab
            end

            function window:SetDPIScale(value)
                local scale = tonumber(value)
                state.dpi = scale and math.clamp(scale > 5 and scale / 100 or scale, 0.5, 2.5)
                refreshDisplay(true)
            end
            function window:IsVisible()
                return not state.destroyed and not state.closed and not state.min and not state.deviceSelectionPending
            end
            function window:SetAutoScale(enabled)
                local nextEnabled = enabled == true
                if autoScale == nextEnabled then
                    return
                end
                autoScale = nextEnabled
                refreshDisplay(true)
            end

            function window:Notify(a, b)
                local cfg = normNotify(a, b)
                if state.destroyed or not reborn.NotificationsEnabled then
                    return
                end
                if not toastLayer then
                    toastLayer = buildToastLayer(root, theme, function()
                        return displayScale
                    end)
                end
                toastLayer.SetSide(self.NotifySide or reborn.NotifySide)
                return toastLayer.Notify(cfg)
            end

            function window:SetNotifySide(side)
                self.NotifySide = side
                if toastLayer then
                    toastLayer.SetSide(side)
                end
            end

            function window:Search(q)
                self.SearchText = tostring(q or "")
                if self.SearchBox and self.SearchBox.Text ~= self.SearchText then
                    self.SearchBox.Text = self.SearchText
                end
                applyFilter(q)
                if self.SearchText == "" then
                    if state.beforeSearch and not state.beforeSearch.Destroyed then
                        state.beforeSearch:Select()
                    end
                    state.beforeSearch = nil
                else
                    state.beforeSearch = state.beforeSearch or state.activeTab
                    for _, section in ipairs(state.sections) do
                        if
                            section.Frame.Visible
                            and not section.PoppedOut
                            and section._tab
                            and section._tab.Button.Visible
                        then
                            section._tab:Select()
                            section._tab._scroller.CanvasPosition = Vector2.zero
                            break
                        end
                    end
                end
            end

            function window:UpdateDependencyBoxes()
                for _, item in ipairs(table.clone(state.elements)) do
                    if item.kind == "Group" and item.el.Update and not item.destroyed then
                        item.el:Update()
                    end
                end
            end
            function window:UpdateNotificationPositions(snap)
                if toastLayer then
                    toastLayer.Relayout(not snap)
                end
            end
            function window:SetTheme(value)
                return theme:Set(value)
            end

            function window:SetBackground(options)
                context.background:Configure(options)
                return context.background
            end

            function window:Background(options)
                return self:SetBackground(options)
            end

            function window:SetTitle(text)
                window.Title = tostring(text or "")
                titleLabel.Text = window.Title
                mobileTitle.Text = window.Title
                if state.deviceSelectionPending then
                    local title = gui:FindFirstChild("DeviceTitle", true)
                    if title then
                        title.Text = window.Title
                    end
                end
                if state.deviceMode == "mobile" then
                    updateTabCanvas()
                end
            end

            attachConfig(reborn, core, window, state, config, context, components)

            function window:SetVisible(v)
                if v then
                    if state.min then
                        setMinimized(false)
                    else
                        reopen()
                    end
                else
                    closeWindow()
                end
            end

            function window:Toggle(value)
                if value ~= nil then
                    if value == self:IsVisible() then
                        return
                    end
                    if not value then
                        setMinimized(true)
                        return
                    end
                end
                if state.min then
                    setMinimized(false)
                elseif state.closed then
                    reopen()
                else
                    setMinimized(true)
                end
            end

            function window:Minimize()
                setMinimized(true)
            end

            local function cleanup()
                if state.destroyed then
                    return
                end
                if state.flushConfig then
                    state.flushConfig()
                end
                state.destroyed = true
                for _, fn in ipairs(state.cleanups or {}) do
                    core.runCleanup(fn)
                end
                state.closed = true
                state.min = false
                morphingToPill = false
                hoverGeneration = hoverGeneration + 1
                pillLayout.Destroy()
                disposeTooltip()
                inputRouter.Destroy()
                for _, connection in ipairs(connections) do
                    connection:Disconnect()
                end
                table.clear(connections)
                lifecycle.DestroyAll()
                table.clear(state.keybinds)
                table.clear(state.openPops)
                table.clear(state.sections)
                table.clear(state.tabs)
                state.activeTab = nil
                state.refreshKeys = nil
                state.onMobileSegmentPress = nil
                state.onTabSelected = nil
                tabLayoutController.Destroy()
                state.listening = nil

                local index = table.find(reborn._windows, window)
                if index then
                    table.remove(reborn._windows, index)
                end
                if #reborn._windows == 0 and reborn._toastGui then
                    reborn._toastGui:Destroy()
                    reborn._toastGui = nil
                    reborn._toastLayer = nil
                end
            end

            function window:Destroy()
                if state.destroyed then
                    return
                end
                cleanup()
                gui:Destroy()
            end

            connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
                refreshDisplay()
                pillLayout.Refresh()
            end)
            refreshDisplay()
            killTween(windowFrame, "Position")
            recenter()
            windowFrame.Visible = false
            windowFrame.Interactable = false

            if state.titleIcon then
                state.titleIcon.OnLoad = updateTabCanvas
            end
            local deviceSelector, desktopOption, mobileOption, selectorCard, selectorScale, selectorContent, selectorOutline, selectorCorner, lockSelectorFit =
                createDeviceSelector(gui, theme, physicalViewportSize, connect, window, state.titleIcon, state, content)

            local function selectDevice(mode)
                if state.destroyed or state.deviceTransitioning or not deviceSelector.Parent then
                    return
                end
                state.deviceSelectionPending = false
                state.deviceTransitioning = true
                state.deviceMode = mode
                window.DeviceMode = mode
                desktopOption.Interactable = false
                mobileOption.Interactable = false
                deviceSelector.Interactable = false
                deviceSelector.Active = false
                lockSelectorFit()

                local finished = false
                local interfaceFade
                local function finishSelection(recover)
                    if finished or state.destroyed or not windowFrame.Parent then
                        return
                    end
                    finished = true
                    if recover and interfaceFade then
                        interfaceFade.Reset()
                    end
                    if deviceSelector.Parent then
                        deviceSelector:Destroy()
                    end
                    windowFrame.Visible = true
                    windowFrame.Interactable = true
                    state.deviceTransitioning = false
                    state.mobileControlsReady = state.deviceMode == "mobile"
                    for _, kb in ipairs(state.keybinds) do
                        if kb._setMobileMode then
                            kb._setMobileMode()
                        end
                    end
                    refreshDisplay(true)
                    grip.Visible = true
                    if mode == "desktop" and config.Position and not config.Center then
                        local p = config.Position
                        local size = viewportSize()
                        windowFrame.Position =
                            UDim2.fromOffset(p.X.Scale * size.X + p.X.Offset, p.Y.Scale * size.Y + p.Y.Offset)
                        state.dragged = true
                    end
                    if config.AutoShow == false then
                        setMinimized(true)
                    end
                end

                task.delay(1.65, function()
                    finishSelection(true)
                end)

                if mode == "mobile" then
                    local ready, failure = pcall(function()
                        displayScale = 1
                        root.Size = UDim2.fromScale(1, 1)
                        scaler.Scale = 1
                        lastViewport = physicalViewportSize()
                        windowWidth, windowHeight = mobileDimensions(lastViewport)
                        windowFrame.Size = UDim2.fromOffset(windowWidth, windowHeight)
                        resizeInterface()
                        applyMobileLayout()
                        configureMobilePill()
                        grip.Visible = true
                        windowFrame.Position = mobilePosition(lastViewport, windowWidth, windowHeight)
                        resetMorphContent()
                    end)
                    if not ready then
                        warn("[Reborn] Mobile initialization failed: " .. tostring(failure))
                        finishSelection(true)
                        return
                    end
                end

                if inheritedMode then
                    finishSelection(false)
                    return
                end
                local selectorFade = core.fade(selectorContent)
                selectorFade.Play(1, 0.23, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, function()
                    if finished or state.destroyed or not deviceSelector.Parent then
                        return
                    end
                    selectorContent.Visible = false

                    local physicalSize = Vector2.new(windowWidth, windowHeight) * displayScale
                    local position = windowFrame.Position
                    local targetCenter = Vector2.new(
                        (position.X.Offset + windowWidth / 2) * displayScale,
                        (position.Y.Offset + windowHeight / 2) * displayScale
                    )
                    local scale = math.max(0.01, selectorScale.Scale)
                    local targetSize = UDim2.fromOffset(physicalSize.X / scale, physicalSize.Y / scale)

                    tween(selectorOutline, 0.55, { Transparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
                    tween(selectorCorner, 0.78, {
                        CornerRadius = UDim.new(0, geometry.WindowRadius * displayScale / scale),
                    }, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)

                    local morph = tween(selectorCard, 0.78, {
                        Position = UDim2.fromOffset(targetCenter.X, targetCenter.Y),
                        Size = targetSize,
                    }, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)

                    completed(morph, function()
                        if finished or state.destroyed or not deviceSelector.Parent then
                            return
                        end
                        interfaceFade = core.fade(interfaceLayer)
                        interfaceFade.Set(1)
                        windowFrame.Visible = true
                        windowFrame.Interactable = false
                        deviceSelector:Destroy()
                        interfaceFade.Play(0, 0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, function()
                            finishSelection(false)
                        end)
                    end)
                end)
            end

            desktopOption.Activated:Connect(function()
                selectDevice("desktop")
            end)
            mobileOption.Activated:Connect(function()
                selectDevice("mobile")
            end)

            context.root, context.owner, context.tipHover = root, window, tipHover
            components.Cursor(window, context, config)
            components.Panels(window, context, root)
            components.Dialogs(window, context, root)
            components.WindowTools(window, context, {
                root = root,
                sidebar = sidebar,
                tabs = tabScroller,
                content = content,
                title = titleLabel,
                divider = sidebarDivider,
                order = gui.DisplayOrder,
                corners = { winCorner, faceCorner },
            }, config)
            window.AddTab = window.Tab
            function window:AddCustomTab(...)
                local tab = self:Tab(...)
                tab.IsCustomTab = true
                tab._pageList:Destroy()
                tab.Page.AutomaticSize = Enum.AutomaticSize.None
                tab.Page.Size = UDim2.fromScale(1, 1)
                return tab
            end
            function window:AddKeyTab(name, icon, description, order)
                local tab = self:Tab(name or "Key", icon or "key", description, order)
                local width = math.clamp(type(name) == "table" and tonumber(name.MaxWidth) or 320, 216, 520)
                tab.IsKeyTab, tab.Rows, tab._tab = true, tab.Page, tab
                context.install(tab)
                tab.Page.AnchorPoint = Vector2.new(0.5, 0)
                local function center()
                    local free = tab._scroller.AbsoluteSize.Y - tab.Page.AbsoluteSize.Y
                    local y = math.max(0, math.floor(free / (2 * state.scale)))
                    tab.Page.Position = UDim2.new(0.5, 0, 0, y)
                end
                tab.Page:GetPropertyChangedSignal("AbsoluteSize"):Connect(center)
                tab._scroller:GetPropertyChangedSignal("AbsoluteSize"):Connect(center)
                center()
                tab._pageList.Padding = UDim.new(0, 10)
                createInstance("UISizeConstraint", {
                    MaxSize = Vector2.new(width + geometry.ContentPadS * 2, math.huge),
                    Parent = tab.Page,
                })
                return tab
            end
            local keys = window:KeybindMenu()
            keys:SetVisible(false)
            self.KeybindMenu, self.KeybindFrame = keys, keys.Frame
            window.ChangeTitle = window.SetTitle
            window.OnUnload = window.AddCleanup
            self.Window, self.Toggles, self.Options, self.Cursor = window, state.toggles, window.Controls, window.Cursor
            window:AddCleanup(function()
                if self.Window ~= window then
                    return
                end
                local previous = self._windows[#self._windows - 1]
                self.Window = previous
                self.Options = previous and previous.Controls or {}
                self.Toggles = previous and previous.Toggles or {}
                self.Cursor = previous and previous.Cursor
                self.KeybindMenu = previous and previous.KeybindPanel
                self.KeybindFrame = self.KeybindMenu and self.KeybindMenu.Frame
            end)
            function window:Tooltip(host, text)
                local options = { Tooltip = text }
                tipHover(host, options, { host })
                function options:Set(value)
                    self.Tooltip = value
                end
                function options:Destroy()
                    self.Tooltip = nil
                    hideTip()
                end
                return options
            end
            gui.Destroying:Connect(cleanup)
            table.insert(reborn._windows, window)
            if inheritedMode == "mobile" or inheritedMode == "desktop" then
                selectDevice(inheritedMode)
            end
            return window
        end
    end
end)()
local createKeyVerifier = (function()
    return function(HttpService, runtime)
        local verifier = {}

        function verifier.IsLink(url)
            if type(url) ~= "string" or #url > 4096 or url:find("[%c%s\\]") then
                return false
            end
            local origin = url:match("^https://([^/?#]+)")
            if not origin or origin:find("@", 1, true) then
                return false
            end
            local host, port = origin:match("^([%w%.%-]+):(%d+)$")
            if port and (tonumber(port) < 1 or tonumber(port) > 65535) then
                return false
            end
            host = host or origin
            return host:match("^[%w][%w%.%-]*%.[%a]+$") ~= nil and not host:find("..", 1, true)
        end

        local function send(options)
            local request = runtime("request") or runtime("http_request")
            if not request then
                return nil, "unavailable"
            end
            local ok, response = pcall(request, options)
            if not ok or type(response) ~= "table" then
                return nil, "unavailable"
            end
            local status = response.StatusCode
            if status == 429 then
                return nil, "limited"
            end
            if status == 401 or status == 403 then
                return nil, "invalid"
            end
            if status ~= 200 or response.Success == false or type(response.Body) ~= "string" or #response.Body > 65536 then
                return nil, "unavailable"
            end
            local decoded, data = pcall(HttpService.JSONDecode, HttpService, response.Body)
            if not decoded or type(data) ~= "table" or type(data.valid) ~= "boolean" then
                return nil, "unavailable"
            end
            if not data.valid then
                return nil, data.reason == "expired" and "expired" or "invalid"
            end
            return data
        end

        function verifier.Endpoint(url)
            assert(verifier.IsLink(url) and not url:find("#", 1, true), "Expected an HTTPS verification endpoint")
            return function(key)
                local data, reason = send({
                    Url = url,
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json", ["Cache-Control"] = "no-store" },
                    Body = HttpService:JSONEncode({ key = key }),
                })
                if not data then
                    return false, reason
                end
                return true, data.session
            end
        end

        function verifier.WorkInk(linkId)
            local id = tostring(linkId)
            assert(id:match("^[1-9]%d*$"), "Expected a Work.ink link ID")
            return function(key)
                if not key:match("^[%w_%-]+$") then
                    return false, "invalid"
                end
                local data, reason = send({
                    Url = "https://work.ink/_api/v2/token/isValid/" .. key,
                    Method = "GET",
                    Headers = { ["Cache-Control"] = "no-store" },
                })
                if not data then
                    return false, reason
                end
                local info = data.info
                if type(info) ~= "table" or tostring(info.linkId) ~= id or info.token ~= key then
                    return false, "invalid"
                end
                if type(info.expiresAfter) ~= "number" then
                    return false, "unavailable"
                end
                if info.expiresAfter <= DateTime.now().UnixTimestampMillis then
                    return false, "expired"
                end
                return true
            end
        end

        function verifier.Luarmor(api)
            assert(type(api) == "table" and type(api.check_key) == "function", "Expected a configured Luarmor SDK")
            return function(key)
                local status = api.check_key(key)
                if type(status) ~= "table" then
                    return false, "unavailable"
                end
                if status.code == "KEY_VALID" then
                    return true
                end
                if status.code == "KEY_EXPIRED" then
                    return false, "expired"
                end
                return false, "invalid"
            end
        end

        return table.freeze(verifier)
    end
end)()
local addKeyWindow = (function()
    local function heading(window, tab, title)
        local label = tab:AddLabel({ Text = title, Size = 22 }).Label
        label.FontFace = Font.fromEnum(Enum.Font.BuilderSansMedium)
        window.Theme:Bind(label, "TextColor3", "Text")
    end

    local function providers(window, name, icon, options)
        if not options then
            return
        end
        local tab = window:AddKeyTab(name, icon)
        heading(window, tab, options.Title or name)
        local links = tab:AddProviders(options)
        if options.Customize then
            options.Customize(tab, links)
        end
        return links
    end

    local function settings(window, names)
        local tab = window:Tab("Settings", "settings")
        local menu = tab:Section("Window")
        menu:Keybind({
            Text = "Menu key",
            Value = window.ToggleKey,
            NoUI = true,
            ChangedCallback = function(name)
                window.ToggleKey = name
            end,
        })
        menu:Dropdown({
            Text = "Theme",
            Options = names,
            Value = window.Theme.Preset or "Custom",
            Callback = function(value)
                window:SetTheme(value)
            end,
        })
        menu:Button("Unload", function()
            window:Destroy()
        end)
    end

    return function(library, theme)
        function library:CreateKeyWindow(options)
            local preview = options.Preview == true
            assert(preview or options.Verify or options.Endpoint, "Provide Verify or Endpoint")
            assert(preview or type(options.OnVerified) == "function", "Provide OnVerified to start the script")
            local config = table.clone(options.Window or {})
            config.Title = config.Title or options.Title or "Reborn"
            config.Icon = config.Icon or options.Icon
            config.IconSize = config.IconSize or options.IconSize
            config.Footer = config.Footer or "Key System"
            config.Size = config.Size or Vector2.new(660, 418)
            if config.ToggleKeybind == nil and config.ToggleKey == nil then
                config.ToggleKeybind = "RightShift"
            end
            config.DestroyOnClose = true
            local window = self:CreateWindow(config)
            local function setup()
                local key = window:AddKeyTab("Key", "key")
                heading(window, key, options.Heading or "Enter your key")
                if options.Description then
                    key:AddLabel(options.Description)
                end
                local starting = false
                local function start(session, field, submitted)
                    if starting or preview or not window.Gui.Parent then
                        return
                    end
                    starting = true
                    field:SetDisabled(true)
                    field:Status("Opening…")
                    local main
                    local ok = pcall(function()
                        if options.Main then
                            local target = table.clone(options.Main)
                            target.Title = target.Title or config.Title
                            if target.Icon == nil then
                                target.Icon = config.Icon
                            end
                            if target.IconSize == nil then
                                target.IconSize = config.IconSize
                            end
                            target.Theme = target.Theme or window.Theme.Preset
                            if target.ToggleKeybind == nil and target.ToggleKey == nil then
                                target.ToggleKeybind = window.ToggleKey
                            end
                            main = self:CreateWindow(target, window)
                        end
                        options.OnVerified(session, main, submitted)
                    end)
                    if ok then
                        window:Destroy()
                    else
                        if main then
                            main:Destroy()
                        end
                        starting = false
                        if not field.Destroyed then
                            field:SetDisabled(false)
                            field:Status("Could not open. Try again.", "Error")
                        end
                    end
                end
                local box = {
                    Providers = options.Providers,
                    Provider = options.Provider,
                    Link = options.Link,
                    Image = options.Image,
                    Copy = options.Copy,
                    Timeout = options.Timeout,
                    ButtonText = options.ButtonText or "Verify",
                    Placeholder = options.Placeholder or "Key",
                }
                if preview then
                    box.Placeholder = "Preview only"
                    box.Callback = function(_, field)
                        field:Set("")
                        field:Status("Preview only. No key was sent.")
                    end
                else
                    box.Endpoint, box.Verify, box.OnVerified = options.Endpoint, options.Verify, start
                end
                window.KeyField = key:AddKeyBox(box)
                window.Premium = providers(window, "Premium", "crown", options.Premium)
                window.Freemium = providers(window, "Freemium", "gift", options.Freemium)
                if options.Customize then
                    options.Customize(window, key)
                end
                if options.Settings ~= false then
                    settings(window, theme.Names)
                end
                key:Select()
            end
            local ok, reason = pcall(setup)
            if not ok then
                window:Destroy()
                error(reason, 2)
            end
            return window
        end
    end
end)()
local components = {}
components.DeviceSelector = (function()
    return function(core, themeModule, icon, captions)
        local createInstance, corner, tween = core.New, core.corner, core.tween
        local geometry, fonts = themeModule.Geometry, themeModule.Fonts
        local width, height = 464, 272

        local function visibleRow(entry, parent)
            if entry.hidden or entry.kind == "Group" or not entry.row:IsDescendantOf(parent) then
                return false
            end
            local node = entry.row
            while node and node ~= parent do
                if node:IsA("GuiObject") and not node.Visible then
                    return false
                end
                node = node.Parent
            end
            return true
        end

        local function snapshot(state)
            local tabs, groups = {}, {}
            local active = state.activeTab
            for _, tab in ipairs(state.tabs) do
                if tab.Button.Visible then
                    table.insert(tabs, tab)
                end
            end
            table.sort(tabs, function(a, b)
                return a.Button.LayoutOrder < b.Button.LayoutOrder
            end)
            if not active then
                return tabs, groups
            end
            local columns = active.Columns or { active.Page }
            for index, column in ipairs(columns) do
                local sections = {}
                groups[index] = sections
                for _, section in ipairs(state.sections) do
                    if section.Frame.Parent == column and section.Frame.Visible then
                        table.insert(sections, { source = section, rows = {} })
                    end
                end
                table.sort(sections, function(a, b)
                    return a.source.Frame.LayoutOrder < b.source.Frame.LayoutOrder
                end)
                for index, section in ipairs(sections) do
                    if index > 3 then
                        break
                    end
                    if section.source.Collapsed then
                        continue
                    end
                    for _, entry in ipairs(state.elements) do
                        if visibleRow(entry, section.source.Rows) then
                            table.insert(section.rows, entry)
                            if #section.rows == 6 then
                                break
                            end
                        end
                    end
                end
            end
            return tabs, groups
        end

        local function drawPreview(button, theme, mobile, window, tabs, groups, switches)
            local function box(parent, x, y, w, h, color, radius, name)
                local part = createInstance("Frame", {
                    Name = name or "Detail",
                    Position = UDim2.fromOffset(x, y),
                    Size = UDim2.fromOffset(w, h),
                    BorderSizePixel = 0,
                    BackgroundColor3 = typeof(color) == "Color3" and color or theme:Slot(color),
                    Parent = parent,
                })
                if radius then
                    corner(part, radius)
                end
                return part
            end
            local function line(parent, x, y, w, color)
                return box(parent, x, y, w, 2, color or "TextMuted", 1)
            end
            local w, h = mobile and 152 or 128, mobile and 78 or 82
            local y = mobile and 17 or 12
            local frame = box(button, (204 - w) / 2, y, w, h, "Background", mobile and 11 or 6, "Preview")
            local rim = createInstance("UIStroke", { Thickness = 2, Color = theme:Slot("Text"), Parent = frame })
            createInstance("UIGradient", {
                Rotation = 72,
                Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(222, 222, 222)),
                    ColorSequenceKeypoint.new(0.46, Color3.fromRGB(139, 139, 139)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(97, 97, 97)),
                }),
                Parent = rim,
            })
            if mobile then
                box(frame, 3, (h - 14) / 2, 2, 14, "TextFaint", 1)
                line(frame, (w - 28) / 2, h - 4, 28)
            else
                local neck = box(frame, w / 2 - 8, h, 16, 9, "TextMuted")
                createInstance("UIGradient", {
                    Rotation = 90,
                    Color = ColorSequence.new(Color3.new(0.4, 0.4, 0.4), Color3.new(1, 1, 1)),
                    Parent = neck,
                })
                box(frame, w / 2 - 21, h + 8, 42, 3, "TextMuted", 2)
            end
            local inset = mobile and 8 or 3
            local sw, sh = w - inset * 2, h - (mobile and 10 or 6)
            local screen = box(frame, inset, 3, sw, sh, "Surface", 4, "Window")
            local head = mobile and 13 or 9
            local side = mobile and 0
                or math.clamp(
                    math.round(sw * window:GetSidebarWidth() / math.max(1, window.MainFrame.Size.X.Offset)),
                    10,
                    38
                )
            line(screen, 4, math.floor(head / 2) - 1, math.clamp(#tostring(window.Title) * 2, 10, 20), "Text")
            box(screen, 2, head, sw - 4, 1, "Line")
            local count = math.min(#tabs, mobile and 3 or 5)
            local active = table.find(tabs, window.ActiveTab) or 1
            local first = math.max(1, active - count + 1)
            if mobile then
                if count > 0 then
                    local step = 23
                    local strip = box(
                        screen,
                        math.floor((sw - step * count - 2) / 2),
                        1,
                        step * count + 2,
                        11,
                        "Overlay",
                        6,
                        "TabStrip"
                    )
                    for i = 1, count do
                        local x = 1 + (i - 1) * step
                        local selected = i + first - 1 == active
                        if selected then
                            box(strip, x, 1, step, 9, "LineStrong", 5)
                        end
                        local length = math.min(step - 6, 14)
                        line(strip, x + math.floor((step - length) / 2), 4, length, selected and "Text" or "TextMuted")
                    end
                end
            else
                local rail = box(screen, 0, head + 1, side, sh - head - 1, "Surface", 3, "Sidebar")
                box(rail, side - 1, 1, 1, sh - head - 4, "Line")
                line(rail, 3, 3, 4, "TextFaint")
                for i = 1, count do
                    local top = math.floor((sh - head - count * 8) / 2) + (i - 1) * 8
                    local selected = i + first - 1 == active
                    if selected then
                        box(rail, 1, top, side - 3, 7, "RowHover", 2)
                    end
                    local ink = selected and "Text" or "TextMuted"
                    box(rail, 3, top + 2, 3, 3, ink, 1)
                    if side > 13 and not window.SidebarCompacted then
                        line(rail, 8, top + 3, math.clamp(#tostring(tabs[i + first - 1].Name) * 2, 4, side - 10), ink)
                    end
                end
                local sidebar = window.CollapseButton.Parent
                local footer = sidebar and sidebar:FindFirstChild("Footer")
                if footer and footer.Visible then
                    line(rail, 3, sh - head - 6, math.min(11, side - 6), "TextFaint")
                end
                line(screen, sw - 14, 3, 4, "TextFaint")
                for _, angle in ipairs({ -45, 45 }) do
                    box(screen, sw - 7, 3, 5, 1, "TextMuted").Rotation = angle
                end
            end
            if window.SearchBox then
                local search =
                    box(screen, sw - (mobile and 28 or 44), mobile and 2 or 1, 26, mobile and 8 or 6, "Overlay", 3)
                line(search, 4, mobile and 3 or 2, 11, "TextFaint")
            end
            if window.ActiveTab and window.ActiveTab.IsKeyTab then
                local center = math.floor((sw + side) / 2)
                local y = math.floor((sh + head) / 2)
                line(screen, center - 13, y - 10, 26, "Text")
                line(screen, center - 21, y - 5, 42, "TextFaint")
                local field = box(screen, center - 26, y + 1, 36, 8, "Overlay", 2)
                line(field, 3, 3, 7, "TextFaint")
                box(screen, center + 12, y + 1, 14, 8, "Accent", 2)
                return
            end
            local function drawRow(parent, entry, top, width, height)
                local kind, value = entry.kind, entry.el.Value
                local row = box(parent, 1, top, width, height, "Overlay", 2, kind)
                local length =
                    math.clamp(#tostring(entry.cfg.Text or "") * 2, 5, math.min(width - 22, math.floor(width * 0.48)))
                local center = math.floor(height / 2)
                if kind == "Slider" or kind == "ProgressBar" then
                    line(row, 2, 2, length)
                    local minimum, maximum = tonumber(entry.cfg.Min) or 0, tonumber(entry.cfg.Max) or 100
                    local percent =
                        math.clamp(((tonumber(value) or minimum) - minimum) / math.max(0.001, maximum - minimum), 0, 1)
                    local fill = math.round((width - 8) * percent)
                    line(row, 4, 7, width - 8, "LineStrong")
                    if fill > 0 then
                        line(row, 4, 7, fill, "Accent")
                    end
                    if kind == "Slider" then
                        box(row, 2 + fill, 6, 4, 4, "Handle", 2)
                    end
                elseif kind == "Toggle" or kind == "Checkbox" then
                    line(row, 2, center - 1, length)
                    local track = box(row, 0, 0, 14, 8, value and "Accent" or "LineStrong", 100, "Switch")
                    track.AnchorPoint = Vector2.new(1, 0.5)
                    track.Position = UDim2.new(1, -2, 0.5, 0)
                    local knob = box(track, 0, 0, 6, 6, value and "ToggleKnob" or "Text", 100, "Knob")
                    knob.AnchorPoint = Vector2.new(value and 1 or 0, 0.5)
                    table.insert(
                        switches,
                        { track = track, knob = knob, scale = createInstance("UIScale", { Parent = track }) }
                    )
                elseif kind == "Button" then
                    line(row, math.floor((width - length) / 2), center - 1, length, "Text")
                else
                    line(row, 2, center - 1, length)
                    if kind == "ColorPicker" then
                        box(row, width - 8, center - 3, 6, 6, entry.el.Color or "Accent", 2)
                    elseif kind ~= "Paragraph" then
                        line(row, width - 10, center - 1, 7, "TextFaint")
                    end
                end
            end
            for index, sections in ipairs(groups) do
                local colWidth = math.floor((sw - side - 6 - (#groups - 1) * 2) / #groups)
                local x = side + 3 + (index - 1) * (colWidth + 2)
                local top = head + 4
                for _, section in ipairs(sections) do
                    if top + 6 > sh - 1 then
                        break
                    end
                    line(screen, x + 1, top, math.min(13, colWidth - 4), "TextFaint")
                    top += 4
                    local body = box(screen, x, top, colWidth, 0, "SectionSurface", 2, "Section")
                    local used = 1
                    for _, entry in ipairs(section.rows) do
                        local meter = entry.kind == "Slider" or entry.kind == "ProgressBar"
                        local height = meter and 11 or 10
                        if top + used + height + 1 > sh - 1 then
                            break
                        end
                        drawRow(body, entry, used, colWidth - 2, height)
                        used += height + 1
                    end
                    body.Size = UDim2.fromOffset(colWidth, used)
                    top += used + 3
                end
            end
        end

        return function(gui, theme, viewport, connect, window, titleIcon, state, content)
            local backdrop = createInstance("Frame", {
                Name = "DeviceSelection",
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Active = true,
                ZIndex = 100,
                Parent = gui,
            })

            local card = createInstance("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(width, height),
                BackgroundColor3 = theme:Slot("Surface"),
                BorderSizePixel = 0,
                Active = true,
                ClipsDescendants = true,
                ZIndex = 101,
                Parent = backdrop,
            })
            local cardCorner = corner(card, geometry.WindowRadius)
            local cardOutline = createInstance("UIStroke", {
                Color = theme:Slot("LineStrong"),
                Thickness = 1,
                Transparency = 0.28,
                Parent = card,
            })
            local cardScale = createInstance("UIScale", { Scale = 1, Parent = card })
            local selectorContent = createInstance("Frame", {
                Name = "DeviceOptions",
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                ZIndex = 2,
                Parent = card,
            })

            local function label(parent, text, x, y, w, h, size)
                return createInstance("TextLabel", {
                    Position = UDim2.fromOffset(x, y),
                    Size = UDim2.fromOffset(w, h),
                    BackgroundTransparency = 1,
                    FontFace = fonts.Medium,
                    TextSize = size,
                    TextColor3 = theme:Slot("Text"),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = text,
                    Parent = parent,
                })
            end
            local title = label(
                selectorContent,
                window.Title,
                geometry.HeaderPad,
                0,
                width - geometry.WinBtn * 2 - 28,
                geometry.Header,
                14
            )
            title.Name = "DeviceTitle"
            if titleIcon then
                titleIcon:Attach(title, geometry.Header)
            end
            local buttons = createInstance("Frame", {
                Position = UDim2.new(1, -2 * geometry.WinBtn, 0, 0),
                Size = UDim2.fromOffset(2 * geometry.WinBtn, geometry.Header),
                BackgroundTransparency = 1,
                Parent = selectorContent,
            })
            local caption = captions(buttons, cardCorner, theme, connect)
            local minimize, minus = caption(0, "minus", false)
            local close = caption(geometry.WinBtn, "x", true)
            minimize.Name, close.Name = "Minimize", "Close"
            local plus = icon(minimize, "plus", 18, theme.TextFaint)
            plus.Position, plus.ZIndex, plus.Visible = minus.Position, 2, false
            local body = createInstance("Frame", {
                Name = "Choices",
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, geometry.Header),
                Size = UDim2.fromOffset(width, height - geometry.Header),
                Parent = selectorContent,
            })
            label(body, "Choose your device", 22, 17, 400, 26, 20).FontFace = fonts.Semibold
            local function option(name, offset)
                local button = createInstance("TextButton", {
                    Name = name,
                    Position = UDim2.fromOffset(offset, 60),
                    Size = UDim2.fromOffset(204, 152),
                    BackgroundColor3 = theme:Slot("SectionSurface"),
                    BorderSizePixel = 0,
                    Text = "",
                    AutoButtonColor = false,
                    Parent = body,
                })
                corner(button, 9)
                local border = createInstance("UIStroke", {
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    Color = theme:Slot("LineStrong"),
                    Parent = button,
                })
                label(button, name, 16, 108, 142, 28, 16)
                local arrow = icon(button, "chevron-right", 18, theme.TextMuted)
                arrow.Position = UDim2.fromOffset(172, 113)
                local function hover(active)
                    tween(button, 0.13, { BackgroundColor3 = active and theme.Overlay or theme.SectionSurface })
                    tween(border, 0.13, { Color = active and theme.Accent or theme.LineStrong })
                    tween(arrow, 0.13, { ImageColor3 = active and theme.AccentText or theme.TextMuted })
                end
                button.MouseEnter:Connect(function()
                    hover(true)
                end)
                button.MouseLeave:Connect(function()
                    hover(false)
                end)
                button.SelectionGained:Connect(function()
                    hover(true)
                end)
                button.SelectionLost:Connect(function()
                    hover(false)
                end)
                return button
            end
            local desktop = option("Desktop", 22)
            local mobile = option("Mobile", 238)
            local switches = {}
            local function centerSwitches()
                local scale = cardScale.Scale
                local diameter = math.max(4, math.round(8 * scale))
                local span = math.round(diameter * geometry.SwitchW / geometry.SwitchH)
                local pad = math.max(1, math.round(diameter / 6))
                local d = diameter - pad * 2
                for _, switch in ipairs(switches) do
                    local edge = switch.knob.AnchorPoint.X
                    switch.scale.Scale = 1 / scale
                    switch.track.Size = UDim2.fromOffset(span, diameter)
                    switch.knob.Size = UDim2.fromOffset(d, d)
                    switch.knob.Position = UDim2.new(edge, edge == 1 and -pad or pad, 0.5, 0)
                end
            end
            local pending = false
            local function schedule()
                if pending or not state.deviceSelectionPending then
                    return
                end
                pending = true
                task.defer(function()
                    pending = false
                    if not backdrop.Parent or not state.deviceSelectionPending then
                        return
                    end
                    local tabs, groups = snapshot(state)
                    table.clear(switches)
                    for _, button in ipairs({ desktop, mobile }) do
                        local previous = button:FindFirstChild("Preview")
                        if previous then
                            previous:Destroy()
                        end
                        drawPreview(button, theme, button == mobile, window, tabs, groups, switches)
                    end
                    centerSwitches()
                end)
            end
            local added = content.DescendantAdded:Connect(schedule)
            local removed = content.DescendantRemoving:Connect(schedule)
            local function stopPreview()
                added:Disconnect()
                removed:Disconnect()
            end
            backdrop.Destroying:Once(stopPreview)
            cardScale:GetPropertyChangedSignal("Scale"):Connect(centerSwitches)
            schedule()
            minimize.Activated:Connect(function()
                local collapsed = body.Visible
                backdrop.Active = not collapsed
                body.Visible, minus.Visible, plus.Visible = not collapsed, not collapsed, collapsed
                tween(card, 0.18, { Size = UDim2.fromOffset(width, collapsed and geometry.Header or height) })
            end)
            close.Activated:Connect(function()
                window:Destroy()
            end)
            local allowFit = true
            local function lockFit()
                stopPreview()
                allowFit = false
                body.Visible = true
                selectorContent.Interactable = false
                core.killTween(card, "Size")
            end
            local function fit()
                if not backdrop.Parent or not allowFit then
                    return
                end
                local size = gui.AbsoluteSize
                if size.X <= 0 or size.Y <= 0 then
                    size = viewport()
                end
                local preferred = math.max(0.85, math.min(size.X / 1280, size.Y / 720))
                cardScale.Scale = math.max(0.1, math.min(preferred, (size.X - 28) / width, (size.Y - 28) / height))
            end

            connect(gui:GetPropertyChangedSignal("AbsoluteSize"), fit)
            fit()
            return backdrop, desktop, mobile, card, cardScale, selectorContent, cardOutline, cardCorner, lockFit
        end
    end
end)()
components.TitleIcon = (function()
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
end)()
components.KeyBox = (function()
    local errors = {
        invalid = "Invalid key",
        expired = "Key expired",
        limited = "Too many attempts. Try later.",
        timeout = "Timed out. Try again.",
        unavailable = "Could not verify. Try again.",
    }

    return function(ctx, components, tab, value)
        local cfg = type(value) == "function" and { Callback = value } or ctx.normCfg(value)
        local verify = cfg.Verify
        if cfg.Endpoint then
            assert(not verify, "Choose Verify or Endpoint")
            verify = components.KeyVerifier.Endpoint(cfg.Endpoint)
        end
        assert(verify == nil or type(verify) == "function", "Verify must be a function")
        local mount, count = components.ProviderCards(ctx, components.ProviderIcons, components.KeyVerifier, cfg)
        local parent = tab.IsKeyTab and tab or tab:Section({ Name = cfg.Title or "Key", Icon = cfg.Icon or "key" })
        if cfg.Description then
            parent:Label(cfg.Description)
        end
        local row = ctx.New("Frame", {
            Name = "KeyEntry",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 36),
            Parent = parent.Rows,
        })
        if cfg.LinksOnly then
            assert(count > 0, "Expected at least one provider")
            local links = {}
            local height = mount(links, row, 0)
            local status = ctx.New("TextLabel", {
                Name = "Status",
                Text = "",
                TextSize = 13,
                FontFace = ctx.F.Regular,
                TextColor3 = ctx.theme:Slot("TextMuted"),
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 18),
                Position = UDim2.fromOffset(0, height + 8),
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = row,
            })
            function links:Status(message)
                status.Text = message or ""
            end
            row.Size = UDim2.new(1, 0, 0, height + 26)
            cfg.Flag = nil
            return ctx.finishElement("Providers", links, cfg, row, links.Cards, nil, function(enabled)
                for _, card in ipairs(links.Cards) do
                    card.Interactable = enabled
                end
            end)
        end
        local entry = ctx.New("Frame", {
            Name = "Entry",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 36),
            Parent = row,
        })
        local buttonText = tostring(cfg.ButtonText or (verify and "Verify" or "Execute"))
        local width = math.clamp(math.ceil(ctx.measureText(buttonText, 14, ctx.F.Medium)) + 24, 78, 140)
        local box = ctx.New("TextBox", {
            Name = "Key",
            Size = UDim2.new(1, -width - 8, 1, 0),
            Text = verify and "" or tostring(cfg.Value or ""),
            PlaceholderText = cfg.Placeholder or cfg.Text or "Key",
            ClearTextOnFocus = false,
            TextColor3 = ctx.theme:Slot("Text"),
            PlaceholderColor3 = ctx.theme:Slot("TextMuted"),
            BackgroundColor3 = ctx.theme:Slot("SectionSurface"),
            BorderSizePixel = 0,
            TextSize = 14,
            FontFace = ctx.F.Regular,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = entry,
        })
        ctx.padding(box, 0, 11, 0, 11)
        ctx.corner(box, ctx.GEO.ControlRadius)
        local edge = ctx.New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = ctx.theme.LineStrong,
            Parent = box,
        })
        local button = ctx.New("TextButton", {
            Name = "Submit",
            Text = buttonText,
            FontFace = ctx.F.Medium,
            TextSize = 14,
            TextColor3 = ctx.theme:Slot("Text"),
            BackgroundColor3 = ctx.theme:Slot("Overlay"),
            Position = UDim2.fromScale(1, 0),
            AnchorPoint = Vector2.new(1, 0),
            Size = UDim2.new(0, width, 1, 0),
            BorderSizePixel = 0,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = entry,
        })
        ctx.corner(button, ctx.GEO.ControlRadius)
        local field = { Text = box.Text, Value = box.Text, Box = box, Button = button, Busy = false }
        local status
        if verify or count > 0 then
            status = ctx.New("TextLabel", {
                Name = "Status",
                Text = "",
                TextSize = 13,
                FontFace = ctx.F.Regular,
                Size = UDim2.new(1, 0, 0, 18),
                Position = UDim2.fromOffset(0, 40),
                TextTruncate = Enum.TextTruncate.AtEnd,
                BackgroundTransparency = 1,
                Parent = row,
            })
        end
        function field:Status(message, color)
            if not status then
                return
            end
            status.Text = message or ""
            status.TextColor3 = ctx.theme[color or "TextMuted"]
        end
        local cardsHeight = mount(field, row, 64)
        row.Size = UDim2.new(1, 0, 0, count > 0 and 64 + cardsHeight or status and 58 or 36)
        local function outline()
            edge.Color = box:IsFocused() and ctx.theme.Accent or ctx.theme.LineStrong
        end
        ctx.theme:Watch(edge, outline)
        box.Focused:Connect(outline)

        local generation = 0
        local function busy(pending)
            field.Busy = pending
            local enabled = not field.Disabled and not pending
            box.TextEditable, button.Interactable = enabled, enabled
            button.Text = pending and "Checking" or buttonText
            button.TextTransparency = enabled and 0 or 0.35
            for _, card in ipairs(field.Cards) do
                card.Interactable = enabled
            end
        end
        local function changed()
            if box.Text == field.Text then
                return
            end
            generation += 1
            field.Text, field.Value = box.Text, box.Text
            if field.Busy then
                busy(false)
            end
            field:Status()
        end
        box:GetPropertyChangedSignal("Text"):Connect(changed)
        function field:Set(text)
            box.Text = tostring(text or "")
            changed()
        end
        local function alive(id)
            return id == generation
                and row.Parent
                and not ctx.state.destroyed
                and not field.Destroyed
                and not field.Disabled
        end
        local timeout = math.clamp(ctx.finiteNumber(cfg.Timeout) or 12, 1, 60)
        function field:Submit()
            if self.Disabled or self.Destroyed or self.Busy or ctx.state.destroyed then
                return
            end
            changed()
            if not verify then
                self.Busy = true
                cfg.Callback(self.Text, self)
                self.Busy = false
                return
            end
            if #self.Text > 2048 then
                self:Status(errors.invalid, "Error")
                return
            end
            local key = self.Text:match("^%s*(.-)%s*$")
            if key == "" then
                self:Status("Enter your key")
                return
            end
            if #key > 1024 or key:find("%c") then
                self:Status(errors.invalid, "Error")
                return
            end
            generation += 1
            local id = generation
            busy(true)
            self:Status("Verifying key…")
            local function finish(valid, result)
                if not alive(id) or box.Text ~= self.Text then
                    return
                end
                generation += 1
                busy(false)
                if not valid then
                    local reason = type(result) == "string" and result or "invalid"
                    self:Status(errors[reason] or errors.unavailable, "Error")
                    return
                end
                self:Set("")
                self:Status("Key verified", "Success")
                if cfg.OnVerified then
                    local ok = pcall(cfg.OnVerified, result, self, key)
                    if not ok and not self.Destroyed then
                        self:Status("Could not open. Try again.", "Error")
                    end
                end
            end
            local timer = task.delay(timeout, function()
                finish(false, "timeout")
            end)
            task.spawn(function()
                local ok, valid, result = pcall(verify, key)
                if not alive(id) then
                    return
                end
                task.cancel(timer)
                if not ok or type(valid) ~= "boolean" then
                    finish(false, "unavailable")
                else
                    finish(valid, result)
                end
            end)
        end
        box.FocusLost:Connect(function(enter)
            outline()
            if enter then
                field:Submit()
            end
        end)
        button.Activated:Connect(function()
            field:Submit()
        end)
        ctx.registerSearch(row, cfg.Text or "Key", parent)
        cfg.Flag = nil
        return ctx.finishElement("KeyBox", field, cfg, row, { box, button }, nil, function(enabled)
            if not enabled then
                generation += 1
                field:Status()
            end
            busy(false)
        end)
    end
end)()
components.ProviderCards = (function()
    local brands = {
        workink = { id = "WorkInk", name = "Work.ink" },
        linkvertise = { id = "Linkvertise", name = "Linkvertise" },
        luarmor = { id = "Luarmor", name = "Luarmor" },
    }
    local assets = {}

    local function providers(cfg, verifier)
        local result = {}
        local function add(name, url, image)
            assert(type(name) == "string" and name:find("%S"), "Expected a provider name")
            assert(verifier.IsLink(url), "Expected an HTTPS key link for " .. name)
            local brand = brands[name:lower():gsub("[%s%.%-_]", "")]
            table.insert(result, {
                Id = brand and brand.id or name,
                Name = brand and brand.name or name,
                Url = url,
                Image = image,
            })
        end
        if cfg.Provider then
            add(cfg.Provider, cfg.Link or cfg.Url, cfg.Image)
        end
        local list = cfg.Providers or {}
        if #list == 0 then
            for name, url in pairs(list) do
                add(name, url)
            end
            table.sort(result, function(a, b)
                return a.Name < b.Name
            end)
        else
            for _, item in ipairs(list) do
                add(item.Name or item.Provider, item.Link or item.Url, item.Image)
            end
        end
        return result
    end

    local function addIcon(ctx, card, item, icons)
        local uri = item.Image or assets[item.Id]
        if not uri and icons[item.Id] then
            uri = ctx.Media.ImportPNG(icons[item.Id])
            assets[item.Id] = uri
        end
        local badge = ctx.New("TextLabel", {
            Name = "Badge",
            Text = item.Name:sub(1, 1):upper(),
            TextSize = 13,
            FontFace = ctx.F.Medium,
            TextColor3 = ctx.theme:Slot("Text"),
            Size = UDim2.fromOffset(22, 22),
            Position = UDim2.new(0, 10, 0.5, -11),
            BackgroundColor3 = item.Id == "Linkvertise" and Color3.fromRGB(248, 248, 248) or ctx.theme:Slot("Overlay"),
            BorderSizePixel = 0,
            Parent = card,
        })
        ctx.corner(badge, 6)
        if not uri then
            return
        end
        local image = ctx.New("ImageLabel", {
            Name = "Icon",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Image = tonumber(uri) and "rbxassetid://" .. uri or uri,
            Parent = badge,
        })
        ctx.corner(image, 6)
        local function refresh()
            badge.TextTransparency = image.IsLoaded and 1 or 0
        end
        image:GetPropertyChangedSignal("IsLoaded"):Connect(refresh)
        refresh()
    end

    return function(ctx, icons, verifier, cfg)
        local items = providers(cfg, verifier)
        local function mount(field, row, top)
            local cards, theme = {}, ctx.theme
            local copy = cfg.Copy or ctx.Media.Runtime("setclipboard") or ctx.Media.Runtime("toclipboard")
            local manual
            local function selectLink(url, position)
                if not manual then
                    manual = ctx.New("TextBox", {
                        Name = "Link",
                        ClearTextOnFocus = false,
                        TextEditable = false,
                        TextSize = 13,
                        FontFace = ctx.F.Regular,
                        TextColor3 = theme:Slot("Text"),
                        BackgroundColor3 = theme:Slot("SectionSurface"),
                        BorderSizePixel = 0,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Size = UDim2.new(1, 0, 0, 38),
                        ZIndex = 5,
                        Parent = row,
                    })
                    ctx.padding(manual, 0, 10, 0, 10)
                    ctx.corner(manual, ctx.GEO.ControlRadius)
                    manual.FocusLost:Connect(function()
                        manual.Visible = false
                    end)
                end
                manual.Position = position
                manual.Visible = true
                manual.Text = url
                manual:CaptureFocus()
                manual.CursorPosition, manual.SelectionStart = #url + 1, 1
            end
            for i, item in ipairs(items) do
                local card = ctx.New("TextButton", {
                    Name = item.Id,
                    Text = "",
                    Size = UDim2.new(1, 0, 0, 38),
                    Position = UDim2.fromOffset(0, top + (i - 1) * 45),
                    BorderSizePixel = 0,
                    BackgroundColor3 = theme:Slot("SectionSurface"),
                    Parent = row,
                })
                ctx.corner(card, ctx.GEO.ControlRadius)
                addIcon(ctx, card, item, icons)
                ctx.New("TextLabel", {
                    Name = "Provider",
                    Text = item.Name,
                    TextSize = 14,
                    FontFace = ctx.F.Medium,
                    TextColor3 = theme:Slot("Text"),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Position = UDim2.fromOffset(42, 0),
                    Size = UDim2.new(1, -87, 1, 0),
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    BackgroundTransparency = 1,
                    Parent = card,
                })
                local icon = ctx.icon(card, "copy", 16, theme.TextMuted)
                icon.Position = UDim2.new(1, -28, 0.5, -8)
                theme:Bind(icon, "ImageColor3", "TextMuted")
                local busy = false
                card.Activated:Connect(function()
                    if busy or field.Disabled or field.Destroyed or field.Busy then
                        return
                    end
                    busy = true
                    local ok, result = false, nil
                    if copy then
                        ok, result = pcall(copy, item.Url)
                    end
                    busy = false
                    if field.Destroyed or field.Disabled or field.Busy or not row.Parent then
                        return
                    end
                    if ok and result ~= false then
                        field:Status(item.Name .. " link copied")
                    else
                        selectLink(item.Url, card.Position)
                        field:Status("Copy the selected link")
                    end
                end)
                cards[i] = card
            end
            field.Cards = cards
            return #cards == 0 and 0 or #cards * 45 - 7
        end
        return mount, #items
    end
end)()
components.ProviderIcons = (function()
    return {
        WorkInk = "\x89\x50\x4e\x47\x0d\x0a\x1a\x0a\x00\x00\x00\x0d\x49\x48\x44\x52\x00\x00\x00\x2c\x00\x00\x00\x2c\x08\x06\x00\x00\x00\x1e\x84\x5a\x01\x00\x00\x00\x01\x73\x52\x47\x42\x00\xae\xce\x1c\xe9\x00\x00\x00\x04\x67\x41\x4d\x41\x00\x00\xb1\x8f\x0b\xfc\x61\x05\x00\x00"
            .. "\x00\x09\x70\x48\x59\x73\x00\x00\x0e\xc3\x00\x00\x0e\xc3\x01\xc7\x6f\xa8\x64\x00\x00\x06\xfd\x49\x44\x41\x54\x58\x47\xc5\x59\x6b\x6c\x54\x45\x14\x9e\x54\x48\x90\x00\x92\x10\x14\x12\xa2\x21\x10\x13\x12\x1f\x60\x88\xe1\x97\x51\x4c\xd4\x18\x35\x31\x3e\xa2\x31"
            .. "\x26\x04\xd0\x40\xa1\xd0\xee\xbd\xdd\xdd\x42\xa5\xc8\xcb\x0a\x48\x5b\x5a\xba\x77\x9f\x2d\x6d\x29\x85\x82\x80\xa4\x40\xa2\x86\x57\x10\x90\x80\x08\xf2\x6c\x79\x18\x2c\xa6\x50\x8a\xb5\xd0\xb2\xdd\xd2\xf1\x9c\xb9\xe7\xba\x77\x77\x67\x77\x6f\xe9\xb6\xfd\x9a\x2f"
            .. "\xbb\x7b\xef\xcc\x9c\xef\xce\x9c\x73\xe6\xcc\x2d\x4b\x09\xdc\x8e\x27\x98\x2f\x7b\x2a\xf3\xd9\x3f\x61\xde\x6c\x85\x79\x94\x15\xcc\xad\xae\x06\x2e\x87\xdf\x59\x70\xef\x23\xe6\x73\x4c\x61\x25\x79\xc3\xa8\xc7\x00\xa0\xd2\x3e\x8e\xf9\x9c\xe9\x20\xb2\x0e\x44\x35"
            .. "\xb1\x80\x93\xb3\xaa\x5c\xce\xaa\x97\xc4\x12\xaf\xfb\x1d\x1c\xda\xdd\x84\xcf\x1d\xcc\x6f\x9f\xc5\xbc\x0b\x9e\xa2\x91\xfa\x18\x5a\xf6\x4b\x60\xb4\x1c\x84\xb6\x09\x31\x95\x24\xc6\x93\xcd\x61\x46\xe3\x13\xef\x1b\x0f\xb5\xe9\x2b\x0e\xfd\x5b\xa0\x9f\x8b\x79\xed"
            .. "\x93\x68\xe4\x14\x63\x5d\xe6\x58\xe6\x77\x7a\xc1\x48\xb7\x10\xea\xb3\xcb\x85\x59\x25\x3e\x24\x8e\xe3\x77\x04\xc1\x5d\x0a\x58\xc1\xc2\x91\x64\x29\x05\x70\x83\x0f\x06\x9c\x7f\xb3\xcd\x60\xc0\xdb\x4b\xa1\xd1\xc4\x07\xdf\x9c\x07\xb3\xef\xb8\xca\x3c\xb6\x37\xc9"
            .. "\x62\x2f\xe0\xb5\xe7\x8b\x65\x2c\xcf\xe1\x4c\x93\x18\x4c\x05\x71\xdc\x8d\x8b\x74\x7a\x14\x07\x59\x7e\x04\x78\xed\x15\xac\x66\x29\x06\x8b\xdc\x50\xaa\x69\xcc\xb6\xa6\x16\x91\x82\x1e\xc0\xad\x54\x0a\xb1\xb2\x81\xfb\x92\x18\x9c\x35\x28\x5a\x29\x24\x25\x16\xe0"
            .. "\xb2\xe5\x0f\x88\x58\x83\x86\xe8\x52\x45\x21\x45\x09\xe0\x52\xdf\x17\x3e\x9b\xea\xe0\xea\x29\xd1\x3d\xca\xc1\xa7\x35\xe5\x15\x52\x26\x81\x3f\x63\x34\xf8\x6b\xb3\x08\x30\xd9\x20\xfd\xcd\x8a\xc5\x18\x3f\x57\x99\x3b\x6f\x28\x29\x8c\x82\xcb\x16\x20\xa7\x97\x0f"
            .. "\x30\x10\x14\xfe\xac\xae\x22\x85\x26\x94\x2a\xcf\x89\x4d\x61\xc0\x5c\x41\x91\x5c\x03\xea\x5b\x7a\x07\xf3\x40\x29\x10\x01\xcc\x0a\xb8\xf3\xc8\x3a\xf5\x15\x5d\x59\x9c\x15\xcd\xe5\x6c\xfd\x3c\xce\x4a\x16\x70\x56\x3c\x1f\x7d\x36\xb6\x9d\xbe\xea\x6b\x49\x29\xa0"
            .. "\x4c\x1d\x03\x91\xd9\xde\xeb\xed\xd6\x32\x21\x0b\x14\xcf\xe3\xc3\xfd\x39\x7c\xee\xe1\x6d\x7c\xcb\x95\xd3\x7c\x7f\x63\x03\xdf\x70\xee\x08\x7f\xdc\x03\x1a\x34\x5b\x64\x7b\xac\x41\x34\xf5\x36\x2b\x49\xa7\x6a\xcf\xad\xa4\x27\x9d\xdd\xd2\x4c\xce\x36\x2c\x8c\x1d"
            .. "\xac\xc7\x04\xb1\xeb\xd3\xf9\xb4\xef\x0b\x79\x43\x6b\x33\x8f\xc6\x84\x9a\x7c\xb0\x03\xb3\x1d\xdd\xaf\x0a\x0a\x26\xb7\xfa\x81\x21\x78\xaf\xa8\xba\xa2\x1b\x19\x04\xb1\x4f\x56\x2c\xe5\xe3\xab\x57\xf1\x34\x34\x88\xcb\xe8\x7a\x44\xe1\xb0\xf4\x13\x36\xad\xe4\xad"
            .. "\x9d\x0f\x48\x62\x18\xc7\x9a\xfe\xe4\x69\x38\x31\x32\xb7\xc0\x0a\x4f\x53\x2b\x18\x14\xd7\xc3\x99\x4b\xb9\x23\x9c\x3b\xba\x11\x12\x66\xf5\xd9\xcd\xdf\xf0\xe6\x8e\xfb\xbc\xf3\x61\x17\xbf\x70\xb7\x89\xe7\x1c\xab\xe3\x83\x70\x50\x9c\x71\x7c\x00\x6c\x87\xc9\x1e"
            .. "\x8d\xe1\xc3\x18\x44\x9f\x8c\x1e\x0f\x66\x77\xdb\xd5\x33\x24\x31\x12\xb3\x0e\x6e\xd5\xfb\x45\xf7\x41\x96\x61\x2d\xa3\x34\x40\x7d\x9b\x39\x55\x88\x8d\x57\xcf\x96\x64\xf0\xc9\xdb\x0b\x68\xc8\x30\x0e\xdc\x6c\xe0\xc3\x30\xa3\xa0\x48\x6c\x07\x9f\x63\x2b\xbf\xe6"
            .. "\x33\xf6\xd7\xf0\xd9\x07\x6b\x81\x5b\xf9\x6b\xbb\xb5\xf0\x7d\x24\x2c\xf5\x33\xd5\x2b\x79\xe8\xe1\x43\x1a\x25\x8c\xbb\xc1\x76\x3e\xb2\x0c\x56\xd9\xdc\xde\x4c\xb4\xa5\xa9\x5d\x98\x7b\x3f\x15\x3b\x9b\xac\x11\x12\x7c\x36\x0d\x66\xf3\x7c\x4b\x13\x0d\x1d\x46\xc5"
            .. "\xe5\x93\x7a\x84\xe3\x6c\x97\xcc\xe7\x3f\xfd\x55\x4f\x77\xc2\x78\xa1\x76\xad\x78\x68\x31\x56\xe1\x1c\x9e\x7b\x62\x1f\xdd\x89\x84\xef\xc2\x71\x71\x3f\xc6\xbe\x99\x58\xcd\x81\xb1\xec\xa4\x01\x07\x03\x15\x9d\x3d\x4c\x43\x47\x62\xd2\xd6\x35\xe2\xfe\xd3\x30\x73"
            .. "\x5d\xdd\xb1\x33\xb7\xfc\xe4\x8f\xba\x10\x78\xf0\xc7\xe0\xc1\x64\x81\x86\x98\xb6\xb3\x58\xee\x42\x66\x62\xe0\xc1\x97\x95\x49\x05\xc3\x2c\xbe\xb5\xc7\x4b\x43\x47\x22\xf3\x97\x5d\x9c\xe5\x7f\x0e\xe9\x69\x3b\x5d\x89\xc4\x99\x3b\x37\xff\xcf\xb7\x6f\xd4\xc9\xc7"
            .. "\x38\xdd\xdc\xa8\xbb\x82\x2c\xd8\xcc\xc4\xc0\x83\x2f\xab\x93\x0a\x06\x83\x23\x02\xb9\xbc\xe5\x41\x3b\x99\x08\xa3\xaa\x1e\xdc\x62\xed\x4c\x70\x87\xcb\x74\x25\x16\xcf\xd7\x7e\x07\x6d\x66\xf1\xda\x38\xc1\x96\x71\x64\x67\x72\x77\x40\xa2\x4e\x78\xaa\x15\x49\x05"
            .. "\x23\x61\x96\x77\x5d\x3f\x47\x26\xc2\x38\x71\xeb\x06\x1f\x03\xc1\xd6\x1e\xea\xa4\x2b\xb1\x50\x8e\xee\xe6\x43\x20\x68\xda\xbb\x62\xdb\xdc\x0b\x05\x45\xca\x64\xa5\x98\x71\x24\x76\xcd\x14\x33\xac\x41\xcd\x69\x45\x30\x2c\xe9\x9c\x43\xb1\xcb\xde\x78\xaf\x55\xf8"
            .. "\x69\x22\xec\xbb\x71\x91\x2f\x04\xd7\x91\x61\x53\xfd\xa9\xf8\xa9\x2c\x9a\x98\x1c\x20\x07\x7f\x9c\x30\x4b\x18\x84\x94\x34\x11\x76\xa1\xae\xee\x6e\x32\xa5\x23\x04\x81\xd6\x16\xb5\x09\x9c\x87\x5c\x7d\x1f\x66\xce\x40\x47\x57\x88\xb7\x06\x3b\xe8\x57\x24\x44\xea"
            .. "\xc3\x4c\x23\xb3\x69\x26\xa6\x5d\x2c\x7b\x99\x47\x9d\x0c\xc7\xec\xf8\x79\xd8\x20\x06\x04\x04\xc6\x6f\x10\x20\xc9\x30\xe3\xc0\x16\x11\x48\xc9\x70\xf1\xee\x2d\x9e\x86\x3b\xa6\x95\xed\x1e\xeb\x1c\x4d\xed\x84\xa0\x83\xe2\x58\x53\xf5\x37\x37\xb2\x86\x66\x42\x60"
            .. "\x7c\x7b\x7a\x3f\x99\x93\x03\x77\xc3\x11\x81\xc5\xbc\xfc\xd2\x09\xba\x12\x1f\x8e\xe3\x75\xd6\x82\x0d\x29\x4e\xed\xca\x45\xbd\x96\xf0\xa8\xbb\x2c\xb9\x05\x54\x58\xaf\xee\x76\x91\x39\x39\x70\x05\xd8\xba\x2f\xf8\x17\xb0\xdb\x25\xc2\x03\x70\x93\x71\x55\xcb\x69"
            .. "\x7b\x97\xd8\x8a\x26\xc6\x99\xa6\xfa\x74\xc1\xee\xec\x99\x96\x02\x0f\xd2\xdb\x50\x28\x09\x9b\xda\xdb\xc8\x6c\x2c\x0a\xce\x1c\x12\x69\x0e\x37\x94\x6e\xf8\x8b\x87\x1d\xd7\xce\x8a\xba\x42\x6a\x47\x46\x9c\xd0\x52\xdb\x3b\xba\xe0\x62\xe7\x28\xb8\xf8\x6f\xdc\x02"
            .. "\xc8\x4c\x30\x52\x7b\xe5\x77\x32\x1b\x8b\x77\xf7\x05\x44\xd4\xa7\xc1\x09\xa2\xfe\x9f\xdb\x74\x35\x16\x6f\xef\xf5\x5b\x17\xac\x17\x3e\x8d\xac\x2c\x6f\x88\x2e\x18\xe1\xb6\xb9\xc5\xab\x28\x59\x07\x33\x41\xcc\x67\x3f\x57\x93\xd9\x48\x04\xc1\x7f\x47\x95\x43\xae"
            .. "\xc4\x5d\x0b\xda\x69\xe7\x8f\xd2\x9d\x48\x5c\x6f\x6b\xe1\x83\xf1\x48\x64\xb5\x44\x15\x27\x0e\x65\x19\x29\x25\x94\x64\x4d\x84\x48\x0c\x25\x3d\x75\x40\xb6\x18\x04\x19\x05\x7d\x34\xf7\xd7\xbd\x7c\x91\x89\xd3\x31\x45\x19\x3e\x09\xee\x33\x7a\x63\x1e\xb7\x1d\xfd"
            .. "\x81\x2f\xa6\xfb\xf8\xe9\x3c\xbe\x87\xbf\xb8\x6d\x9d\x48\x93\x31\x63\xcb\x18\xc0\x0c\x86\xab\x9f\x33\x9a\x94\x9a\x80\x6f\x5b\xf4\x53\xaa\xbc\xb3\x41\x4c\x71\x45\xb0\x9c\x45\x10\xe1\x66\x46\x14\x2f\x90\x26\x8d\x33\x5b\x44\x3b\xf8\x8d\x62\x93\xa5\x51\x83\xa8"
            .. "\xc7\xa5\xe4\x90\xc2\x28\x14\x65\x8c\x80\x13\xea\x0d\x51\xc6\xc9\x3a\xf7\x27\x71\xd2\xf4\x53\xd0\x1f\xcc\xfd\xe5\x60\x52\x28\x81\x66\x7b\x5d\x08\xee\xb7\x03\x69\x1c\xa2\x2b\x04\x1c\x21\xc8\x0c\x53\x48\x59\x02\x6c\xc8\x72\x88\xa5\xb0\xba\x6c\xa9\x26\x9e\x2e"
            .. "\x30\xcd\x96\xda\x66\x92\x22\x0b\xc0\x57\x9e\xf8\x42\xb0\xbf\x45\xa3\x58\xcc\x0a\x2e\x65\x09\x29\xe9\x01\x3c\x6a\xa1\xe8\xdc\x1f\xee\x81\x3e\x8b\xfb\x00\x96\x90\x8f\x24\xd6\x80\x5b\x55\xc5\x3e\x8e\x2f\xe6\xfa\xf2\x9d\x1b\x06\x58\x99\x33\x08\x31\x34\x9b\x2c"
            .. "\xf7\x02\x1e\x65\x3a\x04\xc0\x25\x31\xdb\x56\x76\xc3\x9e\x10\x8b\x2e\x1c\x37\xe0\x3c\x05\x69\xf0\x65\xb2\x98\x02\xe0\x6b\x22\xbf\x63\x15\xb0\x4d\xec\x88\x56\xaa\xbb\x44\x2c\x43\xa1\x30\x8e\xdf\x71\x07\xca\xdb\x45\x89\x53\x57\x6f\xe0\x51\xc6\x83\x91\x35\xc0"
            .. "\x46\x51\x90\xa0\xcf\xe1\x5e\x8f\xc1\xe2\x91\x08\x43\xe2\x75\xbc\x8f\xae\x85\xed\x71\xf9\x7d\xf6\x6b\x20\x74\x19\xd3\x32\xc7\xd2\xc8\x7d\x0c\xfc\x77\xad\x3f\xe7\x43\x30\x5a\x0e\x9b\xcd\x25\x10\x15\x12\xf9\x1b\x8f\xe2\x28\x0a\xd3\x12\x7e\xe2\x43\xa1\x50\x8f"
            .. "\x1a\x84\x76\xe7\xe0\x41\x3d\xcc\xe7\x7c\x0f\x66\x34\xce\x4b\xea\x44\x60\xec\x3f\xca\x72\x6b\xa0\xa7\x3c\xf7\xad\x00\x00\x00\x00\x49\x45\x4e\x44\xae\x42\x60\x82",
        Linkvertise = "\x89\x50\x4e\x47\x0d\x0a\x1a\x0a\x00\x00\x00\x0d\x49\x48\x44\x52\x00\x00\x00\x2c\x00\x00\x00\x2c\x08\x06\x00\x00\x00\x1e\x84\x5a\x01\x00\x00\x00\x01\x73\x52\x47\x42\x00\xae\xce\x1c\xe9\x00\x00\x00\x04\x67\x41\x4d\x41\x00\x00\xb1\x8f\x0b\xfc\x61\x05\x00\x00"
            .. "\x00\x09\x70\x48\x59\x73\x00\x00\x0e\xc3\x00\x00\x0e\xc3\x01\xc7\x6f\xa8\x64\x00\x00\x03\x4a\x49\x44\x41\x54\x58\x47\xed\x96\x4f\x48\x14\x71\x14\xc7\x5f\x16\x15\x46\x22\x42\x48\xd0\xc1\x43\x14\x51\x50\xd1\xa1\x22\x28\xe8\xcf\xa5\x3a\x48\xe0\xa1\x40\xe8\xd0"
            .. "\x21\xa3\x28\x0a\x22\x0f\x61\xd0\x2d\xe8\xaf\xba\xbb\xee\x1f\x2d\xd7\x82\x34\xe8\x12\xfd\x3b\x74\x09\x8a\x90\x82\x28\x88\x0a\x4c\xac\x48\xe8\x0f\x5e\x2c\x53\x77\xa6\xcf\xfb\xed\xec\x32\xea\xb8\xee\x8c\x64\x1d\xe6\x0b\x1f\x66\x76\xe6\xed\xfc\xbe\xf3\xe6\xbd"
            .. "\x37\x23\xa1\x42\x85\x0a\x15\x2a\x54\xa8\x50\xff\x89\xe6\x40\x19\x94\x9a\x5f\xd3\x94\x75\x59\xe6\x59\x69\x29\xb3\x92\xb2\x90\xfd\x32\xfb\xb6\x94\xeb\x31\xe7\x74\x60\xad\x84\x93\x70\x07\xde\x42\x1f\xf4\x42\x37\x34\xc1\x2e\x28\x81\xa2\x65\x27\xa5\xc6\x6a\x95"
            .. "\x9b\x99\x98\xf4\x58\x71\xe9\x63\xdb\x67\x25\xe4\x4b\x26\x25\x1f\xad\x98\xac\x77\xc2\x7c\xab\x12\x9a\xe1\x27\xd8\x53\xf0\x14\xb6\x40\x41\xd9\x0d\x52\x8a\xb1\x76\x3b\x2d\xb6\xdd\x01\x6d\xd0\x0a\xd7\xb3\xfb\x56\x8b\x1c\x26\x46\x9f\xa2\x6f\xad\x81\x37\xe0\x65"
            .. "\x6e\x32\x86\xe0\x04\x78\x0a\xa3\x95\x99\xa4\x3c\x34\xe6\x12\xc6\x9c\xc1\xbe\x26\x36\x99\x1d\xb0\xa2\xb2\xd3\x09\xf5\xad\xed\xd0\x0f\x5e\xa6\x8a\xe1\x18\x8c\x11\x75\xb9\xc4\x4a\x49\xb7\x31\xeb\x18\x35\x66\xdb\x8d\xd9\xef\x23\x11\xb3\x66\x20\xed\x86\xc9\x4a"
            .. "\xe0\x17\x3c\x82\x0e\xe8\x82\xf7\xe0\x15\xa7\xac\x00\x23\xab\x51\x96\xd1\x54\x2f\x4d\x09\xb8\xcd\x52\x16\x99\x84\x7c\xb0\x22\xb2\xc1\x09\xf5\xad\x7d\xa0\xa6\xbc\x0c\xdc\x87\x75\xe0\x56\x39\xec\x85\xaf\xe0\x8e\x7d\x0c\x8b\x41\x68\xa0\x8d\x64\xb6\x57\x33\x99"
            .. "\x33\x6a\xcc\x62\x9e\x12\x79\x65\x35\xc9\x52\x8d\x0b\xa2\xa3\xe0\x5e\xd4\x4d\x0a\x0a\x35\x82\x76\xf5\x0f\xd0\xd8\x4e\xd0\xb1\xa7\x66\x37\x53\xb3\xdf\xdc\x66\x35\xc3\x5a\x16\x99\xb8\x3c\xb7\x2f\x4a\x95\xc6\x05\x51\x3d\x8c\x37\x99\x23\x02\xb3\x60\x2a\x1d\x87"
            .. "\x34\x98\x58\x8c\x55\x6b\x23\x69\x43\xe5\xcd\xc6\xb3\x66\xc9\xec\x5d\xeb\x92\x99\x40\x81\x74\x0e\xbc\x8c\x2a\x67\xc0\xb7\xc8\xec\x01\x66\xec\xb0\x33\xa6\xc6\x98\x25\xb3\xb7\x38\x3e\xdf\x09\xf5\x25\x7d\xc4\x6d\xe0\x65\x54\x99\xd0\xe9\xc5\x08\x73\x87\xcc\x5c"
            .. "\x85\xbc\x59\x46\x98\xa9\xd9\x38\xf3\xb7\x53\xe6\x3a\xa1\xbe\xa4\x77\x78\x03\xbc\x8c\x8e\xc2\x41\x60\x15\x29\xd1\xd9\xc8\xb6\x98\x92\x90\x4c\x8b\x9c\xd5\x12\xb0\x53\x2e\xb3\x49\xd0\x39\x1b\x35\x4f\x32\x90\x16\xc1\x3d\xf0\x32\x3b\x00\xd5\x60\x84\x81\x16\x53"
            .. "\x73\x11\x33\xea\x0a\x8a\x47\xdd\x68\xc6\x16\x06\xf3\x66\x31\xae\x66\x47\x63\xd2\xe0\x84\xf9\x96\xce\xc6\xd7\xe0\x65\xf6\x1d\x6c\x05\xa1\xc6\xca\x31\x90\x36\xaf\xcf\xab\x2c\x9e\x90\xcf\xc3\x51\xd9\xa4\xe7\xc6\xcb\x6a\x97\x05\xc4\x26\x8c\x59\xf7\xdb\x4b\xeb"
            .. "\x37\x25\x16\x37\x1b\xa8\xb4\x72\x3a\x0f\x3d\xa0\xa6\x73\x3c\x00\xbd\x68\x05\x18\xb1\x60\x9b\xdd\xc5\xa2\xba\x78\x2c\x6b\x1a\x53\x83\x64\xfc\x0a\xbf\xb7\x61\x62\x39\x2f\x82\xb5\xec\xd7\x51\x97\x2f\xcc\x8d\xd1\x54\x79\xb3\x7a\x93\x29\x19\x62\xc6\xea\x8c\x9e"
            .. "\x96\x66\x3b\xdb\x82\x62\xd1\x5a\x5d\x74\x42\x2d\x32\x4f\xf5\x18\xc6\x47\x4c\xd7\x6b\x8c\xe2\xc4\x98\x38\x1d\x63\x29\x19\x1c\x69\x96\x3d\xce\xe5\x66\x46\x34\x5b\xbd\x31\xe3\x1a\x4d\xc6\x90\x1a\xd5\xae\x57\xdc\x59\xd5\xe3\xd9\xb7\xd7\x17\x9e\x80\x29\xad\x19"
            .. "\xd7\x68\x44\x6a\x33\xad\xd2\x6f\x3e\x58\x74\x54\xb9\x6a\x34\x6f\xd2\x99\x02\x6a\x96\xef\x82\x27\x98\x5d\xe5\xfc\xfd\xdf\xc8\x8e\x4a\x15\xf5\x7b\x81\xcc\x7d\x32\x5d\xaf\xcd\xa5\x37\xa0\xe8\x97\x56\x42\x7e\x53\x02\xcf\x38\x5f\x17\xf4\x3b\xf6\xaf\x08\x43\x15"
            .. "\xb0\x83\x46\x3b\xc2\xf6\x34\xd9\x3e\x45\x86\xf7\x63\x76\x75\x67\x4d\x71\xbd\x11\x2a\x54\xa8\x50\xa1\x42\x85\x0a\x35\x33\x12\xf9\x03\xbd\x3f\x89\xcb\x21\x6e\xec\x41\x00\x00\x00\x00\x49\x45\x4e\x44\xae\x42\x60\x82",
        Luarmor = "\x89\x50\x4e\x47\x0d\x0a\x1a\x0a\x00\x00\x00\x0d\x49\x48\x44\x52\x00\x00\x00\x2c\x00\x00\x00\x2c\x08\x06\x00\x00\x00\x1e\x84\x5a\x01\x00\x00\x00\x01\x73\x52\x47\x42\x00\xae\xce\x1c\xe9\x00\x00\x00\x04\x67\x41\x4d\x41\x00\x00\xb1\x8f\x0b\xfc\x61\x05\x00\x00"
            .. "\x00\x09\x70\x48\x59\x73\x00\x00\x0e\xc3\x00\x00\x0e\xc3\x01\xc7\x6f\xa8\x64\x00\x00\x0d\x5c\x49\x44\x41\x54\x58\x47\xed\x98\x77\x70\x1c\xf5\x15\xc7\x1d\x12\x8a\x29\xa1\xd9\x13\x20\x40\x68\x31\x89\xc1\x99\x84\xd0\x42\x06\x30\xb8\xdb\x92\x55\x7c\xb7\x7d\xef"
            .. "\x24\x3b\x36\x63\x08\x4c\xa8\x49\x26\x10\x33\x30\xd4\x4c\x98\x21\x58\x43\x0c\xc8\xaa\x3e\xe9\x4e\xf5\x7a\xbf\xbd\xde\xab\x4e\x3a\x75\xab\x80\x13\xc0\x4c\x62\xc2\x40\x62\x3b\xf8\xe5\xfd\x56\xeb\xde\xc4\x4c\x32\xe6\x8f\x7c\x67\x6e\xb4\xfb\x7e\xbf\x3d\x7d\xf6"
            .. "\x77\xef\xf7\x7d\x6f\x77\xce\xff\xf5\x7f\xfd\x8f\x94\xde\xb6\xe9\xec\xbe\xb0\xb8\x5a\x92\xb6\x7c\x2b\x1f\x52\x69\x0a\x81\xaa\x5f\xf4\xf7\xab\xcf\xe9\x8f\xaa\x56\x1a\x0c\xea\x6f\x2a\xd3\xce\xbc\x86\x24\x76\x5e\xda\xa3\x6e\xea\x0b\xad\xb9\x34\x2b\xa9\xbb\x48"
            .. "\x2c\x1f\xac\xdc\x9c\x0f\x54\x6f\x00\x04\x2e\x04\xd7\x38\x49\xac\x3f\xb2\xf2\xf5\x81\xf8\xea\x0a\x72\x7c\x46\x15\x8d\xaa\xe6\x66\x7d\xcc\x5b\x7d\x21\xee\x86\x8c\x4f\xfd\x72\x7f\x88\x7f\x2e\xef\xaf\xea\xc9\x07\xaa\x74\xfd\xe1\x8a\x17\x0b\xa1\x8a\xed\xd3\xc3"
            .. "\xaa\xef\x16\x23\x2b\x5a\xf2\xc1\x25\x0b\x94\xcb\xce\xac\x32\x0e\xd5\x4d\x39\x89\xda\x33\x9a\xe4\x60\xf7\xb0\x06\x3e\x1a\x14\xe0\xa3\x21\x0e\x3e\x19\x65\x60\x2c\x5d\x05\xa3\xc9\xf2\x7d\x03\xe1\xf2\x33\xbf\xba\x47\x2a\xe3\xa1\xbc\x43\x71\x2e\x9e\x95\xa8\xfa"
            .. "\xac\x54\xf5\x5a\x56\xaa\x7c\x0d\xd3\x42\x37\x9c\xa8\x4a\xe7\x03\x65\x63\xd3\xd1\xc7\xe7\x2a\x53\xcf\xbc\x92\x5e\xd5\xcd\xa5\x68\xcd\x6d\x49\x07\x7d\x8d\xdb\xad\xbe\xb8\xdf\xa1\xba\x2c\x6e\xab\xba\x3a\x21\xa9\xaf\x18\x8c\xd1\xd7\xe5\x25\xea\x56\x65\xea\xd7"
            .. "\x43\x19\x2f\xfd\x7c\x29\x2a\xfc\x2d\xe3\xa1\xff\x59\x08\x30\x7b\xd3\x5e\xba\x90\xf5\x0b\xef\x64\x7d\xaa\xd2\x40\x58\xf5\xc5\x48\x42\xbd\x3b\x27\x55\xfd\x4a\x99\xfe\xf5\x50\xda\xc3\x6c\x9b\xc8\x6a\x31\x5f\x45\x48\xb9\x29\x67\xda\xc5\xdf\x9d\xf5\x51\xe9\xc9"
            .. "\x1c\x0f\x13\x59\x06\x4a\x91\x75\x90\x93\x2a\xae\x53\xa6\xff\x77\x64\xd3\x69\x7e\xe4\xef\xe1\xdf\x08\x9b\xb4\xba\xb0\x59\xdc\x1a\x30\x0a\x0f\x2a\x43\xa7\x55\xca\x43\xbd\x30\x9e\xd1\x20\x2c\x0d\x05\x3f\x0b\x03\x61\x16\x8f\xd5\x07\xf0\x46\x26\x72\x12\xbd\xab"
            .. "\x3f\xcc\x4c\x67\x3c\xe5\x3f\x52\xa6\x9f\x54\x69\xe9\xfe\x1f\x8c\xe7\x97\xbe\x38\x59\x5c\xa5\x9f\x2c\x2c\xad\x1f\x2d\xac\x58\xab\x0c\x1d\x2d\x4b\x2b\xb7\x41\xea\xe2\xf7\x25\xed\x5a\x88\x59\x45\x48\x3b\x35\x90\x71\x6b\xc0\xd3\x49\xbd\x40\xc6\x83\xb6\xda\xf9"
            .. "\x59\x8f\xa8\x0f\xdb\xd8\xd5\xf2\x05\xc7\x28\xe5\xa1\x5f\x1e\x4f\x6b\x20\xed\xa1\xe5\x4f\x5f\x80\x85\x42\x80\xfd\xa4\xe0\xaf\x59\x94\xcf\x37\x5f\x70\x60\xc4\x76\xae\x32\xf5\x90\xd2\x21\xf1\xda\xb1\x74\x65\x47\x31\x52\x71\x0f\x39\x2f\x86\x56\x2c\xde\x99\x5d"
            .. "\xfe\xd9\xee\xd1\x95\xb0\xab\xb4\x14\x3e\x1a\x59\x06\x1f\x8f\x2e\x83\xa1\xd4\xe2\xed\xf2\x05\x07\x65\x6d\x13\x17\x38\x74\xec\x3e\x6f\x07\x07\x76\x1d\x0d\x61\x93\x08\x1e\x03\x03\x52\x37\x03\x09\xbb\x00\xde\x4e\xee\x3e\x32\x2f\x6a\xe5\x9c\x31\xab\x66\x15\x39"
            .. "\x8e\x3b\xa8\x07\x92\x4e\xee\x11\x90\xee\xff\x16\x39\x27\xc0\x63\xa9\xc3\xc0\xe4\x33\x92\x20\xe9\xa1\x76\x90\xf1\x83\xca\x87\xc4\xf5\xc5\x10\xff\x2a\x56\xc4\xf3\xfa\xa5\xd5\x57\x0c\x44\x2b\x7d\x85\xa8\x6a\x91\x24\xdd\x7f\x5e\x29\xb6\x72\xd7\x54\x61\x35\xf4"
            .. "\x47\x96\xc0\x74\x71\x19\x8c\xa6\x1f\x84\xa1\xe4\x62\xf8\xfb\xe4\x72\x28\x25\x96\x6e\x54\xbe\x62\xce\x1c\x53\x23\xf3\x42\xd8\xa8\x05\x6b\x0b\x8d\x1f\x6a\x9f\xa3\x9d\x33\x38\x74\xf4\xe7\x6e\x03\x81\xe7\x21\xd0\xcb\xfe\xd5\xdf\xcb\x3d\xa0\x4c\x97\x15\xb7\x71"
            .. "\x4f\x25\x1c\x9c\xe1\x60\xd9\x4d\xb9\x10\x38\x39\x93\x12\x47\x42\xcb\x37\xe1\xa6\xcb\xe4\x8b\x50\x59\x1f\xfd\x06\x56\xc4\x7e\xe5\x54\xd6\x50\x5c\x75\xfd\x50\xbc\xc2\x38\x55\x58\x0b\xc5\xf0\x4a\x18\x8c\x2f\x3f\x50\x8c\x2c\xb3\x0f\xc4\x96\x7c\x30\x82\xd0\xef"
            .. "\x0f\x2c\x41\xf0\x07\xfa\x94\xe9\xb8\xc2\x2d\xe2\x9b\xfe\x2e\x11\x5c\x6d\x1c\x02\x73\x23\x24\x66\xdf\x41\xbb\x42\x46\x01\x9c\xed\x34\x84\x8c\x1c\x44\x2d\x04\x9c\x37\x07\x7b\x38\x31\xe5\xe2\x16\xc5\x6d\xfc\xb7\xe5\x8b\x15\x25\x9d\xcc\xab\x93\xd9\x1a\xc0\x4a"
            .. "\x07\x83\x51\x01\x86\xe3\x82\xfc\x77\x2a\x57\x43\x80\x5d\xca\xb4\x39\xa4\xbf\x08\x87\xd7\x5f\x94\x91\x54\x37\x15\x83\x74\x59\x5f\xb0\x7a\xeb\x40\xa4\xfa\xf3\x9d\xd9\x6a\xc0\x32\x0e\x03\xb1\x35\x08\xbd\x62\x2f\x6c\xd9\x72\xd6\x40\x6c\xe9\xd6\xbf\x94\x56\xc0"
            .. "\x64\x61\x09\x94\xe2\xf7\x0d\x29\x5f\x81\xc0\xad\xb5\x75\xbe\x8e\x19\x60\x4b\x0b\x5f\x20\x31\x4b\x8b\xda\x1c\x32\x8a\xe0\x6c\xa3\xc1\xa5\xa7\x31\x2d\x66\xd2\x23\xe3\x16\x21\x2f\x69\x20\x64\xe1\x1f\x22\xbe\x1b\xb1\x30\xef\x02\xc0\x37\x12\x0e\xe6\xa5\xd1\x84"
            .. "\x76\x4f\xd2\x45\x17\x92\x6e\xda\x8a\x9f\x6e\x5c\x61\x7f\x31\xc0\x7d\x8c\xe9\x32\x02\x30\xe7\x1b\x69\x2f\xf7\x54\xc6\xcb\xac\x27\x1e\xdd\x17\xa4\xf7\x8f\x24\x59\x18\xcf\x30\x50\x0c\x55\x43\xce\x5f\x01\xf9\x40\x39\x0c\x44\xcb\x21\x1f\x5c\xb9\x77\x3a\x7a\xf7"
            .. "\xdc\x62\x78\xe9\xd6\x5d\xa5\x55\x30\x91\x5f\x06\xa5\xd8\xe2\x01\x19\x96\xc8\xd2\x52\xb3\x95\x00\x3b\x75\x1c\x98\x9b\x79\x79\xe9\x2d\xcd\x6a\x6b\xa0\x47\x04\xdb\x0e\x1a\x3c\x1d\x2c\xc4\x71\x23\x7a\x3a\x68\xf0\x75\xd2\x90\xf7\x69\x21\x62\xdb\xb8\x3e\x64\x2a"
            .. "\xbb\x36\xe5\xe2\x11\xbe\xf6\x86\xbc\x53\xb8\x60\xf7\xee\xa7\x2f\x3a\x70\xc0\x76\x6e\x2a\xb0\xf1\xca\xa9\xc1\x47\xae\x02\x30\x9c\x23\x19\xd4\x17\xf6\x85\x36\x5f\xba\x05\x57\x0c\xd3\x65\x77\xda\xa5\x7e\x31\x65\xab\xbc\xb1\x14\xe5\xd0\xe6\x28\x48\x7b\xd7\x61"
            .. "\xae\xd3\x30\x9c\x50\x43\x56\xaa\x00\xec\x3f\x10\x7c\xf5\xde\xbc\x73\xd9\x05\x7d\xe1\x15\x75\x1f\xf4\xaf\x81\x9d\xb9\xe5\x78\x23\x0f\x1c\x0d\xec\x35\x28\xc0\x4d\x33\xc0\xa6\x46\xb5\x95\xa4\x89\x5b\x8f\x1b\x71\x07\x53\x72\xb6\xb3\x6f\xbb\x0d\xcc\x7e\xb2\xd2"
            .. "\x69\x97\x06\x82\x46\xcd\x66\xa9\xab\xea\xea\xa0\x91\xfe\x12\xd3\xe3\xea\xa8\x95\xe6\x8a\x01\xc1\x8a\xa9\x31\x92\xf5\x72\xfb\xfb\x82\xfc\x97\x19\x1f\xfb\x41\x31\x28\x84\x88\xe5\x91\xef\x44\xe0\x49\xf4\xe8\x67\x93\x6e\xee\x86\xbe\x20\x0b\xe8\xd3\xb8\xba\x34"
            .. "\x64\xbc\x2a\x73\xce\xa7\xea\x28\x45\x55\x98\x0e\x95\xb8\xda\x65\x33\xc0\xa1\x55\x75\xef\x17\xcb\x61\x3c\xbb\x0a\x81\x97\x1c\x0f\xec\xd8\x71\x18\xd8\xd8\xa0\xb6\x4a\x9d\x22\xf8\xbb\x05\x4c\x13\xca\x4c\x62\xce\x76\x66\x3a\xd0\xc3\x41\xca\xa1\x01\x6f\x17\xf7"
            .. "\x38\x01\x0e\x18\xd9\xbd\x69\xe9\x89\x79\x11\x0b\x6d\x9d\xc8\xac\x47\x0f\xe6\xc1\xd1\xb6\x16\x8c\x0d\xab\x01\xa1\x61\x22\xa3\x25\x39\xfc\x21\xb9\x3e\xe5\xa2\xc6\x67\x80\xab\x11\x98\x43\x60\x5c\xd9\x38\x0f\x09\x37\xbd\x20\xe5\x52\xad\x99\xc8\x71\xd0\x87\xe9"
            .. "\x91\x95\xd6\xca\xc0\xf9\xc0\x9a\xba\xe9\xbe\x4a\x18\xcb\x60\x5e\x47\x96\x9d\x18\xd8\xd4\x78\x18\x98\xa4\x89\xaf\x13\x81\x9b\x29\xb9\xa7\x45\xcb\x9b\x94\xba\x38\xcc\x65\x0d\xf8\xba\x84\xc7\x08\xb0\xbf\x87\xdd\x1b\xb4\x3d\x3a\x3f\x68\xa4\x76\x14\x03\x1a\x40"
            .. "\x70\x58\x5f\x76\x1d\x94\xdf\x39\x0f\x6f\xb4\x0c\x86\xe2\x22\x60\x3e\x0f\x92\xeb\x31\xa7\x8f\x01\x66\x60\x28\x26\xe0\x38\x75\x47\xc6\xa3\x62\x76\x66\x78\xbc\x49\x15\xc6\x2b\x11\x58\x40\xe0\xf2\xba\xa9\x42\x35\xda\x5b\x39\x60\x7a\x9c\x1a\xb8\x17\x81\x49\xcc"
            .. "\x6b\x10\x70\xd5\x67\x80\x6d\xad\xf4\x94\x0f\xbd\x1a\xbd\x98\xa4\x8a\xbc\xc2\xde\x2e\x66\x1f\x01\x0e\x19\xd9\xe6\x02\x6e\xc6\x98\x9d\x85\x27\x35\x0b\xa1\x66\xf5\xf7\xc0\xdf\xb3\x0e\x2b\x1e\x02\x39\xa9\x12\xb9\xfe\x64\xc0\x29\x1f\x73\x57\xd2\x43\x31\xe3\x69"
            .. "\x01\x8b\x0d\x85\x29\x52\x2d\x03\xe7\xa4\xb5\x75\x93\x79\x15\x8c\xa4\x2a\x70\xe5\x57\x9d\x06\xb8\x5e\x6d\xf5\xe8\x71\xa3\xe9\x0f\x03\xa3\x4f\x4f\x79\x0c\x68\x71\x66\x04\x6e\x17\x1f\x75\xb4\xd1\xd7\x78\x71\x13\x4a\x06\xed\x15\x41\x93\xf8\x56\xce\x23\x42\x06"
            .. "\x3f\xaf\xff\xfa\x2e\xf8\xdd\xa6\x45\x68\x53\x02\x3a\x0a\xfe\xe4\x4e\x4a\x5e\xe1\xa4\x8b\x19\x4b\xbb\xe8\xdf\x1f\x09\x5c\x8a\xf0\x90\xf7\xaf\xfb\x49\xca\xa5\x66\xc7\x52\x22\xa6\x14\xfa\xb7\x77\x9d\x02\x5c\x59\x37\x91\x53\xc3\x48\xb2\x0a\x6f\x64\xcd\xec\x81"
            .. "\x7b\xb7\xcf\xe4\xb0\xb9\x99\x9e\x22\x9b\x30\x6c\xc4\x92\xad\xd7\xfc\xd2\xb2\x83\xbb\xd4\xd3\xc1\xec\xb7\x77\xf1\x57\xfa\xba\x99\x2d\x79\xaf\x06\x57\x53\x80\xd7\x9f\xb9\x0b\x7e\xb3\xe1\x56\x04\x42\x18\x04\x8e\x3b\x68\xd9\x43\x71\xd3\x8d\xa4\x7d\x5a\x3e\xe6"
            .. "\xaa\xfe\x3e\x01\xce\x49\xc4\xd2\x38\xc8\xb8\xe8\x1f\x62\xe1\xe1\x48\x91\xc9\x13\x60\x8f\x4a\x06\xc6\x95\xae\x9b\xc8\x12\x07\xa9\xc6\x78\xd9\xe9\x81\x71\x15\x11\x4c\x84\x9e\xed\x74\x37\x89\x99\x1a\xa9\x69\xe2\xd5\xa1\x5e\x0d\xb8\xda\xb5\x4f\x92\x18\x16\x96"
            .. "\x5d\xae\x0e\x7e\x89\xd4\xcd\x95\x11\xf7\x08\xf4\x32\xe0\xd0\x55\x81\xa9\x69\x2d\x44\x6d\x0c\x0c\x84\x34\x08\xcc\xbe\x1d\xc5\x06\x1e\x57\xf8\x5f\x09\xb7\xb8\x20\x61\x5f\x77\x4b\x21\x70\x18\x38\xeb\x51\x2d\x3c\x04\x8c\x31\x74\x15\x05\x78\x5d\xdd\xce\x0c\x8b"
            .. "\xfb\x40\x45\x3a\xbd\x59\x02\xe3\xc7\xa8\x00\x1b\x1b\xa8\x69\x07\x5a\x5f\xa0\x5b\x03\xf6\x36\xed\xd3\x24\xe6\x68\x63\xac\x8e\x76\xa6\x97\x1c\x7b\x0c\xf4\x27\x61\x33\x87\x96\xc7\xe0\xe6\x63\x21\x64\xc2\xce\x4d\x12\x01\x6d\x6f\x61\xcc\xc1\xd1\x31\x07\xfd\x39"
            .. "\x29\x20\x08\x74\x1b\x01\x26\x29\x71\x3c\x30\xe9\xf2\xa8\xbd\x4e\x02\xec\x51\xd7\x8d\xa7\x39\x18\x8c\x51\x08\x5c\x39\x7b\xe0\xde\x06\xda\x44\x62\x32\x30\xce\xf1\x77\x69\xc0\xd6\x56\xf3\x14\x89\xd9\xdb\xe8\xc5\x6e\x3d\x0b\x6e\xc3\xa6\x8b\x31\x3d\x1e\xc9\x7b"
            .. "\x6b\xd0\x41\x30\xaf\xbb\xb1\x63\xc3\x4d\x18\xe8\xa5\xe4\xb2\x1c\xb3\x33\x63\xb8\x21\xff\x24\x1f\x3b\x99\xbb\xf2\x12\xa6\x82\x97\x41\x57\x38\x11\x30\x7d\x04\x30\x29\xf1\xe8\xd5\xbe\xea\xaf\x02\x4c\xc9\x8f\xef\xbd\xf5\xd4\xb4\x1d\xe7\x48\x9d\x1a\xc0\x72\xfe"
            .. "\x0c\x89\x11\x61\x35\xcc\x61\xaa\xc8\x37\x85\xd0\x8e\xac\x5b\x2b\x97\x71\x5c\xed\xdd\x52\x4f\xc5\x25\x92\x89\x16\xb1\x51\x82\x98\xe7\xb1\xef\x90\x39\x61\xbb\xea\x67\x04\x18\x7b\x65\x6c\x43\x4f\x0c\x4c\x52\x22\x85\xc0\x64\x23\x96\xa2\x2c\x02\xaf\x9b\x1d\xb0"
            .. "\xbb\x1d\x37\x5d\xc3\xcc\xa6\xeb\xdd\x4e\x4f\xd9\x5b\x39\xf0\x75\x10\x60\xf1\x50\xbb\x67\x6d\x55\x2d\x0a\xf5\xe2\xf5\x6d\x34\x47\xce\xb1\xd8\xc4\x42\x26\x6e\x8f\x5d\xcf\xdf\xec\x36\x6d\xba\x36\x87\x9b\x31\x68\x62\x9f\x90\x27\xa3\xa2\x76\xfe\xb6\x94\x9b\x3d"
            .. "\x90\x76\x33\xe8\x0a\x87\x81\x47\xb1\xdb\x3b\x1a\x98\x9e\x01\x8e\xe0\xcd\x79\x55\x5f\x01\xb8\x7e\xe6\x67\x25\xc0\x36\x05\xd8\xd4\xc0\x56\x92\xd8\x41\xd9\x5b\x45\x31\x6e\xad\xc1\xf2\xce\xab\xc8\xb9\xfe\xdd\xe5\x97\x59\x3a\xd7\x7f\x0f\x3d\xfb\x53\x84\x6f\x95"
            .. "\x27\x29\xca\x49\xda\x4b\xb0\x94\xff\x23\xe3\xe5\x10\x90\x83\x38\x02\x27\x14\xe0\xdc\xb1\xc0\x18\x1b\x90\x81\xa9\xaf\x00\xbc\x9d\xb6\xcb\x31\x04\x26\xae\xd1\xbb\x9d\xd9\x63\xab\xaf\x9d\x4f\x62\x44\xb6\x26\xf1\x7e\xf2\xd7\xd9\x2e\x3e\x1c\xb3\xd4\xa0\xb3\xf0"
            .. "\x2f\x7b\x3b\x78\x36\x62\x16\xbe\x44\x58\x1d\x19\x0b\x58\x36\xde\x43\x9a\x76\x72\x4c\x36\x5e\xd8\xc2\x38\x4a\x61\x0d\x60\xdf\x01\x31\xb4\x35\xec\x41\x84\xd1\x04\x9e\xfb\x58\xc0\x8e\x4f\xce\xe1\x99\x15\x46\xe0\x30\x4f\x36\xe2\xec\x80\x7d\x06\x0d\x18\x1b\xf9"
            .. "\x77\x66\x62\xd4\x74\xc2\xb2\x01\x53\x84\x7b\x89\x9c\x1f\x94\xa5\x89\x6f\x73\xb6\x09\x7e\x72\x6c\x6b\xa1\x97\x60\x71\xd9\x13\xb3\x6a\xc1\xdb\xc1\x3e\x47\x62\x9e\x4e\xe6\x0f\xde\x4e\xb6\x08\x06\xc3\xa1\x77\x6c\x61\x33\x7d\x6f\xc1\x2f\x42\x0e\xbd\x3a\x6e\x53"
            .. "\x2d\x4c\xba\xb8\xea\xa1\x18\xb9\x81\x93\x01\xd3\xb3\x03\xf6\x77\x6a\x89\x4b\xc8\x16\x86\x05\x64\x9f\xa9\x81\x2e\x48\x0d\x5a\x79\xa5\x0e\xca\xdc\xac\xf9\x6d\xd6\xb9\x11\xbd\x59\x18\xb6\xb5\xd4\x2e\xd4\xd7\xab\xe6\xdb\x3b\x34\xb7\x74\x37\x89\x97\x7b\xbb\x78"
            .. "\xf7\x40\x60\x03\xf6\xd4\x94\xa4\x4c\x3f\x24\xbf\x91\x79\x65\x32\xb3\x01\x5b\x55\xea\x8e\xb8\x53\xb8\x9e\xac\x36\x59\xe1\x84\x53\x01\x76\xd1\x75\x24\x4d\x66\x0d\x4c\x72\xd5\xdc\xc4\x1c\x30\xbe\x2b\xdc\xa4\xff\xa3\x6a\x2e\xe6\xad\xbe\xeb\xcf\xfc\x95\xf2\x45"
            .. "\x47\x08\xfb\x8e\x8d\xa1\x9e\x1a\xbc\x9e\x7f\xdb\xa6\xdb\x70\xe8\xc9\xd8\xd6\xf2\x8b\xab\xa5\x4e\xe1\xd9\x40\x8f\xf0\x6f\x57\xfb\x4c\x79\x3f\x56\x61\x0b\x5b\x8f\x7e\x2d\x3f\x27\x62\x5e\xf7\x0f\x46\x48\x3f\x32\x03\x8c\x79\x5d\x47\xd2\x84\x00\x63\xc7\x77\x6a"
            .. "\xe0\x9e\x7a\xca\x92\x71\x6c\x84\xee\xf7\xd4\x4d\xe4\xfc\x54\xaf\x4c\xbb\x11\x58\xc2\x5f\xa2\xe9\xad\xca\xcb\x95\xd0\x51\x42\x2b\xdc\x65\xd7\x31\xb2\xed\x9d\x48\x51\xbd\x4a\x7e\x8d\x15\xb1\xf3\xec\x48\xbc\x06\x62\x36\x7a\xbf\x0c\xec\xa0\xeb\x46\xe2\x1a\xf9"
            .. "\xb1\x0b\x57\xfb\xa4\xc0\x45\x12\xeb\xa9\x57\x27\x1d\x3a\xe1\x7d\xf2\xb3\xca\x93\x4e\xa1\x9e\xed\xd4\x2b\xc4\xaf\xb1\x84\xdf\xeb\xd5\xf3\xac\xb5\xb5\x66\x91\x61\xab\xfa\x42\x47\x1b\xbb\xd9\xae\xd3\xdc\x82\x0f\xb6\x39\x6b\x2b\x33\xa6\x4c\x3f\xa5\x70\xb5\x5b"
            .. "\xc9\x66\x24\x4f\x2a\x31\x07\xf5\xf6\x30\xe6\x75\x11\xfb\xea\x13\x02\xa3\x25\x21\x30\x1b\x23\xb1\x9e\x7a\xfa\xf9\xb6\x77\xe8\x53\xbe\x1e\xc5\xea\x76\xad\xb9\x59\x60\xcc\xcd\xec\x27\xd6\x16\x16\x4b\x38\x33\xec\x31\x88\x69\x63\x13\xf3\x68\x77\x13\xbd\x00\x2d"
            .. "\x70\x27\xc6\x8b\xf6\x56\xe6\x0b\x0f\x36\x4d\xae\x76\xcd\x0b\x52\x97\x70\x2b\x79\xe9\xad\x7c\xc5\x71\x22\xbf\x64\xd4\xc6\xbf\x29\xed\x28\x9b\x87\x95\xf1\x8d\xc1\xa8\x06\x8b\x0b\x8f\x4d\xd5\x09\x80\xe5\x46\xa7\x9e\xb6\x28\xe1\x93\x8a\xd8\x13\x3a\x87\xdb\xd6"
            .. "\xc2\xa7\x8c\x0d\xec\x67\x51\x63\x2d\x3e\x61\x60\x13\xa4\x5b\x7f\x15\x19\x6f\xc0\x4d\x19\xd5\x3f\x3e\x97\xfc\x73\x93\x69\xd3\xf9\xd6\x56\xae\x3b\x69\xad\xc5\x0a\x29\x60\x1f\xcd\xa7\x3c\x1d\xfc\x98\x5b\x27\xfe\x44\xfe\xb2\x93\x88\x58\x5f\xc4\xc6\x3e\x4c\x72"
            .. "\x9a\x3c\xc5\x60\x7a\x1c\x0f\x4c\x1c\xc1\xd4\x20\x3c\xa6\x84\x4f\x2a\x02\x63\x6a\xe4\xb6\x18\x9b\x37\xdc\x84\xc0\xc3\x8e\x36\xcd\xd6\xde\x06\x26\xa3\x0c\x1f\x27\x63\x23\x53\xe7\x6a\x13\x5b\xf1\x97\x98\xb4\xb7\xd7\x2e\x75\xe9\x85\xcd\xce\x1d\xdc\x4f\x95\xe1"
            .. "\x93\x2a\x6c\xe1\x7e\x9c\x72\x71\x08\x2c\x90\x8d\x78\x34\x30\xd9\xe5\xc6\x06\xe6\x53\x4b\x83\xf6\x0a\x25\x7c\x5a\x99\x1b\xf9\x4e\x7c\x06\xfc\x03\x39\x46\xe0\xa4\xb3\x59\xb8\x40\x1e\x38\x46\xa6\x26\x2e\xd8\xb9\x8d\x5a\x6a\x6d\x66\x1e\x34\x37\x33\xe3\xef\xbd"
            .. "\xb7\xf6\x22\x65\xe8\x94\x22\xaf\x0f\x82\x26\xda\x3b\x96\xa8\x05\xe2\x20\x4a\x98\xf8\xa8\xb6\xae\xe0\x79\x08\xd3\x81\x39\xd4\xd0\x9c\x4e\xe4\xe7\xc6\xb4\x30\xf4\xbe\xc7\xc8\x69\x60\x6c\xe4\x0c\xd6\x26\xf1\x76\x79\xf0\x08\x49\x86\x87\x2f\xc4\x9b\x72\xd9\x1a"
            .. "\x35\x37\x92\x73\x73\x13\xd7\x69\x69\xa2\x7f\x28\x0f\xce\x42\x51\x33\x7b\x67\x29\x5c\x83\x8d\x14\x3d\xaa\x84\xc8\x0a\x6b\xdb\xad\x2d\x5c\x3c\x9d\xde\x76\xb6\x12\x9a\x95\x48\x9e\x1d\xdc\x40\xa6\x6d\x65\xe7\x93\x16\x53\x1e\x38\x42\x24\x87\x3d\xc6\x99\x2e\x8d"
            .. "\xbc\xcd\x31\x99\xb6\x9c\x2f\x0f\x7c\x05\x49\xdd\xd4\xab\x41\x13\xf5\x21\xc0\x96\xb3\xe4\x80\x4b\xb7\xe9\xf6\xad\x68\x43\xf2\xc9\xd7\x54\x41\x23\xf7\x73\x9b\xed\xd1\xe3\xde\x80\x7e\xcd\x35\x67\xce\x7f\x00\xc6\xf6\x78\x0d\xe8\x97\x76\x55\x00\x00\x00\x00\x49"
            .. "\x45\x4e\x44\xae\x42\x60\x82",
    }
end)()
components.ProfileStore = (function()
    local function segment(name)
        local text = tostring(name or ""):match("^%s*(.-)%s*$")
        if text == "" or #text > 96 or text:find("[^%w _%-]") then
            return nil
        end
        local upper = text:upper()
        if
            upper == "CON"
            or upper == "PRN"
            or upper == "AUX"
            or upper == "NUL"
            or upper:match("^COM%d$")
            or upper:match("^LPT%d$")
        then
            return nil
        end
        return text
    end

    local function openStore(cache, folder, runtime)
        local read, write = runtime("readfile"), runtime("writefile")
        local exists, remove = runtime("isfile"), runtime("delfile")
        local mkdir, isdir = runtime("makefolder"), runtime("isfolder")
        local list = runtime("listfiles")
        local disk = read and write and exists
        local store = { Directory = folder, Persistent = not not disk }

        local function path(name)
            local key = segment(name)
            if not key then
                error("Use 1-96 letters, numbers, spaces, dashes or underscores", 0)
            end
            return folder .. "/" .. key .. ".json"
        end

        local function ensureFolder()
            if not mkdir or not isdir then
                return
            end
            local current = ""
            for part in folder:gmatch("[^/]+") do
                current = current == "" and part or current .. "/" .. part
                if not isdir(current) then
                    mkdir(current)
                end
            end
        end

        function store:Read(name)
            local file = path(name)
            if not disk then
                return cache[file]
            end
            if exists(file) then
                return read(file)
            end
            return nil
        end

        function store:Write(name, data)
            local file = path(name)
            if not disk then
                cache[file] = data
                return "memory"
            end
            ensureFolder()
            local previous = self:Read(name)
            local ok, why = pcall(function()
                write(file, data)
                if self:Read(name) ~= data then
                    error("Could not verify the saved file", 0)
                end
            end)
            if not ok then
                if previous then
                    pcall(write, file, previous)
                elseif remove then
                    pcall(remove, file)
                end
                error(why, 0)
            end
            return "disk"
        end

        function store:Delete(name)
            local file = path(name)
            if not disk then
                local found = cache[file] ~= nil
                cache[file] = nil
                return found
            end
            if not exists(file) then
                return false
            end
            if not remove then
                error("File deletion unavailable", 0)
            end
            remove(file)
            return not exists(file)
        end

        function store:List()
            local names, seen = {}, {}
            local function add(file)
                local name = file:match("([^/]+)%.json$")
                if name and segment(name) and not seen[name] then
                    seen[name] = true
                    table.insert(names, name)
                end
            end
            if disk then
                if not list then
                    error("File listing unavailable", 0)
                end
                if not isdir or isdir(folder) then
                    for _, file in ipairs(list(folder)) do
                        add(file:gsub("\\", "/"))
                    end
                end
            else
                local prefix = folder .. "/"
                for file in pairs(cache) do
                    if file:sub(1, #prefix) == prefix and not file:sub(#prefix + 1):find("/") then
                        add(file)
                    end
                end
            end
            table.sort(names)
            return names
        end

        return store
    end

    return { Open = openStore, Name = segment }
end)()
components.ProfilePanel = (function()
    return function(group, manager, runtime)
        local choices = group:Dropdown({ Text = "Profile", Options = manager:RefreshConfigList() })
        local name = group:Input({ Text = "Name", Placeholder = "New profile" })
        local status = group:Paragraph("")
        local function selected()
            if choices.Value == "" then
                return nil
            end
            return choices.Value
        end
        local function show(message)
            local startup = manager:GetAutoloadConfig()
            local detail = startup and ("Startup | " .. startup) or ""
            if not manager.Persistent then
                detail = "Session only"
            end
            status:Set(message or detail)
            status:SetVisible(message ~= nil or detail ~= "")
        end
        local function refresh(value)
            local names, why = manager:RefreshConfigList()
            choices:SetOptions(names)
            if value and table.find(names, value) then
                choices:Set(value)
            end
            show(why)
        end
        local function action(text, callback, confirm)
            return {
                Text = text,
                DoubleClick = confirm,
                Callback = function()
                    local value = selected()
                    if not value then
                        show("Choose a profile")
                        return
                    end
                    local ok, reason = callback(manager, value, true)
                    if ok then
                        refresh(value)
                    else
                        show(reason or "Could not " .. text:lower())
                    end
                end,
            }
        end
        group:Button({
            Text = "Create profile",
            Callback = function()
                local value = name.Text:match("^%s*(.-)%s*$")
                if value == "" then
                    show("Enter a name")
                    return
                end
                for _, saved in ipairs(manager:RefreshConfigList()) do
                    if saved:lower() == value:lower() then
                        show("Name already in use")
                        return
                    end
                end
                local ok, why = manager:Save(value)
                if not ok then
                    show(why)
                    return
                end
                name:Set("")
                refresh(value)
            end,
        })
        local actions = group:Row()
        actions:Button(action("Load", manager.Load))
        actions:Button(action("Save", manager.Save))
        local startup = group:Row()
        startup:Button(action("Autoload", manager.SaveAutoloadConfig))
        startup:Button({
            Text = "Clear",
            Callback = function()
                manager:DeleteAutoLoadConfig()
                show()
            end,
        })
        group:Toggle({
            Text = "Autosave",
            Value = manager.AutoSave,
            Callback = function(value)
                manager:SetAutoSave(value)
            end,
        })
        local files = group:Row()
        files:Button({
            Text = "Refresh",
            Callback = function()
                refresh(selected())
            end,
        })
        files:Button(action("Delete", manager.Delete, true))
        local copy = runtime("setclipboard")
        if copy then
            group:Button({
                Text = "Copy JSON",
                Callback = function()
                    local json, reason = manager:SaveJSON()
                    if not json then
                        show(reason)
                        return
                    end
                    if not pcall(copy, json) then
                        show("Clipboard unavailable")
                    end
                end,
            })
        end
        local transfer = group:Input({ Text = "Import", Placeholder = "Paste JSON" })
        group:Button({
            Text = "Apply JSON",
            Callback = function()
                local values, reason = manager:LoadJSON(transfer.Text, true)
                if values then
                    transfer:Set("")
                end
                show(reason)
            end,
        })
        refresh(manager:Current() or manager:GetAutoloadConfig())
        return { Refresh = refresh, Choices = choices, Name = name }
    end
end)()
components.Appearance = (function()
    return function(owner, profile, storage, HttpService, ctx)
        local ok, json = pcall(storage.Read, storage, profile)
        local valid, data = pcall(HttpService.JSONDecode, HttpService, ok and json or "")
        if not valid or type(data) ~= "table" then
            data = {}
        end
        local saved = type(data.Source) == "string" and ctx.Media.Source(data.Source)
        local prefs = {
            Source = saved and (saved.Photo or saved.Path) or "",
            Blur = math.clamp(ctx.finiteNumber(data.Blur) or 0, 0, 10),
            Dim = math.clamp(ctx.finiteNumber(data.Dim) or 0.2, 0, 0.85),
            Opacity = math.clamp(ctx.finiteNumber(data.Opacity) or 1, 0, 1),
            Theme = type(data.Theme) == "string" and data.Theme or owner.Theme.Preset or ctx.colorToHex(owner.Theme.Root),
        }
        local page = owner:Tab("Background", "image")
        page:SetColumns(2)
        local source, display = page:Section("Source"), page:Section("Display")
        local status = display:Paragraph("")
        local function report(message)
            status:SetVisible(message ~= nil)
            if message then
                status:Set(tostring(message))
            end
        end
        report(nil)
        local dirty = false
        local function flush()
            if not dirty then
                return
            end
            dirty = false
            local saved, why = pcall(storage.Write, storage, profile, HttpService:JSONEncode(prefs))
            if not saved then
                report(why)
            end
        end
        local function change(key, value)
            if prefs[key] == value then
                return
            end
            prefs[key] = value
            if dirty then
                return
            end
            dirty = true
            task.delay(0.35, flush)
        end
        owner:AddCleanup(flush)
        local controller = owner:SetBackground({})
        local background = source:Background({
            AllowUserChange = true,
            Source = prefs.Source,
            Fit = "Crop",
            Blur = prefs.Blur,
            Dim = prefs.Dim,
            Opacity = prefs.Opacity,
            OnError = report,
            OnBlur = function(value)
                change("Blur", value)
            end,
            Callback = function(value)
                change("Source", value and tostring(value) or "")
                report(controller:GetError())
            end,
        })
        local function percentage(key, maximum, apply)
            display:Slider({
                Text = key,
                Min = 0,
                Max = maximum,
                Value = prefs[key] * 100,
                Suffix = "%",
                Callback = function(value)
                    apply(background, value / 100)
                    change(key, value / 100)
                end,
            })
        end
        percentage("Dim", 85, background.SetDim)
        percentage("Opacity", 100, background.SetOpacity)
        display:ThemePicker({
            Value = prefs.Theme,
            Callback = function(value)
                change("Theme", value)
            end,
        })
        return background, page
    end
end)()
components.Controls = (function()
    return function(ctx, modules)
        local state, geo, theme = ctx.state, ctx.GEO, ctx.theme
        local factories = {
            Label = ctx.addParagraph,
            Paragraph = ctx.addParagraph,
            Button = ctx.addButton,
            Toggle = ctx.addToggle,
            Input = ctx.addInput,
            Slider = ctx.addSlider,
            Dropdown = ctx.addDropdown,
            ColorPicker = ctx.addColorPicker,
            Keybind = ctx.addKeybind,
            ProgressBar = ctx.addProgressBar,
            Image = ctx.addImage,
            ThemePicker = ctx.addThemePicker,
            Row = ctx.addRowContainer,
            Background = ctx.addBackground,
        }
        modules.MediaControls(ctx, factories)
        modules.Groups(ctx, factories)
        function factories.Checkbox(section, cfg)
            cfg.Checkbox = true
            return ctx.addToggle(section, cfg)
        end
        function factories.Divider(section, cfg)
            local caption = cfg.Text and cfg.Text ~= ""
            local margin = math.max(0, tonumber(cfg.Margin) or 3)
            local left = math.max(0, tonumber(cfg.LeftMargin) or geo.RowPad)
            local right = math.max(0, tonumber(cfg.RightMargin) or geo.RowPad)
            local height = 2 * margin + (caption and 20 or 1)
            local frame = ctx.New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, height),
                Parent = section.Rows,
            })
            local label
            if caption then
                label = ctx.rowLabel(frame, cfg.Text, right)
                label.TextXAlignment = Enum.TextXAlignment.Center
                label.Position = UDim2.new(0, left, 0.5, 0)
                label.Size = UDim2.new(1, -left - right, 0, 16)
                theme:Bind(label, "TextColor3", "TextMuted")
            end
            local line, endLine = ctx.dividerLines(frame, label, left, right)
            ctx.registerSearch(frame, cfg.Text or "", section)
            return ctx.finishElement("Divider", { Label = label, Line = line, EndLine = endLine }, cfg, frame)
        end

        local function arguments(a, b)
            if type(a) == "string" and type(b) == "table" then
                local cfg = ctx.normCfg(b)
                cfg.Flag, cfg.Text = cfg.Flag or a, cfg.Text or a
                return cfg
            end
            return ctx.normCfg(a, b)
        end

        local function extend(section, el, cfg)
            local row = el._row
            if not row or el.Type == "Group" then
                return
            end
            if cfg.LayoutOrder then
                row.LayoutOrder = cfg.LayoutOrder
            end
            local label = el.Label or el.Button or row:FindFirstChild("RowLabel", true)
            if label and cfg.Risky then
                label.TextColor3 = theme.Error
            end
            if label and cfg.Icon then
                local icon = ctx.icon(row, cfg.Icon, 16, theme.TextMuted)
                if icon then
                    if cfg.Inline and el.Button and el.Button.Text == "" then
                        icon.AnchorPoint = Vector2.new(0.5, 0.5)
                        icon.Position = UDim2.fromScale(0.5, 0.5)
                    else
                        icon.Position = UDim2.new(0, geo.RowPad, 0.5, -8)
                    end
                    icon.ZIndex = 8
                    if label ~= el.Button and label ~= row then
                        label.Position += UDim2.fromOffset(22, 0)
                        label.Size -= UDim2.fromOffset(22, 0)
                    end
                end
            end
            if section._isRow or el.Type == "Row" then
                return
            end
            local slots = {}
            local labelSize = label and label.Size
            local labelWidth = 0
            local function align()
                if not row.Parent then
                    return
                end
                local offset = geo.RowPad
                local gap = el.Track and 4 or 8
                local available = row.AbsoluteSize.X / math.max(0.01, state.scale or 1)
                local secondLine = false
                if el.Track then
                    local space = 0
                    for _, frame in ipairs(slots) do
                        if frame.Visible then
                            space += frame.Size.X.Offset + gap
                        end
                    end
                    local inset = offset + el.Track.Size.X.Offset + 6
                    local minimum = math.min(labelWidth, 50) + label.Position.X.Offset
                    secondLine = space > 0 and available > 0 and available < inset + space + minimum
                    local height = geo.RowH + (secondLine and geo.ChipH + 5 or 0)
                    if row.Size.Y.Offset ~= height then
                        row.Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, height)
                    end
                    el.Track.Position = UDim2.new(1, -geo.RowPad, 0, geo.RowH / 2)
                    label.Position = UDim2.fromOffset(label.Position.X.Offset, geo.RowH / 2)
                    el.HitTarget.Size = UDim2.new(1, 0, 0, geo.RowH)
                    if not secondLine then
                        offset = inset
                    end
                elseif label == row then
                    offset = 0
                end
                for _, frame in ipairs(slots) do
                    if not frame.Visible then
                        continue
                    end
                    frame.Position = secondLine and UDim2.new(1, -offset, 0, geo.RowH + 11) or UDim2.new(1, -offset, 0.5, 0)
                    offset += frame.Size.X.Offset + gap
                end
                if el.Button then
                    el.Button.Size = UDim2.new(1, -math.max(0, offset - geo.RowPad), 1, 0)
                elseif label == row then
                    local pad = row:FindFirstChildOfClass("UIPadding")
                    if pad then
                        pad.PaddingTop, pad.PaddingBottom = UDim.new(), UDim.new()
                    end
                    row.Size = UDim2.new(1, 0, 0, 36)
                    row.AutomaticSize = Enum.AutomaticSize.None
                    row.TextYAlignment = Enum.TextYAlignment.Center
                    row.TextTruncate = Enum.TextTruncate.AtEnd
                elseif label then
                    local reserve = secondLine and labelSize.X.Offset
                        or math.min(labelSize.X.Offset, -offset - label.Position.X.Offset)
                    label.Size = UDim2.new(labelSize.X.Scale, reserve, labelSize.Y.Scale, labelSize.Y.Offset)
                end
            end
            el.UpdateAddons = function()
                if #slots > 0 then
                    align()
                end
            end
            local function attach(kind, a, b)
                local options = arguments(a, b)
                local slot = { Rows = row, _parent = section, _isRow = true, Frame = row, Inline = true }
                local width = options.Width or (kind == "ColorPicker" and 30 or kind == "Keybind" and 30 or 92)
                options.Text, options.Width, options.Inline = options.Text or "", width, true
                if kind == "Keybind" and options.SyncToggleState then
                    options.Mode = "Toggle"
                    local callback = options.Callback
                    options.Callback = function(active, ...)
                        if el.Set then
                            el:Set(active, true)
                        end
                        if callback then
                            callback(active, ...)
                        end
                    end
                end
                local child = factories[kind](slot, options)
                extend(slot, child, options)
                local frame = child._row
                frame.AnchorPoint = Vector2.new(1, 0.5)
                frame.Size = UDim2.fromOffset(width, kind == "ColorPicker" and 30 or geo.ChipH)
                frame.ZIndex = 15
                if el.Track and #slots == 0 then
                    local function measure()
                        labelWidth = ctx.measureText(label.Text, label.TextSize, label.FontFace)
                        align()
                    end
                    row:GetPropertyChangedSignal("AbsoluteSize"):Connect(align)
                    label:GetPropertyChangedSignal("Text"):Connect(measure)
                    measure()
                end
                table.insert(slots, frame)
                frame:GetPropertyChangedSignal("Visible"):Connect(align)
                frame:GetPropertyChangedSignal("Size"):Connect(align)
                frame.Destroying:Once(function()
                    local index = table.find(slots, frame)
                    if index then
                        table.remove(slots, index)
                    end
                    align()
                end)
                ctx.disableRowHover(row)
                align()
                if options.SyncToggleState then
                    local function sync()
                        child.Active = el.Value == true
                        if child._renderMobileButton then
                            child._renderMobileButton()
                        end
                    end
                    child:Observe(sync)
                    sync()
                    frame.Destroying:Once(el:Observe(sync))
                end
                return child
            end
            function el:AddColorPicker(a, b)
                return attach("ColorPicker", a, b)
            end
            function el:AddKeyPicker(a, b)
                return attach("Keybind", a, b)
            end
            function el:AddButton(a, b)
                return attach("Button", a, b)
            end
            function el:AddSettings(options)
                options = options or {}
                if ctx.panel then
                    local menu = ctx.owner:ContextMenu(nil, { Width = options.Width or 252 })
                    local gear = attach("Button", {
                        Text = "",
                        Width = 24,
                        Icon = "settings",
                        Callback = function()
                            menu:Toggle()
                        end,
                    })
                    menu.Gear = gear
                    row.Destroying:Once(function()
                        menu:Destroy()
                    end)
                    return menu
                end
                local group = ctx.group(section, options)
                function group:Open()
                    self:SetVisible(true)
                end
                function group:Close()
                    self:SetVisible(false)
                end
                function group:ToggleOpen()
                    self:SetVisible(not self.Visible)
                end
                group:SetVisible(false)
                attach("Button", {
                    Text = "",
                    Icon = "settings",
                    Width = 24,
                    Callback = function()
                        group:SetVisible(not group.Visible)
                    end,
                })
                row.Destroying:Once(function()
                    group:Destroy()
                end)
                return group
            end
        end

        function ctx.install(section, target, addCell)
            target = target or section
            for name, factory in pairs(factories) do
                if addCell and (name == "Row" or name == "Background" or name == "ThemePicker") then
                    continue
                end
                local function create(_, a, b)
                    if state.destroyed then
                        return
                    end
                    local cfg = arguments(a, b)
                    if name == "Toggle" and state.library and state.library.ForceCheckbox then
                        cfg.Checkbox = true
                    end
                    local el = factory(section, cfg)
                    if el then
                        extend(section, el, cfg)
                        if addCell and el._row then
                            addCell(el, cfg)
                        end
                    end
                    return el
                end
                if target[name] == nil then
                    target[name] = create
                end
                target["Add" .. name] = create
            end
            target.AddDependencyGroupbox = target.DependencyBox
            target.AddKeyPicker = target.Keybind
            target.AddTextbox = target.Input
            target.AddUIPassthrough = target.Custom
        end
    end
end)()
components.Groups = (function()
    return function(ctx, factories)
        local function group(parent, cfg)
            local frame = ctx.New("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = parent.Rows,
            })
            ctx.list(frame, ctx.GEO.RowGap)
            local box = { Rows = frame, Frame = frame, _parent = parent, _tab = parent._tab }
            ctx.finishElement("Group", box, cfg, frame)
            ctx.install(box)
            local subscriptions = {}
            local function disconnect()
                for _, stop in ipairs(subscriptions) do
                    stop()
                end
                table.clear(subscriptions)
            end
            frame.Destroying:Once(disconnect)
            function box:SetupDependencies(conditions)
                disconnect()
                local function update()
                    local show = true
                    for _, pair in ipairs(conditions) do
                        local item, expected = pair[1], pair[2]
                        local value = item.Value
                        local match
                        if type(expected) == "function" then
                            match = expected(value, item)
                        elseif type(value) == "table" then
                            match = table.find(value, expected) ~= nil
                        else
                            match = value == expected
                        end
                        if item.Destroyed or not match then
                            show = false
                            break
                        end
                    end
                    if self.Visible ~= show then
                        self:SetVisible(show)
                    end
                end
                self.Update = update
                for _, pair in ipairs(conditions) do
                    table.insert(subscriptions, pair[1]:Observe(update))
                    local signal = pair[1]._row.Destroying:Connect(function()
                        self:SetVisible(false)
                    end)
                    table.insert(subscriptions, function()
                        signal:Disconnect()
                    end)
                end
                update()
                return self
            end
            if cfg.Dependencies then
                box:SetupDependencies(cfg.Dependencies)
            end
            return box
        end
        ctx.group = group
        factories.DependencyBox = group
        function factories.Tabbox(parent, cfg)
            local box = group(parent, cfg)
            local bar = box:Row({ Gap = 4 })
            box.Tabs = {}
            function box:AddTab(name, icon, maxHeight)
                local cfg = type(name) == "table" and name or { Name = name, Icon = icon, MaxHeight = maxHeight }
                local page = group(self, {})
                page.Name = cfg.Name or cfg.Title or "Tab"
                page.Description = cfg.Description
                page.MaxHeight = cfg.MaxHeight
                table.insert(self.Tabs, page)
                function page:SetMaxHeight(height)
                    self.MaxHeight = height
                    if box.ActiveTab == self and box.Group then
                        box.Group:SetMaxHeight(height or box.MaxHeight)
                    end
                end
                function page:Select()
                    for _, tab in ipairs(box.Tabs) do
                        tab:SetVisible(tab == self)
                        tab.Button:SetSelected(tab == self)
                    end
                    box.ActiveTab = self
                    if box.OnSelect then
                        box.OnSelect(self)
                    end
                    if box.Group and box.Group.MaxHeight ~= (self.MaxHeight or box.MaxHeight) then
                        box.Group:SetMaxHeight(self.MaxHeight or box.MaxHeight)
                    end
                end
                function page:Show()
                    self:Select()
                end
                function page:Hide()
                    self:SetVisible(false)
                end
                page.Button = bar:Button({
                    Text = page.Name,
                    Icon = cfg.Icon or cfg.IconName,
                    Callback = function()
                        page:Select()
                    end,
                })
                local destroy = page.Destroy
                function page:Destroy()
                    if self.Destroyed then
                        return
                    end
                    local i = table.find(box.Tabs, self)
                    if i then
                        table.remove(box.Tabs, i)
                    end
                    self.Button:Destroy()
                    destroy(self)
                    if box.ActiveTab == self then
                        box.ActiveTab = nil
                        if box.Tabs[1] then
                            box.Tabs[1]:Select()
                        end
                    end
                end
                page:SetVisible(false)
                if not self.ActiveTab then
                    page:Select()
                end
                return page
            end
            box.Tab = box.AddTab
            return box
        end
    end
end)()
components.MediaControls = (function()
    return function(ctx, factories)
        local function surface(parent, cfg, kind, object)
            local height = math.clamp(tonumber(cfg.Height) or 160, 32, 720)
            local row, face = ctx.makeRow(parent, height, ctx.toWidth(cfg.Width))
            object.Size, object.Parent = UDim2.fromScale(1, 1), face
            local view = { Instance = object }
            function view:SetHeight(value)
                row.Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, math.clamp(value, 32, 720))
            end
            ctx.registerSearch(row, cfg.Text or cfg.Title or kind, parent)
            return ctx.finishElement(kind, view, cfg, row, { object }, nil, function(enabled)
                object.Interactable = enabled
                ctx.setRowDim(row, face, not enabled)
            end)
        end
        function factories.Custom(parent, cfg)
            local object = cfg.Instance or ctx.New("Frame", { BackgroundTransparency = 1 })
            local custom = surface(parent, cfg, "Custom", object)
            function custom:SetInstance(value)
                self.Instance.Parent = nil
                self.Instance = value
                value.Size = UDim2.fromScale(1, 1)
                value.Parent = self._row:FindFirstChildOfClass("Frame")
            end
            if cfg.Build then
                cfg.Build(object, custom)
            end
            return custom
        end
        function factories.Viewport(parent, cfg)
            local frame = ctx.New("ViewportFrame", {
                BackgroundTransparency = 1,
                Ambient = cfg.Ambient or Color3.fromRGB(180, 180, 180),
                LightColor = cfg.LightColor or Color3.new(1, 1, 1),
                LightDirection = cfg.LightDirection or Vector3.new(-1, -1, -1),
            })
            local view = surface(parent, cfg, "Viewport", frame)
            local world = ctx.New("WorldModel", { Parent = frame })
            local camera = ctx.New("Camera", { FieldOfView = cfg.FieldOfView or 40, Parent = frame })
            frame.CurrentCamera = cfg.Camera or camera
            view.WorldModel, view.Camera, view.Viewport = world, frame.CurrentCamera, frame
            local pivot, radius = Vector3.zero, 1
            local yaw, pitch, zoom = math.rad(cfg.Yaw or 30), math.rad(cfg.Pitch or -12), 1
            local fixedDistance
            local function redraw()
                if not view.Object or frame.CurrentCamera ~= camera then
                    return
                end
                local aspect = frame.AbsoluteSize.X / math.max(frame.AbsoluteSize.Y, 1)
                local half = math.rad(camera.FieldOfView * 0.5)
                local distance = radius * zoom / math.sin(math.atan(math.tan(half) * math.clamp(aspect, 0.05, 1)))
                camera.CFrame = CFrame.new(pivot)
                    * CFrame.fromOrientation(pitch, yaw, 0)
                    * CFrame.new(0, 0, fixedDistance or distance)
            end
            function view:Focus()
                if not self.Object then
                    return
                end
                local cf, size = world:GetBoundingBox()
                pivot, radius = cf.Position, math.max(0.1, size.Magnitude * 0.53)
                redraw()
            end
            function view:SetCamera(value)
                self.Camera = value or camera
                frame.CurrentCamera = self.Camera
                redraw()
            end
            function view:SetObject(object, clone)
                if self.Object then
                    if self._owned then
                        self.Object:Destroy()
                    else
                        self.Object.Parent = self._parent
                    end
                end
                self.Object = nil
                if not object then
                    return
                end
                self._owned = clone ~= false
                self._parent = object.Parent
                self.Object = if self._owned then object:Clone() else object
                if not self.Object then
                    return false
                end
                self.Object.Parent = world
                if cfg.AutoFocus ~= false then
                    self:Focus()
                end
                return true
            end
            function view:SetZoom(value)
                fixedDistance = nil
                zoom = math.clamp(value, 0.3, 6)
                redraw()
            end
            function view:SetCameraCFrame(value)
                self.Camera.CFrame = value
            end
            function view:GetCameraCFrame()
                return self.Camera.CFrame
            end
            function view:Rotate(x, y)
                yaw += math.rad(x)
                pitch += math.rad(y)
                redraw()
            end
            function view:Zoom(delta)
                self:SetZoom(zoom * delta)
            end
            function view:LookAt(point)
                pivot = point
                redraw()
            end
            function view:SetDistance(distance)
                fixedDistance = distance
                redraw()
            end
            function view:GetDistance()
                return (self.Camera.CFrame.Position - pivot).Magnitude
            end
            function view:SetFieldOfView(fov)
                self.Camera.FieldOfView = fov
                redraw()
            end
            function view:SetInteractive(enabled)
                cfg.Interactive = enabled
            end
            function view:SetRotation(x, y)
                yaw, pitch = math.rad(x), math.rad(y)
                redraw()
            end
            frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(redraw)
            frame.InputBegan:Connect(function(input)
                if view.Disabled or cfg.Interactive == false then
                    return
                end
                local at, a, b = input.Position, yaw, pitch
                ctx.input.Begin(view._row, input, function(nextInput)
                    yaw = a - (nextInput.Position.X - at.X) * 0.012
                    pitch = math.clamp(b - (nextInput.Position.Y - at.Y) * 0.012, -1.55, 1.55)
                    redraw()
                end)
            end)
            frame.InputChanged:Connect(function(input)
                if
                    not view.Disabled
                    and cfg.Interactive ~= false
                    and input.UserInputType == Enum.UserInputType.MouseWheel
                then
                    view:SetZoom(zoom * 0.9 ^ input.Position.Z)
                end
            end)
            local destroy = view.Destroy
            function view:Destroy()
                if self.Object and not self._owned then
                    self:SetObject(nil)
                end
                destroy(self)
            end
            if cfg.Object or cfg.Model then
                view:SetObject(cfg.Object or cfg.Model, cfg.Clone)
            end
            return view
        end
        function factories.Video(parent, cfg)
            local video = ctx.New("VideoFrame", {
                BackgroundTransparency = 1,
                Volume = math.clamp(cfg.Volume or 0, 0, 1),
                Looped = cfg.Looped == true,
            })
            local view = surface(parent, cfg, "Video", video)
            view.VideoFrame = video
            local revision = 0
            local playing = cfg.Playing == true or cfg.AutoPlay == true
            function view:SetPlaying(value)
                playing = value == true
                video.Playing = playing and not self.Disabled
            end
            function view:Play()
                self:SetPlaying(true)
            end
            function view:Pause()
                self:SetPlaying(false)
            end
            function view:SetLooped(value)
                video.Looped = value == true
            end
            function view:SetVolume(value)
                video.Volume = math.clamp(value, 0, 1)
            end
            function view:Seek(value)
                video.TimePosition = math.clamp(value, 0, video.TimeLength)
            end
            function view:SetVideo(value)
                revision += 1
                local id = revision
                self.Source = value
                video.Playing, video.Video = false, ""
                if value == nil or value == "" then
                    return
                end
                local function current()
                    return revision == id and video.Parent ~= nil
                end
                task.spawn(function()
                    local ok, media, why = pcall(ctx.Media.Load, value, { AllowVideo = true, MediaType = "video" }, current)
                    if not current() then
                        return
                    end
                    if not ok or not media or media.Kind ~= "video" then
                        self.Error = not ok and tostring(media) or why or "Expected a video asset"
                        if cfg.OnError then
                            cfg.OnError(self.Error)
                        end
                        return
                    end
                    self.Error, video.Video = nil, media.Uri
                    self:SetPlaying(playing)
                end)
            end
            video.Loaded:Connect(function()
                if cfg.OnLoaded then
                    cfg.OnLoaded(view)
                end
            end)
            if cfg.Callback then
                video.InputBegan:Connect(function(input)
                    if ctx.input.IsPointer(input) then
                        cfg.Callback(view)
                    end
                end)
            end
            view:SetVideo(cfg.Video or cfg.Source)
            return view
        end
    end
end)()
components.ThemeManager = (function()
    return function(owner, ctx, themeModule, HttpService)
        local theme, manager = owner.Theme, {}
        owner.ThemeManager = manager
        local function store()
            return owner.Config:ThemeStore()
        end
        local function encode()
            local palette = {}
            for key in pairs(themeModule.Default) do
                palette[key] = ctx.colorToHex(theme[key])
            end
            palette.Accent = ctx.colorToHex(theme.Root)
            palette.Preset = theme.Preset
            return HttpService:JSONEncode(palette)
        end
        function manager:Export()
            return encode()
        end
        function manager:Import(json)
            local ok, colors = pcall(HttpService.JSONDecode, HttpService, json)
            if not ok or type(colors) ~= "table" then
                return false, "Invalid theme JSON"
            end
            local palette = {}
            for key in pairs(themeModule.Default) do
                if colors[key] then
                    palette[key] = ctx.hexToColor(colors[key])
                    if not palette[key] then
                        return false, "Invalid color for " .. key
                    end
                end
            end
            if not next(palette) then
                return false, "No theme colors"
            end
            if colors.Preset and themeModule.Presets[colors.Preset] == palette.Accent then
                palette.Preset = colors.Preset
            end
            return theme:Set(palette)
        end
        function manager:SetColor(key, value)
            if not themeModule.Default[key] then
                return false
            end
            local color = ctx.hexToColor(value)
            if not color then
                return false
            end
            if key == "Accent" then
                return theme:Set(color)
            end
            local palette = { Accent = theme.Root, Preset = theme.Preset, AccentHover = theme.AccentHover }
            palette[key] = color
            return theme:Set(palette)
        end
        function manager:Save(name)
            return pcall(store().Write, store(), name, encode())
        end
        function manager:Load(name)
            local ok, json = pcall(store().Read, store(), name)
            if not ok or not json then
                return false, "Theme not found"
            end
            return self:Import(json)
        end
        function manager:List()
            local ok, names = pcall(store().List, store())
            return ok and names or {}
        end
        function manager:Delete(name)
            local ok, result = pcall(store().Delete, store(), name)
            if not ok or not result then
                return false, ok and "Theme not found" or result
            end
            if owner.Config:GetDefaultTheme() == name then
                owner.Config:SetDefaultTheme(nil)
            end
            return true
        end
        function manager:SetDefault(name)
            if name and not table.find(self:List(), name) then
                return false, "Select a theme"
            end
            return owner.Config:SetDefaultTheme(name)
        end
        function manager:LoadDefault()
            local name = owner.Config:GetDefaultTheme()
            if name then
                return self:Load(name)
            end
            return false
        end
        function manager:Reset()
            local defaults = table.clone(themeModule.Default)
            defaults.Preset = "Blue"
            return theme:Set(defaults)
        end
        function manager:Contrast(foreground, background)
            local a, b = themeModule.Luminance(theme[foreground]), themeModule.Luminance(theme[background])
            return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05)
        end
        function owner:ThemeSection(target)
            target = target or owner
            local group = target.Section and target:Section("Themes") or target
            group:ThemePicker({ Value = theme.Preset or ctx.colorToHex(theme.Root) })
            local keys = {}
            for key in pairs(themeModule.Default) do
                table.insert(keys, key)
            end
            table.sort(keys)
            local picker
            local function source(name)
                return name == "Accent" and theme.Root or theme[name]
            end
            local key = group:Dropdown({
                Text = "Color",
                Searchable = true,
                Options = keys,
                Callback = function(value)
                    picker:Set(source(value))
                end,
            })
            picker = group:ColorPicker({
                Text = "Value",
                Value = source(key.Value),
                Callback = function(_, color)
                    manager:SetColor(key.Value, color)
                end,
            })
            group.ValuePicker, group.ColorKey = picker, key
            local contrast = group:Paragraph("")
            local function refresh()
                if picker.Destroyed then
                    return
                end
                local color = source(key.Value)
                if picker.Value ~= color then
                    picker:Set(color)
                end
                contrast:Set(
                    string.format(
                        "Text %.1f:1   |   Accent %.1f:1",
                        manager:Contrast("Text", "Surface"),
                        manager:Contrast("OnAccent", "Accent")
                    )
                )
            end
            theme:Watch(picker._row, refresh)
            refresh()
            local list = group:Dropdown({ Text = "Saved", Options = manager:List() })
            local name = group:Input({ Text = "Name", Placeholder = "New theme" })
            local status = group:Paragraph("")
            status:SetVisible(false)
            local function action(row, text, fn, confirm)
                row:Button({
                    Text = text,
                    DoubleClick = confirm,
                    Callback = function()
                        local ok, why = fn()
                        status:SetVisible(not ok)
                        if not ok then
                            status:Set(why or "Choose a theme")
                        end
                    end,
                })
            end
            local files = group:Row()
            action(files, "Save", function()
                local value = name.Text ~= "" and name.Text or list.Value
                local ok, why = manager:Save(value)
                if ok then
                    list:SetOptions(manager:List())
                    list:Set(value)
                    name:Set("")
                end
                return ok, why
            end)
            action(files, "Load", function()
                return manager:Load(list.Value)
            end)
            local defaults = group:Row()
            action(defaults, "Set default", function()
                return manager:SetDefault(list.Value)
            end)
            action(defaults, "Reset", function()
                manager:SetDefault(nil)
                return manager:Reset()
            end)
            action(group, "Delete theme", function()
                local ok, why = manager:Delete(list.Value)
                list:SetOptions(manager:List())
                return ok, why
            end, true)
            return group
        end
        return manager
    end
end)()
components.Panels = (function()
    return function(window, ctx, root)
        local theme, geo = ctx.theme, ctx.GEO
        local function panel(options)
            local card = ctx.New("Frame", {
                ClipsDescendants = true,
                Size = UDim2.fromOffset(options.Width or 260, 0),
                Position = options.Position or UDim2.fromOffset(20, 90),
                BackgroundColor3 = theme:Slot("Surface"),
                BorderSizePixel = 0,
                ZIndex = options.ZIndex or 35,
                Parent = options.Parent or root,
            })
            ctx.corner(card, geo.WindowRadius)
            local scroll = ctx.New("ScrollingFrame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 0,
                ScrollingEnabled = false,
                CanvasSize = UDim2.new(),
                ScrollingDirection = Enum.ScrollingDirection.Y,
                ClipsDescendants = true,
                Position = UDim2.fromOffset(0, 8),
                Size = UDim2.new(1, -4, 1, -16),
                Parent = card,
            })
            local rows = ctx.New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -20, 0, 0),
                Position = UDim2.fromOffset(12, 4),
                AutomaticSize = Enum.AutomaticSize.Y,
                Parent = scroll,
            })
            local layout = ctx.list(rows, geo.RowGap)
            local view = {
                Frame = card,
                Rows = rows,
                Container = rows,
                Visible = true,
                Width = card.Size.X.Offset,
                Height = options.Height,
                MaxWidth = options.MaxWidth,
            }
            ctx.install(view)
            local targetSize
            function view:Resize()
                if self.Destroyed then
                    return
                end
                local scale = ctx.state.rootScale or 1
                local height = math.ceil(layout.AbsoluteContentSize.Y / scale) + 24
                local bounds = root.AbsoluteSize / scale
                local size = UDim2.fromOffset(
                    math.min(self.Width, self.MaxWidth or math.huge, math.max(140, bounds.X - 20)),
                    math.min(self.Height or height, self.MaxHeight or math.huge, math.max(44, bounds.Y - 24))
                )
                if not self.AnimateSize or ctx.state.motion == false or not self.Visible then
                    ctx.killTween(card, "Size")
                    card.Size = size
                elseif targetSize ~= size then
                    ctx.tween(card, 0.21, { Size = size }, Enum.EasingStyle.Quart)
                end
                targetSize = size
                local overflow = height > size.Y.Offset + 1
                scroll.ScrollingEnabled = overflow
                scroll.ScrollBarThickness = overflow and not rows:GetAttribute("Resizing") and 3 or 0
                scroll.CanvasSize = UDim2.fromOffset(0, overflow and height - 16 or 0)
                if not overflow then
                    scroll.CanvasPosition = Vector2.zero
                end
            end
            function view:SetWidth(value)
                self.Width = value
                self:Resize()
            end
            function view:SetHeight(value)
                self.Height = value
                self:Resize()
            end
            function view:SetMaxWidth(value)
                self.MaxWidth = value
                self:Resize()
            end
            function view:SetVisible(value)
                self.Visible, card.Visible = value, value
            end
            function view:Destroy()
                if self.Destroyed then
                    return
                end
                self.Destroyed = true
                card:Destroy()
            end
            rows:GetAttributeChangedSignal("Resizing"):Connect(function()
                view:Resize()
            end)
            layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                view:Resize()
            end)
            ctx.connect(card, root:GetPropertyChangedSignal("AbsoluteSize"), function()
                view:Resize()
            end)
            card.Destroying:Once(function()
                view.Destroyed = true
            end)
            view:Resize()
            return view
        end
        ctx.panel = panel

        local function draggable(frame, handle, section)
            handle.Active = true
            return handle.InputBegan:Connect(function(input)
                if section then
                    section._dragged = false
                end
                local origin, start = frame.Position, input.Position
                ctx.input.Begin(frame, input, function(movement)
                    local delta = (movement.Position - start) / (ctx.state.rootScale or 1)
                    if section then
                        if not section._dragged and delta.Magnitude < 4 then
                            return
                        end
                        section._dragged = true
                    end
                    frame.Position = origin + UDim2.fromOffset(delta.X, delta.Y)
                end)
            end)
        end
        function window:MakeDraggable(frame, handle, section)
            return draggable(frame, handle or frame, section)
        end
        function window:MakeResizable(frame, handle, callback)
            handle.Active = true
            frame.Destroying:Once(function()
                ctx.input.Cancel(frame)
            end)
            return ctx.connect(frame, handle.InputBegan, function(input)
                local start, origin = input.Position, frame.AbsoluteSize
                ctx.input.Begin(frame, input, function(movement)
                    local delta = movement.Position - start
                    local scale = ctx.state.rootScale or 1
                    local bounds = root.AbsoluteSize - (frame.AbsolutePosition - root.AbsolutePosition)
                    frame.Size = UDim2.fromOffset(
                        math.clamp(origin.X + delta.X, 1, math.max(1, bounds.X)) / scale,
                        math.clamp(origin.Y + delta.Y, 1, math.max(1, bounds.Y)) / scale
                    )
                    if callback then
                        callback(frame.Size)
                    end
                end)
            end)
        end
        function window:DraggableMenu(title, options)
            local menu = panel(options or {})
            menu.Header = menu:Label({ Text = title, Size = 15 })
            draggable(menu.Frame, menu.Header.Label)
            return menu
        end
        function window:DraggableLabel(a, icon, position)
            local cfg = ctx.normCfg(a)
            local frame = ctx.New("TextButton", {
                BackgroundColor3 = theme:Slot("Surface"),
                Size = UDim2.fromOffset(0, 32),
                AutomaticSize = Enum.AutomaticSize.X,
                Position = cfg.Position or UDim2.fromOffset(18, 18),
                Text = cfg.Text or "",
                TextSize = 13,
                FontFace = ctx.F.Medium,
                TextColor3 = theme:Slot("Text"),
                BorderSizePixel = 0,
                ZIndex = 40,
                Parent = root,
            })
            local pad = ctx.padding(frame, 0, 12, 0, 12)
            ctx.corner(frame, geo.RowRadius)
            local view = { Label = frame, Button = frame, Frame = frame, IconSize = cfg.IconSize or 16 }
            function view:SetText(value)
                frame.Text = tostring(value)
            end
            function view:SetVisible(value)
                frame.Visible = value
            end
            function view:SetIconPosition(value)
                self.IconPosition = value
                local right = value == "Right"
                pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
                if not self.IconImage then
                    return
                end
                local size = self.IconSize
                if frame.Text == "" then
                    pad.PaddingLeft = UDim.new(0, size + 8)
                    pad.PaddingRight = UDim.new(0, 8)
                    right = false
                else
                    pad[right and "PaddingRight" or "PaddingLeft"] = UDim.new(0, size + 18)
                end
                self.IconImage.Size = UDim2.fromOffset(size, size)
                self.IconImage.Position =
                    UDim2.new(right and 1 or 0, right and 6 or -size - (frame.Text == "" and 0 or 6), 0.5, -size / 2)
            end
            function view:SetIcon(value)
                if self.IconImage then
                    self.IconImage:Destroy()
                end
                self.IconImage = value and ctx.icon(frame, value, self.IconSize, theme.Text)
                self:SetIconPosition(self.IconPosition)
            end
            function view:SetIconSize(size)
                self.IconSize = size
                self:SetIconPosition(self.IconPosition)
            end
            function view:Destroy()
                self.Destroyed = true
                frame:Destroy()
            end
            view.IconPosition = position or cfg.IconPosition
            view:SetIcon(icon or cfg.Icon)
            if not cfg.ExcludeDragging then
                draggable(frame, frame)
            end
            if cfg.Callback then
                frame.Activated:Connect(cfg.Callback)
            end
            return view
        end
        window.DraggableButton = window.DraggableLabel
        function window:DraggableImageButton(a, size, fn)
            if type(a) == "table" then
                return self:DraggableLabel(a)
            end
            return self:DraggableLabel({ Icon = a, IconSize = size, Callback = fn })
        end
        function window:SetWatermark(text)
            if not self.Watermark or self.Watermark.Destroyed then
                self.Watermark = self:DraggableLabel(text)
            end
            self.Watermark:SetText(text)
            return self.Watermark
        end
        function window:SetWatermarkVisibility(value)
            if self.Watermark then
                self.Watermark:SetVisible(value)
            end
        end

        function window:ContextMenu(holder, options)
            local cfg = options or {}
            local menu = panel({ Width = cfg.Width or 210, ZIndex = 70 })
            menu:SetVisible(false)
            function menu:Close()
                self:SetVisible(false)
                if ctx.state.menu == self then
                    ctx.state.menu = nil
                end
                if cfg.ActiveCallback then
                    cfg.ActiveCallback(false)
                end
            end
            function menu:Open(point)
                if self.Destroyed then
                    return
                end
                if ctx.state.menu then
                    ctx.state.menu:Close()
                end
                ctx.state.menu = self
                self:Resize()
                local scale = ctx.state.rootScale or 1
                local pos = (point or ctx.UserInputService:GetMouseLocation()) / scale
                local size = root.AbsoluteSize / scale
                if self.Gear then
                    local gear = self.Gear._row
                    local at = (gear.AbsolutePosition - root.AbsolutePosition) / scale
                    local bottom = at.Y + gear.AbsoluteSize.Y / scale + 6
                    local y = bottom + self.Frame.Size.Y.Offset <= size.Y and bottom or at.Y - self.Frame.Size.Y.Offset - 6
                    pos = Vector2.new(at.X + gear.AbsoluteSize.X / scale - self.Width, y)
                end
                self.Frame.Position = UDim2.fromOffset(
                    math.clamp(pos.X, 0, math.max(0, size.X - self.Width)),
                    math.clamp(pos.Y, 0, math.max(0, size.Y - self.Frame.Size.Y.Offset))
                )
                self:SetVisible(true)
                if cfg.ActiveCallback then
                    cfg.ActiveCallback(true)
                end
            end
            function menu:SetPosition(value)
                self.Frame.Position = value
            end
            function menu:SetSize(value)
                self.MaxHeight = value.Y
                self:SetWidth(value.X)
            end
            function menu:Toggle()
                if self.Visible then
                    self:Close()
                else
                    self:Open()
                end
            end
            if holder then
                ctx.connect(menu.Frame, holder.InputBegan, function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton2 then
                        menu:Open()
                    end
                end)
                ctx.connect(menu.Frame, holder.Destroying, function()
                    menu:Destroy()
                end)
            end
            menu.Frame.Destroying:Once(function()
                if ctx.state.menu == menu then
                    ctx.state.menu = nil
                end
            end)
            return menu
        end
        ctx.input.OnBegan(function(input)
            local menu = ctx.state.menu
            if not menu then
                return
            end
            if input.KeyCode == Enum.KeyCode.Escape then
                menu:Close()
                return
            end
            if not ctx.input.IsPointer(input) then
                return
            end
            local frame = menu.Frame
            local point = Vector2.new(input.Position.X, input.Position.Y)
            if menu.Gear then
                local gear = menu.Gear._row
                local localPoint = point - gear.AbsolutePosition
                if
                    localPoint.X >= 0
                    and localPoint.Y >= 0
                    and localPoint.X <= gear.AbsoluteSize.X
                    and localPoint.Y <= gear.AbsoluteSize.Y
                then
                    return
                end
            end
            local at = point - frame.AbsolutePosition
            if at.X < 0 or at.Y < 0 or at.X > frame.AbsoluteSize.X or at.Y > frame.AbsoluteSize.Y then
                menu:Close()
            end
        end)

        function window:KeybindMenu()
            if self.KeybindPanel and not self.KeybindPanel.Destroyed then
                return self.KeybindPanel
            end
            local menu = self:DraggableMenu("Keybinds", { Width = 232, Position = UDim2.new(0, 20, 0.3, 0) })
            self.KeybindPanel = menu
            local labels = {}
            local function headerButton(name, offset, callback)
                local button = ctx.New("TextButton", {
                    Size = UDim2.fromOffset(24, 24),
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -offset, 0.5, 0),
                    BackgroundTransparency = 1,
                    Text = "",
                    Parent = menu.Header.Label,
                    ZIndex = 2,
                })
                local image = ctx.icon(button, name, 16, theme.TextMuted)
                if image then
                    image.Position = UDim2.fromOffset(4, 4)
                end
                button.Activated:Connect(callback)
                return button, image
            end
            local gear, gearIcon = headerButton("settings", 28, function()
                menu:ToggleSettings()
            end)
            local _, arrow = headerButton("chevron-up", 0, function()
                menu:ToggleCollapsed()
            end)
            menu.VisibilityControl = true
            menu.AnimateSize = true
            local function rotate(icon, angle)
                if not icon then
                    return
                end
                if ctx.state.motion == false then
                    ctx.killTween(icon, "Rotation")
                    icon.Rotation = angle
                else
                    ctx.tween(icon, 0.2, { Rotation = angle }, Enum.EasingStyle.Quart)
                end
            end
            local function reveal(fade)
                if ctx.state.motion == false then
                    fade.Reset()
                    return
                end
                fade.Set(1)
                fade.Play(0, 0.19)
            end
            function menu:Refresh()
                if self.Destroyed then
                    return
                end
                for _, kb in ipairs(ctx.state.keybinds) do
                    if kb.NoUI then
                        continue
                    end
                    if not labels[kb] then
                        labels[kb] = menu:Label("")
                        labels[kb]._reveal = ctx.fade(labels[kb].Label)
                        ctx.connect(menu.Frame, kb._row.Destroying, function()
                            if labels[kb] then
                                labels[kb]:Destroy()
                                labels[kb] = nil
                            end
                        end)
                    end
                    local label = labels[kb]
                    local text = (kb.Text or "Action") .. "  |  " .. kb.Name .. "  " .. kb.Mode
                    if label.Label.Text ~= text then
                        label:Set(text)
                    end
                    label.Label.TextColor3 = kb.Active and theme.AccentText or theme.TextMuted
                    local visible = not self.Collapsed
                        and not self.SettingsOpen
                        and not kb.Disabled
                        and not kb.MenuHidden
                        and (not self.ActiveOnly or kb:GetState())
                    if label.Visible ~= visible then
                        label:SetVisible(visible)
                        if visible and self.Visible then
                            reveal(label._reveal)
                        end
                    end
                end
            end
            function menu:SetCollapsed(value)
                self.Collapsed = value == true
                rotate(arrow, self.Collapsed and 180 or 0)
                if self.Collapsed and self.SettingsOpen then
                    self:SetSettingsOpen(false)
                else
                    self:Refresh()
                end
            end
            function menu:ToggleCollapsed()
                self:SetCollapsed(not self.Collapsed)
            end
            local switches = {}
            function menu:RefreshSettings()
                if not self.Settings or self.Destroyed then
                    return
                end
                for _, kb in ipairs(ctx.state.keybinds) do
                    if kb.NoUI then
                        continue
                    end
                    if not switches[kb] then
                        local option = self.Settings:Checkbox({
                            Text = kb.Text or kb.Name,
                            Value = not kb.MenuHidden,
                            Callback = function(show)
                                kb.MenuHidden = not show
                            end,
                        })
                        switches[kb] = option
                        ctx.connect(menu.Frame, kb._row.Destroying, function()
                            option:Destroy()
                            switches[kb] = nil
                        end)
                    end
                    switches[kb]:SetText(kb.Text or kb.Name)
                end
            end
            function menu:SetVisibilityControl(value)
                self.VisibilityControl = value == true
                gear.Visible = self.VisibilityControl
                if not gear.Visible then
                    self:SetSettingsOpen(false)
                end
            end
            function menu:SetSettingsOpen(value)
                value = value == true and self.VisibilityControl
                if value then
                    if self.Collapsed then
                        self.Collapsed = false
                        rotate(arrow, 0)
                    end
                    if not self.Settings then
                        self.Settings = self:DependencyBox()
                        self.SettingsFade = ctx.fade(self.Settings.Frame)
                        self.Settings:Checkbox("Active only", function(active)
                            self.ActiveOnly = active
                        end)
                        self.Settings:Divider("Show shortcuts")
                    end
                    self:RefreshSettings()
                end
                if self.SettingsOpen == value then
                    return
                end
                self.SettingsOpen = value
                rotate(gearIcon, value and 90 or 0)
                if self.Settings then
                    self.Settings:SetVisible(value)
                    if value and self.Visible then
                        reveal(self.SettingsFade)
                    end
                end
                self:Refresh()
            end
            function menu:ToggleSettings()
                self:SetSettingsOpen(not self.SettingsOpen)
            end
            menu.Header.Label.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton2 then
                    menu:ToggleSettings()
                end
            end)
            ctx.theme:Watch(menu.Frame, function()
                menu:Refresh()
            end)
            ctx.state.refreshKeys = function()
                if menu.SettingsOpen then
                    menu:RefreshSettings()
                end
                menu:Refresh()
            end
            menu.Frame.Destroying:Once(function()
                ctx.state.refreshKeys = nil
            end)
            menu:Refresh()
            return menu
        end
    end
end)()
components.Dialogs = (function()
    return function(owner, ctx, root)
        local theme = ctx.theme
        local function modal(width, top)
            local cover = ctx.New("TextButton", {
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = Color3.new(),
                BackgroundTransparency = 0.46,
                BorderSizePixel = 0,
                Text = "",
                Modal = true,
                AutoButtonColor = false,
                ZIndex = top and 95 or 80,
                Parent = root,
            })
            local panel = ctx.panel({ Parent = cover, Width = width, Position = UDim2.fromScale(0.5, 0.5) })
            panel.Frame.AnchorPoint, panel.Frame.Active = Vector2.new(0.5, 0.5), true
            function panel:Dismiss()
                if self.Destroyed then
                    return
                end
                self.Destroyed = true
                cover:Destroy()
            end
            panel.Destroy = panel.Dismiss
            return panel, cover
        end

        function owner:Dialog(a, b)
            local cfg = type(a) == "table" and a or b or { Title = tostring(a) }
            if self.ActiveDialog then
                self.ActiveDialog:Dismiss()
            end
            ctx.closeAllPops()
            local dialog, cover = modal(cfg.Width or 364, true)
            self.ActiveDialog = dialog
            cover.Destroying:Once(function()
                if self.ActiveDialog == dialog then
                    self.ActiveDialog = nil
                end
            end)
            local title = dialog:Label({ Text = cfg.Title, Size = 17, Icon = cfg.Icon })
            local desc = dialog:Label(cfg.Description or "")
            title.Label.TextColor3 = cfg.TitleColor or theme.Text
            desc.Label.TextColor3 = cfg.DescriptionColor or theme.TextMuted
            desc:SetVisible(desc.Label.Text ~= "")
            function dialog:SetTitle(text)
                title:Set(text)
            end
            function dialog:SetDescription(text)
                desc:Set(text or "")
                desc:SetVisible(desc.Label.Text ~= "")
            end
            local buttons, footer = {}, dialog:Row()
            footer.Frame.LayoutOrder = 100000
            local serial = 0
            function dialog:AddFooterButton(id, options)
                if type(id) == "table" then
                    options, id = id, id.Title
                end
                if buttons[id] then
                    self:RemoveFooterButton(id)
                end
                serial += 1
                local text = options.Title or tostring(id)
                local button = footer:Button({
                    Text = text,
                    Primary = options.Variant == "Primary",
                    Risky = options.Variant == "Destructive",
                    Callback = function()
                        if options.Callback and options.Callback(self, id) == false then
                            return
                        end
                        if cfg.AutoDismiss ~= false then
                            self:Dismiss()
                        end
                    end,
                })
                buttons[id] = button
                button.Order = options.Order or serial
                self:SetButtonOrder(id, button.Order)
                if options.WaitTime and options.WaitTime > 0 then
                    button:SetDisabled(true)
                    task.spawn(function()
                        for remaining = math.ceil(options.WaitTime), 1, -1 do
                            if self.Destroyed or button.Destroyed then
                                return
                            end
                            button:Set(text .. " (" .. remaining .. ")")
                            task.wait(1)
                        end
                        if self.Destroyed or button.Destroyed then
                            return
                        end
                        button:Set(text)
                        button:SetDisabled(false)
                    end)
                end
                return button
            end
            function dialog:SetButtonDisabled(id, value)
                if buttons[id] then
                    buttons[id]:SetDisabled(value)
                end
            end
            function dialog:SetButtonOrder(id, value)
                if buttons[id] then
                    buttons[id].Order = value
                end
                for _, button in pairs(buttons) do
                    button._row.LayoutOrder = button.Order
                end
            end
            function dialog:RemoveFooterButton(id)
                if buttons[id] then
                    buttons[id]:Destroy()
                    buttons[id] = nil
                end
            end
            for key, options in pairs(cfg.FooterButtons or {}) do
                dialog:AddFooterButton(key, options)
            end
            if not cfg.FooterButtons then
                dialog:AddFooterButton("close", { Title = "Close" })
            end
            if cfg.OutsideClickDismiss ~= false then
                cover.Activated:Connect(function()
                    dialog:Dismiss()
                end)
            end
            return dialog
        end
        owner.AddDialog = owner.Dialog

        function owner:CreateLoading(cfg)
            cfg = cfg or {}
            if self.ActiveLoading then
                self.ActiveLoading:Dismiss()
            end
            local view, cover = modal(cfg.WindowWidth or cfg.ContentWidth or 380, cfg.AlwaysOnTop)
            self.ActiveLoading = view
            cover.Destroying:Once(function()
                if self.ActiveLoading == view then
                    self.ActiveLoading = nil
                end
            end)
            local columns = view:DependencyBox()
            columns.Rows:FindFirstChildOfClass("UIListLayout"):Destroy()
            local main = columns:DependencyBox()
            view.Sidebar = columns:DependencyBox()
            view.Content = main
            view.WindowWidth = cfg.WindowWidth or 380
            view.ContentWidth = cfg.ContentWidth or view.WindowWidth
            view.SidebarWidth = cfg.SidebarWidth or 174
            view.ShowSidebar = cfg.ShowSidebar == true
            local title = main:Label({ Text = cfg.Title or owner.Title, Size = 17, Icon = cfg.Icon })
            title.Label.TextColor3 = theme.Text
            local message = main:Label(cfg.Message or "Loading")
            local desc = main:Label(cfg.Description or "")
            desc:SetVisible(desc.Label.Text ~= "")
            local bar = main:ProgressBar({ Text = "Progress", Min = 0, Max = 1 })
            local errors = view:DependencyBox()
            local errorLabel = errors:Label("")
            errorLabel.Label.TextColor3 = theme.Error
            errors:SetVisible(false)

            view.CurrentStep, view.TotalSteps = 0, 1
            local spinner, rotation
            local seconds = cfg.LoadingIconTweenTime or 1.2
            local color = cfg.LoadingIconColor or theme.AccentText
            function view:SetLoadingIconTweenTime(value)
                seconds = math.max(0.05, value)
                if rotation then
                    rotation:Cancel()
                end
                if not spinner then
                    return
                end
                spinner.Rotation = 0
                rotation = ctx.TweenService:Create(
                    spinner,
                    TweenInfo.new(seconds, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1),
                    { Rotation = 360 }
                )
                rotation:Play()
            end
            function view:SetLoadingIcon(value)
                if spinner then
                    spinner:Destroy()
                end
                spinner = value and ctx.icon(title.Label, value, cfg.IconSize or 18, color)
                if not spinner then
                    return
                end
                spinner.Position = UDim2.new(1, -spinner.Size.X.Offset, 0.5, -spinner.Size.Y.Offset / 2)
                self:SetLoadingIconTweenTime(seconds)
            end
            function view:SetLoadingIconColor(value)
                color = value
                if spinner then
                    spinner.ImageColor3 = value
                end
            end
            function view:SetMessage(text)
                message:Set(text)
            end
            function view:SetDescription(text)
                desc:Set(text or "")
                desc:SetVisible(desc.Label.Text ~= "")
            end
            function view:SetCurrentStep(step)
                self.CurrentStep = math.clamp(step, 0, self.TotalSteps)
                bar:Set(self.CurrentStep)
            end
            function view:SetTotalSteps(total)
                self.TotalSteps = math.max(1, total)
                bar:SetRange(0, self.TotalSteps)
                self:SetCurrentStep(self.CurrentStep)
            end
            local function layout()
                if view.Destroyed then
                    return
                end
                local holder = view.Sidebar.Frame
                local width = columns.Frame.AbsoluteSize.X / (ctx.state.rootScale or 1)
                local split = view.ShowSidebar and not view.IsError
                local side = math.min(view.SidebarWidth, math.floor(width * 0.42))
                local stack = split and width - side < 214
                main.Frame.Size = UDim2.new(1, split and not stack and -side - 12 or 0, 0, 0)
                if stack then
                    holder.Size = UDim2.new(1, 0, 0, 0)
                    holder.Position =
                        UDim2.fromOffset(0, math.ceil(main.Frame.AbsoluteSize.Y / (ctx.state.rootScale or 1)) + 10)
                else
                    holder.Size = UDim2.fromOffset(side, 0)
                    holder.Position = UDim2.new(1, -side, 0, 0)
                end
            end
            columns.Frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
            main.Frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
            function view:UpdateLayout()
                local show = self.ShowSidebar and not self.IsError
                if columns.Visible == self.IsError then
                    columns:SetVisible(not self.IsError)
                end
                if self.Sidebar.Visible ~= show then
                    self.Sidebar:SetVisible(show)
                end
                self.MaxHeight = self.IsError and cfg.WindowErrorHeight or self.WindowHeight
                self:SetWidth(show and self.ContentWidth + self.SidebarWidth or self.WindowWidth)
                layout()
            end
            function view:SetWindowHeight(value)
                self.WindowHeight = value
                self:UpdateLayout()
            end
            function view:SetWindowWidth(value)
                self.WindowWidth = math.max(188, value)
                self:UpdateLayout()
            end
            function view:SetContentWidth(value)
                self.ContentWidth = math.max(188, value)
                self:UpdateLayout()
            end
            function view:SetSidebarWidth(value)
                self.SidebarWidth = math.max(108, value)
                self:UpdateLayout()
            end
            function view:ShowSidebarPage(value)
                self.ShowSidebar = value ~= false
                self:UpdateLayout()
            end
            function view:SetErrorMessage(text)
                errorLabel:Set(text)
            end
            local actions
            function view:SetErrorButtons(options)
                if actions then
                    actions:Destroy()
                end
                actions = errors:Row()
                for _, spec in ipairs(options) do
                    actions:Button({ Text = spec.Title, Primary = spec.Variant == "Primary", Callback = spec.Callback })
                end
            end
            function view:ShowErrorPage(text, options)
                if text == false then
                    self:Continue()
                    return
                end
                self.IsError = true
                self:UpdateLayout()
                errors:SetVisible(true)
                bar:SetVisible(false)
                if spinner then
                    spinner.Visible = false
                end
                if type(text) == "string" or errorLabel.Label.Text == "" then
                    self:SetErrorMessage(type(text) == "string" and text or "Loading failed")
                end
                if options or not actions then
                    self:SetErrorButtons(options or {
                        {
                            Title = "Continue",
                            Callback = function()
                                self:Continue()
                            end,
                        },
                    })
                end
            end
            function view:Continue()
                self.IsError = false
                self:UpdateLayout()
                if spinner then
                    spinner.Visible = true
                end
                errors:SetVisible(false)
                bar:SetVisible(true)
            end
            view.IsError = false
            view:SetLoadingIcon(cfg.LoadingIcon or "loader")
            view:SetTotalSteps(cfg.TotalSteps or 1)
            view:SetCurrentStep(cfg.CurrentStep or 0)
            view:SetWindowHeight(cfg.WindowHeight)
            return view
        end
    end
end)()
components.WindowTools = (function()
    return function(window, ctx, ui, config)
        local state, theme, geo = ctx.state, ctx.theme, ctx.GEO
        local frame, sidebar = window.MainFrame, ui.sidebar
        local width, full = geo.Sidebar, geo.Sidebar
        local footer = ctx.New("TextLabel", {
            Name = "Footer",
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 10, 1, -12),
            Size = UDim2.new(1, -20, 0, 18),
            BackgroundTransparency = 1,
            FontFace = ctx.F.Medium,
            TextSize = 12,
            TextColor3 = theme:Slot("TextMuted"),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = "",
            Parent = sidebar,
        })
        local collapse = ctx.New("TextButton", {
            Name = "CollapseSidebar",
            Size = UDim2.fromOffset(30, 28),
            Text = "",
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(10, 7),
            Parent = sidebar,
        })
        local arrow = ctx.icon(collapse, "chevron-left", 17, theme.Text)
        if arrow then
            arrow.AnchorPoint = Vector2.new(0.5, 0.5)
            arrow.Position = UDim2.fromScale(0.5, 0.5)
            arrow.ImageTransparency = 0.3
            collapse.MouseEnter:Connect(function()
                ctx.tween(arrow, 0.12, { ImageTransparency = 0 })
            end)
            collapse.MouseLeave:Connect(function()
                ctx.tween(arrow, 0.12, { ImageTransparency = 0.3 })
            end)
        end
        collapse.Activated:Connect(function()
            window:SetCompact(not window.SidebarCompacted)
        end)
        window.CollapseButton = collapse
        local footerHint = {}
        ctx.tipHover(footer, footerHint, { footer })
        function window:SetFooter(value)
            footer.Text = tostring(value or "")
            footer.Visible = footer.Text ~= ""
            footerHint.Tooltip = footer.Text
        end
        function window:GetSidebarWidth()
            return width
        end
        function window:SetSidebarWidth(value)
            if state.deviceMode == "mobile" then
                return
            end
            local compact = self.SidebarCompacted
            local maximum = frame.Size.X.Offset - (config.MinContainerWidth or 275)
            local minimum = config.MinSidebarWidth or 112
            if compact then
                width = math.max(54, config.SidebarCompactWidth or 60)
            else
                width = math.clamp(value, minimum, math.max(minimum, maximum))
                full = width
            end
            sidebar.Size = UDim2.new(0, width, 1, 0)
            ui.divider.Position = UDim2.fromOffset(width, 12)
            ui.content.Position = UDim2.fromOffset(width + 1, 0)
            ui.content.Size = UDim2.new(1, -width - 1, 1, 0)
        end
        function window:IsSidebarCompacted()
            return self.SidebarCompacted == true
        end
        function window:SetCompact(value)
            if state.deviceMode == "mobile" then
                return
            end
            self.SidebarCompacted = value == true
            self:SetSidebarWidth(full)
            local compact = self.SidebarCompacted
            collapse.AnchorPoint = Vector2.new(compact and 0.5 or 0, 0)
            collapse.Position = compact and UDim2.new(0.5, 0, 0, 7) or UDim2.fromOffset(10, 7)
            if arrow then
                local angle = compact and 180 or 0
                if state.motion == false then
                    ctx.killTween(arrow, "Rotation")
                    arrow.Rotation = angle
                else
                    ctx.tween(arrow, 0.18, { Rotation = angle })
                end
            end
            for _, tab in ipairs(state.tabs) do
                tab.Compact = self.SidebarCompacted
                tab:SetTooltip(tab.Tooltip)
                tab._layoutTab(tab.Compact)
            end
            self:SetFooter(footer.Text)
        end
        do
            local handle = ctx.New("Frame", {
                Name = "ResizeSidebar",
                BackgroundTransparency = 1,
                Size = UDim2.new(0, 6, 1, 0),
                Active = true,
                Position = UDim2.new(1, -6, 0, 0),
                ZIndex = 20,
                Parent = sidebar,
            })
            handle.InputBegan:Connect(function(input)
                local origin, start = width, input.Position.X
                ctx.input.Begin(handle, input, function(moved)
                    local value = origin + (moved.Position.X - start) / (state.scale or 1)
                    if not config.DisableCompactingSnap then
                        local compact = value < (config.SidebarCollapseThreshold or 86)
                        if window:IsSidebarCompacted() ~= compact then
                            window:SetCompact(compact)
                        end
                    end
                    window:SetSidebarWidth(value)
                end)
            end)
        end
        function window:SetSnapping(enabled, distance, margin)
            self.Snapping = enabled == true
            state.snap = self.Snapping
                    and function(x, y, bounds)
                        local inset, threshold = margin or 8, distance or 12
                        local function snap(value, maximum)
                            if math.abs(value - inset) < threshold then
                                return inset
                            end
                            if math.abs(value - maximum + inset) < threshold then
                                return maximum - inset
                            end
                            return value
                        end
                        return snap(x, bounds.X - frame.Size.X.Offset), snap(y, bounds.Y - frame.Size.Y.Offset)
                    end
                or nil
        end
        function window:SetCornerRadius(value)
            local radius = UDim.new(0, math.clamp(value, 0, 32))
            for _, corner in ipairs(ui.corners) do
                corner.CornerRadius = radius
            end
        end
        function window:SetAlwaysOnTop(value)
            self.AlwaysOnTop = value == true
            self.Gui.DisplayOrder = value and 1000000 or ui.order
        end
        function window:SetAnimations(value, duration, offset, direction)
            state.animations = type(value) == "table" and value or {}
            state.motion = value ~= false
            state.tabTime = duration and math.max(0, duration) or nil
            state.swipe = offset and math.max(0, offset) or nil
            state.direction = type(direction) == "string" and direction:lower() or nil
        end
        function window:SetFont(value)
            local font = typeof(value) == "EnumItem" and Font.fromEnum(value) or value
            if typeof(font) ~= "Font" then
                return false
            end
            self.Font = font
            for _, child in ipairs(self.Gui:GetDescendants()) do
                ui.applyFont(child)
            end
            return true
        end
        function ui.applyFont(child)
            if window.Font and (child:IsA("TextLabel") or child:IsA("TextButton") or child:IsA("TextBox")) then
                child.FontFace = window.Font
            end
        end
        window.Gui.DescendantAdded:Connect(ui.applyFont)
        function window:SetBackgroundImage(value)
            return self:SetBackground({ Source = value })
        end
        local title, zone = ui.title, ui.title.Parent
        local holder = title
        if state.titleIcon then
            title.Size = UDim2.new(1, -8, 0, 18)
            holder = state.titleIcon:Attach(title, 18)
        end
        function window:RefreshTitleSize()
            if ui.resizeTitle then
                ui.resizeTitle()
            end
        end
        function window:ShowTabInfo(name, description)
            local text = tostring(name or "")
            if description and description ~= "" then
                text ..= "   |   " .. description
            end
            ui.title.Text = text
            self:RefreshTitleSize()
        end
        function window:HideTabInfo()
            ui.title.Text = self.Title
            self:RefreshTitleSize()
        end
        do
            local container = ctx.New("Frame", {
                Name = "Search",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -geo.WinBtn * 2 - 10, 0.5, 0),
                BorderSizePixel = 0,
                ZIndex = 3,
                Active = true,
                Parent = zone.Parent,
            })
            ctx.corner(container, 7)
            local outline = ctx.New("UIStroke", { Transparency = 0.86, Parent = container })
            local glyph = ctx.icon(container, "search", 14, theme.Text)
            if glyph then
                glyph.Position = UDim2.new(0, 9, 0.5, -7)
            end
            local left = glyph and 30 or 10
            local clip = ctx.New("Frame", {
                Name = "SearchClip",
                BackgroundTransparency = 1,
                ClipsDescendants = true,
                Position = UDim2.fromOffset(left, 0),
                Size = UDim2.new(1, -left - 9, 1, 0),
                ZIndex = 2,
                Parent = container,
            })
            local field = ctx.New("TextBox", {
                Name = "Query",
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Text = "",
                TextSize = 13,
                FontFace = ctx.F.Medium,
                TextXAlignment = Enum.TextXAlignment.Left,
                PlaceholderText = "Search",
                ClearTextOnFocus = false,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 2,
                Parent = clip,
            })
            local reset = ctx.New("TextButton", {
                Name = "Clear",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.fromScale(1, 0.5),
                Size = UDim2.fromOffset(26, 26),
                BackgroundTransparency = 1,
                AutoButtonColor = false,
                Text = "",
                Visible = false,
                ZIndex = 3,
                Parent = container,
            })
            local x = ctx.icon(reset, "x", 14, theme.Text)
            if x then
                x.Position = UDim2.fromOffset(6, 6)
            else
                reset.Text = "x"
            end
            local function palette()
                local ink = ctx.foreground(theme.Surface)
                local base = ink == Color3.new(1, 1, 1) and Color3.fromRGB(31, 31, 31) or Color3.fromRGB(238, 238, 238)
                container.BackgroundColor3 = base
                container.BackgroundTransparency = ctx.backgroundHost:GetAttribute("HasBackground") and 0.22 or 0
                outline.Color = ink
                field.TextColor3 = ink
                field.PlaceholderColor3 = base:Lerp(ink, 0.79)
                if glyph then
                    glyph.ImageColor3 = field.PlaceholderColor3
                end
                if x then
                    x.ImageColor3 = field.PlaceholderColor3
                else
                    reset.TextColor3 = ink
                end
            end
            theme:Watch(container, palette)
            ctx.backgroundHost:GetAttributeChangedSignal("HasBackground"):Connect(palette)
            palette()
            title.AutomaticSize = Enum.AutomaticSize.None
            title.TextTruncate = Enum.TextTruncate.AtEnd
            local function resize()
                if state.deviceMode == "mobile" then
                    return
                end
                local available = math.floor(zone.AbsoluteSize.X / (state.scale or 1))
                local width =
                    math.clamp(tonumber(config.SearchbarSize) or 180, 96, math.max(96, math.floor(available * 0.52)))
                container.Visible = available >= 165
                container.Size = UDim2.fromOffset(width, 26)
                holder.Size = UDim2.new(1, -(container.Visible and width + 22 or 8), 0, 18)
            end
            ui.resizeTitle = resize
            zone:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
            resize()
            field.Focused:Connect(function()
                field.TextTruncate = Enum.TextTruncate.None
                ctx.tween(outline, 0.12, { Transparency = 0.52 })
            end)
            field.FocusLost:Connect(function()
                field.TextTruncate = Enum.TextTruncate.AtEnd
                ctx.tween(outline, 0.12, { Transparency = 0.86 })
            end)
            reset.Activated:Connect(function()
                field.Text = ""
            end)
            field:GetPropertyChangedSignal("Text"):Connect(function()
                reset.Visible = field.Text ~= ""
                clip.Size = UDim2.new(1, -left - (reset.Visible and 28 or 9), 1, 0)
                if window.SearchText ~= field.Text then
                    window:Search(field.Text)
                end
            end)
            window.SearchContainer = container
            window.SearchBox = field
        end
        window:SetFooter(config.Footer)
        window:SetAnimations(config.Animations, config.TabTransitionTime, config.TabSwipeOffset, config.TabSwipeFrom)
        window:SetSnapping(config.Snapping, config.SnapDistance, config.SnapMargin)
        window.NotifySide = config.NotifySide
        if config.AlwaysOnTop then
            window:SetAlwaysOnTop(true)
        end
        if config.Font then
            window:SetFont(config.Font)
        end
        if config.CornerRadius then
            window:SetCornerRadius(config.CornerRadius)
        end
        if config.BackgroundImage then
            window:SetBackgroundImage(config.BackgroundImage)
        end
        if config.SidebarCompacted or config.Compact then
            window:SetCompact(true)
        end
        local key = config.ToggleKeybind
        if key == nil then
            key = config.ToggleKey
        end
        if key then
            local GuiService = game:GetService("GuiService")
            window.ToggleKey = typeof(key) == "EnumItem" and key.Name or key
            ctx.input.OnBegan(function(input, processed)
                if input.UserInputType ~= Enum.UserInputType.Keyboard or state.destroyed or state.listening then
                    return
                end
                local binding = window.ToggleKey
                if typeof(binding) == "EnumItem" then
                    binding = binding.Name
                end
                if type(binding) ~= "string" or binding:gsub("%s+", ""):lower() ~= input.KeyCode.Name:lower() then
                    return
                end
                if processed and input.KeyCode ~= Enum.KeyCode.RightShift and input.KeyCode ~= Enum.KeyCode.LeftShift then
                    return
                end
                if ctx.UserInputService:GetFocusedTextBox() or GuiService.MenuIsOpen then
                    return
                end
                window:Toggle()
            end)
        end
    end
end)()
components.NavigationTools = (function()
    return function(ctx, components)
        local state = ctx.state
        function ctx.decorateSection(section, options)
            local original = section.Frame.Parent
            local panel, dock, drag, widthConnection
            section.PoppedOut = false
            section.PopOutEnabled = options.PopOutEnabled ~= false and options.DisablePopOut ~= true
            section.PopOutButtonVisible = options.PopOutButton == true
            section.PopOutWidth, section.PopOutHeight =
                options.Width or options.PopOutWidth or "Auto", options.MaxPopOutHeight
            section.PopOutFixedHeight = options.Height ~= "Auto" and options.Height or nil
            section.PopOutMaxWidth = options.MaxPopOutWidth
            local function popOutWidth()
                if section.PopOutWidth == "Auto" then
                    return original.AbsoluteSize.X / math.max(0.01, state.scale or 1) + 24
                end
                return section.PopOutWidth or 300
            end
            function section:_refreshPopOutWidth()
                if panel then
                    panel:SetWidth(popOutWidth())
                end
            end
            local popButton = ctx.New("TextButton", {
                Name = "PopOutSection",
                Text = "",
                AutoButtonColor = false,
                BackgroundTransparency = 1,
                BackgroundColor3 = ctx.theme:Slot("Overlay"),
                BorderSizePixel = 0,
                ZIndex = section.Header.ZIndex + 1,
                Parent = section.Header,
            })
            ctx.corner(popButton, 4)
            local openIcon = ctx.icon(popButton, "external-link", 14, ctx.theme.TextMuted)
            local dockIcon = ctx.icon(popButton, "panel-top", 14, ctx.theme.TextMuted)
            local hasOpenIcon = openIcon and openIcon.Image ~= ""
            local hasDockIcon = dockIcon and dockIcon.Image ~= ""
            for _, glyph in pairs({ openIcon, dockIcon }) do
                glyph.AnchorPoint = Vector2.new(0.5, 0.5)
                glyph.Position = UDim2.fromScale(0.5, 0.5)
                glyph.ZIndex = popButton.ZIndex
                ctx.theme:Bind(glyph, "ImageColor3", "TextMuted")
            end
            local fallback
            if not hasOpenIcon or not hasDockIcon then
                fallback = ctx.New("TextLabel", {
                    BackgroundTransparency = 1,
                    Text = "↗",
                    TextSize = 15,
                    Size = UDim2.fromScale(1, 1),
                    TextColor3 = ctx.theme:Slot("TextMuted"),
                    ZIndex = popButton.ZIndex,
                    Parent = popButton,
                })
            end
            local tooltip = { Tooltip = "Pop out section" }
            if ctx.tipHover then
                ctx.tipHover(popButton, tooltip, { popButton })
            end
            section.PopOutButton = popButton
            local function refreshButton()
                if openIcon then
                    openIcon.Visible = not section.PoppedOut
                end
                if dockIcon then
                    dockIcon.Visible = section.PoppedOut
                end
                if fallback then
                    fallback.Visible = section.PoppedOut and not hasDockIcon or not section.PoppedOut and not hasOpenIcon
                    fallback.Text = section.PoppedOut and "↙" or "↗"
                end
                tooltip.Tooltip = section.PoppedOut and "Dock section" or "Pop out section"
                section:_layoutHeader(section.PoppedOut)
            end
            function section:SetPopOutButtonVisible(value)
                self.PopOutButtonVisible = value == true
                refreshButton()
            end
            popButton.InputBegan:Connect(function(input)
                if
                    input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch
                then
                    section._popOutPressedAt = os.clock()
                    section._popOutInput = input
                end
            end)
            popButton.InputEnded:Connect(function(input)
                if section._popOutInput ~= input then
                    return
                end
                task.delay(0.1, function()
                    if section._popOutInput == input then
                        section._popOutInput = nil
                    end
                end)
            end)
            popButton.Activated:Connect(function()
                section._popOutPressedAt = os.clock()
                section:TogglePoppedOut()
            end)
            popButton.MouseEnter:Connect(function()
                ctx.tween(popButton, 0.1, { BackgroundTransparency = 0.25 })
            end)
            popButton.MouseLeave:Connect(function()
                ctx.tween(popButton, 0.1, { BackgroundTransparency = 1 })
            end)
            function section:RefreshPopOutPlaceholder()
                if dock then
                    dock.Text = "Dock " .. self.Title.Text
                    dock.LayoutOrder = self.Frame.LayoutOrder
                    dock.Visible = not self.Hidden and self.Frame.Visible
                end
                if panel then
                    panel:SetVisible(not self.Hidden and self.Frame.Visible)
                end
            end
            function section:SetDescription(text)
                if not self.Description then
                    self.Description = self:Label("")
                    self.Description._row.LayoutOrder = -1000
                end
                self.Description:Set(text or "")
                self.Description:SetVisible(text ~= nil and text ~= "")
            end
            function section:SetPopOutWidth(width)
                assert(
                    width == nil or width == "Auto" or type(width) == "number" and width > 0 and width < math.huge,
                    "Pop-out width must be a positive number or Auto"
                )
                self.PopOutWidth = width or "Auto"
                self:_refreshPopOutWidth()
            end
            function section:SetWidth(width)
                self:SetPopOutWidth(width)
            end
            function section:SetHeight(height)
                assert(
                    height == nil or height == "Auto" or type(height) == "number" and height > 0 and height < math.huge,
                    "Pop-out height must be a positive number or Auto"
                )
                self.PopOutFixedHeight = height ~= "Auto" and height or nil
                if panel then
                    panel:SetHeight(self.PopOutFixedHeight)
                end
            end
            function section:SetMaxPopOutWidth(width)
                assert(
                    width == nil or type(width) == "number" and width > 0 and width < math.huge,
                    "Maximum pop-out width must be a positive number or nil"
                )
                self.PopOutMaxWidth = width
                if panel then
                    panel:SetMaxWidth(width)
                end
            end
            function section:SetMaxPopOutHeight(height)
                self.PopOutHeight = height
                if panel then
                    panel.MaxHeight = height
                    panel:Resize()
                end
            end
            function section:SetPoppedOut(value, position)
                value = value == true
                if self.PoppedOut == value or not ctx.panel or value and not self.PopOutEnabled then
                    return
                end
                ctx.closeAllPops()
                self:Resize(true)
                if self.BeforePopOut then
                    self.BeforePopOut(value)
                end
                self.PoppedOut = value
                self:_layoutHeader(value)
                if value then
                    original = self.Frame.Parent
                    panel = ctx.panel({
                        Width = popOutWidth(),
                        Height = self.PopOutFixedHeight,
                        MaxWidth = self.PopOutMaxWidth,
                        Position = position,
                    })
                    panel.MaxHeight = self.PopOutHeight
                    widthConnection = original:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                        if self.PopOutWidth == "Auto" then
                            self:_refreshPopOutWidth()
                        end
                    end)
                    self.Frame.Parent = panel.Rows
                    drag = ctx.owner:MakeDraggable(panel.Frame, self.Header, self)
                    dock = ctx.New("TextButton", {
                        Size = UDim2.new(1, 0, 0, 32),
                        Text = "Dock " .. self.Title.Text,
                        TextSize = 13,
                        BackgroundColor3 = ctx.theme.Overlay,
                        TextColor3 = ctx.theme.TextMuted,
                        BorderSizePixel = 0,
                        FontFace = ctx.F.Medium,
                        LayoutOrder = self.Frame.LayoutOrder,
                        Parent = original,
                    })
                    ctx.corner(dock, ctx.GEO.RowRadius)
                    dock.Activated:Connect(function()
                        self:SetPoppedOut(false)
                    end)
                elseif panel then
                    widthConnection:Disconnect()
                    widthConnection = nil
                    drag:Disconnect()
                    self._dragged = false
                    self.Frame.Parent = original
                    dock:Destroy()
                    panel:Destroy()
                    dock, panel = nil, nil
                end
                self.PopOutFloat, self.PopOutPlaceholder = panel and panel.Frame, dock
                refreshButton()
                self:Resize(false)
                self:RefreshPopOutPlaceholder()
                ctx.owner:Search(ctx.owner.SearchText or "")
                if self.AfterPopOut then
                    self.AfterPopOut(value)
                end
            end
            function section:TogglePoppedOut()
                self:SetPoppedOut(not self.PoppedOut)
            end
            refreshButton()
            section.Header.MouseButton2Click:Connect(function()
                section:TogglePoppedOut()
            end)
            section.Frame.Destroying:Once(function()
                if widthConnection then
                    widthConnection:Disconnect()
                end
                if dock then
                    dock:Destroy()
                end
                if panel and panel.Frame.Parent then
                    panel:Destroy()
                end
            end)
            if options.Description then
                section:SetDescription(options.Description)
            end
            if options.Collapsed then
                section:SetCollapsed(true, true)
            end
            if options.MaxHeight then
                section:SetMaxHeight(options.MaxHeight)
            end
            if options.Visible == false then
                section:SetVisible(false)
            end

            section.AddDependencyGroupbox = section.DependencyBox
            function section:Show()
                self:SetVisible(true)
            end
            function section:Hide()
                self:SetVisible(false)
            end
        end

        function ctx.decorateTab(tab)
            local tooltip = {}
            function tab:SetTooltip(text)
                self.Tooltip = text
                tooltip.Tooltip = text or (self.Compact and self.Name or nil)
            end
            if ctx.tipHover then
                ctx.tipHover(tab.Button, tooltip, { tab.Button })
            end
            function tab:UpdateTabInfo()
                local sub = self.SubTabs and self.SubTabs.ActiveTab
                if state.activeTab ~= self then
                    return
                end
                if sub then
                    ctx.owner:ShowTabInfo(self.Name .. " / " .. sub.Name, sub.Description or self.Description)
                elseif self.Description then
                    ctx.owner:ShowTabInfo(self.Name, self.Description)
                else
                    ctx.owner:HideTabInfo()
                end
            end
            function tab:SetOrder(value)
                self.Button.LayoutOrder = value
            end
            function tab:SetVisible(value)
                self.Button.Visible = value
                if not value and state.activeTab == self then
                    for _, other in ipairs(state.tabs) do
                        if other.Button.Visible then
                            other:Select()
                            return
                        end
                    end
                    self._scroller.Visible = false
                    state.activeTab, ctx.owner.ActiveTab = nil, nil
                    ctx.owner:HideTabInfo()
                elseif value and not state.activeTab then
                    self:Select()
                end
            end
            function tab:Hide()
                self:SetVisible(false)
            end
            function tab:Show()
                self:SetVisible(true)
                self:Select()
            end
            function tab:Destroy()
                if self.Destroyed then
                    return
                end
                self:Hide()
                self.Destroyed = true
                for _, section in ipairs(table.clone(state.sections)) do
                    if section._tab == self then
                        section:Destroy()
                    end
                end
                local index = table.find(state.tabs, self)
                if index then
                    table.remove(state.tabs, index)
                end
                self.Button:Destroy()
                self._scroller:Destroy()
            end
            function tab:AddGroupbox(value, side)
                local info = type(value) == "table" and value or { Name = value }
                side = side or info.Side
                if side then
                    self:SetColumns(2)
                    self._nextCol = (side == "Right" or side == 2) and 2 or 1
                end
                return self:Section(info)
            end
            local function groupInfo(value, icon, visible, collapsed, fixed)
                if type(value) == "table" then
                    return value
                end
                return { Name = value, Icon = icon, Visible = visible, Collapsed = collapsed, DisableCollapsing = fixed }
            end
            function tab:AddLeftGroupbox(...)
                return self:AddGroupbox(groupInfo(...), 1)
            end
            function tab:AddRightGroupbox(...)
                return self:AddGroupbox(groupInfo(...), 2)
            end
            function tab:AddTabbox(info, side)
                local group = self:AddGroupbox(info or {}, side)
                local tabs = group:Tabbox()
                tabs.Group, tabs.MaxHeight = group, group.MaxHeight
                if group.Title.Text == "" then
                    group.Header.Visible = false
                end
                function tabs:SetPoppedOut(value)
                    group:SetPoppedOut(value)
                end
                function tabs:SetMaxHeight(value)
                    self.MaxHeight = value
                    group:SetMaxHeight(self.ActiveTab and self.ActiveTab.MaxHeight or value)
                end
                return tabs
            end
            function tab:AddLeftTabbox(info)
                return self:AddTabbox(info, 1)
            end
            function tab:AddRightTabbox(info)
                return self:AddTabbox(info, 2)
            end
            function tab:AddSubTab(name, icon)
                if not self.SubTabs then
                    self.SubTabs = self:AddTabbox()
                    self.SubTabs.OnSelect = function()
                        self:UpdateTabInfo()
                    end
                end
                local sub = self.SubTabs:AddTab(name, icon)
                ctx.decorateSubTab(sub, self)
                return sub
            end
            function tab:UpdateWarningBox(value)
                local info = type(value) == "table" and value or { Text = value }
                if not self.Warning then
                    self.Warning = self:Section(info.Title or "Notice")
                    self.Warning:SetOrder(-100)
                    self.Warning.Label = self.Warning:Label({ Text = "", Risky = info.Risky ~= false })
                end
                self.Warning.Label:Set(info.Text or info.Description or "")
                self.Warning:SetVisible(value ~= nil and value ~= false and info.Visible ~= false)
                return self.Warning
            end
            function tab:AddProviders(options)
                local cfg = table.clone(options)
                cfg.LinksOnly = true
                return components.KeyBox(ctx, components, self, cfg)
            end
            function tab:AddKeyBox(value)
                return components.KeyBox(ctx, components, self, value)
            end
        end
    end
end)()
components.Cursor = (function()
    return function(window, ctx, config)
        local UserInputService, RunService = ctx.UserInputService, game:GetService("RunService")
        local cursor = { Enabled = false, Size = 18, Color = ctx.theme.Text }
        window.Cursor = cursor
        local cross, image, saved, connection
        local function restore()
            if not saved then
                return
            end
            if saved.icon ~= nil then
                UserInputService.MouseIconEnabled = saved.icon
            end
            if saved.behavior then
                UserInputService.MouseBehavior = saved.behavior
            end
            saved = nil
            if cross then
                cross.Visible = false
            end
        end
        local function build()
            cross = ctx.New("Frame", {
                Size = UDim2.fromOffset(cursor.Size, cursor.Size),
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundTransparency = 1,
                Visible = false,
                ZIndex = 200,
                Parent = window.Gui,
            })
            for i = 1, 2 do
                ctx.New("Frame", {
                    Position = UDim2.fromScale(0.5, 0.5),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BorderSizePixel = 0,
                    BackgroundColor3 = cursor.Color,
                    Parent = cross,
                    Size = i == 1 and UDim2.new(1, 0, 0, 2) or UDim2.new(0, 2, 1, 0),
                })
            end
        end
        local function update()
            if
                not window:IsVisible()
                or not window.Gui.Enabled
                or ctx.state.deviceMode == "mobile"
                or not UserInputService.MouseEnabled
            then
                restore()
                return
            end
            saved = saved or {}
            if config.UnlockMouseWhileOpen then
                saved.behavior = saved.behavior or UserInputService.MouseBehavior
                UserInputService.MouseBehavior = Enum.MouseBehavior.Default
            end
            if cursor.Enabled then
                if saved.icon == nil then
                    saved.icon = UserInputService.MouseIconEnabled
                end
                UserInputService.MouseIconEnabled = false
                local mouse = UserInputService:GetMouseLocation()
                cross.Position = UDim2.fromOffset(mouse.X, mouse.Y)
                cross.Visible = true
            end
        end
        function cursor:SetEnabled(value)
            self.Enabled = value == true
            restore()
            if self.Enabled and not cross then
                build()
            end
            if connection then
                connection:Disconnect()
                connection = nil
            end
            if self.Enabled or config.UnlockMouseWhileOpen then
                connection = RunService.RenderStepped:Connect(update)
            end
        end
        function cursor:ChangeIcon(icon)
            if not cross then
                build()
            end
            if image then
                image:Destroy()
            end
            image = icon and ctx.icon(cross, icon, self.Size, self.Color)
            for _, child in ipairs(cross:GetChildren()) do
                child.Visible = not image or child == image
            end
        end
        function cursor:ChangeIconColor(value)
            self.Color = value
            if not cross then
                return
            end
            for _, child in ipairs(cross:GetChildren()) do
                if child == image then
                    child.ImageColor3 = value
                else
                    child.BackgroundColor3 = value
                end
            end
        end
        function cursor:ChangeIconSize(size)
            if typeof(size) == "UDim2" then
                size = math.max(size.X.Offset, size.Y.Offset)
            end
            self.Size = math.clamp(size, 4, 128)
            if cross then
                cross.Size = UDim2.fromOffset(self.Size, self.Size)
            end
            if image then
                image.Size = cross.Size
            end
        end
        cursor.ChangeCrossColor = cursor.ChangeIconColor
        function cursor:ResetIcon()
            self:ChangeIcon(nil)
        end
        function cursor:ResetCross()
            self:ChangeIconColor(ctx.theme.Text)
            self:ChangeIconSize(18)
        end
        function cursor:ResetCursor()
            self:ResetCross()
            self:ResetIcon()
        end
        window:AddCleanup(function()
            if connection then
                connection:Disconnect()
            end
            restore()
        end)
        cursor:SetEnabled(config.ShowCustomCursor)
    end
end)()
components.LibraryTools = (function()
    return function(lib, core, icons)
        local function active()
            return assert(lib._windows[#lib._windows], "Create a window first")
        end
        local function alias(method)
            return function(_, ...)
                local owner = active()
                return owner[method](owner, ...)
            end
        end
        for _, name in ipairs({
            "SetDPIScale",
            "SetFont",
            "SetBackgroundImage",
            "SetWatermark",
            "SetWatermarkVisibility",
            "CreateLoading",
            "Toggle",
            "MakeDraggable",
            "MakeResizable",
            "UpdateDependencyBoxes",
            "UpdateNotificationPositions",
            "SetNotifySide",
            "SetCornerRadius",
            "SetAlwaysOnTop",
            "SetAnimations",
            "SetCompact",
            "SetSidebarWidth",
        }) do
            lib[name] = alias(name)
        end
        for _, name in ipairs({
            "DraggableMenu",
            "DraggableButton",
            "DraggableLabel",
            "DraggableImageButton",
            "ContextMenu",
            "Tooltip",
        }) do
            lib["Add" .. name] = alias(name)
        end
        for _, name in ipairs({
            "ChangeCrossColor",
            "ResetCross",
            "ChangeIcon",
            "ChangeIconColor",
            "ChangeIconSize",
            "ResetIcon",
            "ResetCursor",
        }) do
            local method = name == "ResetCursor" and name
                or name:gsub("^Change", "ChangeCursor"):gsub("^Reset", "ResetCursor")
            lib[method] = function(_, ...)
                local cursor = active().Cursor
                return cursor[name](cursor, ...)
            end
        end
        function lib:AddTooltip(text, disabled, host)
            if typeof(text) == "Instance" then
                return active():Tooltip(text, disabled)
            end
            local item = active():Tooltip(host, text)
            item.DisabledTooltip = disabled
            return item
        end
        function lib:UpdateAddons(parent)
            if parent.UpdateAddons then
                parent:UpdateAddons()
            end
        end
        function lib:MakeBoxPopOut(box, options)
            options = options or {}
            box = box.Group or box
            if options.Enabled == false and box.PoppedOut then
                box:SetPoppedOut(false)
            end
            box.PopOutEnabled = options.Enabled ~= false
            box.BeforePopOut, box.AfterPopOut = options.Before, options.After
            if options.PopOutWidth then
                box:SetPopOutWidth(options.PopOutWidth)
            end
            if options.MaxPopOutHeight then
                box:SetMaxPopOutHeight(options.MaxPopOutHeight)
            end
            return box
        end
        function lib:UpdateSearch(text)
            local window = active()
            window:Search(text or window.SearchText or "")
        end
        function lib:Validate(values, defaults)
            local target = type(values) == "table" and values or {}
            for key, value in pairs(defaults) do
                if type(key) ~= "string" then
                    continue
                end
                if type(value) == "table" then
                    target[key] = self:Validate(target[key], value)
                elseif target[key] == nil then
                    target[key] = value
                end
            end
            return target
        end
        function lib:GiveSignal(signal)
            self:OnUnload(function()
                signal:Disconnect()
            end)
            return signal
        end
        function lib:OnUnload(fn)
            self._cleanup = self._cleanup or {}
            table.insert(self._cleanup, fn)
        end
        function lib:SafeCallback(fn, ...)
            local ok, result = pcall(fn, ...)
            if not ok then
                if self.NotifyOnError then
                    self:Notify({ Title = "Error", Description = tostring(result), Type = "error" })
                else
                    warn(result)
                end
            end
            return ok, result
        end
        function lib:DropdownDivider(title)
            return { DropdownDivider = true, Title = title or "" }
        end
        function lib:GetIcon(name, size)
            return icons.GetAsset(name, size)
        end
        function lib:CreateIcon(parent, name, size, color)
            return icons.Create(parent, name, size, color)
        end
        function lib:SetIconModule(provider)
            icons.SetProvider(provider)
        end
        function lib:ApplyIcon(image, name, rotation)
            local asset = icons.GetAsset(name, image.AbsoluteSize.X)
            if not asset then
                return false
            end
            image.Image = asset.Url
            image.ImageRectOffset = asset.ImageRectOffset or Vector2.zero
            image.ImageRectSize = asset.ImageRectSize or Vector2.zero
            image.Rotation = rotation or 0
            return true
        end
        lib.ApplyLucideIcon = lib.ApplyIcon
        lib.GetCustomIcon = lib.GetIcon
        local registry = setmetatable({}, { __mode = "k" })
        function lib:RemoveFromRegistry(instance)
            local record = registry[instance]
            if not record then
                return
            end
            registry[instance] = nil
            for _, stop in ipairs(record.release) do
                stop()
            end
        end
        function lib:UpdateColorsUsingRegistry()
            for instance, record in pairs(registry) do
                for property, slot in pairs(record.slots) do
                    instance[property] = record.theme[slot]
                end
            end
        end
        function lib:AddToRegistry(instance, properties)
            self:RemoveFromRegistry(instance)
            local theme = active().Theme
            local release = {}
            for key, slot in pairs(properties) do
                table.insert(release, theme:Bind(instance, key, slot))
            end
            local record = { slots = properties, release = release, theme = theme }
            registry[instance] = record
            local function remove()
                if registry[instance] == record then
                    self:RemoveFromRegistry(instance)
                end
            end
            local hook = instance.Destroying:Once(remove)
            table.insert(release, function()
                hook:Disconnect()
            end)
            return remove
        end
        function lib:IsInsideFrame(frame, point)
            local offset = point - frame.AbsolutePosition
            return offset.X >= 0 and offset.Y >= 0 and offset.X <= frame.AbsoluteSize.X and offset.Y <= frame.AbsoluteSize.Y
        end
        function lib:MouseIsOverFrame(frame)
            return self:IsInsideFrame(frame, core.UserInputService:GetMouseLocation())
        end
        function lib:GetTextBounds(text, size, font)
            return core.measureText(text, size, font)
        end
        function lib:GetBetterColor(color, amount)
            local step = (amount or 5) * (self.IsLightTheme and -4 or 2) / 255
            local function shift(c)
                return math.clamp(c + step, 0, 1)
            end
            return Color3.new(shift(color.R), shift(color.G), shift(color.B))
        end
        function lib:GetLighterColor(color, amount)
            return color:Lerp(Color3.new(1, 1, 1), amount or 0.1)
        end
        function lib:GetDarkerColor(color, amount)
            return color:Lerp(Color3.new(), amount or 0.1)
        end
        function lib:GetKeyString(key)
            return core.keyDisplayName(key.Name)
        end
        function lib:MakeLine(frame, info)
            info = info or {}
            return core.New("Frame", {
                BackgroundColor3 = active().Theme:Slot("LineStrong"),
                BorderSizePixel = 0,
                AnchorPoint = info.AnchorPoint or Vector2.zero,
                Position = info.Position or UDim2.new(),
                LayoutOrder = info.LayoutOrder or 0,
                Size = info.Size or UDim2.new(1, 0, 0, 1),
                ZIndex = info.ZIndex or frame.ZIndex,
                Parent = frame,
            })
        end
        function lib:AddBlank(frame, size)
            return core.New("Frame", { BackgroundTransparency = 1, Size = size or UDim2.new(), Parent = frame })
        end
        function lib:MakeCover(holder, place)
            local horizontal = place == "Left" or place == "Right"
            local anchor = Vector2.new(place == "Right" and 1 or 0, place == "Bottom" and 1 or 0)
            return core.New("Frame", {
                AnchorPoint = anchor,
                Position = UDim2.fromScale(anchor.X, anchor.Y),
                Size = UDim2.fromScale(horizontal and 0.5 or 1, horizontal and 1 or 0.5),
                BackgroundColor3 = holder.BackgroundColor3,
                BorderSizePixel = 0,
                Parent = holder,
            })
        end
        function lib:AddOutline(frame, color, width)
            return core.New("UIStroke", { Color = color or active().Theme.Line, Thickness = width or 1, Parent = frame })
        end
    end
end)()
components.Media = (function()
    local mediaModule = { Photos = {} }

    function mediaModule.Runtime(name)
        if type(getgenv) == "function" then
            local ok, env = pcall(getgenv)
            if ok and type(env) == "table" and type(env[name]) == "function" then
                return env[name]
            end
        end
        local env = getfenv()
        if type(env[name]) == "function" then
            return env[name]
        end
        if type(_G[name]) == "function" then
            return _G[name]
        end
        return nil
    end

    local unsupportedBrands = { avif = true, avis = true, heic = true, heix = true, mif1 = true }
    local tgaTypes = { [2] = true, [3] = true, [10] = true, [11] = true }
    local imageSignatures = {
        ["\26\69\223\163"] = "webm",
        ["\0\0\1\0"] = "ico",
        qoif = "qoi",
    }

    function mediaModule.Format(data, path)
        if data:sub(1, 8) == "\137PNG\r\n\26\n" then
            return "png"
        end
        if data:sub(1, 6) == "GIF87a" or data:sub(1, 6) == "GIF89a" then
            return "gif"
        end
        if data:byte(1) == 255 and data:byte(2) == 216 then
            return "jpg"
        end
        if data:sub(1, 2) == "BM" then
            return "bmp"
        end
        if data:sub(1, 4) == "RIFF" and data:sub(9, 12) == "WEBP" then
            return "webp"
        end
        local signature = imageSignatures[data:sub(1, 4)]
        if signature then
            return signature
        end
        if data:sub(5, 8) == "ftyp" then
            local brand = data:sub(9, 12)
            if unsupportedBrands[brand] then
                return nil
            end
            return "mp4"
        end
        if type(path) == "string" and path:lower():match("%.tga$") then
            if tgaTypes[data:byte(3)] then
                return "tga"
            end
        end
        return nil
    end

    local extensions = {
        png = true,
        jpg = true,
        jpeg = true,
        gif = true,
        webp = true,
        bmp = true,
        tga = true,
        ico = true,
        qoi = true,
        mp4 = true,
        webm = true,
    }

    function mediaModule.Source(value: unknown)
        if type(value) == "number" then
            if value < 1 or value % 1 ~= 0 or value == math.huge then
                return nil, "Invalid asset ID"
            end
            return { Uri = "rbxassetid://" .. string.format("%.0f", value) }
        end
        if typeof(value) == "buffer" then
            value = buffer.tostring(value)
        end
        if type(value) ~= "string" then
            return nil, "Choose an image"
        end
        if #value > 6 * 1024 * 1024 then
            return nil, "Image exceeds 6 MiB"
        end
        if #value < 64 and mediaModule.Photos[value] then
            return { Photo = value }
        end
        local format = mediaModule.Format(value)
        if
            format
            and format ~= "mp4"
            and format ~= "webm"
            and (format ~= "bmp" and format ~= "gif" and format ~= "qoi" or value:find("\0", 1, true))
        then
            return { Bytes = value, Format = format }
        end
        if #value > 2048 then
            return nil, "Unsupported image data"
        end
        local source = value:match("^%s*(.-)%s*$")
        if source == "" then
            return nil, "No media selected"
        end
        local lower = source:lower()
        local id = lower:match("^rbxassetid://(%d+)$") or lower:match("^(%d+)$")
        if id and id:find("[1-9]") then
            return { Uri = "rbxassetid://" .. id }
        end
        if lower:match("^rbxasset://[^/]") or lower:match("^rbxthumb://.+") then
            return { Uri = source }
        end
        local extension = lower:match("%.([%a%d]+)$")
        if
            extensions[extension]
            and not source:find("%c")
            and not lower:find("://", 1, true)
            and not lower:match("^[/\\][/\\]")
            and (not lower:find(":", 1, true) or lower:match("^%a:[/\\]"))
        then
            return { Path = source }
        end
        return nil, "Choose a photo or a local media file"
    end

    function mediaModule.Visible(instance)
        while instance do
            if instance:IsA("GuiObject") and not instance.Visible then
                return false
            end
            if instance:IsA("LayerCollector") and not instance.Enabled then
                return false
            end
            instance = instance.Parent
        end
        return true
    end

    function mediaModule.SpriteRect(frame, contentSize)
        local offset, size = frame.RectOffset or Vector2.zero, frame.RectSize or Vector2.zero
        local sheet = frame.SheetSize
        if not sheet or sheet.X <= 0 or sheet.Y <= 0 then
            return offset, size
        end
        local fallback = math.min(1, 1024 / math.max(sheet.X, sheet.Y))
        local sx = contentSize and contentSize.X > 0 and contentSize.X / sheet.X or fallback
        local sy = contentSize and contentSize.Y > 0 and contentSize.Y / sheet.Y or fallback
        return Vector2.new(offset.X * sx, offset.Y * sy), Vector2.new(size.X * sx, size.Y * sy)
    end

    function mediaModule.Preload(uri, active, timeout)
        local done, success = false, false
        task.spawn(function()
            local ok = pcall(function()
                local ContentProvider = game:GetService("ContentProvider")
                ContentProvider:PreloadAsync({ uri }, function(_, status)
                    success = status == Enum.AssetFetchStatus.Success
                end)
            end)
            success = ok and success
            done = true
        end)
        local deadline = os.clock() + (timeout or 8)
        repeat
            if active and not active() then
                return false, "Cancelled"
            end
            if done then
                if success then
                    return true, nil
                end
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
        return string.char(
            bit32.extract(value, 24, 8),
            bit32.extract(value, 16, 8),
            bit32.extract(value, 8, 8),
            bit32.band(value, 255)
        )
    end

    local function checksum(body: string)
        local crc = 0xFFFFFFFF
        for i = 1, #body do
            crc = bit32.bxor(bit32.rshift(crc, 8), crcTable[bit32.band(bit32.bxor(crc, body:byte(i)), 255)])
            if i % 65536 == 0 then
                task.wait()
            end
        end
        return bit32.bnot(crc)
    end

    local function chunk(kind, data)
        local body = kind .. data
        return be32(#data) .. body .. be32(checksum(body))
    end

    function mediaModule.PNG(width, height, frame)
        local rows = {}
        for y = 0, height - 1 do
            local row = { "\0" }
            for x = 1, width do
                local i = y * width + x
                local pixel = frame.Pixels[i]
                local color = pixel or Color3.new(0, 0, 0)
                local alpha = pixel and (frame.Alphas and frame.Alphas[i] or 1) or 0
                row[#row + 1] = string.char(
                    math.clamp(math.floor(color.R * 255 + 0.5), 0, 255),
                    math.clamp(math.floor(color.G * 255 + 0.5), 0, 255),
                    math.clamp(math.floor(color.B * 255 + 0.5), 0, 255),
                    math.clamp(math.floor(alpha * 255 + 0.5), 0, 255)
                )
            end
            rows[#rows + 1] = table.concat(row)
        end
        local raw = table.concat(rows)
        local blocks = { "\120\1" }
        for p = 1, #raw, 65535 do
            local size = math.min(65535, #raw - p + 1)
            local inverse = 65535 - size
            blocks[#blocks + 1] = string.char(
                p + size > #raw and 1 or 0,
                size % 256,
                math.floor(size / 256),
                inverse % 256,
                math.floor(inverse / 256)
            ) .. raw:sub(p, p + size - 1)
        end
        local a, b = 1, 0
        for i = 1, #raw do
            a = (a + raw:byte(i)) % 65521
            b = (b + a) % 65521
        end
        blocks[#blocks + 1] = be32(b * 65536 + a)
        return "\137PNG\r\n\26\n"
            .. chunk("IHDR", be32(width) .. be32(height) .. "\8\6\0\0\0")
            .. chunk("IDAT", table.concat(blocks))
            .. chunk("IEND", "")
    end

    local sequence = 0
    local session = tostring(os.time()) .. tostring({}):gsub("[^%w]", "")
    local function publish(data: string, extension, key)
        local write = mediaModule.Runtime("writefile")
        local asset = mediaModule.Runtime("getcustomasset") or mediaModule.Runtime("getsynasset")
        if not write or not asset then
            return nil, "Image import requires writefile and getcustomasset"
        end
        local folder = "reborn-media-cache"
        local make, exists = mediaModule.Runtime("makefolder"), mediaModule.Runtime("isfolder")
        local prefix = folder .. "-"
        if make and exists then
            local ok, found = pcall(exists, folder)
            if ok and (found or pcall(make, folder)) then
                prefix = folder .. "/"
            end
        end
        local name = prefix .. (key or string.format("%08x", checksum(data))) .. "-" .. tostring(#data) .. "." .. extension
        local read = mediaModule.Runtime("readfile")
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
            if not matched then
                write(name, data)
            end
            return asset(name)
        end)
        if ok and type(uri) == "string" and uri ~= "" then
            return uri
        end
        return nil, "The runtime could not import this image"
    end

    function mediaModule.ImportPNG(bytes)
        return publish(bytes, "png")
    end

    function mediaModule.ValidateVideo(manifest, bytes, crc)
        if type(manifest) ~= "table" or (manifest.Version ~= 1 and manifest.Version ~= 2) then
            return nil, "Invalid video import version"
        end
        if manifest.SourceBytes ~= bytes or manifest.SourceCRC ~= crc then
            return nil, "Video changed; import it again"
        end
        local function integer(value, low, high)
            return type(value) == "number" and value == value and value % 1 == 0 and value >= low and value <= high
        end
        if
            not integer(manifest.Width, 2, 1024)
            or not integer(manifest.Height, 2, 1024)
            or not integer(manifest.FPS, 1, 60)
            or not integer(manifest.FrameCount, 1, 1800)
        then
            return nil, "Invalid video frame dimensions or timing"
        end
        if
            type(manifest.Folder) ~= "string"
            or #manifest.Folder > 100
            or not manifest.Folder:match("^reborn%-video%-[%w%-]+$")
        then
            return nil, "Invalid video cache folder"
        end
        if type(manifest.Atlases) ~= "table" or #manifest.Atlases < 1 or #manifest.Atlases > 128 then
            return nil, "Invalid video atlas count"
        end
        local count, pixels = 0, 0
        local padding = manifest.Version == 2 and manifest.Padding or 0
        if not integer(padding, 0, 4) then
            return nil, "Invalid video frame padding"
        end
        local cellWidth, cellHeight = manifest.Width + 2 * padding, manifest.Height + 2 * padding
        local limit = manifest.Version == 2 and 1024 or 2048
        for _, atlas in ipairs(manifest.Atlases) do
            if
                type(atlas) ~= "table"
                or type(atlas.File) ~= "string"
                or not atlas.File:match("^%d%d%d%d%.png$")
                or type(atlas.CRC) ~= "string"
                or #atlas.CRC ~= 8
                or not atlas.CRC:match("^%x+$")
                or not integer(atlas.Bytes, 24, 20 * 1024 * 1024)
                or not integer(atlas.Columns, 1, 1024)
                or not integer(atlas.Rows, 1, 1024)
                or not integer(atlas.Frames, 1, 1800)
                or atlas.Frames > atlas.Columns * atlas.Rows
                or atlas.Columns * cellWidth > limit
                or atlas.Rows * cellHeight > limit
            then
                return nil, "Invalid video atlas geometry"
            end
            count = count + atlas.Frames
            pixels = pixels + atlas.Columns * cellWidth * atlas.Rows * cellHeight
        end
        if count ~= manifest.FrameCount or pixels > 64 * 1024 * 1024 then
            return nil, "Video atlas exceeds its frame or texture budget"
        end
        return manifest
    end

    local function iconPNG(data: string)
        if #data < 6 then
            return nil, "Invalid icon directory"
        end
        local count = data:byte(5) + data:byte(6) * 256
        if count < 1 or count > 256 or #data < 6 + count * 16 then
            return nil, "Invalid icon directory"
        end

        local directory = buffer.fromstring(data:sub(1, 6 + count * 16))
        local best, area = nil, 0
        for i = 0, count - 1 do
            local p = 6 + i * 16
            local size = buffer.readu32(directory, p + 8)
            local offset = buffer.readu32(directory, p + 12)
            if size < 8 or offset + size > #data then
                continue
            end
            if data:sub(offset + 1, offset + 8) ~= "\137PNG\r\n\26\n" then
                continue
            end

            local w, h = data:byte(p + 1, p + 2)
            local pixels = (w == 0 and 256 or w) * (h == 0 and 256 or h)
            if pixels > area then
                best, area = data:sub(offset + 1, offset + size), pixels
            end
        end
        if not best then
            return nil, "This icon needs a PNG-encoded image entry"
        end
        return best
    end

    local function publishFrames(decoded, active)
        local frames = {}
        for _, frame in ipairs(decoded.Frames) do
            if active and not active() then
                return nil, "Cancelled"
            end
            local uri, reason = publish(mediaModule.PNG(decoded.Width, decoded.Height, frame), "png")
            if not uri then
                return nil, reason
            end
            frames[#frames + 1] = { Uri = uri, Delay = math.max(0.02, tonumber(frame.Delay) or 0.1) }
            task.wait()
        end
        if #frames == 0 then
            return nil, "Image has no frames"
        end
        for _, frame in ipairs(frames) do
            local loaded, reason = mediaModule.Preload(frame.Uri, active)
            if not loaded then
                return nil, reason
            end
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
                local loaded = mediaModule.Preload(uri, active)
                if active and not active() then
                    return nil, "Cancelled"
                end
                if loaded then
                    return { Kind = "image", Uri = uri, Loaded = true }
                end
            end
        end
        if not decoder then
            return nil, "This format is not supported by the runtime"
        end
        local decoded, why = decoder(data, { Resolution = options.Resolution })
        if not decoded then
            return nil, why or "Media could not be decoded"
        end
        return publishFrames(decoded, active)
    end

    local function importedVideo(path, data: string, active)
        local read = mediaModule.Runtime("readfile")
        local parent = path:match("^(.*[/\\])") or ""
        local crc = string.format("%08x", checksum(data))
        local HttpService = game:GetService("HttpService")
        local deadline = os.clock() + 45
        local manifest, failure
        repeat
            if active and not active() then
                return nil, "Cancelled"
            end
            local ok, json = pcall(read, path .. ".reborn.json")
            failure = "Import this local video with tools/import-videos.mjs, then select it again"
            if ok and type(json) == "string" and #json <= 65536 then
                local parsed, value = pcall(HttpService.JSONDecode, HttpService, json)
                if parsed then
                    manifest, failure = mediaModule.ValidateVideo(value, #data, crc)
                end
            end
            if manifest then
                break
            end
            local watching, status = pcall(function()
                return HttpService:JSONDecode(read(parent .. ".reborn-video-importer.json"))
            end)
            if
                not watching
                or type(status) ~= "table"
                or status.Version ~= 1
                or type(status.Updated) ~= "number"
                or math.abs(os.time() - status.Updated) > 15
                or os.clock() >= deadline
            then
                return nil, failure
            end
            task.wait(0.2)
        until false
        local frames, size = {}, Vector2.new(manifest.Width, manifest.Height)
        local padding = manifest.Version == 2 and manifest.Padding or 0
        local cellWidth, cellHeight = manifest.Width + 2 * padding, manifest.Height + 2 * padding
        for _, atlas in ipairs(manifest.Atlases) do
            local found, image = pcall(read, parent .. manifest.Folder .. "/" .. atlas.File)
            if not found or type(image) ~= "string" or #image ~= atlas.Bytes or image:sub(1, 8) ~= "\137PNG\r\n\26\n" then
                return nil, "Video atlas is missing or invalid; import the video again"
            end
            local header = buffer.fromstring(image:sub(17, 24))
            local function big(offset)
                return buffer.readu8(header, offset) * 16777216
                    + buffer.readu8(header, offset + 1) * 65536
                    + buffer.readu8(header, offset + 2) * 256
                    + buffer.readu8(header, offset + 3)
            end
            if big(0) ~= atlas.Columns * cellWidth or big(4) ~= atlas.Rows * cellHeight then
                return nil, "Video atlas dimensions do not match its manifest"
            end
            local uri, why = publish(image, "png", atlas.CRC:lower())
            if not uri then
                return nil, why
            end
            local loaded, reason = mediaModule.Preload(uri, active)
            if not loaded then
                return nil, reason
            end
            for i = 0, atlas.Frames - 1 do
                frames[#frames + 1] = {
                    Uri = uri,
                    RectSize = size,
                    RectOffset = Vector2.new(
                        i % atlas.Columns * cellWidth + padding,
                        math.floor(i / atlas.Columns) * cellHeight + padding
                    ),
                    SheetSize = Vector2.new(atlas.Columns * cellWidth, atlas.Rows * cellHeight),
                    Delay = 1 / manifest.FPS,
                }
            end
            if active and not active() then
                return nil, "Cancelled"
            end
        end
        return {
            Kind = "image",
            Uri = frames[1].Uri,
            Frames = frames,
            Loaded = true,
            ImportedVideo = true,
            RectSize = frames[1].RectSize,
            RectOffset = frames[1].RectOffset,
            Duration = #frames / manifest.FPS,
            FPS = manifest.FPS,
        }
    end

    local loadedPhotos = {}
    function mediaModule.Animate(media, host, active, display)
        local frames = media.Frames
        if not frames or #frames < 2 then
            return
        end
        local index, elapsed, last = 1, 0, nil
        while active() do
            if not mediaModule.Visible(host) then
                last = nil
                task.wait(0.1)
                continue
            end
            task.wait(0.025)
            if not active() then
                break
            end
            local now = os.clock()
            if last then
                elapsed += now - last
            end
            last = now
            local previous = index
            for _ = 1, #frames do
                if elapsed < frames[index].Delay then
                    break
                end
                elapsed -= frames[index].Delay
                index = index % #frames + 1
            end
            if previous ~= index then
                display(frames[index].Uri)
            end
        end
    end

    function mediaModule.Load(value, options, active)
        options = options or {}
        local source, failure = mediaModule.Source(value)
        if not source then
            return nil, failure
        end
        if active and not active() then
            return nil, "Cancelled"
        end
        local video = tostring(options.MediaType):lower() == "video"
        if source.Uri then
            return { Kind = video and "video" or "image", Uri = source.Uri }
        end
        if source.Path then
            local read = mediaModule.Runtime("readfile")
            if not read then
                return nil, "File access unavailable"
            end
            local ok, data = pcall(read, source.Path)
            if not ok or type(data) ~= "string" then
                return nil, "Could not read the file"
            end
            if active and not active() then
                return nil, "Cancelled"
            end
            local format = mediaModule.Format(data, source.Path)
            if not format then
                return nil, "Unsupported media format"
            end
            if format == "mp4" or format == "webm" then
                if not video and not options.AllowVideo then
                    return nil, "Expected an image"
                end
                if #data > 64 * 1024 * 1024 then
                    return nil, "Video exceeds 64 MiB"
                end
                if options.AllowVideo and not video then
                    return importedVideo(source.Path, data, active)
                end
                local import = mediaModule.Runtime("getcustomasset") or mediaModule.Runtime("getsynasset")
                if not import then
                    return nil, "Video import unavailable"
                end
                local imported, uri = pcall(import, source.Path)
                if not imported or type(uri) ~= "string" or uri == "" then
                    return nil, "Could not import video"
                end
                return { Kind = "video", Uri = uri }
            end
            if #data > 6 * 1024 * 1024 then
                return nil, "Image exceeds 6 MiB"
            end
            source.Bytes, source.Format = data, format
        end
        if video then
            return nil, "Expected a video"
        end
        if source.Photo then
            if loadedPhotos[source.Photo] then
                return loadedPhotos[source.Photo]
            end
            local bytes = game:GetService("EncodingService")
                :Base64Decode(buffer.fromstring(mediaModule.Photos[source.Photo]))
            source.Bytes, source.Format = buffer.tostring(bytes), "jpg"
        end
        if source.Format == "ico" then
            local png, why = iconPNG(source.Bytes)
            if not png then
                return nil, why
            end
            source.Bytes, source.Format = png, "png"
        end
        local image, why = loadImage(source.Bytes, source.Format, options, active)
        if image and source.Photo then
            loadedPhotos[source.Photo] = image
        end
        return image, why
    end

    return mediaModule
end)()
components.Photos = (function()
    return {
        ["Yosemite"] = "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",
        ["Grand Teton"] = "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",
    }
end)()
components.GifDecoder = (function()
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
end)()
components.ImageDecoder = (function()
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
end)()
components.Background = (function()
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
end)()
components.BackgroundSampler = (function()
    local sampler = {}
    local gridSize = 32
    local hueBuckets = 18

    local function pixelsFromImage(image, offset, size)
        if size.X == 0 then
            size = image.Size
        end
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
                if buffer.readu8(bytes, position) < 255 then
                    return false
                end
            end
            return true
        end
        return { Width = width, Height = height, Get = get, IsOpaque = isOpaque }
    end

    function sampler.read(ctx, source)
        local frame = source.Frame
        local ok, image = pcall(function()
            return game:GetService("AssetService"):CreateEditableImageAsync(Content.fromUri(frame.Uri))
        end)
        if ok and image then
            local success, pixels = pcall(function()
                return pixelsFromImage(image, ctx.Media.SpriteRect(frame, image.Size))
            end)
            image:Destroy()
            if success then
                return pixels
            end
        end
    end

    function sampler.project(data, fit, viewport, surface)
        local width, height = data.Width, data.Height
        local sx, sy = 1, 1
        if fit ~= Enum.ScaleType.Stretch and viewport.X > 0 and viewport.Y > 0 then
            local scale = fit == Enum.ScaleType.Crop and math.max or math.min
            local ratio = scale(viewport.X / width, viewport.Y / height)
            sx, sy = viewport.X / (width * ratio), viewport.Y / (height * ratio)
        end

        return function(x, y)
            x, y = (x - 0.5) * sx + 0.5, (y - 0.5) * sy + 0.5
            if x < 0 or x > 1 or y < 0 or y > 1 then
                return
            end
            local col = math.min(width - 1, math.floor(x * width))
            local row = math.min(height - 1, math.floor(y * height))
            local color, alpha = data.Get(1 + col + row * width)
            if not color or alpha <= 0.05 then
                return
            end
            if alpha == 1 then
                return color
            end
            return surface:Lerp(color, alpha)
        end
    end

    function sampler.dominant(sample)
        local groups, best = {}, nil
        for y = 1, gridSize do
            for x = 1, gridSize do
                local color = sample((x - 0.5) / gridSize, (y - 0.5) / gridSize)
                if not color then
                    continue
                end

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
                if not best or group.score > best.score then
                    best = group
                end
            end
        end
        return best and best.color
    end

    return sampler
end)()
components.ThemeLens = (function()
    local diameter = 110
    local cellSize = 10
    local pitch = cellSize + 1
    local center = (diameter - cellSize) / 2
    local offsets = {}
    for y = -4, 4 do
        for x = -4, 4 do
            local radiusSquared = x * x + y * y
            if radiusSquared > 0 and radiusSquared <= 19 then
                table.insert(offsets, Vector2.new(x, y))
            end
        end
    end

    local function makeGrid(ctx, canvas)
        local lens = ctx.New("Frame", {
            Name = "Loupe",
            Size = UDim2.fromOffset(diameter, diameter),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = Color3.fromRGB(16, 16, 16),
            BorderSizePixel = 0,
            ZIndex = 3,
            Parent = canvas,
        })
        ctx.corner(lens, diameter / 2)
        local rim = ctx.New("UIStroke", { Thickness = 5, Parent = lens })
        local cells = table.create(#offsets)
        for index, offset in ipairs(offsets) do
            cells[index] = ctx.New("Frame", {
                Position = UDim2.fromOffset(center + offset.X * pitch, center + offset.Y * pitch),
                Size = UDim2.fromOffset(cellSize, cellSize),
                BorderSizePixel = 0,
                Parent = lens,
            })
        end

        local focus = ctx.New("Frame", {
            Name = "Focus",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(cellSize + 4, cellSize + 4),
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = lens,
        })
        ctx.corner(focus, 3)
        local pixel = ctx.New("Frame", {
            Name = "Pixel",
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.new(1, -4, 1, -4),
            BorderSizePixel = 0,
            Parent = focus,
        })
        ctx.corner(pixel, 1)

        return function(point, color, ink, sample, step)
            lens.Position = UDim2.fromScale(point.X, point.Y)
            rim.Color = color
            pixel.BackgroundColor3 = color
            focus.BackgroundColor3 = ink
            for index, offset in ipairs(offsets) do
                local position = point + offset * step
                cells[index].BackgroundColor3 = sample(position.X, position.Y) or ctx.theme.Surface
            end
        end
    end

    return function(ctx, sampler, source, data, accept)
        local host = ctx.backgroundHost
        local offset, size = ctx.Media.SpriteRect(source.Frame, source.Size)
        local canvas = ctx.New("ImageButton", {
            Name = "ThemeSampler",
            Image = source.Frame.Uri,
            ImageRectOffset = offset,
            ImageRectSize = size,
            ScaleType = source.Fit,
            BackgroundColor3 = ctx.theme.Surface,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 100,
            Parent = host.Parent,
        })
        ctx.corner(canvas, ctx.GEO.WindowRadius)
        local drawGrid = makeGrid(ctx, canvas)
        local bar = ctx.New("Frame", {
            Name = "Controls",
            Size = UDim2.new(1, 0, 0, 32),
            Position = UDim2.new(0, 0, 1, -44),
            BackgroundTransparency = 1,
            ZIndex = 5,
            Parent = canvas,
        })

        local function control(class, text, x, anchor)
            local button = ctx.New(class, {
                Text = text,
                Size = UDim2.new(0.3, -4, 1, 0),
                AnchorPoint = Vector2.new(anchor, 0),
                Position = x,
                TextSize = 14,
                FontFace = ctx.F.Semibold,
                TextColor3 = ctx.theme.Text,
                BackgroundColor3 = ctx.theme.Overlay,
                BorderSizePixel = 0,
                Parent = bar,
            })
            ctx.New("UISizeConstraint", { MaxSize = Vector2.new(88, 32), Parent = button })
            ctx.corner(button, 16)
            return button
        end

        local cancel = control("TextButton", "Cancel", UDim2.fromOffset(12, 0), 0)
        local apply = control("TextButton", "Apply", UDim2.new(1, -12, 0, 0), 1)
        local hex = control("TextLabel", "", UDim2.fromScale(0.5, 0), 0.5)
        local sample, step, picked
        local point = Vector2.new(0.5, 0.5)
        local function paint(position)
            point = position
            picked = sample(point.X, point.Y)
            local color = picked or ctx.theme.Surface
            apply.Interactable = picked ~= nil
            apply.TextTransparency = picked and 0 or 0.5
            bar.Position = point.Y > 0.66 and UDim2.fromOffset(0, 12) or UDim2.new(0, 0, 1, -44)
            hex.TextColor3 = ctx.foreground(color)
            hex.BackgroundColor3 = color
            hex.Text = picked and ctx.colorToHex(picked) or "-"
            drawGrid(point, color, hex.TextColor3, sample, step)
        end

        local function resize()
            local viewport = canvas.AbsoluteSize
            if viewport.X <= 0 or viewport.Y <= 0 then
                return
            end
            sample = sampler.project(data, source.Fit, viewport, ctx.theme.Surface)
            step = Vector2.new(2 / viewport.X, 2 / viewport.Y)
            paint(point)
        end

        local function move(input)
            if not sample or canvas.AbsoluteSize.X <= 0 or canvas.AbsoluteSize.Y <= 0 then
                return
            end
            local p = input.Position
            local relative = (Vector2.new(p.X, p.Y) - canvas.AbsolutePosition) / canvas.AbsoluteSize
            paint(Vector2.new(math.clamp(relative.X, 0, 1), math.clamp(relative.Y, 0, 1)))
        end

        canvas:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
        canvas.InputBegan:Connect(function(input)
            if ctx.input.Begin(canvas, input, move) then
                move(input)
            end
        end)
        canvas.Destroying:Connect(function()
            ctx.input.Cancel(canvas)
        end)
        cancel.Activated:Connect(function()
            canvas:Destroy()
        end)
        apply.Activated:Connect(function()
            if picked then
                accept(ctx.colorToHex(picked))
            end
        end)
        resize()
        return canvas
    end
end)()
components.ThemePicker = (function()
    return function(ctx, themeModule, sampler, openLens)
        local host, theme = ctx.backgroundHost, ctx.theme
        local function source()
            return ctx.background.Snapshot and ctx.background:Snapshot()
        end

        return function(section, cfg)
            cfg = cfg or {}
            local picker = {}
            local menu, button, lens
            local fallback = theme.Preset or ctx.colorToHex(theme.Root)
            local current = fallback
            local custom = not themeModule.Presets[fallback] and fallback or nil
            local request, failed, destroyed

            local function cancel()
                request = nil
                if lens then
                    lens:Destroy()
                    lens = nil
                end
            end

            local function refresh()
                local snapshot = source()
                local ready = snapshot ~= nil and snapshot ~= failed
                local choices = table.clone(themeModule.Names)
                if ready then
                    table.insert(choices, 1, "Auto")
                end
                if custom then
                    table.insert(choices, custom)
                end
                menu:SetOptions(choices)
                menu:Set(current == "Auto" and not ready and fallback or current)
                button:SetEnabled(ready and not request)
                if request then
                    button:Set("Sampling...")
                elseif failed then
                    button:Set("Color unavailable")
                else
                    button:Set("Pick color")
                end
            end

            local function sampleBackground(manual)
                cancel()
                local snapshot = source()
                if not snapshot or snapshot == failed then
                    if current == "Auto" then
                        theme:Set(fallback)
                    end
                    refresh()
                    return
                end

                local ticket = {}
                request = ticket
                refresh()
                task.spawn(function()
                    local ok, pixels = pcall(sampler.read, ctx, snapshot)
                    if request ~= ticket or source() ~= snapshot then
                        return
                    end
                    request = nil
                    if ok and pixels then
                        if manual then
                            lens = openLens(ctx, sampler, snapshot, pixels, function(hex)
                                picker:Set(hex, true)
                            end)
                        else
                            local sample = sampler.project(pixels, snapshot.Fit, host.AbsoluteSize, theme.Surface)
                            local color = sampler.dominant(sample)
                            if color then
                                theme:Set(color)
                            else
                                failed = snapshot
                            end
                        end
                    else
                        failed = snapshot
                    end
                    if failed and current == "Auto" then
                        theme:Set(fallback)
                    end
                    refresh()
                end)
            end

            function picker:Set(value, fire)
                if destroyed or type(value) ~= "string" then
                    return false
                end
                if value == "Auto" then
                    if fire and (not source() or source() == failed) then
                        return false
                    end
                    current = value
                    sampleBackground(false)
                else
                    if not themeModule.Presets[value] and not value:match("^#%x%x%x%x%x%x$") then
                        return false
                    end
                    cancel()
                    if not themeModule.Presets[value] then
                        custom = value
                    end
                    current, fallback = value, value
                    theme:Set(value)
                    refresh()
                end
                if fire and cfg.Callback then
                    cfg.Callback(value)
                end
                return true
            end

            function picker:Get()
                return current
            end

            function picker:Pick()
                if not destroyed and source() then
                    sampleBackground(true)
                end
            end

            menu = ctx.addDropdown(section, {
                Text = cfg.Text or "Theme",
                Options = themeModule.Names,
                Value = current,
                Swatches = themeModule.Presets,
                Callback = function(value)
                    picker:Set(value, true)
                end,
            })
            button = ctx.addButton(section, {
                Text = "Pick color",
                Callback = function()
                    picker:Pick()
                end,
            })

            if theme.Watch then
                theme:Watch(button.Button, function()
                    if destroyed or current == "Auto" then
                        return
                    end
                    local value = theme.Preset or ctx.colorToHex(theme.Root)
                    if value == current then
                        return
                    end
                    current, fallback = value, value
                    if not themeModule.Presets[value] then
                        custom = value
                    end
                    refresh()
                end)
            end
            local connection = host:GetAttributeChangedSignal("HasBackground"):Connect(function()
                if destroyed then
                    return
                end
                failed = nil
                if current == "Auto" then
                    sampleBackground(false)
                else
                    cancel()
                    refresh()
                end
            end)

            local function cleanup()
                destroyed = true
                connection:Disconnect()
                cancel()
            end

            function picker:Destroy()
                if destroyed then
                    return
                end
                cleanup()
                menu:Destroy()
                button:Destroy()
            end
            button.Button.Destroying:Once(cleanup)
            if not picker:Set(cfg.Value) then
                picker:Set(fallback)
            end
            return picker
        end
    end
end)()
components.Toggle = (function()
    return function(ctx)
        local toWidth = ctx.toWidth
        local createInstance = ctx.New
        local corner = ctx.corner
        local tween = ctx.tween
        local killTween = ctx.killTween
        local theme = ctx.theme
        local geometry = ctx.GEO
        local makeRow = ctx.makeRow
        local setRowDim = ctx.setRowDim
        local rowLabel = ctx.rowLabel
        local overlayBtn = ctx.overlayBtn
        local registerSearch = ctx.registerSearch
        local finishElement = ctx.finishElement

        local function addToggle(section, cfg)
            cfg = cfg or {}
            local row, face = makeRow(section, geometry.RowH, toWidth(cfg.Width, nil))
            local check = cfg.Checkbox
            local width = check and geometry.SwitchH or geometry.SwitchW
            local lbl = rowLabel(row, cfg.Text, width + geometry.RowPad + 10)
            local btn = overlayBtn(row)

            local track = createInstance("Frame", {
                Name = "ToggleTrack",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -geometry.RowPad, 0.5, 0),
                Size = UDim2.new(0, width, 0, geometry.SwitchH),
                BackgroundColor3 = theme.ToggleOff,
                BorderSizePixel = 0,
                ZIndex = 5,
                Parent = row,
            })
            corner(track, check and 5 or geometry.SwitchH / 2)
            local tick
            if check then
                tick = createInstance("TextLabel", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundTransparency = 1,
                    FontFace = ctx.F.Semibold,
                    TextSize = 16,
                    Text = utf8.char(10003),
                    ZIndex = 7,
                    Parent = track,
                })
            end
            local inset = (geometry.SwitchH - geometry.Knob) / 2
            local knob = createInstance("Frame", {
                Name = "ToggleKnob",
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, inset, 0.5, 0),
                Size = UDim2.new(0, geometry.Knob, 0, geometry.Knob),
                BackgroundColor3 = theme.Handle,
                BorderSizePixel = 0,
                ZIndex = 6,
                Parent = track,
            })
            knob.Visible = not check
            corner(knob, geometry.Knob / 2)

            local value = cfg.Value and true or false
            local tog = { Value = value, Track = track, HitTarget = btn }

            local function render(fire, instant)
                local nx = value and (geometry.SwitchW - geometry.Knob - inset) or inset
                local position = UDim2.new(0, nx, 0.5, 0)
                local color = value and theme.Accent or theme.ToggleOff
                knob.BackgroundColor3 = value and theme.ToggleKnob or theme.Handle
                if instant then
                    killTween(knob, "Position")
                    killTween(track, "BackgroundColor3")
                    knob.Position = position
                    track.BackgroundColor3 = color
                else
                    tween(knob, 0.18, { Position = position }, Enum.EasingStyle.Quart)
                    tween(track, 0.18, { BackgroundColor3 = color })
                end
                if tick then
                    tick.Visible = value
                    tick.TextColor3 = theme.OnAccent
                end
                tog.Value = value
                if fire and cfg.Callback then
                    cfg.Callback(value)
                end
            end
            theme:Watch(track, function()
                if tick then
                    tick.TextColor3 = theme.OnAccent
                end
                if not value then
                    return
                end
                killTween(track, "BackgroundColor3")
                track.BackgroundColor3 = theme.Accent
                knob.BackgroundColor3 = theme.ToggleKnob
            end)
            local disabled = false
            btn.Activated:Connect(function()
                if disabled then
                    return
                end
                value = not value
                render(true)
            end)
            render(false, true)
            registerSearch(row, cfg.Text, section)

            function tog:Set(v, fire)
                value = v and true or false
                render(fire and true or false)
            end
            local function setEnabled(v)
                disabled = not v
                setRowDim(row, face, disabled)
                lbl.TextTransparency = disabled and 0.5 or 0
                knob.BackgroundTransparency = disabled and 0.45 or 0
                track.BackgroundTransparency = disabled and 0.45 or 0
                render(false, true)
            end
            return finishElement(check and "Checkbox" or "Toggle", tog, cfg, row, { btn }, nil, setEnabled)
        end

        return addToggle
    end
end)()
components.ProgressBar = (function()
    return function(ctx)
        local createInstance = ctx.New
        local finiteNumber = ctx.finiteNumber
        local corner = ctx.corner
        local tween = ctx.tween
        local killTween = ctx.killTween
        local theme = ctx.theme
        local geometry = ctx.GEO

        local function addProgressBar(section, cfg)
            cfg = cfg or {}
            local min, max = ctx.initialRange(cfg, false)
            local value = math.clamp(finiteNumber(cfg.Value) or min, min, max)
            local showValue = cfg.ShowValue ~= false
            local duration = math.clamp(finiteNumber(cfg.Duration) or 0.20, 0, 2)
            local row, face = ctx.makeRow(section, geometry.ProgressH, ctx.toWidth(cfg.Width, nil))
            local label, display = ctx.meterHeader(row, cfg.Text, showValue and 0.28 or 0)
            local track = createInstance("Frame", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.new(0, geometry.RowPad, 1, -geometry.RowPad - 1),
                Size = UDim2.new(1, -geometry.RowPad * 2, 0, 6),
                BackgroundColor3 = theme:Slot("LineStrong"),
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = row,
            })
            corner(track, 3)
            local fill = createInstance("Frame", {
                Size = UDim2.new(0, 0, 1, 0),
                BorderSizePixel = 0,
                Parent = track,
            })
            corner(fill, 3)

            local bar = { Value = value, Min = min, Max = max }
            local destroyed = false
            local unbind
            if typeof(cfg.Color) == "Color3" then
                fill.BackgroundColor3 = cfg.Color
            else
                unbind = theme:Bind(fill, "BackgroundColor3", "Accent")
            end

            local function render(animate)
                local fraction = math.clamp((value - min) / (max - min), 0, 1)
                bar.Value = value
                bar.Min = min
                bar.Max = max
                if showValue then
                    if type(cfg.Format) == "function" then
                        local ok, text = pcall(cfg.Format, value, fraction)
                        if destroyed then
                            return
                        end
                        display.Text = ok and tostring(text) or ctx.fmtNum(value)
                    elseif cfg.Suffix ~= nil then
                        display.Text = ctx.fmtNum(value) .. tostring(cfg.Suffix)
                    else
                        display.Text = tostring(math.floor(fraction * 100 + 0.5)) .. "%"
                    end
                end
                local size = UDim2.fromScale(fraction, 1)
                if animate and duration > 0 then
                    tween(fill, duration, { Size = size }, Enum.EasingStyle.Quart)
                else
                    killTween(fill, "Size")
                    fill.Size = size
                end
            end

            function bar:Set(nextValue, animate)
                if destroyed then
                    return
                end
                nextValue = finiteNumber(nextValue)
                if nextValue == nil then
                    return
                end
                nextValue = math.clamp(nextValue, min, max)
                if value == nextValue and animate ~= false then
                    return
                end
                value = nextValue
                render(animate ~= false)
            end

            function bar:SetRange(mn, mx)
                if destroyed then
                    return false
                end
                mn, mx = ctx.meterRange(mn, mx)
                if not mn then
                    return false
                end
                min, max = mn, mx
                value = math.clamp(value, min, max)
                render(false)
                return true
            end

            function bar:SetText(text)
                if destroyed then
                    return
                end
                label.Text = tostring(text or "")
                ctx.registerSearch(row, label.Text, section)
            end

            function bar:SetColor(color)
                if destroyed or typeof(color) ~= "Color3" then
                    return
                end
                if unbind then
                    unbind()
                    unbind = nil
                end
                fill.BackgroundColor3 = color
            end

            row.Destroying:Connect(function()
                destroyed = true
                killTween(fill, "Size")
            end)
            render(false)
            ctx.registerSearch(row, label.Text, section)
            local function setEnabled(enabled)
                ctx.setRowDim(row, face, not enabled)
                ctx.dimMeter(not enabled, label, display, track, fill)
            end
            return ctx.finishElement("ProgressBar", bar, cfg, row, { row }, nil, setEnabled)
        end

        return addProgressBar
    end
end)()
components.Slider = (function()
    return function(ctx)
        local inputRouter = ctx.input
        local rnd = ctx.rnd
        local clamp = ctx.clamp
        local toWidth = ctx.toWidth
        local createInstance = ctx.New
        local finiteNumber = ctx.finiteNumber
        local corner = ctx.corner
        local fmtNum = ctx.fmtNum
        local theme = ctx.theme
        local geometry = ctx.GEO
        local makeRow = ctx.makeRow
        local setRowDim = ctx.setRowDim
        local registerSearch = ctx.registerSearch
        local finishElement = ctx.finishElement

        local function addSlider(section, cfg)
            cfg = cfg or {}
            local row, face =
                makeRow(section, cfg.Compact and geometry.SliderH - 6 or geometry.SliderH, toWidth(cfg.Width, nil))

            local label, display = ctx.meterHeader(row, cfg.Text, 0.35)
            local track = createInstance("TextButton", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.new(0, geometry.RowPad, 1, -6),
                Size = UDim2.new(1, -geometry.RowPad * 2, 0, geometry.SliderTrackH),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                Parent = row,
            })
            local rail = createInstance("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, geometry.HandleD / 2, 0.5, 0),
                Size = UDim2.new(1, -geometry.HandleD, 0, 6),
                BackgroundColor3 = theme:Slot("LineStrong"),
                BorderSizePixel = 0,
                Parent = track,
            })
            corner(rail, 3)
            local fill = createInstance("Frame", {
                Size = UDim2.fromScale(0, 1),
                BorderSizePixel = 0,
                Parent = rail,
            })
            theme:Bind(fill, "BackgroundColor3", "Accent")
            corner(fill, 3)
            local handle = createInstance("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(0, geometry.HandleD, 0, geometry.HandleD),
                BackgroundColor3 = theme.Handle,
                BorderSizePixel = 0,
                ZIndex = 2,
                Parent = rail,
            })
            corner(handle, geometry.HandleD / 2)

            local min, max = ctx.initialRange(cfg, true)
            local step = finiteNumber(cfg.Step) or 10 ^ -math.clamp(finiteNumber(cfg.Rounding) or 0, 0, 8)
            cfg.Format = cfg.Format or cfg.FormatDisplayValue
            if step <= 0 then
                step = 1
            end

            local function snap(raw)
                raw = clamp(raw, min, max)
                if raw == min or raw == max then
                    return raw
                end
                local units = (raw - min) / step
                if not finiteNumber(units) then
                    return raw
                end
                return clamp(min + rnd(units) * step, min, max)
            end

            local value = snap(finiteNumber(cfg.Value) or min)
            local suffix = tostring(cfg.Suffix or "")
            local sld = { Value = value }

            local function render()
                sld.Value = value
                if type(cfg.Format) == "function" then
                    local ok, formatted = pcall(cfg.Format, value)
                    display.Text = ok and tostring(formatted) or fmtNum(value) .. suffix
                else
                    local maximum = cfg.HideMax == false and (" / " .. fmtNum(max)) or ""
                    display.Text = tostring(cfg.Prefix or "") .. fmtNum(value) .. maximum .. suffix
                end

                local progress = (value - min) / (max - min)
                fill.Size = UDim2.fromScale(progress, 1)
                handle.Position = UDim2.fromScale(progress, 0.5)
            end
            local function updateTrackVisibility()
                rail.Visible = track.AbsoluteSize.X / (ctx.state.scale or 1) > geometry.HandleD
            end
            track:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateTrackVisibility)
            updateTrackVisibility()
            render()

            local disabled = false
            local function fromX(x)
                local tw = rail.AbsoluteSize.X
                if not rail.Visible or tw < 1 then
                    return
                end
                local p = clamp((x - rail.AbsolutePosition.X) / tw, 0, 1)
                local nextValue = snap(min + (max - min) * p)
                if nextValue == value then
                    return
                end
                value = nextValue
                render()
                if cfg.Callback then
                    cfg.Callback(value)
                end
            end
            track.InputBegan:Connect(function(input)
                if disabled then
                    return
                end
                if
                    inputRouter.Begin(row, input, function(movement)
                        fromX(movement.Position.X)
                    end)
                then
                    fromX(input.Position.X)
                end
            end)
            registerSearch(row, cfg.Text, section)

            function sld:Set(v, fire)
                local number = finiteNumber(v)
                if number == nil then
                    return
                end
                value = snap(number)
                render()
                if fire and cfg.Callback then
                    cfg.Callback(value)
                end
            end
            function sld:SetRange(mn, mx)
                mn, mx = ctx.meterRange(mn, mx)
                if not mn then
                    return false
                end
                min, max = mn, mx
                value = snap(value)
                render()
                return true
            end
            function sld:SetMin(v)
                return self:SetRange(v, max)
            end
            function sld:SetMax(v)
                return self:SetRange(min, v)
            end
            function sld:SetPrefix(text)
                cfg.Prefix = text
                render()
            end
            function sld:SetSuffix(text)
                suffix = tostring(text or "")
                render()
            end
            if cfg.Editable ~= false and cfg.AllowRightClickInput ~= false then
                local editor = createInstance("TextBox", {
                    Position = display.Position,
                    Size = display.Size,
                    AnchorPoint = display.AnchorPoint,
                    FontFace = display.FontFace,
                    TextSize = 13,
                    BackgroundColor3 = theme.Surface,
                    TextColor3 = theme.Text,
                    Text = "",
                    ClearTextOnFocus = false,
                    BorderSizePixel = 0,
                    Visible = false,
                    ZIndex = 8,
                    Parent = display.Parent,
                })
                corner(editor, geometry.ControlRadius)
                row.InputBegan:Connect(function(input)
                    if disabled or input.UserInputType ~= Enum.UserInputType.MouseButton2 then
                        return
                    end
                    editor.Text, editor.Visible = fmtNum(value), true
                    editor:CaptureFocus()
                end)
                editor.FocusLost:Connect(function(enter)
                    editor.Visible = false
                    if enter and not disabled then
                        sld:Set(editor.Text, true)
                    end
                end)
            end
            local function setEnabled(v)
                disabled = not v
                if disabled then
                    inputRouter.Cancel(row)
                end
                setRowDim(row, face, disabled)
                ctx.dimMeter(disabled, label, display, rail, fill)
                handle.BackgroundTransparency = disabled and 0.55 or 0
            end
            return finishElement("Slider", sld, cfg, row, { track }, nil, setEnabled)
        end

        return addSlider
    end
end)()
components.DropdownModel = (function()
    local function isDivider(value)
        return type(value) == "table" and value.DropdownDivider
    end

    local function format(value, formatter)
        if isDivider(value) then
            return tostring(value.Title or "")
        end
        if formatter then
            local ok, result = pcall(formatter, value)
            if ok then
                return tostring(result)
            end
        end
        return tostring(value)
    end

    local function disabledSet(values)
        local set = {}
        for k, v in pairs(values or {}) do
            if v == true then
                set[k] = true
            elseif type(k) == "number" then
                set[v] = true
            end
        end
        return set
    end

    local function score(label, query)
        if query == "" then
            return 1
        end
        if label == query then
            return 3
        end
        local pos = label:find(query, 1, true)
        if pos then
            return pos == 1 and 2 or 1
        end
        return 0
    end

    local function appendGroup(results, title, matches, search, keepOrder)
        if #matches == 0 then
            return
        end
        if title then
            table.insert(results, title)
        end
        if search then
            table.sort(matches, function(a, b)
                if a.rank ~= b.rank then
                    return a.rank > b.rank
                end
                return a.order < b.order
            end)
        end
        for _, item in ipairs(matches) do
            if keepOrder or not item.disabled then
                table.insert(results, item)
            end
        end
        if not keepOrder then
            for _, item in ipairs(matches) do
                if item.disabled then
                    table.insert(results, item)
                end
            end
        end
        table.clear(matches)
    end

    return function(cfg)
        local model = {}
        function model:Replace(values)
            self.values = table.clone(values)
            self.items, self.byValue = {}, {}
            local labels = { tostring(cfg.Text or "") }
            for i, value in ipairs(self.values) do
                local title = format(value, cfg.FormatListValue or cfg.Format)
                local item = {
                    value = value,
                    label = title,
                    order = i,
                    divider = isDivider(value),
                    search = title:lower(),
                }
                self.items[i] = item
                if not item.divider then
                    self.byValue[value] = item
                end
                table.insert(labels, title)
                if not item.divider and title ~= tostring(value) then
                    table.insert(labels, tostring(value))
                end
            end
            self.searchText = table.concat(labels, " ")
            self:Disable(cfg.DisabledValues)
        end

        function model:Disable(values)
            local disabled = disabledSet(values)
            self.first = nil
            for _, item in ipairs(self.items) do
                local key = tostring(item.value)
                item.disabled = item.divider or disabled[item.value] or (not self.byValue[key] and disabled[key]) or false
                if self.first == nil and not item.disabled then
                    self.first = item.value
                end
            end
        end

        function model:Filter(query)
            query = query:lower()
            local results, matches = {}, {}
            local title
            for _, item in ipairs(self.items) do
                if item.divider then
                    appendGroup(results, title, matches, query ~= "", cfg.KeepDisabledValuePosition)
                    title = item
                else
                    item.rank = score(item.search, query)
                    if item.rank > 0 then
                        table.insert(matches, item)
                    end
                end
            end
            appendGroup(results, title, matches, query ~= "", cfg.KeepDisabledValuePosition)
            return results
        end

        function model:Display(value)
            return format(value, cfg.FormatDisplayValue or cfg.Format)
        end
        function model:Default()
            if cfg.AllowNull or self.first == nil then
                return ""
            end
            return self.first
        end
        model:Replace(type(cfg.Options) == "table" and cfg.Options or {})
        return model
    end
end)()
components.DropdownRows = (function()
    local function accessory(ctx, cfg, slot, item)
        local value = item.value
        local image = cfg.Images and (cfg.Images[value] or cfg.Images[tostring(value)])
        local color = cfg.Swatches and (cfg.Swatches[value] or cfg.Swatches[tostring(value)])
        if image and not slot.image then
            slot.image = ctx.New("ImageLabel", {
                Size = UDim2.fromOffset(18, 18),
                Position = UDim2.new(0, 7, 0.5, -9),
                BackgroundTransparency = 1,
                Parent = slot.button,
            })
            ctx.corner(slot.image, 9)
        end
        if slot.image then
            slot.image.Visible = image ~= nil
            slot.image.Image = tonumber(image) and "rbxassetid://" .. image or image or ""
        end
        if color and not slot.swatch then
            slot.swatch = ctx.New("Frame", {
                Position = UDim2.new(0, 10, 0.5, -6),
                Size = UDim2.fromOffset(12, 12),
                BorderSizePixel = 0,
                Parent = slot.button,
            })
            ctx.corner(slot.swatch, 6)
            ctx.New("UIStroke", { Color = ctx.theme:Slot("Text"), Transparency = 0.82, Parent = slot.swatch })
        end
        if slot.swatch then
            slot.swatch.Visible = color ~= nil and not image
            if color then
                slot.swatch.BackgroundColor3 = color
            end
        end
        local rule = cfg.Divider == value or type(cfg.Divider) == "table" and table.find(cfg.Divider, value) ~= nil
        if rule and not slot.rule then
            slot.rule = ctx.New("Frame", {
                Size = UDim2.new(0.4, 0, 0, 1),
                Position = UDim2.fromScale(0.3, 0),
                BorderSizePixel = 0,
                BackgroundColor3 = ctx.theme:Slot("LineStrong"),
                Parent = slot.button,
            })
        end
        if slot.rule then
            slot.rule.Visible = rule == true and not item.divider
        end
        local inset = (image or color) and 30 or 10
        slot.label.Position = UDim2.fromOffset(inset, 0)
        slot.label.Size = UDim2.new(1, -inset - (item.divider and 10 or 34), 1, 0)
        slot.label.TextXAlignment = item.divider and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
        if item.divider and not slot.showLines then
            local _, _, showLines = ctx.dividerLines(slot.button, slot.label, 10, 10)
            slot.showLines = showLines
        end
        if slot.showLines then
            slot.showLines(item.divider == true)
        end
    end

    local function makeSlot(ctx, scroll, cfg, handlers)
        local geo, theme = ctx.GEO, ctx.theme
        local button = ctx.New("TextButton", {
            Name = "Option",
            Size = UDim2.new(1, 0, 0, geo.OptH),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            BackgroundColor3 = theme:Slot("OptionHover"),
            Text = "",
            AutoButtonColor = false,
            Parent = scroll,
        })
        ctx.corner(button, geo.ControlRadius)
        local label = ctx.New("TextLabel", {
            Name = "Caption",
            BackgroundTransparency = 1,
            FontFace = ctx.F.Medium,
            TextSize = 14,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = button,
        })
        local check = ctx.icon(button, "check", 16, theme.Text)
        if check then
            check.AnchorPoint = Vector2.new(1, 0.5)
            check.Position = UDim2.new(1, -10, 0.5, 0)
        end

        local slot = { button = button, label = label }
        function slot:Paint()
            local item = self.item
            if not item then
                return
            end
            local selected = not item.divider and handlers.selected(item.value)
            local hover = self.hovered and not item.disabled
            button.BackgroundTransparency = hover and 0 or selected and 0.35 or 1
            label.TextColor3 = (selected or hover) and theme.Text or theme.TextMuted
            label.TextTransparency = item.disabled and not item.divider and 0.48 or 0
            if check then
                check.Visible = selected
                check.ImageColor3 = theme.Text
            end
        end
        function slot:Bind(item, index)
            self.item, self.hovered = item, false
            button.Visible = item ~= nil
            if not item then
                return
            end
            button.Position = UDim2.fromOffset(0, (index - 1) * (geo.OptH + geo.PopupGap))
            button.LayoutOrder = index
            label.Text = item.label
            accessory(ctx, cfg, self, item)
            self:Paint()
        end

        button.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement then
                return
            end
            slot.pressed = slot.item
            handlers.press(slot.item, input)
        end)
        button.MouseEnter:Connect(function()
            slot.hovered = true
            handlers.enter(slot.item)
            slot:Paint()
        end)
        button.MouseLeave:Connect(function()
            slot.hovered = false
            slot:Paint()
        end)
        button.Activated:Connect(function(input)
            if not input or not slot.pressed or slot.pressed == slot.item then
                handlers.activate(slot.item, input)
            end
            slot.pressed = nil
        end)
        return slot
    end

    return function(ctx, scroll, cfg, limit, handlers)
        local pool, items = {}, {}
        local stride = ctx.GEO.OptH + ctx.GEO.PopupGap
        local capacity = limit + 2
        local first
        local function draw()
            local offset = scroll.CanvasPosition.Y / math.max(ctx.state.scale or 1, 0.01)
            local start = math.clamp(math.floor(offset / stride), 1, math.max(1, #items - capacity + 1))
            if start == first then
                return
            end
            first = start
            local count = math.min(capacity, #items)
            local inset = #items > limit and ctx.GEO.PopupInset or 0
            for i = start, start + count - 1 do
                local slotIndex = (i - 1) % capacity + 1
                local slot = pool[slotIndex]
                if not slot then
                    slot = makeSlot(ctx, scroll, cfg, handlers)
                    pool[slotIndex] = slot
                end
                if slot.inset ~= inset then
                    slot.inset = inset
                    slot.button.Size = UDim2.new(1, -inset, 0, ctx.GEO.OptH)
                end
                if slot.item ~= items[i] or slot.button.LayoutOrder ~= i then
                    slot:Bind(items[i], i)
                end
            end
            for i = count + 1, #pool do
                pool[i]:Bind(nil)
            end
        end
        local function reset(nextItems)
            items = nextItems
            for _, slot in ipairs(pool) do
                slot.item = nil
            end
            first = nil
            draw()
        end
        local function paint()
            for _, slot in ipairs(pool) do
                slot:Paint()
            end
        end
        scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(draw)
        ctx.theme:Watch(scroll, paint)
        return { Reset = reset, Paint = paint, Scroll = draw }
    end
end)()
components.Dropdown = (function()
    return function(ctx, createModel, createRows)
        local createInstance, corner, tween = ctx.New, ctx.corner, ctx.tween
        local geometry, fonts, theme = ctx.GEO, ctx.F, ctx.theme

        local function addDropdown(section, cfg)
            cfg = cfg or {}
            local row, face = ctx.makeRow(section, geometry.RowH, ctx.toWidth(cfg.Width, nil))
            face.Size = UDim2.new(1, 0, 0, geometry.RowH)
            local iconSize = 16
            local iconGap = 6
            local lbl = ctx.rowLabel(row, cfg.Text, geometry.RowPad + iconSize + iconGap + geometry.ControlGap)

            local chev = ctx.icon(row, "chevron-down", iconSize, theme.TextFaint)
            chev.AnchorPoint = Vector2.new(1, 0.5)
            chev.Position = UDim2.new(1, -geometry.RowPad, 0, geometry.RowH / 2)

            local val = createInstance("TextLabel", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -geometry.RowPad - iconSize - iconGap, 0, geometry.RowH / 2),
                Size = UDim2.new(0, 60, 0, 16),
                BackgroundTransparency = 1,
                FontFace = fonts.Medium,
                TextSize = 14,
                TextColor3 = theme:Slot("TextMuted"),
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = "",
                ZIndex = 5,
                Parent = row,
            })

            cfg.Images = cfg.Images or cfg.ValueImages
            cfg.Format = cfg.Format or cfg.FormatValue
            if cfg.EnablePlayerImages ~= nil then
                cfg.ShowAvatar = cfg.EnablePlayerImages
            end
            local service
            local function collect()
                local values = {}
                for _, item in ipairs(service:GetChildren()) do
                    if not item:IsA(cfg.SpecialType) then
                        continue
                    end
                    if cfg.ExcludeLocalPlayer and item == game:GetService("Players").LocalPlayer then
                        continue
                    end
                    table.insert(values, item.Name)
                    if cfg.SpecialType == "Player" and cfg.ShowAvatar ~= false then
                        cfg.Images = cfg.Images or {}
                        cfg.Images[item.Name] = "rbxthumb://type=AvatarHeadShot&id=" .. item.UserId .. "&w=48&h=48"
                    end
                end
                table.sort(values)
                return values
            end
            if cfg.SpecialType == "Player" or cfg.SpecialType == "Team" then
                service = game:GetService(cfg.SpecialType .. "s")
                cfg.Options = collect()
            end
            local model = createModel(cfg)
            local multi = cfg.Multi == true
            local selected = {}
            local dd = { _open = false, Values = model.values, Multi = multi }
            local function selectMany(values)
                table.clear(selected)
                if type(values) ~= "table" then
                    return
                end
                for key, value in pairs(values) do
                    if value == true and model.byValue[key] then
                        selected[key] = true
                    elseif model.byValue[value] then
                        selected[value] = true
                    end
                end
            end
            if multi then
                selectMany(cfg.Value)
            else
                local initial = cfg.Value
                if cfg.Default and type(initial) == "number" and not model.byValue[initial] then
                    initial = model.values[initial]
                end
                if initial == nil or type(initial) == "table" and initial.DropdownDivider then
                    initial = model:Default()
                end
                dd.Value = initial
            end

            local searchHeight = (cfg.Searchable or cfg.Search) and geometry.OptH + geometry.PopupGap or 0
            local maxRows = math.max(1, math.floor(tonumber(cfg.MaxVisibleDropdownItems) or geometry.PopupMaxRows))
            local function listHeight(count)
                return count * geometry.OptH + (count - 1) * geometry.PopupGap
            end
            local popH, overflow = 0, false
            local pop = createInstance("Frame", {
                ClipsDescendants = true,
                Position = UDim2.new(0, 0, 0, geometry.RowH + 4),
                Size = UDim2.new(1, 0, 0, 0),
                Name = "DropdownMenu",
                BackgroundTransparency = 0,
                BackgroundColor3 = theme:Slot("Overlay"),
                BorderSizePixel = 0,
                Visible = false,
                ZIndex = 25,
                Parent = row,
            })
            corner(pop, geometry.PopupRadius)
            local listScroll = createInstance("ScrollingFrame", {
                Position = UDim2.fromOffset(geometry.PopupInset, geometry.PopupInset + searchHeight),
                Size = UDim2.new(1, -geometry.PopupInset * 2, 1, -geometry.PopupInset * 2 - searchHeight),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 0,
                ScrollingEnabled = false,
                VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                CanvasSize = UDim2.new(0, 0, 0, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.None,
                Parent = pop,
            })
            local emptyLbl = createInstance("TextLabel", {
                Size = UDim2.new(1, 0, 0, geometry.OptH),
                BackgroundTransparency = 1,
                FontFace = fonts.Medium,
                TextSize = 14,
                TextColor3 = theme:Slot("TextFaint"),
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = "No options",
                Visible = false,
                Parent = listScroll,
            })
            ctx.padding(emptyLbl, 0, 8, 0, 8)
            local rows, search
            local function updateScroll()
                local ready = dd._open and overflow and pop.Size.Y.Offset >= popH - 1
                listScroll.ScrollBarThickness = ready and 3 or 0
                listScroll.ScrollingEnabled = ready
            end
            pop:GetPropertyChangedSignal("Size"):Connect(updateScroll)
            local function filter()
                local results = model:Filter(search and search.Text or "")
                local count = #results
                emptyLbl.Visible = count == 0
                overflow = count > maxRows
                listScroll.CanvasSize = UDim2.fromOffset(0, overflow and listHeight(count) or 0)
                local nextHeight = searchHeight + geometry.PopupInset * 2 + listHeight(math.clamp(count, 1, maxRows))
                if nextHeight ~= popH and dd._open then
                    ctx.killTween(pop, "Size")
                    ctx.killTween(row, "Size")
                    pop.Size = UDim2.new(1, 0, 0, nextHeight)
                    row.Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, geometry.RowH + 4 + nextHeight)
                end
                popH = nextHeight
                updateScroll()
                listScroll.CanvasPosition = Vector2.zero
                rows.Reset(results)
            end
            if searchHeight > 0 then
                search = createInstance("TextBox", {
                    Size = UDim2.new(1, -geometry.PopupInset * 2, 0, geometry.OptH),
                    Position = UDim2.fromOffset(geometry.PopupInset, geometry.PopupInset),
                    BackgroundColor3 = theme:Slot("Surface"),
                    BorderSizePixel = 0,
                    PlaceholderText = "Search",
                    Text = "",
                    TextColor3 = theme:Slot("Text"),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ClearTextOnFocus = false,
                    FontFace = fonts.Regular,
                    TextSize = 13,
                    Parent = pop,
                })
                corner(search, geometry.ControlRadius)
                ctx.padding(search, 0, 8, 0, 8)
                search:GetPropertyChangedSignal("Text"):Connect(filter)
            end

            local function displayText()
                if not multi then
                    return dd.Value == "" and "" or model:Display(dd.Value)
                end
                local values, labels = {}, {}
                for _, item in ipairs(model.items) do
                    if selected[item.value] and not item.divider then
                        table.insert(values, item.value)
                        table.insert(labels, model:Display(item.value))
                    end
                end
                dd.Value = values
                return table.concat(labels, ", ")
            end

            local displayedText = nil
            local desiredWidth = 0
            local function layoutValue()
                local reserved = geometry.RowPad * 2 + iconSize + iconGap + geometry.ControlGap
                local available = math.max(0, row.AbsoluteSize.X / (ctx.state.scale or 1) - reserved)
                local width = math.min(desiredWidth, math.floor(available * 0.5))
                val.Size = UDim2.fromOffset(width, 16)
                lbl.Size = UDim2.new(1, -reserved - width, 0, 16)
                val.Visible = width > 0
            end
            row:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutValue)
            local function syncAll()
                rows.Paint()
                local text = displayText()
                if text == "" then
                    text = cfg.Placeholder or "None"
                end
                if displayedText == text then
                    return
                end
                displayedText = text
                val.Text = text
                local width = ctx.clamp(math.ceil(ctx.measureText(text, 14, fonts.Medium)), 24, 160)
                if not row.Parent or displayedText ~= text then
                    return
                end
                desiredWidth = width
                layoutValue()
            end

            local function emitSelection()
                if not cfg.Callback then
                    return
                end
                cfg.Callback(multi and table.clone(dd.Value) or dd.Value)
            end

            local transition = 0
            local function setOpen(open)
                if dd._open == open or (open and #model.values == 0) then
                    return
                end
                if open then
                    if search then
                        search.Text = ""
                    end
                    filter()
                end
                dd._open = open
                updateScroll()
                transition = transition + 1
                local generation = transition
                if ctx.state.motion == false or ctx.state.animations and ctx.state.animations.Dropdown == false then
                    ctx.killTween(pop, "Size")
                    ctx.killTween(row, "Size")
                    ctx.killTween(chev, "Rotation")
                    if open then
                        ctx.closeAllPops()
                    end
                    pop.Visible, pop.Interactable = open, open
                    pop.Size = UDim2.new(1, 0, 0, open and popH or 0)
                    row.Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, geometry.RowH + (open and popH + 4 or 0))
                    chev.Rotation = open and 180 or 0
                    return
                end
                if open then
                    ctx.closeAllPops()
                    listScroll.CanvasPosition = Vector2.new(0, 0)
                    pop.Visible = true
                    pop.Interactable = true
                    pop.Size = UDim2.new(1, 0, 0, 0)
                    tween(pop, 0.20, { Size = UDim2.new(1, 0, 0, popH) }, Enum.EasingStyle.Quart)
                    tween(
                        row,
                        0.20,
                        { Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, geometry.RowH + 4 + popH) },
                        Enum.EasingStyle.Quart
                    )
                    tween(chev, 0.20, { Rotation = 180 }, Enum.EasingStyle.Quart)
                else
                    pop.Interactable = false
                    tween(pop, 0.18, { Size = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Quart)
                    tween(
                        row,
                        0.18,
                        { Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, geometry.RowH) },
                        Enum.EasingStyle.Quart
                    )
                    tween(chev, 0.18, { Rotation = 0 }, Enum.EasingStyle.Quart)
                    task.delay(0.18, function()
                        if generation == transition and not dd._open and pop.Parent then
                            pop.Visible = false
                        end
                    end)
                end
            end

            local drag
            local function canSelect(item)
                return dd._open and item and not item.disabled
            end
            local function change(item, value)
                if multi then
                    selected[item.value] = value or nil
                elseif cfg.AllowNull and dd.Value == item.value then
                    dd.Value = ""
                else
                    dd.Value = item.value
                end
                syncAll()
                if not multi then
                    setOpen(false)
                end
                emitSelection()
            end
            local function usesDrag(input)
                return multi and cfg.DragSelect and input and input.UserInputType == Enum.UserInputType.MouseButton1
            end
            rows = createRows(ctx, listScroll, cfg, maxRows, {
                selected = function(value)
                    if multi then
                        return selected[value] == true
                    end
                    return dd.Value == value
                end,
                press = function(item, input)
                    if not usesDrag(input) or not canSelect(item) then
                        return
                    end
                    if
                        ctx.input.Begin(row, input, function() end, function()
                            drag = nil
                        end)
                    then
                        drag = not selected[item.value]
                        change(item, drag)
                    end
                end,
                enter = function(item)
                    if drag ~= nil and canSelect(item) and (selected[item.value] == true) ~= drag then
                        change(item, drag)
                    end
                end,
                activate = function(item, input)
                    if canSelect(item) and not usesDrag(input) then
                        change(item, not selected[item.value])
                    end
                end,
            })
            syncAll()

            local disabled = false
            local btn = ctx.overlayBtn(row)
            btn.Size = UDim2.new(1, 0, 0, geometry.RowH)
            btn.Activated:Connect(function()
                if disabled then
                    return
                end
                setOpen(not dd._open)
            end)
            ctx.registerSearch(row, model.searchText, section)

            function dd:Set(v, fire)
                if multi then
                    selectMany(v)
                else
                    if v == nil then
                        v = ""
                    end
                    dd.Value = v
                end
                syncAll()
                if not multi then
                    setOpen(false)
                end
                if fire then
                    emitSelection()
                end
            end
            function dd:SetOptions(opts, rebuild)
                if type(opts) ~= "table" then
                    return
                end
                if not rebuild and #opts == #model.items then
                    local same = true
                    for i, value in ipairs(opts) do
                        if value ~= model.items[i].value then
                            same = false
                            break
                        end
                    end
                    if same then
                        return
                    end
                end
                if #opts == 0 then
                    setOpen(false)
                end
                model:Replace(opts)
                self.Values = model.values
                if multi then
                    for value in pairs(selected) do
                        if not model.byValue[value] then
                            selected[value] = nil
                        end
                    end
                elseif not model.byValue[self.Value] then
                    self.Value = model:Default()
                end
                if self._open then
                    filter()
                end
                syncAll()
                ctx.registerSearch(row, model.searchText, section)
            end
            dd.SetValues = dd.SetOptions
            function dd:GetValues()
                return table.clone(model.values)
            end
            function dd:AddValues(values)
                local expanded = table.clone(model.values)
                local seen = {}
                for _, value in ipairs(expanded) do
                    seen[value] = true
                end
                for _, value in ipairs(values) do
                    if not seen[value] then
                        table.insert(expanded, value)
                        seen[value] = true
                    end
                end
                self:SetOptions(expanded)
            end
            function dd:GetActiveValues()
                return multi and table.clone(self.Value) or self.Value
            end
            function dd:SetDragSelect(value)
                cfg.DragSelect = value
            end
            function dd:AddDisabledValues(values)
                local nextValues = table.clone(cfg.DisabledValues or {})
                for _, value in ipairs(values) do
                    table.insert(nextValues, value)
                end
                self:SetDisabledValues(nextValues)
            end
            function dd:SetValueImages(values)
                cfg.Images = values
                if self._open then
                    filter()
                end
            end
            function dd:AddValueImages(values)
                local nextImages = table.clone(cfg.Images or {})
                for key, value in pairs(values) do
                    nextImages[key] = value
                end
                self:SetValueImages(nextImages)
            end
            function dd:RecalculateListSize()
                if self._open then
                    filter()
                end
            end
            function dd:RefreshPool()
                rows.Scroll()
                rows.Paint()
            end
            function dd:SetDisabledValues(values)
                cfg.DisabledValues = values
                model:Disable(values)
                if self._open then
                    filter()
                end
            end
            function dd:Open()
                if not disabled then
                    setOpen(true)
                end
            end
            function dd:Close()
                setOpen(false)
            end
            function dd:Search(text)
                if search then
                    search.Text = text
                end
            end
            if service then
                local function refresh()
                    dd:SetOptions(collect())
                end
                ctx.connect(row, service.ChildAdded, refresh)
                ctx.connect(row, service.ChildRemoved, refresh)
            end
            local function setEnabled(v)
                disabled = not v
                ctx.setRowDim(row, face, disabled)
                if disabled and dd._open then
                    setOpen(false)
                end
                lbl.TextTransparency = disabled and 0.5 or 0
                val.TextTransparency = disabled and 0.5 or 0
                chev.ImageTransparency = disabled and 0.5 or 0
            end
            lbl.Position = UDim2.new(0, geometry.RowPad, 0, geometry.RowH / 2)
            return ctx.finishElement("Dropdown", dd, cfg, row, { btn }, nil, setEnabled)
        end

        return addDropdown
    end
end)()
components.Keybind = (function()
    return function(ctx)
        local rnd = ctx.rnd
        local toWidth = ctx.toWidth
        local createInstance = ctx.New
        local corner = ctx.corner
        local tween = ctx.tween
        local killTween = ctx.killTween
        local measureText = ctx.measureText
        local mouseNames = ctx.MOUSE_NAMES
        local theme = ctx.theme
        local geometry = ctx.GEO
        local fonts = ctx.F
        local state = ctx.state
        local makeRow = ctx.makeRow
        local setRowDim = ctx.setRowDim
        local rowLabel = ctx.rowLabel
        local registerSearch = ctx.registerSearch
        local finishElement = ctx.finishElement

        local function bindFromString(s)
            if type(s) ~= "string" then
                return nil, nil
            end
            for uit, name in pairs(mouseNames) do
                if name == s then
                    return nil, uit
                end
            end
            local joined = s:gsub("%s", "")
            local ok, code = pcall(function()
                return Enum.KeyCode[joined]
            end)
            if ok and code and code ~= Enum.KeyCode.None then
                return code, nil
            end
            return nil, nil
        end

        local function addKeybind(section, cfg)
            cfg = cfg or {}
            local row, face = makeRow(section, geometry.RowH, toWidth(cfg.Width, nil))
            local lbl = rowLabel(row, cfg.Text, geometry.ChipMinW + geometry.RowPad + geometry.ControlGap)

            local chip = createInstance("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -geometry.RowPad, 0.5, 0),
                Size = UDim2.new(0, geometry.ChipMinW, 0, geometry.ChipH),
                BackgroundColor3 = theme:Slot("Chip"),
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 5,
                Parent = row,
            })
            corner(chip, geometry.ControlRadius)
            local edge = createInstance("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = theme.LineStrong,
                Parent = chip,
            })
            local mobileToggle = createInstance("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -geometry.RowPad, 0.5, 0),
                Size = UDim2.fromOffset(cfg.Inline and 42 or 100, 36),
                BackgroundColor3 = theme:Slot("Chip"),
                BorderSizePixel = 0,
                FontFace = fonts.Semibold,
                TextSize = 13,
                TextColor3 = theme:Slot("TextMuted"),
                Text = "On screen",
                AutoButtonColor = false,
                Visible = false,
                ZIndex = 5,
                Parent = row,
            })
            corner(mobileToggle, geometry.ControlRadius)
            local txt = createInstance("TextLabel", {
                Position = UDim2.new(0, 6, 0, 0),
                Size = UDim2.new(1, -12, 1, 0),
                BackgroundTransparency = 1,
                FontFace = fonts.Semibold,
                TextSize = 13,
                TextColor3 = theme:Slot("Text"),
                TextXAlignment = Enum.TextXAlignment.Center,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = tostring(cfg.Value or "None"),
                ZIndex = 2,
                Parent = chip,
            })
            if cfg.Inline then
                chip.Position = UDim2.fromScale(1, 0.5)
                mobileToggle.Size = UDim2.fromScale(1, 1)
                mobileToggle.Position = chip.Position
            end
            local function displayName(name)
                return (
                    name:gsub("Left%s*Control", "Ctrl")
                        :gsub("Right%s*Control", "RCtrl")
                        :gsub("Left%s*Shift", "Shift")
                        :gsub("Right%s*Shift", "RShift")
                        :gsub("Left%s*Alt", "Alt")
                        :gsub("Right%s*Alt", "RAlt")
                )
            end
            local desiredWidth = geometry.ChipMinW
            local measureVersion = 0
            local destroyed = false
            local function fitChip()
                if destroyed or not row.Parent then
                    return
                end
                if cfg.Inline then
                    lbl.Visible = false
                    local width = state.deviceMode == "mobile" and 40 or math.min(desiredWidth, 96)
                    local size = UDim2.fromOffset(math.max(cfg.Width, width), geometry.ChipH)
                    if row.Size ~= size then
                        row.Size = size
                    end
                end
                if state.deviceMode == "mobile" and state.mobileGui then
                    chip.Visible = false
                    lbl.Size = UDim2.new(1, -(geometry.RowPad * 2 + 114), 0, 18)
                    lbl.TextSize = 14
                    return
                end
                local available =
                    math.max(0, row.AbsoluteSize.X / (ctx.state.scale or 1) - geometry.RowPad * 2 - geometry.ControlGap)
                local limit = math.min(geometry.ChipMaxW, math.floor(available * 0.55))
                local width = cfg.Inline and row.Size.X.Offset or math.min(desiredWidth, limit)
                chip.Size = UDim2.fromOffset(width, geometry.ChipH)
                chip.Visible = width > 0
                lbl.Size = UDim2.new(1, -(geometry.RowPad * 2 + geometry.ControlGap + width), 0, 16)
            end
            local function measureChip()
                measureVersion = measureVersion + 1
                local version = measureVersion
                task.defer(function()
                    if destroyed or version ~= measureVersion then
                        return
                    end
                    local width = rnd(measureText(txt.Text, txt.TextSize, txt.FontFace) + (cfg.Inline and 14 or 20))
                    if destroyed or version ~= measureVersion then
                        return
                    end
                    desiredWidth = math.clamp(width, cfg.Inline and 30 or geometry.ChipMinW, geometry.ChipMaxW)
                    fitChip()
                end)
            end
            txt:GetPropertyChangedSignal("Text"):Connect(measureChip)
            row:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitChip)
            fitChip()
            measureChip()

            cfg.Whitelist = cfg.Whitelist or cfg.Whitelisted
            cfg.Blacklist = cfg.Blacklist or cfg.Blacklisted
            if cfg.DefaultModifiers and #cfg.DefaultModifiers > 0 then
                local names = {}
                for _, key in ipairs(cfg.DefaultModifiers) do
                    table.insert(names, typeof(key) == "EnumItem" and key.Name or key)
                end
                local value = cfg.Value
                table.insert(names, typeof(value) == "EnumItem" and value.Name or value)
                cfg.Value, cfg.Modifiers = table.concat(names, "+"), true
            end
            local mode = tostring(cfg.Mode or "Always")
            if mode ~= "Toggle" and mode ~= "Hold" then
                mode = "Always"
            end
            local function parse(value)
                if typeof(value) == "EnumItem" then
                    value = value.Name
                end
                if type(value) ~= "string" then
                    return
                end
                local parts = string.split(value, "+")
                local key = table.remove(parts)
                local code, mouse = bindFromString(key)
                if not code and not mouse and key ~= "None" then
                    return
                end
                if key ~= "None" then
                    if
                        cfg.Whitelist
                        and not table.find(cfg.Whitelist, key)
                        and not table.find(cfg.Whitelist, code or mouse)
                    then
                        return
                    end
                    if cfg.Blacklist and (table.find(cfg.Blacklist, key) or table.find(cfg.Blacklist, code or mouse)) then
                        return
                    end
                end
                local modifiers = {}
                for _, part in ipairs(parts) do
                    local modifier = bindFromString(part)
                    if not modifier then
                        return
                    end
                    if cfg.WhitelistedModifiers and not table.find(cfg.WhitelistedModifiers, modifier) then
                        return
                    end
                    if cfg.BlacklistedModifiers and table.find(cfg.BlacklistedModifiers, modifier) then
                        return
                    end
                    table.insert(modifiers, modifier)
                end
                return value, code, mouse, modifiers
            end
            local initial, code, mouse, modifiers = parse(cfg.Value)
            initial = initial or "None"
            txt.Text = displayName(initial)
            local kb = {
                Name = initial,
                KeyCode = nil,
                UserInputType = nil,
                Callback = cfg.Callback,
                Mode = mode,
                Active = false,
            }
            kb.Value, kb.Text, kb.NoUI = initial, cfg.Text, cfg.NoUI
            kb.KeyCode, kb.UserInputType, kb.Modifiers = code, mouse, modifiers or {}
            local disabled, hovered = false, false
            row.Destroying:Connect(function()
                destroyed = true
                measureVersion = measureVersion + 1
                killTween(chip, "BackgroundColor3")
                killTween(txt, "TextColor3")
            end)
            local function renderChip(immediate)
                local listening = state.listening == kb and not disabled
                local color = not disabled and (listening or hovered) and theme.RowHover or theme.Chip
                local foreground = disabled and theme.TextMuted or theme.Text
                edge.Color = listening and theme.AccentHover or hovered and theme.TextFaint or theme.LineStrong
                edge.Transparency = disabled and 0.65 or 0
                if immediate or state.motion == false or state.animations and state.animations.KeyPicker == false then
                    killTween(chip, "BackgroundColor3")
                    killTween(txt, "TextColor3")
                    chip.BackgroundColor3 = color
                    txt.TextColor3 = foreground
                else
                    tween(chip, 0.12, { BackgroundColor3 = color })
                    tween(txt, 0.12, { TextColor3 = foreground })
                end
                chip.BackgroundTransparency = disabled and 0.45 or 0
            end
            local function stopListen()
                if state.listening == kb then
                    state.listening = nil
                end
                renderChip(false)
            end
            local function cancelListen()
                if state.listening ~= kb then
                    return
                end
                txt.Text = kb._prev or kb.Name
                stopListen()
            end
            local function commitBind(name, keyCode)
                if cfg.Modifiers and keyCode then
                    local held = {}
                    for _, modifier in ipairs({
                        Enum.KeyCode.LeftControl,
                        Enum.KeyCode.LeftAlt,
                        Enum.KeyCode.LeftShift,
                        Enum.KeyCode.RightControl,
                        Enum.KeyCode.RightAlt,
                        Enum.KeyCode.RightShift,
                    }) do
                        if keyCode == modifier then
                            return
                        end
                        if ctx.UserInputService:IsKeyDown(modifier) then
                            table.insert(held, modifier.Name)
                        end
                    end
                    table.insert(held, name)
                    name = table.concat(held, "+")
                end
                if kb:Set(name, true) == false then
                    cancelListen()
                end
            end
            local function startListen()
                if state.listening then
                    state.listening._cancel()
                end
                state.listening = kb
                kb._cancel = cancelListen
                kb._commit = commitBind
                kb._chip = chip
                kb._prev = txt.Text
                txt.Text = cfg.Inline and "..." or "Press key"
                renderChip(false)
            end

            theme:Watch(chip, function()
                renderChip(true)
            end)
            chip.MouseEnter:Connect(function()
                hovered = true
                renderChip(false)
            end)
            chip.MouseLeave:Connect(function()
                hovered = false
                renderChip(false)
            end)
            row:GetPropertyChangedSignal("Visible"):Connect(function()
                if row.Visible then
                    return
                end
                hovered = false
                cancelListen()
                renderChip(true)
            end)
            chip.InputBegan:Connect(function(input)
                if disabled then
                    return
                end
                local it = input.UserInputType
                if it == Enum.UserInputType.MouseButton2 and cfg.Modes and state.listening ~= kb and ctx.owner then
                    kb:SetMenuVisibility(true)
                    return
                end
                if
                    it == Enum.UserInputType.MouseButton1
                    or it == Enum.UserInputType.MouseButton2
                    or it == Enum.UserInputType.MouseButton3
                then
                    if state.listening == kb then
                        commitBind(mouseNames[it] or "Mouse", nil, it)
                    else
                        startListen()
                    end
                end
            end)

            table.insert(state.keybinds, kb)
            kb.Chip = chip

            local mobileRequested = cfg.MobileButton == true
            local mobileButton
            local mobilePosition
            local mobileDragMoved = false
            local mobilePressed = false
            local mobileFlashing = false
            local mobileFeedbackVersion = 0
            local mobileScale
            local mobileOutline

            local function constrainMobilePosition(position)
                local viewport = state.mobileViewport()
                local upper, lower = state.mobileSafeArea()
                local radius = 28
                local minX = upper.X + radius + 10
                local minY = upper.Y + radius + 10
                local maxX = math.max(minX, viewport.X - lower.X - radius - 10)
                local maxY = math.max(minY, viewport.Y - lower.Y - radius - 10)
                return Vector2.new(rnd(math.clamp(position.X, minX, maxX)), rnd(math.clamp(position.Y, minY, maxY)))
            end

            local function renderMobileButton()
                if not mobileButton then
                    return
                end
                local active = (kb.Mode == "Toggle" or kb.Mode == "Hold") and kb.Active
                local highlighted = active or mobileFlashing
                local background = highlighted and theme.Selection or mobilePressed and theme.Overlay or theme.Surface
                tween(mobileButton, mobilePressed and 0.08 or 0.16, {
                    BackgroundColor3 = background,
                    TextColor3 = theme.Text,
                }, Enum.EasingStyle.Quint)
                if mobileScale then
                    tween(mobileScale, mobilePressed and 0.08 or 0.18, {
                        Scale = mobilePressed and 0.93 or mobileFlashing and 1.08 or 1,
                    }, Enum.EasingStyle.Quint)
                end
                if mobileOutline then
                    tween(mobileOutline, 0.16, {
                        Color = highlighted and theme.TextMuted or theme.LineStrong,
                        Transparency = highlighted and 0.02 or 0.12,
                        Thickness = highlighted and 1.6 or 1,
                    }, Enum.EasingStyle.Quint)
                end
            end

            local function flashMobileButton()
                if not mobileButton then
                    return
                end
                mobileFeedbackVersion = mobileFeedbackVersion + 1
                local version = mobileFeedbackVersion
                mobilePressed = false
                mobileFlashing = true
                renderMobileButton()
                task.delay(0.23, function()
                    if destroyed or version ~= mobileFeedbackVersion or not mobileButton then
                        return
                    end
                    mobileFlashing = false
                    renderMobileButton()
                end)
            end

            local function removeMobileButton()
                if not mobileButton then
                    return
                end
                ctx.input.Cancel(mobileButton)
                local button = mobileButton
                mobileButton = nil
                button:Destroy()
                mobileDragMoved = false
                mobilePressed = false
                mobileFlashing = false
                mobileFeedbackVersion = mobileFeedbackVersion + 1
                mobileScale = nil
                mobileOutline = nil
            end

            local function releaseHold(input)
                if kb.Mode ~= "Hold" or not kb.Active then
                    return
                end
                kb.Active = false
                renderMobileButton()
                if kb.Callback then
                    kb.Callback(false, kb.Name, input, false)
                end
            end

            local function createMobileButton()
                if mobileButton then
                    return
                end
                local viewport = state.mobileViewport()
                if not mobilePosition then
                    state.mobileControlSerial = (state.mobileControlSerial or 0) + 1
                    local index = state.mobileControlSerial - 1
                    mobilePosition =
                        Vector2.new(viewport.X - 54 - (index % 3) * 64, viewport.Y * 0.68 + math.floor(index / 3) * 64)
                end
                mobilePosition = constrainMobilePosition(mobilePosition)
                local label = tostring(cfg.MobileLabel or cfg.Text or kb.Name or "Action")
                local circle = createInstance("TextButton", {
                    Name = "MobileAction",
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromOffset(mobilePosition.X, mobilePosition.Y),
                    Size = UDim2.fromOffset(56, 56),
                    BackgroundColor3 = theme:Slot("Surface"),
                    BorderSizePixel = 0,
                    AutoButtonColor = false,
                    FontFace = fonts.Semibold,
                    TextSize = 14,
                    TextScaled = true,
                    TextWrapped = false,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextColor3 = theme:Slot("Text"),
                    Text = label,
                    ZIndex = 60,
                    Parent = state.mobileGui,
                })
                createInstance("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = circle,
                })
                createInstance("UIPadding", {
                    PaddingLeft = UDim.new(0, 6),
                    PaddingRight = UDim.new(0, 6),
                    Parent = circle,
                })
                createInstance("UITextSizeConstraint", {
                    MinTextSize = 10,
                    MaxTextSize = 13,
                    Parent = circle,
                })
                mobileOutline = createInstance("UIStroke", {
                    Color = theme:Slot("LineStrong"),
                    Thickness = 1,
                    Transparency = 0.12,
                    Parent = circle,
                })
                mobileScale = createInstance("UIScale", {
                    Scale = 1,
                    Parent = circle,
                })
                mobileButton = circle
                circle.InputBegan:Connect(function(input)
                    if destroyed or disabled or not state.mobileControlsReady or not ctx.input.IsPointer(input) then
                        return
                    end
                    local origin = mobilePosition
                    local start = input.Position
                    local moved = false
                    mobileDragMoved = false
                    if
                        not ctx.input.Begin(circle, input, function(movement)
                            local delta = movement.Position - start
                            if not moved and delta.Magnitude < 9 then
                                return
                            end
                            if not moved then
                                moved = true
                                mobileDragMoved = true
                                mobilePressed = false
                                releaseHold(movement)
                                renderMobileButton()
                            end
                            mobilePosition = constrainMobilePosition(origin + Vector2.new(delta.X, delta.Y))
                            circle.Position = UDim2.fromOffset(mobilePosition.X, mobilePosition.Y)
                        end, function()
                            mobilePressed = false
                            if kb.Mode == "Hold" then
                                releaseHold(input)
                            end
                            renderMobileButton()
                        end)
                    then
                        return
                    end
                    mobilePressed = true
                    if kb.Mode == "Hold" and not kb.Active and kb.Callback then
                        kb.Active = true
                        renderMobileButton()
                        kb.Callback(true, kb.Name, input, false)
                    else
                        renderMobileButton()
                    end
                end)
                circle.Activated:Connect(function(input)
                    if
                        mobileDragMoved
                        or destroyed
                        or disabled
                        or not kb.Callback
                        or state.destroyed
                        or state.deviceMode ~= "mobile"
                    then
                        return
                    end
                    if kb.Mode == "Toggle" then
                        kb.Active = not kb.Active
                        flashMobileButton()
                        kb.Callback(kb.Active, kb.Name, input, false)
                    elseif kb.Mode ~= "Hold" then
                        flashMobileButton()
                        kb.Callback(kb.Name, input, false)
                    end
                end)
                renderMobileButton()
            end

            local function syncMobileMode()
                local mobile = state.deviceMode == "mobile" and state.mobileGui ~= nil
                mobileToggle.Visible = mobile
                mobileToggle.Interactable = mobile and not disabled
                if cfg.Inline then
                    mobileToggle.Text = mobileRequested and "Off" or "On"
                else
                    mobileToggle.Text = mobileRequested and "Remove" or "On screen"
                end
                mobileToggle.TextColor3 = mobileRequested and not disabled and theme.Text or theme.TextMuted
                mobileToggle.BackgroundColor3 = mobileRequested and not disabled and theme.RowHover or theme.Chip
                if not mobile or not mobileRequested or disabled or not state.mobileControlsReady then
                    removeMobileButton()
                else
                    createMobileButton()
                end
                fitChip()
            end

            mobileToggle.Activated:Connect(function()
                if disabled or state.deviceMode ~= "mobile" then
                    return
                end
                mobileRequested = not mobileRequested
                syncMobileMode()
                kb._changed(kb.Name, kb.Mode)
            end)

            function kb:SetMobileButton(visible)
                mobileRequested = visible == true
                syncMobileMode()
            end

            function kb:GetMobileButton()
                return mobileRequested
            end

            kb._setMobileMode = syncMobileMode
            kb._refreshMobileButton = function()
                if mobileButton and mobilePosition then
                    mobilePosition = constrainMobilePosition(mobilePosition)
                    mobileButton.Position = UDim2.fromOffset(mobilePosition.X, mobilePosition.Y)
                end
            end
            kb._renderMobileButton = renderMobileButton

            row.Destroying:Connect(function()
                removeMobileButton()
            end)
            registerSearch(row, cfg.Text, section)
            syncMobileMode()

            local function changed()
                kb._changed(kb.Name, kb.Mode)
                if cfg.ChangedCallback then
                    cfg.ChangedCallback(kb.Name, kb.Mode)
                end
            end
            function kb:Set(name, fire)
                local value, nextCode, nextMouse, held = parse(name)
                if not value then
                    return false
                end
                if state.listening == kb then
                    cancelListen()
                end
                self.Name, self.Value, txt.Text = value, value, displayName(value)
                self.KeyCode, self.UserInputType, self.Modifiers = nextCode, nextMouse, held
                self.Active = false
                renderMobileButton()
                if fire then
                    changed()
                end
                return true
            end
            function kb:SetMode(value, fire)
                if value ~= "Toggle" and value ~= "Hold" and value ~= "Always" then
                    return false
                end
                if cfg.Modes and not table.find(cfg.Modes, value) then
                    return false
                end
                self.Mode, self.Active = value, false
                mode = value
                renderMobileButton()
                if fire then
                    changed()
                end
                return true
            end
            function kb:SetMenuVisibility(visible)
                if not visible then
                    if self.Menu then
                        self.Menu:Close()
                    end
                    return
                end
                if not ctx.owner then
                    return
                end
                if not self.Menu then
                    local menu = ctx.owner:ContextMenu(nil, { Width = 144 })
                    self.Menu = menu
                    for _, name in ipairs(cfg.Modes or { "Always", "Toggle", "Hold" }) do
                        menu:Button(name, function()
                            self:SetMode(name, true)
                            menu:Close()
                        end)
                    end
                    row.Destroying:Once(function()
                        menu:Destroy()
                    end)
                end
                self.Menu:Open()
            end
            function kb:GetState()
                return not self.Disabled and (self.Mode == "Always" or self.Active)
            end
            function kb:GetConfigValue()
                return { Key = self.Name, Mode = self.Mode, MobileButton = mobileRequested }
            end
            function kb:SetConfigValue(data, fire)
                if type(data) == "table" then
                    if not parse(data.Key) then
                        return
                    end
                    self:SetMode(data.Mode)
                    if type(data.MobileButton) == "boolean" then
                        self:SetMobileButton(data.MobileButton)
                    end
                    data = data.Key
                end
                self:Set(data, fire)
            end
            local function setEnabled(v)
                disabled = not v
                setRowDim(row, face, disabled)
                if disabled then
                    if state.listening == kb then
                        cancelListen()
                    end
                    kb.Callback = nil
                    kb.Active = false
                else
                    kb.Callback = cfg.Callback
                end
                renderChip(true)
                lbl.TextTransparency = disabled and 0.5 or 0
                txt.TextTransparency = disabled and 0.5 or 0
                syncMobileMode()
            end
            finishElement("Keybind", kb, cfg, row, { chip, mobileToggle }, nil, setEnabled)
            function kb:SetValue(data, fire)
                if type(data) ~= "table" then
                    return self:Set(data, fire ~= false)
                end
                local names = {}
                for _, modifier in ipairs(data[3] or data.Modifiers or {}) do
                    table.insert(names, typeof(modifier) == "EnumItem" and modifier.Name or modifier)
                end
                local key = data[1] or data.Key or "None"
                table.insert(names, typeof(key) == "EnumItem" and key.Name or key)
                local name = table.concat(names, "+")
                if not parse(name) then
                    return false
                end
                local nextMode = data[2] or data.Mode
                if nextMode and not self:SetMode(nextMode) then
                    return false
                end
                return self:Set(name, fire ~= false)
            end
            function kb:SetText(value)
                self.Text = tostring(value or "")
                if not cfg.Inline then
                    lbl.Text = self.Text
                end
                registerSearch(row, self.Text, section)
                if state.refreshKeys then
                    state.refreshKeys()
                end
            end
            return kb
        end

        return addKeybind
    end
end)()
components.ColorPicker = (function()
    return function(ctx)
        local inputRouter = ctx.input
        local clamp = ctx.clamp
        local toWidth = ctx.toWidth
        local createInstance = ctx.New
        local corner = ctx.corner
        local tween = ctx.tween
        local measureText = ctx.measureText
        local colorToHex = ctx.colorToHex
        local hexToColor = ctx.hexToColor
        local theme = ctx.theme
        local geometry = ctx.GEO
        local fonts = ctx.F
        local closeAllPops = ctx.closeAllPops
        local registerPop = ctx.registerPop
        local unregisterPop = ctx.unregisterPop
        local mountPop = ctx.mountPop
        local makeRow = ctx.makeRow
        local setRowDim = ctx.setRowDim
        local rowLabel = ctx.rowLabel
        local registerSearch = ctx.registerSearch
        local finishElement = ctx.finishElement

        local function addColorPicker(section, cfg)
            cfg = cfg or {}
            local row, face = makeRow(section, geometry.RowH, toWidth(cfg.Width, nil))
            local hexW = math.ceil(math.max(60, measureText(colorToHex(theme.Accent), 13, fonts.Mono) + 6))
            local lbl = rowLabel(row, cfg.Text, hexW + 9 + geometry.Swatch + geometry.RowPad + geometry.ControlGap)

            local trigger = createInstance("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -geometry.RowPad, 0.5, 0),
                Size = UDim2.new(0, hexW + 9 + geometry.Swatch, 0, geometry.Swatch),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 5,
                Parent = row,
            })
            local hexLbl = createInstance("TextLabel", {
                Size = UDim2.new(0, hexW, 1, 0),
                BackgroundTransparency = 1,
                FontFace = fonts.Mono,
                TextSize = 13,
                TextColor3 = theme:Slot("TextMuted"),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = colorToHex(theme.Accent),
                ZIndex = 6,
                Parent = trigger,
            })
            local swatch = createInstance("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.new(0, geometry.Swatch, 0, geometry.Swatch),
                BackgroundColor3 = theme.Accent,
                BorderSizePixel = 0,
                ZIndex = 6,
                Parent = trigger,
            })
            corner(swatch, geometry.ControlRadius)
            local function layoutTrigger()
                if cfg.Inline then
                    lbl.Visible, hexLbl.Visible = false, false
                    trigger.Size = UDim2.fromScale(1, 1)
                    trigger.Position = UDim2.fromScale(1, 0.5)
                    trigger.BackgroundTransparency = 0
                    trigger.BackgroundColor3 = theme.Overlay
                    swatch.AnchorPoint = Vector2.new(0.5, 0.5)
                    swatch.Position = UDim2.fromScale(0.5, 0.5)
                    swatch.Size = UDim2.fromOffset(20, 20)
                    return
                end
                local available =
                    math.max(0, row.AbsoluteSize.X / (ctx.state.scale or 1) - geometry.RowPad * 2 - geometry.ControlGap)
                local showHex = available >= (hexW + 9 + geometry.Swatch) * 2
                local width = math.min(available, showHex and hexW + 9 + geometry.Swatch or geometry.Swatch)
                trigger.Size = UDim2.fromOffset(width, geometry.Swatch)
                trigger.Visible = width >= geometry.Swatch
                hexLbl.Visible = showHex
                lbl.Size = UDim2.new(1, -(geometry.RowPad * 2 + geometry.ControlGap + width), 0, 16)
            end
            if cfg.Inline then
                corner(trigger, 7)
                theme:Bind(trigger, "BackgroundColor3", "Overlay")
            else
                row:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutTrigger)
            end
            layoutTrigger()

            local extra = cfg.Transparency ~= nil and 22 or 0
            local popH = extra + 22 + geometry.SVH + 10 + geometry.Swatch
            local popW = geometry.PopW
            local pop = createInstance("Frame", {
                ClipsDescendants = true,
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -geometry.RowPad, 0, geometry.RowH + 6),
                Size = UDim2.new(0, popW, 0, popH),
                BackgroundColor3 = Color3.fromRGB(43, 43, 43),
                BorderSizePixel = 0,
                Visible = false,
                ZIndex = 25,
                Parent = row,
            })
            corner(pop, geometry.PopupRadius)
            local popFace = createInstance("Frame", {
                Position = UDim2.fromOffset(10, 10),
                Size = UDim2.new(1, -20, 1, -20),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = pop,
            })

            local sv = createInstance("Frame", {
                Name = "SaturationValue",
                Size = UDim2.new(1, -(geometry.HueW + 10), 1, -geometry.Swatch - 10 - extra),
                Active = true,
                BackgroundColor3 = Color3.new(0, 0, 0),
                BorderSizePixel = 0,
                Parent = popFace,
            })
            corner(sv, 8)
            local svHue = createInstance("Frame", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Parent = sv,
            })
            corner(svHue, 8)
            local svGrad = createInstance("UIGradient", {
                Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1, 0, 0)),
                Rotation = 0,
                Parent = svHue,
            })
            local svDark = createInstance("Frame", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundColor3 = Color3.new(0, 0, 0),
                BorderSizePixel = 0,
                Parent = sv,
            })
            corner(svDark, 8)
            createInstance("UIGradient", {
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(1, 0),
                }),
                Rotation = 90,
                Parent = svDark,
            })
            local dot = createInstance("Frame", {
                Name = "Marker",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.fromOffset(16, 16),
                BackgroundColor3 = Color3.new(0, 0, 0),
                BorderSizePixel = 0,
                ZIndex = 3,
                Parent = sv,
            })
            corner(dot, 8)
            local dotFace = createInstance("Frame", {
                Position = UDim2.new(0, 2, 0, 2),
                Size = UDim2.new(1, -4, 1, -4),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Parent = dot,
            })
            corner(dotFace, 6)
            createInstance("UIStroke", { Thickness = 1, Color = Color3.new(1, 1, 1), Parent = dotFace })

            local hue = createInstance("Frame", {
                Name = "Hue",
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, 0, 0, 0),
                Size = UDim2.new(0, geometry.HueW, 1, -geometry.Swatch - 10 - extra),
                Active = true,
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Parent = popFace,
            })
            corner(hue, 7)
            createInstance("UIGradient", {
                Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
                    ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
                    ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
                    ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
                    ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
                    ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
                    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
                }),
                Rotation = 90,
                Parent = hue,
            })
            local hdot = createInstance("Frame", {
                Name = "Marker",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0),
                Size = UDim2.fromOffset(geometry.HueW + 4, 8),
                BackgroundColor3 = Color3.new(0, 0, 0),
                BorderSizePixel = 0,
                ZIndex = 3,
                Parent = hue,
            })
            corner(hdot, 4)
            local hdotFace = createInstance("Frame", {
                Position = UDim2.new(0, 1, 0, 1),
                Size = UDim2.new(1, -2, 1, -2),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Parent = hdot,
            })
            corner(hdotFace, 3)

            local preview = createInstance("Frame", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.fromScale(0, 1),
                Size = UDim2.new(0, geometry.Swatch, 0, geometry.Swatch),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = popFace,
            })
            corner(preview, 6)
            local previewFace = createInstance("Frame", {
                Position = UDim2.new(0, 0, 0, 0),
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundColor3 = theme.Accent,
                BorderSizePixel = 0,
                Parent = preview,
            })
            corner(previewFace, 6)
            createInstance("TextLabel", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.new(0, geometry.Swatch + 10, 1, 0),
                Size = UDim2.new(0, 0, 0, geometry.Swatch),
                BackgroundTransparency = 1,
                FontFace = fonts.Mono,
                TextSize = 11,
                TextColor3 = theme:Slot("TextFaint"),
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = "HEX",
                Parent = popFace,
            })
            local hexVal = createInstance("TextBox", {
                ClearTextOnFocus = false,
                AnchorPoint = Vector2.new(1, 1),
                Position = UDim2.fromScale(1, 1),
                Size = UDim2.new(0, hexW, 0, geometry.Swatch),
                BackgroundTransparency = 1,
                FontFace = fonts.Mono,
                TextSize = 13,
                TextColor3 = theme:Slot("TextMuted"),
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = colorToHex(theme.Accent),
                Parent = popFace,
            })

            local startColor = hexToColor(cfg.Value) or theme.Accent
            local h, s, v = Color3.toHSV(startColor)
            local cp = { Hex = colorToHex(startColor), Transparency = clamp(ctx.finiteNumber(cfg.Transparency) or 0, 0, 1) }
            local alpha, indicator
            if extra > 0 then
                alpha = createInstance("Frame", {
                    Name = "Transparency",
                    Position = UDim2.new(0, 0, 1, -geometry.Swatch - 22),
                    Size = UDim2.new(1, 0, 0, 12),
                    Active = true,
                    BorderSizePixel = 0,
                    Parent = popFace,
                })
                corner(alpha, 5)
                createInstance("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = alpha })
                indicator = createInstance("Frame", {
                    BackgroundColor3 = theme.Text,
                    BorderSizePixel = 0,
                    AnchorPoint = Vector2.new(0.5, 0),
                    Size = UDim2.fromOffset(3, 12),
                    Parent = alpha,
                })
            end

            local renderedHue
            local function render(fire)
                local color = Color3.fromHSV(h, s, v)
                local hex = colorToHex(color)
                if renderedHue ~= h then
                    renderedHue = h
                    svGrad.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHSV(h, 1, 1))
                    hdot.Position = UDim2.fromScale(0.5, h)
                end
                dot.Position = UDim2.fromScale(s, 1 - v)
                dotFace.BackgroundColor3 = color
                swatch.BackgroundColor3 = color
                previewFace.BackgroundColor3 = color
                if hexLbl.Text ~= hex then
                    hexLbl.Text = hex
                end
                if hexVal.Text ~= hex and not hexVal:IsFocused() then
                    hexVal.Text = hex
                end
                if alpha then
                    alpha.BackgroundColor3 = color
                    indicator.Position = UDim2.fromScale(cp.Transparency, 0)
                    swatch.BackgroundTransparency = cp.Transparency
                end
                cp.Value = color
                cp.Hex = hex
                cp.Color = color
                if fire and cfg.Callback then
                    cfg.Callback(hex, color, cp.Transparency)
                end
            end

            local open = false
            local function bindPad(el, apply)
                el.InputBegan:Connect(function(input)
                    if not open then
                        return
                    end
                    ctx.killTween(pop, "Position")
                    if inputRouter.Begin(row, input, apply) then
                        apply(input)
                    end
                end)
            end
            local function applySV(input)
                local r, sz = sv.AbsolutePosition, sv.AbsoluteSize
                if sz.X < 1 or sz.Y < 1 then
                    return
                end
                local saturation = clamp((input.Position.X - r.X) / sz.X, 0, 1)
                local brightness = 1 - clamp((input.Position.Y - r.Y) / sz.Y, 0, 1)
                if s == saturation and v == brightness then
                    return
                end
                s, v = saturation, brightness
                render(true)
            end
            local function applyHue(input)
                local r, sz = hue.AbsolutePosition, hue.AbsoluteSize
                if sz.Y < 1 then
                    return
                end
                local hueValue = clamp((input.Position.Y - r.Y) / sz.Y, 0, 1)
                if h == hueValue then
                    return
                end
                h = hueValue
                render(true)
            end
            bindPad(sv, applySV)
            bindPad(hue, applyHue)
            if alpha then
                bindPad(alpha, function(input)
                    cp:SetTransparency(
                        (input.Position.X - alpha.AbsolutePosition.X) / math.max(1, alpha.AbsoluteSize.X),
                        true
                    )
                end)
            end
            hexVal.FocusLost:Connect(function(enter)
                if enter then
                    cp:Set(hexVal.Text, true)
                end
                hexVal.Text = cp.Hex
            end)
            preview.Active = true
            preview.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    cp:Copy()
                elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                    cp:Paste()
                end
            end)

            local transition = 0
            local popFade = ctx.fade(pop)
            local direction = -1
            local function setOpen(o)
                if open == o then
                    return
                end
                open = o
                transition = transition + 1
                local generation = transition
                local animate = ctx.state.motion ~= false
                    and (not ctx.state.animations or ctx.state.animations.ColorPicker ~= false)
                if o then
                    closeAllPops(pop)
                    local x, y, cappedH, opensUp = mountPop(row, pop, popH, popW, true)
                    direction = opensUp and 1 or -1
                    if not pop.Visible then
                        pop.Position = UDim2.new(0, x, 0, y + direction * 6)
                        popFade.Set(1)
                    end
                    pop.Visible = true
                    pop.Interactable = true
                    popFade.Play(0, animate and 0.18 or 0, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
                    tween(pop, animate and 0.22 or 0, { Position = UDim2.new(0, x, 0, y) }, Enum.EasingStyle.Quart)
                    registerPop(row, pop, setOpen, cappedH, popW, true)
                else
                    inputRouter.Cancel(row)
                    unregisterPop(pop)
                    if not animate then
                        pop.Visible = false
                        return
                    end
                    local pos = pop.Position
                    pop.Interactable = false
                    tween(
                        pop,
                        0.15,
                        { Position = UDim2.new(0, pos.X.Offset, 0, pos.Y.Offset + direction * 4) },
                        Enum.EasingStyle.Quad,
                        Enum.EasingDirection.In
                    )
                    popFade.Play(1, 0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, function()
                        if generation == transition and not open and pop.Parent then
                            pop.Visible = false
                        end
                    end)
                end
            end
            local disabled = false
            trigger.Activated:Connect(function()
                if disabled then
                    return
                end
                setOpen(not open)
            end)
            registerSearch(row, cfg.Text, section)
            render(false)

            function cp:Set(hex, fire)
                local color = hexToColor(hex)
                if not color then
                    return
                end
                local hueValue, saturation, brightness = Color3.toHSV(color)
                if saturation > 0 then
                    h = hueValue
                end
                if brightness > 0 then
                    s = saturation
                end
                v = brightness
                render(fire and true or false)
            end
            function cp:SetTransparency(value, fire)
                self.Transparency = clamp(ctx.finiteNumber(value) or 0, 0, 1)
                render(fire)
            end
            function cp:SetValueRGB(color, transparency)
                if not hexToColor(color) then
                    return
                end
                if transparency ~= nil then
                    self.Transparency = clamp(ctx.finiteNumber(transparency) or 0, 0, 1)
                end
                self:Set(color, true)
            end
            function cp:SetHSV(hueValue, saturation, brightness, fire)
                h = clamp(ctx.finiteNumber(hueValue) or h, 0, 1)
                s = clamp(ctx.finiteNumber(saturation) or s, 0, 1)
                v = clamp(ctx.finiteNumber(brightness) or v, 0, 1)
                render(fire)
            end
            function cp:GetConfigValue()
                if not alpha then
                    return self.Hex
                end
                return { Hex = self.Hex, Transparency = self.Transparency }
            end
            function cp:SetConfigValue(data, fire)
                if type(data) == "table" then
                    if not hexToColor(data.Hex) then
                        return
                    end
                    self:SetTransparency(data.Transparency)
                    data = data.Hex
                end
                self:Set(data, fire)
            end
            function cp:Copy()
                ctx.state.clipColor = self:GetConfigValue()
                local copy = ctx.Media.Runtime("setclipboard")
                if copy then
                    pcall(copy, self.Hex)
                end
                return self.Hex
            end
            function cp:Paste(value)
                self:SetConfigValue(value or ctx.state.clipColor, true)
            end
            function cp:SetSize(width, height)
                popW, popH = math.clamp(width, 170, 500), math.clamp(height, 145 + extra, 500)
                if open then
                    unregisterPop(pop)
                    local x, y, capped = mountPop(row, pop, popH, popW, true)
                    pop.Position = UDim2.fromOffset(x, y)
                    registerPop(row, pop, setOpen, capped, popW, true)
                end
            end
            if cfg.Resizable then
                local handle = createInstance("TextButton", {
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, 0, 0, 0),
                    Size = UDim2.fromOffset(12, 12),
                    BackgroundTransparency = 1,
                    TextColor3 = theme.TextMuted,
                    Text = utf8.char(8599),
                    TextSize = 11,
                    Parent = pop,
                })
                handle.InputBegan:Connect(function(input)
                    local origin, width, height = input.Position, popW, popH
                    inputRouter.Begin(row, input, function(moved)
                        local delta = (moved.Position - origin) / (ctx.state.scale or 1)
                        cp:SetSize(width + delta.X, height - delta.Y)
                    end)
                end)
            end
            function cp:Open()
                if not disabled then
                    setOpen(true)
                end
            end
            function cp:Close()
                setOpen(false)
            end
            local function setEnabled(v)
                disabled = not v
                setRowDim(row, face, disabled)
                if disabled and open then
                    setOpen(false)
                end
                lbl.TextTransparency = disabled and 0.5 or 0
                hexLbl.TextTransparency = disabled and 0.5 or 0
                swatch.BackgroundTransparency = disabled and 0.45 or cp.Transparency
            end
            finishElement("ColorPicker", cp, cfg, row, { trigger }, pop, setEnabled)
            function cp:SetValue(value, amount)
                if type(amount) == "number" then
                    self.Transparency = clamp(amount, 0, 1)
                end
                if type(value) == "table" then
                    self:SetHSV(value[1], value[2], value[3], amount ~= false)
                else
                    self:Set(value, amount ~= false)
                end
            end
            function cp:SetHSVFromRGB(value)
                self:Set(value, false)
            end
            return cp
        end

        return addColorPicker
    end
end)()
components.Input = (function()
    return function(ctx)
        local toWidth = ctx.toWidth
        local createInstance = ctx.New
        local corner = ctx.corner
        local tween = ctx.tween
        local killTween = ctx.killTween
        local measureText = ctx.measureText
        local theme = ctx.theme
        local geometry = ctx.GEO
        local fonts = ctx.F
        local makeRow = ctx.makeRow
        local setRowDim = ctx.setRowDim
        local rowLabel = ctx.rowLabel
        local registerSearch = ctx.registerSearch
        local finishElement = ctx.finishElement

        local function addInput(section, cfg)
            cfg = cfg or {}
            cfg.Verify = cfg.Verify or cfg.VerifyValue
            local row, face = makeRow(section, geometry.RowH, toWidth(cfg.Width, nil))
            local minWidth = 88
            local gap = geometry.ControlGap
            local lbl = rowLabel(row, cfg.Text, minWidth + geometry.RowPad + gap)

            local field = createInstance("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -geometry.RowPad, 0.5, 0),
                Size = UDim2.new(0, minWidth, 0, geometry.FieldH),
                BackgroundColor3 = theme:Slot("Surface"),
                ClipsDescendants = true,
                BorderSizePixel = 0,
                ZIndex = 5,
                Parent = row,
            })
            corner(field, geometry.ControlRadius)
            local edge = createInstance("UIStroke", { Color = theme.LineStrong, Parent = field })
            local box = createInstance("TextBox", {
                Position = UDim2.fromOffset(9, 0),
                Size = UDim2.new(1, -18, 1, 0),
                BackgroundTransparency = 1,
                TextTruncate = Enum.TextTruncate.AtEnd,
                BorderSizePixel = 0,
                Text = cfg.Value == nil and "" or tostring(cfg.Value),
                PlaceholderText = tostring(cfg.Placeholder or ""),
                PlaceholderColor3 = theme:Slot("TextMuted"),
                FontFace = fonts.Medium,
                TextSize = 14,
                TextColor3 = theme:Slot("Text"),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = false,
                ClearTextOnFocus = cfg.ClearTextOnFocus == true,
                ClipsDescendants = true,
                ZIndex = 2,
                Parent = field,
            })

            local desiredWidth = minWidth
            local targetWidth = minWidth
            local measurementVersion = 0
            local measurementQueued = false
            local destroyed = false

            local function maximumWidth()
                local width = row.AbsoluteSize.X / (ctx.state.scale or 1)
                if width <= 0 then
                    return geometry.FieldW
                end
                local available = math.max(0, width - geometry.RowPad * 2 - gap)
                local labelReserve = math.min(64, available * 0.5)
                return math.max(0, math.floor(math.min(geometry.FieldW, available * 0.60, available - labelReserve)))
            end

            local function updateLabel()
                local reserved = field.Size.X.Offset + geometry.RowPad * 2 + gap
                lbl.Size = UDim2.new(1, -reserved, 0, 16)
            end

            local function updateWidth(animate)
                if destroyed or not row.Parent then
                    return
                end
                local limit = maximumWidth()
                local width = box:IsFocused() and limit or math.min(limit, math.max(minWidth, desiredWidth))
                if width == targetWidth and field.Size.X.Offset <= limit then
                    return
                end
                targetWidth = width
                local size = UDim2.new(0, width, 0, geometry.FieldH)
                if animate and field.Size.X.Offset <= limit then
                    tween(field, 0.18, { Size = size }, Enum.EasingStyle.Quart)
                else
                    killTween(field, "Size")
                    field.Size = size
                    updateLabel()
                end
            end

            local function queueMeasurement()
                measurementVersion = measurementVersion + 1
                if measurementQueued or destroyed then
                    return
                end
                measurementQueued = true
                task.defer(function()
                    measurementQueued = false
                    if destroyed or not row.Parent then
                        return
                    end
                    local version = measurementVersion
                    local text = box.Text
                    if text == "" then
                        text = box.PlaceholderText
                    end
                    local width = minWidth
                    if text ~= "" then
                        width = math.ceil(measureText(text, box.TextSize, box.FontFace)) + 20
                    end
                    if destroyed or not row.Parent or version ~= measurementVersion then
                        return
                    end
                    desiredWidth = math.clamp(width, minWidth, geometry.FieldW)
                    updateWidth(true)
                end)
            end

            field:GetPropertyChangedSignal("Size"):Connect(updateLabel)
            row:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                updateWidth(false)
            end)
            row.Destroying:Connect(function()
                destroyed = true
                measurementVersion = measurementVersion + 1
                killTween(field, "Size")
            end)
            updateLabel()
            updateWidth(false)
            queueMeasurement()

            local debounce = tonumber(cfg.Debounce)
            if debounce ~= nil and debounce <= 0 then
                debounce = nil
            end
            local dbGen = 0
            local disabled, hovered, focused = false, false, false
            local function renderField(immediate)
                local color = not disabled and (focused or hovered) and theme.RowHover or theme.Surface
                edge.Color = focused and theme.AccentHover or hovered and theme.TextFaint or theme.LineStrong
                edge.Transparency = disabled and 0.65 or 0
                if immediate then
                    killTween(field, "BackgroundColor3")
                    field.BackgroundColor3 = color
                else
                    tween(field, 0.12, { BackgroundColor3 = color })
                end
            end
            theme:Watch(field, function()
                renderField(true)
            end)
            field.MouseEnter:Connect(function()
                hovered = true
                renderField(false)
            end)
            field.MouseLeave:Connect(function()
                hovered = false
                renderField(false)
            end)
            box.Focused:Connect(function()
                focused = true
                box.TextTruncate = Enum.TextTruncate.None
                updateWidth(false)
                renderField(false)
            end)
            local inp = { Text = "", Value = "", Box = box }
            local committed = ""
            local function sanitize(text, editing)
                local value = tostring(text or "")
                if cfg.MaxLength and utf8.len(value) then
                    local stop = utf8.offset(value, math.max(0, math.floor(cfg.MaxLength)) + 1)
                    if stop then
                        value = value:sub(1, stop - 1)
                    end
                end
                if value == "" and (editing or cfg.AllowEmpty ~= false) then
                    return value
                end
                if value == "" then
                    return cfg.EmptyReset and tostring(cfg.Value or "") or nil
                end
                if cfg.Numeric and not ctx.finiteNumber(value) then
                    if editing and value:match("^%-?%.?$") then
                        return value
                    end
                    return nil
                end
                if cfg.Verify and not editing then
                    local ok, valid = pcall(cfg.Verify, value)
                    if not ok or not valid then
                        return nil
                    end
                end
                return value
            end
            function inp:Set(text, fire)
                local value = sanitize(text, false)
                if not value then
                    return false
                end
                dbGen += 1
                committed, self.Text, self.Value, box.Text = value, value, value, value
                if fire then
                    cfg.Callback(value, false)
                end
                return true
            end
            function inp:SetPlaceholder(text)
                box.PlaceholderText = tostring(text)
            end
            if not inp:Set(box.Text) then
                box.Text = ""
            end
            box.FocusLost:Connect(function(enter)
                focused = false
                box.TextTruncate = Enum.TextTruncate.AtEnd
                updateWidth(true)
                renderField(false)
                dbGen = dbGen + 1
                if disabled or (cfg.Finished and not enter) or not inp:Set(box.Text) then
                    inp.Text, inp.Value, box.Text = committed, committed, committed
                    return
                end
                cfg.Callback(committed, enter == true)
                if cfg.ClearOnBlur or cfg.ClearTextOnBlur then
                    inp:Set("")
                end
            end)
            row:GetPropertyChangedSignal("Visible"):Connect(function()
                if row.Visible then
                    return
                end
                hovered = false
                box:ReleaseFocus()
                focused = false
                renderField(true)
            end)
            box:GetPropertyChangedSignal("PlaceholderText"):Connect(queueMeasurement)
            registerSearch(row, cfg.Text, section)

            box:GetPropertyChangedSignal("Text"):Connect(function()
                queueMeasurement()
                if inp.Text == box.Text then
                    return
                end
                local nextText = sanitize(box.Text, true)
                if not nextText then
                    box.Text = inp.Text
                    return
                end
                inp.Text, inp.Value, box.Text = nextText, nextText, nextText
                if (cfg.Live or cfg.Finished == false) and sanitize(nextText, false) then
                    if debounce then
                        dbGen = dbGen + 1
                        local g = dbGen
                        task.delay(debounce, function()
                            if g == dbGen and row.Parent and cfg.Callback then
                                cfg.Callback(box.Text, false)
                            end
                        end)
                    else
                        cfg.Callback(box.Text, false)
                    end
                end
            end)
            local function setEnabled(v)
                local d = not v
                disabled = d
                setRowDim(row, face, d)
                lbl.TextTransparency = d and 0.5 or 0
                box.TextEditable = not d
                box.Active = not d
                box.TextTransparency = d and 0.5 or 0
                field.BackgroundTransparency = d and 0.45 or 0
                if d then
                    dbGen = dbGen + 1
                    box:ReleaseFocus()
                    focused = false
                end
                renderField(true)
            end
            return finishElement("Input", inp, cfg, row, { field, box }, nil, setEnabled)
        end

        return addInput
    end
end)()
components.Button = (function()
    return function(ctx)
        local createInstance = ctx.New
        local tween = ctx.tween
        local killTween = ctx.killTween
        local theme = ctx.theme
        local geometry = ctx.GEO
        local fonts = ctx.F

        local function addButton(section, cfg)
            cfg = cfg or {}
            local primary = cfg.Primary and true or false
            local btext = tostring(cfg.Text or "Button")
            local plain = cfg.Inline and cfg.Icon and btext == ""
            local wUD = ctx.toWidth(cfg.Width, UDim.new(1, 0))
            if type(cfg.Width) == "string" and string.find(string.lower(cfg.Width), "auto", 1, true) then
                wUD = UDim.new(0, math.max(46, ctx.rnd(ctx.measureText(btext, 14, fonts.Semibold)) + 28))
            end
            local shell = createInstance("Frame", {
                Size = UDim2.new(wUD.Scale, wUD.Offset, 0, geometry.RowH),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 1,
                Parent = section.Rows,
            })
            local btn = createInstance("TextButton", {
                Position = UDim2.new(0, 0, 0, 0),
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundColor3 = primary and theme.Accent or theme.Overlay,
                BackgroundTransparency = plain and 1 or 0,
                Text = btext,
                FontFace = fonts.Semibold,
                TextSize = 14,
                TextColor3 = primary and theme.OnAccent or theme.TextMuted,
                TextTruncate = Enum.TextTruncate.AtEnd,
                AutoButtonColor = false,
                BorderSizePixel = 0,
                ZIndex = 2,
                Parent = shell,
            })
            ctx.corner(btn, geometry.RowRadius)
            if not plain then
                ctx.padding(btn, 0, 14, 0, 14)
            end
            local disabled, hovered, pressed, selected = false, false, false, false
            local function render(immediate)
                if plain then
                    return
                end
                local base = primary and theme.Accent or theme.Overlay
                local hover = primary and theme.AccentHover or theme.RowHover
                local active = not disabled and hovered
                local background = active and hover or base
                if pressed and not disabled then
                    background = hover:Lerp(theme.Surface, 0.28)
                end
                local foreground = primary and ctx.foreground(background)
                    or ((active or pressed) and not disabled and theme.Text or theme.TextMuted)
                if selected then
                    foreground = theme.AccentText
                end
                if cfg.Risky then
                    foreground = theme.Error
                end
                local properties = {
                    BackgroundColor3 = background,
                    TextColor3 = foreground,
                    BackgroundTransparency = disabled and 0.45 or 0,
                    TextTransparency = disabled and 0.5 or 0,
                }
                if immediate then
                    for property, value in pairs(properties) do
                        killTween(btn, property)
                        btn[property] = value
                    end
                else
                    tween(btn, pressed and 0.07 or 0.13, properties)
                end
            end
            theme:Watch(btn, function()
                render(true)
            end)
            btn.MouseEnter:Connect(function()
                hovered = true
                render(false)
            end)
            btn.MouseLeave:Connect(function()
                hovered = false
                render(false)
            end)
            btn.InputBegan:Connect(function(input)
                if disabled or not ctx.input.IsPointer(input) then
                    return
                end
                if
                    not ctx.input.Begin(shell, input, function() end, function()
                        pressed = false
                        if btn.Parent then
                            render(false)
                        end
                    end)
                then
                    return
                end
                pressed = true
                render(false)
            end)
            shell:GetPropertyChangedSignal("Visible"):Connect(function()
                if shell.Visible then
                    return
                end
                ctx.input.Cancel(shell)
                hovered, pressed = false, false
                render(true)
            end)
            local armed = false
            btn.Activated:Connect(function()
                if disabled then
                    return
                end
                if cfg.DoubleClick and not armed then
                    armed = true
                    btn.Text = cfg.ConfirmText or "Confirm?"
                    task.delay(2, function()
                        if armed and btn.Parent then
                            btn.Text = btext
                        end
                        armed = false
                    end)
                    return
                end
                if armed then
                    btn.Text = btext
                end
                armed = false
                if cfg.Callback then
                    cfg.Callback()
                end
            end)
            ctx.registerSearch(shell, btext, section)
            local b = { Button = btn }
            function b:SetSelected(value)
                selected = value == true
                render(true)
            end
            function b:SetText(text)
                self:Set(text)
            end
            function b:Set(text)
                btext = tostring(text)
                btn.Text = btext
                ctx.registerSearch(shell, btn.Text, section)
            end
            local function setEnabled(v)
                disabled = not v
                if disabled then
                    ctx.input.Cancel(shell)
                    pressed = false
                end
                render(true)
            end
            return ctx.finishElement("Button", b, cfg, shell, { btn }, nil, setEnabled)
        end

        return addButton
    end
end)()
components.Paragraph = (function()
    return function(ctx)
        local createInstance = ctx.New
        local padding = ctx.padding
        local theme = ctx.theme
        local fonts = ctx.F
        local geometry = ctx.GEO
        local registerSearch = ctx.registerSearch
        local finishElement = ctx.finishElement

        local function addParagraph(section, cfg)
            cfg = cfg or {}
            local lbl = createInstance("TextLabel", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                FontFace = fonts.Regular,
                TextSize = cfg.Size or 14,
                RichText = cfg.RichText == true,
                LineHeight = 1.2,
                TextColor3 = theme:Slot("TextMuted"),
                TextXAlignment = section.IsKeyTab and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextWrapped = cfg.DoesWrap ~= false,
                Text = tostring(cfg.Text or ""),
                Parent = section.Rows,
            })
            padding(lbl, 5, geometry.RowPad, 5, geometry.RowPad)
            registerSearch(lbl, cfg.Text, section)
            local p = { Label = lbl }
            function p:Set(text)
                lbl.Text = tostring(text or "")
                registerSearch(lbl, lbl.Text, section)
            end
            local function setEnabled(v)
                lbl.TextTransparency = v and 0 or 0.5
            end
            return finishElement("Paragraph", p, cfg, lbl, { lbl }, nil, setEnabled)
        end

        return addParagraph
    end
end)()
components.Image = (function()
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
end)()
components.Row = (function()
    return function(ctx)
        local rnd = ctx.rnd
        local createInstance = ctx.New
        local geometry = ctx.GEO
        local finishElement = ctx.finishElement

        local function addRowContainer(section, cfg)
            cfg = cfg or {}
            local gap = tonumber(cfg.Gap) or geometry.GridGap
            if gap ~= gap or math.abs(gap) == math.huge then
                gap = geometry.GridGap
            end
            gap = math.max(0, gap)
            local container = createInstance("Frame", {
                Size = UDim2.new(1, 0, 0, geometry.RowH),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = section.Rows,
            })
            createInstance("UIListLayout", {
                Padding = UDim.new(0, gap),
                SortOrder = Enum.SortOrder.LayoutOrder,
                FillDirection = Enum.FillDirection.Horizontal,
                Parent = container,
            })
            local r = {
                Frame = container,
                Rows = container,
                _parent = section,
                _tab = section._tab,
                _isRow = true,
                _cells = {},
                _children = {},
            }
            local function layoutCells()
                local count = #r._cells
                if count == 0 then
                    return
                end
                local flexible = 0
                local fixedScale, fixedOffset = 0, 0
                for _, cell in ipairs(r._cells) do
                    if cell.fixed then
                        fixedScale = fixedScale + cell.frame.Size.X.Scale
                        fixedOffset = fixedOffset + cell.frame.Size.X.Offset
                    else
                        flexible = flexible + 1
                    end
                end

                local availableScale = math.max(0, 1 - fixedScale)
                local reserved = fixedOffset + gap * (count - 1)
                local width = container.AbsoluteSize.X / (ctx.state.scale or 1)
                local scale = flexible > 0 and availableScale / flexible or 0
                local offset = flexible > 0 and -rnd(reserved / flexible) or 0
                if width > 0 and width * scale + offset < 0 then
                    scale, offset = 0, 0
                end
                for index, cell in ipairs(r._cells) do
                    cell.frame.LayoutOrder = index
                    if not cell.fixed then
                        cell.frame.Size = UDim2.new(scale, offset, 0, cell.frame.Size.Y.Offset)
                    end
                end
            end

            local function addCell(el, config)
                local cell = { frame = el._row, fixed = config and config.Width ~= nil or false }
                table.insert(r._children, el)
                table.insert(r._cells, cell)
                cell.frame.Destroying:Connect(function()
                    local index = table.find(r._cells, cell)
                    if index then
                        table.remove(r._cells, index)
                    end
                    index = table.find(r._children, el)
                    if index then
                        table.remove(r._children, index)
                    end
                    if container.Parent then
                        layoutCells()
                    end
                end)
                layoutCells()
            end
            container:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutCells)

            ctx.install(r, r, addCell)
            finishElement("Row", r, cfg, container, { container })
            local baseDestroy = r.Destroy
            function r:Destroy()
                for _, child in ipairs(table.clone(r._children)) do
                    child:Destroy()
                end
                baseDestroy(self)
            end
            return r
        end

        return addRowContainer
    end
end)()
local reborn = {
    Version = "0.16.13",
    NotificationsEnabled = true,
    Options = {},
    Toggles = {},
    _windows = {},
    _widgets = {},
    _configs = {},
}

local core = createCore(themeModule, createAnimation, createFade)

function reborn:Unload()
    for _, fn in ipairs(self._cleanup or {}) do
        core.runCleanup(fn)
    end
    self._cleanup = nil
    for _, widget in ipairs(table.clone(self._widgets)) do
        core.runCleanup(widget.Destroy, widget)
    end
    table.clear(self._widgets)
    for i = #self._windows, 1, -1 do
        local window = self._windows[i]
        core.runCleanup(window.Destroy, window)
    end
    self._windows = {}
    if self._toastGui then
        core.runCleanup(self._toastGui.Destroy, self._toastGui)
        self._toastGui = nil
        self._toastLayer = nil
    end
end

reborn.Destroy = reborn.Unload

components.Media.Photos = components.Photos
reborn.Theme = themeModule.Default
reborn.Themes = themeModule.Presets
reborn.ThemeNames = themeModule.Names
reborn.KeyVerifier = createKeyVerifier(core.HttpService, components.Media.Runtime)
components.KeyVerifier = reborn.KeyVerifier
local icons = createIcons(core)
local notifications = createNotifications(reborn, core, themeModule, icons)
createWindow(
    reborn,
    core,
    themeModule,
    icons,
    notifications,
    components,
    attachConfig,
    createNavigation,
    createPopovers,
    createLifecycle,
    createInput,
    createComponentContext,
    bindKeybinds,
    createTooltip,
    createPillLayout,
    createWindowTabs,
    createWindowChrome
)
createWidget(
    reborn,
    core,
    themeModule,
    icons,
    notifications,
    components,
    attachConfig,
    createPopovers,
    createLifecycle,
    createInput,
    createComponentContext,
    bindKeybinds,
    createTooltip
)

components.LibraryTools(reborn, core, icons)
addKeyWindow(reborn, themeModule)

return reborn
