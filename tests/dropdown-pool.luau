return function(Reborn)
    local window = Reborn:CreateWindow({ Title = "Dropdown checks" })
    window.Gui.Enabled = false

    local function check()
        local section = window:Tab("List"):Section("Options")
        local values = table.create(1000)
        for i = 1, 1000 do values[i] = "Item " .. i end
        local field = section:Dropdown({
            Text = "Item", Options = values, Searchable = true, MaxVisibleDropdownItems = 5,
            Swatches = { ["Item 1"] = Color3.new(1, 0, 0) },
            Images = { ["Item 2"] = "rbxasset://textures/ui/GuiImagePlaceholder.png" },
        })
        local list = field._row.DropdownMenu.ScrollingFrame
        local function rows()
            local visible, count = {}, 0
            for _, button in ipairs(list:GetChildren()) do
                if not button:IsA("TextButton") then continue end
                count += 1
                if button.Visible then visible[button.LayoutOrder] = button end
            end
            assert(count <= 7, "pool grew past the limit")
            return visible
        end

        assert(not next(rows()))
        field:Open()
        task.wait(0.3)
        local first = rows()
        assert(first[1].Size.X.Offset <= -5 and list.ScrollBarThickness > 0, "Missing scroll gutter")
        assert(first[1].Frame.Visible and first[1].Caption.Text == "Item 1")
        list.CanvasPosition = Vector2.new(0, 999999)
        task.wait(0.12)
        local last = rows()
        assert(last[1000] and last[1000].Caption.Text == "Item 1000")
        assert(not first[1].Frame.Visible, "stale swatch")
        for _, button in pairs(last) do
            for _, child in ipairs(button:GetChildren()) do
                if child:IsA("ImageLabel") then assert(not child.Visible, "stale check or image") end
            end
        end
        if firesignal then
            firesignal(last[1000].Activated)
            task.wait(0.22)
            assert(field.Value == "Item 1000")
        end
        field:Open()
        field:SetOptions({ Reborn:DropdownDivider("A"), "One", Reborn:DropdownDivider("B"), "Stone", "One more", "Only" })
        field:Search("on")
        task.wait(0.08)
        local results = rows()
        assert(results[4].Caption.Text == "One more" and results[6].Caption.Text == "Stone")
        field:Search("only")
        task.wait(0.08)
        results = rows()
        assert(results[1].Size.X.Offset == 0 and list.ScrollBarThickness == 0, "Unused scroll gutter")
        assert(results[1].Caption.Text == "B" and results[2].Caption.Text == "Only" and not results[3])
        field:Search("zzz")
        task.wait(0.08)
        assert(not next(rows()) and not list.ScrollingEnabled)
        field:Search("")
        field:SetOptions({ 1, "1", "Three" })
        field:SetDisabledValues({ "Three" })
        field.Values[3] = "Four"
        field:SetOptions(field.Values)
        field:AddValues({ "Four", "Five", "Five" })
        assert(#field.Values == 4 and rows()[3].Caption.Text == "Four")
        field:SetDisabledValues({ "Four" })
        assert(rows()[4].Caption.Text == "Four")
        field:SetOptions({})
        assert(not field._open and field.Value == "")

        local multi = section:Dropdown({ Text = "Multi", Multi = true, Options = { 1, "1", "Two" } })
        multi:Set({ [1] = true, Two = true })
        assert(#multi.Value == 2 and multi.Value[1] == 1 and multi.Value[2] == "Two")
        multi:Set({ "1" })
        assert(#multi.Value == 1 and multi.Value[1] == "1")
    end
    local ok, reason = pcall(check)
    window:Destroy()
    assert(ok, reason)
    return "Dropdown checks passed"
end
