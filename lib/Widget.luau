return function(
    reborn,
    core,
    themeModule,
    icons,
    notifications,
    components,
    attachConfig,
    createPopovers,
    createLifecycle,
    createInput,
    createComponentContext,
    bindKeybinds,
    createTooltip
)
    local createInstance = core.New
    local corner = core.corner
    local tween = core.tween
    local killTween = core.killTween
    local completed = core.completed
    local fonts = themeModule.Fonts
    local geometry = themeModule.Geometry
    local headerHeight = geometry.WidgetHeader
    local contentInset = geometry.WidgetInset
    local buttonWidth = geometry.WidgetBtnW

    local function viewportSize()
        local camera = workspace.CurrentCamera
        return camera and camera.ViewportSize or Vector2.new(1920, 1080)
    end

    local function number(value, default)
        local n = tonumber(value)
        if n and n == n and math.abs(n) < math.huge then
            return n
        end
        return default
    end

    function reborn:CreateWidget(config)
        config = table.clone(config or {})
        local theme = themeModule.Create(config.Theme)
        local parent = core.resolveParent(config)
        local gui = createInstance("ScreenGui", {
            Name = "RebornWidget",
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            DisplayOrder = core.nextOrder(),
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
        local router = createInput(core.UserInputService, connect)
        local maxWidth = math.clamp(number(config.MaxWidth, geometry.WidgetMaxW), 180, geometry.WidgetMaxW)
        local minWidth = math.clamp(number(config.MinWidth, 180), 120, maxWidth)
        local width = math.clamp(number(config.Width, 290), minWidth, maxWidth)
        local maxHeight =
            math.clamp(number(config.MaxHeight, geometry.WidgetMaxH), headerHeight + 24, geometry.WidgetMaxH)
        local fixedHeight = config.Height ~= "Auto" and tonumber(config.Height) or nil
        if fixedHeight then
            fixedHeight = math.max(headerHeight, number(fixedHeight, maxHeight))
        end
        local offset = #reborn._widgets * 24
        local position = typeof(config.Position) == "Vector2" and config.Position
            or Vector2.new(24 + offset, 70 + offset)

        local panel = createInstance("Frame", {
            Position = UDim2.fromOffset(position.X, position.Y),
            Size = UDim2.fromOffset(width, headerHeight + contentInset * 2),
            BackgroundColor3 = theme:Slot("Surface"),
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Active = true,
            Parent = gui,
        })
        corner(panel, geometry.WindowRadius)
        local panelFade = core.fade(panel)
        local backgroundHost = createInstance("CanvasGroup", {
            Name = "BackgroundHost",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = panel,
        })
        corner(backgroundHost, geometry.WindowRadius)
        local header = createInstance("Frame", {
            Size = UDim2.new(1, 0, 0, headerHeight),
            BackgroundTransparency = 1,
            Parent = panel,
        })
        local separator = createInstance("Frame", {
            Position = UDim2.new(0, 0, 1, -1),
            Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = theme:Slot("Line"),
            BorderSizePixel = 0,
            Parent = header,
        })
        local title = createInstance("TextLabel", {
            Position = UDim2.fromOffset(geometry.RowPad, 0),
            Size = UDim2.new(1, -buttonWidth * 2 - geometry.RowPad * 2, 1, 0),
            BackgroundTransparency = 1,
            Text = tostring(config.Title or "Widget"),
            FontFace = fonts.Semibold,
            TextSize = 14,
            TextColor3 = theme:Slot("Text"),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = header,
        })
        local titleIcon = components.TitleIcon(core, icons, components, state, theme, config)
        if titleIcon then
            titleIcon:Attach(title, headerHeight)
        end
        local dragZone = createInstance("TextButton", {
            Size = UDim2.new(1, -buttonWidth * 2, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            Parent = header,
        })
        local function headerButton(offsetX, name, isClose)
            local button = createInstance("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, offsetX, 0, 0),
                Size = UDim2.fromOffset(buttonWidth, headerHeight),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Text = "",
                AutoButtonColor = false,
                Parent = header,
            })
            local extension = isClose and geometry.WindowRadius * 2 or 0
            local highlight = createInstance("Frame", {
                Position = UDim2.fromOffset(-extension, 0),
                Size = UDim2.new(1, extension, 1, extension),
                BackgroundColor3 = isClose and theme.Error or theme.RowHover,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = button,
            })
            if isClose then
                corner(highlight, geometry.WindowRadius)
            end
            local glyph = icons.Create(button, name, 16, theme.TextFaint)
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
            button.MouseEnter:Connect(function()
                hover(true)
            end)
            button.MouseLeave:Connect(function()
                hover(false)
            end)
            return button, glyph, highlight
        end
        local collapseButton, chevron = headerButton(-buttonWidth, "chevron-up", false)
        local closeButton, _, closeHighlight = headerButton(0, "x", true)
        local body = createInstance("ScrollingFrame", {
            Position = UDim2.fromOffset(0, headerHeight),
            Size = UDim2.new(1, -4, 1, -headerHeight - 6),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 0,
            ScrollingEnabled = false,
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ClipsDescendants = true,
            Parent = panel,
        })
        local rows = createInstance("Frame", {
            Position = UDim2.fromOffset(contentInset, contentInset),
            Size = UDim2.new(1, 4 - contentInset * 2, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = body,
        })
        local layout = core.list(rows, geometry.RowGap)
        local grip = createInstance("TextButton", {
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -2, 1, -2),
            Size = UDim2.fromOffset(geometry.WidgetGrip, geometry.WidgetGrip),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            Visible = true,
            ZIndex = 10,
            Parent = panel,
        })
        local gripIcon = icons.Create(grip, "move-diagonal-2", 13, theme.TextFaint)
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

        local popovers = createPopovers(core, themeModule, state, gui, panel, connect, viewportSize)
        local lifecycle = createLifecycle(state, popovers, router)
        local context = createComponentContext(
            core,
            themeModule,
            icons,
            components,
            state,
            theme,
            router,
            lifecycle,
            popovers,
            backgroundHost
        )
        if config.Background ~= nil then
            context.background:Configure(config.Background)
        end
        local section = { Frame = rows, Rows = rows }
        table.insert(state.sections, section)
        bindKeybinds(core, state, router, popovers)
        local hideTip, tipHover, disposeTooltip = createTooltip(core, themeModule, theme, state, gui, viewportSize)
        lifecycle.SetTooltips(hideTip, tipHover)

        local bottomInset = geometry.WidgetGrip + 2
        local targetHeight = headerHeight + contentInset * 2
        local targetWidth = width
        local generation = 0
        local layoutGeneration = 0
        local resizing = false
        local function refreshScroll()
            local overflow = not state.min and body.Visible and body.CanvasSize.Y.Offset > body.AbsoluteSize.Y + 1
            body.ScrollBarThickness = overflow and not resizing and 4 or 0
            body.ScrollingEnabled = overflow and not resizing
            if not overflow and not resizing and not state.min then
                body.CanvasPosition = Vector2.zero
            end
        end
        local function contentHeight()
            return layout.AbsoluteContentSize.Y + contentInset + bottomInset
        end
        local function constrainPosition()
            local viewport = viewportSize()
            local minimum = state.min and headerHeight
                or headerHeight + math.min(contentHeight(), geometry.RowH + contentInset + bottomInset)
            local x = math.clamp(panel.Position.X.Offset, 0, math.max(0, viewport.X - width))
            local y = math.clamp(panel.Position.Y.Offset, 0, math.max(0, viewport.Y - minimum))
            local position = UDim2.fromOffset(x, y)
            if panel.Position ~= position then
                killTween(panel, "Position")
                panel.Position = position
            end
        end

        local function updateLayout(animate)
            if state.destroyed then
                return
            end
            local viewport = viewportSize()
            local limit = math.max(1, math.min(maxWidth, viewport.X - contentInset * 2))
            width = math.clamp(width, math.min(minWidth, limit), limit)
            constrainPosition()
            local content = contentHeight()
            body.CanvasSize = UDim2.fromOffset(0, math.max(0, content - 6))
            local available = math.max(headerHeight, math.min(maxHeight, viewport.Y - panel.Position.Y.Offset))
            local height = state.min and headerHeight or math.min(fixedHeight or headerHeight + content, available)
            local size = UDim2.fromOffset(width, height)
            if targetHeight == height and targetWidth == width and (animate or panel.Size == size) then
                if state.min and panel.Size.Y.Offset == headerHeight then
                    body.Visible = false
                end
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
                    if state.destroyed or currentLayout ~= layoutGeneration then
                        return
                    end
                    if generation == current and state.min then
                        body.Visible = false
                    end
                    resizing = false
                    task.defer(function()
                        if not state.destroyed and currentLayout == layoutGeneration then
                            refreshScroll()
                        end
                    end)
                end)
            else
                killTween(panel, "Size")
                panel.Size = size
                if state.min then
                    body.Visible = false
                end
                resizing = false
                refreshScroll()
            end
        end
        local function foreground()
            if not state.destroyed then
                gui.DisplayOrder = core.nextOrder()
            end
        end
        panel.InputBegan:Connect(function(input)
            if router.IsPointer(input) then
                foreground()
            end
        end)
        dragZone.InputBegan:Connect(function(input)
            if state.destroyed or not router.IsPointer(input) then
                return
            end
            local start = input.Position
            killTween(panel, "Position")
            local origin = panel.Position
            if
                router.Begin(panel, input, function(movement)
                    local delta = movement.Position - start
                    panel.Position = UDim2.fromOffset(origin.X.Offset + delta.X, origin.Y.Offset + delta.Y)
                    constrainPosition()
                    updateLayout(false)
                end)
            then
                foreground()
                hideTip()
                popovers.CloseAll()
            end
        end)
        grip.InputBegan:Connect(function(input)
            if state.destroyed or state.min or not router.IsPointer(input) then
                return
            end
            local start = input.Position.X
            local initial = width
            if
                router.Begin(grip, input, function(movement)
                    width = initial + movement.Position.X - start
                    updateLayout(false)
                    constrainPosition()
                end)
            then
                foreground()
                popovers.CloseAll()
            end
        end)
        connect(layout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
            if not state.min then
                updateLayout(true)
            end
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
        local widget = {
            Title = title.Text,
            Gui = gui,
            Theme = theme,
        }

        local function collapse(value)
            if state.destroyed or state.min == value then
                return
            end
            state.min = value
            generation = generation + 1
            router.Cancel()
            hideTip()
            popovers.CloseAll()
            if state.listening then
                state.listening._cancel()
            end
            if not value then
                body.Visible = true
            end
            body.Interactable = not value
            separator.Visible = not value
            closeHighlight.Size = UDim2.new(1, geometry.WindowRadius * 2, 1, value and 0 or geometry.WindowRadius * 2)
            grip.Visible = not value
            if chevron then
                tween(chevron, 0.20, { Rotation = value and 180 or 0 }, Enum.EasingStyle.Quart)
            end
            updateLayout(true)
        end

        local function stop(external)
            if state.destroyed then
                return
            end
            state.destroyed = true
            state.closed = true
            generation = generation + 1
            router.Destroy()
            disposeTooltip()
            if not external then
                if state.listening then
                    state.listening._cancel()
                end
                popovers.CloseAll()
            end
            for _, connection in ipairs(connections) do
                connection:Disconnect()
            end
            table.clear(connections)
            lifecycle.DestroyAll()
            if toastLayer then
                toastLayer.Layer:Destroy()
                toastLayer = nil
            end
            table.clear(state.keybinds)
            table.clear(state.openPops)
            table.clear(state.sections)
            for index = #cleanups, 1, -1 do
                core.runCleanup(cleanups[index])
            end
            table.clear(cleanups)
            if type(config.OnClose) == "function" then
                core.runCleanup(config.OnClose, widget)
            end
        end

        local finalized = false
        local function finalize(external)
            if state.flushConfig then
                state.flushConfig()
            end
            if finalized then
                return
            end
            finalized = true
            stop(external)
            local index = table.find(reborn._widgets, widget)
            if index then
                table.remove(reborn._widgets, index)
            end
            if not external then
                gui:Destroy()
            end
        end

        function widget:AddCleanup(callback)
            if type(callback) ~= "function" then
                return
            end
            if state.destroyed then
                core.runCleanup(callback)
            else
                table.insert(cleanups, callback)
            end
        end

        function widget:Close()
            if state.destroyed then
                return
            end
            panel.Interactable = false
            stop()
            if finalized or not gui.Parent then
                return
            end
            killTween(panel, "Size")
            panelFade.Play(1, 0.16, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, function()
                finalize(false)
            end)
        end

        function widget:Destroy()
            finalize(false)
        end

        function widget:SetCollapsed(value)
            collapse(value == true)
        end

        function widget:Minimize()
            collapse(true)
        end

        function widget:ToggleCollapsed()
            collapse(not state.min)
        end

        function widget:SetVisible(value)
            if state.destroyed then
                return
            end
            if not value then
                router.Cancel()
                hideTip()
                popovers.CloseAll()
                if state.listening then
                    state.listening._cancel()
                end
            end
            gui.Enabled = value == true
        end

        function widget:Notify(a, b)
            if state.destroyed or not reborn.NotificationsEnabled then
                return
            end
            if not toastLayer then
                toastLayer = notifications.Build(gui, theme)
            end
            return toastLayer.Notify(notifications.Normalize(a, b))
        end

        function widget:SetTitle(value)
            if state.destroyed then
                return
            end
            widget.Title = tostring(value or "")
            title.Text = widget.Title
        end

        function widget:SetPosition(value)
            if state.destroyed or typeof(value) ~= "Vector2" then
                return
            end
            panel.Position = UDim2.fromOffset(value.X, value.Y)
            constrainPosition()
            popovers.CloseAll()
            updateLayout(false)
        end

        function widget:SetWidth(value)
            if state.destroyed then
                return
            end
            width = number(value, width)
            popovers.CloseAll()
            updateLayout(true)
            constrainPosition()
        end

        function widget:SetHeight(value)
            if state.destroyed then
                return
            end
            assert(
                value == nil or value == "Auto" or type(value) == "number" and value > 0 and value < math.huge,
                "Widget height must be a positive number or Auto"
            )
            fixedHeight = value ~= "Auto" and value or nil
            if fixedHeight then
                fixedHeight = math.max(headerHeight, fixedHeight)
            end
            popovers.CloseAll()
            updateLayout(true)
            constrainPosition()
        end

        function widget:SetTheme(value)
            return theme:Set(value)
        end

        function widget:SetBackground(options)
            context.background:Configure(options)
            return context.background
        end

        context.install(section, widget)

        local profile = table.clone(config)
        profile.Title = "Widget-" .. tostring(config.Id or widget.Title)
        profile.Id = nil
        attachConfig(reborn, core, widget, state, profile, context, components)
        collapseButton.Activated:Connect(function()
            collapse(not state.min)
        end)
        closeButton.Activated:Connect(function()
            widget:Close()
        end)
        gui.Destroying:Connect(function()
            finalize(true)
        end)
        table.insert(reborn._widgets, widget)
        updateLayout(false)
        constrainPosition()
        panelFade.Set(1)
        panelFade.Play(0, 0.20, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
        return widget
    end
end
