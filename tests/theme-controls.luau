return function(Reborn)
    local window = Reborn:CreateWindow({ Title = "Theme checks", Size = Vector2.new(540, 370) })
    window.Gui.Enabled = false

    local function check()
        local tab = window:Tab("Display", "image")
        local section = tab:Section("Controls")
        local toggle = section:Toggle({ Text = "Enabled", Value = true })
        local knob = toggle._row:FindFirstChild("ToggleKnob", true)
        local track = knob.Parent
        local button = section:Button({ Text = "Apply", Primary = true })
        local bar = section:ProgressBar({ Text = "Progress", Value = 50 })
        local picker = section:ThemePicker({ Value = "Blue" })
        local custom = Color3.fromRGB(87, 45, 123)
        bar:SetColor(custom)
        task.wait(0.25)

        local function barColor()
            for _, frame in ipairs(bar._row:GetDescendants()) do
                if frame:IsA("Frame") and frame.BackgroundColor3 == custom then return true end
            end
            return false
        end
        local mobile = window.Gui:FindFirstChild("MobileSelection", true)
        local selected = tab.Button
        local neutral = mobile.BackgroundColor3
        local label, highlight = selected.TextColor3, selected.BackgroundColor3
        for _, name in ipairs(Reborn.ThemeNames) do
            assert(picker:Set(name))
            assert(track.BackgroundColor3 == Reborn.Themes[name], name)
            assert(knob.BackgroundColor3 == (name == "White" and Color3.new() or Color3.new(1, 1, 1)), name)
            assert(button.Button.TextColor3 == window.Theme.OnAccent, name)
            assert(mobile.BackgroundColor3 == neutral, name)
            assert(barColor(), name)
        end
        assert(picker:Set("Pink"))
        task.wait(0.2)
        assert(label == selected.TextColor3 and highlight == selected.BackgroundColor3)
        toggle:Set(false)
        task.wait(0.21)
        local off = knob.Position
        toggle:Set(true)
        picker:Set("White")
        assert(knob.Position == off)
        task.wait(0.24)
        assert(knob.Position ~= off and knob.BackgroundColor3 == Color3.new())
        assert(picker:Set("#fff000") and knob.BackgroundColor3 == Color3.new())
        assert(picker:Set("#101020") and knob.BackgroundColor3 == Color3.new(1, 1, 1))
        assert(not picker:Set("Auto", true))
        toggle:Destroy()
        bar:Destroy()
        picker:Destroy()
        assert(window:SetTheme("Green"))
    end

    local ok, err = pcall(check)
    window:Destroy()
    assert(ok, err)
    return "Theme control checks passed"
end
