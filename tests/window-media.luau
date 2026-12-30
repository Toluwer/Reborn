return function(Reborn)
    local window = Reborn:CreateWindow({
        Title = "Layout", Size = Vector2.new(900, 700),
        Footer = string.rep("Version ", 8), Resizable = false, EnableSidebarResize = false,
    })
    window.Gui.Enabled = false
    local function check()
        local tab = window:Tab("Controls", "star")
        tab:SetColumns(2)
        local general = tab:Section("General")
        local enabled = general:Toggle({ Text = "Enabled", Value = true })
        local key = enabled:AddKeyPicker("shortcut", { Value = "E", SyncToggleState = true })
        enabled:AddSettings()
        local input = general:Input({ Text = "Name", Placeholder = "Nickname" })
        local media = tab:Section("Image")
        local image = media:Image({ Image = "Yosemite", Title = "Yosemite", Height = 150, ScaleType = "Crop" })
        local background = media:Background({ AllowUserChange = true, Source = "Grand Teton", Blur = 2 })
        local picker = window.Gui:FindFirstChild("DeviceSelection", true)
        firesignal(picker:FindFirstChild("Choices", true).Desktop.Activated)
        task.wait(1.9)
        window.Gui.Enabled = true
        local frame = window.MainFrame
        local function waitFor(test, message)
            local deadline = os.clock() + 7
            repeat task.wait(.05) until test() or os.clock() > deadline
            assert(test(), message)
        end
        waitFor(function() return image.Loaded and image.ImageLabel.IsLoaded end, "Photo failed")
        local layer = window.Gui:FindFirstChild("RebornBackground", true)
        waitFor(function()
            for _, copy in ipairs(layer:GetDescendants()) do
                if copy:IsA("ImageLabel") and copy.Visible and copy.IsLoaded then return true end
            end
            return false
        end, "Blur failed")
        background:SetBlur(0)
        local back = layer:FindFirstChild("BackgroundImage", true)
        waitFor(function() return back.Visible and back.IsLoaded end, "Background failed")
        assert(image.ImageLabel.Image ~= back.Image)
        assert(frame.Size == UDim2.fromOffset(620, 450), "Window limits")
        assert(frame:FindFirstChild("ResizeWindow", true).Visible and frame:FindFirstChild("ResizeSidebar", true).Visible)
        assert(math.abs(key.Chip.AbsolutePosition.Y - enabled.Track.AbsolutePosition.Y) <= 3, "Controls wrapped")
        assert(enabled._row:FindFirstChildWhichIsA("TextLabel", true).TextFits, "Label clipped")
        input:Set(string.rep("long ", 20))
        window:SetSidebarWidth(215)
        task.wait(.35)
        assert(input.Box.AbsolutePosition.X >= input.Box.Parent.AbsolutePosition.X + 5)
        assert(input.Box.AbsoluteSize.X < input.Box.Parent.AbsoluteSize.X)
        window:SetCompact(true)
        window.SearchBox.Text = string.rep("Search ", 50)
        task.wait(.3)
        local footer = frame:FindFirstChild("Footer", true)
        assert(footer.Visible and footer.TextTruncate == Enum.TextTruncate.AtEnd)
        assert(footer.AbsolutePosition.X - frame.AbsolutePosition.X < 18)
        local clip = window.SearchBox.Parent
        local clear = window.SearchContainer.Clear
        assert(clip.ClipsDescendants and clear.Visible and clip.AbsolutePosition.X + clip.AbsoluteSize.X <= clear.AbsolutePosition.X)
        assert(clip.AbsolutePosition.X >= window.SearchContainer.AbsolutePosition.X + 24)
        firesignal(clear.Activated)
        task.wait(.2)
        assert(window.SearchBox.Text == "" and not clear.Visible)
    end
    local ok, why = pcall(check)
    window:Destroy()
    assert(ok, why)
    return "Layout and photo checks passed"
end
