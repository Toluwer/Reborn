return function(core, themeModule, icon, captions)
    local createInstance, corner, tween = core.New, core.corner, core.tween
    local geometry, fonts = themeModule.Geometry, themeModule.Fonts
    local width, height = 464, 272

    local function visibleRow(entry, parent)
        if entry.hidden or entry.kind == "Group" or not entry.row:IsDescendantOf(parent) then
            return false
        end
        local node = entry.row
        while node and node ~= parent do
            if node:IsA("GuiObject") and not node.Visible then
                return false
            end
            node = node.Parent
        end
        return true
    end

    local function snapshot(state)
        local tabs, groups = {}, {}
        local active = state.activeTab
        for _, tab in ipairs(state.tabs) do
            if tab.Button.Visible then
                table.insert(tabs, tab)
            end
        end
        table.sort(tabs, function(a, b)
            return a.Button.LayoutOrder < b.Button.LayoutOrder
        end)
        if not active then
            return tabs, groups
        end
        local columns = active.Columns or { active.Page }
        for index, column in ipairs(columns) do
            local sections = {}
            groups[index] = sections
            for _, section in ipairs(state.sections) do
                if section.Frame.Parent == column and section.Frame.Visible then
                    table.insert(sections, { source = section, rows = {} })
                end
            end
            table.sort(sections, function(a, b)
                return a.source.Frame.LayoutOrder < b.source.Frame.LayoutOrder
            end)
            for index, section in ipairs(sections) do
                if index > 3 then
                    break
                end
                if section.source.Collapsed then
                    continue
                end
                for _, entry in ipairs(state.elements) do
                    if visibleRow(entry, section.source.Rows) then
                        table.insert(section.rows, entry)
                        if #section.rows == 6 then
                            break
                        end
                    end
                end
            end
        end
        return tabs, groups
    end

    local function drawPreview(button, theme, mobile, window, tabs, groups, switches)
        local function box(parent, x, y, w, h, color, radius, name)
            local part = createInstance("Frame", {
                Name = name or "Detail",
                Position = UDim2.fromOffset(x, y),
                Size = UDim2.fromOffset(w, h),
                BorderSizePixel = 0,
                BackgroundColor3 = typeof(color) == "Color3" and color or theme:Slot(color),
                Parent = parent,
            })
            if radius then
                corner(part, radius)
            end
            return part
        end
        local function line(parent, x, y, w, color)
            return box(parent, x, y, w, 2, color or "TextMuted", 1)
        end
        local w, h = mobile and 152 or 128, mobile and 78 or 82
        local y = mobile and 17 or 12
        local frame = box(button, (204 - w) / 2, y, w, h, "Background", mobile and 11 or 6, "Preview")
        local rim = createInstance("UIStroke", { Thickness = 2, Color = theme:Slot("Text"), Parent = frame })
        createInstance("UIGradient", {
            Rotation = 72,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(222, 222, 222)),
                ColorSequenceKeypoint.new(0.46, Color3.fromRGB(139, 139, 139)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(97, 97, 97)),
            }),
            Parent = rim,
        })
        if mobile then
            box(frame, 3, (h - 14) / 2, 2, 14, "TextFaint", 1)
            line(frame, (w - 28) / 2, h - 4, 28)
        else
            local neck = box(frame, w / 2 - 8, h, 16, 9, "TextMuted")
            createInstance("UIGradient", {
                Rotation = 90,
                Color = ColorSequence.new(Color3.new(0.4, 0.4, 0.4), Color3.new(1, 1, 1)),
                Parent = neck,
            })
            box(frame, w / 2 - 21, h + 8, 42, 3, "TextMuted", 2)
        end
        local inset = mobile and 8 or 3
        local sw, sh = w - inset * 2, h - (mobile and 10 or 6)
        local screen = box(frame, inset, 3, sw, sh, "Surface", 4, "Window")
        local head = mobile and 13 or 9
        local side = mobile and 0
            or math.clamp(
                math.round(sw * window:GetSidebarWidth() / math.max(1, window.MainFrame.Size.X.Offset)),
                10,
                38
            )
        line(screen, 4, math.floor(head / 2) - 1, math.clamp(#tostring(window.Title) * 2, 10, 20), "Text")
        box(screen, 2, head, sw - 4, 1, "Line")
        local count = math.min(#tabs, mobile and 3 or 5)
        local active = table.find(tabs, window.ActiveTab) or 1
        local first = math.max(1, active - count + 1)
        if mobile then
            if count > 0 then
                local step = 23
                local strip = box(
                    screen,
                    math.floor((sw - step * count - 2) / 2),
                    1,
                    step * count + 2,
                    11,
                    "Overlay",
                    6,
                    "TabStrip"
                )
                for i = 1, count do
                    local x = 1 + (i - 1) * step
                    local selected = i + first - 1 == active
                    if selected then
                        box(strip, x, 1, step, 9, "LineStrong", 5)
                    end
                    local length = math.min(step - 6, 14)
                    line(strip, x + math.floor((step - length) / 2), 4, length, selected and "Text" or "TextMuted")
                end
            end
        else
            local rail = box(screen, 0, head + 1, side, sh - head - 1, "Surface", 3, "Sidebar")
            box(rail, side - 1, 1, 1, sh - head - 4, "Line")
            line(rail, 3, 3, 4, "TextFaint")
            for i = 1, count do
                local top = math.floor((sh - head - count * 8) / 2) + (i - 1) * 8
                local selected = i + first - 1 == active
                if selected then
                    box(rail, 1, top, side - 3, 7, "RowHover", 2)
                end
                local ink = selected and "Text" or "TextMuted"
                box(rail, 3, top + 2, 3, 3, ink, 1)
                if side > 13 and not window.SidebarCompacted then
                    line(rail, 8, top + 3, math.clamp(#tostring(tabs[i + first - 1].Name) * 2, 4, side - 10), ink)
                end
            end
            local sidebar = window.CollapseButton.Parent
            local footer = sidebar and sidebar:FindFirstChild("Footer")
            if footer and footer.Visible then
                line(rail, 3, sh - head - 6, math.min(11, side - 6), "TextFaint")
            end
            line(screen, sw - 14, 3, 4, "TextFaint")
            for _, angle in ipairs({ -45, 45 }) do
                box(screen, sw - 7, 3, 5, 1, "TextMuted").Rotation = angle
            end
        end
        if window.SearchBox then
            local search =
                box(screen, sw - (mobile and 28 or 44), mobile and 2 or 1, 26, mobile and 8 or 6, "Overlay", 3)
            line(search, 4, mobile and 3 or 2, 11, "TextFaint")
        end
        if window.ActiveTab and window.ActiveTab.IsKeyTab then
            local center = math.floor((sw + side) / 2)
            local y = math.floor((sh + head) / 2)
            line(screen, center - 13, y - 10, 26, "Text")
            line(screen, center - 21, y - 5, 42, "TextFaint")
            local field = box(screen, center - 26, y + 1, 36, 8, "Overlay", 2)
            line(field, 3, 3, 7, "TextFaint")
            box(screen, center + 12, y + 1, 14, 8, "Accent", 2)
            return
        end
        local function drawRow(parent, entry, top, width, height)
            local kind, value = entry.kind, entry.el.Value
            local row = box(parent, 1, top, width, height, "Overlay", 2, kind)
            local length =
                math.clamp(#tostring(entry.cfg.Text or "") * 2, 5, math.min(width - 22, math.floor(width * 0.48)))
            local center = math.floor(height / 2)
            if kind == "Slider" or kind == "ProgressBar" then
                line(row, 2, 2, length)
                local minimum, maximum = tonumber(entry.cfg.Min) or 0, tonumber(entry.cfg.Max) or 100
                local percent =
                    math.clamp(((tonumber(value) or minimum) - minimum) / math.max(0.001, maximum - minimum), 0, 1)
                local fill = math.round((width - 8) * percent)
                line(row, 4, 7, width - 8, "LineStrong")
                if fill > 0 then
                    line(row, 4, 7, fill, "Accent")
                end
                if kind == "Slider" then
                    box(row, 2 + fill, 6, 4, 4, "Handle", 2)
                end
            elseif kind == "Toggle" or kind == "Checkbox" then
                line(row, 2, center - 1, length)
                local track = box(row, 0, 0, 14, 8, value and "Accent" or "LineStrong", 100, "Switch")
                track.AnchorPoint = Vector2.new(1, 0.5)
                track.Position = UDim2.new(1, -2, 0.5, 0)
                local knob = box(track, 0, 0, 6, 6, value and "ToggleKnob" or "Text", 100, "Knob")
                knob.AnchorPoint = Vector2.new(value and 1 or 0, 0.5)
                table.insert(
                    switches,
                    { track = track, knob = knob, scale = createInstance("UIScale", { Parent = track }) }
                )
            elseif kind == "Button" then
                line(row, math.floor((width - length) / 2), center - 1, length, "Text")
            else
                line(row, 2, center - 1, length)
                if kind == "ColorPicker" then
                    box(row, width - 8, center - 3, 6, 6, entry.el.Color or "Accent", 2)
                elseif kind ~= "Paragraph" then
                    line(row, width - 10, center - 1, 7, "TextFaint")
                end
            end
        end
        for index, sections in ipairs(groups) do
            local colWidth = math.floor((sw - side - 6 - (#groups - 1) * 2) / #groups)
            local x = side + 3 + (index - 1) * (colWidth + 2)
            local top = head + 4
            for _, section in ipairs(sections) do
                if top + 6 > sh - 1 then
                    break
                end
                line(screen, x + 1, top, math.min(13, colWidth - 4), "TextFaint")
                top += 4
                local body = box(screen, x, top, colWidth, 0, "SectionSurface", 2, "Section")
                local used = 1
                for _, entry in ipairs(section.rows) do
                    local meter = entry.kind == "Slider" or entry.kind == "ProgressBar"
                    local height = meter and 11 or 10
                    if top + used + height + 1 > sh - 1 then
                        break
                    end
                    drawRow(body, entry, used, colWidth - 2, height)
                    used += height + 1
                end
                body.Size = UDim2.fromOffset(colWidth, used)
                top += used + 3
            end
        end
    end

    return function(gui, theme, viewport, connect, window, titleIcon, state, content)
        local backdrop = createInstance("Frame", {
            Name = "DeviceSelection",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Active = true,
            ZIndex = 100,
            Parent = gui,
        })

        local card = createInstance("Frame", {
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
        local cardCorner = corner(card, geometry.WindowRadius)
        local cardOutline = createInstance("UIStroke", {
            Color = theme:Slot("LineStrong"),
            Thickness = 1,
            Transparency = 0.28,
            Parent = card,
        })
        local cardScale = createInstance("UIScale", { Scale = 1, Parent = card })
        local selectorContent = createInstance("Frame", {
            Name = "DeviceOptions",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            ZIndex = 2,
            Parent = card,
        })

        local function label(parent, text, x, y, w, h, size)
            return createInstance("TextLabel", {
                Position = UDim2.fromOffset(x, y),
                Size = UDim2.fromOffset(w, h),
                BackgroundTransparency = 1,
                FontFace = fonts.Medium,
                TextSize = size,
                TextColor3 = theme:Slot("Text"),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = text,
                Parent = parent,
            })
        end
        local title = label(
            selectorContent,
            window.Title,
            geometry.HeaderPad,
            0,
            width - geometry.WinBtn * 2 - 28,
            geometry.Header,
            14
        )
        title.Name = "DeviceTitle"
        if titleIcon then
            titleIcon:Attach(title, geometry.Header)
        end
        local buttons = createInstance("Frame", {
            Position = UDim2.new(1, -2 * geometry.WinBtn, 0, 0),
            Size = UDim2.fromOffset(2 * geometry.WinBtn, geometry.Header),
            BackgroundTransparency = 1,
            Parent = selectorContent,
        })
        local caption = captions(buttons, cardCorner, theme, connect)
        local minimize, minus = caption(0, "minus", false)
        local close = caption(geometry.WinBtn, "x", true)
        minimize.Name, close.Name = "Minimize", "Close"
        local plus = icon(minimize, "plus", 18, theme.TextFaint)
        plus.Position, plus.ZIndex, plus.Visible = minus.Position, 2, false
        local body = createInstance("Frame", {
            Name = "Choices",
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, geometry.Header),
            Size = UDim2.fromOffset(width, height - geometry.Header),
            Parent = selectorContent,
        })
        label(body, "Choose your device", 22, 17, 400, 26, 20).FontFace = fonts.Semibold
        local function option(name, offset)
            local button = createInstance("TextButton", {
                Name = name,
                Position = UDim2.fromOffset(offset, 60),
                Size = UDim2.fromOffset(204, 152),
                BackgroundColor3 = theme:Slot("SectionSurface"),
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                Parent = body,
            })
            corner(button, 9)
            local border = createInstance("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = theme:Slot("LineStrong"),
                Parent = button,
            })
            label(button, name, 16, 108, 142, 28, 16)
            local arrow = icon(button, "chevron-right", 18, theme.TextMuted)
            arrow.Position = UDim2.fromOffset(172, 113)
            local function hover(active)
                tween(button, 0.13, { BackgroundColor3 = active and theme.Overlay or theme.SectionSurface })
                tween(border, 0.13, { Color = active and theme.Accent or theme.LineStrong })
                tween(arrow, 0.13, { ImageColor3 = active and theme.AccentText or theme.TextMuted })
            end
            button.MouseEnter:Connect(function()
                hover(true)
            end)
            button.MouseLeave:Connect(function()
                hover(false)
            end)
            button.SelectionGained:Connect(function()
                hover(true)
            end)
            button.SelectionLost:Connect(function()
                hover(false)
            end)
            return button
        end
        local desktop = option("Desktop", 22)
        local mobile = option("Mobile", 238)
        local switches = {}
        local function centerSwitches()
            local scale = cardScale.Scale
            local diameter = math.max(4, math.round(8 * scale))
            local span = math.round(diameter * geometry.SwitchW / geometry.SwitchH)
            local pad = math.max(1, math.round(diameter / 6))
            local d = diameter - pad * 2
            for _, switch in ipairs(switches) do
                local edge = switch.knob.AnchorPoint.X
                switch.scale.Scale = 1 / scale
                switch.track.Size = UDim2.fromOffset(span, diameter)
                switch.knob.Size = UDim2.fromOffset(d, d)
                switch.knob.Position = UDim2.new(edge, edge == 1 and -pad or pad, 0.5, 0)
            end
        end
        local pending = false
        local function schedule()
            if pending or not state.deviceSelectionPending then
                return
            end
            pending = true
            task.defer(function()
                pending = false
                if not backdrop.Parent or not state.deviceSelectionPending then
                    return
                end
                local tabs, groups = snapshot(state)
                table.clear(switches)
                for _, button in ipairs({ desktop, mobile }) do
                    local previous = button:FindFirstChild("Preview")
                    if previous then
                        previous:Destroy()
                    end
                    drawPreview(button, theme, button == mobile, window, tabs, groups, switches)
                end
                centerSwitches()
            end)
        end
        local added = content.DescendantAdded:Connect(schedule)
        local removed = content.DescendantRemoving:Connect(schedule)
        local function stopPreview()
            added:Disconnect()
            removed:Disconnect()
        end
        backdrop.Destroying:Once(stopPreview)
        cardScale:GetPropertyChangedSignal("Scale"):Connect(centerSwitches)
        schedule()
        minimize.Activated:Connect(function()
            local collapsed = body.Visible
            backdrop.Active = not collapsed
            body.Visible, minus.Visible, plus.Visible = not collapsed, not collapsed, collapsed
            tween(card, 0.18, { Size = UDim2.fromOffset(width, collapsed and geometry.Header or height) })
        end)
        close.Activated:Connect(function()
            window:Destroy()
        end)
        local allowFit = true
        local function lockFit()
            stopPreview()
            allowFit = false
            body.Visible = true
            selectorContent.Interactable = false
            core.killTween(card, "Size")
        end
        local function fit()
            if not backdrop.Parent or not allowFit then
                return
            end
            local size = gui.AbsoluteSize
            if size.X <= 0 or size.Y <= 0 then
                size = viewport()
            end
            local preferred = math.max(0.85, math.min(size.X / 1280, size.Y / 720))
            cardScale.Scale = math.max(0.1, math.min(preferred, (size.X - 28) / width, (size.Y - 28) / height))
        end

        connect(gui:GetPropertyChangedSignal("AbsoluteSize"), fit)
        fit()
        return backdrop, desktop, mobile, card, cardScale, selectorContent, cardOutline, cardCorner, lockFit
    end
end
