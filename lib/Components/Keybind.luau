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
        local outline = New("UIStroke", {
            Color = theme.Accent,
            Thickness = 1,
            Transparency = 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Parent = chip,
        })
        local txt = New("TextLabel", {
            Position = UDim2.new(0, 8, 0, 0),
            Size = UDim2.new(1, -16, 1, 0),
            BackgroundTransparency = 1,
            FontFace = F.Medium,
            TextSize = 12,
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
                outline.Transparency = listening and 0.35 or 1
            else
                tween(chip, 0.12, { BackgroundColor3 = color })
                tween(txt, 0.12, { TextColor3 = foreground })
                tween(outline, 0.12, { Transparency = listening and 0.35 or 1 })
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
        registerSearch(row, cfg.Text, section)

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
        end
        return finishElement("Keybind", kb, cfg, row, { chip }, nil, setEnabled)
    end

    return addKeybind
end
