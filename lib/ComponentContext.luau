return function(Core, Theme, Icons, Components, state, theme, inputRouter, lifecycle, popovers)
    local F = Theme.Fonts
    local GEO = Theme.Geometry
    local New = Core.New
    local corner = Core.corner
    local tween = Core.tween
    local killTween = Core.killTween
    local closeAllPops = popovers.CloseAll

    local rowStates = setmetatable({}, { __mode = "k" })
    local widthUpdaters = setmetatable({}, { __mode = "k" })

    local function naturalWidth(kind, cfg, element)
        local text = tostring(cfg.Text or "")
        if kind == "Button" and element.Button then text = element.Button.Text end
        if kind == "Paragraph" and element.Label then text = element.Label.Text end
        local labelWidth = math.ceil(Core.measureText(text, 13, F.Medium))
        local spacing = GEO.RowPad * 2 + GEO.ControlGap

        if kind == "Toggle" then return labelWidth + spacing + GEO.SwitchW end
        if kind == "Dropdown" then
            local value = tostring(cfg.Value or "")
            local valueWidth = math.ceil(Core.measureText(value, 13, F.Medium))
            return labelWidth + spacing + math.max(64, valueWidth + 28)
        end
        if kind == "Keybind" then
            local key = tostring(cfg.Value or "None")
            local keyWidth = math.ceil(Core.measureText(key, 12, F.Medium)) + 20
            return labelWidth + spacing + math.max(90, keyWidth)
        end
        if kind == "ColorPicker" then return labelWidth + spacing + GEO.Swatch + 76 end
        if kind == "Input" then
            local preview = tostring(cfg.Value or cfg.Placeholder or "")
            local inputWidth = math.ceil(Core.measureText(preview, 13, F.Regular)) + 28
            return labelWidth + spacing + math.max(GEO.FieldMinW, inputWidth)
        end
        if kind == "Slider" then return math.max(192, labelWidth + spacing + 64) end
        if kind == "ProgressBar" then return math.max(176, labelWidth + spacing + 48) end
        if kind == "Image" then
            local height = tonumber(cfg.Height) or GEO.ImageH
            return math.max(180, math.ceil(height * 1.45))
        end
        if kind == "Button" then return labelWidth + GEO.RowPad * 3 end
        if kind == "Paragraph" then return labelWidth + GEO.RowPad * 2 end
        if kind == "Row" then return 180 end
        return labelWidth + spacing + GEO.RowH
    end

    local function configureFlow(rows, layout)
        rows:SetAttribute("RebornFlow", true)
        layout.FillDirection = Enum.FillDirection.Horizontal
        layout.Wraps = true
        layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
        layout.VerticalAlignment = Enum.VerticalAlignment.Top
    end

    local function updateFlowWidth(row, width)
        if not row or not row.Parent then return end
        row:SetAttribute("RebornNaturalWidth", math.max(1, math.ceil(width)))
        local updater = widthUpdaters[row]
        if updater then updater() end
    end

    local function finishElement(kind, element, cfg, row, hosts, popup, setEnabled)
        element = lifecycle.Finish(kind, element, cfg, row, hosts, popup, setEnabled)
        if cfg.Width == nil then
            updateFlowWidth(row, naturalWidth(kind, cfg, element))
        end
        local parent = row.Parent
        if parent and parent:GetAttribute("RebornFlow") then
            state.flowOrder = (state.flowOrder or 0) + 1
            row.LayoutOrder = state.flowOrder
            if cfg.Width == nil then
                local function resize()
                    if state.destroyed or not row.Parent then return end
                    local available = parent.AbsoluteSize.X / math.max(0.01, state.scale or 1)
                    if available <= 0 then return end
                    local natural = row:GetAttribute("RebornNaturalWidth") or 1
                    local width = math.max(1, math.floor(math.min(natural, available)))
                    if row.Size.X.Scale ~= 0 or row.Size.X.Offset ~= width then
                        row.Size = UDim2.new(0, width, row.Size.Y.Scale, row.Size.Y.Offset)
                    end
                end
                widthUpdaters[row] = resize
                lifecycle.Connect(row, parent:GetPropertyChangedSignal("AbsoluteSize"), resize)
                if kind == "Button" and element.Button then
                    lifecycle.Connect(row, element.Button:GetPropertyChangedSignal("Text"), function()
                        updateFlowWidth(row, naturalWidth(kind, cfg, element))
                    end)
                elseif kind == "Paragraph" and element.Label then
                    lifecycle.Connect(row, element.Label:GetPropertyChangedSignal("Text"), function()
                        updateFlowWidth(row, naturalWidth(kind, cfg, element))
                    end)
                end
                resize()
            end
        end
        return element
    end

    local function renderRow(face, state, immediate)
        local color = state.hovered and not state.disabled and theme.RowHover or theme.Overlay
        if immediate then
            killTween(face, "BackgroundColor3")
            face.BackgroundColor3 = color
        else
            tween(face, 0.12, { BackgroundColor3 = color })
        end
        face.BackgroundTransparency = state.disabled and 0.3 or 0
    end

    local function setRowDim(row, face, disabled)
        local rowState = rowStates[row]
        if not rowState then return end
        rowState.disabled = disabled
        renderRow(face, rowState, true)
    end

    local function makeRow(section, h, w)
        local row = New("Frame", {
            Size = w and UDim2.new(w.Scale, w.Offset, 0, h) or UDim2.new(1, 0, 0, h),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 1,
            Parent = section.Rows,
        })
        local face = New("Frame", {
            Position = UDim2.new(0, 0, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = theme.Overlay,
            BorderSizePixel = 0,
            Parent = row,
        })
        corner(face, GEO.RowRadius)
        local rowState = { hovered = false, disabled = false }
        rowStates[row] = rowState
        row.MouseEnter:Connect(function()
            rowState.hovered = true
            renderRow(face, rowState, false)
        end)
        row.MouseLeave:Connect(function()
            rowState.hovered = false
            renderRow(face, rowState, false)
        end)
        row:GetPropertyChangedSignal("Visible"):Connect(function()
            if not row.Visible then
                rowState.hovered = false
                renderRow(face, rowState, true)
            end
        end)
        return row, face
    end

    local function rowLabel(row, text, clear)
        local lbl = New("TextLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, GEO.RowPad, 0.5, 0),
            Size = UDim2.new(1, -(GEO.RowPad + (clear or 60)), 0, 16),
            BackgroundTransparency = 1,
            FontFace = F.Medium,
            TextSize = 13,
            TextColor3 = theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = tostring(text or ""),
            ZIndex = 5,
            Parent = row,
        })
        return lbl
    end

    local function overlayBtn(row)
        return New("TextButton", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 10,
            Parent = row,
        })
    end

    local context = {
        F = F,
        GEO = GEO,
        MOUSE_NAMES = Core.MOUSE_NAMES,
        New = New,
        TweenService = Core.TweenService,
        UserInputService = Core.UserInputService,
        input = inputRouter,
        clamp = Core.clamp,
        closeAllPops = closeAllPops,
        colorToHex = Core.colorToHex,
        connect = lifecycle.Connect,
        corner = corner,
        finishElement = finishElement,
        fmtNum = Core.fmtNum,
        hexToColor = Core.hexToColor,
        icon = Icons.Create,
        killTween = killTween,
        completed = Core.completed,
        configureFlow = configureFlow,
        updateFlowWidth = updateFlowWidth,
        fade = Core.fade,
        list = Core.list,
        makeRow = makeRow,
        measureText = Core.measureText,
        mountPop = popovers.Mount,
        nextOrder = Core.nextOrder,
        normCfg = Core.normCfg,
        overlayBtn = overlayBtn,
        padding = Core.padding,
        registerPop = popovers.Register,
        registerSearch = lifecycle.RegisterSearch,
        rnd = Core.rnd,
        rowLabel = rowLabel,
        setRowDim = setRowDim,
        state = state,
        theme = theme,
        toWidth = Core.toWidth,
        tween = tween,
        unregisterPop = popovers.Unregister,
    }

    context.addToggle = Components.Toggle(context)
    context.addSlider = Components.Slider(context)
    context.addProgressBar = Components.ProgressBar(context)
    context.addDropdown = Components.Dropdown(context)
    context.addKeybind = Components.Keybind(context)
    context.addColorPicker = Components.ColorPicker(context)
    context.addInput = Components.Input(context)
    context.addButton = Components.Button(context)
    context.addParagraph = Components.Paragraph(context)
    context.addImage = Components.Image(context)
    context.addRowContainer = Components.Row(context)

    return context
end
