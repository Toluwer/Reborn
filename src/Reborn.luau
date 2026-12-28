local Theme = (function()
    local DEFAULT_THEME = {
        Background   = Color3.fromRGB(17, 17, 17),
        Surface      = Color3.fromRGB(24, 24, 24),
        SectionSurface = Color3.fromRGB(30, 30, 30),
        Overlay      = Color3.fromRGB(36, 36, 36),
        Chip         = Color3.fromRGB(24, 24, 24),
        RowHover     = Color3.fromRGB(45, 45, 45),
        OptionHover  = Color3.fromRGB(45, 45, 45),
        Line         = Color3.fromRGB(48, 48, 48),
        LineStrong   = Color3.fromRGB(56, 56, 56),
        Text         = Color3.fromRGB(244, 244, 244),
        TextMuted    = Color3.fromRGB(170, 170, 170),
        TextFaint    = Color3.fromRGB(119, 119, 119),
        Accent       = Color3.fromRGB(44, 103, 197),
        AccentHover  = Color3.fromRGB(59, 120, 215),
        Success      = Color3.fromRGB(41, 211, 145),
        Error        = Color3.fromRGB(230, 60, 60),
        ToggleOff    = Color3.fromRGB(45, 45, 45),
        Handle       = Color3.fromRGB(244, 244, 244),
    }

    local UI_FONT = "rbxasset://fonts/families/BuilderSans.json"

    local F = {
        Regular  = Font.new(UI_FONT, Enum.FontWeight.Regular),
        Medium   = Font.new(UI_FONT, Enum.FontWeight.Medium),
        Semibold = Font.new(UI_FONT, Enum.FontWeight.SemiBold),
        Bold     = Font.new(UI_FONT, Enum.FontWeight.Bold),
        Mono     = Font.fromEnum(Enum.Font.Code),
    }

    local GEO = {
        WindowMaxW   = 740,
        WindowMaxH   = 550,
        MobileWindowMaxW = 640,
        MobileWindowMaxH = 480,
        WidgetMaxW   = 420,
        WidgetMaxH   = 420,
        WindowRadius = 8,
        Header       = 36,
        HeaderPad    = 14,
        WinBtn       = 44,
        WidgetHeader = 36,
        WidgetBtnW   = 32,
        WidgetInset  = 8,
        WidgetGrip   = 16,
        Sidebar      = 160,
        TabH         = 38,
        ContentPadT  = 16,
        ContentPadS  = 18,
        ContentPadB  = 22,
        SectionGap   = 20,
        SectionHeadH = 20,
        SectionHeadGap = 6,
        RowH         = 44,
        RowPad       = 12,
        RowRadius    = 6,
        RowGap       = 9,
        SwitchW      = 42,
        SwitchH      = 24,
        Knob         = 18,
        SliderH      = 62,
        SliderTrackH = 22,
        ProgressH    = 52,
        MeterLabelH  = 16,
        MeterPadTop  = 8,
        MeterValueGap = 8,
        RailH        = 4,
        HandleD      = 12,
        OptH         = 30,
        PopupRadius  = 8,
        PopupInset   = 6,
        PopupGap     = 2,
        PopupMaxRows = 7,
        ChipH        = 28,
        ChipMinW     = 40,
        ChipMaxW     = 128,
        ControlGap   = 10,
        ControlRadius = 5,
        Swatch       = 22,
        PopW         = 204,
        SVH          = 140,
        HueW         = 14,
        FieldW       = 180,
        FieldMinW    = 64,
        FieldH       = 30,
        ToastW       = 294,
        PillH        = 34,
        GridGap      = 10,
        ImageH       = 156,
        ImageMinH    = 64,
        ImageMaxH    = 400,
    }

    local names = { "Blue", "Red", "Orange", "Yellow", "Green", "Teal", "Purple", "Pink", "Gray", "White" }
    local presets = {
        Blue = DEFAULT_THEME.Accent,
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
        if brightness >= minimum then return color, brightness end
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
            hover = name == "Blue" and DEFAULT_THEME.AccentHover
                or accent:Lerp(brightness > 0.8 and black or white, 0.12)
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
        palettes[name] = palette(color, name, DEFAULT_THEME.Overlay)
    end

    local function resolve(value, overlay)
        if type(value) == "string" then
            if presets[value] then
                if overlay == DEFAULT_THEME.Overlay then return palettes[value] end
                return palette(presets[value], value, overlay)
            end
            if not value:match("^#%x%x%x%x%x%x$") then return end
            value = Color3.fromHex(value:sub(2))
        end
        if typeof(value) == "Color3" then return palette(value, nil, overlay) end
        if type(value) == "table" then
            local root = value.Accent or DEFAULT_THEME.Accent
            if typeof(root) ~= "Color3" then return end
            local hover = typeof(value.AccentHover) == "Color3" and value.AccentHover or nil
            return palette(root, not value.Accent and "Blue" or nil, overlay, hover)
        end
        return nil
    end

    local function create(initial)
        local colors = table.clone(DEFAULT_THEME)
        if type(initial) == "table" then
            for key, color in pairs(initial) do
                if typeof(color) == "Color3" then colors[key] = color end
            end
        end
        colors.Selection = colors.LineStrong
        local listeners = {}
        local methods = {}

        function methods:Watch(instance, update)
            local binding = { instance = instance, update = update }
            listeners[binding] = true
            local connection = instance.Destroying:Once(function()
                listeners[binding] = nil
            end)
            return function()
                if connection then connection:Disconnect() end
                listeners[binding] = nil
            end
        end

        function methods:Bind(instance, property, key)
            instance[property] = self[key]
            return self:Watch(instance, function(object)
                object[property] = self[key]
            end)
        end

        local current
        function methods:Set(value)
            local nextColors = resolve(value, self.Overlay)
            if not nextColors then return false end
            if current == nextColors then return true end
            current = nextColors
            self.Preset = type(value) == "string" and presets[value] and value or nil
            for key, color in pairs(nextColors) do self[key] = color end
            for binding in pairs(listeners) do
                if binding.instance.Parent then binding.update(binding.instance) end
            end
            return true
        end

        setmetatable(colors, { __index = methods })
        if not colors:Set(initial) then colors:Set("Blue") end
        return colors
    end

    return {
        Default = DEFAULT_THEME, Fonts = F, Geometry = GEO, Create = create,
        Names = table.freeze(names), Presets = table.freeze(presets), Foreground = foreground,
    }
end)()
local createAnimation = (function()
    return function(TweenService)
        local liveTweens = setmetatable({}, { __mode = "k" })

        local function detachTween(registry, animation)
            for property, current in pairs(registry) do
                if current == animation then registry[property] = nil end
            end
        end

        local function tween(instance, duration, properties, style, direction)
            local registry = liveTweens[instance] or {}
            local conflicts = {}
            for property in pairs(properties) do
                local previous = registry[property]
                if previous then conflicts[previous] = true end
            end
            for previous in pairs(conflicts) do
                detachTween(registry, previous)
                previous:Cancel()
            end

            local animation = TweenService:Create(instance, TweenInfo.new(
                duration,
                style or Enum.EasingStyle.Quad,
                direction or Enum.EasingDirection.Out
            ), properties)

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
            if not registry then return end
            local animation = registry[property]
            if not animation then return end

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
            if animation.PlaybackState == Enum.PlaybackState.Cancelled then return end
            animation.Completed:Once(function(playback)
                if playback == Enum.PlaybackState.Completed then callback() end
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
            if instance:IsA("GuiObject") then add("BackgroundTransparency") end
            if instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox") then
                add("TextTransparency")
                add("TextStrokeTransparency")
            end
            if instance:IsA("ImageLabel") or instance:IsA("ImageButton") then add("ImageTransparency") end
            if instance:IsA("ScrollingFrame") then add("ScrollBarImageTransparency") end
            if instance:IsA("UIStroke") then add("Transparency") end
            return next(fields) and fields or nil
        end

        local function apply(instance, fields, alpha)
            for name, field in pairs(fields) do
                local current = instance[name]
                if current ~= field.last then field.base = current end
                local value = field.base + (1 - field.base) * alpha
                if current ~= value then instance[name] = value end
                field.last = instance[name]
            end
        end

        local function restore(instance, fields)
            for name, field in pairs(fields) do
                if instance[name] == field.last then instance[name] = field.base end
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
                if not driver then return end
                killTween(driver, "Value")
                for _, connection in ipairs(connections) do connection:Disconnect() end
                table.clear(connections)
                if restoreProperties ~= false then
                    for instance, fields in pairs(records) do
                        if instance == root or instance:IsDescendantOf(root) then restore(instance, fields) end
                    end
                end
                table.clear(records)
                driver:Destroy()
                driver = nil
            end

            local function start()
                if driver then return end
                driver = Instance.new("NumberValue")
                records[root] = capture(root)
                for _, instance in ipairs(root:GetDescendants()) do records[instance] = capture(instance) end
                table.insert(connections, driver:GetPropertyChangedSignal("Value"):Connect(function()
                    if driver and not destroyed then render(driver.Value) end
                end))
                table.insert(connections, root.DescendantAdded:Connect(function(instance)
                    if not driver or destroyed or not instance:IsDescendantOf(root) or records[instance] then return end
                    local fields = capture(instance)
                    if fields then
                        records[instance] = fields
                        apply(instance, fields, driver.Value)
                    end
                end))
                table.insert(connections, root.DescendantRemoving:Connect(function(instance)
                    local fields = records[instance]
                    records[instance] = nil
                    if fields and not destroyed then restore(instance, fields) end
                end))
            end

            local function set(alpha)
                if destroyed then return end
                start()
                generation = generation + 1
                killTween(driver, "Value")
                driver.Value = math.clamp(alpha, 0, 1)
                render(driver.Value)
            end

            local function play(alpha, duration, style, direction, callback)
                if destroyed then return end
                start()
                generation = generation + 1
                local current = generation
                local animation = tween(driver, duration, { Value = alpha }, style, direction)
                completed(animation, function()
                    if destroyed or generation ~= current then return end
                    render(alpha)
                    if callback then callback() end
                    if not destroyed and generation == current then reset() end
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
    return function(Theme, createAnimation, createFade)
        local F = Theme.Fonts

        local TweenService = game:GetService("TweenService")
        local UserInputService = game:GetService("UserInputService")
        local TextService = game:GetService("TextService")
        local Players = game:GetService("Players")
        local HttpService = game:GetService("HttpService")

        local function rnd(x) return math.floor(x + 0.5) end
        local function clamp(v, a, b)
            if v < a then return a elseif v > b then return b end
            return v
        end

        local function toWidth(w, def)
            if type(w) == "number" then
                if w > 0 and w < 1 then return UDim.new(w, 0) end
                if w >= 1 then return UDim.new(0, rnd(w)) end
            end
            return def
        end

        local function finiteNumber(raw)
            local value = tonumber(raw)
            if value and math.abs(value) < math.huge then return value end
            return nil
        end

        local function New(className, props)
            local inst = Instance.new(className)
            local parent = nil
            if props then
                for k, v in pairs(props) do
                    if k == "Parent" then parent = v else inst[k] = v end
                end
            end
            if parent then inst.Parent = parent end
            return inst
        end

        local function corner(inst, r)
            return New("UICorner", { CornerRadius = UDim.new(0, r), Parent = inst })
        end

        local function padding(inst, t, r, b, l)
            return New("UIPadding", {
                PaddingTop = UDim.new(0, t or 0),
                PaddingRight = UDim.new(0, r or 0),
                PaddingBottom = UDim.new(0, b or 0),
                PaddingLeft = UDim.new(0, l or 0),
                Parent = inst,
            })
        end

        local function list(parent, gap, sortOrder)
            return New("UIListLayout", {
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
        local TEXT_CACHE_LIMIT = 512

        local function cacheWidth(key, width)
            if textCache[key] == nil then
                if textCacheCount >= TEXT_CACHE_LIMIT then
                    table.clear(textCache)
                    textCacheCount = 0
                end
                textCacheCount = textCacheCount + 1
            end
            textCache[key] = width
            return width
        end

        local function measureText(text, size, font)
            local key = tostring(font.Family) .. ":" .. tostring(font.Weight) .. ":" .. tostring(font.Style)
                .. ":" .. tostring(size) .. ":" .. text
            local cached = textCache[key]
            if cached ~= nil then return cached end
            if font == F.Mono then
                local ok, w = pcall(function()
                    return TextService:GetTextSize(text, size, Enum.Font.Code, Vector2.new(4096, size * 2)).X
                end)
                if ok and w then return cacheWidth(key, w) end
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
                if ok and bounds then return cacheWidth(key, bounds.X) end
                local fallback = font.Weight == Enum.FontWeight.Bold and Enum.Font.GothamBold
                    or font.Weight == Enum.FontWeight.SemiBold and Enum.Font.GothamSemibold
                    or font.Weight == Enum.FontWeight.Medium and Enum.Font.GothamMedium
                    or Enum.Font.Gotham
                local measured, w = pcall(function()
                    return TextService:GetTextSize(text, size, fallback, Vector2.new(4096, size * 2)).X
                end)
                if measured and w then return w end
            end
            return rnd(#text * size * 0.58)
        end

        local function colorToHex(c)
            local function to(v) return string.format("%02X", clamp(math.floor(v * 255 + 0.5), 0, 255)) end
            return "#" .. to(c.R) .. to(c.G) .. to(c.B)
        end

        local function hexToColor(value)
            if typeof(value) == "Color3" then return value end
            if type(value) ~= "string" then return nil end
            local hex = value:match("^#?(%x%x%x%x%x%x)$")
            if not hex then return nil end
            return Color3.fromRGB(
                tonumber(hex:sub(1, 2), 16),
                tonumber(hex:sub(3, 4), 16),
                tonumber(hex:sub(5, 6), 16)
            )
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

        local MOUSE_NAMES = {
            [Enum.UserInputType.MouseButton1] = "Left Mouse",
            [Enum.UserInputType.MouseButton2] = "Right Mouse",
            [Enum.UserInputType.MouseButton3] = "Middle Mouse",
        }

        local function resolveParent(config)
            if config and config.Parent then return config.Parent, false end
            local ok, hidden = pcall(function()
                if gethui then return gethui() end
                return nil
            end)
            if ok and type(hidden) == "Instance" then return hidden, true end
            local okCore = pcall(function()
                local probe = Instance.new("Folder")
                probe.Parent = game:GetService("CoreGui")
                probe:Destroy()
            end)
            if okCore then return game:GetService("CoreGui"), false end
            local player = Players.LocalPlayer
            if player then
                local pg = player:FindFirstChild("PlayerGui")
                if pg then return pg, false end
                local okWait, waited = pcall(function()
                    return player:WaitForChild("PlayerGui", 5)
                end)
                if okWait and waited then return waited, false end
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
                if syn and syn.protect_gui then syn.protect_gui(g) end
            end)
            pcall(function()
                if protect_gui then protect_gui(g) end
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
            return config
        end

        return {
            TweenService = TweenService,
            UserInputService = UserInputService,
            TextService = TextService,
            Players = Players,
            HttpService = HttpService,
            rnd = rnd,
            finiteNumber = finiteNumber,
            clamp = clamp,
            toWidth = toWidth,
            New = New,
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
            MOUSE_NAMES = MOUSE_NAMES,
            resolveParent = resolveParent,
            randomName = randomName,
            nextOrder = nextOrder,
            protectGui = protectGui,
            normCfg = normCfg,
        }
    end
end)()
local createIcons = (function()
    return function(Core)
        local New = Core.New
        local sourceUrl = "https://raw.githubusercontent.com/latte-soft/lucide-roblox/11213a3a4938c5594e0765d8671f2af52c5ab47e/lib/Icons.luau"

        local function moduleAt(instance)
            if not instance or typeof(instance) ~= "Instance" then return nil end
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
            if not container or typeof(container) ~= "Instance" then return nil end
            local direct = moduleAt(container:FindFirstChild("Lucide"))
            if direct then return direct end
            local packages = container:FindFirstChild("Packages")
            if packages then return moduleAt(packages:FindFirstChild("Lucide")) end
            return nil
        end

        local provider
        if typeof(script) == "Instance" then
            local parent = script.Parent
            provider = fromContainer(parent)
            if not provider and parent then provider = fromContainer(parent.Parent) end
        end
        if not provider then
            provider = fromContainer(game:GetService("ReplicatedStorage"))
        end

        local catalog
        if not provider then
            local ok, source = pcall(function() return game:HttpGet(sourceUrl) end)
            if not ok or type(source) ~= "string" or source == "" then
                ok, source = pcall(function()
                    return game:GetService("HttpService"):GetAsync(sourceUrl)
                end)
            end
            if ok and type(source) == "string" and type(loadstring) == "function" then
                local compiled = loadstring(source)
                if compiled then
                    local loaded, data = pcall(compiled)
                    if loaded and type(data) == "table"
                        and type(data["48px"]) == "table"
                        and type(data["256px"]) == "table" then
                        catalog = data
                    end
                end
            end
        end

        if not provider and not catalog then
            warn("[Reborn] Lucide icons unavailable. Install latte-soft/lucide-icons or allow access to its pinned catalog.")
        end

        local resolved = {}
        local function getAsset(name, size)
            if type(name) ~= "string" then return nil end
            name = name:lower():match("^%s*(.-)%s*$")
            local iconSize = size and size > 48 and 256 or 48
            local cacheKey = name .. ":" .. iconSize
            if resolved[cacheKey] ~= nil then
                return resolved[cacheKey] or nil
            end

            local asset
            if provider then
                local ok, result = pcall(provider.GetAsset, name, iconSize)
                if ok and type(result) == "table" and type(result.Url) == "string"
                    and typeof(result.ImageRectSize) == "Vector2"
                    and typeof(result.ImageRectOffset) == "Vector2" then
                    asset = result
                end
            elseif catalog then
                local entry = catalog[iconSize == 48 and "48px" or "256px"][name]
                if type(entry) == "table" and type(entry[1]) == "number"
                    and type(entry[2]) == "table" and type(entry[3]) == "table" then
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
            if not asset and (provider or catalog) then return nil end
            return New("ImageLabel", {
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
            Provider = provider,
            Available = provider ~= nil or catalog ~= nil,
        }
    end
end)()
local createNotifications = (function()
    return function(Reborn, Core, Theme, Icons)
        local DEFAULT_THEME = Theme.Default
        local F = Theme.Fonts
        local GEO = Theme.Geometry
        local icon = Icons.Create
        local New = Core.New
        local corner = Core.corner
        local padding = Core.padding
        local tween = Core.tween
        local killTween = Core.killTween
        local completed = Core.completed
        local measureText = Core.measureText
        local resolveParent = Core.resolveParent
        local randomName = Core.randomName
        local protectGui = Core.protectGui

        local TOAST_TYPES = {
            info    = { color = DEFAULT_THEME.Accent,  name = "info" },
            success = { color = DEFAULT_THEME.Success, name = "circle-check" },
            error   = { color = DEFAULT_THEME.Error,   name = "circle-x" },
        }

        local function buildToastLayer(gui, theme, getScale)
            local layer = New("Frame", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -18, 0, 18),
                Size = UDim2.new(0, GEO.ToastW, 1, -36),
                BackgroundTransparency = 1,
                ClipsDescendants = false,
                ZIndex = 50,
                Parent = gui,
            })
            local state = { items = {} }

            local function toastHeight(cfg)
                local desc = tostring(cfg.Description or "")
                if desc == "" then return 38 end
                local lines = 1
                local w = measureText(desc, 12, F.Regular)
                lines = math.max(1, math.ceil(w / math.max(GEO.ToastW - 39, 40)))
                return 22 + math.max(16, 18 + (lines * 15 + 4))
            end

            local function relayout(animate)
                local y = 0
                for _, item in ipairs(state.items) do
                    local h = item.toast.AbsoluteSize.Y / (getScale and getScale() or 1)
                    if h < 12 then h = item.estH or 46 end
                    if animate then
                        tween(item.toast, 0.18, { Position = UDim2.new(0, 0, 0, y) })
                    else
                        killTween(item.toast, "Position")
                        item.toast.Position = UDim2.new(0, 0, 0, y)
                    end
                    y = y + h + 8
                end
            end

            local function cancelExpiry(item)
                if not item.expiry then return end
                local expiry = item.expiry
                item.expiry = nil
                task.cancel(expiry)
            end

            local function dismiss(item)
                if item.closed then return end
                item.closed = true
                cancelExpiry(item)
                local index = table.find(state.items, item)
                if index then table.remove(state.items, index) end
                if not item.toast.Parent or not layer.Parent then return end
                local exit = tween(item.toast, 0.22, { Position = UDim2.new(0, GEO.ToastW + 18, 0, item.toast.Position.Y.Offset) })
                completed(exit, function()
                    if item.toast.Parent then item.toast:Destroy() end
                end)
                relayout(true)
            end

            local function notify(cfg)
                if not layer.Parent then return end
                cfg = cfg or {}
                local estimatedHeight = toastHeight(cfg)
                if not layer.Parent then return end
                local kind = TOAST_TYPES[cfg.Type] or TOAST_TYPES.info
                local toast = New("Frame", {
                    Position = UDim2.new(0, GEO.ToastW + 18, 0, 0),
                    Size = UDim2.new(0, GEO.ToastW, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = theme.Overlay,
                    BackgroundTransparency = 0.06,
                    BorderSizePixel = 0,
                    Parent = layer,
                })
                corner(toast, 8)
                padding(toast, 11, 12, 11, 12)

                local ic = icon(toast, kind.name, 16, kind.color)
                ic.Position = UDim2.new(0, 0, 0, 0)

                New("TextLabel", {
                    Position = UDim2.new(0, 27, 0, 0),
                    Size = UDim2.new(1, -27, 0, 16),
                    BackgroundTransparency = 1,
                    FontFace = F.Semibold,
                    TextSize = 13,
                    TextColor3 = theme.Text,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Text = tostring(cfg.Title or "Notification"),
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = toast,
                })
                local desc = New("TextLabel", {
                    Position = UDim2.new(0, 27, 0, 18),
                    Size = UDim2.new(1, -27, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    FontFace = F.Regular,
                    TextSize = 12,
                    TextColor3 = theme.TextMuted,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Top,
                    TextWrapped = true,
                    Text = tostring(cfg.Description or ""),
                    Parent = toast,
                })
                desc.Visible = desc.Text ~= ""

                local hit = New("TextButton", {
                    Position = UDim2.new(0, -12, 0, -11),
                    Size = UDim2.new(1, 24, 1, 22),
                    BackgroundTransparency = 1,
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = 10,
                    Parent = toast,
                })
                local item = { toast = toast, closed = false, estH = estimatedHeight }
                hit.Activated:Connect(function() dismiss(item) end)
                table.insert(state.items, item)
                while #state.items > 5 do
                    dismiss(state.items[1])
                end
                relayout(false)
                local targetY = toast.Position.Y.Offset
                toast.Position = UDim2.new(0, GEO.ToastW + 18, 0, targetY)
                tween(toast, 0.24, { Position = UDim2.new(0, 0, 0, targetY) }, Enum.EasingStyle.Quint)
                task.defer(function()
                    if not item.closed and layer.Parent and item.toast.Parent then relayout(true) end
                end)
                local dur = tonumber(cfg.Duration) or 3.6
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
                    item.closed = true
                    cancelExpiry(item)
                end
                table.clear(state.items)
            end)

            return { Layer = layer, Notify = notify }
        end

        local function normNotify(a, b)
            if type(a) == "string" then
                local t = { Title = a }
                if type(b) == "string" then t.Description = b end
                return t
            end
            return a or {}
        end

        function Reborn:Notify(a, b)
            local cfg = normNotify(a, b)
            if not self.NotificationsEnabled then return end
            if #self._windows > 0 then
                local w = self._windows[#self._windows]
                w:Notify(cfg)
                return
            end
            if not self._toastGui or not self._toastGui.Parent then
                local tparent, viaHidden = resolveParent(nil)
                self._toastGui = New("ScreenGui", {
                    Name = randomName(),
                    ResetOnSpawn = false,
                    IgnoreGuiInset = true,
                    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
                    DisplayOrder = math.random(900001, 999999),
                })
                if not viaHidden then protectGui(self._toastGui) end
                self._toastGui.Parent = tparent
                self._toastLayer = buildToastLayer(self._toastGui, DEFAULT_THEME)
            end
            self._toastLayer.Notify(cfg)
        end

        return { Build = buildToastLayer, Normalize = normNotify }
    end
end)()
local attachConfig = (function()
    return function(Reborn, Core, Window, state, config)
        local HttpService = Core.HttpService

        local function sanitizeName(value)
            local name = tostring(value):gsub("[^%w%-_]", "-")
            return name ~= "" and name or "default"
        end

        local directory = "reborn/" .. sanitizeName(config.Title or "Reborn")

        local function pathFor(name)
            return directory .. "/" .. sanitizeName(name or "default") .. ".json"
        end

        local function canRead()
            return type(readfile) == "function" and type(isfile) == "function"
        end

        local function canWrite()
            return canRead() and type(writefile) == "function"
        end

        local function finite(value)
            return type(value) == "number" and value == value and math.abs(value) < math.huge
        end

        local function scalar(value)
            return type(value) == "string" or type(value) == "boolean" or finite(value)
        end

        local function snapshot(entry)
            local element = entry.el
            local kind = entry.kind

            if kind == "Toggle" then
                return element.Value == true
            elseif kind == "Slider" or kind == "ProgressBar" then
                if finite(element.Value) then return element.Value end
            elseif kind == "Dropdown" then
                if entry.cfg.Multi then
                    local values = {}
                    for _, value in ipairs(element.Value) do
                        if scalar(value) then table.insert(values, value) end
                    end
                    return values
                end
                if scalar(element.Value) then return element.Value end
            elseif kind == "Keybind" then
                return element.Name
            elseif kind == "ColorPicker" then
                return element.Hex
            elseif kind == "Input" then
                return element.Text
            elseif kind == "Image" then
                if type(element.Source) == "string" then return element.Source end
            end
            return nil
        end

        local function restore(entry, value)
            local element = entry.el
            local kind = entry.kind

            if kind == "Toggle" then
                if type(value) == "boolean" then element:Set(value, false) end
            elseif kind == "Slider" or kind == "ProgressBar" then
                local number = tonumber(value)
                if finite(number) then element:Set(number, false) end
            elseif kind == "Dropdown" then
                if entry.cfg.Multi then
                    if type(value) ~= "table" then return end
                    local values = {}
                    for _, option in ipairs(value) do
                        if not scalar(option) then return end
                        table.insert(values, option)
                    end
                    element:Set(values, false)
                elseif scalar(value) then
                    element:Set(value, false)
                end
            elseif kind == "Keybind" or kind == "Input" then
                if type(value) == "string" then element:Set(value) end
            elseif kind == "ColorPicker" then
                if type(value) == "string" then element:Set(value, false) end
            elseif kind == "Image" then
                if type(value) == "string" or finite(value) then element:SetImage(value) end
            end
        end

        local function flagOf(entry)
            local flag = entry.cfg.Flag
            if not entry.destroyed and type(flag) == "string" and flag ~= "" then
                return flag
            end
            return nil
        end

        function Window:GetConfig()
            local values = {}
            for _, entry in ipairs(state.elements) do
                local flag = flagOf(entry)
                if flag then
                    local value = snapshot(entry)
                    if value ~= nil then values[flag] = value end
                end
            end
            return values
        end

        function Window:SetConfig(vals)
            if state.destroyed or type(vals) ~= "table" then return end
            for _, entry in ipairs(table.clone(state.elements)) do
                local flag = flagOf(entry)
                if flag and vals[flag] ~= nil then
                    pcall(restore, entry, vals[flag])
                end
            end
        end

        function Window:SaveConfig(name)
            if state.destroyed then return false end
            local ok, json = pcall(function()
                return HttpService:JSONEncode(self:GetConfig())
            end)
            if not ok or type(json) ~= "string" then return false end

            local path = pathFor(name)
            if not canWrite() then
                Reborn._configs[path] = json
                return true
            end

            local written = pcall(function()
                if type(isfolder) == "function" and type(makefolder) == "function" then
                    if not isfolder("reborn") then makefolder("reborn") end
                    if not isfolder(directory) then makefolder(directory) end
                end
                writefile(path, json)
            end)
            if written then Reborn._configs[path] = nil end
            return written
        end

        function Window:LoadConfig(name)
            if state.destroyed then return nil end
            local path = pathFor(name)
            local json = Reborn._configs[path]

            if json == nil and canRead() then
                local ok, content = pcall(function()
                    if isfile(path) then return readfile(path) end
                    return nil
                end)
                if not ok then return nil end
                json = content
            end
            if type(json) ~= "string" then return nil end

            local ok, values = pcall(function()
                return HttpService:JSONDecode(json)
            end)
            if not ok or type(values) ~= "table" then return nil end

            self:SetConfig(values)
            return values
        end

        function Window:DeleteConfig(name)
            local path = pathFor(name)
            local existed = Reborn._configs[path] ~= nil

            if type(isfile) == "function" then
                local checked, onDisk = pcall(isfile, path)
                if not checked then return false end
                if onDisk then
                    if type(delfile) ~= "function" then return false end
                    local deleted = pcall(delfile, path)
                    if not deleted then return false end
                    local verified, remains = pcall(isfile, path)
                    if not verified or remains then return false end
                    existed = true
                end
            end

            Reborn._configs[path] = nil
            return existed
        end

        function Window:ListConfigs()
            local names, seen = {}, {}
            local function add(name)
                if name and not seen[name] then
                    seen[name] = true
                    table.insert(names, name)
                end
            end

            if type(listfiles) == "function" then
                local ok, files = pcall(listfiles, directory)
                if ok and type(files) == "table" then
                    for _, file in ipairs(files) do
                        add(tostring(file):match("([^/\\]+)%.json$"))
                    end
                end
            end

            local prefix = directory .. "/"
            for path in pairs(Reborn._configs) do
                if path:sub(1, #prefix) == prefix then
                    add(path:sub(#prefix + 1):match("^([^/]+)%.json$"))
                end
            end

            table.sort(names)
            return names
        end
    end
end)()
local createNavigation = (function()
    return function(context, tabsHolder, content, popovers)
        local F = context.F
        local GEO = context.GEO
        local New = context.New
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
        local normCfg = context.normCfg
        local addToggle = context.addToggle
        local addSlider = context.addSlider
        local addProgressBar = context.addProgressBar
        local addDropdown = context.addDropdown
        local addKeybind = context.addKeybind
        local addColorPicker = context.addColorPicker
        local addInput = context.addInput
        local addButton = context.addButton
        local addParagraph = context.addParagraph
        local addImage = context.addImage
        local addBackground = context.addBackground
        local addRowContainer = context.addRowContainer
        local closeAllPops = popovers.CloseAll

        local function newSection(tab, name, badge)
            local parent = tab.Page
            if tab.Columns then
                parent = tab.Columns[tab._nextCol]
                tab._nextCol = tab._nextCol == 1 and 2 or 1
            end

            local sec = New("Frame", {
                LayoutOrder = #state.sections + 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = parent,
            })

            list(sec, GEO.SectionHeadGap)

            local head = New("TextButton", {
                LayoutOrder = 1,
                Size = UDim2.new(1, 0, 0, GEO.SectionHeadH),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                AutoButtonColor = false,
                Text = "",
                Parent = sec,
            })
            local titleText = tostring(name or "")
            local title = New("TextLabel", {
                Position = UDim2.fromOffset(2, 0),
                Size = UDim2.new(1, -28, 1, 0),
                BackgroundTransparency = 1,
                FontFace = F.Semibold,
                TextSize = 13,
                TextColor3 = theme.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = titleText,
                Parent = head,
            })
            if badge then
                local btext = tostring(badge)
                local titleW = math.ceil(measureText(titleText, 13, F.Semibold))
                local badgeW = math.ceil(measureText(btext, 10, F.Bold)) + 10
                local bd = New("TextLabel", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Size = UDim2.fromOffset(0, 16),
                    BackgroundColor3 = theme.Overlay,
                    BorderSizePixel = 0,
                    FontFace = F.Bold,
                    TextSize = 10,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = btext,
                    Parent = head,
                })
                corner(bd, 4)
                theme:Bind(bd, "TextColor3", "AccentText")
                padding(bd, 0, 5, 0, 5)
                local function layoutHeading()
                    local width = math.max(0, head.AbsoluteSize.X / (state.scale or 1) - 28)
                    local badgeWidth = math.min(badgeW, math.floor(width * 0.4))
                    local gap = badgeWidth >= 16 and 8 or 0
                    bd.Visible = gap > 0
                    local available = math.max(0, width - (gap > 0 and badgeWidth + gap or 0))
                    local titleWidth = math.min(titleW, available)
                    title.Size = UDim2.new(0, available, 1, 0)
                    bd.Size = UDim2.fromOffset(badgeWidth, 16)
                    bd.Position = UDim2.new(0, 2 + titleWidth + gap, 0.5, 0)
                end
                head:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutHeading)
                layoutHeading()
            end

            local sectionInset = 8
            local body = New("CanvasGroup", {
                LayoutOrder = 2,
                Size = UDim2.new(1, 0, 0, 0),
                BackgroundColor3 = theme.SectionSurface,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = sec,
            })
            corner(body, GEO.RowRadius + 2)
            local rows = New("Frame", {
                Position = UDim2.fromOffset(sectionInset, sectionInset),
                Size = UDim2.new(1, -sectionInset * 2, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = body,
            })
            local rowLayout = list(rows, GEO.RowGap)

            local chevron = icon(head, "chevron-up", 14, theme.TextMuted)
            local chevronFallback
            if chevron then
                chevron.Position = UDim2.new(1, -18, 0.5, -7)
            else
                chevronFallback = New("TextLabel", {
                    Position = UDim2.new(1, -22, 0, 0),
                    Size = UDim2.new(0, 20, 1, 0),
                    BackgroundTransparency = 1,
                    FontFace = F.Semibold,
                    TextSize = 15,
                    TextColor3 = theme.TextMuted,
                    Text = "⌃",
                    Parent = head,
                })
            end

            local section = { Frame = sec, Rows = rows, Body = body, Header = head, _tab = tab, Collapsed = false }
            table.insert(state.sections, section)

            local function contentHeight()
                local scale = math.max(0.01, state.scale or 1)
                local rowsHeight = math.ceil(rowLayout.AbsoluteContentSize.Y / scale)
                return rowsHeight > 0 and rowsHeight + sectionInset * 2 or 0
            end

            local sectionAnimationGeneration = 0
            local sectionAnimating = false

            local function resizeBody(animate)
                if not body.Parent then return end
                local height = section.Collapsed and 0 or contentHeight()
                local target = UDim2.new(1, 0, 0, height)
                if animate then
                    sectionAnimationGeneration = sectionAnimationGeneration + 1
                    local generation = sectionAnimationGeneration
                    sectionAnimating = true
                    if section.Collapsed then
                        tween(body, 0.16, { GroupTransparency = 1 }, Enum.EasingStyle.Sine)
                    else
                        body.GroupTransparency = 1
                        tween(body, 0.22, { GroupTransparency = 0 }, Enum.EasingStyle.Sine)
                    end
                    local animation = tween(body, 0.28, { Size = target }, Enum.EasingStyle.Quint)
                    completed(animation, function()
                        if generation ~= sectionAnimationGeneration or not body.Parent then return end
                        sectionAnimating = false
                        local finalHeight = section.Collapsed and 0 or contentHeight()
                        local finalTarget = UDim2.new(1, 0, 0, finalHeight)
                        if body.Size ~= finalTarget then
                            body.Size = finalTarget
                        end
                    end)
                else
                    sectionAnimationGeneration = sectionAnimationGeneration + 1
                    sectionAnimating = false
                    killTween(body, "Size")
                    killTween(body, "GroupTransparency")
                    body.GroupTransparency = section.Collapsed and 1 or 0
                    body.Size = target
                end
            end

            function section:SetCollapsed(value, immediate)
                local collapsed = value == true
                if self.Collapsed == collapsed then return end
                self.Collapsed = collapsed
                closeAllPops()
                context.input.Cancel()
                rows.Interactable = not collapsed
                if chevron then
                    if immediate then
                        killTween(chevron, "Rotation")
                        chevron.Rotation = collapsed and 180 or 0
                    else
                        tween(chevron, 0.22,
                            { Rotation = collapsed and 180 or 0 }, Enum.EasingStyle.Quart)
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
                if not section.Collapsed and not sectionAnimating then resizeBody(false) end
            end)
            task.defer(function()
                if body.Parent and not section.Collapsed and not sectionAnimating then resizeBody(false) end
            end)

            function section:Toggle(a, b) return addToggle(section, normCfg(a, b)) end
            function section:Slider(a, b) return addSlider(section, normCfg(a, b)) end
            function section:ProgressBar(a, b) return addProgressBar(section, normCfg(a, b)) end
            function section:Dropdown(a, b) return addDropdown(section, normCfg(a, b)) end
            function section:Keybind(a, b) return addKeybind(section, normCfg(a, b)) end
            function section:ColorPicker(a, b) return addColorPicker(section, normCfg(a, b)) end
            function section:Input(a, b) return addInput(section, normCfg(a, b)) end
            function section:Button(a, b) return addButton(section, normCfg(a, b)) end
            function section:Paragraph(a, b) return addParagraph(section, normCfg(a, b)) end
            function section:Image(a, b) return addImage(section, normCfg(a, b)) end
            function section:ThemePicker(a, b) return context.addThemePicker(section, normCfg(a, b)) end
            function section:Background(a, b) return addBackground(section, normCfg(a, b)) end
            function section:Row(a, b) return addRowContainer(section, normCfg(a, b)) end
            return section
        end

        local tabGeneration = 0
        local function switchTab(tab)
            local previous = state.activeTab
            if tab == previous or state.closed or state.min or state.destroyed then return end

            context.input.Cancel()
            closeAllPops()
            if state.listening then state.listening._cancel() end
            tabGeneration = tabGeneration + 1
            local generation = tabGeneration
            local incoming = tab._scroller
            local outgoing = previous and previous._scroller
            local direction = previous and (tab._index > previous._index and 1 or -1) or 1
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
            if previous then previous._setActive(false) end
            tab._setActive(true)
            if state.onTabSelected then state.onTabSelected(tab) end

            if not outgoing then
                tab.Page.Visible = true
                incoming.Position = UDim2.new(0, 0, 0, 0)
                incoming.Visible = true
                incoming.Interactable = true
                incoming.ScrollingEnabled = true
                return
            end

            if not reversing then
                incoming.Position = UDim2.new(outgoing.Position.X.Scale + direction, outgoing.Position.X.Offset, 0, 0)
                incoming.CanvasPosition = Vector2.new(0, 0)
            end

            tab.Page.Visible = true
            incoming.Visible = true
            outgoing.Visible = true

            local duration = math.clamp(0.28 * math.abs(incoming.Position.X.Scale), 0.12, 0.28)
            tween(outgoing, duration, { Position = UDim2.new(-direction, 0, 0, 0) }, Enum.EasingStyle.Quart)
            local arrival = tween(incoming, duration, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Quart)
            completed(arrival, function()
                if generation ~= tabGeneration or state.destroyed or not incoming.Parent then return end
                outgoing.Visible = false
                previous.Page.Visible = false
                outgoing.Position = UDim2.new(0, 0, 0, 0)
                incoming.Interactable = true
                incoming.ScrollingEnabled = true
            end)
        end

        local function addTab(name, iconName)
            local btn = New("TextButton", {
                LayoutOrder = #state.tabs + 1,
                Size = UDim2.new(1, 0, 0, GEO.TabH),
                BackgroundTransparency = 1,
                BackgroundColor3 = theme.Text,
                Text = tostring(name or "Tab"),
                FontFace = F.Medium,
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
                ic.AnchorPoint = Vector2.new(0, 0.5)
                ic.Position = UDim2.new(0, -26, 0.5, 0)
                ic.ZIndex = 2
                padding(btn, 0, 12, 0, 38)
            else
                padding(btn, 0, 12, 0, 12)
            end

            local scroller = New("ScrollingFrame", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                ScrollBarThickness = 4,
                ScrollBarImageColor3 = theme.LineStrong,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                CanvasSize = UDim2.new(0, 0, 0, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ScrollingEnabled = false,
                Interactable = false,
                Visible = false,
                Parent = content,
            })
            local page = New("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Visible = false,
                Parent = scroller,
            })
            padding(page, GEO.ContentPadT, GEO.ContentPadS, GEO.ContentPadB, GEO.ContentPadS)
            local pageList = list(page, GEO.SectionGap)

            local tab = {
                Name = name,
                Button = btn,
                Page = page,
                _scroller = scroller,
                _index = #state.tabs + 1,
                Columns = nil,
                _nextCol = 1,
                _pageList = pageList,
            }

            local hovered = false
            local selected = false
            local function render()
                local foreground = (selected or (hovered and state.deviceMode ~= "mobile"))
                    and theme.Text or theme.TextMuted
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
                if ic then tween(ic, 0.12, { ImageColor3 = foreground }) end
                btn.FontFace = selected and F.Semibold or F.Medium
            end
            local function setActive(active)
                selected = active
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
                if state.onMobileSegmentPress then state.onMobileSegmentPress(tab, input) end
            end)
            tab._setActive = setActive

            function tab:Select()
                switchTab(tab)
            end

            function tab:SetColumns(n)
                if n ~= 2 then return end
                if tab.Columns then return end
                pageList:Destroy()
                tab.Columns = {}
                for i = 1, 2 do
                    local col = New("Frame", {
                        Position = UDim2.new(0.5 * (i - 1), (i == 1) and 0 or GEO.GridGap / 2, 0, 0),
                        Size = UDim2.new(0.5, -(GEO.GridGap / 2), 0, 0),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        BackgroundTransparency = 1,
                        Parent = page,
                    })
                    list(col, GEO.SectionGap)
                    tab.Columns[i] = col
                end
                local nextColumn = 1
                for _, section in ipairs(state.sections) do
                    if section._tab == tab then
                        local frame = section.Frame
                        frame.Size = UDim2.new(1, 0, 0, 0)
                        frame.Position = UDim2.new(0, 0, 0, 0)
                        frame.Parent = tab.Columns[nextColumn]
                        nextColumn = nextColumn == 1 and 2 or 1
                    end
                end
                tab._nextCol = nextColumn

            end

            function tab:Section(name2, badge2)
                return newSection(tab, name2, badge2)
            end

            table.insert(state.tabs, tab)
            popovers.TrackScroll(tab)
            if #state.tabs == 1 then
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
    return function(Core, Theme, state, gui, windowFrame, connect, viewportBounds)
        local GEO = Theme.Geometry
        local killTween = Core.killTween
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
            if index then table.remove(open, index) end
        end

        local function registerPop(row, pop, setOpen, popH, popW, alignRight)
            unregisterPop(pop)
            table.insert(open, {
                row = row,
                pop = pop,
                popH = popH,
                popW = popW,
                alignRight = alignRight == true,
                close = function() setOpen(false) end,
            })
        end

        local function closePop(pop)
            local record = find(pop)
            if record then record.close() end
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
            return point.X >= position.X - 1 and point.X <= position.X + size.X + 1
                and point.Y >= position.Y - 1 and point.Y <= position.Y + size.Y + 1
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
            local rp, rs = row.AbsolutePosition / scale, row.AbsoluteSize / scale
            local wp = windowFrame.AbsolutePosition / scale
            local wb = wp.Y + windowFrame.AbsoluteSize.Y / scale
            local topMin = wp.Y + GEO.Header * innerScale + 8
            local viewport = viewportBounds and viewportBounds()
            if viewport then
                topMin = 8
                wb = viewport.Y
                popW = math.min(popW, math.max(1, (viewport.X - 16) / innerScale))
            end
            local drawnWidth = popW * innerScale
            local drawnHeight = popH * innerScale
            local capH = wb - 8 - topMin
            if capH > 0 and drawnHeight > capH then
                drawnHeight = capH
                popH = drawnHeight / innerScale
            end
            local x = alignRight and (rp.X + rs.X - GEO.RowPad * innerScale - drawnWidth) or rp.X
            local y = rp.Y + rs.Y + 6 * innerScale
            if y + drawnHeight > wb - 8 then
                y = math.max(topMin, rp.Y - drawnHeight - 6 * innerScale)
            end
            if viewport then
                x = math.clamp(x, 8, math.max(8, viewport.X - drawnWidth - 8))
                y = math.clamp(y, topMin, math.max(topMin, wb - drawnHeight - 8))
            end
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
            return x, y, drawnHeight
        end

        local function trackTabScroll(tab)
            local scroller = tab._scroller
            local lastCanvasY = scroller.CanvasPosition.Y
            connect(scroller:GetPropertyChangedSignal("CanvasPosition"), function()
                local cy = scroller.CanvasPosition.Y
                local d = cy - lastCanvasY
                lastCanvasY = cy
                if d == 0 or state.activeTab ~= tab then return end
                if (state.scale and state.scale ~= 1)
                    or (state.contentScale and state.contentScale ~= 1) then
                    closeAll()
                    return
                end
                local wp = windowFrame.AbsolutePosition
                local wb = wp.Y + windowFrame.AbsoluteSize.Y
                local topMin = wp.Y + GEO.Header + 8
                for i = #open, 1, -1 do
                    local p = open[i]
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
            if index then table.remove(array, index) end
        end

        local function disconnect(row)
            local scope = connections[row]
            if not scope then return end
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
            if state.destroyed then return end
            local matches = {}
            local groups = {}

            for _, record in ipairs(searchRows) do
                local frame = record.frame
                if frame.Parent then
                    local visible = isVisible(frame)
                    local match = visible and (query == "" or record.text:find(query, 1, true) ~= nil)
                    if record.group then
                        local group = record.group
                        frame.Visible = visible
                        if groups[group] == nil then groups[group] = false end
                        if match then groups[group] = true end
                        if match and isVisible(group) then matches[record.section] = true end
                    else
                        frame.Visible = match
                        if match and record.section then matches[record.section] = true end
                    end
                end
            end

            for group, matched in pairs(groups) do
                if group.Parent then
                    group.Visible = isVisible(group) and (query == "" or matched)
                end
            end
            for _, section in ipairs(state.sections) do
                if section.Frame.Parent then
                    section.Frame.Visible = query == "" or matches[section] == true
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
            if query ~= "" then refreshSearch() end
        end

        local function unregisterSearch(frame)
            local record = searchByRow[frame]
            if not record then return end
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
                if hideTip then hideTip() end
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
            if entry.destroyed then return end
            entry.destroyed = true
            entry.disabled = true

            local row = entry.row
            inputRouter.Cancel(row)
            disconnect(row)

            if entry.kind == "Keybind" then
                if state.listening == entry.el then
                    if not external and entry.el._cancel then entry.el._cancel() end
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

            if not external then row:Destroy() end
            if not state.destroyed then refreshSearch() end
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
            if type(callback) == "function" then
                cfg.Callback = function(...)
                    if entry.disabled or entry.destroyed or state.destroyed then return end
                    return callback(...)
                end
                if kind == "Keybind" then el.Callback = cfg.Callback end
            else
                cfg.Callback = nil
                if kind == "Keybind" then el.Callback = nil end
            end

            function el:SetEnabled(value)
                local disabled = not value
                if entry.destroyed or state.destroyed or entry.disabled == disabled then return end
                entry.disabled = disabled
                if disabled then inputRouter.Cancel(row) end
                if setEnabled then setEnabled(not disabled) end
            end

            function el:SetVisible(value)
                if entry.destroyed or state.destroyed then return end
                entry.hidden = not value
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
                if not value and hideTip then hideTip() end
            end

            function el:SetTooltip(text)
                if entry.destroyed or state.destroyed then return end
                cfg.Tooltip = text
                if hideTip and (not text or tostring(text) == "") then hideTip() end
            end

            function el:Destroy()
                if entry.destroyed then return end
                if hideTip and not state.destroyed then hideTip() end
                destroy(entry, false)
            end

            connect(row, row.Destroying, function()
                destroy(entry, true)
            end)

            if tipHover and hosts and #hosts > 0 then
                tipHover(row, cfg, hosts)
            end
            if query ~= "" then refreshSearch() end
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
            if not capture or (owner and capture.owner ~= owner) then return end
            local previous = capture
            capture = nil
            if previous.finished then previous.finished() end
        end

        local function begin(owner, input, moved, finished)
            if not isPointer(input) or capture then return false end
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
                callback(input, processed)
            end
        end)

        connect(UserInputService.InputChanged, function(input)
            local current = capture
            if not current then return end
            if current.mouse then
                if input.UserInputType ~= mouseMovement then return end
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
    return function(Core, Theme, Icons, Components, state, theme, inputRouter, lifecycle, popovers, backgroundHost)
        local F = Theme.Fonts
        local GEO = Theme.Geometry
        local New = Core.New
        local corner = Core.corner
        local tween = Core.tween
        local killTween = Core.killTween
        local closeAllPops = popovers.CloseAll

        local rowStates = setmetatable({}, { __mode = "k" })

        local function renderRow(face, state, immediate)
            local color = state.hovered and not state.disabled and theme.RowHover or theme.Overlay
            if immediate then
                killTween(face, "BackgroundColor3")
                face.BackgroundColor3 = color
            else
                tween(face, 0.12, { BackgroundColor3 = color })
            end
            face.BackgroundTransparency = state.disabled and 0.3 or 0
        end

        local function setRowDim(row, face, disabled)
            local rowState = rowStates[row]
            if not rowState then return end
            rowState.disabled = disabled
            renderRow(face, rowState, true)
        end

        local function makeRow(section, h, w)
            local row = New("Frame", {
                Size = w and UDim2.new(w.Scale, w.Offset, 0, h) or UDim2.new(1, 0, 0, h),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 1,
                Parent = section.Rows,
            })
            local face = New("Frame", {
                Position = UDim2.new(0, 0, 0, 0),
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundColor3 = theme.Overlay,
                BorderSizePixel = 0,
                Parent = row,
            })
            corner(face, GEO.RowRadius)
            local rowState = { hovered = false, disabled = false }
            rowStates[row] = rowState
            row.MouseEnter:Connect(function()
                rowState.hovered = true
                renderRow(face, rowState, false)
            end)
            row.MouseLeave:Connect(function()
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
            local lbl = New("TextLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, GEO.RowPad, 0.5, 0),
                Size = UDim2.new(1, -(GEO.RowPad + (clear or 60)), 0, 16),
                BackgroundTransparency = 1,
                FontFace = F.Medium,
                TextSize = 14,
                TextColor3 = theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = tostring(text or ""),
                ZIndex = 5,
                Parent = row,
            })
            return lbl
        end

        local function overlayBtn(row)
            return New("TextButton", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 10,
                Parent = row,
            })
        end

        local context = {
            F = F,
            GEO = GEO,
            backgroundHost = backgroundHost,
            Media = Components.Media,
            decodeGIF = Components.GifDecoder.Decode,
            decodeImage = Components.ImageDecoder.Decode,
            MOUSE_NAMES = Core.MOUSE_NAMES,
            New = New,
            TweenService = Core.TweenService,
            UserInputService = Core.UserInputService,
            input = inputRouter,
            clamp = Core.clamp,
            closeAllPops = closeAllPops,
            colorToHex = Core.colorToHex,
            connect = lifecycle.Connect,
            corner = corner,
            finiteNumber = Core.finiteNumber,
            finishElement = lifecycle.Finish,
            fmtNum = Core.fmtNum,
            hexToColor = Core.hexToColor,
            icon = Icons.Create,
            killTween = killTween,
            completed = Core.completed,
            fade = Core.fade,
            list = Core.list,
            makeRow = makeRow,
            measureText = Core.measureText,
            mountPop = popovers.Mount,
            nextOrder = Core.nextOrder,
            normCfg = Core.normCfg,
            overlayBtn = overlayBtn,
            padding = Core.padding,
            registerPop = popovers.Register,
            registerSearch = lifecycle.RegisterSearch,
            rnd = Core.rnd,
            rowLabel = rowLabel,
            setRowDim = setRowDim,
            state = state,
            theme = theme,
            foreground = Theme.Foreground,
            toWidth = Core.toWidth,
            tween = tween,
            unregisterPop = popovers.Unregister,
        }

        context.addToggle = Components.Toggle(context)
        context.addSlider = Components.Slider(context)
        context.addProgressBar = Components.ProgressBar(context)
        context.addDropdown = Components.Dropdown(context)
        context.addKeybind = Components.Keybind(context)
        context.addColorPicker = Components.ColorPicker(context)
        context.addInput = Components.Input(context)
        context.addButton = Components.Button(context)
        context.addParagraph = Components.Paragraph(context)
        context.addImage = Components.Image(context)
        context.addRowContainer = Components.Row(context)
        local backgrounds
        local function ensureBackground()
            if not backgrounds then
                backgrounds = Components.Background(context)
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

        context.addThemePicker = Components.ThemePicker(context, Theme, Components.BackgroundSampler, Components.ThemeLens)
        return context
    end
end)()
local bindKeybinds = (function()
    return function(Core, state, inputRouter, popovers, onEscape)
        local keyDisplayName = Core.keyDisplayName

        local function matchesKeybind(keybind, input)
            return (keybind.KeyCode ~= nil and keybind.KeyCode ~= Enum.KeyCode.None and input.KeyCode == keybind.KeyCode)
                or (keybind.UserInputType ~= nil and input.UserInputType == keybind.UserInputType)
        end

        inputRouter.OnBegan(function(input, gameProcessed)
            if state.destroyed then return end
            if state.listening and input.UserInputType == Enum.UserInputType.Keyboard then
                if input.KeyCode == Enum.KeyCode.Escape then
                    state.listening._cancel()
                elseif input.KeyCode == Enum.KeyCode.Backspace then
                    state.listening._commit("None", nil, nil)
                else
                    state.listening._commit(keyDisplayName(input.KeyCode.Name), input.KeyCode, nil)
                end
                return
            end
            if not gameProcessed then
                for _, kb in ipairs(table.clone(state.keybinds)) do
                    if state.destroyed then return end
                    if matchesKeybind(kb, input) and kb.Callback then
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
                        if kb._renderMobileButton then kb._renderMobileButton() end
                    end
                end
            end
            if state.destroyed then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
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
                if onEscape then onEscape() else popovers.CloseAll() end
            end
        end)
        inputRouter.OnEnded(function(input, gameProcessed)
            for _, kb in ipairs(table.clone(state.keybinds)) do
                if state.destroyed then return end
                if kb.Mode == "Hold" and kb.Active and kb.Callback and matchesKeybind(kb, input) then
                    kb.Active = false
                    kb.Callback(false, kb.Name, input, gameProcessed)
                    if kb._renderMobileButton then kb._renderMobileButton() end
                end
            end
        end)
    end
end)()
local createTooltip = (function()
    return function(Core, Theme, theme, state, gui, viewportSize, root)
        local New = Core.New
        local corner = Core.corner
        local F = Theme.Fonts
        local clamp = Core.clamp
        local measureText = Core.measureText
        local tween = Core.tween
        local killTween = Core.killTween
        local completed = Core.completed

        local tipWrap = New("Frame", {
            Size = UDim2.new(0, 0, 0, 28),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 60,
            Parent = root or gui,
        })
        corner(tipWrap, 6)
        local tipScaler = New("UIScale", { Scale = 1, Parent = tipWrap })
        local tipFace = New("Frame", {
            Position = UDim2.new(0, 0, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = theme.Overlay,
            BorderSizePixel = 0,
            Parent = tipWrap,
        })
        corner(tipFace, 6)
        local tipTxt = New("TextLabel", {
            Position = UDim2.new(0, 10, 0, 0),
            Size = UDim2.new(1, -20, 1, 0),
            BackgroundTransparency = 1,
            FontFace = F.Regular,
            TextSize = 12,
            TextColor3 = theme.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = "",
            Parent = tipFace,
        })

        local tipState = { gen = 0, armed = false }
        local function hideTip()
            tipState.gen = tipState.gen + 1
            if not tipState.armed then return end
            tipState.armed = false
            tween(tipFace, 0.1, { BackgroundTransparency = 1 })
            local exit = tween(tipTxt, 0.1, { TextTransparency = 1 })
            completed(exit, function()
                if not tipState.armed and tipWrap.Parent and not state.destroyed then tipWrap.Visible = false end
            end)
        end
        local function showTip(text, row)
            local clean = tostring(text or "")
            if clean == "" then return end
            local scale = state.rootScale or state.scale or 1
            local rp, rs = row.AbsolutePosition / scale, row.AbsoluteSize / scale
            local vy = viewportSize()
            local generation = tipState.gen
            local tw = clamp(measureText(clean, 12, F.Regular) + 22, 44, 320)
            local sizeScale = math.max(0.01, state.contentScale or 1)
            tipScaler.Scale = sizeScale
            if generation ~= tipState.gen or state.destroyed or state.closed or state.min or not gui.Enabled or not row.Parent then return end
            local x = rp.X + rs.X + 12 * sizeScale
            if x + tw * sizeScale > vy.X - 10 then x = rp.X - 12 * sizeScale - tw * sizeScale end
            if x < 10 then x = 10 end
            local cy = clamp(rp.Y + rs.Y / 2, 22, vy.Y - 22)
            killTween(tipFace, "BackgroundTransparency")
            killTween(tipTxt, "TextTransparency")
            killTween(tipWrap, "Position")
            tipTxt.Text = clean
            tipWrap.Size = UDim2.new(0, tw, 0, 28)
            tipWrap.Position = UDim2.new(0, x, 0, cy + 4)
            tipWrap.Rotation = 0
            tipWrap.Visible = true
            tipFace.BackgroundTransparency = 0
            tipTxt.TextTransparency = 0
            tween(tipWrap, 0.14, { Position = UDim2.new(0, x, 0, cy) }, Enum.EasingStyle.Quint)
        end
        local function tipHover(row, cfg, hosts)
            for _, host in ipairs(hosts) do
                host.MouseEnter:Connect(function()
                    if cfg.Tooltip and tostring(cfg.Tooltip) ~= "" then
                        tipState.gen = tipState.gen + 1
                        local gen = tipState.gen
                        task.delay(0.55, function()
                            if tipState.gen ~= gen or state.destroyed or state.closed or state.min or not gui.Enabled or not row.Parent then return end
                            local ancestor = row
                            while ancestor and ancestor ~= gui do
                                if ancestor:IsA("GuiObject") and not ancestor.Visible then return end
                                ancestor = ancestor.Parent
                            end
                            if ancestor ~= gui then return end
                            tipState.armed = true
                            showTip(cfg.Tooltip, row)
                        end)
                    end
                end)
                host.MouseLeave:Connect(function()
                    tipState.gen = tipState.gen + 1
                    hideTip()
                end)
            end
        end

        local function dispose()
            tipState.gen = tipState.gen + 1
            tipState.armed = false
            if tipWrap.Parent then tipWrap.Visible = false end
        end

        return hideTip, tipHover, dispose
    end
end)()
local createWidget = (function()
    return function(Reborn, Core, Theme, Icons, Notifications, Components, attachConfig, createPopovers, createLifecycle, createInput, createComponentContext, bindKeybinds, createTooltip)
        local New = Core.New
        local corner = Core.corner
        local tween = Core.tween
        local killTween = Core.killTween
        local completed = Core.completed
        local F = Theme.Fonts
        local GEO = Theme.Geometry
        local HEADER = GEO.WidgetHeader
        local INSET = GEO.WidgetInset
        local BUTTON = GEO.WidgetBtnW

        local function viewportSize()
            local camera = workspace.CurrentCamera
            return camera and camera.ViewportSize or Vector2.new(1920, 1080)
        end

        local function number(value, default)
            local n = tonumber(value)
            if n and n == n and math.abs(n) < math.huge then return n end
            return default
        end

        function Reborn:CreateWidget(config)
            config = table.clone(config or {})
            local theme = Theme.Create(config.Theme)
            local parent = Core.resolveParent(config)
            local gui = New("ScreenGui", {
                Name = "RebornWidget",
                ResetOnSpawn = false,
                IgnoreGuiInset = true,
                ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
                DisplayOrder = Core.nextOrder(),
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
            local router = createInput(Core.UserInputService, connect)
            local maxWidth = math.clamp(number(config.MaxWidth, GEO.WidgetMaxW),
                180, GEO.WidgetMaxW)
            local minWidth = math.clamp(number(config.MinWidth, 180), 120, maxWidth)
            local width = math.clamp(number(config.Width, 290), minWidth, maxWidth)
            local maxHeight = math.clamp(number(config.MaxHeight, GEO.WidgetMaxH),
                HEADER + 24, GEO.WidgetMaxH)
            local offset = #Reborn._widgets * 24
            local position = typeof(config.Position) == "Vector2" and config.Position or Vector2.new(24 + offset, 70 + offset)

            local panel = New("Frame", {
                Position = UDim2.fromOffset(position.X, position.Y),
                Size = UDim2.fromOffset(width, HEADER + INSET * 2),
                BackgroundColor3 = theme.Surface,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Active = true,
                Parent = gui,
            })
            corner(panel, GEO.WindowRadius)
            local panelFade = Core.fade(panel)
            local backgroundHost = New("CanvasGroup", {
                Name = "BackgroundHost",
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = panel,
            })
            corner(backgroundHost, GEO.WindowRadius)
            local header = New("Frame", {
                Size = UDim2.new(1, 0, 0, HEADER),
                BackgroundTransparency = 1,
                Parent = panel,
            })
            local separator = New("Frame", {
                Position = UDim2.new(0, 0, 1, -1),
                Size = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = theme.Line,
                BorderSizePixel = 0,
                Parent = header,
            })
            local title = New("TextLabel", {
                Position = UDim2.fromOffset(GEO.RowPad, 0),
                Size = UDim2.new(1, -BUTTON * 2 - GEO.RowPad * 2, 1, 0),
                BackgroundTransparency = 1,
                Text = tostring(config.Title or "Widget"),
                FontFace = F.Semibold,
                TextSize = 14,
                TextColor3 = theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = header,
            })
            local dragZone = New("TextButton", {
                Size = UDim2.new(1, -BUTTON * 2, 1, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                Parent = header,
            })
            local function headerButton(offsetX, name, isClose)
                local button = New("TextButton", {
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, offsetX, 0, 0),
                    Size = UDim2.fromOffset(BUTTON, HEADER),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    Text = "",
                    AutoButtonColor = false,
                    Parent = header,
                })
                local extension = isClose and GEO.WindowRadius * 2 or 0
                local highlight = New("Frame", {
                    Position = UDim2.fromOffset(-extension, 0),
                    Size = UDim2.new(1, extension, 1, extension),
                    BackgroundColor3 = isClose and theme.Error or theme.RowHover,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Parent = button,
                })
                if isClose then corner(highlight, GEO.WindowRadius) end
                local glyph = Icons.Create(button, name, 16, theme.TextFaint)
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
                button.MouseEnter:Connect(function() hover(true) end)
                button.MouseLeave:Connect(function() hover(false) end)
                return button, glyph, highlight
            end
            local collapseButton, chevron = headerButton(-BUTTON, "chevron-up", false)
            local closeButton, _, closeHighlight = headerButton(0, "x", true)
            local body = New("ScrollingFrame", {
                Position = UDim2.fromOffset(0, HEADER),
                Size = UDim2.new(1, 0, 1, -HEADER),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 4,
                ScrollBarImageColor3 = theme.LineStrong,
                CanvasSize = UDim2.fromOffset(0, 0),
                ScrollingDirection = Enum.ScrollingDirection.Y,
                ClipsDescendants = true,
                Parent = panel,
            })
            local rows = New("Frame", {
                Position = UDim2.fromOffset(INSET, INSET),
                Size = UDim2.new(1, -INSET * 2, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = body,
            })
            local layout = Core.list(rows, GEO.RowGap)
            local grip = New("TextButton", {
                AnchorPoint = Vector2.new(1, 1),
                Position = UDim2.new(1, -2, 1, -2),
                Size = UDim2.fromOffset(GEO.WidgetGrip, GEO.WidgetGrip),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                Visible = config.Resizable ~= false,
                ZIndex = 10,
                Parent = panel,
            })
            local gripIcon = Icons.Create(grip, "move-diagonal-2", 13, theme.TextFaint)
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

            local popovers = createPopovers(Core, Theme, state, gui, panel, connect, viewportSize)
            local lifecycle = createLifecycle(state, popovers, router)
            local context = createComponentContext(Core, Theme, Icons, Components, state, theme, router, lifecycle, popovers, backgroundHost)
            if config.Background ~= nil then context.background:Configure(config.Background) end
            local section = { Frame = rows, Rows = rows }
            table.insert(state.sections, section)
            bindKeybinds(Core, state, router, popovers)
            local hideTip, tipHover, disposeTooltip = createTooltip(Core, Theme, theme, state, gui, viewportSize)
            lifecycle.SetTooltips(hideTip, tipHover)

            local bottomInset = config.Resizable ~= false and GEO.WidgetGrip + 2 or INSET
            local targetHeight = HEADER + INSET * 2
            local targetWidth = width
            local generation = 0
            local function contentHeight()
                return layout.AbsoluteContentSize.Y + INSET + bottomInset
            end
            local function constrainPosition()
                local viewport = viewportSize()
                local minimum = state.min and HEADER or HEADER + math.min(contentHeight(), GEO.RowH + INSET + bottomInset)
                local x = math.clamp(panel.Position.X.Offset, 0, math.max(0, viewport.X - width))
                local y = math.clamp(panel.Position.Y.Offset, 0, math.max(0, viewport.Y - minimum))
                local position = UDim2.fromOffset(x, y)
                if panel.Position ~= position then
                    killTween(panel, "Position")
                    panel.Position = position
                end
            end

            local function updateLayout(animate)
                if state.destroyed then return end
                local viewport = viewportSize()
                local limit = math.max(1, math.min(maxWidth, viewport.X - INSET * 2))
                width = math.clamp(width, math.min(minWidth, limit), limit)
                constrainPosition()
                local content = contentHeight()
                body.CanvasSize = UDim2.fromOffset(0, content)
                local available = math.max(HEADER, math.min(maxHeight, viewport.Y - panel.Position.Y.Offset))
                local height = state.min and HEADER or math.min(HEADER + content, available)
                local size = UDim2.fromOffset(width, height)
                if targetHeight == height and targetWidth == width and (animate or panel.Size == size) then
                    if state.min and panel.Size.Y.Offset == HEADER then body.Visible = false end
                    return
                end
                targetHeight, targetWidth = height, width
                if animate then
                    local transition = tween(panel, 0.20, { Size = size }, Enum.EasingStyle.Quart)
                    local current = generation
                    completed(transition, function()
                        if not state.destroyed and generation == current and state.min then body.Visible = false end
                    end)
                else
                    killTween(panel, "Size")
                    panel.Size = size
                    if state.min then body.Visible = false end
                end
            end
            local function foreground()
                if not state.destroyed then gui.DisplayOrder = Core.nextOrder() end
            end
            panel.InputBegan:Connect(function(input)
                if router.IsPointer(input) then foreground() end
            end)
            dragZone.InputBegan:Connect(function(input)
                if state.destroyed or not router.IsPointer(input) then return end
                local start = input.Position
                killTween(panel, "Position")
                local origin = panel.Position
                if router.Begin(panel, input, function(movement)
                    local delta = movement.Position - start
                    panel.Position = UDim2.fromOffset(origin.X.Offset + delta.X, origin.Y.Offset + delta.Y)
                    constrainPosition()
                    updateLayout(false)
                end) then
                    foreground()
                    hideTip()
                    popovers.CloseAll()
                end
            end)
            grip.InputBegan:Connect(function(input)
                if state.destroyed or state.min or not router.IsPointer(input) then return end
                local start = input.Position.X
                local initial = width
                if router.Begin(grip, input, function(movement)
                    width = initial + movement.Position.X - start
                    updateLayout(false)
                    constrainPosition()
                end) then
                    foreground()
                    popovers.CloseAll()
                end
            end)
            connect(layout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
                if not state.min then updateLayout(true) end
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
            local Widget = {
                Title = title.Text,
                Gui = gui,
                Theme = theme,
            }

            local function collapse(value)
                if state.destroyed or state.min == value then return end
                state.min = value
                generation = generation + 1
                router.Cancel()
                hideTip()
                popovers.CloseAll()
                if state.listening then state.listening._cancel() end
                if not value then body.Visible = true end
                body.Interactable = not value
                body.ScrollingEnabled = not value
                separator.Visible = not value
                closeHighlight.Size = UDim2.new(1, GEO.WindowRadius * 2, 1, value and 0 or GEO.WindowRadius * 2)
                grip.Visible = not value and config.Resizable ~= false
                if chevron then
                    tween(chevron, 0.20, { Rotation = value and 180 or 0 }, Enum.EasingStyle.Quart)
                end
                updateLayout(true)
            end

            local function stop(external)
                if state.destroyed then return end
                state.destroyed = true
                state.closed = true
                generation = generation + 1
                router.Destroy()
                disposeTooltip()
                if not external then
                    if state.listening then state.listening._cancel() end
                    popovers.CloseAll()
                end
                for _, connection in ipairs(connections) do connection:Disconnect() end
                table.clear(connections)
                lifecycle.DestroyAll()
                if toastLayer then
                    toastLayer.Layer:Destroy()
                    toastLayer = nil
                end
                table.clear(state.keybinds)
                table.clear(state.openPops)
                table.clear(state.sections)
                for index = #cleanups, 1, -1 do pcall(cleanups[index]) end
                table.clear(cleanups)
                if type(config.OnClose) == "function" then pcall(config.OnClose, Widget) end
            end

            local finalized = false
            local function finalize(external)
                if finalized then return end
                finalized = true
                stop(external)
                local index = table.find(Reborn._widgets, Widget)
                if index then table.remove(Reborn._widgets, index) end
                if not external then gui:Destroy() end
            end

            function Widget:AddCleanup(callback)
                if type(callback) ~= "function" then return end
                if state.destroyed then pcall(callback) else table.insert(cleanups, callback) end
            end

            function Widget:Close()
                if state.destroyed then return end
                panel.Interactable = false
                stop()
                if finalized or not gui.Parent then return end
                killTween(panel, "Size")
                panelFade.Play(1, 0.16, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, function()
                    finalize(false)
                end)
            end

            function Widget:Destroy()
                finalize(false)
            end

            function Widget:SetCollapsed(value)
                collapse(value == true)
            end

            function Widget:Minimize()
                collapse(true)
            end

            function Widget:ToggleCollapsed()
                collapse(not state.min)
            end

            function Widget:SetVisible(value)
                if state.destroyed then return end
                if not value then
                    router.Cancel()
                    hideTip()
                    popovers.CloseAll()
                    if state.listening then state.listening._cancel() end
                end
                gui.Enabled = value == true
            end

            function Widget:Notify(a, b)
                if state.destroyed or not Reborn.NotificationsEnabled then return end
                if not toastLayer then toastLayer = Notifications.Build(gui, theme) end
                toastLayer.Notify(Notifications.Normalize(a, b))
            end

            function Widget:SetTitle(value)
                if state.destroyed then return end
                Widget.Title = tostring(value or "")
                title.Text = Widget.Title
            end

            function Widget:SetPosition(value)
                if state.destroyed or typeof(value) ~= "Vector2" then return end
                panel.Position = UDim2.fromOffset(value.X, value.Y)
                constrainPosition()
                popovers.CloseAll()
                updateLayout(false)
            end

            function Widget:SetWidth(value)
                if state.destroyed then return end
                width = number(value, width)
                popovers.CloseAll()
                updateLayout(true)
                constrainPosition()
            end

            function Widget:SetTheme(value) return theme:Set(value) end

            function Widget:SetBackground(options)
                context.background:Configure(options)
                return context.background
            end

            local componentMethods = {
                Toggle = context.addToggle,
                Slider = context.addSlider,
                ProgressBar = context.addProgressBar,
                Dropdown = context.addDropdown,
                Keybind = context.addKeybind,
                ColorPicker = context.addColorPicker,
                Input = context.addInput,
                Button = context.addButton,
                Paragraph = context.addParagraph,
                Image = context.addImage,
                Background = context.addBackground,
                ThemePicker = context.addThemePicker,
                Row = context.addRowContainer,
            }
            for name, add in pairs(componentMethods) do
                Widget[name] = function(_, a, b)
                    if state.destroyed then return end
                    return add(section, Core.normCfg(a, b))
                end
            end

            local profile = table.clone(config)
            profile.Title = "Widget-" .. tostring(config.Id or Widget.Title)
            attachConfig(Reborn, Core, Widget, state, profile)
            collapseButton.Activated:Connect(function() collapse(not state.min) end)
            closeButton.Activated:Connect(function() Widget:Close() end)
            gui.Destroying:Connect(function() finalize(true) end)
            table.insert(Reborn._widgets, Widget)
            updateLayout(false)
            constrainPosition()
            panelFade.Set(1)
            panelFade.Play(0, 0.20, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
            return Widget
        end
    end
end)()
local createPillLayout = (function()
    local WIDTH = "RebornPillWidth"
    local ORDER = "RebornPillOrder"
    local GAP = 8

    return function(parent, gui, viewportSize, pillHeight, onPosition)
        local watched = {}
        local destroyed = false
        local queued = false
        local position

        local function entries()
            local result = {}
            for _, child in ipairs(parent:GetChildren()) do
                local width = child:GetAttribute(WIDTH)
                local order = child:GetAttribute(ORDER)
                if child:IsA("ScreenGui") and type(width) == "number" and width > 0 and type(order) == "number" then
                    table.insert(result, { gui = child, width = width, order = order, height = child:GetAttribute("RebornPillHeight") or pillHeight })
                end
            end
            table.sort(result, function(a, b)
                if a.order == b.order then return a.gui.Name < b.gui.Name end
                return a.order < b.order
            end)
            return result
        end

        local function refresh()
            if destroyed or gui.Parent ~= parent or (gui:GetAttribute(WIDTH) or 0) <= 0 then return end
            local active = entries()
            local limit = math.max(1, viewportSize().X - GAP * 2)
            local first, y = 1, 14
            while first <= #active do
                local last, total = first, active[first].width
                while last < #active do
                    local extra = active[last + 1].width + GAP
                    if total + extra > limit then break end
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
                    x = x + item.width + GAP
                end
                first = last + 1
                y = y + rowHeight + GAP
            end
        end

        local function schedule()
            if destroyed or queued then return end
            queued = true
            task.defer(function()
                queued = false
                refresh()
            end)
        end

        local function watch(child)
            if watched[child] or not child:IsA("ScreenGui") then return end
            watched[child] = {
                child:GetAttributeChangedSignal(WIDTH):Connect(schedule),
                child:GetAttributeChangedSignal(ORDER):Connect(schedule),
                child:GetAttributeChangedSignal("RebornPillHeight"):Connect(schedule),
            }
        end

        for _, child in ipairs(parent:GetChildren()) do watch(child) end
        local added = parent.ChildAdded:Connect(function(child)
            watch(child)
            schedule()
        end)
        local removed = parent.ChildRemoved:Connect(function(child)
            if watched[child] then
                for _, connection in ipairs(watched[child]) do connection:Disconnect() end
                watched[child] = nil
            end
            schedule()
        end)

        local function setWidth(width)
            if destroyed then return end
            local previous = gui:GetAttribute(WIDTH) or 0
            if previous <= 0 and width > 0 then
                local order = 0
                for _, item in ipairs(entries()) do order = math.max(order, item.order) end
                gui:SetAttribute(ORDER, order + 1)
                position = nil
            end
            if previous ~= width then gui:SetAttribute(WIDTH, width) end
            if width > 0 then refresh() else position = nil end
        end

        local function destroy()
            if destroyed then return end
            destroyed = true
            added:Disconnect()
            removed:Disconnect()
            for _, connections in pairs(watched) do
                for _, connection in ipairs(connections) do connection:Disconnect() end
            end
            table.clear(watched)
            if gui.Parent then gui:SetAttribute(WIDTH, 0) end
        end

        return { SetWidth = setWidth, Refresh = refresh, Destroy = destroy }
    end
end)()
local createWindow = (function()
    return function(Reborn, Core, Theme, Icons, Notifications, Components, attachConfig, createNavigation, createPopovers, createLifecycle, createInput, createComponentContext, bindKeybinds, createTooltip, createPillLayout)
        local F = Theme.Fonts
        local GEO = Theme.Geometry
        local icon = Icons.Create
        local buildToastLayer = Notifications.Build
        local normNotify = Notifications.Normalize
        local UserInputService = Core.UserInputService
        local rnd = Core.rnd
        local clamp = Core.clamp
        local New = Core.New
        local corner = Core.corner
        local list = Core.list
        local tween = Core.tween
        local killTween = Core.killTween
        local completed = Core.completed
        local measureText = Core.measureText
        local resolveParent = Core.resolveParent
        local randomName = Core.randomName
        local nextOrder = Core.nextOrder
        local protectGui = Core.protectGui

        local function createDeviceSelector(gui, theme, viewport, connect)
            local backdrop = New("Frame", {
                Name = "DeviceSelection",
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Active = true,
                ZIndex = 100,
                Parent = gui,
            })

            local card = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(432, 292),
                BackgroundColor3 = theme.Surface,
                BorderSizePixel = 0,
                Active = true,
                ClipsDescendants = true,
                ZIndex = 101,
                Parent = backdrop,
            })
            local cardCorner = corner(card, 12)
            local cardOutline = New("UIStroke", {
                Color = theme.LineStrong,
                Thickness = 1,
                Transparency = 0.28,
                Parent = card,
            })
            local cardScale = New("UIScale", { Scale = 1, Parent = card })
            local selectorContent = New("Frame", {
                Name = "DeviceOptions",
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                ZIndex = 102,
                Parent = card,
            })

            New("TextLabel", {
                Position = UDim2.fromOffset(28, 25),
                Size = UDim2.fromOffset(376, 25),
                BackgroundTransparency = 1,
                FontFace = F.Semibold,
                TextSize = 19,
                TextColor3 = theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = "Choose your device",
                ZIndex = 102,
                Parent = selectorContent,
            })
            New("TextLabel", {
                Position = UDim2.fromOffset(28, 55),
                Size = UDim2.fromOffset(376, 18),
                BackgroundTransparency = 1,
                FontFace = F.Regular,
                TextSize = 13,
                TextColor3 = theme.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = "Select the device you're using.",
                ZIndex = 102,
                Parent = selectorContent,
            })

            local function option(label, glyph, offset, available)
                local button = New("TextButton", {
                    Position = UDim2.fromOffset(offset, 104),
                    Size = UDim2.fromOffset(182, 152),
                    BackgroundColor3 = theme.Overlay,
                    BorderSizePixel = 0,
                    Text = "",
                    AutoButtonColor = false,
                    Active = true,
                    ZIndex = 102,
                    Parent = selectorContent,
                })
                corner(button, 9)
                local border = New("UIStroke", {
                    Color = theme.LineStrong,
                    Thickness = 1,
                    Transparency = 0.35,
                    Parent = button,
                })
                local art = icon(button, glyph, 30, available and theme.Text or theme.TextMuted)
                if art then
                    art.AnchorPoint = Vector2.new(0.5, 0.5)
                    art.Position = UDim2.fromOffset(91, 55)
                    art.ZIndex = 103
                end
                New("TextLabel", {
                    Position = UDim2.fromOffset(12, 100),
                    Size = UDim2.fromOffset(158, 24),
                    BackgroundTransparency = 1,
                    FontFace = F.Semibold,
                    TextSize = 15,
                    TextColor3 = available and theme.Text or theme.TextMuted,
                    Text = label,
                    ZIndex = 103,
                    Parent = button,
                })
                if available then
                    button.MouseEnter:Connect(function()
                        tween(button, 0.12, { BackgroundColor3 = theme.RowHover })
                        tween(border, 0.12, { Transparency = 0 })
                    end)
                    button.MouseLeave:Connect(function()
                        tween(button, 0.12, { BackgroundColor3 = theme.Overlay })
                        tween(border, 0.12, { Transparency = 0.35 })
                    end)
                end
                return button
            end

            local desktop = option("Desktop", "monitor", 28, true)
            local mobile = option("Mobile", "smartphone", 222, true)

            local allowFit = true
            local function lockFit()
                allowFit = false
            end
            local function fit()
                if not backdrop.Parent or not allowFit then return end
                local size = gui.AbsoluteSize
                if size.X <= 0 or size.Y <= 0 then size = viewport() end
                local preferred = math.max(0.85, math.min(size.X / 1280, size.Y / 720))
                cardScale.Scale = math.max(0.1, math.min(preferred,
                    (size.X - 28) / 432, (size.Y - 28) / 292))
            end

            connect(gui:GetPropertyChangedSignal("AbsoluteSize"), fit)
            fit()
            return backdrop, desktop, mobile, card, cardScale,
                selectorContent, cardOutline, cardCorner, lockFit
        end

        function Reborn:CreateWindow(config)
            config = table.clone(config or {})

            local theme = Theme.Create(config.Theme)

            local parent, viaHidden = resolveParent(config)

            local gui = New("ScreenGui", {
                Name = randomName(),
                ResetOnSpawn = false,
                IgnoreGuiInset = true,
                ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
                DisplayOrder = nextOrder(),
            })
            gui:SetAttribute("RebornPillOrder", 0)
            gui:SetAttribute("RebornPillWidth", 0)
            if not viaHidden then protectGui(gui) end
            gui.Parent = parent

            local conns = {}

            local function connect(signal, callback)
                local connection = signal:Connect(callback)
                table.insert(conns, connection)
                return connection
            end

            local inputRouter = createInput(UserInputService, connect)

            local camera = workspace.CurrentCamera or workspace:FindFirstChildOfClass("Camera")
            local autoScale = config.AutoScale == true
            local refreshDisplay = function() end
            local minimumLogicalWidth = GEO.Sidebar + 1 + GEO.ContentPadS * 2
                + math.max(GEO.FieldW * 2 + GEO.GridGap,
                    GEO.FieldW + GEO.RowPad * 2 + GEO.ControlGap)
            local minimumLogicalHeight = GEO.Header + GEO.ContentPadT + GEO.ContentPadB
                + 2 * (GEO.SectionHeadH + GEO.SectionHeadGap
                    + GEO.SliderH + GEO.RowH + GEO.RowGap)
            local designWidth = clamp(config.Size and config.Size.X or GEO.WindowMaxW,
                minimumLogicalWidth, GEO.WindowMaxW)
            local designHeight = clamp(config.Size and config.Size.Y or GEO.WindowMaxH,
                minimumLogicalHeight, GEO.WindowMaxH)

            local function physicalViewportSize()
                if gui.AbsoluteSize.X > 0 and gui.AbsoluteSize.Y > 0 then return gui.AbsoluteSize end
                local current = workspace.CurrentCamera or camera
                if current and current.ViewportSize.X > 0 and current.ViewportSize.Y > 0 then
                    return current.ViewportSize
                end
                return Vector2.new(1920, 1080)
            end

            local function fitScale(viewport, width, height)
                return math.max(0.01, math.min(1,
                    viewport.X * 0.96 / math.max(1, width),
                    viewport.Y * 0.88 / math.max(1, height)))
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
                local width = math.min(GEO.MobileWindowMaxW, availableWidth, physical.X * (landscape and 0.70 or 0.90))
                local height = math.min(GEO.MobileWindowMaxH, availableHeight,
                    physical.Y * (landscape and 0.78 or 0.70), width * 0.70)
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
            local root = New("Frame", {
                Name = "DisplayRoot",
                Size = UDim2.fromScale(1 / displayScale, 1 / displayScale),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = gui,
            })
            local scaler = New("UIScale", { Scale = displayScale, Parent = root })

            local function viewportSize()
                return physicalViewportSize() / displayScale
            end

            local function sizeBounds()
                local viewport = viewportSize()
                local maxWidth = math.min(GEO.WindowMaxW, viewport.X * 0.96)
                local maxHeight = math.min(GEO.WindowMaxH, viewport.Y * 0.88)
                return math.min(maxWidth, minimumLogicalWidth), math.min(maxHeight, minimumLogicalHeight),
                    maxWidth, maxHeight
            end

            local function computeSize()
                local viewport = viewportSize()
                local width = math.floor(math.min(designWidth, GEO.WindowMaxW, viewport.X * 0.96) / 2) * 2
                local height = math.floor(math.min(designHeight, GEO.WindowMaxH, viewport.Y * 0.88) / 2) * 2
                return math.max(2, width), math.max(2, height)
            end
            local W, H = computeSize()

            local state = {
                scale = displayScale,
                rootScale = displayScale,
                contentScale = 1,
                deviceSelectionPending = true,
                deviceTransitioning = false,
                deviceMode = nil,
                dragged  = false,
                min      = false,
                closed   = false,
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
                elements = {},
            }

            local Window = nil

            local windowFrame = New("Frame", {
                Name = randomName(),
                Size = UDim2.new(0, W, 0, H),
                BackgroundColor3 = theme.Surface,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = root,
            })
            local windowFade = Core.fade(windowFrame)
            local confirmFade, settleConfirm
            local winCorner = corner(windowFrame, GEO.WindowRadius)
            local windowFace = New("Frame", {
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = theme.Surface,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = windowFrame,
            })
            local faceCorner = corner(windowFace, GEO.WindowRadius)
            local backgroundHost = New("CanvasGroup", {
                Name = "BackgroundHost",
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = windowFace,
            })
            corner(backgroundHost, GEO.WindowRadius)

            local interfaceLayer = New("Frame", {
                Name = "InterfaceLayer",
                ZIndex = 2,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = windowFace,
            })
            local interfaceScaler = New("UIScale", { Scale = 1, Parent = interfaceLayer })
            local function resizeInterface()
                state.contentScale = 1
                state.rootScale = displayScale
                state.scale = displayScale
                interfaceLayer.Size = UDim2.fromOffset(W, H)
                interfaceScaler.Scale = 1
            end
            resizeInterface()

            local function recenter()
                if state.dragged or state.closed or state.min or state.restoring then return end
                killTween(windowFrame, "Position")
                local v = viewportSize()
                windowFrame.Position = UDim2.new(0, rnd(v.X / 2 - W / 2), 0, rnd(v.Y / 2 - H / 2))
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

            local function panelDivider(parent, name, position, size, rotation)
                local divider = New("Frame", {
                    Name = name,
                    Position = position,
                    Size = size,
                    BackgroundColor3 = theme.Line,
                    BackgroundTransparency = 0.78,
                    BorderSizePixel = 0,
                    Parent = parent,
                })
                New("UIGradient", {
                    Rotation = rotation,
                    Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 1),
                        NumberSequenceKeypoint.new(0.14, 0),
                        NumberSequenceKeypoint.new(0.86, 0),
                        NumberSequenceKeypoint.new(1, 1),
                    }),
                    Parent = divider,
                })
                return divider
            end

            local header = New("Frame", {
                Size = UDim2.new(1, 0, 0, GEO.Header),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 20,
                Parent = interfaceLayer,
            })
            panelDivider(header, "HeaderDivider", UDim2.new(0, 14, 1, -1), UDim2.new(1, -28, 0, 1), 0)

            local clusterW = GEO.WinBtn * 2

            local dragZone = New("Frame", {
                Position = UDim2.new(0, GEO.HeaderPad, 0, 0),
                Size = UDim2.new(1, -GEO.HeaderPad - clusterW, 0, GEO.Header),
                BackgroundTransparency = 1,
                Parent = header,
            })
            local titleLbl = New("TextLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.new(0, 0, 0, 16),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                FontFace = F.Semibold,
                TextSize = 14,
                TextColor3 = theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = tostring(config.Title or "Reborn"),
                Parent = dragZone,
            })

            local cluster = New("Frame", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.new(0, clusterW, 0, GEO.Header),
                BackgroundTransparency = 1,
                Parent = header,
            })

            local function captionBtn(x, iconName, isClose)
                local b = New("TextButton", {
                    Position = UDim2.fromOffset(x, 0),
                    Size = UDim2.new(0, GEO.WinBtn, 1, 0),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    Text = "",
                    AutoButtonColor = false,
                    Parent = cluster,
                })
                local extension = isClose and 2 * math.max(GEO.WindowRadius, GEO.PillH / 2 + 1) or 0
                local highlight = New("Frame", {
                    Position = UDim2.fromOffset(-extension, 0),
                    Size = UDim2.new(1, extension, 1, extension),
                    BackgroundColor3 = isClose and theme.Error or theme.RowHover,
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
                    tween(highlight, 0.1, { BackgroundTransparency = 0 })
                end)
                b.MouseLeave:Connect(function()
                    tween(ic, 0.1, { ImageColor3 = theme.TextFaint })
                    tween(highlight, 0.1, { BackgroundTransparency = 1 })
                end)
                return b, ic
            end

            local minBtn, minIcon = captionBtn(0, "minus", false)
            local plusIcon = icon(minBtn, "plus", 18, theme.TextFaint)
            plusIcon.Position = UDim2.new(0.5, -9, 0.5, -9)
            plusIcon.ZIndex = 2
            plusIcon.Visible = false
            local closeBtn = captionBtn(GEO.WinBtn, "x", true)

            local mobileHeader = New("Frame", {
                Name = "MobileHeader",
                Size = UDim2.new(1, 0, 0, 60),
                BackgroundTransparency = 1,
                Visible = false,
                ZIndex = 22,
                Parent = interfaceLayer,
            })
            panelDivider(mobileHeader, "HeaderDivider", UDim2.new(0, 14, 1, -1), UDim2.new(1, -28, 0, 1), 0)
            local mobileDragZone = New("Frame", {
                Position = UDim2.fromOffset(0, 0),
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Active = true,
                Parent = mobileHeader,
            })
            local mobileTitle = New("TextLabel", {
                Position = UDim2.fromOffset(14, 0),
                Size = UDim2.new(1, -28, 1, 0),
                BackgroundTransparency = 1,
                FontFace = F.Semibold,
                TextSize = 16,
                TextColor3 = theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = tostring(config.Title or "Reborn"),
                Parent = mobileDragZone,
            })
            local bodyGroup = New("Frame", {
                Position = UDim2.new(0, 0, 0, GEO.Header),
                Size = UDim2.new(1, 0, 1, -GEO.Header),
                BackgroundTransparency = 1,
                Parent = interfaceLayer,
            })

            local sidebar = New("Frame", {
                Size = UDim2.new(0, GEO.Sidebar, 1, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = bodyGroup,
            })
            local sidebarExtension = 2 * math.max(GEO.WindowRadius, GEO.PillH / 2 + 1)
            local sidebarFill = New("Frame", {
                Name = "SidebarSurface",
                Position = UDim2.fromOffset(0, -sidebarExtension),
                Size = UDim2.new(1, sidebarExtension, 1, sidebarExtension),
                BackgroundColor3 = theme.Surface,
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
            local sidebarDivider = panelDivider(bodyGroup, "SidebarDivider", UDim2.fromOffset(GEO.Sidebar, 12), UDim2.new(0, 1, 1, -24), 90)

            local tabScroller = New("ScrollingFrame", {
                Position = UDim2.fromOffset(0, 10),
                Size = UDim2.new(1, 0, 1, -20),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                ScrollBarThickness = 3,
                ScrollBarImageColor3 = theme.LineStrong,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                CanvasSize = UDim2.fromOffset(0, 0),
                Parent = sidebar,
            })
            corner(tabScroller, 24)
            local tabsHolder = New("Frame", {
                Position = UDim2.fromOffset(10, 0),
                Size = UDim2.new(1, -20, 0, 0),
                BackgroundTransparency = 1,
                ZIndex = 3,
                Parent = tabScroller,
            })
            local tabLayout = list(tabsHolder, 3)
            local segmentIndicator = New("Frame", {
                Name = "MobileSelection",
                Position = UDim2.fromOffset(4, 4),
                Size = UDim2.fromOffset(0, 40),
                BackgroundColor3 = theme.LineStrong,
                BorderSizePixel = 0,
                Visible = false,
                ZIndex = 2,
                Parent = tabScroller,
            })
            corner(segmentIndicator, 20)
            New("UIStroke", {
                Color = theme.Text,
                Thickness = 1,
                Transparency = 0.93,
                Parent = segmentIndicator,
            })
            local function tabGeometry(tab)
                if not tab or not tab.Button or not tab.Button.Parent then return nil end
                local button = tab.Button
                local scale = math.max(0.01, state.scale or 1)
                local width = button.AbsoluteSize.X / scale
                if width <= 0 then width = button.Size.X.Offset end
                if width <= 0 then return nil end
                local offset = (button.AbsolutePosition.X - tabsHolder.AbsolutePosition.X) / scale
                if tabsHolder.AbsoluteSize.X <= 0 then
                    offset = button.Position.X.Offset
                end
                return tabsHolder.Position.X.Offset + offset, width
            end

            local segmentTargetX
            local segmentTargetWidth
            local function syncSegmentIndicator(animated)
                if state.deviceMode ~= "mobile" then
                    segmentIndicator.Visible = false
                    segmentTargetX, segmentTargetWidth = nil, nil
                    return
                end
                if state.mobileSegmentDragging then return end
                local x, width = tabGeometry(state.activeTab)
                if not x or width <= 0 then return end
                local scrollX = tabScroller.CanvasPosition.X
                local visibleWidth = tabScroller.AbsoluteSize.X / math.max(0.01, state.scale)
                if x < scrollX or x + width > scrollX + visibleWidth then
                    segmentIndicator.Visible = false
                    segmentTargetX, segmentTargetWidth = nil, nil
                    return
                end
                if segmentIndicator.Visible and segmentTargetX
                    and math.abs(segmentTargetX - x) < 0.5
                    and math.abs(segmentTargetWidth - width) < 0.5 then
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

            local segmentUpdateQueued = false
            local function queueSegmentUpdate()
                if segmentUpdateQueued then return end
                segmentUpdateQueued = true
                task.defer(function()
                    segmentUpdateQueued = false
                    if not state.destroyed then syncSegmentIndicator(true) end
                end)
            end

            local content = New("Frame", {
                Position = UDim2.new(0, GEO.Sidebar + 1, 0, 0),
                Size = UDim2.new(1, -(GEO.Sidebar + 1), 1, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = bodyGroup,
            })

            local function updateTabCanvas()
                if state.deviceMode == "mobile" then
                    local count = #state.tabs
                    local width = 0
                    for _, tab in ipairs(state.tabs) do
                        width = width + math.max(0, tab.Button.Size.X.Offset)
                    end
                    width = width + math.max(0, count - 1) * tabLayout.Padding.Offset
                    tabsHolder.Size = UDim2.fromOffset(width, 40)

                    local margin = 14
                    local titleWidth = math.min(
                        math.ceil(measureText(mobileTitle.Text, mobileTitle.TextSize, F.Semibold)),
                        math.max(0, math.floor(W * 0.24)))
                    mobileTitle.Size = UDim2.fromOffset(titleWidth, 60)
                    local left = margin + titleWidth + 12
                    local available = math.max(0, W - margin - left)
                    local pillWidth = count > 0 and math.min(width + 8, available) or 0
                    local centeredX = (W - pillWidth) / 2
                    local pillX = math.max(left, math.min(centeredX, W - margin - pillWidth))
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
                    local height = tabLayout.AbsoluteContentSize.Y / math.max(0.01, state.scale)
                    tabsHolder.Size = UDim2.new(1, -20, 0, height)
                    tabScroller.CanvasSize = UDim2.fromOffset(0, height)
                end
            end
            connect(tabScroller:GetPropertyChangedSignal("CanvasPosition"), function()
                if state.deviceMode == "mobile" then syncSegmentIndicator(false) end
            end)
            connect(tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"), updateTabCanvas)
            connect(mobileHeader:GetPropertyChangedSignal("AbsoluteSize"), function()
                if state.deviceMode == "mobile" then updateTabCanvas() end
            end)
            updateTabCanvas()


            local function styleMobileTab(tab)
                local button = tab.Button
                local width = math.max(84, math.min(220,
                    math.ceil(measureText(tostring(tab.Name or "Tab"), 16, F.Semibold)) + 36))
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
                header.Visible = false
                mobileHeader.Visible = true
                bodyGroup.Position = UDim2.fromOffset(0, 60)
                bodyGroup.Size = UDim2.new(1, 0, 1, -60)
                sidebar.Visible = false
                sidebarDivider.Visible = false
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

            local pillTitleText = tostring(config.Title or "Reborn")
            local pillTitleW = rnd(measureText(pillTitleText, 14, F.Semibold))
            local pillRestW = 24 + pillTitleW
            local pill = New("TextButton", {
                AnchorPoint = Vector2.new(0.5, 0),
                Position = UDim2.new(0.5, 0, 0, 14),
                Size = UDim2.new(0, pillRestW, 0, GEO.PillH),
                BackgroundColor3 = theme.Surface,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                ClipsDescendants = true,
                Visible = false,
                ZIndex = 40,
                Parent = gui,
            })
            corner(pill, GEO.PillH / 2)
            local pillContent = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0),
                Position = UDim2.new(0.5, 0, 0, 0),
                Size = UDim2.new(0, pillRestW, 1, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = pill,
            })
            local pillTitle = New("TextLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.new(0, pillTitleW, 0, 18),
                BackgroundTransparency = 1,
                FontFace = F.Semibold,
                TextSize = 14,
                TextColor3 = theme.Text,
                TextXAlignment = Enum.TextXAlignment.Center,
                Text = pillTitleText,
                Parent = pillContent,
            })
            local morphTitle = New("TextLabel", {
                Name = "MinimizedWindowTitle",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.new(1, -24, 0, 18),
                BackgroundTransparency = 1,
                FontFace = F.Semibold,
                TextSize = 14,
                TextColor3 = theme.Text,
                TextTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = pillTitleText,
                Visible = false,
                Active = false,
                ZIndex = 45,
                Parent = windowFace,
            })
            local pillHint = New("TextLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 22 + pillTitleW, 0.5, 0),
                Size = UDim2.new(0, 0, 0, 15),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                FontFace = F.Regular,
                TextSize = 13,
                TextColor3 = theme.TextMuted,
                TextTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Center,
                Text = "Click to open",
                Parent = pillContent,
            })
            local pillClear = false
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
                local maxY = math.max(0, screen.Y - GEO.PillH)
                return Vector2.new(
                    rnd(clamp(centerX, minX, maxX)),
                    rnd(clamp(topY, minY, maxY))
                )
            end

            local function morphPosition(physicalWidth)
                local viewport = physicalViewportSize()
                local x = (viewport.X * physicalPillTarget.X.Scale + physicalPillTarget.X.Offset
                    - physicalWidth / 2) / displayScale
                local y = (viewport.Y * physicalPillTarget.Y.Scale + physicalPillTarget.Y.Offset
                    - 1) / displayScale
                return UDim2.fromOffset(x, y)
            end

            local function applyPillTarget(position)
                if state.deviceMode == "mobile" then
                    if mobilePillDragging then return end
                    local viewport = physicalViewportSize()
                    local center = mobilePillPinned or Vector2.new(
                        viewport.X * position.X.Scale + position.X.Offset,
                        viewport.Y * position.Y.Scale + position.Y.Offset
                    )
                    if not mobilePillPinned then
                        local topLeft = safeArea()
                        center = Vector2.new(center.X, math.max(center.Y, topLeft.Y + 4))
                    end
                    center = clampMobilePill(center.X, center.Y)
                    if mobilePillPinned then mobilePillPinned = center end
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
                        tween(windowFrame, 0.20, { Position = morphPosition(pillRestW + 2) }, Enum.EasingStyle.Quint)
                    end
                end
            end
            local pillLayout = createPillLayout(parent, gui, physicalViewportSize, GEO.PillH, applyPillTarget)
            local function setPillWidth(width)
                logicalPillWidth = width
                gui:SetAttribute("RebornPillHeight", GEO.PillH)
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
                        tween(windowFrame, 0.20, { Position = morphPosition(pillRestW + 2) }, Enum.EasingStyle.Quint)
                    end
                end)
            end

            local function snapPillRest()
                hoverGeneration = hoverGeneration + 1
                killTween(pill, "Size")
                killTween(pillContent, "Size")
                killTween(pillTitle, "Position")
                killTween(pillHint, "TextTransparency")
                killTween(pill, "BackgroundColor3")
                pill.Size = UDim2.new(0, pillRestW, 0, GEO.PillH)
                pillContent.Size = UDim2.new(0, pillRestW, 1, 0)
                pillTitle.Position = UDim2.fromScale(0.5, 0.5)
                pillHint.TextTransparency = 1
                pill.BackgroundColor3 = theme.Surface
            end

            local function configureMobilePill()
                pillTitleText = "Tap to open"
                pillTitleW = rnd(measureText(pillTitleText, 14, F.Semibold))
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
                if state.deviceMode == "mobile" then return end
                hoverGeneration = hoverGeneration + 1
                local generation = hoverGeneration
                if not state.min or not pill.Visible or state.destroyed then return end
                local key = Window and Window.ToggleKey or config.ToggleKey
                local hint = key and ("Click or " .. tostring(key) .. " to open") or "Click to open"
                pillHint.Text = hint
                local hintWidth = rnd(measureText(hint, pillHint.TextSize, F.Regular))
                local w = 34 + pillTitleW + hintWidth
                if generation ~= hoverGeneration or not state.min or not pill.Visible or state.destroyed then return end
                setPillWidth(w)
                tween(pill, 0.2, { Size = UDim2.new(0, w, 0, GEO.PillH) }, Enum.EasingStyle.Quint)
                tween(pillContent, 0.2, { Size = UDim2.new(0, w, 1, 0) }, Enum.EasingStyle.Quint)
                tween(pillTitle, 0.2, {
                    Position = UDim2.new(0, 12 + pillTitleW / 2, 0.5, 0),
                }, Enum.EasingStyle.Quint)
                tween(pillHint, 0.2, { TextTransparency = pillClear and 0.55 or 0 })
                tween(pill, 0.2, { BackgroundColor3 = theme.Overlay })
            end)
            pill.MouseLeave:Connect(function()
                if state.deviceMode == "mobile" then return end
                hoverGeneration = hoverGeneration + 1
                if not state.min or not pill.Visible or state.destroyed then return end
                setPillWidth(pillRestW)
                tween(pill, 0.2, { Size = UDim2.new(0, pillRestW, 0, GEO.PillH) }, Enum.EasingStyle.Quint)
                tween(pillContent, 0.2, { Size = UDim2.new(0, pillRestW, 1, 0) }, Enum.EasingStyle.Quint)
                tween(pillTitle, 0.2, {
                    Position = UDim2.fromScale(0.5, 0.5),
                }, Enum.EasingStyle.Quint)
                tween(pillHint, 0.2, { TextTransparency = 1 })
                tween(pill, 0.2, { BackgroundColor3 = theme.Surface })
            end)

            local toastLayer

            local function beginDrag(input)
                if state.closed or state.min or state.restoring or not inputRouter.IsPointer(input) then return end
                local start = input.Position
                local origin = windowFrame.Position
                if not inputRouter.Begin(windowFrame, input, function(movement)
                    killTween(windowFrame, "Position")
                    local viewport = viewportSize()
                    local delta = (movement.Position - start) / displayScale
                    if state.deviceMode == "mobile" then
                        windowFrame.Position = mobilePosition(physicalViewportSize(), W, H,
                            origin.X.Offset + delta.X, origin.Y.Offset + delta.Y)
                    else
                        local x = clamp(origin.X.Offset + delta.X, -W + 140, viewport.X - 140)
                        local y = clamp(origin.Y.Offset + delta.Y, 0, viewport.Y - GEO.Header)
                        windowFrame.Position = UDim2.new(0, rnd(x), 0, rnd(y))
                    end
                end) then return end
                state.dragged = true
                killTween(windowFrame, "Position")
            end
            dragZone.InputBegan:Connect(beginDrag)

            local popovers = createPopovers(Core, Theme, state, root, windowFrame, connect)
            local closeAllPops = popovers.CloseAll
            local lifecycle = createLifecycle(state, popovers, inputRouter)

            local grip = New("TextButton", {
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
                if state.deviceMode == "mobile" or state.closed or state.min or state.restoring
                    or not inputRouter.IsPointer(input) then return end
                local start = input.Position
                local width = windowFrame.Size.X.Offset
                local height = windowFrame.Size.Y.Offset
                if not inputRouter.Begin(grip, input, function(movement)
                    local delta = (movement.Position - start) / displayScale
                    local minWidth, minHeight, maxWidth, maxHeight = sizeBounds()
                    W = math.floor(clamp(width + delta.X, minWidth, maxWidth) / 2) * 2
                    H = math.floor(clamp(height + delta.Y, minHeight, maxHeight) / 2) * 2
                    windowFrame.Size = UDim2.fromOffset(W, H)
                    resizeInterface()
                end) then return end
                closeAllPops()
                killTween(windowFrame, "Size")
                killTween(windowFrame, "Position")
                W, H = width, height
            end)

            local morphGeneration = 0
            local headerFade = Core.fade(header)
            local mobileHeaderFade = Core.fade(mobileHeader)
            local bodyFade = Core.fade(bodyGroup)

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
                    if not part.Visible then return end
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
                if generation ~= morphGeneration or state.min or state.closed or state.destroyed then return end
                backgroundHost.GroupTransparency = 0
                backgroundHost.Visible = true
                local function revealPart(part, fade)
                    if not part.Visible then fade.Set(1) end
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
                if state.destroyed or state.min == m or state.deviceSelectionPending or state.deviceTransitioning then return end
                if m and state.closed then return end
                morphGeneration = morphGeneration + 1
                local generation = morphGeneration
                local wasRestoring = state.restoring
                state.restoring = not m
                state.min = m
                if m then
                    windowFade.Reset()
                    windowFrame.Interactable = false
                    inputRouter.Cancel()
                    closeAllPops()
                    if state.listening then state.listening._cancel() end
                    grip.Visible = false
                    minIcon.Visible = false
                    plusIcon.Visible = true
                    if not wasRestoring or not state.minPos then
                        state.minPos = { x = windowFrame.Position.X.Offset, y = windowFrame.Position.Y.Offset }
                    end
                    killTween(windowFrame, "Position")
                    killTween(windowFrame, "Size")
                    local tw = pillRestW + 2
                    setPillWidth(pillRestW)
                    killTween(morphTitle, "TextTransparency")
                    morphTitle.Visible = false
                    morphTitle.TextTransparency = 1
                    fadeMorphContent(generation)
                    task.delay(0.06, function()
                        if generation ~= morphGeneration or not state.min or state.closed or state.destroyed then return end
                        morphingToPill = true
                        tween(windowFrame, 0.36, { Position = morphPosition(tw) }, Enum.EasingStyle.Quint)
                        local morph = tween(windowFrame, 0.36, {
                            Size = UDim2.fromOffset(tw / displayScale, (GEO.PillH + 2) / displayScale),
                        }, Enum.EasingStyle.Quint)
                        tween(winCorner, 0.36, { CornerRadius = UDim.new(0, (GEO.PillH / 2 + 1) / displayScale) }, Enum.EasingStyle.Quint)
                        tween(faceCorner, 0.36, { CornerRadius = UDim.new(0, (GEO.PillH / 2 + 1) / displayScale) }, Enum.EasingStyle.Quint)
                        tween(windowFrame, 0.24, { BackgroundColor3 = theme.Surface })
                        task.delay(0.14, function()
                            if generation ~= morphGeneration or not state.min
                                or state.closed or state.destroyed or not windowFrame.Parent then return end
                            morphTitle.Text = pillTitleText
                            morphTitle.Visible = true
                            tween(morphTitle, 0.14, {
                                TextTransparency = pillClear and 0.4 or 0,
                            }, Enum.EasingStyle.Sine)
                        end)
                        completed(morph, function()
                            if generation == morphGeneration and state.min and not state.destroyed and windowFrame.Parent then
                                morphingToPill = false
                                header.Visible = false
                                mobileHeader.Visible = false
                                bodyGroup.Visible = false
                                headerFade.Reset()
                                mobileHeaderFade.Reset()
                                bodyFade.Reset()
                                local center = windowFrame.Position.X.Offset + windowFrame.Size.X.Offset / 2
                                local y = windowFrame.Position.Y.Offset + 1 / displayScale
                                killTween(windowFrame, "Position")
                                snapPillRest()
                                killTween(pillTitle, "TextTransparency")
                                pillTitle.TextTransparency = pillClear and 0.4 or 0
                                pill.Position = UDim2.new(0.5,
                                    center * displayScale - physicalViewportSize().X / 2,
                                    0, y * displayScale)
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
                    local revealNow = windowFrame.Visible and (header.Visible or mobileHeader.Visible)
                        and bodyGroup.Visible and windowFrame.Size.Y.Offset >= H * 0.65
                    if not revealNow then
                        header.Visible = false
                        mobileHeader.Visible = false
                        bodyGroup.Visible = false
                        headerFade.Reset()
                        mobileHeaderFade.Reset()
                        bodyFade.Reset()
                    end
                    minIcon.Visible = true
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
                        local tw = (pill.Size.X.Offset + 2) / displayScale
                        local screen = physicalViewportSize()
                        local center = (screen.X * pill.Position.X.Scale
                            + pill.Position.X.Offset) / displayScale
                        local top = (screen.Y * pill.Position.Y.Scale
                            + pill.Position.Y.Offset - 1) / displayScale
                        windowFrame.Position = UDim2.fromOffset(center - tw / 2, top)
                        windowFrame.Size = UDim2.fromOffset(tw, (GEO.PillH + 2) / displayScale)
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
                        tx, ty = rnd(v.X / 2 - W / 2), rnd(v.Y / 2 - H / 2)
                    end
                    local restore = tween(windowFrame, 0.34, { Size = UDim2.new(0, W, 0, H), Position = UDim2.new(0, tx, 0, ty) }, Enum.EasingStyle.Quint)
                    tween(winCorner, 0.34, { CornerRadius = UDim.new(0, GEO.WindowRadius) }, Enum.EasingStyle.Quint)
                    tween(faceCorner, 0.34, { CornerRadius = UDim.new(0, GEO.WindowRadius) }, Enum.EasingStyle.Quint)
                    tween(windowFrame, 0.3, { BackgroundColor3 = theme.Surface })
                    completed(restore, function()
                        if generation ~= morphGeneration or state.destroyed or state.closed or state.min then return end
                        if state.deviceMode == "mobile" then
                            killTween(winCorner, "CornerRadius")
                            killTween(faceCorner, "CornerRadius")
                            winCorner.CornerRadius = UDim.new(0, GEO.WindowRadius)
                            faceCorner.CornerRadius = UDim.new(0, GEO.WindowRadius)
                            killTween(morphTitle, "TextTransparency")
                            morphTitle.Visible = false
                            morphTitle.TextTransparency = 1
                            windowFrame.Size = UDim2.fromOffset(W, H)
                            windowFrame.Position = UDim2.fromOffset(tx, ty)
                            task.defer(function()
                                if generation ~= morphGeneration or state.destroyed or state.closed or state.min then return end
                                revealMorphContent(generation)
                            end)
                            task.delay(0.18, function()
                                if generation ~= morphGeneration or state.destroyed or state.closed or state.min then return end
                                state.restoring = false
                                resetMorphContent()
                                grip.Visible = false
                                windowFrame.Interactable = true
                                refreshDisplay()
                            end)
                        else
                            revealMorphContent(generation)
                            task.delay(0.18, function()
                                if generation ~= morphGeneration or state.destroyed or state.closed or state.min then return end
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
                if state.closed or state.destroyed or state.deviceSelectionPending or state.deviceTransitioning then return end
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
                    grip.Visible = state.deviceMode ~= "mobile"
                    resetMorphContent()
                    minIcon.Visible = true
                    plusIcon.Visible = false
                    killTween(windowFrame, "Position")
                    killTween(windowFrame, "Size")
                    killTween(windowFrame, "BackgroundColor3")
                    killTween(winCorner, "CornerRadius")
                    killTween(faceCorner, "CornerRadius")
                    windowFrame.Size = UDim2.new(0, W, 0, H)
                    winCorner.CornerRadius = UDim.new(0, GEO.WindowRadius)
                    faceCorner.CornerRadius = UDim.new(0, GEO.WindowRadius)
                    windowFrame.BackgroundColor3 = theme.Surface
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
                if settleConfirm then settleConfirm() end
                windowFrame.Interactable = false
                windowFade.Play(1, 0.20, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, function()
                    if state.closed and state.closeGeneration == generation and not state.destroyed and windowFrame.Parent then
                        windowFrame.Visible = false
                    end
                end)
            end

            minBtn.Activated:Connect(function()
                setMinimized(not state.min)
            end)

            local pillHoldGen = 0
            local pillHoldFired = false
            pill.InputBegan:Connect(function(input)
                if input.UserInputType ~= Enum.UserInputType.MouseButton1
                    and input.UserInputType ~= Enum.UserInputType.Touch then return end
                if not state.min or state.closed or state.destroyed then return end
                pillHoldFired = false
                pillHoldGen = pillHoldGen + 1

                if state.deviceMode == "mobile" then
                    local start = input.Position
                    local viewport = physicalViewportSize()
                    local origin = Vector2.new(
                        viewport.X * pill.Position.X.Scale + pill.Position.X.Offset,
                        viewport.Y * pill.Position.Y.Scale + pill.Position.Y.Offset
                    )
                    local moved = false
                    inputRouter.Begin(pill, input, function(movement)
                        if not state.min or state.destroyed then return end
                        local delta = movement.Position - start
                        if not moved and delta.Magnitude < 8 then return end
                        if not moved then
                            moved = true
                            pillHoldFired = true
                            mobilePillDragging = true
                            mobilePillPinned = origin
                            killTween(pill, "Position")
                            pillLayout.SetWidth(0)
                        end
                        mobilePillPinned = clampMobilePill(origin.X + delta.X, origin.Y + delta.Y)
                        pill.Position = UDim2.fromOffset(mobilePillPinned.X, mobilePillPinned.Y)
                    end, function()
                        if not moved then return end
                        pillHoldFired = true
                        mobilePillDragging = false
                        if not state.destroyed and state.min and mobilePillPinned then
                            mobilePillPinned = clampMobilePill(
                                mobilePillPinned.X, mobilePillPinned.Y)
                            physicalPillTarget = UDim2.fromOffset(
                                mobilePillPinned.X, mobilePillPinned.Y)
                            pillTarget = physicalPillTarget
                            pill.Position = physicalPillTarget
                        end
                    end)
                    return
                end

                local gen = pillHoldGen
                task.delay(3, function()
                    if gen ~= pillHoldGen or state.min ~= true or state.closed then return end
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
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    pillHoldGen = pillHoldGen + 1
                end
            end)
            pill.Activated:Connect(function()
                if not pillHoldFired and not mobilePillDragging then
                    setMinimized(false)
                end
            end)

            local function reopen()
                if not state.closed or state.unloading or state.destroyed then return end
                state.closed = false
                if state.min then setMinimized(false) end
                closeAllPops()
                state.closeGeneration = (state.closeGeneration or 0) + 1
                if not windowFrame.Visible then windowFade.Set(1) end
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

            local hideTip, tipHover, disposeTooltip = createTooltip(Core, Theme, theme, state, gui, viewportSize, root)
            lifecycle.SetTooltips(hideTip, tipHover)
            windowFrame:GetPropertyChangedSignal("Visible"):Connect(function()
                if not windowFrame.Visible then hideTip() end
            end)
            bodyGroup:GetPropertyChangedSignal("Visible"):Connect(function()
                if not bodyGroup.Visible then hideTip() end
            end)

            dragZone.InputBegan:Connect(function() closeAllPops() end)

            local confirmActive = false
            local confirmGeneration = 0
            local scrim, card

            settleConfirm = function()
                if not card then return end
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
                if not confirmActive or state.unloading then return end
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
                if state.closed or state.unloading or not confirmActive then return end
                state.unloading = true
                closeWindow()
                task.delay(0.22, function()
                    if state.unloading and gui.Parent then
                        pcall(function() Window:Destroy() end)
                    end
                end)
            end

            local function showConfirm()
                if confirmActive or state.closed then return end
                setMinimized(false)
                closeAllPops()
                if not scrim then
                    scrim = New("Frame", {
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundColor3 = Color3.new(0, 0, 0),
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        ZIndex = 30,
                        Visible = false,
                        Parent = windowFace,
                    })
                    corner(scrim, GEO.WindowRadius)
                    card = New("Frame", {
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
                    local cardFace = New("Frame", {
                        Position = UDim2.new(0, 0, 0, 0),
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundColor3 = theme.Overlay,
                        BorderSizePixel = 0,
                        Parent = card,
                    })
                    corner(cardFace, 8)
                    New("TextLabel", {
                        Position = UDim2.new(0, 20, 0, 20),
                        Size = UDim2.new(1, -40, 0, 16),
                        BackgroundTransparency = 1,
                        FontFace = F.Semibold,
                        TextSize = 14,
                        TextColor3 = theme.Text,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Text = "Close UI",
                        Parent = cardFace,
                    })
                    New("TextLabel", {
                        Position = UDim2.new(0, 20, 0, 44),
                        Size = UDim2.new(1, -40, 0, 40),
                        BackgroundTransparency = 1,
                        FontFace = F.Regular,
                        TextSize = 14,
                        TextColor3 = theme.TextMuted,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextYAlignment = Enum.TextYAlignment.Top,
                        TextWrapped = true,
                        Text = "Are you sure you want to close this window?",
                        Parent = cardFace,
                    })
                    local cancelWrap = New("Frame", {
                        Position = UDim2.new(0, 24, 0, 100),
                        Size = UDim2.new(0.5, -29, 0, 36),
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        Parent = cardFace,
                    })
                    corner(cancelWrap, 6)
                    local cancelB = New("TextButton", {
                        Position = UDim2.new(0, 0, 0, 0),
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundColor3 = theme.Surface,
                        BackgroundTransparency = 0,
                        Text = "Cancel",
                        FontFace = F.Semibold,
                        TextSize = 14,
                        TextColor3 = theme.TextMuted,
                        AutoButtonColor = false,
                        BorderSizePixel = 0,
                        Parent = cancelWrap,
                    })
                    corner(cancelB, 6)
                    local closeWrap = New("Frame", {
                        Position = UDim2.new(0.5, 5, 0, 100),
                        Size = UDim2.new(0.5, -29, 0, 36),
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        Parent = cardFace,
                    })
                    corner(closeWrap, 6)
                    local closeB = New("TextButton", {
                        Position = UDim2.new(0, 0, 0, 0),
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundColor3 = theme.Error,
                        Text = "Close",
                        FontFace = F.Semibold,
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
                    confirmFade = Core.fade(card)
                end
                confirmActive = true
                confirmGeneration = confirmGeneration + 1
                card.Size = UDim2.new(0, math.min(420, W - 48), 0, 156)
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

            closeBtn.Activated:Connect(showConfirm)

            local mobileLastTapTime = 0
            local mobileLastTapPosition
            local mobileGestureGeneration = 0
            mobileDragZone.InputBegan:Connect(function(input)
                if state.deviceMode ~= "mobile" or state.destroyed or state.closed
                    or state.min or state.restoring or state.deviceTransitioning
                    or confirmActive or not inputRouter.IsPointer(input) then return end
                if tabScroller.Parent == mobileHeader and tabScroller.Visible then
                    local position = tabScroller.AbsolutePosition
                    local size = tabScroller.AbsoluteSize
                    if input.Position.X >= position.X and input.Position.X <= position.X + size.X
                        and input.Position.Y >= position.Y
                        and input.Position.Y <= position.Y + size.Y then return end
                end
                local startingPoint = input.Position
                local startingPosition = windowFrame.Position
                local moved = false
                local held = false

                if not inputRouter.Begin(mobileDragZone, input, function(movement)
                    local delta = movement.Position - startingPoint
                    if not moved and delta.Magnitude < 9 then return end
                    if not moved then
                        moved = true
                        mobileGestureGeneration = mobileGestureGeneration + 1
                        mobileLastTapTime = 0
                        mobileLastTapPosition = nil
                        state.dragged = true
                        killTween(windowFrame, "Position")
                    end
                    windowFrame.Position = mobilePosition(physicalViewportSize(), W, H,
                        startingPosition.X.Offset + delta.X / displayScale,
                        startingPosition.Y.Offset + delta.Y / displayScale)
                end, function()
                    mobileGestureGeneration = mobileGestureGeneration + 1
                    if moved or held or state.destroyed or state.closed or state.min
                        or confirmActive then return end
                    local now = os.clock()
                    if mobileLastTapPosition and now - mobileLastTapTime <= 0.34
                        and (startingPoint - mobileLastTapPosition).Magnitude <= 28 then
                        mobileLastTapTime = 0
                        mobileLastTapPosition = nil
                        setMinimized(true)
                    else
                        mobileLastTapTime = now
                        mobileLastTapPosition = startingPoint
                    end
                end) then return end

                mobileGestureGeneration = mobileGestureGeneration + 1
                local generation = mobileGestureGeneration
                task.delay(0.7, function()
                    if generation ~= mobileGestureGeneration or moved or held
                        or state.destroyed or state.closed or state.min
                        or state.deviceMode ~= "mobile" or confirmActive then return end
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

            local context = createComponentContext(Core, Theme, Icons, Components, state, theme, inputRouter, lifecycle, popovers, backgroundHost)
            if config.Background ~= nil then context.background:Configure(config.Background) end

            local addTab = createNavigation(context, tabsHolder, content, popovers)

            state.onTabSelected = function(tab)
                syncSegmentIndicator(true)
                if state.deviceMode ~= "mobile" then return end
                local x, width = tabGeometry(tab)
                if not x then return end
                local visibleWidth = tabScroller.AbsoluteSize.X / math.max(0.01, state.scale)
                local current = tabScroller.CanvasPosition.X
                local target = current
                if x < current + 4 then
                    target = x - 4
                elseif x + width > current + visibleWidth - 4 then
                    target = x + width - visibleWidth + 4
                end
                target = clamp(target, 0,
                    math.max(0, tabScroller.CanvasSize.X.Offset - visibleWidth))
                if math.abs(target - current) > 1 then
                    tween(tabScroller, 0.30, {
                        CanvasPosition = Vector2.new(target, 0),
                    }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
                end
            end

            local segmentDragInput
            local segmentDragOrigin
            local segmentDragOffset
            local segmentDragCenter
            local segmentDragMoved = false
            local segmentPreviewTab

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
                return (input.Position.X - tabScroller.AbsolutePosition.X)
                    / math.max(0.01, state.scale) + tabScroller.CanvasPosition.X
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
                if state.deviceMode ~= "mobile" or state.deviceTransitioning
                    or state.closed or state.min or state.destroyed
                    or tab ~= state.activeTab or segmentDragInput
                    or tabScroller.ScrollingEnabled then return end
                if input.UserInputType ~= Enum.UserInputType.Touch
                    and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
                local x, width = tabGeometry(tab)
                if not x or width <= 0 then return end
                segmentDragInput = input
                segmentDragOrigin = input.Position.X
                segmentDragOffset = segmentPosition(input) - (x + width / 2)
                segmentDragCenter = x + width / 2
                segmentDragMoved = false
                segmentPreviewTab = tab
                tabScroller.ScrollingEnabled = false
            end

            local function segmentMove(input)
                if not segmentDragInput or state.deviceMode ~= "mobile" then return end
                if segmentDragInput.UserInputType == Enum.UserInputType.Touch then
                    if input ~= segmentDragInput then return end
                elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
                    return
                end
                if not segmentDragMoved
                    and math.abs(input.Position.X - segmentDragOrigin) <= 6 then return end
                segmentDragMoved = true
                state.mobileSegmentDragging = true
                segmentTargetX, segmentTargetWidth = nil, nil
                killTween(segmentIndicator, "Position")
                killTween(segmentIndicator, "Size")

                local first = state.tabs[1]
                local last = state.tabs[#state.tabs]
                local firstX, firstWidth = tabGeometry(first)
                local lastX, lastWidth = tabGeometry(last)
                if not firstX or not lastX then return end
                local desired = segmentPosition(input) - segmentDragOffset
                segmentDragCenter = clamp(desired,
                    firstX + firstWidth / 2, lastX + lastWidth / 2)
                local nearest = nearestSegment(segmentDragCenter)
                if not nearest then return end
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
                if not segmentDragInput then return end
                local original = segmentDragInput
                if original.UserInputType == Enum.UserInputType.Touch then
                    if input ~= original then return end
                elseif input.UserInputType ~= Enum.UserInputType.MouseButton1 then
                    return
                end
                local moved = segmentDragMoved
                local selected = moved and nearestSegment(segmentDragCenter) or state.activeTab
                segmentDragInput = nil
                segmentDragOrigin = nil
                segmentDragOffset = nil
                segmentDragMoved = false
                segmentPreviewTab = nil
                state.mobileSegmentDragging = false
                segmentTargetX, segmentTargetWidth = nil, nil
                tabScroller.ScrollingEnabled = tabScroller.CanvasSize.X.Offset >
                    tabScroller.Size.X.Offset + 0.5
                if moved then
                    state.mobileSuppressTabActivation = true
                    task.delay(0.1, function()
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

            connect(UserInputService.InputChanged, segmentMove)
            connect(UserInputService.InputEnded, endSegmentDrag)
            connect(UserInputService.WindowFocusReleased, function()
                if not segmentDragInput then return end
                segmentDragInput = nil
                segmentDragMoved = false
                segmentPreviewTab = nil
                state.mobileSegmentDragging = false
                segmentTargetX, segmentTargetWidth = nil, nil
                tabScroller.ScrollingEnabled = tabScroller.CanvasSize.X.Offset >
                    tabScroller.Size.X.Offset + 0.5
                for _, tab in ipairs(state.tabs) do
                    tab._setActive(tab == state.activeTab)
                end
                syncSegmentIndicator(true)
            end)

            bindKeybinds(Core, state, inputRouter, popovers, function()
                if confirmActive then
                    hideConfirm()
                else
                    closeAllPops()
                end
            end)

            Window = {
                Title = tostring(config.Title or "Reborn"),
                Theme = theme,
                Gui = gui,
            }

            local refreshPending = false
            refreshDisplay = function(force)
                if state.destroyed or state.deviceTransitioning then return end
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
                    or (autoScale and fitScale(physical, designWidth, designHeight) or 1)
                if not force and physical == lastViewport and nextScale == displayScale then return end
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
                if state.deviceMode == "mobile" then
                    W, H = mobileDimensions(physical)
                    if not state.min then
                        windowFrame.Size = UDim2.fromOffset(W, H)
                    end
                    resizeInterface()
                    local saved = state.min and state.minPos or nil
                    local previous = saved or windowFrame.Position
                    local desiredX = state.dragged and (saved and saved.x or previous.X.Offset) or nil
                    local desiredY = state.dragged and (saved and saved.y or previous.Y.Offset) or nil
                    local position = mobilePosition(physical, W, H, desiredX, desiredY)
                    if state.min and saved then
                        saved.x, saved.y = position.X.Offset, position.Y.Offset
                    else
                        killTween(windowFrame, "Position")
                        windowFrame.Position = position
                    end
                    updateTabCanvas()
                    for _, kb in ipairs(state.keybinds) do
                        if kb._refreshMobileButton then kb._refreshMobileButton() end
                    end
                    setPillWidth(logicalPillWidth)
                    if state.min then
                        pillLayout.Refresh()
                        applyPillTarget(physicalPillTarget)
                    end
                    return
                end
                local maxWidth = math.max(2, math.floor(math.min(GEO.WindowMaxW, viewport.X * 0.96) / 2) * 2)
                local maxHeight = math.max(2, math.floor(math.min(GEO.WindowMaxH, viewport.Y * 0.88) / 2) * 2)
                if W > maxWidth or H > maxHeight then
                    W, H = math.min(W, maxWidth), math.min(H, maxHeight)
                    if not state.min then windowFrame.Size = UDim2.fromOffset(W, H) end
                end
                resizeInterface()

                local function positionFor(x, y)
                    if state.dragged then
                        x = (x + W / 2) / previousViewport.X * viewport.X - W / 2
                        y = (y + H / 2) / previousViewport.Y * viewport.Y - H / 2
                    else
                        x, y = (viewport.X - W) / 2, (viewport.Y - H) / 2
                    end
                    return rnd(clamp(x, 0, math.max(0, viewport.X - W))),
                        rnd(clamp(y, 0, math.max(0, viewport.Y - H)))
                end
                if state.min and state.minPos then
                    state.minPos.x, state.minPos.y = positionFor(state.minPos.x, state.minPos.y)
                else
                    local x, y = positionFor(windowFrame.Position.X.Offset, windowFrame.Position.Y.Offset)
                    killTween(windowFrame, "Position")
                    windowFrame.Position = UDim2.fromOffset(x, y)
                end
                updateTabCanvas()
                setPillWidth(logicalPillWidth)
                if state.min then
                    pillLayout.Refresh()
                    applyPillTarget(physicalPillTarget)
                end
            end

            function Window:Tab(name, iconName)
                local tab = addTab(name, iconName)
                if state.deviceMode == "mobile" then
                    styleMobileTab(tab)
                    tab._setActive(tab == state.activeTab)
                    updateTabCanvas()
                end
                return tab
            end

            function Window:SetAutoScale(enabled)
                local nextEnabled = enabled == true
                if autoScale == nextEnabled then return end
                autoScale = nextEnabled
                refreshDisplay(true)
            end

            function Window:Notify(a, b)
                local cfg = normNotify(a, b)
                if state.destroyed or not Reborn.NotificationsEnabled then return end
                if not toastLayer then
                    toastLayer = buildToastLayer(root, theme, function() return displayScale end)
                end
                toastLayer.Notify(cfg)
            end

            function Window:Search(q)
                applyFilter(q)
            end

            function Window:SetTheme(value) return theme:Set(value) end

            function Window:SetBackground(options)
                context.background:Configure(options)
                return context.background
            end

            function Window:Background(options)
                return self:SetBackground(options)
            end

            function Window:SetTitle(text)
                Window.Title = tostring(text or "")
                titleLbl.Text = Window.Title
                mobileTitle.Text = Window.Title
                if state.deviceMode == "mobile" then updateTabCanvas() end
            end

            attachConfig(Reborn, Core, Window, state, config)

            function Window:SetVisible(v)
                if v then
                    if state.min then setMinimized(false) else reopen() end
                else
                    closeWindow()
                end
            end

            function Window:Toggle()
                if state.min then
                    setMinimized(false)
                elseif state.closed then
                    reopen()
                else
                    setMinimized(true)
                end
            end

            function Window:Minimize()
                setMinimized(true)
            end

            local function cleanup()
                if state.destroyed then return end
                state.destroyed = true
                state.closed = true
                state.min = false
                morphingToPill = false
                hoverGeneration = hoverGeneration + 1
                pillLayout.Destroy()
                disposeTooltip()
                inputRouter.Destroy()
                for _, connection in ipairs(conns) do
                    connection:Disconnect()
                end
                table.clear(conns)
                lifecycle.DestroyAll()
                table.clear(state.keybinds)
                table.clear(state.openPops)
                table.clear(state.sections)
                table.clear(state.tabs)
                state.activeTab = nil
                state.onMobileSegmentPress = nil
                state.onTabSelected = nil
                segmentDragInput = nil
                state.listening = nil

                local index = table.find(Reborn._windows, Window)
                if index then table.remove(Reborn._windows, index) end
                if #Reborn._windows == 0 and Reborn._toastGui then
                    Reborn._toastGui:Destroy()
                    Reborn._toastGui = nil
                    Reborn._toastLayer = nil
                end
            end

            function Window:Destroy()
                if state.destroyed then return end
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

            local deviceSelector, desktopOption, mobileOption, selectorCard, selectorScale,
                selectorContent, selectorOutline, selectorCorner, lockSelectorFit =
                createDeviceSelector(gui, theme, physicalViewportSize, connect)

            local function selectDevice(mode)
                if state.destroyed or state.deviceTransitioning or not deviceSelector.Parent then return end
                state.deviceSelectionPending = false
                state.deviceTransitioning = true
                state.deviceMode = mode
                desktopOption.Interactable = false
                mobileOption.Interactable = false
                deviceSelector.Interactable = false
                deviceSelector.Active = false
                lockSelectorFit()

                local finished = false
                local interfaceFade
                local function finishSelection(recover)
                    if finished or state.destroyed or not windowFrame.Parent then return end
                    finished = true
                    if recover and interfaceFade then interfaceFade.Reset() end
                    if deviceSelector.Parent then deviceSelector:Destroy() end
                    windowFrame.Visible = true
                    windowFrame.Interactable = true
                    state.deviceTransitioning = false
                    state.mobileControlsReady = state.deviceMode == "mobile"
                    for _, kb in ipairs(state.keybinds) do
                        if kb._setMobileMode then kb._setMobileMode() end
                    end
                    refreshDisplay(true)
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
                        W, H = mobileDimensions(lastViewport)
                        windowFrame.Size = UDim2.fromOffset(W, H)
                        resizeInterface()
                        applyMobileLayout()
                        configureMobilePill()
                        grip.Visible = false
                        windowFrame.Position = mobilePosition(lastViewport, W, H)
                        resetMorphContent()
                    end)
                    if not ready then
                        warn("[Reborn] Mobile initialization failed: " .. tostring(failure))
                        finishSelection(true)
                        return
                    end
                end

                local selectorFade = Core.fade(selectorContent)
                selectorFade.Play(1, 0.23, Enum.EasingStyle.Quad,
                    Enum.EasingDirection.InOut, function()
                        if finished or state.destroyed or not deviceSelector.Parent then return end
                        selectorContent.Visible = false

                        local physicalSize = Vector2.new(W, H) * displayScale
                        local position = windowFrame.Position
                        local targetCenter = Vector2.new(
                            (position.X.Offset + W / 2) * displayScale,
                            (position.Y.Offset + H / 2) * displayScale
                        )
                        local scale = math.max(0.01, selectorScale.Scale)
                        local targetSize = UDim2.fromOffset(
                            physicalSize.X / scale, physicalSize.Y / scale
                        )

                        tween(selectorOutline, 0.55, { Transparency = 1 },
                            Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
                        tween(selectorCorner, 0.78, {
                            CornerRadius = UDim.new(0, GEO.WindowRadius * displayScale / scale),
                        }, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)

                        local morph = tween(selectorCard, 0.78, {
                            Position = UDim2.fromOffset(targetCenter.X, targetCenter.Y),
                            Size = targetSize,
                        }, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)

                        completed(morph, function()
                            if finished or state.destroyed or not deviceSelector.Parent then return end
                            interfaceFade = Core.fade(interfaceLayer)
                            interfaceFade.Set(1)
                            windowFrame.Visible = true
                            windowFrame.Interactable = false
                            deviceSelector:Destroy()
                            interfaceFade.Play(0, 0.3, Enum.EasingStyle.Sine,
                                Enum.EasingDirection.Out, function()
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

            gui.Destroying:Connect(cleanup)
            table.insert(Reborn._windows, Window)
            return Window
        end
    end
end)()
local Components = {}
Components.Media = (function()
    local Media = {}

    function Media.Runtime(name)
        if type(getgenv) == "function" then
            local ok, env = pcall(getgenv)
            if ok and type(env) == "table" and type(env[name]) == "function" then return env[name] end
        end
        local env = getfenv()
        if type(env[name]) == "function" then return env[name] end
        if type(_G[name]) == "function" then return _G[name] end
        return nil
    end

    function Media.Format(data, path)
        if data:sub(1, 8) == "\137PNG\r\n\26\n" then return "png" end
        if data:sub(1, 6) == "GIF87a" or data:sub(1, 6) == "GIF89a" then return "gif" end
        if data:byte(1) == 255 and data:byte(2) == 216 then return "jpg" end
        if data:sub(1, 2) == "BM" then return "bmp" end
        if data:sub(1, 4) == "RIFF" and data:sub(9, 12) == "WEBP" then return "webp" end
        if data:sub(1, 4) == "\26\69\223\163" then return "webm" end
        if data:sub(5, 8) == "ftyp" then
            local brand = data:sub(9, 12)
            if brand == "avif" or brand == "avis" or brand == "heic" or brand == "heix" or brand == "mif1" then return nil end
            return "mp4"
        end
        if data:sub(1, 4) == "\0\0\1\0" then return "ico" end
        if data:sub(1, 4) == "qoif" then return "qoi" end
        if type(path) == "string" and path:lower():match("%.tga$") then
            local kind = data:byte(3)
            if kind == 2 or kind == 3 or kind == 10 or kind == 11 then return "tga" end
        end
        return nil
    end

    function Media.Source(value: unknown)
        if type(value) == "number" then
            if value < 1 or value % 1 ~= 0 or value == math.huge then return nil, "Invalid asset ID" end
            return { Uri = "rbxassetid://" .. string.format("%.0f", value) }
        end
        if type(value) ~= "string" then return nil, "Choose a local file or Roblox asset" end
        local source = value:match("^%s*(.-)%s*$")
        if source == "" then return nil, "No media selected" end
        if source:match("^%d+$") then return { Uri = "rbxassetid://" .. source } end
        local lower = source:lower()
        if lower:match("^rbxassetid://%d+$") or lower:match("^rbxasset://") or lower:match("^rbxthumb://") then
            return { Uri = source }
        end
        if source:find("://", 1, true) or source:sub(1, 2) == "//" then
            return nil, "URLs are not supported; choose a local file or Roblox asset"
        end
        return { Path = source }
    end

    function Media.Visible(instance)
        while instance do
            if instance:IsA("GuiObject") and not instance.Visible then return false end
            if instance:IsA("LayerCollector") and not instance.Enabled then return false end
            instance = instance.Parent
        end
        return true
    end

    function Media.SpriteRect(frame, contentSize)
        local offset, size = frame.RectOffset or Vector2.zero, frame.RectSize or Vector2.zero
        local sheet = frame.SheetSize
        if not sheet or sheet.X <= 0 or sheet.Y <= 0 then return offset, size end
        local fallback = math.min(1, 1024 / math.max(sheet.X, sheet.Y))
        local sx = contentSize and contentSize.X > 0 and contentSize.X / sheet.X or fallback
        local sy = contentSize and contentSize.Y > 0 and contentSize.Y / sheet.Y or fallback
        return Vector2.new(offset.X * sx, offset.Y * sy), Vector2.new(size.X * sx, size.Y * sy)
    end

    function Media.Preload(uri, active, timeout)
        local done, success = false, false
        task.spawn(function()
            local ok = pcall(function()
                local provider = game:GetService("ContentProvider")
                provider:PreloadAsync({ uri }, function(_, status)
                    success = status == Enum.AssetFetchStatus.Success
                end)
            end)
            success = ok and success
            done = true
        end)
        local deadline = os.clock() + (timeout or 8)
        repeat
            if active and not active() then return false, "Cancelled" end
            if done then
                if success then return true, nil end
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
        return string.char(bit32.extract(value, 24, 8), bit32.extract(value, 16, 8),
            bit32.extract(value, 8, 8), bit32.band(value, 255))
    end

    local function checksum(body: string)
        local crc = 0xFFFFFFFF
        for i = 1, #body do
            crc = bit32.bxor(bit32.rshift(crc, 8), crcTable[bit32.band(bit32.bxor(crc, body:byte(i)), 255)])
            if i % 65536 == 0 then task.wait() end
        end
        return bit32.bnot(crc)
    end

    local function chunk(kind, data)
        local body = kind .. data
        return be32(#data) .. body .. be32(checksum(body))
    end

    function Media.PNG(width, height, frame)
        local rows = {}
        for y = 0, height - 1 do
            local row = { "\0" }
            for x = 1, width do
                local i = y * width + x
                local pixel = frame.Pixels[i]
                local color = pixel or Color3.new(0, 0, 0)
                local alpha = pixel and (frame.Alphas and frame.Alphas[i] or 1) or 0
                row[#row + 1] = string.char(math.clamp(math.floor(color.R * 255 + 0.5), 0, 255),
                    math.clamp(math.floor(color.G * 255 + 0.5), 0, 255),
                    math.clamp(math.floor(color.B * 255 + 0.5), 0, 255),
                    math.clamp(math.floor(alpha * 255 + 0.5), 0, 255))
            end
            rows[#rows + 1] = table.concat(row)
        end
        local raw = table.concat(rows)
        local blocks = { "\120\1" }
        for p = 1, #raw, 65535 do
            local size = math.min(65535, #raw - p + 1)
            local inverse = 65535 - size
            blocks[#blocks + 1] = string.char(p + size > #raw and 1 or 0, size % 256,
                math.floor(size / 256), inverse % 256, math.floor(inverse / 256)) .. raw:sub(p, p + size - 1)
        end
        local a, b = 1, 0
        for i = 1, #raw do a = (a + raw:byte(i)) % 65521; b = (b + a) % 65521 end
        blocks[#blocks + 1] = be32(b * 65536 + a)
        return "\137PNG\r\n\26\n" .. chunk("IHDR", be32(width) .. be32(height) .. "\8\6\0\0\0")
            .. chunk("IDAT", table.concat(blocks)) .. chunk("IEND", "")
    end

    local sequence = 0
    local session = tostring(os.time()) .. tostring({}):gsub("[^%w]", "")
    local function publish(data: string, extension, key)
        local write = Media.Runtime("writefile")
        local asset = Media.Runtime("getcustomasset") or Media.Runtime("getsynasset")
        if not write or not asset then return nil, "Local media requires writefile and getcustomasset" end
        local folder = "reborn-media-cache"
        local make, exists = Media.Runtime("makefolder"), Media.Runtime("isfolder")
        local prefix = folder .. "-"
        if make and exists then
            local ok, found = pcall(exists, folder)
            if ok and (found or pcall(make, folder)) then prefix = folder .. "/" end
        end
        local name = prefix .. (key or string.format("%08x", checksum(data))) .. "-" .. tostring(#data) .. "." .. extension
        local read = Media.Runtime("readfile")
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
            if not matched then write(name, data) end
            return asset(name)
        end)
        if ok and type(uri) == "string" and uri ~= "" then return uri end
        return nil, "The runtime could not import this local file"
    end

    function Media.ValidateVideo(manifest, bytes, crc)
        if type(manifest) ~= "table" or (manifest.Version ~= 1 and manifest.Version ~= 2) then return nil, "Invalid video import version" end
        if manifest.SourceBytes ~= bytes or manifest.SourceCRC ~= crc then return nil, "Video changed; import it again" end
        local function integer(value, low, high)
            return type(value) == "number" and value == value and value % 1 == 0 and value >= low and value <= high
        end
        if not integer(manifest.Width, 2, 1024) or not integer(manifest.Height, 2, 1024)
            or not integer(manifest.FPS, 1, 60) or not integer(manifest.FrameCount, 1, 1800) then
            return nil, "Invalid video frame dimensions or timing"
        end
        if type(manifest.Folder) ~= "string" or #manifest.Folder > 100
            or not manifest.Folder:match("^reborn%-video%-[%w%-]+$") then return nil, "Invalid video cache folder" end
        if type(manifest.Atlases) ~= "table" or #manifest.Atlases < 1 or #manifest.Atlases > 128 then
            return nil, "Invalid video atlas count"
        end
        local count, pixels = 0, 0
        local padding = manifest.Version == 2 and manifest.Padding or 0
        if not integer(padding, 0, 4) then return nil, "Invalid video frame padding" end
        local cellWidth, cellHeight = manifest.Width + 2 * padding, manifest.Height + 2 * padding
        local limit = manifest.Version == 2 and 1024 or 2048
        for _, atlas in ipairs(manifest.Atlases) do
            if type(atlas) ~= "table" or type(atlas.File) ~= "string" or not atlas.File:match("^%d%d%d%d%.png$")
                or type(atlas.CRC) ~= "string" or #atlas.CRC ~= 8 or not atlas.CRC:match("^%x+$")
                or not integer(atlas.Bytes, 24, 20 * 1024 * 1024)
                or not integer(atlas.Columns, 1, 1024) or not integer(atlas.Rows, 1, 1024)
                or not integer(atlas.Frames, 1, 1800) or atlas.Frames > atlas.Columns * atlas.Rows
                or atlas.Columns * cellWidth > limit or atlas.Rows * cellHeight > limit then
                return nil, "Invalid video atlas geometry"
            end
            count = count + atlas.Frames
            pixels = pixels + atlas.Columns * cellWidth * atlas.Rows * cellHeight
        end
        if count ~= manifest.FrameCount or pixels > 64 * 1024 * 1024 then return nil, "Video atlas exceeds its frame or texture budget" end
        return manifest
    end

    local function importedVideo(path, data: string, active)
        local read = Media.Runtime("readfile")
        local parent = path:match("^(.*[/\\])") or ""
        local crc = string.format("%08x", checksum(data))
        local http = game:GetService("HttpService")
        local deadline = os.clock() + 45
        local manifest, failure
        repeat
            if active and not active() then return nil, "Cancelled" end
            local ok, json = pcall(read, path .. ".reborn.json")
            failure = "Import this local video with tools/import-videos.mjs, then select it again"
            if ok and type(json) == "string" and #json <= 65536 then
                local parsed, value = pcall(http.JSONDecode, http, json)
                if parsed then manifest, failure = Media.ValidateVideo(value, #data, crc) end
            end
            if manifest then break end
            local watching, status = pcall(function() return http:JSONDecode(read(parent .. ".reborn-video-importer.json")) end)
            if not watching or type(status) ~= "table" or status.Version ~= 1 or type(status.Updated) ~= "number"
                or math.abs(os.time() - status.Updated) > 15 or os.clock() >= deadline then return nil, failure end
            task.wait(0.2)
        until false
        local frames, size = {}, Vector2.new(manifest.Width, manifest.Height)
        local padding = manifest.Version == 2 and manifest.Padding or 0
        local cellWidth, cellHeight = manifest.Width + 2 * padding, manifest.Height + 2 * padding
        for _, atlas in ipairs(manifest.Atlases) do
            local found, image = pcall(read, parent .. manifest.Folder .. "/" .. atlas.File)
            if not found or type(image) ~= "string" or #image ~= atlas.Bytes
                or image:sub(1, 8) ~= "\137PNG\r\n\26\n" then return nil, "Video atlas is missing or invalid; import the video again" end
            local header = buffer.fromstring(image:sub(17, 24))
            local function big(offset)
                return buffer.readu8(header, offset) * 16777216 + buffer.readu8(header, offset + 1) * 65536
                    + buffer.readu8(header, offset + 2) * 256 + buffer.readu8(header, offset + 3)
            end
            if big(0) ~= atlas.Columns * cellWidth or big(4) ~= atlas.Rows * cellHeight then
                return nil, "Video atlas dimensions do not match its manifest"
            end
            local uri, why = publish(image, "png", atlas.CRC:lower())
            if not uri then return nil, why end
            local loaded, reason = Media.Preload(uri, active)
            if not loaded then return nil, reason end
            for i = 0, atlas.Frames - 1 do
                frames[#frames + 1] = { Uri = uri, RectSize = size,
                    RectOffset = Vector2.new(i % atlas.Columns * cellWidth + padding, math.floor(i / atlas.Columns) * cellHeight + padding),
                    SheetSize = Vector2.new(atlas.Columns * cellWidth, atlas.Rows * cellHeight),
                    Delay = 1 / manifest.FPS }
            end
            if active and not active() then return nil, "Cancelled" end
        end
        return { Kind = "image", Uri = frames[1].Uri, Frames = frames, Loaded = true, ImportedVideo = true,
            RectSize = frames[1].RectSize, RectOffset = frames[1].RectOffset, Duration = #frames / manifest.FPS,
            FPS = manifest.FPS }
    end

    function Media.Load(value, options, active)
        options = options or {}
        local source, failure = Media.Source(value)
        if not source then return nil, failure end
        if active and not active() then return nil, "Cancelled" end
        if source.Uri then return { Kind = options.MediaType == "Video" and "video" or "image", Uri = source.Uri } end
        local read = Media.Runtime("readfile")
        if not read then return nil, "Local file access is unavailable" end
        local ok, data = pcall(read, source.Path)
        if not ok or type(data) ~= "string" then return nil, "Local media file could not be read" end
        local format = Media.Format(data, source.Path)
        if not format then return nil, "Unsupported media format" end
        local video = format == "webm" or format == "mp4"
        if #data == 0 or #data > (video and 64 or 6) * 1024 * 1024 then
            return nil, video and "Video exceeds the 64 MB limit" or "Image exceeds the 6 MB limit"
        end
        if video then
            if not options.AllowVideo then return nil, "Videos are supported as backgrounds" end
            return importedVideo(source.Path, data, active)
        end
        if format == "ico" then
            if #data < 6 then return nil, "Invalid icon directory" end
            local count = data:byte(5) + data:byte(6) * 256
            if count < 1 or count > 256 or #data < 6 + count * 16 then return nil, "Invalid icon directory" end
            local best, area = nil, 0
            for i = 0, count - 1 do
                local p = 7 + i * 16
                local entry = buffer.fromstring(data:sub(p + 8, p + 15))
                local size, offset = buffer.readu32(entry, 0), buffer.readu32(entry, 4)
                if offset + size <= #data then
                    local bytes = data:sub(offset + 1, offset + size)
                    local w, h = data:byte(p), data:byte(p + 1)
                    w, h = w == 0 and 256 or w, h == 0 and 256 or h
                    if bytes:sub(1, 8) == "\137PNG\r\n\26\n" and w * h > area then best, area = bytes, w * h end
                end
            end
            if not best then return nil, "This icon needs a PNG-encoded image entry" end
            data, format = best, "png"
        end
        if format ~= "gif" then
            local uri = publish(data, format)
            if uri then
                local loaded = Media.Preload(uri, active)
                if active and not active() then return nil, "Cancelled" end
                if loaded then return { Kind = "image", Uri = uri, Loaded = true } end
            end
        end
        local decoder = format == "gif" and options.DecodeGIF or options.DecodeImage
        if not decoder then return nil, "This format is not supported by the runtime" end
        local decoded, why = decoder(data, { Resolution = options.Resolution })
        if not decoded then return nil, why or "Media could not be decoded" end
        if active and not active() then return nil, "Cancelled" end
        local frames = {}
        for _, frame in ipairs(decoded.Frames) do
            local uri, reason = publish(Media.PNG(decoded.Width, decoded.Height, frame), "png")
            if not uri then return nil, reason end
            frames[#frames + 1] = { Uri = uri, Delay = math.max(0.02, tonumber(frame.Delay) or 0.1) }
            if active and not active() then return nil, "Cancelled" end
            task.wait()
        end
        for _, frame in ipairs(frames) do
            local loaded, reason = Media.Preload(frame.Uri, active)
            if not loaded then return nil, reason end
        end
        return { Kind = "image", Uri = frames[1].Uri, Frames = frames, Loaded = true }
    end

    return Media
end)()
Components.GifDecoder = (function()
    local function decodeLZW(bytes, minimum, expected)
        if minimum < 2 or minimum > 8 then error("Unsupported GIF LZW code size") end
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
                if not value then return nil end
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
            if steps % 8192 == 0 then task.wait() end
            local current = code()
            if not current then error("GIF image data is truncated") end
            if current == clear then
                size = minimum + 1
                nextCode = stop + 1
                previous = -1
            elseif current == stop then
                break
            else
                if current > nextCode then error("Invalid GIF LZW code") end
                local cursor = current
                local stack = {}
                if cursor == nextCode then
                    if previous < 0 then error("Invalid GIF LZW prefix") end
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
                    if count > expected then error("GIF frame exceeds declared dimensions") end
                    output[count] = stack[index]
                end
                if previous >= 0 and nextCode < 4096 then
                    prefix[nextCode] = previous
                    suffix[nextCode] = first
                    nextCode = nextCode + 1
                    if nextCode == 2 ^ size and size < 12 then size = size + 1 end
                end
                previous = current
                previousFirst = first
            end
        end

        if count ~= expected then error("GIF frame is incomplete") end
        return output
    end

    local function decode(data, options)
        if type(data) ~= "string" or #data < 14 then
            error("Empty or invalid GIF")
        end
        if #data > 6 * 1024 * 1024 then error("GIF file exceeds 6 MB") end
        if data:sub(1, 6) ~= "GIF89a" and data:sub(1, 6) ~= "GIF87a" then
            error("Not a GIF87a or GIF89a file")
        end
        options = options or {}
        local position = 7
        local function byte()
            local v = data:byte(position)
            if not v then error("Truncated GIF") end
            position = position + 1
            return v
        end
        local function word()
            local lo = byte()
            return lo + byte() * 256
        end
        local function take(n)
            if n < 0 or position + n - 1 > #data then error("Truncated GIF block") end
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
                if amount == 0 then break end
                chunks[#chunks + 1] = take(amount)
            until false
            return table.concat(chunks)
        end

        local width = word()
        local height = word()
        if width < 1 or height < 1 or width > 2048 or height > 2048
            or width * height > 2097152 then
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
                    if byte() ~= 4 then error("Invalid graphic control extension") end
                    local flags = byte()
                    local delay = word()
                    local transparent = byte()
                    if byte() ~= 0 then error("Invalid graphic control terminator") end
                    gce = {
                        delay = math.clamp(delay > 0 and delay / 100 or 0.1, 0.02, 10),
                        transparent = bit32.band(flags, 1) ~= 0 and transparent or nil,
                        disposal = bit32.band(bit32.rshift(flags, 2), 7),
                    }
                else
                    subBlocks()
                end
            elseif marker == 44 then
                if #frames >= 120 then error("GIF exceeds 120 frames") end
                if (#frames + 1) * sampleWidth * sampleHeight > 2097152 then error("GIF exceeds sampled pixel budget") end
                local x = word()
                local y = word()
                local frameWidth = word()
                local frameHeight = word()
                local flags = byte()
                if frameWidth < 1 or frameHeight < 1
                    or x + frameWidth > width or y + frameHeight > height then
                    error("Invalid GIF frame bounds")
                end
                totalPixels = totalPixels + frameWidth * frameHeight
                if frameWidth * frameHeight > 2097152 or totalPixels > 12000000 then
                    error("GIF animation exceeds decoding budget")
                end
                local localColors = bit32.band(flags, 128) ~= 0
                    and palette(2 ^ (bit32.band(flags, 7) + 1)) or globalColors
                if not localColors then error("GIF frame has no color palette") end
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
                    for _, pass in ipairs({{0, 8}, {4, 8}, {2, 4}, {1, 2}}) do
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
                for i, row in ipairs(rows) do reverseRows[row] = i - 1 end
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
                if #frames % 6 == 0 then task.wait() end
            else
                error("Unsupported or corrupted GIF block")
            end
        end

        if #frames == 0 then error("GIF contains no frames") end
        return { Width = sampleWidth, Height = sampleHeight, Frames = frames,
            OriginalWidth = width, OriginalHeight = height }
    end

    return {
        Decode = function(data, options)
            local ok, decoded = pcall(decode, data, options)
            if ok then return decoded end
            return nil, tostring(decoded)
        end,
    }
end)()
Components.ImageDecoder = (function()
    local band = bit32.band
    local rshift = bit32.rshift

    local function u16be(s, p)
        local a, b = s:byte(p, p + 1)
        if not b then error("Truncated image data") end
        return a * 256 + b
    end

    local function u32be(s, p)
        return u16be(s, p) * 65536 + u16be(s, p + 2)
    end

    local function u32le(s, p)
        local a, b, c, d = s:byte(p, p + 3)
        if not d then error("Truncated image data") end
        return a + b * 256 + c * 65536 + d * 16777216
    end

    local function sampleSize(width, height, options)
        if width < 1 or height < 1 or width > 4096 or height > 4096
            or width * height > 4194304 then
            error("Image dimensions exceed supported limits")
        end
        local maximum = math.clamp(math.floor(tonumber(options.Resolution) or 48), 12, 72)
        local ratio = math.min(1, maximum / math.max(width, height))
        local sw = math.max(1, math.floor(width * ratio + 0.5))
        local sh = math.max(1, math.floor(height * ratio + 0.5))
        local xs, ys = {}, {}
        for x = 1, sw do xs[x] = math.min(width - 1, math.floor((x - 0.5) * width / sw)) end
        for y = 1, sh do ys[y] = math.min(height - 1, math.floor((y - 0.5) * height / sh)) end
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
            Frames = {{ Pixels = pixels, Alphas = alphas, Delay = 0.1 }},
        }, xs, ys, pixels, alphas
    end

    local function buildHuffman(lengths)
        local counts, nextCodes, maps = {}, {}, {}
        for i = 1, #lengths do
            local n = lengths[i]
            if n < 0 or n > 16 then error("Invalid compressed image code length") end
            if n > 0 then counts[n] = (counts[n] or 0) + 1 end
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
        if #zlib < 6 then error("Truncated PNG compression stream") end
        local cmf, flg = zlib:byte(1, 2)
        if band(cmf, 15) ~= 8 or math.floor(cmf / 16) > 7
            or (cmf * 256 + flg) % 31 ~= 0 or band(flg, 32) ~= 0 then
            error("Unsupported PNG compression")
        end
        local output = buffer.create(expected)
        local written = 0
        local position, bits, count = 3, 0, 0
        local function readBits(n)
            while count < n do
                local byte = zlib:byte(position)
                if not byte then error("Truncated PNG deflate stream") end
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
                if symbol ~= nil then return symbol end
            end
            error("Invalid PNG Huffman symbol")
        end
        local lengthBase = {3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258}
        local lengthExtra = {0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0}
        local distanceBase = {1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577}
        local distanceExtra = {0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13}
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
                if band(len + notlen, 65535) ~= 65535 then error("Invalid PNG stored block") end
                if written + len > expected then error("PNG expands past its dimensions") end
                for i = 1, len do
                    buffer.writeu8(output, written, readBits(8))
                    written = written + 1
                end
            else
                if kind == 3 then error("Unsupported PNG deflate block") end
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
                    if nlit > 286 or ndist > 32 then error("Invalid PNG Huffman table sizes") end
                    local order = {17,18,19,1,9,8,10,7,11,6,12,5,13,4,14,3,15,2,16}
                    local codeLengths = table.create(19, 0)
                    for i = 1, ncode do codeLengths[order[i]] = readBits(3) end
                    local codeTree = buildHuffman(codeLengths)
                    local lengths = {}
                    while #lengths < nlit + ndist do
                        local value = huffman(codeTree)
                        if value <= 15 then
                            lengths[#lengths + 1] = value
                        else
                            local repeats, previous
                            if value == 16 then
                                if #lengths == 0 then error("Invalid PNG repeated Huffman length") end
                                repeats, previous = readBits(2) + 3, lengths[#lengths]
                            elseif value == 17 then
                                repeats, previous = readBits(3) + 3, 0
                            else
                                repeats, previous = readBits(7) + 11, 0
                            end
                            if #lengths + repeats > nlit + ndist then error("Invalid PNG Huffman repeats") end
                            for _ = 1, repeats do lengths[#lengths + 1] = previous end
                        end
                    end
                    local lit, dist = {}, {}
                    for i = 1, nlit do lit[i] = lengths[i] end
                    for i = 1, ndist do dist[i] = lengths[nlit + i] end
                    literalTree, distanceTree = buildHuffman(lit), buildHuffman(dist)
                end
                while true do
                    steps = steps + 1
                    if steps % 8192 == 0 then task.wait() end
                    local symbol = huffman(literalTree)
                    if symbol < 256 then
                        if written >= expected then error("PNG expands past its dimensions") end
                        buffer.writeu8(output, written, symbol)
                        written = written + 1
                    elseif symbol == 256 then
                        break
                    else
                        local idx = symbol - 256
                        if idx < 1 or idx > 29 then error("Invalid PNG match length") end
                        local length = lengthBase[idx] + readBits(lengthExtra[idx])
                        local d = huffman(distanceTree) + 1
                        if d > 30 then error("Invalid PNG match distance") end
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
        if written ~= expected then error("Incomplete PNG pixel data") end
        return output
    end

    local function decodePNG(data, options)
        if data:sub(1, 8) ~= "\137PNG\r\n\26\n" then error("Invalid PNG signature") end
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
                if width then error("Repeated PNG header") end
                if length ~= 13 then error("Invalid PNG header") end
                width, height = u32be(value, 1), u32be(value, 5)
                depth, kind = value:byte(9, 10)
                if value:byte(11) ~= 0 or value:byte(12) ~= 0 then
                    error("Unsupported PNG compression or filter method")
                end
                interlace = value:byte(13)
            elseif tag == "PLTE" then
                if length % 3 ~= 0 or length > 768 then error("Invalid PNG palette") end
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
        if not finished or not width or #idat == 0 then error("Incomplete PNG") end
        if interlace ~= 0 and interlace ~= 1 then error("Unsupported PNG interlace method") end
        local channels = ({[0] = 1, [2] = 3, [3] = 1, [4] = 2, [6] = 4})[kind]
        if not channels then error("Unsupported PNG color type") end
        if (kind == 2 or kind == 4 or kind == 6) and depth ~= 8 and depth ~= 16 then
            error("Unsupported PNG color precision")
        end
        if (kind == 0 or kind == 3) and depth ~= 1 and depth ~= 2 and depth ~= 4
            and depth ~= 8 and depth ~= 16 then
            error("Unsupported PNG bit depth")
        end
        if kind == 3 and (depth == 16 or #palette == 0) then error("Unsupported PNG palette") end
        local result, xs, ys, pixels, alphas = pixelsResult(width, height, options)
        local sampledRows = {}
        for sy, y in ipairs(ys) do sampledRows[y] = sy end
        local passes = interlace == 1 and {
            {0,0,8,8},{4,0,8,8},{0,4,4,8},{2,0,4,4},{0,2,2,4},{1,0,2,2},{0,1,1,2},
        } or {{0,0,1,1}}
        local expected = 0
        for _, pass in ipairs(passes) do
            local pw = math.max(0, math.ceil((width - pass[1]) / pass[3]))
            local ph = math.max(0, math.ceil((height - pass[2]) / pass[4]))
            pass.Width, pass.Height = pw, ph
            pass.RowBytes = math.ceil(pw * channels * depth / 8)
            if pw > 0 and ph > 0 then expected = expected + ph * (pass.RowBytes + 1) end
        end
        if expected > 16 * 1024 * 1024 then error("PNG pixel data exceeds supported limits") end
        local raw = inflate(table.concat(idat), expected)
        local offset = 0
        local bpp = math.max(1, math.ceil(channels * depth / 8))
        local function valueAt(row, x, channel)
            local index = x * channels + channel - 1
            if depth == 16 then return buffer.readu8(row, index * 2) end
            if depth == 8 then return buffer.readu8(row, index) end
            local bitIndex = index * depth
            return band(rshift(buffer.readu8(row, math.floor(bitIndex / 8)),
                8 - depth - bitIndex % 8), 2 ^ depth - 1)
        end
        local function colorAt(row, x)
            local red, green, blue, alpha = 0, 0, 0, 255
            if kind == 3 then
                local index = valueAt(row, x, 1)
                local entry = palette[index + 1]
                if not entry then error("PNG references undefined palette color") end
                red, green, blue = entry[1], entry[2], entry[3]
                if transparency and index + 1 <= #transparency then alpha = transparency:byte(index + 1) end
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
                elseif transparency and #transparency >= 6 and red == u16be(transparency, 1)
                    and green == u16be(transparency, 3) and blue == u16be(transparency, 5) then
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
                    if filter > 4 then error("Unsupported PNG row filter") end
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
                    if y % 128 == 127 then task.wait() end
                end
            end
        end
        return result
    end

    local function decodeBMP(data, options)
        if data:sub(1, 2) ~= "BM" or #data < 54 then error("Invalid BMP") end
        local pixelOffset = u32le(data, 11)
        local infoSize = u32le(data, 15)
        if infoSize < 40 then error("Unsupported BMP header") end
        local width, rawHeight = u32le(data, 19), u32le(data, 23)
        local height = rawHeight >= 2147483648 and (4294967296 - rawHeight) or rawHeight
        if u16be(string.reverse(data:sub(27, 28)), 1) ~= 1 then error("Unsupported BMP planes") end
        local bits = data:byte(29) + 256 * data:byte(30)
        if bits ~= 24 and bits ~= 32 then error("Only 24-bit and 32-bit BMP images are supported") end
        if u32le(data, 31) ~= 0 then error("Compressed BMP images are unsupported") end
        local result, xs, ys, pixels, alphas = pixelsResult(width, height, options)
        local pitch = math.floor((width * bits + 31) / 32) * 4
        if pixelOffset + pitch * height > #data then error("Truncated BMP pixel data") end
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
        if data:byte(1) ~= 255 or data:byte(2) ~= 216 then error("Invalid JPEG signature") end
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
            if data:byte(position) ~= 255 then error("Malformed JPEG marker") end
            repeat position = position + 1 until data:byte(position) ~= 255
            local marker = data:byte(position)
            if not marker then error("Truncated JPEG marker") end
            position = position + 1
            if marker == 217 then break end
            if marker == 218 or marker == 219 or marker == 196 or marker == 192
                or marker == 194 or marker == 221 or (marker >= 224 and marker <= 239)
                or marker == 254 then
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
                        if p + total - 1 > #part then error("Incomplete JPEG Huffman table") end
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
                            if code + counts[n] > 2 ^ n then error("Invalid JPEG Huffman codes") end
                            nextCodes[n] = code
                            maps[n] = {}
                        end
                        for i, n in ipairs(lengths) do
                            maps[n][nextCodes[n]] = symbols[i]
                            nextCodes[n] = nextCodes[n] + 1
                        end
                        if category == 0 then huffmanDC[index] = maps else huffmanAC[index] = maps end
                    end
                elseif marker == 192 then
                    if components then error("Repeated JPEG frame header") end
                    if part:byte(1) ~= 8 then error("Only 8-bit JPEG images are supported") end
                    height, width = u16be(part, 2), u16be(part, 4)
                    local number = part:byte(6)
                    if number ~= 1 and number ~= 3 then
                        error("Only grayscale and RGB JPEG images are supported")
                    end
                    if #part ~= 6 + number * 3 then error("Invalid JPEG frame header") end
                    sampleSize(width, height, options)
                    components, componentById = {}, {}
                    for i = 1, number do
                        local j = 7 + (i - 1) * 3
                        local id, sampling, qt = part:byte(j, j + 2)
                        local h, v = math.floor(sampling / 16), band(sampling, 15)
                        if h < 1 or h > 4 or v < 1 or v > 4 or qt > 3 then
                            error("Unsupported JPEG sampling factors")
                        end
                        local component = {Id = id, H = h, V = v, QT = qt, DC = 0}
                        if componentById[id] then error("Repeated JPEG component") end
                        components[i] = component
                        componentById[id] = component
                    end
                elseif marker == 194 then
                    error("Progressive JPEG is not supported; use PNG or baseline JPEG")
                elseif marker == 221 then
                    if #part ~= 2 then error("Invalid JPEG restart interval") end
                    restartInterval = u16be(part, 1)
                elseif marker == 218 then
                    if not components then error("JPEG has no frame header") end
                    local count = part:byte(1)
                    if count ~= #components or #part ~= count * 2 + 4 then
                        error("Only single-scan JPEG images are supported")
                    end
                    scanSelectors = {}
                    for i = 1, count do
                        local id, selector = part:byte(i * 2, i * 2 + 1)
                        local component = componentById[id]
                        if not component then error("Unknown JPEG scan component") end
                        component.DCTable = math.floor(selector / 16)
                        component.ACTable = band(selector, 15)
                        scanSelectors[#scanSelectors + 1] = component
                    end
                    if part:byte(#part - 2) ~= 0 or part:byte(#part - 1) ~= 63
                        or part:byte(#part) ~= 0 then
                        error("Only baseline JPEG scans are supported")
                    end
                    scanData = position
                    break
                end
            elseif marker ~= 1 and not (marker >= 208 and marker <= 215) then
                error("Unsupported JPEG frame marker " .. tostring(marker))
            end
        end
        if not scanData or not components then error("Incomplete JPEG image") end
        local compressed = buffer.create(#data - scanData + 1)
        local segmentRanges = {}
        local out, begin, positionAfter = 0, 0, scanData
        while positionAfter <= #data do
            local byte = data:byte(positionAfter)
            if byte == 255 then
                local nextPos = positionAfter + 1
                while data:byte(nextPos) == 255 do nextPos = nextPos + 1 end
                local marker = data:byte(nextPos)
                if marker == 0 then
                    buffer.writeu8(compressed, out, 255)
                    out = out + 1
                    positionAfter = nextPos + 1
                elseif marker and marker >= 208 and marker <= 215 then
                    segmentRanges[#segmentRanges + 1] = {Start = begin, Stop = out}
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
        segmentRanges[#segmentRanges + 1] = {Start = begin, Stop = out}
        local maxH, maxV = 1, 1
        for _, c in ipairs(components) do
            maxH = math.max(maxH, c.H)
            maxV = math.max(maxV, c.V)
            if not quantization[c.QT] or not huffmanDC[c.DCTable]
                or not huffmanAC[c.ACTable] then error("Missing JPEG decoder table") end
        end
        local mcuW, mcuH = maxH * 8, maxV * 8
        local mcuCols, mcuRows = math.ceil(width / mcuW), math.ceil(height / mcuH)
        local result, xs, ys, pixels, alphas = pixelsResult(width, height, options)
        local sampleColumns, sampleRows = {}, {}
        for sx, x in ipairs(xs) do
            local col = math.floor(x / mcuW) + 1
            sampleColumns[col] = sampleColumns[col] or {}
            table.insert(sampleColumns[col], {Index = sx, Pixel = x % mcuW})
        end
        for sy, y in ipairs(ys) do
            local row = math.floor(y / mcuH) + 1
            sampleRows[row] = sampleRows[row] or {}
            table.insert(sampleRows[row], {Index = sy, Pixel = y % mcuH})
        end
        local basis = {}
        for x = 0, 7 do
            basis[x] = {}
            for u = 0, 7 do
                basis[x][u + 1] = (u == 0 and 1 / math.sqrt(2) or 1)
                    * math.cos((2 * x + 1) * u * math.pi / 16)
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
                if cursor >= segment.Stop then error("Truncated JPEG entropy data") end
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
                if result ~= nil then return result end
            end
            error("Invalid JPEG Huffman code")
        end
        local function signedValue(n)
            if n == 0 then return 0 end
            if n > 16 then error("Invalid JPEG coefficient") end
            local value = readBits(n)
            if value < 2 ^ (n - 1) then value = value - (2 ^ n - 1) end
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
                    if run == 0 then break end
                    if run ~= 15 then error("Invalid JPEG AC run") end
                    index = index + 16
                else
                    index = index + run
                    if index > 64 then error("JPEG block coefficient overflow") end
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
                    if not segment then error("Missing JPEG restart marker") end
                    cursor, bitValue, bitCount = segment.Start, 0, 0
                    for _, component in ipairs(components) do component.DC = 0 end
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
                            pixels[idx] = Color3.fromRGB(math.floor(red + 0.5),
                                math.floor(green + 0.5), math.floor(blue + 0.5))
                            alphas[idx] = 1
                        end
                    end
                end
                currentMCU = currentMCU + 1
                if currentMCU % 256 == 0 then task.wait() end
            end
        end
        return result
    end

    local function decodeTGA(data: string, options)
        if #data < 18 or data:byte(2) ~= 0 then error("Unsupported TGA color map") end
        local kind, depth, flags = data:byte(3), data:byte(17), data:byte(18)
        local gray = kind == 3 or kind == 11
        local rle = kind == 10 or kind == 11
        if kind ~= 2 and kind ~= 3 and kind ~= 10 and kind ~= 11 then error("Unsupported TGA encoding") end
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
            if gray then return Color3.fromRGB(a, a, a), depth == 16 and b / 255 or 1 end
            return Color3.fromRGB(c, b, a), depth == 32 and d / 255 or 1
        end
        while index < count do
            local repeated, n = false, 1
            if rle then
                local header = data:byte(p)
                if not header then error("Truncated TGA packet") end
                p = p + 1
                repeated, n = header >= 128, header % 128 + 1
            end
            if index + n > count then error("Invalid TGA packet length") end
            local color, alpha
            if repeated then color, alpha = pixel() end
            for _ = 1, n do
                if not repeated then color, alpha = pixel() end
                local target = selected[index]
                if target then pixels[target], alphas[target] = color, alpha end
                index = index + 1
            end
            if index % 8192 == 0 then task.wait() end
        end
        return result
    end

    local function decodeQOI(data, options)
        local w, h = u32be(data, 5), u32be(data, 9)
        if data:byte(13) ~= 3 and data:byte(13) ~= 4 then error("Invalid QOI channels") end
        local result, xs, ys, pixels, alphas = pixelsResult(w, h, options)
        local selected = {}
        for y, sy in ipairs(ys) do for x, sx in ipairs(xs) do selected[sy * w + sx] = (y - 1) * result.Width + x end end
        local cache, p, r, g, b, a, run = {}, 15, 0, 0, 0, 255, 0
        local function byte()
            local value = data:byte(p)
            if not value then error("Truncated QOI data") end
            p = p + 1
            return value
        end
        for i = 0, w * h - 1 do
            if run > 0 then run = run - 1 else
                local tag = byte()
                if tag == 254 then r, g, b = byte(), byte(), byte()
                elseif tag == 255 then r, g, b, a = byte(), byte(), byte(), byte()
                elseif tag < 64 then
                    local pixel = cache[tag] or {0, 0, 0, 0}
                    r, g, b, a = pixel[1], pixel[2], pixel[3], pixel[4]
                elseif tag < 128 then
                    r, g, b = (r + math.floor(tag / 16) % 4 - 2) % 256,
                        (g + math.floor(tag / 4) % 4 - 2) % 256, (b + tag % 4 - 2) % 256
                elseif tag < 192 then
                    local second, dg = byte(), tag % 64 - 32
                    r, g, b = (r + dg + math.floor(second / 16) - 8) % 256,
                        (g + dg) % 256, (b + dg + second % 16 - 8) % 256
                else run = tag % 64 end
                cache[(r * 3 + g * 5 + b * 7 + a * 11) % 64] = {r, g, b, a}
            end
            local target = selected[i]
            if target then pixels[target], alphas[target] = Color3.fromRGB(r, g, b), a / 255 end
            if i % 8192 == 0 then task.wait() end
        end
        if run > 0 or data:sub(p, p + 7) ~= "\0\0\0\0\0\0\0\1" then error("Invalid QOI end marker") end
        return result
    end

    local function decode(data, options)
        if type(data) ~= "string" or #data < 16 then error("Invalid image data") end
        if #data > 6 * 1024 * 1024 then error("Image file exceeds 6 MB") end
        options = options or {}
        if data:sub(1, 8) == "\137PNG\r\n\26\n" then
            return decodePNG(data, options)
        elseif data:sub(1, 2) == "BM" then
            return decodeBMP(data, options)
        elseif data:byte(1) == 255 and data:byte(2) == 216 then
            return decodeJPEG(data, options)
        elseif data:sub(1, 4) == "qoif" then
            return decodeQOI(data, options)
        elseif data:byte(2) == 0 and (data:byte(3) == 2 or data:byte(3) == 3
            or data:byte(3) == 10 or data:byte(3) == 11) then
            return decodeTGA(data, options)
        end
        error("This image format is not supported by the custom decoder")
    end

    return {
        Decode = function(data, options)
            local ok, result = pcall(decode, data, options)
            if ok then return result end
            return nil, tostring(result)
        end,
    }
end)()
Components.Background = (function()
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
end)()
Components.BackgroundSampler = (function()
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
        return { Width = width, Height = height, Get = get }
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
end)()
Components.ThemeLens = (function()
    local diameter = 110
    local cellSize = 10
    local pitch = cellSize + 1
    local center = (diameter - cellSize) / 2
    local offsets = {}
    for y = -4, 4 do
        for x = -4, 4 do
            local radiusSquared = x*x + y*y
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
            local color = sample(position.X, position.Y)
            if not color then
                apply.Interactable = false
                hex.Text = "—"
                picked = nil
                return
            end
            point, picked = position, color
            apply.Interactable = true
            bar.Position = point.Y > 0.66 and UDim2.fromOffset(0, 12) or UDim2.new(0, 0, 1, -44)
            hex.TextColor3 = ctx.foreground(color)
            hex.BackgroundColor3 = color
            hex.Text = ctx.colorToHex(color)
            drawGrid(point, color, hex.TextColor3, sample, step)
        end

        local function resize()
            local viewport = canvas.AbsoluteSize
            if viewport.X <= 0 or viewport.Y <= 0 then return end
            sample = sampler.project(data, source.Fit, viewport, ctx.theme.Surface)
            step = Vector2.new(2 / viewport.X, 2 / viewport.Y)
            paint(point)
        end

        local function move(input)
            if not sample or canvas.AbsoluteSize.X <= 0 or canvas.AbsoluteSize.Y <= 0 then return end
            local p = input.Position
            local relative = (Vector2.new(p.X, p.Y) - canvas.AbsolutePosition) / canvas.AbsoluteSize
            paint(Vector2.new(math.clamp(relative.X, 0, 1), math.clamp(relative.Y, 0, 1)))
        end

        canvas:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
        canvas.InputBegan:Connect(function(input)
            if ctx.input.Begin(canvas, input, move) then move(input) end
        end)
        canvas.Destroying:Connect(function() ctx.input.Cancel(canvas) end)
        cancel.Activated:Connect(function() canvas:Destroy() end)
        apply.Activated:Connect(function()
            if picked then accept(ctx.colorToHex(picked)) end
        end)
        resize()
        return canvas
    end
end)()
Components.ThemePicker = (function()
    return function(ctx, Theme, sampler, openLens)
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
            local custom = not Theme.Presets[fallback] and fallback or nil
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
                local choices = table.clone(Theme.Names)
                if ready then table.insert(choices, 1, "Auto") end
                if custom then table.insert(choices, custom) end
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
                    if current == "Auto" then theme:Set(fallback) end
                    refresh()
                    return
                end

                local ticket = {}
                request = ticket
                refresh()
                task.spawn(function()
                    local ok, pixels = pcall(sampler.read, ctx, snapshot)
                    if request ~= ticket or source() ~= snapshot then return end
                    request = nil
                    if ok and pixels then
                        if manual then
                            lens = openLens(ctx, sampler, snapshot, pixels, function(hex)
                                picker:Set(hex, true)
                            end)
                        else
                            local sample = sampler.project(pixels, snapshot.Fit, host.AbsoluteSize, theme.Surface)
                            local color = sampler.dominant(sample)
                            if color then theme:Set(color) else failed = snapshot end
                        end
                    else
                        failed = snapshot
                    end
                    if failed and current == "Auto" then theme:Set(fallback) end
                    refresh()
                end)
            end

            function picker:Set(value, fire)
                if destroyed or type(value) ~= "string" then return false end
                if value == "Auto" then
                    if fire and (not source() or source() == failed) then return false end
                    current = value
                    sampleBackground(false)
                else
                    if not Theme.Presets[value] and not value:match("^#%x%x%x%x%x%x$") then return false end
                    cancel()
                    if not Theme.Presets[value] then custom = value end
                    current, fallback = value, value
                    theme:Set(value)
                    refresh()
                end
                if fire and cfg.Callback then cfg.Callback(value) end
                return true
            end

            function picker:Get()
                return current
            end

            function picker:Pick()
                if not destroyed and source() then sampleBackground(true) end
            end

            menu = ctx.addDropdown(section, {
                Text = cfg.Text or "Theme",
                Options = Theme.Names,
                Value = current,
                Swatches = Theme.Presets,
                Callback = function(value) picker:Set(value, true) end,
            })
            button = ctx.addButton(section, {
                Text = "Pick color",
                Callback = function() picker:Pick() end,
            })

            local connection = host:GetAttributeChangedSignal("HasBackground"):Connect(function()
                if destroyed then return end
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
                if destroyed then return end
                cleanup()
                menu:Destroy()
                button:Destroy()
            end
            button.Button.Destroying:Once(cleanup)
            if not picker:Set(cfg.Value) then picker:Set(fallback) end
            return picker
        end
    end
end)()
Components.Toggle = (function()
    return function(ctx)
        local toWidth = ctx.toWidth
        local New = ctx.New
        local corner = ctx.corner
        local tween = ctx.tween
        local killTween = ctx.killTween
        local theme = ctx.theme
        local GEO = ctx.GEO
        local makeRow = ctx.makeRow
        local setRowDim = ctx.setRowDim
        local rowLabel = ctx.rowLabel
        local overlayBtn = ctx.overlayBtn
        local registerSearch = ctx.registerSearch
        local finishElement = ctx.finishElement

        local function addToggle(section, cfg)
            cfg = cfg or {}
            local row, face = makeRow(section, GEO.RowH, toWidth(cfg.Width, nil))
            local lbl = rowLabel(row, cfg.Text, GEO.SwitchW + GEO.RowPad + 10)
            local btn = overlayBtn(row)

            local track = New("Frame", {
                Name = "ToggleTrack",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -GEO.RowPad, 0.5, 0),
                Size = UDim2.new(0, GEO.SwitchW, 0, GEO.SwitchH),
                BackgroundColor3 = theme.ToggleOff,
                BorderSizePixel = 0,
                ZIndex = 5,
                Parent = row,
            })
            corner(track, GEO.SwitchH / 2)
            local inset = (GEO.SwitchH - GEO.Knob) / 2
            local knob = New("Frame", {
                Name = "ToggleKnob",
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, inset, 0.5, 0),
                Size = UDim2.new(0, GEO.Knob, 0, GEO.Knob),
                BackgroundColor3 = theme.Handle,
                BorderSizePixel = 0,
                ZIndex = 6,
                Parent = track,
            })
            corner(knob, GEO.Knob / 2)

            local value = cfg.Value and true or false
            local tog = { Value = value }

            local function render(fire, instant)
                local nx = value and (GEO.SwitchW - GEO.Knob - inset) or inset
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
                tog.Value = value
                if fire and cfg.Callback then cfg.Callback(value) end
            end
            theme:Watch(track, function()
                if not value then return end
                killTween(track, "BackgroundColor3")
                track.BackgroundColor3 = theme.Accent
                knob.BackgroundColor3 = theme.ToggleKnob
            end)
            local disabled = false
            btn.Activated:Connect(function()
                if disabled then return end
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
            return finishElement("Toggle", tog, cfg, row, { btn }, nil, setEnabled)
        end

        return addToggle
    end
end)()
Components.ProgressBar = (function()
    return function(ctx)
        local New = ctx.New
        local finiteNumber = ctx.finiteNumber
        local corner = ctx.corner
        local tween = ctx.tween
        local killTween = ctx.killTween
        local theme = ctx.theme
        local GEO = ctx.GEO
        local F = ctx.F

        local function addProgressBar(section, cfg)
            cfg = cfg or {}
            local min = finiteNumber(cfg.Min) or 0
            local max = finiteNumber(cfg.Max) or 100
            if max <= min or not finiteNumber(max - min) then min, max = 0, 100 end
            local value = math.clamp(finiteNumber(cfg.Value) or min, min, max)
            local showValue = cfg.ShowValue ~= false
            local duration = math.clamp(finiteNumber(cfg.Duration) or 0.20, 0, 2)
            local row, face = ctx.makeRow(section, GEO.ProgressH, ctx.toWidth(cfg.Width, nil))
            local top = New("Frame", {
                Position = UDim2.fromOffset(GEO.RowPad, GEO.MeterPadTop),
                Size = UDim2.new(1, -GEO.RowPad * 2, 0, GEO.MeterLabelH),
                BackgroundTransparency = 1,
                Parent = row,
            })
            local label = New("TextLabel", {
                Size = UDim2.new(showValue and 0.72 or 1, showValue and -GEO.MeterValueGap or 0, 1, 0),
                BackgroundTransparency = 1,
                FontFace = F.Medium,
                TextSize = 14,
                TextColor3 = theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = tostring(cfg.Text or ""),
                Parent = top,
            })
            local display = New("TextLabel", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.fromScale(0.28, 1),
                BackgroundTransparency = 1,
                FontFace = F.Medium,
                TextSize = 13,
                TextColor3 = theme.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Visible = showValue,
                Parent = top,
            })
            local track = New("Frame", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.new(0, GEO.RowPad, 1, -GEO.RowPad - 1),
                Size = UDim2.new(1, -GEO.RowPad * 2, 0, 6),
                BackgroundColor3 = theme.LineStrong,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = row,
            })
            corner(track, 3)
            local fill = New("Frame", {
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
                        if destroyed then return end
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
                if destroyed then return end
                nextValue = finiteNumber(nextValue)
                if nextValue == nil then return end
                nextValue = math.clamp(nextValue, min, max)
                if value == nextValue and animate ~= false then return end
                value = nextValue
                render(animate ~= false)
            end

            function bar:SetRange(mn, mx)
                if destroyed then return false end
                mn, mx = finiteNumber(mn), finiteNumber(mx)
                if not mn or not mx or mx <= mn or not finiteNumber(mx - mn) then return false end
                min, max = mn, mx
                value = math.clamp(value, min, max)
                render(false)
                return true
            end

            function bar:SetText(text)
                if destroyed then return end
                label.Text = tostring(text or "")
                ctx.registerSearch(row, label.Text, section)
            end

            function bar:SetColor(color)
                if destroyed or typeof(color) ~= "Color3" then return end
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
                label.TextTransparency = enabled and 0 or 0.5
                display.TextTransparency = enabled and 0 or 0.5
                track.BackgroundTransparency = enabled and 0 or 0.6
                fill.BackgroundTransparency = enabled and 0 or 0.6
            end
            return ctx.finishElement("ProgressBar", bar, cfg, row, { row }, nil, setEnabled)
        end

        return addProgressBar
    end
end)()
Components.Slider = (function()
    return function(ctx)
        local inputRouter = ctx.input
        local rnd = ctx.rnd
        local clamp = ctx.clamp
        local toWidth = ctx.toWidth
        local New = ctx.New
        local finiteNumber = ctx.finiteNumber
        local corner = ctx.corner
        local fmtNum = ctx.fmtNum
        local theme = ctx.theme
        local GEO = ctx.GEO
        local F = ctx.F
        local makeRow = ctx.makeRow
        local setRowDim = ctx.setRowDim
        local registerSearch = ctx.registerSearch
        local finishElement = ctx.finishElement

        local function addSlider(section, cfg)
            cfg = cfg or {}
            local row, face = makeRow(section, GEO.SliderH, toWidth(cfg.Width, nil))

            local top = New("Frame", {
                Position = UDim2.fromOffset(GEO.RowPad, GEO.MeterPadTop),
                Size = UDim2.new(1, -GEO.RowPad * 2, 0, GEO.MeterLabelH),
                BackgroundTransparency = 1,
                Parent = row,
            })
            local lblTop = New("TextLabel", {
                Size = UDim2.new(0.65, -GEO.MeterValueGap, 1, 0),
                BackgroundTransparency = 1,
                FontFace = F.Medium,
                TextSize = 14,
                TextColor3 = theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = tostring(cfg.Text or ""),
                Parent = top,
            })
            local val = New("TextLabel", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, 0, 0, 0),
                Size = UDim2.new(0.35, 0, 1, 0),
                BackgroundTransparency = 1,
                FontFace = F.Medium,
                TextSize = 13,
                TextColor3 = theme.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = "",
                Parent = top,
            })

            local track = New("TextButton", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.new(0, GEO.RowPad, 1, -6),
                Size = UDim2.new(1, -GEO.RowPad * 2, 0, GEO.SliderTrackH),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                Parent = row,
            })
            local rail = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, GEO.HandleD / 2, 0.5, 0),
                Size = UDim2.new(1, -GEO.HandleD, 0, 6),
                BackgroundColor3 = theme.LineStrong,
                BorderSizePixel = 0,
                Parent = track,
            })
            corner(rail, 3)
            local fill = New("Frame", {
                Size = UDim2.fromScale(0, 1),
                BorderSizePixel = 0,
                Parent = rail,
            })
            theme:Bind(fill, "BackgroundColor3", "Accent")
            corner(fill, 3)
            local handle = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(0, GEO.HandleD, 0, GEO.HandleD),
                BackgroundColor3 = theme.Handle,
                BorderSizePixel = 0,
                ZIndex = 2,
                Parent = rail,
            })
            corner(handle, GEO.HandleD / 2)

            local min = finiteNumber(cfg.Min) or 0
            local max = finiteNumber(cfg.Max) or 100
            if max <= min then max = min + 1 end
            if max <= min or not finiteNumber(max - min) then min, max = 0, 100 end
            local step = finiteNumber(cfg.Step) or 1
            if step <= 0 then step = 1 end

            local function snap(raw)
                raw = clamp(raw, min, max)
                if raw == min or raw == max then return raw end
                local units = (raw - min) / step
                if not finiteNumber(units) then return raw end
                return clamp(min + rnd(units) * step, min, max)
            end

            local value = snap(finiteNumber(cfg.Value) or min)
            local suffix = tostring(cfg.Suffix or "")
            local sld = { Value = value }

            local function render()
                sld.Value = value
                if type(cfg.Format) == "function" then
                    local ok, formatted = pcall(cfg.Format, value)
                    val.Text = ok and tostring(formatted) or fmtNum(value) .. suffix
                else
                    val.Text = fmtNum(value) .. suffix
                end

                local progress = (value - min) / (max - min)
                fill.Size = UDim2.fromScale(progress, 1)
                handle.Position = UDim2.fromScale(progress, 0.5)
            end
            local function updateTrackVisibility()
                rail.Visible = track.AbsoluteSize.X / (ctx.state.scale or 1) > GEO.HandleD
            end
            track:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateTrackVisibility)
            updateTrackVisibility()
            render()

            local disabled = false
            local function fromX(x)
                local tw = rail.AbsoluteSize.X
                if not rail.Visible or tw < 1 then return end
                local p = clamp((x - rail.AbsolutePosition.X) / tw, 0, 1)
                local nextValue = snap(min + (max - min) * p)
                if nextValue == value then return end
                value = nextValue
                render()
                if cfg.Callback then cfg.Callback(value) end
            end
            track.InputBegan:Connect(function(input)
                if disabled then return end
                if inputRouter.Begin(row, input, function(movement)
                    fromX(movement.Position.X)
                end) then
                    fromX(input.Position.X)
                end
            end)
            registerSearch(row, cfg.Text, section)

            function sld:Set(v, fire)
                local number = finiteNumber(v)
                if number == nil then return end
                value = snap(number)
                sld.Value = value
                render()
                if fire and cfg.Callback then cfg.Callback(value) end
            end
            function sld:SetRange(mn, mx)
                mn = finiteNumber(mn)
                mx = finiteNumber(mx)
                if mn == nil or mx == nil or mx <= mn or not finiteNumber(mx - mn) then return false end
                min = mn
                max = mx
                value = snap(clamp(value, min, max))
                sld.Value = value
                render()
                return true
            end
            local function setEnabled(v)
                disabled = not v
                if disabled then inputRouter.Cancel(row) end
                setRowDim(row, face, disabled)
                lblTop.TextTransparency = disabled and 0.5 or 0
                val.TextTransparency = disabled and 0.5 or 0
                rail.BackgroundTransparency = disabled and 0.6 or 0
                fill.BackgroundTransparency = disabled and 0.6 or 0
                handle.BackgroundTransparency = disabled and 0.55 or 0
            end
            return finishElement("Slider", sld, cfg, row, { track }, nil, setEnabled)
        end

        return addSlider
    end
end)()
Components.Dropdown = (function()
    return function(ctx)
        local clamp = ctx.clamp
        local toWidth = ctx.toWidth
        local New = ctx.New
        local corner = ctx.corner
        local list = ctx.list
        local tween = ctx.tween
        local measureText = ctx.measureText
        local theme = ctx.theme
        local GEO = ctx.GEO
        local F = ctx.F
        local icon = ctx.icon
        local closeAllPops = ctx.closeAllPops
        local makeRow = ctx.makeRow
        local setRowDim = ctx.setRowDim
        local rowLabel = ctx.rowLabel
        local overlayBtn = ctx.overlayBtn
        local registerSearch = ctx.registerSearch
        local finishElement = ctx.finishElement

        local function addDropdown(section, cfg)
            cfg = cfg or {}
            local row, face = makeRow(section, GEO.RowH, toWidth(cfg.Width, nil))
            face.Size = UDim2.new(1, 0, 0, GEO.RowH)
            local iconSize = 16
            local iconGap = 6
            local lbl = rowLabel(row, cfg.Text, GEO.RowPad + iconSize + iconGap + GEO.ControlGap)

            local chev = icon(row, "chevron-down", iconSize, theme.TextFaint)
            chev.AnchorPoint = Vector2.new(1, 0.5)
            chev.Position = UDim2.new(1, -GEO.RowPad, 0, GEO.RowH / 2)

            local val = New("TextLabel", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -GEO.RowPad - iconSize - iconGap, 0, GEO.RowH / 2),
                Size = UDim2.new(0, 60, 0, 16),
                BackgroundTransparency = 1,
                FontFace = F.Medium,
                TextSize = 14,
                TextColor3 = theme.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = "",
                ZIndex = 5,
                Parent = row,
            })

            local options = type(cfg.Options) == "table" and table.clone(cfg.Options) or {}
            local multi = cfg.Multi and true or false
            local origOf = {}
            local optTexts = {}
            for i, opt in ipairs(options) do
                local t = tostring(opt)
                optTexts[i] = t
                if origOf[t] == nil then origOf[t] = opt end
            end
            local sel = {}
            local dd
            if multi then
                for _, value in ipairs(type(cfg.Value) == "table" and cfg.Value or {}) do
                    sel[tostring(value)] = true
                end
                dd = { Value = {} }
            else
                local initial = cfg.Value
                if initial == nil then initial = options[1] end
                if initial == nil then initial = "" end
                dd = { Value = initial }
            end
            local function popupHeight()
                local count = math.clamp(#options, 1, GEO.PopupMaxRows)
                return GEO.PopupInset * 2 + count * GEO.OptH + (count - 1) * GEO.PopupGap
            end
            local popH = popupHeight()
            local pop = New("Frame", {
                ClipsDescendants = true,
                Position = UDim2.new(0, 0, 0, GEO.RowH + 4),
                Size = UDim2.new(1, 0, 0, 0),
                BackgroundColor3 = Color3.fromRGB(43, 43, 43),
                BorderSizePixel = 0,
                Visible = false,
                ZIndex = 25,
                Parent = row,
            })
            corner(pop, GEO.PopupRadius)
            local listScroll = New("ScrollingFrame", {
                Position = UDim2.fromOffset(GEO.PopupInset, GEO.PopupInset),
                Size = UDim2.new(1, -GEO.PopupInset * 2, 1, -GEO.PopupInset * 2),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 3,
                VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
                ScrollBarImageColor3 = theme.LineStrong,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                CanvasSize = UDim2.new(0, 0, 0, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                Parent = pop,
            })
            list(listScroll, GEO.PopupGap)
            local emptyLbl = New("TextLabel", {
                Size = UDim2.new(1, 0, 0, GEO.OptH),
                BackgroundTransparency = 1,
                FontFace = F.Medium,
                TextSize = 14,
                TextColor3 = theme.TextFaint,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = "No options",
                Visible = #options == 0,
                Parent = listScroll,
            })
            ctx.padding(emptyLbl, 0, 8, 0, 8)
            dd._open = false
            local optBtns = {}
            local function syncValue()
                local vals = {}
                for i, opt in ipairs(options) do
                    if sel[optTexts[i]] then table.insert(vals, origOf[optTexts[i]]) end
                end
                dd.Value = vals
            end
            local function displayText()
                if multi then
                    local names = {}
                    for i = 1, #optTexts do
                        if sel[optTexts[i]] then table.insert(names, optTexts[i]) end
                    end
                    return table.concat(names, ", ")
                end
                return tostring(dd.Value)
            end
            local function isSelected(text)
                if multi then return sel[text] == true end
                return text == tostring(dd.Value)
            end

            local function refreshChecks()
                for _, option in ipairs(optBtns) do
                    local selected = isSelected(option._text)
                    option._render(selected)
                end
            end

            local displayedText = nil
            local desiredWidth = 0
            local function layoutValue()
                local reserved = GEO.RowPad * 2 + iconSize + iconGap + GEO.ControlGap
                local available = math.max(0, row.AbsoluteSize.X / (ctx.state.scale or 1) - reserved)
                local width = math.min(desiredWidth, math.floor(available * 0.5))
                val.Size = UDim2.fromOffset(width, 16)
                lbl.Size = UDim2.new(1, -reserved - width, 0, 16)
                val.Visible = width > 0
            end
            row:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutValue)
            local function syncAll()
                if multi then syncValue() end
                refreshChecks()
                local text = displayText()
                if text == "" then text = "None" end
                if displayedText == text then return end
                displayedText = text
                val.Text = text
                local width = clamp(math.ceil(measureText(text, 14, F.Medium)), 24, 160)
                if not row.Parent or displayedText ~= text then return end
                desiredWidth = width
                layoutValue()
            end

            local function emitSelection()
                if not cfg.Callback then return end
                cfg.Callback(multi and table.clone(dd.Value) or dd.Value)
            end

            local transition = 0
            local function setOpen(o)
                if dd._open == o or (o and #options == 0) then return end
                dd._open = o
                transition = transition + 1
                local generation = transition
                if o then
                    closeAllPops()
                    listScroll.CanvasPosition = Vector2.new(0, 0)
                    pop.Visible = true
                    pop.Interactable = true
                    pop.Size = UDim2.new(1, 0, 0, 0)
                    tween(pop, 0.20, { Size = UDim2.new(1, 0, 0, popH) }, Enum.EasingStyle.Quart)
                    tween(row, 0.20, { Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, GEO.RowH + 4 + popH) }, Enum.EasingStyle.Quart)
                    tween(chev, 0.20, { Rotation = 180 }, Enum.EasingStyle.Quart)
                else
                    pop.Interactable = false
                    tween(pop, 0.18, { Size = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Quart)
                    tween(row, 0.18, { Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, GEO.RowH) }, Enum.EasingStyle.Quart)
                    tween(chev, 0.18, { Rotation = 0 }, Enum.EasingStyle.Quart)
                    task.delay(0.18, function()
                        if generation == transition and not dd._open and pop.Parent then
                            pop.Visible = false
                        end
                    end)
                end
            end

            local function buildOption(i, opt)
                local otext = tostring(opt)
                local ob = New("TextButton", {
                    Size = UDim2.new(1, 0, 0, GEO.OptH),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    BackgroundColor3 = theme.OptionHover,
                    Text = "",
                    AutoButtonColor = false,
                    LayoutOrder = i,
                    Parent = listScroll,
                })
                corner(ob, GEO.ControlRadius)
                local swatch = cfg.Swatches and cfg.Swatches[otext]
                if swatch then
                    local dot = New("Frame", {
                        Position = UDim2.new(0, 10, 0.5, -6), Size = UDim2.fromOffset(12, 12),
                        BackgroundColor3 = swatch, BorderSizePixel = 0, Parent = ob,
                    })
                    corner(dot, 6)
                    New("UIStroke", { Color = theme.Text, Transparency = 0.82, Parent = dot })
                end
                local ot = New("TextLabel", {
                    Position = UDim2.new(0, swatch and 30 or 10, 0, 0),
                    Size = UDim2.new(1, swatch and -64 or -44, 1, 0),
                    BackgroundTransparency = 1,
                    FontFace = F.Medium,
                    TextSize = 14,
                    TextColor3 = theme.TextMuted,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = otext,
                    Parent = ob,
                })
                local chk = icon(ob, "check", 16, theme.Text)
                chk.AnchorPoint = Vector2.new(1, 0.5)
                chk.Position = UDim2.new(1, -10, 0.5, 0)
                chk.Visible = false

                local hovered = false
                local function renderOption(selected)
                    chk.Visible = selected
                    tween(ob, 0.1, {
                        BackgroundTransparency = hovered and 0 or selected and 0.35 or 1,
                    })
                    tween(ot, 0.1, { TextColor3 = (selected or hovered) and theme.Text or theme.TextMuted })
                end
                ob.MouseEnter:Connect(function()
                    hovered = true
                    renderOption(isSelected(otext))
                end)
                ob.MouseLeave:Connect(function()
                    hovered = false
                    renderOption(isSelected(otext))
                end)
                ob.Activated:Connect(function()
                    if not dd._open then return end
                    if multi then
                        sel[otext] = not sel[otext] or nil
                    else
                        local original = origOf[otext]
                        if original == nil then original = otext end
                        dd.Value = original
                    end
                    syncAll()
                    if not multi then setOpen(false) end
                    emitSelection()
                end)
                table.insert(optBtns, { _btn = ob, _text = otext, _render = renderOption })
            end
            for i, opt in ipairs(options) do
                buildOption(i, opt)
            end
            syncAll()

            local disabled = false
            local btn = overlayBtn(row)
            btn.Size = UDim2.new(1, 0, 0, GEO.RowH)
            btn.Activated:Connect(function()
                if disabled then return end
                setOpen(not dd._open)
            end)
            local searchText = tostring(cfg.Text or "")
            if #optTexts > 0 then searchText = searchText .. " " .. table.concat(optTexts, " ") end
            registerSearch(row, searchText, section)

            function dd:Set(v, fire)
                if multi then
                    sel = {}
                    for _, x in ipairs(type(v) == "table" and v or {}) do sel[tostring(x)] = true end
                else
                    if v == nil then v = "" end
                    dd.Value = v
                end
                syncAll()
                if not multi then setOpen(false) end
                if fire then emitSelection() end
            end
            function dd:SetOptions(opts)
                if type(opts) ~= "table" then return end
                local unchanged = #opts == #options
                if unchanged then
                    for index, option in ipairs(options) do
                        if opts[index] ~= option then
                            unchanged = false
                            break
                        end
                    end
                end
                setOpen(false)
                if unchanged then return end
                options = {}
                origOf, optTexts = {}, {}
                for i, opt in ipairs(opts) do
                    options[i] = opt
                    local t = tostring(opt)
                    optTexts[i] = t
                    if origOf[t] == nil then origOf[t] = opt end
                end
                if multi then
                    local keep = {}
                    for _, t in ipairs(optTexts) do
                        if sel[t] then keep[t] = true end
                    end
                    sel = keep
                else
                    local cur = tostring(dd.Value)
                    if not table.find(optTexts, cur) then
                        local first = options[1]
                        if first == nil then first = "" end
                        dd.Value = first
                    end
                end
                for _, b in ipairs(optBtns) do
                    b._btn:Destroy()
                end
                optBtns = {}
                for i, opt in ipairs(options) do
                    buildOption(i, opt)
                end
                popH = popupHeight()
                if dd._open then
                    pop.Size = UDim2.new(1, 0, 0, popH)
                    row.Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, GEO.RowH + 4 + popH)
                end
                emptyLbl.Visible = #options == 0
                syncAll()
                local searchText = tostring(cfg.Text or "")
                if #optTexts > 0 then searchText = searchText .. " " .. table.concat(optTexts, " ") end
                registerSearch(row, searchText, section)
            end
            local function setEnabled(v)
                disabled = not v
                setRowDim(row, face, disabled)
                if disabled and dd._open then setOpen(false) end
                lbl.TextTransparency = disabled and 0.5 or 0
                val.TextTransparency = disabled and 0.5 or 0
                chev.ImageTransparency = disabled and 0.5 or 0
            end
            lbl.Position = UDim2.new(0, GEO.RowPad, 0, GEO.RowH / 2)
            return finishElement("Dropdown", dd, cfg, row, { btn }, nil, setEnabled)
        end

        return addDropdown
    end
end)()
Components.Keybind = (function()
    return function(ctx)
        local rnd = ctx.rnd
        local toWidth = ctx.toWidth
        local New = ctx.New
        local corner = ctx.corner
        local tween = ctx.tween
        local killTween = ctx.killTween
        local measureText = ctx.measureText
        local MOUSE_NAMES = ctx.MOUSE_NAMES
        local theme = ctx.theme
        local GEO = ctx.GEO
        local F = ctx.F
        local state = ctx.state
        local makeRow = ctx.makeRow
        local setRowDim = ctx.setRowDim
        local rowLabel = ctx.rowLabel
        local registerSearch = ctx.registerSearch
        local finishElement = ctx.finishElement

        local function bindFromString(s)
            if type(s) ~= "string" then return nil, nil end
            for uit, name in pairs(MOUSE_NAMES) do
                if name == s then return nil, uit end
            end
            local joined = s:gsub("%s", "")
            local ok, code = pcall(function()
                return Enum.KeyCode[joined]
            end)
            if ok and code and code ~= Enum.KeyCode.None then return code, nil end
            return nil, nil
        end

        local function addKeybind(section, cfg)
            cfg = cfg or {}
            local row, face = makeRow(section, GEO.RowH, toWidth(cfg.Width, nil))
            local lbl = rowLabel(row, cfg.Text, GEO.ChipMinW + GEO.RowPad + GEO.ControlGap)

            local chip = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -GEO.RowPad, 0.5, 0),
                Size = UDim2.new(0, GEO.ChipMinW, 0, GEO.ChipH),
                BackgroundColor3 = theme.Chip,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 5,
                Parent = row,
            })
            corner(chip, GEO.ControlRadius)
            local mobileToggle = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -GEO.RowPad, 0.5, 0),
                Size = UDim2.fromOffset(100, 36),
                BackgroundColor3 = theme.Chip,
                BorderSizePixel = 0,
                FontFace = F.Semibold,
                TextSize = 13,
                TextColor3 = theme.TextMuted,
                Text = "On screen",
                AutoButtonColor = false,
                Visible = false,
                ZIndex = 5,
                Parent = row,
            })
            corner(mobileToggle, GEO.ControlRadius)
            local txt = New("TextLabel", {
                Position = UDim2.new(0, 8, 0, 0),
                Size = UDim2.new(1, -16, 1, 0),
                BackgroundTransparency = 1,
                FontFace = F.Medium,
                TextSize = 13,
                TextColor3 = theme.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = tostring(cfg.Value or "None"),
                ZIndex = 2,
                Parent = chip,
            })
            local desiredWidth = GEO.ChipMinW
            local measureVersion = 0
            local destroyed = false
            local function fitChip()
                if destroyed or not row.Parent then return end
                if state.deviceMode == "mobile" and state.mobileGui then
                    chip.Visible = false
                    lbl.Size = UDim2.new(1, -(GEO.RowPad * 2 + 114), 0, 18)
                    lbl.TextSize = 14
                    return
                end
                local available = math.max(0, row.AbsoluteSize.X / (ctx.state.scale or 1) - GEO.RowPad * 2 - GEO.ControlGap)
                local limit = math.min(GEO.ChipMaxW, math.floor(available * 0.55))
                local width = math.min(desiredWidth, limit)
                chip.Size = UDim2.fromOffset(width, GEO.ChipH)
                chip.Visible = width > 0
                lbl.Size = UDim2.new(1, -(GEO.RowPad * 2 + GEO.ControlGap + width), 0, 16)
            end
            local function measureChip()
                measureVersion = measureVersion + 1
                local version = measureVersion
                task.defer(function()
                    if destroyed or version ~= measureVersion then return end
                    local width = rnd(measureText(txt.Text, txt.TextSize, txt.FontFace) + 18)
                    if destroyed or version ~= measureVersion then return end
                    desiredWidth = math.clamp(width, GEO.ChipMinW, GEO.ChipMaxW)
                    fitChip()
                end)
            end
            txt:GetPropertyChangedSignal("Text"):Connect(measureChip)
            row:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitChip)
            fitChip()
            measureChip()

            local mode = tostring(cfg.Mode or "Always")
            if mode ~= "Toggle" and mode ~= "Hold" then mode = "Always" end
            local initial = type(cfg.Value) == "string" and cfg.Value or "None"
            local initialCode, initialInput = bindFromString(initial)
            if not initialCode and not initialInput then initial = "None" end
            txt.Text = initial
            local kb = {
                Name = initial,
                KeyCode = nil,
                UserInputType = nil,
                Callback = cfg.Callback,
                Mode = mode,
                Active = false,
            }
            do
                local code, uit = bindFromString(kb.Name)
                kb.KeyCode = code
                kb.UserInputType = uit
            end
            local disabled, hovered = false, false
            row.Destroying:Connect(function()
                destroyed = true
                measureVersion = measureVersion + 1
                killTween(chip, "BackgroundColor3")
                killTween(txt, "TextColor3")
            end)
            local function renderChip(immediate)
                local listening = state.listening == kb and not disabled
                local color = not disabled and (listening and theme.RowHover or hovered and theme.Overlay) or theme.Chip
                local foreground = listening and theme.Text or not disabled and hovered and theme.Text or theme.TextMuted
                if immediate then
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
                if state.listening == kb then state.listening = nil end
                renderChip(false)
            end
            local function cancelListen()
                if state.listening ~= kb then return end
                txt.Text = kb._prev or kb.Name
                stopListen()
            end
            local function commitBind(name, keyCode, uit)
                kb.Name = name
                kb.KeyCode = keyCode
                kb.UserInputType = uit
                kb.Active = false
                txt.Text = name
                stopListen()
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
                txt.Text = "Press key"
                renderChip(false)
            end

            chip.MouseEnter:Connect(function()
                hovered = true
                renderChip(false)
            end)
            chip.MouseLeave:Connect(function()
                hovered = false
                renderChip(false)
            end)
            row:GetPropertyChangedSignal("Visible"):Connect(function()
                if row.Visible then return end
                hovered = false
                cancelListen()
                renderChip(true)
            end)
            chip.InputBegan:Connect(function(input)
                if disabled then return end
                local it = input.UserInputType
                if it == Enum.UserInputType.MouseButton1 or it == Enum.UserInputType.MouseButton2 or it == Enum.UserInputType.MouseButton3 then
                    if state.listening == kb then
                        commitBind(MOUSE_NAMES[it] or "Mouse", nil, it)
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
                return Vector2.new(
                    rnd(math.clamp(position.X, minX, maxX)),
                    rnd(math.clamp(position.Y, minY, maxY))
                )
            end

            local function renderMobileButton()
                if not mobileButton then return end
                local active = (kb.Mode == "Toggle" or kb.Mode == "Hold") and kb.Active
                local highlighted = active or mobileFlashing
                local background = highlighted and theme.Accent
                    or mobilePressed and theme.Overlay or theme.Surface
                tween(mobileButton, mobilePressed and 0.08 or 0.16, {
                    BackgroundColor3 = background,
                    TextColor3 = highlighted and theme.OnAccent or theme.Text,
                }, Enum.EasingStyle.Quint)
                if mobileScale then
                    tween(mobileScale, mobilePressed and 0.08 or 0.18, {
                        Scale = mobilePressed and 0.93 or mobileFlashing and 1.08 or 1,
                    }, Enum.EasingStyle.Quint)
                end
                if mobileOutline then
                    tween(mobileOutline, 0.16, {
                        Color = highlighted and theme.AccentHover or theme.LineStrong,
                        Transparency = highlighted and 0.02 or 0.12,
                        Thickness = highlighted and 1.6 or 1,
                    }, Enum.EasingStyle.Quint)
                end
            end

            local function flashMobileButton()
                if not mobileButton then return end
                mobileFeedbackVersion = mobileFeedbackVersion + 1
                local version = mobileFeedbackVersion
                mobilePressed = false
                mobileFlashing = true
                renderMobileButton()
                task.delay(0.23, function()
                    if destroyed or version ~= mobileFeedbackVersion or not mobileButton then return end
                    mobileFlashing = false
                    renderMobileButton()
                end)
            end

            local function removeMobileButton()
                if not mobileButton then return end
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
                if kb.Mode ~= "Hold" or not kb.Active then return end
                kb.Active = false
                renderMobileButton()
                if kb.Callback then kb.Callback(false, kb.Name, input, false) end
            end

            local function createMobileButton()
                if mobileButton then return end
                local viewport = state.mobileViewport()
                if not mobilePosition then
                    state.mobileControlSerial = (state.mobileControlSerial or 0) + 1
                    local index = state.mobileControlSerial - 1
                    mobilePosition = Vector2.new(
                        viewport.X * 0.82 - (index % 3) * 64,
                        viewport.Y * 0.68 + math.floor(index / 3) * 64
                    )
                end
                mobilePosition = constrainMobilePosition(mobilePosition)
                local label = tostring(cfg.MobileLabel or cfg.Text or kb.Name or "Action")
                local circle = New("TextButton", {
                    Name = "MobileAction",
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromOffset(mobilePosition.X, mobilePosition.Y),
                    Size = UDim2.fromOffset(56, 56),
                    BackgroundColor3 = theme.Surface,
                    BorderSizePixel = 0,
                    AutoButtonColor = false,
                    FontFace = F.Semibold,
                    TextSize = 14,
                    TextScaled = true,
                    TextWrapped = false,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextColor3 = theme.Text,
                    Text = label,
                    ZIndex = 60,
                    Parent = state.mobileGui,
                })
                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = circle,
                })
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 6),
                    PaddingRight = UDim.new(0, 6),
                    Parent = circle,
                })
                New("UITextSizeConstraint", {
                    MinTextSize = 10,
                    MaxTextSize = 13,
                    Parent = circle,
                })
                theme:Watch(circle, renderMobileButton)
                mobileOutline = New("UIStroke", {
                    Color = theme.LineStrong,
                    Thickness = 1,
                    Transparency = 0.12,
                    Parent = circle,
                })
                mobileScale = New("UIScale", {
                    Scale = 1,
                    Parent = circle,
                })
                mobileButton = circle
                circle.InputBegan:Connect(function(input)
                    if destroyed or disabled or not state.mobileControlsReady
                        or not ctx.input.IsPointer(input) then return end
                    local origin = mobilePosition
                    local start = input.Position
                    local moved = false
                    mobileDragMoved = false
                    if not ctx.input.Begin(circle, input, function(movement)
                        local delta = movement.Position - start
                        if not moved and delta.Magnitude < 9 then return end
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
                        if kb.Mode == "Hold" then releaseHold(input) end
                        renderMobileButton()
                    end) then return end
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
                    if mobileDragMoved or destroyed or disabled or not kb.Callback
                        or state.destroyed or state.deviceMode ~= "mobile" then return end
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
                mobileToggle.Text = mobileRequested and "Remove" or "On screen"
                mobileToggle.TextColor3 = mobileRequested and not disabled
                    and theme.Text or theme.TextMuted
                mobileToggle.BackgroundColor3 = mobileRequested and not disabled
                    and theme.RowHover or theme.Chip
                if not mobile or not mobileRequested or disabled or not state.mobileControlsReady then
                    removeMobileButton()
                else
                    createMobileButton()
                end
                fitChip()
            end

            mobileToggle.Activated:Connect(function()
                if disabled or state.deviceMode ~= "mobile" then return end
                mobileRequested = not mobileRequested
                syncMobileMode()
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

            function kb:Set(name)
                if type(name) ~= "string" then return end
                local code, uit = bindFromString(name)
                if name ~= "None" and not code and not uit then return end
                if state.listening == kb then cancelListen() end
                kb.Name = name
                kb.KeyCode = code
                kb.UserInputType = uit
                kb.Active = false
                txt.Text = tostring(name)
                renderMobileButton()
            end
            local function setEnabled(v)
                disabled = not v
                setRowDim(row, face, disabled)
                if disabled then
                    if state.listening == kb then cancelListen() end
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
            return finishElement("Keybind", kb, cfg, row, { chip, mobileToggle }, nil, setEnabled)
        end

        return addKeybind
    end
end)()
Components.ColorPicker = (function()
    return function(ctx)
        local inputRouter = ctx.input
        local rnd = ctx.rnd
        local clamp = ctx.clamp
        local toWidth = ctx.toWidth
        local New = ctx.New
        local corner = ctx.corner
        local tween = ctx.tween
        local measureText = ctx.measureText
        local colorToHex = ctx.colorToHex
        local hexToColor = ctx.hexToColor
        local theme = ctx.theme
        local GEO = ctx.GEO
        local F = ctx.F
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
            local row, face = makeRow(section, GEO.RowH, toWidth(cfg.Width, nil))
            local hexW = rnd(math.max(44, measureText(colorToHex(theme.Accent), 12, F.Mono)))
            local lbl = rowLabel(row, cfg.Text, hexW + 9 + GEO.Swatch + GEO.RowPad + GEO.ControlGap)

            local trigger = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -GEO.RowPad, 0.5, 0),
                Size = UDim2.new(0, hexW + 9 + GEO.Swatch, 0, GEO.Swatch),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 5,
                Parent = row,
            })
            local hexLbl = New("TextLabel", {
                Size = UDim2.new(0, hexW, 1, 0),
                BackgroundTransparency = 1,
                FontFace = F.Mono,
                TextSize = 13,
                TextColor3 = theme.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = colorToHex(theme.Accent),
                ZIndex = 6,
                Parent = trigger,
            })
            local swatch = New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.new(0, GEO.Swatch, 0, GEO.Swatch),
                BackgroundColor3 = theme.Accent,
                BorderSizePixel = 0,
                ZIndex = 6,
                Parent = trigger,
            })
            corner(swatch, GEO.ControlRadius)
            local function layoutTrigger()
                local available = math.max(0, row.AbsoluteSize.X / (ctx.state.scale or 1) - GEO.RowPad * 2 - GEO.ControlGap)
                local showHex = available >= (hexW + 9 + GEO.Swatch) * 2
                local width = math.min(available, showHex and hexW + 9 + GEO.Swatch or GEO.Swatch)
                trigger.Size = UDim2.fromOffset(width, GEO.Swatch)
                trigger.Visible = width >= GEO.Swatch
                hexLbl.Visible = showHex
                lbl.Size = UDim2.new(1, -(GEO.RowPad * 2 + GEO.ControlGap + width), 0, 16)
            end
            row:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutTrigger)
            layoutTrigger()

            local popH = 22 + GEO.SVH + 10 + GEO.Swatch
            local pop = New("Frame", {
                ClipsDescendants = true,
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -GEO.RowPad, 0, GEO.RowH + 6),
                Size = UDim2.new(0, GEO.PopW, 0, popH),
                BackgroundColor3 = Color3.fromRGB(43, 43, 43),
                BorderSizePixel = 0,
                Visible = false,
                ZIndex = 25,
                Parent = row,
            })
            corner(pop, GEO.PopupRadius)
            local popFace = New("Frame", {
                Position = UDim2.fromOffset(10, 10),
                Size = UDim2.new(1, -20, 1, -20),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = pop,
            })

            local sv = New("Frame", {
                Size = UDim2.new(1, -(GEO.HueW + 10), 1, -GEO.Swatch - 10),
                Active = true,
                BackgroundColor3 = Color3.new(0, 0, 0),
                BorderSizePixel = 0,
                Parent = popFace,
            })
            corner(sv, 8)
            local svHue = New("Frame", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Parent = sv,
            })
            corner(svHue, 8)
            local svGrad = New("UIGradient", {
                Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1, 0, 0)),
                Rotation = 0,
                Parent = svHue,
            })
            local svDark = New("Frame", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundColor3 = Color3.new(0, 0, 0),
                BorderSizePixel = 0,
                Parent = sv,
            })
            corner(svDark, 8)
            New("UIGradient", {
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(1, 0),
                }),
                Rotation = 90,
                Parent = svDark,
            })
            local dot = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.fromOffset(14, 14),
                BackgroundColor3 = Color3.new(0, 0, 0),
                BorderSizePixel = 0,
                ZIndex = 3,
                Parent = sv,
            })
            corner(dot, 7)
            local dotFace = New("Frame", {
                Position = UDim2.new(0, 1, 0, 1),
                Size = UDim2.new(1, -2, 1, -2),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Parent = dot,
            })
            corner(dotFace, 6)

            local hue = New("Frame", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, 0, 0, 0),
                Size = UDim2.new(0, GEO.HueW, 1, -GEO.Swatch - 10),
                Active = true,
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Parent = popFace,
            })
            corner(hue, 7)
            New("UIGradient", {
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
            local hdot = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0),
                Size = UDim2.fromOffset(GEO.HueW + 4, 8),
                BackgroundColor3 = Color3.new(0, 0, 0),
                BorderSizePixel = 0,
                ZIndex = 3,
                Parent = hue,
            })
            corner(hdot, 4)
            local hdotFace = New("Frame", {
                Position = UDim2.new(0, 1, 0, 1),
                Size = UDim2.new(1, -2, 1, -2),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Parent = hdot,
            })
            corner(hdotFace, 3)

            local preview = New("Frame", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.fromScale(0, 1),
                Size = UDim2.new(0, GEO.Swatch, 0, GEO.Swatch),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = popFace,
            })
            corner(preview, 6)
            local previewFace = New("Frame", {
                Position = UDim2.new(0, 0, 0, 0),
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundColor3 = theme.Accent,
                BorderSizePixel = 0,
                Parent = preview,
            })
            corner(previewFace, 6)
            New("TextLabel", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.new(0, GEO.Swatch + 10, 1, 0),
                Size = UDim2.new(0, 0, 0, GEO.Swatch),
                BackgroundTransparency = 1,
                FontFace = F.Mono,
                TextSize = 11,
                TextColor3 = theme.TextFaint,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = "HEX",
                Parent = popFace,
            })
            local hexVal = New("TextLabel", {
                AnchorPoint = Vector2.new(1, 1),
                Position = UDim2.fromScale(1, 1),
                Size = UDim2.new(0, rnd(math.max(52, measureText(colorToHex(theme.Accent), 12, F.Mono))), 0, GEO.Swatch),
                BackgroundTransparency = 1,
                FontFace = F.Mono,
                TextSize = 13,
                TextColor3 = theme.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = colorToHex(theme.Accent),
                Parent = popFace,
            })

            local startColor = hexToColor(cfg.Value) or theme.Accent
            local h, s, v = Color3.toHSV(startColor)
            local cp = { Hex = colorToHex(startColor) }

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
                    hexVal.Text = hex
                end
                cp.Hex = hex
                cp.Color = color
                if fire and cfg.Callback then cfg.Callback(hex, color) end
            end

            local open = false
            local function bindPad(el, apply)
                el.InputBegan:Connect(function(input)
                    if not open then return end
                    if inputRouter.Begin(row, input, apply) then
                        apply(input)
                    end
                end)
            end
            local function applySV(input)
                local r, sz = sv.AbsolutePosition, sv.AbsoluteSize
                if sz.X < 1 or sz.Y < 1 then return end
                local saturation = clamp((input.Position.X - r.X) / sz.X, 0, 1)
                local brightness = 1 - clamp((input.Position.Y - r.Y) / sz.Y, 0, 1)
                if s == saturation and v == brightness then return end
                s, v = saturation, brightness
                render(true)
            end
            local function applyHue(input)
                local r, sz = hue.AbsolutePosition, hue.AbsoluteSize
                if sz.Y < 1 then return end
                local hueValue = clamp((input.Position.Y - r.Y) / sz.Y, 0, 1)
                if h == hueValue then return end
                h = hueValue
                render(true)
            end
            bindPad(sv, applySV)
            bindPad(hue, applyHue)

            local transition = 0
            local popFade = ctx.fade(pop)
            local direction = -1
            local function setOpen(o)
                if open == o then return end
                open = o
                transition = transition + 1
                local generation = transition
                if o then
                    closeAllPops(pop)
                    local x, y, cappedH = mountPop(row, pop, popH, GEO.PopW, true)
                    direction = y < row.AbsolutePosition.Y / (ctx.state.rootScale or ctx.state.scale or 1) and 1 or -1
                    if not pop.Visible then
                        pop.Position = UDim2.new(0, x, 0, y + direction * 6)
                        popFade.Set(1)
                    end
                    pop.Visible = true
                    pop.Interactable = true
                    popFade.Play(0, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
                    tween(pop, 0.22, { Position = UDim2.new(0, x, 0, y) }, Enum.EasingStyle.Quart)
                    registerPop(row, pop, setOpen, cappedH, GEO.PopW, true)
                else
                    inputRouter.Cancel(row)
                    unregisterPop(pop)
                    local pos = pop.Position
                    pop.Interactable = false
                    tween(pop, 0.15, { Position = UDim2.new(0, pos.X.Offset, 0, pos.Y.Offset + direction * 4) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                    popFade.Play(1, 0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, function()
                        if generation == transition and not open and pop.Parent then
                            pop.Visible = false
                        end
                    end)
                end
            end
            local disabled = false
            trigger.Activated:Connect(function()
                if disabled then return end
                setOpen(not open)
            end)
            registerSearch(row, cfg.Text, section)
            render(false)

            function cp:Set(hex, fire)
                local color = hexToColor(hex)
                if not color then return end
                h, s, v = Color3.toHSV(color)
                render(fire and true or false)
            end
            local function setEnabled(v)
                disabled = not v
                setRowDim(row, face, disabled)
                if disabled and open then setOpen(false) end
                lbl.TextTransparency = disabled and 0.5 or 0
                hexLbl.TextTransparency = disabled and 0.5 or 0
                swatch.BackgroundTransparency = disabled and 0.45 or 0
            end
            return finishElement("ColorPicker", cp, cfg, row, { trigger }, pop, setEnabled)
        end

        return addColorPicker
    end
end)()
Components.Input = (function()
    return function(ctx)
        local toWidth = ctx.toWidth
        local New = ctx.New
        local corner = ctx.corner
        local padding = ctx.padding
        local tween = ctx.tween
        local killTween = ctx.killTween
        local measureText = ctx.measureText
        local theme = ctx.theme
        local GEO = ctx.GEO
        local F = ctx.F
        local makeRow = ctx.makeRow
        local setRowDim = ctx.setRowDim
        local rowLabel = ctx.rowLabel
        local registerSearch = ctx.registerSearch
        local finishElement = ctx.finishElement

        local function addInput(section, cfg)
            cfg = cfg or {}
            local row, face = makeRow(section, GEO.RowH, toWidth(cfg.Width, nil))
            local minWidth = GEO.FieldMinW
            local gap = GEO.ControlGap
            local lbl = rowLabel(row, cfg.Text, minWidth + GEO.RowPad + gap)

            local field = New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -GEO.RowPad, 0.5, 0),
                Size = UDim2.new(0, minWidth, 0, GEO.FieldH),
                BackgroundTransparency = 1,
                ClipsDescendants = true,
                BorderSizePixel = 0,
                ZIndex = 5,
                Parent = row,
            })
            local box = New("TextBox", {
                Position = UDim2.fromOffset(0, 0),
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundColor3 = theme.Surface,
                BorderSizePixel = 0,
                Text = cfg.Value == nil and "" or tostring(cfg.Value),
                PlaceholderText = tostring(cfg.Placeholder or ""),
                PlaceholderColor3 = theme.TextFaint,
                FontFace = F.Regular,
                TextSize = 14,
                TextColor3 = theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = false,
                ClearTextOnFocus = false,
                ClipsDescendants = true,
                ZIndex = 2,
                Parent = field,
            })
            corner(box, GEO.ControlRadius)
            padding(box, 0, 8, 0, 8)

            local desiredWidth = minWidth
            local targetWidth = minWidth
            local measurementVersion = 0
            local measurementQueued = false
            local destroyed = false

            local function maximumWidth()
                local width = row.AbsoluteSize.X / (ctx.state.scale or 1)
                if width <= 0 then return GEO.FieldW end
                local available = math.max(0, width - GEO.RowPad * 2 - gap)
                local labelReserve = math.min(64, available * 0.5)
                return math.max(0, math.floor(math.min(GEO.FieldW, available * 0.48, available - labelReserve)))
            end

            local function updateLabel()
                local reserved = field.Size.X.Offset + GEO.RowPad * 2 + gap
                lbl.Size = UDim2.new(1, -reserved, 0, 16)
            end

            local function updateWidth(animate)
                if destroyed or not row.Parent then return end
                local limit = maximumWidth()
                local width = math.min(limit, math.max(minWidth, desiredWidth))
                if width == targetWidth and field.Size.X.Offset <= limit then return end
                targetWidth = width
                local size = UDim2.new(0, width, 0, GEO.FieldH)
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
                if measurementQueued or destroyed then return end
                measurementQueued = true
                task.defer(function()
                    measurementQueued = false
                    if destroyed or not row.Parent then return end
                    local version = measurementVersion
                    local text = box.Text
                    if text == "" then text = box.PlaceholderText end
                    local width = minWidth
                    if text ~= "" then
                        width = math.ceil(measureText(text, box.TextSize, box.FontFace)) + 20
                    end
                    if destroyed or not row.Parent or version ~= measurementVersion then return end
                    desiredWidth = math.clamp(width, minWidth, GEO.FieldW)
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
            if debounce ~= nil and debounce <= 0 then debounce = nil end
            local dbGen = 0
            local disabled, hovered, focused = false, false, false
            local function renderField(immediate)
                local color = not disabled and (focused and theme.RowHover or hovered and theme.Overlay) or theme.Surface
                if immediate then
                    killTween(box, "BackgroundColor3")
                    box.BackgroundColor3 = color
                else
                    tween(box, 0.12, { BackgroundColor3 = color })
                end
            end
            box.MouseEnter:Connect(function()
                hovered = true
                renderField(false)
            end)
            box.MouseLeave:Connect(function()
                hovered = false
                renderField(false)
            end)
            box.Focused:Connect(function()
                focused = true
                renderField(false)
            end)
            box.FocusLost:Connect(function(enter)
                focused = false
                renderField(false)
                dbGen = dbGen + 1
                if not disabled and cfg.Callback then cfg.Callback(box.Text, enter and true or false) end
            end)
            row:GetPropertyChangedSignal("Visible"):Connect(function()
                if row.Visible then return end
                hovered = false
                box:ReleaseFocus()
                focused = false
                renderField(true)
            end)
            box:GetPropertyChangedSignal("PlaceholderText"):Connect(queueMeasurement)
            registerSearch(row, cfg.Text, section)

            local inp = { Text = box.Text }
            function inp:Set(text)
                dbGen = dbGen + 1
                inp.Text = text == nil and "" or tostring(text)
                box.Text = inp.Text
            end
            box:GetPropertyChangedSignal("Text"):Connect(function()
                queueMeasurement()
                if inp.Text == box.Text then return end
                inp.Text = box.Text
                if cfg.Live and cfg.Callback then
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
                box.BackgroundTransparency = d and 0.45 or 0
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
Components.Button = (function()
    return function(ctx)
        local rnd = ctx.rnd
        local toWidth = ctx.toWidth
        local New = ctx.New
        local corner = ctx.corner
        local tween = ctx.tween
        local killTween = ctx.killTween
        local measureText = ctx.measureText
        local theme = ctx.theme
        local GEO = ctx.GEO
        local F = ctx.F
        local registerSearch = ctx.registerSearch
        local finishElement = ctx.finishElement

        local function addButton(section, cfg)
            cfg = cfg or {}
            local primary = cfg.Primary and true or false
            local btext = tostring(cfg.Text or "Button")
            local wUD = toWidth(cfg.Width, UDim.new(1, 0))
            if type(cfg.Width) == "string" and string.find(string.lower(cfg.Width), "auto", 1, true) then
                wUD = UDim.new(0, math.max(46, rnd(measureText(btext, 14, F.Semibold)) + 28))
            end
            local shell = New("Frame", {
                Size = UDim2.new(wUD.Scale, wUD.Offset, 0, GEO.RowH),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 1,
                Parent = section.Rows,
            })
            local btn = New("TextButton", {
                Position = UDim2.new(0, 0, 0, 0),
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundColor3 = primary and theme.Accent or theme.Overlay,
                BackgroundTransparency = 0,
                Text = btext,
                FontFace = F.Semibold,
                TextSize = 14,
                TextColor3 = primary and theme.OnAccent or theme.TextMuted,
                TextTruncate = Enum.TextTruncate.AtEnd,
                AutoButtonColor = false,
                BorderSizePixel = 0,
                ZIndex = 2,
                Parent = shell,
            })
            corner(btn, GEO.RowRadius)
            ctx.padding(btn, 0, 14, 0, 14)
            local disabled, hovered, pressed = false, false, false
            local function render(immediate)
                local base = primary and theme.Accent or theme.Overlay
                local hover = primary and theme.AccentHover or theme.RowHover
                local active = not disabled and hovered
                local background = active and hover or base
                if pressed and not disabled then
                    background = hover:Lerp(theme.Surface, 0.28)
                end
                local foreground = primary and ctx.foreground(background)
                    or ((active or pressed) and not disabled and theme.Text or theme.TextMuted)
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
            if primary then theme:Watch(btn, function() render(true) end) end
            btn.MouseEnter:Connect(function()
                hovered = true
                render(false)
            end)
            btn.MouseLeave:Connect(function()
                hovered = false
                render(false)
            end)
            btn.InputBegan:Connect(function(input)
                if disabled or not ctx.input.IsPointer(input) then return end
                if not ctx.input.Begin(shell, input, function() end, function()
                    pressed = false
                    if btn.Parent then render(false) end
                end) then return end
                pressed = true
                render(false)
            end)
            shell:GetPropertyChangedSignal("Visible"):Connect(function()
                if shell.Visible then return end
                ctx.input.Cancel(shell)
                hovered, pressed = false, false
                render(true)
            end)
            btn.Activated:Connect(function()
                if disabled then return end
                if cfg.Callback then cfg.Callback() end
            end)
            registerSearch(shell, btext, section)
            local b = { Button = btn }
            function b:Set(text)
                btn.Text = tostring(text)
                registerSearch(shell, btn.Text, section)
            end
            local function setEnabled(v)
                disabled = not v
                if disabled then
                    ctx.input.Cancel(shell)
                    pressed = false
                end
                render(true)
            end
            return finishElement("Button", b, cfg, shell, { btn }, nil, setEnabled)
        end

        return addButton
    end
end)()
Components.Paragraph = (function()
    return function(ctx)
        local New = ctx.New
        local padding = ctx.padding
        local theme = ctx.theme
        local F = ctx.F
        local GEO = ctx.GEO
        local registerSearch = ctx.registerSearch
        local finishElement = ctx.finishElement

        local function addParagraph(section, cfg)
            cfg = cfg or {}
            local lbl = New("TextLabel", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                FontFace = F.Regular,
                TextSize = 14,
                LineHeight = 1.2,
                TextColor3 = theme.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextWrapped = true,
                Text = tostring(cfg.Text or ""),
                Parent = section.Rows,
            })
            padding(lbl, 5, GEO.RowPad, 5, GEO.RowPad)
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
Components.Image = (function()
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

        local Media = ctx.Media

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


            function element:SetImage(value)
                generation = generation + 1
                local ticket = generation
                local function active() return ticket == generation and row.Parent ~= nil end
                element.Source, element.Loaded, element.Error = value, false, nil
                image.Image = ""
                image.ImageTransparency = 1
                status.Text = "Loading image"
                status.Visible = true
                task.spawn(function()
                    local ok, media, failure = pcall(Media.Load, value, {
                        Resolution = cfg.Resolution,
                        DecodeGIF = ctx.decodeGIF,
                        DecodeImage = ctx.decodeImage,
                    }, active)
                    if not active() then return end
                    if not ok or not media then
                        errorState(not ok and tostring(media) or failure or "Image unavailable")
                        return
                    end
                    image.Image = media.Uri
                    if not media.Loaded then
                        local loaded, why = Media.Preload(media.Uri, active)
                        if not active() then return end
                        if not loaded then errorState(why or "Image could not be displayed"); return end
                    end
                    ready()
                    if media.Frames and #media.Frames > 1 then
                        local frame, elapsed, last = 1, 0, os.clock()
                        while active() do
                            task.wait(0.03)
                            local now = os.clock()
                            if not active() then break end
                            if Media.Visible(row) then
                                elapsed = elapsed + now - last
                                local steps = 0
                                while elapsed >= media.Frames[frame].Delay and steps < #media.Frames do
                                    elapsed = elapsed - media.Frames[frame].Delay
                                    frame = frame % #media.Frames + 1
                                    steps = steps + 1
                                end
                                if steps > 0 then image.Image = media.Frames[frame].Uri end
                            end
                            last = now
                        end
                    end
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
end)()
Components.Row = (function()
    return function(ctx)
        local rnd = ctx.rnd
        local New = ctx.New
        local normCfg = ctx.normCfg
        local GEO = ctx.GEO
        local finishElement = ctx.finishElement
        local addToggle = ctx.addToggle
        local addDropdown = ctx.addDropdown
        local addKeybind = ctx.addKeybind
        local addColorPicker = ctx.addColorPicker
        local addButton = ctx.addButton

        local function addRowContainer(section, cfg)
            cfg = cfg or {}
            local gap = tonumber(cfg.Gap) or GEO.GridGap
            if gap ~= gap or math.abs(gap) == math.huge then gap = GEO.GridGap end
            gap = math.max(0, gap)
            local container = New("Frame", {
                Size = UDim2.new(1, 0, 0, GEO.RowH),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = section.Rows,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, gap),
                SortOrder = Enum.SortOrder.LayoutOrder,
                FillDirection = Enum.FillDirection.Horizontal,
                Parent = container,
            })
            local r = {
                Frame = container,
                Rows = container,
                _parent = section,
                _isRow = true,
                _cells = {},
                _children = {},
            }
            local function layoutCells()
                local count = #r._cells
                if count == 0 then return end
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
                    if index then table.remove(r._cells, index) end
                    index = table.find(r._children, el)
                    if index then table.remove(r._children, index) end
                    if container.Parent then layoutCells() end
                end)
                layoutCells()
            end
            container:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutCells)

            function r:Button(a, b)
                local c = normCfg(a, b)
                local el = addButton(self, c)
                addCell(el, c)
                return el
            end
            function r:Toggle(a, b)
                local c = normCfg(a, b)
                local el = addToggle(self, c)
                addCell(el, c)
                return el
            end
            function r:Dropdown(a, b)
                local c = normCfg(a, b)
                local el = addDropdown(self, c)
                addCell(el, c)
                return el
            end
            function r:Keybind(a, b)
                local c = normCfg(a, b)
                local el = addKeybind(self, c)
                addCell(el, c)
                return el
            end
            function r:ColorPicker(a, b)
                local c = normCfg(a, b)
                local el = addColorPicker(self, c)
                addCell(el, c)
                return el
            end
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
local Reborn = {
    Version = "0.11.1",
    NotificationsEnabled = true,
    _windows = {},
    _widgets = {},
    _configs = {},
}

Reborn.Theme = Theme.Default
Reborn.Themes = Theme.Presets
Reborn.ThemeNames = Theme.Names
local Core = createCore(Theme, createAnimation, createFade)
local Icons = createIcons(Core)
local Notifications = createNotifications(Reborn, Core, Theme, Icons)
createWindow(Reborn, Core, Theme, Icons, Notifications, Components, attachConfig, createNavigation, createPopovers, createLifecycle, createInput, createComponentContext, bindKeybinds, createTooltip, createPillLayout)
createWidget(Reborn, Core, Theme, Icons, Notifications, Components, attachConfig, createPopovers, createLifecycle, createInput, createComponentContext, bindKeybinds, createTooltip)

function Reborn:Unload()
    for _, widget in ipairs(table.clone(self._widgets)) do
        pcall(function() widget:Destroy() end)
    end
    table.clear(self._widgets)
    for i = #self._windows, 1, -1 do
        pcall(function() self._windows[i]:Destroy() end)
    end
    self._windows = {}
    if self._toastGui then
        pcall(function() self._toastGui:Destroy() end)
        self._toastGui = nil
        self._toastLayer = nil
    end
end

Reborn.Destroy = Reborn.Unload

return Reborn
