return function(ctx)
    local createInstance = ctx.New
    local padding = ctx.padding
    local theme = ctx.theme
    local fonts = ctx.F
    local geometry = ctx.GEO
    local registerSearch = ctx.registerSearch
    local finishElement = ctx.finishElement

    local function addParagraph(section, cfg)
        cfg = cfg or {}
        local lbl = createInstance("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            FontFace = fonts.Regular,
            TextSize = cfg.Size or 14,
            RichText = cfg.RichText == true,
            LineHeight = 1.2,
            TextColor3 = theme:Slot("TextMuted"),
            TextXAlignment = section.IsKeyTab and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextWrapped = cfg.DoesWrap ~= false,
            Text = tostring(cfg.Text or ""),
            Parent = section.Rows,
        })
        padding(lbl, 5, geometry.RowPad, 5, geometry.RowPad)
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
