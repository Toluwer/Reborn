return function(ctx)
    local state = ctx.state
    function ctx.decorateSection(section, options)
        local original = section.Frame.Parent
        local panel, dock, drag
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
        function section:SetPoppedOut(value)
            if self.PoppedOut == value or not ctx.panel then return end
            self.PoppedOut = value
            self:_layoutHeader(value)
            if value then
                original = self.Frame.Parent
                panel = ctx.panel({ Width = self.PopOutWidth or 300 })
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
            self.Description = text
            tooltip.Tooltip = text or (self.Compact and self.Name or nil)
        end
        if ctx.tipHover then ctx.tipHover(tab.Button, tooltip, { tab.Button }) end
        function tab:SetOrder(value) self.Button.LayoutOrder = value end
        function tab:SetVisible(value)
            self.Button.Visible = value
            if not value and state.activeTab == self then
                for _, other in ipairs(state.tabs) do
                    if other.Button.Visible then other:Select() return end
                end
                self._scroller.Visible = false
                state.activeTab = nil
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
        function tab:AddLeftGroupbox(value) return self:AddGroupbox(value, 1) end
        function tab:AddRightGroupbox(value) return self:AddGroupbox(value, 2) end
        function tab:AddTabbox(info, side)
            local group = self:AddGroupbox(info or {}, side)
            local tabs = group:Tabbox()
            tabs.Group = group
            if group.Title.Text == "" then group.Header.Visible = false end
            function tabs:SetPoppedOut(value) group:SetPoppedOut(value) end
            function tabs:SetMaxHeight(value) group:SetMaxHeight(value) end
            return tabs
        end
        function tab:AddLeftTabbox(info) return self:AddTabbox(info, 1) end
        function tab:AddRightTabbox(info) return self:AddTabbox(info, 2) end
        function tab:AddSubTab(name)
            if not self.SubTabs then self.SubTabs = self:AddTabbox() end
            return self.SubTabs:AddTab(name)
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
        function tab:AddKeyBox(cfg)
            local group = self:Section({ Name = cfg.Title or "Key", Icon = cfg.Icon or "key" })
            if cfg.Description then
                local description = group:Label(cfg.Description)
                description.Label.TextColor3 = ctx.theme.Text
            end
            local field = group:Input({ Text = cfg.Text or "Key", Placeholder = cfg.Placeholder, Value = cfg.Default })
            group:Button(cfg.ButtonText or "Submit", function()
                if cfg.Callback then cfg.Callback(field.Text, field) end
            end)
            return field
        end
    end
end
