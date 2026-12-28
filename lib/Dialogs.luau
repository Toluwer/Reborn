return function(owner, ctx, root)
    local theme = ctx.theme
    local function modal(width, top)
        local cover = ctx.New("TextButton", {
            Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(), BackgroundTransparency = 0.46,
            BorderSizePixel = 0, Text = "", Modal = true, AutoButtonColor = false,
            ZIndex = top and 95 or 80, Parent = root,
        })
        local panel = ctx.panel({ Parent = cover, Width = width, Position = UDim2.fromScale(0.5, 0.5) })
        panel.Frame.AnchorPoint, panel.Frame.Active = Vector2.new(0.5, 0.5), true
        function panel:Dismiss()
            if self.Destroyed then return end
            self.Destroyed = true
            cover:Destroy()
        end
        panel.Destroy = panel.Dismiss
        return panel, cover
    end

    function owner:Dialog(a, b)
        local cfg = type(a) == "table" and a or b or { Title = tostring(a) }
        if self.ActiveDialog then self.ActiveDialog:Dismiss() end
        ctx.closeAllPops()
        local dialog, cover = modal(cfg.Width or 364, true)
        self.ActiveDialog = dialog
        cover.Destroying:Once(function() if self.ActiveDialog == dialog then self.ActiveDialog = nil end end)
        local title = dialog:Label({ Text = cfg.Title, Size = 17, Icon = cfg.Icon })
        local desc = dialog:Label(cfg.Description or "")
        title.Label.TextColor3 = cfg.TitleColor or theme.Text
        desc.Label.TextColor3 = cfg.DescriptionColor or theme.TextMuted
        desc:SetVisible(desc.Label.Text ~= "")
        function dialog:SetTitle(text) title:Set(text) end
        function dialog:SetDescription(text)
            desc:Set(text or "")
            desc:SetVisible(desc.Label.Text ~= "")
        end
        local buttons, footer = {}, dialog:Row()
        footer.Frame.LayoutOrder = 100000
        local serial = 0
        function dialog:AddFooterButton(id, options)
            if type(id) == "table" then options, id = id, id.Title end
            if buttons[id] then self:RemoveFooterButton(id) end
            serial += 1
            local text = options.Title or tostring(id)
            local button = footer:Button({
                Text = text, Primary = options.Variant == "Primary", Risky = options.Variant == "Destructive",
                Callback = function()
                    if options.Callback and options.Callback(self, id) == false then return end
                    if cfg.AutoDismiss ~= false then self:Dismiss() end
                end,
            })
            buttons[id] = button
            button.Order = options.Order or serial
            self:SetButtonOrder(id, button.Order)
            if options.WaitTime and options.WaitTime > 0 then
                button:SetDisabled(true)
                task.spawn(function()
                    for remaining = math.ceil(options.WaitTime), 1, -1 do
                        if self.Destroyed or button.Destroyed then return end
                        button:Set(text .. " (" .. remaining .. ")")
                        task.wait(1)
                    end
                    if self.Destroyed or button.Destroyed then return end
                    button:Set(text)
                    button:SetDisabled(false)
                end)
            end
            return button
        end
        function dialog:SetButtonDisabled(id, value) if buttons[id] then buttons[id]:SetDisabled(value) end end
        function dialog:SetButtonOrder(id, value)
            if buttons[id] then buttons[id].Order = value end
            for _, button in pairs(buttons) do button._row.LayoutOrder = button.Order end
        end
        function dialog:RemoveFooterButton(id)
            if buttons[id] then buttons[id]:Destroy() buttons[id] = nil end
        end
        for key, options in pairs(cfg.FooterButtons or {}) do dialog:AddFooterButton(key, options) end
        if not cfg.FooterButtons then dialog:AddFooterButton("close", { Title = "Close" }) end
        if cfg.OutsideClickDismiss ~= false then cover.Activated:Connect(function() dialog:Dismiss() end) end
        return dialog
    end
    owner.AddDialog = owner.Dialog

    function owner:CreateLoading(cfg)
        cfg = cfg or {}
        if self.ActiveLoading then self.ActiveLoading:Dismiss() end
        local view, cover = modal(cfg.WindowWidth or cfg.ContentWidth or 380, cfg.AlwaysOnTop)
        self.ActiveLoading = view
        cover.Destroying:Once(function() if self.ActiveLoading == view then self.ActiveLoading = nil end end)
        local title = view:Label({ Text = cfg.Title or owner.Title, Size = 17, Icon = cfg.Icon })
        title.Label.TextColor3 = theme.Text
        local message = view:Label("Loading")
        local desc = view:Label("")
        desc:SetVisible(false)
        local bar = view:ProgressBar({ Text = "Progress", Min = 0, Max = 1 })
        local errors = view:DependencyBox()
        local errorLabel = errors:Label("")
        errorLabel.Label.TextColor3 = theme.Error
        errors:SetVisible(false)
        view.Sidebar = view:DependencyBox()
        view.Sidebar:SetVisible(cfg.ShowSidebar == true)
        view.CurrentStep, view.TotalSteps = 0, 1
        local spinner, rotation
        local seconds = cfg.LoadingIconTweenTime or 1.2
        local color = cfg.LoadingIconColor or theme.AccentText
        function view:SetLoadingIconTweenTime(value)
            seconds = math.max(0.05, value)
            if rotation then rotation:Cancel() end
            if not spinner then return end
            spinner.Rotation = 0
            rotation = ctx.TweenService:Create(spinner, TweenInfo.new(seconds, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), { Rotation = 360 })
            rotation:Play()
        end
        function view:SetLoadingIcon(value)
            if spinner then spinner:Destroy() end
            spinner = value and ctx.icon(title.Label, value, cfg.IconSize or 18, color)
            if not spinner then return end
            spinner.Position = UDim2.new(1, -spinner.Size.X.Offset, 0.5, -spinner.Size.Y.Offset / 2)
            self:SetLoadingIconTweenTime(seconds)
        end
        function view:SetLoadingIconColor(value)
            color = value
            if spinner then spinner.ImageColor3 = value end
        end
        function view:SetMessage(text) message:Set(text) end
        function view:SetDescription(text) desc:Set(text or "") desc:SetVisible(desc.Label.Text ~= "") end
        function view:SetCurrentStep(step)
            self.CurrentStep = math.clamp(step, 0, self.TotalSteps)
            bar:Set(self.CurrentStep)
        end
        function view:SetTotalSteps(total)
            self.TotalSteps = math.max(1, total)
            bar:SetRange(0, self.TotalSteps)
            self:SetCurrentStep(self.CurrentStep)
        end
        function view:SetWindowHeight(value) self.MaxHeight = value self:Resize() end
        view.SetWindowWidth = view.SetWidth
        view.SetContentWidth = view.SetWidth
        function view:ShowSidebarPage(value) self.Sidebar:SetVisible(value ~= false) end
        function view:SetErrorMessage(text) errorLabel:Set(text) end
        local actions
        function view:SetErrorButtons(options)
            if actions then actions:Destroy() end
            actions = errors:Row()
            for _, spec in ipairs(options) do
                actions:Button({ Text = spec.Title, Primary = spec.Variant == "Primary", Callback = spec.Callback })
            end
        end
        function view:ShowErrorPage(text, options)
            self.IsError = true
            errors:SetVisible(true)
            bar:SetVisible(false)
            if spinner then spinner.Visible = false end
            self:SetErrorMessage(text or "Loading failed")
            self:SetErrorButtons(options or { { Title = "Continue", Callback = function() self:Continue() end } })
        end
        function view:Continue()
            self.IsError = false
            if spinner then spinner.Visible = true end
            errors:SetVisible(false)
            bar:SetVisible(true)
        end
        view:SetLoadingIcon(cfg.LoadingIcon or "loader")
        view:SetTotalSteps(cfg.TotalSteps or 1)
        view:SetCurrentStep(cfg.CurrentStep or 0)
        view:SetWindowHeight(cfg.WindowHeight)
        return view
    end
end
