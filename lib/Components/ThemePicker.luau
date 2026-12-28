return function(ctx, Theme)
    local New, host, theme = ctx.New, ctx.backgroundHost, ctx.theme

    local function readPixels(source)
        local frame = source.Frame
        local ok, image = pcall(function()
            return game:GetService("AssetService"):CreateEditableImageAsync(Content.fromUri(frame.Uri))
        end)
        if ok and image then
            local success, result = pcall(function()
                local offset, size = ctx.Media.SpriteRect(frame, image.Size)
                if size.X == 0 then size = image.Size end
                local w, h = math.max(1, math.floor(size.X)), math.max(1, math.floor(size.Y))
                local bytes = image:ReadPixelsBuffer(Vector2.new(math.floor(offset.X), math.floor(offset.Y)), Vector2.new(w, h))
                return { Width = w, Height = h, Get = function(i)
                    local p = (i - 1) * 4
                    return Color3.fromRGB(buffer.readu8(bytes, p), buffer.readu8(bytes, p + 1), buffer.readu8(bytes, p + 2)),
                        buffer.readu8(bytes, p + 3) / 255
                end }
            end)
            image:Destroy()
            if success then return result end
        end
        local file = ctx.Media.Source(source.Source)
        local read = ctx.Media.Runtime("readfile")
        if not (file and file.Path and read) or frame.RectSize then return end
        local decode = file.Path:lower():match("%.gif$") and ctx.decodeGIF or ctx.decodeImage
        local decoded = decode(read(file.Path), { Resolution = 72 })
        if not decoded then return end
        local first = decoded.Frames[1]
        return { Width = decoded.Width, Height = decoded.Height, Get = function(i)
            return first.Pixels[i], first.Alphas and first.Alphas[i] or 1
        end }
    end

    local function sampler(data, fit, viewport)
        local w, h = data.Width, data.Height
        local sx, sy = 1, 1
        if fit ~= Enum.ScaleType.Stretch and viewport.X > 0 and viewport.Y > 0 then
            local scale = (fit == Enum.ScaleType.Crop and math.max or math.min)(viewport.X / w, viewport.Y / h)
            sx, sy = viewport.X / (w * scale), viewport.Y / (h * scale)
        end
        return function(x, y)
            x, y = (x - 0.5) * sx + 0.5, (y - 0.5) * sy + 0.5
            if x < 0 or x > 1 or y < 0 or y > 1 then return end
            local color, alpha = data.Get(1 + math.min(w - 1, math.floor(x * w)) + math.min(h - 1, math.floor(y * h)) * w)
            if color and alpha > 0.05 then return theme.Surface:Lerp(color, alpha) end
        end
    end

    local function dominant(sample)
        local groups, best = {}, nil
        for y = 1, 32 do
            for x = 1, 32 do
                local color = sample((x - 0.5) / 32, (y - 0.5) / 32)
                if color then
                    local h, s, v = color:ToHSV()
                    local key = s < 0.16 and -1 - math.floor(v * 4) or math.round(h * 18) % 18
                    local weight = 0.025 + v * (0.08 + s * s)
                    local group = groups[key] or { score = 0, color = color }
                    group.score += weight
                    group.color = group.color:Lerp(color, weight / group.score)
                    groups[key] = group
                    if not best or group.score > best.score then best = group end
                end
            end
        end
        return best and best.color
    end

    local function openLens(source, data, accept)
        local offset, size = ctx.Media.SpriteRect(source.Frame, source.Size)
        local canvas = New("ImageButton", {
            Name = "ThemeSampler", Image = source.Frame.Uri, ImageRectOffset = offset, ImageRectSize = size,
            ScaleType = source.Fit, BackgroundColor3 = theme.Surface, AutoButtonColor = false,
            BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 100, Parent = host.Parent,
        })
        ctx.corner(canvas, ctx.GEO.WindowRadius)
        local lens = New("Frame", {
            Name = "Loupe", Size = UDim2.fromOffset(110, 110), AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = Color3.new(), BorderSizePixel = 0, ZIndex = 3, Parent = canvas,
        })
        ctx.corner(lens, 55)
        local rim = New("UIStroke", { Thickness = 5, Parent = lens })
        local cells, focus = {}, nil
        for y = -4, 4 do
            for x = -4, 4 do
                if x*x + y*y <= 19 then
                    local cell = New("Frame", {
                        BorderSizePixel = 0, Position = UDim2.fromOffset(50 + x*11, 50 + y*11),
                        Size = UDim2.fromOffset(10, 10), Parent = lens,
                    })
                    if x == 0 and y == 0 then
                        focus = New("UIStroke", { Thickness = 2, Parent = cell })
                    end
                    table.insert(cells, { cell, x, y })
                end
            end
        end
        local function label(text, width, position)
            local button = New("TextButton", {
                Text = text, Size = UDim2.fromOffset(width, 32), Position = position, TextSize = 14,
                FontFace = ctx.F.Semibold, TextColor3 = theme.Text, BackgroundColor3 = theme.Overlay,
                BorderSizePixel = 0, ZIndex = 5, Parent = canvas,
            })
            ctx.corner(button, 16)
            return button
        end
        local cancel = label("Cancel", 78, UDim2.new(0, 12, 1, -44))
        local apply = label("Apply", 78, UDim2.new(1, -90, 1, -44))
        local hex = label("", 88, UDim2.new(0.5, -44, 1, -44))
        hex.AutoButtonColor = false
        local picked, barAtTop
        apply.Interactable = false
        local function paint(x, y)
            local viewport = canvas.AbsoluteSize
            if viewport.X <= 0 or viewport.Y <= 0 then return end
            local sample = sampler(data, source.Fit, viewport)
            x, y = math.clamp(x, 0, 1), math.clamp(y, 0, 1)
            local color = sample(x, y)
            if not color then return end
            picked = color
            apply.Interactable = true
            lens.Position = UDim2.fromScale(x, y)
            local atBottom = y > 0.66
            if atBottom ~= barAtTop then
                barAtTop = atBottom
                local barY = atBottom and UDim.new(0, 12) or UDim.new(1, -44)
                for _, control in ipairs({ cancel, hex, apply }) do
                    control.Position = UDim2.new(control.Position.X, barY)
                end
            end
            rim.Color, hex.BackgroundColor3 = color, color
            hex.TextColor3 = Theme.Foreground(color)
            hex.Text = "#" .. color:ToHex():upper()
            focus.Color = hex.TextColor3
            for _, cell in ipairs(cells) do
                cell[1].BackgroundColor3 = sample(x + cell[2]*2/viewport.X, y + cell[3]*2/viewport.Y) or theme.Surface
            end
        end
        local function move(input)
            local p, pos, bounds = input.Position, canvas.AbsolutePosition, canvas.AbsoluteSize
            paint((p.X - pos.X) / bounds.X, (p.Y - pos.Y) / bounds.Y)
        end
        canvas.InputBegan:Connect(function(input)
            if ctx.input.Begin(canvas, input, move) then move(input) end
        end)
        canvas.Destroying:Connect(function() ctx.input.Cancel(canvas) end)
        cancel.Activated:Connect(function() canvas:Destroy() end)
        apply.Activated:Connect(function()
            if picked then canvas:Destroy(); accept("#" .. picked:ToHex():upper()) end
        end)
        paint(0.5, 0.5)
        return canvas
    end

    return function(section, cfg)
        cfg = cfg or {}
        local menu, button, lens, connection
        local current, custom, fallback = "Blue", nil, "Blue"
        local generation, destroyed, failed = 0, false, nil
        local function source()
            return ctx.background.Snapshot and ctx.background:Snapshot()
        end
        local function refresh()
            local choices = table.clone(Theme.Names)
            local ready = source() ~= nil and source() ~= failed
            if ready then table.insert(choices, 1, "Auto") end
            if custom then table.insert(choices, custom) end
            menu:SetOptions(choices)
            menu:Set(current == "Auto" and not ready and fallback or current)
            button:SetEnabled(ready)
        end
        local selectTheme
        local function load(pick)
            generation += 1
            local ticket, snapshot = generation, source()
            if lens then lens:Destroy(); lens = nil end
            if not snapshot or failed == snapshot then
                if current == "Auto" then theme:Set(fallback) end
                return
            end
            button:SetEnabled(false)
            button:Set("Sampling...")
            task.spawn(function()
                local ok, pixels = pcall(readPixels, snapshot)
                if destroyed or ticket ~= generation or source() ~= snapshot then return end
                button:Set("Pick color")
                button:SetEnabled(true)
                local color = ok and pixels and dominant(sampler(pixels, snapshot.Fit, host.AbsoluteSize))
                if not color then
                    failed = snapshot
                    button:Set("Color unavailable")
                    if current == "Auto" then theme:Set(fallback) end
                    refresh()
                    return
                end
                if pick then
                    lens = openLens(snapshot, pixels, function(value) selectTheme(value, true) end)
                else
                    theme:Set(color)
                end
            end)
        end
        selectTheme = function(value, fire)
            if destroyed or type(value) ~= "string" then return false end
            if value ~= "Auto" and not Theme.Presets[value] and not value:match("^#%x%x%x%x%x%x$") then return false end
            if value == "Auto" and fire and (not source() or source() == failed) then return false end
            generation += 1
            if lens then lens:Destroy(); lens = nil end
            current = value
            if value:sub(1, 1) == "#" then custom = value end
            button:Set("Pick color")
            refresh()
            if value == "Auto" then
                load(false)
            else
                fallback = value
                theme:Set(value)
            end
            if fire and cfg.Callback then cfg.Callback(value) end
            return true
        end
        menu = ctx.addDropdown(section, {
            Text = cfg.Text or "Theme", Options = table.clone(Theme.Names), Value = current, Swatches = Theme.Presets,
            Callback = function(value) selectTheme(value, true) end,
        })
        button = ctx.addButton(section, {
            Text = "Pick color", Callback = function() load(true) end,
        })
        connection = host:GetAttributeChangedSignal("HasBackground"):Connect(function()
            if destroyed then return end
            generation += 1
            if lens then lens:Destroy(); lens = nil end
            failed = nil
            button:Set("Pick color")
            refresh()
            if current == "Auto" then load(false) end
        end)
        local picker = {}
        function picker:Set(value, fire) return selectTheme(value, fire) end
        function picker:Get() return current end
        function picker:Pick() if not destroyed and source() then load(true) end end
        function picker:Destroy()
            if destroyed then return end
            destroyed = true
            connection:Disconnect()
            if lens then lens:Destroy() end
            menu:Destroy()
            button:Destroy()
        end
        button.Button.Destroying:Connect(function()
            destroyed = true
            connection:Disconnect()
            if lens then lens:Destroy() end
        end)
        local initial = cfg.Value
        if not initial then
            initial = "#" .. theme.Root:ToHex():upper()
            for name, color in pairs(Theme.Presets) do
                if color == theme.Root then initial = name; break end
            end
        end
        if not selectTheme(initial, false) then selectTheme("Blue", false) end
        return picker
    end
end
