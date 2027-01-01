local tooltipWidth = "RebornPillWidth"
local displayOrder = "RebornPillOrder"
local tooltipGap = 8

return function(parent, gui, viewportSize, pillHeight, onPosition)
    local watched = {}
    local destroyed = false
    local queued = false
    local position

    local function entries()
        local result = {}
        for _, child in ipairs(parent:GetChildren()) do
            local width = child:GetAttribute(tooltipWidth)
            local order = child:GetAttribute(displayOrder)
            if child:IsA("ScreenGui") and type(width) == "number" and width > 0 and type(order) == "number" then
                table.insert(result, {
                    gui = child,
                    width = width,
                    order = order,
                    height = child:GetAttribute("RebornPillHeight") or pillHeight,
                })
            end
        end
        table.sort(result, function(a, b)
            if a.order == b.order then
                return a.gui.Name < b.gui.Name
            end
            return a.order < b.order
        end)
        return result
    end

    local function refresh()
        if destroyed or gui.Parent ~= parent or (gui:GetAttribute(tooltipWidth) or 0) <= 0 then
            return
        end
        local active = entries()
        local limit = math.max(1, viewportSize().X - tooltipGap * 2)
        local first, y = 1, 14
        while first <= #active do
            local last, total = first, active[first].width
            while last < #active do
                local extra = active[last + 1].width + tooltipGap
                if total + extra > limit then
                    break
                end
                total = total + extra
                last = last + 1
            end
            local x = -total / 2
            local rowHeight = 0
            for index = first, last do
                local item = active[index]
                rowHeight = math.max(rowHeight, item.height)
                if item.gui == gui then
                    local nextPosition = UDim2.new(0.5, x + item.width / 2, 0, y)
                    if nextPosition ~= position then
                        position = nextPosition
                        onPosition(position)
                    end
                    return
                end
                x = x + item.width + tooltipGap
            end
            first = last + 1
            y = y + rowHeight + tooltipGap
        end
    end

    local function schedule()
        if destroyed or queued then
            return
        end
        queued = true
        task.defer(function()
            queued = false
            refresh()
        end)
    end

    local function watch(child)
        if watched[child] or not child:IsA("ScreenGui") then
            return
        end
        watched[child] = {
            child:GetAttributeChangedSignal(tooltipWidth):Connect(schedule),
            child:GetAttributeChangedSignal(displayOrder):Connect(schedule),
            child:GetAttributeChangedSignal("RebornPillHeight"):Connect(schedule),
        }
    end

    for _, child in ipairs(parent:GetChildren()) do
        watch(child)
    end
    local added = parent.ChildAdded:Connect(function(child)
        watch(child)
        schedule()
    end)
    local removed = parent.ChildRemoved:Connect(function(child)
        if watched[child] then
            for _, connection in ipairs(watched[child]) do
                connection:Disconnect()
            end
            watched[child] = nil
        end
        schedule()
    end)

    local function setWidth(width)
        if destroyed then
            return
        end
        local previous = gui:GetAttribute(tooltipWidth) or 0
        if previous <= 0 and width > 0 then
            local order = 0
            for _, item in ipairs(entries()) do
                order = math.max(order, item.order)
            end
            gui:SetAttribute(displayOrder, order + 1)
            position = nil
        end
        if previous ~= width then
            gui:SetAttribute(tooltipWidth, width)
        end
        if width > 0 then
            refresh()
        else
            position = nil
        end
    end

    local function destroy()
        if destroyed then
            return
        end
        destroyed = true
        added:Disconnect()
        removed:Disconnect()
        for _, connections in pairs(watched) do
            for _, connection in ipairs(connections) do
                connection:Disconnect()
            end
        end
        table.clear(watched)
        if gui.Parent then
            gui:SetAttribute(tooltipWidth, 0)
        end
    end

    return { SetWidth = setWidth, Refresh = refresh, Destroy = destroy }
end
