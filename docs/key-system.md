# Key windows

Use [the standalone preview](../examples/key-window.luau) to see the layout. Its links go to provider homepages. Preview mode never verifies a key or starts an application.

## Start only after verification

The device picker has two choices, minimize, restore and close. A choice opens the key window. Only a successful check creates the optional main window and calls `OnVerified`. The main window inherits the device choice. Closing the gate discards pending results.

```lua
local gate = Reborn:CreateKeyWindow({
    Title = "My app",
    Description = "Use Premium or Freemium to get a key.",
    Premium = {
        Title = "Premium access",
        Providers = { Luarmor = premiumLink },
    },
    Freemium = {
        Title = "Get a free key",
        Description = "Select a provider to copy its link.",
        Providers = {
            { Name = "WorkInk", Link = workInkLink },
            { Name = "Linkvertise", Link = linkvertiseLink },
        },
    },
    Endpoint = verificationUrl,
    Main = { Size = Vector2.new(696, 504) },
    OnVerified = function(session, window)
        local start = require(script.Parent.Main)
        start(window, session)
    end,
})
```

Define the links and verifier for your own project. Keep all application imports, network fetches and initialization inside the success callback. [The module example](../examples/key-first.luau) expects a sibling `Main` ModuleScript returning a function. With no `Main` window options, the callback receives nil for its window argument. The third argument is the submitted key for integrations that need it. The field clears on success and stays out of profiles.

Client UI can be modified. Enforce access on the server for every protected operation, including any download. Keep the private implementation and provider secrets on the server. A ModuleScript already replicated to a client is readable even when its execution is deferred.

## Verification

Choose one verifier. Pressing Enter and clicking Verify use the same check. A pending request disables repeat submissions. `Timeout` defaults to 12 seconds and accepts 1 to 60 seconds. A timed out request may still reach your server. Reborn ignores late replies and never retries a submission automatically.

- `Endpoint = verificationUrl` sends a JSON POST with a single `key` field to your HTTPS server. The runtime needs `request` or `http_request`. Return HTTP 200 with `{"valid":true,"session":"short-lived session"}` only on success. The session is optional. Use `{"valid":false,"reason":"expired"}` for an expired key or HTTP 429 to request a pause. Responses over 64 KiB, malformed data and other status codes fail closed. Avoid redirects, logging keys or caching verification responses.
- `Verify = function(key) ... end` can call your own server through a RemoteFunction in Studio. Return the boolean `true` and optional session, or `false` with `invalid`, `expired`, `limited` or `unavailable`. The callback cannot authorize by returning a string or an arbitrary table.
- `Verify = Reborn.KeyVerifier.WorkInk(linkId)` checks the [Work.ink token](https://blog.work.ink/using-the-key-system-to-make-money-with-your-software/) against the configured numeric link ID, token and expiry. Use your server if you need one-time redemption or multiple accepted links.
- `Verify = Reborn.KeyVerifier.Luarmor(api)` takes your [configured Luarmor SDK](https://docs.luarmor.net/luarmor-user-manual-and-f.a.q) and calls `api.check_key`. Only `KEY_VALID` succeeds. Reborn never downloads or executes an SDK.
- Linkvertise cards copy the configured project link. Use your own endpoint or verifier for the key issued at the destination. Cards never choose a verifier or send keys to a provider based on the last click.

## Layout and links

Pass `Window` for regular Reborn window settings. Use `Heading`, `Description`, `Placeholder` and `ButtonText` on the key screen. Omit Premium or Freemium to hide it. Set `Settings = false` to omit settings. Add ordinary tabs in `Customize = function(window, keyTab) ... end`. Reserve application tabs for the verified main window.

To display one card under the input, use `Provider = "WorkInk", Link = workInkLink`. For several cards use `Providers` as an ordered array or a name-to-link map sorted by display name. Work.ink, Linkvertise and Luarmor use icons from their respective websites. Any other provider can supply `Image` as a Roblox asset ID or content URI. A letter appears when an icon cannot load. If the clipboard is unavailable, the link appears in a selectable field. `Copy = function(url) ... end` overrides the clipboard handler. Return false on failure.

For an existing window, use `tab:AddProviders({ Providers = links })` or `tab:AddKeyBox({ Verify = check, OnVerified = function(session, field, key) ... end })`. The original `tab:AddKeyBox(function(key, field) ... end)` remains a raw submission callback. It has no automatic access gate.
