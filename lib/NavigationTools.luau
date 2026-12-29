return function(ctx)
    local state = ctx.state
    function ctx.decorateSection(section, options)
        local original = section.Frame.Parent
        local panel, dock, drag
        section.PoppedOut = false
        section.PopOutEnabled = options.PopOutEnabled ~= false and options.DisablePopOut ~= true
        section.PopOutWidth, section.PopOutHeight = options.PopOutWidth, options.MaxPopOutHeight
        function section:RefreshPopOutPlaceholder()
            if dock then
                dock.Text = "Dock " .. self.Title.Text
                dock.LayoutOrder = self.Frame.LayoutOrder
                dock.Visible = not self.Hidden
            end
            if panel then panel:SetVisible(not self.Hidden) end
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
            self.PopOutWidth = width
            if panel then panel:SetWidth(width) end
        end
        function section:SetMaxPopOutHeight(height)
            self.PopOutHeight = height
            if panel then panel.MaxHeight = height panel:Resize() end
        end
        function section:SetPoppedOut(value, position)
            value = value == true
            if self.PoppedOut == value or not ctx.panel or value and not self.PopOutEnabled then return end
            ctx.closeAllPops()
            self:Resize(true)
            if self.BeforePopOut then self.BeforePopOut(value) end
            self.PoppedOut = value
            self:_layoutHeader(value)
            if value then
                original = self.Frame.Parent
                panel = ctx.panel({ Width = self.PopOutWidth or 300, Position = position })
                panel.MaxHeight = self.PopOutHeight
                self.Frame.Parent = panel.Rows
                drag = ctx.owner:MakeDraggable(panel.Frame, self.Header, self)
                dock = ctx.New("TextButton", {
                    Size = UDim2.new(1, 0, 0, 32), Text = "Dock " .. self.Title.Text, TextSize = 13,
                    BackgroundColor3 = ctx.theme.Overlay, TextColor3 = ctx.theme.TextMuted, BorderSizePixel = 0,
                    FontFace = ctx.F.Medium, LayoutOrder = self.Frame.LayoutOrder, Parent = original,
                })
                ctx.corner(dock, ctx.GEO.RowRadius)
                dock.Activated:Connect(function() self:SetPoppedOut(false) end)
            elseif panel then
                drag:Disconnect()
                self._dragged = false
                self.Frame.Parent = original
                dock:Destroy()
                panel:Destroy()
                dock, panel = nil, nil
            end
            self.PopOutFloat, self.PopOutPlaceholder = panel and panel.Frame, dock
            self:RefreshPopOutPlaceholder()
            if self.AfterPopOut then self.AfterPopOut(value) end
        end
        function section:TogglePoppedOut() self:SetPoppedOut(not self.PoppedOut) end
        section.Header.MouseButton2Click:Connect(function() section:TogglePoppedOut() end)
        section.Frame.Destroying:Once(function()
            if dock then dock:Destroy() end
            if panel and panel.Frame.Parent then panel:Destroy() end
        end)
        if options.Description then section:SetDescription(options.Description) end
        if options.Collapsed then section:SetCollapsed(true, true) end
        if options.MaxHeight then section:SetMaxHeight(options.MaxHeight) end
        if options.Visible == false then section:SetVisible(false) end

        section.AddDependencyGroupbox = section.DependencyBox
        function section:Show() self:SetVisible(true) end
        function section:Hide() self:SetVisible(false) end
    end

    function ctx.decorateTab(tab)
        local tooltip = {}
        function tab:SetTooltip(text)
            self.Tooltip = text
            tooltip.Tooltip = text or (self.Compact and self.Name or nil)
        end
        if ctx.tipHover then ctx.tipHover(tab.Button, tooltip, { tab.Button }) end
        function tab:UpdateTabInfo()
            local sub = self.SubTabs and self.SubTabs.ActiveTab
            if state.activeTab ~= self then return end
            if sub then
                ctx.owner:ShowTabInfo(self.Name .. " / " .. sub.Name, sub.Description or self.Description)
            elseif self.Description then
                ctx.owner:ShowTabInfo(self.Name, self.Description)
            else
                ctx.owner:HideTabInfo()
            end
        end
        function tab:SetOrder(value) self.Button.LayoutOrder = value end
        function tab:SetVisible(value)
            self.Button.Visible = value
            if not value and state.activeTab == self then
                for _, other in ipairs(state.tabs) do
                    if other.Button.Visible then other:Select() return end
                end
                self._scroller.Visible = false
                state.activeTab, ctx.owner.ActiveTab = nil, nil
                ctx.owner:HideTabInfo()
            elseif value and not state.activeTab then self:Select() end
        end
        function tab:Hide() self:SetVisible(false) end
        function tab:Show() self:SetVisible(true) self:Select() end
        function tab:Destroy()
            if self.Destroyed then return end
            self:Hide()
            self.Destroyed = true
            for _, section in ipairs(table.clone(state.sections)) do
                if section._tab == self then section:Destroy() end
            end
            local index = table.find(state.tabs, self)
            if index then table.remove(state.tabs, index) end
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
            if type(value) == "table" then return value end
            return { Name = value, Icon = icon, Visible = visible, Collapsed = collapsed, DisableCollapsing = fixed }
        end
        function tab:AddLeftGroupbox(...) return self:AddGroupbox(groupInfo(...), 1) end
        function tab:AddRightGroupbox(...) return self:AddGroupbox(groupInfo(...), 2) end
        function tab:AddTabbox(info, side)
            local group = self:AddGroupbox(info or {}, side)
            local tabs = group:Tabbox()
            tabs.Group, tabs.MaxHeight = group, group.MaxHeight
            if group.Title.Text == "" then group.Header.Visible = false end
            function tabs:SetPoppedOut(value) group:SetPoppedOut(value) end
            function tabs:SetMaxHeight(value)
                self.MaxHeight = value
                group:SetMaxHeight(self.ActiveTab and self.ActiveTab.MaxHeight or value)
            end
            return tabs
        end
        function tab:AddLeftTabbox(info) return self:AddTabbox(info, 1) end
        function tab:AddRightTabbox(info) return self:AddTabbox(info, 2) end
        function tab:AddSubTab(name, icon)
            if not self.SubTabs then
                self.SubTabs = self:AddTabbox()
                self.SubTabs.OnSelect = function() self:UpdateTabInfo() end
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
        function tab:AddKeyBox(value)
            local cfg = type(value) == "function" and { Callback = value } or ctx.normCfg(value)
            local parent = self.IsKeyTab and self or self:Section({ Name = cfg.Title or "Key", Icon = cfg.Icon or "key" })
            if cfg.Description then parent:Label(cfg.Description) end
            local row = ctx.New("Frame", {
                Name = "KeyEntry", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36), Parent = parent.Rows,
            })
            local buttonText = tostring(cfg.ButtonText or "Execute")
            local width = math.clamp(math.ceil(ctx.measureText(buttonText, 14, ctx.F.Medium)) + 24, 78, 140)
            local box = ctx.New("TextBox", {
                Name = "Key", Size = UDim2.new(1, -width - 8, 1, 0), Text = tostring(cfg.Value or ""),
                PlaceholderText = cfg.Placeholder or cfg.Text or "Key", ClearTextOnFocus = false,
                TextColor3 = ctx.theme:Slot("Text"), PlaceholderColor3 = ctx.theme:Slot("TextMuted"),
                BackgroundColor3 = ctx.theme:Slot("SectionSurface"), BorderSizePixel = 0, TextSize = 14,
                FontFace = ctx.F.Regular, TextXAlignment = Enum.TextXAlignment.Left, Parent = row,
            })
            ctx.padding(box, 0, 11, 0, 11)
            ctx.corner(box, ctx.GEO.ControlRadius)
            local edge = ctx.New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = ctx.theme.LineStrong, Parent = box,
            })
            local button = ctx.New("TextButton", {
                Name = "Submit", Text = buttonText, FontFace = ctx.F.Medium, TextSize = 14,
                TextColor3 = ctx.theme:Slot("Text"), BackgroundColor3 = ctx.theme:Slot("Overlay"),
                Position = UDim2.fromScale(1, 0), AnchorPoint = Vector2.new(1, 0),
                Size = UDim2.new(0, width, 1, 0), BorderSizePixel = 0, TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = row,
            })
            ctx.corner(button, ctx.GEO.ControlRadius)
            local field = { Text = box.Text, Value = box.Text, Box = box, Button = button }
            local function outline() edge.Color = box:IsFocused() and ctx.theme.Accent or ctx.theme.LineStrong end
            ctx.theme:Watch(edge, outline)
            box.Focused:Connect(outline)
            box:GetPropertyChangedSignal("Text"):Connect(function()
                field.Text, field.Value = box.Text, box.Text
            end)
            function field:Set(text)
                box.Text = tostring(text or "")
                self.Text, self.Value = box.Text, box.Text
            end
            function field:Submit()
                if self.Disabled or self.Destroyed or self.Busy then return end
                self.Text, self.Value = box.Text, box.Text
                self.Busy = true
                cfg.Callback(self.Text, self)
                self.Busy = false
            end
            box.FocusLost:Connect(function(enter)
                outline()
                if enter then field:Submit() end
            end)
            button.Activated:Connect(function() field:Submit() end)
            ctx.registerSearch(row, cfg.Text or "Key", parent)
            cfg.Flag = nil
            return ctx.finishElement("KeyBox", field, cfg, row, { box, button }, nil, function(enabled)
                box.TextEditable, button.Interactable = enabled, enabled
                button.TextTransparency = enabled and 0 or 0.5
            end)
        end
    end
end
