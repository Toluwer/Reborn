return function(Reborn)
    local function selectDevice(window, mode)
        window.Gui.Enabled = false
        local selector = window.Gui:FindFirstChild("DeviceSelection", true)
        local options = selector:FindFirstChild("Choices", true)
        assert(#options:GetChildren() == 3 and options.Desktop and options.Mobile)
        local minimize = selector:FindFirstChild("Minimize", true)
        firesignal(minimize.Activated)
        task.wait(0.25)
        assert(not options.Visible and not window.DeviceMode)
        firesignal(minimize.Activated)
        task.wait(0.25)
        assert(options.Visible and not window.DeviceMode)
        firesignal(options[mode].Activated)
        task.wait(1.85)
        assert(window.DeviceMode == mode:lower() and not selector.Parent)
    end

    local starts, attempts, copied = 0, 0, {}
    local main
    local function gate()
        local window = Reborn:CreateKeyWindow({
            Title = "Access checks", Timeout = 1, Main = { Title = "Main" },
            Freemium = {
                Providers = {
                    { Name = "WorkInk", Link = "https://work.ink/example" },
                    { Name = "Linkvertise", Link = "https://linkvertise.com/example" },
                },
                Copy = function(url) table.insert(copied, url) end,
            },
            Premium = { Providers = { Luarmor = "https://luarmor.net/example" }, Copy = function() return false end },
            Verify = function(value)
                attempts += 1
                if value == "slow" then task.wait(1.3) return true end
                if value == "delay" then task.wait(0.2) return true end
                if value == "unavailable" then error("private error") end
                if value == "malformed" then return "true" end
                if value == "allow" then return true, "session" end
                return false, "invalid"
            end,
            OnVerified = function(session, nextWindow)
                starts += 1
                assert(session == "session")
                main = nextWindow
                main.Gui.Enabled = false
                main:Tab("Main"):Section("Ready")
            end,
        })
        window.Gui.Enabled = false
        return window
    end

    assert(not pcall(Reborn.CreateKeyWindow, Reborn, {}))
    local closed = gate()
    firesignal(closed.Gui:FindFirstChild("DeviceSelection", true):FindFirstChild("Close", true).Activated)
    task.wait()
    assert(not closed.Gui.Parent and starts == 0)
    local first = gate()
    assert(#Reborn._windows == 1 and #first.Tabs == 4)
    selectDevice(first, "Desktop")
    local field = first.KeyField
    local status = field._row.Status
    field:Submit()
    assert(attempts == 0)
    for i, card in ipairs(first.Freemium.Cards) do
        firesignal(card.Activated)
        task.wait()
        assert(copied[i] and card.Badge.Logo)
    end
    assert(copied[1] == "https://work.ink/example" and copied[2] == "https://linkvertise.com/example")
    firesignal(first.Premium.Cards[1].Activated)
    task.wait()
    assert(first.Premium._row.Link.Text == "https://luarmor.net/example")

    for _, input in ipairs({ "invalid", "malformed", "unavailable" }) do
        field:Set(input)
        field:Submit()
        task.wait()
        assert(not field.Busy and starts == 0 and not status.Text:find("private"))
    end
    field:Set("slow")
    field:Submit()
    field:Submit()
    assert(attempts == 4 and field.Busy)
    task.wait(1.1)
    assert(not field.Busy and status.Text:find("Timed out"))
    field:Set("retry")
    field:Submit()
    task.wait(0.35)
    assert(status.Text == "Invalid key" and starts == 0)
    field:Set("delay")
    field:Submit()
    field:SetDisabled(true)
    field:SetDisabled(false)
    task.wait(0.25)
    assert(starts == 0)
    field:Submit()
    field:Set("changed")
    task.wait(0.25)
    assert(starts == 0 and not field.Busy)
    field:Set("  allow  ")
    firesignal(field.Button.Activated)
    task.wait(0.25)
    assert(starts == 1 and main and not first.Gui.Parent)
    assert(main.DeviceMode == "desktop" and not main.Gui:FindFirstChild("DeviceSelection", true))
    assert(#Reborn._windows == 1 and field.Text == "")
    main:Destroy()

    local mobile = gate()
    selectDevice(mobile, "Mobile")
    mobile.KeyField:Set("allow")
    mobile.KeyField:Submit()
    task.wait(0.2)
    assert(starts == 2 and main.DeviceMode == "mobile" and not mobile.Gui.Parent)
    assert(not main.Gui:FindFirstChild("DeviceSelection", true))
    main:Destroy()
    local last = gate()
    last.KeyField:Set("delay")
    last.KeyField:Submit()
    last:Destroy()
    task.wait(0.3)
    assert(starts == 2 and #Reborn._windows == 0)
    return "Key window checks passed"
end
