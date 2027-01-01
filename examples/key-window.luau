local reborn = loadstring(
    game:HttpGet(
        "https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau?t=" .. DateTime.now().UnixTimestampMillis
    )
)()

return reborn:CreateKeyWindow({
    Preview = true,
    Title = "Reborn",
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
