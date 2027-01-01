return function(ctx)
    local rnd = ctx.rnd
    local toWidth = ctx.toWidth
    local createInstance = ctx.New
    local corner = ctx.corner
    local tween = ctx.tween
    local killTween = ctx.killTween
    local measureText = ctx.measureText
    local mouseNames = ctx.MOUSE_NAMES
    local theme = ctx.theme
    local geometry = ctx.GEO
    local fonts = ctx.F
    local state = ctx.state
    local makeRow = ctx.makeRow
    local setRowDim = ctx.setRowDim
    local rowLabel = ctx.rowLabel
    local registerSearch = ctx.registerSearch
    local finishElement = ctx.finishElement

    local function bindFromString(s)
        if type(s) ~= "string" then
            return nil, nil
        end
        for uit, name in pairs(mouseNames) do
            if name == s then
                return nil, uit
            end
        end
        local joined = s:gsub("%s", "")
        local ok, code = pcall(function()
            return Enum.KeyCode[joined]
        end)
        if ok and code and code ~= Enum.KeyCode.None then
            return code, nil
        end
        return nil, nil
    end

    local function addKeybind(section, cfg)
        cfg = cfg or {}
        local row, face = makeRow(section, geometry.RowH, toWidth(cfg.Width, nil))
        local lbl = rowLabel(row, cfg.Text, geometry.ChipMinW + geometry.RowPad + geometry.ControlGap)

        local chip = createInstance("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -geometry.RowPad, 0.5, 0),
            Size = UDim2.new(0, geometry.ChipMinW, 0, geometry.ChipH),
            BackgroundColor3 = theme:Slot("Chip"),
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 5,
            Parent = row,
        })
        corner(chip, geometry.ControlRadius)
        local edge = createInstance("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = theme.LineStrong,
            Parent = chip,
        })
        local mobileToggle = createInstance("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -geometry.RowPad, 0.5, 0),
            Size = UDim2.fromOffset(cfg.Inline and 42 or 100, 36),
            BackgroundColor3 = theme:Slot("Chip"),
            BorderSizePixel = 0,
            FontFace = fonts.Semibold,
            TextSize = 13,
            TextColor3 = theme:Slot("TextMuted"),
            Text = "On screen",
            AutoButtonColor = false,
            Visible = false,
            ZIndex = 5,
            Parent = row,
        })
        corner(mobileToggle, geometry.ControlRadius)
        local txt = createInstance("TextLabel", {
            Position = UDim2.new(0, 6, 0, 0),
            Size = UDim2.new(1, -12, 1, 0),
            BackgroundTransparency = 1,
            FontFace = fonts.Semibold,
            TextSize = 13,
            TextColor3 = theme:Slot("Text"),
            TextXAlignment = Enum.TextXAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = tostring(cfg.Value or "None"),
            ZIndex = 2,
            Parent = chip,
        })
        if cfg.Inline then
            chip.Position = UDim2.fromScale(1, 0.5)
            mobileToggle.Size = UDim2.fromScale(1, 1)
            mobileToggle.Position = chip.Position
        end
        local function displayName(name)
            return (
                name:gsub("Left%s*Control", "Ctrl")
                    :gsub("Right%s*Control", "RCtrl")
                    :gsub("Left%s*Shift", "Shift")
                    :gsub("Right%s*Shift", "RShift")
                    :gsub("Left%s*Alt", "Alt")
                    :gsub("Right%s*Alt", "RAlt")
            )
        end
        local desiredWidth = geometry.ChipMinW
        local measureVersion = 0
        local destroyed = false
        local function fitChip()
            if destroyed or not row.Parent then
                return
            end
            if cfg.Inline then
                lbl.Visible = false
                local width = state.deviceMode == "mobile" and 40 or math.min(desiredWidth, 96)
                local size = UDim2.fromOffset(math.max(cfg.Width, width), geometry.ChipH)
                if row.Size ~= size then
                    row.Size = size
                end
            end
            if state.deviceMode == "mobile" and state.mobileGui then
                chip.Visible = false
                lbl.Size = UDim2.new(1, -(geometry.RowPad * 2 + 114), 0, 18)
                lbl.TextSize = 14
                return
            end
            local available =
                math.max(0, row.AbsoluteSize.X / (ctx.state.scale or 1) - geometry.RowPad * 2 - geometry.ControlGap)
            local limit = math.min(geometry.ChipMaxW, math.floor(available * 0.55))
            local width = cfg.Inline and row.Size.X.Offset or math.min(desiredWidth, limit)
            chip.Size = UDim2.fromOffset(width, geometry.ChipH)
            chip.Visible = width > 0
            lbl.Size = UDim2.new(1, -(geometry.RowPad * 2 + geometry.ControlGap + width), 0, 16)
        end
        local function measureChip()
            measureVersion = measureVersion + 1
            local version = measureVersion
            task.defer(function()
                if destroyed or version ~= measureVersion then
                    return
                end
                local width = rnd(measureText(txt.Text, txt.TextSize, txt.FontFace) + (cfg.Inline and 14 or 20))
                if destroyed or version ~= measureVersion then
                    return
                end
                desiredWidth = math.clamp(width, cfg.Inline and 30 or geometry.ChipMinW, geometry.ChipMaxW)
                fitChip()
            end)
        end
        txt:GetPropertyChangedSignal("Text"):Connect(measureChip)
        row:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitChip)
        fitChip()
        measureChip()

        cfg.Whitelist = cfg.Whitelist or cfg.Whitelisted
        cfg.Blacklist = cfg.Blacklist or cfg.Blacklisted
        if cfg.DefaultModifiers and #cfg.DefaultModifiers > 0 then
            local names = {}
            for _, key in ipairs(cfg.DefaultModifiers) do
                table.insert(names, typeof(key) == "EnumItem" and key.Name or key)
            end
            local value = cfg.Value
            table.insert(names, typeof(value) == "EnumItem" and value.Name or value)
            cfg.Value, cfg.Modifiers = table.concat(names, "+"), true
        end
        local mode = tostring(cfg.Mode or "Always")
        if mode ~= "Toggle" and mode ~= "Hold" then
            mode = "Always"
        end
        local function parse(value)
            if typeof(value) == "EnumItem" then
                value = value.Name
            end
            if type(value) ~= "string" then
                return
            end
            local parts = string.split(value, "+")
            local key = table.remove(parts)
            local code, mouse = bindFromString(key)
            if not code and not mouse and key ~= "None" then
                return
            end
            if key ~= "None" then
                if
                    cfg.Whitelist
                    and not table.find(cfg.Whitelist, key)
                    and not table.find(cfg.Whitelist, code or mouse)
                then
                    return
                end
                if cfg.Blacklist and (table.find(cfg.Blacklist, key) or table.find(cfg.Blacklist, code or mouse)) then
                    return
                end
            end
            local modifiers = {}
            for _, part in ipairs(parts) do
                local modifier = bindFromString(part)
                if not modifier then
                    return
                end
                if cfg.WhitelistedModifiers and not table.find(cfg.WhitelistedModifiers, modifier) then
                    return
                end
                if cfg.BlacklistedModifiers and table.find(cfg.BlacklistedModifiers, modifier) then
                    return
                end
                table.insert(modifiers, modifier)
            end
            return value, code, mouse, modifiers
        end
        local initial, code, mouse, modifiers = parse(cfg.Value)
        initial = initial or "None"
        txt.Text = displayName(initial)
        local kb = {
            Name = initial,
            KeyCode = nil,
            UserInputType = nil,
            Callback = cfg.Callback,
            Mode = mode,
            Active = false,
        }
        kb.Value, kb.Text, kb.NoUI = initial, cfg.Text, cfg.NoUI
        kb.KeyCode, kb.UserInputType, kb.Modifiers = code, mouse, modifiers or {}
        local disabled, hovered = false, false
        row.Destroying:Connect(function()
            destroyed = true
            measureVersion = measureVersion + 1
            killTween(chip, "BackgroundColor3")
            killTween(txt, "TextColor3")
        end)
        local function renderChip(immediate)
            local listening = state.listening == kb and not disabled
            local color = not disabled and (listening or hovered) and theme.RowHover or theme.Chip
            local foreground = disabled and theme.TextMuted or theme.Text
            edge.Color = listening and theme.AccentHover or hovered and theme.TextFaint or theme.LineStrong
            edge.Transparency = disabled and 0.65 or 0
            if immediate or state.motion == false or state.animations and state.animations.KeyPicker == false then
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
            if state.listening == kb then
                state.listening = nil
            end
            renderChip(false)
        end
        local function cancelListen()
            if state.listening ~= kb then
                return
            end
            txt.Text = kb._prev or kb.Name
            stopListen()
        end
        local function commitBind(name, keyCode)
            if cfg.Modifiers and keyCode then
                local held = {}
                for _, modifier in ipairs({
                    Enum.KeyCode.LeftControl,
                    Enum.KeyCode.LeftAlt,
                    Enum.KeyCode.LeftShift,
                    Enum.KeyCode.RightControl,
                    Enum.KeyCode.RightAlt,
                    Enum.KeyCode.RightShift,
                }) do
                    if keyCode == modifier then
                        return
                    end
                    if ctx.UserInputService:IsKeyDown(modifier) then
                        table.insert(held, modifier.Name)
                    end
                end
                table.insert(held, name)
                name = table.concat(held, "+")
            end
            if kb:Set(name, true) == false then
                cancelListen()
            end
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
            txt.Text = cfg.Inline and "..." or "Press key"
            renderChip(false)
        end

        theme:Watch(chip, function()
            renderChip(true)
        end)
        chip.MouseEnter:Connect(function()
            hovered = true
            renderChip(false)
        end)
        chip.MouseLeave:Connect(function()
            hovered = false
            renderChip(false)
        end)
        row:GetPropertyChangedSignal("Visible"):Connect(function()
            if row.Visible then
                return
            end
            hovered = false
            cancelListen()
            renderChip(true)
        end)
        chip.InputBegan:Connect(function(input)
            if disabled then
                return
            end
            local it = input.UserInputType
            if it == Enum.UserInputType.MouseButton2 and cfg.Modes and state.listening ~= kb and ctx.owner then
                kb:SetMenuVisibility(true)
                return
            end
            if
                it == Enum.UserInputType.MouseButton1
                or it == Enum.UserInputType.MouseButton2
                or it == Enum.UserInputType.MouseButton3
            then
                if state.listening == kb then
                    commitBind(mouseNames[it] or "Mouse", nil, it)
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
            return Vector2.new(rnd(math.clamp(position.X, minX, maxX)), rnd(math.clamp(position.Y, minY, maxY)))
        end

        local function renderMobileButton()
            if not mobileButton then
                return
            end
            local active = (kb.Mode == "Toggle" or kb.Mode == "Hold") and kb.Active
            local highlighted = active or mobileFlashing
            local background = highlighted and theme.Selection or mobilePressed and theme.Overlay or theme.Surface
            tween(mobileButton, mobilePressed and 0.08 or 0.16, {
                BackgroundColor3 = background,
                TextColor3 = theme.Text,
            }, Enum.EasingStyle.Quint)
            if mobileScale then
                tween(mobileScale, mobilePressed and 0.08 or 0.18, {
                    Scale = mobilePressed and 0.93 or mobileFlashing and 1.08 or 1,
                }, Enum.EasingStyle.Quint)
            end
            if mobileOutline then
                tween(mobileOutline, 0.16, {
                    Color = highlighted and theme.TextMuted or theme.LineStrong,
                    Transparency = highlighted and 0.02 or 0.12,
                    Thickness = highlighted and 1.6 or 1,
                }, Enum.EasingStyle.Quint)
            end
        end

        local function flashMobileButton()
            if not mobileButton then
                return
            end
            mobileFeedbackVersion = mobileFeedbackVersion + 1
            local version = mobileFeedbackVersion
            mobilePressed = false
            mobileFlashing = true
            renderMobileButton()
            task.delay(0.23, function()
                if destroyed or version ~= mobileFeedbackVersion or not mobileButton then
                    return
                end
                mobileFlashing = false
                renderMobileButton()
            end)
        end

        local function removeMobileButton()
            if not mobileButton then
                return
            end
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
            if kb.Mode ~= "Hold" or not kb.Active then
                return
            end
            kb.Active = false
            renderMobileButton()
            if kb.Callback then
                kb.Callback(false, kb.Name, input, false)
            end
        end

        local function createMobileButton()
            if mobileButton then
                return
            end
            local viewport = state.mobileViewport()
            if not mobilePosition then
                state.mobileControlSerial = (state.mobileControlSerial or 0) + 1
                local index = state.mobileControlSerial - 1
                mobilePosition =
                    Vector2.new(viewport.X - 54 - (index % 3) * 64, viewport.Y * 0.68 + math.floor(index / 3) * 64)
            end
            mobilePosition = constrainMobilePosition(mobilePosition)
            local label = tostring(cfg.MobileLabel or cfg.Text or kb.Name or "Action")
            local circle = createInstance("TextButton", {
                Name = "MobileAction",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromOffset(mobilePosition.X, mobilePosition.Y),
                Size = UDim2.fromOffset(56, 56),
                BackgroundColor3 = theme:Slot("Surface"),
                BorderSizePixel = 0,
                AutoButtonColor = false,
                FontFace = fonts.Semibold,
                TextSize = 14,
                TextScaled = true,
                TextWrapped = false,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextColor3 = theme:Slot("Text"),
                Text = label,
                ZIndex = 60,
                Parent = state.mobileGui,
            })
            createInstance("UICorner", {
                CornerRadius = UDim.new(1, 0),
                Parent = circle,
            })
            createInstance("UIPadding", {
                PaddingLeft = UDim.new(0, 6),
                PaddingRight = UDim.new(0, 6),
                Parent = circle,
            })
            createInstance("UITextSizeConstraint", {
                MinTextSize = 10,
                MaxTextSize = 13,
                Parent = circle,
            })
            mobileOutline = createInstance("UIStroke", {
                Color = theme:Slot("LineStrong"),
                Thickness = 1,
                Transparency = 0.12,
                Parent = circle,
            })
            mobileScale = createInstance("UIScale", {
                Scale = 1,
                Parent = circle,
            })
            mobileButton = circle
            circle.InputBegan:Connect(function(input)
                if destroyed or disabled or not state.mobileControlsReady or not ctx.input.IsPointer(input) then
                    return
                end
                local origin = mobilePosition
                local start = input.Position
                local moved = false
                mobileDragMoved = false
                if
                    not ctx.input.Begin(circle, input, function(movement)
                        local delta = movement.Position - start
                        if not moved and delta.Magnitude < 9 then
                            return
                        end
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
                        if kb.Mode == "Hold" then
                            releaseHold(input)
                        end
                        renderMobileButton()
                    end)
                then
                    return
                end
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
                if
                    mobileDragMoved
                    or destroyed
                    or disabled
                    or not kb.Callback
                    or state.destroyed
                    or state.deviceMode ~= "mobile"
                then
                    return
                end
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
            if cfg.Inline then
                mobileToggle.Text = mobileRequested and "Off" or "On"
            else
                mobileToggle.Text = mobileRequested and "Remove" or "On screen"
            end
            mobileToggle.TextColor3 = mobileRequested and not disabled and theme.Text or theme.TextMuted
            mobileToggle.BackgroundColor3 = mobileRequested and not disabled and theme.RowHover or theme.Chip
            if not mobile or not mobileRequested or disabled or not state.mobileControlsReady then
                removeMobileButton()
            else
                createMobileButton()
            end
            fitChip()
        end

        mobileToggle.Activated:Connect(function()
            if disabled or state.deviceMode ~= "mobile" then
                return
            end
            mobileRequested = not mobileRequested
            syncMobileMode()
            kb._changed(kb.Name, kb.Mode)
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

        local function changed()
            kb._changed(kb.Name, kb.Mode)
            if cfg.ChangedCallback then
                cfg.ChangedCallback(kb.Name, kb.Mode)
            end
        end
        function kb:Set(name, fire)
            local value, nextCode, nextMouse, held = parse(name)
            if not value then
                return false
            end
            if state.listening == kb then
                cancelListen()
            end
            self.Name, self.Value, txt.Text = value, value, displayName(value)
            self.KeyCode, self.UserInputType, self.Modifiers = nextCode, nextMouse, held
            self.Active = false
            renderMobileButton()
            if fire then
                changed()
            end
            return true
        end
        function kb:SetMode(value, fire)
            if value ~= "Toggle" and value ~= "Hold" and value ~= "Always" then
                return false
            end
            if cfg.Modes and not table.find(cfg.Modes, value) then
                return false
            end
            self.Mode, self.Active = value, false
            mode = value
            renderMobileButton()
            if fire then
                changed()
            end
            return true
        end
        function kb:SetMenuVisibility(visible)
            if not visible then
                if self.Menu then
                    self.Menu:Close()
                end
                return
            end
            if not ctx.owner then
                return
            end
            if not self.Menu then
                local menu = ctx.owner:ContextMenu(nil, { Width = 144 })
                self.Menu = menu
                for _, name in ipairs(cfg.Modes or { "Always", "Toggle", "Hold" }) do
                    menu:Button(name, function()
                        self:SetMode(name, true)
                        menu:Close()
                    end)
                end
                row.Destroying:Once(function()
                    menu:Destroy()
                end)
            end
            self.Menu:Open()
        end
        function kb:GetState()
            return not self.Disabled and (self.Mode == "Always" or self.Active)
        end
        function kb:GetConfigValue()
            return { Key = self.Name, Mode = self.Mode, MobileButton = mobileRequested }
        end
        function kb:SetConfigValue(data, fire)
            if type(data) == "table" then
                if not parse(data.Key) then
                    return
                end
                self:SetMode(data.Mode)
                if type(data.MobileButton) == "boolean" then
                    self:SetMobileButton(data.MobileButton)
                end
                data = data.Key
            end
            self:Set(data, fire)
        end
        local function setEnabled(v)
            disabled = not v
            setRowDim(row, face, disabled)
            if disabled then
                if state.listening == kb then
                    cancelListen()
                end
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
        finishElement("Keybind", kb, cfg, row, { chip, mobileToggle }, nil, setEnabled)
        function kb:SetValue(data, fire)
            if type(data) ~= "table" then
                return self:Set(data, fire ~= false)
            end
            local names = {}
            for _, modifier in ipairs(data[3] or data.Modifiers or {}) do
                table.insert(names, typeof(modifier) == "EnumItem" and modifier.Name or modifier)
            end
            local key = data[1] or data.Key or "None"
            table.insert(names, typeof(key) == "EnumItem" and key.Name or key)
            local name = table.concat(names, "+")
            if not parse(name) then
                return false
            end
            local nextMode = data[2] or data.Mode
            if nextMode and not self:SetMode(nextMode) then
                return false
            end
            return self:Set(name, fire ~= false)
        end
        function kb:SetText(value)
            self.Text = tostring(value or "")
            if not cfg.Inline then
                lbl.Text = self.Text
            end
            registerSearch(row, self.Text, section)
            if state.refreshKeys then
                state.refreshKeys()
            end
        end
        return kb
    end

    return addKeybind
end
