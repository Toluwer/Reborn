local function isDivider(value)
    return type(value) == "table" and value.DropdownDivider
end

local function format(value, formatter)
    if isDivider(value) then
        return tostring(value.Title or "")
    end
    if formatter then
        local ok, result = pcall(formatter, value)
        if ok then
            return tostring(result)
        end
    end
    return tostring(value)
end

local function disabledSet(values)
    local set = {}
    for k, v in pairs(values or {}) do
        if v == true then
            set[k] = true
        elseif type(k) == "number" then
            set[v] = true
        end
    end
    return set
end

local function score(label, query)
    if query == "" then
        return 1
    end
    if label == query then
        return 3
    end
    local pos = label:find(query, 1, true)
    if pos then
        return pos == 1 and 2 or 1
    end
    return 0
end

local function appendGroup(results, title, matches, search, keepOrder)
    if #matches == 0 then
        return
    end
    if title then
        table.insert(results, title)
    end
    if search then
        table.sort(matches, function(a, b)
            if a.rank ~= b.rank then
                return a.rank > b.rank
            end
            return a.order < b.order
        end)
    end
    for _, item in ipairs(matches) do
        if keepOrder or not item.disabled then
            table.insert(results, item)
        end
    end
    if not keepOrder then
        for _, item in ipairs(matches) do
            if item.disabled then
                table.insert(results, item)
            end
        end
    end
    table.clear(matches)
end

return function(cfg)
    local model = {}
    function model:Replace(values)
        self.values = table.clone(values)
        self.items, self.byValue = {}, {}
        local labels = { tostring(cfg.Text or "") }
        for i, value in ipairs(self.values) do
            local title = format(value, cfg.FormatListValue or cfg.Format)
            local item = {
                value = value,
                label = title,
                order = i,
                divider = isDivider(value),
                search = title:lower(),
            }
            self.items[i] = item
            if not item.divider then
                self.byValue[value] = item
            end
            table.insert(labels, title)
            if not item.divider and title ~= tostring(value) then
                table.insert(labels, tostring(value))
            end
        end
        self.searchText = table.concat(labels, " ")
        self:Disable(cfg.DisabledValues)
    end

    function model:Disable(values)
        local disabled = disabledSet(values)
        self.first = nil
        for _, item in ipairs(self.items) do
            local key = tostring(item.value)
            item.disabled = item.divider or disabled[item.value] or (not self.byValue[key] and disabled[key]) or false
            if self.first == nil and not item.disabled then
                self.first = item.value
            end
        end
    end

    function model:Filter(query)
        query = query:lower()
        local results, matches = {}, {}
        local title
        for _, item in ipairs(self.items) do
            if item.divider then
                appendGroup(results, title, matches, query ~= "", cfg.KeepDisabledValuePosition)
                title = item
            else
                item.rank = score(item.search, query)
                if item.rank > 0 then
                    table.insert(matches, item)
                end
            end
        end
        appendGroup(results, title, matches, query ~= "", cfg.KeepDisabledValuePosition)
        return results
    end

    function model:Display(value)
        return format(value, cfg.FormatDisplayValue or cfg.Format)
    end
    function model:Default()
        if cfg.AllowNull or self.first == nil then
            return ""
        end
        return self.first
    end
    model:Replace(type(cfg.Options) == "table" and cfg.Options or {})
    return model
end
