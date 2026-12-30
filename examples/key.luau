return function(Reborn, config)
    assert(type(config.Start) == "function", "Provide a Start function")
    return Reborn:CreateKeyWindow({
        Title = config.Title,
        Description = "Select a provider to copy its link.",
        Endpoint = config.Endpoint,
        Verify = config.Verify,
        Providers = config.Providers,
        Main = { Size = Vector2.new(620, 450) },
        OnVerified = function(session, window)
            config.Start(window, session)
        end,
    })
end
