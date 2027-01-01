local errors = {
    invalid = "Invalid key",
    expired = "Key expired",
    limited = "Too many attempts. Try later.",
    timeout = "Timed out. Try again.",
    unavailable = "Could not verify. Try again.",
}

return function(ctx, components, tab, value)
    local cfg = type(value) == "function" and { Callback = value } or ctx.normCfg(value)
    local verify = cfg.Verify
    if cfg.Endpoint then
        assert(not verify, "Choose Verify or Endpoint")
        verify = components.KeyVerifier.Endpoint(cfg.Endpoint)
    end
    assert(verify == nil or type(verify) == "function", "Verify must be a function")
    local mount, count = components.ProviderCards(ctx, components.ProviderIcons, components.KeyVerifier, cfg)
    local parent = tab.IsKeyTab and tab or tab:Section({ Name = cfg.Title or "Key", Icon = cfg.Icon or "key" })
    if cfg.Description then
        parent:Label(cfg.Description)
    end
    local row = ctx.New("Frame", {
        Name = "KeyEntry",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 36),
        Parent = parent.Rows,
    })
    if cfg.LinksOnly then
        assert(count > 0, "Expected at least one provider")
        local links = {}
        local height = mount(links, row, 0)
        local status = ctx.New("TextLabel", {
            Name = "Status",
            Text = "",
            TextSize = 13,
            FontFace = ctx.F.Regular,
            TextColor3 = ctx.theme:Slot("TextMuted"),
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Position = UDim2.fromOffset(0, height + 8),
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = row,
        })
        function links:Status(message)
            status.Text = message or ""
        end
        row.Size = UDim2.new(1, 0, 0, height + 26)
        cfg.Flag = nil
        return ctx.finishElement("Providers", links, cfg, row, links.Cards, nil, function(enabled)
            for _, card in ipairs(links.Cards) do
                card.Interactable = enabled
            end
        end)
    end
    local entry = ctx.New("Frame", {
        Name = "Entry",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 36),
        Parent = row,
    })
    local buttonText = tostring(cfg.ButtonText or (verify and "Verify" or "Execute"))
    local width = math.clamp(math.ceil(ctx.measureText(buttonText, 14, ctx.F.Medium)) + 24, 78, 140)
    local box = ctx.New("TextBox", {
        Name = "Key",
        Size = UDim2.new(1, -width - 8, 1, 0),
        Text = verify and "" or tostring(cfg.Value or ""),
        PlaceholderText = cfg.Placeholder or cfg.Text or "Key",
        ClearTextOnFocus = false,
        TextColor3 = ctx.theme:Slot("Text"),
        PlaceholderColor3 = ctx.theme:Slot("TextMuted"),
        BackgroundColor3 = ctx.theme:Slot("SectionSurface"),
        BorderSizePixel = 0,
        TextSize = 14,
        FontFace = ctx.F.Regular,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = entry,
    })
    ctx.padding(box, 0, 11, 0, 11)
    ctx.corner(box, ctx.GEO.ControlRadius)
    local edge = ctx.New("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = ctx.theme.LineStrong,
        Parent = box,
    })
    local button = ctx.New("TextButton", {
        Name = "Submit",
        Text = buttonText,
        FontFace = ctx.F.Medium,
        TextSize = 14,
        TextColor3 = ctx.theme:Slot("Text"),
        BackgroundColor3 = ctx.theme:Slot("Overlay"),
        Position = UDim2.fromScale(1, 0),
        AnchorPoint = Vector2.new(1, 0),
        Size = UDim2.new(0, width, 1, 0),
        BorderSizePixel = 0,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = entry,
    })
    ctx.corner(button, ctx.GEO.ControlRadius)
    local field = { Text = box.Text, Value = box.Text, Box = box, Button = button, Busy = false }
    local status
    if verify or count > 0 then
        status = ctx.New("TextLabel", {
            Name = "Status",
            Text = "",
            TextSize = 13,
            FontFace = ctx.F.Regular,
            Size = UDim2.new(1, 0, 0, 18),
            Position = UDim2.fromOffset(0, 40),
            TextTruncate = Enum.TextTruncate.AtEnd,
            BackgroundTransparency = 1,
            Parent = row,
        })
    end
    function field:Status(message, color)
        if not status then
            return
        end
        status.Text = message or ""
        status.TextColor3 = ctx.theme[color or "TextMuted"]
    end
    local cardsHeight = mount(field, row, 64)
    row.Size = UDim2.new(1, 0, 0, count > 0 and 64 + cardsHeight or status and 58 or 36)
    local function outline()
        edge.Color = box:IsFocused() and ctx.theme.Accent or ctx.theme.LineStrong
    end
    ctx.theme:Watch(edge, outline)
    box.Focused:Connect(outline)

    local generation = 0
    local function busy(pending)
        field.Busy = pending
        local enabled = not field.Disabled and not pending
        box.TextEditable, button.Interactable = enabled, enabled
        button.Text = pending and "Checking" or buttonText
        button.TextTransparency = enabled and 0 or 0.35
        for _, card in ipairs(field.Cards) do
            card.Interactable = enabled
        end
    end
    local function changed()
        if box.Text == field.Text then
            return
        end
        generation += 1
        field.Text, field.Value = box.Text, box.Text
        if field.Busy then
            busy(false)
        end
        field:Status()
    end
    box:GetPropertyChangedSignal("Text"):Connect(changed)
    function field:Set(text)
        box.Text = tostring(text or "")
        changed()
    end
    local function alive(id)
        return id == generation
            and row.Parent
            and not ctx.state.destroyed
            and not field.Destroyed
            and not field.Disabled
    end
    local timeout = math.clamp(ctx.finiteNumber(cfg.Timeout) or 12, 1, 60)
    function field:Submit()
        if self.Disabled or self.Destroyed or self.Busy or ctx.state.destroyed then
            return
        end
        changed()
        if not verify then
            self.Busy = true
            cfg.Callback(self.Text, self)
            self.Busy = false
            return
        end
        if #self.Text > 2048 then
            self:Status(errors.invalid, "Error")
            return
        end
        local key = self.Text:match("^%s*(.-)%s*$")
        if key == "" then
            self:Status("Enter your key")
            return
        end
        if #key > 1024 or key:find("%c") then
            self:Status(errors.invalid, "Error")
            return
        end
        generation += 1
        local id = generation
        busy(true)
        self:Status("Verifying key…")
        local function finish(valid, result)
            if not alive(id) or box.Text ~= self.Text then
                return
            end
            generation += 1
            busy(false)
            if not valid then
                local reason = type(result) == "string" and result or "invalid"
                self:Status(errors[reason] or errors.unavailable, "Error")
                return
            end
            self:Set("")
            self:Status("Key verified", "Success")
            if cfg.OnVerified then
                local ok = pcall(cfg.OnVerified, result, self, key)
                if not ok and not self.Destroyed then
                    self:Status("Could not open. Try again.", "Error")
                end
            end
        end
        local timer = task.delay(timeout, function()
            finish(false, "timeout")
        end)
        task.spawn(function()
            local ok, valid, result = pcall(verify, key)
            if not alive(id) then
                return
            end
            task.cancel(timer)
            if not ok or type(valid) ~= "boolean" then
                finish(false, "unavailable")
            else
                finish(valid, result)
            end
        end)
    end
    box.FocusLost:Connect(function(enter)
        outline()
        if enter then
            field:Submit()
        end
    end)
    button.Activated:Connect(function()
        field:Submit()
    end)
    ctx.registerSearch(row, cfg.Text or "Key", parent)
    cfg.Flag = nil
    return ctx.finishElement("KeyBox", field, cfg, row, { box, button }, nil, function(enabled)
        if not enabled then
            generation += 1
            field:Status()
        end
        busy(false)
    end)
end
