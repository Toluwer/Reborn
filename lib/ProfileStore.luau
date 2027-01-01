local function segment(name)
    local text = tostring(name or ""):match("^%s*(.-)%s*$")
    if text == "" or #text > 96 or text:find("[^%w _%-]") then
        return nil
    end
    local upper = text:upper()
    if
        upper == "CON"
        or upper == "PRN"
        or upper == "AUX"
        or upper == "NUL"
        or upper:match("^COM%d$")
        or upper:match("^LPT%d$")
    then
        return nil
    end
    return text
end

local function openStore(cache, folder, runtime)
    local read, write = runtime("readfile"), runtime("writefile")
    local exists, remove = runtime("isfile"), runtime("delfile")
    local mkdir, isdir = runtime("makefolder"), runtime("isfolder")
    local list = runtime("listfiles")
    local disk = read and write and exists
    local store = { Directory = folder, Persistent = not not disk }

    local function path(name)
        local key = segment(name)
        if not key then
            error("Use 1-96 letters, numbers, spaces, dashes or underscores", 0)
        end
        return folder .. "/" .. key .. ".json"
    end

    local function ensureFolder()
        if not mkdir or not isdir then
            return
        end
        local current = ""
        for part in folder:gmatch("[^/]+") do
            current = current == "" and part or current .. "/" .. part
            if not isdir(current) then
                mkdir(current)
            end
        end
    end

    function store:Read(name)
        local file = path(name)
        if not disk then
            return cache[file]
        end
        if exists(file) then
            return read(file)
        end
        return nil
    end

    function store:Write(name, data)
        local file = path(name)
        if not disk then
            cache[file] = data
            return "memory"
        end
        ensureFolder()
        local previous = self:Read(name)
        local ok, why = pcall(function()
            write(file, data)
            if self:Read(name) ~= data then
                error("Could not verify the saved file", 0)
            end
        end)
        if not ok then
            if previous then
                pcall(write, file, previous)
            elseif remove then
                pcall(remove, file)
            end
            error(why, 0)
        end
        return "disk"
    end

    function store:Delete(name)
        local file = path(name)
        if not disk then
            local found = cache[file] ~= nil
            cache[file] = nil
            return found
        end
        if not exists(file) then
            return false
        end
        if not remove then
            error("File deletion unavailable", 0)
        end
        remove(file)
        return not exists(file)
    end

    function store:List()
        local names, seen = {}, {}
        local function add(file)
            local name = file:match("([^/]+)%.json$")
            if name and segment(name) and not seen[name] then
                seen[name] = true
                table.insert(names, name)
            end
        end
        if disk then
            if not list then
                error("File listing unavailable", 0)
            end
            if not isdir or isdir(folder) then
                for _, file in ipairs(list(folder)) do
                    add(file:gsub("\\", "/"))
                end
            end
        else
            local prefix = folder .. "/"
            for file in pairs(cache) do
                if file:sub(1, #prefix) == prefix and not file:sub(#prefix + 1):find("/") then
                    add(file)
                end
            end
        end
        table.sort(names)
        return names
    end

    return store
end

return { Open = openStore, Name = segment }
