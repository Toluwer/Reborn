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

local function luminance(c)
    return 0.2126 * linear(c.R) + 0.7152 * linear(c.G) + 0.0722 * linear(c.B)
end

local function foreground(color)
    return luminance(color) > 0.179 and black or white
end

local function resolve(value)
    if typeof(value) == "Color3" then return value end
    if type(value) == "string" then
        if value:match("^#%x%x%x%x%x%x$") then return Color3.fromHex(value:sub(2)) end
        return presets[value]
    end
    if type(value) == "table" then return value.Accent or DEFAULT_THEME.Accent end
end

local function palette(value)
    local root = resolve(value)
    if typeof(root) ~= "Color3" then return end
    local colors = table.clone(DEFAULT_THEME)
    if type(value) == "table" then
        for key, color in pairs(value) do
            if typeof(color) == "Color3" then colors[key] = color end
        end
    end
    local accent = root
    for _ = 1, 12 do
        if accent == DEFAULT_THEME.Accent or luminance(accent) >= 0.153 then break end
        accent = accent:Lerp(white, 0.07)
    end
    colors.Root = root
    colors.Accent = accent
    if accent ~= DEFAULT_THEME.Accent and not (type(value) == "table" and value.AccentHover) then
        colors.AccentHover = accent:Lerp(luminance(accent) > 0.8 and black or white, 0.12)
    end
    colors.OnAccent = foreground(accent)
    colors.AccentText = accent
    for _ = 1, 12 do
        if (luminance(colors.AccentText) + 0.05) / (luminance(colors.Overlay) + 0.05) >= 4.5 then break end
        colors.AccentText = colors.AccentText:Lerp(white, 0.09)
    end
    colors.Selection = colors.Overlay:Lerp(accent, 0.16)
    return colors
end

local function create(initial)
    local colors = palette(initial) or palette("Blue")
    local listeners = {}
    local methods = {}
    function methods:Watch(instance, update)
        listeners[instance] = update
        instance.Destroying:Once(function() listeners[instance] = nil end)
    end
    function methods:Set(value)
        local nextColors = palette(value)
        if not nextColors then return false end
        for _, key in ipairs({ "Root", "Accent", "AccentHover", "OnAccent", "AccentText" }) do
            self[key] = nextColors[key]
        end
        self.Selection = self.Overlay:Lerp(self.Accent, 0.16)
        for instance, update in pairs(listeners) do
            if instance.Parent then update(instance) end
        end
        return true
    end
    return setmetatable(colors, { __index = methods })
end

return {
    Default = DEFAULT_THEME, Fonts = F, Geometry = GEO, Create = create,
    Names = table.freeze(names), Presets = table.freeze(presets), Foreground = foreground,
}
