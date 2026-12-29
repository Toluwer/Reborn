return function(Core, Theme, theme, state, gui, viewportSize, root)
    local New = Core.New
    local corner = Core.corner
    local F = Theme.Fonts
    local clamp = Core.clamp
    local measureText = Core.measureText
    local tween = Core.tween
    local killTween = Core.killTween
    local completed = Core.completed

    local tipWrap = New("Frame", {
        Name = "RebornTooltip",
        AnchorPoint = Vector2.new(0, 0.5),
        Size = UDim2.fromOffset(0, 32),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 60,
        Parent = root or gui,
    })
    corner(tipWrap, 8)
    local tipScaler = New("UIScale", { Scale = 1, Parent = tipWrap })
    local tipFace = New("Frame", {
        Position = UDim2.new(0, 0, 0, 0),
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = theme:Slot("SectionSurface"),
        BorderSizePixel = 0,
        Parent = tipWrap,
    })
    corner(tipFace, 8)
    local edge = New("UIStroke", { Color = theme:Slot("LineStrong"), Thickness = 1, Parent = tipFace })
    local tipTxt = New("TextLabel", {
        Position = UDim2.new(0, 10, 0, 0),
        Size = UDim2.new(1, -20, 1, 0),
        BackgroundTransparency = 1,
        FontFace = F.Medium,
        TextSize = 14,
        TextColor3 = theme:Slot("Text"),
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "",
        Parent = tipFace,
    })

    local tipState = { gen = 0, armed = false }
    local function hideTip()
        tipState.gen = tipState.gen + 1
        if not tipState.armed then return end
        tipState.armed = false
        tween(edge, 0.1, { Transparency = 1 })
        tween(tipFace, 0.1, { BackgroundTransparency = 1 })
        local exit = tween(tipTxt, 0.1, { TextTransparency = 1 })
        completed(exit, function()
            if not tipState.armed and tipWrap.Parent and not state.destroyed then tipWrap.Visible = false end
        end)
    end
    local function showTip(text, row)
        local clean = tostring(text or "")
        if clean == "" then return end
        local scale = state.rootScale or state.scale or 1
        local rp, rs = (row.AbsolutePosition - (root or gui).AbsolutePosition) / scale, row.AbsoluteSize / scale
        local vy = viewportSize()
        local generation = tipState.gen
        local tw = math.min(math.max(52, math.ceil(measureText(clean, 14, F.Medium)) + 26), 320, math.max(1, vy.X - 20))
        local sizeScale = math.max(0.01, state.contentScale or 1)
        tipScaler.Scale = sizeScale
        if generation ~= tipState.gen or state.destroyed or state.closed or state.min or not gui.Enabled or not row.Parent then return end
        local x = rp.X + rs.X + 12 * sizeScale
        if x + tw * sizeScale > vy.X - 10 then x = rp.X - 12 * sizeScale - tw * sizeScale end
        if x < 10 then x = 10 end
        local cy = clamp(rp.Y + rs.Y / 2, 22, math.max(22, vy.Y - 22))
        killTween(edge, "Transparency")
        edge.Transparency = 0
        killTween(tipFace, "BackgroundTransparency")
        killTween(tipTxt, "TextTransparency")
        killTween(tipWrap, "Position")
        tipTxt.Text = clean
        tipWrap.Size = UDim2.fromOffset(tw, 32)
        tipWrap.Position = UDim2.fromOffset(math.round(x), math.round(cy))
        tipWrap.Rotation = 0
        tipWrap.Visible = true
        tipFace.BackgroundTransparency = 0
        tipTxt.TextTransparency = 0
    end
    local function tipHover(row, cfg, hosts)
        for _, host in ipairs(hosts) do
            host.MouseEnter:Connect(function()
                local text = cfg.Disabled and cfg.DisabledTooltip or cfg.Tooltip
                if text and tostring(text) ~= "" then
                    tipState.gen = tipState.gen + 1
                    local gen = tipState.gen
                    task.delay(0.55, function()
                        if tipState.gen ~= gen or state.destroyed or state.closed or state.min or not gui.Enabled or not row.Parent then return end
                        local ancestor = row
                        while ancestor and ancestor ~= gui do
                            if ancestor:IsA("GuiObject") and not ancestor.Visible then return end
                            ancestor = ancestor.Parent
                        end
                        if ancestor ~= gui then return end
                        tipState.armed = true
                        showTip(text, row)
                    end)
                end
            end)
            host.MouseLeave:Connect(function()
                tipState.gen = tipState.gen + 1
                hideTip()
            end)
        end
    end

    local function dispose()
        tipState.gen = tipState.gen + 1
        tipState.armed = false
        if tipWrap.Parent then tipWrap.Visible = false end
    end

    return hideTip, tipHover, dispose
end
