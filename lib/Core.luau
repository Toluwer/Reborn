return function(themeModule, createAnimation, createFade)
    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")
    local TextService = game:GetService("TextService")
    local Players = game:GetService("Players")
    local HttpService = game:GetService("HttpService")

    local fonts = themeModule.Fonts

    local function runCleanup(callback, ...)
        local ok, reason = pcall(callback, ...)
        if not ok then
            warn("Reborn cleanup: " .. tostring(reason))
        end
        return ok, reason
    end

    local function rnd(x)
        return math.floor(x + 0.5)
    end
    local function clamp(v, a, b)
        if v < a then
            return a
        elseif v > b then
            return b
        end
        return v
    end

    local function toWidth(w, def)
        if type(w) == "number" then
            if w > 0 and w < 1 then
                return UDim.new(w, 0)
            end
            if w >= 1 then
                return UDim.new(0, rnd(w))
            end
        end
        return def
    end

    local function finiteNumber(raw)
        local value = tonumber(raw)
        if value and math.abs(value) < math.huge then
            return value
        end
        return nil
    end

    local function createInstance(className, props)
        local inst = Instance.new(className)
        if className == "ScrollingFrame" then
            inst.ScrollBarImageColor3 = Color3.fromRGB(139, 139, 139)
            inst.ScrollBarImageTransparency = 0.48
        end
        local parent = nil
        if props then
            for k, v in pairs(props) do
                if k == "Parent" then
                    parent = v
                elseif type(v) == "table" and v.Theme and v.Key then
                    v.Theme:Bind(inst, k, v.Key)
                else
                    inst[k] = v
                end
            end
        end
        if parent then
            inst.Parent = parent
        end
        return inst
    end

    local function corner(inst, r)
        return createInstance("UICorner", { CornerRadius = UDim.new(0, r), Parent = inst })
    end

    local function padding(inst, t, r, b, l)
        return createInstance("UIPadding", {
            PaddingTop = UDim.new(0, t or 0),
            PaddingRight = UDim.new(0, r or 0),
            PaddingBottom = UDim.new(0, b or 0),
            PaddingLeft = UDim.new(0, l or 0),
            Parent = inst,
        })
    end

    local function list(parent, gap, sortOrder)
        return createInstance("UIListLayout", {
            Padding = UDim.new(0, gap or 0),
            SortOrder = sortOrder or Enum.SortOrder.LayoutOrder,
            Parent = parent,
        })
    end

    local motion = createAnimation(TweenService)
    local tween = motion.Tween
    local killTween = motion.Cancel

    local textCache = {}
    local textCacheCount = 0
    local textCacheLimit = 512

    local function cacheWidth(key, width)
        if textCache[key] == nil then
            if textCacheCount >= textCacheLimit then
                table.clear(textCache)
                textCacheCount = 0
            end
            textCacheCount = textCacheCount + 1
        end
        textCache[key] = width
        return width
    end

    local function measureText(text, size, font)
        local key = tostring(font.Family)
            .. ":"
            .. tostring(font.Weight)
            .. ":"
            .. tostring(font.Style)
            .. ":"
            .. tostring(size)
            .. ":"
            .. text
        local cached = textCache[key]
        if cached ~= nil then
            return cached
        end
        if font == fonts.Mono then
            local ok, w = pcall(function()
                return TextService:GetTextSize(text, size, Enum.Font.Code, Vector2.new(4096, size * 2)).X
            end)
            if ok and w then
                return cacheWidth(key, w)
            end
        else
            local params = Instance.new("GetTextBoundsParams")
            params.Text = text
            params.Size = size
            params.Font = font
            params.Width = 4096
            local ok, bounds = pcall(function()
                return TextService:GetTextBoundsAsync(params)
            end)
            params:Destroy()
            if ok and bounds then
                return cacheWidth(key, bounds.X)
            end
            local fallback = font.Weight == Enum.FontWeight.Bold and Enum.Font.GothamBold
                or font.Weight == Enum.FontWeight.SemiBold and Enum.Font.GothamSemibold
                or font.Weight == Enum.FontWeight.Medium and Enum.Font.GothamMedium
                or Enum.Font.Gotham
            local measured, w = pcall(function()
                return TextService:GetTextSize(text, size, fallback, Vector2.new(4096, size * 2)).X
            end)
            if measured and w then
                return w
            end
        end
        return rnd(#text * size * 0.58)
    end

    local function colorToHex(c)
        local function to(v)
            return string.format("%02X", clamp(math.floor(v * 255 + 0.5), 0, 255))
        end
        return "#" .. to(c.R) .. to(c.G) .. to(c.B)
    end

    local function hexToColor(value)
        if typeof(value) == "Color3" then
            return value
        end
        if type(value) ~= "string" then
            return nil
        end
        local hex = value:match("^#?(%x%x%x%x%x%x)$")
        if not hex then
            return nil
        end
        return Color3.fromRGB(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16))
    end

    local function keyDisplayName(name)
        return (name:gsub("(%l)(%u)", "%1 %2"))
    end

    local function fmtNum(n)
        if math.abs(n - math.floor(n + 0.5)) < 1e-6 then
            return string.format("%d", math.floor(n + 0.5))
        end
        local s = string.format("%.2f", n)
        s = s:gsub("0+$", "")
        s = s:gsub("%.$", "")
        return s
    end

    local mouseNames = {
        [Enum.UserInputType.MouseButton1] = "Left Mouse",
        [Enum.UserInputType.MouseButton2] = "Right Mouse",
        [Enum.UserInputType.MouseButton3] = "Middle Mouse",
    }

    local function resolveParent(config)
        if config and config.Parent then
            return config.Parent, false
        end
        local ok, hidden = pcall(function()
            if gethui then
                return gethui()
            end
            return nil
        end)
        if ok and type(hidden) == "Instance" then
            return hidden, true
        end
        local okCore = pcall(function()
            local probe = Instance.new("Folder")
            probe.Parent = game:GetService("CoreGui")
            probe:Destroy()
        end)
        if okCore then
            return game:GetService("CoreGui"), false
        end
        local player = Players.LocalPlayer
        if player then
            local pg = player:FindFirstChild("PlayerGui")
            if pg then
                return pg, false
            end
            local okWait, waited = pcall(function()
                return player:WaitForChild("PlayerGui", 5)
            end)
            if okWait and waited then
                return waited, false
            end
        end
        error("Reborn: no usable GUI parent (no gethui, no CoreGui access, no LocalPlayer) — pass config.Parent")
    end

    local function randomName()
        local t = {}
        for i = 1, 12 do
            t[i] = string.char(97 + math.random(0, 25))
        end
        return table.concat(t)
    end

    local orderBase = math.random(100000, 800000)
    local orderSeq = 0
    local function nextOrder()
        orderSeq = orderSeq + 1
        return math.min(orderBase + orderSeq, 900000)
    end

    local function protectGui(g)
        pcall(function()
            if syn and syn.protect_gui then
                syn.protect_gui(g)
            end
        end)
        pcall(function()
            if protect_gui then
                protect_gui(g)
            end
        end)
    end

    local function normCfg(a, b)
        local config
        if type(a) == "string" then
            config = { Text = a }
        elseif type(a) == "table" then
            config = table.clone(a)
        else
            config = {}
        end
        if type(b) == "function" and config.Callback == nil then
            config.Callback = b
        end
        if config.Value == nil then
            config.Value = config.Default
        end
        config.Flag = config.Flag or config.Idx
        config.Callback = config.Callback or config.Func
        config.Options = config.Options or config.Values
        return config
    end

    return {
        runCleanup = runCleanup,
        TweenService = TweenService,
        UserInputService = UserInputService,
        TextService = TextService,
        Players = Players,
        HttpService = HttpService,
        rnd = rnd,
        finiteNumber = finiteNumber,
        clamp = clamp,
        toWidth = toWidth,
        New = createInstance,
        corner = corner,
        padding = padding,
        list = list,
        tween = tween,
        killTween = killTween,
        completed = motion.Completed,
        fade = createFade(tween, killTween, motion.Completed),
        measureText = measureText,
        colorToHex = colorToHex,
        hexToColor = hexToColor,
        keyDisplayName = keyDisplayName,
        fmtNum = fmtNum,
        MOUSE_NAMES = mouseNames,
        resolveParent = resolveParent,
        randomName = randomName,
        nextOrder = nextOrder,
        protectGui = protectGui,
        normCfg = normCfg,
    }
end
