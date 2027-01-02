local reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()

return reborn:CreateKeyWindow({
    Title = "Reborn",
    Icon = game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/docs/assets/reborn.png"),
    Preview = true,
    Window = { Size = Vector2.new(620, 450) },
    Premium = {
        Providers = { Luarmor = "https://luarmor.net/" },
    },
    Freemium = {
        Providers = {
            { Name = "WorkInk", Link = "https://work.ink/" },
            { Name = "Linkvertise", Link = "https://linkvertise.com/" },
        },
    },
})
