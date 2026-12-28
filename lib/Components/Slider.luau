return function(ctx)
    local inputRouter = ctx.input
    local rnd = ctx.rnd
    local clamp = ctx.clamp
    local toWidth = ctx.toWidth
    local New = ctx.New
    local corner = ctx.corner
    local fmtNum = ctx.fmtNum
    local theme = ctx.theme
    local GEO = ctx.GEO
    local F = ctx.F
    local makeRow = ctx.makeRow
    local setRowDim = ctx.setRowDim
    local registerSearch = ctx.registerSearch
    local finishElement = ctx.finishElement

    local function addSlider(section, cfg)
        cfg = cfg or {}
        local row, face = makeRow(section, GEO.SliderH, toWidth(cfg.Width, nil))

        local top = New("Frame", {
            Position = UDim2.fromOffset(GEO.RowPad, GEO.MeterPadTop),
            Size = UDim2.new(1, -GEO.RowPad * 2, 0, GEO.MeterLabelH),
            BackgroundTransparency = 1,
            Parent = row,
        })
        local lblTop = New("TextLabel", {
            Size = UDim2.new(0.65, -GEO.MeterValueGap, 1, 0),
            BackgroundTransparency = 1,
            FontFace = F.Medium,
            TextSize = 14,
            TextColor3 = theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = tostring(cfg.Text or ""),
            Parent = top,
        })
        local val = New("TextLabel", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 0, 0, 0),
            Size = UDim2.new(0.35, 0, 1, 0),
            BackgroundTransparency = 1,
            FontFace = F.Medium,
            TextSize = 13,
            TextColor3 = theme.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Right,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = "",
            Parent = top,
        })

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
            BackgroundColor3 = theme.LineStrong,
            BorderSizePixel = 0,
            Parent = track,
        })
        corner(rail, 3)
        local fill = New("Frame", {
            Size = UDim2.fromScale(0, 1),
            BackgroundColor3 = theme.Accent,
            BorderSizePixel = 0,
            Parent = rail,
        })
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

        local function finiteNumber(raw)
            local value = tonumber(raw)
            if value and value == value and math.abs(value) < math.huge then return value end
        end

        local min = finiteNumber(cfg.Min) or 0
        local max = finiteNumber(cfg.Max) or 100
        if max <= min then max = min + 1 end
        if max <= min or not finiteNumber(max - min) then min, max = 0, 100 end
        local step = finiteNumber(cfg.Step) or 1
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

        theme:Watch(fill, function(frame) frame.BackgroundColor3 = theme.Accent end)
        local function render()
            sld.Value = value
            if type(cfg.Format) == "function" then
                local ok, formatted = pcall(cfg.Format, value)
                val.Text = ok and tostring(formatted) or fmtNum(value) .. suffix
            else
                val.Text = fmtNum(value) .. suffix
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
            sld.Value = value
            render()
            if fire and cfg.Callback then cfg.Callback(value) end
        end
        function sld:SetRange(mn, mx)
            mn = finiteNumber(mn)
            mx = finiteNumber(mx)
            if mn == nil or mx == nil or mx <= mn or not finiteNumber(mx - mn) then return false end
            min = mn
            max = mx
            value = snap(clamp(value, min, max))
            sld.Value = value
            render()
            return true
        end
        local function setEnabled(v)
            disabled = not v
            if disabled then inputRouter.Cancel(row) end
            setRowDim(row, face, disabled)
            lblTop.TextTransparency = disabled and 0.5 or 0
            val.TextTransparency = disabled and 0.5 or 0
            rail.BackgroundTransparency = disabled and 0.6 or 0
            fill.BackgroundTransparency = disabled and 0.6 or 0
            handle.BackgroundTransparency = disabled and 0.55 or 0
        end
        return finishElement("Slider", sld, cfg, row, { track }, nil, setEnabled)
    end

    return addSlider
end
