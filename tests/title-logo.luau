return function(Reborn, transparent, solid)
    local function check(image, scale)
        assert(image.Visible and image.Image ~= "", "Missing logo")
        local label = image.Parent:FindFirstChildOfClass("TextLabel")
        local center = image.AbsolutePosition.Y + image.AbsoluteSize.Y / 2
        assert(math.abs(center - label.AbsolutePosition.Y - label.AbsoluteSize.Y / 2) < 1, "Off center")
        local left, right = image, label
        local space = right.AbsolutePosition.X - left.AbsolutePosition.X - left.AbsoluteSize.X
        assert(math.abs(space - 6 * scale) < 1.2, "Incorrect title gap")
        local edge = image.Parent.AbsolutePosition.X + image.Parent.AbsoluteSize.X
        assert(right.AbsolutePosition.X + right.AbsoluteSize.X <= edge + 1, "Title overflow")
        assert(image.AbsoluteSize.Y <= 24 * scale + 1)
    end

    local function test(mode)
        local window = Reborn:CreateWindow({
            Title = "Audio", Logo = transparent or "layers", LogoSize = 48, GlobalSearch = true,
        })
        window.Gui.Enabled = false
        for i = 1, 6 do window:Tab("Page " .. i) end
        local picker = window.Gui:FindFirstChild("DeviceSelection", true)
        local badge = picker:FindFirstChild("TitleLogo", true)
        local deadline = os.clock() + 10
        repeat task.wait() until badge.Visible or os.clock() > deadline
        task.wait(0.1)
        check(badge, picker:FindFirstChildOfClass("Frame").UIScale.Scale)
        assert(not badge:FindFirstChildOfClass("UICorner"))
        firesignal(picker:FindFirstChild("Choices", true)[mode].Activated)
        task.wait(1.85)
        local mobile = window.Gui:FindFirstChild("MobileHeader", true)
        local image = mobile:FindFirstChild("TitleLogo", true)
        if mode == "Desktop" then
            for _, item in ipairs(window.Gui:GetDescendants()) do
                if item.Name == "TitleLogo" and not item:IsDescendantOf(mobile) then image = item end
            end
        end
        for _, scale in ipairs(mode == "Desktop" and { 85, 100, 125 } or { 100 }) do
            if mode == "Desktop" then window:SetDPIScale(scale) end
            for _, name in ipairs({ string.rep("Long script name ", 8), "Mixer" }) do
                window:SetTitle(name)
                task.wait(0.25)
                check(image, scale / 100)
                local neighbor = mode == "Desktop" and window.SearchBox.Parent or mobile:FindFirstChildOfClass("ScrollingFrame")
                local label = image.Parent:FindFirstChildOfClass("TextLabel")
                assert(label.AbsolutePosition.X + label.AbsoluteSize.X <= neighbor.AbsolutePosition.X)
                if mode == "Mobile" then
                    local search = window.SearchBox.Parent
                    assert(search.Parent == mobile and search.Visible)
                    assert(neighbor.AbsolutePosition.X + neighbor.AbsoluteSize.X < search.AbsolutePosition.X)
                end
            end
        end
        window:Destroy()
    end
    test("Desktop")
    test("Mobile")
    local widget = Reborn:CreateWidget({ Icon = solid or "star", IconSize = UDim2.fromOffset(18, 18) })
    widget.Gui.Enabled = false
    local image = widget.Gui:FindFirstChild("TitleLogo", true)
    local deadline = os.clock() + 10
    repeat task.wait() until image.Visible or os.clock() > deadline
    task.wait(0.1)
    check(image, 1)
    if solid then assert(image:FindFirstChildOfClass("UICorner")) end
    widget:Destroy()
    return "Title checks passed"
end
