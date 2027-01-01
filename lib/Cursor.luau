return function(window, ctx, config)
    local UserInputService, RunService = ctx.UserInputService, game:GetService("RunService")
    local cursor = { Enabled = false, Size = 18, Color = ctx.theme.Text }
    window.Cursor = cursor
    local cross, image, saved, connection
    local function restore()
        if not saved then
            return
        end
        if saved.icon ~= nil then
            UserInputService.MouseIconEnabled = saved.icon
        end
        if saved.behavior then
            UserInputService.MouseBehavior = saved.behavior
        end
        saved = nil
        if cross then
            cross.Visible = false
        end
    end
    local function build()
        cross = ctx.New("Frame", {
            Size = UDim2.fromOffset(cursor.Size, cursor.Size),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            Visible = false,
            ZIndex = 200,
            Parent = window.Gui,
        })
        for i = 1, 2 do
            ctx.New("Frame", {
                Position = UDim2.fromScale(0.5, 0.5),
                AnchorPoint = Vector2.new(0.5, 0.5),
                BorderSizePixel = 0,
                BackgroundColor3 = cursor.Color,
                Parent = cross,
                Size = i == 1 and UDim2.new(1, 0, 0, 2) or UDim2.new(0, 2, 1, 0),
            })
        end
    end
    local function update()
        if
            not window:IsVisible()
            or not window.Gui.Enabled
            or ctx.state.deviceMode == "mobile"
            or not UserInputService.MouseEnabled
        then
            restore()
            return
        end
        saved = saved or {}
        if config.UnlockMouseWhileOpen then
            saved.behavior = saved.behavior or UserInputService.MouseBehavior
            UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        end
        if cursor.Enabled then
            if saved.icon == nil then
                saved.icon = UserInputService.MouseIconEnabled
            end
            UserInputService.MouseIconEnabled = false
            local mouse = UserInputService:GetMouseLocation()
            cross.Position = UDim2.fromOffset(mouse.X, mouse.Y)
            cross.Visible = true
        end
    end
    function cursor:SetEnabled(value)
        self.Enabled = value == true
        restore()
        if self.Enabled and not cross then
            build()
        end
        if connection then
            connection:Disconnect()
            connection = nil
        end
        if self.Enabled or config.UnlockMouseWhileOpen then
            connection = RunService.RenderStepped:Connect(update)
        end
    end
    function cursor:ChangeIcon(icon)
        if not cross then
            build()
        end
        if image then
            image:Destroy()
        end
        image = icon and ctx.icon(cross, icon, self.Size, self.Color)
        for _, child in ipairs(cross:GetChildren()) do
            child.Visible = not image or child == image
        end
    end
    function cursor:ChangeIconColor(value)
        self.Color = value
        if not cross then
            return
        end
        for _, child in ipairs(cross:GetChildren()) do
            if child == image then
                child.ImageColor3 = value
            else
                child.BackgroundColor3 = value
            end
        end
    end
    function cursor:ChangeIconSize(size)
        if typeof(size) == "UDim2" then
            size = math.max(size.X.Offset, size.Y.Offset)
        end
        self.Size = math.clamp(size, 4, 128)
        if cross then
            cross.Size = UDim2.fromOffset(self.Size, self.Size)
        end
        if image then
            image.Size = cross.Size
        end
    end
    cursor.ChangeCrossColor = cursor.ChangeIconColor
    function cursor:ResetIcon()
        self:ChangeIcon(nil)
    end
    function cursor:ResetCross()
        self:ChangeIconColor(ctx.theme.Text)
        self:ChangeIconSize(18)
    end
    function cursor:ResetCursor()
        self:ResetCross()
        self:ResetIcon()
    end
    window:AddCleanup(function()
        if connection then
            connection:Disconnect()
        end
        restore()
    end)
    cursor:SetEnabled(config.ShowCustomCursor)
end
