return function(reborn, config)
    return reborn:CreateKeyWindow({
        Title = config.Title,
        Icon = game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/docs/assets/reborn.png"),
        Endpoint = config.Endpoint,
        Verify = config.Verify,
        Providers = config.Providers,
        Main = { Size = Vector2.new(620, 450) },
        OnVerified = function(session, window)
            config.Start(window, session)
        end,
    })
end
