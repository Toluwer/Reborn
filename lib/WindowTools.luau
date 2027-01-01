return function(window, ctx, ui, config)
    local state, theme, geo = ctx.state, ctx.theme, ctx.GEO
    local frame, sidebar = window.MainFrame, ui.sidebar
    local width, full = geo.Sidebar, geo.Sidebar
    local footer = ctx.New("TextLabel", {
        Name = "Footer",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 10, 1, -12),
        Size = UDim2.new(1, -20, 0, 18),
        BackgroundTransparency = 1,
        FontFace = ctx.F.Medium,
        TextSize = 12,
        TextColor3 = theme:Slot("TextMuted"),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "",
        Parent = sidebar,
    })
    local collapse = ctx.New("TextButton", {
        Name = "CollapseSidebar",
        Size = UDim2.fromOffset(30, 28),
        Text = "",
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(10, 7),
        Parent = sidebar,
    })
    local arrow = ctx.icon(collapse, "chevron-left", 17, theme.Text)
    if arrow then
        arrow.AnchorPoint = Vector2.new(0.5, 0.5)
        arrow.Position = UDim2.fromScale(0.5, 0.5)
        arrow.ImageTransparency = 0.3
        collapse.MouseEnter:Connect(function()
            ctx.tween(arrow, 0.12, { ImageTransparency = 0 })
        end)
        collapse.MouseLeave:Connect(function()
            ctx.tween(arrow, 0.12, { ImageTransparency = 0.3 })
        end)
    end
    collapse.Activated:Connect(function()
        window:SetCompact(not window.SidebarCompacted)
    end)
    window.CollapseButton = collapse
    local footerHint = {}
    ctx.tipHover(footer, footerHint, { footer })
    function window:SetFooter(value)
        footer.Text = tostring(value or "")
        footer.Visible = footer.Text ~= ""
        footerHint.Tooltip = footer.Text
    end
    function window:GetSidebarWidth()
        return width
    end
    function window:SetSidebarWidth(value)
        if state.deviceMode == "mobile" then
            return
        end
        local compact = self.SidebarCompacted
        local maximum = frame.Size.X.Offset - (config.MinContainerWidth or 275)
        local minimum = config.MinSidebarWidth or 112
        if compact then
            width = math.max(54, config.SidebarCompactWidth or 60)
        else
            width = math.clamp(value, minimum, math.max(minimum, maximum))
            full = width
        end
        sidebar.Size = UDim2.new(0, width, 1, 0)
        ui.divider.Position = UDim2.fromOffset(width, 12)
        ui.content.Position = UDim2.fromOffset(width + 1, 0)
        ui.content.Size = UDim2.new(1, -width - 1, 1, 0)
    end
    function window:IsSidebarCompacted()
        return self.SidebarCompacted == true
    end
    function window:SetCompact(value)
        if state.deviceMode == "mobile" then
            return
        end
        self.SidebarCompacted = value == true
        self:SetSidebarWidth(full)
        local compact = self.SidebarCompacted
        collapse.AnchorPoint = Vector2.new(compact and 0.5 or 0, 0)
        collapse.Position = compact and UDim2.new(0.5, 0, 0, 7) or UDim2.fromOffset(10, 7)
        if arrow then
            local angle = compact and 180 or 0
            if state.motion == false then
                ctx.killTween(arrow, "Rotation")
                arrow.Rotation = angle
            else
                ctx.tween(arrow, 0.18, { Rotation = angle })
            end
        end
        for _, tab in ipairs(state.tabs) do
            tab.Compact = self.SidebarCompacted
            tab:SetTooltip(tab.Tooltip)
            tab._layoutTab(tab.Compact)
        end
        self:SetFooter(footer.Text)
    end
    do
        local handle = ctx.New("Frame", {
            Name = "ResizeSidebar",
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 6, 1, 0),
            Active = true,
            Position = UDim2.new(1, -6, 0, 0),
            ZIndex = 20,
            Parent = sidebar,
        })
        handle.InputBegan:Connect(function(input)
            local origin, start = width, input.Position.X
            ctx.input.Begin(handle, input, function(moved)
                local value = origin + (moved.Position.X - start) / (state.scale or 1)
                if not config.DisableCompactingSnap then
                    local compact = value < (config.SidebarCollapseThreshold or 86)
                    if window:IsSidebarCompacted() ~= compact then
                        window:SetCompact(compact)
                    end
                end
                window:SetSidebarWidth(value)
            end)
        end)
    end
    function window:SetSnapping(enabled, distance, margin)
        self.Snapping = enabled == true
        state.snap = self.Snapping
                and function(x, y, bounds)
                    local inset, threshold = margin or 8, distance or 12
                    local function snap(value, maximum)
                        if math.abs(value - inset) < threshold then
                            return inset
                        end
                        if math.abs(value - maximum + inset) < threshold then
                            return maximum - inset
                        end
                        return value
                    end
                    return snap(x, bounds.X - frame.Size.X.Offset), snap(y, bounds.Y - frame.Size.Y.Offset)
                end
            or nil
    end
    function window:SetCornerRadius(value)
        local radius = UDim.new(0, math.clamp(value, 0, 32))
        for _, corner in ipairs(ui.corners) do
            corner.CornerRadius = radius
        end
    end
    function window:SetAlwaysOnTop(value)
        self.AlwaysOnTop = value == true
        self.Gui.DisplayOrder = value and 1000000 or ui.order
    end
    function window:SetAnimations(value, duration, offset, direction)
        state.animations = type(value) == "table" and value or {}
        state.motion = value ~= false
        state.tabTime = duration and math.max(0, duration) or nil
        state.swipe = offset and math.max(0, offset) or nil
        state.direction = type(direction) == "string" and direction:lower() or nil
    end
    function window:SetFont(value)
        local font = typeof(value) == "EnumItem" and Font.fromEnum(value) or value
        if typeof(font) ~= "Font" then
            return false
        end
        self.Font = font
        for _, child in ipairs(self.Gui:GetDescendants()) do
            ui.applyFont(child)
        end
        return true
    end
    function ui.applyFont(child)
        if window.Font and (child:IsA("TextLabel") or child:IsA("TextButton") or child:IsA("TextBox")) then
            child.FontFace = window.Font
        end
    end
    window.Gui.DescendantAdded:Connect(ui.applyFont)
    function window:SetBackgroundImage(value)
        return self:SetBackground({ Source = value })
    end
    local title, zone = ui.title, ui.title.Parent
    local holder = title
    if state.titleIcon then
        title.Size = UDim2.new(1, -8, 0, 18)
        holder = state.titleIcon:Attach(title, 18)
    end
    function window:RefreshTitleSize()
        if ui.resizeTitle then
            ui.resizeTitle()
        end
    end
    function window:ShowTabInfo(name, description)
        local text = tostring(name or "")
        if description and description ~= "" then
            text ..= "   |   " .. description
        end
        ui.title.Text = text
        self:RefreshTitleSize()
    end
    function window:HideTabInfo()
        ui.title.Text = self.Title
        self:RefreshTitleSize()
    end
    do
        local container = ctx.New("Frame", {
            Name = "Search",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -geo.WinBtn * 2 - 10, 0.5, 0),
            BorderSizePixel = 0,
            ZIndex = 3,
            Active = true,
            Parent = zone.Parent,
        })
        ctx.corner(container, 7)
        local outline = ctx.New("UIStroke", { Transparency = 0.86, Parent = container })
        local glyph = ctx.icon(container, "search", 14, theme.Text)
        if glyph then
            glyph.Position = UDim2.new(0, 9, 0.5, -7)
        end
        local left = glyph and 30 or 10
        local clip = ctx.New("Frame", {
            Name = "SearchClip",
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Position = UDim2.fromOffset(left, 0),
            Size = UDim2.new(1, -left - 9, 1, 0),
            ZIndex = 2,
            Parent = container,
        })
        local field = ctx.New("TextBox", {
            Name = "Query",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "",
            TextSize = 13,
            FontFace = ctx.F.Medium,
            TextXAlignment = Enum.TextXAlignment.Left,
            PlaceholderText = "Search",
            ClearTextOnFocus = false,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 2,
            Parent = clip,
        })
        local reset = ctx.New("TextButton", {
            Name = "Clear",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(26, 26),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            Visible = false,
            ZIndex = 3,
            Parent = container,
        })
        local x = ctx.icon(reset, "x", 14, theme.Text)
        if x then
            x.Position = UDim2.fromOffset(6, 6)
        else
            reset.Text = "x"
        end
        local function palette()
            local ink = ctx.foreground(theme.Surface)
            local base = ink == Color3.new(1, 1, 1) and Color3.fromRGB(31, 31, 31) or Color3.fromRGB(238, 238, 238)
            container.BackgroundColor3 = base
            container.BackgroundTransparency = ctx.backgroundHost:GetAttribute("HasBackground") and 0.22 or 0
            outline.Color = ink
            field.TextColor3 = ink
            field.PlaceholderColor3 = base:Lerp(ink, 0.79)
            if glyph then
                glyph.ImageColor3 = field.PlaceholderColor3
            end
            if x then
                x.ImageColor3 = field.PlaceholderColor3
            else
                reset.TextColor3 = ink
            end
        end
        theme:Watch(container, palette)
        ctx.backgroundHost:GetAttributeChangedSignal("HasBackground"):Connect(palette)
        palette()
        title.AutomaticSize = Enum.AutomaticSize.None
        title.TextTruncate = Enum.TextTruncate.AtEnd
        local function resize()
            if state.deviceMode == "mobile" then
                return
            end
            local available = math.floor(zone.AbsoluteSize.X / (state.scale or 1))
            local width =
                math.clamp(tonumber(config.SearchbarSize) or 180, 96, math.max(96, math.floor(available * 0.52)))
            container.Visible = available >= 165
            container.Size = UDim2.fromOffset(width, 26)
            holder.Size = UDim2.new(1, -(container.Visible and width + 22 or 8), 0, 18)
        end
        ui.resizeTitle = resize
        zone:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
        resize()
        field.Focused:Connect(function()
            field.TextTruncate = Enum.TextTruncate.None
            ctx.tween(outline, 0.12, { Transparency = 0.52 })
        end)
        field.FocusLost:Connect(function()
            field.TextTruncate = Enum.TextTruncate.AtEnd
            ctx.tween(outline, 0.12, { Transparency = 0.86 })
        end)
        reset.Activated:Connect(function()
            field.Text = ""
        end)
        field:GetPropertyChangedSignal("Text"):Connect(function()
            reset.Visible = field.Text ~= ""
            clip.Size = UDim2.new(1, -left - (reset.Visible and 28 or 9), 1, 0)
            if window.SearchText ~= field.Text then
                window:Search(field.Text)
            end
        end)
        window.SearchContainer = container
        window.SearchBox = field
    end
    window:SetFooter(config.Footer)
    window:SetAnimations(config.Animations, config.TabTransitionTime, config.TabSwipeOffset, config.TabSwipeFrom)
    window:SetSnapping(config.Snapping, config.SnapDistance, config.SnapMargin)
    window.NotifySide = config.NotifySide
    if config.AlwaysOnTop then
        window:SetAlwaysOnTop(true)
    end
    if config.Font then
        window:SetFont(config.Font)
    end
    if config.CornerRadius then
        window:SetCornerRadius(config.CornerRadius)
    end
    if config.BackgroundImage then
        window:SetBackgroundImage(config.BackgroundImage)
    end
    if config.SidebarCompacted or config.Compact then
        window:SetCompact(true)
    end
    local key = config.ToggleKeybind
    if key == nil then
        key = config.ToggleKey
    end
    if key then
        local GuiService = game:GetService("GuiService")
        window.ToggleKey = typeof(key) == "EnumItem" and key.Name or key
        ctx.input.OnBegan(function(input, processed)
            if input.UserInputType ~= Enum.UserInputType.Keyboard or state.destroyed or state.listening then
                return
            end
            local binding = window.ToggleKey
            if typeof(binding) == "EnumItem" then
                binding = binding.Name
            end
            if type(binding) ~= "string" or binding:gsub("%s+", ""):lower() ~= input.KeyCode.Name:lower() then
                return
            end
            if processed and input.KeyCode ~= Enum.KeyCode.RightShift and input.KeyCode ~= Enum.KeyCode.LeftShift then
                return
            end
            if ctx.UserInputService:GetFocusedTextBox() or GuiService.MenuIsOpen then
                return
            end
            window:Toggle()
        end)
    end
end
