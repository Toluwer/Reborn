return function(core, themeModule, icons)
    local geometry = themeModule.Geometry
    local createInstance = core.New
    local corner = core.corner
    local tween = core.tween
    local icon = icons.Create

    local function captions(cluster, faceCorner, theme, connect)
        local function sharedCaption(x, iconName, isClose)
            local b = createInstance("TextButton", {
                Position = UDim2.fromOffset(x, 0),
                Size = UDim2.new(0, geometry.WinBtn, 1, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Text = "",
                AutoButtonColor = false,
                Parent = cluster,
            })
            local extension = isClose and 2 * math.max(geometry.WindowRadius, geometry.PillH / 2 + 1) or 0
            local highlight = createInstance("Frame", {
                Position = UDim2.fromOffset(-extension, 0),
                Size = UDim2.new(1, extension, 1, extension),
                BackgroundColor3 = theme:Slot(isClose and "Error" or "Text"),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = b,
            })
            if isClose then
                local highlightCorner = corner(highlight, faceCorner.CornerRadius.Offset)
                connect(faceCorner:GetPropertyChangedSignal("CornerRadius"), function()
                    highlightCorner.CornerRadius = faceCorner.CornerRadius
                end)
            end
            local ic = icon(b, iconName, 18, theme.TextFaint)
            ic.Position = UDim2.new(0.5, -9, 0.5, -9)
            ic.ZIndex = 2
            b.MouseEnter:Connect(function()
                tween(ic, 0.1, { ImageColor3 = isClose and Color3.new(1, 1, 1) or theme.Text })
                tween(highlight, 0.1, { BackgroundTransparency = isClose and 0 or 0.88 })
            end)
            b.MouseLeave:Connect(function()
                tween(ic, 0.1, { ImageColor3 = theme.TextFaint })
                tween(highlight, 0.1, { BackgroundTransparency = 1 })
            end)
            return b, ic
        end

        return sharedCaption
    end

    local function panelDivider(theme, backgroundHost, connect, parent, name, position, size, rotation)
        local divider = createInstance("Frame", {
            Name = name,
            Position = position,
            Size = size,
            BackgroundColor3 = theme:Slot("Text"),
            BackgroundTransparency = 0.925,
            BorderSizePixel = 0,
            Parent = parent,
        })
        createInstance("UIGradient", {
            Rotation = rotation,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.14, 0),
                NumberSequenceKeypoint.new(0.86, 0),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Parent = divider,
        })
        local function refreshDivider()
            divider.BackgroundTransparency = backgroundHost:GetAttribute("HasBackground") and 0.855 or 0.925
        end
        connect(backgroundHost:GetAttributeChangedSignal("HasBackground"), refreshDivider)
        refreshDivider()
        return divider
    end

    return { Captions = captions, Divider = panelDivider }
end
