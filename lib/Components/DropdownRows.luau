local function accessory(ctx, cfg, slot, item)
    local value = item.value
    local image = cfg.Images and (cfg.Images[value] or cfg.Images[tostring(value)])
    local color = cfg.Swatches and (cfg.Swatches[value] or cfg.Swatches[tostring(value)])
    if image and not slot.image then
        slot.image = ctx.New("ImageLabel", {
            Size = UDim2.fromOffset(18, 18),
            Position = UDim2.new(0, 7, 0.5, -9),
            BackgroundTransparency = 1,
            Parent = slot.button,
        })
        ctx.corner(slot.image, 9)
    end
    if slot.image then
        slot.image.Visible = image ~= nil
        slot.image.Image = tonumber(image) and "rbxassetid://" .. image or image or ""
    end
    if color and not slot.swatch then
        slot.swatch = ctx.New("Frame", {
            Position = UDim2.new(0, 10, 0.5, -6),
            Size = UDim2.fromOffset(12, 12),
            BorderSizePixel = 0,
            Parent = slot.button,
        })
        ctx.corner(slot.swatch, 6)
        ctx.New("UIStroke", { Color = ctx.theme:Slot("Text"), Transparency = 0.82, Parent = slot.swatch })
    end
    if slot.swatch then
        slot.swatch.Visible = color ~= nil and not image
        if color then
            slot.swatch.BackgroundColor3 = color
        end
    end
    local rule = cfg.Divider == value or type(cfg.Divider) == "table" and table.find(cfg.Divider, value) ~= nil
    if rule and not slot.rule then
        slot.rule = ctx.New("Frame", {
            Size = UDim2.new(0.4, 0, 0, 1),
            Position = UDim2.fromScale(0.3, 0),
            BorderSizePixel = 0,
            BackgroundColor3 = ctx.theme:Slot("LineStrong"),
            Parent = slot.button,
        })
    end
    if slot.rule then
        slot.rule.Visible = rule == true and not item.divider
    end
    local inset = (image or color) and 30 or 10
    slot.label.Position = UDim2.fromOffset(inset, 0)
    slot.label.Size = UDim2.new(1, -inset - (item.divider and 10 or 34), 1, 0)
    slot.label.TextXAlignment = item.divider and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
    if item.divider and not slot.showLines then
        local _, _, showLines = ctx.dividerLines(slot.button, slot.label, 10, 10)
        slot.showLines = showLines
    end
    if slot.showLines then
        slot.showLines(item.divider == true)
    end
end

local function makeSlot(ctx, scroll, cfg, handlers)
    local geo, theme = ctx.GEO, ctx.theme
    local button = ctx.New("TextButton", {
        Name = "Option",
        Size = UDim2.new(1, 0, 0, geo.OptH),
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        BackgroundColor3 = theme:Slot("OptionHover"),
        Text = "",
        AutoButtonColor = false,
        Parent = scroll,
    })
    ctx.corner(button, geo.ControlRadius)
    local label = ctx.New("TextLabel", {
        Name = "Caption",
        BackgroundTransparency = 1,
        FontFace = ctx.F.Medium,
        TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = button,
    })
    local check = ctx.icon(button, "check", 16, theme.Text)
    if check then
        check.AnchorPoint = Vector2.new(1, 0.5)
        check.Position = UDim2.new(1, -10, 0.5, 0)
    end

    local slot = { button = button, label = label }
    function slot:Paint()
        local item = self.item
        if not item then
            return
        end
        local selected = not item.divider and handlers.selected(item.value)
        local hover = self.hovered and not item.disabled
        button.BackgroundTransparency = hover and 0 or selected and 0.35 or 1
        label.TextColor3 = (selected or hover) and theme.Text or theme.TextMuted
        label.TextTransparency = item.disabled and not item.divider and 0.48 or 0
        if check then
            check.Visible = selected
            check.ImageColor3 = theme.Text
        end
    end
    function slot:Bind(item, index)
        self.item, self.hovered = item, false
        button.Visible = item ~= nil
        if not item then
            return
        end
        button.Position = UDim2.fromOffset(0, (index - 1) * (geo.OptH + geo.PopupGap))
        button.LayoutOrder = index
        label.Text = item.label
        accessory(ctx, cfg, self, item)
        self:Paint()
    end

    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            return
        end
        slot.pressed = slot.item
        handlers.press(slot.item, input)
    end)
    button.MouseEnter:Connect(function()
        slot.hovered = true
        handlers.enter(slot.item)
        slot:Paint()
    end)
    button.MouseLeave:Connect(function()
        slot.hovered = false
        slot:Paint()
    end)
    button.Activated:Connect(function(input)
        if not input or not slot.pressed or slot.pressed == slot.item then
            handlers.activate(slot.item, input)
        end
        slot.pressed = nil
    end)
    return slot
end

return function(ctx, scroll, cfg, limit, handlers)
    local pool, items = {}, {}
    local stride = ctx.GEO.OptH + ctx.GEO.PopupGap
    local capacity = limit + 2
    local first
    local function draw()
        local offset = scroll.CanvasPosition.Y / math.max(ctx.state.scale or 1, 0.01)
        local start = math.clamp(math.floor(offset / stride), 1, math.max(1, #items - capacity + 1))
        if start == first then
            return
        end
        first = start
        local count = math.min(capacity, #items)
        local inset = #items > limit and ctx.GEO.PopupInset or 0
        for i = start, start + count - 1 do
            local slotIndex = (i - 1) % capacity + 1
            local slot = pool[slotIndex]
            if not slot then
                slot = makeSlot(ctx, scroll, cfg, handlers)
                pool[slotIndex] = slot
            end
            if slot.inset ~= inset then
                slot.inset = inset
                slot.button.Size = UDim2.new(1, -inset, 0, ctx.GEO.OptH)
            end
            if slot.item ~= items[i] or slot.button.LayoutOrder ~= i then
                slot:Bind(items[i], i)
            end
        end
        for i = count + 1, #pool do
            pool[i]:Bind(nil)
        end
    end
    local function reset(nextItems)
        items = nextItems
        for _, slot in ipairs(pool) do
            slot.item = nil
        end
        first = nil
        draw()
    end
    local function paint()
        for _, slot in ipairs(pool) do
            slot:Paint()
        end
    end
    scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(draw)
    ctx.theme:Watch(scroll, paint)
    return { Reset = reset, Paint = paint, Scroll = draw }
end
