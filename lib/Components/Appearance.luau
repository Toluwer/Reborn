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
