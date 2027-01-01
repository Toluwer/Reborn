return function(core, themeModule, state, gui, windowFrame, connect, viewportBounds)
    local geometry = themeModule.Geometry
    local killTween = core.killTween
    local open = state.openPops

    local function find(pop)
        for index, record in ipairs(open) do
            if record.pop == pop then
                return record, index
            end
        end
        return nil
    end

    local function unregisterPop(pop)
        local _, index = find(pop)
        if index then
            table.remove(open, index)
        end
    end

    local function registerPop(row, pop, setOpen, popH, popW, alignRight)
        unregisterPop(pop)
        table.insert(open, {
            row = row,
            pop = pop,
            popH = popH,
            popW = popW,
            alignRight = alignRight == true,
            close = function()
                setOpen(false)
            end,
        })
    end

    local function closePop(pop)
        local record = find(pop)
        if record then
            record.close()
        end
    end

    local function closeAll(except)
        for i = #open, 1, -1 do
            local record = open[i]
            if record.pop ~= except then
                record.close()
            end
        end
    end

    local function contains(element, point)
        local position = element.AbsolutePosition
        local size = element.AbsoluteSize
        return point.X >= position.X - 1
            and point.X <= position.X + size.X + 1
            and point.Y >= position.Y - 1
            and point.Y <= position.Y + size.Y + 1
    end

    local function closeOutside(point)
        for i = #open, 1, -1 do
            local record = open[i]
            if not contains(record.row, point) and not contains(record.pop, point) then
                record.close()
            end
        end
    end

    local function mountPop(row, pop, popH, popW, alignRight)
        local scale = state.rootScale or state.scale or 1
        local innerScale = math.max(0.01, state.contentScale or 1)
        local origin = gui.AbsolutePosition
        local rp = (row.AbsolutePosition - origin) / scale
        local rs = row.AbsoluteSize / scale
        local bounds = viewportBounds and viewportBounds() or gui.AbsoluteSize / scale
        local gap = 6 * innerScale
        local above = rp.Y - gap - 8
        local below = bounds.Y - 8 - rp.Y - rs.Y - gap
        local opensUp = below < popH * innerScale and above > below
        popW = math.min(popW, math.max(1, (bounds.X - 16) / innerScale))
        popH = math.min(popH, math.max(1, math.max(above, below) / innerScale))
        local drawnWidth, drawnHeight = popW * innerScale, popH * innerScale
        local inset = rs.X > geometry.RowH * innerScale and geometry.RowPad * innerScale or 0
        local x = alignRight and rp.X + rs.X - inset - drawnWidth or rp.X
        local y = opensUp and rp.Y - gap - drawnHeight or rp.Y + rs.Y + gap
        x = math.clamp(x, 8, math.max(8, bounds.X - drawnWidth - 8))
        y = math.clamp(y, 8, math.max(8, bounds.Y - drawnHeight - 8))
        pop.Parent = gui
        pop.ZIndex = 45
        pop.AnchorPoint = Vector2.new(0, 0)
        pop.Size = UDim2.fromOffset(popW, popH)
        local popupScale = pop:FindFirstChild("RebornPopupScale")
        if not popupScale then
            popupScale = Instance.new("UIScale")
            popupScale.Name = "RebornPopupScale"
            popupScale.Parent = pop
        end
        popupScale.Scale = innerScale
        return x, y, drawnHeight, opensUp
    end

    local function trackTabScroll(tab)
        local scroller = tab._scroller
        local lastCanvasY = scroller.CanvasPosition.Y
        connect(scroller:GetPropertyChangedSignal("CanvasPosition"), function()
            local cy = scroller.CanvasPosition.Y
            local d = cy - lastCanvasY
            lastCanvasY = cy
            if d == 0 or state.activeTab ~= tab then
                return
            end
            if (state.scale and state.scale ~= 1) or (state.contentScale and state.contentScale ~= 1) then
                closeAll()
                return
            end
            local wp = windowFrame.AbsolutePosition - gui.AbsolutePosition
            local wb = wp.Y + windowFrame.AbsoluteSize.Y
            local topMin = wp.Y + geometry.Header + 8
            for i = #open, 1, -1 do
                local p = open[i]
                if not p.row:IsDescendantOf(scroller) then
                    continue
                end
                local pos = p.pop.Position
                local ny = pos.Y.Offset - d
                local pb = ny + (p.popH or 0)
                if pb < topMin + 4 or ny > wb - 12 then
                    p.close()
                else
                    killTween(p.pop, "Position")
                    p.pop.Position = UDim2.new(0, pos.X.Offset, 0, ny)
                end
            end
        end)
    end

    return {
        Register = registerPop,
        Unregister = unregisterPop,
        Close = closePop,
        CloseAll = closeAll,
        CloseOutside = closeOutside,
        Contains = contains,
        Mount = mountPop,
        TrackScroll = trackTabScroll,
    }
end
