return function(library)
    local checks = 0
    local function check(value, why)
        assert(value, why)
        checks += 1
    end
    local function fire(button)
        for _, connection in ipairs(getconnections(button.Activated)) do
            if connection.Function then connection.Function() end
        end
    end
    for _, device in ipairs({"Desktop", "Mobile"}) do
        local w = library:CreateWindow({Title = "Section button checks", Size = Vector2.new(620, 450), Config = {Autoload = false}})
        w.Gui.Enabled = false
        local tab = w:Tab("Controls", "palette")
        tab:SetColumns(2)
        local normal = tab:Section("Normal")
        normal:Label("Normal content")
        local long = tab:Section({Name = string.rep("A long section heading ", 6), Badge = "12", Icon = "palette", PopOutButton = true})
        long:Label("Searchable preview")
        local hidden = tab:Section({Name = "Hidden button", PopOutButton = false})
        hidden:Label("Content")
        local disabled = tab:Section({Name = "Disabled", PopOutEnabled = false})
        local noCollapse = tab:Section({Name = "No collapse", DisableCollapsing = true, PopOutButton = true})
        local picker = w.Gui:FindFirstChild("DeviceSelection", true)
        fire(picker:FindFirstChild("Choices", true)[device])
        task.wait(.7)
        w.MainFrame.Position = UDim2.fromOffset(-1600, 0)
        w.Gui.Enabled = true
        task.wait(.2)
        local ok, why = pcall(function()
            check(not normal.PopOutButton.Visible, device .. " default button visible")
            check(not hidden.PopOutButton.Visible, "Opt out ignored")
            check(not disabled.PopOutButton.Visible, "Disabled section has button")
            disabled:SetPoppedOut(true)
            check(not disabled.PoppedOut, "Disabled section detached")
            hidden:SetPopOutButtonVisible(true)
            check(hidden.PopOutButton.Visible, "Runtime show failed")
            hidden:SetPopOutButtonVisible(false)
            check(not hidden.PopOutButton.Visible, "Runtime hide failed")
            check(noCollapse.PopOutButton.Visible, "No-collapse section lost button")
            local function bounds(section)
                task.wait(.08)
                local title, button = section.Title, section.PopOutButton
                check(title.TextTruncate == Enum.TextTruncate.AtEnd, "Heading does not truncate")
                check(title.AbsolutePosition.X + title.AbsoluteSize.X <= button.AbsolutePosition.X + .5, "Heading overlaps button")
                check(button.AbsolutePosition.X + button.AbsoluteSize.X <= section.Header.AbsolutePosition.X + section.Header.AbsoluteSize.X + 1, "Button outside header")
            end
            bounds(long)
            long:Collapse()
            for _ = 1, 3 do
                fire(long.PopOutButton)
                fire(long.Header)
                check(long.Collapsed, "Child button bubbled into collapse")
                task.wait(.18)
                check(long.PoppedOut and long.PopOutFloat ~= nil, "Button did not pop out")
                check(long.Collapsed, "Pop out also expanded section")
                check(long.PopOutButton:FindFirstChildWhichIsA("ImageLabel") ~= nil, "Icon missing")
                bounds(long)
                fire(long.PopOutButton)
                task.wait(.18)
                check(not long.PoppedOut and long.PopOutFloat == nil, "Button did not dock")
                check(long.Collapsed, "Dock also expanded section")
                bounds(long)
            end
            task.wait(.22)
            fire(long.Header)
            check(not long.Collapsed, "Header collapse stopped working")
            long:SetText("Renamed " .. string.rep("heading ", 10))
            bounds(long)
            long:SetPoppedOut(true)
            w:Search("Searchable preview")
            task.wait(.18)
            check(long.PopOutPlaceholder.Visible, "Matching dock disappeared")
            w:Search("No section matches this")
            task.wait(.18)
            check(not long.PopOutPlaceholder.Visible and not long.PopOutFloat.Visible, "Search did not hide floating section")
            w:Search("")
            long:SetPoppedOut(false)
            noCollapse:SetPoppedOut(true)
            check(noCollapse.PoppedOut, "No-collapse section cannot detach")
            noCollapse:SetPoppedOut(false)
        end)
        w:Destroy()
        assert(ok, why)
    end
    return {checks = checks, desktop = true, mobile = true}
end
