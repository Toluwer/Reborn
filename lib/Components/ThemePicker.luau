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
