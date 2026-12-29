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
            TextColor3 = theme:Slot("TextMuted"),
            TextXAlignment = Enum.TextXAlignment.Right,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = "",
            ZIndex = 5,
            Parent = row,
        })

        cfg.Images = cfg.Images or cfg.ValueImages
        cfg.Format = cfg.Format or cfg.FormatValue
        if cfg.EnablePlayerImages ~= nil then cfg.ShowAvatar = cfg.EnablePlayerImages end
        local service
        local function collect()
            local values = {}
            for _, item in ipairs(service:GetChildren()) do
                if not item:IsA(cfg.SpecialType) then continue end
                if cfg.ExcludeLocalPlayer and item == game:GetService("Players").LocalPlayer then continue end
                table.insert(values, item.Name)
                if cfg.SpecialType == "Player" and cfg.ShowAvatar ~= false then
                    cfg.Images = cfg.Images or {}
                    cfg.Images[item.Name] = "rbxthumb://type=AvatarHeadShot&id=" .. item.UserId .. "&w=48&h=48"
                end
            end
            table.sort(values)
            return values
        end
        if cfg.SpecialType == "Player" or cfg.SpecialType == "Team" then
            service = game:GetService(cfg.SpecialType .. "s")
            cfg.Options = collect()
        end
        local function format(option, listItem)
            if type(option) == "table" and option.DropdownDivider then return option.Title end
            local formatter = (listItem and cfg.FormatListValue or cfg.FormatDisplayValue) or cfg.Format
            if formatter then
                local ok, result = pcall(formatter, option)
                if ok then return tostring(result) end
            end
            return tostring(option)
        end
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
            if cfg.Default and type(initial) == "number" and not table.find(options, initial) then initial = options[initial] end
            if initial == nil and not cfg.AllowNull then
                for _, value in ipairs(options) do
                    if type(value) ~= "table" or not value.DropdownDivider then initial = value break end
                end
            end
            if initial == nil then initial = "" end
            dd = { Value = initial }
        end
        local searchHeight = (cfg.Searchable or cfg.Search) and GEO.OptH + GEO.PopupGap or 0
        local maxRows = math.max(1, math.floor(tonumber(cfg.MaxVisibleDropdownItems) or GEO.PopupMaxRows))
        local function listHeight(count)
            return count * GEO.OptH + (count - 1) * GEO.PopupGap
        end
        local popH, overflow = 0, false
        local pop = New("Frame", {
            ClipsDescendants = true,
            Position = UDim2.new(0, 0, 0, GEO.RowH + 4),
            Size = UDim2.new(1, 0, 0, 0),
            Name = "DropdownMenu", BackgroundTransparency = 0,
            BackgroundColor3 = theme:Slot("Overlay"),
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 25,
            Parent = row,
        })
        corner(pop, GEO.PopupRadius)
        local listScroll = New("ScrollingFrame", {
            Position = UDim2.fromOffset(GEO.PopupInset, GEO.PopupInset + searchHeight),
            Size = UDim2.new(1, -GEO.PopupInset * 2, 1, -GEO.PopupInset * 2 - searchHeight),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 0, ScrollingEnabled = false,
            VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
            ScrollBarImageColor3 = theme:Slot("LineStrong"),
            ScrollingDirection = Enum.ScrollingDirection.Y,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.None,
            Parent = pop,
        })
        list(listScroll, GEO.PopupGap)
        local emptyLbl = New("TextLabel", {
            Size = UDim2.new(1, 0, 0, GEO.OptH),
            BackgroundTransparency = 1,
            FontFace = F.Medium,
            TextSize = 14,
            TextColor3 = theme:Slot("TextFaint"),
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = "No options",
            Visible = #options == 0,
            Parent = listScroll,
        })
        ctx.padding(emptyLbl, 0, 8, 0, 8)
        dd._open = false
        local optBtns = {}
        local search
        local function updateScroll()
            local ready = dd._open and overflow and pop.Size.Y.Offset >= popH - 1
            listScroll.ScrollBarThickness = ready and 3 or 0
            listScroll.ScrollingEnabled = ready
        end
        pop:GetPropertyChangedSignal("Size"):Connect(updateScroll)
        local function filter()
            local query = search and search.Text:lower() or ""
            local count = 0
            for _, option in ipairs(optBtns) do
                local match = option._name:lower():find(query, 1, true) ~= nil
                option._btn.Visible = match
                if match then count += 1 end
            end
            emptyLbl.Visible = count == 0
            overflow = count > maxRows
            listScroll.CanvasSize = UDim2.fromOffset(0, overflow and listHeight(count) or 0)
            local nextHeight = searchHeight + GEO.PopupInset * 2 + listHeight(math.clamp(count, 1, maxRows))
            if nextHeight ~= popH and dd._open then
                ctx.killTween(pop, "Size")
                ctx.killTween(row, "Size")
                pop.Size = UDim2.new(1, 0, 0, nextHeight)
                row.Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, GEO.RowH + 4 + nextHeight)
            end
            popH = nextHeight
            updateScroll()
            listScroll.CanvasPosition = Vector2.zero
        end
        if searchHeight > 0 then
            search = New("TextBox", {
                Size = UDim2.new(1, -GEO.PopupInset * 2, 0, GEO.OptH),
                Position = UDim2.fromOffset(GEO.PopupInset, GEO.PopupInset),
                BackgroundColor3 = theme:Slot("Surface"), BorderSizePixel = 0, PlaceholderText = "Search",
                Text = "", TextColor3 = theme:Slot("Text"), TextXAlignment = Enum.TextXAlignment.Left,
                ClearTextOnFocus = false, FontFace = F.Regular, TextSize = 13, Parent = pop,
            })
            corner(search, GEO.ControlRadius)
            ctx.padding(search, 0, 8, 0, 8)
            search:GetPropertyChangedSignal("Text"):Connect(filter)
        end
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
                    if sel[optTexts[i]] then table.insert(names, format(options[i])) end
                end
                return table.concat(names, ", ")
            end
            return dd.Value == "" and "" or format(dd.Value)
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
            if text == "" then text = cfg.Placeholder or "None" end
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
            if o then
                if search then search.Text = "" end
                filter()
            end
            dd._open = o
            updateScroll()
            transition = transition + 1
            local generation = transition
            if ctx.state.motion == false or ctx.state.animations and ctx.state.animations.Dropdown == false then
                ctx.killTween(pop, "Size")
                ctx.killTween(row, "Size")
                ctx.killTween(chev, "Rotation")
                if o then closeAllPops() end
                pop.Visible, pop.Interactable = o, o
                pop.Size = UDim2.new(1, 0, 0, o and popH or 0)
                row.Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, GEO.RowH + (o and popH + 4 or 0))
                chev.Rotation = o and 180 or 0
                return
            end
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

        local drag
        local function blocked(key)
            if type(origOf[key]) == "table" and origOf[key].DropdownDivider then return true end
            local entries = cfg.DisabledValues or {}
            return entries[key] == true or table.find(entries, key) ~= nil
        end
        local function buildOption(i, opt)
            local otext = tostring(opt)
            local ob = New("TextButton", {
                Size = UDim2.new(1, 0, 0, GEO.OptH),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                BackgroundColor3 = theme:Slot("OptionHover"),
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
            local image = cfg.Images and cfg.Images[otext]
            if image then
                local thumbnail = New("ImageLabel", {
                    Size = UDim2.fromOffset(18, 18), Position = UDim2.new(0, 7, 0.5, -9),
                    Image = tonumber(image) and "rbxassetid://" .. image or image, BackgroundTransparency = 1, Parent = ob,
                })
                corner(thumbnail, 9)
            end
            local divider = cfg.Divider and (cfg.Divider == opt or type(cfg.Divider) == "table" and table.find(cfg.Divider, opt))
            if divider then
                New("Frame", { Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, BackgroundColor3 = theme.Line, Parent = ob })
            end
            local ot = New("TextLabel", {
                Position = UDim2.new(0, (swatch or image) and 30 or 10, 0, 0),
                Size = UDim2.new(1, (swatch or image) and -64 or -44, 1, 0),
                BackgroundTransparency = 1,
                FontFace = F.Medium,
                TextSize = 14,
                TextColor3 = theme:Slot("TextMuted"),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = format(opt, true),
                Parent = ob,
            })
            local chk = icon(ob, "check", 16, theme.Text)
            chk.AnchorPoint = Vector2.new(1, 0.5)
            chk.Position = UDim2.new(1, -10, 0.5, 0)
            chk.Visible = false

            local hovered = false
            local function renderOption(selected)
                ot.TextTransparency = blocked(otext) and 0.55 or 0
                chk.Visible = selected
                tween(ob, 0.1, {
                    BackgroundTransparency = hovered and 0 or selected and 0.35 or 1,
                })
                tween(ot, 0.1, { TextColor3 = (selected or hovered) and theme.Text or theme.TextMuted })
            end
            if multi and cfg.DragSelect then
                ob.InputBegan:Connect(function(input)
                    if not dd._open or blocked(otext) or input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
                    if ctx.input.Begin(row, input, function() end, function() drag = nil end) then
                        drag = not sel[otext]
                        sel[otext] = drag or nil
                        syncAll()
                        emitSelection()
                    end
                end)
            end
            ob.MouseEnter:Connect(function()
                if drag ~= nil and not blocked(otext) and isSelected(otext) ~= drag then
                    sel[otext] = drag or nil
                    syncAll()
                    emitSelection()
                end
                hovered = true
                renderOption(isSelected(otext))
            end)
            ob.MouseLeave:Connect(function()
                hovered = false
                renderOption(isSelected(otext))
            end)
            ob.Activated:Connect(function(input)
                if not dd._open or blocked(otext) then return end
                if multi and cfg.DragSelect and input and input.UserInputType == Enum.UserInputType.MouseButton1 then return end
                if multi then
                    sel[otext] = not sel[otext] or nil
                else
                    local original = origOf[otext]
                    if original == nil then original = otext end
                    if cfg.AllowNull and dd.Value == original then original = "" end
                    dd.Value = original
                end
                syncAll()
                if not multi then setOpen(false) end
                emitSelection()
            end)
            table.insert(optBtns, { _btn = ob, _name = ot.Text, _text = otext, _render = renderOption })
        end
        for i, opt in ipairs(options) do
            buildOption(i, opt)
        end
        filter()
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
        function dd:SetOptions(opts, rebuild)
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
            if unchanged and not rebuild then return end
            if #opts == 0 then setOpen(false) end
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
                if not table.find(optTexts, cur) then
                    local first = if cfg.AllowNull then "" else options[1]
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
            filter()
            syncAll()
            local searchText = tostring(cfg.Text or "")
            if #optTexts > 0 then searchText = searchText .. " " .. table.concat(optTexts, " ") end
            registerSearch(row, searchText, section)
        end
        dd.SetValues = dd.SetOptions
        function dd:GetValues() return table.clone(options) end
        function dd:AddValues(values)
            local expanded = table.clone(options)
            for _, value in ipairs(values) do
                if not table.find(expanded, value) then table.insert(expanded, value) end
            end
            self:SetOptions(expanded)
        end
        function dd:GetActiveValues() return multi and table.clone(self.Value) or self.Value end
        function dd:SetDragSelect(value)
            cfg.DragSelect = value
            self:SetOptions(options, true)
        end
        function dd:AddDisabledValues(values)
            local nextValues = table.clone(cfg.DisabledValues or {})
            for _, value in ipairs(values) do table.insert(nextValues, value) end
            self:SetDisabledValues(nextValues)
        end
        function dd:SetValueImages(values)
            cfg.Images = values
            self:SetOptions(options, true)
        end
        function dd:AddValueImages(values)
            local nextImages = table.clone(cfg.Images or {})
            for key, value in pairs(values) do nextImages[key] = value end
            self:SetValueImages(nextImages)
        end
        function dd:RecalculateListSize() filter() end
        function dd:SetDisabledValues(values)
            cfg.DisabledValues = values
            refreshChecks()
        end
        function dd:Open() if not disabled then setOpen(true) end end
        function dd:Close() setOpen(false) end
        function dd:Search(text) if search then search.Text = text end end
        if service then
            local function refresh() dd:SetOptions(collect()) end
            ctx.connect(row, service.ChildAdded, refresh)
            ctx.connect(row, service.ChildRemoved, refresh)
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
