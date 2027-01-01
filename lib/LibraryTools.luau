return function(lib, core, icons)
    local function active()
        return assert(lib._windows[#lib._windows], "Create a window first")
    end
    local function alias(method)
        return function(_, ...)
            local owner = active()
            return owner[method](owner, ...)
        end
    end
    for _, name in ipairs({
        "SetDPIScale",
        "SetFont",
        "SetBackgroundImage",
        "SetWatermark",
        "SetWatermarkVisibility",
        "CreateLoading",
        "Toggle",
        "MakeDraggable",
        "MakeResizable",
        "UpdateDependencyBoxes",
        "UpdateNotificationPositions",
        "SetNotifySide",
        "SetCornerRadius",
        "SetAlwaysOnTop",
        "SetAnimations",
        "SetCompact",
        "SetSidebarWidth",
    }) do
        lib[name] = alias(name)
    end
    for _, name in ipairs({
        "DraggableMenu",
        "DraggableButton",
        "DraggableLabel",
        "DraggableImageButton",
        "ContextMenu",
        "Tooltip",
    }) do
        lib["Add" .. name] = alias(name)
    end
    for _, name in ipairs({
        "ChangeCrossColor",
        "ResetCross",
        "ChangeIcon",
        "ChangeIconColor",
        "ChangeIconSize",
        "ResetIcon",
        "ResetCursor",
    }) do
        local method = name == "ResetCursor" and name
            or name:gsub("^Change", "ChangeCursor"):gsub("^Reset", "ResetCursor")
        lib[method] = function(_, ...)
            local cursor = active().Cursor
            return cursor[name](cursor, ...)
        end
    end
    function lib:AddTooltip(text, disabled, host)
        if typeof(text) == "Instance" then
            return active():Tooltip(text, disabled)
        end
        local item = active():Tooltip(host, text)
        item.DisabledTooltip = disabled
        return item
    end
    function lib:UpdateAddons(parent)
        if parent.UpdateAddons then
            parent:UpdateAddons()
        end
    end
    function lib:MakeBoxPopOut(box, options)
        options = options or {}
        box = box.Group or box
        if options.Enabled == false and box.PoppedOut then
            box:SetPoppedOut(false)
        end
        box.PopOutEnabled = options.Enabled ~= false
        box.BeforePopOut, box.AfterPopOut = options.Before, options.After
        if options.PopOutWidth then
            box:SetPopOutWidth(options.PopOutWidth)
        end
        if options.MaxPopOutHeight then
            box:SetMaxPopOutHeight(options.MaxPopOutHeight)
        end
        return box
    end
    function lib:UpdateSearch(text)
        local window = active()
        window:Search(text or window.SearchText or "")
    end
    function lib:Validate(values, defaults)
        local target = type(values) == "table" and values or {}
        for key, value in pairs(defaults) do
            if type(key) ~= "string" then
                continue
            end
            if type(value) == "table" then
                target[key] = self:Validate(target[key], value)
            elseif target[key] == nil then
                target[key] = value
            end
        end
        return target
    end
    function lib:GiveSignal(signal)
        self:OnUnload(function()
            signal:Disconnect()
        end)
        return signal
    end
    function lib:OnUnload(fn)
        self._cleanup = self._cleanup or {}
        table.insert(self._cleanup, fn)
    end
    function lib:SafeCallback(fn, ...)
        local ok, result = pcall(fn, ...)
        if not ok then
            if self.NotifyOnError then
                self:Notify({ Title = "Error", Description = tostring(result), Type = "error" })
            else
                warn(result)
            end
        end
        return ok, result
    end
    function lib:DropdownDivider(title)
        return { DropdownDivider = true, Title = title or "" }
    end
    function lib:GetIcon(name, size)
        return icons.GetAsset(name, size)
    end
    function lib:CreateIcon(parent, name, size, color)
        return icons.Create(parent, name, size, color)
    end
    function lib:SetIconModule(provider)
        icons.SetProvider(provider)
    end
    function lib:ApplyIcon(image, name, rotation)
        local asset = icons.GetAsset(name, image.AbsoluteSize.X)
        if not asset then
            return false
        end
        image.Image = asset.Url
        image.ImageRectOffset = asset.ImageRectOffset or Vector2.zero
        image.ImageRectSize = asset.ImageRectSize or Vector2.zero
        image.Rotation = rotation or 0
        return true
    end
    lib.ApplyLucideIcon = lib.ApplyIcon
    lib.GetCustomIcon = lib.GetIcon
    local registry = setmetatable({}, { __mode = "k" })
    function lib:RemoveFromRegistry(instance)
        local record = registry[instance]
        if not record then
            return
        end
        registry[instance] = nil
        for _, stop in ipairs(record.release) do
            stop()
        end
    end
    function lib:UpdateColorsUsingRegistry()
        for instance, record in pairs(registry) do
            for property, slot in pairs(record.slots) do
                instance[property] = record.theme[slot]
            end
        end
    end
    function lib:AddToRegistry(instance, properties)
        self:RemoveFromRegistry(instance)
        local theme = active().Theme
        local release = {}
        for key, slot in pairs(properties) do
            table.insert(release, theme:Bind(instance, key, slot))
        end
        local record = { slots = properties, release = release, theme = theme }
        registry[instance] = record
        local function remove()
            if registry[instance] == record then
                self:RemoveFromRegistry(instance)
            end
        end
        local hook = instance.Destroying:Once(remove)
        table.insert(release, function()
            hook:Disconnect()
        end)
        return remove
    end
    function lib:IsInsideFrame(frame, point)
        local offset = point - frame.AbsolutePosition
        return offset.X >= 0 and offset.Y >= 0 and offset.X <= frame.AbsoluteSize.X and offset.Y <= frame.AbsoluteSize.Y
    end
    function lib:MouseIsOverFrame(frame)
        return self:IsInsideFrame(frame, core.UserInputService:GetMouseLocation())
    end
    function lib:GetTextBounds(text, size, font)
        return core.measureText(text, size, font)
    end
    function lib:GetBetterColor(color, amount)
        local step = (amount or 5) * (self.IsLightTheme and -4 or 2) / 255
        local function shift(c)
            return math.clamp(c + step, 0, 1)
        end
        return Color3.new(shift(color.R), shift(color.G), shift(color.B))
    end
    function lib:GetLighterColor(color, amount)
        return color:Lerp(Color3.new(1, 1, 1), amount or 0.1)
    end
    function lib:GetDarkerColor(color, amount)
        return color:Lerp(Color3.new(), amount or 0.1)
    end
    function lib:GetKeyString(key)
        return core.keyDisplayName(key.Name)
    end
    function lib:MakeLine(frame, info)
        info = info or {}
        return core.New("Frame", {
            BackgroundColor3 = active().Theme:Slot("LineStrong"),
            BorderSizePixel = 0,
            AnchorPoint = info.AnchorPoint or Vector2.zero,
            Position = info.Position or UDim2.new(),
            LayoutOrder = info.LayoutOrder or 0,
            Size = info.Size or UDim2.new(1, 0, 0, 1),
            ZIndex = info.ZIndex or frame.ZIndex,
            Parent = frame,
        })
    end
    function lib:AddBlank(frame, size)
        return core.New("Frame", { BackgroundTransparency = 1, Size = size or UDim2.new(), Parent = frame })
    end
    function lib:MakeCover(holder, place)
        local horizontal = place == "Left" or place == "Right"
        local anchor = Vector2.new(place == "Right" and 1 or 0, place == "Bottom" and 1 or 0)
        return core.New("Frame", {
            AnchorPoint = anchor,
            Position = UDim2.fromScale(anchor.X, anchor.Y),
            Size = UDim2.fromScale(horizontal and 0.5 or 1, horizontal and 1 or 0.5),
            BackgroundColor3 = holder.BackgroundColor3,
            BorderSizePixel = 0,
            Parent = holder,
        })
    end
    function lib:AddOutline(frame, color, width)
        return core.New("UIStroke", { Color = color or active().Theme.Line, Thickness = width or 1, Parent = frame })
    end
end
