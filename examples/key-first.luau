return function(Reborn, config)
    return Reborn:CreateKeyWindow({
        Title = config.Title,
        Description = "Select a provider to copy its link.",
        Endpoint = config.Endpoint,
        Verify = config.Verify,
        Providers = config.Providers,
        Main = { Size = Vector2.new(696, 504) },
        OnVerified = function(session, window)
            local start = require(script.Parent.Main)
            start(window, session)
        end,
    })
end
