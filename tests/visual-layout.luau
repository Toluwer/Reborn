return function(Reborn)
    local window = Reborn:CreateWindow({
        Title = "Layout checks", Size = Vector2.new(560, 420), EnableCompacting = true, GlobalSearch = true,
    })
    window.Gui.Enabled = false

    local function center(item)
        return item.AbsolutePosition + item.AbsoluteSize / 2
    end

    local function check()
        local tab = window:Tab("Controls", "settings")
        window:Tab("Media", "image")
        local section = tab:Section({ Name = "Display", Icon = "sun" })
        local toggle = section:Toggle({ Text = "Enabled", Value = true })
        local key = toggle:AddKeyPicker("shortcut", { Text = "Enabled", Value = "E" })
        toggle:AddSettings():Checkbox({ Text = "Alerts" })
        section:Divider("Selection")
        local picker = section:Label("Preview"):AddColorPicker("caption", { Value = Color3.new(1, 1, 1) })
        for _, scale in ipairs({ 85, 100, 125 }) do
            window:SetCompact(false)
            window:SetDPIScale(scale)
            task.wait(0.25)
            window:SetCompact(true)
            task.wait(0.35)
            for _, item in ipairs(window.Tabs) do
                assert((center(item.Icon) - center(item.Button)).Magnitude < 1, "Compact icon is off center")
                assert(item.Button.AbsoluteSize.X - item.Icon.AbsoluteSize.X > 10, "Compact icon needs padding")
            end
        end
        window:SetDPIScale(100)
        task.wait(0.25)
        assert(key.Chip.AbsolutePosition.X + key.Chip.AbsoluteSize.X < toggle.Track.AbsolutePosition.X)
        local line = section.Rows:FindFirstChild("Rule", true)
        local label = line.Parent.RowLabel
        assert(label.TextXAlignment == Enum.TextXAlignment.Center)
        assert(math.abs(center(line).X - center(label).X) < 1)
        assert(line.AbsolutePosition.Y - label.AbsolutePosition.Y - label.AbsoluteSize.Y >= 6)
        local swatch = picker._row:FindFirstChildWhichIsA("TextButton", true):FindFirstChildOfClass("Frame")
        assert((center(swatch) - center(picker._row)).Magnitude < 1)
        assert(swatch.AbsoluteSize.X <= picker._row.AbsoluteSize.X - 8)
        section:SetPoppedOut(true)
        section:SetCollapsed(true, true)
        task.wait(0.25)
        assert(section.Header.AbsoluteSize.Y >= 24 and section.Title.TextSize >= 15)
        section:SetPoppedOut(false)
        section:SetCollapsed(false, true)
        window.SearchBox.Text = "zz-unmatched"
        task.wait(0.35)
        assert(tab.Page.NoResults.Visible)
        window.SearchBox.Text = ""
        task.wait(0.35)
        assert(not tab.Page.NoResults.Visible)
    end

    local ok, reason = pcall(check)
    window:Destroy()
    assert(ok, reason)
    return "Layout checks passed"
end
