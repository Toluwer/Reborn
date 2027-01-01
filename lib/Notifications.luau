return function(reborn, core, themeModule, icons)
    local defaultTheme = themeModule.Default
    local fonts = themeModule.Fonts
    local geometry = themeModule.Geometry
    local icon = icons.Create
    local createInstance = core.New
    local corner = core.corner
    local padding = core.padding
    local tween = core.tween
    local killTween = core.killTween
    local completed = core.completed
    local measureText = core.measureText
    local resolveParent = core.resolveParent
    local randomName = core.randomName
    local protectGui = core.protectGui

    local toastTypes = {
        info = { color = defaultTheme.Accent, name = "info" },
        success = { color = defaultTheme.Success, name = "circle-check" },
        error = { color = defaultTheme.Error, name = "circle-x" },
    }

    local function buildToastLayer(gui, theme, getScale)
        local layer = createInstance("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -18, 0, 18),
            Size = UDim2.new(0, geometry.ToastW, 1, -36),
            BackgroundTransparency = 1,
            ClipsDescendants = false,
            ZIndex = 50,
            Parent = gui,
        })
        local state = { items = {} }
        local relayout
        local function setSide(side)
            local left = side == "Left" or side == "TopLeft" or side == "BottomLeft"
            local bottom = side == "BottomLeft" or side == "BottomRight"
            if state.left == left and state.bottom == bottom then
                return
            end
            state.left, state.bottom = left, bottom
            local x, y = left and 0 or 1, bottom and 1 or 0
            layer.AnchorPoint = Vector2.new(x, y)
            layer.Position = UDim2.new(x, left and 18 or -18, y, bottom and -18 or 18)
            state.offset = (left and -1 or 1) * (geometry.ToastW + 18)
            if relayout then
                relayout(false)
            end
        end
        setSide(reborn.NotifySide)

        relayout = function(animate)
            local side = state.left and 0 or 1
            local y, edge = 0, state.bottom and 1 or 0
            for _, item in ipairs(state.items) do
                item.toast.AnchorPoint = Vector2.new(side, edge)
                local h = item.toast.Size.Y.Offset
                if animate then
                    tween(item.toast, 0.18, { Position = UDim2.new(side, 0, edge, y) })
                else
                    killTween(item.toast, "Position")
                    item.toast.Position = UDim2.new(side, 0, edge, y)
                end
                y += (state.bottom and -1 or 1) * (h + 8)
            end
        end

        local function cancelExpiry(item)
            if not item.expiry then
                return
            end
            local expiry = item.expiry
            item.expiry = nil
            task.cancel(expiry)
        end

        local function dismiss(item)
            if item.closed then
                return
            end
            item.closed, item.Destroyed = true, true
            cancelExpiry(item)
            local index = table.find(state.items, item)
            if index then
                table.remove(state.items, index)
            end
            if not item.toast.Parent or not layer.Parent then
                return
            end
            local exit = tween(item.toast, 0.22, {
                Position = UDim2.new(
                    item.toast.AnchorPoint.X,
                    state.offset,
                    item.toast.AnchorPoint.Y,
                    item.toast.Position.Y.Offset
                ),
            })
            completed(exit, function()
                if item.toast.Parent then
                    item.toast:Destroy()
                end
            end)
            relayout(true)
        end

        local function notify(cfg)
            if not layer.Parent then
                return
            end
            cfg = cfg or {}
            local iconSize = cfg.BigIcon and 22 or 16
            local inset = iconSize + 10
            local kind = toastTypes[cfg.Type] or toastTypes.info
            local toast = createInstance("Frame", {
                Position = UDim2.new(0, state.offset, 0, 0),
                Size = UDim2.fromOffset(84, iconSize + 22),
                BackgroundColor3 = theme.Overlay,
                BackgroundTransparency = 0,
                BorderSizePixel = 0,
                Parent = layer,
            })
            corner(toast, 8)
            padding(toast, 11, 12, 11, 12)

            local ic = icon(toast, cfg.Icon or kind.name, iconSize, cfg.IconColor or kind.color)
                or icon(toast, kind.name, 16, kind.color)
            if ic then
                ic.Position = UDim2.fromOffset(0, 1)
            end
            local copy = createInstance("Frame", {
                Position = UDim2.fromOffset(inset, 0),
                Size = UDim2.new(1, -inset, 0, 0),
                BackgroundTransparency = 1,
                AutomaticSize = Enum.AutomaticSize.Y,
                Parent = toast,
            })
            local lines = core.list(copy, 3)
            local title = createInstance("TextLabel", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                FontFace = fonts.Semibold,
                TextSize = 13,
                TextColor3 = cfg.TitleColor or theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = tostring(cfg.Title or "Notification"),
                TextWrapped = true,
                LayoutOrder = 1,
                Parent = copy,
            })
            local desc = createInstance("TextLabel", {
                LayoutOrder = 2,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                FontFace = fonts.Regular,
                TextSize = 12,
                TextColor3 = cfg.DescriptionColor or theme.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextWrapped = true,
                Text = tostring(cfg.Description or ""),
                Parent = copy,
            })
            desc.Visible = desc.Text ~= ""

            local hit = createInstance("TextButton", {
                Position = UDim2.new(0, -12, 0, -11),
                Size = UDim2.new(1, 24, 1, 22),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 10,
                Parent = toast,
            })
            local item = { toast = toast, closed = false, Destroyed = false }
            local generation, preferred = 0, 84
            local function fit()
                if item.closed or not toast.Parent then
                    return
                end
                local scale = math.max(0.01, getScale and getScale() or 1)
                local available = math.max(72, gui.AbsoluteSize.X / scale - 36)
                local height = math.max(iconSize, math.ceil(lines.AbsoluteContentSize.Y / scale))
                local size = UDim2.fromOffset(math.min(preferred, geometry.ToastW, available), height + 22)
                if toast.Size == size then
                    return
                end
                toast.Size = size
                relayout(true)
            end
            lines:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)
            local resized = layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
            toast.Destroying:Once(function()
                resized:Disconnect()
            end)
            function item:Destroy()
                dismiss(self)
            end
            function item:Resize()
                if self.closed then
                    return
                end
                generation += 1
                local version = generation
                local width = measureText(title.Text, title.TextSize, title.FontFace)
                if desc.Visible then
                    width = math.max(width, measureText(desc.Text, desc.TextSize, desc.FontFace))
                end
                if self.closed or version ~= generation then
                    return
                end
                preferred = math.ceil(width) + inset + 28
                fit()
            end
            function item:ChangeTitle(value)
                if self.closed then
                    return
                end
                title.Text = tostring(value)
                self:Resize()
            end
            function item:ChangeDescription(value)
                if self.closed then
                    return
                end
                desc.Text = tostring(value or "")
                desc.Visible = desc.Text ~= ""
                self:Resize()
            end
            local bar
            function item:ChangeStep(step, total)
                if self.closed then
                    return
                end
                if not bar then
                    bar = createInstance("Frame", {
                        Position = UDim2.new(0, 0, 1, 6),
                        BorderSizePixel = 0,
                        BackgroundColor3 = theme.Accent,
                        Parent = toast,
                    })
                end
                local ratio = math.clamp(step / math.max(1, total or cfg.Steps or 1), 0, 1)
                tween(bar, 0.12, { Size = UDim2.new(ratio, 0, 0, 2) })
            end
            if cfg.Steps then
                item:ChangeStep(0)
            end
            if cfg.SoundId then
                local sound = createInstance("Sound", {
                    SoundId = tonumber(cfg.SoundId) and "rbxassetid://" .. cfg.SoundId or cfg.SoundId,
                    Volume = math.clamp(cfg.Volume or 0.5, 0, 1),
                    Parent = toast,
                })
                sound:Play()
            end
            hit.Activated:Connect(function()
                if cfg.Callback then
                    task.spawn(cfg.Callback, item)
                end
                dismiss(item)
            end)
            item:Resize()
            if not layer.Parent or not toast.Parent then
                return
            end
            table.insert(state.items, item)
            while #state.items > 5 do
                dismiss(state.items[1])
            end
            relayout(false)
            local targetY = toast.Position.Y.Offset
            local side, edge = toast.AnchorPoint.X, toast.AnchorPoint.Y
            toast.Position = UDim2.new(side, state.offset, edge, targetY)
            tween(toast, 0.24, { Position = UDim2.new(side, 0, edge, targetY) }, Enum.EasingStyle.Quint)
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

        return { Layer = layer, Notify = notify, SetSide = setSide, Relayout = relayout }
    end

    local function normNotify(a, b)
        if type(a) == "string" then
            local t = { Title = a }
            if type(b) == "string" then
                t.Description = b
            end
            if type(b) == "number" then
                t.Duration = b
            end
            return t
        end
        return a or {}
    end

    function reborn:Notify(a, b)
        local cfg = normNotify(a, b)
        if not self.NotificationsEnabled then
            return
        end
        if #self._windows > 0 then
            local w = self._windows[#self._windows]
            return w:Notify(cfg)
        end
        if not self._toastGui or not self._toastGui.Parent then
            local tparent, viaHidden = resolveParent(nil)
            self._toastGui = createInstance("ScreenGui", {
                Name = randomName(),
                ResetOnSpawn = false,
                IgnoreGuiInset = true,
                ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
                DisplayOrder = math.random(900001, 999999),
            })
            if not viaHidden then
                protectGui(self._toastGui)
            end
            self._toastGui.Parent = tparent
            self._toastLayer = buildToastLayer(self._toastGui, defaultTheme)
        end
        return self._toastLayer.Notify(cfg)
    end

    return { Build = buildToastLayer, Normalize = normNotify }
end
