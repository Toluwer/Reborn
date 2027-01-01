return function(core, themeModule, theme, state, gui, viewportSize, root)
    local createInstance = core.New
    local corner = core.corner
    local fonts = themeModule.Fonts
    local clamp = core.clamp
    local measureText = core.measureText
    local tween = core.tween
    local killTween = core.killTween
    local completed = core.completed
    local TextService = game:GetService("TextService")

    local tipWrap = createInstance("Frame", {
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
    local tipScaler = createInstance("UIScale", { Scale = 1, Parent = tipWrap })
    local tipFace = createInstance("Frame", {
        Position = UDim2.new(0, 0, 0, 0),
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = theme:Slot("SectionSurface"),
        BorderSizePixel = 0,
        Parent = tipWrap,
    })
    corner(tipFace, 8)
    local edge = createInstance("UIStroke", { Color = theme:Slot("LineStrong"), Thickness = 1, Parent = tipFace })
    local tipBody = createInstance("ScrollingFrame", {
        Name = "Content",
        Position = UDim2.fromOffset(10, 8),
        Size = UDim2.new(1, -20, 1, -16),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.fromOffset(0, 0),
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = theme:Slot("Text"),
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Parent = tipFace,
    })
    local tipTxt = createInstance("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        FontFace = fonts.Medium,
        TextSize = 14,
        TextColor3 = theme:Slot("Text"),
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true,
        TextTruncate = Enum.TextTruncate.None,
        Text = "",
        Parent = tipBody,
    })

    local tipState = { gen = 0, armed = false }
    local function hideTip()
        tipState.gen = tipState.gen + 1
        if not tipState.armed then
            return
        end
        tipState.armed = false
        tween(edge, 0.1, { Transparency = 1 })
        tween(tipFace, 0.1, { BackgroundTransparency = 1 })
        local exit = tween(tipTxt, 0.1, { TextTransparency = 1 })
        completed(exit, function()
            if not tipState.armed and tipWrap.Parent and not state.destroyed then
                tipWrap.Visible = false
            end
        end)
    end
    local function showTip(text, row)
        local clean = tostring(text or "")
        if clean == "" then
            return
        end
        local scale = state.rootScale or state.scale or 1
        local rp, rs = (row.AbsolutePosition - (root or gui).AbsolutePosition) / scale, row.AbsoluteSize / scale
        local vy = viewportSize()
        local generation = tipState.gen
        local sizeScale = math.max(0.01, state.contentScale or 1)
        local tw = math.min(
            math.max(52, math.ceil(measureText(clean, 14, fonts.Medium)) + 26),
            320,
            math.max(21, (vy.X - 20) / sizeScale)
        )
        local params = Instance.new("GetTextBoundsParams")
        params.Text = clean
        params.Size = 14
        params.Font = fonts.Medium
        params.Width = math.max(1, tw - 20)
        local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
        params:Destroy()
        if not ok then
            bounds =
                TextService:GetTextSize(clean, 14, Enum.Font.GothamMedium, Vector2.new(math.max(1, tw - 20), 100000))
        end
        local textHeight = math.max(16, math.ceil(bounds.Y) + 2)
        local th = math.min(math.max(32, textHeight + 16), 360, math.max(17, (vy.Y - 20) / sizeScale))
        tipScaler.Scale = sizeScale
        if
            generation ~= tipState.gen
            or state.destroyed
            or state.closed
            or state.min
            or not gui.Enabled
            or not row.Parent
        then
            return
        end
        local x = rp.X + rs.X + 12 * sizeScale
        if x + tw * sizeScale > vy.X - 10 then
            x = rp.X - 12 * sizeScale - tw * sizeScale
        end
        x = clamp(x, 10, math.max(10, vy.X - 10 - tw * sizeScale))
        local halfHeight = th * sizeScale / 2
        local cy = clamp(rp.Y + rs.Y / 2, 10 + halfHeight, math.max(10 + halfHeight, vy.Y - 10 - halfHeight))
        killTween(edge, "Transparency")
        edge.Transparency = 0
        killTween(tipFace, "BackgroundTransparency")
        killTween(tipTxt, "TextTransparency")
        killTween(tipWrap, "Position")
        tipTxt.Text = clean
        tipTxt.Size = UDim2.new(1, 0, 0, textHeight)
        tipBody.CanvasSize = UDim2.fromOffset(0, textHeight)
        tipBody.CanvasPosition = Vector2.zero
        tipBody.ScrollingEnabled = textHeight > th - 16
        tipWrap.Size = UDim2.fromOffset(tw, th)
        tipWrap.Position = UDim2.fromOffset(math.round(x), math.round(cy))
        tipWrap.Rotation = 0
        tipWrap.Visible = true
        tipFace.BackgroundTransparency = 0
        tipTxt.TextTransparency = 0
    end
    local function leaveTip()
        tipState.gen = tipState.gen + 1
        local generation = tipState.gen
        task.delay(0.15, function()
            if generation == tipState.gen then
                hideTip()
            end
        end)
    end
    tipWrap.MouseEnter:Connect(function()
        tipState.gen = tipState.gen + 1
    end)
    tipWrap.MouseLeave:Connect(leaveTip)
    local function tipHover(row, cfg, hosts)
        for _, host in ipairs(hosts) do
            host.MouseEnter:Connect(function()
                local text = cfg.Disabled and cfg.DisabledTooltip or cfg.Tooltip
                if text and tostring(text) ~= "" then
                    tipState.gen = tipState.gen + 1
                    local gen = tipState.gen
                    task.delay(0.55, function()
                        if
                            tipState.gen ~= gen
                            or state.destroyed
                            or state.closed
                            or state.min
                            or not gui.Enabled
                            or not row.Parent
                        then
                            return
                        end
                        local ancestor = row
                        while ancestor and ancestor ~= gui do
                            if ancestor:IsA("GuiObject") and not ancestor.Visible then
                                return
                            end
                            ancestor = ancestor.Parent
                        end
                        if ancestor ~= gui then
                            return
                        end
                        tipState.armed = true
                        showTip(text, row)
                    end)
                end
            end)
            host.MouseLeave:Connect(leaveTip)
        end
    end

    local function dispose()
        tipState.gen = tipState.gen + 1
        tipState.armed = false
        if tipWrap.Parent then
            tipWrap.Visible = false
        end
    end

    return hideTip, tipHover, dispose
end
