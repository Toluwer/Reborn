local brands = {
    workink = { id = "WorkInk", name = "Work.ink" },
    linkvertise = { id = "Linkvertise", name = "Linkvertise" },
    luarmor = { id = "Luarmor", name = "Luarmor" },
}
local assets = {}

local function providers(cfg, verifier)
    local result = {}
    local function add(name, url, image)
        assert(type(name) == "string" and name:find("%S"), "Expected a provider name")
        assert(verifier.IsLink(url), "Expected an HTTPS key link for " .. name)
        local brand = brands[name:lower():gsub("[%s%.%-_]", "")]
        table.insert(result, {
            Id = brand and brand.id or name,
            Name = brand and brand.name or name,
            Url = url,
            Image = image,
        })
    end
    if cfg.Provider then
        add(cfg.Provider, cfg.Link or cfg.Url, cfg.Image)
    end
    local list = cfg.Providers or {}
    if #list == 0 then
        for name, url in pairs(list) do
            add(name, url)
        end
        table.sort(result, function(a, b)
            return a.Name < b.Name
        end)
    else
        for _, item in ipairs(list) do
            add(item.Name or item.Provider, item.Link or item.Url, item.Image)
        end
    end
    return result
end

local function addIcon(ctx, card, item, icons)
    local uri = item.Image or assets[item.Id]
    if not uri and icons[item.Id] then
        uri = ctx.Media.ImportPNG(icons[item.Id])
        assets[item.Id] = uri
    end
    local badge = ctx.New("TextLabel", {
        Name = "Badge",
        Text = item.Name:sub(1, 1):upper(),
        TextSize = 13,
        FontFace = ctx.F.Medium,
        TextColor3 = ctx.theme:Slot("Text"),
        Size = UDim2.fromOffset(22, 22),
        Position = UDim2.new(0, 10, 0.5, -11),
        BackgroundColor3 = item.Id == "Linkvertise" and Color3.fromRGB(248, 248, 248) or ctx.theme:Slot("Overlay"),
        BorderSizePixel = 0,
        Parent = card,
    })
    ctx.corner(badge, 6)
    if not uri then
        return
    end
    local image = ctx.New("ImageLabel", {
        Name = "Icon",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Image = tonumber(uri) and "rbxassetid://" .. uri or uri,
        Parent = badge,
    })
    ctx.corner(image, 6)
    local function refresh()
        badge.TextTransparency = image.IsLoaded and 1 or 0
    end
    image:GetPropertyChangedSignal("IsLoaded"):Connect(refresh)
    refresh()
end

return function(ctx, icons, verifier, cfg)
    local items = providers(cfg, verifier)
    local function mount(field, row, top)
        local cards, theme = {}, ctx.theme
        local copy = cfg.Copy or ctx.Media.Runtime("setclipboard") or ctx.Media.Runtime("toclipboard")
        local manual
        local function selectLink(url, position)
            if not manual then
                manual = ctx.New("TextBox", {
                    Name = "Link",
                    ClearTextOnFocus = false,
                    TextEditable = false,
                    TextSize = 13,
                    FontFace = ctx.F.Regular,
                    TextColor3 = theme:Slot("Text"),
                    BackgroundColor3 = theme:Slot("SectionSurface"),
                    BorderSizePixel = 0,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Size = UDim2.new(1, 0, 0, 38),
                    ZIndex = 5,
                    Parent = row,
                })
                ctx.padding(manual, 0, 10, 0, 10)
                ctx.corner(manual, ctx.GEO.ControlRadius)
                manual.FocusLost:Connect(function()
                    manual.Visible = false
                end)
            end
            manual.Position = position
            manual.Visible = true
            manual.Text = url
            manual:CaptureFocus()
            manual.CursorPosition, manual.SelectionStart = #url + 1, 1
        end
        for i, item in ipairs(items) do
            local card = ctx.New("TextButton", {
                Name = item.Id,
                Text = "",
                Size = UDim2.new(1, 0, 0, 38),
                Position = UDim2.fromOffset(0, top + (i - 1) * 45),
                BorderSizePixel = 0,
                BackgroundColor3 = theme:Slot("SectionSurface"),
                Parent = row,
            })
            ctx.corner(card, ctx.GEO.ControlRadius)
            addIcon(ctx, card, item, icons)
            ctx.New("TextLabel", {
                Name = "Provider",
                Text = item.Name,
                TextSize = 14,
                FontFace = ctx.F.Medium,
                TextColor3 = theme:Slot("Text"),
                TextXAlignment = Enum.TextXAlignment.Left,
                Position = UDim2.fromOffset(42, 0),
                Size = UDim2.new(1, -87, 1, 0),
                TextTruncate = Enum.TextTruncate.AtEnd,
                BackgroundTransparency = 1,
                Parent = card,
            })
            local icon = ctx.icon(card, "copy", 16, theme.TextMuted)
            icon.Position = UDim2.new(1, -28, 0.5, -8)
            theme:Bind(icon, "ImageColor3", "TextMuted")
            local busy = false
            card.Activated:Connect(function()
                if busy or field.Disabled or field.Destroyed or field.Busy then
                    return
                end
                busy = true
                local ok, result = false, nil
                if copy then
                    ok, result = pcall(copy, item.Url)
                end
                busy = false
                if field.Destroyed or field.Disabled or field.Busy or not row.Parent then
                    return
                end
                if ok and result ~= false then
                    field:Status(item.Name .. " link copied")
                else
                    selectLink(item.Url, card.Position)
                    field:Status("Copy the selected link")
                end
            end)
            cards[i] = card
        end
        field.Cards = cards
        return #cards == 0 and 0 or #cards * 45 - 7
    end
    return mount, #items
end
