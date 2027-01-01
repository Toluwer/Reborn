return function(window, ctx, root)
    local theme, geo = ctx.theme, ctx.GEO
    local function panel(options)
        local card = ctx.New("Frame", {
            ClipsDescendants = true,
            Size = UDim2.fromOffset(options.Width or 260, 0),
            Position = options.Position or UDim2.fromOffset(20, 90),
            BackgroundColor3 = theme:Slot("Surface"),
            BorderSizePixel = 0,
            ZIndex = options.ZIndex or 35,
            Parent = options.Parent or root,
        })
        ctx.corner(card, geo.WindowRadius)
        local scroll = ctx.New("ScrollingFrame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 0,
            ScrollingEnabled = false,
            CanvasSize = UDim2.new(),
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ClipsDescendants = true,
            Position = UDim2.fromOffset(0, 8),
            Size = UDim2.new(1, -4, 1, -16),
            Parent = card,
        })
        local rows = ctx.New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -20, 0, 0),
            Position = UDim2.fromOffset(12, 4),
            AutomaticSize = Enum.AutomaticSize.Y,
            Parent = scroll,
        })
        local layout = ctx.list(rows, geo.RowGap)
        local view = {
            Frame = card,
            Rows = rows,
            Container = rows,
            Visible = true,
            Width = card.Size.X.Offset,
            Height = options.Height,
            MaxWidth = options.MaxWidth,
        }
        ctx.install(view)
        local targetSize
        function view:Resize()
            if self.Destroyed then
                return
            end
            local scale = ctx.state.rootScale or 1
            local height = math.ceil(layout.AbsoluteContentSize.Y / scale) + 24
            local bounds = root.AbsoluteSize / scale
            local size = UDim2.fromOffset(
                math.min(self.Width, self.MaxWidth or math.huge, math.max(140, bounds.X - 20)),
                math.min(self.Height or height, self.MaxHeight or math.huge, math.max(44, bounds.Y - 24))
            )
            if not self.AnimateSize or ctx.state.motion == false or not self.Visible then
                ctx.killTween(card, "Size")
                card.Size = size
            elseif targetSize ~= size then
                ctx.tween(card, 0.21, { Size = size }, Enum.EasingStyle.Quart)
            end
            targetSize = size
            local overflow = height > size.Y.Offset + 1
            scroll.ScrollingEnabled = overflow
            scroll.ScrollBarThickness = overflow and not rows:GetAttribute("Resizing") and 3 or 0
            scroll.CanvasSize = UDim2.fromOffset(0, overflow and height - 16 or 0)
            if not overflow then
                scroll.CanvasPosition = Vector2.zero
            end
        end
        function view:SetWidth(value)
            self.Width = value
            self:Resize()
        end
        function view:SetHeight(value)
            self.Height = value
            self:Resize()
        end
        function view:SetMaxWidth(value)
            self.MaxWidth = value
            self:Resize()
        end
        function view:SetVisible(value)
            self.Visible, card.Visible = value, value
        end
        function view:Destroy()
            if self.Destroyed then
                return
            end
            self.Destroyed = true
            card:Destroy()
        end
        rows:GetAttributeChangedSignal("Resizing"):Connect(function()
            view:Resize()
        end)
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            view:Resize()
        end)
        ctx.connect(card, root:GetPropertyChangedSignal("AbsoluteSize"), function()
            view:Resize()
        end)
        card.Destroying:Once(function()
            view.Destroyed = true
        end)
        view:Resize()
        return view
    end
    ctx.panel = panel

    local function draggable(frame, handle, section)
        handle.Active = true
        return handle.InputBegan:Connect(function(input)
            if section then
                section._dragged = false
            end
            local origin, start = frame.Position, input.Position
            ctx.input.Begin(frame, input, function(movement)
                local delta = (movement.Position - start) / (ctx.state.rootScale or 1)
                if section then
                    if not section._dragged and delta.Magnitude < 4 then
                        return
                    end
                    section._dragged = true
                end
                frame.Position = origin + UDim2.fromOffset(delta.X, delta.Y)
            end)
        end)
    end
    function window:MakeDraggable(frame, handle, section)
        return draggable(frame, handle or frame, section)
    end
    function window:MakeResizable(frame, handle, callback)
        handle.Active = true
        frame.Destroying:Once(function()
            ctx.input.Cancel(frame)
        end)
        return ctx.connect(frame, handle.InputBegan, function(input)
            local start, origin = input.Position, frame.AbsoluteSize
            ctx.input.Begin(frame, input, function(movement)
                local delta = movement.Position - start
                local scale = ctx.state.rootScale or 1
                local bounds = root.AbsoluteSize - (frame.AbsolutePosition - root.AbsolutePosition)
                frame.Size = UDim2.fromOffset(
                    math.clamp(origin.X + delta.X, 1, math.max(1, bounds.X)) / scale,
                    math.clamp(origin.Y + delta.Y, 1, math.max(1, bounds.Y)) / scale
                )
                if callback then
                    callback(frame.Size)
                end
            end)
        end)
    end
    function window:DraggableMenu(title, options)
        local menu = panel(options or {})
        menu.Header = menu:Label({ Text = title, Size = 15 })
        draggable(menu.Frame, menu.Header.Label)
        return menu
    end
    function window:DraggableLabel(a, icon, position)
        local cfg = ctx.normCfg(a)
        local frame = ctx.New("TextButton", {
            BackgroundColor3 = theme:Slot("Surface"),
            Size = UDim2.fromOffset(0, 32),
            AutomaticSize = Enum.AutomaticSize.X,
            Position = cfg.Position or UDim2.fromOffset(18, 18),
            Text = cfg.Text or "",
            TextSize = 13,
            FontFace = ctx.F.Medium,
            TextColor3 = theme:Slot("Text"),
            BorderSizePixel = 0,
            ZIndex = 40,
            Parent = root,
        })
        local pad = ctx.padding(frame, 0, 12, 0, 12)
        ctx.corner(frame, geo.RowRadius)
        local view = { Label = frame, Button = frame, Frame = frame, IconSize = cfg.IconSize or 16 }
        function view:SetText(value)
            frame.Text = tostring(value)
        end
        function view:SetVisible(value)
            frame.Visible = value
        end
        function view:SetIconPosition(value)
            self.IconPosition = value
            local right = value == "Right"
            pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
            if not self.IconImage then
                return
            end
            local size = self.IconSize
            if frame.Text == "" then
                pad.PaddingLeft = UDim.new(0, size + 8)
                pad.PaddingRight = UDim.new(0, 8)
                right = false
            else
                pad[right and "PaddingRight" or "PaddingLeft"] = UDim.new(0, size + 18)
            end
            self.IconImage.Size = UDim2.fromOffset(size, size)
            self.IconImage.Position =
                UDim2.new(right and 1 or 0, right and 6 or -size - (frame.Text == "" and 0 or 6), 0.5, -size / 2)
        end
        function view:SetIcon(value)
            if self.IconImage then
                self.IconImage:Destroy()
            end
            self.IconImage = value and ctx.icon(frame, value, self.IconSize, theme.Text)
            self:SetIconPosition(self.IconPosition)
        end
        function view:SetIconSize(size)
            self.IconSize = size
            self:SetIconPosition(self.IconPosition)
        end
        function view:Destroy()
            self.Destroyed = true
            frame:Destroy()
        end
        view.IconPosition = position or cfg.IconPosition
        view:SetIcon(icon or cfg.Icon)
        if not cfg.ExcludeDragging then
            draggable(frame, frame)
        end
        if cfg.Callback then
            frame.Activated:Connect(cfg.Callback)
        end
        return view
    end
    window.DraggableButton = window.DraggableLabel
    function window:DraggableImageButton(a, size, fn)
        if type(a) == "table" then
            return self:DraggableLabel(a)
        end
        return self:DraggableLabel({ Icon = a, IconSize = size, Callback = fn })
    end
    function window:SetWatermark(text)
        if not self.Watermark or self.Watermark.Destroyed then
            self.Watermark = self:DraggableLabel(text)
        end
        self.Watermark:SetText(text)
        return self.Watermark
    end
    function window:SetWatermarkVisibility(value)
        if self.Watermark then
            self.Watermark:SetVisible(value)
        end
    end

    function window:ContextMenu(holder, options)
        local cfg = options or {}
        local menu = panel({ Width = cfg.Width or 210, ZIndex = 70 })
        menu:SetVisible(false)
        function menu:Close()
            self:SetVisible(false)
            if ctx.state.menu == self then
                ctx.state.menu = nil
            end
            if cfg.ActiveCallback then
                cfg.ActiveCallback(false)
            end
        end
        function menu:Open(point)
            if self.Destroyed then
                return
            end
            if ctx.state.menu then
                ctx.state.menu:Close()
            end
            ctx.state.menu = self
            self:Resize()
            local scale = ctx.state.rootScale or 1
            local pos = (point or ctx.UserInputService:GetMouseLocation()) / scale
            local size = root.AbsoluteSize / scale
            if self.Gear then
                local gear = self.Gear._row
                local at = (gear.AbsolutePosition - root.AbsolutePosition) / scale
                local bottom = at.Y + gear.AbsoluteSize.Y / scale + 6
                local y = bottom + self.Frame.Size.Y.Offset <= size.Y and bottom or at.Y - self.Frame.Size.Y.Offset - 6
                pos = Vector2.new(at.X + gear.AbsoluteSize.X / scale - self.Width, y)
            end
            self.Frame.Position = UDim2.fromOffset(
                math.clamp(pos.X, 0, math.max(0, size.X - self.Width)),
                math.clamp(pos.Y, 0, math.max(0, size.Y - self.Frame.Size.Y.Offset))
            )
            self:SetVisible(true)
            if cfg.ActiveCallback then
                cfg.ActiveCallback(true)
            end
        end
        function menu:SetPosition(value)
            self.Frame.Position = value
        end
        function menu:SetSize(value)
            self.MaxHeight = value.Y
            self:SetWidth(value.X)
        end
        function menu:Toggle()
            if self.Visible then
                self:Close()
            else
                self:Open()
            end
        end
        if holder then
            ctx.connect(menu.Frame, holder.InputBegan, function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton2 then
                    menu:Open()
                end
            end)
            ctx.connect(menu.Frame, holder.Destroying, function()
                menu:Destroy()
            end)
        end
        menu.Frame.Destroying:Once(function()
            if ctx.state.menu == menu then
                ctx.state.menu = nil
            end
        end)
        return menu
    end
    ctx.input.OnBegan(function(input)
        local menu = ctx.state.menu
        if not menu then
            return
        end
        if input.KeyCode == Enum.KeyCode.Escape then
            menu:Close()
            return
        end
        if not ctx.input.IsPointer(input) then
            return
        end
        local frame = menu.Frame
        local point = Vector2.new(input.Position.X, input.Position.Y)
        if menu.Gear then
            local gear = menu.Gear._row
            local localPoint = point - gear.AbsolutePosition
            if
                localPoint.X >= 0
                and localPoint.Y >= 0
                and localPoint.X <= gear.AbsoluteSize.X
                and localPoint.Y <= gear.AbsoluteSize.Y
            then
                return
            end
        end
        local at = point - frame.AbsolutePosition
        if at.X < 0 or at.Y < 0 or at.X > frame.AbsoluteSize.X or at.Y > frame.AbsoluteSize.Y then
            menu:Close()
        end
    end)

    function window:KeybindMenu()
        if self.KeybindPanel and not self.KeybindPanel.Destroyed then
            return self.KeybindPanel
        end
        local menu = self:DraggableMenu("Keybinds", { Width = 232, Position = UDim2.new(0, 20, 0.3, 0) })
        self.KeybindPanel = menu
        local labels = {}
        local function headerButton(name, offset, callback)
            local button = ctx.New("TextButton", {
                Size = UDim2.fromOffset(24, 24),
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -offset, 0.5, 0),
                BackgroundTransparency = 1,
                Text = "",
                Parent = menu.Header.Label,
                ZIndex = 2,
            })
            local image = ctx.icon(button, name, 16, theme.TextMuted)
            if image then
                image.Position = UDim2.fromOffset(4, 4)
            end
            button.Activated:Connect(callback)
            return button, image
        end
        local gear, gearIcon = headerButton("settings", 28, function()
            menu:ToggleSettings()
        end)
        local _, arrow = headerButton("chevron-up", 0, function()
            menu:ToggleCollapsed()
        end)
        menu.VisibilityControl = true
        menu.AnimateSize = true
        local function rotate(icon, angle)
            if not icon then
                return
            end
            if ctx.state.motion == false then
                ctx.killTween(icon, "Rotation")
                icon.Rotation = angle
            else
                ctx.tween(icon, 0.2, { Rotation = angle }, Enum.EasingStyle.Quart)
            end
        end
        local function reveal(fade)
            if ctx.state.motion == false then
                fade.Reset()
                return
            end
            fade.Set(1)
            fade.Play(0, 0.19)
        end
        function menu:Refresh()
            if self.Destroyed then
                return
            end
            for _, kb in ipairs(ctx.state.keybinds) do
                if kb.NoUI then
                    continue
                end
                if not labels[kb] then
                    labels[kb] = menu:Label("")
                    labels[kb]._reveal = ctx.fade(labels[kb].Label)
                    ctx.connect(menu.Frame, kb._row.Destroying, function()
                        if labels[kb] then
                            labels[kb]:Destroy()
                            labels[kb] = nil
                        end
                    end)
                end
                local label = labels[kb]
                local text = (kb.Text or "Action") .. "  |  " .. kb.Name .. "  " .. kb.Mode
                if label.Label.Text ~= text then
                    label:Set(text)
                end
                label.Label.TextColor3 = kb.Active and theme.AccentText or theme.TextMuted
                local visible = not self.Collapsed
                    and not self.SettingsOpen
                    and not kb.Disabled
                    and not kb.MenuHidden
                    and (not self.ActiveOnly or kb:GetState())
                if label.Visible ~= visible then
                    label:SetVisible(visible)
                    if visible and self.Visible then
                        reveal(label._reveal)
                    end
                end
            end
        end
        function menu:SetCollapsed(value)
            self.Collapsed = value == true
            rotate(arrow, self.Collapsed and 180 or 0)
            if self.Collapsed and self.SettingsOpen then
                self:SetSettingsOpen(false)
            else
                self:Refresh()
            end
        end
        function menu:ToggleCollapsed()
            self:SetCollapsed(not self.Collapsed)
        end
        local switches = {}
        function menu:RefreshSettings()
            if not self.Settings or self.Destroyed then
                return
            end
            for _, kb in ipairs(ctx.state.keybinds) do
                if kb.NoUI then
                    continue
                end
                if not switches[kb] then
                    local option = self.Settings:Checkbox({
                        Text = kb.Text or kb.Name,
                        Value = not kb.MenuHidden,
                        Callback = function(show)
                            kb.MenuHidden = not show
                        end,
                    })
                    switches[kb] = option
                    ctx.connect(menu.Frame, kb._row.Destroying, function()
                        option:Destroy()
                        switches[kb] = nil
                    end)
                end
                switches[kb]:SetText(kb.Text or kb.Name)
            end
        end
        function menu:SetVisibilityControl(value)
            self.VisibilityControl = value == true
            gear.Visible = self.VisibilityControl
            if not gear.Visible then
                self:SetSettingsOpen(false)
            end
        end
        function menu:SetSettingsOpen(value)
            value = value == true and self.VisibilityControl
            if value then
                if self.Collapsed then
                    self.Collapsed = false
                    rotate(arrow, 0)
                end
                if not self.Settings then
                    self.Settings = self:DependencyBox()
                    self.SettingsFade = ctx.fade(self.Settings.Frame)
                    self.Settings:Checkbox("Active only", function(active)
                        self.ActiveOnly = active
                    end)
                    self.Settings:Divider("Show shortcuts")
                end
                self:RefreshSettings()
            end
            if self.SettingsOpen == value then
                return
            end
            self.SettingsOpen = value
            rotate(gearIcon, value and 90 or 0)
            if self.Settings then
                self.Settings:SetVisible(value)
                if value and self.Visible then
                    reveal(self.SettingsFade)
                end
            end
            self:Refresh()
        end
        function menu:ToggleSettings()
            self:SetSettingsOpen(not self.SettingsOpen)
        end
        menu.Header.Label.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton2 then
                menu:ToggleSettings()
            end
        end)
        ctx.theme:Watch(menu.Frame, function()
            menu:Refresh()
        end)
        ctx.state.refreshKeys = function()
            if menu.SettingsOpen then
                menu:RefreshSettings()
            end
            menu:Refresh()
        end
        menu.Frame.Destroying:Once(function()
            ctx.state.refreshKeys = nil
        end)
        menu:Refresh()
        return menu
    end
end
