return function(ctx)
    local inputRouter = ctx.input
    local rnd = ctx.rnd
    local clamp = ctx.clamp
    local toWidth = ctx.toWidth
    local New = ctx.New
    local finiteNumber = ctx.finiteNumber
    local corner = ctx.corner
    local fmtNum = ctx.fmtNum
    local theme = ctx.theme
    local GEO = ctx.GEO
    local makeRow = ctx.makeRow
    local setRowDim = ctx.setRowDim
    local registerSearch = ctx.registerSearch
    local finishElement = ctx.finishElement

    local function addSlider(section, cfg)
        cfg = cfg or {}
        local row, face = makeRow(section, cfg.Compact and GEO.SliderH - 6 or GEO.SliderH, toWidth(cfg.Width, nil))

        local label, display = ctx.meterHeader(row, cfg.Text, 0.35)
        local track = New("TextButton", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, GEO.RowPad, 1, -6),
            Size = UDim2.new(1, -GEO.RowPad * 2, 0, GEO.SliderTrackH),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            Parent = row,
        })
        local rail = New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, GEO.HandleD / 2, 0.5, 0),
            Size = UDim2.new(1, -GEO.HandleD, 0, 6),
            BackgroundColor3 = theme:Slot("LineStrong"),
            BorderSizePixel = 0,
            Parent = track,
        })
        corner(rail, 3)
        local fill = New("Frame", {
            Size = UDim2.fromScale(0, 1),
            BorderSizePixel = 0,
            Parent = rail,
        })
        theme:Bind(fill, "BackgroundColor3", "Accent")
        corner(fill, 3)
        local handle = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0, 0.5),
            Size = UDim2.new(0, GEO.HandleD, 0, GEO.HandleD),
            BackgroundColor3 = theme.Handle,
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = rail,
        })
        corner(handle, GEO.HandleD / 2)

        local min, max = ctx.initialRange(cfg, true)
        local step = finiteNumber(cfg.Step) or 10 ^ -math.clamp(finiteNumber(cfg.Rounding) or 0, 0, 8)
        cfg.Format = cfg.Format or cfg.FormatDisplayValue
        if step <= 0 then step = 1 end

        local function snap(raw)
            raw = clamp(raw, min, max)
            if raw == min or raw == max then return raw end
            local units = (raw - min) / step
            if not finiteNumber(units) then return raw end
            return clamp(min + rnd(units) * step, min, max)
        end

        local value = snap(finiteNumber(cfg.Value) or min)
        local suffix = tostring(cfg.Suffix or "")
        local sld = { Value = value }

        local function render()
            sld.Value = value
            if type(cfg.Format) == "function" then
                local ok, formatted = pcall(cfg.Format, value)
                display.Text = ok and tostring(formatted) or fmtNum(value) .. suffix
            else
                local maximum = cfg.HideMax == false and (" / " .. fmtNum(max)) or ""
                display.Text = tostring(cfg.Prefix or "") .. fmtNum(value) .. maximum .. suffix
            end

            local progress = (value - min) / (max - min)
            fill.Size = UDim2.fromScale(progress, 1)
            handle.Position = UDim2.fromScale(progress, 0.5)
        end
        local function updateTrackVisibility()
            rail.Visible = track.AbsoluteSize.X / (ctx.state.scale or 1) > GEO.HandleD
        end
        track:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateTrackVisibility)
        updateTrackVisibility()
        render()

        local disabled = false
        local function fromX(x)
            local tw = rail.AbsoluteSize.X
            if not rail.Visible or tw < 1 then return end
            local p = clamp((x - rail.AbsolutePosition.X) / tw, 0, 1)
            local nextValue = snap(min + (max - min) * p)
            if nextValue == value then return end
            value = nextValue
            render()
            if cfg.Callback then cfg.Callback(value) end
        end
        track.InputBegan:Connect(function(input)
            if disabled then return end
            if inputRouter.Begin(row, input, function(movement)
                fromX(movement.Position.X)
            end) then
                fromX(input.Position.X)
            end
        end)
        registerSearch(row, cfg.Text, section)

        function sld:Set(v, fire)
            local number = finiteNumber(v)
            if number == nil then return end
            value = snap(number)
            render()
            if fire and cfg.Callback then cfg.Callback(value) end
        end
        function sld:SetRange(mn, mx)
            mn, mx = ctx.meterRange(mn, mx)
            if not mn then return false end
            min, max = mn, mx
            value = snap(value)
            render()
            return true
        end
        function sld:SetMin(v) return self:SetRange(v, max) end
        function sld:SetMax(v) return self:SetRange(min, v) end
        function sld:SetPrefix(text) cfg.Prefix = text render() end
        function sld:SetSuffix(text) suffix = tostring(text or "") render() end
        if cfg.Editable ~= false and cfg.AllowRightClickInput ~= false then
            local editor = New("TextBox", {
                Position = display.Position, Size = display.Size, AnchorPoint = display.AnchorPoint,
                FontFace = display.FontFace, TextSize = 13, BackgroundColor3 = theme.Surface,
                TextColor3 = theme.Text, Text = "", ClearTextOnFocus = false, BorderSizePixel = 0,
                Visible = false, ZIndex = 8, Parent = display.Parent,
            })
            corner(editor, GEO.ControlRadius)
            row.InputBegan:Connect(function(input)
                if disabled or input.UserInputType ~= Enum.UserInputType.MouseButton2 then return end
                editor.Text, editor.Visible = fmtNum(value), true
                editor:CaptureFocus()
            end)
            editor.FocusLost:Connect(function(enter)
                editor.Visible = false
                if enter and not disabled then sld:Set(editor.Text, true) end
            end)
        end
        local function setEnabled(v)
            disabled = not v
            if disabled then inputRouter.Cancel(row) end
            setRowDim(row, face, disabled)
            ctx.dimMeter(disabled, label, display, rail, fill)
            handle.BackgroundTransparency = disabled and 0.55 or 0
        end
        return finishElement("Slider", sld, cfg, row, { track }, nil, setEnabled)
    end

    return addSlider
end
