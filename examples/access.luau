local reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()

return reborn:CreateKeyWindow({
    Icon = game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/docs/assets/reborn.png"),
    Preview = true,
    Title = "Reborn",
    Window = { Size = Vector2.new(620, 450) },
    Description = "Choose Premium or Freemium to preview the providers.",
    Premium = {
        Title = "Premium access",
        Description = "Copy the provider link below.",
        Providers = { Luarmor = "https://luarmor.net/" },
    },
    Freemium = {
        Title = "Get a free key",
        Description = "Choose a provider to copy its link.",
        Providers = {
            { Name = "WorkInk", Link = "https://work.ink/" },
            { Name = "Linkvertise", Link = "https://linkvertise.com/" },
        },
    },
})
