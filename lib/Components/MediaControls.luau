return function(ctx, factories)
    local function surface(parent, cfg, kind, object)
        local height = math.clamp(tonumber(cfg.Height) or 160, 32, 720)
        local row, face = ctx.makeRow(parent, height, ctx.toWidth(cfg.Width))
        object.Size, object.Parent = UDim2.fromScale(1, 1), face
        local view = { Instance = object }
        function view:SetHeight(value)
            row.Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, math.clamp(value, 32, 720))
        end
        ctx.registerSearch(row, cfg.Text or cfg.Title or kind, parent)
        return ctx.finishElement(kind, view, cfg, row, { object }, nil, function(enabled)
            object.Interactable = enabled
            ctx.setRowDim(row, face, not enabled)
        end)
    end
    function factories.Custom(parent, cfg)
        local object = cfg.Instance or ctx.New("Frame", { BackgroundTransparency = 1 })
        local custom = surface(parent, cfg, "Custom", object)
        function custom:SetInstance(value)
            self.Instance.Parent = nil
            self.Instance = value
            value.Size = UDim2.fromScale(1, 1)
            value.Parent = self._row:FindFirstChildOfClass("Frame")
        end
        if cfg.Build then
            cfg.Build(object, custom)
        end
        return custom
    end
    function factories.Viewport(parent, cfg)
        local frame = ctx.New("ViewportFrame", {
            BackgroundTransparency = 1,
            Ambient = cfg.Ambient or Color3.fromRGB(180, 180, 180),
            LightColor = cfg.LightColor or Color3.new(1, 1, 1),
            LightDirection = cfg.LightDirection or Vector3.new(-1, -1, -1),
        })
        local view = surface(parent, cfg, "Viewport", frame)
        local world = ctx.New("WorldModel", { Parent = frame })
        local camera = ctx.New("Camera", { FieldOfView = cfg.FieldOfView or 40, Parent = frame })
        frame.CurrentCamera = cfg.Camera or camera
        view.WorldModel, view.Camera, view.Viewport = world, frame.CurrentCamera, frame
        local pivot, radius = Vector3.zero, 1
        local yaw, pitch, zoom = math.rad(cfg.Yaw or 30), math.rad(cfg.Pitch or -12), 1
        local fixedDistance
        local function redraw()
            if not view.Object or frame.CurrentCamera ~= camera then
                return
            end
            local aspect = frame.AbsoluteSize.X / math.max(frame.AbsoluteSize.Y, 1)
            local half = math.rad(camera.FieldOfView * 0.5)
            local distance = radius * zoom / math.sin(math.atan(math.tan(half) * math.clamp(aspect, 0.05, 1)))
            camera.CFrame = CFrame.new(pivot)
                * CFrame.fromOrientation(pitch, yaw, 0)
                * CFrame.new(0, 0, fixedDistance or distance)
        end
        function view:Focus()
            if not self.Object then
                return
            end
            local cf, size = world:GetBoundingBox()
            pivot, radius = cf.Position, math.max(0.1, size.Magnitude * 0.53)
            redraw()
        end
        function view:SetCamera(value)
            self.Camera = value or camera
            frame.CurrentCamera = self.Camera
            redraw()
        end
        function view:SetObject(object, clone)
            if self.Object then
                if self._owned then
                    self.Object:Destroy()
                else
                    self.Object.Parent = self._parent
                end
            end
            self.Object = nil
            if not object then
                return
            end
            self._owned = clone ~= false
            self._parent = object.Parent
            self.Object = if self._owned then object:Clone() else object
            if not self.Object then
                return false
            end
            self.Object.Parent = world
            if cfg.AutoFocus ~= false then
                self:Focus()
            end
            return true
        end
        function view:SetZoom(value)
            fixedDistance = nil
            zoom = math.clamp(value, 0.3, 6)
            redraw()
        end
        function view:SetCameraCFrame(value)
            self.Camera.CFrame = value
        end
        function view:GetCameraCFrame()
            return self.Camera.CFrame
        end
        function view:Rotate(x, y)
            yaw += math.rad(x)
            pitch += math.rad(y)
            redraw()
        end
        function view:Zoom(delta)
            self:SetZoom(zoom * delta)
        end
        function view:LookAt(point)
            pivot = point
            redraw()
        end
        function view:SetDistance(distance)
            fixedDistance = distance
            redraw()
        end
        function view:GetDistance()
            return (self.Camera.CFrame.Position - pivot).Magnitude
        end
        function view:SetFieldOfView(fov)
            self.Camera.FieldOfView = fov
            redraw()
        end
        function view:SetInteractive(enabled)
            cfg.Interactive = enabled
        end
        function view:SetRotation(x, y)
            yaw, pitch = math.rad(x), math.rad(y)
            redraw()
        end
        frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(redraw)
        frame.InputBegan:Connect(function(input)
            if view.Disabled or cfg.Interactive == false then
                return
            end
            local at, a, b = input.Position, yaw, pitch
            ctx.input.Begin(view._row, input, function(nextInput)
                yaw = a - (nextInput.Position.X - at.X) * 0.012
                pitch = math.clamp(b - (nextInput.Position.Y - at.Y) * 0.012, -1.55, 1.55)
                redraw()
            end)
        end)
        frame.InputChanged:Connect(function(input)
            if
                not view.Disabled
                and cfg.Interactive ~= false
                and input.UserInputType == Enum.UserInputType.MouseWheel
            then
                view:SetZoom(zoom * 0.9 ^ input.Position.Z)
            end
        end)
        local destroy = view.Destroy
        function view:Destroy()
            if self.Object and not self._owned then
                self:SetObject(nil)
            end
            destroy(self)
        end
        if cfg.Object or cfg.Model then
            view:SetObject(cfg.Object or cfg.Model, cfg.Clone)
        end
        return view
    end
    function factories.Video(parent, cfg)
        local video = ctx.New("VideoFrame", {
            BackgroundTransparency = 1,
            Volume = math.clamp(cfg.Volume or 0, 0, 1),
            Looped = cfg.Looped == true,
        })
        local view = surface(parent, cfg, "Video", video)
        view.VideoFrame = video
        local revision = 0
        local playing = cfg.Playing == true or cfg.AutoPlay == true
        function view:SetPlaying(value)
            playing = value == true
            video.Playing = playing and not self.Disabled
        end
        function view:Play()
            self:SetPlaying(true)
        end
        function view:Pause()
            self:SetPlaying(false)
        end
        function view:SetLooped(value)
            video.Looped = value == true
        end
        function view:SetVolume(value)
            video.Volume = math.clamp(value, 0, 1)
        end
        function view:Seek(value)
            video.TimePosition = math.clamp(value, 0, video.TimeLength)
        end
        function view:SetVideo(value)
            revision += 1
            local id = revision
            self.Source = value
            video.Playing, video.Video = false, ""
            if value == nil or value == "" then
                return
            end
            local function current()
                return revision == id and video.Parent ~= nil
            end
            task.spawn(function()
                local ok, media, why = pcall(ctx.Media.Load, value, { AllowVideo = true, MediaType = "video" }, current)
                if not current() then
                    return
                end
                if not ok or not media or media.Kind ~= "video" then
                    self.Error = not ok and tostring(media) or why or "Expected a video asset"
                    if cfg.OnError then
                        cfg.OnError(self.Error)
                    end
                    return
                end
                self.Error, video.Video = nil, media.Uri
                self:SetPlaying(playing)
            end)
        end
        video.Loaded:Connect(function()
            if cfg.OnLoaded then
                cfg.OnLoaded(view)
            end
        end)
        if cfg.Callback then
            video.InputBegan:Connect(function(input)
                if ctx.input.IsPointer(input) then
                    cfg.Callback(view)
                end
            end)
        end
        view:SetVideo(cfg.Video or cfg.Source)
        return view
    end
end
