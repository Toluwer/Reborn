return function(ctx, createModel, createRows)
    local createInstance, corner, tween = ctx.New, ctx.corner, ctx.tween
    local geometry, fonts, theme = ctx.GEO, ctx.F, ctx.theme

    local function addDropdown(section, cfg)
        cfg = cfg or {}
        local row, face = ctx.makeRow(section, geometry.RowH, ctx.toWidth(cfg.Width, nil))
        face.Size = UDim2.new(1, 0, 0, geometry.RowH)
        local iconSize = 16
        local iconGap = 6
        local lbl = ctx.rowLabel(row, cfg.Text, geometry.RowPad + iconSize + iconGap + geometry.ControlGap)

        local chev = ctx.icon(row, "chevron-down", iconSize, theme.TextFaint)
        chev.AnchorPoint = Vector2.new(1, 0.5)
        chev.Position = UDim2.new(1, -geometry.RowPad, 0, geometry.RowH / 2)

        local val = createInstance("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -geometry.RowPad - iconSize - iconGap, 0, geometry.RowH / 2),
            Size = UDim2.new(0, 60, 0, 16),
            BackgroundTransparency = 1,
            FontFace = fonts.Medium,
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
        if cfg.EnablePlayerImages ~= nil then
            cfg.ShowAvatar = cfg.EnablePlayerImages
        end
        local service
        local function collect()
            local values = {}
            for _, item in ipairs(service:GetChildren()) do
                if not item:IsA(cfg.SpecialType) then
                    continue
                end
                if cfg.ExcludeLocalPlayer and item == game:GetService("Players").LocalPlayer then
                    continue
                end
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
        local model = createModel(cfg)
        local multi = cfg.Multi == true
        local selected = {}
        local dd = { _open = false, Values = model.values, Multi = multi }
        local function selectMany(values)
            table.clear(selected)
            if type(values) ~= "table" then
                return
            end
            for key, value in pairs(values) do
                if value == true and model.byValue[key] then
                    selected[key] = true
                elseif model.byValue[value] then
                    selected[value] = true
                end
            end
        end
        if multi then
            selectMany(cfg.Value)
        else
            local initial = cfg.Value
            if cfg.Default and type(initial) == "number" and not model.byValue[initial] then
                initial = model.values[initial]
            end
            if initial == nil or type(initial) == "table" and initial.DropdownDivider then
                initial = model:Default()
            end
            dd.Value = initial
        end

        local searchHeight = (cfg.Searchable or cfg.Search) and geometry.OptH + geometry.PopupGap or 0
        local maxRows = math.max(1, math.floor(tonumber(cfg.MaxVisibleDropdownItems) or geometry.PopupMaxRows))
        local function listHeight(count)
            return count * geometry.OptH + (count - 1) * geometry.PopupGap
        end
        local popH, overflow = 0, false
        local pop = createInstance("Frame", {
            ClipsDescendants = true,
            Position = UDim2.new(0, 0, 0, geometry.RowH + 4),
            Size = UDim2.new(1, 0, 0, 0),
            Name = "DropdownMenu",
            BackgroundTransparency = 0,
            BackgroundColor3 = theme:Slot("Overlay"),
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 25,
            Parent = row,
        })
        corner(pop, geometry.PopupRadius)
        local listScroll = createInstance("ScrollingFrame", {
            Position = UDim2.fromOffset(geometry.PopupInset, geometry.PopupInset + searchHeight),
            Size = UDim2.new(1, -geometry.PopupInset * 2, 1, -geometry.PopupInset * 2 - searchHeight),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 0,
            ScrollingEnabled = false,
            VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.None,
            Parent = pop,
        })
        local emptyLbl = createInstance("TextLabel", {
            Size = UDim2.new(1, 0, 0, geometry.OptH),
            BackgroundTransparency = 1,
            FontFace = fonts.Medium,
            TextSize = 14,
            TextColor3 = theme:Slot("TextFaint"),
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = "No options",
            Visible = false,
            Parent = listScroll,
        })
        ctx.padding(emptyLbl, 0, 8, 0, 8)
        local rows, search
        local function updateScroll()
            local ready = dd._open and overflow and pop.Size.Y.Offset >= popH - 1
            listScroll.ScrollBarThickness = ready and 3 or 0
            listScroll.ScrollingEnabled = ready
        end
        pop:GetPropertyChangedSignal("Size"):Connect(updateScroll)
        local function filter()
            local results = model:Filter(search and search.Text or "")
            local count = #results
            emptyLbl.Visible = count == 0
            overflow = count > maxRows
            listScroll.CanvasSize = UDim2.fromOffset(0, overflow and listHeight(count) or 0)
            local nextHeight = searchHeight + geometry.PopupInset * 2 + listHeight(math.clamp(count, 1, maxRows))
            if nextHeight ~= popH and dd._open then
                ctx.killTween(pop, "Size")
                ctx.killTween(row, "Size")
                pop.Size = UDim2.new(1, 0, 0, nextHeight)
                row.Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, geometry.RowH + 4 + nextHeight)
            end
            popH = nextHeight
            updateScroll()
            listScroll.CanvasPosition = Vector2.zero
            rows.Reset(results)
        end
        if searchHeight > 0 then
            search = createInstance("TextBox", {
                Size = UDim2.new(1, -geometry.PopupInset * 2, 0, geometry.OptH),
                Position = UDim2.fromOffset(geometry.PopupInset, geometry.PopupInset),
                BackgroundColor3 = theme:Slot("Surface"),
                BorderSizePixel = 0,
                PlaceholderText = "Search",
                Text = "",
                TextColor3 = theme:Slot("Text"),
                TextXAlignment = Enum.TextXAlignment.Left,
                ClearTextOnFocus = false,
                FontFace = fonts.Regular,
                TextSize = 13,
                Parent = pop,
            })
            corner(search, geometry.ControlRadius)
            ctx.padding(search, 0, 8, 0, 8)
            search:GetPropertyChangedSignal("Text"):Connect(filter)
        end

        local function displayText()
            if not multi then
                return dd.Value == "" and "" or model:Display(dd.Value)
            end
            local values, labels = {}, {}
            for _, item in ipairs(model.items) do
                if selected[item.value] and not item.divider then
                    table.insert(values, item.value)
                    table.insert(labels, model:Display(item.value))
                end
            end
            dd.Value = values
            return table.concat(labels, ", ")
        end

        local displayedText = nil
        local desiredWidth = 0
        local function layoutValue()
            local reserved = geometry.RowPad * 2 + iconSize + iconGap + geometry.ControlGap
            local available = math.max(0, row.AbsoluteSize.X / (ctx.state.scale or 1) - reserved)
            local width = math.min(desiredWidth, math.floor(available * 0.5))
            val.Size = UDim2.fromOffset(width, 16)
            lbl.Size = UDim2.new(1, -reserved - width, 0, 16)
            val.Visible = width > 0
        end
        row:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutValue)
        local function syncAll()
            rows.Paint()
            local text = displayText()
            if text == "" then
                text = cfg.Placeholder or "None"
            end
            if displayedText == text then
                return
            end
            displayedText = text
            val.Text = text
            local width = ctx.clamp(math.ceil(ctx.measureText(text, 14, fonts.Medium)), 24, 160)
            if not row.Parent or displayedText ~= text then
                return
            end
            desiredWidth = width
            layoutValue()
        end

        local function emitSelection()
            if not cfg.Callback then
                return
            end
            cfg.Callback(multi and table.clone(dd.Value) or dd.Value)
        end

        local transition = 0
        local function setOpen(open)
            if dd._open == open or (open and #model.values == 0) then
                return
            end
            if open then
                if search then
                    search.Text = ""
                end
                filter()
            end
            dd._open = open
            updateScroll()
            transition = transition + 1
            local generation = transition
            if ctx.state.motion == false or ctx.state.animations and ctx.state.animations.Dropdown == false then
                ctx.killTween(pop, "Size")
                ctx.killTween(row, "Size")
                ctx.killTween(chev, "Rotation")
                if open then
                    ctx.closeAllPops()
                end
                pop.Visible, pop.Interactable = open, open
                pop.Size = UDim2.new(1, 0, 0, open and popH or 0)
                row.Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, geometry.RowH + (open and popH + 4 or 0))
                chev.Rotation = open and 180 or 0
                return
            end
            if open then
                ctx.closeAllPops()
                listScroll.CanvasPosition = Vector2.new(0, 0)
                pop.Visible = true
                pop.Interactable = true
                pop.Size = UDim2.new(1, 0, 0, 0)
                tween(pop, 0.20, { Size = UDim2.new(1, 0, 0, popH) }, Enum.EasingStyle.Quart)
                tween(
                    row,
                    0.20,
                    { Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, geometry.RowH + 4 + popH) },
                    Enum.EasingStyle.Quart
                )
                tween(chev, 0.20, { Rotation = 180 }, Enum.EasingStyle.Quart)
            else
                pop.Interactable = false
                tween(pop, 0.18, { Size = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Quart)
                tween(
                    row,
                    0.18,
                    { Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, geometry.RowH) },
                    Enum.EasingStyle.Quart
                )
                tween(chev, 0.18, { Rotation = 0 }, Enum.EasingStyle.Quart)
                task.delay(0.18, function()
                    if generation == transition and not dd._open and pop.Parent then
                        pop.Visible = false
                    end
                end)
            end
        end

        local drag
        local function canSelect(item)
            return dd._open and item and not item.disabled
        end
        local function change(item, value)
            if multi then
                selected[item.value] = value or nil
            elseif cfg.AllowNull and dd.Value == item.value then
                dd.Value = ""
            else
                dd.Value = item.value
            end
            syncAll()
            if not multi then
                setOpen(false)
            end
            emitSelection()
        end
        local function usesDrag(input)
            return multi and cfg.DragSelect and input and input.UserInputType == Enum.UserInputType.MouseButton1
        end
        rows = createRows(ctx, listScroll, cfg, maxRows, {
            selected = function(value)
                if multi then
                    return selected[value] == true
                end
                return dd.Value == value
            end,
            press = function(item, input)
                if not usesDrag(input) or not canSelect(item) then
                    return
                end
                if
                    ctx.input.Begin(row, input, function() end, function()
                        drag = nil
                    end)
                then
                    drag = not selected[item.value]
                    change(item, drag)
                end
            end,
            enter = function(item)
                if drag ~= nil and canSelect(item) and (selected[item.value] == true) ~= drag then
                    change(item, drag)
                end
            end,
            activate = function(item, input)
                if canSelect(item) and not usesDrag(input) then
                    change(item, not selected[item.value])
                end
            end,
        })
        syncAll()

        local disabled = false
        local btn = ctx.overlayBtn(row)
        btn.Size = UDim2.new(1, 0, 0, geometry.RowH)
        btn.Activated:Connect(function()
            if disabled then
                return
            end
            setOpen(not dd._open)
        end)
        ctx.registerSearch(row, model.searchText, section)

        function dd:Set(v, fire)
            if multi then
                selectMany(v)
            else
                if v == nil then
                    v = ""
                end
                dd.Value = v
            end
            syncAll()
            if not multi then
                setOpen(false)
            end
            if fire then
                emitSelection()
            end
        end
        function dd:SetOptions(opts, rebuild)
            if type(opts) ~= "table" then
                return
            end
            if not rebuild and #opts == #model.items then
                local same = true
                for i, value in ipairs(opts) do
                    if value ~= model.items[i].value then
                        same = false
                        break
                    end
                end
                if same then
                    return
                end
            end
            if #opts == 0 then
                setOpen(false)
            end
            model:Replace(opts)
            self.Values = model.values
            if multi then
                for value in pairs(selected) do
                    if not model.byValue[value] then
                        selected[value] = nil
                    end
                end
            elseif not model.byValue[self.Value] then
                self.Value = model:Default()
            end
            if self._open then
                filter()
            end
            syncAll()
            ctx.registerSearch(row, model.searchText, section)
        end
        dd.SetValues = dd.SetOptions
        function dd:GetValues()
            return table.clone(model.values)
        end
        function dd:AddValues(values)
            local expanded = table.clone(model.values)
            local seen = {}
            for _, value in ipairs(expanded) do
                seen[value] = true
            end
            for _, value in ipairs(values) do
                if not seen[value] then
                    table.insert(expanded, value)
                    seen[value] = true
                end
            end
            self:SetOptions(expanded)
        end
        function dd:GetActiveValues()
            return multi and table.clone(self.Value) or self.Value
        end
        function dd:SetDragSelect(value)
            cfg.DragSelect = value
        end
        function dd:AddDisabledValues(values)
            local nextValues = table.clone(cfg.DisabledValues or {})
            for _, value in ipairs(values) do
                table.insert(nextValues, value)
            end
            self:SetDisabledValues(nextValues)
        end
        function dd:SetValueImages(values)
            cfg.Images = values
            if self._open then
                filter()
            end
        end
        function dd:AddValueImages(values)
            local nextImages = table.clone(cfg.Images or {})
            for key, value in pairs(values) do
                nextImages[key] = value
            end
            self:SetValueImages(nextImages)
        end
        function dd:RecalculateListSize()
            if self._open then
                filter()
            end
        end
        function dd:RefreshPool()
            rows.Scroll()
            rows.Paint()
        end
        function dd:SetDisabledValues(values)
            cfg.DisabledValues = values
            model:Disable(values)
            if self._open then
                filter()
            end
        end
        function dd:Open()
            if not disabled then
                setOpen(true)
            end
        end
        function dd:Close()
            setOpen(false)
        end
        function dd:Search(text)
            if search then
                search.Text = text
            end
        end
        if service then
            local function refresh()
                dd:SetOptions(collect())
            end
            ctx.connect(row, service.ChildAdded, refresh)
            ctx.connect(row, service.ChildRemoved, refresh)
        end
        local function setEnabled(v)
            disabled = not v
            ctx.setRowDim(row, face, disabled)
            if disabled and dd._open then
                setOpen(false)
            end
            lbl.TextTransparency = disabled and 0.5 or 0
            val.TextTransparency = disabled and 0.5 or 0
            chev.ImageTransparency = disabled and 0.5 or 0
        end
        lbl.Position = UDim2.new(0, geometry.RowPad, 0, geometry.RowH / 2)
        return ctx.finishElement("Dropdown", dd, cfg, row, { btn }, nil, setEnabled)
    end

    return addDropdown
end
