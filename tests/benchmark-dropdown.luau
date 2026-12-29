return function(Reborn)
    local window = Reborn:CreateWindow({ Title = "Dropdown benchmark" })
    window.Gui.Enabled = false
    local section = window:Tab("List"):Section("Options")
    local values = table.create(250)
    for i = 1, 250 do values[i] = string.format("Item %03d", i) end
    local times, updates, count = {}, {}, 0
    for trial = 1, 6 do
        task.wait(0.2)
        local start = os.clock()
        local field = section:Dropdown({ Text = "Item", Options = values, Searchable = true })
        field:Open()
        local elapsed = os.clock() - start
        task.wait(0.3)
        count = #field._row.DropdownMenu:GetDescendants()
        start = os.clock()
        for i = 1, 10 do field:Set(values[i]) end
        local update = os.clock() - start
        if trial > 1 then
            table.insert(times, elapsed * 1000)
            table.insert(updates, update * 1000)
        end
        task.wait(0.22)
        field:Destroy()
    end
    window:Destroy()
    table.sort(times)
    table.sort(updates)
    return string.format("250 items, medians of 5, build/open %.3f ms, 10 Set calls %.3f ms, %d menu descendants", times[3], updates[3], count)
end
