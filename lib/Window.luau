return function(
    reborn,
    core,
    themeModule,
    icons,
    notifications,
    components,
    attachConfig,
    createNavigation,
    createPopovers,
    createLifecycle,
    createInput,
    createComponentContext,
    bindKeybinds,
    createTooltip,
    createPillLayout,
    createWindowTabs,
    createWindowChrome
)
    local fonts = themeModule.Fonts
    local geometry = themeModule.Geometry
    local icon = icons.Create
    local buildToastLayer = notifications.Build
    local normNotify = notifications.Normalize
    local UserInputService = core.UserInputService
    local rnd = core.rnd
    local clamp = core.clamp
    local createInstance = core.New
    local corner = core.corner
    local list = core.list
    local tween = core.tween
    local killTween = core.killTween
    local completed = core.completed
    local measureText = core.measureText
    local resolveParent = core.resolveParent
    local randomName = core.randomName
    local nextOrder = core.nextOrder
    local protectGui = core.protectGui

    local chrome = createWindowChrome(core, themeModule, icons)
    local captions = chrome.Captions

    local createDeviceSelector = components.DeviceSelector(core, themeModule, icon, captions)

    function reborn:CreateWindow(config, previous)
        config = table.clone(config or {})
        local inheritedMode = previous and table.find(reborn._windows, previous) and previous.DeviceMode

        if typeof(config.Size) == "UDim2" then
            config.Size = Vector2.new(config.Size.X.Offset, config.Size.Y.Offset)
        end
        local theme = themeModule.Create(config.Theme)

        local parent, viaHidden = resolveParent(config)

        local gui = createInstance("ScreenGui", {
            Name = randomName(),
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            DisplayOrder = nextOrder(),
        })
        gui:SetAttribute("RebornPillOrder", 0)
        gui:SetAttribute("RebornPillWidth", 0)
        if not viaHidden then
            protectGui(gui)
        end
        gui.Parent = parent

        local connections = {}

        local function connect(signal, callback)
            local connection = signal:Connect(callback)
            table.insert(connections, connection)
            return connection
        end

        local inputRouter = createInput(UserInputService, connect)

        local camera = workspace.CurrentCamera or workspace:FindFirstChildOfClass("Camera")
        local autoScale = config.AutoScale == true
        local refreshDisplay = function() end
        local minimumLogicalWidth = geometry.Sidebar
            + 1
            + geometry.ContentPadS * 2
            + math.max(
                geometry.FieldW * 2 + geometry.GridGap,
                geometry.FieldW + geometry.RowPad * 2 + geometry.ControlGap
            )
        local minimumLogicalHeight = geometry.Header
            + geometry.ContentPadT
            + geometry.ContentPadB
            + 2
                * (geometry.SectionHeadH + geometry.SectionHeadGap + geometry.SliderH + geometry.RowH + geometry.RowGap)
        local designWidth =
            clamp(config.Size and config.Size.X or geometry.WindowMaxW, minimumLogicalWidth, geometry.WindowMaxW)
        local designHeight =
            clamp(config.Size and config.Size.Y or geometry.WindowMaxH, minimumLogicalHeight, geometry.WindowMaxH)

        local function physicalViewportSize()
            if gui.AbsoluteSize.X > 0 and gui.AbsoluteSize.Y > 0 then
                return gui.AbsoluteSize
            end
            local current = workspace.CurrentCamera or camera
            if current and current.ViewportSize.X > 0 and current.ViewportSize.Y > 0 then
                return current.ViewportSize
            end
            return Vector2.new(1920, 1080)
        end

        local function fitScale(viewport, width, height)
            if width <= viewport.X * 0.98 and height <= viewport.Y * 0.93 then
                return 1
            end
            return math.max(
                0.01,
                math.min(1, viewport.X * 0.96 / math.max(1, width), viewport.Y * 0.88 / math.max(1, height))
            )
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
            local width = math.min(geometry.MobileWindowMaxW, availableWidth, physical.X * (landscape and 0.70 or 0.90))
            local height = math.min(
                geometry.MobileWindowMaxH,
                availableHeight,
                physical.Y * (landscape and 0.78 or 0.70),
                width * 0.70
            )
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
        local root = createInstance("Frame", {
            Name = "DisplayRoot",
            Size = UDim2.fromScale(1 / displayScale, 1 / displayScale),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Parent = gui,
        })
        local scaler = createInstance("UIScale", { Scale = displayScale, Parent = root })

        local function viewportSize()
            return physicalViewportSize() / displayScale
        end

        local function sizeBounds()
            local viewport = viewportSize()
            local maxWidth = math.min(geometry.WindowMaxW, viewport.X * 0.96)
            local maxHeight = math.min(geometry.WindowMaxH, viewport.Y * 0.88)
            return math.min(maxWidth, minimumLogicalWidth),
                math.min(maxHeight, minimumLogicalHeight),
                maxWidth,
                maxHeight
        end

        local function computeSize()
            local viewport = viewportSize()
            local width = math.floor(math.min(designWidth, geometry.WindowMaxW, viewport.X * 0.96) / 2) * 2
            local height = math.floor(math.min(designHeight, geometry.WindowMaxH, viewport.Y * 0.88) / 2) * 2
            return math.max(2, width), math.max(2, height)
        end
        local windowWidth, windowHeight = computeSize()

        local state = {
            scale = displayScale,
            rootScale = displayScale,
            contentScale = 1,
            deviceSelectionPending = true,
            deviceTransitioning = false,
            deviceMode = nil,
            dragged = false,
            min = false,
            closed = false,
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
            library = reborn,
            controls = #reborn._windows == 0 and reborn.Options or {},
            toggles = #reborn._windows == 0 and reborn.Toggles or {},
            elements = {},
        }

        local window = nil

        local windowFrame = createInstance("Frame", {
            Name = randomName(),
            Size = UDim2.new(0, windowWidth, 0, windowHeight),
            BackgroundColor3 = theme.Surface,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = root,
        })
        local windowFade = core.fade(windowFrame)
        local confirmFade, settleConfirm
        local winCorner = corner(windowFrame, geometry.WindowRadius)
        local windowFace = createInstance("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = windowFrame,
        })
        local faceCorner = corner(windowFace, geometry.WindowRadius)
        local backgroundHost = createInstance("CanvasGroup", {
            Name = "BackgroundHost",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = windowFace,
        })
        corner(backgroundHost, geometry.WindowRadius)

        local interfaceLayer = createInstance("Frame", {
            Name = "InterfaceLayer",
            ZIndex = 2,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Parent = windowFace,
        })
        local interfaceScaler = createInstance("UIScale", { Scale = 1, Parent = interfaceLayer })
        local function resizeInterface()
            state.contentScale = 1
            state.rootScale = displayScale
            state.scale = displayScale
            interfaceLayer.Size = UDim2.fromOffset(windowWidth, windowHeight)
            interfaceScaler.Scale = 1
            if window and window.SetSidebarWidth and not state.min and not window.SidebarCompacted then
                window:SetSidebarWidth(window:GetSidebarWidth())
            end
        end
        resizeInterface()

        local function recenter()
            if state.dragged or state.closed or state.min or state.restoring then
                return
            end
            killTween(windowFrame, "Position")
            local v = viewportSize()
            windowFrame.Position = UDim2.new(0, rnd(v.X / 2 - windowWidth / 2), 0, rnd(v.Y / 2 - windowHeight / 2))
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

        local header = createInstance("Frame", {
            Size = UDim2.new(1, 0, 0, geometry.Header),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 20,
            Parent = interfaceLayer,
        })
        chrome.Divider(
            theme,
            backgroundHost,
            connect,
            header,
            "HeaderDivider",
            UDim2.new(0, 14, 1, -1),
            UDim2.new(1, -28, 0, 1),
            0
        )

        local clusterW = geometry.WinBtn * 2

        local dragZone = createInstance("Frame", {
            Position = UDim2.new(0, geometry.HeaderPad, 0, 0),
            Size = UDim2.new(1, -geometry.HeaderPad - clusterW, 0, geometry.Header),
            BackgroundTransparency = 1,
            Parent = header,
        })
        local titleLabel = createInstance("TextLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.new(0, 0, 0, 16),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = fonts.Semibold,
            TextSize = 14,
            TextColor3 = theme:Slot("Text"),
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = tostring(config.Title or "Reborn"),
            Parent = dragZone,
        })

        local cluster = createInstance("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.new(0, clusterW, 0, geometry.Header),
            BackgroundTransparency = 1,
            Parent = header,
        })

        local captionButton = captions(cluster, faceCorner, theme, connect)
        local minimizeButton, minimizeIcon = captionButton(0, "minus", false)
        local plusIcon = icon(minimizeButton, "plus", 18, theme.TextFaint)
        plusIcon.Position = UDim2.new(0.5, -9, 0.5, -9)
        plusIcon.ZIndex = 2
        plusIcon.Visible = false
        local closeButton = captionButton(geometry.WinBtn, "x", true)

        state.titleIcon = components.TitleIcon(core, icons, components, state, theme, config)
        local mobileHeader = createInstance("Frame", {
            Name = "MobileHeader",
            Size = UDim2.new(1, 0, 0, 60),
            BackgroundTransparency = 1,
            Visible = false,
            ZIndex = 22,
            Parent = interfaceLayer,
        })
        chrome.Divider(
            theme,
            backgroundHost,
            connect,
            mobileHeader,
            "HeaderDivider",
            UDim2.new(0, 14, 1, -1),
            UDim2.new(1, -28, 0, 1),
            0
        )
        local mobileDragZone = createInstance("Frame", {
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Active = true,
            Parent = mobileHeader,
        })
        local mobileTitle = createInstance("TextLabel", {
            Position = UDim2.fromOffset(14, 0),
            Size = UDim2.new(1, -28, 1, 0),
            BackgroundTransparency = 1,
            FontFace = fonts.Semibold,
            TextSize = 16,
            TextColor3 = theme:Slot("Text"),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = tostring(config.Title or "Reborn"),
            Parent = mobileDragZone,
        })
        local mobileHolder = state.titleIcon and state.titleIcon:Attach(mobileTitle, 60) or mobileTitle
        local bodyGroup = createInstance("Frame", {
            Position = UDim2.new(0, 0, 0, geometry.Header),
            Size = UDim2.new(1, 0, 1, -geometry.Header),
            BackgroundTransparency = 1,
            Parent = interfaceLayer,
        })

        local sidebar = createInstance("Frame", {
            Size = UDim2.new(0, geometry.Sidebar, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = bodyGroup,
        })
        local sidebarExtension = 2 * math.max(geometry.WindowRadius, geometry.PillH / 2 + 1)
        local sidebarFill = createInstance("Frame", {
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
        local sidebarDivider = chrome.Divider(
            theme,
            backgroundHost,
            connect,
            bodyGroup,
            "SidebarDivider",
            UDim2.fromOffset(geometry.Sidebar, 12),
            UDim2.new(0, 1, 1, -24),
            90
        )

        local tabTop, tabBottom = 48, 48
        local tabScroller = createInstance("ScrollingFrame", {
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
        local tabsHolder = createInstance("Frame", {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -20, 0, 0),
            BackgroundTransparency = 1,
            ZIndex = 3,
            Parent = tabScroller,
        })
        local tabLayout = list(tabsHolder, 3)
        local segmentIndicator = createInstance("Frame", {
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
        createInstance("UIStroke", {
            Color = theme:Slot("Text"),
            Thickness = 1,
            Transparency = 0.93,
            Parent = segmentIndicator,
        })
        local content = createInstance("Frame", {
            Position = UDim2.new(0, geometry.Sidebar + 1, 0, 0),
            Size = UDim2.new(1, -(geometry.Sidebar + 1), 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = bodyGroup,
        })

        local tabLayoutController = createWindowTabs(
            core,
            themeModule,
            state,
            theme,
            {
                bodyGroup = bodyGroup,
                content = content,
                header = header,
                mobileHeader = mobileHeader,
                mobileHolder = mobileHolder,
                mobileTitle = mobileTitle,
                segmentIndicator = segmentIndicator,
                sidebar = sidebar,
                sidebarDivider = sidebarDivider,
                tabLayout = tabLayout,
                tabScroller = tabScroller,
                tabsHolder = tabsHolder,
                tabTop = tabTop,
                tabBottom = tabBottom,
            },
            connect,
            function()
                return window
            end,
            function()
                return windowWidth
            end
        )
        local updateTabCanvas = tabLayoutController.UpdateCanvas
        local styleMobileTab = tabLayoutController.StyleMobile
        local applyMobileLayout = tabLayoutController.ApplyMobileLayout

        local pillTitleText = tostring(config.Title or "Reborn")
        local pillTitleW = rnd(measureText(pillTitleText, 14, fonts.Semibold))
        local pillRestW = 24 + pillTitleW
        local pillColor = Color3.fromRGB(24, 24, 24)
        local pill = createInstance("TextButton", {
            Name = "MinimizedPill",
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 14),
            Size = UDim2.new(0, pillRestW, 0, geometry.PillH),
            BackgroundColor3 = pillColor,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ClipsDescendants = true,
            Visible = false,
            ZIndex = 40,
            Parent = gui,
        })
        corner(pill, geometry.PillH / 2)
        local pillContent = createInstance("Frame", {
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 0),
            Size = UDim2.new(0, pillRestW, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Parent = pill,
        })
        local pillTitle = createInstance("TextLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.new(0, pillTitleW, 0, 18),
            BackgroundTransparency = 1,
            FontFace = fonts.Semibold,
            TextSize = 14,
            TextColor3 = Color3.fromRGB(245, 245, 245),
            TextXAlignment = Enum.TextXAlignment.Center,
            Text = pillTitleText,
            Parent = pillContent,
        })
        local morphTitle = createInstance("TextLabel", {
            Name = "MinimizedWindowTitle",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.new(1, -24, 0, 18),
            BackgroundTransparency = 1,
            FontFace = fonts.Semibold,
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
        local pillHint = createInstance("TextLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 22 + pillTitleW, 0.5, 0),
            Size = UDim2.new(0, 0, 0, 15),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = fonts.Regular,
            TextSize = 13,
            TextColor3 = Color3.fromRGB(245, 245, 245),
            TextTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Center,
            Text = "Click to open",
            Parent = pillContent,
        })
        local pillClear = false
        local pillHoldInput
        local blend = createInstance("NumberValue", { Parent = windowFrame })
        local function paintMorph()
            local amount = blend.Value
            windowFrame.BackgroundColor3 = theme.Surface:Lerp(pillColor, amount)
            windowFrame.BackgroundTransparency = pillClear and 0.45 * amount or 0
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
            local maxY = math.max(0, screen.Y - geometry.PillH)
            return Vector2.new(rnd(clamp(centerX, minX, maxX)), rnd(clamp(topY, minY, maxY)))
        end

        local function morphPosition(physicalWidth)
            local viewport = physicalViewportSize()
            local x = (viewport.X * physicalPillTarget.X.Scale + physicalPillTarget.X.Offset - physicalWidth / 2)
                / displayScale
            local y = (viewport.Y * physicalPillTarget.Y.Scale + physicalPillTarget.Y.Offset) / displayScale
            return UDim2.fromOffset(x, y)
        end

        local function applyPillTarget(position)
            if state.deviceMode == "mobile" then
                if mobilePillDragging then
                    return
                end
                local viewport = physicalViewportSize()
                local center = mobilePillPinned
                    or Vector2.new(
                        viewport.X * position.X.Scale + position.X.Offset,
                        viewport.Y * position.Y.Scale + position.Y.Offset
                    )
                if not mobilePillPinned then
                    local topLeft = safeArea()
                    center = Vector2.new(center.X, math.max(center.Y, topLeft.Y + 4))
                end
                center = clampMobilePill(center.X, center.Y)
                if mobilePillPinned then
                    mobilePillPinned = center
                end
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
        local pillLayout = createPillLayout(parent, gui, physicalViewportSize, geometry.PillH, applyPillTarget)
        local function setPillWidth(width)
            logicalPillWidth = width
            gui:SetAttribute("RebornPillHeight", geometry.PillH)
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
            pill.Size = UDim2.new(0, pillRestW, 0, geometry.PillH)
            pillContent.Size = UDim2.new(0, pillRestW, 1, 0)
            pillTitle.Position = UDim2.fromScale(0.5, 0.5)
            pillHint.TextTransparency = 1
            pill.BackgroundTransparency = pillClear and 0.45 or 0
            pillTitle.TextTransparency = pillClear and 0.4 or 0
        end

        local function configureMobilePill()
            pillTitleText = "Tap to open"
            pillTitleW = rnd(measureText(pillTitleText, 14, fonts.Semibold))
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
            if state.deviceMode == "mobile" then
                return
            end
            hoverGeneration = hoverGeneration + 1
            local generation = hoverGeneration
            if not state.min or not pill.Visible or state.destroyed then
                return
            end
            local key = window and window.ToggleKey or config.ToggleKey
            local hint = key and ("Click or " .. tostring(key) .. " to open") or "Click to open"
            pillHint.Text = hint
            local hintWidth = rnd(measureText(hint, pillHint.TextSize, fonts.Regular))
            local w = 34 + pillTitleW + hintWidth
            if generation ~= hoverGeneration or not state.min or not pill.Visible or state.destroyed then
                return
            end
            setPillWidth(w)
            tween(pill, 0.2, { Size = UDim2.new(0, w, 0, geometry.PillH) }, Enum.EasingStyle.Quint)
            tween(pillContent, 0.2, { Size = UDim2.new(0, w, 1, 0) }, Enum.EasingStyle.Quint)
            tween(pillTitle, 0.2, {
                Position = UDim2.new(0, 12 + pillTitleW / 2, 0.5, 0),
            }, Enum.EasingStyle.Quint)
            tween(pillHint, 0.2, { TextTransparency = pillClear and 0.55 or 0 })
        end)
        pill.MouseLeave:Connect(function()
            if state.deviceMode == "mobile" then
                return
            end
            hoverGeneration = hoverGeneration + 1
            if not state.min or not pill.Visible or state.destroyed then
                return
            end
            setPillWidth(pillRestW)
            tween(pill, 0.2, { Size = UDim2.new(0, pillRestW, 0, geometry.PillH) }, Enum.EasingStyle.Quint)
            tween(pillContent, 0.2, { Size = UDim2.new(0, pillRestW, 1, 0) }, Enum.EasingStyle.Quint)
            tween(pillTitle, 0.2, {
                Position = UDim2.fromScale(0.5, 0.5),
            }, Enum.EasingStyle.Quint)
            tween(pillHint, 0.2, { TextTransparency = 1 })
        end)

        local toastLayer

        local function beginDrag(input)
            if state.closed or state.min or state.restoring or not inputRouter.IsPointer(input) then
                return
            end
            local start = input.Position
            local origin = windowFrame.Position
            if
                not inputRouter.Begin(windowFrame, input, function(movement)
                    killTween(windowFrame, "Position")
                    local viewport = viewportSize()
                    local delta = (movement.Position - start) / displayScale
                    if state.deviceMode == "mobile" then
                        windowFrame.Position = mobilePosition(
                            physicalViewportSize(),
                            windowWidth,
                            windowHeight,
                            origin.X.Offset + delta.X,
                            origin.Y.Offset + delta.Y
                        )
                    else
                        local x = clamp(origin.X.Offset + delta.X, -windowWidth + 140, viewport.X - 140)
                        local y = clamp(origin.Y.Offset + delta.Y, 0, viewport.Y - geometry.Header)
                        if state.snap then
                            x, y = state.snap(x, y, viewport)
                        end
                        windowFrame.Position = UDim2.new(0, rnd(x), 0, rnd(y))
                    end
                end)
            then
                return
            end
            state.dragged = true
            killTween(windowFrame, "Position")
        end
        dragZone.InputBegan:Connect(beginDrag)

        local popovers = createPopovers(core, themeModule, state, root, windowFrame, connect)
        local closeAllPops = popovers.CloseAll
        local lifecycle = createLifecycle(state, popovers, inputRouter)

        local grip = createInstance("TextButton", {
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
            if state.closed or state.min or state.restoring or not inputRouter.IsPointer(input) then
                return
            end
            local start = input.Position
            local width = windowFrame.Size.X.Offset
            local height = windowFrame.Size.Y.Offset
            if
                not inputRouter.Begin(grip, input, function(movement)
                    local delta = (movement.Position - start) / displayScale
                    local minWidth, minHeight, maxWidth, maxHeight = sizeBounds()
                    if state.deviceMode == "mobile" then
                        local inset, edge = safeArea()
                        maxWidth =
                            math.max(2, math.min(geometry.MobileWindowMaxW, lastViewport.X - inset.X - edge.X - 24))
                        maxHeight =
                            math.max(2, math.min(geometry.MobileWindowMaxH, lastViewport.Y - inset.Y - edge.Y - 24))
                        minWidth, minHeight = math.min(300, maxWidth), math.min(210, maxHeight)
                    end
                    windowWidth = math.floor(clamp(width + delta.X, minWidth, maxWidth) / 2) * 2
                    windowHeight = math.floor(clamp(height + delta.Y, minHeight, maxHeight) / 2) * 2
                    windowFrame.Size = UDim2.fromOffset(windowWidth, windowHeight)
                    resizeInterface()
                    if state.deviceMode == "mobile" then
                        local pos = windowFrame.Position
                        windowFrame.Position =
                            mobilePosition(lastViewport, windowWidth, windowHeight, pos.X.Offset, pos.Y.Offset)
                        updateTabCanvas()
                    end
                end)
            then
                return
            end
            closeAllPops()
            killTween(windowFrame, "Size")
            killTween(windowFrame, "Position")
            windowWidth, windowHeight = width, height
        end)

        local morphGeneration = 0
        local headerFade = core.fade(header)
        local mobileHeaderFade = core.fade(mobileHeader)
        local bodyFade = core.fade(bodyGroup)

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
                if not part.Visible then
                    return
                end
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
            if generation ~= morphGeneration or state.min or state.closed or state.destroyed then
                return
            end
            backgroundHost.GroupTransparency = 0
            backgroundHost.Visible = true
            local function revealPart(part, fade)
                if not part.Visible then
                    fade.Set(1)
                end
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
            if state.destroyed or state.min == m or state.deviceSelectionPending or state.deviceTransitioning then
                return
            end
            if m and state.closed then
                return
            end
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
                if state.listening then
                    state.listening._cancel()
                end
                if m then
                    state.minPos = { x = windowFrame.Position.X.Offset, y = windowFrame.Position.Y.Offset }
                    snapPillRest()
                    pill.Position = pillTarget
                else
                    resetMorphContent()
                    windowFrame.Size = UDim2.fromOffset(windowWidth, windowHeight)
                    if state.minPos then
                        windowFrame.Position = UDim2.fromOffset(state.minPos.x, state.minPos.y)
                    end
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
                if state.listening then
                    state.listening._cancel()
                end
                grip.Visible = false
                minimizeIcon.Visible = false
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
                    if generation ~= morphGeneration or not state.min or state.closed or state.destroyed then
                        return
                    end
                    morphingToPill = true
                    tween(windowFrame, 0.36, { Position = morphPosition(tw) }, Enum.EasingStyle.Quint)
                    local morph = tween(windowFrame, 0.36, {
                        Size = UDim2.fromOffset(tw / displayScale, geometry.PillH / displayScale),
                    }, Enum.EasingStyle.Quint)
                    tween(
                        winCorner,
                        0.36,
                        { CornerRadius = UDim.new(0, geometry.PillH / 2 / displayScale) },
                        Enum.EasingStyle.Quint
                    )
                    tween(
                        faceCorner,
                        0.36,
                        { CornerRadius = UDim.new(0, geometry.PillH / 2 / displayScale) },
                        Enum.EasingStyle.Quint
                    )
                    tween(blend, 0.27, { Value = 1 }, Enum.EasingStyle.Quart)
                    task.delay(0.14, function()
                        if
                            generation ~= morphGeneration
                            or not state.min
                            or state.closed
                            or state.destroyed
                            or not windowFrame.Parent
                        then
                            return
                        end
                        morphTitle.Text = pillTitleText
                        morphTitle.TextSize = 14 / displayScale
                        morphTitle.Size = UDim2.new(1, -24 / displayScale, 0, 18 / displayScale)
                        morphTitle.Visible = true
                        tween(morphTitle, 0.14, {
                            TextTransparency = pillClear and 0.4 or 0,
                        }, Enum.EasingStyle.Sine)
                    end)
                    completed(morph, function()
                        if
                            generation == morphGeneration
                            and state.min
                            and not state.destroyed
                            and windowFrame.Parent
                        then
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
                            pill.Position = UDim2.new(
                                0.5,
                                center * displayScale - physicalViewportSize().X / 2,
                                0,
                                y * displayScale
                            )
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
                local revealNow = windowFrame.Visible
                    and (header.Visible or mobileHeader.Visible)
                    and bodyGroup.Visible
                    and windowFrame.Size.Y.Offset >= windowHeight * 0.65
                if not revealNow then
                    header.Visible = false
                    mobileHeader.Visible = false
                    bodyGroup.Visible = false
                    headerFade.Reset()
                    mobileHeaderFade.Reset()
                    bodyFade.Reset()
                end
                minimizeIcon.Visible = true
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
                    local center = (screen.X * pill.Position.X.Scale + pill.Position.X.Offset) / displayScale
                    local top = (screen.Y * pill.Position.Y.Scale + pill.Position.Y.Offset) / displayScale
                    windowFrame.Position = UDim2.fromOffset(center - tw / 2, top)
                    windowFrame.Size = UDim2.fromOffset(tw, geometry.PillH / displayScale)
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
                    tx, ty = rnd(v.X / 2 - windowWidth / 2), rnd(v.Y / 2 - windowHeight / 2)
                end
                local restore = tween(
                    windowFrame,
                    0.34,
                    { Size = UDim2.new(0, windowWidth, 0, windowHeight), Position = UDim2.new(0, tx, 0, ty) },
                    Enum.EasingStyle.Quint
                )
                tween(winCorner, 0.34, { CornerRadius = UDim.new(0, geometry.WindowRadius) }, Enum.EasingStyle.Quint)
                tween(faceCorner, 0.34, { CornerRadius = UDim.new(0, geometry.WindowRadius) }, Enum.EasingStyle.Quint)
                tween(blend, 0.23, { Value = 0 }, Enum.EasingStyle.Quart)
                completed(restore, function()
                    if generation ~= morphGeneration or state.destroyed or state.closed or state.min then
                        return
                    end
                    if state.deviceMode == "mobile" then
                        killTween(winCorner, "CornerRadius")
                        killTween(faceCorner, "CornerRadius")
                        winCorner.CornerRadius = UDim.new(0, geometry.WindowRadius)
                        faceCorner.CornerRadius = UDim.new(0, geometry.WindowRadius)
                        killTween(morphTitle, "TextTransparency")
                        morphTitle.Visible = false
                        morphTitle.TextTransparency = 1
                        windowFrame.Size = UDim2.fromOffset(windowWidth, windowHeight)
                        windowFrame.Position = UDim2.fromOffset(tx, ty)
                        task.defer(function()
                            if generation ~= morphGeneration or state.destroyed or state.closed or state.min then
                                return
                            end
                            revealMorphContent(generation)
                        end)
                        task.delay(0.18, function()
                            if generation ~= morphGeneration or state.destroyed or state.closed or state.min then
                                return
                            end
                            state.restoring = false
                            resetMorphContent()
                            grip.Visible = true
                            windowFrame.Interactable = true
                            refreshDisplay()
                        end)
                    else
                        revealMorphContent(generation)
                        task.delay(0.18, function()
                            if generation ~= morphGeneration or state.destroyed or state.closed or state.min then
                                return
                            end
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
            if state.closed or state.destroyed or state.deviceSelectionPending or state.deviceTransitioning then
                return
            end
            if config.DestroyOnClose then
                window:Destroy()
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
                minimizeIcon.Visible = true
                plusIcon.Visible = false
                killTween(windowFrame, "Position")
                killTween(windowFrame, "Size")
                setBlend(0)
                killTween(winCorner, "CornerRadius")
                killTween(faceCorner, "CornerRadius")
                windowFrame.Size = UDim2.new(0, windowWidth, 0, windowHeight)
                winCorner.CornerRadius = UDim.new(0, geometry.WindowRadius)
                faceCorner.CornerRadius = UDim.new(0, geometry.WindowRadius)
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
            if settleConfirm then
                settleConfirm()
            end
            windowFrame.Interactable = false
            windowFade.Play(1, 0.20, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, function()
                if
                    state.closed
                    and state.closeGeneration == generation
                    and not state.destroyed
                    and windowFrame.Parent
                then
                    windowFrame.Visible = false
                end
            end)
        end

        minimizeButton.Activated:Connect(function()
            setMinimized(not state.min)
        end)

        local pillHoldFired = false
        pill.InputBegan:Connect(function(input)
            if
                input.UserInputType ~= Enum.UserInputType.MouseButton1
                and input.UserInputType ~= Enum.UserInputType.Touch
            then
                return
            end
            if not state.min or state.closed or state.destroyed then
                return
            end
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
                    if not state.min or state.destroyed then
                        return
                    end
                    local delta = movement.Position - start
                    if not moved and delta.Magnitude < 8 then
                        return
                    end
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
                    if not moved then
                        return
                    end
                    pillHoldFired = true
                    mobilePillDragging = false
                    if not state.destroyed and state.min and mobilePillPinned then
                        mobilePillPinned = clampMobilePill(mobilePillPinned.X, mobilePillPinned.Y)
                        physicalPillTarget = UDim2.fromOffset(mobilePillPinned.X, mobilePillPinned.Y)
                        pillTarget = physicalPillTarget
                        pill.Position = physicalPillTarget
                    end
                end)
            end

            task.delay(3, function()
                if hold ~= pillHoldInput or not state.min or not pill.Visible or state.closed or state.destroyed then
                    return
                end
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
            if
                input == pressed
                or pressed
                    and input.UserInputType == Enum.UserInputType.MouseButton1
                    and pressed.UserInputType == Enum.UserInputType.MouseButton1
            then
                pillHoldInput = nil
            end
        end)
        connect(UserInputService.WindowFocusReleased, function()
            pillHoldInput = nil
        end)
        pill.Activated:Connect(function()
            if not pillHoldFired and not mobilePillDragging then
                setMinimized(false)
            end
        end)

        local function reopen()
            if not state.closed or state.unloading or state.destroyed then
                return
            end
            state.closed = false
            if state.min then
                setMinimized(false)
            end
            closeAllPops()
            state.closeGeneration = (state.closeGeneration or 0) + 1
            if not windowFrame.Visible then
                windowFade.Set(1)
            end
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

        local hideTip, tipHover, disposeTooltip =
            createTooltip(core, themeModule, theme, state, gui, viewportSize, root)
        lifecycle.SetTooltips(hideTip, tipHover)
        windowFrame:GetPropertyChangedSignal("Visible"):Connect(function()
            if not windowFrame.Visible then
                hideTip()
            end
        end)
        bodyGroup:GetPropertyChangedSignal("Visible"):Connect(function()
            if not bodyGroup.Visible then
                hideTip()
            end
        end)

        dragZone.InputBegan:Connect(function()
            closeAllPops()
        end)

        local confirmActive = false
        local confirmGeneration = 0
        local scrim, card

        settleConfirm = function()
            if not card then
                return
            end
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
            if not confirmActive or state.unloading then
                return
            end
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
            if state.closed or state.unloading or not confirmActive then
                return
            end
            state.unloading = true
            closeWindow()
            task.delay(0.22, function()
                if state.unloading and gui.Parent then
                    pcall(function()
                        window:Destroy()
                    end)
                end
            end)
        end

        local function showConfirm()
            if confirmActive or state.closed then
                return
            end
            setMinimized(false)
            closeAllPops()
            if not scrim then
                scrim = createInstance("Frame", {
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = Color3.new(0, 0, 0),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ZIndex = 30,
                    Visible = false,
                    Parent = windowFace,
                })
                corner(scrim, geometry.WindowRadius)
                card = createInstance("Frame", {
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
                local cardFace = createInstance("Frame", {
                    Position = UDim2.new(0, 0, 0, 0),
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = theme:Slot("Overlay"),
                    BorderSizePixel = 0,
                    Parent = card,
                })
                corner(cardFace, 8)
                createInstance("TextLabel", {
                    Position = UDim2.new(0, 20, 0, 20),
                    Size = UDim2.new(1, -40, 0, 16),
                    BackgroundTransparency = 1,
                    FontFace = fonts.Semibold,
                    TextSize = 14,
                    TextColor3 = theme:Slot("Text"),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Text = "Close UI",
                    Parent = cardFace,
                })
                createInstance("TextLabel", {
                    Position = UDim2.new(0, 20, 0, 44),
                    Size = UDim2.new(1, -40, 0, 40),
                    BackgroundTransparency = 1,
                    FontFace = fonts.Regular,
                    TextSize = 14,
                    TextColor3 = theme:Slot("TextMuted"),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Top,
                    TextWrapped = true,
                    Text = "Are you sure you want to close this window?",
                    Parent = cardFace,
                })
                local cancelWrap = createInstance("Frame", {
                    Position = UDim2.new(0, 24, 0, 100),
                    Size = UDim2.new(0.5, -29, 0, 36),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Parent = cardFace,
                })
                corner(cancelWrap, 6)
                local cancelB = createInstance("TextButton", {
                    Position = UDim2.new(0, 0, 0, 0),
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = theme:Slot("Surface"),
                    BackgroundTransparency = 0,
                    Text = "Cancel",
                    FontFace = fonts.Semibold,
                    TextSize = 14,
                    TextColor3 = theme:Slot("TextMuted"),
                    AutoButtonColor = false,
                    BorderSizePixel = 0,
                    Parent = cancelWrap,
                })
                corner(cancelB, 6)
                local closeWrap = createInstance("Frame", {
                    Position = UDim2.new(0.5, 5, 0, 100),
                    Size = UDim2.new(0.5, -29, 0, 36),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Parent = cardFace,
                })
                corner(closeWrap, 6)
                local closeB = createInstance("TextButton", {
                    Position = UDim2.new(0, 0, 0, 0),
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = theme.Error,
                    Text = "Close",
                    FontFace = fonts.Semibold,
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
                confirmFade = core.fade(card)
            end
            confirmActive = true
            confirmGeneration = confirmGeneration + 1
            card.Size = UDim2.new(0, math.min(420, windowWidth - 48), 0, 156)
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

        closeButton.Activated:Connect(showConfirm)

        local mobileLastTapTime = 0
        local mobileLastTapPosition
        local mobileGestureGeneration = 0
        mobileDragZone.InputBegan:Connect(function(input)
            if
                state.deviceMode ~= "mobile"
                or state.destroyed
                or state.closed
                or state.min
                or state.restoring
                or state.deviceTransitioning
                or confirmActive
                or not inputRouter.IsPointer(input)
            then
                return
            end
            if tabScroller.Parent == mobileHeader and tabScroller.Visible then
                local position = tabScroller.AbsolutePosition
                local size = tabScroller.AbsoluteSize
                if
                    input.Position.X >= position.X
                    and input.Position.X <= position.X + size.X
                    and input.Position.Y >= position.Y
                    and input.Position.Y <= position.Y + size.Y
                then
                    return
                end
            end
            local startingPoint = input.Position
            local startingPosition = windowFrame.Position
            local moved = false
            local held = false

            if
                not inputRouter.Begin(mobileDragZone, input, function(movement)
                    local delta = movement.Position - startingPoint
                    if not moved and delta.Magnitude < 9 then
                        return
                    end
                    if not moved then
                        moved = true
                        mobileGestureGeneration = mobileGestureGeneration + 1
                        mobileLastTapTime = 0
                        mobileLastTapPosition = nil
                        state.dragged = true
                        killTween(windowFrame, "Position")
                    end
                    windowFrame.Position = mobilePosition(
                        physicalViewportSize(),
                        windowWidth,
                        windowHeight,
                        startingPosition.X.Offset + delta.X / displayScale,
                        startingPosition.Y.Offset + delta.Y / displayScale
                    )
                end, function()
                    mobileGestureGeneration = mobileGestureGeneration + 1
                    if moved or held or state.destroyed or state.closed or state.min or confirmActive then
                        return
                    end
                    local now = os.clock()
                    if
                        mobileLastTapPosition
                        and now - mobileLastTapTime <= 0.34
                        and (startingPoint - mobileLastTapPosition).Magnitude <= 28
                    then
                        mobileLastTapTime = 0
                        mobileLastTapPosition = nil
                        setMinimized(true)
                    else
                        mobileLastTapTime = now
                        mobileLastTapPosition = startingPoint
                    end
                end)
            then
                return
            end

            mobileGestureGeneration = mobileGestureGeneration + 1
            local generation = mobileGestureGeneration
            task.delay(0.7, function()
                if
                    generation ~= mobileGestureGeneration
                    or moved
                    or held
                    or state.destroyed
                    or state.closed
                    or state.min
                    or state.deviceMode ~= "mobile"
                    or confirmActive
                then
                    return
                end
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

        local context = createComponentContext(
            core,
            themeModule,
            icons,
            components,
            state,
            theme,
            inputRouter,
            lifecycle,
            popovers,
            backgroundHost
        )
        if config.Background ~= nil then
            context.background:Configure(config.Background)
        end

        local addTab = createNavigation(context, tabsHolder, content, popovers)

        tabLayoutController.BindNavigation()

        bindKeybinds(core, state, inputRouter, popovers, function()
            if confirmActive then
                hideConfirm()
            else
                closeAllPops()
            end
        end)

        window = {
            Title = tostring(config.Title or "Reborn"),
            Theme = theme,
            Gui = gui,
            MainFrame = windowFrame,
            Tabs = state.tabs,
        }

        local function fitWindow(viewport)
            if state.deviceMode == "mobile" then
                windowWidth, windowHeight = mobileDimensions(viewport)
            else
                local maxWidth = math.min(geometry.WindowMaxW, viewport.X * 0.96)
                local maxHeight = math.min(geometry.WindowMaxH, viewport.Y * 0.88)
                windowWidth = math.min(windowWidth, math.max(2, math.floor(maxWidth / 2) * 2))
                windowHeight = math.min(windowHeight, math.max(2, math.floor(maxHeight / 2) * 2))
            end
            if not state.min then
                windowFrame.Size = UDim2.fromOffset(windowWidth, windowHeight)
            end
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
                position = mobilePosition(viewport, windowWidth, windowHeight, x, y)
            else
                local function place(coord, size, before, after)
                    local fraction = coord and (coord + size / 2) / math.max(1, before) or 0.5
                    return rnd(clamp(fraction * after - size / 2, 0, math.max(0, after - size)))
                end
                position = UDim2.fromOffset(
                    place(x, windowWidth, previous.X, viewport.X),
                    place(y, windowHeight, previous.Y, viewport.Y)
                )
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
            if state.destroyed or state.deviceTransitioning then
                return
            end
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
                or state.dpi
                or (autoScale and fitScale(physical, designWidth, designHeight) or 1)
            if not force and physical == lastViewport and nextScale == displayScale then
                return
            end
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
                    if kb._refreshMobileButton then
                        kb._refreshMobileButton()
                    end
                end
            end
            setPillWidth(logicalPillWidth)
            if state.min then
                pillLayout.Refresh()
                applyPillTarget(physicalPillTarget)
            end
        end

        function window:Appearance(profile)
            local storage =
                components.ProfileStore.Open(reborn._configs, "reborn-backgrounds", components.Media.Runtime)
            return components.Appearance(self, profile, storage, core.HttpService, context)
        end

        function window:AddCleanup(fn)
            assert(type(fn) == "function", "Expected a cleanup function")
            state.cleanups = state.cleanups or {}
            table.insert(state.cleanups, fn)
        end

        function window:Tab(name, iconName, description, order)
            local info = type(name) == "table" and name or {}
            local tab = addTab(
                info.Name or info.Title or info.Text or type(name) == "string" and name or "Tab",
                info.Icon or iconName
            )
            tab.Window, tab.Container = self, tab.Page
            if info.Order or order then
                tab:SetOrder(info.Order or order)
            end
            tab.Description = info.Description or description
            tab:SetTooltip(info.Tooltip)
            if state.activeTab == tab then
                self.ActiveTab = tab
                tab:UpdateTabInfo()
            end
            if info.Visible == false then
                tab:SetVisible(false)
            end
            if self:IsSidebarCompacted() then
                self:SetCompact(true)
            end
            if state.deviceMode == "mobile" then
                styleMobileTab(tab)
                tab._setActive(tab == state.activeTab)
                updateTabCanvas()
            end
            return tab
        end

        function window:SetDPIScale(value)
            local scale = tonumber(value)
            state.dpi = scale and math.clamp(scale > 5 and scale / 100 or scale, 0.5, 2.5)
            refreshDisplay(true)
        end
        function window:IsVisible()
            return not state.destroyed and not state.closed and not state.min and not state.deviceSelectionPending
        end
        function window:SetAutoScale(enabled)
            local nextEnabled = enabled == true
            if autoScale == nextEnabled then
                return
            end
            autoScale = nextEnabled
            refreshDisplay(true)
        end

        function window:Notify(a, b)
            local cfg = normNotify(a, b)
            if state.destroyed or not reborn.NotificationsEnabled then
                return
            end
            if not toastLayer then
                toastLayer = buildToastLayer(root, theme, function()
                    return displayScale
                end)
            end
            toastLayer.SetSide(self.NotifySide or reborn.NotifySide)
            return toastLayer.Notify(cfg)
        end

        function window:SetNotifySide(side)
            self.NotifySide = side
            if toastLayer then
                toastLayer.SetSide(side)
            end
        end

        function window:Search(q)
            self.SearchText = tostring(q or "")
            if self.SearchBox and self.SearchBox.Text ~= self.SearchText then
                self.SearchBox.Text = self.SearchText
            end
            applyFilter(q)
            if self.SearchText == "" then
                if state.beforeSearch and not state.beforeSearch.Destroyed then
                    state.beforeSearch:Select()
                end
                state.beforeSearch = nil
            else
                state.beforeSearch = state.beforeSearch or state.activeTab
                for _, section in ipairs(state.sections) do
                    if
                        section.Frame.Visible
                        and not section.PoppedOut
                        and section._tab
                        and section._tab.Button.Visible
                    then
                        section._tab:Select()
                        section._tab._scroller.CanvasPosition = Vector2.zero
                        break
                    end
                end
            end
        end

        function window:UpdateDependencyBoxes()
            for _, item in ipairs(table.clone(state.elements)) do
                if item.kind == "Group" and item.el.Update and not item.destroyed then
                    item.el:Update()
                end
            end
        end
        function window:UpdateNotificationPositions(snap)
            if toastLayer then
                toastLayer.Relayout(not snap)
            end
        end
        function window:SetTheme(value)
            return theme:Set(value)
        end

        function window:SetBackground(options)
            context.background:Configure(options)
            return context.background
        end

        function window:Background(options)
            return self:SetBackground(options)
        end

        function window:SetTitle(text)
            window.Title = tostring(text or "")
            titleLabel.Text = window.Title
            mobileTitle.Text = window.Title
            if state.deviceSelectionPending then
                local title = gui:FindFirstChild("DeviceTitle", true)
                if title then
                    title.Text = window.Title
                end
            end
            if state.deviceMode == "mobile" then
                updateTabCanvas()
            end
        end

        attachConfig(reborn, core, window, state, config, context, components)

        function window:SetVisible(v)
            if v then
                if state.min then
                    setMinimized(false)
                else
                    reopen()
                end
            else
                closeWindow()
            end
        end

        function window:Toggle(value)
            if value ~= nil then
                if value == self:IsVisible() then
                    return
                end
                if not value then
                    setMinimized(true)
                    return
                end
            end
            if state.min then
                setMinimized(false)
            elseif state.closed then
                reopen()
            else
                setMinimized(true)
            end
        end

        function window:Minimize()
            setMinimized(true)
        end

        local function cleanup()
            if state.destroyed then
                return
            end
            if state.flushConfig then
                state.flushConfig()
            end
            state.destroyed = true
            for _, fn in ipairs(state.cleanups or {}) do
                core.runCleanup(fn)
            end
            state.closed = true
            state.min = false
            morphingToPill = false
            hoverGeneration = hoverGeneration + 1
            pillLayout.Destroy()
            disposeTooltip()
            inputRouter.Destroy()
            for _, connection in ipairs(connections) do
                connection:Disconnect()
            end
            table.clear(connections)
            lifecycle.DestroyAll()
            table.clear(state.keybinds)
            table.clear(state.openPops)
            table.clear(state.sections)
            table.clear(state.tabs)
            state.activeTab = nil
            state.refreshKeys = nil
            state.onMobileSegmentPress = nil
            state.onTabSelected = nil
            tabLayoutController.Destroy()
            state.listening = nil

            local index = table.find(reborn._windows, window)
            if index then
                table.remove(reborn._windows, index)
            end
            if #reborn._windows == 0 and reborn._toastGui then
                reborn._toastGui:Destroy()
                reborn._toastGui = nil
                reborn._toastLayer = nil
            end
        end

        function window:Destroy()
            if state.destroyed then
                return
            end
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

        if state.titleIcon then
            state.titleIcon.OnLoad = updateTabCanvas
        end
        local deviceSelector, desktopOption, mobileOption, selectorCard, selectorScale, selectorContent, selectorOutline, selectorCorner, lockSelectorFit =
            createDeviceSelector(gui, theme, physicalViewportSize, connect, window, state.titleIcon, state, content)

        local function selectDevice(mode)
            if state.destroyed or state.deviceTransitioning or not deviceSelector.Parent then
                return
            end
            state.deviceSelectionPending = false
            state.deviceTransitioning = true
            state.deviceMode = mode
            window.DeviceMode = mode
            desktopOption.Interactable = false
            mobileOption.Interactable = false
            deviceSelector.Interactable = false
            deviceSelector.Active = false
            lockSelectorFit()

            local finished = false
            local interfaceFade
            local function finishSelection(recover)
                if finished or state.destroyed or not windowFrame.Parent then
                    return
                end
                finished = true
                if recover and interfaceFade then
                    interfaceFade.Reset()
                end
                if deviceSelector.Parent then
                    deviceSelector:Destroy()
                end
                windowFrame.Visible = true
                windowFrame.Interactable = true
                state.deviceTransitioning = false
                state.mobileControlsReady = state.deviceMode == "mobile"
                for _, kb in ipairs(state.keybinds) do
                    if kb._setMobileMode then
                        kb._setMobileMode()
                    end
                end
                refreshDisplay(true)
                grip.Visible = true
                if mode == "desktop" and config.Position and not config.Center then
                    local p = config.Position
                    local size = viewportSize()
                    windowFrame.Position =
                        UDim2.fromOffset(p.X.Scale * size.X + p.X.Offset, p.Y.Scale * size.Y + p.Y.Offset)
                    state.dragged = true
                end
                if config.AutoShow == false then
                    setMinimized(true)
                end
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
                    windowWidth, windowHeight = mobileDimensions(lastViewport)
                    windowFrame.Size = UDim2.fromOffset(windowWidth, windowHeight)
                    resizeInterface()
                    applyMobileLayout()
                    configureMobilePill()
                    grip.Visible = true
                    windowFrame.Position = mobilePosition(lastViewport, windowWidth, windowHeight)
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
            local selectorFade = core.fade(selectorContent)
            selectorFade.Play(1, 0.23, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, function()
                if finished or state.destroyed or not deviceSelector.Parent then
                    return
                end
                selectorContent.Visible = false

                local physicalSize = Vector2.new(windowWidth, windowHeight) * displayScale
                local position = windowFrame.Position
                local targetCenter = Vector2.new(
                    (position.X.Offset + windowWidth / 2) * displayScale,
                    (position.Y.Offset + windowHeight / 2) * displayScale
                )
                local scale = math.max(0.01, selectorScale.Scale)
                local targetSize = UDim2.fromOffset(physicalSize.X / scale, physicalSize.Y / scale)

                tween(selectorOutline, 0.55, { Transparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
                tween(selectorCorner, 0.78, {
                    CornerRadius = UDim.new(0, geometry.WindowRadius * displayScale / scale),
                }, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)

                local morph = tween(selectorCard, 0.78, {
                    Position = UDim2.fromOffset(targetCenter.X, targetCenter.Y),
                    Size = targetSize,
                }, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)

                completed(morph, function()
                    if finished or state.destroyed or not deviceSelector.Parent then
                        return
                    end
                    interfaceFade = core.fade(interfaceLayer)
                    interfaceFade.Set(1)
                    windowFrame.Visible = true
                    windowFrame.Interactable = false
                    deviceSelector:Destroy()
                    interfaceFade.Play(0, 0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, function()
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

        context.root, context.owner, context.tipHover = root, window, tipHover
        components.Cursor(window, context, config)
        components.Panels(window, context, root)
        components.Dialogs(window, context, root)
        components.WindowTools(window, context, {
            root = root,
            sidebar = sidebar,
            tabs = tabScroller,
            content = content,
            title = titleLabel,
            divider = sidebarDivider,
            order = gui.DisplayOrder,
            corners = { winCorner, faceCorner },
        }, config)
        window.AddTab = window.Tab
        function window:AddCustomTab(...)
            local tab = self:Tab(...)
            tab.IsCustomTab = true
            tab._pageList:Destroy()
            tab.Page.AutomaticSize = Enum.AutomaticSize.None
            tab.Page.Size = UDim2.fromScale(1, 1)
            return tab
        end
        function window:AddKeyTab(name, icon, description, order)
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
            createInstance("UISizeConstraint", {
                MaxSize = Vector2.new(width + geometry.ContentPadS * 2, math.huge),
                Parent = tab.Page,
            })
            return tab
        end
        local keys = window:KeybindMenu()
        keys:SetVisible(false)
        self.KeybindMenu, self.KeybindFrame = keys, keys.Frame
        window.ChangeTitle = window.SetTitle
        window.OnUnload = window.AddCleanup
        self.Window, self.Toggles, self.Options, self.Cursor = window, state.toggles, window.Controls, window.Cursor
        window:AddCleanup(function()
            if self.Window ~= window then
                return
            end
            local previous = self._windows[#self._windows - 1]
            self.Window = previous
            self.Options = previous and previous.Controls or {}
            self.Toggles = previous and previous.Toggles or {}
            self.Cursor = previous and previous.Cursor
            self.KeybindMenu = previous and previous.KeybindPanel
            self.KeybindFrame = self.KeybindMenu and self.KeybindMenu.Frame
        end)
        function window:Tooltip(host, text)
            local options = { Tooltip = text }
            tipHover(host, options, { host })
            function options:Set(value)
                self.Tooltip = value
            end
            function options:Destroy()
                self.Tooltip = nil
                hideTip()
            end
            return options
        end
        gui.Destroying:Connect(cleanup)
        table.insert(reborn._windows, window)
        if inheritedMode == "mobile" or inheritedMode == "desktop" then
            selectDevice(inheritedMode)
        end
        return window
    end
end
