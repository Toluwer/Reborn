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
