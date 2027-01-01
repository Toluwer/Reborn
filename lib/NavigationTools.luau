return function(ctx, components)
    local state = ctx.state
    function ctx.decorateSection(section, options)
        local original = section.Frame.Parent
        local panel, dock, drag, widthConnection
        section.PoppedOut = false
        section.PopOutEnabled = options.PopOutEnabled ~= false and options.DisablePopOut ~= true
        section.PopOutButtonVisible = options.PopOutButton == true
        section.PopOutWidth, section.PopOutHeight =
            options.Width or options.PopOutWidth or "Auto", options.MaxPopOutHeight
        section.PopOutFixedHeight = options.Height ~= "Auto" and options.Height or nil
        section.PopOutMaxWidth = options.MaxPopOutWidth
        local function popOutWidth()
            if section.PopOutWidth == "Auto" then
                return original.AbsoluteSize.X / math.max(0.01, state.scale or 1) + 24
            end
            return section.PopOutWidth or 300
        end
        function section:_refreshPopOutWidth()
            if panel then
                panel:SetWidth(popOutWidth())
            end
        end
        local popButton = ctx.New("TextButton", {
            Name = "PopOutSection",
            Text = "",
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            BackgroundColor3 = ctx.theme:Slot("Overlay"),
            BorderSizePixel = 0,
            ZIndex = section.Header.ZIndex + 1,
            Parent = section.Header,
        })
        ctx.corner(popButton, 4)
        local openIcon = ctx.icon(popButton, "external-link", 14, ctx.theme.TextMuted)
        local dockIcon = ctx.icon(popButton, "panel-top", 14, ctx.theme.TextMuted)
        local hasOpenIcon = openIcon and openIcon.Image ~= ""
        local hasDockIcon = dockIcon and dockIcon.Image ~= ""
        for _, glyph in pairs({ openIcon, dockIcon }) do
            glyph.AnchorPoint = Vector2.new(0.5, 0.5)
            glyph.Position = UDim2.fromScale(0.5, 0.5)
            glyph.ZIndex = popButton.ZIndex
            ctx.theme:Bind(glyph, "ImageColor3", "TextMuted")
        end
        local fallback
        if not hasOpenIcon or not hasDockIcon then
            fallback = ctx.New("TextLabel", {
                BackgroundTransparency = 1,
                Text = "↗",
                TextSize = 15,
                Size = UDim2.fromScale(1, 1),
                TextColor3 = ctx.theme:Slot("TextMuted"),
                ZIndex = popButton.ZIndex,
                Parent = popButton,
            })
        end
        local tooltip = { Tooltip = "Pop out section" }
        if ctx.tipHover then
            ctx.tipHover(popButton, tooltip, { popButton })
        end
        section.PopOutButton = popButton
        local function refreshButton()
            if openIcon then
                openIcon.Visible = not section.PoppedOut
            end
            if dockIcon then
                dockIcon.Visible = section.PoppedOut
            end
            if fallback then
                fallback.Visible = section.PoppedOut and not hasDockIcon or not section.PoppedOut and not hasOpenIcon
                fallback.Text = section.PoppedOut and "↙" or "↗"
            end
            tooltip.Tooltip = section.PoppedOut and "Dock section" or "Pop out section"
            section:_layoutHeader(section.PoppedOut)
        end
        function section:SetPopOutButtonVisible(value)
            self.PopOutButtonVisible = value == true
            refreshButton()
        end
        popButton.InputBegan:Connect(function(input)
            if
                input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch
            then
                section._popOutPressedAt = os.clock()
                section._popOutInput = input
            end
        end)
        popButton.InputEnded:Connect(function(input)
            if section._popOutInput ~= input then
                return
            end
            task.delay(0.1, function()
                if section._popOutInput == input then
                    section._popOutInput = nil
                end
            end)
        end)
        popButton.Activated:Connect(function()
            section._popOutPressedAt = os.clock()
            section:TogglePoppedOut()
        end)
        popButton.MouseEnter:Connect(function()
            ctx.tween(popButton, 0.1, { BackgroundTransparency = 0.25 })
        end)
        popButton.MouseLeave:Connect(function()
            ctx.tween(popButton, 0.1, { BackgroundTransparency = 1 })
        end)
        function section:RefreshPopOutPlaceholder()
            if dock then
                dock.Text = "Dock " .. self.Title.Text
                dock.LayoutOrder = self.Frame.LayoutOrder
                dock.Visible = not self.Hidden and self.Frame.Visible
            end
            if panel then
                panel:SetVisible(not self.Hidden and self.Frame.Visible)
            end
        end
        function section:SetDescription(text)
            if not self.Description then
                self.Description = self:Label("")
                self.Description._row.LayoutOrder = -1000
            end
            self.Description:Set(text or "")
            self.Description:SetVisible(text ~= nil and text ~= "")
        end
        function section:SetPopOutWidth(width)
            assert(
                width == nil or width == "Auto" or type(width) == "number" and width > 0 and width < math.huge,
                "Pop-out width must be a positive number or Auto"
            )
            self.PopOutWidth = width or "Auto"
            self:_refreshPopOutWidth()
        end
        function section:SetWidth(width)
            self:SetPopOutWidth(width)
        end
        function section:SetHeight(height)
            assert(
                height == nil or height == "Auto" or type(height) == "number" and height > 0 and height < math.huge,
                "Pop-out height must be a positive number or Auto"
            )
            self.PopOutFixedHeight = height ~= "Auto" and height or nil
            if panel then
                panel:SetHeight(self.PopOutFixedHeight)
            end
        end
        function section:SetMaxPopOutWidth(width)
            assert(
                width == nil or type(width) == "number" and width > 0 and width < math.huge,
                "Maximum pop-out width must be a positive number or nil"
            )
            self.PopOutMaxWidth = width
            if panel then
                panel:SetMaxWidth(width)
            end
        end
        function section:SetMaxPopOutHeight(height)
            self.PopOutHeight = height
            if panel then
                panel.MaxHeight = height
                panel:Resize()
            end
        end
        function section:SetPoppedOut(value, position)
            value = value == true
            if self.PoppedOut == value or not ctx.panel or value and not self.PopOutEnabled then
                return
            end
            ctx.closeAllPops()
            self:Resize(true)
            if self.BeforePopOut then
                self.BeforePopOut(value)
            end
            self.PoppedOut = value
            self:_layoutHeader(value)
            if value then
                original = self.Frame.Parent
                panel = ctx.panel({
                    Width = popOutWidth(),
                    Height = self.PopOutFixedHeight,
                    MaxWidth = self.PopOutMaxWidth,
                    Position = position,
                })
                panel.MaxHeight = self.PopOutHeight
                widthConnection = original:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                    if self.PopOutWidth == "Auto" then
                        self:_refreshPopOutWidth()
                    end
                end)
                self.Frame.Parent = panel.Rows
                drag = ctx.owner:MakeDraggable(panel.Frame, self.Header, self)
                dock = ctx.New("TextButton", {
                    Size = UDim2.new(1, 0, 0, 32),
                    Text = "Dock " .. self.Title.Text,
                    TextSize = 13,
                    BackgroundColor3 = ctx.theme.Overlay,
                    TextColor3 = ctx.theme.TextMuted,
                    BorderSizePixel = 0,
                    FontFace = ctx.F.Medium,
                    LayoutOrder = self.Frame.LayoutOrder,
                    Parent = original,
                })
                ctx.corner(dock, ctx.GEO.RowRadius)
                dock.Activated:Connect(function()
                    self:SetPoppedOut(false)
                end)
            elseif panel then
                widthConnection:Disconnect()
                widthConnection = nil
                drag:Disconnect()
                self._dragged = false
                self.Frame.Parent = original
                dock:Destroy()
                panel:Destroy()
                dock, panel = nil, nil
            end
            self.PopOutFloat, self.PopOutPlaceholder = panel and panel.Frame, dock
            refreshButton()
            self:Resize(false)
            self:RefreshPopOutPlaceholder()
            ctx.owner:Search(ctx.owner.SearchText or "")
            if self.AfterPopOut then
                self.AfterPopOut(value)
            end
        end
        function section:TogglePoppedOut()
            self:SetPoppedOut(not self.PoppedOut)
        end
        refreshButton()
        section.Header.MouseButton2Click:Connect(function()
            section:TogglePoppedOut()
        end)
        section.Frame.Destroying:Once(function()
            if widthConnection then
                widthConnection:Disconnect()
            end
            if dock then
                dock:Destroy()
            end
            if panel and panel.Frame.Parent then
                panel:Destroy()
            end
        end)
        if options.Description then
            section:SetDescription(options.Description)
        end
        if options.Collapsed then
            section:SetCollapsed(true, true)
        end
        if options.MaxHeight then
            section:SetMaxHeight(options.MaxHeight)
        end
        if options.Visible == false then
            section:SetVisible(false)
        end

        section.AddDependencyGroupbox = section.DependencyBox
        function section:Show()
            self:SetVisible(true)
        end
        function section:Hide()
            self:SetVisible(false)
        end
    end

    function ctx.decorateTab(tab)
        local tooltip = {}
        function tab:SetTooltip(text)
            self.Tooltip = text
            tooltip.Tooltip = text or (self.Compact and self.Name or nil)
        end
        if ctx.tipHover then
            ctx.tipHover(tab.Button, tooltip, { tab.Button })
        end
        function tab:UpdateTabInfo()
            local sub = self.SubTabs and self.SubTabs.ActiveTab
            if state.activeTab ~= self then
                return
            end
            if sub then
                ctx.owner:ShowTabInfo(self.Name .. " / " .. sub.Name, sub.Description or self.Description)
            elseif self.Description then
                ctx.owner:ShowTabInfo(self.Name, self.Description)
            else
                ctx.owner:HideTabInfo()
            end
        end
        function tab:SetOrder(value)
            self.Button.LayoutOrder = value
        end
        function tab:SetVisible(value)
            self.Button.Visible = value
            if not value and state.activeTab == self then
                for _, other in ipairs(state.tabs) do
                    if other.Button.Visible then
                        other:Select()
                        return
                    end
                end
                self._scroller.Visible = false
                state.activeTab, ctx.owner.ActiveTab = nil, nil
                ctx.owner:HideTabInfo()
            elseif value and not state.activeTab then
                self:Select()
            end
        end
        function tab:Hide()
            self:SetVisible(false)
        end
        function tab:Show()
            self:SetVisible(true)
            self:Select()
        end
        function tab:Destroy()
            if self.Destroyed then
                return
            end
            self:Hide()
            self.Destroyed = true
            for _, section in ipairs(table.clone(state.sections)) do
                if section._tab == self then
                    section:Destroy()
                end
            end
            local index = table.find(state.tabs, self)
            if index then
                table.remove(state.tabs, index)
            end
            self.Button:Destroy()
            self._scroller:Destroy()
        end
        function tab:AddGroupbox(value, side)
            local info = type(value) == "table" and value or { Name = value }
            side = side or info.Side
            if side then
                self:SetColumns(2)
                self._nextCol = (side == "Right" or side == 2) and 2 or 1
            end
            return self:Section(info)
        end
        local function groupInfo(value, icon, visible, collapsed, fixed)
            if type(value) == "table" then
                return value
            end
            return { Name = value, Icon = icon, Visible = visible, Collapsed = collapsed, DisableCollapsing = fixed }
        end
        function tab:AddLeftGroupbox(...)
            return self:AddGroupbox(groupInfo(...), 1)
        end
        function tab:AddRightGroupbox(...)
            return self:AddGroupbox(groupInfo(...), 2)
        end
        function tab:AddTabbox(info, side)
            local group = self:AddGroupbox(info or {}, side)
            local tabs = group:Tabbox()
            tabs.Group, tabs.MaxHeight = group, group.MaxHeight
            if group.Title.Text == "" then
                group.Header.Visible = false
            end
            function tabs:SetPoppedOut(value)
                group:SetPoppedOut(value)
            end
            function tabs:SetMaxHeight(value)
                self.MaxHeight = value
                group:SetMaxHeight(self.ActiveTab and self.ActiveTab.MaxHeight or value)
            end
            return tabs
        end
        function tab:AddLeftTabbox(info)
            return self:AddTabbox(info, 1)
        end
        function tab:AddRightTabbox(info)
            return self:AddTabbox(info, 2)
        end
        function tab:AddSubTab(name, icon)
            if not self.SubTabs then
                self.SubTabs = self:AddTabbox()
                self.SubTabs.OnSelect = function()
                    self:UpdateTabInfo()
                end
            end
            local sub = self.SubTabs:AddTab(name, icon)
            ctx.decorateSubTab(sub, self)
            return sub
        end
        function tab:UpdateWarningBox(value)
            local info = type(value) == "table" and value or { Text = value }
            if not self.Warning then
                self.Warning = self:Section(info.Title or "Notice")
                self.Warning:SetOrder(-100)
                self.Warning.Label = self.Warning:Label({ Text = "", Risky = info.Risky ~= false })
            end
            self.Warning.Label:Set(info.Text or info.Description or "")
            self.Warning:SetVisible(value ~= nil and value ~= false and info.Visible ~= false)
            return self.Warning
        end
        function tab:AddProviders(options)
            local cfg = table.clone(options)
            cfg.LinksOnly = true
            return components.KeyBox(ctx, components, self, cfg)
        end
        function tab:AddKeyBox(value)
            return components.KeyBox(ctx, components, self, value)
        end
    end
end
