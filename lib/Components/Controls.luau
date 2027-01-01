return function(ctx, modules)
    local state, geo, theme = ctx.state, ctx.GEO, ctx.theme
    local factories = {
        Label = ctx.addParagraph,
        Paragraph = ctx.addParagraph,
        Button = ctx.addButton,
        Toggle = ctx.addToggle,
        Input = ctx.addInput,
        Slider = ctx.addSlider,
        Dropdown = ctx.addDropdown,
        ColorPicker = ctx.addColorPicker,
        Keybind = ctx.addKeybind,
        ProgressBar = ctx.addProgressBar,
        Image = ctx.addImage,
        ThemePicker = ctx.addThemePicker,
        Row = ctx.addRowContainer,
        Background = ctx.addBackground,
    }
    modules.MediaControls(ctx, factories)
    modules.Groups(ctx, factories)
    function factories.Checkbox(section, cfg)
        cfg.Checkbox = true
        return ctx.addToggle(section, cfg)
    end
    function factories.Divider(section, cfg)
        local caption = cfg.Text and cfg.Text ~= ""
        local margin = math.max(0, tonumber(cfg.Margin) or 3)
        local left = math.max(0, tonumber(cfg.LeftMargin) or geo.RowPad)
        local right = math.max(0, tonumber(cfg.RightMargin) or geo.RowPad)
        local height = 2 * margin + (caption and 20 or 1)
        local frame = ctx.New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, height),
            Parent = section.Rows,
        })
        local label
        if caption then
            label = ctx.rowLabel(frame, cfg.Text, right)
            label.TextXAlignment = Enum.TextXAlignment.Center
            label.Position = UDim2.new(0, left, 0.5, 0)
            label.Size = UDim2.new(1, -left - right, 0, 16)
            theme:Bind(label, "TextColor3", "TextMuted")
        end
        local line, endLine = ctx.dividerLines(frame, label, left, right)
        ctx.registerSearch(frame, cfg.Text or "", section)
        return ctx.finishElement("Divider", { Label = label, Line = line, EndLine = endLine }, cfg, frame)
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
        if not row or el.Type == "Group" then
            return
        end
        if cfg.LayoutOrder then
            row.LayoutOrder = cfg.LayoutOrder
        end
        local label = el.Label or el.Button or row:FindFirstChild("RowLabel", true)
        if label and cfg.Risky then
            label.TextColor3 = theme.Error
        end
        if label and cfg.Icon then
            local icon = ctx.icon(row, cfg.Icon, 16, theme.TextMuted)
            if icon then
                if cfg.Inline and el.Button and el.Button.Text == "" then
                    icon.AnchorPoint = Vector2.new(0.5, 0.5)
                    icon.Position = UDim2.fromScale(0.5, 0.5)
                else
                    icon.Position = UDim2.new(0, geo.RowPad, 0.5, -8)
                end
                icon.ZIndex = 8
                if label ~= el.Button and label ~= row then
                    label.Position += UDim2.fromOffset(22, 0)
                    label.Size -= UDim2.fromOffset(22, 0)
                end
            end
        end
        if section._isRow or el.Type == "Row" then
            return
        end
        local slots = {}
        local labelSize = label and label.Size
        local labelWidth = 0
        local function align()
            if not row.Parent then
                return
            end
            local offset = geo.RowPad
            local gap = el.Track and 4 or 8
            local available = row.AbsoluteSize.X / math.max(0.01, state.scale or 1)
            local secondLine = false
            if el.Track then
                local space = 0
                for _, frame in ipairs(slots) do
                    if frame.Visible then
                        space += frame.Size.X.Offset + gap
                    end
                end
                local inset = offset + el.Track.Size.X.Offset + 6
                local minimum = math.min(labelWidth, 50) + label.Position.X.Offset
                secondLine = space > 0 and available > 0 and available < inset + space + minimum
                local height = geo.RowH + (secondLine and geo.ChipH + 5 or 0)
                if row.Size.Y.Offset ~= height then
                    row.Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, height)
                end
                el.Track.Position = UDim2.new(1, -geo.RowPad, 0, geo.RowH / 2)
                label.Position = UDim2.fromOffset(label.Position.X.Offset, geo.RowH / 2)
                el.HitTarget.Size = UDim2.new(1, 0, 0, geo.RowH)
                if not secondLine then
                    offset = inset
                end
            elseif label == row then
                offset = 0
            end
            for _, frame in ipairs(slots) do
                if not frame.Visible then
                    continue
                end
                frame.Position = secondLine and UDim2.new(1, -offset, 0, geo.RowH + 11) or UDim2.new(1, -offset, 0.5, 0)
                offset += frame.Size.X.Offset + gap
            end
            if el.Button then
                el.Button.Size = UDim2.new(1, -math.max(0, offset - geo.RowPad), 1, 0)
            elseif label == row then
                local pad = row:FindFirstChildOfClass("UIPadding")
                if pad then
                    pad.PaddingTop, pad.PaddingBottom = UDim.new(), UDim.new()
                end
                row.Size = UDim2.new(1, 0, 0, 36)
                row.AutomaticSize = Enum.AutomaticSize.None
                row.TextYAlignment = Enum.TextYAlignment.Center
                row.TextTruncate = Enum.TextTruncate.AtEnd
            elseif label then
                local reserve = secondLine and labelSize.X.Offset
                    or math.min(labelSize.X.Offset, -offset - label.Position.X.Offset)
                label.Size = UDim2.new(labelSize.X.Scale, reserve, labelSize.Y.Scale, labelSize.Y.Offset)
            end
        end
        el.UpdateAddons = function()
            if #slots > 0 then
                align()
            end
        end
        local function attach(kind, a, b)
            local options = arguments(a, b)
            local slot = { Rows = row, _parent = section, _isRow = true, Frame = row, Inline = true }
            local width = options.Width or (kind == "ColorPicker" and 30 or kind == "Keybind" and 30 or 92)
            options.Text, options.Width, options.Inline = options.Text or "", width, true
            if kind == "Keybind" and options.SyncToggleState then
                options.Mode = "Toggle"
                local callback = options.Callback
                options.Callback = function(active, ...)
                    if el.Set then
                        el:Set(active, true)
                    end
                    if callback then
                        callback(active, ...)
                    end
                end
            end
            local child = factories[kind](slot, options)
            extend(slot, child, options)
            local frame = child._row
            frame.AnchorPoint = Vector2.new(1, 0.5)
            frame.Size = UDim2.fromOffset(width, kind == "ColorPicker" and 30 or geo.ChipH)
            frame.ZIndex = 15
            if el.Track and #slots == 0 then
                local function measure()
                    labelWidth = ctx.measureText(label.Text, label.TextSize, label.FontFace)
                    align()
                end
                row:GetPropertyChangedSignal("AbsoluteSize"):Connect(align)
                label:GetPropertyChangedSignal("Text"):Connect(measure)
                measure()
            end
            table.insert(slots, frame)
            frame:GetPropertyChangedSignal("Visible"):Connect(align)
            frame:GetPropertyChangedSignal("Size"):Connect(align)
            frame.Destroying:Once(function()
                local index = table.find(slots, frame)
                if index then
                    table.remove(slots, index)
                end
                align()
            end)
            ctx.disableRowHover(row)
            align()
            if options.SyncToggleState then
                local function sync()
                    child.Active = el.Value == true
                    if child._renderMobileButton then
                        child._renderMobileButton()
                    end
                end
                child:Observe(sync)
                sync()
                frame.Destroying:Once(el:Observe(sync))
            end
            return child
        end
        function el:AddColorPicker(a, b)
            return attach("ColorPicker", a, b)
        end
        function el:AddKeyPicker(a, b)
            return attach("Keybind", a, b)
        end
        function el:AddButton(a, b)
            return attach("Button", a, b)
        end
        function el:AddSettings(options)
            options = options or {}
            if ctx.panel then
                local menu = ctx.owner:ContextMenu(nil, { Width = options.Width or 252 })
                local gear = attach("Button", {
                    Text = "",
                    Width = 24,
                    Icon = "settings",
                    Callback = function()
                        menu:Toggle()
                    end,
                })
                menu.Gear = gear
                row.Destroying:Once(function()
                    menu:Destroy()
                end)
                return menu
            end
            local group = ctx.group(section, options)
            function group:Open()
                self:SetVisible(true)
            end
            function group:Close()
                self:SetVisible(false)
            end
            function group:ToggleOpen()
                self:SetVisible(not self.Visible)
            end
            group:SetVisible(false)
            attach("Button", {
                Text = "",
                Icon = "settings",
                Width = 24,
                Callback = function()
                    group:SetVisible(not group.Visible)
                end,
            })
            row.Destroying:Once(function()
                group:Destroy()
            end)
            return group
        end
    end

    function ctx.install(section, target, addCell)
        target = target or section
        for name, factory in pairs(factories) do
            if addCell and (name == "Row" or name == "Background" or name == "ThemePicker") then
                continue
            end
            local function create(_, a, b)
                if state.destroyed then
                    return
                end
                local cfg = arguments(a, b)
                if name == "Toggle" and state.library and state.library.ForceCheckbox then
                    cfg.Checkbox = true
                end
                local el = factory(section, cfg)
                if el then
                    extend(section, el, cfg)
                    if addCell and el._row then
                        addCell(el, cfg)
                    end
                end
                return el
            end
            if target[name] == nil then
                target[name] = create
            end
            target["Add" .. name] = create
        end
        target.AddDependencyGroupbox = target.DependencyBox
        target.AddKeyPicker = target.Keybind
        target.AddTextbox = target.Input
        target.AddUIPassthrough = target.Custom
    end
end
