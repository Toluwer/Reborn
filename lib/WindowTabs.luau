return function(core, themeModule, state, theme, elements, connect, getWindow, getWidth)
    local UserInputService = core.UserInputService
    local fonts = themeModule.Fonts
    local geometry = themeModule.Geometry
    local rnd = core.rnd
    local clamp = core.clamp
    local tween = core.tween
    local killTween = core.killTween
    local measureText = core.measureText
    local bodyGroup = elements.bodyGroup
    local content = elements.content
    local header = elements.header
    local mobileHeader = elements.mobileHeader
    local mobileHolder = elements.mobileHolder
    local mobileTitle = elements.mobileTitle
    local segmentIndicator = elements.segmentIndicator
    local sidebar = elements.sidebar
    local sidebarDivider = elements.sidebarDivider
    local tabLayout = elements.tabLayout
    local tabScroller = elements.tabScroller
    local tabsHolder = elements.tabsHolder
    local tabTop = elements.tabTop
    local tabBottom = elements.tabBottom
    local segmentTargetX
    local segmentTargetWidth
    local segmentUpdateTask
    local suppressionTask
    local segmentDragInput
    local segmentDragOrigin
    local segmentDragOffset
    local segmentDragCenter
    local segmentDragMoved = false
    local segmentPreviewTab

    local function resetSegmentDrag()
        segmentDragInput = nil
        segmentDragOrigin = nil
        segmentDragOffset = nil
        segmentDragCenter = nil
        segmentDragMoved = false
        segmentPreviewTab = nil
        state.mobileSegmentDragging = false
        segmentTargetX, segmentTargetWidth = nil, nil
    end

    local function tabGeometry(tab)
        if not tab or not tab.Button or not tab.Button.Parent then
            return nil
        end
        local button = tab.Button
        local scale = math.max(0.01, state.scale or 1)
        local width = button.AbsoluteSize.X / scale
        if width <= 0 then
            width = button.Size.X.Offset
        end
        if width <= 0 then
            return nil
        end
        local offset = (button.AbsolutePosition.X - tabsHolder.AbsolutePosition.X) / scale
        if tabsHolder.AbsoluteSize.X <= 0 then
            offset = button.Position.X.Offset
        end
        return tabsHolder.Position.X.Offset + offset, width
    end

    local function syncSegmentIndicator(animated)
        if state.deviceMode ~= "mobile" then
            segmentIndicator.Visible = false
            segmentTargetX, segmentTargetWidth = nil, nil
            return
        end
        if state.mobileSegmentDragging then
            return
        end
        local x, width = tabGeometry(state.activeTab)
        if not x or width <= 0 then
            return
        end
        local scrollX = tabScroller.CanvasPosition.X
        local visibleWidth = tabScroller.AbsoluteSize.X / math.max(0.01, state.scale)
        if x < scrollX or x + width > scrollX + visibleWidth then
            segmentIndicator.Visible = false
            segmentTargetX, segmentTargetWidth = nil, nil
            return
        end
        if
            segmentIndicator.Visible
            and segmentTargetX
            and math.abs(segmentTargetX - x) < 0.5
            and math.abs(segmentTargetWidth - width) < 0.5
        then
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

    local function queueSegmentUpdate()
        if segmentUpdateTask then
            return
        end
        segmentUpdateTask = task.defer(function()
            segmentUpdateTask = nil
            if not state.destroyed then
                syncSegmentIndicator(true)
            end
        end)
    end

    local function updateTabCanvas()
        local window = getWindow()
        local windowWidth = getWidth()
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
                math.max(0, math.floor(windowWidth * 0.24))
            )
            mobileHolder.Size = UDim2.fromOffset(titleWidth, 60)
            local left = margin + titleWidth + 12
            local right = windowWidth - margin
            if window and window.SearchBox then
                local search = window.SearchContainer
                local fieldWidth = math.min(math.clamp(rnd(windowWidth * 0.24), 96, 156), right - left - 84)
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
                    if tab.Button.Size ~= size then
                        tab.Button.Size = size
                    end
                    width -= trim
                end
            end
            tabsHolder.Size = UDim2.fromOffset(width, 40)
            local pillWidth = count > 0 and math.min(width + 8, available) or 0
            local centeredX = (windowWidth - pillWidth) / 2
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
            local scale = math.max(0.01, state.scale)
            local height = rnd(tabLayout.AbsoluteContentSize.Y / scale)
            local total = rnd(sidebar.AbsoluteSize.Y / scale)
            local available = math.max(0, total - tabTop - tabBottom)
            local overflow = height > available
            local viewport = available
            if overflow and available >= geometry.TabH then
                local gap = tabLayout.Padding.Offset
                local rows = math.floor((available + gap) / (geometry.TabH + gap))
                viewport = rows * (geometry.TabH + gap) - gap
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

    local function styleMobileTab(tab)
        local button = tab.Button
        local width =
            math.max(84, math.min(220, math.ceil(measureText(tostring(tab.Name or "Tab"), 16, fonts.Semibold)) + 36))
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
        local window = getWindow()
        window.SidebarCompacted = false
        header.Visible = false
        mobileHeader.Visible = true
        bodyGroup.Position = UDim2.fromOffset(0, 60)
        bodyGroup.Size = UDim2.new(1, 0, 1, -60)
        sidebar.Visible = false
        sidebarDivider.Visible = false
        if window.SearchBox then
            local search = window.SearchContainer
            search.Parent = mobileHeader
            search.Position = UDim2.new(1, -14, 0.5, 0)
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

    local function bindNavigation()
        state.onTabSelected = function(tab)
            local window = getWindow()
            window.ActiveTab = tab
            tab:UpdateTabInfo()
            syncSegmentIndicator(true)
            if state.deviceMode ~= "mobile" then
                if tabScroller.ScrollingEnabled then
                    local scale = math.max(0.01, state.scale)
                    local top = (tab.Button.AbsolutePosition.Y - tabsHolder.AbsolutePosition.Y) / scale
                    local height = tabScroller.AbsoluteSize.Y / scale
                    local lower = top + tab.Button.AbsoluteSize.Y / scale - height
                    local current = tabScroller.CanvasPosition.Y
                    local goal = clamp(current, math.min(lower, top), top)
                    goal = clamp(goal, 0, math.max(0, tabScroller.CanvasSize.Y.Offset - height))
                    killTween(tabScroller, "CanvasPosition")
                    if state.motion == false then
                        tabScroller.CanvasPosition = Vector2.new(0, goal)
                    elseif math.abs(goal - current) > 1 then
                        tween(tabScroller, 0.18, { CanvasPosition = Vector2.new(0, goal) })
                    end
                end
                return
            end
            local x, width = tabGeometry(tab)
            if not x then
                return
            end
            local visibleWidth = tabScroller.AbsoluteSize.X / math.max(0.01, state.scale)
            local current = tabScroller.CanvasPosition.X
            local target = current
            if x < current + 4 then
                target = x - 4
            elseif x + width > current + visibleWidth - 4 then
                target = x + width - visibleWidth + 4
            end
            target = clamp(target, 0, math.max(0, tabScroller.CanvasSize.X.Offset - visibleWidth))
            if math.abs(target - current) > 1 then
                tween(tabScroller, 0.30, {
                    CanvasPosition = Vector2.new(target, 0),
                }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
            end
        end
    end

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
        return (input.Position.X - tabScroller.AbsolutePosition.X) / math.max(0.01, state.scale)
            + tabScroller.CanvasPosition.X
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
        if
            state.deviceMode ~= "mobile"
            or state.deviceTransitioning
            or state.closed
            or state.min
            or state.destroyed
            or tab ~= state.activeTab
            or segmentDragInput
            or tabScroller.ScrollingEnabled
        then
            return
        end
        if
            input.UserInputType ~= Enum.UserInputType.Touch
            and input.UserInputType ~= Enum.UserInputType.MouseButton1
        then
            return
        end
        local x, width = tabGeometry(tab)
        if not x or width <= 0 then
            return
        end
        segmentDragInput = input
        segmentDragOrigin = input.Position.X
        segmentDragOffset = segmentPosition(input) - (x + width / 2)
        segmentDragCenter = x + width / 2
        segmentDragMoved = false
        segmentPreviewTab = tab
        tabScroller.ScrollingEnabled = false
    end

    local function segmentMove(input)
        if not segmentDragInput or state.deviceMode ~= "mobile" then
            return
        end
        if segmentDragInput.UserInputType == Enum.UserInputType.Touch then
            if input ~= segmentDragInput then
                return
            end
        elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
            return
        end
        if not segmentDragMoved and math.abs(input.Position.X - segmentDragOrigin) <= 6 then
            return
        end
        segmentDragMoved = true
        state.mobileSegmentDragging = true
        segmentTargetX, segmentTargetWidth = nil, nil
        killTween(segmentIndicator, "Position")
        killTween(segmentIndicator, "Size")

        local first = state.tabs[1]
        local last = state.tabs[#state.tabs]
        local firstX, firstWidth = tabGeometry(first)
        local lastX, lastWidth = tabGeometry(last)
        if not firstX or not lastX then
            return
        end
        local desired = segmentPosition(input) - segmentDragOffset
        segmentDragCenter = clamp(desired, firstX + firstWidth / 2, lastX + lastWidth / 2)
        local nearest = nearestSegment(segmentDragCenter)
        if not nearest then
            return
        end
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
        if not segmentDragInput then
            return
        end
        local original = segmentDragInput
        if original.UserInputType == Enum.UserInputType.Touch then
            if input ~= original then
                return
            end
        elseif input.UserInputType ~= Enum.UserInputType.MouseButton1 then
            return
        end
        local moved = segmentDragMoved
        local selected = moved and nearestSegment(segmentDragCenter) or state.activeTab
        resetSegmentDrag()
        tabScroller.ScrollingEnabled = tabScroller.CanvasSize.X.Offset > tabScroller.Size.X.Offset + 0.5
        if moved then
            state.mobileSuppressTabActivation = true
            if suppressionTask then
                task.cancel(suppressionTask)
            end
            suppressionTask = task.delay(0.1, function()
                suppressionTask = nil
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

    local function bindInput()
        connect(UserInputService.InputChanged, segmentMove)
        connect(UserInputService.InputEnded, endSegmentDrag)
        connect(UserInputService.WindowFocusReleased, function()
            if not segmentDragInput then
                return
            end
            resetSegmentDrag()
            tabScroller.ScrollingEnabled = tabScroller.CanvasSize.X.Offset > tabScroller.Size.X.Offset + 0.5
            for _, tab in ipairs(state.tabs) do
                tab._setActive(tab == state.activeTab)
            end
            syncSegmentIndicator(true)
        end)
    end

    local function destroy()
        resetSegmentDrag()
        state.mobileSuppressTabActivation = false
        if segmentUpdateTask then
            task.cancel(segmentUpdateTask)
            segmentUpdateTask = nil
        end
        if suppressionTask then
            task.cancel(suppressionTask)
            suppressionTask = nil
        end
    end

    connect(tabScroller:GetPropertyChangedSignal("CanvasPosition"), function()
        if state.deviceMode == "mobile" then
            syncSegmentIndicator(false)
        end
    end)
    connect(tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"), updateTabCanvas)
    connect(sidebar:GetPropertyChangedSignal("AbsoluteSize"), function()
        if state.deviceMode ~= "mobile" then
            updateTabCanvas()
        end
    end)
    connect(mobileHeader:GetPropertyChangedSignal("AbsoluteSize"), function()
        if state.deviceMode == "mobile" then
            updateTabCanvas()
        end
    end)
    updateTabCanvas()

    return {
        UpdateCanvas = updateTabCanvas,
        StyleMobile = styleMobileTab,
        ApplyMobileLayout = applyMobileLayout,
        BindNavigation = function()
            bindNavigation()
            bindInput()
        end,
        Destroy = destroy,
    }
end
