return function(library)
    local checks = 0
    local function check(value, why)
        assert(value, why)
        checks += 1
    end
    local function frame(widget)
        local panel = widget.Gui:FindFirstChildWhichIsA("Frame")
        return panel, panel:FindFirstChildWhichIsA("ScrollingFrame")
    end
    for _, overflowing in ipairs({false, true}) do
        local widget = library:CreateWidget({Title = "Widget sizing check", Width = 210,
            Height = overflowing and 180 or "Auto", MaxHeight = 320, Config = {Autoload = false}})
        local panel, scroll = frame(widget)
        for i = 1, overflowing and 18 or 2 do widget:Label("Row " .. i) end
        local ok, why = pcall(function()
            task.wait(.6)
            check(panel.Size.X.Offset == 210, "Initial width ignored")
            check(overflowing and panel.Size.Y.Offset == 180 or not overflowing and panel.Size.Y.Offset < 180, "Initial height ignored")
            check((scroll.ScrollBarThickness > 0) == overflowing, "Initial overflow incorrect")
            for _ = 1, 3 do
                widget:SetCollapsed(true)
                task.wait(.26)
                check(not scroll.Visible and scroll.ScrollBarThickness == 0, "Collapsed scroll still visible")
                widget:SetCollapsed(false)
                local began = os.clock()
                repeat
                    check(scroll.ScrollBarThickness == 0, "Scrollbar flashed during restore")
                    game:GetService("RunService").Heartbeat:Wait()
                until os.clock() - began >= .14
                task.wait(.15)
                check(scroll.Visible and (scroll.ScrollBarThickness > 0) == overflowing, "Restore overflow incorrect")
            end
            widget:SetHeight(220)
            task.wait(.26)
            check(panel.Size.Y.Offset == 220, "Height setter ignored")
            widget:SetHeight(1000)
            task.wait(.26)
            check(panel.Size.Y.Offset == 320, "MaxHeight bypassed")
            widget:SetHeight("Auto")
            task.wait(.26)
            check(overflowing and panel.Size.Y.Offset == 320 or not overflowing and panel.Size.Y.Offset < 180, "Auto height did not restore")
            widget:SetWidth(190)
            task.wait(.26)
            check(panel.Size.X.Offset == 190, "Width setter ignored")
            widget:SetCollapsed(true)
            widget:SetHeight(200)
            widget:SetCollapsed(false)
            widget:SetCollapsed(true)
            widget:SetCollapsed(false)
            task.wait(.3)
            check(panel.Size.Y.Offset == 200 and scroll.Visible, "Interrupted restore lost height")
        end)
        widget:Destroy()
        assert(ok, why)
    end
    return {checks = checks, short = true, overflow = true}
end
