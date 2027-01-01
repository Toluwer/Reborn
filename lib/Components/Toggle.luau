return function(ctx)
    local toWidth = ctx.toWidth
    local createInstance = ctx.New
    local corner = ctx.corner
    local tween = ctx.tween
    local killTween = ctx.killTween
    local theme = ctx.theme
    local geometry = ctx.GEO
    local makeRow = ctx.makeRow
    local setRowDim = ctx.setRowDim
    local rowLabel = ctx.rowLabel
    local overlayBtn = ctx.overlayBtn
    local registerSearch = ctx.registerSearch
    local finishElement = ctx.finishElement

    local function addToggle(section, cfg)
        cfg = cfg or {}
        local row, face = makeRow(section, geometry.RowH, toWidth(cfg.Width, nil))
        local check = cfg.Checkbox
        local width = check and geometry.SwitchH or geometry.SwitchW
        local lbl = rowLabel(row, cfg.Text, width + geometry.RowPad + 10)
        local btn = overlayBtn(row)

        local track = createInstance("Frame", {
            Name = "ToggleTrack",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -geometry.RowPad, 0.5, 0),
            Size = UDim2.new(0, width, 0, geometry.SwitchH),
            BackgroundColor3 = theme.ToggleOff,
            BorderSizePixel = 0,
            ZIndex = 5,
            Parent = row,
        })
        corner(track, check and 5 or geometry.SwitchH / 2)
        local tick
        if check then
            tick = createInstance("TextLabel", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                FontFace = ctx.F.Semibold,
                TextSize = 16,
                Text = utf8.char(10003),
                ZIndex = 7,
                Parent = track,
            })
        end
        local inset = (geometry.SwitchH - geometry.Knob) / 2
        local knob = createInstance("Frame", {
            Name = "ToggleKnob",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, inset, 0.5, 0),
            Size = UDim2.new(0, geometry.Knob, 0, geometry.Knob),
            BackgroundColor3 = theme.Handle,
            BorderSizePixel = 0,
            ZIndex = 6,
            Parent = track,
        })
        knob.Visible = not check
        corner(knob, geometry.Knob / 2)

        local value = cfg.Value and true or false
        local tog = { Value = value, Track = track, HitTarget = btn }

        local function render(fire, instant)
            local nx = value and (geometry.SwitchW - geometry.Knob - inset) or inset
            local position = UDim2.new(0, nx, 0.5, 0)
            local color = value and theme.Accent or theme.ToggleOff
            knob.BackgroundColor3 = value and theme.ToggleKnob or theme.Handle
            if instant then
                killTween(knob, "Position")
                killTween(track, "BackgroundColor3")
                knob.Position = position
                track.BackgroundColor3 = color
            else
                tween(knob, 0.18, { Position = position }, Enum.EasingStyle.Quart)
                tween(track, 0.18, { BackgroundColor3 = color })
            end
            if tick then
                tick.Visible = value
                tick.TextColor3 = theme.OnAccent
            end
            tog.Value = value
            if fire and cfg.Callback then
                cfg.Callback(value)
            end
        end
        theme:Watch(track, function()
            if tick then
                tick.TextColor3 = theme.OnAccent
            end
            if not value then
                return
            end
            killTween(track, "BackgroundColor3")
            track.BackgroundColor3 = theme.Accent
            knob.BackgroundColor3 = theme.ToggleKnob
        end)
        local disabled = false
        btn.Activated:Connect(function()
            if disabled then
                return
            end
            value = not value
            render(true)
        end)
        render(false, true)
        registerSearch(row, cfg.Text, section)

        function tog:Set(v, fire)
            value = v and true or false
            render(fire and true or false)
        end
        local function setEnabled(v)
            disabled = not v
            setRowDim(row, face, disabled)
            lbl.TextTransparency = disabled and 0.5 or 0
            knob.BackgroundTransparency = disabled and 0.45 or 0
            track.BackgroundTransparency = disabled and 0.45 or 0
            render(false, true)
        end
        return finishElement(check and "Checkbox" or "Toggle", tog, cfg, row, { btn }, nil, setEnabled)
    end

    return addToggle
end
