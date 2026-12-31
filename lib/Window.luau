return function(Reborn, Core, Theme, Icons, Notifications, Components, attachConfig, createNavigation, createPopovers, createLifecycle, createInput, createComponentContext, bindKeybinds, createTooltip, createPillLayout)
    local F = Theme.Fonts
    local GEO = Theme.Geometry
    local icon = Icons.Create
    local buildToastLayer = Notifications.Build
    local normNotify = Notifications.Normalize
    local UserInputService = Core.UserInputService
    local rnd = Core.rnd
    local clamp = Core.clamp
    local New = Core.New
    local corner = Core.corner
    local list = Core.list
    local tween = Core.tween
    local killTween = Core.killTween
    local completed = Core.completed
    local measureText = Core.measureText
    local resolveParent = Core.resolveParent
    local randomName = Core.randomName
    local nextOrder = Core.nextOrder
    local protectGui = Core.protectGui

    local function captions(cluster, faceCorner, theme, connect)
        local function sharedCaption(x, iconName, isClose)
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
                BackgroundColor3 = theme:Slot(isClose and "Error" or "Text"),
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
                tween(highlight, 0.1, { BackgroundTransparency = isClose and 0 or 0.88 })
            end)
            b.MouseLeave:Connect(function()
                tween(ic, 0.1, { ImageColor3 = theme.TextFaint })
                tween(highlight, 0.1, { BackgroundTransparency = 1 })
            end)
            return b, ic
        end

        return sharedCaption
    end

    local createDeviceSelector = Components.DeviceSelector(Core, Theme, icon, captions)

    function Reborn:CreateWindow(config, previous)
        config = table.clone(config or {})
        local inheritedMode = previous and table.find(Reborn._windows, previous) and previous.DeviceMode

        if typeof(config.Size) == "UDim2" then config.Size = Vector2.new(config.Size.X.Offset, config.Size.Y.Offset) end
        local theme = Theme.Create(config.Theme)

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
        local refreshDisplay = function() end
        local minimumLogicalWidth = GEO.Sidebar + 1 + GEO.ContentPadS * 2
            + math.max(GEO.FieldW * 2 + GEO.GridGap,
                GEO.FieldW + GEO.RowPad * 2 + GEO.ControlGap)
        local minimumLogicalHeight = GEO.Header + GEO.ContentPadT + GEO.ContentPadB
            + 2 * (GEO.SectionHeadH + GEO.SectionHeadGap
                + GEO.SliderH + GEO.RowH + GEO.RowGap)
        local designWidth = clamp(config.Size and config.Size.X or GEO.WindowMaxW,
            minimumLogicalWidth, GEO.WindowMaxW)
        local designHeight = clamp(config.Size and config.Size.Y or GEO.WindowMaxH,
            minimumLogicalHeight, GEO.WindowMaxH)

        local function physicalViewportSize()
            if gui.AbsoluteSize.X > 0 and gui.AbsoluteSize.Y > 0 then return gui.AbsoluteSize end
            local current = workspace.CurrentCamera or camera
            if current and current.ViewportSize.X > 0 and current.ViewportSize.Y > 0 then
                return current.ViewportSize
            end
            return Vector2.new(1920, 1080)
        end

        local function fitScale(viewport, width, height)
            if width <= viewport.X * 0.98 and height <= viewport.Y * 0.93 then return 1 end
            return math.max(0.01, math.min(1,
                viewport.X * 0.96 / math.max(1, width),
                viewport.Y * 0.88 / math.max(1, height)))
        end

        local GuiService = game:GetService("GuiService")

        local function safeArea()
            local topLeft, bottomRight = GuiService:GetGuiInset()
            return topLeft, bottomRight
        end

        local function mobileDimensions(physical)
            local topLeft, bottomRight = safeArea()
            local availableWidth = math.max(2, physical.X - topLeft.X - bottomRight.X - 24)
            local availableHeight = math.max(2, physical.Y - topLeft.Y - bottomRight.Y - 24)
            local landscape = physical.X >= physical.Y
            local width = math.min(GEO.MobileWindowMaxW, availableWidth, physical.X * (landscape and 0.70 or 0.90))
            local height = math.min(GEO.MobileWindowMaxH, availableHeight,
                physical.Y * (landscape and 0.78 or 0.70), width * 0.70)
            return math.max(2, math.floor(width)), math.max(2, math.floor(height))
        end

        local function mobilePosition(physical, width, height, desiredX, desiredY)
            local topLeft = safeArea()
            local right = math.max(0, physical.X - width)
            local bottom = math.max(0, physical.Y - height)
            local centeredX = (physical.X - width) / 2
            local initialY = math.min(topLeft.Y + 12, bottom)
            return UDim2.fromOffset(
                rnd(clamp(desiredX or centeredX, 0, right)),
                rnd(clamp(desiredY or initialY, 0, bottom))
            )
        end

        local lastViewport = physicalViewportSize()
        local displayScale = autoScale and fitScale(lastViewport, designWidth, designHeight) or 1
        local root = New("Frame", {
            Name = "DisplayRoot",
            Size = UDim2.fromScale(1 / displayScale, 1 / displayScale),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Parent = gui,
        })
        local scaler = New("UIScale", { Scale = displayScale, Parent = root })

        local function viewportSize()
            return physicalViewportSize() / displayScale
        end

        local function sizeBounds()
            local viewport = viewportSize()
            local maxWidth = math.min(GEO.WindowMaxW, viewport.X * 0.96)
            local maxHeight = math.min(GEO.WindowMaxH, viewport.Y * 0.88)
            return math.min(maxWidth, minimumLogicalWidth), math.min(maxHeight, minimumLogicalHeight),
                maxWidth, maxHeight
        end

        local function computeSize()
            local viewport = viewportSize()
            local width = math.floor(math.min(designWidth, GEO.WindowMaxW, viewport.X * 0.96) / 2) * 2
            local height = math.floor(math.min(designHeight, GEO.WindowMaxH, viewport.Y * 0.88) / 2) * 2
            return math.max(2, width), math.max(2, height)
        end
        local W, H = computeSize()

        local state = {
            scale = displayScale,
            rootScale = displayScale,
            contentScale = 1,
            deviceSelectionPending = true,
            deviceTransitioning = false,
            deviceMode = nil,
            dragged  = false,
            min      = false,
            closed   = false,
            listening = nil,
            openPops = {},
            keybinds = {},
            mobileGui = gui,
            mobileViewport = physicalViewportSize,
            mobileSafeArea = safeArea,
            mobileControlSerial = 0,
            mobileControlsReady = false,
            searchRows = {},
            sections = {},
            tabs = {},
            library = Reborn,
            controls = #Reborn._windows == 0 and Reborn.Options or {},
            toggles = #Reborn._windows == 0 and Reborn.Toggles or {},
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
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = windowFrame,
        })
        local faceCorner = corner(windowFace, GEO.WindowRadius)
        local backgroundHost = New("CanvasGroup", {
            Name = "BackgroundHost",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = windowFace,
        })
        corner(backgroundHost, GEO.WindowRadius)

        local interfaceLayer = New("Frame", {
            Name = "InterfaceLayer",
            ZIndex = 2,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Parent = windowFace,
        })
        local interfaceScaler = New("UIScale", { Scale = 1, Parent = interfaceLayer })
        local function resizeInterface()
            state.contentScale = 1
            state.rootScale = displayScale
            state.scale = displayScale
            interfaceLayer.Size = UDim2.fromOffset(W, H)
            interfaceScaler.Scale = 1
            if Window and Window.SetSidebarWidth and not state.min and not Window.SidebarCompacted then
                Window:SetSidebarWidth(Window:GetSidebarWidth())
            end
        end
        resizeInterface()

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

        if camera then
            connect(camera:GetPropertyChangedSignal("ViewportSize"), function()
                refreshDisplay()
            end)
        end

        local function panelDivider(parent, name, position, size, rotation)
            local divider = New("Frame", {
                Name = name,
                Position = position,
                Size = size,
                BackgroundColor3 = theme:Slot("Text"),
                BackgroundTransparency = .925,
                BorderSizePixel = 0,
                Parent = parent,
            })
            New("UIGradient", {
                Rotation = rotation,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(0.14, 0),
                    NumberSequenceKeypoint.new(0.86, 0),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = divider,
            })
            local function refreshDivider()
                divider.BackgroundTransparency = backgroundHost:GetAttribute("HasBackground") and .855 or .925
            end
            connect(backgroundHost:GetAttributeChangedSignal("HasBackground"), refreshDivider)
            refreshDivider()
            return divider
        end

        local header = New("Frame", {
            Size = UDim2.new(1, 0, 0, GEO.Header),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 20,
            Parent = interfaceLayer,
        })
        panelDivider(header, "HeaderDivider", UDim2.new(0, 14, 1, -1), UDim2.new(1, -28, 0, 1), 0)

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
            TextColor3 = theme:Slot("Text"),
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

        local captionBtn = captions(cluster, faceCorner, theme, connect)
        local minBtn, minIcon = captionBtn(0, "minus", false)
        local plusIcon = icon(minBtn, "plus", 18, theme.TextFaint)
        plusIcon.Position = UDim2.new(0.5, -9, 0.5, -9)
        plusIcon.ZIndex = 2
        plusIcon.Visible = false
        local closeBtn = captionBtn(GEO.WinBtn, "x", true)

        state.titleIcon = Components.TitleIcon(Core, Icons, Components, state, theme, config)
        local mobileHeader = New("Frame", {
            Name = "MobileHeader",
            Size = UDim2.new(1, 0, 0, 60),
            BackgroundTransparency = 1,
            Visible = false,
            ZIndex = 22,
            Parent = interfaceLayer,
        })
        panelDivider(mobileHeader, "HeaderDivider", UDim2.new(0, 14, 1, -1), UDim2.new(1, -28, 0, 1), 0)
        local mobileDragZone = New("Frame", {
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Active = true,
            Parent = mobileHeader,
        })
        local mobileTitle = New("TextLabel", {
            Position = UDim2.fromOffset(14, 0),
            Size = UDim2.new(1, -28, 1, 0),
            BackgroundTransparency = 1,
            FontFace = F.Semibold,
            TextSize = 16,
            TextColor3 = theme:Slot("Text"),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = tostring(config.Title or "Reborn"),
            Parent = mobileDragZone,
        })
        local mobileHolder = state.titleIcon and state.titleIcon:Attach(mobileTitle, 60) or mobileTitle
        local bodyGroup = New("Frame", {
            Position = UDim2.new(0, 0, 0, GEO.Header),
            Size = UDim2.new(1, 0, 1, -GEO.Header),
            BackgroundTransparency = 1,
            Parent = interfaceLayer,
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
            Name = "SidebarSurface",
            Position = UDim2.fromOffset(0, -sidebarExtension),
            Size = UDim2.new(1, sidebarExtension, 1, sidebarExtension),
            BackgroundColor3 = theme:Slot("Surface"),
            BorderSizePixel = 0,
            Parent = sidebar,
        })
        local sidebarCorner = corner(sidebarFill, faceCorner.CornerRadius.Offset)
        connect(backgroundHost:GetAttributeChangedSignal("HasBackground"), function()
            sidebarFill.BackgroundTransparency = backgroundHost:GetAttribute("HasBackground") and 1 or 0
        end)
        connect(faceCorner:GetPropertyChangedSignal("CornerRadius"), function()
            sidebarCorner.CornerRadius = faceCorner.CornerRadius
        end)
        local sidebarDivider = panelDivider(bodyGroup, "SidebarDivider", UDim2.fromOffset(GEO.Sidebar, 12), UDim2.new(0, 1, 1, -24), 90)

        local tabTop, tabBottom = 48, 48
        local tabScroller = New("ScrollingFrame", {
            Position = UDim2.fromOffset(0, tabTop),
            Size = UDim2.new(1, -2, 1, -tabTop - tabBottom),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            ScrollBarThickness = 0,
            ScrollingEnabled = false,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            CanvasSize = UDim2.fromOffset(0, 0),
            Parent = sidebar,
        })
        corner(tabScroller, 24)
        local tabsHolder = New("Frame", {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -20, 0, 0),
            BackgroundTransparency = 1,
            ZIndex = 3,
            Parent = tabScroller,
        })
        local tabLayout = list(tabsHolder, 3)
        local segmentIndicator = New("Frame", {
            Name = "MobileSelection",
            Position = UDim2.fromOffset(4, 4),
            Size = UDim2.fromOffset(0, 40),
            BackgroundColor3 = theme:Slot("LineStrong"),
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 2,
            Parent = tabScroller,
        })
        corner(segmentIndicator, 20)
        New("UIStroke", {
            Color = theme:Slot("Text"),
            Thickness = 1,
            Transparency = 0.93,
            Parent = segmentIndicator,
        })
        local function tabGeometry(tab)
            if not tab or not tab.Button or not tab.Button.Parent then return nil end
            local button = tab.Button
            local scale = math.max(0.01, state.scale or 1)
            local width = button.AbsoluteSize.X / scale
            if width <= 0 then width = button.Size.X.Offset end
            if width <= 0 then return nil end
            local offset = (button.AbsolutePosition.X - tabsHolder.AbsolutePosition.X) / scale
            if tabsHolder.AbsoluteSize.X <= 0 then
                offset = button.Position.X.Offset
            end
            return tabsHolder.Position.X.Offset + offset, width
        end

        local segmentTargetX
        local segmentTargetWidth
        local function syncSegmentIndicator(animated)
            if state.deviceMode ~= "mobile" then
                segmentIndicator.Visible = false
                segmentTargetX, segmentTargetWidth = nil, nil
                return
            end
            if state.mobileSegmentDragging then return end
            local x, width = tabGeometry(state.activeTab)
            if not x or width <= 0 then return end
            local scrollX = tabScroller.CanvasPosition.X
            local visibleWidth = tabScroller.AbsoluteSize.X / math.max(0.01, state.scale)
            if x < scrollX or x + width > scrollX + visibleWidth then
                segmentIndicator.Visible = false
                segmentTargetX, segmentTargetWidth = nil, nil
                return
            end
            if segmentIndicator.Visible and segmentTargetX
                and math.abs(segmentTargetX - x) < 0.5
                and math.abs(segmentTargetWidth - width) < 0.5 then
                return
            end
            local targetPosition = UDim2.fromOffset(rnd(x), 4)
            local targetSize = UDim2.fromOffset(rnd(width), 40)
            local wasVisible = segmentIndicator.Visible
            segmentTargetX, segmentTargetWidth = x, width
            segmentIndicator.Visible = true
            if animated and wasVisible then
                tween(segmentIndicator, 0.30, {
                    Position = targetPosition,
                    Size = targetSize,
                }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
            else
                killTween(segmentIndicator, "Position")
                killTween(segmentIndicator, "Size")
                segmentIndicator.Position = targetPosition
                segmentIndicator.Size = targetSize
            end
        end

        local segmentUpdateQueued = false
        local function queueSegmentUpdate()
            if segmentUpdateQueued then return end
            segmentUpdateQueued = true
            task.defer(function()
                segmentUpdateQueued = false
                if not state.destroyed then syncSegmentIndicator(true) end
            end)
        end

        local content = New("Frame", {
            Position = UDim2.new(0, GEO.Sidebar + 1, 0, 0),
            Size = UDim2.new(1, -(GEO.Sidebar + 1), 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = bodyGroup,
        })

        local function updateTabCanvas()
            if state.deviceMode == "mobile" then
                local count, width = 0, 0
                for _, tab in ipairs(state.tabs) do
                    if tab.Button.Visible then
                        count += 1
                        width += tab._mobileWidth or tab.Button.Size.X.Offset
                    end
                end
                width += math.max(0, count - 1) * tabLayout.Padding.Offset

                local margin = 14
                local titleWidth = math.min(
                    math.ceil(measureText(mobileTitle.Text, mobileTitle.TextSize, mobileTitle.FontFace))
                        + (state.titleIcon and state.titleIcon.Space or 0),
                    math.max(0, math.floor(W * 0.24)))
                mobileHolder.Size = UDim2.fromOffset(titleWidth, 60)
                local left = margin + titleWidth + 12
                local right = W - margin
                if Window and Window.SearchBox then
                    local search = Window.SearchContainer
                    local fieldWidth = math.min(math.clamp(rnd(W * .24), 96, 156), right - left - 84)
                    search.Visible = fieldWidth >= 90
                    if search.Visible then
                        search.Size = UDim2.fromOffset(fieldWidth, 34)
                        right -= fieldWidth + 10
                    end
                end
                local available = math.max(0, right - left)
                local trim = math.min(12, math.max(0, math.ceil((width + 8 - available) / math.max(count, 1))))
                for _, tab in ipairs(state.tabs) do
                    if tab.Button.Visible and tab._mobileWidth then
                        local size = UDim2.fromOffset(tab._mobileWidth - trim, 40)
                        if tab.Button.Size ~= size then tab.Button.Size = size end
                        width -= trim
                    end
                end
                tabsHolder.Size = UDim2.fromOffset(width, 40)
                local pillWidth = count > 0 and math.min(width + 8, available) or 0
                local centeredX = (W - pillWidth) / 2
                local pillX = math.max(left, math.min(centeredX, right - pillWidth))
                tabScroller.Position = UDim2.fromOffset(rnd(pillX), 6)
                tabScroller.Size = UDim2.fromOffset(rnd(pillWidth), 48)
                tabScroller.CanvasSize = UDim2.fromOffset(width + 8, 0)
                tabScroller.Visible = count > 0

                local scrollable = width + 8 > pillWidth + 0.5
                if not state.mobileSegmentDragging then
                    tabScroller.ScrollingEnabled = scrollable
                end
                if not scrollable then
                    killTween(tabScroller, "CanvasPosition")
                    tabScroller.CanvasPosition = Vector2.new(0, 0)
                end
                queueSegmentUpdate()
            else
                local scale = math.max(.01, state.scale)
                local height = rnd(tabLayout.AbsoluteContentSize.Y / scale)
                local total = rnd(sidebar.AbsoluteSize.Y / scale)
                local available = math.max(0, total - tabTop - tabBottom)
                local overflow = height > available
                local viewport = available
                if overflow and available >= GEO.TabH then
                    local gap = tabLayout.Padding.Offset
                    local rows = math.floor((available + gap) / (GEO.TabH + gap))
                    viewport = rows * (GEO.TabH + gap) - gap
                end
                local top = tabTop + rnd((available - viewport) / 2)
                tabScroller.Position = UDim2.fromOffset(0, top)
                tabScroller.Size = UDim2.new(1, -2, 0, viewport)
                local offset = clamp(rnd((total - height) / 2) - top, 0, math.max(0, viewport - height))
                tabsHolder.Position = UDim2.fromOffset(10, offset)
                tabsHolder.Size = UDim2.new(1, -18, 0, height)
                tabScroller.CanvasSize = UDim2.fromOffset(0, overflow and height or 0)
                tabScroller.ScrollingEnabled = overflow
                tabScroller.ScrollBarThickness = overflow and 3 or 0
                if not overflow then
                    killTween(tabScroller, "CanvasPosition")
                    tabScroller.CanvasPosition = Vector2.zero
                end
            end
        end
        connect(tabScroller:GetPropertyChangedSignal("CanvasPosition"), function()
            if state.deviceMode == "mobile" then syncSegmentIndicator(false) end
        end)
        connect(tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"), updateTabCanvas)
        connect(sidebar:GetPropertyChangedSignal("AbsoluteSize"), function()
            if state.deviceMode ~= "mobile" then updateTabCanvas() end
        end)
        connect(mobileHeader:GetPropertyChangedSignal("AbsoluteSize"), function()
            if state.deviceMode == "mobile" then updateTabCanvas() end
        end)
        updateTabCanvas()


        local function styleMobileTab(tab)
            local button = tab.Button
            local width = math.max(84, math.min(220,
                math.ceil(measureText(tostring(tab.Name or "Tab"), 16, F.Semibold)) + 36))
            tab.Compact = false
            tab._mobileWidth = width
            tab:SetTooltip(tab.Tooltip)
            button.Text = tostring(tab.Name or "Tab")
            button.Size = UDim2.fromOffset(width, 40)
            button.TextSize = 16
            button.ZIndex = 4
            button.BackgroundTransparency = 1
            button.TextXAlignment = Enum.TextXAlignment.Center
            for _, child in ipairs(button:GetChildren()) do
                if child:IsA("ImageLabel") then
                    child.Visible = false
                elseif child:IsA("UIPadding") then
                    child.PaddingLeft = UDim.new(0, 10)
                    child.PaddingRight = UDim.new(0, 10)
                end
            end
            local pagePadding = tab.Page:FindFirstChildOfClass("UIPadding")
            if pagePadding then
                pagePadding.PaddingTop = UDim.new(0, 8)
                pagePadding.PaddingBottom = UDim.new(0, 12)
                pagePadding.PaddingLeft = UDim.new(0, 12)
                pagePadding.PaddingRight = UDim.new(0, 12)
            end
        end

        local function applyMobileLayout()
            Window.SidebarCompacted = false
            header.Visible = false
            mobileHeader.Visible = true
            bodyGroup.Position = UDim2.fromOffset(0, 60)
            bodyGroup.Size = UDim2.new(1, 0, 1, -60)
            sidebar.Visible = false
            sidebarDivider.Visible = false
            if Window.SearchBox then
                local search = Window.SearchContainer
                search.Parent = mobileHeader
                search.Position = UDim2.new(1, -14, .5, 0)
                search.ZIndex = 26
            end
            tabScroller.Parent = mobileHeader
            tabScroller.ZIndex = 25
            tabScroller.BackgroundColor3 = theme.Overlay
            tabScroller.BackgroundTransparency = 0
            tabScroller.ScrollingDirection = Enum.ScrollingDirection.X
            tabScroller.ScrollBarThickness = 0
            tabsHolder.Position = UDim2.fromOffset(4, 4)
            tabLayout.FillDirection = Enum.FillDirection.Horizontal
            tabLayout.Padding = UDim.new(0, 0)
            content.Position = UDim2.fromOffset(0, 0)
            content.Size = UDim2.fromScale(1, 1)
            for _, tab in ipairs(state.tabs) do
                styleMobileTab(tab)
                tab._setActive(tab == state.activeTab)
            end
            updateTabCanvas()
            queueSegmentUpdate()
        end

        local pillTitleText = tostring(config.Title or "Reborn")
        local pillTitleW = rnd(measureText(pillTitleText, 14, F.Semibold))
        local pillRestW = 24 + pillTitleW
        local pillColor = Color3.fromRGB(24, 24, 24)
        local pill = New("TextButton", {
            Name = "MinimizedPill",
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 14),
            Size = UDim2.new(0, pillRestW, 0, GEO.PillH),
            BackgroundColor3 = pillColor,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ClipsDescendants = true,
            Visible = false,
            ZIndex = 40,
            Parent = gui,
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
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.new(0, pillTitleW, 0, 18),
            BackgroundTransparency = 1,
            FontFace = F.Semibold,
            TextSize = 14,
            TextColor3 = Color3.fromRGB(245, 245, 245),
            TextXAlignment = Enum.TextXAlignment.Center,
            Text = pillTitleText,
            Parent = pillContent,
        })
        local morphTitle = New("TextLabel", {
            Name = "MinimizedWindowTitle",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.new(1, -24, 0, 18),
            BackgroundTransparency = 1,
            FontFace = F.Semibold,
            TextSize = 14,
            TextColor3 = Color3.fromRGB(245, 245, 245),
            TextTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = pillTitleText,
            Visible = false,
            Active = false,
            ZIndex = 45,
            Parent = windowFace,
        })
        local pillHint = New("TextLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 22 + pillTitleW, 0.5, 0),
            Size = UDim2.new(0, 0, 0, 15),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = F.Regular,
            TextSize = 13,
            TextColor3 = Color3.fromRGB(245, 245, 245),
            TextTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Center,
            Text = "Click to open",
            Parent = pillContent,
        })
        local pillClear = false
        local pillHoldInput
        local blend = New("NumberValue", { Parent = windowFrame })
        local function paintMorph()
            local amount = blend.Value
            windowFrame.BackgroundColor3 = theme.Surface:Lerp(pillColor, amount)
            windowFrame.BackgroundTransparency = pillClear and .45 * amount or 0
        end
        connect(blend.Changed, paintMorph)
        theme:Watch(windowFrame, paintMorph)
        local function setBlend(amount)
            killTween(blend, "Value")
            blend.Value = amount
            paintMorph()
        end
        local physicalPillTarget = UDim2.new(0.5, 0, 0, 14)
        local pillTarget = physicalPillTarget
        local logicalPillWidth = 0
        local morphingToPill = false
        local hoverGeneration = 0
        local mobilePillPinned
        local mobilePillDragging = false

        local function clampMobilePill(centerX, topY)
            local screen = physicalViewportSize()
            local halfWidth = pillRestW / 2
            local minX = halfWidth
            local maxX = math.max(minX, screen.X - halfWidth)
            local minY = 0
            local maxY = math.max(0, screen.Y - GEO.PillH)
            return Vector2.new(
                rnd(clamp(centerX, minX, maxX)),
                rnd(clamp(topY, minY, maxY))
            )
        end

        local function morphPosition(physicalWidth)
            local viewport = physicalViewportSize()
            local x = (viewport.X * physicalPillTarget.X.Scale + physicalPillTarget.X.Offset
                - physicalWidth / 2) / displayScale
            local y = (viewport.Y * physicalPillTarget.Y.Scale + physicalPillTarget.Y.Offset) / displayScale
            return UDim2.fromOffset(x, y)
        end

        local function applyPillTarget(position)
            if state.deviceMode == "mobile" then
                if mobilePillDragging then return end
                local viewport = physicalViewportSize()
                local center = mobilePillPinned or Vector2.new(
                    viewport.X * position.X.Scale + position.X.Offset,
                    viewport.Y * position.Y.Scale + position.Y.Offset
                )
                if not mobilePillPinned then
                    local topLeft = safeArea()
                    center = Vector2.new(center.X, math.max(center.Y, topLeft.Y + 4))
                end
                center = clampMobilePill(center.X, center.Y)
                if mobilePillPinned then mobilePillPinned = center end
                position = UDim2.fromOffset(center.X, center.Y)
            end
            physicalPillTarget = position
            pillTarget = position
            if pill.Visible then
                if pill.Position ~= position then
                    tween(pill, 0.20, { Position = position }, Enum.EasingStyle.Quint)
                end
            else
                pill.Position = position
                if morphingToPill then
                    tween(windowFrame, 0.20, { Position = morphPosition(pillRestW) }, Enum.EasingStyle.Quint)
                end
            end
        end
        local pillLayout = createPillLayout(parent, gui, physicalViewportSize, GEO.PillH, applyPillTarget)
        local function setPillWidth(width)
            logicalPillWidth = width
            gui:SetAttribute("RebornPillHeight", GEO.PillH)
            if state.deviceMode == "mobile" and mobilePillPinned and width > 0 then
                pillLayout.SetWidth(0)
                if not mobilePillDragging then
                    applyPillTarget(UDim2.fromOffset(mobilePillPinned.X, mobilePillPinned.Y))
                end
            else
                pillLayout.SetWidth(width)
            end
        end
        if camera then
            connect(camera:GetPropertyChangedSignal("ViewportSize"), function()
                pillLayout.Refresh()
                if morphingToPill then
                    tween(windowFrame, 0.20, { Position = morphPosition(pillRestW) }, Enum.EasingStyle.Quint)
                end
            end)
        end

        local function snapPillRest()
            hoverGeneration = hoverGeneration + 1
            killTween(pill, "Size")
            killTween(pillContent, "Size")
            killTween(pillTitle, "Position")
            killTween(pillHint, "TextTransparency")
            killTween(pill, "BackgroundTransparency")
            killTween(pillTitle, "TextTransparency")
            pill.Size = UDim2.new(0, pillRestW, 0, GEO.PillH)
            pillContent.Size = UDim2.new(0, pillRestW, 1, 0)
            pillTitle.Position = UDim2.fromScale(0.5, 0.5)
            pillHint.TextTransparency = 1
            pill.BackgroundTransparency = pillClear and .45 or 0
            pillTitle.TextTransparency = pillClear and .4 or 0
        end

        local function configureMobilePill()
            pillTitleText = "Tap to open"
            pillTitleW = rnd(measureText(pillTitleText, 14, F.Semibold))
            pillRestW = 24 + pillTitleW
            pillTitle.Text = pillTitleText
            morphTitle.Text = pillTitleText
            pillTitle.TextSize = 14
            pillTitle.Size = UDim2.fromOffset(pillTitleW, 18)
            pillHint.Text = ""
            pillHint.Visible = false
            snapPillRest()
        end

        pill.MouseEnter:Connect(function()
            if state.deviceMode == "mobile" then return end
            hoverGeneration = hoverGeneration + 1
            local generation = hoverGeneration
            if not state.min or not pill.Visible or state.destroyed then return end
            local key = Window and Window.ToggleKey or config.ToggleKey
            local hint = key and ("Click or " .. tostring(key) .. " to open") or "Click to open"
            pillHint.Text = hint
            local hintWidth = rnd(measureText(hint, pillHint.TextSize, F.Regular))
            local w = 34 + pillTitleW + hintWidth
            if generation ~= hoverGeneration or not state.min or not pill.Visible or state.destroyed then return end
            setPillWidth(w)
            tween(pill, 0.2, { Size = UDim2.new(0, w, 0, GEO.PillH) }, Enum.EasingStyle.Quint)
            tween(pillContent, 0.2, { Size = UDim2.new(0, w, 1, 0) }, Enum.EasingStyle.Quint)
            tween(pillTitle, 0.2, {
                Position = UDim2.new(0, 12 + pillTitleW / 2, 0.5, 0),
            }, Enum.EasingStyle.Quint)
            tween(pillHint, 0.2, { TextTransparency = pillClear and 0.55 or 0 })
        end)
        pill.MouseLeave:Connect(function()
            if state.deviceMode == "mobile" then return end
            hoverGeneration = hoverGeneration + 1
            if not state.min or not pill.Visible or state.destroyed then return end
            setPillWidth(pillRestW)
            tween(pill, 0.2, { Size = UDim2.new(0, pillRestW, 0, GEO.PillH) }, Enum.EasingStyle.Quint)
            tween(pillContent, 0.2, { Size = UDim2.new(0, pillRestW, 1, 0) }, Enum.EasingStyle.Quint)
            tween(pillTitle, 0.2, {
                Position = UDim2.fromScale(0.5, 0.5),
            }, Enum.EasingStyle.Quint)
            tween(pillHint, 0.2, { TextTransparency = 1 })
        end)

        local toastLayer

        local function beginDrag(input)
            if state.closed or state.min or state.restoring or not inputRouter.IsPointer(input) then return end
            local start = input.Position
            local origin = windowFrame.Position
            if not inputRouter.Begin(windowFrame, input, function(movement)
                killTween(windowFrame, "Position")
                local viewport = viewportSize()
                local delta = (movement.Position - start) / displayScale
                if state.deviceMode == "mobile" then
                    windowFrame.Position = mobilePosition(physicalViewportSize(), W, H,
                        origin.X.Offset + delta.X, origin.Y.Offset + delta.Y)
                else
                    local x = clamp(origin.X.Offset + delta.X, -W + 140, viewport.X - 140)
                    local y = clamp(origin.Y.Offset + delta.Y, 0, viewport.Y - GEO.Header)
                    if state.snap then x, y = state.snap(x, y, viewport) end
                    windowFrame.Position = UDim2.new(0, rnd(x), 0, rnd(y))
                end
            end) then return end
            state.dragged = true
            killTween(windowFrame, "Position")
        end
        dragZone.InputBegan:Connect(beginDrag)

        local popovers = createPopovers(Core, Theme, state, root, windowFrame, connect)
        local closeAllPops = popovers.CloseAll
        local lifecycle = createLifecycle(state, popovers, inputRouter)

        local grip = New("TextButton", {
            Name = "ResizeWindow",
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -4, 1, -4),
            Size = UDim2.new(0, 20, 0, 20),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 25,
            Parent = windowFace,
        })
        local gripIcon = icon(grip, "move-diagonal-2", 13, theme.TextFaint)
        gripIcon.Position = UDim2.new(0.5, -6.5, 0.5, -6.5)
        gripIcon.ZIndex = 26
        grip.MouseEnter:Connect(function()
            tween(gripIcon, 0.12, { ImageColor3 = theme.Text })
        end)
        grip.MouseLeave:Connect(function()
            tween(gripIcon, 0.12, { ImageColor3 = theme.TextFaint })
        end)
        grip.InputBegan:Connect(function(input)
            if state.closed or state.min or state.restoring
                or not inputRouter.IsPointer(input) then return end
            local start = input.Position
            local width = windowFrame.Size.X.Offset
            local height = windowFrame.Size.Y.Offset
            if not inputRouter.Begin(grip, input, function(movement)
                local delta = (movement.Position - start) / displayScale
                local minWidth, minHeight, maxWidth, maxHeight = sizeBounds()
                if state.deviceMode == "mobile" then
                    local inset, edge = safeArea()
                    maxWidth = math.max(2, math.min(GEO.MobileWindowMaxW, lastViewport.X - inset.X - edge.X - 24))
                    maxHeight = math.max(2, math.min(GEO.MobileWindowMaxH, lastViewport.Y - inset.Y - edge.Y - 24))
                    minWidth, minHeight = math.min(300, maxWidth), math.min(210, maxHeight)
                end
                W = math.floor(clamp(width + delta.X, minWidth, maxWidth) / 2) * 2
                H = math.floor(clamp(height + delta.Y, minHeight, maxHeight) / 2) * 2
                windowFrame.Size = UDim2.fromOffset(W, H)
                resizeInterface()
                if state.deviceMode == "mobile" then
                    local pos = windowFrame.Position
                    windowFrame.Position = mobilePosition(lastViewport, W, H, pos.X.Offset, pos.Y.Offset)
                    updateTabCanvas()
                end
            end) then return end
            closeAllPops()
            killTween(windowFrame, "Size")
            killTween(windowFrame, "Position")
            W, H = width, height
        end)

        local morphGeneration = 0
        local headerFade = Core.fade(header)
        local mobileHeaderFade = Core.fade(mobileHeader)
        local bodyFade = Core.fade(bodyGroup)

        local function resetMorphContent()
            headerFade.Reset()
            mobileHeaderFade.Reset()
            bodyFade.Reset()
            killTween(backgroundHost, "GroupTransparency")
            backgroundHost.Visible = true
            backgroundHost.GroupTransparency = 0
            killTween(morphTitle, "TextTransparency")
            morphTitle.Visible = false
            morphTitle.TextTransparency = 1
            header.Visible = state.deviceMode ~= "mobile"
            mobileHeader.Visible = state.deviceMode == "mobile"
            bodyGroup.Visible = true
        end

        local function fadeMorphContent(generation)
            backgroundHost.Visible = true
            local backgroundFade = tween(backgroundHost, 0.10, {
                GroupTransparency = 1,
            }, Enum.EasingStyle.Sine)
            completed(backgroundFade, function()
                if generation == morphGeneration and state.min and not state.destroyed then
                    backgroundHost.Visible = false
                end
            end)
            local function fadePart(part, fade)
                if not part.Visible then return end
                fade.Play(1, 0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, function()
                    if generation == morphGeneration and state.min and not state.destroyed then
                        part.Visible = false
                    end
                end)
            end
            fadePart(header, headerFade)
            fadePart(mobileHeader, mobileHeaderFade)
            fadePart(bodyGroup, bodyFade)
        end

        local function revealMorphContent(generation)
            if generation ~= morphGeneration or state.min or state.closed or state.destroyed then return end
            backgroundHost.GroupTransparency = 0
            backgroundHost.Visible = true
            local function revealPart(part, fade)
                if not part.Visible then fade.Set(1) end
                part.Visible = true
                fade.Play(0, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
            end
            if state.deviceMode == "mobile" then
                revealPart(mobileHeader, mobileHeaderFade)
            else
                revealPart(header, headerFade)
            end
            revealPart(bodyGroup, bodyFade)
        end

        local function setMinimized(m)
            if state.destroyed or state.min == m or state.deviceSelectionPending or state.deviceTransitioning then return end
            if m and state.closed then return end
            morphGeneration = morphGeneration + 1
            local generation = morphGeneration
            pillHoldInput = nil
            local wasRestoring = state.restoring
            state.restoring = not m
            state.min = m
            if state.motion == false or state.animations.ToggleWindow == false then
                morphingToPill = false
                killTween(windowFrame, "Position")
                killTween(windowFrame, "Size")
                setBlend(0)
                setPillWidth(m and pillRestW or 0)
                inputRouter.Cancel()
                closeAllPops()
                if state.listening then state.listening._cancel() end
                if m then
                    state.minPos = { x = windowFrame.Position.X.Offset, y = windowFrame.Position.Y.Offset }
                    snapPillRest()
                    pill.Position = pillTarget
                else
                    resetMorphContent()
                    windowFrame.Size = UDim2.fromOffset(W, H)
                    if state.minPos then windowFrame.Position = UDim2.fromOffset(state.minPos.x, state.minPos.y) end
                end
                state.restoring = false
                windowFrame.Visible, windowFrame.Interactable = not m, not m
                pill.Visible = m
                return
            end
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
                local tw = pillRestW
                setPillWidth(pillRestW)
                killTween(morphTitle, "TextTransparency")
                morphTitle.Visible = false
                morphTitle.TextTransparency = 1
                fadeMorphContent(generation)
                task.delay(0.06, function()
                    if generation ~= morphGeneration or not state.min or state.closed or state.destroyed then return end
                    morphingToPill = true
                    tween(windowFrame, 0.36, { Position = morphPosition(tw) }, Enum.EasingStyle.Quint)
                    local morph = tween(windowFrame, 0.36, {
                        Size = UDim2.fromOffset(tw / displayScale, GEO.PillH / displayScale),
                    }, Enum.EasingStyle.Quint)
                    tween(winCorner, 0.36, { CornerRadius = UDim.new(0, GEO.PillH / 2 / displayScale) }, Enum.EasingStyle.Quint)
                    tween(faceCorner, 0.36, { CornerRadius = UDim.new(0, GEO.PillH / 2 / displayScale) }, Enum.EasingStyle.Quint)
                    tween(blend, .27, { Value = 1 }, Enum.EasingStyle.Quart)
                    task.delay(0.14, function()
                        if generation ~= morphGeneration or not state.min
                            or state.closed or state.destroyed or not windowFrame.Parent then return end
                        morphTitle.Text = pillTitleText
                        morphTitle.TextSize = 14 / displayScale
                        morphTitle.Size = UDim2.new(1, -24 / displayScale, 0, 18 / displayScale)
                        morphTitle.Visible = true
                        tween(morphTitle, 0.14, {
                            TextTransparency = pillClear and 0.4 or 0,
                        }, Enum.EasingStyle.Sine)
                    end)
                    completed(morph, function()
                        if generation == morphGeneration and state.min and not state.destroyed and windowFrame.Parent then
                            morphingToPill = false
                            header.Visible = false
                            mobileHeader.Visible = false
                            bodyGroup.Visible = false
                            headerFade.Reset()
                            mobileHeaderFade.Reset()
                            bodyFade.Reset()
                            local center = windowFrame.Position.X.Offset + windowFrame.Size.X.Offset / 2
                            local y = windowFrame.Position.Y.Offset
                            killTween(windowFrame, "Position")
                            setBlend(1)
                            snapPillRest()
                            pill.Position = UDim2.new(0.5,
                                center * displayScale - physicalViewportSize().X / 2,
                                0, y * displayScale)
                            pill.Visible = true
                            windowFrame.Visible = false
                            morphTitle.Visible = false
                            if pill.Position ~= pillTarget then
                                tween(pill, 0.20, { Position = pillTarget }, Enum.EasingStyle.Quint)
                            end
                        end
                    end)
                end)
            else
                windowFrame.Interactable = false
                local revealNow = windowFrame.Visible and (header.Visible or mobileHeader.Visible)
                    and bodyGroup.Visible and windowFrame.Size.Y.Offset >= H * 0.65
                if not revealNow then
                    header.Visible = false
                    mobileHeader.Visible = false
                    bodyGroup.Visible = false
                    headerFade.Reset()
                    mobileHeaderFade.Reset()
                    bodyFade.Reset()
                end
                minIcon.Visible = true
                plusIcon.Visible = false
                killTween(backgroundHost, "GroupTransparency")
                backgroundHost.Visible = false
                backgroundHost.GroupTransparency = 1
                killTween(morphTitle, "TextTransparency")
                morphTitle.Visible = false
                morphTitle.TextTransparency = 1
                killTween(windowFrame, "Position")
                killTween(windowFrame, "Size")
                local v = viewportSize()
                morphingToPill = false
                if not windowFrame.Visible then
                    setBlend(1)
                    local tw = pill.Size.X.Offset / displayScale
                    local screen = physicalViewportSize()
                    local center = (screen.X * pill.Position.X.Scale
                        + pill.Position.X.Offset) / displayScale
                    local top = (screen.Y * pill.Position.Y.Scale
                        + pill.Position.Y.Offset) / displayScale
                    windowFrame.Position = UDim2.fromOffset(center - tw / 2, top)
                    windowFrame.Size = UDim2.fromOffset(tw, GEO.PillH / displayScale)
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
                tween(blend, .23, { Value = 0 }, Enum.EasingStyle.Quart)
                completed(restore, function()
                    if generation ~= morphGeneration or state.destroyed or state.closed or state.min then return end
                    if state.deviceMode == "mobile" then
                        killTween(winCorner, "CornerRadius")
                        killTween(faceCorner, "CornerRadius")
                        winCorner.CornerRadius = UDim.new(0, GEO.WindowRadius)
                        faceCorner.CornerRadius = UDim.new(0, GEO.WindowRadius)
                        killTween(morphTitle, "TextTransparency")
                        morphTitle.Visible = false
                        morphTitle.TextTransparency = 1
                        windowFrame.Size = UDim2.fromOffset(W, H)
                        windowFrame.Position = UDim2.fromOffset(tx, ty)
                        task.defer(function()
                            if generation ~= morphGeneration or state.destroyed or state.closed or state.min then return end
                            revealMorphContent(generation)
                        end)
                        task.delay(0.18, function()
                            if generation ~= morphGeneration or state.destroyed or state.closed or state.min then return end
                            state.restoring = false
                            resetMorphContent()
                            grip.Visible = true
                            windowFrame.Interactable = true
                            refreshDisplay()
                        end)
                    else
                        revealMorphContent(generation)
                        task.delay(0.18, function()
                            if generation ~= morphGeneration or state.destroyed or state.closed or state.min then return end
                            state.restoring = false
                            resetMorphContent()
                            grip.Visible = true
                            windowFrame.Interactable = true
                            refreshDisplay()
                        end)
                    end
                end)
            end
        end

        local function closeWindow()
            if state.closed or state.destroyed or state.deviceSelectionPending or state.deviceTransitioning then return end
            if config.DestroyOnClose then
                Window:Destroy()
                return
            end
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
                setBlend(0)
                killTween(winCorner, "CornerRadius")
                killTween(faceCorner, "CornerRadius")
                windowFrame.Size = UDim2.new(0, W, 0, H)
                winCorner.CornerRadius = UDim.new(0, GEO.WindowRadius)
                faceCorner.CornerRadius = UDim.new(0, GEO.WindowRadius)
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

        local pillHoldFired = false
        pill.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1
                and input.UserInputType ~= Enum.UserInputType.Touch then return end
            if not state.min or state.closed or state.destroyed then return end
            pillHoldFired = false
            local hold = { input = input }
            pillHoldInput = hold

            if state.deviceMode == "mobile" then
                local start = input.Position
                local viewport = physicalViewportSize()
                local origin = Vector2.new(
                    viewport.X * pill.Position.X.Scale + pill.Position.X.Offset,
                    viewport.Y * pill.Position.Y.Scale + pill.Position.Y.Offset
                )
                local moved = false
                inputRouter.Begin(pill, input, function(movement)
                    if not state.min or state.destroyed then return end
                    local delta = movement.Position - start
                    if not moved and delta.Magnitude < 8 then return end
                    if not moved then
                        moved = true
                        pillHoldInput = nil
                        pillHoldFired = true
                        mobilePillDragging = true
                        mobilePillPinned = origin
                        killTween(pill, "Position")
                        pillLayout.SetWidth(0)
                    end
                    mobilePillPinned = clampMobilePill(origin.X + delta.X, origin.Y + delta.Y)
                    pill.Position = UDim2.fromOffset(mobilePillPinned.X, mobilePillPinned.Y)
                end, function()
                    if not moved then return end
                    pillHoldFired = true
                    mobilePillDragging = false
                    if not state.destroyed and state.min and mobilePillPinned then
                        mobilePillPinned = clampMobilePill(
                            mobilePillPinned.X, mobilePillPinned.Y)
                        physicalPillTarget = UDim2.fromOffset(
                            mobilePillPinned.X, mobilePillPinned.Y)
                        pillTarget = physicalPillTarget
                        pill.Position = physicalPillTarget
                    end
                end)
            end

            task.delay(3, function()
                if hold ~= pillHoldInput or not state.min or not pill.Visible or state.closed or state.destroyed then return end
                pillHoldInput = nil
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
        end)
        inputRouter.OnEnded(function(input)
            local pressed = pillHoldInput and pillHoldInput.input
            if input == pressed or pressed and input.UserInputType == Enum.UserInputType.MouseButton1
                and pressed.UserInputType == Enum.UserInputType.MouseButton1 then
                pillHoldInput = nil
            end
        end)
        connect(UserInputService.WindowFocusReleased, function() pillHoldInput = nil end)
        pill.Activated:Connect(function()
            if not pillHoldFired and not mobilePillDragging then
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
                    refreshDisplay()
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
                    BackgroundColor3 = theme:Slot("Overlay"),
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
                    TextColor3 = theme:Slot("Text"),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Text = "Close UI",
                    Parent = cardFace,
                })
                New("TextLabel", {
                    Position = UDim2.new(0, 20, 0, 44),
                    Size = UDim2.new(1, -40, 0, 40),
                    BackgroundTransparency = 1,
                    FontFace = F.Regular,
                    TextSize = 14,
                    TextColor3 = theme:Slot("TextMuted"),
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
                    BackgroundColor3 = theme:Slot("Surface"),
                    BackgroundTransparency = 0,
                    Text = "Cancel",
                    FontFace = F.Semibold,
                    TextSize = 14,
                    TextColor3 = theme:Slot("TextMuted"),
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
                    TextSize = 14,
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

        local mobileLastTapTime = 0
        local mobileLastTapPosition
        local mobileGestureGeneration = 0
        mobileDragZone.InputBegan:Connect(function(input)
            if state.deviceMode ~= "mobile" or state.destroyed or state.closed
                or state.min or state.restoring or state.deviceTransitioning
                or confirmActive or not inputRouter.IsPointer(input) then return end
            if tabScroller.Parent == mobileHeader and tabScroller.Visible then
                local position = tabScroller.AbsolutePosition
                local size = tabScroller.AbsoluteSize
                if input.Position.X >= position.X and input.Position.X <= position.X + size.X
                    and input.Position.Y >= position.Y
                    and input.Position.Y <= position.Y + size.Y then return end
            end
            local startingPoint = input.Position
            local startingPosition = windowFrame.Position
            local moved = false
            local held = false

            if not inputRouter.Begin(mobileDragZone, input, function(movement)
                local delta = movement.Position - startingPoint
                if not moved and delta.Magnitude < 9 then return end
                if not moved then
                    moved = true
                    mobileGestureGeneration = mobileGestureGeneration + 1
                    mobileLastTapTime = 0
                    mobileLastTapPosition = nil
                    state.dragged = true
                    killTween(windowFrame, "Position")
                end
                windowFrame.Position = mobilePosition(physicalViewportSize(), W, H,
                    startingPosition.X.Offset + delta.X / displayScale,
                    startingPosition.Y.Offset + delta.Y / displayScale)
            end, function()
                mobileGestureGeneration = mobileGestureGeneration + 1
                if moved or held or state.destroyed or state.closed or state.min
                    or confirmActive then return end
                local now = os.clock()
                if mobileLastTapPosition and now - mobileLastTapTime <= 0.34
                    and (startingPoint - mobileLastTapPosition).Magnitude <= 28 then
                    mobileLastTapTime = 0
                    mobileLastTapPosition = nil
                    setMinimized(true)
                else
                    mobileLastTapTime = now
                    mobileLastTapPosition = startingPoint
                end
            end) then return end

            mobileGestureGeneration = mobileGestureGeneration + 1
            local generation = mobileGestureGeneration
            task.delay(0.7, function()
                if generation ~= mobileGestureGeneration or moved or held
                    or state.destroyed or state.closed or state.min
                    or state.deviceMode ~= "mobile" or confirmActive then return end
                held = true
                mobileLastTapTime = 0
                mobileLastTapPosition = nil
                showConfirm()
            end)
        end)
        connect(UserInputService.WindowFocusReleased, function()
            mobileGestureGeneration = mobileGestureGeneration + 1
            mobileLastTapTime = 0
            mobileLastTapPosition = nil
        end)

        local context = createComponentContext(Core, Theme, Icons, Components, state, theme, inputRouter, lifecycle, popovers, backgroundHost)
        if config.Background ~= nil then context.background:Configure(config.Background) end

        local addTab = createNavigation(context, tabsHolder, content, popovers)

        state.onTabSelected = function(tab)
            Window.ActiveTab = tab
            tab:UpdateTabInfo()
            syncSegmentIndicator(true)
            if state.deviceMode ~= "mobile" then
                if tabScroller.ScrollingEnabled then
                    local scale = math.max(.01, state.scale)
                    local top = (tab.Button.AbsolutePosition.Y - tabsHolder.AbsolutePosition.Y) / scale
                    local height = tabScroller.AbsoluteSize.Y / scale
                    local lower = top + tab.Button.AbsoluteSize.Y / scale - height
                    local current = tabScroller.CanvasPosition.Y
                    local goal = clamp(current, math.min(lower, top), top)
                    goal = clamp(goal, 0, math.max(0, tabScroller.CanvasSize.Y.Offset - height))
                    killTween(tabScroller, "CanvasPosition")
                    if state.motion == false then tabScroller.CanvasPosition = Vector2.new(0, goal)
                    elseif math.abs(goal - current) > 1 then
                        tween(tabScroller, .18, { CanvasPosition = Vector2.new(0, goal) })
                    end
                end
                return
            end
            local x, width = tabGeometry(tab)
            if not x then return end
            local visibleWidth = tabScroller.AbsoluteSize.X / math.max(0.01, state.scale)
            local current = tabScroller.CanvasPosition.X
            local target = current
            if x < current + 4 then
                target = x - 4
            elseif x + width > current + visibleWidth - 4 then
                target = x + width - visibleWidth + 4
            end
            target = clamp(target, 0,
                math.max(0, tabScroller.CanvasSize.X.Offset - visibleWidth))
            if math.abs(target - current) > 1 then
                tween(tabScroller, 0.30, {
                    CanvasPosition = Vector2.new(target, 0),
                }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
            end
        end

        local segmentDragInput
        local segmentDragOrigin
        local segmentDragOffset
        local segmentDragCenter
        local segmentDragMoved = false
        local segmentPreviewTab

        local function nearestSegment(center)
            local closest, nearestDistance
            for _, tab in ipairs(state.tabs) do
                local x, width = tabGeometry(tab)
                if x and width > 0 then
                    local distance = math.abs(x + width / 2 - center)
                    if not nearestDistance or distance < nearestDistance then
                        closest, nearestDistance = tab, distance
                    end
                end
            end
            return closest
        end

        local function segmentPosition(input)
            return (input.Position.X - tabScroller.AbsolutePosition.X)
                / math.max(0.01, state.scale) + tabScroller.CanvasPosition.X
        end

        local function segmentWidthAt(center)
            local previousCenter
            local previousWidth
            for _, tab in ipairs(state.tabs) do
                local x, width = tabGeometry(tab)
                if x and width > 0 then
                    local midpoint = x + width / 2
                    if previousCenter and center <= midpoint then
                        local distance = math.max(1, midpoint - previousCenter)
                        local progress = clamp((center - previousCenter) / distance, 0, 1)
                        return previousWidth + (width - previousWidth) * progress
                    end
                    previousCenter, previousWidth = midpoint, width
                end
            end
            return previousWidth or 0
        end

        state.onMobileSegmentPress = function(tab, input)
            if state.deviceMode ~= "mobile" or state.deviceTransitioning
                or state.closed or state.min or state.destroyed
                or tab ~= state.activeTab or segmentDragInput
                or tabScroller.ScrollingEnabled then return end
            if input.UserInputType ~= Enum.UserInputType.Touch
                and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
            local x, width = tabGeometry(tab)
            if not x or width <= 0 then return end
            segmentDragInput = input
            segmentDragOrigin = input.Position.X
            segmentDragOffset = segmentPosition(input) - (x + width / 2)
            segmentDragCenter = x + width / 2
            segmentDragMoved = false
            segmentPreviewTab = tab
            tabScroller.ScrollingEnabled = false
        end

        local function segmentMove(input)
            if not segmentDragInput or state.deviceMode ~= "mobile" then return end
            if segmentDragInput.UserInputType == Enum.UserInputType.Touch then
                if input ~= segmentDragInput then return end
            elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
                return
            end
            if not segmentDragMoved
                and math.abs(input.Position.X - segmentDragOrigin) <= 6 then return end
            segmentDragMoved = true
            state.mobileSegmentDragging = true
            segmentTargetX, segmentTargetWidth = nil, nil
            killTween(segmentIndicator, "Position")
            killTween(segmentIndicator, "Size")

            local first = state.tabs[1]
            local last = state.tabs[#state.tabs]
            local firstX, firstWidth = tabGeometry(first)
            local lastX, lastWidth = tabGeometry(last)
            if not firstX or not lastX then return end
            local desired = segmentPosition(input) - segmentDragOffset
            segmentDragCenter = clamp(desired,
                firstX + firstWidth / 2, lastX + lastWidth / 2)
            local nearest = nearestSegment(segmentDragCenter)
            if not nearest then return end
            local width = segmentWidthAt(segmentDragCenter)
            segmentIndicator.Position = UDim2.fromOffset(rnd(segmentDragCenter - width / 2), 4)
            segmentIndicator.Size = UDim2.fromOffset(rnd(width), 40)
            if nearest ~= segmentPreviewTab then
                segmentPreviewTab = nearest
                for _, item in ipairs(state.tabs) do
                    item._setActive(item == nearest)
                end
            end
        end

        local function endSegmentDrag(input)
            if not segmentDragInput then return end
            local original = segmentDragInput
            if original.UserInputType == Enum.UserInputType.Touch then
                if input ~= original then return end
            elseif input.UserInputType ~= Enum.UserInputType.MouseButton1 then
                return
            end
            local moved = segmentDragMoved
            local selected = moved and nearestSegment(segmentDragCenter) or state.activeTab
            segmentDragInput = nil
            segmentDragOrigin = nil
            segmentDragOffset = nil
            segmentDragMoved = false
            segmentPreviewTab = nil
            state.mobileSegmentDragging = false
            segmentTargetX, segmentTargetWidth = nil, nil
            tabScroller.ScrollingEnabled = tabScroller.CanvasSize.X.Offset >
                tabScroller.Size.X.Offset + 0.5
            if moved then
                state.mobileSuppressTabActivation = true
                task.delay(0.1, function()
                    state.mobileSuppressTabActivation = false
                end)
            end
            if moved and selected and selected ~= state.activeTab then
                selected:Select()
            else
                for _, item in ipairs(state.tabs) do
                    item._setActive(item == state.activeTab)
                end
                syncSegmentIndicator(moved)
            end
        end

        connect(UserInputService.InputChanged, segmentMove)
        connect(UserInputService.InputEnded, endSegmentDrag)
        connect(UserInputService.WindowFocusReleased, function()
            if not segmentDragInput then return end
            segmentDragInput = nil
            segmentDragMoved = false
            segmentPreviewTab = nil
            state.mobileSegmentDragging = false
            segmentTargetX, segmentTargetWidth = nil, nil
            tabScroller.ScrollingEnabled = tabScroller.CanvasSize.X.Offset >
                tabScroller.Size.X.Offset + 0.5
            for _, tab in ipairs(state.tabs) do
                tab._setActive(tab == state.activeTab)
            end
            syncSegmentIndicator(true)
        end)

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
            MainFrame = windowFrame,
            Tabs = state.tabs,
        }

        local function fitWindow(viewport)
            if state.deviceMode == "mobile" then
                W, H = mobileDimensions(viewport)
            else
                local maxWidth = math.min(GEO.WindowMaxW, viewport.X * 0.96)
                local maxHeight = math.min(GEO.WindowMaxH, viewport.Y * 0.88)
                W = math.min(W, math.max(2, math.floor(maxWidth / 2) * 2))
                H = math.min(H, math.max(2, math.floor(maxHeight / 2) * 2))
            end
            if not state.min then windowFrame.Size = UDim2.fromOffset(W, H) end
            resizeInterface()
        end

        local function repositionWindow(viewport, previous)
            local saved = state.min and state.minPos
            local x, y
            if state.dragged then
                x = saved and saved.x or windowFrame.Position.X.Offset
                y = saved and saved.y or windowFrame.Position.Y.Offset
            end
            local position
            if state.deviceMode == "mobile" then
                position = mobilePosition(viewport, W, H, x, y)
            else
                local function place(coord, size, before, after)
                    local fraction = coord and (coord + size / 2) / math.max(1, before) or 0.5
                    return rnd(clamp(fraction * after - size / 2, 0, math.max(0, after - size)))
                end
                position = UDim2.fromOffset(place(x, W, previous.X, viewport.X), place(y, H, previous.Y, viewport.Y))
            end
            if saved then
                saved.x, saved.y = position.X.Offset, position.Y.Offset
            else
                killTween(windowFrame, "Position")
                windowFrame.Position = position
            end
        end

        local refreshPending = false
        refreshDisplay = function(force)
            if state.destroyed or state.deviceTransitioning then return end
            if state.restoring or (state.min and not pill.Visible) then
                if not refreshPending then
                    refreshPending = true
                    task.delay(0.4, function()
                        refreshPending = false
                        refreshDisplay(force)
                    end)
                end
                return
            end
            local physical = physicalViewportSize()
            local nextScale = state.deviceMode == "mobile" and 1
                or state.dpi or (autoScale and fitScale(physical, designWidth, designHeight) or 1)
            if not force and physical == lastViewport and nextScale == displayScale then return end
            local previousViewport = lastViewport / displayScale
            lastViewport = physical
            inputRouter.Cancel()
            closeAllPops()
            hideTip()
            displayScale = nextScale
            state.rootScale = nextScale
            root.Size = UDim2.fromScale(1 / displayScale, 1 / displayScale)
            scaler.Scale = displayScale
            local viewport = physical / displayScale
            fitWindow(viewport)
            repositionWindow(viewport, previousViewport)
            updateTabCanvas()
            if state.deviceMode == "mobile" then
                for _, kb in ipairs(state.keybinds) do
                    if kb._refreshMobileButton then kb._refreshMobileButton() end
                end
            end
            setPillWidth(logicalPillWidth)
            if state.min then
                pillLayout.Refresh()
                applyPillTarget(physicalPillTarget)
            end
        end

        function Window:Appearance(profile)
            local storage = Components.ProfileStore.Open(Reborn._configs, "reborn-backgrounds", Components.Media.Runtime)
            return Components.Appearance(self, profile, storage, Core.HttpService, context)
        end

        function Window:AddCleanup(fn)
            assert(type(fn) == "function", "Expected a cleanup function")
            state.cleanups = state.cleanups or {}
            table.insert(state.cleanups, fn)
        end

        function Window:Tab(name, iconName, description, order)
            local info = type(name) == "table" and name or {}
            local tab = addTab(info.Name or info.Title or info.Text or type(name) == "string" and name or "Tab", info.Icon or iconName)
            tab.Window, tab.Container = self, tab.Page
            if info.Order or order then tab:SetOrder(info.Order or order) end
            tab.Description = info.Description or description
            tab:SetTooltip(info.Tooltip)
            if state.activeTab == tab then
                self.ActiveTab = tab
                tab:UpdateTabInfo()
            end
            if info.Visible == false then tab:SetVisible(false) end
            if self:IsSidebarCompacted() then self:SetCompact(true) end
            if state.deviceMode == "mobile" then
                styleMobileTab(tab)
                tab._setActive(tab == state.activeTab)
                updateTabCanvas()
            end
            return tab
        end

        function Window:SetDPIScale(value)
            local scale = tonumber(value)
            state.dpi = scale and math.clamp(scale > 5 and scale / 100 or scale, 0.5, 2.5)
            refreshDisplay(true)
        end
        function Window:IsVisible()
            return not state.destroyed and not state.closed and not state.min and not state.deviceSelectionPending
        end
        function Window:SetAutoScale(enabled)
            local nextEnabled = enabled == true
            if autoScale == nextEnabled then return end
            autoScale = nextEnabled
            refreshDisplay(true)
        end

        function Window:Notify(a, b)
            local cfg = normNotify(a, b)
            if state.destroyed or not Reborn.NotificationsEnabled then return end
            if not toastLayer then
                toastLayer = buildToastLayer(root, theme, function() return displayScale end)
            end
            toastLayer.SetSide(self.NotifySide or Reborn.NotifySide)
            return toastLayer.Notify(cfg)
        end

        function Window:SetNotifySide(side)
            self.NotifySide = side
            if toastLayer then toastLayer.SetSide(side) end
        end

        function Window:Search(q)
            self.SearchText = tostring(q or "")
            if self.SearchBox and self.SearchBox.Text ~= self.SearchText then
                self.SearchBox.Text = self.SearchText
            end
            applyFilter(q)
            if self.SearchText == "" then
                if state.beforeSearch and not state.beforeSearch.Destroyed then state.beforeSearch:Select() end
                state.beforeSearch = nil
            else
                state.beforeSearch = state.beforeSearch or state.activeTab
                for _, section in ipairs(state.sections) do
                    if section.Frame.Visible and not section.PoppedOut and section._tab and section._tab.Button.Visible then
                        section._tab:Select()
                        section._tab._scroller.CanvasPosition = Vector2.zero
                        break
                    end
                end
            end
        end

        function Window:UpdateDependencyBoxes()
            for _, item in ipairs(table.clone(state.elements)) do
                if item.kind == "Group" and item.el.Update and not item.destroyed then item.el:Update() end
            end
        end
        function Window:UpdateNotificationPositions(snap)
            if toastLayer then toastLayer.Relayout(not snap) end
        end
        function Window:SetTheme(value) return theme:Set(value) end

        function Window:SetBackground(options)
            context.background:Configure(options)
            return context.background
        end

        function Window:Background(options)
            return self:SetBackground(options)
        end

        function Window:SetTitle(text)
            Window.Title = tostring(text or "")
            titleLbl.Text = Window.Title
            mobileTitle.Text = Window.Title
            if state.deviceSelectionPending then
                local title = gui:FindFirstChild("DeviceTitle", true)
                if title then title.Text = Window.Title end
            end
            if state.deviceMode == "mobile" then updateTabCanvas() end
        end

        attachConfig(Reborn, Core, Window, state, config, context, Components)

        function Window:SetVisible(v)
            if v then
                if state.min then setMinimized(false) else reopen() end
            else
                closeWindow()
            end
        end

        function Window:Toggle(value)
            if value ~= nil then
                if value == self:IsVisible() then return end
                if not value then setMinimized(true) return end
            end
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
            if state.flushConfig then state.flushConfig() end
            state.destroyed = true
            for _, fn in ipairs(state.cleanups or {}) do pcall(fn) end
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
            state.refreshKeys = nil
            state.onMobileSegmentPress = nil
            state.onTabSelected = nil
            segmentDragInput = nil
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

        connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
            refreshDisplay()
            pillLayout.Refresh()
        end)
        refreshDisplay()
        killTween(windowFrame, "Position")
        recenter()
        windowFrame.Visible = false
        windowFrame.Interactable = false

        if state.titleIcon then state.titleIcon.OnLoad = updateTabCanvas end
        local deviceSelector, desktopOption, mobileOption, selectorCard, selectorScale,
            selectorContent, selectorOutline, selectorCorner, lockSelectorFit =
            createDeviceSelector(gui, theme, physicalViewportSize, connect, Window, state.titleIcon, state, content)

        local function selectDevice(mode)
            if state.destroyed or state.deviceTransitioning or not deviceSelector.Parent then return end
            state.deviceSelectionPending = false
            state.deviceTransitioning = true
            state.deviceMode = mode
            Window.DeviceMode = mode
            desktopOption.Interactable = false
            mobileOption.Interactable = false
            deviceSelector.Interactable = false
            deviceSelector.Active = false
            lockSelectorFit()

            local finished = false
            local interfaceFade
            local function finishSelection(recover)
                if finished or state.destroyed or not windowFrame.Parent then return end
                finished = true
                if recover and interfaceFade then interfaceFade.Reset() end
                if deviceSelector.Parent then deviceSelector:Destroy() end
                windowFrame.Visible = true
                windowFrame.Interactable = true
                state.deviceTransitioning = false
                state.mobileControlsReady = state.deviceMode == "mobile"
                for _, kb in ipairs(state.keybinds) do
                    if kb._setMobileMode then kb._setMobileMode() end
                end
                refreshDisplay(true)
                grip.Visible = true
                if mode == "desktop" and config.Position and not config.Center then
                    local p = config.Position
                    local size = viewportSize()
                    windowFrame.Position = UDim2.fromOffset(p.X.Scale * size.X + p.X.Offset, p.Y.Scale * size.Y + p.Y.Offset)
                    state.dragged = true
                end
                if config.AutoShow == false then setMinimized(true) end
            end

            task.delay(1.65, function()
                finishSelection(true)
            end)

            if mode == "mobile" then
                local ready, failure = pcall(function()
                    displayScale = 1
                    root.Size = UDim2.fromScale(1, 1)
                    scaler.Scale = 1
                    lastViewport = physicalViewportSize()
                    W, H = mobileDimensions(lastViewport)
                    windowFrame.Size = UDim2.fromOffset(W, H)
                    resizeInterface()
                    applyMobileLayout()
                    configureMobilePill()
                    grip.Visible = true
                    windowFrame.Position = mobilePosition(lastViewport, W, H)
                    resetMorphContent()
                end)
                if not ready then
                    warn("[Reborn] Mobile initialization failed: " .. tostring(failure))
                    finishSelection(true)
                    return
                end
            end

            if inheritedMode then
                finishSelection(false)
                return
            end
            local selectorFade = Core.fade(selectorContent)
            selectorFade.Play(1, 0.23, Enum.EasingStyle.Quad,
                Enum.EasingDirection.InOut, function()
                    if finished or state.destroyed or not deviceSelector.Parent then return end
                    selectorContent.Visible = false

                    local physicalSize = Vector2.new(W, H) * displayScale
                    local position = windowFrame.Position
                    local targetCenter = Vector2.new(
                        (position.X.Offset + W / 2) * displayScale,
                        (position.Y.Offset + H / 2) * displayScale
                    )
                    local scale = math.max(0.01, selectorScale.Scale)
                    local targetSize = UDim2.fromOffset(
                        physicalSize.X / scale, physicalSize.Y / scale
                    )

                    tween(selectorOutline, 0.55, { Transparency = 1 },
                        Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
                    tween(selectorCorner, 0.78, {
                        CornerRadius = UDim.new(0, GEO.WindowRadius * displayScale / scale),
                    }, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)

                    local morph = tween(selectorCard, 0.78, {
                        Position = UDim2.fromOffset(targetCenter.X, targetCenter.Y),
                        Size = targetSize,
                    }, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)

                    completed(morph, function()
                        if finished or state.destroyed or not deviceSelector.Parent then return end
                        interfaceFade = Core.fade(interfaceLayer)
                        interfaceFade.Set(1)
                        windowFrame.Visible = true
                        windowFrame.Interactable = false
                        deviceSelector:Destroy()
                        interfaceFade.Play(0, 0.3, Enum.EasingStyle.Sine,
                            Enum.EasingDirection.Out, function()
                                finishSelection(false)
                            end)
                    end)
                end)
        end

        desktopOption.Activated:Connect(function()
            selectDevice("desktop")
        end)
        mobileOption.Activated:Connect(function()
            selectDevice("mobile")
        end)

        context.root, context.owner, context.tipHover = root, Window, tipHover
        Components.Cursor(Window, context, config)
        Components.Panels(Window, context, root)
        Components.Dialogs(Window, context, root)
        Components.WindowTools(Window, context, {
            root = root, sidebar = sidebar, tabs = tabScroller, content = content, title = titleLbl,
            divider = sidebarDivider, order = gui.DisplayOrder, corners = { winCorner, faceCorner },
        }, config)
        Window.AddTab = Window.Tab
        function Window:AddCustomTab(...)
            local tab = self:Tab(...)
            tab.IsCustomTab = true
            tab._pageList:Destroy()
            tab.Page.AutomaticSize = Enum.AutomaticSize.None
            tab.Page.Size = UDim2.fromScale(1, 1)
            return tab
        end
        function Window:AddKeyTab(name, icon, description, order)
            local tab = self:Tab(name or "Key", icon or "key", description, order)
            local width = math.clamp(type(name) == "table" and tonumber(name.MaxWidth) or 320, 216, 520)
            tab.IsKeyTab, tab.Rows, tab._tab = true, tab.Page, tab
            context.install(tab)
            tab.Page.AnchorPoint = Vector2.new(0.5, 0)
            local function center()
                local free = tab._scroller.AbsoluteSize.Y - tab.Page.AbsoluteSize.Y
                local y = math.max(0, math.floor(free / (2 * state.scale)))
                tab.Page.Position = UDim2.new(0.5, 0, 0, y)
            end
            tab.Page:GetPropertyChangedSignal("AbsoluteSize"):Connect(center)
            tab._scroller:GetPropertyChangedSignal("AbsoluteSize"):Connect(center)
            center()
            tab._pageList.Padding = UDim.new(0, 10)
            New("UISizeConstraint", {
                MaxSize = Vector2.new(width + GEO.ContentPadS * 2, math.huge), Parent = tab.Page,
            })
            return tab
        end
        local keys = Window:KeybindMenu()
        keys:SetVisible(false)
        self.KeybindMenu, self.KeybindFrame = keys, keys.Frame
        Window.ChangeTitle = Window.SetTitle
        Window.OnUnload = Window.AddCleanup
        self.Window, self.Toggles, self.Options, self.Cursor = Window, state.toggles, Window.Controls, Window.Cursor
        Window:AddCleanup(function()
            if self.Window ~= Window then return end
            local previous = self._windows[#self._windows - 1]
            self.Window = previous
            self.Options = previous and previous.Controls or {}
            self.Toggles = previous and previous.Toggles or {}
            self.Cursor = previous and previous.Cursor
            self.KeybindMenu = previous and previous.KeybindPanel
            self.KeybindFrame = self.KeybindMenu and self.KeybindMenu.Frame
        end)
        function Window:Tooltip(host, text)
            local options = { Tooltip = text }
            tipHover(host, options, { host })
            function options:Set(value) self.Tooltip = value end
            function options:Destroy() self.Tooltip = nil hideTip() end
            return options
        end
        gui.Destroying:Connect(cleanup)
        table.insert(Reborn._windows, Window)
        if inheritedMode == "mobile" or inheritedMode == "desktop" then selectDevice(inheritedMode) end
        return Window
    end
end
