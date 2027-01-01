return function(ctx, factories)
    local function group(parent, cfg)
        local frame = ctx.New("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = parent.Rows,
        })
        ctx.list(frame, ctx.GEO.RowGap)
        local box = { Rows = frame, Frame = frame, _parent = parent, _tab = parent._tab }
        ctx.finishElement("Group", box, cfg, frame)
        ctx.install(box)
        local subscriptions = {}
        local function disconnect()
            for _, stop in ipairs(subscriptions) do
                stop()
            end
            table.clear(subscriptions)
        end
        frame.Destroying:Once(disconnect)
        function box:SetupDependencies(conditions)
            disconnect()
            local function update()
                local show = true
                for _, pair in ipairs(conditions) do
                    local item, expected = pair[1], pair[2]
                    local value = item.Value
                    local match
                    if type(expected) == "function" then
                        match = expected(value, item)
                    elseif type(value) == "table" then
                        match = table.find(value, expected) ~= nil
                    else
                        match = value == expected
                    end
                    if item.Destroyed or not match then
                        show = false
                        break
                    end
                end
                if self.Visible ~= show then
                    self:SetVisible(show)
                end
            end
            self.Update = update
            for _, pair in ipairs(conditions) do
                table.insert(subscriptions, pair[1]:Observe(update))
                local signal = pair[1]._row.Destroying:Connect(function()
                    self:SetVisible(false)
                end)
                table.insert(subscriptions, function()
                    signal:Disconnect()
                end)
            end
            update()
            return self
        end
        if cfg.Dependencies then
            box:SetupDependencies(cfg.Dependencies)
        end
        return box
    end
    ctx.group = group
    factories.DependencyBox = group
    function factories.Tabbox(parent, cfg)
        local box = group(parent, cfg)
        local bar = box:Row({ Gap = 4 })
        box.Tabs = {}
        function box:AddTab(name, icon, maxHeight)
            local cfg = type(name) == "table" and name or { Name = name, Icon = icon, MaxHeight = maxHeight }
            local page = group(self, {})
            page.Name = cfg.Name or cfg.Title or "Tab"
            page.Description = cfg.Description
            page.MaxHeight = cfg.MaxHeight
            table.insert(self.Tabs, page)
            function page:SetMaxHeight(height)
                self.MaxHeight = height
                if box.ActiveTab == self and box.Group then
                    box.Group:SetMaxHeight(height or box.MaxHeight)
                end
            end
            function page:Select()
                for _, tab in ipairs(box.Tabs) do
                    tab:SetVisible(tab == self)
                    tab.Button:SetSelected(tab == self)
                end
                box.ActiveTab = self
                if box.OnSelect then
                    box.OnSelect(self)
                end
                if box.Group and box.Group.MaxHeight ~= (self.MaxHeight or box.MaxHeight) then
                    box.Group:SetMaxHeight(self.MaxHeight or box.MaxHeight)
                end
            end
            function page:Show()
                self:Select()
            end
            function page:Hide()
                self:SetVisible(false)
            end
            page.Button = bar:Button({
                Text = page.Name,
                Icon = cfg.Icon or cfg.IconName,
                Callback = function()
                    page:Select()
                end,
            })
            local destroy = page.Destroy
            function page:Destroy()
                if self.Destroyed then
                    return
                end
                local i = table.find(box.Tabs, self)
                if i then
                    table.remove(box.Tabs, i)
                end
                self.Button:Destroy()
                destroy(self)
                if box.ActiveTab == self then
                    box.ActiveTab = nil
                    if box.Tabs[1] then
                        box.Tabs[1]:Select()
                    end
                end
            end
            page:SetVisible(false)
            if not self.ActiveTab then
                page:Select()
            end
            return page
        end
        box.Tab = box.AddTab
        return box
    end
end
