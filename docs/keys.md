# Keys

[Guides](README.md) | [Example](../examples/access.luau)

![Key window](assets/keys.png)

```luau
local gate = reborn:CreateKeyWindow({
    Title = "Editor",
    Icon = game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/docs/assets/reborn.png"),
    Provider = "WorkInk",
    Link = "https://example.com/getkey",
    Endpoint = "https://example.com/verify",
    Main = { Size = Vector2.new(620, 450) },
    OnVerified = function(session, window)
        window:Tab("Main", "home"):Section("Tools"):Toggle({ Text = "Enabled" })
    end,
})
```

The main window starts after verification. Replace the example links with your own.

## Verification

| Option | Use |
| --- | --- |
| `Verify = function(key) ... end` | Return `true, session` or `false, reason` |
| `Endpoint = url` | Send the key to your HTTPS endpoint |
| `Verify = reborn.KeyVerifier.WorkInk(linkId)` | Verify a Work.ink token |
| `Verify = reborn.KeyVerifier.Luarmor(api)` | Use your configured Luarmor SDK |

The endpoint receives `{"key":"submitted value"}` and returns HTTP 200 with `{"valid":true,"session":"..." }` or `{"valid":false,"reason":"invalid"}`.

Provider cards copy links. Verification uses your endpoint or callback. `KeyVerifier.IsLink(url)` checks a provider URL and `KeyVerifier.Endpoint(url)` creates an endpoint verifier.

## Options

| Option | Use |
| --- | --- |
| `Provider`, `Link` | One provider card |
| `Providers` | An ordered array of `{ Name, Link, Image }` entries |
| `Premium`, `Freemium` | Add provider tabs with Title, Description, Providers and Customize |
| `Preview = true` | Preview the layout without verification |
| `Timeout` | Verification timeout, default 12 seconds |
| `Settings = false` | Hide Settings |
| `Window` | Access window options |
| `Customize(window, keyTab)` | Add controls or tabs |
| `OnVerified(session, window, key)` | Start your script |
| `Copy(url)` | Custom link copying |

Heading, Description, ButtonText, Placeholder, IconSize and Image customize the access form.

## Existing windows

`window:AddKeyTab("Access", "key")` returns a tab with `AddProviders(options)` and `AddKeyBox(options)`.

Key fields support `Set(text)`, `Submit()`, `Status(text, color?)`, `SetDisabled(boolean)`, `SetVisible(boolean)` and `Destroy()`. Read Text, Value, Busy, Box and Button.
