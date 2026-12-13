---
title: 'Examples'
description: 'Complete scripts to copy.'
---
Complete scripts. Save one as a `.luau` file in `kiciahook/rivals_v3/scripts/`, run it from
**Scripts → Manager**, then turn the feature on under **Scripts → Features**.

## Auto Reload

Reloads the gun you're holding when its magazine runs low. The `item.Type` check is what lets you
call the gun-only methods after it.

```luau
local script = kicia.Register({ Name = "Auto Reload" })
local feature = script:Feature({ Name = "Auto Reload", Keybind = true })
local minAmmo = feature.Settings:AddSlider({ Label = "Reload At", Min = 0, Max = 10, Step = 1, Default = 0 })

feature:OnEnabled(function(scope)
    scope:OnFrame("Heartbeat", function()
        local item = script.Items.GetEquipped()
        if item == nil or item.Type ~= "Gun" then
            return
        end
        local canReload = item:GetAmmoReserve() > 0 and not item:IsReloading()
        if item:GetAmmo() <= minAmmo:Get() and canReload then
            item:Reload()
        end
    end)
end)
```

## Combat Log

Logs hits, eliminations and damage taken, with a dropdown to pick which. The label counts your
eliminations and the button resets it.

```luau
local script = kicia.Register({ Name = "Combat Log" })
local feature = script:Feature({ Name = "Combat Log" })
local settings = feature.Settings

local logged = settings:AddMultiDropdown({
    Label = "Log",
    Options = { "Hits", "Eliminations", "Damage" },
    Default = { "Eliminations" },
})
local counter = settings:AddLabel({ Label = "Eliminations" })
local eliminations = 0

local function updateCounter()
    counter:SetText(`Eliminations: {eliminations}`)
end
updateCounter()

settings:AddButton({
    Label = "Reset Counter",
    OnClick = function()
        eliminations = 0
        updateCounter()
    end,
})

local function isLogging(name: string): boolean
    return table.find(logged:Get(), name) ~= nil
end

feature:OnEnabled(function(scope)
    scope:Connect(script.Events.HitLanded, function(hit)
        if isLogging("Hits") then
            local headshot = if hit.IsHeadshot then " (headshot)" else ""
            print(`hit {hit.Part.Name} for {hit.Damage}{headshot}`)
        end
    end)

    scope:Connect(script.Events.Eliminated, function(elimination)
        eliminations += 1
        updateCounter()
        if isLogging("Eliminations") then
            local name = if elimination.Player then elimination.Player.Name else elimination.Character.Name
            script.Ui.Notify(`Eliminated {name}`, { Intent = "success", Lifetime = 3 })
        end
    end)

    scope:Connect(script.Events.DamageTaken, function(amount, health)
        if isLogging("Damage") then
            print(`took {amount} damage, {health} left`)
        end
    end)
end)
```

## Low HP Flag

Shows the health of enemies below a threshold on the ESP, in a colour you pick.

```luau
local script = kicia.Register({ Name = "Low HP Flag" })
local feature = script:Feature({ Name = "Low HP Flag" })
local threshold = feature.Settings:AddSlider({ Label = "Threshold", Min = 1, Max = 100, Default = 40, Suffix = " hp" })
local color = feature.Settings:AddColor({ Label = "Color", Default = Color3.fromRGB(255, 90, 90) })

feature:OnEnabled(function(scope)
    -- runs every frame for every drawn player, so keep it cheap
    scope:Add(script.Esp.AddFlag(function(player)
        local fighter = script.Fighters.GetByPlayer(player)
        if fighter == nil or not fighter:IsEnemy() then
            return nil
        end
        local health = fighter:GetHealth()
        if health <= 0 or health > threshold:Get() then
            return nil
        end
        return `{math.round(health)} HP`, color:Get()
    end))
end)
```

## Shot Guard

Cancels your own shots while a key is held, and can print each shot that goes out.

```luau
local script = kicia.Register({ Name = "Shot Guard" })
local feature = script:Feature({ Name = "Shot Guard" })
local hold = feature.Settings:AddKeybind({ Label = "Hold To Block", Mode = "Hold" })
local isLogging = feature.Settings:AddToggle({ Label = "Log Shots", Default = false })

feature:OnEnabled(function(scope)
    -- hooks must not yield
    scope:Add(script.Hooks.OnBeforeShot(function(shot)
        if hold:Get() then
            return false
        end
        if isLogging:Get() then
            local itemName = if shot.Item then shot.Item.Name else "unknown item"
            print(`{itemName} {shot.Kind}`, shot.HitPart)
        end
        return nil
    end))
end)
```

## A bigger one

<a href="/kicia-api-docs/assets/example.luau" download>Download <code>example.luau</code></a>. It's one feature
with most of the settings controls, a frame callback, several events, an ESP flag and
notifications. With the [type definitions](/kicia-api-docs/types/) loaded, your editor checks it as it is.
