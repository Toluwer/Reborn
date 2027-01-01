return function(context, tabsHolder, content, popovers)
    local F = context.F
    local GEO = context.GEO
    local New = context.New
    local corner = context.corner
    local padding = context.padding
    local list = context.list
    local measureText = context.measureText
    local theme = context.theme
    local state = context.state
    local icon = context.icon
    local tween = context.tween
    local killTween = context.killTween
    local completed = context.completed

    local closeAllPops = popovers.CloseAll

    local function newSection(tab, name, badge, host)
        local options = type(name) == "table" and name or {}
        if type(name) == "table" then name, badge = options.Name or options.Title or options.Text, options.Badge end
        local parent = host and host.Rows or tab.Page
        if not host and tab.Columns then
            parent = tab.Columns[tab._nextCol]
            tab._nextCol = tab._nextCol == 1 and 2 or 1
        end

        local sec = New("Frame", {
            LayoutOrder = #state.sections + 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = parent,
        })

        local sectionLayout = list(sec, GEO.SectionHeadGap)

        local head = New("TextButton", {
            LayoutOrder = 1,
            Size = UDim2.new(1, 0, 0, GEO.SectionHeadH),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = "",
            Parent = sec,
        })
        local titleText = tostring(name or "")
        local title = New("TextLabel", {
            Position = UDim2.fromOffset(2, 0),
            Size = UDim2.new(1, -28, 1, 0),
            BackgroundTransparency = 1,
            FontFace = F.Semibold,
            TextSize = 13,
            TextColor3 = theme:Slot("TextMuted"),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = titleText,
            Parent = head,
        })
        local headingName = options.Icon or options.IconName
        local headingIcon = headingName and icon(head, headingName, 16, theme.TextMuted)
        local updateBadge
        local headerRight = 30
        if badge then
            local btext = tostring(badge)
            local badgeW = math.ceil(measureText(btext, 10, F.Bold)) + 10
            local bd = New("TextLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                Size = UDim2.fromOffset(0, 16),
                BackgroundColor3 = theme:Slot("Overlay"),
                BorderSizePixel = 0,
                FontFace = F.Bold,
                TextSize = 10,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = btext,
                Parent = head,
            })
            corner(bd, 4)
            theme:Bind(bd, "TextColor3", "AccentText")
            padding(bd, 0, 5, 0, 5)
            updateBadge = function()
                local left = title.Position.X.Offset
                local width = math.max(0, head.AbsoluteSize.X / (state.scale or 1) - left - headerRight)
                local badgeWidth = math.min(badgeW, math.floor(width * 0.4))
                local gap = badgeWidth >= 16 and 8 or 0
                bd.Visible = gap > 0
                local available = math.max(0, width - (gap > 0 and badgeWidth + gap or 0))
                local titleWidth = math.min(math.ceil(title.TextBounds.X / (state.scale or 1)), available)
                title.Size = UDim2.new(0, available, 1, 0)
                bd.Size = UDim2.fromOffset(badgeWidth, 16)
                bd.Position = UDim2.new(0, left + titleWidth + gap, 0.5, 0)
            end
            head:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateBadge)
            title:GetPropertyChangedSignal("TextBounds"):Connect(updateBadge)
        end

        local sectionInset = 8
        local body = New("Frame", {
            LayoutOrder = 2,
            Size = UDim2.new(1, 0, 0, 0),
            BackgroundColor3 = theme:Slot("SectionSurface"),
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = sec,
        })
        corner(body, GEO.RowRadius + 2)
        local clip = New("ScrollingFrame", {
            BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
            ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.new(),
            Position = UDim2.fromOffset(0, 5), Size = UDim2.new(1, -3, 1, -10),
            ClipsDescendants = true, ScrollingEnabled = false, Parent = body,
        })
        local rows = New("Frame", {
            Position = UDim2.fromOffset(sectionInset, sectionInset - 5),
            Size = UDim2.new(1, 3 - sectionInset * 2, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = clip,
        })
        local rowLayout = list(rows, GEO.RowGap)

        local chevron = icon(head, "chevron-up", 14, theme.TextMuted)
        local chevronFallback
        if chevron then
            chevron.Position = UDim2.new(1, -18, 0.5, -7)
        else
            chevronFallback = New("TextLabel", {
                Position = UDim2.new(1, -22, 0, 0),
                Size = UDim2.new(0, 20, 1, 0),
                BackgroundTransparency = 1,
                FontFace = F.Semibold,
                TextSize = 15,
                TextColor3 = theme:Slot("TextMuted"),
                Text = "⌃",
                Parent = head,
            })
        end

        local section = { Frame = sec, Rows = rows, Body = body, Header = head, _tab = tab, Collapsed = false }
        section._parent = host
        function section:_layoutHeader(floating)
            local inset = floating and 0 or 2
            local size = floating and 20 or 16
            local arrow = floating and 22 or 16
            local button = self.PopOutButton
            local hasButton = button and self.PopOutButtonVisible and self.PopOutEnabled
            local buttonSize = floating and 24 or 20
            local buttonSpace = hasButton and buttonSize + 6 or 0
            local hasChevron = not options.DisableCollapsing
            headerRight = buttonSpace + (hasChevron and arrow + 8 or 4)
            head.Size = UDim2.new(1, 0, 0, floating and 26 or GEO.SectionHeadH)
            if headingIcon then
                headingIcon.Size = UDim2.fromOffset(size, size)
                headingIcon.AnchorPoint = Vector2.new(0, 0.5)
                headingIcon.Position = UDim2.new(0, inset, 0.5, 0)
                inset += size + (floating and 9 or 6)
            end
            title.Position = UDim2.fromOffset(inset, 0)
            title.Size = UDim2.new(1, -inset - headerRight, 1, 0)
            title.TextSize = floating and 16 or 13
            local indicator = chevron or chevronFallback
            indicator.Visible = hasChevron
            indicator.AnchorPoint = Vector2.new(1, 0.5)
            indicator.Size = UDim2.fromOffset(arrow, arrow)
            indicator.Position = UDim2.new(1, -buttonSpace, 0.5, 0)
            if button then
                button.Visible = hasButton == true
                button.AnchorPoint = Vector2.new(1, 0.5)
                button.Position = UDim2.fromScale(1, 0.5)
                button.Size = UDim2.fromOffset(buttonSize, buttonSize)
            end
            if chevronFallback then chevronFallback.TextSize = arrow end
            if updateBadge then updateBadge() end
        end
        section:_layoutHeader(false)
        table.insert(state.sections, section)

        local sectionAnimating = false
        local function setResizing(value)
            if sectionAnimating == value then return end
            sectionAnimating = value
            if value then
                clip.ScrollBarThickness = 0
                if section.PoppedOut then
                    section._resizingParent = sec.Parent
                    sec.Parent:SetAttribute("Resizing", true)
                else
                    tab._resizing = (tab._resizing or 0) + 1
                    tab._scroller.ScrollBarThickness = 0
                end
            elseif section._resizingParent then
                local holder = section._resizingParent
                section._resizingParent = nil
                if holder.Parent then holder:SetAttribute("Resizing", nil) end
            else
                tab._resizing = math.max(0, (tab._resizing or 1) - 1)
                tab._refreshScroll()
            end
        end

        local function contentHeight()
            local scale = math.max(0.01, state.scale or 1)
            local rowsHeight = math.ceil(rowLayout.AbsoluteContentSize.Y / scale)
            local height = rowsHeight > 0 and rowsHeight + sectionInset * 2 or 0
            local limit = section.MaxHeight or math.huge
            local fixed = not section.PoppedOut and section.DockedHeight
            if fixed then limit = math.min(limit, math.max(0, fixed - head.Size.Y.Offset - GEO.SectionHeadGap)) end
            clip.ScrollingEnabled = height > limit
            clip.ScrollBarThickness = clip.ScrollingEnabled and not sectionAnimating and 3 or 0
            clip.CanvasSize = UDim2.fromOffset(0, clip.ScrollingEnabled and math.max(0, height - 10) or 0)
            if not clip.ScrollingEnabled then clip.CanvasPosition = Vector2.zero end
            return fixed and limit or math.min(height, limit)
        end

        local sectionAnimationGeneration = 0
        local sectionTarget

        local function resizeBody(animate)
            if not body.Parent then return end
            animate = animate and state.motion ~= false and (not state.animations or state.animations.Groupbox ~= false)
            local height = section.Collapsed and 0 or contentHeight()
            local target = UDim2.new(1, 0, 0, height)
            local gap = UDim.new(0, section.Collapsed and 0 or GEO.SectionHeadGap)
            if animate and sectionAnimating and sectionTarget == target then return end
            setResizing(animate)
            sectionTarget = target
            body.Visible = true
            if animate then
                sectionAnimationGeneration = sectionAnimationGeneration + 1
                local generation = sectionAnimationGeneration
                local animation = tween(body, 0.28, { Size = target }, Enum.EasingStyle.Quint)
                tween(sectionLayout, 0.28, { Padding = gap }, Enum.EasingStyle.Quint)
                completed(animation, function()
                    if generation ~= sectionAnimationGeneration or not body.Parent then return end
                    setResizing(false)
                    local finalHeight = section.Collapsed and 0 or contentHeight()
                    if finalHeight ~= height then resizeBody(true) end
                end)
            else
                sectionAnimationGeneration = sectionAnimationGeneration + 1
                killTween(body, "Size")
                killTween(sectionLayout, "Padding")
                body.Size = target
                sectionLayout.Padding = gap
            end
        end

        function section:SetCollapsed(value, immediate)
            if state.motion == false or state.animations and state.animations.Groupbox == false then immediate = true end
            local collapsed = value == true
            if self.Collapsed == collapsed then return end
            self.Collapsed = collapsed
            closeAllPops()
            context.input.Cancel()
            if not collapsed then body.Visible = true end
            rows.Interactable = not collapsed
            if chevron then
                if immediate then
                    killTween(chevron, "Rotation")
                    chevron.Rotation = collapsed and 180 or 0
                else
                    tween(chevron, 0.22,
                        { Rotation = collapsed and 180 or 0 }, Enum.EasingStyle.Quart)
                end
            elseif chevronFallback then
                chevronFallback.Text = collapsed and "⌄" or "⌃"
            end
            resizeBody(not immediate)
        end

        function section:ToggleCollapsed()
            self:SetCollapsed(not self.Collapsed)
        end

        function section:Collapse()
            self:SetCollapsed(true)
        end

        function section:Expand()
            self:SetCollapsed(false)
        end

        function section:IsCollapsed()
            return self.Collapsed
        end

        head.Activated:Connect(function()
            if section._dragged or options.DisableCollapsing then return end
            if section._popOutInput or section._popOutPressedAt and os.clock() - section._popOutPressedAt < .2 then return end
            section:ToggleCollapsed()
        end)
        head.MouseEnter:Connect(function()
            if chevron then
                tween(chevron, 0.12, { ImageColor3 = theme.Text })
            elseif chevronFallback then
                chevronFallback.TextColor3 = theme.Text
            end
        end)
        head.MouseLeave:Connect(function()
            if chevron then
                tween(chevron, 0.12, { ImageColor3 = theme.TextMuted })
            elseif chevronFallback then
                chevronFallback.TextColor3 = theme.TextMuted
            end
        end)
        rowLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            if not section.Collapsed then resizeBody(sectionAnimating) end
        end)
        task.defer(function()
            if body.Parent and not section.Collapsed and not sectionAnimating then resizeBody(false) end
        end)

        context.install(section)
        section.Title = title
        function section:Resize(instant) resizeBody(instant == false) end
        local function dimension(value)
            if value == nil or value == "Auto" then return nil end
            assert(type(value) == "number" and value > 0 and value < math.huge, "Section size must be a positive number or Auto")
            return value
        end
        function section:_layoutDockedSize()
            local width = self.DockedWidth
            local size = UDim2.new(1, 0, 0, 0)
            if not self.PoppedOut and width and sec.Parent then
                local available = sec.Parent.AbsoluteSize.X / math.max(.01, state.scale or 1)
                size = UDim2.fromOffset(math.min(width, math.max(0, available)), 0)
            end
            if sec.Size ~= size then sec.Size = size end
        end
        function section:SetWidth(value)
            self.DockedWidth = dimension(value)
            self:_layoutDockedSize()
            if self.PopOutWidth == "Auto" and self._refreshPopOutWidth then self:_refreshPopOutWidth() end
        end
        function section:SetHeight(value)
            self.DockedHeight = dimension(value)
            resizeBody(false)
        end
        local parentSizeConnection
        local function watchParent()
            if parentSizeConnection then parentSizeConnection:Disconnect() end
            if sec.Parent then
                parentSizeConnection = sec.Parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                    section:_layoutDockedSize()
                end)
            end
            section:_layoutDockedSize()
        end
        sec:GetPropertyChangedSignal("Parent"):Connect(watchParent)
        sec.Destroying:Once(function()
            if parentSizeConnection then parentSizeConnection:Disconnect() end
        end)
        watchParent()
        function section:SetText(value)
            title.Text = tostring(value)
            self:RefreshPopOutPlaceholder()
        end
        function section:SetVisible(value)
            self.Hidden = not value
            sec.Visible = not self.Hidden
            self:RefreshPopOutPlaceholder()
        end
        function section:SetOrder(value) sec.LayoutOrder = value self:RefreshPopOutPlaceholder() end
        function section:Destroy() sec:Destroy() end
        sec.Destroying:Once(function()
            setResizing(false)
            local index = table.find(state.sections, section)
            if index then table.remove(state.sections, index) end
        end)
        function section:SetMaxHeight(height)
            self.MaxHeight = height
            resizeBody(false)
        end
        section:SetWidth(options.Width)
        section:SetHeight(options.Height)
        context.decorateSection(section, options)
        return section
    end

    function context.decorateSubTab(sub, tab)
        function sub:AddGroupbox(value, side)
            local info = type(value) == "table" and value or { Name = value }
            local target = self
            side = side or info.Side
            if side then
                if not self.Sides then
                    local holder = self:DependencyBox()
                    local layout = holder.Frame:FindFirstChildOfClass("UIListLayout")
                    layout.FillDirection = Enum.FillDirection.Horizontal
                    layout.Padding = UDim.new(0, GEO.GridGap)
                    self.Sides = { holder:DependencyBox(), holder:DependencyBox() }
                    for _, column in ipairs(self.Sides) do column.Frame.Size = UDim2.new(0.5, -GEO.GridGap / 2, 0, 0) end
                end
                target = self.Sides[(side == 2 or side == "Right") and 2 or 1]
            end
            return newSection(tab, info, nil, target)
        end
        sub.Section = sub.AddGroupbox
        function sub:AddLeftGroupbox(name) return self:AddGroupbox(name, 1) end
        function sub:AddRightGroupbox(name) return self:AddGroupbox(name, 2) end
    end

    local tabGeneration = 0
    local function switchTab(tab)
        local previous = state.activeTab
        if tab.Destroyed or not tab.Button.Visible or tab == previous or state.closed or state.min or state.destroyed then return end

        context.input.Cancel()
        closeAllPops()
        if state.listening then state.listening._cancel() end
        tabGeneration = tabGeneration + 1
        local generation = tabGeneration
        local incoming = tab._scroller
        local outgoing = previous and previous._scroller
        local direction = previous and (tab._index > previous._index and 1 or -1) or 1
        local side = state.direction
        local vertical = side == "top" or side == "bottom"
        if side == "left" or side == "top" then direction = -1
        elseif side == "right" or side == "bottom" then direction = 1 end
        local span = vertical and content.AbsoluteSize.Y or content.AbsoluteSize.X
        local offset = state.swipe
        if offset and offset > 1 then offset = offset * (state.scale or 1) / math.max(1, span) end
        direction *= math.min(1, offset or 1)
        local shift = UDim2.fromScale(vertical and 0 or direction, vertical and direction or 0)
        local reversing = outgoing and incoming.Visible

        for _, other in ipairs(state.tabs) do
            local scroller = other._scroller
            killTween(scroller, "Position")
            scroller.Interactable = false
            scroller.ScrollingEnabled = false
            if other ~= previous and other ~= tab then
                scroller.Visible = false
                other.Page.Visible = false
                scroller.Position = UDim2.new(0, 0, 0, 0)
            end
        end

        state.activeTab = tab
        if previous then previous._setActive(false) end
        tab._setActive(true)
        if state.onTabSelected then state.onTabSelected(tab) end

        if not outgoing or state.motion == false or state.animations and state.animations.TabSwitch == false then
            if outgoing then outgoing.Visible = false previous.Page.Visible = false end
            tab.Page.Visible = true
            incoming.Position = UDim2.new(0, 0, 0, 0)
            incoming.Visible = true
            incoming.Interactable = true
            incoming.ScrollingEnabled = true
            return
        end

        if not reversing then
            incoming.Position = outgoing.Position + shift
            incoming.CanvasPosition = Vector2.new(0, 0)
        end

        tab.Page.Visible = true
        incoming.Visible = true
        outgoing.Visible = true

        local duration = state.tabTime or math.clamp(0.28 * math.max(math.abs(incoming.Position.X.Scale), math.abs(incoming.Position.Y.Scale)), 0.12, 0.28)
        tween(outgoing, duration, { Position = UDim2.new() - shift }, Enum.EasingStyle.Quart)
        local arrival = tween(incoming, duration, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Quart)
        completed(arrival, function()
            if generation ~= tabGeneration or state.destroyed or not incoming.Parent then return end
            outgoing.Visible = false
            previous.Page.Visible = false
            outgoing.Position = UDim2.new(0, 0, 0, 0)
            incoming.Interactable = true
            incoming.ScrollingEnabled = true
        end)
    end

    local function addTab(name, iconName)
        local btn = New("TextButton", {
            LayoutOrder = #state.tabs + 1,
            Size = UDim2.new(1, 0, 0, GEO.TabH),
            BackgroundTransparency = 1,
            BackgroundColor3 = theme:Slot("Text"),
            Text = tostring(name or "Tab"),
            FontFace = F.Medium,
            TextSize = 14,
            TextColor3 = theme.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            Parent = tabsHolder,
        })
        corner(btn, 6)
        local ic = iconName and icon(btn, iconName, 16, theme.TextMuted)
        if ic then ic.ZIndex = 2 end
        local inset = padding(btn, 0, 12, 0, ic and 38 or 12)
        local function layoutTab(compact)
            local text = tostring(name or "Tab")
            if compact then
                local stop = utf8.offset(text, 2)
                text = ic and "" or text:sub(1, stop and stop - 1 or -1)
            end
            btn.Text = text
            btn.TextXAlignment = compact and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
            inset.PaddingLeft = UDim.new(0, compact and 0 or ic and 38 or 12)
            inset.PaddingRight = UDim.new(0, compact and 0 or 12)
            if ic then
                ic.AnchorPoint = Vector2.new(0.5, 0.5)
                ic.Position = compact and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, -18, 0.5, 0)
                local size = compact and 18 or 16
                ic.Size = UDim2.fromOffset(size, size)
            end
        end
        layoutTab(false)

        local scroller = New("ScrollingFrame", {
            Size = UDim2.new(1, -4, 1, -21),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            ScrollBarThickness = 0,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingEnabled = false,
            Interactable = false,
            Visible = false,
            Parent = content,
        })
        local page = New("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Visible = false,
            Parent = scroller,
        })
        padding(page, GEO.ContentPadT, math.max(6, GEO.ContentPadS - 4), math.max(0, GEO.ContentPadB - 21), GEO.ContentPadS)
        local pageList = list(page, GEO.SectionGap)

        local tab = {
            Name = name,
            Button = btn,
            Icon = ic,
            _layoutTab = layoutTab,
            Page = page,
            _scroller = scroller,
            _index = #state.tabs + 1,
            Columns = nil,
            _nextCol = 1,
            _pageList = pageList,
        }

        function tab._refreshScroll()
            if not scroller.Parent then return end
            local overflow = page.AbsoluteSize.Y > scroller.AbsoluteSize.Y + 1
            scroller.ScrollBarThickness = overflow and (tab._resizing or 0) == 0 and 4 or 0
        end
        page:GetPropertyChangedSignal("AbsoluteSize"):Connect(tab._refreshScroll)
        scroller:GetPropertyChangedSignal("AbsoluteSize"):Connect(tab._refreshScroll)
        local hovered = false
        local selected = false
        local function render()
            local foreground = (selected or (hovered and state.deviceMode ~= "mobile"))
                and theme.Text or theme.TextMuted
            if state.deviceMode == "mobile" then
                killTween(btn, "BackgroundTransparency")
                killTween(btn, "BackgroundColor3")
                btn.BackgroundTransparency = 1
                tween(btn, 0.10, { TextColor3 = foreground })
            else
                tween(btn, 0.12, {
                    BackgroundColor3 = theme.Text,
                    BackgroundTransparency = selected and (hovered and 0.87 or 0.90) or (hovered and 0.95 or 1),
                    TextColor3 = foreground,
                })
            end
            if ic then tween(ic, 0.12, { ImageColor3 = foreground }) end
            btn.FontFace = selected and F.Semibold or F.Medium
        end
        local lastText, lastMuted = theme.Text, theme.TextMuted
        theme:Watch(btn, function()
            if lastText == theme.Text and lastMuted == theme.TextMuted then return end
            lastText, lastMuted = theme.Text, theme.TextMuted
            render()
        end)
        local function setActive(active)
            selected = active
            render()
        end
        function tab:Hover(value) hovered = value == true render() end
        btn.MouseEnter:Connect(function()
            hovered = true
            render()
        end)
        btn.MouseLeave:Connect(function()
            hovered = false
            render()
        end)
        btn.Activated:Connect(function()
            if not state.mobileSuppressTabActivation and not state.mobileSegmentDragging then
                switchTab(tab)
            end
        end)
        btn.InputBegan:Connect(function(input)
            if state.onMobileSegmentPress then state.onMobileSegmentPress(tab, input) end
        end)
        tab._setActive = setActive

        function tab:Select()
            switchTab(tab)
        end

        local empty
        function tab._searchLayout(query, matches)
            if tab.IsKeyTab or tab.IsCustomTab then return end
            local any = matches[page]
            if tab.Columns then
                local left, right = tab.Columns[1], tab.Columns[2]
                any = matches[left] or matches[right]
                local center = query ~= "" and any and not (matches[left] and matches[right])
                left.Position = center and UDim2.new(0.25, GEO.GridGap / 4, 0, 0) or UDim2.new()
                right.Position = center and left.Position or UDim2.new(0.5, GEO.GridGap / 2, 0, 0)
            end
            if query ~= "" and not any and not empty then
                empty = New("TextLabel", {
                    Name = "NoResults", Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1,
                    Text = "No matches in this tab", TextSize = 14, FontFace = F.Medium,
                    TextColor3 = theme:Slot("TextMuted"), Parent = page,
                })
            end
            if empty then empty.Visible = query ~= "" and not any end
        end
        function tab:SetColumns(n)
            if n ~= 2 then return end
            if tab.Columns then return end
            pageList:Destroy()
            tab.Columns = {}
            for i = 1, 2 do
                local col = New("Frame", {
                    Position = UDim2.new(0.5 * (i - 1), (i == 1) and 0 or GEO.GridGap / 2, 0, 0),
                    Size = UDim2.new(0.5, -(GEO.GridGap / 2), 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Parent = page,
                })
                list(col, GEO.SectionGap)
                tab.Columns[i] = col
            end
            local nextColumn = 1
            for _, section in ipairs(state.sections) do
                if section._tab == tab and not section._parent and not section.PoppedOut then
                    local frame = section.Frame
                    frame.Size = UDim2.new(1, 0, 0, 0)
                    frame.Position = UDim2.new(0, 0, 0, 0)
                    frame.Parent = tab.Columns[nextColumn]
                    nextColumn = nextColumn == 1 and 2 or 1
                end
            end
            tab._nextCol = nextColumn

        end

        function tab:RefreshSides()
            for _, section in ipairs(state.sections) do
                if section._tab == self and section.Frame.Parent then section:Resize(true) end
            end
            self._refreshScroll()
        end
        tab.Resize = tab.RefreshSides
        function tab:Section(name2, badge2)
            return newSection(tab, name2, badge2)
        end

        context.decorateTab(tab)
        table.insert(state.tabs, tab)
        popovers.TrackScroll(tab)
        if not state.activeTab then
            state.activeTab = tab
            page.Visible = true
            scroller.Visible = true
            scroller.Interactable = true
            scroller.ScrollingEnabled = true
            setActive(true)
        end
        return tab
    end

    return addTab
end
