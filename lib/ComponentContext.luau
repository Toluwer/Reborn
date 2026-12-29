return function(Core, Theme, Icons, Components, state, theme, inputRouter, lifecycle, popovers, backgroundHost)
    local F = Theme.Fonts
    local GEO = Theme.Geometry
    local New = Core.New
    local corner = Core.corner
    local tween = Core.tween
    local killTween = Core.killTween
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
            BackgroundColor3 = theme:Slot("Overlay"),
            BorderSizePixel = 0,
            Parent = row,
        })
        corner(face, GEO.RowRadius)
        local rowState = { hovered = false, disabled = false, inline = section.Inline, face = face }
        if section.Inline then face.BackgroundTransparency = 1 end
        rowStates[row] = rowState
        if section.Inline then return row, face end
        row.MouseEnter:Connect(function()
            if rowState.still then return end
            rowState.hovered = true
            renderRow(face, rowState, false)
        end)
        row.MouseLeave:Connect(function()
            if rowState.still then return end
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
            Name = "RowLabel",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, GEO.RowPad, 0.5, 0),
            Size = UDim2.new(1, -(GEO.RowPad + (clear or 60)), 0, 16),
            BackgroundTransparency = 1,
            FontFace = F.Medium,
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
        return New("TextButton", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 10,
            Parent = row,
        })
    end

    local function meterRange(minimum, maximum)
        local low, high = Core.finiteNumber(minimum), Core.finiteNumber(maximum)
        if low and high and high > low and Core.finiteNumber(high - low) then
            return low, high
        end
        return nil, nil
    end

    local function initialRange(cfg, isSlider)
        local low = Core.finiteNumber(cfg.Min) or 0
        local high = Core.finiteNumber(cfg.Max) or 100
        if isSlider and high <= low then high = low + 1 end
        if not meterRange(low, high) then return 0, 100 end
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
        local top = New("Frame", {
            Position = UDim2.fromOffset(GEO.RowPad, GEO.MeterPadTop),
            Size = UDim2.new(1, -GEO.RowPad * 2, 0, GEO.MeterLabelH),
            BackgroundTransparency = 1,
            Parent = row,
        })
        local label = New("TextLabel", {
            Name = "RowLabel",
            Size = UDim2.new(1 - valueWidth, valueWidth > 0 and -GEO.MeterValueGap or 0, 1, 0),
            BackgroundTransparency = 1,
            FontFace = F.Medium,
            TextSize = 14,
            TextColor3 = theme:Slot("Text"),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = tostring(text or ""),
            Parent = top,
        })
        local display = New("TextLabel", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 0, 0, 0),
            Size = UDim2.new(valueWidth, 0, 1, 0),
            BackgroundTransparency = 1,
            FontFace = F.Medium,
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
            return New("Frame", {
                Name = name, AnchorPoint = Vector2.new(anchor, 0.5),
                BackgroundColor3 = theme:Slot("LineStrong"), BorderSizePixel = 0,
                Visible = false, Parent = parent,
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
        F = F,
        GEO = GEO,
        backgroundHost = backgroundHost,
        Media = Components.Media,
        decodeGIF = Components.GifDecoder.Decode,
        decodeImage = Components.ImageDecoder.Decode,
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
        finiteNumber = Core.finiteNumber,
        finishElement = lifecycle.Finish,
        fmtNum = Core.fmtNum,
        hexToColor = Core.hexToColor,
        icon = Icons.Create,
        killTween = killTween,
        completed = Core.completed,
        fade = Core.fade,
        list = Core.list,
        makeRow = makeRow,
        disableRowHover = function(row)
            local style = rowStates[row]
            if not style then return end
            style.still = true
            renderRow(style.face, style, true)
        end,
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
        themeModule = Theme,
        foreground = Theme.Foreground,
        toWidth = Core.toWidth,
        tween = tween,
        unregisterPop = popovers.Unregister,
    }

    context.addToggle = Components.Toggle(context)
    context.addSlider = Components.Slider(context)
    context.addProgressBar = Components.ProgressBar(context)
    context.addDropdown = Components.Dropdown(context, Components.DropdownModel, Components.DropdownRows)
    context.addKeybind = Components.Keybind(context)
    context.addColorPicker = Components.ColorPicker(context)
    context.addInput = Components.Input(context)
    context.addButton = Components.Button(context)
    context.addParagraph = Components.Paragraph(context)
    context.addImage = Components.Image(context)
    context.addRowContainer = Components.Row(context)
    local backgrounds
    local function ensureBackground()
        if not backgrounds then
            backgrounds = Components.Background(context)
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

    context.addThemePicker = Components.ThemePicker(context, Theme, Components.BackgroundSampler, Components.ThemeLens)
    Components.Controls(context, Components)
    Components.NavigationTools(context, Components)
    return context
end
