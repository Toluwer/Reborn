return function(ctx)
    local clamp = ctx.clamp
    local toWidth = ctx.toWidth
    local New = ctx.New
    local corner = ctx.corner
    local list = ctx.list
    local tween = ctx.tween
    local measureText = ctx.measureText
    local theme = ctx.theme
    local GEO = ctx.GEO
    local F = ctx.F
    local icon = ctx.icon
    local closeAllPops = ctx.closeAllPops
    local registerPop = ctx.registerPop
    local unregisterPop = ctx.unregisterPop
    local mountPop = ctx.mountPop
    local makeRow = ctx.makeRow
    local setRowDim = ctx.setRowDim
    local rowLabel = ctx.rowLabel
    local overlayBtn = ctx.overlayBtn
    local registerSearch = ctx.registerSearch
    local finishElement = ctx.finishElement

    local function addDropdown(section, cfg)
        cfg = cfg or {}
        local row, face = makeRow(section, GEO.RowH, toWidth(cfg.Width, nil))
        face.Size = UDim2.new(1, 0, 0, GEO.RowH)
        local iconSize = 16
        local iconGap = 6
        local lbl = rowLabel(row, cfg.Text, GEO.RowPad + iconSize + iconGap + GEO.ControlGap)

        local chev = icon(row, "chevron-down", iconSize, theme.TextFaint)
        chev.AnchorPoint = Vector2.new(1, 0.5)
        chev.Position = UDim2.new(1, -GEO.RowPad, 0, GEO.RowH / 2)

        local val = New("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -GEO.RowPad - iconSize - iconGap, 0, GEO.RowH / 2),
            Size = UDim2.new(0, 60, 0, 16),
            BackgroundTransparency = 1,
            FontFace = F.Medium,
            TextSize = 14,
            TextColor3 = theme.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Right,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = "",
            ZIndex = 5,
            Parent = row,
        })

        local options = type(cfg.Options) == "table" and table.clone(cfg.Options) or {}
        local multi = cfg.Multi and true or false
        local origOf = {}
        local optTexts = {}
        for i, opt in ipairs(options) do
            local t = tostring(opt)
            optTexts[i] = t
            if origOf[t] == nil then origOf[t] = opt end
        end
        local sel = {}
        local dd
        if multi then
            for _, value in ipairs(type(cfg.Value) == "table" and cfg.Value or {}) do
                sel[tostring(value)] = true
            end
            dd = { Value = {} }
        else
            local initial = cfg.Value
            if initial == nil then initial = options[1] end
            if initial == nil then initial = "" end
            dd = { Value = initial }
        end
        local function popupHeight()
            local count = math.clamp(#options, 1, GEO.PopupMaxRows)
            return GEO.PopupInset * 2 + count * GEO.OptH + (count - 1) * GEO.PopupGap
        end
        local popH = popupHeight()
        local pop = New("Frame", {
            ClipsDescendants = true,
            Position = UDim2.new(0, 0, 0, GEO.RowH + 4),
            Size = UDim2.new(1, 0, 0, 0),
            BackgroundColor3 = Color3.fromRGB(43, 43, 43),
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 25,
            Parent = row,
        })
        corner(pop, GEO.PopupRadius)
        local listScroll = New("ScrollingFrame", {
            Position = UDim2.fromOffset(GEO.PopupInset, GEO.PopupInset),
            Size = UDim2.new(1, -GEO.PopupInset * 2, 1, -GEO.PopupInset * 2),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
            ScrollBarImageColor3 = theme.LineStrong,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Parent = pop,
        })
        list(listScroll, GEO.PopupGap)
        local emptyLbl = New("TextLabel", {
            Size = UDim2.new(1, 0, 0, GEO.OptH),
            BackgroundTransparency = 1,
            FontFace = F.Medium,
            TextSize = 14,
            TextColor3 = theme.TextFaint,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = "No options",
            Visible = #options == 0,
            Parent = listScroll,
        })
        ctx.padding(emptyLbl, 0, 8, 0, 8)
        dd._open = false
        local optBtns = {}
        local function syncValue()
            local vals = {}
            for i, opt in ipairs(options) do
                if sel[optTexts[i]] then table.insert(vals, origOf[optTexts[i]]) end
            end
            dd.Value = vals
        end
        local function displayText()
            if multi then
                local names = {}
                for i = 1, #optTexts do
                    if sel[optTexts[i]] then table.insert(names, optTexts[i]) end
                end
                return table.concat(names, ", ")
            end
            return tostring(dd.Value)
        end
        local function isSelected(text)
            if multi then return sel[text] == true end
            return text == tostring(dd.Value)
        end

        local function refreshChecks()
            for _, option in ipairs(optBtns) do
                local selected = isSelected(option._text)
                option._render(selected)
            end
        end

        local displayedText = nil
        local desiredWidth = 0
        local function layoutValue()
            local reserved = GEO.RowPad * 2 + iconSize + iconGap + GEO.ControlGap
            local available = math.max(0, row.AbsoluteSize.X / (ctx.state.scale or 1) - reserved)
            local width = math.min(desiredWidth, math.floor(available * 0.5))
            val.Size = UDim2.fromOffset(width, 16)
            lbl.Size = UDim2.new(1, -reserved - width, 0, 16)
            val.Visible = width > 0
        end
        row:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutValue)
        local function syncAll()
            if multi then syncValue() end
            refreshChecks()
            local text = displayText()
            if text == "" then text = "None" end
            if displayedText == text then return end
            displayedText = text
            val.Text = text
            local width = clamp(math.ceil(measureText(text, 14, F.Medium)), 24, 160)
            if not row.Parent or displayedText ~= text then return end
            desiredWidth = width
            layoutValue()
        end

        local function emitSelection()
            if not cfg.Callback then return end
            cfg.Callback(multi and table.clone(dd.Value) or dd.Value)
        end

        local transition = 0
        local function setOpen(o)
            if dd._open == o or (o and #options == 0) then return end
            dd._open = o
            transition = transition + 1
            local generation = transition
            if o then
                closeAllPops()
                listScroll.CanvasPosition = Vector2.new(0, 0)
                pop.Visible = true
                pop.Interactable = true
                pop.Size = UDim2.new(1, 0, 0, 0)
                tween(pop, 0.20, { Size = UDim2.new(1, 0, 0, popH) }, Enum.EasingStyle.Quart)
                tween(row, 0.20, { Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, GEO.RowH + 4 + popH) }, Enum.EasingStyle.Quart)
                tween(chev, 0.20, { Rotation = 180 }, Enum.EasingStyle.Quart)
            else
                pop.Interactable = false
                tween(pop, 0.18, { Size = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Quart)
                tween(row, 0.18, { Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, GEO.RowH) }, Enum.EasingStyle.Quart)
                tween(chev, 0.18, { Rotation = 0 }, Enum.EasingStyle.Quart)
                task.delay(0.18, function()
                    if generation == transition and not dd._open and pop.Parent then
                        pop.Visible = false
                    end
                end)
            end
        end

        local function buildOption(i, opt)
            local otext = tostring(opt)
            local ob = New("TextButton", {
                Size = UDim2.new(1, 0, 0, GEO.OptH),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                BackgroundColor3 = theme.OptionHover,
                Text = "",
                AutoButtonColor = false,
                LayoutOrder = i,
                Parent = listScroll,
            })
            corner(ob, GEO.ControlRadius)
            local swatch = cfg.Swatches and cfg.Swatches[otext]
            if swatch then
                local dot = New("Frame", {
                    Position = UDim2.new(0, 10, 0.5, -6), Size = UDim2.fromOffset(12, 12),
                    BackgroundColor3 = swatch, BorderSizePixel = 0, Parent = ob,
                })
                corner(dot, 6)
                New("UIStroke", { Color = theme.Text, Transparency = 0.82, Parent = dot })
            end
            local ot = New("TextLabel", {
                Position = UDim2.new(0, swatch and 30 or 10, 0, 0),
                Size = UDim2.new(1, swatch and -64 or -44, 1, 0),
                BackgroundTransparency = 1,
                FontFace = F.Medium,
                TextSize = 14,
                TextColor3 = theme.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = otext,
                Parent = ob,
            })
            local chk = icon(ob, "check", 16, theme.AccentText)
            if chk then theme:Watch(chk, function(image) image.ImageColor3 = theme.AccentText end) end
            chk.AnchorPoint = Vector2.new(1, 0.5)
            chk.Position = UDim2.new(1, -10, 0.5, 0)
            chk.Visible = false

            local hovered = false
            local function renderOption(selected)
                chk.Visible = selected
                tween(ob, 0.1, {
                    BackgroundTransparency = hovered and 0 or selected and 0.35 or 1,
                })
                tween(ot, 0.1, { TextColor3 = (selected or hovered) and theme.Text or theme.TextMuted })
            end
            ob.MouseEnter:Connect(function()
                hovered = true
                renderOption(isSelected(otext))
            end)
            ob.MouseLeave:Connect(function()
                hovered = false
                renderOption(isSelected(otext))
            end)
            ob.Activated:Connect(function()
                if not dd._open then return end
                if multi then
                    sel[otext] = not sel[otext] or nil
                else
                    local original = origOf[otext]
                    if original == nil then original = otext end
                    dd.Value = original
                end
                syncAll()
                if not multi then setOpen(false) end
                emitSelection()
            end)
            table.insert(optBtns, { _btn = ob, _text = otext, _render = renderOption })
        end
        for i, opt in ipairs(options) do
            buildOption(i, opt)
        end
        syncAll()

        local disabled = false
        local btn = overlayBtn(row)
        btn.Size = UDim2.new(1, 0, 0, GEO.RowH)
        btn.Activated:Connect(function()
            if disabled then return end
            setOpen(not dd._open)
        end)
        local searchText = tostring(cfg.Text or "")
        if #optTexts > 0 then searchText = searchText .. " " .. table.concat(optTexts, " ") end
        registerSearch(row, searchText, section)

        function dd:Set(v, fire)
            if multi then
                sel = {}
                for _, x in ipairs(type(v) == "table" and v or {}) do sel[tostring(x)] = true end
            else
                if v == nil then v = "" end
                dd.Value = v
            end
            syncAll()
            if not multi then setOpen(false) end
            if fire then emitSelection() end
        end
        function dd:SetOptions(opts)
            if type(opts) ~= "table" then return end
            local unchanged = #opts == #options
            if unchanged then
                for index, option in ipairs(options) do
                    if opts[index] ~= option then
                        unchanged = false
                        break
                    end
                end
            end
            setOpen(false)
            if unchanged then return end
            options = {}
            origOf, optTexts = {}, {}
            for i, opt in ipairs(opts) do
                options[i] = opt
                local t = tostring(opt)
                optTexts[i] = t
                if origOf[t] == nil then origOf[t] = opt end
            end
            if multi then
                local keep = {}
                for _, t in ipairs(optTexts) do
                    if sel[t] then keep[t] = true end
                end
                sel = keep
            else
                local cur = tostring(dd.Value)
                local found = false
                for _, t in ipairs(optTexts) do
                    if t == cur then found = true break end
                end
                if not found then
                    local first = options[1]
                    if first == nil then first = "" end
                    dd.Value = first
                end
            end
            for _, b in ipairs(optBtns) do
                b._btn:Destroy()
            end
            optBtns = {}
            for i, opt in ipairs(options) do
                buildOption(i, opt)
            end
            popH = popupHeight()
            if dd._open then
                pop.Size = UDim2.new(1, 0, 0, popH)
                row.Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, GEO.RowH + 4 + popH)
            end
            emptyLbl.Visible = #options == 0
            syncAll()
            local searchText = tostring(cfg.Text or "")
            if #optTexts > 0 then searchText = searchText .. " " .. table.concat(optTexts, " ") end
            registerSearch(row, searchText, section)
        end
        local function setEnabled(v)
            disabled = not v
            setRowDim(row, face, disabled)
            if disabled and dd._open then setOpen(false) end
            lbl.TextTransparency = disabled and 0.5 or 0
            val.TextTransparency = disabled and 0.5 or 0
            chev.ImageTransparency = disabled and 0.5 or 0
        end
        lbl.Position = UDim2.new(0, GEO.RowPad, 0, GEO.RowH / 2)
        return finishElement("Dropdown", dd, cfg, row, { btn }, nil, setEnabled)
    end

    return addDropdown
end
