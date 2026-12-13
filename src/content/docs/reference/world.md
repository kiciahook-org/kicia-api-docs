---
title: 'script.World'
sidebar:
  label: World
  order: 6
---
Query filters that only hit the current map. Players and everything else are ignored.

| Function | For |
|---|---|
| `script.World.GetMapRaycastParams() -> RaycastParams?` | `workspace:Raycast` |
| `script.World.GetMapOverlapParams() -> OverlapParams?` | `workspace:GetPartBoundsInBox` and the like |

Both return `nil` while no map is loaded.

These are copies, so changing one never affects KiciaHook's own queries. The same copy comes back
on every call until the map changes, so don't edit it. If you need different settings, make your
own `RaycastParams`.

```luau
local script = kicia.Register({ Name = "Visibility" })

local function isVisible(from: Vector3, to: Vector3): boolean
    local params = script.World.GetMapRaycastParams()
    if params == nil then
        return true
    end
    return workspace:Raycast(from, to - from, params) == nil
end
```
