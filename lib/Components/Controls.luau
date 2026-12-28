return function(ctx, modules)
    local state, geo, theme = ctx.state, ctx.GEO, ctx.theme
    local factories = {
        Label = ctx.addParagraph, Paragraph = ctx.addParagraph, Button = ctx.addButton,
        Toggle = ctx.addToggle, Input = ctx.addInput, Slider = ctx.addSlider,
        Dropdown = ctx.addDropdown, ColorPicker = ctx.addColorPicker, Keybind = ctx.addKeybind,
        ProgressBar = ctx.addProgressBar, Image = ctx.addImage, ThemePicker = ctx.addThemePicker,
        Row = ctx.addRowContainer, Background = ctx.addBackground,
    }
    modules.MediaControls(ctx, factories)
    modules.Groups(ctx, factories)
    function factories.Checkbox(section, cfg)
        cfg.Checkbox = true
        return ctx.addToggle(section, cfg)
    end
    function factories.Divider(section, cfg)
        local height = cfg.Text and 20 or 1
        local margin = tonumber(cfg.Margin) or 3
        local frame = ctx.New("Frame", {
            BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, height + margin * 2), Parent = section.Rows,
        })
        local left = tonumber(cfg.LeftMargin) or 0
        local right = tonumber(cfg.RightMargin) or 0
        local line = ctx.New("Frame", {
            Position = UDim2.new(0, left, 0.5, 0), Size = UDim2.new(1, -left - right, 0, 1),
            BorderSizePixel = 0, BackgroundColor3 = theme.LineStrong, Parent = frame,
        })
        local label
        if cfg.Text then
            label = ctx.rowLabel(frame, cfg.Text, right)
            label.Position = UDim2.new(0, left, 0.5, 0)
            label.TextColor3 = theme.TextMuted
            local function resize()
                local inset = left + math.ceil(ctx.measureText(label.Text, 14, ctx.F.Medium)) + 8
                line.Position, line.Size = UDim2.new(0, inset, 0.5, 0), UDim2.new(1, -inset - right, 0, 1)
            end
            label:GetPropertyChangedSignal("Text"):Connect(resize)
            resize()
        end
        ctx.registerSearch(frame, cfg.Text or "", section)
        return ctx.finishElement("Divider", { Label = label }, cfg, frame)
    end

    local function arguments(a, b)
        if type(a) == "string" and type(b) == "table" then
            local cfg = ctx.normCfg(b)
            cfg.Flag, cfg.Text = cfg.Flag or a, cfg.Text or a
            return cfg
        end
        return ctx.normCfg(a, b)
    end

    local function extend(section, el, cfg)
        local row = el._row
        if not row or el.Type == "Group" then return end
        if cfg.LayoutOrder then row.LayoutOrder = cfg.LayoutOrder end
        local label = el.Label or el.Button or row:FindFirstChild("RowLabel", true)
        if label and cfg.Risky then label.TextColor3 = theme.Error end
        if label and cfg.Icon then
            local icon = ctx.icon(row, cfg.Icon, 16, theme.TextMuted)
            if icon then
                icon.Position = UDim2.new(0, geo.RowPad, 0.5, -8)
                icon.ZIndex = 8
                if label ~= el.Button and label ~= row then
                    label.Position += UDim2.fromOffset(22, 0)
                    label.Size -= UDim2.fromOffset(22, 0)
                end
            end
        end
        if section._isRow or el.Type == "Row" then return end
        local function attach(kind, a, b)
            local options = arguments(a, b)
            local slot = { Rows = row, _parent = section, _isRow = true, Frame = row }
            local width = options.Width or (kind == "ColorPicker" and 48 or kind == "Keybind" and 64 or 92)
            options.Text, options.Width, options.Inline = options.Text or "", width, true
            if kind == "Keybind" and options.SyncToggleState then
                options.Mode = "Toggle"
                local callback = options.Callback
                options.Callback = function(active, ...)
                    if el.Set then el:Set(active, true) end
                    if callback then callback(active, ...) end
                end
            end
            local child = factories[kind](slot, options)
            extend(slot, child, options)
            local frame = child._row
            local offset = el._space or (el.Type == "Toggle" and geo.SwitchW + 16 or el.Type == "Checkbox" and geo.SwitchH + 16 or 0)
            frame.AnchorPoint, frame.Position = Vector2.new(1, 0.5), UDim2.new(1, -offset, 0.5, 0)
            frame.ZIndex = 15
            el._space = offset + width + 4
            if el.Button then
                el.Button.Size = UDim2.new(1, -el._space, 1, 0)
            elseif label and label ~= row then
                label.Size -= UDim2.fromOffset(width + 4, 0)
            elseif label then
                row.Size = UDim2.new(1, 0, 0, geo.RowH)
                row.AutomaticSize = Enum.AutomaticSize.None
                row.TextYAlignment = Enum.TextYAlignment.Center
            end
            if options.SyncToggleState then
                local function sync()
                    child.Active = el.Value == true
                    if child._renderMobileButton then child._renderMobileButton() end
                end
                child:Observe(sync)
                sync()
                frame.Destroying:Once(el:Observe(sync))
            end
            return child
        end
        function el:AddColorPicker(a, b) return attach("ColorPicker", a, b) end
        function el:AddKeyPicker(a, b) return attach("Keybind", a, b) end
        function el:AddButton(a, b) return attach("Button", a, b) end
        function el:AddSettings(options)
            options = options or {}
            if ctx.panel then
                local menu = ctx.owner:ContextMenu(nil, { Width = options.Width or 252 })
                local gear = attach("Button", { Text = "", Width = 40, Icon = "settings", Callback = function()
                    menu:Toggle()
                end })
                menu.Gear = gear
                row.Destroying:Once(function() menu:Destroy() end)
                return menu
            end
            local group = ctx.group(section, options)
            function group:Open() self:SetVisible(true) end
            function group:Close() self:SetVisible(false) end
            function group:ToggleOpen() self:SetVisible(not self.Visible) end
            group:SetVisible(false)
            attach("Button", { Text = "", Icon = "settings", Width = 40, Callback = function()
                group:SetVisible(not group.Visible)
            end })
            row.Destroying:Once(function() group:Destroy() end)
            return group
        end
    end

    function ctx.install(section, target, addCell)
        target = target or section
        for name, factory in pairs(factories) do
            if addCell and (name == "Row" or name == "Background" or name == "ThemePicker") then continue end
            local function create(_, a, b)
                if state.destroyed then return end
                local cfg = arguments(a, b)
                local el = factory(section, cfg)
                if el then
                    extend(section, el, cfg)
                    if addCell and el._row then addCell(el, cfg) end
                end
                return el
            end
            target[name], target["Add" .. name] = create, create
        end
        target.AddKeyPicker = target.Keybind
        target.AddTextbox = target.Input
        target.AddUIPassthrough = target.Custom
    end
end
