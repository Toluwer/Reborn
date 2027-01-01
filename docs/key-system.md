# Key windows

[All guides](README.md) | [Preview](../examples/key-window.luau) | [Startup example](../examples/key.luau)

`CreateKeyWindow` opens a separate access screen. The user chooses Desktop or Mobile once. After verification, the main window uses the same layout.

![Freemium tab showing the Work.ink and Linkvertise copy buttons](assets/access.png)

## Start with a preview

```luau
local gate = reborn:CreateKeyWindow({
    Title = "Reborn",
    Preview = true,
    Premium = {
        Title = "Premium access",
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
```

These links open provider homepages when pasted into a browser. Replace them with your project's HTTPS links. Preview mode never sends a key or calls your startup function.

## Start the app after verification

Replace the preview with this block. Set `Endpoint` to your verification URL and `Link` to the page that issues keys. The example addresses are placeholders.

```luau
local gate = reborn:CreateKeyWindow({
    Title = "Editor",
    Provider = "WorkInk",
    Link = "https://example.com/get-key",
    Endpoint = "https://example.com/verify",
    Main = { Size = Vector2.new(620, 450) },
    OnVerified = function(session, window)
        local tab = window:Tab("Editor", "sliders-horizontal")
        tab:Section("Tools"):Toggle("snap", { Text = "Snap to grid" })
    end,
})
```

Keep the main script's download and startup inside `OnVerified`. Reborn creates the `Main` window only after a successful check. Omit `Main` if your script creates its own window.

Anyone running the loader can read its contents. Keep private keys on your server and check the session there before returning protected data.

## Verification

Choose one method. The provider a user clicks only determines which link gets copied.

| Option | When to use it |
| --- | --- |
| `Verify = function(key) ... end` | Your app already has a verifier. Return `true, session` or `false, reason`. |
| `Endpoint = verificationUrl` | Your server accepts an HTTPS POST. The runtime needs `request` or `http_request`. |
| `Verify = reborn.KeyVerifier.WorkInk(linkId)` | Check a Work.ink token, its issuing link ID and expiry. |
| `Verify = reborn.KeyVerifier.Luarmor(api)` | Pass a configured SDK. Only `KEY_VALID` succeeds. |

For Linkvertise, verify the key issued at the destination using your endpoint or callback.

The endpoint receives `{"key":"submitted value"}`. Return HTTP 200 and a JSON object.

```json
{"valid":true,"session":"session issued by your server"}
```

The session is optional. For a rejection, return `{"valid":false,"reason":"invalid"}`. An expired key can use `"expired"`. HTTP 429 shows a rate limit message. Reborn rejects responses over 64 KiB, malformed JSON and strings in place of booleans.

Reborn blocks repeat submissions while a check is pending. `Timeout` defaults to 12 seconds and accepts 1 to 60. Late replies are ignored. A timeout does not cancel work already running on your server.

## Customize the window

| Option | Behavior |
| --- | --- |
| `Provider = "WorkInk"` and `Link = url` | Place one card below the key field |
| `Providers` | An array keeps your order. A table keyed by provider name sorts alphabetically. |
| `Image` | Give a custom provider a Roblox icon. A letter appears if the icon fails to load. |
| `Premium` and `Freemium` | Include either tab by supplying its options |
| `Settings = false` | Hide the settings tab |
| `Window` | Pass ordinary window options for the access screen |
| `Customize = function(window, keyTab) ... end` | Add tabs or controls before verification |
| `OnVerified(session, window, key)` | Start the app. The third argument is available for SDKs that need the submitted key. |

If clipboard access fails, Reborn selects the link for manual copying. To provide your own handler, set `Copy = function(url) ... end` and return false on failure.

## Add a field to an existing window

`window:AddKeyTab("Access", "key")` creates a centered tab. Call `tab:AddProviders({ Providers = links })` for cards or `tab:AddKeyBox(callback)` for a field. A plain callback receives the submitted text and field. It leaves validation and startup to your script. Key boxes stay out of saved profiles.

## Key field reference

AddKeyBox accepts Value or Default, Placeholder, ButtonText, Callback, Verify, Endpoint, Timeout, Provider, Providers, Link, Image and Copy. `field:Set(text)` changes the entry. `field:Submit()` starts validation or calls the plain callback. `field:Status(message, colorSlot?)` updates its status text when present. SetDisabled, SetVisible and Destroy use the normal control contract. Read Text, Value, Busy, Box and Button.

Provider entries accept Name, Link and Image. Providers can be an ordered array or a map keyed by provider name. Provider cards copy links. They do not replace verification. WorkInk, Linkvertise and Luarmor branding is recognized. Other names use a custom card.

`reborn.KeyVerifier.IsLink(url)` tests an HTTPS provider link. `reborn.KeyVerifier.Endpoint(url)` returns the same endpoint verifier used by the Endpoint option. WorkInk takes the expected issuing link ID. Luarmor takes the configured SDK table with check_key. No private service token belongs in distributed Luau.

CreateKeyWindow also accepts Heading, Description, ButtonText, Placeholder, IconSize and Timeout, plus the options above. Premium and Freemium each accept Title, Description, Providers and Customize. Their Customize callback receives the tab and provider controls. The top-level Customize callback receives the access window and key tab.
