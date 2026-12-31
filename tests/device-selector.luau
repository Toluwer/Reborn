return function(Reborn, activate)
    activate = activate or function(button) firesignal(button.Activated) end
    local samples = 0
    local function checkKnobs(preview)
        local count = 0
        for _, knob in ipairs(preview:GetDescendants()) do
            if knob.Name ~= "Knob" then continue end
            local track = knob.Parent
            local near = knob.AbsolutePosition - track.AbsolutePosition
            local far = track.AbsoluteSize - knob.AbsoluteSize - near
            assert(near.Y >= .99 and math.abs(near.Y - far.Y) < .02, "Switch is off center")
            assert(math.abs(math.min(near.X, far.X) - near.Y) < .02, "Uneven end padding")
            assert(math.abs(knob.AbsoluteSize.X - knob.AbsoluteSize.Y) < .02, "Stretched knob")
            assert(math.abs(near.Y - math.round(near.Y)) < .02, "Fractional padding")
            count += 1
        end
        assert(count == 2, "Hidden or missing preview control")
        samples += count
    end

    local function check(mode, split)
        local w = Reborn:CreateWindow({ Title = "Preview check", Compact = not split, Footer = "Test" })
        w.Gui.Enabled = false
        local picker = w.Gui:FindFirstChild("DeviceSelection", true)
        local choices = picker:FindFirstChild("Choices", true)
        local tab = w:Tab("Controls", "settings")
        if split then tab:SetColumns(2) end
        local first = tab:Section("General")
        first:Toggle({ Text = "Enabled", Value = true })
        first:Toggle({ Text = "Off", Value = false })
        first:Toggle({ Text = "Hidden", Value = true }):SetVisible(false)
        local second = split and tab:Section("Other") or first
        second:Slider({ Text = "Slider", Min = 1, Max = 5, Value = 3 })
        w:Tab("More")
        task.wait(.15)
        assert(not w.DeviceMode and #choices:GetChildren() == 3)
        local desktop, mobile = choices.Desktop.Preview, choices.Mobile.Preview
        assert(desktop.Window:FindFirstChild("Sidebar") and not desktop.Window:FindFirstChild("TabStrip"))
        assert(mobile.Window:FindFirstChild("TabStrip") and not mobile.Window:FindFirstChild("Sidebar"))
        for _, preview in ipairs({desktop, mobile}) do
            local columns = 0
            for _, child in ipairs(preview.Window:GetChildren()) do
                if child.Name == "Section" then columns += 1 end
            end
            assert(columns == (split and 2 or 1))
            assert(preview.Window:FindFirstChild("Slider", true))
            assert(preview.Parent.UIStroke.ApplyStrokeMode == Enum.ApplyStrokeMode.Border)
        end
        local scale = picker:FindFirstChildOfClass("Frame").UIScale
        local initial = scale.Scale
        for _, size in ipairs({.63, .72, .85, 1, 1.125, 1.25, 1.5, 2, initial}) do
            scale.Scale = size
            task.wait(.05)
            checkKnobs(desktop)
            checkKnobs(mobile)
        end
        local minimize = picker:FindFirstChild("Minimize", true)
        activate(minimize)
        task.wait(.25)
        assert(not choices.Visible and not w.DeviceMode)
        activate(minimize)
        task.wait(.25)
        assert(choices.Visible)
        activate(choices[mode])
        task.wait(1.85)
        assert(w.DeviceMode == mode:lower() and not picker.Parent)
        assert(w.Gui:FindFirstChild("MobileHeader", true).Visible == (mode == "Mobile"))
        w:Destroy()
    end
    check("Desktop", true)
    check("Mobile", false)
    return samples
end
