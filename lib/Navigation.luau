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
    local normCfg = context.normCfg
    local addToggle = context.addToggle
    local addSlider = context.addSlider
    local addProgressBar = context.addProgressBar
    local addDropdown = context.addDropdown
    local addKeybind = context.addKeybind
    local addColorPicker = context.addColorPicker
    local addInput = context.addInput
    local addButton = context.addButton
    local addParagraph = context.addParagraph
    local addImage = context.addImage
    local addRowContainer = context.addRowContainer
    local closeAllPops = popovers.CloseAll

    local function newSection(tab, name, badge)
        local parent = tab.Page
        if tab.Columns then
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

        list(sec, GEO.SectionHeadGap)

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
            TextSize = 12,
            TextColor3 = theme.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = titleText,
            Parent = head,
        })
        if badge then
            local btext = tostring(badge)
            local titleW = math.ceil(measureText(titleText, 12, F.Semibold))
            local badgeW = math.ceil(measureText(btext, 10, F.Bold)) + 10
            local bd = New("TextLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                Size = UDim2.fromOffset(0, 16),
                BackgroundColor3 = theme.Overlay,
                BorderSizePixel = 0,
                FontFace = F.Bold,
                TextSize = 10,
                TextColor3 = theme.Accent,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = btext,
                Parent = head,
            })
            corner(bd, 4)
            padding(bd, 0, 5, 0, 5)
            local function layoutHeading()
                local width = math.max(0, head.AbsoluteSize.X / (state.scale or 1) - 28)
                local badgeWidth = math.min(badgeW, math.floor(width * 0.4))
                local gap = badgeWidth >= 16 and 8 or 0
                bd.Visible = gap > 0
                local available = math.max(0, width - (gap > 0 and badgeWidth + gap or 0))
                local titleWidth = math.min(titleW, available)
                title.Size = UDim2.new(0, available, 1, 0)
                bd.Size = UDim2.fromOffset(badgeWidth, 16)
                bd.Position = UDim2.new(0, 2 + titleWidth + gap, 0.5, 0)
            end
            head:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutHeading)
            layoutHeading()
        end

        local body = New("Frame", {
            LayoutOrder = 2,
            Size = UDim2.new(1, 0, 0, 0),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Parent = sec,
        })
        local rows = New("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = body,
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
                TextColor3 = theme.TextMuted,
                Text = "⌃",
                Parent = head,
            })
        end

        local section = { Frame = sec, Rows = rows, Body = body, Header = head, _tab = tab, Collapsed = false }
        table.insert(state.sections, section)

        local function contentHeight()
            local scale = math.max(0.01, state.scale or 1)
            return math.max(0, math.ceil(rowLayout.AbsoluteContentSize.Y / scale))
        end

        local function resizeBody(animate)
            if not body.Parent then return end
            local height = section.Collapsed and 0 or contentHeight()
            local target = UDim2.new(1, 0, 0, height)
            if body.Size == target then
                killTween(body, "Size")
                return
            end
            if animate then
                tween(body, 0.22, { Size = target }, Enum.EasingStyle.Quart)
            else
                killTween(body, "Size")
                body.Size = target
            end
        end

        function section:SetCollapsed(value, immediate)
            local collapsed = value == true
            if self.Collapsed == collapsed then return end
            self.Collapsed = collapsed
            closeAllPops()
            context.input.Cancel()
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
            if not section.Collapsed then resizeBody(false) end
        end)
        task.defer(function()
            if body.Parent and not section.Collapsed then resizeBody(false) end
        end)

        function section:Toggle(a, b) return addToggle(section, normCfg(a, b)) end
        function section:Slider(a, b) return addSlider(section, normCfg(a, b)) end
        function section:ProgressBar(a, b) return addProgressBar(section, normCfg(a, b)) end
        function section:Dropdown(a, b) return addDropdown(section, normCfg(a, b)) end
        function section:Keybind(a, b) return addKeybind(section, normCfg(a, b)) end
        function section:ColorPicker(a, b) return addColorPicker(section, normCfg(a, b)) end
        function section:Input(a, b) return addInput(section, normCfg(a, b)) end
        function section:Button(a, b) return addButton(section, normCfg(a, b)) end
        function section:Paragraph(a, b) return addParagraph(section, normCfg(a, b)) end
        function section:Image(a, b) return addImage(section, normCfg(a, b)) end
        function section:Row(a, b) return addRowContainer(section, normCfg(a, b)) end
        return section
    end

    local tabGeneration = 0
    local function switchTab(tab)
        local previous = state.activeTab
        if tab == previous or state.closed or state.min or state.destroyed then return end

        context.input.Cancel()
        closeAllPops()
        if state.listening then state.listening._cancel() end
        tabGeneration = tabGeneration + 1
        local generation = tabGeneration
        local incoming = tab._scroller
        local outgoing = previous and previous._scroller
        local direction = previous and (tab._index > previous._index and 1 or -1) or 1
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

        if not outgoing then
            tab.Page.Visible = true
            incoming.Position = UDim2.new(0, 0, 0, 0)
            incoming.Visible = true
            incoming.Interactable = true
            incoming.ScrollingEnabled = true
            return
        end

        if not reversing then
            incoming.Position = UDim2.new(outgoing.Position.X.Scale + direction, outgoing.Position.X.Offset, 0, 0)
            incoming.CanvasPosition = Vector2.new(0, 0)
        end

        tab.Page.Visible = true
        incoming.Visible = true
        outgoing.Visible = true

        local duration = math.clamp(0.28 * math.abs(incoming.Position.X.Scale), 0.12, 0.28)
        tween(outgoing, duration, { Position = UDim2.new(-direction, 0, 0, 0) }, Enum.EasingStyle.Quart)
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
            BackgroundColor3 = theme.RowHover,
            Text = tostring(name or "Tab"),
            FontFace = F.Medium,
            TextSize = 13,
            TextColor3 = theme.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            Parent = tabsHolder,
        })
        corner(btn, 6)
        local ic = iconName and icon(btn, iconName, 16, theme.TextMuted)
        if ic then
            ic.AnchorPoint = Vector2.new(0, 0.5)
            ic.Position = UDim2.new(0, -26, 0.5, 0)
            ic.ZIndex = 2
            padding(btn, 0, 12, 0, 38)
        else
            padding(btn, 0, 12, 0, 12)
        end

        local scroller = New("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            ScrollBarThickness = 4,
            ScrollBarImageColor3 = theme.LineStrong,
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
        padding(page, GEO.ContentPadT, GEO.ContentPadS, GEO.ContentPadB, GEO.ContentPadS)
        local pageList = list(page, GEO.SectionGap)

        local tab = {
            Name = name,
            Button = btn,
            Page = page,
            _scroller = scroller,
            _index = #state.tabs + 1,
            Columns = nil,
            _nextCol = 1,
            _pageList = pageList,
        }

        local hovered = false
        local selected = false
        local function render()
            local foreground = (selected or hovered) and theme.Text or theme.TextMuted
            tween(btn, 0.12, {
                BackgroundColor3 = selected and theme.RowHover or theme.Overlay,
                BackgroundTransparency = (selected or hovered) and 0 or 1,
                TextColor3 = foreground,
            })
            if ic then tween(ic, 0.12, { ImageColor3 = foreground }) end
            btn.FontFace = selected and F.Semibold or F.Medium
        end
        local function setActive(active)
            selected = active
            render()
        end
        btn.MouseEnter:Connect(function()
            hovered = true
            render()
        end)
        btn.MouseLeave:Connect(function()
            hovered = false
            render()
        end)
        btn.Activated:Connect(function()
            switchTab(tab)
        end)
        tab._setActive = setActive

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
                if section._tab == tab then
                    local frame = section.Frame
                    frame.Size = UDim2.new(1, 0, 0, 0)
                    frame.Position = UDim2.new(0, 0, 0, 0)
                    frame.Parent = tab.Columns[nextColumn]
                    nextColumn = nextColumn == 1 and 2 or 1
                end
            end
            tab._nextCol = nextColumn

            local minColumnWidth = GEO.FieldW + GEO.RowPad * 2 + GEO.ControlGap + GEO.Swatch
            local minimumTwoColumnWidth = minColumnWidth * 2 + GEO.GridGap

            local function updateColumnLayout()
                if not page.Parent then return end
                local col1, col2 = tab.Columns[1], tab.Columns[2]
                local scale = math.max(0.01, state.scale or 1)
                local available = math.max(0, page.AbsoluteSize.X / scale - GEO.ContentPadS * 2)
                if available < minimumTwoColumnWidth then
                    local nextPosition = UDim2.new(0, 0, 0,
                        math.ceil(col1.AbsoluteSize.Y / scale) + GEO.SectionGap)
                    if col1.Position ~= UDim2.fromOffset(0, 0) then
                        col1.Position = UDim2.fromOffset(0, 0)
                    end
                    if col1.Size ~= UDim2.new(1, 0, 0, 0) then
                        col1.Size = UDim2.new(1, 0, 0, 0)
                    end
                    if col2.Position ~= nextPosition then col2.Position = nextPosition end
                    if col2.Size ~= UDim2.new(1, 0, 0, 0) then
                        col2.Size = UDim2.new(1, 0, 0, 0)
                    end
                else
                    local firstPosition = UDim2.fromOffset(0, 0)
                    local secondPosition = UDim2.new(0.5, GEO.GridGap / 2, 0, 0)
                    local nextSize = UDim2.new(0.5, -(GEO.GridGap / 2), 0, 0)
                    if col1.Position ~= firstPosition then col1.Position = firstPosition end
                    if col1.Size ~= nextSize then col1.Size = nextSize end
                    if col2.Position ~= secondPosition then col2.Position = secondPosition end
                    if col2.Size ~= nextSize then col2.Size = nextSize end
                end
            end

            page:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateColumnLayout)
            tab.Columns[1]:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateColumnLayout)
            updateColumnLayout()
        end

        function tab:Section(name2, badge2)
            return newSection(tab, name2, badge2)
        end

        table.insert(state.tabs, tab)
        popovers.TrackScroll(tab)
        if #state.tabs == 1 then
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
