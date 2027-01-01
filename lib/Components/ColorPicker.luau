return function(ctx)
    local inputRouter = ctx.input
    local clamp = ctx.clamp
    local toWidth = ctx.toWidth
    local createInstance = ctx.New
    local corner = ctx.corner
    local tween = ctx.tween
    local measureText = ctx.measureText
    local colorToHex = ctx.colorToHex
    local hexToColor = ctx.hexToColor
    local theme = ctx.theme
    local geometry = ctx.GEO
    local fonts = ctx.F
    local closeAllPops = ctx.closeAllPops
    local registerPop = ctx.registerPop
    local unregisterPop = ctx.unregisterPop
    local mountPop = ctx.mountPop
    local makeRow = ctx.makeRow
    local setRowDim = ctx.setRowDim
    local rowLabel = ctx.rowLabel
    local registerSearch = ctx.registerSearch
    local finishElement = ctx.finishElement

    local function addColorPicker(section, cfg)
        cfg = cfg or {}
        local row, face = makeRow(section, geometry.RowH, toWidth(cfg.Width, nil))
        local hexW = math.ceil(math.max(60, measureText(colorToHex(theme.Accent), 13, fonts.Mono) + 6))
        local lbl = rowLabel(row, cfg.Text, hexW + 9 + geometry.Swatch + geometry.RowPad + geometry.ControlGap)

        local trigger = createInstance("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -geometry.RowPad, 0.5, 0),
            Size = UDim2.new(0, hexW + 9 + geometry.Swatch, 0, geometry.Swatch),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 5,
            Parent = row,
        })
        local hexLbl = createInstance("TextLabel", {
            Size = UDim2.new(0, hexW, 1, 0),
            BackgroundTransparency = 1,
            FontFace = fonts.Mono,
            TextSize = 13,
            TextColor3 = theme:Slot("TextMuted"),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = colorToHex(theme.Accent),
            ZIndex = 6,
            Parent = trigger,
        })
        local swatch = createInstance("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.new(0, geometry.Swatch, 0, geometry.Swatch),
            BackgroundColor3 = theme.Accent,
            BorderSizePixel = 0,
            ZIndex = 6,
            Parent = trigger,
        })
        corner(swatch, geometry.ControlRadius)
        local function layoutTrigger()
            if cfg.Inline then
                lbl.Visible, hexLbl.Visible = false, false
                trigger.Size = UDim2.fromScale(1, 1)
                trigger.Position = UDim2.fromScale(1, 0.5)
                trigger.BackgroundTransparency = 0
                trigger.BackgroundColor3 = theme.Overlay
                swatch.AnchorPoint = Vector2.new(0.5, 0.5)
                swatch.Position = UDim2.fromScale(0.5, 0.5)
                swatch.Size = UDim2.fromOffset(20, 20)
                return
            end
            local available =
                math.max(0, row.AbsoluteSize.X / (ctx.state.scale or 1) - geometry.RowPad * 2 - geometry.ControlGap)
            local showHex = available >= (hexW + 9 + geometry.Swatch) * 2
            local width = math.min(available, showHex and hexW + 9 + geometry.Swatch or geometry.Swatch)
            trigger.Size = UDim2.fromOffset(width, geometry.Swatch)
            trigger.Visible = width >= geometry.Swatch
            hexLbl.Visible = showHex
            lbl.Size = UDim2.new(1, -(geometry.RowPad * 2 + geometry.ControlGap + width), 0, 16)
        end
        if cfg.Inline then
            corner(trigger, 7)
            theme:Bind(trigger, "BackgroundColor3", "Overlay")
        else
            row:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutTrigger)
        end
        layoutTrigger()

        local extra = cfg.Transparency ~= nil and 22 or 0
        local popH = extra + 22 + geometry.SVH + 10 + geometry.Swatch
        local popW = geometry.PopW
        local pop = createInstance("Frame", {
            ClipsDescendants = true,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -geometry.RowPad, 0, geometry.RowH + 6),
            Size = UDim2.new(0, popW, 0, popH),
            BackgroundColor3 = Color3.fromRGB(43, 43, 43),
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 25,
            Parent = row,
        })
        corner(pop, geometry.PopupRadius)
        local popFace = createInstance("Frame", {
            Position = UDim2.fromOffset(10, 10),
            Size = UDim2.new(1, -20, 1, -20),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Parent = pop,
        })

        local sv = createInstance("Frame", {
            Name = "SaturationValue",
            Size = UDim2.new(1, -(geometry.HueW + 10), 1, -geometry.Swatch - 10 - extra),
            Active = true,
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderSizePixel = 0,
            Parent = popFace,
        })
        corner(sv, 8)
        local svHue = createInstance("Frame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Parent = sv,
        })
        corner(svHue, 8)
        local svGrad = createInstance("UIGradient", {
            Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1, 0, 0)),
            Rotation = 0,
            Parent = svHue,
        })
        local svDark = createInstance("Frame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderSizePixel = 0,
            Parent = sv,
        })
        corner(svDark, 8)
        createInstance("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(1, 0),
            }),
            Rotation = 90,
            Parent = svDark,
        })
        local dot = createInstance("Frame", {
            Name = "Marker",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(16, 16),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderSizePixel = 0,
            ZIndex = 3,
            Parent = sv,
        })
        corner(dot, 8)
        local dotFace = createInstance("Frame", {
            Position = UDim2.new(0, 2, 0, 2),
            Size = UDim2.new(1, -4, 1, -4),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Parent = dot,
        })
        corner(dotFace, 6)
        createInstance("UIStroke", { Thickness = 1, Color = Color3.new(1, 1, 1), Parent = dotFace })

        local hue = createInstance("Frame", {
            Name = "Hue",
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 0, 0, 0),
            Size = UDim2.new(0, geometry.HueW, 1, -geometry.Swatch - 10 - extra),
            Active = true,
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Parent = popFace,
        })
        corner(hue, 7)
        createInstance("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
                ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
                ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
                ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
                ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
                ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
                ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
            }),
            Rotation = 90,
            Parent = hue,
        })
        local hdot = createInstance("Frame", {
            Name = "Marker",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0),
            Size = UDim2.fromOffset(geometry.HueW + 4, 8),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderSizePixel = 0,
            ZIndex = 3,
            Parent = hue,
        })
        corner(hdot, 4)
        local hdotFace = createInstance("Frame", {
            Position = UDim2.new(0, 1, 0, 1),
            Size = UDim2.new(1, -2, 1, -2),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Parent = hdot,
        })
        corner(hdotFace, 3)

        local preview = createInstance("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(0, geometry.Swatch, 0, geometry.Swatch),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Parent = popFace,
        })
        corner(preview, 6)
        local previewFace = createInstance("Frame", {
            Position = UDim2.new(0, 0, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = theme.Accent,
            BorderSizePixel = 0,
            Parent = preview,
        })
        corner(previewFace, 6)
        createInstance("TextLabel", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, geometry.Swatch + 10, 1, 0),
            Size = UDim2.new(0, 0, 0, geometry.Swatch),
            BackgroundTransparency = 1,
            FontFace = fonts.Mono,
            TextSize = 11,
            TextColor3 = theme:Slot("TextFaint"),
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = "HEX",
            Parent = popFace,
        })
        local hexVal = createInstance("TextBox", {
            ClearTextOnFocus = false,
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.fromScale(1, 1),
            Size = UDim2.new(0, hexW, 0, geometry.Swatch),
            BackgroundTransparency = 1,
            FontFace = fonts.Mono,
            TextSize = 13,
            TextColor3 = theme:Slot("TextMuted"),
            TextXAlignment = Enum.TextXAlignment.Right,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = colorToHex(theme.Accent),
            Parent = popFace,
        })

        local startColor = hexToColor(cfg.Value) or theme.Accent
        local h, s, v = Color3.toHSV(startColor)
        local cp = { Hex = colorToHex(startColor), Transparency = clamp(ctx.finiteNumber(cfg.Transparency) or 0, 0, 1) }
        local alpha, indicator
        if extra > 0 then
            alpha = createInstance("Frame", {
                Name = "Transparency",
                Position = UDim2.new(0, 0, 1, -geometry.Swatch - 22),
                Size = UDim2.new(1, 0, 0, 12),
                Active = true,
                BorderSizePixel = 0,
                Parent = popFace,
            })
            corner(alpha, 5)
            createInstance("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = alpha })
            indicator = createInstance("Frame", {
                BackgroundColor3 = theme.Text,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0),
                Size = UDim2.fromOffset(3, 12),
                Parent = alpha,
            })
        end

        local renderedHue
        local function render(fire)
            local color = Color3.fromHSV(h, s, v)
            local hex = colorToHex(color)
            if renderedHue ~= h then
                renderedHue = h
                svGrad.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHSV(h, 1, 1))
                hdot.Position = UDim2.fromScale(0.5, h)
            end
            dot.Position = UDim2.fromScale(s, 1 - v)
            dotFace.BackgroundColor3 = color
            swatch.BackgroundColor3 = color
            previewFace.BackgroundColor3 = color
            if hexLbl.Text ~= hex then
                hexLbl.Text = hex
            end
            if hexVal.Text ~= hex and not hexVal:IsFocused() then
                hexVal.Text = hex
            end
            if alpha then
                alpha.BackgroundColor3 = color
                indicator.Position = UDim2.fromScale(cp.Transparency, 0)
                swatch.BackgroundTransparency = cp.Transparency
            end
            cp.Value = color
            cp.Hex = hex
            cp.Color = color
            if fire and cfg.Callback then
                cfg.Callback(hex, color, cp.Transparency)
            end
        end

        local open = false
        local function bindPad(el, apply)
            el.InputBegan:Connect(function(input)
                if not open then
                    return
                end
                ctx.killTween(pop, "Position")
                if inputRouter.Begin(row, input, apply) then
                    apply(input)
                end
            end)
        end
        local function applySV(input)
            local r, sz = sv.AbsolutePosition, sv.AbsoluteSize
            if sz.X < 1 or sz.Y < 1 then
                return
            end
            local saturation = clamp((input.Position.X - r.X) / sz.X, 0, 1)
            local brightness = 1 - clamp((input.Position.Y - r.Y) / sz.Y, 0, 1)
            if s == saturation and v == brightness then
                return
            end
            s, v = saturation, brightness
            render(true)
        end
        local function applyHue(input)
            local r, sz = hue.AbsolutePosition, hue.AbsoluteSize
            if sz.Y < 1 then
                return
            end
            local hueValue = clamp((input.Position.Y - r.Y) / sz.Y, 0, 1)
            if h == hueValue then
                return
            end
            h = hueValue
            render(true)
        end
        bindPad(sv, applySV)
        bindPad(hue, applyHue)
        if alpha then
            bindPad(alpha, function(input)
                cp:SetTransparency(
                    (input.Position.X - alpha.AbsolutePosition.X) / math.max(1, alpha.AbsoluteSize.X),
                    true
                )
            end)
        end
        hexVal.FocusLost:Connect(function(enter)
            if enter then
                cp:Set(hexVal.Text, true)
            end
            hexVal.Text = cp.Hex
        end)
        preview.Active = true
        preview.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                cp:Copy()
            elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                cp:Paste()
            end
        end)

        local transition = 0
        local popFade = ctx.fade(pop)
        local direction = -1
        local function setOpen(o)
            if open == o then
                return
            end
            open = o
            transition = transition + 1
            local generation = transition
            local animate = ctx.state.motion ~= false
                and (not ctx.state.animations or ctx.state.animations.ColorPicker ~= false)
            if o then
                closeAllPops(pop)
                local x, y, cappedH, opensUp = mountPop(row, pop, popH, popW, true)
                direction = opensUp and 1 or -1
                if not pop.Visible then
                    pop.Position = UDim2.new(0, x, 0, y + direction * 6)
                    popFade.Set(1)
                end
                pop.Visible = true
                pop.Interactable = true
                popFade.Play(0, animate and 0.18 or 0, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
                tween(pop, animate and 0.22 or 0, { Position = UDim2.new(0, x, 0, y) }, Enum.EasingStyle.Quart)
                registerPop(row, pop, setOpen, cappedH, popW, true)
            else
                inputRouter.Cancel(row)
                unregisterPop(pop)
                if not animate then
                    pop.Visible = false
                    return
                end
                local pos = pop.Position
                pop.Interactable = false
                tween(
                    pop,
                    0.15,
                    { Position = UDim2.new(0, pos.X.Offset, 0, pos.Y.Offset + direction * 4) },
                    Enum.EasingStyle.Quad,
                    Enum.EasingDirection.In
                )
                popFade.Play(1, 0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, function()
                    if generation == transition and not open and pop.Parent then
                        pop.Visible = false
                    end
                end)
            end
        end
        local disabled = false
        trigger.Activated:Connect(function()
            if disabled then
                return
            end
            setOpen(not open)
        end)
        registerSearch(row, cfg.Text, section)
        render(false)

        function cp:Set(hex, fire)
            local color = hexToColor(hex)
            if not color then
                return
            end
            local hueValue, saturation, brightness = Color3.toHSV(color)
            if saturation > 0 then
                h = hueValue
            end
            if brightness > 0 then
                s = saturation
            end
            v = brightness
            render(fire and true or false)
        end
        function cp:SetTransparency(value, fire)
            self.Transparency = clamp(ctx.finiteNumber(value) or 0, 0, 1)
            render(fire)
        end
        function cp:SetValueRGB(color, transparency)
            if not hexToColor(color) then
                return
            end
            if transparency ~= nil then
                self.Transparency = clamp(ctx.finiteNumber(transparency) or 0, 0, 1)
            end
            self:Set(color, true)
        end
        function cp:SetHSV(hueValue, saturation, brightness, fire)
            h = clamp(ctx.finiteNumber(hueValue) or h, 0, 1)
            s = clamp(ctx.finiteNumber(saturation) or s, 0, 1)
            v = clamp(ctx.finiteNumber(brightness) or v, 0, 1)
            render(fire)
        end
        function cp:GetConfigValue()
            if not alpha then
                return self.Hex
            end
            return { Hex = self.Hex, Transparency = self.Transparency }
        end
        function cp:SetConfigValue(data, fire)
            if type(data) == "table" then
                if not hexToColor(data.Hex) then
                    return
                end
                self:SetTransparency(data.Transparency)
                data = data.Hex
            end
            self:Set(data, fire)
        end
        function cp:Copy()
            ctx.state.clipColor = self:GetConfigValue()
            local copy = ctx.Media.Runtime("setclipboard")
            if copy then
                pcall(copy, self.Hex)
            end
            return self.Hex
        end
        function cp:Paste(value)
            self:SetConfigValue(value or ctx.state.clipColor, true)
        end
        function cp:SetSize(width, height)
            popW, popH = math.clamp(width, 170, 500), math.clamp(height, 145 + extra, 500)
            if open then
                unregisterPop(pop)
                local x, y, capped = mountPop(row, pop, popH, popW, true)
                pop.Position = UDim2.fromOffset(x, y)
                registerPop(row, pop, setOpen, capped, popW, true)
            end
        end
        if cfg.Resizable then
            local handle = createInstance("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, 0, 0, 0),
                Size = UDim2.fromOffset(12, 12),
                BackgroundTransparency = 1,
                TextColor3 = theme.TextMuted,
                Text = utf8.char(8599),
                TextSize = 11,
                Parent = pop,
            })
            handle.InputBegan:Connect(function(input)
                local origin, width, height = input.Position, popW, popH
                inputRouter.Begin(row, input, function(moved)
                    local delta = (moved.Position - origin) / (ctx.state.scale or 1)
                    cp:SetSize(width + delta.X, height - delta.Y)
                end)
            end)
        end
        function cp:Open()
            if not disabled then
                setOpen(true)
            end
        end
        function cp:Close()
            setOpen(false)
        end
        local function setEnabled(v)
            disabled = not v
            setRowDim(row, face, disabled)
            if disabled and open then
                setOpen(false)
            end
            lbl.TextTransparency = disabled and 0.5 or 0
            hexLbl.TextTransparency = disabled and 0.5 or 0
            swatch.BackgroundTransparency = disabled and 0.45 or cp.Transparency
        end
        finishElement("ColorPicker", cp, cfg, row, { trigger }, pop, setEnabled)
        function cp:SetValue(value, amount)
            if type(amount) == "number" then
                self.Transparency = clamp(amount, 0, 1)
            end
            if type(value) == "table" then
                self:SetHSV(value[1], value[2], value[3], amount ~= false)
            else
                self:Set(value, amount ~= false)
            end
        end
        function cp:SetHSVFromRGB(value)
            self:Set(value, false)
        end
        return cp
    end

    return addColorPicker
end
