return function(ctx)
    local toWidth = ctx.toWidth
    local createInstance = ctx.New
    local corner = ctx.corner
    local tween = ctx.tween
    local killTween = ctx.killTween
    local measureText = ctx.measureText
    local theme = ctx.theme
    local geometry = ctx.GEO
    local fonts = ctx.F
    local makeRow = ctx.makeRow
    local setRowDim = ctx.setRowDim
    local rowLabel = ctx.rowLabel
    local registerSearch = ctx.registerSearch
    local finishElement = ctx.finishElement

    local function addInput(section, cfg)
        cfg = cfg or {}
        cfg.Verify = cfg.Verify or cfg.VerifyValue
        local row, face = makeRow(section, geometry.RowH, toWidth(cfg.Width, nil))
        local minWidth = 88
        local gap = geometry.ControlGap
        local lbl = rowLabel(row, cfg.Text, minWidth + geometry.RowPad + gap)

        local field = createInstance("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -geometry.RowPad, 0.5, 0),
            Size = UDim2.new(0, minWidth, 0, geometry.FieldH),
            BackgroundColor3 = theme:Slot("Surface"),
            ClipsDescendants = true,
            BorderSizePixel = 0,
            ZIndex = 5,
            Parent = row,
        })
        corner(field, geometry.ControlRadius)
        local edge = createInstance("UIStroke", { Color = theme.LineStrong, Parent = field })
        local box = createInstance("TextBox", {
            Position = UDim2.fromOffset(9, 0),
            Size = UDim2.new(1, -18, 1, 0),
            BackgroundTransparency = 1,
            TextTruncate = Enum.TextTruncate.AtEnd,
            BorderSizePixel = 0,
            Text = cfg.Value == nil and "" or tostring(cfg.Value),
            PlaceholderText = tostring(cfg.Placeholder or ""),
            PlaceholderColor3 = theme:Slot("TextMuted"),
            FontFace = fonts.Medium,
            TextSize = 14,
            TextColor3 = theme:Slot("Text"),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = false,
            ClearTextOnFocus = cfg.ClearTextOnFocus == true,
            ClipsDescendants = true,
            ZIndex = 2,
            Parent = field,
        })

        local desiredWidth = minWidth
        local targetWidth = minWidth
        local measurementVersion = 0
        local measurementQueued = false
        local destroyed = false

        local function maximumWidth()
            local width = row.AbsoluteSize.X / (ctx.state.scale or 1)
            if width <= 0 then
                return geometry.FieldW
            end
            local available = math.max(0, width - geometry.RowPad * 2 - gap)
            local labelReserve = math.min(64, available * 0.5)
            return math.max(0, math.floor(math.min(geometry.FieldW, available * 0.60, available - labelReserve)))
        end

        local function updateLabel()
            local reserved = field.Size.X.Offset + geometry.RowPad * 2 + gap
            lbl.Size = UDim2.new(1, -reserved, 0, 16)
        end

        local function updateWidth(animate)
            if destroyed or not row.Parent then
                return
            end
            local limit = maximumWidth()
            local width = box:IsFocused() and limit or math.min(limit, math.max(minWidth, desiredWidth))
            if width == targetWidth and field.Size.X.Offset <= limit then
                return
            end
            targetWidth = width
            local size = UDim2.new(0, width, 0, geometry.FieldH)
            if animate and field.Size.X.Offset <= limit then
                tween(field, 0.18, { Size = size }, Enum.EasingStyle.Quart)
            else
                killTween(field, "Size")
                field.Size = size
                updateLabel()
            end
        end

        local function queueMeasurement()
            measurementVersion = measurementVersion + 1
            if measurementQueued or destroyed then
                return
            end
            measurementQueued = true
            task.defer(function()
                measurementQueued = false
                if destroyed or not row.Parent then
                    return
                end
                local version = measurementVersion
                local text = box.Text
                if text == "" then
                    text = box.PlaceholderText
                end
                local width = minWidth
                if text ~= "" then
                    width = math.ceil(measureText(text, box.TextSize, box.FontFace)) + 20
                end
                if destroyed or not row.Parent or version ~= measurementVersion then
                    return
                end
                desiredWidth = math.clamp(width, minWidth, geometry.FieldW)
                updateWidth(true)
            end)
        end

        field:GetPropertyChangedSignal("Size"):Connect(updateLabel)
        row:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            updateWidth(false)
        end)
        row.Destroying:Connect(function()
            destroyed = true
            measurementVersion = measurementVersion + 1
            killTween(field, "Size")
        end)
        updateLabel()
        updateWidth(false)
        queueMeasurement()

        local debounce = tonumber(cfg.Debounce)
        if debounce ~= nil and debounce <= 0 then
            debounce = nil
        end
        local dbGen = 0
        local disabled, hovered, focused = false, false, false
        local function renderField(immediate)
            local color = not disabled and (focused or hovered) and theme.RowHover or theme.Surface
            edge.Color = focused and theme.AccentHover or hovered and theme.TextFaint or theme.LineStrong
            edge.Transparency = disabled and 0.65 or 0
            if immediate then
                killTween(field, "BackgroundColor3")
                field.BackgroundColor3 = color
            else
                tween(field, 0.12, { BackgroundColor3 = color })
            end
        end
        theme:Watch(field, function()
            renderField(true)
        end)
        field.MouseEnter:Connect(function()
            hovered = true
            renderField(false)
        end)
        field.MouseLeave:Connect(function()
            hovered = false
            renderField(false)
        end)
        box.Focused:Connect(function()
            focused = true
            box.TextTruncate = Enum.TextTruncate.None
            updateWidth(false)
            renderField(false)
        end)
        local inp = { Text = "", Value = "", Box = box }
        local committed = ""
        local function sanitize(text, editing)
            local value = tostring(text or "")
            if cfg.MaxLength and utf8.len(value) then
                local stop = utf8.offset(value, math.max(0, math.floor(cfg.MaxLength)) + 1)
                if stop then
                    value = value:sub(1, stop - 1)
                end
            end
            if value == "" and (editing or cfg.AllowEmpty ~= false) then
                return value
            end
            if value == "" then
                return cfg.EmptyReset and tostring(cfg.Value or "") or nil
            end
            if cfg.Numeric and not ctx.finiteNumber(value) then
                if editing and value:match("^%-?%.?$") then
                    return value
                end
                return nil
            end
            if cfg.Verify and not editing then
                local ok, valid = pcall(cfg.Verify, value)
                if not ok or not valid then
                    return nil
                end
            end
            return value
        end
        function inp:Set(text, fire)
            local value = sanitize(text, false)
            if not value then
                return false
            end
            dbGen += 1
            committed, self.Text, self.Value, box.Text = value, value, value, value
            if fire then
                cfg.Callback(value, false)
            end
            return true
        end
        function inp:SetPlaceholder(text)
            box.PlaceholderText = tostring(text)
        end
        if not inp:Set(box.Text) then
            box.Text = ""
        end
        box.FocusLost:Connect(function(enter)
            focused = false
            box.TextTruncate = Enum.TextTruncate.AtEnd
            updateWidth(true)
            renderField(false)
            dbGen = dbGen + 1
            if disabled or (cfg.Finished and not enter) or not inp:Set(box.Text) then
                inp.Text, inp.Value, box.Text = committed, committed, committed
                return
            end
            cfg.Callback(committed, enter == true)
            if cfg.ClearOnBlur or cfg.ClearTextOnBlur then
                inp:Set("")
            end
        end)
        row:GetPropertyChangedSignal("Visible"):Connect(function()
            if row.Visible then
                return
            end
            hovered = false
            box:ReleaseFocus()
            focused = false
            renderField(true)
        end)
        box:GetPropertyChangedSignal("PlaceholderText"):Connect(queueMeasurement)
        registerSearch(row, cfg.Text, section)

        box:GetPropertyChangedSignal("Text"):Connect(function()
            queueMeasurement()
            if inp.Text == box.Text then
                return
            end
            local nextText = sanitize(box.Text, true)
            if not nextText then
                box.Text = inp.Text
                return
            end
            inp.Text, inp.Value, box.Text = nextText, nextText, nextText
            if (cfg.Live or cfg.Finished == false) and sanitize(nextText, false) then
                if debounce then
                    dbGen = dbGen + 1
                    local g = dbGen
                    task.delay(debounce, function()
                        if g == dbGen and row.Parent and cfg.Callback then
                            cfg.Callback(box.Text, false)
                        end
                    end)
                else
                    cfg.Callback(box.Text, false)
                end
            end
        end)
        local function setEnabled(v)
            local d = not v
            disabled = d
            setRowDim(row, face, d)
            lbl.TextTransparency = d and 0.5 or 0
            box.TextEditable = not d
            box.Active = not d
            box.TextTransparency = d and 0.5 or 0
            field.BackgroundTransparency = d and 0.45 or 0
            if d then
                dbGen = dbGen + 1
                box:ReleaseFocus()
                focused = false
            end
            renderField(true)
        end
        return finishElement("Input", inp, cfg, row, { field, box }, nil, setEnabled)
    end

    return addInput
end
