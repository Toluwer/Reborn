return function(Core, Theme, icon, captions)
    local New, corner, tween = Core.New, Core.corner, Core.tween
    local GEO, F = Theme.Geometry, Theme.Fonts
    local width, height = 464, 272

    local function illustration(button, theme, mobile)
        local function shape(parent, x, y, w, h, color, radius)
            local part = New("Frame", {
                Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
                BorderSizePixel = 0, BackgroundColor3 = theme:Slot(color), Parent = parent,
            })
            if radius then corner(part, radius) end
            return part
        end
        local w, h = mobile and 96 or 110, mobile and 50 or 62
        local x, y = (204 - w) / 2, mobile and 28 or 17
        local screen = shape(button, x, y, w, h, "Background", mobile and 10 or 6)
        New("UIStroke", { Thickness = 2, Color = theme:Slot("TextMuted"), Parent = screen })
        if mobile then
            shape(screen, 4, 20, 3, 10, "TextFaint", 2)
            shape(screen, 36, 45, 24, 2, "TextMuted", 1)
        else
            shape(button, 101, y + h + 1, 2, 9, "TextMuted")
            shape(button, 85, y + h + 9, 34, 2, "TextMuted", 1)
            shape(screen, 8, 7, 26, 3, "TextMuted", 2)
        end
        local pad = mobile and 12 or 8
        local line = shape(screen, pad, mobile and 9 or 16, w - 2 * pad, 14, "Overlay", 4)
        shape(line, 5, 6, 23, 2, "TextMuted", 1)
        local toggle = shape(line, w - 2 * pad - 22, 3, 17, 8, "Accent", 4)
        shape(toggle, 10, 1, 6, 6, "ToggleKnob", 3)
        local track = shape(screen, pad, mobile and 26 or 34, w - 2 * pad, 14, "Overlay", 4)
        shape(track, 6, 6, w - 2 * pad - 12, 2, "TextFaint", 1)
        local filled = math.floor((w - 2 * pad - 12) * 0.64)
        shape(track, 6, 6, filled, 2, "Accent", 1)
        shape(track, 3 + filled, 4, 6, 6, "Handle", 3)
    end

    return function(gui, theme, viewport, connect, window, titleIcon)
        local backdrop = New("Frame", {
            Name = "DeviceSelection",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Active = true,
            ZIndex = 100,
            Parent = gui,
        })

        local card = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(width, height),
            BackgroundColor3 = theme:Slot("Surface"),
            BorderSizePixel = 0,
            Active = true,
            ClipsDescendants = true,
            ZIndex = 101,
            Parent = backdrop,
        })
        local cardCorner = corner(card, GEO.WindowRadius)
        local cardOutline = New("UIStroke", {
            Color = theme:Slot("LineStrong"),
            Thickness = 1,
            Transparency = 0.28,
            Parent = card,
        })
        local cardScale = New("UIScale", { Scale = 1, Parent = card })
        local selectorContent = New("Frame", {
            Name = "DeviceOptions",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            ZIndex = 2,
            Parent = card,
        })

        local function label(parent, text, x, y, w, h, size)
            return New("TextLabel", {
                Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
                BackgroundTransparency = 1, FontFace = F.Medium, TextSize = size,
                TextColor3 = theme:Slot("Text"), TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd, Text = text, Parent = parent,
            })
        end
        local title = label(selectorContent, window.Title, GEO.HeaderPad, 0, width - GEO.WinBtn * 2 - 28, GEO.Header, 14)
        title.Name = "DeviceTitle"
        if titleIcon then titleIcon:Attach(title, GEO.Header) end
        local buttons = New("Frame", {
            Position = UDim2.new(1, -2 * GEO.WinBtn, 0, 0), Size = UDim2.fromOffset(2 * GEO.WinBtn, GEO.Header),
            BackgroundTransparency = 1, Parent = selectorContent,
        })
        local caption = captions(buttons, cardCorner, theme, connect)
        local minimize, minus = caption(0, "minus", false)
        local close = caption(GEO.WinBtn, "x", true)
        minimize.Name, close.Name = "Minimize", "Close"
        local plus = icon(minimize, "plus", 18, theme.TextFaint)
        plus.Position, plus.ZIndex, plus.Visible = minus.Position, 2, false
        local body = New("Frame", {
            Name = "Choices", BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, GEO.Header), Size = UDim2.fromOffset(width, height - GEO.Header),
            Parent = selectorContent,
        })
        label(body, "Choose your device", 22, 17, 400, 26, 20).FontFace = F.Semibold
        local function option(name, offset, mobile)
            local button = New("TextButton", {
                Name = name, Position = UDim2.fromOffset(offset, 60), Size = UDim2.fromOffset(204, 152),
                BackgroundColor3 = theme:Slot("SectionSurface"), BorderSizePixel = 0,
                Text = "", AutoButtonColor = false, Parent = body,
            })
            corner(button, 9)
            local border = New("UIStroke", { Color = theme:Slot("LineStrong"), Parent = button })
            illustration(button, theme, mobile)
            label(button, name, 16, 108, 142, 28, 16)
            local arrow = icon(button, "chevron-right", 18, theme.TextMuted)
            arrow.Position = UDim2.fromOffset(172, 113)
            local function hover(active)
                tween(button, 0.13, { BackgroundColor3 = active and theme.Overlay or theme.SectionSurface })
                tween(border, 0.13, { Color = active and theme.Accent or theme.LineStrong })
                tween(arrow, 0.13, { ImageColor3 = active and theme.AccentText or theme.TextMuted })
            end
            button.MouseEnter:Connect(function() hover(true) end)
            button.MouseLeave:Connect(function() hover(false) end)
            button.SelectionGained:Connect(function() hover(true) end)
            button.SelectionLost:Connect(function() hover(false) end)
            return button
        end
        local desktop = option("Desktop", 22, false)
        local mobile = option("Mobile", 238, true)
        minimize.Activated:Connect(function()
            local collapsed = body.Visible
            backdrop.Active = not collapsed
            body.Visible, minus.Visible, plus.Visible = not collapsed, not collapsed, collapsed
            tween(card, 0.18, { Size = UDim2.fromOffset(width, collapsed and GEO.Header or height) })
        end)
        close.Activated:Connect(function() window:Destroy() end)
        local allowFit = true
        local function lockFit()
            allowFit = false
            body.Visible = true
            selectorContent.Interactable = false
            Core.killTween(card, "Size")
        end
        local function fit()
            if not backdrop.Parent or not allowFit then return end
            local size = gui.AbsoluteSize
            if size.X <= 0 or size.Y <= 0 then size = viewport() end
            local preferred = math.max(0.85, math.min(size.X / 1280, size.Y / 720))
            cardScale.Scale = math.max(0.1, math.min(preferred,
                (size.X - 28) / width, (size.Y - 28) / height))
        end

        connect(gui:GetPropertyChangedSignal("AbsoluteSize"), fit)
        fit()
        return backdrop, desktop, mobile, card, cardScale,
            selectorContent, cardOutline, cardCorner, lockFit
    end
end
