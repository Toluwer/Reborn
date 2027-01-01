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
