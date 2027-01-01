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
