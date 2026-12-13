---
title: 'script.Control'
sidebar:
  label: Control
  order: 3
---
One-off actions for your own character. To hold a position, view angles or camera rotation for as
long as a feature is on, use the claims on its [scope](/kicia-api-docs/scope/).

| Function | Description |
|---|---|
| `script.Control.GetServerCFrame() -> CFrame?` | The position your character presents to the server. |
| `script.Control.Input(kind: "StartShooting" \| "StartAiming")` | Sends that input to the item you're holding. |
| `script.Control.QuickAttack(kind: "Melee" \| "Utility")` | Does a quick melee or quick utility attack. |

`GetServerCFrame` returns `nil` while you're dead.

`Input` works as if you had pressed the input yourself. `Input` and `QuickAttack` do nothing if
your character isn't set up yet, and raise an error for any other `kind`.

```luau
local script = kicia.Register({ Name = "Quick Melee" })
local feature = script:Feature({ Name = "Quick Melee" })
local key = feature.Settings:AddKeybind({ Label = "Key", Mode = "Hold" })

feature:OnEnabled(function(scope)
    scope:Add(key:OnChanged(function(isActive)
        if isActive then
            script.Control.QuickAttack("Melee")
        end
    end))
end)
```
