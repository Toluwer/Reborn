return function(core, themeModule, icons, components, state, theme, inputRouter, lifecycle, popovers, backgroundHost)
    local fonts = themeModule.Fonts
    local geometry = themeModule.Geometry
    local createInstance = core.New
    local corner = core.corner
    local tween = core.tween
    local killTween = core.killTween
    local closeAllPops = popovers.CloseAll

    local rowStates = setmetatable({}, { __mode = "k" })

    local function renderRow(face, state, immediate)
        local color = state.hovered and not state.still and not state.disabled and theme.RowHover or theme.Overlay
        if immediate then
            killTween(face, "BackgroundColor3")
            face.BackgroundColor3 = color
        else
            tween(face, 0.12, { BackgroundColor3 = color })
        end
        face.BackgroundTransparency = state.inline and 1 or state.disabled and 0.3 or 0
    end

    local function setRowDim(row, face, disabled)
        local rowState = rowStates[row]
        if not rowState then
            return
        end
        rowState.disabled = disabled
        renderRow(face, rowState, true)
    end

    local function makeRow(section, h, w)
        local row = createInstance("Frame", {
            Size = w and UDim2.new(w.Scale, w.Offset, 0, h) or UDim2.new(1, 0, 0, h),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 1,
            Parent = section.Rows,
        })
        local face = createInstance("Frame", {
            Position = UDim2.new(0, 0, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = theme:Slot("Overlay"),
            BorderSizePixel = 0,
            Parent = row,
        })
        corner(face, geometry.RowRadius)
        local rowState = { hovered = false, disabled = false, inline = section.Inline, face = face }
        if section.Inline then
            face.BackgroundTransparency = 1
        end
        rowStates[row] = rowState
        if section.Inline then
            return row, face
        end
        row.MouseEnter:Connect(function()
            if rowState.still then
                return
            end
            rowState.hovered = true
            renderRow(face, rowState, false)
        end)
        row.MouseLeave:Connect(function()
            if rowState.still then
                return
            end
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
        local lbl = createInstance("TextLabel", {
            Name = "RowLabel",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, geometry.RowPad, 0.5, 0),
            Size = UDim2.new(1, -(geometry.RowPad + (clear or 60)), 0, 16),
            BackgroundTransparency = 1,
            FontFace = fonts.Medium,
            TextSize = 14,
            TextColor3 = theme:Slot("Text"),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = tostring(text or ""),
            ZIndex = 5,
            Parent = row,
        })
        return lbl
    end

    local function overlayBtn(row)
        return createInstance("TextButton", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 10,
            Parent = row,
        })
    end

    local function meterRange(minimum, maximum)
        local low, high = core.finiteNumber(minimum), core.finiteNumber(maximum)
        if low and high and high > low and core.finiteNumber(high - low) then
            return low, high
        end
        return nil, nil
    end

    local function initialRange(cfg, isSlider)
        local low = core.finiteNumber(cfg.Min) or 0
        local high = core.finiteNumber(cfg.Max) or 100
        if isSlider and high <= low then
            high = low + 1
        end
        if not meterRange(low, high) then
            return 0, 100
        end
        return low, high
    end

    local function dimMeter(disabled, label, display, rail, fill)
        local textFade = disabled and 0.5 or 0
        local railFade = disabled and 0.6 or 0
        label.TextTransparency = textFade
        display.TextTransparency = textFade
        rail.BackgroundTransparency = railFade
        fill.BackgroundTransparency = railFade
    end

    local function meterHeader(row, text, valueWidth)
        local top = createInstance("Frame", {
            Position = UDim2.fromOffset(geometry.RowPad, geometry.MeterPadTop),
            Size = UDim2.new(1, -geometry.RowPad * 2, 0, geometry.MeterLabelH),
            BackgroundTransparency = 1,
            Parent = row,
        })
        local label = createInstance("TextLabel", {
            Name = "RowLabel",
            Size = UDim2.new(1 - valueWidth, valueWidth > 0 and -geometry.MeterValueGap or 0, 1, 0),
            BackgroundTransparency = 1,
            FontFace = fonts.Medium,
            TextSize = 14,
            TextColor3 = theme:Slot("Text"),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = tostring(text or ""),
            Parent = top,
        })
        local display = createInstance("TextLabel", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 0, 0, 0),
            Size = UDim2.new(valueWidth, 0, 1, 0),
            BackgroundTransparency = 1,
            FontFace = fonts.Medium,
            TextSize = 13,
            TextColor3 = theme:Slot("TextMuted"),
            TextXAlignment = Enum.TextXAlignment.Right,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = "",
            Visible = valueWidth > 0,
            Parent = top,
        })
        return label, display
    end

    local function dividerLines(parent, label, left, right)
        local function line(name, anchor)
            return createInstance("Frame", {
                Name = name,
                AnchorPoint = Vector2.new(anchor, 0.5),
                BackgroundColor3 = theme:Slot("LineStrong"),
                BorderSizePixel = 0,
                Visible = false,
                Parent = parent,
            })
        end
        local first = line("Rule", 1)
        local last = label and line("EndRule", 0)
        local active = true
        local function layout()
            local scale = math.max(state.scale or 1, 0.01)
            local width = parent.AbsoluteSize.X / scale - left - right
            local mid = (left - right) / 2
            local named = label and label.Text ~= ""
            local gap = named and math.ceil(label.TextBounds.X / scale / 2) + 10 or 0
            local limit = math.max(8, math.floor(42 - gap / 3))
            local length = math.clamp(math.floor(width / 2 - gap), 0, limit)
            first.Visible = active and length >= 8 and (not named or label.TextFits)
            first.Size = UDim2.fromOffset(named and length or 2 * length, 1)
            first.Position = UDim2.new(0.5, mid + (named and -gap or length), 0.5, 0)
            if last then
                last.Visible = first.Visible and named
                last.Size = UDim2.fromOffset(length, 1)
                last.Position = UDim2.new(0.5, mid + gap, 0.5, 0)
            end
        end
        parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
        if label then
            label:GetPropertyChangedSignal("Text"):Connect(layout)
            label:GetPropertyChangedSignal("TextBounds"):Connect(layout)
            label:GetPropertyChangedSignal("TextFits"):Connect(layout)
        end
        layout()
        return first, last, function(visible)
            active = visible
            layout()
        end
    end

    local context = {
        dividerLines = dividerLines,
        meterHeader = meterHeader,
        meterRange = meterRange,
        initialRange = initialRange,
        dimMeter = dimMeter,
        F = fonts,
        GEO = geometry,
        backgroundHost = backgroundHost,
        Media = components.Media,
        decodeGIF = components.GifDecoder.Decode,
        decodeImage = components.ImageDecoder.Decode,
        MOUSE_NAMES = core.MOUSE_NAMES,
        New = createInstance,
        TweenService = core.TweenService,
        UserInputService = core.UserInputService,
        input = inputRouter,
        clamp = core.clamp,
        closeAllPops = closeAllPops,
        colorToHex = core.colorToHex,
        connect = lifecycle.Connect,
        corner = corner,
        finiteNumber = core.finiteNumber,
        finishElement = lifecycle.Finish,
        fmtNum = core.fmtNum,
        hexToColor = core.hexToColor,
        icon = icons.Create,
        killTween = killTween,
        completed = core.completed,
        fade = core.fade,
        list = core.list,
        makeRow = makeRow,
        disableRowHover = function(row)
            local style = rowStates[row]
            if not style then
                return
            end
            style.still = true
            renderRow(style.face, style, true)
        end,
        measureText = core.measureText,
        mountPop = popovers.Mount,
        nextOrder = core.nextOrder,
        normCfg = core.normCfg,
        overlayBtn = overlayBtn,
        padding = core.padding,
        registerPop = popovers.Register,
        registerSearch = lifecycle.RegisterSearch,
        rnd = core.rnd,
        rowLabel = rowLabel,
        setRowDim = setRowDim,
        state = state,
        theme = theme,
        themeModule = themeModule,
        foreground = themeModule.Foreground,
        toWidth = core.toWidth,
        tween = tween,
        unregisterPop = popovers.Unregister,
    }

    context.addToggle = components.Toggle(context)
    context.addSlider = components.Slider(context)
    context.addProgressBar = components.ProgressBar(context)
    context.addDropdown = components.Dropdown(context, components.DropdownModel, components.DropdownRows)
    context.addKeybind = components.Keybind(context)
    context.addColorPicker = components.ColorPicker(context)
    context.addInput = components.Input(context)
    context.addButton = components.Button(context)
    context.addParagraph = components.Paragraph(context)
    context.addImage = components.Image(context)
    context.addRowContainer = components.Row(context)
    local backgrounds
    local function ensureBackground()
        if not backgrounds then
            backgrounds = components.Background(context)
            context.background = backgrounds.Controller
        end
        return backgrounds
    end
    context.background = {
        Configure = function(_, options)
            ensureBackground().Controller:Configure(options)
        end,
    }
    context.addBackground = function(section, config)
        return ensureBackground().Add(section, config)
    end

    context.addThemePicker =
        components.ThemePicker(context, themeModule, components.BackgroundSampler, components.ThemeLens)
    components.Controls(context, components)
    components.NavigationTools(context, components)
    return context
end
