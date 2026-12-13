-- One feature that touches most of the API. Run it from Scripts > Manager.

local Players = cloneref(game:GetService("Players"))

local LocalPlayer = Players.LocalPlayer

local script = kicia.Register({ Name = "Example" })
local feature = script:Feature({ Name = "Example Feature", Keybind = true })

local settings = feature.Settings
local showDistance = settings:AddToggle({ Label = "Distance Flag", Default = true })
local maxDistance =
    settings:AddSlider({ Label = "Max Distance", Min = 25, Max = 500, Step = 25, Default = 200, Suffix = " studs" })
local intent = settings:AddDropdown({ Label = "Notify Style", Options = { "info", "success", "warning", "error" } })
local logged = settings:AddMultiDropdown({
    Label = "Log Events",
    Options = { "Hits", "Kills", "Damage", "Shots" },
    Default = { "Hits", "Kills" },
})
local greeting =
    settings:AddTextBox({ Label = "Greeting", Placeholder = "Say something", Default = "hello from example.luau" })
local status = settings:AddLabel({ Label = "Status" })
status:SetText("Off")

settings:AddButton({
    Label = "Ping Me",
    OnClick = function()
        local pingMs = math.round(script.Data.GetPing() * 1000)
        -- A dropdown's value is a plain string, so Intent needs the cast.
        script.Ui.Notify(`{greeting:Get()} ({pingMs} ms)`, { Intent = intent:Get() :: any })
    end,
})

local function isLogging(name: string): boolean
    return table.find(logged:Get(), name) ~= nil
end

feature:OnEnabled(function(scope)
    script.Ui.Notify(greeting:Get(), { Intent = intent:Get() :: any, Lifetime = 3 })

    local hits, kills, frames, elapsed = 0, 0, 0, 0
    scope:OnFrame("Heartbeat", function(deltaTime)
        frames += 1
        elapsed += deltaTime
        if elapsed >= 1 then
            status:SetText(`{frames} fps | {hits} hits | {kills} kills | {script.Data.GetGameMode()}`)
            frames, elapsed = 0, 0
        end
    end)

    scope:Connect(script.Events.HitLanded, function(hit)
        hits += 1
        if isLogging("Hits") then
            print("[example] hit", hit.Player, hit.Part, hit.Damage, hit.IsHeadshot and "HEADSHOT" or "")
        end
    end)
    scope:Connect(script.Events.Eliminated, function(elimination)
        kills += 1
        if isLogging("Kills") then
            script.Ui.Notify(`eliminated {elimination.Player or "someone"}`, { Intent = "success" })
        end
    end)
    scope:Connect(script.Events.DamageTaken, function(amount, health)
        if isLogging("Damage") then
            print("[example] took", amount, "now at", health)
        end
    end)
    scope:Connect(script.Events.ShotFired, function(shot)
        if isLogging("Shots") then
            print("[example] shot", shot.Item, #shot.HitPositions, "hit positions")
        end
    end)

    scope:Add(script.Esp.AddFlag(function(player)
        if not showDistance:Get() then
            return nil
        end
        local character = player.Character
        local myCharacter = LocalPlayer.Character
        if character == nil or myCharacter == nil then
            return nil
        end
        local distance = (character:GetPivot().Position - myCharacter:GetPivot().Position).Magnitude
        if distance > maxDistance:Get() then
            return nil
        end
        return `{math.round(distance)}m`, Color3.fromRGB(120, 200, 255)
    end))

    scope:Delay(5, function()
        print("[example] still enabled after 5 seconds")
    end)

    -- Runs when the feature turns off.
    scope:Add(function()
        status:SetText("Off")
        script.Ui.Notify("example feature off", { Intent = "warning", Lifetime = 2 })
    end)
end)

print("[example] loaded")
