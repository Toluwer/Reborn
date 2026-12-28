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
    for _, name in ipairs({ "SetDPIScale", "SetFont", "SetBackgroundImage", "SetWatermark", "SetWatermarkVisibility",
        "CreateLoading", "Toggle", "MakeDraggable", "SetNotifySide" }) do
        lib[name] = alias(name)
    end
    for _, name in ipairs({ "DraggableMenu", "DraggableButton", "DraggableLabel", "DraggableImageButton", "ContextMenu", "Tooltip" }) do
        lib["Add" .. name] = alias(name)
    end
    function lib:GiveSignal(signal)
        self:OnUnload(function() signal:Disconnect() end)
        return signal
    end
    function lib:OnUnload(fn)
        self._cleanup = self._cleanup or {}
        table.insert(self._cleanup, fn)
    end
    function lib:SafeCallback(fn, ...)
        local ok, result = pcall(fn, ...)
        if not ok then
            if self.NotifyOnError then self:Notify({ Title = "Error", Description = tostring(result), Type = "error" })
            else warn(result) end
        end
        return ok, result
    end
    function lib:DropdownDivider(title) return { DropdownDivider = true, Title = title or "" } end
    function lib:GetIcon(name, size) return icons.GetAsset(name, size) end
    function lib:CreateIcon(parent, name, size, color) return icons.Create(parent, name, size, color) end
    function lib:SetIconModule(provider) icons.SetProvider(provider) end
    function lib:ApplyIcon(image, name, rotation)
        local asset = icons.GetAsset(name, image.AbsoluteSize.X)
        if not asset then return false end
        image.Image = asset.Url
        image.ImageRectOffset = asset.ImageRectOffset or Vector2.zero
        image.ImageRectSize = asset.ImageRectSize or Vector2.zero
        image.Rotation = rotation or 0
        return true
    end
    function lib:AddToRegistry(instance, properties)
        local theme = active().Theme
        local release = {}
        for key, slot in pairs(properties) do table.insert(release, theme:Bind(instance, key, slot)) end
        return function() for _, stop in ipairs(release) do stop() end end
    end
    function lib:IsInsideFrame(frame, point)
        local offset = point - frame.AbsolutePosition
        return offset.X >= 0 and offset.Y >= 0 and offset.X <= frame.AbsoluteSize.X and offset.Y <= frame.AbsoluteSize.Y
    end
    function lib:MouseIsOverFrame(frame) return self:IsInsideFrame(frame, core.UserInputService:GetMouseLocation()) end
    function lib:GetTextBounds(text, size, font) return core.measureText(text, size, font) end
    function lib:GetLighterColor(color, amount) return color:Lerp(Color3.new(1, 1, 1), amount or 0.1) end
    function lib:GetDarkerColor(color, amount) return color:Lerp(Color3.new(), amount or 0.1) end
    function lib:GetKeyString(key) return core.keyDisplayName(key.Name) end
    function lib:AddOutline(frame, color, width)
        return core.New("UIStroke", { Color = color or active().Theme.Line, Thickness = width or 1, Parent = frame })
    end
end
