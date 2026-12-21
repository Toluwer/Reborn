return function(ctx)
    local New = ctx.New
    local padding = ctx.padding
    local theme = ctx.theme
    local F = ctx.F
    local GEO = ctx.GEO
    local registerSearch = ctx.registerSearch
    local finishElement = ctx.finishElement

    local function addParagraph(section, cfg)
        cfg = cfg or {}
        local width = ctx.toWidth(cfg.Width, nil)
        local lbl = New("TextLabel", {
            Size = width and UDim2.new(width.Scale, width.Offset, 0, 0)
                or UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            FontFace = F.Regular,
            TextSize = 13,
            LineHeight = 1.2,
            TextColor3 = theme.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextWrapped = true,
            Text = tostring(cfg.Text or ""),
            Parent = section.Rows,
        })
        if not width then ctx.constrainWidth(lbl) end
        padding(lbl, 5, GEO.RowPad, 5, GEO.RowPad)
        registerSearch(lbl, cfg.Text, section)
        local p = { Label = lbl }
        function p:Set(text)
            lbl.Text = tostring(text or "")
            registerSearch(lbl, lbl.Text, section)
        end
        local function setEnabled(v)
            lbl.TextTransparency = v and 0 or 0.5
        end
        return finishElement("Paragraph", p, cfg, lbl, { lbl }, nil, setEnabled)
    end

    return addParagraph
end
