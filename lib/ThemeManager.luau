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
