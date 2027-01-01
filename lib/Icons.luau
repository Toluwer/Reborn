return function(core)
    local createInstance = core.New
    local sourceUrl =
        "https://raw.githubusercontent.com/latte-soft/lucide-roblox/11213a3a4938c5594e0765d8671f2af52c5ab47e/lib/Icons.luau"

    local function moduleAt(instance)
        if not instance or typeof(instance) ~= "Instance" then
            return nil
        end
        if instance:IsA("Folder") then
            return moduleAt(instance:FindFirstChild("init") or instance:FindFirstChild("Init"))
        end
        if instance:IsA("ModuleScript") then
            local ok, provider = pcall(require, instance)
            if ok and type(provider) == "table" and type(provider.GetAsset) == "function" then
                return provider
            end
        end
        return nil
    end

    local function fromContainer(container)
        if not container or typeof(container) ~= "Instance" then
            return nil
        end
        local direct = moduleAt(container:FindFirstChild("Lucide"))
        if direct then
            return direct
        end
        local packages = container:FindFirstChild("Packages")
        if packages then
            return moduleAt(packages:FindFirstChild("Lucide"))
        end
        return nil
    end

    local provider
    if typeof(script) == "Instance" then
        local parent = script.Parent
        provider = fromContainer(parent)
        if not provider and parent then
            provider = fromContainer(parent.Parent)
        end
    end
    if not provider then
        provider = fromContainer(game:GetService("ReplicatedStorage"))
    end

    local catalog
    if not provider then
        local ok, source = pcall(function()
            return game:HttpGet(sourceUrl)
        end)
        if not ok or type(source) ~= "string" or source == "" then
            ok, source = pcall(function()
                return game:GetService("HttpService"):GetAsync(sourceUrl)
            end)
        end
        if ok and type(source) == "string" and type(loadstring) == "function" then
            local compiled = loadstring(source)
            if compiled then
                local loaded, data = pcall(compiled)
                if
                    loaded
                    and type(data) == "table"
                    and type(data["48px"]) == "table"
                    and type(data["256px"]) == "table"
                then
                    catalog = data
                end
            end
        end
    end

    if not provider and not catalog then
        warn(
            "[Reborn] Lucide icons unavailable. Install latte-soft/lucide-icons or allow access to its pinned catalog."
        )
    end

    local resolved = {}
    local function getAsset(name, size)
        if type(name) == "table" and type(name.Url) == "string" then
            return name
        end
        if type(name) == "number" then
            return { Url = "rbxassetid://" .. name }
        end
        if type(name) ~= "string" then
            return nil
        end
        if name:match("^rbxasset") then
            return { Url = name }
        end
        name = name:lower():match("^%s*(.-)%s*$")
        local iconSize = size and size > 48 and 256 or 48
        local cacheKey = name .. ":" .. iconSize
        if resolved[cacheKey] ~= nil then
            return resolved[cacheKey] or nil
        end

        local asset
        if provider then
            local ok, result = pcall(provider.GetAsset, name, iconSize)
            if
                ok
                and type(result) == "table"
                and type(result.Url) == "string"
                and typeof(result.ImageRectSize) == "Vector2"
                and typeof(result.ImageRectOffset) == "Vector2"
            then
                asset = result
            end
        elseif catalog then
            local entry = catalog[iconSize == 48 and "48px" or "256px"][name]
            if
                type(entry) == "table"
                and type(entry[1]) == "number"
                and type(entry[2]) == "table"
                and type(entry[3]) == "table"
            then
                asset = {
                    Url = "rbxassetid://" .. string.format("%.0f", entry[1]),
                    ImageRectSize = Vector2.new(entry[2][1], entry[2][2]),
                    ImageRectOffset = Vector2.new(entry[3][1], entry[3][2]),
                }
            end
        end
        resolved[cacheKey] = asset or false
        return asset
    end

    local function create(parent, name, size, color)
        size = type(size) == "number" and math.max(1, size) or 16
        local asset = getAsset(name, size)
        if not asset and (provider or catalog) then
            return nil
        end
        return createInstance("ImageLabel", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.fromOffset(size, size),
            Image = asset and asset.Url or "",
            ImageTransparency = asset and 0 or 1,
            ImageRectSize = asset and asset.ImageRectSize or Vector2.new(0, 0),
            ImageRectOffset = asset and asset.ImageRectOffset or Vector2.new(0, 0),
            ImageColor3 = color or Color3.new(1, 1, 1),
            Parent = parent,
        })
    end

    return {
        Create = create,
        GetAsset = getAsset,
        SetProvider = function(value)
            assert(type(value) == "table" and type(value.GetAsset) == "function", "Expected an icon provider")
            table.clear(resolved)
            provider = value
        end,
        Provider = provider,
        Available = provider ~= nil or catalog ~= nil,
    }
end
