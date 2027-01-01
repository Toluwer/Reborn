return function(Reborn, Core, Theme, Icons, Notifications, Components, attachConfig, createPopovers, createLifecycle, createInput, createComponentContext, bindKeybinds, createTooltip)
    local New = Core.New
    local corner = Core.corner
    local tween = Core.tween
    local killTween = Core.killTween
    local completed = Core.completed
    local F = Theme.Fonts
    local GEO = Theme.Geometry
    local HEADER = GEO.WidgetHeader
    local INSET = GEO.WidgetInset
    local BUTTON = GEO.WidgetBtnW

    local function viewportSize()
        local camera = workspace.CurrentCamera
        return camera and camera.ViewportSize or Vector2.new(1920, 1080)
    end

    local function number(value, default)
        local n = tonumber(value)
        if n and n == n and math.abs(n) < math.huge then return n end
        return default
    end

    function Reborn:CreateWidget(config)
        config = table.clone(config or {})
        local theme = Theme.Create(config.Theme)
        local parent = Core.resolveParent(config)
        local gui = New("ScreenGui", {
            Name = "RebornWidget",
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            DisplayOrder = Core.nextOrder(),
            Parent = parent,
        })

        local connections = {}
        local cleanups = {}
        local function connect(signal, callback)
            local connection = signal:Connect(callback)
            table.insert(connections, connection)
            return connection
        end
        local state = {
            closed = false,
            min = false,
            destroyed = false,
            openPops = {},
            keybinds = {},
            searchRows = {},
            sections = {},
            elements = {},
            tabs = {},
        }
        local router = createInput(Core.UserInputService, connect)
        local maxWidth = math.clamp(number(config.MaxWidth, GEO.WidgetMaxW),
            180, GEO.WidgetMaxW)
        local minWidth = math.clamp(number(config.MinWidth, 180), 120, maxWidth)
        local width = math.clamp(number(config.Width, 290), minWidth, maxWidth)
        local maxHeight = math.clamp(number(config.MaxHeight, GEO.WidgetMaxH),
            HEADER + 24, GEO.WidgetMaxH)
        local fixedHeight = config.Height ~= "Auto" and tonumber(config.Height) or nil
        if fixedHeight then fixedHeight = math.max(HEADER, number(fixedHeight, maxHeight)) end
        local offset = #Reborn._widgets * 24
        local position = typeof(config.Position) == "Vector2" and config.Position or Vector2.new(24 + offset, 70 + offset)

        local panel = New("Frame", {
            Position = UDim2.fromOffset(position.X, position.Y),
            Size = UDim2.fromOffset(width, HEADER + INSET * 2),
            BackgroundColor3 = theme:Slot("Surface"),
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Active = true,
            Parent = gui,
        })
        corner(panel, GEO.WindowRadius)
        local panelFade = Core.fade(panel)
        local backgroundHost = New("CanvasGroup", {
            Name = "BackgroundHost",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = panel,
        })
        corner(backgroundHost, GEO.WindowRadius)
        local header = New("Frame", {
            Size = UDim2.new(1, 0, 0, HEADER),
            BackgroundTransparency = 1,
            Parent = panel,
        })
        local separator = New("Frame", {
            Position = UDim2.new(0, 0, 1, -1),
            Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = theme:Slot("Line"),
            BorderSizePixel = 0,
            Parent = header,
        })
        local title = New("TextLabel", {
            Position = UDim2.fromOffset(GEO.RowPad, 0),
            Size = UDim2.new(1, -BUTTON * 2 - GEO.RowPad * 2, 1, 0),
            BackgroundTransparency = 1,
            Text = tostring(config.Title or "Widget"),
            FontFace = F.Semibold,
            TextSize = 14,
            TextColor3 = theme:Slot("Text"),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = header,
        })
        local titleIcon = Components.TitleIcon(Core, Icons, Components, state, theme, config)
        if titleIcon then titleIcon:Attach(title, HEADER) end
        local dragZone = New("TextButton", {
            Size = UDim2.new(1, -BUTTON * 2, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            Parent = header,
        })
        local function headerButton(offsetX, name, isClose)
            local button = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, offsetX, 0, 0),
                Size = UDim2.fromOffset(BUTTON, HEADER),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Text = "",
                AutoButtonColor = false,
                Parent = header,
            })
            local extension = isClose and GEO.WindowRadius * 2 or 0
            local highlight = New("Frame", {
                Position = UDim2.fromOffset(-extension, 0),
                Size = UDim2.new(1, extension, 1, extension),
                BackgroundColor3 = isClose and theme.Error or theme.RowHover,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = button,
            })
            if isClose then corner(highlight, GEO.WindowRadius) end
            local glyph = Icons.Create(button, name, 16, theme.TextFaint)
            if glyph then
                glyph.AnchorPoint = Vector2.new(0.5, 0.5)
                glyph.Position = UDim2.fromScale(0.5, 0.5)
                glyph.ZIndex = 2
            end
            local function hover(value)
                tween(highlight, 0.12, { BackgroundTransparency = value and 0 or 1 })
                if glyph then
                    local color = value and (isClose and Color3.new(1, 1, 1) or theme.Text) or theme.TextFaint
                    tween(glyph, 0.12, { ImageColor3 = color })
                end
            end
            button.MouseEnter:Connect(function() hover(true) end)
            button.MouseLeave:Connect(function() hover(false) end)
            return button, glyph, highlight
        end
        local collapseButton, chevron = headerButton(-BUTTON, "chevron-up", false)
        local closeButton, _, closeHighlight = headerButton(0, "x", true)
        local body = New("ScrollingFrame", {
            Position = UDim2.fromOffset(0, HEADER),
            Size = UDim2.new(1, -4, 1, -HEADER - 6),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 0,
            ScrollingEnabled = false,
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ClipsDescendants = true,
            Parent = panel,
        })
        local rows = New("Frame", {
            Position = UDim2.fromOffset(INSET, INSET),
            Size = UDim2.new(1, 4 - INSET * 2, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = body,
        })
        local layout = Core.list(rows, GEO.RowGap)
        local grip = New("TextButton", {
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -2, 1, -2),
            Size = UDim2.fromOffset(GEO.WidgetGrip, GEO.WidgetGrip),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            Visible = true,
            ZIndex = 10,
            Parent = panel,
        })
        local gripIcon = Icons.Create(grip, "move-diagonal-2", 13, theme.TextFaint)
        if gripIcon then
            gripIcon.Position = UDim2.new(0.5, -6.5, 0.5, -6.5)
            gripIcon.ZIndex = 11
            grip.MouseEnter:Connect(function()
                tween(gripIcon, 0.12, { ImageColor3 = theme.Text })
            end)
            grip.MouseLeave:Connect(function()
                tween(gripIcon, 0.12, { ImageColor3 = theme.TextFaint })
            end)
        end

        local popovers = createPopovers(Core, Theme, state, gui, panel, connect, viewportSize)
        local lifecycle = createLifecycle(state, popovers, router)
        local context = createComponentContext(Core, Theme, Icons, Components, state, theme, router, lifecycle, popovers, backgroundHost)
        if config.Background ~= nil then context.background:Configure(config.Background) end
        local section = { Frame = rows, Rows = rows }
        table.insert(state.sections, section)
        bindKeybinds(Core, state, router, popovers)
        local hideTip, tipHover, disposeTooltip = createTooltip(Core, Theme, theme, state, gui, viewportSize)
        lifecycle.SetTooltips(hideTip, tipHover)

        local bottomInset = GEO.WidgetGrip + 2
        local targetHeight = HEADER + INSET * 2
        local targetWidth = width
        local generation = 0
        local layoutGeneration = 0
        local resizing = false
        local function refreshScroll()
            local overflow = not state.min and body.Visible and body.CanvasSize.Y.Offset > body.AbsoluteSize.Y + 1
            body.ScrollBarThickness = overflow and not resizing and 4 or 0
            body.ScrollingEnabled = overflow and not resizing
            if not overflow and not resizing and not state.min then body.CanvasPosition = Vector2.zero end
        end
        local function contentHeight()
            return layout.AbsoluteContentSize.Y + INSET + bottomInset
        end
        local function constrainPosition()
            local viewport = viewportSize()
            local minimum = state.min and HEADER or HEADER + math.min(contentHeight(), GEO.RowH + INSET + bottomInset)
            local x = math.clamp(panel.Position.X.Offset, 0, math.max(0, viewport.X - width))
            local y = math.clamp(panel.Position.Y.Offset, 0, math.max(0, viewport.Y - minimum))
            local position = UDim2.fromOffset(x, y)
            if panel.Position ~= position then
                killTween(panel, "Position")
                panel.Position = position
            end
        end

        local function updateLayout(animate)
            if state.destroyed then return end
            local viewport = viewportSize()
            local limit = math.max(1, math.min(maxWidth, viewport.X - INSET * 2))
            width = math.clamp(width, math.min(minWidth, limit), limit)
            constrainPosition()
            local content = contentHeight()
            body.CanvasSize = UDim2.fromOffset(0, math.max(0, content - 6))
            local available = math.max(HEADER, math.min(maxHeight, viewport.Y - panel.Position.Y.Offset))
            local height = state.min and HEADER or math.min(fixedHeight or HEADER + content, available)
            local size = UDim2.fromOffset(width, height)
            if targetHeight == height and targetWidth == width and (animate or panel.Size == size) then
                if state.min and panel.Size.Y.Offset == HEADER then body.Visible = false end
                refreshScroll()
                return
            end
            targetHeight, targetWidth = height, width
            layoutGeneration += 1
            local currentLayout = layoutGeneration
            resizing = animate == true
            refreshScroll()
            if animate then
                local transition = tween(panel, 0.20, { Size = size }, Enum.EasingStyle.Quart)
                local current = generation
                completed(transition, function()
                    if state.destroyed or currentLayout ~= layoutGeneration then return end
                    if generation == current and state.min then body.Visible = false end
                    resizing = false
                    task.defer(function()
                        if not state.destroyed and currentLayout == layoutGeneration then refreshScroll() end
                    end)
                end)
            else
                killTween(panel, "Size")
                panel.Size = size
                if state.min then body.Visible = false end
                resizing = false
                refreshScroll()
            end
        end
        local function foreground()
            if not state.destroyed then gui.DisplayOrder = Core.nextOrder() end
        end
        panel.InputBegan:Connect(function(input)
            if router.IsPointer(input) then foreground() end
        end)
        dragZone.InputBegan:Connect(function(input)
            if state.destroyed or not router.IsPointer(input) then return end
            local start = input.Position
            killTween(panel, "Position")
            local origin = panel.Position
            if router.Begin(panel, input, function(movement)
                local delta = movement.Position - start
                panel.Position = UDim2.fromOffset(origin.X.Offset + delta.X, origin.Y.Offset + delta.Y)
                constrainPosition()
                updateLayout(false)
            end) then
                foreground()
                hideTip()
                popovers.CloseAll()
            end
        end)
        grip.InputBegan:Connect(function(input)
            if state.destroyed or state.min or not router.IsPointer(input) then return end
            local start = input.Position.X
            local initial = width
            if router.Begin(grip, input, function(movement)
                width = initial + movement.Position.X - start
                updateLayout(false)
                constrainPosition()
            end) then
                foreground()
                popovers.CloseAll()
            end
        end)
        connect(layout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
            if not state.min then updateLayout(true) end
        end)
        connect(body:GetPropertyChangedSignal("CanvasPosition"), function()
            hideTip()
            popovers.CloseAll()
        end)
        local camera = workspace.CurrentCamera
        if camera then
            connect(camera:GetPropertyChangedSignal("ViewportSize"), function()
                updateLayout(false)
                constrainPosition()
            end)
        end

        local toastLayer
        local Widget = {
            Title = title.Text,
            Gui = gui,
            Theme = theme,
        }

        local function collapse(value)
            if state.destroyed or state.min == value then return end
            state.min = value
            generation = generation + 1
            router.Cancel()
            hideTip()
            popovers.CloseAll()
            if state.listening then state.listening._cancel() end
            if not value then body.Visible = true end
            body.Interactable = not value
            separator.Visible = not value
            closeHighlight.Size = UDim2.new(1, GEO.WindowRadius * 2, 1, value and 0 or GEO.WindowRadius * 2)
            grip.Visible = not value
            if chevron then
                tween(chevron, 0.20, { Rotation = value and 180 or 0 }, Enum.EasingStyle.Quart)
            end
            updateLayout(true)
        end

        local function stop(external)
            if state.destroyed then return end
            state.destroyed = true
            state.closed = true
            generation = generation + 1
            router.Destroy()
            disposeTooltip()
            if not external then
                if state.listening then state.listening._cancel() end
                popovers.CloseAll()
            end
            for _, connection in ipairs(connections) do connection:Disconnect() end
            table.clear(connections)
            lifecycle.DestroyAll()
            if toastLayer then
                toastLayer.Layer:Destroy()
                toastLayer = nil
            end
            table.clear(state.keybinds)
            table.clear(state.openPops)
            table.clear(state.sections)
            for index = #cleanups, 1, -1 do pcall(cleanups[index]) end
            table.clear(cleanups)
            if type(config.OnClose) == "function" then pcall(config.OnClose, Widget) end
        end

        local finalized = false
        local function finalize(external)
            if state.flushConfig then state.flushConfig() end
            if finalized then return end
            finalized = true
            stop(external)
            local index = table.find(Reborn._widgets, Widget)
            if index then table.remove(Reborn._widgets, index) end
            if not external then gui:Destroy() end
        end

        function Widget:AddCleanup(callback)
            if type(callback) ~= "function" then return end
            if state.destroyed then pcall(callback) else table.insert(cleanups, callback) end
        end

        function Widget:Close()
            if state.destroyed then return end
            panel.Interactable = false
            stop()
            if finalized or not gui.Parent then return end
            killTween(panel, "Size")
            panelFade.Play(1, 0.16, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, function()
                finalize(false)
            end)
        end

        function Widget:Destroy()
            finalize(false)
        end

        function Widget:SetCollapsed(value)
            collapse(value == true)
        end

        function Widget:Minimize()
            collapse(true)
        end

        function Widget:ToggleCollapsed()
            collapse(not state.min)
        end

        function Widget:SetVisible(value)
            if state.destroyed then return end
            if not value then
                router.Cancel()
                hideTip()
                popovers.CloseAll()
                if state.listening then state.listening._cancel() end
            end
            gui.Enabled = value == true
        end

        function Widget:Notify(a, b)
            if state.destroyed or not Reborn.NotificationsEnabled then return end
            if not toastLayer then toastLayer = Notifications.Build(gui, theme) end
            return toastLayer.Notify(Notifications.Normalize(a, b))
        end

        function Widget:SetTitle(value)
            if state.destroyed then return end
            Widget.Title = tostring(value or "")
            title.Text = Widget.Title
        end

        function Widget:SetPosition(value)
            if state.destroyed or typeof(value) ~= "Vector2" then return end
            panel.Position = UDim2.fromOffset(value.X, value.Y)
            constrainPosition()
            popovers.CloseAll()
            updateLayout(false)
        end

        function Widget:SetWidth(value)
            if state.destroyed then return end
            width = number(value, width)
            popovers.CloseAll()
            updateLayout(true)
            constrainPosition()
        end

        function Widget:SetHeight(value)
            if state.destroyed then return end
            assert(value == nil or value == "Auto" or type(value) == "number" and value > 0 and value < math.huge,
                "Widget height must be a positive number or Auto")
            fixedHeight = value ~= "Auto" and value or nil
            if fixedHeight then fixedHeight = math.max(HEADER, fixedHeight) end
            popovers.CloseAll()
            updateLayout(true)
            constrainPosition()
        end

        function Widget:SetTheme(value) return theme:Set(value) end

        function Widget:SetBackground(options)
            context.background:Configure(options)
            return context.background
        end

        context.install(section, Widget)

        local profile = table.clone(config)
        profile.Title = "Widget-" .. tostring(config.Id or Widget.Title)
        profile.Id = nil
        attachConfig(Reborn, Core, Widget, state, profile, context, Components)
        collapseButton.Activated:Connect(function() collapse(not state.min) end)
        closeButton.Activated:Connect(function() Widget:Close() end)
        gui.Destroying:Connect(function() finalize(true) end)
        table.insert(Reborn._widgets, Widget)
        updateLayout(false)
        constrainPosition()
        panelFade.Set(1)
        panelFade.Play(0, 0.20, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
        return Widget
    end
end
