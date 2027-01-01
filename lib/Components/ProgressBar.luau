return function(ctx)
    local createInstance = ctx.New
    local finiteNumber = ctx.finiteNumber
    local corner = ctx.corner
    local tween = ctx.tween
    local killTween = ctx.killTween
    local theme = ctx.theme
    local geometry = ctx.GEO

    local function addProgressBar(section, cfg)
        cfg = cfg or {}
        local min, max = ctx.initialRange(cfg, false)
        local value = math.clamp(finiteNumber(cfg.Value) or min, min, max)
        local showValue = cfg.ShowValue ~= false
        local duration = math.clamp(finiteNumber(cfg.Duration) or 0.20, 0, 2)
        local row, face = ctx.makeRow(section, geometry.ProgressH, ctx.toWidth(cfg.Width, nil))
        local label, display = ctx.meterHeader(row, cfg.Text, showValue and 0.28 or 0)
        local track = createInstance("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, geometry.RowPad, 1, -geometry.RowPad - 1),
            Size = UDim2.new(1, -geometry.RowPad * 2, 0, 6),
            BackgroundColor3 = theme:Slot("LineStrong"),
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = row,
        })
        corner(track, 3)
        local fill = createInstance("Frame", {
            Size = UDim2.new(0, 0, 1, 0),
            BorderSizePixel = 0,
            Parent = track,
        })
        corner(fill, 3)

        local bar = { Value = value, Min = min, Max = max }
        local destroyed = false
        local unbind
        if typeof(cfg.Color) == "Color3" then
            fill.BackgroundColor3 = cfg.Color
        else
            unbind = theme:Bind(fill, "BackgroundColor3", "Accent")
        end

        local function render(animate)
            local fraction = math.clamp((value - min) / (max - min), 0, 1)
            bar.Value = value
            bar.Min = min
            bar.Max = max
            if showValue then
                if type(cfg.Format) == "function" then
                    local ok, text = pcall(cfg.Format, value, fraction)
                    if destroyed then
                        return
                    end
                    display.Text = ok and tostring(text) or ctx.fmtNum(value)
                elseif cfg.Suffix ~= nil then
                    display.Text = ctx.fmtNum(value) .. tostring(cfg.Suffix)
                else
                    display.Text = tostring(math.floor(fraction * 100 + 0.5)) .. "%"
                end
            end
            local size = UDim2.fromScale(fraction, 1)
            if animate and duration > 0 then
                tween(fill, duration, { Size = size }, Enum.EasingStyle.Quart)
            else
                killTween(fill, "Size")
                fill.Size = size
            end
        end

        function bar:Set(nextValue, animate)
            if destroyed then
                return
            end
            nextValue = finiteNumber(nextValue)
            if nextValue == nil then
                return
            end
            nextValue = math.clamp(nextValue, min, max)
            if value == nextValue and animate ~= false then
                return
            end
            value = nextValue
            render(animate ~= false)
        end

        function bar:SetRange(mn, mx)
            if destroyed then
                return false
            end
            mn, mx = ctx.meterRange(mn, mx)
            if not mn then
                return false
            end
            min, max = mn, mx
            value = math.clamp(value, min, max)
            render(false)
            return true
        end

        function bar:SetText(text)
            if destroyed then
                return
            end
            label.Text = tostring(text or "")
            ctx.registerSearch(row, label.Text, section)
        end

        function bar:SetColor(color)
            if destroyed or typeof(color) ~= "Color3" then
                return
            end
            if unbind then
                unbind()
                unbind = nil
            end
            fill.BackgroundColor3 = color
        end

        row.Destroying:Connect(function()
            destroyed = true
            killTween(fill, "Size")
        end)
        render(false)
        ctx.registerSearch(row, label.Text, section)
        local function setEnabled(enabled)
            ctx.setRowDim(row, face, not enabled)
            ctx.dimMeter(not enabled, label, display, track, fill)
        end
        return ctx.finishElement("ProgressBar", bar, cfg, row, { row }, nil, setEnabled)
    end

    return addProgressBar
end
