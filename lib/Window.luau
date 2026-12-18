return function(Reborn, Core, Theme, Icons, Notifications, Components, attachConfig, createNavigation, createPopovers, createLifecycle, createInput, createComponentContext, bindKeybinds, createTooltip, createPillLayout)
    local DEFAULT_THEME = Theme.Default
    local F = Theme.Fonts
    local GEO = Theme.Geometry
    local icon = Icons.Create
    local buildToastLayer = Notifications.Build
    local normNotify = Notifications.Normalize
    local TweenService = Core.TweenService
    local UserInputService = Core.UserInputService
    local rnd = Core.rnd
    local clamp = Core.clamp
    local toWidth = Core.toWidth
    local New = Core.New
    local corner = Core.corner
    local padding = Core.padding
    local list = Core.list
    local tween = Core.tween
    local killTween = Core.killTween
    local completed = Core.completed
    local measureText = Core.measureText
    local colorToHex = Core.colorToHex
    local hexToColor = Core.hexToColor
    local keyDisplayName = Core.keyDisplayName
    local fmtNum = Core.fmtNum
    local MOUSE_NAMES = Core.MOUSE_NAMES
    local resolveParent = Core.resolveParent
    local randomName = Core.randomName
    local nextOrder = Core.nextOrder
    local protectGui = Core.protectGui
    local normCfg = Core.normCfg

    function Reborn:CreateWindow(config)
        config = table.clone(config or {})

        local theme = table.clone(DEFAULT_THEME)
        if config.Theme then
            for key, value in pairs(config.Theme) do
                theme[key] = value
            end
        end

        local parent, viaHidden = resolveParent(config)

        local gui = New("ScreenGui", {
            Name = randomName(),
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            DisplayOrder = nextOrder(),
        })
        gui:SetAttribute("RebornPillOrder", 0)
        gui:SetAttribute("RebornPillWidth", 0)
        if not viaHidden then protectGui(gui) end
        gui.Parent = parent

        local conns = {}

        local function connect(signal, callback)
            local connection = signal:Connect(callback)
            table.insert(conns, connection)
            return connection
        end

        local inputRouter = createInput(UserInputService, connect)

        local camera = workspace.CurrentCamera or workspace:FindFirstChildOfClass("Camera")
        local autoScale = config.AutoScale == true
        local autoFitEnabled = config.AutoFit == true
        local queueAutoFit = function() end
        local displayScale = 1
        local function physicalViewportSize()
            if autoScale and gui.AbsoluteSize.X > 0 and gui.AbsoluteSize.Y > 0 then
                return gui.AbsoluteSize
            end
            local c = workspace.CurrentCamera or camera
            if c and c.ViewportSize.X > 0 and c.ViewportSize.Y > 0 then return c.ViewportSize end
            return Vector2.new(1920, 1080)
        end

        local function viewportSize()
            return physicalViewportSize() / displayScale
        end

        local function fitScale(viewport, width, height)
            local preferred = math.clamp(math.min(viewport.X / 1280, viewport.Y / 720), 0.8, 1.5)
            return math.min(preferred, viewport.X * 0.96 / math.max(1, width), viewport.Y * 0.88 / math.max(1, height))
        end

        local lastViewport = physicalViewportSize()
        local root = gui
        local scaler
        if autoScale then
            local width = config.Size and config.Size.X or GEO.WindowMaxW
            local height = config.Size and config.Size.Y or GEO.WindowMaxH
            displayScale = fitScale(lastViewport, width, height)
            root = New("Frame", {
                Name = "DisplayRoot",
                Size = UDim2.fromScale(1 / displayScale, 1 / displayScale),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = gui,
            })
            scaler = New("UIScale", { Scale = displayScale, Parent = root })
        end

        local function computeSize()
            local v = viewportSize()
            local w = config.Size and config.Size.X or GEO.WindowMaxW
            local h = config.Size and config.Size.Y or GEO.WindowMaxH
            w = math.floor(math.min(w, v.X * 0.96) / 2) * 2
            h = math.floor(math.min(h, v.Y * 0.88) / 2) * 2
            return w, h
        end
        local W, H = computeSize()

        local state = {
            scale = displayScale,
            dragged  = false,
            min      = false,
            closed   = false,
            listening = nil,
            openPops = {},
            keybinds = {},
            searchRows = {},
            sections = {},
            tabs = {},
            elements = {},
        }

        local Window = nil

        local windowFrame = New("Frame", {
            Name = randomName(),
            Size = UDim2.new(0, W, 0, H),
            BackgroundColor3 = theme.Surface,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = root,
        })
        local windowFade = Core.fade(windowFrame)
        local confirmFade, settleConfirm
        local winCorner = corner(windowFrame, GEO.WindowRadius)
        local windowFace = New("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = theme.Surface,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = windowFrame,
        })
        local faceCorner = corner(windowFace, GEO.WindowRadius)

        local function recenter()
            if state.dragged or state.closed or state.min or state.restoring then return end
            killTween(windowFrame, "Position")
            local v = viewportSize()
            windowFrame.Position = UDim2.new(0, rnd(v.X / 2 - W / 2), 0, rnd(v.Y / 2 - H / 2))
        end
        recenter()
        do
            local tx, ty = windowFrame.Position.X.Offset, windowFrame.Position.Y.Offset
            windowFrame.Position = UDim2.new(0, tx, 0, ty + 14)
            tween(windowFrame, 0.38, {
                Position = UDim2.new(0, tx, 0, ty),
            }, Enum.EasingStyle.Quint)
        end

        if camera and not autoScale then
            connect(camera:GetPropertyChangedSignal("ViewportSize"), function()
                recenter()
                if autoFitEnabled then queueAutoFit() end
            end)
        end

        local header = New("Frame", {
            Size = UDim2.new(1, 0, 0, GEO.Header),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 20,
            Parent = windowFace,
        })
        New("Frame", {
            Position = UDim2.new(0, 0, 1, -1),
            Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = theme.Line,
            BorderSizePixel = 0,
            Parent = header,
        })

        local clusterW = GEO.WinBtn * 2

        local dragZone = New("Frame", {
            Position = UDim2.new(0, GEO.HeaderPad, 0, 0),
            Size = UDim2.new(1, -GEO.HeaderPad - clusterW, 0, GEO.Header),
            BackgroundTransparency = 1,
            Parent = header,
        })
        local titleLbl = New("TextLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.new(0, 0, 0, 16),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = F.Semibold,
            TextSize = 14,
            TextColor3 = theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = tostring(config.Title or "Reborn"),
            Parent = dragZone,
        })

        local cluster = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.new(0, clusterW, 0, GEO.Header),
            BackgroundTransparency = 1,
            Parent = header,
        })

        local function captionBtn(x, iconName, isClose)
            local b = New("TextButton", {
                Position = UDim2.fromOffset(x, 0),
                Size = UDim2.new(0, GEO.WinBtn, 1, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Text = "",
                AutoButtonColor = false,
                Parent = cluster,
            })
            local extension = isClose and 2 * math.max(GEO.WindowRadius, GEO.PillH / 2 + 1) or 0
            local highlight = New("Frame", {
                Position = UDim2.fromOffset(-extension, 0),
                Size = UDim2.new(1, extension, 1, extension),
                BackgroundColor3 = isClose and theme.Error or theme.RowHover,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = b,
            })
            if isClose then
                local highlightCorner = corner(highlight, faceCorner.CornerRadius.Offset)
                connect(faceCorner:GetPropertyChangedSignal("CornerRadius"), function()
                    highlightCorner.CornerRadius = faceCorner.CornerRadius
                end)
            end
            local ic = icon(b, iconName, 18, theme.TextFaint)
            ic.Position = UDim2.new(0.5, -9, 0.5, -9)
            ic.ZIndex = 2
            b.MouseEnter:Connect(function()
                tween(ic, 0.1, { ImageColor3 = isClose and Color3.new(1, 1, 1) or theme.Text })
                tween(highlight, 0.1, { BackgroundTransparency = 0 })
            end)
            b.MouseLeave:Connect(function()
                tween(ic, 0.1, { ImageColor3 = theme.TextFaint })
                tween(highlight, 0.1, { BackgroundTransparency = 1 })
            end)
            return b, ic
        end

        local minBtn, minIcon = captionBtn(0, "minus", false)
        local plusIcon = icon(minBtn, "plus", 18, theme.TextFaint)
        plusIcon.Position = UDim2.new(0.5, -9, 0.5, -9)
        plusIcon.ZIndex = 2
        plusIcon.Visible = false
        local closeBtn = captionBtn(GEO.WinBtn, "x", true)

        local bodyGroup = New("Frame", {
            Position = UDim2.new(0, 0, 0, GEO.Header),
            Size = UDim2.new(1, 0, 1, -GEO.Header),
            BackgroundTransparency = 1,
            Parent = windowFace,
        })

        local sidebar = New("Frame", {
            Size = UDim2.new(0, GEO.Sidebar, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = bodyGroup,
        })
        local sidebarExtension = 2 * math.max(GEO.WindowRadius, GEO.PillH / 2 + 1)
        local sidebarFill = New("Frame", {
            Position = UDim2.fromOffset(0, -sidebarExtension),
            Size = UDim2.new(1, sidebarExtension, 1, sidebarExtension),
            BackgroundColor3 = theme.Background,
            BorderSizePixel = 0,
            Parent = sidebar,
        })
        local sidebarCorner = corner(sidebarFill, faceCorner.CornerRadius.Offset)
        connect(faceCorner:GetPropertyChangedSignal("CornerRadius"), function()
            sidebarCorner.CornerRadius = faceCorner.CornerRadius
        end)
        New("Frame", {
            Position = UDim2.new(0, GEO.Sidebar, 0, 0),
            Size = UDim2.new(0, 1, 1, 0),
            BackgroundColor3 = theme.Line,
            BorderSizePixel = 0,
            Parent = bodyGroup,
        })

        local tabScroller = New("ScrollingFrame", {
            Position = UDim2.fromOffset(0, 10),
            Size = UDim2.new(1, 0, 1, -20),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = theme.LineStrong,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            CanvasSize = UDim2.fromOffset(0, 0),
            Parent = sidebar,
        })
        local tabsHolder = New("Frame", {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -20, 0, 0),
            BackgroundTransparency = 1,
            Parent = tabScroller,
        })
        local tabLayout = list(tabsHolder, 3)
        local function updateTabCanvas()
            local height = tabLayout.AbsoluteContentSize.Y / displayScale
            tabsHolder.Size = UDim2.new(1, -20, 0, height)
            tabScroller.CanvasSize = UDim2.fromOffset(0, height)
        end
        connect(tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"), updateTabCanvas)
        updateTabCanvas()

        local content = New("Frame", {
            Position = UDim2.new(0, GEO.Sidebar + 1, 0, 0),
            Size = UDim2.new(1, -(GEO.Sidebar + 1), 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = bodyGroup,
        })

        local pillTitleText = tostring(config.Title or "Reborn")
        local pillTitleW = rnd(measureText(pillTitleText, 13, F.Semibold))
        local pillRestW = 24 + pillTitleW
        local pill = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 14 / displayScale),
            Size = UDim2.new(0, pillRestW, 0, GEO.PillH),
            BackgroundColor3 = theme.Surface,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ClipsDescendants = true,
            Visible = false,
            ZIndex = 40,
            Parent = root,
        })
        corner(pill, GEO.PillH / 2)
        local pillContent = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 0),
            Size = UDim2.new(0, pillRestW, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Parent = pill,
        })
        local pillTitle = New("TextLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 12, 0.5, 0),
            Size = UDim2.new(0, pillTitleW, 0, 16),
            BackgroundTransparency = 1,
            FontFace = F.Semibold,
            TextSize = 13,
            TextColor3 = theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = pillTitleText,
            Parent = pillContent,
        })
        local pillHint = New("TextLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 22 + pillTitleW, 0.5, 0),
            Size = UDim2.new(0, 0, 0, 15),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = F.Regular,
            TextSize = 12,
            TextColor3 = theme.TextMuted,
            TextTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = "Click to open",
            Parent = pillContent,
        })
        local pillClear = false
        local physicalPillTarget = UDim2.new(0.5, 0, 0, 14)
        local pillTarget = UDim2.new(0.5, 0, 0, 14 / displayScale)
        local logicalPillWidth = 0
        local morphingToPill = false
        local hoverGeneration = 0

        local function morphPosition(width)
            return UDim2.fromOffset(
                viewportSize().X / 2 + pillTarget.X.Offset - width / 2,
                pillTarget.Y.Offset - 1
            )
        end

        local function applyPillTarget(position)
            physicalPillTarget = position
            pillTarget = UDim2.new(position.X.Scale, position.X.Offset / displayScale, position.Y.Scale, position.Y.Offset / displayScale)
            position = pillTarget
            if pill.Visible then
                tween(pill, 0.20, { Position = position }, Enum.EasingStyle.Quint)
            else
                pill.Position = position
                if morphingToPill then
                    tween(windowFrame, 0.20, { Position = morphPosition(pillRestW + 2) }, Enum.EasingStyle.Quint)
                end
            end
        end
        local pillLayout = createPillLayout(parent, gui, physicalViewportSize, GEO.PillH, applyPillTarget)
        local function setPillWidth(width)
            logicalPillWidth = width
            gui:SetAttribute("RebornPillHeight", GEO.PillH * displayScale)
            pillLayout.SetWidth(width * displayScale)
        end
        if camera and not autoScale then
            connect(camera:GetPropertyChangedSignal("ViewportSize"), function()
                pillLayout.Refresh()
                if morphingToPill then
                    tween(windowFrame, 0.20, { Position = morphPosition(pillRestW + 2) }, Enum.EasingStyle.Quint)
                end
            end)
        end

        local function snapPillRest()
            hoverGeneration = hoverGeneration + 1
            killTween(pill, "Size")
            killTween(pillContent, "Size")
            killTween(pillHint, "TextTransparency")
            killTween(pill, "BackgroundColor3")
            pill.Size = UDim2.new(0, pillRestW, 0, GEO.PillH)
            pillContent.Size = UDim2.new(0, pillRestW, 1, 0)
            pillHint.TextTransparency = 1
            pill.BackgroundColor3 = theme.Surface
        end
        pill.MouseEnter:Connect(function()
            hoverGeneration = hoverGeneration + 1
            local generation = hoverGeneration
            if not state.min or not pill.Visible or state.destroyed then return end
            local key = Window and Window.ToggleKey or config.ToggleKey
            local hint = key and ("Click or " .. tostring(key) .. " to open") or "Click to open"
            pillHint.Text = hint
            local w = 22 + pillTitleW + rnd(measureText(hint, 12, F.Regular)) + 12
            if generation ~= hoverGeneration or not state.min or not pill.Visible or state.destroyed then return end
            setPillWidth(w)
            tween(pill, 0.2, { Size = UDim2.new(0, w, 0, GEO.PillH) }, Enum.EasingStyle.Quint)
            tween(pillContent, 0.2, { Size = UDim2.new(0, w, 1, 0) }, Enum.EasingStyle.Quint)
            tween(pillHint, 0.2, { TextTransparency = pillClear and 0.55 or 0 })
            tween(pill, 0.2, { BackgroundColor3 = theme.Overlay })
        end)
        pill.MouseLeave:Connect(function()
            hoverGeneration = hoverGeneration + 1
            if not state.min or not pill.Visible or state.destroyed then return end
            setPillWidth(pillRestW)
            tween(pill, 0.2, { Size = UDim2.new(0, pillRestW, 0, GEO.PillH) }, Enum.EasingStyle.Quint)
            tween(pillContent, 0.2, { Size = UDim2.new(0, pillRestW, 1, 0) }, Enum.EasingStyle.Quint)
            tween(pillHint, 0.2, { TextTransparency = 1 })
            tween(pill, 0.2, { BackgroundColor3 = theme.Surface })
        end)

        local toastLayer

        dragZone.InputBegan:Connect(function(input)
            if state.closed or state.min or state.restoring or not inputRouter.IsPointer(input) then return end
            local start = input.Position
            local origin = windowFrame.Position
            if not inputRouter.Begin(windowFrame, input, function(movement)
                killTween(windowFrame, "Position")
                local viewport = viewportSize()
                local delta = (movement.Position - start) / displayScale
                local x = clamp(origin.X.Offset + delta.X, -W + 140, viewport.X - 140)
                local y = clamp(origin.Y.Offset + delta.Y, 0, viewport.Y - GEO.Header)
                windowFrame.Position = UDim2.new(0, rnd(x), 0, rnd(y))
            end) then return end
            state.dragged = true
            killTween(windowFrame, "Position")
        end)

        local popovers = createPopovers(Core, Theme, state, root, windowFrame, connect)
        local closeAllPops = popovers.CloseAll
        local lifecycle = createLifecycle(state, popovers, inputRouter)

        local grip = New("TextButton", {
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -1, 1, -1),
            Size = UDim2.new(0, 20, 0, 20),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 25,
            Parent = windowFace,
        })
        local gripIcon = icon(grip, "grip", 14, theme.TextFaint)
        gripIcon.Position = UDim2.new(0.5, -7, 0.5, -7)
        grip.MouseEnter:Connect(function()
            tween(gripIcon, 0.12, { ImageColor3 = theme.Text })
        end)
        grip.MouseLeave:Connect(function()
            tween(gripIcon, 0.12, { ImageColor3 = theme.TextFaint })
        end)
        grip.InputBegan:Connect(function(input)
            if state.closed or state.min or state.restoring or not inputRouter.IsPointer(input) then return end
            local start = input.Position
            local width, height = W, H
            if not inputRouter.Begin(grip, input, function(movement)
                local viewport = viewportSize()
                local delta = (movement.Position - start) / displayScale
                local maxWidth, maxHeight = viewport.X * 0.96, viewport.Y * 0.88
                local minWidth, minHeight = math.min(540, maxWidth), math.min(360, maxHeight)
                W = math.floor(clamp(width + delta.X, minWidth, maxWidth) / 2) * 2
                H = math.floor(clamp(height + delta.Y, minHeight, maxHeight) / 2) * 2
                windowFrame.Size = UDim2.new(0, W, 0, H)
            end) then return end
            autoFitEnabled = false
            closeAllPops()
            killTween(windowFrame, "Size")
        end)

        local morphGeneration = 0
        local headerFade = Core.fade(header)
        local bodyFade = Core.fade(bodyGroup)

        local function resetMorphContent()
            headerFade.Reset()
            bodyFade.Reset()
            header.Visible = true
            bodyGroup.Visible = true
        end

        local function fadeMorphContent(generation)
            local function fadePart(part, fade)
                if not part.Visible then return end
                fade.Play(1, 0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, function()
                    if generation == morphGeneration and state.min and not state.destroyed then
                        part.Visible = false
                    end
                end)
            end
            fadePart(header, headerFade)
            fadePart(bodyGroup, bodyFade)
        end

        local function revealMorphContent(generation)
            if generation ~= morphGeneration or state.min or state.closed or state.destroyed then return end
            local function revealPart(part, fade)
                if not part.Visible then fade.Set(1) end
                part.Visible = true
                fade.Play(0, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
            end
            revealPart(header, headerFade)
            revealPart(bodyGroup, bodyFade)
        end

        local function setMinimized(m)
            if state.destroyed or state.min == m then return end
            if m and state.closed then return end
            morphGeneration = morphGeneration + 1
            local generation = morphGeneration
            local wasRestoring = state.restoring
            state.restoring = not m
            state.min = m
            if m then
                windowFade.Reset()
                windowFrame.Interactable = false
                inputRouter.Cancel()
                closeAllPops()
                if state.listening then state.listening._cancel() end
                grip.Visible = false
                minIcon.Visible = false
                plusIcon.Visible = true
                if not wasRestoring or not state.minPos then
                    state.minPos = { x = windowFrame.Position.X.Offset, y = windowFrame.Position.Y.Offset }
                end
                killTween(windowFrame, "Position")
                killTween(windowFrame, "Size")
                local tw = pillRestW + 2
                setPillWidth(pillRestW)
                fadeMorphContent(generation)
                task.delay(0.06, function()
                    if generation ~= morphGeneration or not state.min or state.closed or state.destroyed then return end
                    morphingToPill = true
                    tween(windowFrame, 0.36, { Position = morphPosition(tw) }, Enum.EasingStyle.Quint)
                    local morph = tween(windowFrame, 0.36, {
                        Size = UDim2.new(0, tw, 0, GEO.PillH + 2),
                    }, Enum.EasingStyle.Quint)
                    tween(winCorner, 0.36, { CornerRadius = UDim.new(0, GEO.PillH / 2 + 1) }, Enum.EasingStyle.Quint)
                    tween(faceCorner, 0.36, { CornerRadius = UDim.new(0, GEO.PillH / 2 + 1) }, Enum.EasingStyle.Quint)
                    tween(windowFrame, 0.24, { BackgroundColor3 = theme.Surface })
                    completed(morph, function()
                        if generation == morphGeneration and state.min and not state.destroyed and windowFrame.Parent then
                            morphingToPill = false
                            header.Visible = false
                            bodyGroup.Visible = false
                            headerFade.Reset()
                            bodyFade.Reset()
                            local center = windowFrame.Position.X.Offset + windowFrame.Size.X.Offset / 2
                            local y = windowFrame.Position.Y.Offset + 1
                            killTween(windowFrame, "Position")
                            windowFrame.Visible = false
                            snapPillRest()
                            pill.Position = UDim2.new(0.5, center - viewportSize().X / 2, 0, y)
                            pill.Visible = true
                            if pill.Position ~= pillTarget then
                                tween(pill, 0.20, { Position = pillTarget }, Enum.EasingStyle.Quint)
                            end
                        end
                    end)
                end)
            else
                windowFrame.Interactable = false
                local revealNow = windowFrame.Visible and header.Visible and bodyGroup.Visible and windowFrame.Size.Y.Offset >= H * 0.65
                if not revealNow then
                    header.Visible = false
                    bodyGroup.Visible = false
                    headerFade.Reset()
                    bodyFade.Reset()
                end
                minIcon.Visible = true
                plusIcon.Visible = false
                killTween(windowFrame, "Position")
                killTween(windowFrame, "Size")
                local v = viewportSize()
                morphingToPill = false
                if not windowFrame.Visible then
                    local tw = pill.Size.X.Offset + 2
                    local center = v.X / 2 + pill.Position.X.Offset
                    windowFrame.Position = UDim2.fromOffset(center - tw / 2, pill.Position.Y.Offset - 1)
                    windowFrame.Size = UDim2.new(0, tw, 0, GEO.PillH + 2)
                    windowFrame.Visible = true
                end
                pill.Visible = false
                killTween(pill, "Position")
                setPillWidth(0)
                snapPillRest()
                local tx, ty
                if state.minPos then
                    tx, ty = state.minPos.x, state.minPos.y
                else
                    tx, ty = rnd(v.X / 2 - W / 2), rnd(v.Y / 2 - H / 2)
                end
                local restore = tween(windowFrame, 0.34, { Size = UDim2.new(0, W, 0, H), Position = UDim2.new(0, tx, 0, ty) }, Enum.EasingStyle.Quint)
                tween(winCorner, 0.34, { CornerRadius = UDim.new(0, GEO.WindowRadius) }, Enum.EasingStyle.Quint)
                tween(faceCorner, 0.34, { CornerRadius = UDim.new(0, GEO.WindowRadius) }, Enum.EasingStyle.Quint)
                tween(windowFrame, 0.3, { BackgroundColor3 = theme.Surface })
                if revealNow then
                    revealMorphContent(generation)
                else
                    task.delay(0.12, function() revealMorphContent(generation) end)
                end
                completed(restore, function()
                    if generation == morphGeneration and not state.destroyed and not state.closed then
                        state.restoring = false
                        resetMorphContent()
                        grip.Visible = true
                        windowFrame.Interactable = true
                        queueAutoFit()
                    end
                end)
            end
        end

        local function closeWindow()
            if state.closed or state.destroyed then return end
            state.closed = true
            morphGeneration = morphGeneration + 1
            morphingToPill = false
            hoverGeneration = hoverGeneration + 1
            setPillWidth(0)
            killTween(pill, "Position")
            inputRouter.Cancel()
            closeAllPops()
            if state.min or state.restoring then
                state.min = false
                state.restoring = false
                pill.Visible = false
                grip.Visible = true
                resetMorphContent()
                minIcon.Visible = true
                plusIcon.Visible = false
                killTween(windowFrame, "Position")
                killTween(windowFrame, "Size")
                killTween(windowFrame, "BackgroundColor3")
                killTween(winCorner, "CornerRadius")
                killTween(faceCorner, "CornerRadius")
                windowFrame.Size = UDim2.new(0, W, 0, H)
                winCorner.CornerRadius = UDim.new(0, GEO.WindowRadius)
                faceCorner.CornerRadius = UDim.new(0, GEO.WindowRadius)
                windowFrame.BackgroundColor3 = theme.Surface
                if state.minPos then
                    windowFrame.Position = UDim2.new(0, state.minPos.x, 0, state.minPos.y)
                end
            end
            killTween(windowFrame, "Position")
            killTween(windowFrame, "Size")
            state.closeGeneration = (state.closeGeneration or 0) + 1
            local generation = state.closeGeneration
            if not windowFrame.Visible then
                return
            end
            if settleConfirm then settleConfirm() end
            windowFrame.Interactable = false
            windowFade.Play(1, 0.20, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, function()
                if state.closed and state.closeGeneration == generation and not state.destroyed and windowFrame.Parent then
                    windowFrame.Visible = false
                end
            end)
        end

        minBtn.Activated:Connect(function()
            setMinimized(not state.min)
        end)

        local pillHoldGen = 0
        local pillHoldFired = false
        pill.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                pillHoldFired = false
                pillHoldGen = pillHoldGen + 1
                local gen = pillHoldGen
                task.delay(3, function()
                    if gen ~= pillHoldGen or state.min ~= true or state.closed then return end
                    pillHoldFired = true
                    pillClear = not pillClear
                    local bg = pillClear and 0.45 or 0
                    local tx = pillClear and 0.4 or 0
                    tween(pill, 0.5, { BackgroundTransparency = bg }, Enum.EasingStyle.Quint)
                    tween(pillTitle, 0.5, { TextTransparency = tx }, Enum.EasingStyle.Quint)
                    if pillHint.TextTransparency < 1 then
                        tween(pillHint, 0.5, { TextTransparency = pillClear and 0.55 or 0 }, Enum.EasingStyle.Quint)
                    end
                end)
            end
        end)
        inputRouter.OnEnded(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                pillHoldGen = pillHoldGen + 1
            end
        end)
        pill.Activated:Connect(function()
            if not pillHoldFired then
                setMinimized(false)
            end
        end)

        local function reopen()
            if not state.closed or state.unloading or state.destroyed then return end
            state.closed = false
            if state.min then setMinimized(false) end
            closeAllPops()
            state.closeGeneration = (state.closeGeneration or 0) + 1
            if not windowFrame.Visible then windowFade.Set(1) end
            windowFrame.Visible = true
            windowFrame.Interactable = false
            windowFade.Play(0, 0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, function()
                if not state.closed and not state.destroyed then
                    windowFrame.Interactable = true
                    queueAutoFit()
                end
            end)
        end

        local applyFilter = lifecycle.Search

        local hideTip, tipHover, disposeTooltip = createTooltip(Core, Theme, theme, state, gui, viewportSize, root)
        lifecycle.SetTooltips(hideTip, tipHover)
        windowFrame:GetPropertyChangedSignal("Visible"):Connect(function()
            if not windowFrame.Visible then hideTip() end
        end)
        bodyGroup:GetPropertyChangedSignal("Visible"):Connect(function()
            if not bodyGroup.Visible then hideTip() end
        end)

        dragZone.InputBegan:Connect(function() closeAllPops() end)

        local confirmActive = false
        local confirmGeneration = 0
        local scrim, card

        settleConfirm = function()
            if not card then return end
            confirmGeneration = confirmGeneration + 1
            confirmFade.Reset()
            killTween(card, "Position")
            killTween(scrim, "BackgroundTransparency")
            if confirmActive then
                card.Position = UDim2.new(0.5, 0, 0.5, 0)
                scrim.BackgroundTransparency = 0.42
            else
                card.Visible = false
                scrim.Visible = false
            end
        end

        local function hideConfirm()
            if not confirmActive or state.unloading then return end
            confirmActive = false
            confirmGeneration = confirmGeneration + 1
            local generation = confirmGeneration
            tween(scrim, 0.15, { BackgroundTransparency = 1 })
            card.Interactable = false
            tween(card, 0.15, { Position = UDim2.new(0.5, 0, 0.5, 8) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            confirmFade.Play(1, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In, function()
                if generation == confirmGeneration and not confirmActive and not state.destroyed and card.Parent then
                    card.Visible = false
                    scrim.Visible = false
                end
            end)
        end

        local function unloadNow()
            if state.closed or state.unloading or not confirmActive then return end
            state.unloading = true
            closeWindow()
            task.delay(0.22, function()
                if state.unloading and gui.Parent then
                    pcall(function() Window:Destroy() end)
                end
            end)
        end

        local function showConfirm()
            if confirmActive or state.closed then return end
            setMinimized(false)
            closeAllPops()
            if not scrim then
                scrim = New("Frame", {
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = Color3.new(0, 0, 0),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ZIndex = 30,
                    Visible = false,
                    Parent = windowFace,
                })
                corner(scrim, GEO.WindowRadius)
                card = New("Frame", {
                    ClipsDescendants = true,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    Size = UDim2.new(0, 420, 0, 156),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Visible = false,
                    ZIndex = 31,
                    Parent = windowFace,
                })
                corner(card, 8)
                local cardFace = New("Frame", {
                    Position = UDim2.new(0, 0, 0, 0),
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = theme.Overlay,
                    BorderSizePixel = 0,
                    Parent = card,
                })
                corner(cardFace, 8)
                New("TextLabel", {
                    Position = UDim2.new(0, 20, 0, 20),
                    Size = UDim2.new(1, -40, 0, 16),
                    BackgroundTransparency = 1,
                    FontFace = F.Semibold,
                    TextSize = 14,
                    TextColor3 = theme.Text,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Text = "Close UI",
                    Parent = cardFace,
                })
                New("TextLabel", {
                    Position = UDim2.new(0, 20, 0, 44),
                    Size = UDim2.new(1, -40, 0, 40),
                    BackgroundTransparency = 1,
                    FontFace = F.Regular,
                    TextSize = 13,
                    TextColor3 = theme.TextMuted,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Top,
                    TextWrapped = true,
                    Text = "Are you sure you want to close this window?",
                    Parent = cardFace,
                })
                local cancelWrap = New("Frame", {
                    Position = UDim2.new(0, 24, 0, 100),
                    Size = UDim2.new(0.5, -29, 0, 36),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Parent = cardFace,
                })
                corner(cancelWrap, 6)
                local cancelB = New("TextButton", {
                    Position = UDim2.new(0, 0, 0, 0),
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = theme.Surface,
                    BackgroundTransparency = 0,
                    Text = "Cancel",
                    FontFace = F.Semibold,
                    TextSize = 13,
                    TextColor3 = theme.TextMuted,
                    AutoButtonColor = false,
                    BorderSizePixel = 0,
                    Parent = cancelWrap,
                })
                corner(cancelB, 6)
                local closeWrap = New("Frame", {
                    Position = UDim2.new(0.5, 5, 0, 100),
                    Size = UDim2.new(0.5, -29, 0, 36),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Parent = cardFace,
                })
                corner(closeWrap, 6)
                local closeB = New("TextButton", {
                    Position = UDim2.new(0, 0, 0, 0),
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = theme.Error,
                    Text = "Close",
                    FontFace = F.Semibold,
                    TextSize = 13,
                    TextColor3 = Color3.new(1, 1, 1),
                    AutoButtonColor = false,
                    BorderSizePixel = 0,
                    Parent = closeWrap,
                })
                corner(closeB, 6)
                cancelB.MouseEnter:Connect(function()
                    tween(cancelB, 0.12, { BackgroundColor3 = theme.RowHover })
                    tween(cancelB, 0.12, { TextColor3 = theme.Text })
                end)
                cancelB.MouseLeave:Connect(function()
                    tween(cancelB, 0.12, { BackgroundColor3 = theme.Surface })
                    tween(cancelB, 0.12, { TextColor3 = theme.TextMuted })
                end)
                closeB.MouseEnter:Connect(function()
                    tween(closeB, 0.12, { BackgroundColor3 = Color3.fromRGB(238, 80, 80) })
                end)
                closeB.MouseLeave:Connect(function()
                    tween(closeB, 0.12, { BackgroundColor3 = theme.Error })
                end)
                cancelB.Activated:Connect(hideConfirm)
                closeB.Activated:Connect(unloadNow)
                confirmFade = Core.fade(card)
            end
            confirmActive = true
            confirmGeneration = confirmGeneration + 1
            card.Size = UDim2.new(0, math.min(420, W - 48), 0, 156)
            if not card.Visible then
                scrim.BackgroundTransparency = 1
                card.Position = UDim2.new(0.5, 0, 0.5, 8)
                confirmFade.Set(1)
            end
            scrim.Visible = true
            card.Visible = true
            card.Interactable = true
            confirmFade.Play(0, 0.23, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
            tween(scrim, 0.20, { BackgroundTransparency = 0.42 })
            tween(card, 0.23, { Position = UDim2.new(0.5, 0, 0.5, 0) }, Enum.EasingStyle.Quart)
        end

        closeBtn.Activated:Connect(showConfirm)

        local context = createComponentContext(Core, Theme, Icons, Components, state, theme, inputRouter, lifecycle, popovers)

        local addTab = createNavigation(context, tabsHolder, content, popovers)

        bindKeybinds(Core, state, inputRouter, popovers, function()
            if confirmActive then
                hideConfirm()
            else
                closeAllPops()
            end
        end)

        Window = {
            Title = tostring(config.Title or "Reborn"),
            Theme = theme,
            Gui = gui,
        }

        local fitQueued = false
        local firstFit = true
        local fitMaxWidth = config.Size and config.Size.X or GEO.WindowMaxW
        local fitMaxHeight = config.Size and config.Size.Y or GEO.WindowMaxH

        local function sectionHeight(section)
            local rows = section.Rows
            local total, count = 0, 0
            for _, child in ipairs(rows:GetChildren()) do
                if child:IsA("GuiObject") and child.Visible then
                    local height = child.Size.Y.Offset
                    if child.AutomaticSize == Enum.AutomaticSize.Y or child.AutomaticSize == Enum.AutomaticSize.XY then
                        height = math.max(height, child.AbsoluteSize.Y / displayScale)
                        if child:IsA("TextLabel") then
                            height = math.max(height, child.TextBounds.Y / displayScale + 4)
                        end
                    end
                    total = total + math.max(0, height)
                    count = count + 1
                end
            end
            if count > 1 then total = total + (count - 1) * GEO.RowGap end
            return GEO.SectionHeadH + GEO.SectionHeadGap + total
        end

        local function contentFitSize()
            local tallest = 0
            local columnsRequired = false
            local hasSections = false
            for _, tab in ipairs(state.tabs) do
                local columns = { 0, 0 }
                local counts = { 0, 0 }
                if tab.Columns then columnsRequired = true end
                for _, section in ipairs(state.sections) do
                    if section._tab == tab and section.Frame.Parent and section.Frame.Visible then
                        hasSections = true
                        local column = tab.Columns and section.Frame.Parent == tab.Columns[2] and 2 or 1
                        if counts[column] > 0 then
                            columns[column] = columns[column] + GEO.SectionGap
                        end
                        columns[column] = columns[column] + sectionHeight(section)
                        counts[column] = counts[column] + 1
                    end
                end
                tallest = math.max(tallest, columns[1], columns[2])
            end
            if #state.tabs == 0 then return nil end

            local desiredWidth = columnsRequired and fitMaxWidth
                or math.min(fitMaxWidth, math.max(540, GEO.Sidebar + 380))
            local desiredHeight = GEO.Header + GEO.ContentPadT + tallest + GEO.ContentPadB + 12
            desiredHeight = math.max(math.min(fitMaxHeight, 240), desiredHeight)
            local viewport = viewportSize()
            local width = math.floor(math.max(2, math.min(desiredWidth, viewport.X * 0.96)) / 2) * 2
            local height = math.floor(math.max(2, math.min(desiredHeight, fitMaxHeight, viewport.Y * 0.88)) / 2) * 2
            return width, height
        end

        local function applyContentFit()
            if state.destroyed or state.closed or state.min or state.restoring then return end
            local width, height = contentFitSize()
            if not width or (width == W and height == H) then return end
            W, H = width, height
            local viewport = viewportSize()
            local x, y
            if state.dragged then
                x = clamp(windowFrame.Position.X.Offset, 0, math.max(0, viewport.X - W))
                y = clamp(windowFrame.Position.Y.Offset, 0, math.max(0, viewport.Y - H))
            else
                x = (viewport.X - W) / 2
                y = (viewport.Y - H) / 2
            end
            local goalPosition = UDim2.fromOffset(rnd(x), rnd(y))
            local goalSize = UDim2.fromOffset(W, H)
            closeAllPops()
            if windowFrame.Visible then
                tween(windowFrame, 0.22, {
                    Size = goalSize,
                    Position = goalPosition,
                }, Enum.EasingStyle.Quart)
            else
                killTween(windowFrame, "Size")
                killTween(windowFrame, "Position")
                windowFrame.Size = goalSize
                windowFrame.Position = goalPosition
            end
        end

        queueAutoFit = function()
            if not autoFitEnabled or fitQueued or state.destroyed then return end
            fitQueued = true
            task.delay(firstFit and 0.4 or 0.09, function()
                fitQueued = false
                firstFit = false
                if autoFitEnabled and not state.destroyed then
                    applyContentFit()
                end
            end)
        end

        local function watchSection(section)
            local layout = section.Rows:FindFirstChildOfClass("UIListLayout")
            if layout then
                connect(layout:GetPropertyChangedSignal("AbsoluteContentSize"), queueAutoFit)
            end
            connect(section.Rows.ChildAdded, queueAutoFit)
            connect(section.Rows.ChildRemoved, queueAutoFit)
            connect(section.Frame:GetPropertyChangedSignal("Visible"), queueAutoFit)
        end

        function Window:Tab(name, iconName)
            local tab = addTab(name, iconName)
            local addSection = tab.Section
            function tab:Section(...)
                local section = addSection(self, ...)
                watchSection(section)
                queueAutoFit()
                return section
            end
            local setColumns = tab.SetColumns
            function tab:SetColumns(n)
                setColumns(self, n)
                queueAutoFit()
            end
            queueAutoFit()
            return tab
        end

        function Window:SetAutoFit(enabled)
            autoFitEnabled = enabled == true
            if autoFitEnabled then queueAutoFit() end
        end

        function Window:FitContent()
            autoFitEnabled = true
            queueAutoFit()
        end

        function Window:Notify(a, b)
            local cfg = normNotify(a, b)
            if state.destroyed or not Reborn.NotificationsEnabled then return end
            if not toastLayer then
                toastLayer = buildToastLayer(root, theme, function() return displayScale end)
            end
            toastLayer.Notify(cfg)
        end

        function Window:Search(q)
            applyFilter(q)
        end

        function Window:SetTitle(text)
            Window.Title = tostring(text or "")
            titleLbl.Text = Window.Title
        end

        attachConfig(Reborn, Core, Window, state, config)

        function Window:SetVisible(v)
            if v then
                if state.min then setMinimized(false) else reopen() end
            else
                closeWindow()
            end
        end

        function Window:Toggle()
            if state.min then
                setMinimized(false)
            elseif state.closed then
                reopen()
            else
                setMinimized(true)
            end
        end

        function Window:Minimize()
            setMinimized(true)
        end

        local function cleanup()
            if state.destroyed then return end
            state.destroyed = true
            state.closed = true
            state.min = false
            morphingToPill = false
            hoverGeneration = hoverGeneration + 1
            pillLayout.Destroy()
            disposeTooltip()
            inputRouter.Destroy()
            for _, connection in ipairs(conns) do
                connection:Disconnect()
            end
            table.clear(conns)
            lifecycle.DestroyAll()
            table.clear(state.keybinds)
            table.clear(state.openPops)
            table.clear(state.sections)
            table.clear(state.tabs)
            state.activeTab = nil
            state.listening = nil

            local index = table.find(Reborn._windows, Window)
            if index then table.remove(Reborn._windows, index) end
            if #Reborn._windows == 0 and Reborn._toastGui then
                Reborn._toastGui:Destroy()
                Reborn._toastGui = nil
                Reborn._toastLayer = nil
            end
        end

        function Window:Destroy()
            if state.destroyed then return end
            cleanup()
            gui:Destroy()
        end

        if autoScale then
            local pending = false
            local function refreshDisplay()
                if state.destroyed then return end
                if not state.closed and (state.restoring or (state.min and not pill.Visible)) then
                    if not pending then
                        pending = true
                        task.delay(0.45, function()
                            pending = false
                            refreshDisplay()
                        end)
                    end
                    return
                end

                local physical = physicalViewportSize()
                local nextScale = fitScale(physical, W, H)
                if physical == lastViewport and nextScale == displayScale then return end
                local previousViewport = lastViewport / displayScale
                lastViewport = physical
                inputRouter.Cancel()
                closeAllPops()
                hideTip()
                displayScale = nextScale
                state.scale = nextScale
                root.Size = UDim2.fromScale(1 / displayScale, 1 / displayScale)
                scaler.Scale = displayScale
                local viewport = physical / displayScale

                local function positionFor(x, y)
                    if state.dragged then
                        x = (x + W / 2) / previousViewport.X * viewport.X - W / 2
                        y = (y + H / 2) / previousViewport.Y * viewport.Y - H / 2
                    else
                        x, y = (viewport.X - W) / 2, (viewport.Y - H) / 2
                    end
                    return rnd(clamp(x, 0, math.max(0, viewport.X - W))),
                        rnd(clamp(y, 0, math.max(0, viewport.Y - H)))
                end

                if state.min and state.minPos then
                    state.minPos.x, state.minPos.y = positionFor(state.minPos.x, state.minPos.y)
                else
                    local x, y = positionFor(windowFrame.Position.X.Offset, windowFrame.Position.Y.Offset)
                    killTween(windowFrame, "Position")
                    windowFrame.Position = UDim2.fromOffset(x, y)
                end
                setPillWidth(logicalPillWidth)
                if state.min then
                    pillLayout.Refresh()
                    applyPillTarget(physicalPillTarget)
                elseif autoFitEnabled then
                    queueAutoFit()
                end
            end
            connect(gui:GetPropertyChangedSignal("AbsoluteSize"), refreshDisplay)
            refreshDisplay()
        end

        gui.Destroying:Connect(cleanup)
        table.insert(Reborn._windows, Window)
        return Window
    end
end
