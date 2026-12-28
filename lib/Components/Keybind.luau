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
