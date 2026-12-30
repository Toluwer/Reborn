return function(Reborn)
    local function check(mode)
        local w = Reborn:CreateWindow({ Title = "Sidebar", Footer = "Footer", Size = Vector2.new(560, 440), Theme = "Red" })
        w.Gui.Enabled = false
        local tabs = {}
        for i = 1, 3 do tabs[i] = w:Tab("Page " .. i, "star") end
        local picker = w.Gui:FindFirstChild("DeviceSelection", true)
        firesignal(picker:FindFirstChild("Choices", true)[mode].Activated)
        task.wait(1.9)
        local frame = w.MainFrame
        if mode == "Desktop" then
            frame.Position = UDim2.fromOffset(-2000, 0)
            w.Gui.Enabled = true
            local button = w.CollapseButton
            local scroll = tabs[1].Button.Parent.Parent
            local sidebar = scroll.Parent
            firesignal(button.MouseEnter)
            task.wait(.25)
            assert(button.BackgroundTransparency == 1)
            assert(button.AbsolutePosition.X < sidebar.AbsolutePosition.X + sidebar.AbsoluteSize.X / 2)
            local function checkCenter(last)
                local top = tabs[1].Button.AbsolutePosition.Y
                local bottom = tabs[last].Button.AbsolutePosition.Y + tabs[last].Button.AbsoluteSize.Y
                assert(math.abs(top + bottom - 2 * sidebar.AbsolutePosition.Y - sidebar.AbsoluteSize.Y) < 3)
                assert(not scroll.ScrollingEnabled and scroll.ScrollBarThickness == 0)
            end
            checkCenter(3)
            for i = 4, 21 do tabs[i] = w:Tab("Page " .. i, "star") end
            task.wait(.25)
            assert(scroll.ScrollingEnabled and scroll.ScrollBarThickness > 0)
            local function checkButton()
                assert(button.AbsolutePosition.Y >= sidebar.AbsolutePosition.Y)
                assert(button.AbsolutePosition.Y + button.AbsoluteSize.Y + 6 < scroll.AbsolutePosition.Y)
            end
            checkButton()
            firesignal(button.Activated)
            task.wait(.25)
            assert(w:IsSidebarCompacted())
            checkButton()
            firesignal(button.Activated)
            task.wait(.25)
            assert(not w:IsSidebarCompacted())
            checkButton()
            local color = scroll.ScrollBarImageColor3
            assert(color.R == color.G and color.G == color.B)
            tabs[21]:Select()
            task.wait(.4)
            local last = tabs[21].Button
            assert(last.AbsolutePosition.Y + last.AbsoluteSize.Y <= scroll.AbsolutePosition.Y + scroll.AbsoluteSize.Y + 1)
            tabs[1]:Select()
            for i = 5, 21 do tabs[i].Button.Visible = false end
            task.wait(.4)
            checkCenter(4)
            w.Gui.Enabled = false
        end
        local pill = w.Gui:FindFirstChild("MinimizedPill", true)
        local black = Color3.fromRGB(24, 24, 24)
        w:Minimize()
        task.wait(.65)
        assert(pill.Visible and pill.BackgroundColor3 == black)
        local kind = mode == "Desktop" and Enum.UserInputType.MouseButton1 or Enum.UserInputType.Touch
        firesignal(pill.InputBegan, { UserInputType = kind, Position = Vector3.zero })
        task.wait(3.65)
        assert(math.abs(pill.BackgroundTransparency - .45) < .001)
        w:SetTheme("Teal")
        assert(pill.BackgroundColor3 == black)
        assert(pill:FindFirstChildWhichIsA("TextLabel", true).TextColor3.R > .9)
        w:Toggle()
        assert(math.abs(frame.BackgroundTransparency - .45) < .001)
        task.wait(.65)
        assert(frame.BackgroundTransparency == 0 and frame.BackgroundColor3 == w.Theme.Surface)
        w:Minimize()
        local alpha, start = 0, os.clock()
        repeat
            game:GetService("RunService").RenderStepped:Wait()
            local layer = pill.Visible and pill or frame
            assert(layer.BackgroundTransparency + .001 >= alpha, "Opacity reversed")
            alpha = layer.BackgroundTransparency
            if alpha > .4499 then
                local color = layer.BackgroundColor3
                assert(math.max(math.abs(color.R - black.R), math.abs(color.G - black.G), math.abs(color.B - black.B)) < .002, "Wrong color at handoff")
            end
        until pill.Visible or os.clock() - start > 1
        assert(pill.Visible and math.abs(alpha - .45) < .001)
        w:Destroy()
    end
    check("Desktop")
    check("Mobile")
    return "Sidebar and pill checks passed"
end
