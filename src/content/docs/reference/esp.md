---
title: 'script.Esp'
sidebar:
  label: Esp
  order: 9
---
## AddFlag

```luau
script.Esp.AddFlag(callback: (player: Player) -> (string?, Color3?)) -> Connection
```

Adds a line of text to the ESP of other players, under KiciaHook's own flags. It only shows on
players the ESP is drawing.

`callback` runs every frame for every drawn player, so keep it cheap and never yield. Return the
text to show, or `nil` to show nothing for that player. A second return value, a `Color3`, colors
the text.

Each call adds its own line. Disconnecting the returned connection removes it. Inside a feature,
pass the connection to `scope:Add` and the flag goes away when the feature turns off.

If `callback` errors, the flag is removed.

```luau
local script = kicia.Register({ Name = "Low HP Flag" })
local feature = script:Feature({ Name = "Low HP Flag" })
local threshold = feature.Settings:AddSlider({ Label = "Threshold", Min = 1, Max = 100, Default = 40, Suffix = " hp" })
local color = feature.Settings:AddColor({ Label = "Color", Default = Color3.fromRGB(255, 90, 90) })

feature:OnEnabled(function(scope)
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
