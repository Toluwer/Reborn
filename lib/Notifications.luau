return function(Reborn, Core, Theme, Icons)
    local DEFAULT_THEME = Theme.Default
    local F = Theme.Fonts
    local GEO = Theme.Geometry
    local icon = Icons.Create
    local New = Core.New
    local corner = Core.corner
    local padding = Core.padding
    local tween = Core.tween
    local killTween = Core.killTween
    local completed = Core.completed
    local measureText = Core.measureText
    local resolveParent = Core.resolveParent
    local randomName = Core.randomName
    local protectGui = Core.protectGui

    local TOAST_TYPES = {
        info    = { color = DEFAULT_THEME.Accent,  name = "info" },
        success = { color = DEFAULT_THEME.Success, name = "circle-check" },
        error   = { color = DEFAULT_THEME.Error,   name = "circle-x" },
    }

    local function buildToastLayer(gui, theme, getScale)
        local layer = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -18, 0, 18),
            Size = UDim2.new(0, GEO.ToastW, 1, -36),
            BackgroundTransparency = 1,
            ClipsDescendants = false,
            ZIndex = 50,
            Parent = gui,
        })
        local state = { items = {} }
        local function setSide(side)
            local left = side == "Left"
            layer.AnchorPoint = Vector2.new(left and 0 or 1, 0)
            layer.Position = UDim2.new(left and 0 or 1, left and 18 or -18, 0, 18)
            state.offset = (left and -1 or 1) * (GEO.ToastW + 18)
        end
        setSide(Reborn.NotifySide)

        local function toastHeight(cfg)
            local desc = tostring(cfg.Description or "")
            if desc == "" then return 38 end
            local lines = 1
            local w = measureText(desc, 12, F.Regular)
            lines = math.max(1, math.ceil(w / math.max(GEO.ToastW - 39, 40)))
            return 22 + math.max(16, 18 + (lines * 15 + 4))
        end

        local function relayout(animate)
            local y = 0
            for _, item in ipairs(state.items) do
                local h = item.toast.AbsoluteSize.Y / (getScale and getScale() or 1)
                if h < 12 then h = item.estH or 46 end
                if animate then
                    tween(item.toast, 0.18, { Position = UDim2.new(0, 0, 0, y) })
                else
                    killTween(item.toast, "Position")
                    item.toast.Position = UDim2.new(0, 0, 0, y)
                end
                y = y + h + 8
            end
        end

        local function cancelExpiry(item)
            if not item.expiry then return end
            local expiry = item.expiry
            item.expiry = nil
            task.cancel(expiry)
        end

        local function dismiss(item)
            if item.closed then return end
            item.closed, item.Destroyed = true, true
            cancelExpiry(item)
            local index = table.find(state.items, item)
            if index then table.remove(state.items, index) end
            if not item.toast.Parent or not layer.Parent then return end
            local exit = tween(item.toast, 0.22, { Position = UDim2.new(0, state.offset, 0, item.toast.Position.Y.Offset) })
            completed(exit, function()
                if item.toast.Parent then item.toast:Destroy() end
            end)
            relayout(true)
        end

        local function notify(cfg)
            if not layer.Parent then return end
            cfg = cfg or {}
            local estimatedHeight = toastHeight(cfg)
            if not layer.Parent then return end
            local kind = TOAST_TYPES[cfg.Type] or TOAST_TYPES.info
            local toast = New("Frame", {
                Position = UDim2.new(0, state.offset, 0, 0),
                Size = UDim2.new(0, GEO.ToastW, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = theme.Overlay,
                BackgroundTransparency = 0.06,
                BorderSizePixel = 0,
                Parent = layer,
            })
            corner(toast, 8)
            padding(toast, 11, 12, 11, 12)

            local ic = icon(toast, cfg.Icon or kind.name, cfg.BigIcon and 22 or 16, cfg.IconColor or kind.color)
                or icon(toast, kind.name, 16, kind.color)
            ic.Position = UDim2.new(0, 0, 0, 0)

            local title = New("TextLabel", {
                Position = UDim2.new(0, 27, 0, 0),
                Size = UDim2.new(1, -27, 0, 16),
                BackgroundTransparency = 1,
                FontFace = F.Semibold,
                TextSize = 13,
                TextColor3 = cfg.TitleColor or theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = tostring(cfg.Title or "Notification"),
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = toast,
            })
            local desc = New("TextLabel", {
                Position = UDim2.new(0, 27, 0, 18),
                Size = UDim2.new(1, -27, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                FontFace = F.Regular,
                TextSize = 12,
                TextColor3 = cfg.DescriptionColor or theme.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextWrapped = true,
                Text = tostring(cfg.Description or ""),
                Parent = toast,
            })
            desc.Visible = desc.Text ~= ""

            local hit = New("TextButton", {
                Position = UDim2.new(0, -12, 0, -11),
                Size = UDim2.new(1, 24, 1, 22),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 10,
                Parent = toast,
            })
            local item = { toast = toast, closed = false, estH = estimatedHeight }
            item.Destroyed = false
            function item:Destroy() dismiss(self) end
            function item:Resize() if not self.closed then task.defer(relayout, true) end end
            function item:ChangeTitle(value)
                if self.closed then return end
                title.Text = tostring(value)
            end
            function item:ChangeDescription(value)
                if self.closed then return end
                desc.Text = tostring(value or "")
                desc.Visible = desc.Text ~= ""
                self:Resize()
            end
            local bar
            function item:ChangeStep(step, total)
                if self.closed then return end
                if not bar then
                    bar = New("Frame", {
                        Position = UDim2.new(0, 0, 1, 6), BorderSizePixel = 0,
                        BackgroundColor3 = theme.Accent, Parent = toast,
                    })
                end
                local ratio = math.clamp(step / math.max(1, total or cfg.Steps or 1), 0, 1)
                tween(bar, 0.12, { Size = UDim2.new(ratio, 0, 0, 2) })
            end
            if cfg.Steps then item:ChangeStep(0) end
            if cfg.SoundId then
                local sound = New("Sound", {
                    SoundId = tonumber(cfg.SoundId) and "rbxassetid://" .. cfg.SoundId or cfg.SoundId,
                    Volume = math.clamp(cfg.Volume or 0.5, 0, 1), Parent = toast,
                })
                sound:Play()
            end
            hit.Activated:Connect(function()
                if cfg.Callback then task.spawn(cfg.Callback, item) end
                dismiss(item)
            end)
            table.insert(state.items, item)
            while #state.items > 5 do
                dismiss(state.items[1])
            end
            relayout(false)
            local targetY = toast.Position.Y.Offset
            toast.Position = UDim2.new(0, state.offset, 0, targetY)
            tween(toast, 0.24, { Position = UDim2.new(0, 0, 0, targetY) }, Enum.EasingStyle.Quint)
            task.defer(function()
                if not item.closed and layer.Parent and item.toast.Parent then relayout(true) end
            end)
            local dur = cfg.Persist and 0 or tonumber(cfg.Duration or cfg.Time) or 3.6
            if dur > 0 and dur < 3600 then
                item.expiry = task.delay(dur, function()
                    item.expiry = nil
                    dismiss(item)
                end)
            end
            return item
        end

        layer.Destroying:Connect(function()
            for _, item in ipairs(state.items) do
                item.closed, item.Destroyed = true, true
                cancelExpiry(item)
            end
            table.clear(state.items)
        end)

        return { Layer = layer, Notify = notify, SetSide = setSide }
    end

    local function normNotify(a, b)
        if type(a) == "string" then
            local t = { Title = a }
            if type(b) == "string" then t.Description = b end
            if type(b) == "number" then t.Duration = b end
            return t
        end
        return a or {}
    end

    function Reborn:Notify(a, b)
        local cfg = normNotify(a, b)
        if not self.NotificationsEnabled then return end
        if #self._windows > 0 then
            local w = self._windows[#self._windows]
            return w:Notify(cfg)
        end
        if not self._toastGui or not self._toastGui.Parent then
            local tparent, viaHidden = resolveParent(nil)
            self._toastGui = New("ScreenGui", {
                Name = randomName(),
                ResetOnSpawn = false,
                IgnoreGuiInset = true,
                ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
                DisplayOrder = math.random(900001, 999999),
            })
            if not viaHidden then protectGui(self._toastGui) end
            self._toastGui.Parent = tparent
            self._toastLayer = buildToastLayer(self._toastGui, DEFAULT_THEME)
        end
        return self._toastLayer.Notify(cfg)
    end

    return { Build = buildToastLayer, Normalize = normNotify }
end
