return function(ctx)
    local createInstance = ctx.New
    local tween = ctx.tween
    local killTween = ctx.killTween
    local theme = ctx.theme
    local geometry = ctx.GEO
    local fonts = ctx.F

    local function addButton(section, cfg)
        cfg = cfg or {}
        local primary = cfg.Primary and true or false
        local btext = tostring(cfg.Text or "Button")
        local plain = cfg.Inline and cfg.Icon and btext == ""
        local wUD = ctx.toWidth(cfg.Width, UDim.new(1, 0))
        if type(cfg.Width) == "string" and string.find(string.lower(cfg.Width), "auto", 1, true) then
            wUD = UDim.new(0, math.max(46, ctx.rnd(ctx.measureText(btext, 14, fonts.Semibold)) + 28))
        end
        local shell = createInstance("Frame", {
            Size = UDim2.new(wUD.Scale, wUD.Offset, 0, geometry.RowH),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 1,
            Parent = section.Rows,
        })
        local btn = createInstance("TextButton", {
            Position = UDim2.new(0, 0, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = primary and theme.Accent or theme.Overlay,
            BackgroundTransparency = plain and 1 or 0,
            Text = btext,
            FontFace = fonts.Semibold,
            TextSize = 14,
            TextColor3 = primary and theme.OnAccent or theme.TextMuted,
            TextTruncate = Enum.TextTruncate.AtEnd,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = shell,
        })
        ctx.corner(btn, geometry.RowRadius)
        if not plain then
            ctx.padding(btn, 0, 14, 0, 14)
        end
        local disabled, hovered, pressed, selected = false, false, false, false
        local function render(immediate)
            if plain then
                return
            end
            local base = primary and theme.Accent or theme.Overlay
            local hover = primary and theme.AccentHover or theme.RowHover
            local active = not disabled and hovered
            local background = active and hover or base
            if pressed and not disabled then
                background = hover:Lerp(theme.Surface, 0.28)
            end
            local foreground = primary and ctx.foreground(background)
                or ((active or pressed) and not disabled and theme.Text or theme.TextMuted)
            if selected then
                foreground = theme.AccentText
            end
            if cfg.Risky then
                foreground = theme.Error
            end
            local properties = {
                BackgroundColor3 = background,
                TextColor3 = foreground,
                BackgroundTransparency = disabled and 0.45 or 0,
                TextTransparency = disabled and 0.5 or 0,
            }
            if immediate then
                for property, value in pairs(properties) do
                    killTween(btn, property)
                    btn[property] = value
                end
            else
                tween(btn, pressed and 0.07 or 0.13, properties)
            end
        end
        theme:Watch(btn, function()
            render(true)
        end)
        btn.MouseEnter:Connect(function()
            hovered = true
            render(false)
        end)
        btn.MouseLeave:Connect(function()
            hovered = false
            render(false)
        end)
        btn.InputBegan:Connect(function(input)
            if disabled or not ctx.input.IsPointer(input) then
                return
            end
            if
                not ctx.input.Begin(shell, input, function() end, function()
                    pressed = false
                    if btn.Parent then
                        render(false)
                    end
                end)
            then
                return
            end
            pressed = true
            render(false)
        end)
        shell:GetPropertyChangedSignal("Visible"):Connect(function()
            if shell.Visible then
                return
            end
            ctx.input.Cancel(shell)
            hovered, pressed = false, false
            render(true)
        end)
        local armed = false
        btn.Activated:Connect(function()
            if disabled then
                return
            end
            if cfg.DoubleClick and not armed then
                armed = true
                btn.Text = cfg.ConfirmText or "Confirm?"
                task.delay(2, function()
                    if armed and btn.Parent then
                        btn.Text = btext
                    end
                    armed = false
                end)
                return
            end
            if armed then
                btn.Text = btext
            end
            armed = false
            if cfg.Callback then
                cfg.Callback()
            end
        end)
        ctx.registerSearch(shell, btext, section)
        local b = { Button = btn }
        function b:SetSelected(value)
            selected = value == true
            render(true)
        end
        function b:SetText(text)
            self:Set(text)
        end
        function b:Set(text)
            btext = tostring(text)
            btn.Text = btext
            ctx.registerSearch(shell, btn.Text, section)
        end
        local function setEnabled(v)
            disabled = not v
            if disabled then
                ctx.input.Cancel(shell)
                pressed = false
            end
            render(true)
        end
        return ctx.finishElement("Button", b, cfg, shell, { btn }, nil, setEnabled)
    end

    return addButton
end
