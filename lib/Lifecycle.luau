return function(state, popovers, inputRouter)
    local entries = state.elements
    local searchRows = state.searchRows
    local byRow = {}
    local searchByRow = {}
    local connections = {}
    local query = ""
    local hideTip, tipHover

    local function remove(array, value)
        local index = table.find(array, value)
        if index then
            table.remove(array, index)
        end
    end

    local function disconnect(row)
        local scope = connections[row]
        if not scope then
            return
        end
        connections[row] = nil
        for _, connection in ipairs(scope) do
            connection:Disconnect()
        end
    end

    local function connect(row, signal, callback)
        local scope = connections[row]
        if not scope then
            scope = {}
            connections[row] = scope
            table.insert(
                scope,
                row.Destroying:Once(function()
                    task.defer(disconnect, row)
                end)
            )
        end
        local connection = signal:Connect(callback)
        table.insert(scope, connection)
        return connection
    end

    local function isVisible(row)
        local entry = byRow[row]
        return not entry or (not entry.hidden and not entry.destroyed)
    end

    local function refreshSearch()
        if state.destroyed then
            return
        end
        local matches = {}
        local groups = {}

        local function matchSection(section)
            while section do
                if section.Destroyed or section.Visible == false then
                    return
                end
                matches[section] = true
                section = section._parent
            end
        end
        for _, record in ipairs(searchRows) do
            local frame = record.frame
            if frame.Parent then
                local visible = isVisible(frame)
                local owner = record.section and record.section._tab
                local match = visible
                    and (query == "" or not owner or owner.IsKeyTab or record.text:find(query, 1, true) ~= nil)
                if record.group then
                    local group = record.group
                    frame.Visible = visible
                    if groups[group] == nil then
                        groups[group] = group.Visible
                                and not record.section._isRow
                                and byRow[group]
                                and byRow[group].kind ~= "Row"
                            or false
                    end
                    if match then
                        groups[group] = true
                    end
                    if match and isVisible(group) then
                        matchSection(record.section)
                    end
                else
                    frame.Visible = match
                    if match and record.section then
                        matchSection(record.section)
                    end
                end
            end
        end

        for group, matched in pairs(groups) do
            if group.Parent then
                group.Visible = isVisible(group) and (query == "" or matched)
            end
        end
        local columns = {}
        for _, section in ipairs(state.sections) do
            local frame = section.Frame
            if frame.Parent then
                frame.Visible = not section.Hidden and (query == "" or matches[section] == true)
                if section.PoppedOut then
                    section:RefreshPopOutPlaceholder()
                end
                if frame.Visible then
                    local dock = section.PopOutPlaceholder
                    columns[dock and dock.Parent or frame.Parent] = true
                end
            end
        end
        for _, tab in ipairs(state.tabs or {}) do
            if tab._searchLayout then
                tab._searchLayout(query, columns)
            end
        end
    end

    local function registerSearch(frame, text, section)
        local record = searchByRow[frame]
        if not record then
            local group = section and section._isRow and section.Frame or nil
            record = {
                frame = frame,
                group = group,
                section = group and section._parent or section,
            }
            searchByRow[frame] = record
            table.insert(searchRows, record)
        end
        record.text = tostring(text or ""):lower()
        if query ~= "" then
            refreshSearch()
        end
    end

    local function unregisterSearch(frame)
        local record = searchByRow[frame]
        if not record then
            return
        end
        searchByRow[frame] = nil
        remove(searchRows, record)
        if record.group and record.group.Parent then
            local hasChildren = false
            for _, remaining in ipairs(searchRows) do
                if remaining.group == record.group then
                    hasChildren = true
                    break
                end
            end
            if not hasChildren then
                record.group.Visible = query == "" and isVisible(record.group)
            end
        end
    end

    local function search(text)
        query = tostring(text or ""):lower()
        if query ~= "" then
            inputRouter.Cancel()
            popovers.CloseAll()
            if hideTip then
                hideTip()
            end
        end
        refreshSearch()
    end

    local function closeElementPopup(entry)
        if entry.pop then
            popovers.Close(entry.pop)
            entry.pop.Visible = false
        end
    end

    local function destroy(entry, external)
        if entry.destroyed then
            return
        end
        entry.destroyed = true
        entry.el.Destroyed = true
        if state.controls and state.controls[entry.el.Flag] == entry.el then
            state.controls[entry.el.Flag] = nil
        end
        if state.toggles and state.toggles[entry.el.Flag] == entry.el then
            state.toggles[entry.el.Flag] = nil
        end
        entry.disabled = true

        local row = entry.row
        inputRouter.Cancel(row)
        disconnect(row)

        if entry.kind == "Keybind" then
            if state.listening == entry.el then
                if not external and entry.el._cancel then
                    entry.el._cancel()
                end
                state.listening = nil
            end
            entry.el.Callback = nil
            entry.el.Active = false
            remove(state.keybinds, entry.el)
        end

        if not external and entry.setEnabled then
            pcall(entry.setEnabled, false)
        end

        if entry.pop then
            popovers.Unregister(entry.pop)
            entry.pop:Destroy()
        end

        unregisterSearch(row)
        byRow[row] = nil
        remove(entries, entry)

        if not external then
            row:Destroy()
        end
        if not state.destroyed then
            refreshSearch()
        end
    end

    local function finish(kind, el, cfg, row, hosts, pop, setEnabled)
        el._kind = kind
        el.Flag = cfg.Flag
        el._row = row

        local entry = {
            kind = kind,
            el = el,
            cfg = cfg,
            row = row,
            pop = pop,
            setEnabled = setEnabled,
            disabled = false,
            hidden = false,
            destroyed = false,
        }
        byRow[row] = entry
        table.insert(entries, entry)

        local callback = cfg.Callback
        local listeners, clicks, observers = {}, {}, {}
        local function subscribe(listeners, fn)
            assert(type(fn) == "function", "Expected a function")
            listeners[fn] = true
            return function()
                listeners[fn] = nil
            end
        end
        local function emit(listeners, ...)
            for fn in pairs(listeners) do
                local ok, why = pcall(fn, ...)
                if not ok then
                    warn(why)
                end
            end
        end
        local function changed(...)
            if entry.destroyed or state.destroyed then
                return
            end
            if kind == "Keybind" and state.refreshKeys then
                state.refreshKeys()
            end
            if state.profileChanged then
                state.profileChanged(entry)
            end
            emit(observers, el)
            emit(listeners, ...)
        end
        function el:OnChanged(fn)
            return subscribe(listeners, fn)
        end
        function el:OnClick(fn)
            return subscribe(clicks, fn)
        end
        function el:Observe(fn)
            return subscribe(observers, fn)
        end
        if type(cfg.Changed) == "function" then
            el:OnChanged(cfg.Changed)
        end
        if type(cfg.Clicked) == "function" then
            el:OnClick(cfg.Clicked)
        end
        el._changed = changed
        cfg.Callback = function(...)
            if entry.disabled or entry.destroyed or state.destroyed then
                return
            end
            if kind == "Keybind" or kind == "Button" then
                if state.refreshKeys and kind == "Keybind" then
                    state.refreshKeys()
                end
                emit(clicks, ...)
            else
                changed(...)
            end
            if callback then
                local ok, why = pcall(callback, ...)
                if not ok then
                    if state.onError then
                        state.onError(why)
                    else
                        warn(why)
                    end
                end
            end
        end
        if kind == "Keybind" then
            el.Callback = cfg.Callback
        end
        if el.Set and kind ~= "Paragraph" and kind ~= "Button" then
            local set = el.Set
            function el:Set(value, fire, ...)
                if entry.destroyed then
                    return
                end
                local result = set(self, value, fire, ...)
                if not fire or kind == "ProgressBar" or entry.disabled then
                    emit(observers, self)
                    if result ~= false and state.profileChanged then
                        state.profileChanged(entry)
                    end
                end
                return result
            end
            function el:SetValue(value, fire)
                return self:Set(value, fire ~= false)
            end
        end
        el.Visible, el.Disabled, el.Type = true, false, kind
        function el:SetDisabled(value)
            self:SetEnabled(not value)
        end
        if not el.SetText then
            function el:SetText(value)
                local label = self.Label or self.Button or row:FindFirstChild("RowLabel", true)
                if not label then
                    return
                end
                label.Text = tostring(value or "")
                local record = searchByRow[row]
                if record then
                    registerSearch(row, label.Text, record.section)
                end
            end
        end
        local flag = el.Flag
        if flag then
            state.controls = state.controls or {}
            state.controls[flag] = el
            if kind == "Toggle" or kind == "Checkbox" then
                state.toggles[flag] = el
            end
            if state.scheduleLoad then
                state.scheduleLoad()
            end
        end

        function el:SetEnabled(value)
            local disabled = not value
            if entry.destroyed or state.destroyed or entry.disabled == disabled then
                return
            end
            entry.disabled = disabled
            self.Disabled, cfg.Disabled = disabled, disabled
            if disabled then
                inputRouter.Cancel(row)
            end
            if setEnabled then
                setEnabled(not disabled)
            end
        end

        function el:SetVisible(value)
            if entry.destroyed or state.destroyed then
                return
            end
            entry.hidden = not value
            self.Visible = not entry.hidden
            if not value then
                inputRouter.Cancel(row)
                closeElementPopup(entry)
                if kind == "Row" then
                    for _, child in ipairs(entries) do
                        if child.row.Parent == row then
                            inputRouter.Cancel(child.row)
                            closeElementPopup(child)
                        end
                    end
                end
            end
            row.Visible = not entry.hidden
            refreshSearch()
            if not value and hideTip then
                hideTip()
            end
        end

        function el:SetTooltip(text)
            if entry.destroyed or state.destroyed then
                return
            end
            cfg.Tooltip = text
            if hideTip and (not text or tostring(text) == "") then
                hideTip()
            end
        end

        function el:Destroy()
            if entry.destroyed then
                return
            end
            if hideTip and not state.destroyed then
                hideTip()
            end
            destroy(entry, false)
        end

        connect(row, row.Destroying, function()
            destroy(entry, true)
        end)

        if tipHover and hosts and #hosts > 0 then
            tipHover(row, cfg, hosts)
        end
        if cfg.Disabled then
            el:SetEnabled(false)
        end
        if cfg.Visible == false then
            el:SetVisible(false)
        end
        if kind == "Keybind" and state.refreshKeys then
            task.defer(state.refreshKeys)
        end
        if query ~= "" then
            refreshSearch()
        end
        return el
    end

    local function destroyAll()
        while #entries > 0 do
            destroy(entries[#entries], true)
        end
        for row in pairs(connections) do
            disconnect(row)
        end
        table.clear(byRow)
        table.clear(searchByRow)
        table.clear(searchRows)
    end

    local function setTooltips(hide, hover)
        hideTip = hide
        tipHover = hover
    end

    return {
        Connect = connect,
        RegisterSearch = registerSearch,
        Search = search,
        Finish = finish,
        DestroyAll = destroyAll,
        SetTooltips = setTooltips,
    }
end
