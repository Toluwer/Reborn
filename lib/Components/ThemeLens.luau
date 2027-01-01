local diameter = 110
local cellSize = 10
local pitch = cellSize + 1
local center = (diameter - cellSize) / 2
local offsets = {}
for y = -4, 4 do
    for x = -4, 4 do
        local radiusSquared = x * x + y * y
        if radiusSquared > 0 and radiusSquared <= 19 then
            table.insert(offsets, Vector2.new(x, y))
        end
    end
end

local function makeGrid(ctx, canvas)
    local lens = ctx.New("Frame", {
        Name = "Loupe",
        Size = UDim2.fromOffset(diameter, diameter),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(16, 16, 16),
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = canvas,
    })
    ctx.corner(lens, diameter / 2)
    local rim = ctx.New("UIStroke", { Thickness = 5, Parent = lens })
    local cells = table.create(#offsets)
    for index, offset in ipairs(offsets) do
        cells[index] = ctx.New("Frame", {
            Position = UDim2.fromOffset(center + offset.X * pitch, center + offset.Y * pitch),
            Size = UDim2.fromOffset(cellSize, cellSize),
            BorderSizePixel = 0,
            Parent = lens,
        })
    end

    local focus = ctx.New("Frame", {
        Name = "Focus",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(cellSize + 4, cellSize + 4),
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = lens,
    })
    ctx.corner(focus, 3)
    local pixel = ctx.New("Frame", {
        Name = "Pixel",
        Position = UDim2.fromOffset(2, 2),
        Size = UDim2.new(1, -4, 1, -4),
        BorderSizePixel = 0,
        Parent = focus,
    })
    ctx.corner(pixel, 1)

    return function(point, color, ink, sample, step)
        lens.Position = UDim2.fromScale(point.X, point.Y)
        rim.Color = color
        pixel.BackgroundColor3 = color
        focus.BackgroundColor3 = ink
        for index, offset in ipairs(offsets) do
            local position = point + offset * step
            cells[index].BackgroundColor3 = sample(position.X, position.Y) or ctx.theme.Surface
        end
    end
end

return function(ctx, sampler, source, data, accept)
    local host = ctx.backgroundHost
    local offset, size = ctx.Media.SpriteRect(source.Frame, source.Size)
    local canvas = ctx.New("ImageButton", {
        Name = "ThemeSampler",
        Image = source.Frame.Uri,
        ImageRectOffset = offset,
        ImageRectSize = size,
        ScaleType = source.Fit,
        BackgroundColor3 = ctx.theme.Surface,
        AutoButtonColor = false,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 100,
        Parent = host.Parent,
    })
    ctx.corner(canvas, ctx.GEO.WindowRadius)
    local drawGrid = makeGrid(ctx, canvas)
    local bar = ctx.New("Frame", {
        Name = "Controls",
        Size = UDim2.new(1, 0, 0, 32),
        Position = UDim2.new(0, 0, 1, -44),
        BackgroundTransparency = 1,
        ZIndex = 5,
        Parent = canvas,
    })

    local function control(class, text, x, anchor)
        local button = ctx.New(class, {
            Text = text,
            Size = UDim2.new(0.3, -4, 1, 0),
            AnchorPoint = Vector2.new(anchor, 0),
            Position = x,
            TextSize = 14,
            FontFace = ctx.F.Semibold,
            TextColor3 = ctx.theme.Text,
            BackgroundColor3 = ctx.theme.Overlay,
            BorderSizePixel = 0,
            Parent = bar,
        })
        ctx.New("UISizeConstraint", { MaxSize = Vector2.new(88, 32), Parent = button })
        ctx.corner(button, 16)
        return button
    end

    local cancel = control("TextButton", "Cancel", UDim2.fromOffset(12, 0), 0)
    local apply = control("TextButton", "Apply", UDim2.new(1, -12, 0, 0), 1)
    local hex = control("TextLabel", "", UDim2.fromScale(0.5, 0), 0.5)
    local sample, step, picked
    local point = Vector2.new(0.5, 0.5)
    local function paint(position)
        point = position
        picked = sample(point.X, point.Y)
        local color = picked or ctx.theme.Surface
        apply.Interactable = picked ~= nil
        apply.TextTransparency = picked and 0 or 0.5
        bar.Position = point.Y > 0.66 and UDim2.fromOffset(0, 12) or UDim2.new(0, 0, 1, -44)
        hex.TextColor3 = ctx.foreground(color)
        hex.BackgroundColor3 = color
        hex.Text = picked and ctx.colorToHex(picked) or "-"
        drawGrid(point, color, hex.TextColor3, sample, step)
    end

    local function resize()
        local viewport = canvas.AbsoluteSize
        if viewport.X <= 0 or viewport.Y <= 0 then
            return
        end
        sample = sampler.project(data, source.Fit, viewport, ctx.theme.Surface)
        step = Vector2.new(2 / viewport.X, 2 / viewport.Y)
        paint(point)
    end

    local function move(input)
        if not sample or canvas.AbsoluteSize.X <= 0 or canvas.AbsoluteSize.Y <= 0 then
            return
        end
        local p = input.Position
        local relative = (Vector2.new(p.X, p.Y) - canvas.AbsolutePosition) / canvas.AbsoluteSize
        paint(Vector2.new(math.clamp(relative.X, 0, 1), math.clamp(relative.Y, 0, 1)))
    end

    canvas:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
    canvas.InputBegan:Connect(function(input)
        if ctx.input.Begin(canvas, input, move) then
            move(input)
        end
    end)
    canvas.Destroying:Connect(function()
        ctx.input.Cancel(canvas)
    end)
    cancel.Activated:Connect(function()
        canvas:Destroy()
    end)
    apply.Activated:Connect(function()
        if picked then
            accept(ctx.colorToHex(picked))
        end
    end)
    resize()
    return canvas
end
