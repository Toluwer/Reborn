return function(Core, Theme, state, gui, windowFrame, connect, viewportBounds)
    local GEO = Theme.Geometry
    local killTween = Core.killTween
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
        if index then table.remove(open, index) end
    end

    local function registerPop(row, pop, setOpen, popH, popW, alignRight)
        unregisterPop(pop)
        table.insert(open, {
            row = row,
            pop = pop,
            popH = popH,
            popW = popW,
            alignRight = alignRight == true,
            close = function() setOpen(false) end,
        })
    end

    local function closePop(pop)
        local record = find(pop)
        if record then record.close() end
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
        return point.X >= position.X - 1 and point.X <= position.X + size.X + 1
            and point.Y >= position.Y - 1 and point.Y <= position.Y + size.Y + 1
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
        local rp, rs = row.AbsolutePosition / scale, row.AbsoluteSize / scale
        local wp = windowFrame.AbsolutePosition / scale
        local wb = wp.Y + windowFrame.AbsoluteSize.Y / scale
        local topMin = wp.Y + GEO.Header * innerScale + 8
        local viewport = viewportBounds and viewportBounds()
        if viewport then
            topMin = 8
            wb = viewport.Y
            popW = math.min(popW, math.max(1, (viewport.X - 16) / innerScale))
        end
        local drawnWidth = popW * innerScale
        local drawnHeight = popH * innerScale
        local capH = wb - 8 - topMin
        if capH > 0 and drawnHeight > capH then
            drawnHeight = capH
            popH = drawnHeight / innerScale
        end
        local x = alignRight and (rp.X + rs.X - GEO.RowPad * innerScale - drawnWidth) or rp.X
        local y = rp.Y + rs.Y + 6 * innerScale
        if y + drawnHeight > wb - 8 then
            y = math.max(topMin, rp.Y - drawnHeight - 6 * innerScale)
        end
        if viewport then
            x = math.clamp(x, 8, math.max(8, viewport.X - drawnWidth - 8))
            y = math.clamp(y, topMin, math.max(topMin, wb - drawnHeight - 8))
        end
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
        return x, y, drawnHeight
    end

    local function trackTabScroll(tab)
        local scroller = tab._scroller
        local lastCanvasY = scroller.CanvasPosition.Y
        connect(scroller:GetPropertyChangedSignal("CanvasPosition"), function()
            local cy = scroller.CanvasPosition.Y
            local d = cy - lastCanvasY
            lastCanvasY = cy
            if d == 0 or state.activeTab ~= tab then return end
            if (state.scale and state.scale ~= 1)
                or (state.contentScale and state.contentScale ~= 1) then
                closeAll()
                return
            end
            local wp = windowFrame.AbsolutePosition
            local wb = wp.Y + windowFrame.AbsoluteSize.Y
            local topMin = wp.Y + GEO.Header + 8
            for i = #open, 1, -1 do
                local p = open[i]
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
