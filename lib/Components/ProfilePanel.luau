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
